<%@ Page Title="My Profile" Language="C#" MasterPageFile="~/Site.master" AutoEventWireup="true" CodeFile="Profile.aspx.cs" Inherits="Admin_Profile" %>
<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
<div class="page-header d-flex justify-content-between align-items-center">
    <div>
        <h4 class="mb-0"><i class="bi bi-person-circle me-2"></i>My Profile</h4>
        <nav aria-label="breadcrumb"><ol class="breadcrumb mb-0 small">
            <li class="breadcrumb-item"><a href="~/Dashboard/Dashboard.aspx" runat="server">Dashboard</a></li>
            <li class="breadcrumb-item active">My Profile</li>
        </ol></nav>
    </div>
</div>

<asp:Label ID="lblMessage" runat="server" Visible="false" CssClass="alert d-block mb-3"></asp:Label>

<div class="row">
    <div class="col-md-4">
        <div class="card mb-4">
            <div class="card-body text-center py-4">
                <div class="avatar-circle-lg mx-auto mb-3" id="avatarDisplay" runat="server"></div>
                <h5 class="mb-0" id="nameDisplay" runat="server"></h5>
                <p class="text-muted small mb-1" id="roleDisplay" runat="server"></p>
                <p class="text-muted small" id="deptDisplay" runat="server"></p>
                <span class="badge bg-success" id="statusBadge" runat="server">Active</span>
            </div>
            <div class="card-footer text-muted small text-center">
                Last Login: <span id="lastLoginDisplay" runat="server"></span>
            </div>
        </div>

        <div class="card">
            <div class="card-header"><h6 class="mb-0">Quick Stats</h6></div>
            <div class="card-body p-0">
                <ul class="list-group list-group-flush">
                    <li class="list-group-item d-flex justify-content-between">
                        <span class="text-muted">Tasks Assigned</span>
                        <strong><asp:Label ID="lblTaskCount" runat="server">0</asp:Label></strong>
                    </li>
                    <li class="list-group-item d-flex justify-content-between">
                        <span class="text-muted">Tasks Completed</span>
                        <strong><asp:Label ID="lblTaskDone" runat="server">0</asp:Label></strong>
                    </li>
                    <li class="list-group-item d-flex justify-content-between">
                        <span class="text-muted">CRs Assigned</span>
                        <strong><asp:Label ID="lblCRCount" runat="server">0</asp:Label></strong>
                    </li>
                    <li class="list-group-item d-flex justify-content-between">
                        <span class="text-muted">Hours Logged</span>
                        <strong><asp:Label ID="lblHours" runat="server">0</asp:Label></strong>
                    </li>
                </ul>
            </div>
        </div>
    </div>

    <div class="col-md-8">
        <div class="card">
            <div class="card-header"><h6 class="mb-0">Edit Profile</h6></div>
            <div class="card-body">
                <div class="row g-3">
                    <div class="col-md-6">
                        <label class="form-label">Full Name <span class="text-danger">*</span></label>
                        <asp:TextBox ID="txtFullName" runat="server" CssClass="form-control" MaxLength="100" />
                        <asp:RequiredFieldValidator runat="server" ControlToValidate="txtFullName" 
                            ErrorMessage="Full name is required." CssClass="text-danger small" Display="Dynamic" />
                    </div>
                    <div class="col-md-6">
                        <label class="form-label">Email <span class="text-danger">*</span></label>
                        <asp:TextBox ID="txtEmail" runat="server" CssClass="form-control" TextMode="Email" MaxLength="100" />
                    </div>
                    <div class="col-md-6">
                        <label class="form-label">Mobile</label>
                        <asp:TextBox ID="txtMobile" runat="server" CssClass="form-control" MaxLength="15" />
                    </div>
                    <div class="col-md-6">
                        <label class="form-label">Designation</label>
                        <asp:TextBox ID="txtDesignation" runat="server" CssClass="form-control" MaxLength="100" />
                    </div>
                    <div class="col-md-6">
                        <label class="form-label">Work Location</label>
                        <asp:DropDownList ID="ddlWorkLocation" runat="server" CssClass="form-select">
                            <asp:ListItem Value="Office">Office</asp:ListItem>
                            <asp:ListItem Value="Remote">Remote</asp:ListItem>
                            <asp:ListItem Value="Hybrid">Hybrid</asp:ListItem>
                        </asp:DropDownList>
                    </div>
                    <div class="col-md-6">
                        <label class="form-label">Username</label>
                        <asp:TextBox ID="txtUsername" runat="server" CssClass="form-control" ReadOnly="true" />
                    </div>
                    <div class="col-12">
                        <asp:Button ID="btnSave" runat="server" Text="Save Changes" CssClass="btn btn-primary" 
                            OnClick="btnSave_Click" />
                        <a href="~/Admin/ChangePassword.aspx" runat="server" class="btn btn-outline-secondary ms-2">
                            Change Password
                        </a>
                    </div>
                </div>
            </div>
        </div>

        <div class="card mt-4">
            <div class="card-header"><h6 class="mb-0">Recent Activity</h6></div>
            <div class="card-body p-0">
                <div class="table-responsive">
                    <asp:GridView ID="gvActivity" runat="server" CssClass="table table-hover mb-0"
                        AutoGenerateColumns="false" EmptyDataText="No recent activity.">
                        <Columns>
                           <asp:BoundField DataField="Action" HeaderText="Action" />
<asp:BoundField DataField="EntityType" HeaderText="Entity Type" />
<asp:BoundField DataField="EntityID" HeaderText="Entity ID" />
<asp:BoundField DataField="ActionOn" HeaderText="Date" />
                        </Columns>
                    </asp:GridView>
                </div>
            </div>
        </div>
    </div>
</div>
</asp:Content>
