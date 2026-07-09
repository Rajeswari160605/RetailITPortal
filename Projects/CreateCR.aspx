<%@ Page Language="C#" MasterPageFile="~/Site.master" AutoEventWireup="true"
    CodeFile="CreateCR.aspx.cs" Inherits="Projects_CreateCR" %>

<asp:Content ID="Content1" ContentPlaceHolderID="PageTitle" runat="server">
    New Change Request
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">

<div class="breadcrumb-bar">
    <a href="../Dashboard/Dashboard.aspx">Home</a> /
    <a href="ChangeRequestList.aspx">Change Requests</a> / New CR
</div>

<div class="page-header">
    <h1><i class="fas fa-plus-circle me-2 text-primary"></i>New Change Request</h1>
    <div class="page-actions">
        <a href="ChangeRequestList.aspx" class="btn btn-sm btn-outline-secondary">
            <i class="fas fa-arrow-left me-1"></i>Back
        </a>
    </div>
</div>

<asp:Panel ID="pnlMsg" runat="server" Visible="false" CssClass="alert mb-3">
    <asp:Label ID="lblMsg" runat="server"></asp:Label>
</asp:Panel>

<div class="row">
    <div class="col-lg-9">
        <div class="card">
            <div class="card-body">

                <!-- BASIC INFORMATION -->

                <div class="form-section">

                    <div class="form-section-title">
                        Basic Information
                    </div>

                    <div class="row g-3">

                        <div class="col-md-8">

                            <label>
                                CR Title <span class="required">*</span>
                            </label>

                            <asp:TextBox
                                ID="txtTitle"
                                runat="server"
                                CssClass="form-control"
                                MaxLength="300">
                            </asp:TextBox>

                            <asp:RequiredFieldValidator
                                runat="server"
                                ControlToValidate="txtTitle"
                                ErrorMessage="Title required."
                                CssClass="text-danger"
                                Display="Dynamic" />

                        </div>

                        <div class="col-md-4">

                            <label>
                                Priority <span class="required">*</span>
                            </label>

                            <asp:DropDownList
                                ID="ddlPriority"
                                runat="server"
                                CssClass="form-select">

                                <asp:ListItem>Medium</asp:ListItem>
                                <asp:ListItem>High</asp:ListItem>
                                <asp:ListItem>Critical</asp:ListItem>
                                <asp:ListItem>Low</asp:ListItem>

                            </asp:DropDownList>

                        </div>

                        <div class="col-12">

                            <label>Description</label>

                            <asp:TextBox
                                ID="txtDescription"
                                runat="server"
                                TextMode="MultiLine"
                                Rows="4"
                                CssClass="form-control">
                            </asp:TextBox>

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
                <!-- REQUEST DETAILS -->

<div class="form-section">

    <div class="form-section-title">
        Request Details
    </div>

    <div class="row g-3">

        <div class="col-md-4">
            <label>Requested By Department</label>
            <asp:DropDownList ID="ddlReqDept" runat="server" CssClass="form-select" />
        </div>

        <div class="col-md-4">
            <label>Requested By</label>
            <asp:DropDownList ID="ddlRequester" runat="server" CssClass="form-select select2" />
        </div>

        <div class="col-md-4">
            <label>Assign To</label>
            <asp:DropDownList ID="ddlAssignee" runat="server" CssClass="form-select select2" />
        </div>

        <div class="col-md-4">
            <label>Project</label>
            <asp:DropDownList ID="ddlProject" runat="server" CssClass="form-select select2" />
        </div>

        <div class="col-md-4">
            <label>Planned Delivery</label>
            <asp:TextBox ID="txtDelivery"
                runat="server"
                TextMode="Date"
                CssClass="form-control" />
        </div>

        <div class="col-md-4">
            <label>Estimated Hours</label>
            <asp:TextBox ID="txtEstHrs"
                runat="server"
                CssClass="form-control" />
        </div>

    </div>

</div>

<div class="d-flex gap-2 mt-3">

    <asp:Button
        ID="btnSave"
        runat="server"
        Text="Create Change Request"
        CssClass="btn btn-primary"
        OnClick="btnSave_Click" />

    <a href="ChangeRequestList.aspx"
       class="btn btn-outline-secondary">
        Cancel
    </a>
    <asp:HiddenField
    ID="hfApplicationSummary"
    runat="server" />
</div>

</div>   <!-- card-body -->
</div>   <!-- card -->
</div>   <!-- col-lg-9 -->
</div>   <!-- row -->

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

        error: function () {

            alert('Unable to load Modules.');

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

            tbody.empty();

            $.each(data, function (i, row) {

                tbody.append(

                    "<tr>" +

                    "<td>" + row.Application + "</td>" +

                    "<td>" + row.Module + "</td>" +

                    "<td>" + row.SubModule + "</td>" +

                    "<td>" + row.HostedServer + "</td>" +

                    "<td>" + row.DatabaseServer + "</td>" +

                    "<td>" + row.SchemaName + "</td>" +

                    "<td>" +
                    "<button type='button' class='btn btn-danger btn-sm btnDelete'>Delete</button>" +
                    "</td>" +

                    "</tr>"

                );

            });
            UpdateSummaryJson();
        },

        error: function (xhr) {

            console.log(xhr.responseText);

            alert("Unable to load Summary.");

        }

    });

        });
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
            // ==========================
            // DELETE SUMMARY ROW
            // ==========================

            $(document).on("click", ".btnDelete", function () {

                $(this).closest("tr").remove();

                UpdateSummaryJson();

            });

}

});

          


</script>

</asp:Content>