<%@ Page Title="Log Bug / Issue" Language="C#" MasterPageFile="~/Site.master" AutoEventWireup="true" CodeFile="TaskAddBug.aspx.cs" Inherits="Projects_AddBug" %>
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

<asp:HiddenField ID="hftaskid" runat="server" />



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
                </div>
            </div>
        </div>
    </div>

    <div class="col-md-4">
        <div class="card">
            <div class="card-header"><h6 class="mb-0">Parent Task Info</h6></div>
            <div class="card-body small">
                <dl class="row mb-0">
                    <dt class="col-5 text-muted">Task#</dt>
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
