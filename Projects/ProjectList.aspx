<%@ Page Title="Projects" Language="C#" MasterPageFile="~/Site.master" AutoEventWireup="true" CodeFile="ProjectList.aspx.cs" Inherits="Projects_ProjectList" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">

<div class="page-header d-flex justify-content-between align-items-center mb-4">
    <div>
        <h2 class="mb-0">
            <i class="bi bi-folder2 me-2"></i>Projects
        </h2>

        <nav aria-label="breadcrumb">
            <ol class="breadcrumb mb-0 mt-1">
                <li class="breadcrumb-item">
                    <a href="/Dashboard/Dashboard.aspx">Dashboard</a>
                </li>
                <li class="breadcrumb-item active">Projects</li>
            </ol>
        </nav>
    </div>

    <asp:HyperLink ID="lnkNew"
        runat="server"
        NavigateUrl="CreateProject.aspx"
        CssClass="btn btn-primary">
        <i class="bi bi-plus-lg me-1"></i>New Project
    </asp:HyperLink>
</div>

<div class="card shadow-sm mb-4">
    <div class="card-body py-2">
        <div class="row g-2 align-items-end">

            <!-- Status -->
            <div class="col-md-2">
                <label class="form-label small mb-1">Status</label>

                <asp:DropDownList ID="ddlStatus"
                    runat="server"
                    CssClass="form-select form-select-sm">

                    <asp:ListItem Value="">All</asp:ListItem>
                    <asp:ListItem Value="New">New</asp:ListItem>
                    <asp:ListItem Value="In Progress">In Progress</asp:ListItem>
                    <asp:ListItem Value="On Hold">On Hold</asp:ListItem>
                    <asp:ListItem Value="Completed">Completed</asp:ListItem>

                </asp:DropDownList>
            </div>

            <!-- Department -->
            <div class="col-md-2">
                <label class="form-label small mb-1">Department</label>
                <asp:DropDownList ID="ddlDept"
                    runat="server"
                    CssClass="form-select form-select-sm" />
            </div>

            <!-- Search -->
            <div class="col-md-4">
                <label class="form-label small mb-1">Search</label>

                <asp:TextBox ID="txtSearch"
                    runat="server"
                    CssClass="form-control form-control-sm"
                    placeholder="Project name..." />
            </div>

            <!-- Buttons -->
            <div class="col-md-2 d-flex gap-1">
                <asp:Button ID="btnFilter"
                    runat="server"
                    Text="Filter"
                    CssClass="btn btn-primary btn-sm"
                    OnClick="btnFilter_Click" />

                <asp:Button ID="btnReset"
                    runat="server"
                    Text="Reset"
                    CssClass="btn btn-outline-secondary btn-sm"
                    OnClick="btnReset_Click" />
            </div>
           

        </div>
    </div>
</div>
    <asp:Panel ID="pnlNoProjects" runat="server" Visible="false" CssClass="text-center py-5">
    <i class="bi bi-folder-x display-4 text-muted"></i>
    <h5 class="mt-3 text-muted">No Projects Assigned</h5>
    <p class="text-muted">
        You don't have any projects assigned yet.
    </p>
</asp:Panel>



<asp:Repeater ID="rptProjects" runat="server">

    <HeaderTemplate>
        <div class="row g-3">
    </HeaderTemplate>

    <ItemTemplate>

        <div class="col-md-4">
            <div class="card shadow-sm h-100">

                <div class="card-body">

                    <div class="d-flex justify-content-between align-items-start mb-2">

                        <span class="badge bg-success">
                            <%# Eval("ProjectStatus") %>
                        </span>

                        <small class="text-muted">
                            <%# Eval("StartDate", "{0:yyyy-MM-dd}") %>
                        </small>

                    </div>

                    <h6 class="mb-1">
                        <a href='ProjectDetail.aspx?id=<%# Eval("ProjectID") %>'
                            class="text-decoration-none">

                            <%# Eval("ProjectName") %>

                        </a>
                    </h6>

                    <p class="text-muted small mb-2">
                        <%# Eval("Description") != DBNull.Value
                        ? Eval("Description").ToString().Length > 80
                        ? Eval("Description").ToString().Substring(0,80) + "..."
                        : Eval("Description").ToString()
                        : "" %>
                    </p>

                    <div class="small">
                        <span class="text-muted me-3">
                            <i class="bi bi-kanban me-1"></i>
                            <%# Eval("CRCount") %> CRs
                        </span>

                        <span class="text-muted me-3">
                            <i class="bi bi-check2 me-1"></i>
                            <%# Eval("TaskCount") %> Tasks
                        </span>
                    </div>

                    <div class="mt-2 small">
                        <span class="text-muted">Manager: </span>
                        <strong><%# Eval("ManagerName") %></strong>
                    </div>

                </div>

                <div class="card-footer bg-transparent py-2 text-end">
                    <a href='ProjectDetail.aspx?id=<%# Eval("ProjectID") %>'
                        class="btn btn-outline-primary btn-sm">
                        View
                    </a>
                </div>

            </div>
        </div>

    </ItemTemplate>

    <FooterTemplate>
        </div>
    </FooterTemplate>

</asp:Repeater>


</asp:Content>