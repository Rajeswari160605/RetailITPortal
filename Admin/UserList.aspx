<%@ Page Title="User Management" Language="C#" MasterPageFile="~/Site.master" AutoEventWireup="true" CodeFile="UserList.aspx.cs" Inherits="Admin_UserList" %>
<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
<div class="page-header d-flex justify-content-between align-items-center mb-4">
  <div><h2 class="mb-0"><i class="bi bi-people me-2"></i>Users</h2></div>
  <a href="CreateUser.aspx" class="btn btn-primary"><i class="bi bi-person-plus me-1"></i>New User</a>
</div>
<div class="card shadow-sm">
  <div class="card-body p-0">
    <asp:GridView ID="gvUsers" runat="server" CssClass="table table-hover mb-0" AutoGenerateColumns="false"
      EmptyDataText="No users found." GridLines="None" OnRowCommand="gvUsers_RowCommand">
    <Columns>
  <asp:BoundField DataField="FullName" HeaderText="Name" />
  <asp:BoundField DataField="Username" HeaderText="Username" />
  <asp:BoundField DataField="Email" HeaderText="Email" />
  
  <asp:BoundField DataField="Designation" HeaderText="Designation" />

  <asp:TemplateField HeaderText="Location">
    <ItemTemplate>
      <span class='badge <%# Eval("WorkLocation").ToString()=="Remote"?"bg-info text-dark":"bg-secondary" %>'>
        <%# Eval("WorkLocation") %>
      </span>
    </ItemTemplate>
  </asp:TemplateField>

  <asp:TemplateField HeaderText="Status">
    <ItemTemplate>
      <span class='badge <%# Eval("IsActive").ToString()=="True"?"bg-success":"bg-danger" %>'>
        <%# Eval("IsActive").ToString()=="True"?"Active":"Inactive" %>
      </span>
    </ItemTemplate>
  </asp:TemplateField>

  <asp:TemplateField HeaderText="">
    <ItemTemplate>
      <a href="CreateUser.aspx?edit=<%# Eval("UserID") %>" class="btn btn-outline-primary btn-sm me-1">Edit</a>
      <asp:LinkButton runat="server"
        CommandName="ToggleActive"
        CommandArgument='<%# Eval("UserID")+"|"+Eval("IsActive") %>'
        CssClass='btn btn-sm <%# Eval("IsActive").ToString()=="True"?"btn-outline-danger":"btn-outline-success" %>'
        OnClientClick="return confirmAction('Toggle user status?')">
        <%# Eval("IsActive").ToString()=="True"?"Deactivate":"Activate" %>
      </asp:LinkButton>
    </ItemTemplate>
  </asp:TemplateField>
</Columns>
    </asp:GridView>
  </div>
</div>
</asp:Content>
