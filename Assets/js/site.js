/* ============================================================
   RETAIL IT PORTAL - GLOBAL JS
   ============================================================ */
var RITP = (function ($) {

    // ── Sidebar toggle ─────────────────────────────────────────
    function initSidebar() {
        var $sidebar = $('.sidebar');
        var $main    = $('.main-content');
        var collapsed = localStorage.getItem('sidebarCollapsed') === 'true';

        if (collapsed) { $sidebar.addClass('collapsed'); $main.addClass('expanded'); }

        $('.sidebar-toggle').on('click', function () {
            $sidebar.toggleClass('collapsed');
            $main.toggleClass('expanded');
            localStorage.setItem('sidebarCollapsed', $sidebar.hasClass('collapsed'));
        });

        // mark active nav
        var path = window.location.pathname.toLowerCase();
        $('.sidebar a.nav-item').each(function () {
            var href = $(this).attr('href');
            if (href && path.indexOf(href.toLowerCase().split('/').pop().replace('.aspx','')) > -1)
                $(this).addClass('active');
        });
    }

    // ── Notification panel ─────────────────────────────────────
    function initNotifications() {
        $(document).on('click', '.notif-btn', function (e) {
            e.stopPropagation();
            $('.notif-panel').toggleClass('open');
        });
        $(document).on('click', function () {
            $('.notif-panel').removeClass('open');
        });
        // auto-refresh count every 60s
        setInterval(refreshNotifCount, 60000);
    }

    function refreshNotifCount() {
        $.getJSON('/api/notifications/count', function (d) {
            var $b = $('.notif-badge');
            if (d.count > 0) { $b.text(d.count).show(); }
            else { $b.hide(); }
        });
    }

    // ── Confirm delete ─────────────────────────────────────────
    function initConfirm() {
        $(document).on('click', '[data-confirm]', function (e) {
            var msg = $(this).data('confirm') || 'Are you sure?';
            if (!confirm(msg)) e.preventDefault();
        });
    }

    // ── Toasts ─────────────────────────────────────────────────
    function showToast(message, type) {
        type = type || 'success';
        var icons = { success:'check-circle', danger:'times-circle', warning:'exclamation-triangle', info:'info-circle' };
        var $t = $('<div class="toast align-items-center border-0 text-white bg-' + type + '" role="alert">' +
                   '<div class="d-flex"><div class="toast-body"><i class="fas fa-' + (icons[type]||'info') + ' me-2"></i>' +
                   message + '</div><button type="button" class="btn-close btn-close-white me-2 m-auto" data-bs-dismiss="toast"></button></div></div>');
        var $container = $('#toast-container');
        if (!$container.length) {
            $container = $('<div id="toast-container" class="toast-container position-fixed bottom-0 end-0 p-3" style="z-index:9999"></div>');
            $('body').append($container);
        }
        $container.append($t);
        var t = new bootstrap.Toast($t[0], { delay: 4000 });
        t.show();
        $t.on('hidden.bs.toast', function () { $t.remove(); });
    }

    // ── Date picker default ────────────────────────────────────
    function initDatePickers() {

        var today = new Date().toISOString().split('T')[0];

        $('input[type="date"]').attr('min', today);

    }
    // ── Inline search on tables ────────────────────────────────
    function initTableSearch() {
        $(document).on('input', '.table-search', function () {
            var val   = $(this).val().toLowerCase();
            var $tbl  = $($(this).data('target'));
            $tbl.find('tbody tr').each(function () {
                $(this).toggle($(this).text().toLowerCase().indexOf(val) > -1);
            });
        });
    }

    // ── Stage transition modal ─────────────────────────────────
    function initStageTransition() {
        $(document).on('click', '.btn-move-stage', function () {
            var stageId   = $(this).data('stage');
            var stageName = $(this).data('name');
            var $modal    = $('#stageModal');
            if ($modal.length) {
                $modal.find('#hdnToStage').val(stageId);
                $modal.find('#lblStageName').text(stageName);
                var modal = new bootstrap.Modal($modal[0]);
                modal.show();
            }
        });
    }

    // ── Hours logger ──────────────────────────────────────────
    function initHoursLog() {
        $(document).on('click', '.btn-log-hours', function () {
            var eid   = $(this).data('entity-id');
            var etype = $(this).data('entity-type');
            var $m    = $('#hoursModal');
            if ($m.length) {
                $m.find('#hdnLogEntityId').val(eid);
                $m.find('#hdnLogEntityType').val(etype);
                new bootstrap.Modal($m[0]).show();
            }
        });
    }

    // ── Public API ─────────────────────────────────────────────
    return {
        init: function () {
            initSidebar();
            initNotifications();
            initConfirm();
            initDatePickers();
            initTableSearch();
            initStageTransition();
            initHoursLog();
        },
        toast: showToast
    };

}(jQuery));

$(document).ready(function () { RITP.init(); });

// Read query string messages from redirect
$(function () {
    var params = new URLSearchParams(window.location.search);
    if (params.get('msg')) RITP.toast(decodeURIComponent(params.get('msg')), params.get('t') || 'success');
});
