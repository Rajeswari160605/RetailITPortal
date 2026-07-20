<%@ Page Language="C#" MasterPageFile="~/Site.master" AutoEventWireup="true"
         CodeFile="CRDetail.aspx.cs" Inherits="Projects_CRDetail" %>

<asp:Content ContentPlaceHolderID="PageTitle" runat="server">CR Detail</asp:Content>
<asp:Content ContentPlaceHolderID="MainContent" runat="server">

<div class="breadcrumb-bar">
    <a href="../Dashboard/Dashboard.aspx">Home</a> /
    <a href="ChangeRequestList.aspx">Change Requests</a> /
    <asp:Label ID="lblCRNumber" runat="server" />
</div>
<div class="page-header">
    <h1><i class="fas fa-code-branch me-2 text-danger"></i>
        <asp:Label ID="lblTitle" runat="server" /></h1>
    <div class="page-actions">
        <a href="EditCR.aspx?id=<%= CRID %>" class="btn btn-sm btn-outline-secondary"><i class="fas fa-edit me-1"></i>Edit</a>
        <asp:Button ID="btnMovePrev" runat="server" Text="← Previous Stage" CssClass="btn btn-sm btn-outline-warning" OnClick="btnMovePrev_Click" Visible="false" />
    </div>
</div>

<div class="row g-3">
    <!-- Left: Main Info -->
    <div class="col-lg-8">

        <!-- Info Card -->
        <div class="card mb-3">
            <div class="card-header"><i class="fas fa-info-circle me-2"></i>CR Information</div>
            <div class="card-body">
                <div class="row g-3">
                    <div class="col-md-3"><small class="text-muted d-block">CR Number</small><strong><asp:Label ID="lblCRNum2" runat="server" /></strong></div>
                    <div class="col-md-3"><small class="text-muted d-block">Application</small><asp:Label ID="lblApp" runat="server" /></div>
                    <div class="col-md-3"><small class="text-muted d-block">App Type</small><asp:Label ID="lblAppType" runat="server" /></div>
                    <div class="col-md-3"><small class="text-muted d-block">Priority</small>
                        <span id="spnPriority" runat="server" class="priority-badge text-white"></span>
                    </div>
                    <div class="col-md-3"><small class="text-muted d-block">Department</small><asp:Label ID="lblDept" runat="server" /></div>
                    <div class="col-md-3"><small class="text-muted d-block">Requested By</small><asp:Label ID="lblRequester" runat="server" /></div>
                    <div class="col-md-3"><small class="text-muted d-block">Assigned To</small><asp:Label ID="lblAssignee" runat="server" /></div>
                    <div class="col-md-3"><small class="text-muted d-block">Project</small><asp:Label ID="lblProject" runat="server" /></div>
                    <div class="col-md-3"><small class="text-muted d-block">Planned Delivery</small><asp:Label ID="lblDelivery" runat="server" /></div>
                    <div class="col-md-3"><small class="text-muted d-block">Actual Delivery</small><asp:Label ID="lblActualDel" runat="server" /></div>
                    <div class="col-md-3"><small class="text-muted d-block">Est. Hours</small><asp:Label ID="lblEstHrs" runat="server" /></div>
                    <div class="col-md-3"><small class="text-muted d-block">Actual Hours</small><asp:Label ID="lblActHrs" runat="server" /></div>
                    <div class="col-12"><small class="text-muted d-block">Description</small>
                        <div class="p-2 bg-light rounded mt-1" style="white-space:pre-wrap;font-size:.82rem">
                            <asp:Label ID="lblDescription" runat="server" />
                        </div>
                    </div>
                </div>
            </div>
        </div>

        <!-- Application summary table -->

<div class="card mb-3">

    <div class="card-header">
        <strong>Application Details Summary</strong>
    </div>

    <div class="card-body p-0">

        <asp:GridView
            ID="gvApplicationSummary"
            runat="server"
            AutoGenerateColumns="false"
            CssClass="table table-bordered table-hover mb-0"
            GridLines="None">

            <Columns>

                <asp:BoundField DataField="ApplicationName" HeaderText="Application" />

                <asp:BoundField DataField="ModuleName" HeaderText="Module" />

                <asp:BoundField DataField="SubModuleName" HeaderText="Sub Module" />

                <asp:BoundField DataField="HostedServer" HeaderText="Hosted Server" />

                <asp:BoundField DataField="DatabaseServer" HeaderText="Database Server" />

                <asp:BoundField DataField="SchemaName" HeaderText="Schema" />

            </Columns>

        </asp:GridView>

    </div>

</div>

        <!-- Tabs -->
        <ul class="nav nav-tabs" id="crTabs">
            <li class="nav-item"><a class="nav-link active" data-bs-toggle="tab" href="#tabBugs">
                <i class="fas fa-bug me-1"></i>Bugs/Issues (<asp:Label ID="lblBugCount" runat="server" Text="0" />)</a></li>
            <li class="nav-item"><a class="nav-link" data-bs-toggle="tab" href="#tabComments">
                <i class="fas fa-comments me-1"></i>Comments</a></li>
            <li class="nav-item"><a class="nav-link" data-bs-toggle="tab" href="#tabTimeLogs">
                <i class="fas fa-clock me-1"></i>Time Logs</a></li>
        </ul>
        <div style="display:none">
    <asp:Label ID="lblTestTab" runat="server" />
</div>

        <div class="tab-content border border-top-0 rounded-bottom bg-white p-3">

            <!-- Bugs Tab -->
            <div id="tabBugs" class="tab-pane fade show active">
                <div class="d-flex justify-content-end mb-2">
                    <asp:Button ID="btnAddBug" runat="server" Text="+ Add Bug/Issue" CssClass="btn btn-sm btn-danger" OnClick="btnAddBug_Click" />
                </div>
                <asp:GridView ID="gvBugs" runat="server" AutoGenerateColumns="false"
                    CssClass="table table-sm table-hover" GridLines="None"
                    EmptyDataText="<div class='empty-state py-3'><i class='fas fa-check'></i><p>No bugs logged.</p></div>">
                    <Columns>
                        <asp:TemplateField HeaderText="Bug #">
    <ItemTemplate>
        <a href='../Tasks/TaskDetail.aspx?id=<%# Eval("TaskID") %>'
           class="fw-semibold text-decoration-none"
           title="Open Task">
            <%# Eval("BugNumber") %>
        </a>
    </ItemTemplate>
</asp:TemplateField>
                      <asp:TemplateField HeaderText="Title">
    <ItemTemplate>
        <a href='../Tasks/TaskDetail.aspx?id=<%# Eval("TaskID") %>'
           class="text-decoration-none text-dark"
           title="Open Task">
            <%# Eval("BugTitle") %>
        </a>
    </ItemTemplate>
</asp:TemplateField>
                        <asp:TemplateField HeaderText="Severity">
                            <ItemTemplate>
                                <span class="priority-badge bg-<%# RetailITPortal.App_Code.Utilities.GetPriorityBadge(Eval("Severity").ToString()) %> text-white">
                                    <%# Eval("Severity") %>
                                </span>
                            </ItemTemplate>
                        </asp:TemplateField>
                        <asp:BoundField DataField="BugType"  HeaderText="Type" />
                        <asp:BoundField DataField="Status"   HeaderText="Status" />
                        <asp:BoundField DataField="AssigneeName" HeaderText="Assigned To" />
                        <asp:TemplateField HeaderText="Reported">
                            <ItemTemplate><small><%# RetailITPortal.App_Code.Utilities.FormatDate(Eval("ReportedOn")) %></small></ItemTemplate>
                        </asp:TemplateField>
                        <asp:TemplateField HeaderText="Action">
    <ItemTemplate>
        <a href='../Tasks/TaskDetail.aspx?id=<%# Eval("TaskID") %>'
           class="btn btn-sm btn-outline-primary">
            <i class="fas fa-edit me-1"></i>Update Status
        </a>
    </ItemTemplate>
</asp:TemplateField>
                    </Columns>
                </asp:GridView>
            </div>

            <!-- Comments Tab -->
            <div id="tabComments" class="tab-pane fade">
                <asp:Repeater ID="rptComments" runat="server">
                    <ItemTemplate>
                        <div class="comment-box">
                            <div class="d-flex align-items-center gap-2 mb-1">
                                <div class="avatar" style="width:26px;height:26px;font-size:.6rem">
                                    <%# GetInitials(Eval("AddedByName").ToString()) %>
                                </div>
                                <span class="comment-author"><%# Eval("AddedByName") %></span>
                                <small class="comment-time ms-auto"><%# RetailITPortal.App_Code.Utilities.FormatDateTime(Eval("AddedOn")) %></small>
                            </div>
                            <div class="comment-text"><%# Server.HtmlEncode(Eval("CommentText").ToString()) %></div>
                        </div>
                    </ItemTemplate>
                </asp:Repeater>
                <div class="mt-3">
                    <asp:TextBox ID="txtComment" runat="server" TextMode="MultiLine" Rows="3"
                        CssClass="form-control form-control-sm" placeholder="Add a comment..." />
                    <asp:Button ID="btnAddComment" runat="server" Text="Post Comment"
                        CssClass="btn btn-sm btn-primary mt-2" OnClick="btnAddComment_Click" />
                </div>
            </div>

            <!-- Time Logs Tab -->
            <div id="tabTimeLogs" class="tab-pane fade">
                <div class="d-flex justify-content-end mb-2">
                    <button type="button" class="btn btn-sm btn-outline-primary btn-log-hours"
                        data-entity-id="<%= CRID %>" data-entity-type="CR">
                        <i class="fas fa-plus me-1"></i>Log Hours
                    </button>
                </div>
                <asp:GridView ID="gvTimeLogs" runat="server" AutoGenerateColumns="false"
                    CssClass="table table-sm" GridLines="None"
                    EmptyDataText="<div class='text-muted text-center p-3'>No time logged yet.</div>">
                    <Columns>
                        <asp:TemplateField HeaderText="Date"><ItemTemplate><%# RetailITPortal.App_Code.Utilities.FormatDate(Eval("LogDate")) %></ItemTemplate></asp:TemplateField>
                        <asp:BoundField DataField="UserName"   HeaderText="User" />
                        <asp:BoundField DataField="HoursSpent" HeaderText="Hours" />
                        <asp:BoundField DataField="Activity"   HeaderText="Activity" />
                        <asp:BoundField DataField="Notes"      HeaderText="Notes" />
                    </Columns>
                </asp:GridView>
            </div>
        </div>

    </div>

    <!-- Right: Workflow -->
    <div class="col-lg-4">

        <!-- Current Stage -->
        <div class="card mb-3">
            <div class="card-header"><i class="fas fa-flag me-2"></i>Current Stage</div>
            <div class="card-body text-center">
                <div class="stage-badge px-3 py-2 mb-2" id="spnCurrentStage" runat="server" style="font-size:.9rem"></div>
                <div class="text-muted mb-3" style="font-size:.75rem">
                    Last updated: <asp:Label ID="lblLastUpdated" runat="server" />
                </div>
                <!-- Move to next stage buttons -->
                <asp:Repeater ID="rptNextStages" runat="server">
                    <ItemTemplate>
                        <button type="button" class="btn btn-sm w-100 mb-1 btn-move-stage"
                            style="background:<%# Eval("StageColor") %>;border-color:<%# Eval("StageColor") %>;color:#fff"
                            data-stage="<%# Eval("StageID") %>" data-name="<%# Eval("StageName") %>">
                            <i class="fas fa-arrow-right me-1"></i><%# Eval("StageName") %>
                        </button>
                    </ItemTemplate>
                </asp:Repeater>
                <asp:Label ID="lblNoTransition" runat="server" Visible="false"
                    CssClass="text-success d-block mt-2" style="font-size:.8rem">
                    <i class="fas fa-check-circle me-1"></i>This CR is completed.
                </asp:Label>
            </div>
        </div>

        <!-- Stage Transition Modal -->
        <div class="modal fade" id="stageModal" tabindex="-1">
            <div class="modal-dialog modal-sm">
                <div class="modal-content">
                    <div class="modal-header"><h6 class="modal-title">Move Stage</h6>
                        <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                    </div>
                    <div class="modal-body">
                        <p class="mb-2" style="font-size:.82rem">Move to: <strong><span id="lblStageName"></span></strong></p>
                        <asp:HiddenField ID="hdnToStage" runat="server" />
                        <label style="font-size:.78rem">Notes (optional)</label>
                        <asp:TextBox ID="txtStageNote" runat="server" TextMode="MultiLine" Rows="3" CssClass="form-control form-control-sm" />
                        <label class="mt-2" style="font-size:.78rem">Hours Spent in Current Stage</label>
                        <asp:TextBox ID="txtStageHours" runat="server" CssClass="form-control form-control-sm" placeholder="0.0" />
                    </div>
                    <div class="modal-footer py-2">
                        <asp:Button ID="btnConfirmStage" runat="server" Text="Confirm Move" CssClass="btn btn-primary btn-sm" OnClick="btnConfirmStage_Click" />
                        <button type="button" class="btn btn-secondary btn-sm" data-bs-dismiss="modal">Cancel</button>
                    </div>
                </div>
            </div>
        </div>

        <!-- Workflow Timeline -->
        <div class="card">
            <div class="card-header"><i class="fas fa-history me-2"></i>Stage History</div>
            <div class="card-body">
                <div class="workflow-timeline">
                    <asp:Repeater ID="rptHistory" runat="server">
                        <ItemTemplate>
                            <div class="wf-item">
                                <div class="wf-dot" style="background:<%# Eval("ToStageColor") %>">
                                    <i class="fas fa-check" style="font-size:.6rem"></i>
                                </div>
                                <div class="wf-body">
                                    <div class="wf-stage"><%# Eval("ToStageName") %></div>
                                    <div class="wf-meta">
                                        by <%# Eval("ChangedByName") %> &bull;
                                        <%# RetailITPortal.App_Code.Utilities.FormatDateTime(Eval("ChangedOn")) %>
                                        <%# Eval("TimeSpentHours") != DBNull.Value ? " &bull; " + Eval("TimeSpentHours") + "h" : "" %>
                                    </div>
                                    <%# !string.IsNullOrEmpty(Eval("ChangeNote").ToString()) ?
                                        "<div class='wf-note'>" + Server.HtmlEncode(Eval("ChangeNote").ToString()) + "</div>" : "" %>
                                </div>
                            </div>
                        </ItemTemplate>
                    </asp:Repeater>
                </div>
            </div>
        </div>

    </div>
</div>

<!-- Hours Log Modal -->
<div class="modal fade" id="hoursModal" tabindex="-1">
    <div class="modal-dialog">
        <div class="modal-content">
            <div class="modal-header"><h6 class="modal-title">Log Hours</h6>
                <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
            </div>
            <div class="modal-body">
                <asp:HiddenField ID="hdnLogEntityId"   runat="server" />
                <asp:HiddenField ID="hdnLogEntityType" runat="server" />
                <div class="mb-2">
                    <label class="form-label">Date</label>
                    <asp:TextBox ID="txtLogDate" runat="server" TextMode="Date" CssClass="form-control form-control-sm" />
                </div>
                <div class="mb-2">
                    <label class="form-label">Hours</label>
                    <asp:TextBox ID="txtLogHours" runat="server" CssClass="form-control form-control-sm" placeholder="e.g. 2.5" />
                </div>
                <div class="mb-2">
                    <label class="form-label">Activity</label>
                    <asp:TextBox ID="txtLogActivity" runat="server" CssClass="form-control form-control-sm" />
                </div>
                <div class="mb-2">
                    <label class="form-label">Notes</label>
                    <asp:TextBox ID="txtLogNotes" runat="server" TextMode="MultiLine" Rows="2" CssClass="form-control form-control-sm" />
                </div>
            </div>
            <div class="modal-footer py-2">
                <asp:Button ID="btnSaveLog" runat="server" Text="Save Log" CssClass="btn btn-primary btn-sm" OnClick="btnSaveLog_Click" />
                <button type="button" class="btn btn-secondary btn-sm" data-bs-dismiss="modal">Cancel</button>
            </div>
        </div>
    </div>
</div>

     
     


    <script>

document.addEventListener("DOMContentLoaded", function () {

    var buttons =
        document.querySelectorAll(".btn-move-stage");

    buttons.forEach(function (btn) {

        btn.addEventListener("click", function () {

            var stageId =
                this.getAttribute("data-stage");

            var stageName =
                this.getAttribute("data-name");

            // SET HIDDEN FIELD

            document.getElementById(
                "<%= hdnToStage.ClientID %>"
            ).value = stageId;

            // SET MODAL LABEL

            document.getElementById(
                "lblStageName"
            ).innerText = stageName;

            // OPEN MODAL

            var modal =
                new bootstrap.Modal(
                    document.getElementById("stageModal")
                );

            modal.show();

        });

    });
    // ==========================================
    // OPEN REQUESTED TAB
    // ==========================================

    var activeTab = '<%= ViewState["ActiveTab"] ?? "" %>';


    if (activeTab === "comments") {

        var commentsTab =
            document.querySelector('#crTabs a[href="#tabComments"]');

        new bootstrap.Tab(commentsTab).show();

        setTimeout(function () {

            document.getElementById("tabComments")
                .scrollIntoView({
                    behavior: "smooth",
                    block: "start"
                });

        }, 300);

    }
    else if (activeTab === "timelogs") {

        var timeLogsTab =
            document.querySelector('#crTabs a[href="#tabTimeLogs"]');

        new bootstrap.Tab(timeLogsTab).show();

        setTimeout(function () {

            document.getElementById("tabTimeLogs")
                .scrollIntoView({
                    behavior: "smooth",
                    block: "start"
                });

        }, 300);

    }
    else if (activeTab === "bugs") {

        var bugsTab =
            document.querySelector('#crTabs a[href="#tabBugs"]');

        new bootstrap.Tab(bugsTab).show();

        setTimeout(function () {

            document.getElementById("tabBugs")
                .scrollIntoView({
                    behavior: "smooth",
                    block: "start"
                });

        }, 300);

    }


});

        
    
        

    </script>

</asp:Content>
