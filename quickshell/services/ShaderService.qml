pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick
import ".."

Singleton {
    id: shd

    readonly property string shaderPath: Quickshell.env("HOME") + "/.config/driftwm/bg.glsl"
    readonly property string origPath: Quickshell.env("HOME") + "/.config/driftwm/bg.glsl.orig"

    property bool busy: false

    Timer {
        id: applyDebounce
        interval: 180
        repeat: false
        onTriggered: shd._runApply()
    }

    function scheduleApply() {
        applyDebounce.restart();
    }

    function _presetCode(name) {
        if (name === "nebula-calm") return 1;
        if (name === "starfield-minimal") return 2;
        if (name === "pure-void") return 3;
        return 0; // deep-space
    }

    function _runApply() {
        const preset = _presetCode(Config.shaderPreset);
        const eco = Config.shaderEco ? 1 : 0;
        const speed = Number(Config.shaderSpeed || 1.0).toFixed(3);
        const intensity = Number(Config.shaderStarIntensity || 1.0).toFixed(3);
        const density = Number(Config.shaderStarDensity || 1.0).toFixed(3);

        const py = [
            "import pathlib, re, shutil, subprocess, sys",
            "shader = pathlib.Path(sys.argv[1])",
            "orig = pathlib.Path(sys.argv[2])",
            "preset, eco = int(sys.argv[3]), int(sys.argv[4])",
            "speed, intensity, density = float(sys.argv[5]), float(sys.argv[6]), float(sys.argv[7])",
            "if not shader.exists(): sys.exit(0)",
            "if not orig.exists(): shutil.copy2(shader, orig)",
            "src = orig.read_text(encoding='utf-8')",
            "defines = f'''#define SHADER_PRESET {preset}\\n#define SHADER_ECO {eco}\\n#define SHADER_SPEED {speed:.3f}\\n#define SHADER_INTENSITY {intensity:.3f}\\n#define SHADER_DENSITY {density:.3f}\\n'''",
            "src = src.replace('precision highp float;\\n', 'precision highp float;\\n' + defines, 1)",
            "src = src.replace('float threshold_eff = threshold;', '')",
            "src = src.replace('if (rnd < threshold) return vec3(0.0);', 'float th_eff = clamp(1.0 - (1.0 - threshold) * SHADER_DENSITY, 0.45, 0.995); if (rnd < th_eff) return vec3(0.0);')",
            "src = src.replace('(rnd - threshold) / (1.0 - threshold)', '(rnd - th_eff) / max(0.001, 1.0 - th_eff)')",
            "parts = src.split('void main() {', 1)",
            "if len(parts) == 2:",
            "    head, body = parts",
            "    head = head.replace('u_time', '(SHADER_ECO == 1 ? 0.0 : (u_time * SHADER_SPEED))')",
            "    body = body.replace('u_time', '(SHADER_ECO == 1 ? 0.0 : (u_time * SHADER_SPEED))')",
            "    body = body.replace('col += accretion_field(rel, (SHADER_ECO == 1 ? 0.0 : (u_time * SHADER_SPEED)));', 'if (SHADER_PRESET == 0) col += accretion_field(rel, (SHADER_ECO == 1 ? 0.0 : (u_time * SHADER_SPEED))) * SHADER_INTENSITY; else if (SHADER_PRESET == 1) col += accretion_field(rel, (SHADER_ECO == 1 ? 0.0 : (u_time * SHADER_SPEED))) * 0.14 * SHADER_INTENSITY;')",
            "    body = body.replace('col += gemini_optics(rel, px, (SHADER_ECO == 1 ? 0.0 : (u_time * SHADER_SPEED)));', 'if (SHADER_PRESET == 0) col += gemini_optics(rel, px, (SHADER_ECO == 1 ? 0.0 : (u_time * SHADER_SPEED))) * SHADER_INTENSITY; else if (SHADER_PRESET == 1) col += gemini_optics(rel, px, (SHADER_ECO == 1 ? 0.0 : (u_time * SHADER_SPEED))) * 0.16 * SHADER_INTENSITY;')",
            "    body = body.replace('col += star_layer(', 'if (SHADER_PRESET != 3) col += SHADER_INTENSITY * star_layer(')",
            "    body = body.replace('col += distant_galaxies(', 'if (SHADER_PRESET == 0 || SHADER_PRESET == 1) col += SHADER_INTENSITY * distant_galaxies(')",
            "    src = head + 'void main() {' + body",
            "shader.write_text(src, encoding='utf-8')",
            "subprocess.run(['driftwm', 'msg', 'action', 'reload-config'], check=False)"
        ].join("\n");

        Quickshell.execDetached([
            "python3", "-c", py,
            shaderPath, origPath,
            String(preset), String(eco),
            speed, intensity, density
        ]);
    }

    function restoreOriginal() {
        Config.shaderPreset = "deep-space";
        Config.shaderEco = false;
        Config.shaderSpeed = 1.0;
        Config.shaderStarIntensity = 1.0;
        Config.shaderStarDensity = 1.0;
        Config.save();

        const py = [
            "import pathlib, shutil, subprocess, sys",
            "shader = pathlib.Path(sys.argv[1])",
            "orig = pathlib.Path(sys.argv[2])",
            "if orig.exists(): shutil.copy2(orig, shader)",
            "subprocess.run(['driftwm', 'msg', 'action', 'reload-config'], check=False)"
        ].join("\n");

        Quickshell.execDetached(["python3", "-c", py, shaderPath, origPath]);
    }
}
