<%@ Page Title="Create Task" Language="C#" MasterPageFile="~/Site.master" AutoEventWireup="true" CodeFile="CreateTask.aspx.cs" Inherits="Tasks_CreateTask" %>
<%@ Register TagPrefix="asp" Namespace="System.Web.UI.WebControls" Assembly="System.Web" %>
<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
<div class="page-header d-flex justify-content-between align-items-center mb-4">
    <div>
        <h2 class="mb-0"><i class="bi bi-check2-square me-2"></i><asp:Literal ID="litPageTitle" runat="server" Text="Create Task" /></h2>
        <nav aria-label="breadcrumb"><ol class="breadcrumb mb-0 mt-1">
            <li class="breadcrumb-item"><a href="/Dashboard/Dashboard.aspx">Dashboard</a></li>
            <li class="breadcrumb-item"><a href="/Tasks/TaskList.aspx">Tasks</a></li>
            <li class="breadcrumb-item active"><asp:Literal ID="litBreadcrumb" runat="server" Text="Create" /></li>
        </ol></nav>
    </div>
</div>
<asp:Panel ID="pnlError" runat="server" Visible="false" CssClass="alert alert-danger"><asp:Literal ID="litError" runat="server" /></asp:Panel>
<div class="card shadow-sm">
  <div class="card-body">
    <div class="row g-3">
      <div class="col-md-8">
        <label class="form-label fw-semibold">Task Title <span class="text-danger">*</span></label>
        <asp:TextBox ID="txtTitle" runat="server" CssClass="form-control" placeholder="Enter task title" MaxLength="500" />
        <asp:RequiredFieldValidator runat="server" ControlToValidate="txtTitle" ErrorMessage="Title is required" CssClass="text-danger small" Display="Dynamic" />
      </div>
      <div class="col-md-4">
        <label class="form-label fw-semibold">Priority <span class="text-danger">*</span></label>
        <asp:DropDownList ID="ddlPriority" runat="server" CssClass="form-select">
            <asp:ListItem Value="Low">Low</asp:ListItem>
            <asp:ListItem Value="Medium" Selected="True">Medium</asp:ListItem>
            <asp:ListItem Value="High">High</asp:ListItem>
            <asp:ListItem Value="Critical">Critical</asp:ListItem>
        </asp:DropDownList>
      </div>
      <div class="col-12">
        <label class="form-label fw-semibold">Description</label>
        <asp:TextBox ID="txtDescription" runat="server" CssClass="form-control" TextMode="MultiLine" Rows="4" placeholder="Describe the task..." />
      </div>
       
      <div class="col-md-4">
        <label class="form-label fw-semibold">Task Type</label>
        <asp:DropDownList ID="ddlTaskType" runat="server" CssClass="form-select">
            <asp:ListItem Value="Development">Development</asp:ListItem>
            <asp:ListItem Value="Testing">Testing</asp:ListItem>
            <asp:ListItem Value="Bug Fix">Bug Fix</asp:ListItem>
            <asp:ListItem Value="Documentation">Documentation</asp:ListItem>
            <asp:ListItem Value="Infrastructure">Infrastructure</asp:ListItem>
            <asp:ListItem Value="Support">Support</asp:ListItem>
            <asp:ListItem Value="Other">Other</asp:ListItem>
        </asp:DropDownList>
      </div>
      <div class="col-md-4">
        <label class="form-label fw-semibold">Assigned To <span class="text-danger">*</span></label>
        <div style="display:none;">

    <asp:ListBox
        ID="lstAssignees"
        runat="server"
        SelectionMode="Multiple">
    </asp:ListBox>

</div>

<div id="assigneeCheckboxes"
     runat="server"
     class="border rounded p-2"
     style="height:150px; overflow-y:auto;">
</div>

      </div>
      <div class="col-md-4">
        <label class="form-label fw-semibold">Department</label>
        <asp:DropDownList ID="ddlDepartment" runat="server" CssClass="form-select" />
      </div>
      <div class="col-md-4">
        <label class="form-label fw-semibold">Link to Change Request</label>
        <asp:DropDownList ID="ddlCR" runat="server" CssClass="form-select select2" />
      </div>
      <div class="col-md-4">
        <label class="form-label fw-semibold">Link to Project</label>
        <asp:DropDownList ID="ddlProject" runat="server" CssClass="form-select select2" />
      </div>
      <div class="col-md-4">
        <label class="form-label fw-semibold">Due Date</label>
        <asp:TextBox ID="txtDueDate"
    runat="server"
    CssClass="form-control"
    TextMode="Date" />
      </div>
      <div class="col-md-4">
        <label class="form-label fw-semibold">Estimated Hours</label>
        <asp:TextBox ID="txtEstHours" runat="server" CssClass="form-control" TextMode="Number" placeholder="0" />
      </div>
      <div class="col-md-4">
        <label class="form-label fw-semibold">Reporter / Requester</label>
        <asp:TextBox ID="txtRequester" runat="server" CssClass="form-control" placeholder="Name of person who requested" />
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
        <asp:HiddenField ID="hfWorkItemType" runat="server" />
      <div class="col-12">
        <label class="form-label fw-semibold">Initial Notes</label>
        <asp:TextBox ID="txtNotes" runat="server" CssClass="form-control" TextMode="MultiLine" Rows="3" placeholder="Any initial notes or context..." />
      </div>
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
                ID="gvExistingDocuments"
                runat="server"
                AutoGenerateColumns="false"
                CssClass="table table-bordered table-hover"
                OnRowCommand="gvExistingDocuments_RowCommand">

                <Columns>

                    <asp:BoundField
                        DataField="OriginalFileName"
                        HeaderText="File Name" />

                    <asp:BoundField
                        DataField="UploadedOn"
                        HeaderText="Uploaded On"
                        DataFormatString="{0:dd-MMM-yyyy HH:mm}" />

                    <asp:TemplateField HeaderText="Action">

                        <ItemTemplate>

                            <asp:LinkButton
                                ID="btnDownload"
                                runat="server"
                                Text="Download"
                                CssClass="btn btn-sm btn-success me-2"
                                CommandName="Download"
                                CommandArgument='<%# Eval("DocumentID") %>' />

                            <asp:LinkButton
                                ID="btnDelete"
                                runat="server"
                                Text="Delete"
                                CssClass="btn btn-sm btn-danger"
                                CommandName="DeleteDoc"
                                CommandArgument='<%# Eval("DocumentID") %>'
                                OnClientClick="return confirm('Delete this document?');" />

                        </ItemTemplate>

                    </asp:TemplateField>

                </Columns>

            </asp:GridView>

        </div>

    </div>

</asp:Panel>
        <!-- TASK DOCUMENTS -->

<div class="col-12">

    <label class="form-label fw-semibold">
       Main Task Documents
    </label>

    <div class="row">

    <div class="col-md-6">

        <asp:FileUpload
            ID="fuTaskDocuments"
            runat="server"
            CssClass="form-control"
            AllowMultiple="true" />
       
        <asp:FileUpload
            ID="fuTaskDocumentsMore"
            runat="server"
            CssClass="d-none"
            AllowMultiple="true" /> 

    </div>

    

</div>

<small class="text-muted">
    You can upload multiple documents (PDF, Word, Excel, Images, ZIP, etc.)
</small>

    
<div id="selectedFilesContainer"
     class="border rounded p-3 mt-3"
     style="display:none;">

    <h6 class="mb-3">
        Selected Files
    </h6>

    <ul id="selectedFilesList"
        class="list-group mb-3">
    </ul>

    <div class="fw-bold">

        Total Files :
        <span id="totalFiles">0</span>

        &nbsp;&nbsp;&nbsp;

        Total Size :
        <span id="totalSize">0 KB</span>

    </div>

</div>
    <div class="text-center mt-3">

<button
    type="button"
    id="btnAddMoreFiles"
    class="btn btn-outline-primary">

    <i class="fas fa-plus me-2"></i>

    Add More Files

</button>
        <button
    type="button"
    id="btnUploadTempFiles"
    class="btn btn-success ms-2">

    <i class="fas fa-upload me-2"></i>

    Attach Files

</button>

</div>
    <hr />

<div id="attachedFilesSection" style="display:none;">

    <h6 class="mb-3">
        Attached Files
    </h6>

    <div id="attachedFilesContainer">

    </div>

</div>

</div>

            <!-- SUBTASK SECTION -->

<div class="card shadow-sm mt-4">

    <div class="card-header fw-semibold">
        SubTasks
    </div>

    <div class="card-body">

        <!-- ========================= -->
        <!-- Row 1 -->
        <!-- ========================= -->

        <div class="row g-3">

            <div class="col-md-4">

                <label class="form-label fw-semibold">
                    SubTask Title
                </label>

                <asp:TextBox
                    ID="txtSubTaskTitle"
                    runat="server"
                    CssClass="form-control"
                    placeholder="Enter subtask title" />

            </div>

            <div class="col-md-3">

                <label class="form-label fw-semibold">
                    Assigned To
                </label>

                <asp:DropDownList
                    ID="ddlSubTaskUser"
                    runat="server"
                    CssClass="form-select">
                </asp:DropDownList>

            </div>

            <div class="col-md-2">

                <label class="form-label fw-semibold">
                    Priority
                </label>

                <asp:DropDownList
                    ID="ddlSubTaskPriority"
                    runat="server"
                    CssClass="form-select">

                    <asp:ListItem>Low</asp:ListItem>
                    <asp:ListItem Selected="True">Medium</asp:ListItem>
                    <asp:ListItem>High</asp:ListItem>
                    <asp:ListItem>Critical</asp:ListItem>

                </asp:DropDownList>

            </div>

            <div class="col-md-3">

                <label class="form-label fw-semibold">
                    Due Date
                </label>

                <asp:TextBox
                    ID="txtSubTaskDueDate"
                    runat="server"
                    TextMode="Date"
                    CssClass="form-control" />

            </div>

        </div>

       <!-- ========================= -->
<!-- Row 2 -->
<!-- ========================= -->

<div class="row mt-4">

    <div class="col-12">

        <label class="form-label fw-semibold">
            SubTask Attached Documents
        </label>

        <asp:FileUpload
            ID="fuSubTaskDocuments"
            runat="server"
            AllowMultiple="true"
            CssClass="form-control" />

        <asp:FileUpload
            ID="fuSubTaskDocumentsMore"
            runat="server"
            CssClass="d-none"
            AllowMultiple="true" />

        <small class="text-muted">
            PDF, Word, Excel, Images, ZIP...
        </small>

        <!-- ========================= -->
        <!-- Selected Files -->
        <!-- ========================= -->

        <div id="subTaskSelectedFilesContainer"
             class="border rounded p-3 mt-3"
             style="display:none;">

            <h5 class="mb-3">
                Selected Files
            </h5>

            <div id="subTaskSelectedFilesList"></div>

            <div class="mt-3 fw-bold">

                Total Files :
                <span id="subTaskTotalFiles">0</span>

                &nbsp;&nbsp;&nbsp;

                Total Size :
                <span id="subTaskTotalSize">0 KB</span>

            </div>

        </div>

        <!-- Buttons after Selected Files -->

        <div class="mt-3 d-flex gap-2">

            <button
                type="button"
                id="btnSubTaskAddMoreFiles"
                class="btn btn-outline-primary">

                <i class="fas fa-plus me-2"></i>

                Add More Files

            </button>

            <button
                type="button"
                id="btnUploadSubTaskTempFiles"
                class="btn btn-success">

                <i class="fas fa-upload me-2"></i>

                Attach Files

            </button>

        </div>

        <!-- ========================= -->
        <!-- Attached Files -->
        <!-- ========================= -->

        <div id="subTaskAttachedFilesSection"
             class="border rounded p-3 mt-4"
             style="display:none;">

            <h5 class="mb-3">
                Attached Files
            </h5>

            <div id="subTaskAttachedFilesContainer"></div>

        </div>

        <!-- Add SubTask Button -->

        <div class="mt-3">

            <asp:Button
                ID="btnAddSubTask"
                runat="server"
                Text="Add SubTask"
                CssClass="btn btn-primary"
                CausesValidation="false"
                OnClick="btnAddSubTask_Click" />

        </div>

    </div>

</div>

<hr />

        
        <!-- GRIDVIEW -->

       <asp:GridView
    ID="gvSubTasks"
    runat="server"
    CssClass="table table-bordered mt-3"
    AutoGenerateColumns="false">




    <Columns>

        <asp:BoundField
            DataField="SubTaskTitle"
            HeaderText="SubTask Title" />

        <asp:BoundField
            DataField="AssignedToName"
            HeaderText="Assigned To" />

        <asp:BoundField
            DataField="Priority"
            HeaderText="Priority" />

        <asp:BoundField
            DataField="DueDate"
            HeaderText="Due Date" />
<asp:TemplateField HeaderText="Attached Documents">

    <ItemTemplate>

        <asp:Literal
            ID="litDocuments"
            runat="server"
            Text='<%# Eval("Documents") %>'>
        </asp:Literal>

    </ItemTemplate>

</asp:TemplateField>

    </Columns>

</asp:GridView>

    </div>

</div>
      <div class="col-12 text-end mt-2">
          <asp:HyperLink
    ID="lnkCancel"
    runat="server"
    CssClass="btn btn-secondary me-2">
    Cancel
</asp:HyperLink>
        <asp:Button ID="btnSave" runat="server" Text="Create Task" CssClass="btn btn-primary px-4" OnClick="btnSave_Click" />
      </div>
    </div>
  </div>

    </asp:Content>
<asp:Content ID="Content2"
    ContentPlaceHolderID="Scripts"
    runat="server">

<style>

.select2-results__option::before {
    content: "" !important;
    font-family: initial !important;
    font-size: 0 !important;

    display: inline-block;
    width: 14px;
    height: 14px;

    border: 1px solid #999;
    border-radius: 3px;

    margin-right: 8px;
    vertical-align: middle;

    background: #fff;
}

.select2-results__option[aria-selected="true"]::before {
    content: "✓" !important;
    font-family: Arial, sans-serif !important;
    font-size: 10px !important;
    line-height: 14px;

    color: #fff;
    background: #0d6efd;
    text-align: center;
}

</style>



<script>

    $(function () {


        // ====================================
        // GLOBAL FILE COLLECTION
        // ====================================

        let selectedFiles = [];
        

        // ====================================
        // SUBTASK FILE COLLECTION
        // ====================================

        let subTaskSelectedFiles = [];

        function renderSelectedFiles() {

            var list = $("#selectedFilesList");

            list.empty();

            var totalSize = 0;

            if (selectedFiles.length == 0) {

                $("#selectedFilesContainer").hide();

                $("#totalFiles").text("0");
                $("#totalSize").text("0 KB");

                return;
            }

            $("#selectedFilesContainer").show();

            selectedFiles.forEach(function (file, index) {

                totalSize += file.size;

                var icon = "fa-file";

                var ext = file.name.split('.').pop().toLowerCase();

                switch (ext) {

                    case "pdf":
                        icon = "fa-file-pdf text-danger";
                        break;

                    case "doc":
                    case "docx":
                        icon = "fa-file-word text-primary";
                        break;

                    case "xls":
                    case "xlsx":
                        icon = "fa-file-excel text-success";
                        break;

                    case "png":
                    case "jpg":
                    case "jpeg":
                        icon = "fa-file-image text-warning";
                        break;
                }

                list.append(

                    '<li class="list-group-item d-flex justify-content-between align-items-center">' +

                    '<span><i class="fas ' + icon + ' me-2"></i>' +

                    file.name +

                    '</span>' +

                    '<div>' +

                    '<span class="badge bg-light text-dark me-3">' +

                    (file.size / 1024).toFixed(2) +

                    ' KB</span>' +

                    '<button type="button" class="btn btn-sm btn-outline-danger btnRemoveFile" data-index="' + index + '">' +

                    '<i class="fas fa-times"></i>' +

                    '</button>' +

                    '</div>' +

                    '</li>'

                );

            });

            $("#totalFiles").text(selectedFiles.length);

            $("#totalSize").text((totalSize / 1024).toFixed(2) + " KB");

        }
        function renderSubTaskSelectedFiles() {
            $(document).on("click", ".btnRemoveFile", function () {

                var index = $(this).data("index");

                subTaskSelectedFiles.splice(index, 1);

                renderSubTaskSelectedFiles();

            });

            var list = $("#subTaskSelectedFilesList");

            list.empty();

            var totalSize = 0;

            if (subTaskSelectedFiles.length == 0) {

                $("#subTaskSelectedFilesContainer").hide();

                $("#subTaskTotalFiles").text("0");
                $("#subTaskTotalSize").text("0 KB");

                return;
            }

            $("#subTaskSelectedFilesContainer").show();

            subTaskSelectedFiles.forEach(function (file, index) {

                totalSize += file.size;

                var icon = "fa-file";

                var ext = file.name.split('.').pop().toLowerCase();

                switch (ext) {

                    case "pdf":
                        icon = "fa-file-pdf text-danger";
                        break;

                    case "doc":
                    case "docx":
                        icon = "fa-file-word text-primary";
                        break;

                    case "xls":
                    case "xlsx":
                        icon = "fa-file-excel text-success";
                        break;

                    case "png":
                    case "jpg":
                    case "jpeg":
                        icon = "fa-file-image text-warning";
                        break;
                }

                list.append(

                    '<li class="list-group-item d-flex justify-content-between align-items-center">' +

                    '<span><i class="fas ' + icon + ' me-2"></i>' +

                    file.name +

                    '</span>' +

                    '<div>' +

                    '<span class="badge bg-light text-dark me-3">' +

                    (file.size / 1024).toFixed(2) +

                    ' KB</span>' +

                    '<button type="button" class="btn btn-sm btn-outline-danger btnRemoveFile" data-index="' + index + '">' +

                    '<i class="fas fa-times"></i>' +

                    '</button>' +

                    '</div>' +

                    '</li>'

                );

            });

            $("#subTaskTotalFiles").text(subTaskSelectedFiles.length);
            $("#subTaskTotalSize").text((totalSize / 1024).toFixed(2) + " KB");

        }


        // ====================================
        // FIRST FILE SELECTION
        // ====================================
        $('#<%= fuTaskDocuments.ClientID %>').change(function () {

            selectedFiles = [];

            for (var i = 0; i < this.files.length; i++) {

                selectedFiles.push(this.files[i]);

            }

            renderSelectedFiles();

            console.log("Selected Files:", selectedFiles);

            // Reset file input
            //this.value = "";



        });
        // ====================================
        // SUBTASK FIRST FILE SELECTION
        // ====================================

        $('#<%= fuSubTaskDocuments.ClientID %>').change(function () {

            subTaskSelectedFiles = [];

            for (var i = 0; i < this.files.length; i++) {

                subTaskSelectedFiles.push(this.files[i]);

            }

            renderSubTaskSelectedFiles();

        });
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

        });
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
        // ADD MORE FILES BUTTON
        // ====================================

        $("#btnAddMoreFiles").click(function () {

            $('#<%= fuTaskDocumentsMore.ClientID %>').click();

        });
        // ====================================
        // SUBTASK ADD MORE FILES
        // ====================================

        $("#btnSubTaskAddMoreFiles").click(function () {

            $('#<%= fuSubTaskDocumentsMore.ClientID %>').click();

});

        // ====================================
        // ADD MORE FILES
        // ====================================

        $('#<%= fuTaskDocumentsMore.ClientID %>').change(function () {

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


            // Reset file input
           // this.value = "";

        });
        // ====================================
        // SUBTASK ADD MORE FILES
        // ====================================

        $('#<%= fuSubTaskDocumentsMore.ClientID %>').change(function () {

            for (var i = 0; i < this.files.length; i++) {

                var newFile = this.files[i];

                var exists = false;

                for (var j = 0; j < subTaskSelectedFiles.length; j++) {

                    if (
                        subTaskSelectedFiles[j].name === newFile.name &&
                        subTaskSelectedFiles[j].size === newFile.size
                    ) {
                        exists = true;
                        break;
                    }
                }

                if (!exists) {

                    subTaskSelectedFiles.push(newFile);

                }
                else {

                    alert('"' + newFile.name + '" is already attached.');

                }

            }

            renderSubTaskSelectedFiles();

        });

        // ====================================
        // REMOVE FILE
        // ====================================

        $(document).on("click", ".btnRemoveFile", function () {

            var index = $(this).data("index");

            selectedFiles.splice(index, 1);

            renderSelectedFiles();

        });
        function loadAttachedFiles() {

            $.get("CreateTask.aspx?action=gettempfiles", function (files) {

                var html = "";

                if (files.length == 0) {

                    $("#attachedFilesContainer").empty();

                    $("#attachedFilesSection").hide();

                    return;
                }
                $("#attachedFilesSection").show();

                files.forEach(function (file) {

                    html +=
                        '<div class="border rounded p-2 mb-2">' +

                        '<div class="d-flex align-items-center justify-content-between">' +

                        '<div>' +
                        '<i class="fas fa-file me-2"></i>' +
                        file +
                        '</div>' +

                        '<button class="btn btn-sm btn-danger btnRemoveTempFile" data-file="' + file + '">' +
                        'Remove' +
                        '</button>' +

                        '</div>' +

                        '</div>';

                });

               

                $("#attachedFilesContainer").html(html);

            });

        }
        $("#btnUploadTempFiles").click(function () {

            if (selectedFiles.length == 0) {
                alert("Please select at least one file.");
                return;
            }

            var formData = new FormData();

            for (var i = 0; i < selectedFiles.length; i++) {
                formData.append("files", selectedFiles[i]);
            }

            $.ajax({

                url: "CreateTask.aspx?action=uploadtemp",

                type: "POST",

                data: formData,

                processData: false,

                contentType: false,

                success: function (response) {

                    // Clear browser collection
                    selectedFiles = [];

                    // Clear Selected Files UI
                    renderSelectedFiles();

                    // Load uploaded files from Temp
                    loadAttachedFiles();

                },

                error: function (xhr) {

                    alert("AJAX Error");

                    console.log(xhr.responseText);

                }

            });

        });
        // ====================================
        // LOAD SUBTASK ATTACHED FILES
        // ====================================

        function loadSubTaskAttachedFiles() {

            $.get("CreateTask.aspx?action=getsubtasktempfiles", function (files) {

                // Always clear previous HTML
                $("#subTaskAttachedFilesContainer").empty();

                if (files.length == 0) {

                    $("#subTaskAttachedFilesSection").hide();
                    return;
                }

                $("#subTaskAttachedFilesSection").show();

                var html = "";

                files.forEach(function (file) {

                    html +=
                        '<div class="border rounded p-2 mb-2">' +

                        '<div class="d-flex justify-content-between align-items-center">' +

                        '<span><i class="fas fa-file me-2"></i>' +
                        file +
                        '</span>' +

                        '<button class="btn btn-sm btn-danger btnRemoveSubTaskTempFile" data-file="' + file + '">Remove</button>' +

                        '</div>' +

                        '</div>';

                });

                $("#subTaskAttachedFilesContainer").html(html);

            });

        }
        // ====================================
        // SUBTASK ATTACH FILES
        // ====================================

        $("#btnUploadSubTaskTempFiles").click(function () {

            if (subTaskSelectedFiles.length == 0) {

                alert("Please select at least one file.");

                return;
            }

            var formData = new FormData();

            for (var i = 0; i < subTaskSelectedFiles.length; i++) {

                formData.append("files", subTaskSelectedFiles[i]);

            }

            $.ajax({

                url: "CreateTask.aspx?action=uploadsubtasktemp",

                type: "POST",

                data: formData,

                processData: false,

                contentType: false,

                success: function (response) {

                    console.log(response);

                    $.get("CreateTask.aspx?action=getsubtasktempfiles", function (files) {

                        console.log(files);

                        subTaskSelectedFiles = [];

                        renderSubTaskSelectedFiles();

                        loadSubTaskAttachedFiles();

                    });

                },
                error: function (xhr) {

                    alert("AJAX Error");

                    console.log(xhr.responseText);

                }

            });

        });
        // ====================================
        // REMOVE TEMP FILE
        // ====================================

        $(document).on("click", ".btnRemoveTempFile", function () {

            var fileName = $(this).data("file");

            if (!confirm("Remove this file?"))
                return;

            $.ajax({

                url: "CreateTask.aspx?action=removetempfile",

                type: "POST",

                data: {
                    filename: fileName
                },

                success: function () {

                    loadAttachedFiles();

                },

                error: function () {

                    alert("Unable to remove file.");

                }

            });

        });
        // ==============================
        // RESTORE ATTACHED FILES ON PAGE LOAD
        // ==============================

        loadAttachedFiles();
        loadSubTaskAttachedFiles();

        // ====================================
        // ASSIGNEE CHECKBOXES -> LISTBOX
        // ====================================

        $(document).on("change", ".assigneeCheck", function () {

            // Clear all selections in hidden ListBox
            $('#<%= lstAssignees.ClientID %> option').prop('selected', false);

    // Select checked users
    $(".assigneeCheck:checked").each(function () {

        $('#<%= lstAssignees.ClientID %> option[value="' + $(this).val() + '"]')
            .prop("selected", true);

           });

       });



        
    });

</script>

</asp:Content>
