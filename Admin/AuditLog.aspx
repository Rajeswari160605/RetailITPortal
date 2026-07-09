<%@ Page Title="Audit Log" Language="C#" MasterPageFile="~/Site.master" AutoEventWireup="true" CodeFile="AuditLog.aspx.cs" Inherits="Admin_AuditLog" %>
<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
<div class="page-header d-flex justify-content-between align-items-center">
    <div>
        <h4 class="mb-0"><i class="bi bi-journal-text me-2"></i>Audit Log</h4>
        <nav aria-label="breadcrumb"><ol class="breadcrumb mb-0 small">
            <li class="breadcrumb-item"><a href="~/Dashboard/Dashboard.aspx" runat="server">Dashboard</a></li>
            <li class="breadcrumb-item active">Audit Log</li>
        </ol></nav>
    </div>
</div>

<!-- Filters -->
<div class="card mb-4">
    <div class="card-body">
        <div class="row g-3 align-items-end">
            <div class="col-md-3">
                <label class="form-label">User</label>
                <asp:DropDownList ID="ddlUser" runat="server" CssClass="form-select">
                    <asp:ListItem Value="">All Users</asp:ListItem>
                </asp:DropDownList>
            </div>
            <div class="col-md-2">
                <label class="form-label">Entity Type</label>
                <asp:DropDownList ID="ddlEntityType" runat="server" CssClass="form-select">
                    <asp:ListItem Value="">All Types</asp:ListItem>
                    <asp:ListItem Value="ChangeRequest">Change Request</asp:ListItem>
                    <asp:ListItem Value="Task">Task</asp:ListItem>
                    <asp:ListItem Value="Meeting">Meeting</asp:ListItem>
                    <asp:ListItem Value="Discussion">Discussion</asp:ListItem>
                    <asp:ListItem Value="Project">Project</asp:ListItem>
                    <asp:ListItem Value="Rollout">Rollout</asp:ListItem>
                    <asp:ListItem Value="User">User</asp:ListItem>
                </asp:DropDownList>
            </div>
            <div class="col-md-2">
                <label class="form-label">From Date</label>
                <asp:TextBox ID="txtFromDate" runat="server" CssClass="form-control" TextMode="Date" />
            </div>
            <div class="col-md-2">
                <label class="form-label">To Date</label>
                <asp:TextBox ID="txtToDate" runat="server" CssClass="form-control" TextMode="Date" />
            </div>
            <div class="col-md-3">
                <label class="form-label">Search</label>
                <div class="input-group">
                    <asp:TextBox ID="txtSearch" runat="server" CssClass="form-control" placeholder="Action or reference..." />
                    <asp:Button ID="btnFilter" runat="server" Text="Filter" CssClass="btn btn-primary" OnClick="btnFilter_Click" />
                </div>
            </div>
        </div>
    </div>
</div>

<div class="card">
    <div class="card-body p-0">
        <div class="table-responsive">
            <asp:GridView ID="gvAudit" runat="server" CssClass="table table-hover mb-0 table-sm"
                AutoGenerateColumns="false" EmptyDataText="No audit records found.">
                <Columns>
                    <asp:BoundField DataField="ActionOn" HeaderText="Date/Time" DataFormatString="{0:dd-MMM-yyyy HH:mm:ss}" />
                    <asp:BoundField DataField="ActionOn" HeaderText="Date/Time" DataFormatString="{0:dd-MMM-yyyy HH:mm:ss}" />
                    <asp:BoundField DataField="FullName" HeaderText="User" />
                    <asp:BoundField DataField="Action" HeaderText="Action" />
                    <asp:BoundField DataField="EntityType" HeaderText="Entity" />
                    <asp:BoundField DataField="EntityID" HeaderText="Reference" />
                    <asp:BoundField DataField="IPAddress" HeaderText="IP Address" />
                    <asp:BoundField DataField="NewValue" HeaderText="Details" />
                </Columns>
            </asp:GridView>
        </div>
        <div class="p-3 border-top d-flex justify-content-between align-items-center">
            <asp:Label ID="lblCount" runat="server" CssClass="text-muted small"></asp:Label>
            <div>
                <asp:Button ID="btnPrev" runat="server" Text="← Prev" CssClass="btn btn-sm btn-outline-secondary" OnClick="btnPrev_Click" />
                <asp:Label ID="lblPage" runat="server" CssClass="mx-2 small"></asp:Label>
                <asp:Button ID="btnNext" runat="server" Text="Next →" CssClass="btn btn-sm btn-outline-secondary" OnClick="btnNext_Click" />
            </div>
        </div>
    </div>
</div>
</asp:Content>
