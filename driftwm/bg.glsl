precision highp float;

varying vec2 v_coords;
uniform vec2 size;
uniform vec2 u_camera;
uniform float u_zoom;
uniform float u_time;

mat2 rot2(float a) {
    float c = cos(a);
    float s = sin(a);
    return mat2(c, -s, s, c);
}

float hash21(vec2 p) {
    p = fract(p * vec2(127.1, 311.7));
    p += dot(p, p + 34.23);
    return fract(p.x * p.y);
}

vec2 hash22(vec2 p) {
    vec3 p3 = fract(vec3(p.xyx) * vec3(0.1031, 0.1030, 0.0973));
    p3 += dot(p3, p3.yzx + 33.33);
    return fract((p3.xx + p3.yz) * p3.zy);
}

float noise(vec2 p) {
    vec2 i = floor(p);
    vec2 f = fract(p);
    vec2 u = f * f * (3.0 - 2.0 * f);
    return mix(
        mix(hash21(i), hash21(i + vec2(1.0, 0.0)), u.x),
        mix(hash21(i + vec2(0.0, 1.0)), hash21(i + vec2(1.0, 1.0)), u.x),
        u.y
    );
}

float fbm(vec2 p) {
    float v = 0.0;
    float a = 0.5;
    mat2 m = mat2(0.80, -0.60, 0.60, 0.80);
    for (int i = 0; i < 5; i++) {
        v += a * noise(p);
        p = m * p * 2.03 + vec2(13.7, 7.3);
        a *= 0.5;
    }
    return v;
}

// ACES Filmic Tone Mapping: luci naturali da cinema, zero clipping neon
vec3 aces(vec3 x) {
    float a = 2.51;
    float b = 0.03;
    float c = 2.43;
    float d = 0.59;
    float e = 0.14;
    return clamp((x * (a * x + b)) / (x * (c * x + d) + e), 0.0, 1.0);
}

// Temperature stellari realistiche armonizzate col vuoto viola
vec3 star_blackbody(float t) {
    vec3 c_ob   = vec3(0.68, 0.84, 1.00); // Gigante blu
    vec3 c_a    = vec3(0.92, 0.90, 1.00); // Bianco-lavanda
    vec3 c_f    = vec3(0.98, 0.93, 0.88); // Bianco caldo
    vec3 c_k    = vec3(1.00, 0.82, 0.68); // Ambra sottile (dà realismo al cielo)
    vec3 c_orch = vec3(0.94, 0.72, 0.88); // Accento orchidea

    if (t < 0.35) return mix(c_ob, c_a, t / 0.35);
    if (t < 0.72) return mix(c_a, c_orch, (t - 0.35) / 0.37);
    if (t < 0.88) return mix(c_a, c_f, (t - 0.72) / 0.16);
    return mix(c_f, c_k, (t - 0.88) / 0.12);
}

// Stelle con profilo ottico Moffat PSF (puntino inciso + alone esponenziale reale)
vec3 star_layer(vec2 pos, float cell_sz, float threshold, float px, float t, float max_rad, bool hero) {
    vec2 cell = floor(pos / cell_sz);
    vec2 local = fract(pos / cell_sz) - 0.5;
    float rnd = hash21(cell);
    if (rnd < threshold) return vec3(0.0);

    vec2 jitter = (hash22(cell + 19.7) - 0.5) * 0.52;
    vec2 d = (local - jitter) * cell_sz;
    float dist = length(d);

    // Finestra morbida per impedire tagli sui bordi della cella
    float win = smoothstep(cell_sz * 0.48, cell_sz * 0.08, dist);
    if (win <= 0.001) return vec3(0.0);

    float mag = fract((rnd - threshold) / (1.0 - threshold) * 11.37);
    float twinkle = 0.80 + 0.20 * sin(t * (0.65 + mag * 1.8) + rnd * 62.83);
    float rad = max(px * 0.65, mix(0.42, max_rad, mag * mag));

    // Profilo Moffat: nucleo stretto + scattering atmosferico/ottico credibile
    float moffat = 1.0 / pow(1.0 + (dist * dist) / max(rad * rad, 0.18), 2.15);
    float halo = exp(-dist / mix(3.2, 14.0, mag)) * 0.24 * mag;

    float flare = 0.0;
    if (hero && mag > 0.78) {
        float sx = exp(-abs(d.y) / max(px * 0.85, 0.9)) * exp(-abs(d.x) / (16.0 + mag * 26.0));
        float sy = exp(-abs(d.x) / max(px * 0.85, 0.9)) * exp(-abs(d.y) / (16.0 + mag * 26.0));
        flare = (sx + sy) * 0.55 * (mag - 0.65);
    }

    vec3 tint = star_blackbody(hash21(cell + 73.1));
    float intensity = (moffat * (0.85 + 0.95 * mag) + halo + flare) * twinkle * win;
    return tint * intensity;
}

// Micro-galassie lontanissime nel deep-field
vec3 distant_galaxies(vec2 pos, float cell_sz, float px) {
    vec2 cell = floor(pos / cell_sz);
    vec2 local = fract(pos / cell_sz) - 0.5;
    float rnd = hash21(cell + 41.2);
    if (rnd < 0.945) return vec3(0.0);

    vec2 jitter = (hash22(cell + 83.4) - 0.5) * 0.40;
    vec2 d = (local - jitter) * cell_sz;
    float ang = hash21(cell + 12.9) * 3.14159;
    vec2 gd = rot2(ang) * d;
    float squash = mix(2.2, 4.2, hash21(cell + 5.1));
    float er = length(vec2(gd.x, gd.y * squash));

    float win = smoothstep(cell_sz * 0.42, cell_sz * 0.05, length(d));
    float core = exp(-er / max(px * 2.5, 4.0)) * 0.32;
    float disk = exp(-er / max(px * 9.0, 15.0)) * 0.16;

    vec3 tint = mix(vec3(0.76, 0.66, 1.00), vec3(0.95, 0.78, 0.86), hash21(cell + 29.3));
    return tint * (core + disk) * win;
}

// Disco di accrescimento 3D kepleriano (continuo, zero cuciture) + arco di Einstein
vec3 accretion_field(vec2 rel, float t) {
    vec2 rp = rot2(-0.34) * rel;
    float r_raw = length(rel);

    // 1. Piano equatoriale inclinato
    vec2 ep = vec2(rp.x, rp.y * 3.35);
    float rr = length(ep);

    // Rotazione differenziale continua (l'interno gira più veloce dell'esterno)
    float k_ang = -t * 0.18 + 210.0 / (rr + 42.0);
    vec2 sw1 = rot2(k_ang) * ep;
    vec2 sw2 = rot2(k_ang * 1.65 + 1.2) * ep;

    float g1 = fbm(sw1 * 0.0085 + vec2(2.3, -1.9));
    float g2 = fbm(sw2 * 0.0170 + vec2(-4.1, 5.2));
    float filaments = smoothstep(0.28, 0.86, g1 * 0.62 + g2 * 0.38);
    float fine_ring = 0.65 + 0.35 * sin(rr * 0.11 - t * 0.45 + g1 * 4.5);

    // Invilluppo radiale realistico del disco (buco interno vicino al nucleo, sfuma nel vuoto)
    float inner_cut = smoothstep(38.0, 96.0, rr);
    float outer_fade = exp(-max(0.0, rr - 115.0) / 145.0);
    float disk_density = inner_cut * outer_fade * (0.28 + 0.92 * filaments) * fine_ring;

    // Relativistic Doppler Beaming (lato che avanza più freddo/brillante, lato che recede più viola)
    float doppler = clamp(rp.x / max(rr, 1.0), -1.0, 1.0);
    float beam = mix(0.74, 1.32, doppler * 0.5 + 0.5);

    vec3 c_recede  = vec3(0.42, 0.13, 0.62); // Ultravioletto-orchidea
    vec3 c_mid     = vec3(0.68, 0.46, 1.00); // Lavanda M3
    vec3 c_advance = vec3(0.56, 0.84, 1.00); // Ciano stellare freddo
    vec3 disk_col = mix(c_recede, c_mid, smoothstep(-0.8, 0.2, doppler));
    disk_col = mix(disk_col, c_advance, smoothstep(0.0, 0.95, doppler) * 0.65);

    // 2. Arco gravitazionale di Einstein (luce del retro del disco piegata sopra/sotto)
    float r_einstein = 112.0;
    float ein_band = exp(-abs(r_raw - r_einstein) / 28.0);
    float vert_bias = 0.35 + 0.65 * pow(abs(rp.y) / max(r_raw, 1.0), 1.3);
    vec2 sw_e = rot2(-t * 0.12 + 110.0 / (r_raw + 35.0)) * rp;
    float ein_gas = smoothstep(0.30, 0.85, fbm(sw_e * 0.013 + vec2(7.1, 1.4)));
    float ein_int = ein_band * vert_bias * (0.35 + 0.75 * ein_gas) * 0.42;

    // 3. Polvere stellare orbitante lungo il disco inclinato
    float dust_band = exp(-abs(rr - 235.0) / 48.0);
    vec2 d_pos = rot2(-t * 0.045) * ep;
    vec2 d_cell = floor(d_pos / 24.0);
    vec2 d_loc = fract(d_pos / 24.0) - 0.5;
    float d_rnd = hash21(d_cell + 91.0);
    float motes = 0.0;
    if (d_rnd > 0.74 && dust_band > 0.02) {
        vec2 dj = (hash22(d_cell + 14.2) - 0.5) * 0.55;
        float dd = length((d_loc - dj) * 24.0);
        float tw = 0.6 + 0.4 * sin(t * 2.1 + d_rnd * 50.0);
        motes = exp(-dd * 0.65) * dust_band * tw * 0.95;
    }

    vec3 out_col = disk_col * disk_density * beam * 0.78;
    out_col += mix(c_mid, c_advance, 0.35) * ein_int * beam;
    out_col += mix(vec3(0.86, 0.78, 1.0), c_advance, hash21(d_cell)) * motes;
    return out_col;
}

// Stella Gemini puramente ottica: caustica volumetrica + diffrazione cromatica + raggi
vec3 gemini_optics(vec2 rel, float px, float t) {
    float r = length(rel);
    float ang = atan(rel.y, rel.x + 1e-5);
    float breathe = 0.94 + 0.06 * sin(t * 1.15);

    vec3 c_uv       = vec3(0.24, 0.07, 0.55);
    vec3 c_violet   = vec3(0.55, 0.28, 0.96);
    vec3 c_lavender = vec3(0.84, 0.76, 1.00);
    vec3 c_cyan     = vec3(0.50, 0.88, 1.00);
    vec3 c_orchid   = vec3(0.96, 0.68, 0.84);
    vec3 c_white    = vec3(1.00, 0.98, 1.00);

    vec3 col = vec3(0.0);

    // 1. Scattering volumetrico morbido nel vuoto attorno alla stella
    col += c_uv     * exp(-r / 340.0) * 0.42 * breathe;
    col += c_violet * exp(-r / 145.0) * 0.38 * breathe;

    // 2. Caustica Gemini a 4 punte (luce continua, zero bordi artificiali)
    vec2 ap = max(abs(rel), vec2(0.001));
    float s_scale = 178.0 * (0.98 + 0.02 * sin(t * 1.3));
    float g_r = pow(ap.x / (s_scale * 1.03), 0.60) + pow(ap.y / (s_scale * 1.03), 0.60);
    float g_g = pow(ap.x /  s_scale,         0.60) + pow(ap.y /  s_scale,         0.60);
    float g_b = pow(ap.x / (s_scale * 0.96), 0.60) + pow(ap.y / (s_scale * 0.96), 0.60);

    // Dispersione cromatica sottile nei canali della caustica
    float c_red = 1.0 / (1.0 + pow(g_r, 3.0));
    float c_grn = 1.0 / (1.0 + pow(g_g, 3.1));
    float c_blu = 1.0 / (1.0 + pow(g_b, 3.2));
    vec3 caustic_col = vec3(c_red * 0.92, c_grn * 0.78, c_blu * 1.15);

    // Sottile bagliore interno direzionale lungo i 4 petali
    float petals = pow(max(0.0, cos(ang * 2.0)), 2.0);
    col += caustic_col * (0.68 + 0.25 * petals) * breathe;

    // 3. Spikes di diffrazione ottica stile James Webb con frange spettrali
    float fringe = 0.88 + 0.12 * cos(r * 0.065 - t * 0.35);

    float w_h = max(px * 1.1, 1.35 + 0.0045 * ap.x);
    float w_v = max(px * 1.1, 1.35 + 0.0045 * ap.y);

    // Dispersione R/G/B sui raggi orizzontali e verticali
    float sp_h_r = exp(-ap.y / (w_h * 1.15)) * exp(-ap.x / 520.0);
    float sp_h_g = exp(-ap.y /  w_h)         * exp(-ap.x / 470.0);
    float sp_h_b = exp(-ap.y / (w_h * 0.88)) * exp(-ap.x / 580.0);

    float sp_v_r = exp(-ap.x / (w_v * 1.15)) * exp(-ap.y / 480.0);
    float sp_v_g = exp(-ap.x /  w_v)         * exp(-ap.y / 440.0);
    float sp_v_b = exp(-ap.x / (w_v * 0.88)) * exp(-ap.y / 540.0);

    vec3 spikes_main = vec3(sp_h_r + sp_v_r, (sp_h_g + sp_v_g) * 0.88, (sp_h_b + sp_v_b) * 1.12);
    col += spikes_main * fringe * 0.92;

    // Seconda croce diagonale leggera (diffrazione secondaria a 45°)
    vec2 rd = abs(rot2(0.785398) * rel);
    float w_d1 = max(px * 1.2, 1.8 + 0.009 * rd.x);
    float w_d2 = max(px * 1.2, 1.8 + 0.009 * rd.y);
    float sp_diag = exp(-rd.y / w_d1) * exp(-rd.x / 220.0)
                  + exp(-rd.x / w_d2) * exp(-rd.y / 220.0);
    col += mix(c_orchid, c_cyan, 0.45 + 0.35 * sin(ang * 2.0 + t * 0.3)) * sp_diag * 0.38;

    // 4. Raggi coronali morbidi in lentissima rotazione
    float rays = pow(0.5 + 0.5 * sin(ang * 8.0 + t * 0.14), 3.0) * 0.55
               + pow(0.5 + 0.5 * sin(ang * 12.0 - t * 0.10 + 1.1), 4.0) * 0.45;
    col += mix(c_lavender, c_cyan, 0.35) * rays * exp(-r / 195.0) * 0.22;

    // 5. Nucleo stellare incandescente (spinge ACES al bianco perla al centro)
    col += c_white    * exp(-r / 14.0) * 2.40 * breathe;
    col += c_lavender * exp(-r / 42.0) * 0.95 * breathe;

    return col;
}

void main() {
    float z = max(u_zoom, 0.05);
    float px = 1.0 / z;
    vec2 scr = v_coords * size;
    vec2 canvas = u_camera + scr;

    // Centro della vista Home [0, 0]
    vec2 center = size * 0.5;
    vec2 rel = canvas - center;
    float r = length(rel);

    // 1. VUOTO COSMICO DEEP-FIELD (scurissimo + fascia diagonale di polvere interstellare)
    vec3 c_abyss     = vec3(0.004, 0.002, 0.011); // #010003
    vec3 c_void      = vec3(0.016, 0.007, 0.038); // #04020A
    vec3 c_starcloud = vec3(0.072, 0.028, 0.165); // Polvere galattica ultravioletta bassissima

    // Fascia galattica diagonale con parallasse lenta (dà senso di scala infinita)
    vec2 gal_pos = rot2(-0.36) * (u_camera * 0.12 + scr - center);
    float band_mask = exp(-abs(gal_pos.y) / 420.0);

    vec2 q_dust = vec2(
        fbm(gal_pos * 0.00085 + vec2(u_time * 0.003, 0.0)),
        fbm(gal_pos * 0.00085 + vec2(4.7, -2.1))
    );
    float cloud = fbm(gal_pos * 0.0013 + 1.6 * q_dust);
    float dark_lane = smoothstep(0.36, 0.68, fbm(gal_pos * 0.0024 - 1.2 * q_dust));

    vec3 col = mix(c_abyss, c_void, 0.35 + 0.65 * band_mask * smoothstep(0.25, 0.80, cloud));
    col += c_starcloud * band_mask * smoothstep(0.45, 0.88, cloud) * (1.0 - dark_lane * 0.68) * 0.55;

    // 2. LENTE GRAVITAZIONALE SUL CAMPO STELLARE VICINO AL CENTRO
    vec2 dir0 = rel / max(r, 0.001);
    float lens_pull = (5200.0 / max(r, 52.0)) * smoothstep(540.0, 48.0, r);
    vec2 lens = -dir0 * lens_pull;

    // 3. DEEP-FIELD: GALASSIE LONTANE + 4 PIANI STELLARI IN PARALLASSE REALE
    float far_vis = smoothstep(0.14, 0.42, z);
    col += distant_galaxies(u_camera * 0.06 + scr + lens * 0.55, 290.0, px) * far_vis;

    // Piano 1: Polvere di stelle remotissime
    col += star_layer(u_camera * 0.09 + scr + lens * 0.70,  78.0, 0.82, px, u_time, 0.75, false) * 0.34 * far_vis;
    // Piano 2: Stelle medie in profondità
    col += star_layer(u_camera * 0.22 + scr + lens * 0.82, 132.0, 0.88, px, u_time, 1.15, false) * 0.62 * far_vis;
    // Piano 3: Stelle luminose intermedie
    col += star_layer(u_camera * 0.48 + scr + lens * 0.94, 215.0, 0.92, px, u_time, 1.65, false) * 0.92;
    // Piano 4: Hero stars in primo piano con diffrazione ottica
    col += star_layer(canvas + lens,                       360.0, 0.955, px, u_time, 2.20, true) * 1.22;

    // 4. DISCO DI ACCRESCIMENTO 3D + STELLA GEMINI OTTICA
    col += accretion_field(rel, u_time);
    col += gemini_optics(rel, px, u_time);

    // 5. ACES FILMIC TONE MAPPING + VIGNETTA MORBIDA + DITHERING ANTI-BANDING
    col = aces(col);

    vec2 uv = v_coords - 0.5;
    col *= 1.0 - dot(uv, uv) * 0.34;

    // Dithering triangolare a 1/255: elimina le righe di banding nei viola scurissimi
    float dither = (hash21(scr + fract(u_time * 0.37)) + hash21(scr + 17.3 - fract(u_time * 0.23)) - 1.0) / 255.0;
    col = clamp(col + dither, 0.0, 1.0);

    gl_FragColor = vec4(col, 1.0);
}
