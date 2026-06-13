(function () {

    function getSystemTheme() {
        if (window.matchMedia &&
            window.matchMedia("(prefers-color-scheme: dark)").matches) {
            return "dark";
        }

        return "light";
    }

    window.applyTheme = function (theme) {
        var selectedTheme = theme || localStorage.getItem("SIMSTheme") || "Light";
        var appliedTheme = selectedTheme;

        if (selectedTheme === "System") {
            appliedTheme = getSystemTheme();
        }
        else {
            appliedTheme = selectedTheme.toLowerCase();
        }

        document.body.setAttribute("data-theme", appliedTheme);

        var ddl = document.querySelector("[data-theme-dropdown='true']");

        if (ddl) {
            ddl.value = selectedTheme;
        }
    };

    window.saveThemeFromDropdown = function () {
        var ddl = document.querySelector("[data-theme-dropdown='true']");

        if (!ddl) {
            return true;
        }

        localStorage.setItem("SIMSTheme", ddl.value);
        applyTheme(ddl.value);

        return true;
    };

    document.addEventListener("DOMContentLoaded", function () {
        applyTheme();

        if (window.matchMedia) {
            var systemTheme = window.matchMedia("(prefers-color-scheme: dark)");

            if (systemTheme.addEventListener) {
                systemTheme.addEventListener("change", function () {
                    if ((localStorage.getItem("SIMSTheme") || "Light") === "System") {
                        applyTheme("System");
                    }
                });
            }
        }
    });

})();