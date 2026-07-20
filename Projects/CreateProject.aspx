<%@ Page Title="Create Project" Language="C#" MasterPageFile="~/Site.master" AutoEventWireup="true" CodeFile="CreateProject.aspx.cs" Inherits="Projects_CreateProject" %>
<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
<div class="page-header d-flex justify-content-between align-items-center mb-4">
  <div><h2 class="mb-0"><i class="bi bi-folder-plus me-2"></i><asp:Literal ID="litTitle" runat="server" Text="Create Project" /></h2></div>
</div>
<asp:Panel ID="pnlError" runat="server" Visible="false" CssClass="alert alert-danger"><asp:Literal ID="litError" runat="server" /></asp:Panel>
<div class="card shadow-sm">
  <div class="card-body">
    <div class="row g-3">
      <div class="col-md-8">
        <label class="form-label fw-semibold">Project Name <span class="text-danger">*</span></label>
        <asp:TextBox ID="txtName" runat="server" CssClass="form-control" placeholder="e.g. POS System Upgrade" />
        <asp:RequiredFieldValidator runat="server" ControlToValidate="txtName" ErrorMessage="Name required" CssClass="text-danger small" Display="Dynamic" />
      </div>
      <div class="col-md-4">
        <label class="form-label fw-semibold">Project Manager</label>
        <asp:DropDownList ID="ddlManager" runat="server" CssClass="form-select select2" />
      </div>
      <div class="col-12">
        <label class="form-label fw-semibold">Description</label>
        <asp:TextBox ID="txtDesc" runat="server" CssClass="form-control" TextMode="MultiLine" Rows="4" placeholder="Project overview, goals, scope..." />
      </div>
      <div class="col-md-3">
        <label class="form-label fw-semibold">Department</label>
        <asp:DropDownList ID="ddlDept" runat="server" CssClass="form-select" />
      </div>
        <div class="col-md-3">
    <label class="form-label fw-semibold">Project Status</label>
    <asp:DropDownList ID="ddlProjectStatus" runat="server" CssClass="form-select">
        <asp:ListItem Text="New" Value="New" />
        <asp:ListItem Text="In Progress" Value="In Progress" />
        <asp:ListItem Text="On Hold" Value="On Hold" />
        <asp:ListItem Text="Completed" Value="Completed" />
    </asp:DropDownList>
</div>
      <div class="col-md-3">
        <label class="form-label fw-semibold">Start Date</label>
        <asp:TextBox ID="txtStart" runat="server" CssClass="form-control" TextMode="Date" />
      </div>
      <div class="col-md-3">
        <label class="form-label fw-semibold">Target End Date</label>
        <asp:TextBox ID="txtEnd" runat="server" CssClass="form-control" TextMode="Date" />
      </div>
      <div class="col-md-3">
        <label class="form-label fw-semibold">Budget</label>
        <asp:TextBox ID="txtBudget" runat="server" CssClass="form-control" TextMode="Number" placeholder="0" />
      </div>
        <!-- ========================= -->
<!-- APPLICATION DETAILS -->
<!-- ========================= -->

<div class="form-section">

    <div class="form-section-title">
        Application Details
    </div>

    <div class="row g-3">

        <div class="col-md-6">

            <label>Application Name</label>

            <asp:ListBox
                ID="lstApplications"
                runat="server"
                SelectionMode="Multiple"
                CssClass="form-select select2-multiple">
            </asp:ListBox>

        </div>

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

    <div class="row g-3 mt-3">

        <div class="col-md-6">

            <label>Module</label>

            <div style="display:none;">

                <asp:ListBox
                    ID="lstModules"
                    runat="server"
                    SelectionMode="Multiple">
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
                    SelectionMode="Multiple">
                </asp:ListBox>

            </div>

            <div id="subModuleCheckboxes"
                 class="border rounded p-2"
                 style="min-height:150px;">
            </div>

        </div>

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

<div class="text-center mt-3">

    <button
        type="button"
        id="btnAddSummary"
        class="btn btn-success">

        <i class="fas fa-plus"></i>

        Add To Summary

    </button>

</div>

<br />

<div class="card">

    <div class="card-header">

        <strong>Application Details Summary</strong>

    </div>

    <div class="card-body p-0">

        <table
            id="tblSummary"
            class="table table-bordered table-hover mb-0">

            <thead>

                <tr>

                    <th>Application</th>

                    <th>Module</th>

                    <th>Sub Module</th>

                    <th>Hosted Server</th>

                    <th>Database Server</th>

                    <th>Schema</th>

                    <th>Action</th>

                </tr>

            </thead>

            <tbody>

            </tbody>

        </table>

    </div>

</div>

<asp:HiddenField
    ID="hfApplicationSummary"
    runat="server" />
        <asp:Panel ID="pnlExistingDocuments"
    runat="server"
    Visible="false"
    CssClass="mb-4">

    <div class="card">

        <div class="card-header">
            <strong>Existing Documents</strong>
        </div>

        <div class="card-body">

           <asp:GridView
    ID="gvProjectDocuments"
    runat="server"
    AutoGenerateColumns="false"
    CssClass="table table-bordered table-hover"
    OnRowCommand="gvProjectDocuments_RowCommand">

                <Columns>

                    <asp:BoundField
                        DataField="OriginalFileName"
                        HeaderText="File Name" />

                    <asp:BoundField
                        DataField="UploadedOn"
                        HeaderText="Uploaded On"
                        DataFormatString="{0:dd-MMM-yyyy HH:mm}" />

                    <asp:BoundField
                        DataField="FileType"
                        HeaderText="Type" />

                    <asp:BoundField
                        DataField="FileSize"
                        HeaderText="Size (Bytes)" />

                    <asp:TemplateField HeaderText="Action">

                        <ItemTemplate>

                            <asp:LinkButton
                                ID="btnView"
                                runat="server"
                                Text="View"
                                CssClass="btn btn-sm btn-info me-1"
                                CommandName="View"
                                 CausesValidation="false"
                                CommandArgument='<%# Eval("DocumentID") %>' />

                            <asp:LinkButton
                                ID="btnDownload"
                                runat="server"
                                Text="Download"
                                CssClass="btn btn-sm btn-success me-1"
                                CommandName="Download"
                                 CausesValidation="false"
                                CommandArgument='<%# Eval("DocumentID") %>' />

                            <asp:LinkButton
    ID="btnDelete"
    runat="server"
    Text="Delete"
    CommandName="Delete"
    CommandArgument='<%# Eval("DocumentID") %>'
    CausesValidation="false"
    OnClientClick="return confirm('Delete this document?');" />

                        </ItemTemplate>

                    </asp:TemplateField>

                </Columns>

            </asp:GridView>

        </div>

    </div>

</asp:Panel>
        <!-- ========================================== -->
<!-- PROJECT DOCUMENTS -->
<!-- ========================================== -->

<div class="col-12 mt-4">

    <div class="card">

        <div class="card-header">

            <strong>
                Project Documents
                (<span id="documentCount">0</span>)
            </strong>

        </div>

        <div class="card-body">

            <div class="row">

                <div class="col-md-6">

                    <asp:FileUpload
                        ID="fuProjectDocuments"
                        runat="server"
                        CssClass="form-control"
                        AllowMultiple="true" />
                    <asp:FileUpload
    ID="fuProjectDocumentsMore"
    runat="server"
    AllowMultiple="true"
    Style="display:none;" />

                </div>

                <div class="col-md-6">

                    <button
                        type="button"
                        id="btnAddMoreFiles"
                        class="btn btn-secondary">

                        Add More Files

                    </button>

                    <button
                        type="button"
                        id="btnAttachFiles"
                        class="btn btn-primary">

                        Attach Files

                    </button>

                </div>

            </div>

            <hr />

            <h6>Selected Files</h6>

            <div id="selectedFilesContainer">

                <em>No files selected.</em>

            </div>

            <hr />

            <h6>Attached Documents</h6>

            <div id="attachedDocumentsContainer">

                <em>No documents attached.</em>

            </div>

        </div>

    </div>

</div>
      <div class="col-12 text-end">
        <a href="ProjectList.aspx" class="btn btn-secondary me-2">Cancel</a>
        <asp:Button ID="btnSave" runat="server" Text="Save Project" CssClass="btn btn-primary px-4" OnClick="btnSave_Click" />
      </div>
    </div>
  </div>
</div>
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="Scripts" runat="server">

<script>
    var selectedFiles = [];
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

        moduleList.empty();
        subModuleList.empty();

        $("#moduleCheckboxes").empty();
        $("#subModuleCheckboxes").empty();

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

                    moduleList.append(

                        $('<option></option>')

                            .val(item)

                            .text(item)

                    );

                    $("#moduleCheckboxes").append(

                        '<div class="form-check">' +

                        '<input class="form-check-input moduleCheck" type="checkbox" value="' + item + '" id="mod_' + i + '">' +

                        '<label class="form-check-label" for="mod_' + i + '">' +

                        item +

                        '</label>' +

                        '</div>'

                    );

                });

            },

            error: function () {

                alert("Unable to load Modules.");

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

    $("#subModuleCheckboxes").empty();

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

            $.each(data, function (i, item) {

                subModuleList.append(

                    $('<option></option>')
                        .val(item)
                        .text(item)

                );

                $("#subModuleCheckboxes").append(

                    '<div class="form-check">' +

                    '<input class="form-check-input subModuleCheck" ' +
                    'type="checkbox" value="' + item + '" id="sub_' + i + '">' +

                    '<label class="form-check-label" for="sub_' + i + '">' +

                    item +

                    '</label>' +

                    '</div>'

                );

            });

        },

        error: function (xhr) {

            console.log(xhr.responseText);

            alert("Unable to load Sub Modules.");

        }

    });

        });
        // ==========================
        // SUB MODULE -> SERVER DETAILS
        // ==========================

        $(document).on('change', '.subModuleCheck', function () {

            var modules = [];
            var submodules = [];

            $('.moduleCheck:checked').each(function () {
                modules.push($(this).val());
            });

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

            alert("Unable to load Server Details.");

        }

    });

        });// ==========================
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

                    if ($(this).find("td:eq(0)").text() == row.Application &&
                        $(this).find("td:eq(1)").text() == row.Module &&
                        $(this).find("td:eq(2)").text() == row.SubModule) {

                        exists = true;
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
        // ==========================
        // SAVE SUMMARY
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

            $('#<%= hfApplicationSummary.ClientID %>').val(JSON.stringify(rows));

        }
        // ==========================
        // DELETE SUMMARY ROW
        // ==========================

        $(document).on("click", ".btnDelete", function () {

            $(this).closest("tr").remove();

            UpdateSummaryJson();

        });
        // ====================================
        // ADD MORE FILES BUTTON
        // ====================================

        $("#btnAddMoreFiles").click(function () {

            $('#<%= fuProjectDocumentsMore.ClientID %>').click();

        });
        // ====================================
        // CHOOSE FILES
        // ====================================

        $('#<%= fuProjectDocuments.ClientID %>').change(function () {

            selectedFiles = [];

            for (var i = 0; i < this.files.length; i++) {

                selectedFiles.push(this.files[i]);

            }

            renderSelectedFiles();

        });
        // ====================================
        // ADD MORE FILES
        // ====================================

        $('#<%= fuProjectDocumentsMore.ClientID %>').change(function () {

            for (var i = 0; i < this.files.length; i++) {

                var newFile = this.files[i];

                // Check duplicate file
                var exists = false;

                for (var j = 0; j < selectedFiles.length; j++) {

                    if (
                        selectedFiles[j].name === newFile.name &&
                        selectedFiles[j].size === newFile.size
                    ) {
                        exists = true;
                        break;
                    }
                }

                if (!exists) {

                    selectedFiles.push(newFile);

                }
                else {

                    alert('"' + newFile.name + '" is already attached.');

                }

            }

            renderSelectedFiles();

        });
        // ====================================
        // SHOW SELECTED FILES
        // ====================================

        function renderSelectedFiles() {

            var container = $("#selectedFilesContainer");

            container.empty();

            if (selectedFiles.length == 0) {

                container.html("<em>No files selected.</em>");

                $("#documentCount").text("0");

                return;
            }

            $("#documentCount").text(selectedFiles.length);

            $.each(selectedFiles, function (index, file) {

                container.append(

                    '<div class="border rounded p-2 mb-2 d-flex justify-content-between align-items-center">' +

                    '<span>' + file.name + '</span>' +

                    '<button type="button" class="btn btn-sm btn-danger btnRemoveFile" data-index="' + index + '">Remove</button>' +

                    '</div>'

                );

            });

        }
        // ====================================
        // LOAD ATTACHED FILES
        // ====================================

        function loadAttachedFiles() {

            $.get("CreateProject.aspx?action=gettempfiles", function (files) {

                var html = "";

                if (files.length == 0) {

                    $("#attachedDocumentsContainer").html("<em>No documents attached.</em>");

                    return;
                }

                files.forEach(function (file) {

                    html +=
                        '<div class="border rounded p-2 mb-2">' +

                        '<div class="d-flex justify-content-between align-items-center">' +

                        '<span><i class="fas fa-file me-2"></i>' +
                        file +
                        '</span>' +

                        '<button class="btn btn-sm btn-danger btnRemoveTempFile" data-file="' + file + '">' +
                        'Remove' +
                        '</button>' +

                        '</div>' +

                        '</div>';

                });

                $("#attachedDocumentsContainer").html(html);

            });

        }
        // ====================================
        // REMOVE SELECTED FILE
        // ====================================

        $(document).on("click", ".btnRemoveFile", function () {

            var index = $(this).data("index");

            selectedFiles.splice(index, 1);

            renderSelectedFiles();

        });
        // ==========================
        // LOAD SUMMARY WHEN EDITING
        // ==========================

        var summary = $('#<%= hfApplicationSummary.ClientID %>').val();

        if (summary) {

            var rows = JSON.parse(summary);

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
        // ====================================
        // ATTACH FILES
        // ====================================

        $("#btnAttachFiles").click(function () {

            if (selectedFiles.length == 0) {

                alert("Please select at least one file.");

                return;
            }

            var formData = new FormData();

            for (var i = 0; i < selectedFiles.length; i++) {

                formData.append("files", selectedFiles[i]);

            }

            $.ajax({

                url: "CreateProject.aspx?action=uploadtemp",

                type: "POST",

                data: formData,

                processData: false,

                contentType: false,

                success: function () {

                    selectedFiles = [];

                    renderSelectedFiles();

                    loadAttachedFiles();

                },

                error: function (xhr) {

                    alert("AJAX Error");

                    console.log(xhr.responseText);

                }

            });

        });
    });

</script>

</asp:Content>