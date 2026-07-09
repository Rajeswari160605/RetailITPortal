<%@ Page Title="Productivity Report" Language="C#" MasterPageFile="~/Site.master" AutoEventWireup="true" CodeFile="Productivity.aspx.cs" Inherits="Reports_Productivity" %>
<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
<div class="page-header d-flex justify-content-between align-items-center">
    <div>
        <h4 class="mb-0"><i class="bi bi-person-check me-2"></i>Productivity Report</h4>
        <nav aria-label="breadcrumb"><ol class="breadcrumb mb-0 small">
            <li class="breadcrumb-item"><a href="~/Dashboard/Dashboard.aspx" runat="server">Dashboard</a></li>
            <li class="breadcrumb-item active">Productivity</li>
        </ol></nav>
    </div>
</div>

<!-- Filters -->
<div class="card mb-4">
    <div class="card-body">
        <div class="row g-3 align-items-end">
            <div class="col-md-3">
                <label class="form-label">Date Range</label>
                <asp:DropDownList ID="ddlDateRange" runat="server" CssClass="form-select">
                    <asp:ListItem Value="30">Last 30 Days</asp:ListItem>
                    <asp:ListItem Value="90">Last 90 Days</asp:ListItem>
                    <asp:ListItem Value="180">Last 6 Months</asp:ListItem>
                    <asp:ListItem Value="365">Last 1 Year</asp:ListItem>
                    <asp:ListItem Value="0">All Time</asp:ListItem>
                </asp:DropDownList>
            </div>
            <div class="col-md-3">
                <label class="form-label">Team Member</label>
                <asp:DropDownList ID="ddlUser" runat="server" CssClass="form-select">
                    <asp:ListItem Value="0">All Members</asp:ListItem>
                </asp:DropDownList>
            </div>
            <div class="col-md-2">
                <asp:Button ID="btnFilter" runat="server" Text="Generate" CssClass="btn btn-primary" OnClick="btnFilter_Click" />
            </div>
        </div>
    </div>
</div>

<!-- Team Productivity Table -->
<div class="card mb-4">
    <div class="card-header"><h6 class="mb-0">Team Productivity Summary</h6></div>
    <div class="card-body p-0">
        <div class="table-responsive">
            <asp:GridView ID="gvProductivity" runat="server" CssClass="table table-hover mb-0"
                AutoGenerateColumns="false" EmptyDataText="No data found.">
                <Columns>
                    <asp:BoundField DataField="FullName" HeaderText="Team Member" />
                    <asp:BoundField DataField="WorkLocation" HeaderText="Location" />
                    <asp:BoundField DataField="TasksAssigned" HeaderText="Tasks Assigned" />
                    <asp:BoundField DataField="TasksCompleted" HeaderText="Tasks Done" />
                    <asp:TemplateField HeaderText="Completion %">
                        <ItemTemplate>
                            <div class="progress" style="height:18px; min-width:80px;">
                                <div class="progress-bar bg-success" style='width:<%# Eval("CompletionPct") %>%'>
                                    <%# Eval("CompletionPct") %>%
                                </div>
                            </div>
                        </ItemTemplate>
                    </asp:TemplateField>
                    <asp:BoundField DataField="CRsAssigned" HeaderText="CRs Assigned" />
                    <asp:BoundField DataField="HoursLogged" HeaderText="Hours Logged" DataFormatString="{0:F1}" />
                    <asp:BoundField DataField="OverdueTasks" HeaderText="Overdue" />
                </Columns>
            </asp:GridView>
        </div>
    </div>
</div>

<!-- Charts Row -->
<div class="row g-4 mb-4">
    <div class="col-md-6">
        <div class="card h-100">
            <div class="card-header"><h6 class="mb-0">Tasks Completed per Member</h6></div>
            <div class="card-body"><canvas id="tasksChart" height="280"></canvas></div>
        </div>
    </div>
    <div class="col-md-6">
        <div class="card h-100">
            <div class="card-header"><h6 class="mb-0">Hours Logged per Member</h6></div>
            <div class="card-body"><canvas id="hoursChart" height="280"></canvas></div>
        </div>
    </div>
</div>

<!-- Time Log Details -->
<div class="card">
    <div class="card-header"><h6 class="mb-0">Time Log Details</h6></div>
    <div class="card-body p-0">
        <div class="table-responsive">
            <asp:GridView ID="gvTimeLogs" runat="server" CssClass="table table-sm mb-0"
                AutoGenerateColumns="false" EmptyDataText="No time logs found.">
                <Columns>
                    <asp:BoundField DataField="LogDate" HeaderText="Date" DataFormatString="{0:dd-MMM-yyyy}" />
                    <asp:BoundField DataField="FullName" HeaderText="User" />
                    <asp:BoundField DataField="EntityType" HeaderText="Type" />
                    <asp:BoundField DataField="EntityReference" HeaderText="Reference" />
                    <asp:BoundField DataField="Hours" HeaderText="Hours" DataFormatString="{0:F1}" />
                    <asp:BoundField DataField="Description" HeaderText="Work Done" />
                </Columns>
            </asp:GridView>
        </div>
    </div>
</div>

<asp:HiddenField ID="hfTasksData" runat="server" />
<asp:HiddenField ID="hfHoursData" runat="server" />

<script>
document.addEventListener('DOMContentLoaded', function () {
    var tasksData = JSON.parse(document.getElementById('<%= hfTasksData.ClientID %>').value || '{"labels":[],"data":[]}');
    var hoursData = JSON.parse(document.getElementById('<%= hfHoursData.ClientID %>').value || '{"labels":[],"data":[]}');

    new Chart(document.getElementById('tasksChart'), {
        type: 'bar',
        data: { labels: tasksData.labels, datasets: [{ label: 'Tasks Completed', data: tasksData.data, backgroundColor: '#198754' }] },
        options: { indexAxis: 'y', plugins: { legend: { display: false } } }
    });
    new Chart(document.getElementById('hoursChart'), {
        type: 'bar',
        data: { labels: hoursData.labels, datasets: [{ label: 'Hours', data: hoursData.data, backgroundColor: '#0d6efd' }] },
        options: { indexAxis: 'y', plugins: { legend: { display: false } } }
    });
});
</script>
</asp:Content>
