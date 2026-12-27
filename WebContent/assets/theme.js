(function() {
    var KEY = 'qmp_theme';
    function applyTheme(t) {
        if (!t) t = 'light';
        document.documentElement.setAttribute('data-theme', t);
        var sel = document.getElementById('themeSelect');
        if (sel) sel.value = t;
    }
    window.setAppTheme = function(t) {
        try { localStorage.setItem(KEY, t); } catch (e) {}
        applyTheme(t);
    };
    window.toggleDarkTheme = function() {
        var cur = document.documentElement.getAttribute('data-theme') || 'light';
        var next = (cur === 'dark' || cur === 'contrast-dark') ? 'light' : 'dark';
        window.setAppTheme(next);
    };
    document.addEventListener('DOMContentLoaded', function() {
        var saved = 'light';
        try { saved = localStorage.getItem(KEY) || 'light'; } catch (e) {}
        applyTheme(saved);
    });
})();
