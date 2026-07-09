<%@ Page Title="Create User" Language="C#" MasterPageFile="~/Site.master" AutoEventWireup="true" CodeFile="CreateUser.aspx.cs" Inherits="Admin_CreateUser" %>
<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
<div class="page-header d-flex justify-content-between align-items-center mb-4">
  <div><h2 class="mb-0"><asp:Literal ID="litTitle" runat="server" Text="Create User" /></h2></div>
</div>
<asp:Panel ID="pnlError" runat="server" Visible="false" CssClass="alert alert-danger"><asp:Literal ID="litError" runat="server" /></asp:Panel>
<div class="card shadow-sm">
  <div class="card-body">
    <div class="row g-3">
      <div class="col-md-6">
        <label class="form-label fw-semibold">Full Name <span class="text-danger">*</span></label>
        <asp:TextBox ID="txtFullName" runat="server" CssClass="form-control" placeholder="e.g. John Doe" />
        <asp:RequiredFieldValidator runat="server" ControlToValidate="txtFullName" ErrorMessage="Name required" CssClass="text-danger small" Display="Dynamic" />
      </div>
      <div class="col-md-6">
        <label class="form-label fw-semibold">Username <span class="text-danger">*</span></label>
        <asp:TextBox ID="txtUsername" runat="server" CssClass="form-control" placeholder="e.g. john.doe" />
        <asp:RequiredFieldValidator runat="server" ControlToValidate="txtUsername" ErrorMessage="Username required" CssClass="text-danger small" Display="Dynamic" />
      </div>
      <div class="col-md-6">
        <label class="form-label fw-semibold">Email</label>
        <asp:TextBox ID="txtEmail" runat="server" CssClass="form-control" TextMode="Email" placeholder="john@company.com" />
      </div>
      <div class="col-md-6">
        <label class="form-label fw-semibold">Mobile</label>
        <asp:TextBox ID="txtMobile" runat="server" CssClass="form-control" placeholder="+91-9999999999" />
      </div>
      <div class="col-md-4">
        <label class="form-label fw-semibold">Role <span class="text-danger">*</span></label>
        <asp:DropDownList ID="ddlRole" runat="server" CssClass="form-select" />
      </div>
      <div class="col-md-4">
        <label class="form-label fw-semibold">Designation</label>
        <asp:TextBox ID="txtDesignation" runat="server" CssClass="form-control" placeholder="e.g. Senior Developer" />
      </div>
      <div class="col-md-4">
        <label class="form-label fw-semibold">Work Location</label>
        <asp:DropDownList ID="ddlLocation" runat="server" CssClass="form-select">
          <asp:ListItem>Office</asp:ListItem><asp:ListItem>Remote</asp:ListItem>
        </asp:DropDownList>
      </div>
      <div class="col-md-6" id="passwordDiv" runat="server">
        <label class="form-label fw-semibold">Password <span class="text-danger">*</span></label>
        <asp:TextBox ID="txtPassword" runat="server" CssClass="form-control" TextMode="Password" placeholder="Minimum 6 characters" />
      </div>
      <div class="col-md-6" id="confirmDiv" runat="server">
        <label class="form-label fw-semibold">Confirm Password <span class="text-danger">*</span></label>
        <asp:TextBox ID="txtConfirm" runat="server" CssClass="form-control" TextMode="Password" />
        <asp:CompareValidator runat="server" ControlToValidate="txtConfirm" ControlToCompare="txtPassword"
          ErrorMessage="Passwords do not match" CssClass="text-danger small" Display="Dynamic" />
      </div>
      <div class="col-12 text-end">
        <a href="UserList.aspx" class="btn btn-secondary me-2">Cancel</a>
        <asp:Button ID="btnSave" runat="server" Text="Create User" CssClass="btn btn-primary px-4" OnClick="btnSave_Click" />
      </div>
    </div>
  </div>
</div>
</asp:Content>
