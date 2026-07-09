<%@ Page Title="New Discussion" Language="C#" MasterPageFile="~/Site.master" AutoEventWireup="true" CodeFile="CreateDiscussion.aspx.cs" Inherits="Discussions_CreateDiscussion" %>
<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
<div class="page-header d-flex justify-content-between align-items-center mb-4">
  <div><h2 class="mb-0"><i class="bi bi-chat-square-plus me-2"></i>Start New Discussion</h2></div>
</div>
<asp:Panel ID="pnlError" runat="server" Visible="false" CssClass="alert alert-danger"><asp:Literal ID="litError" runat="server" /></asp:Panel>
<div class="card shadow-sm">
  <div class="card-body">
    <div class="row g-3">
      <div class="col-md-8">
        <label class="form-label fw-semibold">Discussion Topic <span class="text-danger">*</span></label>
        <asp:TextBox ID="txtTitle" runat="server" CssClass="form-control" placeholder="What do you want to discuss?" />
        <asp:RequiredFieldValidator runat="server" ControlToValidate="txtTitle" ErrorMessage="Topic required" CssClass="text-danger small" Display="Dynamic" />
      </div>
      <div class="col-md-2">
        <label class="form-label fw-semibold">Priority</label>
        <asp:DropDownList ID="ddlPriority" runat="server" CssClass="form-select">
          <asp:ListItem>Low</asp:ListItem><asp:ListItem Selected="True">Medium</asp:ListItem>
          <asp:ListItem>High</asp:ListItem><asp:ListItem>Critical</asp:ListItem>
        </asp:DropDownList>
      </div>
      <div class="col-md-2">
        <label class="form-label fw-semibold">Department</label>
        <asp:DropDownList ID="ddlDept" runat="server" CssClass="form-select" />
      </div>
      <div class="col-md-6">
        <label class="form-label fw-semibold">Link to Project</label>
        <asp:DropDownList ID="ddlProject" runat="server" CssClass="form-select select2" />
      </div>
      <div class="col-md-6">
        <label class="form-label fw-semibold">Link to Change Request</label>
        <asp:DropDownList ID="ddlCR" runat="server" CssClass="form-select select2" />
      </div>
      <div class="col-12">
        <label class="form-label fw-semibold">Description / Context</label>
        <asp:TextBox ID="txtDescription" runat="server" CssClass="form-control" TextMode="MultiLine" Rows="6" placeholder="Provide context, background, questions or points for discussion..." />
      </div>
      <div class="col-12">
        <label class="form-label fw-semibold">Tag Team Members</label>
        <asp:CheckBoxList ID="cblParticipants" runat="server" RepeatLayout="Flow" RepeatDirection="Horizontal" />
      </div>
      <div class="col-12 text-end">
        <a href="DiscussionList.aspx" class="btn btn-secondary me-2">Cancel</a>
        <asp:Button ID="btnSave" runat="server" Text="Start Discussion" CssClass="btn btn-primary px-4" OnClick="btnSave_Click" />
      </div>
    </div>
  </div>
</div>
</asp:Content>
