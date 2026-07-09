<%@ Page Title="Change Password" Language="C#" MasterPageFile="~/Site.master" AutoEventWireup="true" CodeFile="ChangePassword.aspx.cs" Inherits="Admin_ChangePassword" %>
<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
<div class="page-header">
    <h4 class="mb-0"><i class="bi bi-lock me-2"></i>Change Password</h4>
    <nav aria-label="breadcrumb"><ol class="breadcrumb mb-0 small">
        <li class="breadcrumb-item"><a href="~/Dashboard/Dashboard.aspx" runat="server">Dashboard</a></li>
        <li class="breadcrumb-item"><a href="~/Admin/Profile.aspx" runat="server">Profile</a></li>
        <li class="breadcrumb-item active">Change Password</li>
    </ol></nav>
</div>

<div class="row justify-content-center">
    <div class="col-md-5">
        <div class="card">
            <div class="card-header"><h6 class="mb-0">Update Your Password</h6></div>
            <div class="card-body">
                <asp:Label ID="lblMessage" runat="server" Visible="false" CssClass="alert d-block mb-3"></asp:Label>

                <div class="mb-3">
                    <label class="form-label">Current Password <span class="text-danger">*</span></label>
                    <asp:TextBox ID="txtCurrentPassword" runat="server" CssClass="form-control" TextMode="Password" />
                    <asp:RequiredFieldValidator runat="server" ControlToValidate="txtCurrentPassword"
                        ErrorMessage="Current password is required." CssClass="text-danger small" Display="Dynamic" />
                </div>
                <div class="mb-3">
                    <label class="form-label">New Password <span class="text-danger">*</span></label>
                    <asp:TextBox ID="txtNewPassword" runat="server" CssClass="form-control" TextMode="Password" />
                    <asp:RequiredFieldValidator runat="server" ControlToValidate="txtNewPassword"
                        ErrorMessage="New password is required." CssClass="text-danger small" Display="Dynamic" />
                    <div class="form-text">Minimum 8 characters.</div>
                </div>
                <div class="mb-3">
                    <label class="form-label">Confirm New Password <span class="text-danger">*</span></label>
                    <asp:TextBox ID="txtConfirmPassword" runat="server" CssClass="form-control" TextMode="Password" />
                    <asp:RequiredFieldValidator runat="server" ControlToValidate="txtConfirmPassword"
                        ErrorMessage="Please confirm password." CssClass="text-danger small" Display="Dynamic" />
                    <asp:CompareValidator runat="server" ControlToValidate="txtConfirmPassword"
                        ControlToCompare="txtNewPassword" ErrorMessage="Passwords do not match."
                        CssClass="text-danger small" Display="Dynamic" />
                </div>
                <div class="d-flex gap-2">
                    <asp:Button ID="btnChange" runat="server" Text="Change Password" CssClass="btn btn-primary" OnClick="btnChange_Click" />
                    <a href="~/Admin/Profile.aspx" runat="server" class="btn btn-outline-secondary">Cancel</a>
                </div>
            </div>
        </div>
    </div>
</div>
</asp:Content>
