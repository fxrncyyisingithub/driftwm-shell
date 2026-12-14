pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick
import ".."

// Zero-key weather: wttr.in geolocates by public IP and returns JSON.
// Failures keep the last good reading instead of blanking the UI.
Singleton {
    id: weather

    property bool loading: false
    property bool available: false
    property string error: ""
    property int lastUpdate: 0

    property string location: ""
    property string region: ""
    property string country: ""
    property int temp: 0
    property int feelsLike: 0
    property int humidity: 0
    property int windKmph: 0
    property string windDir: ""
    property int uvIndex: 0
    property int visibility: 0
    property string description: ""
    property string conditionKey: "wClear"
    property string icon: "󰖐"
    property int code: 0
    property int todayMax: 0
    property int todayMin: 0
    property string sunrise: ""
    property string sunset: ""
    property var hourly: []
    property var daily: []

    function refresh() {
        if (!Config.weatherEnabled || loading) return;
        loading = true;
        error = "";
        fetchProc.running = true;
    }

    function conditionFor(code, desc) {
        const c = Number(code);
        if (c === 113) return { key: "wClear", glyph: "󰖙" };
        if (c === 116) return { key: "wPartly", glyph: "󰖕" };
        if (c === 119 || c === 122) return { key: "wCloudy", glyph: "󰖐" };
        if (c === 143 || c === 248 || c === 260) return { key: "wFog", glyph: "󰖑" };
        if (c === 200 || (c >= 386 && c <= 395)) return { key: "wThunder", glyph: "󰖓" };
        if ((c >= 227 && c <= 230) || (c >= 323 && c <= 338) || (c >= 368 && c <= 377) || c === 179) {
            return { key: "wSnow", glyph: "󰖘" };
        }
        if (c === 176 || (c >= 293 && c <= 314) || (c >= 353 && c <= 365)) {
            return { key: "wRain", glyph: "󰖗" };
        }
        if ((c >= 263 && c <= 284) || c === 185) return { key: "wDrizzle", glyph: "󰖗" };
        const d = (desc || "").toLowerCase();
        if (d.indexOf("thunder") !== -1) return { key: "wThunder", glyph: "󰖓" };
        if (d.indexOf("snow") !== -1 || d.indexOf("sleet") !== -1) return { key: "wSnow", glyph: "󰖘" };
        if (d.indexOf("rain") !== -1 || d.indexOf("shower") !== -1) return { key: "wRain", glyph: "󰖗" };
        if (d.indexOf("fog") !== -1 || d.indexOf("mist") !== -1) return { key: "wFog", glyph: "󰖑" };
        if (d.indexOf("cloud") !== -1 || d.indexOf("overcast") !== -1) return { key: "wCloudy", glyph: "󰖐" };
        return { key: "wClear", glyph: "󰖙" };
    }

    function _num(v, fb) {
        const n = Number(v);
        return isFinite(n) ? n : fb;
    }

    function apply(raw) {
        let j = null;
        try { j = JSON.parse(raw); } catch (e) { error = "parse"; return; }
        if (!j || !j.current_condition || j.current_condition.length === 0) {
            error = "empty";
            return;
        }

        const cur = j.current_condition[0];
        const area = (j.nearest_area && j.nearest_area[0]) ? j.nearest_area[0] : null;
        const today = (j.weather && j.weather[0]) ? j.weather[0] : null;

        if (area) {
            location = (area.areaName && area.areaName[0]) ? area.areaName[0].value : "";
            region = (area.region && area.region[0]) ? area.region[0].value : "";
            country = (area.country && area.country[0]) ? area.country[0].value : "";
        }

        temp = _num(cur.temp_C, temp);
        feelsLike = _num(cur.FeelsLikeC, feelsLike);
        humidity = _num(cur.humidity, humidity);
        windKmph = _num(cur.windspeedKmph, windKmph);
        windDir = cur.winddir16Point || "";
        uvIndex = _num(cur.uvIndex, uvIndex);
        visibility = _num(cur.visibility, visibility);
        code = _num(cur.weatherCode, code);
        description = (cur.weatherDesc && cur.weatherDesc[0]) ? cur.weatherDesc[0].value : "";
        const cond = conditionFor(code, description);
        conditionKey = cond.key;
        icon = cond.glyph;

        if (today) {
            todayMax = _num(today.maxtempC, todayMax);
            todayMin = _num(today.mintempC, todayMin);
            if (today.astronomy && today.astronomy[0]) {
                sunrise = today.astronomy[0].sunrise || "";
                sunset = today.astronomy[0].sunset || "";
            }
            const hrs = [];
            const src = today.hourly || [];
            for (let i = 0; i < src.length; i++) {
                const h = src[i];
                const hc = conditionFor(_num(h.weatherCode, 0), (h.weatherDesc && h.weatherDesc[0]) ? h.weatherDesc[0].value : "");
                hrs.push({
                    time: h.time || "",
                    temp: _num(h.tempC, 0),
                    chanceOfRain: _num(h.chanceofrain, 0),
                    icon: hc.glyph,
                    key: hc.key
                });
            }
            hourly = hrs;
        }

        const days = [];
        const srcDays = j.weather || [];
        for (let i = 0; i < srcDays.length && i < 3; i++) {
            const d = srcDays[i];
            let wc = 0;
            if (d.hourly && d.hourly.length > 4 && d.hourly[4]) wc = _num(d.hourly[4].weatherCode, 0);
            const hc = conditionFor(wc, "");
            days.push({
                date: d.date || "",
                max: _num(d.maxtempC, 0),
                min: _num(d.mintempC, 0),
                icon: hc.glyph,
                key: hc.key
            });
        }
        daily = days;

        available = true;
        lastUpdate = Date.now();
        error = "";
    }

    Connections {
        target: I18n
        function onLangChanged() { weather.refresh(); }
    }

    Component.onCompleted: if (Config.weatherEnabled) refresh()

    Process {
        id: fetchProc
        command: ["curl", "-fsS", "--max-time", "12",
            "https://wttr.in/?format=j1&lang=" + I18n.lang]

        stdout: StdioCollector {
            onStreamFinished: {
                weather.apply(text);
                weather.loading = false;
            }
        }

        onExited: {
            weather.loading = false;
            if (!weather.available) weather.error = "unreachable";
        }
    }

    Timer {
        interval: Math.max(5, Config.weatherRefreshMinutes || 15) * 60000
        running: Config.weatherEnabled
        repeat: true
        onTriggered: weather.refresh()
    }
}
