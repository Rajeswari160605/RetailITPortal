<%@ Page Title="Edit Change Request" Language="C#" MasterPageFile="~/Site.master" AutoEventWireup="true" CodeFile="EditCR.aspx.cs" Inherits="Projects_EditCR" %>
<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
<div class="page-header d-flex justify-content-between align-items-center">
    <div>
        <h4 class="mb-0"><i class="bi bi-pencil-square me-2"></i>Edit Change Request</h4>
        <nav aria-label="breadcrumb"><ol class="breadcrumb mb-0 small">
            <li class="breadcrumb-item"><a href="~/Dashboard/Dashboard.aspx" runat="server">Dashboard</a></li>
            <li class="breadcrumb-item"><a href="~/Projects/ChangeRequestList.aspx" runat="server">Change Requests</a></li>
            <li class="breadcrumb-item active">Edit</li>
        </ol></nav>
    </div>
</div>

<asp:Label ID="lblMessage" runat="server" Visible="false" CssClass="alert d-block mb-3"></asp:Label>
<asp:HiddenField ID="hfCRID" runat="server" />
<asp:HiddenField ID="hfApplicationSummary" runat="server" />

<div class="row">
    <div class="col-md-8">
        <div class="card mb-4">
            <div class="card-header"><h6 class="mb-0">CR Details</h6></div>
            <div class="card-body">
                <div class="row g-3">
                    <div class="col-md-12">
                        <label class="form-label">Title <span class="text-danger">*</span></label>
                        <asp:TextBox ID="txtTitle" runat="server" CssClass="form-control" MaxLength="200" />
                        <asp:RequiredFieldValidator runat="server" ControlToValidate="txtTitle"
                            ErrorMessage="Title is required." CssClass="text-danger small" Display="Dynamic" />
                    </div>
                    <div class="col-md-12">
                        <label class="form-label">Description</label>
                        <asp:TextBox ID="txtDescription" runat="server" CssClass="form-control" TextMode="MultiLine" Rows="4" />
                    </div>
                    <div class="col-md-6">
                        <label class="form-label">Department <span class="text-danger">*</span></label>
                        <asp:DropDownList ID="ddlDepartment" runat="server" CssClass="form-select" />
                    </div>
                    <div class="col-md-6">
                        <label class="form-label">Priority <span class="text-danger">*</span></label>
                        <asp:DropDownList ID="ddlPriority" runat="server" CssClass="form-select">
                            <asp:ListItem Value="Low">Low</asp:ListItem>
                            <asp:ListItem Value="Medium">Medium</asp:ListItem>
                            <asp:ListItem Value="High">High</asp:ListItem>
                            <asp:ListItem Value="Critical">Critical</asp:ListItem>
                        </asp:DropDownList>
                    </div>
                    <div class="col-md-6">
                        <label class="form-label">Assigned To</label>
                        <asp:DropDownList ID="ddlAssignedTo" runat="server" CssClass="form-select" />
                    </div>
                    <div class="col-md-6">
                        <label class="form-label">Project</label>
                        <asp:DropDownList ID="ddlProject" runat="server" CssClass="form-select" />
                    </div>
                    <div class="col-md-6">
                        <label class="form-label">Requested By</label>
                        <asp:TextBox ID="txtRequestedBy" runat="server" CssClass="form-control" MaxLength="100" />
                    </div>
                    <div class="col-md-6">
                        <label class="form-label">Due Date</label>
                        <asp:TextBox ID="txtDueDate" runat="server" CssClass="form-control" TextMode="Date" />
                    </div>
                    <div class="col-md-6">
                        <label class="form-label">Estimated Hours</label>
                        <asp:TextBox ID="txtEstHours" runat="server" CssClass="form-control" TextMode="Number" />
                    </div>
                    <div class="col-md-12">
                        <label class="form-label">Notes / Remarks</label>
                        <asp:TextBox ID="txtNotes" runat="server" CssClass="form-control" TextMode="MultiLine" Rows="3" />
                    </div>
                </div>
            </div>
        </div>
    </div>
    <div class="col-md-4">
        <div class="card">
            <div class="card-header"><h6 class="mb-0">CR Info</h6></div>
            <div class="card-body">
                <dl class="row small mb-0">
                    <dt class="col-sm-5 text-muted">CR Number</dt>
                    <dd class="col-sm-7"><asp:Label ID="lblCRNumber" runat="server"></asp:Label></dd>
                    <dt class="col-sm-5 text-muted">Current Stage</dt>
                    <dd class="col-sm-7"><asp:Label ID="lblStage" runat="server"></asp:Label></dd>
                    <dt class="col-sm-5 text-muted">Created By</dt>
                    <dd class="col-sm-7"><asp:Label ID="lblCreatedBy" runat="server"></asp:Label></dd>
                    <dt class="col-sm-5 text-muted">Created On</dt>
                    <dd class="col-sm-7"><asp:Label ID="lblCreatedDate" runat="server"></asp:Label></dd>
                </dl>
            </div>
        </div>
    </div>
</div>

                    <!-- APPLICATION DETAILS -->

                <div class="form-section">

                    <div class="form-section-title">
                        Application Details
                    </div>

                    <div class="row g-3">

                        <!-- LEFT -->

                        <div class="col-md-6">

                            <label>
                                Application Name
                                <span class="required">*</span>
                            </label>

                            <asp:ListBox
                                ID="lstApplications"
                                runat="server"
                                SelectionMode="Multiple"
                                CssClass="form-select select2-multiple">
                            </asp:ListBox>

                            <asp:RequiredFieldValidator
                                ID="rfvApplications"
                                runat="server"
                                ControlToValidate="lstApplications"
                                ErrorMessage="Please select at least one application."
                                CssClass="text-danger"
                                Display="Dynamic">
                            </asp:RequiredFieldValidator>

                        </div>

                        <!-- RIGHT -->

                        <div class="col-md-6">

                            <label>Application Type</label>

                            <asp:DropDownList
                                ID="ddlAppType"
                                runat="server"
                                CssClass="form-select">

                                <asp:ListItem Value="">-- Select --</asp:ListItem>
                                <asp:ListItem>Oracle</asp:ListItem>
                                <asp:ListItem>.NET Web</asp:ListItem>
                                <asp:ListItem>.NET Windows</asp:ListItem>
                                <asp:ListItem>Android</asp:ListItem>
                                <asp:ListItem>Flutter</asp:ListItem>
                                <asp:ListItem>Other</asp:ListItem>

                            </asp:DropDownList>

                        </div>

                    </div>

                    <div class="row g-3 mt-2">

                        <!-- LEFT -->



                        <div class="col-md-6">

                        <label>Module</label>

<div style="display:none;">

    <asp:ListBox
        ID="lstModules"
        runat="server"
        SelectionMode="Multiple"
        CssClass="form-control"
        Height="150px">
    </asp:ListBox>

</div>

<div id="moduleCheckboxes"
     class="border rounded p-2"
     style="min-height:150px;">
</div>

                            <br />

                            <label>Sub Module</label>

<div style="display:none;">

    <asp:ListBox
        ID="lstSubModules"
        runat="server"
        SelectionMode="Multiple"
        CssClass="form-control"
        Height="150px">
    </asp:ListBox>

</div>

<div id="subModuleCheckboxes"
     class="border rounded p-2"
     style="min-height:150px;">
</div>
                        </div>

                        <!-- RIGHT -->

                        <div class="col-md-6">

                            <label>Hosted Server</label>

                            <asp:TextBox
                                ID="txtHostedServer"
                                runat="server"
                                CssClass="form-control"
                                ReadOnly="true">
                            </asp:TextBox>

                            <br />

                            <label>Database Server</label>

                            <asp:TextBox
                                ID="txtDatabaseServer"
                                runat="server"
                                CssClass="form-control"
                                ReadOnly="true">
                            </asp:TextBox>

                            <br />

                            <label>Schema Name</label>

                            <asp:TextBox
                                ID="txtSchemaName"
                                runat="server"
                                CssClass="form-control"
                                ReadOnly="true">
                            </asp:TextBox>

                        </div>

                    </div>

                </div>

                <hr />

<div class="mt-3 text-center">

    <button type="button"
            id="btnAddSummary"
            class="btn btn-success">
        <i class="fas fa-plus"></i> Add To Summary
    </button>

</div>

<br />

<div class="card">

    <div class="card-header">

        <strong>Application Details Summary</strong>

    </div>

    <div class="card-body p-0">

        <table id="tblSummary"
               class="table table-bordered table-hover mb-0">

            <thead class="table-light">

                <tr>

                    <th>Application</th>

                    <th>Module</th>

                    <th>Sub Module</th>

                    <th>Hosted Server</th>

                    <th>Database Server</th>

                    <th>Schema</th>

                    <th width="80">Action</th>

                </tr>

            </thead>

            <tbody>

            </tbody>

        </table>

    </div>

</div>

<div class="d-flex gap-2 mt-2">
    <asp:Button ID="btnSave" runat="server" Text="Save Changes" CssClass="btn btn-primary" OnClick="btnSave_Click" />
    <asp:HyperLink ID="lnkCancel" runat="server" CssClass="btn btn-outline-secondary">Cancel</asp:HyperLink>
</div>
</asp:Content>

                <asp:Content
    ID="Content3"
    ContentPlaceHolderID="Scripts"
    runat="server">


<script>

    $(function () {

        // ==========================
        // SELECT2
        // ==========================
        $('.select2').select2({
            theme: 'bootstrap-5',
            width: '100%'
        });

        $('.select2-multiple').select2({
            theme: 'bootstrap-5',
            width: '100%'
        });

        // ==========================
        // APPLICATION -> MODULE
        // ==========================
        $('#<%= lstApplications.ClientID %>').change(function () {

            var selectedApps = $(this).val();

            var moduleList = $('#<%= lstModules.ClientID %>');
    var subModuleList = $('#<%= lstSubModules.ClientID %>');

    var moduleCheckboxes = $("#moduleCheckboxes");
    var subModuleCheckboxes = $("#subModuleCheckboxes");

    // Clear old data
    moduleList.empty();
    subModuleList.empty();

    moduleCheckboxes.empty();
    subModuleCheckboxes.empty();

    $('#<%= txtHostedServer.ClientID %>').val('');
    $('#<%= txtDatabaseServer.ClientID %>').val('');
    $('#<%= txtSchemaName.ClientID %>').val('');

    if (!selectedApps || selectedApps.length == 0)
        return;

    $.ajax({

        url: '../api/ApplicationMasterHandler.ashx',

        type: 'GET',

        dataType: 'json',

        data: {
            action: 'modules',
            applications: selectedApps.join(',')
        },

        success: function (data) {

            $.each(data, function (i, item) {

                // Old ListBox (temporary)
                moduleList.append(
                    $('<option></option>')
                        .val(item)
                        .text(item)
                );

                // New Checkbox
                moduleCheckboxes.append(

                    '<div class="form-check">' +

                    '<input class="form-check-input moduleCheck" ' +
                    'type="checkbox" value="' + item + '" id="mod_' + i + '">' +

                    '<label class="form-check-label" for="mod_' + i + '">' +
                    item +
                    '</label>' +

                    '</div>'

                );

            });

            moduleCheckboxes.show();

        },

        error: function (xhr) {

            console.log(xhr.responseText);

            alert(xhr.responseText);

        }

    });

});

        // ==========================
        // MODULE CHECKBOX -> SUB MODULE
        // ==========================

        $(document).on('change', '.moduleCheck', function () {

            var applications = $('#<%= lstApplications.ClientID %>').val();

    var modules = [];

    $('.moduleCheck:checked').each(function () {
        modules.push($(this).val());
    });

    var subModuleList = $('#<%= lstSubModules.ClientID %>');

    subModuleList.empty();

    $('#<%= txtHostedServer.ClientID %>').val('');
    $('#<%= txtDatabaseServer.ClientID %>').val('');
    $('#<%= txtSchemaName.ClientID %>').val('');

    if (!applications || modules.length == 0)
        return;

    $.ajax({

        url: '../api/ApplicationMasterHandler.ashx',

        type: 'GET',

        dataType: 'json',

        data: {

            action: 'submodules',

            applications: applications.join(','),

            modules: modules.join(',')

        },

        success: function (data) {

            var subModuleCheckboxes = $("#subModuleCheckboxes");

            subModuleCheckboxes.empty();

            $.each(data, function (i, item) {

                // Keep old ListBox (temporary)
                subModuleList.append(
                    $('<option></option>')
                        .val(item)
                        .text(item)
                );

                // New Checkbox UI
                subModuleCheckboxes.append(

                    '<div class="form-check">' +

                    '<input class="form-check-input subModuleCheck" ' +
                    'type="checkbox" value="' + item + '" id="sub_' + i + '">' +

                    '<label class="form-check-label" for="sub_' + i + '">' +
                    item +
                    '</label>' +

                    '</div>'

                );

            });

            subModuleCheckboxes.show();

        },

        error: function () {

            alert('Unable to load Sub Modules.');

        }

    });

});
        // ==========================
        // SUB MODULE CHECKBOX -> DETAILS
        // ==========================

        $(document).on('change', '.subModuleCheck', function () {

            var modules = [];
            var submodules = [];

            // Selected Modules
            $('.moduleCheck:checked').each(function () {
                modules.push($(this).val());
            });

            // Selected Sub Modules
            $('.subModuleCheck:checked').each(function () {
                submodules.push($(this).val());
            });

            $('#<%= txtHostedServer.ClientID %>').val('');
    $('#<%= txtDatabaseServer.ClientID %>').val('');
    $('#<%= txtSchemaName.ClientID %>').val('');

    if (modules.length == 0 || submodules.length == 0)
        return;

    $.ajax({

        url: '../api/ApplicationMasterHandler.ashx',

        type: 'GET',

        dataType: 'json',

        data: {

            action: 'details',

            application: $('#<%= lstApplications.ClientID %>').val().join(","),

            module: modules.join(','),

            submodule: submodules.join(',')

        },

        success: function (data) {

            if (!data)
                return;

            $('#<%= txtHostedServer.ClientID %>').val(data.HostedServer || '');
            $('#<%= txtDatabaseServer.ClientID %>').val(data.DatabaseServer || '');
            $('#<%= txtSchemaName.ClientID %>').val(data.SchemaName || '');

        },

        error: function (xhr) {

            console.log(xhr.responseText);

            alert('Unable to load Server Details.');

        }

    });

        });  // closes lstSubModules change
        // ==========================
        // ADD TO SUMMARY
        // ==========================

        $("#btnAddSummary").click(function () {

            var applications = $('#<%= lstApplications.ClientID %>').val() || [];

    var modules = [];
    $(".moduleCheck:checked").each(function () {
        modules.push($(this).val());
    });

    var subModules = [];
    $(".subModuleCheck:checked").each(function () {
        subModules.push($(this).val());
    });

    if (applications.length == 0) {
        alert("Select at least one Application.");
        return;
    }

    if (modules.length == 0) {
        alert("Select at least one Module.");
        return;
    }

    if (subModules.length == 0) {
        alert("Select at least one Sub Module.");
        return;
    }

    $.ajax({

        url: "../api/ApplicationMasterHandler.ashx",

        type: "GET",

        dataType: "json",

        data: {

            action: "summary",

            applications: applications.join(","),

            modules: modules.join(","),

            submodules: subModules.join(",")

        },

        success: function (data) {

            var tbody = $("#tblSummary tbody");

            $.each(data, function (i, row) {

                var exists = false;

                $("#tblSummary tbody tr").each(function () {

                    var cols = $(this).find("td");

                    if (
                        $(cols[0]).text() == row.Application &&
                        $(cols[1]).text() == row.Module &&
                        $(cols[2]).text() == row.SubModule
                    ) {
                        exists = true;
                        return false;
                    }

                });

                if (!exists) {

                    tbody.append(

                        "<tr>" +

                        "<td>" + row.Application + "</td>" +

                        "<td>" + row.Module + "</td>" +

                        "<td>" + row.SubModule + "</td>" +

                        "<td>" + row.HostedServer + "</td>" +

                        "<td>" + row.DatabaseServer + "</td>" +

                        "<td>" + row.SchemaName + "</td>" +

                        "<td><button type='button' class='btn btn-danger btn-sm btnDelete'>Delete</button></td>" +

                        "</tr>"

                    );

                }

            });

            UpdateSummaryJson();

        },

        error: function (xhr) {

            console.log(xhr.responseText);

            alert("Unable to load Summary.");

        }

    });

        });


        function LoadSummaryFromHidden() {

            var json = $('#<%= hfApplicationSummary.ClientID %>').val();

            if (!json)
                return;

            var rows = JSON.parse(json);

            var tbody = $("#tblSummary tbody");

            tbody.empty();

            $.each(rows, function (i, row) {

                tbody.append(

                    "<tr>" +

                    "<td>" + row.Application + "</td>" +

                    "<td>" + row.Module + "</td>" +

                    "<td>" + row.SubModule + "</td>" +

                    "<td>" + row.HostedServer + "</td>" +

                    "<td>" + row.DatabaseServer + "</td>" +

                    "<td>" + row.SchemaName + "</td>" +

                    "<td><button type='button' class='btn btn-danger btn-sm btnDelete'>Delete</button></td>" +

                    "</tr>"
                );
            });
        }

        // ==========================
        // SAVE SUMMARY TO HIDDEN FIELD
        // ==========================

        function UpdateSummaryJson() {

            var rows = [];

            $("#tblSummary tbody tr").each(function () {

                var cols = $(this).find("td");

                rows.push({

                    Application: $(cols[0]).text(),

                    Module: $(cols[1]).text(),

                    SubModule: $(cols[2]).text(),

                    HostedServer: $(cols[3]).text(),

                    DatabaseServer: $(cols[4]).text(),

                    SchemaName: $(cols[5]).text()

                });

            });

            $('#<%= hfApplicationSummary.ClientID %>').val(
        JSON.stringify(rows)
            );
         
        }

        // ==========================
        // DELETE SUMMARY ROW
        // ==========================

        $(document).on("click", ".btnDelete", function () {

            $(this).closest("tr").remove();

            UpdateSummaryJson();

        });

        // ==========================
        // LOAD EXISTING SUMMARY
        // ==========================

        LoadSummaryFromHidden();


});

</script>

</asp:Content>         
