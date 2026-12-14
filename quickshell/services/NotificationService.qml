pragma Singleton
import Quickshell
import Quickshell.Services.Notifications
import QtQuick
import ".."

// Native freedesktop notification server. Replaces swaync.
// Entries keep plain-field snapshots so UI delegates never dereference
// destroyed Notification QObjects.
Singleton {
    id: svc

    property bool dnd: false
    property var live: []       // active toast notifications, newest first
    property var history: []    // session history, newest first
    property int revision: 0
    property int unread: 0
    readonly property int maxHistory: 60

    readonly property int count: live.length
    readonly property int historyCount: history.length

    NotificationServer {
        id: server
        keepOnReload: true
        actionsSupported: true
        actionIconsSupported: false
        bodySupported: true
        bodyMarkupSupported: true
        imageSupported: true
        persistenceSupported: true

        onNotification: (n) => svc._add(n)
    }

    function _recalcUnread() {
        let u = 0;
        for (let i = 0; i < svc.history.length; i++) {
            if (!svc.history[i].read) u++;
        }
        svc.unread = u;
    }

    function _snapshot(n) {
        const src = n.actions || [];
        const acts = [];
        for (let i = 0; i < src.length; i++) {
            acts.push({ id: src[i].identifier || "", text: src[i].text || "" });
        }

        let prog = -1;
        try {
            if (n.hints && n.hints.value !== undefined) {
                const v = Number(n.hints.value);
                if (!isNaN(v)) prog = Math.max(0, Math.min(100, v));
            }
        } catch (e) {}

        let img = "";
        try { img = n.image || ""; } catch (e) {}

        return {
            id: n.id,
            app: n.appName || "",
            summary: n.summary || "",
            body: n.body || "",
            urgency: Number(n.urgency),
            actions: acts,
            progress: prog,
            image: img,
            time: Date.now(),
            read: false,
            alive: true,
            closed: false,
            notif: n
        };
    }

    function _add(n) {
        if (!n) return;
        try { n.tracked = true; } catch (e) {}

        const entry = _snapshot(n);

        try {
            n.closed.connect(function() {
                entry.closed = true;
                entry.alive = false;
                entry.notif = null;
                svc._removeLive(entry.id);
            });
        } catch (e) {}

        const nextLive = svc.live.filter(e => e.id !== entry.id);
        svc.live = [entry].concat(nextLive);

        const nextHist = svc.history.filter(e => e.id !== entry.id);
        svc.history = [entry].concat(nextHist).slice(0, svc.maxHistory);

        svc.revision++;
        if (svc.dnd) {
            entry.read = true;
        }
        svc._recalcUnread();
    }

    function _removeLive(id) {
        const filtered = svc.live.filter(e => e.id !== id);
        if (filtered.length !== svc.live.length) {
            svc.live = filtered;
            svc.revision++;
        }
    }

    function _safeDismiss(entry) {
        if (!entry) return;
        const canDismiss = entry.alive && !entry.closed && entry.notif !== null && entry.notif !== undefined;
        const n = entry.notif;
        entry.alive = false;
        entry.closed = true;
        entry.notif = null;
        if (canDismiss && n) {
            try { n.tracked = false; } catch (e) {}
            try { n.dismiss(); } catch (e) {}
        }
    }

    function _dropLive(entry) {
        if (!entry) return;
        _removeLive(entry.id);
        _safeDismiss(entry);
    }

    function dismiss(entry) {
        _dropLive(entry);
    }

    function dismissAll() {
        const items = svc.live.slice();
        svc.live = [];
        svc.revision++;
        for (let i = 0; i < items.length; i++) {
            _safeDismiss(items[i]);
        }
    }

    function removeHistory(entry) {
        if (!entry) return;
        _dropLive(entry);
        const filtered = svc.history.filter(e => e.id !== entry.id);
        if (filtered.length !== svc.history.length) {
            svc.history = filtered;
            svc.revision++;
            svc._recalcUnread();
        }
    }

    function markRead(entry) {
        if (!entry || entry.read) return;
        entry.read = true;
        svc.history = svc.history.slice();
        svc.revision++;
        svc._recalcUnread();
    }

    function clearHistory() {
        dismissAll();
        svc.history = [];
        svc.unread = 0;
        svc.revision++;
    }

    function markAllRead() {
        const h = svc.history.slice();
        for (let i = 0; i < h.length; i++) h[i].read = true;
        svc.history = h;
        svc.unread = 0;
        svc.revision++;
    }

    function invoke(entry, act) {
        if (!entry || !act) return;
        const n = entry.notif;
        if (n) {
            try {
                const list = n.actions || [];
                for (let i = 0; i < list.length; i++) {
                    if ((list[i].identifier || "") === act.id) {
                        list[i].invoke();
                        break;
                    }
                }
            } catch (e) {}
        }
        markRead(entry);
        _dropLive(entry);
    }

    function toggleDnd() { svc.dnd = !svc.dnd; }

    function urgencyOf(entry) {
        return (entry && entry.urgency !== undefined) ? Number(entry.urgency) : 1;
    }

    function isCritical(entry) {
        return urgencyOf(entry) === 2;
    }

    function glyph(entry) {
        const app = ((entry && entry.app) || "").toLowerCase();
        if (app.indexOf("spotify") !== -1) return "󰓇";
        if (app.indexOf("discord") !== -1) return "󰙯";
        if (app.indexOf("telegram") !== -1) return "󰙯";
        if (app.indexOf("mail") !== -1 || app.indexOf("thunderbird") !== -1) return "󰇮";
        if (app.indexOf("steam") !== -1) return "󰓓";
        return "󰂚";
    }
}
