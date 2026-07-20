<%@ Page Title="Log Bug / Issue" Language="C#" MasterPageFile="~/Site.master" AutoEventWireup="true" CodeFile="AddBug.aspx.cs" Inherits="Projects_AddBug" %>
<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
<div class="page-header">
    <h4 class="mb-0"><i class="bi bi-bug me-2"></i>Log Bug / Issue / Enhancement</h4>
    <nav aria-label="breadcrumb"><ol class="breadcrumb mb-0 small">
        <li class="breadcrumb-item"><a href="~/Dashboard/Dashboard.aspx" runat="server">Dashboard</a></li>
        <li class="breadcrumb-item"><a href="~/Projects/ChangeRequestList.aspx" runat="server">Change Requests</a></li>
        <li class="breadcrumb-item active">Log Bug</li>
    </ol></nav>
</div>

<asp:Label ID="lblMessage" runat="server" Visible="false" CssClass="alert d-block mb-3"></asp:Label>
<asp:HiddenField ID="hfCRID" runat="server" />

<div class="row">
    <div class="col-md-8">
        <div class="card">
            <div class="card-header">
                <h6 class="mb-0">Bug / Issue Details — <asp:Label ID="lblCRRef" runat="server" CssClass="text-primary"></asp:Label></h6>
            </div>
            <div class="card-body">
                <div class="row g-3">
                    <div class="col-md-12">
                        <label class="form-label">Title <span class="text-danger">*</span></label>
                        <asp:TextBox ID="txtTitle" runat="server" CssClass="form-control" MaxLength="200" />
                        <asp:RequiredFieldValidator runat="server" ControlToValidate="txtTitle"
                            ErrorMessage="Title is required." CssClass="text-danger small" Display="Dynamic" />
                    </div>
                    <div class="col-md-6">
                        <label class="form-label">Type <span class="text-danger">*</span></label>
                        <asp:DropDownList ID="ddlType" runat="server" CssClass="form-select">
                            <asp:ListItem Value="Bug">Bug</asp:ListItem>
                            <asp:ListItem Value="Issue">Issue</asp:ListItem>
                            <asp:ListItem Value="Enhancement">Enhancement</asp:ListItem>
                        </asp:DropDownList>
                    </div>
                    <div class="col-md-6">
                        <label class="form-label">Severity <span class="text-danger">*</span></label>
                        <asp:DropDownList ID="ddlSeverity" runat="server" CssClass="form-select">
                            <asp:ListItem Value="Low">Low</asp:ListItem>
                            <asp:ListItem Value="Medium">Medium</asp:ListItem>
                            <asp:ListItem Value="High">High</asp:ListItem>
                            <asp:ListItem Value="Critical">Critical</asp:ListItem>
                        </asp:DropDownList>
                    </div>
                    <div class="col-md-12">
                        <label class="form-label">Description <span class="text-danger">*</span></label>
                        <asp:TextBox ID="txtDescription" runat="server" CssClass="form-control" TextMode="MultiLine" Rows="4" />
                        <asp:RequiredFieldValidator runat="server" ControlToValidate="txtDescription"
                            ErrorMessage="Description is required." CssClass="text-danger small" Display="Dynamic" />
                    </div>
                    <div class="col-md-12">
                        <label class="form-label">Steps to Reproduce</label>
                        <asp:TextBox ID="txtSteps" runat="server" CssClass="form-control" TextMode="MultiLine" Rows="3"
                            placeholder="1. Open the screen...&#10;2. Click...&#10;3. Observe..." />
                    </div>
                    <div class="col-md-6">
                        <label class="form-label">Assigned To</label>
                        <asp:DropDownList ID="ddlAssignedTo" runat="server" CssClass="form-select" />
                    </div>
                    <div class="col-md-6">
                        <label class="form-label">Target Fix Date</label>
                        <asp:TextBox ID="txtTargetDate" runat="server" CssClass="form-control" TextMode="Date" />
                    </div>
                    <div class="col-md-12">
                        <label class="form-label">Environment / Version</label>
                        <asp:TextBox ID="txtEnvironment" runat="server" CssClass="form-control" MaxLength="100"
                            placeholder="e.g. Production v2.3.1 / Testing server" />
                    </div>

                    <!-- BUG DOCUMENTS -->

<div class="col-12">

    <label class="form-label fw-semibold">
        Bug Documents
    </label>

    <div class="row">

        <div class="col-md-6">

            <asp:FileUpload
                ID="fuBugDocuments"
                runat="server"
                CssClass="form-control"
                AllowMultiple="true" />

            <asp:FileUpload
                ID="fuBugDocumentsMore"
                runat="server"
                CssClass="d-none"
                AllowMultiple="true" />

        </div>

    </div>

    <small class="text-muted">
        You can upload multiple documents (Screenshots, PDF, Word, Excel, Images, ZIP, Logs, etc.)
    </small>

    <div id="selectedBugFilesContainer"
         class="border rounded p-3 mt-3"
         style="display:none;">

        <h6 class="mb-3">
            Selected Files
        </h6>

        <ul id="selectedBugFilesList"
            class="list-group mb-3">
        </ul>

        <div class="fw-bold">

            Total Files :
            <span id="totalBugFiles">0</span>

            &nbsp;&nbsp;&nbsp;

            Total Size :
            <span id="totalBugSize">0 KB</span>

        </div>

    </div>

    <div class="text-center mt-3">

        <button
            type="button"
            id="btnBugAddMoreFiles"
            class="btn btn-outline-primary">

            <i class="fas fa-plus me-2"></i>

            Add More Files

        </button>

        <button
            type="button"
            id="btnUploadBugTempFiles"
            class="btn btn-success ms-2">

            <i class="fas fa-upload me-2"></i>

            Attach Files

        </button>

    </div>

    <hr />

    <div id="attachedBugFilesSection" style="display:none;">

        <h6 class="mb-3">
            Attached Files
        </h6>

        <div id="attachedBugFilesContainer">

        </div>

    </div>

</div>
                    
                </div>
            </div>
        </div>
    </div>

    <div class="col-md-4">
        <div class="card">
            <div class="card-header"><h6 class="mb-0">Parent CR Info</h6></div>
            <div class="card-body small">
                <dl class="row mb-0">
                    <dt class="col-5 text-muted">CR#</dt>
                    <dd class="col-7"><asp:Label ID="lblCRNumber" runat="server"></asp:Label></dd>
                    <dt class="col-5 text-muted">Title</dt>
                    <dd class="col-7"><asp:Label ID="lblCRTitle" runat="server"></asp:Label></dd>
                    <dt class="col-5 text-muted">Stage</dt>
                    <dd class="col-7"><asp:Label ID="lblCRStage" runat="server"></asp:Label></dd>
                </dl>
            </div>
        </div>
    </div>
</div>

<div class="d-flex gap-2 mt-3">
    <asp:Button ID="btnSave" runat="server" Text="Log Bug / Issue" CssClass="btn btn-danger" OnClick="btnSave_Click" />
    <asp:HyperLink ID="lnkCancel" runat="server" CssClass="btn btn-outline-secondary">Cancel</asp:HyperLink>
</div>


</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="Scripts" runat="server">

<script>

    $(function () {

        // ====================================
        // GLOBAL FILE COLLECTION
        // ====================================

        let selectedBugFiles = [];

        // ====================================
        // RENDER SELECTED FILES
        // ====================================

        function renderBugSelectedFiles() {

            var list = $("#selectedBugFilesList");

            list.empty();

            var totalBugSize = 0;

            if (selectedBugFiles.length == 0) {

                $("#selectedBugFilesContainer").hide();

                $("#totalBugFiles").text("0");
                $("#totalBugSize").text("0 KB");

                return;
            }

            $("#selectedBugFilesContainer").show();

            selectedBugFiles.forEach(function (file, index) {

                totalBugSize += file.size;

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

            $("#totalBugFiles").text(selectedBugFiles.length);
            $("#totalBugSize").text((totalBugSize / 1024).toFixed(2) + " KB");

        }

        // ====================================
        // FIRST FILE SELECTION
        // ====================================

        $('#<%= fuBugDocuments.ClientID %>').change(function () {

        selectedBugFiles = [];

        for (var i = 0; i < this.files.length; i++) {

            selectedBugFiles.push(this.files[i]);

        }

        renderBugSelectedFiles();

    });

    // ====================================
    // ADD MORE FILES BUTTON
    // ====================================

    $("#btnBugAddMoreFiles").click(function () {

        $('#<%= fuBugDocumentsMore.ClientID %>').click();

    });

    // ====================================
    // ADD MORE FILES
    // ====================================

    $('#<%= fuBugDocumentsMore.ClientID %>').change(function () {

        for (var i = 0; i < this.files.length; i++) {

            var newFile = this.files[i];

            var exists = false;

            for (var j = 0; j < selectedBugFiles.length; j++) {

                if (
                    selectedBugFiles[j].name === newFile.name &&
                    selectedBugFiles[j].size === newFile.size
                ) {
                    exists = true;
                    break;
                }

            }

            if (!exists) {

                selectedBugFiles.push(newFile);

            }
            else {

                alert('"' + newFile.name + '" is already attached.');

            }

        }

        renderBugSelectedFiles();

    });

    // ====================================
    // REMOVE FILE
    // ====================================

    $(document).on("click", ".btnRemoveFile", function () {

        var index = $(this).data("index");

        selectedBugFiles.splice(index, 1);

        renderBugSelectedFiles();

    });

    // ====================================
    // LOAD ATTACHED FILES
    // ====================================

    function loadBugAttachedFiles() {

        $.getJSON("AddBug.aspx?action=gettempfiles", function (files) {

            var html = "";

            if (files.length == 0) {

                $("#attachedBugFilesContainer").empty();

                $("#attachedBugFilesSection").hide();

                return;

            }

            $("#attachedBugFilesSection").show();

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

            $("#attachedBugFilesContainer").html(html);

        });

    }

    // ====================================
    // ATTACH FILES
    // ====================================

    $("#btnUploadBugTempFiles").click(function () {

        if (selectedBugFiles.length == 0) {

            alert("Please select at least one file.");

            return;

        }

        var formData = new FormData();

        for (var i = 0; i < selectedBugFiles.length; i++) {

            formData.append("files", selectedBugFiles[i]);

        }

        $.ajax({

            url: "AddBug.aspx?action=uploadtemp",

            type: "POST",

            data: formData,

            processData: false,

            contentType: false,

            success: function (response) {

                selectedBugFiles = [];

                renderBugSelectedFiles();

                loadBugAttachedFiles();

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

        if (!confirm("Remove this file"))
            return;

        $.ajax({

            url: "AddBug.aspx?action=removetempfile",

            type: "POST",

            data: {
                filename: fileName
            },

            success: function () {

                loadBugAttachedFiles();

            },

            error: function () {

                alert("Unable to remove file.");

            }

        });

    });

    // ====================================
    // RESTORE ATTACHED FILES
    // ====================================

    loadBugAttachedFiles();

});

</script>
</asp:Content>