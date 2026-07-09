<%@ Page Language="C#" MasterPageFile="~/Site.master" AutoEventWireup="true"
         CodeFile="TaskList.aspx.cs" Inherits="Tasks_TaskList" %>

<asp:Content ContentPlaceHolderID="PageTitle" runat="server">Tasks</asp:Content>
<asp:Content ContentPlaceHolderID="MainContent" runat="server">

<div class="breadcrumb-bar"><a href="../Dashboard/Dashboard.aspx">Home</a> / Tasks</div>
<div class="page-header">
    <h1><i class="fas fa-tasks me-2 text-primary"></i>Tasks</h1>
    <div class="page-actions">
        <a href="CreateTask.aspx" class="btn btn-primary btn-sm"><i class="fas fa-plus me-1"></i>New Task</a>
    </div>
</div>

<div class="filter-bar">
    <div class="row g-2 align-items-end">
        <div class="col-md-3">
           <asp:TextBox ID="txtSearch" runat="server"
    CssClass="form-control form-control-sm table-search"
    placeholder="Search tasks..." />
        </div>
        <div class="col-md-2">
            <asp:DropDownList ID="ddlStage" runat="server" CssClass="form-select form-select-sm" AutoPostBack="true" OnSelectedIndexChanged="Filter_Changed" />
        </div>
        <div class="col-md-2">
            <asp:DropDownList ID="ddlPriority" runat="server" CssClass="form-select form-select-sm" AutoPostBack="true" OnSelectedIndexChanged="Filter_Changed">
                <asp:ListItem Value="">All Priorities</asp:ListItem>
                <asp:ListItem>Critical</asp:ListItem><asp:ListItem>High</asp:ListItem>
                <asp:ListItem>Medium</asp:ListItem><asp:ListItem>Low</asp:ListItem>
            </asp:DropDownList>
        </div>
        <div class="col-md-2">
            <asp:DropDownList ID="ddlView" runat="server" CssClass="form-select form-select-sm" AutoPostBack="true" OnSelectedIndexChanged="Filter_Changed">
                <asp:ListItem Value="my">My Tasks</asp:ListItem>
                <asp:ListItem Value="all">All Tasks</asp:ListItem>
                <asp:ListItem Value="overdue">Overdue</asp:ListItem>
            </asp:DropDownList>
        </div>
        <div class="col-md-2">
            <asp:Label ID="lblAssignee" runat="server" Text="Assignee" />
            <asp:DropDownList ID="ddlAssignee" runat="server" CssClass="form-select form-select-sm" AutoPostBack="true" OnSelectedIndexChanged="Filter_Changed" />
        </div>
        <div class="col-md-1 text-end">
            <asp:LinkButton ID="btnReset" runat="server" CssClass="btn btn-sm btn-outline-secondary" OnClick="btnReset_Click"><i class="fas fa-undo"></i></asp:LinkButton>
        </div>
    </div>
</div>

<div class="card">
    <div class="card-header">
        <i class="fas fa-list me-1"></i><asp:Label ID="lblCount" runat="server" Text="Tasks" />
    </div>
    <div class="table-responsive">
        <asp:GridView ID="gvTask" runat="server" AutoGenerateColumns="false"
            CssClass="table table-hover mb-0" GridLines="None"
            EmptyDataText="<div class='empty-state py-4'><i class='fas fa-check-circle fa-2x'></i><p>No tasks found.</p></div>">
            <RowStyle CssClass="" />
            <Columns>
                <asp:TemplateField HeaderText="Task">
                    <ItemTemplate>
                        <a href="TaskDetail.aspx?id=<%# Eval("TaskID") %>">
                            <strong><%# Eval("TaskNumber") %></strong><br/>
                            <small class="text-truncate-2" style="color:#555;max-width:240px;display:block"><%# Eval("TaskTitle") %></small>
                        </a>
                    </ItemTemplate>
                </asp:TemplateField>
                <asp:TemplateField HeaderText="Priority">
                    <ItemTemplate>
                        <span class="priority-badge bg-<%# Eval("Priority") %> text-black"><%# Eval("Priority") %></span>
                    </ItemTemplate>
                </asp:TemplateField>
                <asp:TemplateField HeaderText="Status">
                    <ItemTemplate>
                        <span class="stage-badge'style="background:<%# Eval("StageColor") %>'><%# Eval("StageName") %></span>
                    </ItemTemplate>
                </asp:TemplateField>
                <asp:TemplateField HeaderText="Assigned To">
                   <ItemTemplate>
    <div class='d-flex align-items-center gap-1'>
        

        <small>
            <%# Eval("AssigneeNames") %>
        </small>
    </div>
</ItemTemplate>
                </asp:TemplateField>
                <asp:TemplateField HeaderText="Due Date">
                   <ItemTemplate>
    <small class='<%# IsOverdue(Eval("DueDate"), false) 
        ? "text-danger fw-bold" 
        : "text-muted" %>'>

        <%# Eval("DueDate", "{0:yyyy-MM-dd}") %>

    </small>
</ItemTemplate>
                </asp:TemplateField>
                <asp:TemplateField HeaderText="CR/Project">
                    <ItemTemplate>
                        <small><%# Eval("CRNumber") %></small>
                        <%# Eval("ProjectTitle") != DBNull.Value
 ? "<br/><small class='text-muted'>" + Eval("ProjectTitle") + "</small>"
 : "" %>
                    </ItemTemplate>
                </asp:TemplateField>
                <asp:TemplateField HeaderText="Created">
                    <ItemTemplate><small class="text-muted"><%# Eval("CreatedOn", "{0:yyyy-MM-dd}") %></small></ItemTemplate>
                </asp:TemplateField>
                <asp:TemplateField HeaderText="" ItemStyle-Width="60px">
                    <ItemTemplate>
                        <a href="TaskDetail.aspx?id=<%# Eval("TaskID") %>" class="btn btn-sm btn-outline-primary btn-icon"><i class="fas fa-eye"></i></a>
                    </ItemTemplate>
                </asp:TemplateField>
            </Columns>
        </asp:GridView>
    </div>
</div>
</asp:Content>
