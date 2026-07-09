<%@ Page Title="Summary Report" Language="C#" MasterPageFile="~/Site.master" AutoEventWireup="true" CodeFile="Summary.aspx.cs" Inherits="Reports_Summary" %>
<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
<div class="page-header d-flex justify-content-between align-items-center">
    <div>
        <h4 class="mb-0"><i class="bi bi-bar-chart-line me-2"></i>Summary Report</h4>
        <nav aria-label="breadcrumb"><ol class="breadcrumb mb-0 small">
            <li class="breadcrumb-item"><a href="~/Dashboard/Dashboard.aspx" runat="server">Dashboard</a></li>
            <li class="breadcrumb-item active">Summary Report</li>
        </ol></nav>
    </div>
</div>

<!-- Filters -->
<div class="card mb-4">
    <div class="card-body">
        <div class="row g-3 align-items-end">
            <div class="col-md-3">
                <label class="form-label">Date Range</label>
                <asp:DropDownList ID="ddlDateRange" runat="server" CssClass="form-select" AutoPostBack="true" OnSelectedIndexChanged="ApplyFilters">
                    <asp:ListItem Value="30">Last 30 Days</asp:ListItem>
                    <asp:ListItem Value="90">Last 90 Days</asp:ListItem>
                    <asp:ListItem Value="180">Last 6 Months</asp:ListItem>
                    <asp:ListItem Value="365">Last 1 Year</asp:ListItem>
                    <asp:ListItem Value="0">All Time</asp:ListItem>
                </asp:DropDownList>
            </div>
            <div class="col-md-3">
                <label class="form-label">Department</label>
                <asp:DropDownList ID="ddlDepartment" runat="server" CssClass="form-select" AutoPostBack="true" OnSelectedIndexChanged="ApplyFilters">
                    <asp:ListItem Value="0">All Departments</asp:ListItem>
                </asp:DropDownList>
            </div>
        </div>
    </div>
</div>

<!-- KPI Cards -->
<div class="row g-3 mb-4">
    <div class="col-md-3">
        <div class="card stat-card border-primary">
            <div class="card-body">
                <div class="stat-label">Total CRs</div>
                <div class="stat-value"><asp:Label ID="lblTotalCRs" runat="server">0</asp:Label></div>
            </div>
        </div>
    </div>
    <div class="col-md-3">
        <div class="card stat-card border-success">
            <div class="card-body">
                <div class="stat-label">Completed CRs</div>
                <div class="stat-value text-success"><asp:Label ID="lblDoneCRs" runat="server">0</asp:Label></div>
            </div>
        </div>
    </div>
    <div class="col-md-3">
        <div class="card stat-card border-info">
            <div class="card-body">
                <div class="stat-label">Total Tasks</div>
                <div class="stat-value text-info"><asp:Label ID="lblTotalTasks" runat="server">0</asp:Label></div>
            </div>
        </div>
    </div>
    <div class="col-md-3">
        <div class="card stat-card border-warning">
            <div class="card-body">
                <div class="stat-label">Overdue Items</div>
                <div class="stat-value text-warning"><asp:Label ID="lblOverdue" runat="server">0</asp:Label></div>
            </div>
        </div>
    </div>
</div>

<div class="row g-4 mb-4">
    <div class="col-md-6">
        <div class="card h-100">
            <div class="card-header"><h6 class="mb-0">CR Status Distribution</h6></div>
            <div class="card-body"><canvas id="crStatusChart" height="250"></canvas></div>
        </div>
    </div>
    <div class="col-md-6">
        <div class="card h-100">
            <div class="card-header"><h6 class="mb-0">Task Status Distribution</h6></div>
            <div class="card-body"><canvas id="taskStatusChart" height="250"></canvas></div>
        </div>
    </div>
</div>

<div class="row g-4 mb-4">
    <div class="col-md-6">
        <div class="card h-100">
            <div class="card-header"><h6 class="mb-0">CRs by Priority</h6></div>
            <div class="card-body"><canvas id="crPriorityChart" height="250"></canvas></div>
        </div>
    </div>
    <div class="col-md-6">
        <div class="card h-100">
            <div class="card-header"><h6 class="mb-0">Monthly CR Trend</h6></div>
            <div class="card-body"><canvas id="crTrendChart" height="250"></canvas></div>
        </div>
    </div>
</div>

<!-- Detail Tables -->
<div class="row g-4">
    <div class="col-md-6">
        <div class="card">
            <div class="card-header"><h6 class="mb-0">CRs by Stage</h6></div>
            <div class="card-body p-0">
                <asp:GridView ID="gvCRStages" runat="server" CssClass="table table-sm mb-0"
                    AutoGenerateColumns="false">
                    <Columns>
                        <asp:BoundField DataField="StageName" HeaderText="Stage" />
                        <asp:BoundField DataField="Count" HeaderText="Count" />
                        <asp:TemplateField HeaderText="Bar">
                            <ItemTemplate>
                                <div class="progress" style="height:16px;">
                                    <div class="progress-bar" role="progressbar" 
                                         style='<%# "width:" + Eval("Count") + "%" %>'>

    <%# Eval("Count") %>%
                                </div>
                            </ItemTemplate>
                        </asp:TemplateField>
                    </Columns>
                </asp:GridView>
            </div>
        </div>
    </div>
    <div class="col-md-6">
        <div class="card">
            <div class="card-header"><h6 class="mb-0">CRs by Department</h6></div>
            <div class="card-body p-0">
                <asp:GridView ID="gvCRDepts" runat="server" CssClass="table table-sm mb-0"
                    AutoGenerateColumns="false">
                    <Columns>
                        <asp:BoundField DataField="DepartmentName" HeaderText="Department" />
                        <asp:BoundField DataField="Total" HeaderText="Total" />
                        <asp:BoundField DataField="Done" HeaderText="Done" />
                        <asp:BoundField DataField="InProgress" HeaderText="In Progress" />
                    </Columns>
                </asp:GridView>
            </div>
        </div>
    </div>
</div>

<asp:HiddenField ID="hfCRStatusData" runat="server" />
<asp:HiddenField ID="hfTaskStatusData" runat="server" />
<asp:HiddenField ID="hfCRPriorityData" runat="server" />
<asp:HiddenField ID="hfCRTrendData" runat="server" />

<script>
document.addEventListener('DOMContentLoaded', function () {
    var crStatus = JSON.parse(document.getElementById('<%= hfCRStatusData.ClientID %>').value || '{}');
    var taskStatus = JSON.parse(document.getElementById('<%= hfTaskStatusData.ClientID %>').value || '{}');
    var crPriority = JSON.parse(document.getElementById('<%= hfCRPriorityData.ClientID %>').value || '{}');
    var crTrend = JSON.parse(document.getElementById('<%= hfCRTrendData.ClientID %>').value || '{}');

    new Chart(document.getElementById('crStatusChart'), {
        type: 'doughnut',
        data: { labels: crStatus.labels, datasets: [{ data: crStatus.data, backgroundColor: ['#0d6efd','#198754','#ffc107','#dc3545','#6c757d','#0dcaf0','#fd7e14','#6610f2'] }] }
    });
    new Chart(document.getElementById('taskStatusChart'), {
        type: 'doughnut',
        data: { labels: taskStatus.labels, datasets: [{ data: taskStatus.data, backgroundColor: ['#0d6efd','#198754','#ffc107','#dc3545','#6c757d','#0dcaf0'] }] }
    });
    new Chart(document.getElementById('crPriorityChart'), {
        type: 'bar',
        data: { labels: crPriority.labels, datasets: [{ label: 'CRs', data: crPriority.data, backgroundColor: ['#198754','#ffc107','#fd7e14','#dc3545'] }] },
        options: { plugins: { legend: { display: false } } }
    });
    new Chart(document.getElementById('crTrendChart'), {
        type: 'line',
        data: { labels: crTrend.labels, datasets: [{ label: 'CRs Created', data: crTrend.data, borderColor: '#0d6efd', tension: 0.4, fill: false }] }
    });
});
</script>
</asp:Content>
