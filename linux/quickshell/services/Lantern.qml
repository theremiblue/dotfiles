pragma Singleton

import Quickshell
import Quickshell.Io
import QtQml

Singleton {
    id: root

    property bool visible: false

    readonly property var apps: {
        const parsed = [];

        for (const entry of DesktopEntries.applications.values) {
            if (!entry || entry.noDisplay) {
                continue;
            }

            const name = cleanText(entry.name);
            if (name.length === 0) {
                continue;
            }

            const iconName = cleanText(entry.icon);
            parsed.push({
                entry: entry,
                id: cleanText(entry.id),
                name: name,
                generic: cleanText(entry.genericName),
                comment: cleanText(entry.comment),
                iconName: iconName,
                iconSource: iconName.length > 0 ? Quickshell.iconPath(iconName, true) : ""
            });
        }

        return parsed;
    }

    function cleanText(value) {
        return String(value || "").trim();
    }

    function appSubtext(app) {
        return app.generic.length > 0 ? app.generic : app.comment;
    }

    function appKey(value) {
        return cleanText(value)
            .toLowerCase()
            .replace(/\.desktop$/, "")
            .replace(/[^a-z0-9]+/g, "");
    }

    function appIconSourceForHints(hints) {
        const keys = [];

        for (const hint of hints || []) {
            const key = appKey(hint);

            if (key.length > 0 && !keys.includes(key)) {
                keys.push(key);
            }
        }

        if (keys.length === 0) {
            return "";
        }

        for (const app of apps) {
            if (app.iconSource.length === 0) {
                continue;
            }

            const appKeys = [appKey(app.name), appKey(app.iconName), appKey(app.id)];

            for (const key of keys) {
                if (appKeys.includes(key)) {
                    return app.iconSource;
                }
            }
        }

        for (const app of apps) {
            if (app.iconSource.length === 0) {
                continue;
            }

            const nameKey = appKey(app.name);

            for (const key of keys) {
                if (nameKey.length > 0 && nameKey.includes(key)) {
                    return app.iconSource;
                }
            }
        }

        return "";
    }

    function score(app, query) {
        const normalized = query.trim().toLowerCase();
        if (normalized.length === 0) {
            return 1;
        }

        const name = app.name.toLowerCase();
        const generic = app.generic.toLowerCase();
        const comment = app.comment.toLowerCase();

        if (name === normalized) {
            return 1000;
        }

        if (name.startsWith(normalized)) {
            return 800 - name.length;
        }

        if (name.includes(normalized)) {
            return 600 - name.indexOf(normalized);
        }

        if (generic.includes(normalized)) {
            return 400 - generic.indexOf(normalized);
        }

        if (comment.includes(normalized)) {
            return 200 - comment.indexOf(normalized);
        }

        return 0;
    }

    function search(query) {
        const matches = [];

        for (const app of apps) {
            const appScore = score(app, query);
            if (appScore <= 0) {
                continue;
            }

            matches.push({
                entry: app.entry,
                name: app.name,
                iconSource: app.iconSource,
                subtext: appSubtext(app),
                score: appScore
            });
        }

        matches.sort((left, right) => {
            if (left.score !== right.score) {
                return right.score - left.score;
            }

            return left.name.localeCompare(right.name);
        });

        return matches.slice(0, 10);
    }

    function show() {
        visible = true;
    }

    function hide() {
        visible = false;
    }

    function toggle() {
        visible = !visible;
    }

    function launch(app) {
        if (!app || !app.entry) {
            return;
        }

        hide();
        app.entry.execute();
    }

    IpcHandler {
        target: "lantern"

        function reveal() {
            root.show();
        }

        function dismiss() {
            root.hide();
        }

        function toggle() {
            root.toggle();
        }

        function refresh() {
        }
    }
}
