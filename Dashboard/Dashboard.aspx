<%@ Page Language="C#" MasterPageFile="~/Site.master" AutoEventWireup="true"
         CodeFile="Dashboard.aspx.cs" Inherits="Dashboard_Dashboard" %>

<asp:Content ContentPlaceHolderID="PageTitle"   runat="server">Dashboard</asp:Content>
<asp:Content ContentPlaceHolderID="MainContent" runat="server">

<div class="breadcrumb-bar">
    <i class="fas fa-home me-1"></i> Dashboard
</div>
<div class="page-header">
    <h1><i class="fas fa-th-large me-2 text-primary"></i>Dashboard</h1>
    <div class="page-actions">
        <span class="text-muted" style="font-size:.78rem">
            <i class="fas fa-calendar me-1"></i><%= DateTime.Now.ToString("dddd, dd MMMM yyyy") %>
        </span>
    </div>
</div>

<!-- ── STAT CARDS ────────────────────────────────────────── -->
<div class="row g-3 mb-3">
    <div class="col-xl-2 col-md-4 col-6">
        <a href="../Projects/ChangeRequestList.aspx" class="text-decoration-none">
        <div class="stat-card h-100" style="border-left-color:#e74c3c">
            <div class="stat-icon" style="background:#e74c3c"><i class="fas fa-code-branch"></i></div>
            <div>
                <div class="stat-number text-danger"><asp:Label ID="lblOpenCRs" runat="server">0</asp:Label></div>
                <div class="stat-label">Open CRs</div>
            </div>
        </div></a>
    </div>
    <div class="col-xl-2 col-md-4 col-6">
        <a href="../Tasks/TaskList.aspx" class="text-decoration-none">
        <div class="stat-card h-100" style="border-left-color:#3498db">
            <div class="stat-icon" style="background:#3498db"><i class="fas fa-tasks"></i></div>
            <div>
                <div class="stat-number text-primary"><asp:Label ID="lblMyTasks" runat="server">0</asp:Label></div>
                <div class="stat-label">My Tasks</div>
            </div>
        </div></a>
    </div>
    <div class="col-xl-2 col-md-4 col-6">
        <a href="../Tasks/TaskList.aspx?filter=overdue" class="text-decoration-none">
        <div class="stat-card h-100" style="border-left-color:#f39c12">
            <div class="stat-icon" style="background:#f39c12"><i class="fas fa-exclamation-circle"></i></div>
            <div>
                <div class="stat-number text-warning"><asp:Label ID="lblOverdue" runat="server">0</asp:Label></div>
                <div class="stat-label">Overdue Tasks</div>
            </div>
        </div></a>
    </div>
    <div class="col-xl-2 col-md-4 col-6">
        <a href="../MeetingMinutes/MeetingList.aspx" class="text-decoration-none">
        <div class="stat-card h-100" style="border-left-color:#9b59b6">
            <div class="stat-icon" style="background:#9b59b6"><i class="fas fa-calendar-check"></i></div>
            <div>
                <div class="stat-number" style="color:#9b59b6"><asp:Label ID="lblMeetings" runat="server">0</asp:Label></div>
                <div class="stat-label">Open Meetings</div>
            </div>
        </div></a>
    </div>
    <div class="col-xl-2 col-md-4 col-6">
        <a href="../Discussions/DiscussionList.aspx" class="text-decoration-none">
        <div class="stat-card h-100" style="border-left-color:#1abc9c">
            <div class="stat-icon" style="background:#1abc9c"><i class="fas fa-comments"></i></div>
            <div>
                <div class="stat-number" style="color:#1abc9c"><asp:Label ID="lblDiscussions" runat="server">0</asp:Label></div>
                <div class="stat-label">Discussions</div>
            </div>
        </div></a>
    </div>
    <div class="col-xl-2 col-md-4 col-6">
        <a href="../Rollout/RolloutPlans.aspx" class="text-decoration-none">
        <div class="stat-card h-100" style="border-left-color:#2c3e50">
            <div class="stat-icon" style="background:#2c3e50"><i class="fas fa-store"></i></div>
            <div>
                <div class="stat-number text-dark"><asp:Label ID="lblStoresRolled" runat="server">0</asp:Label></div>
                <div class="stat-label">Stores Live</div>
            </div>
        </div></a>
    </div>
</div>

<!-- ── MAIN CONTENT GRID ─────────────────────────────────── -->
<div class="row g-3">

    <!-- My Tasks -->
    <div class="col-lg-6">
        <div class="card h-100">
            <div class="card-header justify-content-between">
                <span><i class="fas fa-tasks text-primary me-2"></i>My Open Tasks</span>
                <a href="../Tasks/TaskList.aspx" class="btn btn-sm btn-outline-primary">View All</a>
            </div>
            <div class="card-body p-0">
                <asp:GridView ID="gvMyTasks" runat="server" AutoGenerateColumns="false"
                    CssClass="table table-hover mb-0" GridLines="None"
                    EmptyDataText="<div class='empty-state'><i class='fas fa-check-circle'></i><p>No open tasks. Great job!</p></div>">
                    <Columns>
                        <asp:TemplateField HeaderText="Task">
                            <ItemTemplate>
                                <a href="../Tasks/TaskDetail.aspx?id=<%# Eval("TaskID") %>">
                                    <strong><%# Eval("TaskNumber") %></strong><br/>
                                    <small class="text-truncate-2" style="color:#555"><%# Eval("TaskTitle") %></small>
                                </a>
                            </ItemTemplate>
                        </asp:TemplateField>
                        <asp:TemplateField HeaderText="Priority">
                            <ItemTemplate>
                                <span class="priority-badge bg-<%# RetailITPortal.App_Code.Utilities.GetPriorityBadge(Eval("Priority").ToString()) %> text-white">
                                    <%# Eval("Priority") %>
                                </span>
                            </ItemTemplate>
                        </asp:TemplateField>
                        <asp:TemplateField HeaderText="Status">
                            <ItemTemplate>
                                <span class="stage-badge" style="background:<%# Eval("StageColor") %>">
                                    <%# Eval("StageName") %>
                                </span>
                            </ItemTemplate>
                        </asp:TemplateField>
                        <asp:TemplateField HeaderText="Due">
                            <ItemTemplate>
                                <small class='<%# IsOverdue(Eval("DueDate")) ? "text-danger fw-bold" : "text-muted" %>'>
                                    <%# RetailITPortal.App_Code.Utilities.FormatDate(Eval("DueDate")) %>
                                </small>
                            </ItemTemplate>
                        </asp:TemplateField>
                    </Columns>
                </asp:GridView>
            </div>
        </div>
    </div>

       
    <!-- Recent CRs -->
    <div class="col-lg-6">
        <div class="card h-100">
            <div class="card-header justify-content-between">
                <span><i class="fas fa-code-branch text-danger me-2"></i>Recent Change Requests</span>
                <a href="../Projects/ChangeRequestList.aspx" class="btn btn-sm btn-outline-danger">View All</a>
            </div>
            <div class="card-body p-0">
                <asp:GridView ID="gvRecentCRs" runat="server" AutoGenerateColumns="false"
                    CssClass="table table-hover mb-0" GridLines="None"
                    EmptyDataText="<div class='empty-state'><i class='fas fa-inbox'></i><p>No change requests.</p></div>">
                    <Columns>
                        <asp:TemplateField HeaderText="CR">
                            <ItemTemplate>
                                <a href="../Projects/CRDetail.aspx?id=<%# Eval("CRID") %>">
                                    <strong><%# Eval("CRNumber") %></strong><br/>
                                    <small class="text-truncate-2" style="color:#555"><%# Eval("CRTitle") %></small>
                                </a>
                            </ItemTemplate>
                        </asp:TemplateField>
                        <asp:TemplateField HeaderText="App">
                            <ItemTemplate><small><%# Eval("ApplicationName") %></small></ItemTemplate>
                        </asp:TemplateField>
                        <asp:TemplateField HeaderText="Stage">
                            <ItemTemplate>
                                <span class="stage-badge" style="background:<%# Eval("StageColor") %>">
                                    <%# Eval("StageName") %>
                                </span>
                            </ItemTemplate>
                        </asp:TemplateField>
                        <asp:TemplateField HeaderText="Priority">
                            <ItemTemplate>
                                <span class="priority-badge bg-<%# RetailITPortal.App_Code.Utilities.GetPriorityBadge(Eval("Priority").ToString()) %> text-white">
                                    <%# Eval("Priority") %>
                                </span>
                            </ItemTemplate>
                        </asp:TemplateField>
                    </Columns>
                </asp:GridView>
            </div>
        </div>
    </div>

            <!-- Team Work Progress -->
<div class="col-lg-12">
    <div class="card">
        <div class="card-header justify-content-between">
            <span>
                <i class="fas fa-users text-primary me-2"></i>
                Team Work Progress
            </span>

            <a href="../Tasks/TaskList.aspx"
               class="btn btn-sm btn-outline-primary">
                View All
            </a>
        </div>

        <div class="card-body p-0">

         <asp:GridView
                ID="gvTeamWork"
                runat="server"
                AutoGenerateColumns="False"
                CssClass="table table-hover mb-0"
                GridLines="None"
                EmptyDataText="<div class='empty-state'><i class='fas fa-users'></i><p>No active team work.</p></div>">

               <Columns>

    <asp:TemplateField HeaderText="Main Task">
    <ItemTemplate>

        <strong>
            <%# Eval("TaskTitle") %>
        </strong>

        <br />

        <small class="text-muted">
            <%# Eval("TaskNumber") %>
        </small>

    </ItemTemplate>
</asp:TemplateField>

    <asp:BoundField
        DataField="AssignedToName"
        HeaderText="Team Member" />

    <asp:BoundField
        DataField="SubTaskTitle"
        HeaderText="Sub Task" />

    <asp:BoundField
        DataField="DueDate"
        HeaderText="Due Date"
        DataFormatString="{0:dd-MMM-yyyy}" />

    <asp:TemplateField HeaderText="Status">
    <ItemTemplate>

        <span class='badge <%#
            Eval("Status").ToString() == "Completed"
                ? "bg-success"
            : Eval("Status").ToString() == "In Progress"
                ? "bg-primary"
            : Eval("Status").ToString() == "Pending"
                ? "bg-warning text-dark"
            : "bg-secondary"
        %>'>

            <%# Eval("Status") %>

        </span>

    </ItemTemplate>
</asp:TemplateField>
    <asp:TemplateField HeaderText="Action">
        <ItemTemplate>

            <a href='../Tasks/TaskDetail.aspx?id=<%# Eval("TaskID") %>'
               class="btn btn-sm btn-outline-primary">

                Open

            </a>

        </ItemTemplate>
    </asp:TemplateField>

</Columns>

            </asp:GridView>
           

        </div>
    </div>
</div>

        <!-- Recent Meetings -->
    <div class="col-lg-6">
        <div class="card">
            <div class="card-header justify-content-between">
                <span><i class="fas fa-calendar text-purple me-2"></i>Recent Meetings &amp; Action Items</span>
                <a href="../MeetingMinutes/MeetingList.aspx" class="btn btn-sm btn-outline-secondary">View All</a>
            </div>
            <div class="card-body p-0">
                <asp:GridView ID="gvMeetings" runat="server" AutoGenerateColumns="false"
                    CssClass="table table-hover mb-0" GridLines="None"
                    EmptyDataText="<div class='empty-state'><i class='fas fa-calendar-times'></i><p>No recent meetings.</p></div>">
                    <Columns>
                        <asp:TemplateField HeaderText="Meeting">
                            <ItemTemplate>
                                <a href="../MeetingMinutes/MeetingDetail.aspx?id=<%# Eval("MeetingID") %>">
                                    <strong><%# Eval("MeetingNumber") %></strong><br/>
                                    <small style="color:#555"><%# Eval("MeetingTitle") %></small>
                                </a>
                            </ItemTemplate>
                        </asp:TemplateField>
                        <asp:TemplateField HeaderText="Date">
                            <ItemTemplate><small><%# RetailITPortal.App_Code.Utilities.FormatDate(Eval("MeetingDate")) %></small></ItemTemplate>
                        </asp:TemplateField>
                        <asp:TemplateField HeaderText="Actions">
                            <ItemTemplate>
                                <span class="badge bg-warning text-dark"><%# Eval("OpenActions") %> open</span>
                            </ItemTemplate>
                        </asp:TemplateField>
                    </Columns>
                </asp:GridView>
            </div>
        </div>
    </div>

    <!-- Recent Discussions -->
    <div class="col-lg-6">
        <div class="card">
            <div class="card-header justify-content-between">
                <span><i class="fas fa-comments text-success me-2"></i>Open Discussions</span>
                <a href="../Discussions/DiscussionList.aspx" class="btn btn-sm btn-outline-success">View All</a>
            </div>
            <div class="card-body p-0">
                <asp:GridView ID="gvDiscussions" runat="server" AutoGenerateColumns="false"
                    CssClass="table table-hover mb-0" GridLines="None"
                    EmptyDataText="<div class='empty-state'><i class='fas fa-comment-slash'></i><p>No open discussions.</p></div>">
                    <Columns>
                        <asp:TemplateField HeaderText="Discussion">
                            <ItemTemplate>
                                <a href="../Discussions/DiscussionDetail.aspx?id=<%# Eval("DiscussionID") %>">
    <strong><%# Eval("DiscNumber") %></strong><br/>

    <small style="color:#555">
        <%# Eval("DiscTitle") %>
    </small>

    <br />

    <small class="text-muted">
        <%# Convert.ToDateTime(Eval("CreatedOn")).ToString("dd MMM yyyy, hh:mm tt") %>
    </small>
</a>
                            </ItemTemplate>
                        </asp:TemplateField>
                        <asp:TemplateField HeaderText="Category">
                            <ItemTemplate><span class="badge bg-secondary"><%# Eval("Category") %></span></ItemTemplate>
                        </asp:TemplateField>
                        <asp:TemplateField HeaderText="Stage">
                            <ItemTemplate>
                                <span class="stage-badge" style="background:<%# Eval("StageColor") %>"><%# Eval("StageName") %></span>
                            </ItemTemplate>
                        </asp:TemplateField>
                    </Columns>
                </asp:GridView>
            </div>
        </div>
    </div>


    <!-- CR Stage Distribution Chart -->
    <div class="col-lg-4">
        <div class="card">
            <div class="card-header"><i class="fas fa-chart-pie text-info me-2"></i>CR Stage Distribution</div>
            <div class="card-body">
                <canvas id="crStageChart" height="220"></canvas>
            </div>
        </div>
    </div>

    <!-- Weekly Activity -->
    <div class="col-lg-4">
        <div class="card">
            <div class="card-header"><i class="fas fa-chart-bar text-success me-2"></i>Weekly Activity</div>
            <div class="card-body">
                <canvas id="weeklyChart" height="220"></canvas>
            </div>
        </div>
    </div>

    <!-- Rollout Summary -->
    <div class="col-lg-4">
        <div class="card">
            <div class="card-header"><i class="fas fa-store text-warning me-2"></i>Latest Rollout Status</div>
            <div class="card-body p-0">
                <asp:Repeater ID="rptRolloutSummary" runat="server">
                    <HeaderTemplate><ul class="list-group list-group-flush"></HeaderTemplate>
                    <ItemTemplate>
                        <li class="list-group-item d-flex justify-content-between align-items-center py-2" style="font-size:.8rem">
                            <span><%# Eval("StageName") %></span>
                            <span class="badge rounded-pill" style="background:<%# Eval("StageColor") %>"><%# Eval("StoreCount") %></span>
                        </li>
                    </ItemTemplate>
                    <FooterTemplate></ul></FooterTemplate>
                </asp:Repeater>
                <asp:Label ID="lblNoRollout" runat="server" Visible="false"
                    CssClass="empty-state d-block p-3 text-muted text-center" style="font-size:.8rem">
                    No active rollout plans.
                </asp:Label>
            </div>
        </div>
    </div>

</div>

    


</asp:Content>

<asp:Content ContentPlaceHolderID="Scripts" runat="server">
<script>
// CR Stage Distribution
var crLabels = <%= CRStageLabels %>;
var crData   = <%= CRStageData %>;
var crColors = <%= CRStageColors %>;
if (crData.length > 0) {
    new Chart(document.getElementById('crStageChart'), {
        type: 'doughnut',
        data: { labels: crLabels, datasets: [{ data: crData, backgroundColor: crColors, borderWidth: 1 }] },
        options: { plugins: { legend: { position: 'right', labels: { font: { size: 10 }, boxWidth: 12 } } }, cutout: '60%' }
    });
}

// Weekly Activity
var wkLabels = <%= WeeklyLabels %>;
var wkCR     = <%= WeeklyCRData %>;
var wkTask   = <%= WeeklyTaskData %>;
new Chart(document.getElementById('weeklyChart'), {
    type: 'bar',
    data: {
        labels: wkLabels,
        datasets: [
            { label: 'CRs Moved', data: wkCR,   backgroundColor: 'rgba(231,76,60,.7)' },
            { label: 'Tasks Done', data: wkTask, backgroundColor: 'rgba(52,152,219,.7)' }
        ]
    },
    options: { scales: { y: { beginAtZero: true, ticks: { font:{size:10} } }, x: { ticks:{font:{size:10}} } },
               plugins: { legend: { labels: { font:{size:10}, boxWidth:12 } } } }
});
</script>
</asp:Content>
