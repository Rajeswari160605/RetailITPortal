<%@ Page Title="Project Detail" Language="C#" MasterPageFile="~/Site.master"
    AutoEventWireup="true"
    CodeFile="ProjectDetail.aspx.cs"
    Inherits="Projects_ProjectDetail" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">

<div class="page-header d-flex justify-content-between align-items-center mb-3">
    <div>
        <h2 class="mb-0">
            <asp:Literal ID="litName" runat="server" />
        </h2>

        <div class="mt-1">
            <asp:Literal ID="litBadge" runat="server" />
        </div>
    </div>

    <div>
        <asp:HyperLink ID="lnkEdit"
            runat="server"
            CssClass="btn btn-outline-primary btn-sm me-2">
            <i class="bi bi-pencil me-1"></i>Edit
        </asp:HyperLink>

        <a href="ProjectList.aspx"
           class="btn btn-outline-secondary btn-sm">
            <i class="bi bi-arrow-left me-1"></i>Back
        </a>
    </div>
</div>

<div class="row g-4">

    <!-- LEFT -->
    <div class="col-lg-8">

        <!-- OVERVIEW -->
        <div class="card shadow-sm mb-4">

            <div class="card-header fw-semibold">
                Project Overview
            </div>

            <div class="card-body">

                <p class="text-muted">
                    <asp:Literal ID="litDesc" runat="server" />
                </p>

                <div class="row g-2 mt-1">

                    <div class="col-md-4">
                        <small class="text-muted d-block">Manager</small>
                        <strong>
                            <asp:Literal ID="litManager" runat="server" />
                        </strong>
                    </div>

                    <div class="col-md-4">
                        <small class="text-muted d-block">Department</small>
                        <strong>
                            <asp:Literal ID="litDept" runat="server" />
                        </strong>
                    </div>

                    <div class="col-md-4">
                        <small class="text-muted d-block">Start Date</small>
                        <strong>
                            <asp:Literal ID="litStart" runat="server" />
                        </strong>
                    </div>

                    <div class="col-md-4">
                        <small class="text-muted d-block">Target End</small>
                        <strong>
                            <asp:Literal ID="litEnd" runat="server" />
                        </strong>
                    </div>

                    <div class="col-md-4">
                        <small class="text-muted d-block">Budget</small>
                        <strong>
                            <asp:Literal ID="litBudget" runat="server" />
                        </strong>
                    </div>

                </div>

            </div>
        </div>

        <!-- TABS -->
        <ul class="nav nav-tabs mb-0">

            <li class="nav-item">
                <a class="nav-link active"
                   data-bs-toggle="tab"
                   href="#tabCRs">
                    Change Requests
                </a>
            </li>

            <li class="nav-item">
                <a class="nav-link"
                   data-bs-toggle="tab"
                   href="#tabTasks">
                    Tasks
                </a>
            </li>

            <li class="nav-item">
                <a class="nav-link"
                   data-bs-toggle="tab"
                   href="#tabMeetings">
                    Meetings
                </a>
            </li>

        </ul>

        <div class="tab-content border border-top-0 rounded-bottom p-3 bg-white shadow-sm">

            <!-- CRS -->
            <div class="tab-pane fade show active" id="tabCRs">

                <div class="d-flex justify-content-end mb-2">
                    <a href="CreateCR.aspx?projectid=<%= Request.QueryString["id"] %>"
                       class="btn btn-outline-primary btn-sm">
                        <i class="bi bi-plus me-1"></i>Add CR
                    </a>
                </div>

                <asp:GridView ID="gvCRs"
                    runat="server"
                    CssClass="table table-sm table-hover"
                    AutoGenerateColumns="false"
                    EmptyDataText="No change requests."
                    GridLines="None">

                    <Columns>

                        <asp:TemplateField HeaderText="CR #">
                            <ItemTemplate>
                                <a href="CRDetail.aspx?id=<%# Eval("CRID") %>">
                                    <%# Eval("CRNumber") %>
                                </a>
                            </ItemTemplate>
                        </asp:TemplateField>

                        <asp:BoundField DataField="Title"
                            HeaderText="Title" />

                        <asp:TemplateField HeaderText="Stage">
                            <ItemTemplate>

                                <span class="badge"
                                      style='background:<%# Eval("StageColor") %>'>

                                    <%# Eval("StageName") %>

                                </span>

                            </ItemTemplate>
                        </asp:TemplateField>

                        <asp:BoundField DataField="AssigneeName"
                            HeaderText="Assignee" />

                    </Columns>

                </asp:GridView>

            </div>

            <!-- TASKS -->
            <div class="tab-pane fade" id="tabTasks">

                <div class="d-flex justify-content-end mb-2">
                    <a href="/Tasks/CreateTask.aspx?projectid=<%= Request.QueryString["id"] %>"
                       class="btn btn-outline-primary btn-sm">
                        <i class="bi bi-plus me-1"></i>Add Task
                    </a>
                </div>

                <asp:GridView ID="gvTasks"
                    runat="server"
                    CssClass="table table-sm table-hover"
                    AutoGenerateColumns="false"
                    EmptyDataText="No tasks."
                    GridLines="None">

                    <Columns>

                        <asp:TemplateField HeaderText="Task #">
                            <ItemTemplate>
                                <a href="/Tasks/TaskDetail.aspx?id=<%# Eval("TaskID") %>">
                                    <%# Eval("TaskNumber") %>
                                </a>
                            </ItemTemplate>
                        </asp:TemplateField>

                        <asp:BoundField DataField="Title"
                            HeaderText="Title" />

                        <asp:TemplateField HeaderText="Stage">
                            <ItemTemplate>

                                <span class="badge"
                                      style='background:<%# Eval("StageColor") %>'>

                                    <%# Eval("StageName") %>

                                </span>

                            </ItemTemplate>
                        </asp:TemplateField>

                        <asp:BoundField DataField="AssigneeName"
                            HeaderText="Assignee" />

                        <asp:BoundField DataField="DueDate"
                            HeaderText="Due"
                            DataFormatString="{0:dd-MMM-yyyy}" />

                    </Columns>

                </asp:GridView>

            </div>

            <!-- MEETINGS -->
            <div class="tab-pane fade" id="tabMeetings">

                <asp:GridView ID="gvMeetings"
                    runat="server"
                    CssClass="table table-sm table-hover"
                    AutoGenerateColumns="false"
                    EmptyDataText="No meetings."
                    GridLines="None">

                    <Columns>

                        <asp:TemplateField HeaderText="Meeting #">
                            <ItemTemplate>

                                <a href="/MeetingMinutes/MeetingDetail.aspx?id=<%# Eval("MeetingID") %>">

                                    <%# Eval("MeetingNumber") %>

                                </a>

                            </ItemTemplate>
                        </asp:TemplateField>

                        <asp:BoundField DataField="Title"
                            HeaderText="Title" />

                        <asp:BoundField DataField="MeetingDate"
                            HeaderText="Date"
                            DataFormatString="{0:dd-MMM-yyyy}" />

                        <asp:BoundField DataField="OrganizerName"
                            HeaderText="Organizer" />

                    </Columns>

                </asp:GridView>

            </div>

        </div>

    </div>

    <!-- RIGHT -->
    <div class="col-lg-4">

        <div class="card shadow-sm">

            <div class="card-header fw-semibold">
                Project Stats
            </div>

            <div class="card-body">

                <div class="d-flex justify-content-between small mb-2">
                    <span class="text-muted">Total CRs</span>
                    <strong>
                        <asp:Literal ID="litCRCount" runat="server" />
                    </strong>
                </div>

                <div class="d-flex justify-content-between small mb-2">
                    <span class="text-muted">Total Tasks</span>
                    <strong>
                        <asp:Literal ID="litTaskCount" runat="server" />
                    </strong>
                </div>

                <div class="d-flex justify-content-between small mb-2">
                    <span class="text-muted">Open Tasks</span>
                    <strong>
                        <asp:Literal ID="litOpenTasks" runat="server" />
                    </strong>
                </div>

                <div class="d-flex justify-content-between small mb-2">
                    <span class="text-muted">Hours Logged</span>
                    <strong>
                        <asp:Literal ID="litHours" runat="server" />
                    </strong>
                </div>

                <hr />

                <div class="d-flex justify-content-between small mb-1">
                    <span class="text-muted">Created</span>
                    <strong>
                        <asp:Literal ID="litCreated" runat="server" />
                    </strong>
                </div>

            </div>

        </div>

    </div>
    <div class="card shadow-sm mt-4">

    <div class="card-header">
        <h5 class="mb-0">
            <i class="bi bi-grid"></i>
            Application Details
        </h5>
    </div>

    <div class="card-body p-0">

        <asp:GridView
            ID="gvApplications"
            runat="server"
            AutoGenerateColumns="false"
            CssClass="table table-bordered table-hover mb-0"
            EmptyDataText="No Application Details Available">

            <Columns>

                <asp:BoundField
                    HeaderText="Application"
                    DataField="ApplicationName" />

                <asp:BoundField
                    HeaderText="Module"
                    DataField="ModuleName" />

                <asp:BoundField
                    HeaderText="Sub Module"
                    DataField="SubModuleName" />

                <asp:BoundField
                    HeaderText="Hosted Server"
                    DataField="HostedServer" />

                <asp:BoundField
                    HeaderText="Database Server"
                    DataField="DatabaseServer" />

                <asp:BoundField
                    HeaderText="Schema"
                    DataField="SchemaName" />

            </Columns>

        </asp:GridView>

    </div>
        <!-- ========================================== -->
<!-- PROJECT DOCUMENTS -->
<!-- ========================================== -->

<div class="card shadow-sm mt-4">

    <div class="card-header">
        <h5 class="mb-0">
            <i class="bi bi-paperclip"></i>
            Project Documents
        </h5>
    </div>

    <div class="card-body">

        <asp:GridView
    ID="gvProjectDocuments"
    runat="server"
    AutoGenerateColumns="false"
    CssClass="table table-bordered table-hover"
    EmptyDataText="No Documents Available"
    OnRowCommand="gvProjectDocuments_RowCommand">
            <Columns>

                <asp:BoundField
                    DataField="OriginalFileName"
                    HeaderText="File Name" />

                <asp:BoundField
                    DataField="UploadedOn"
                    HeaderText="Uploaded On"
                    DataFormatString="{0:dd-MMM-yyyy HH:mm}" />

                <asp:TemplateField HeaderText="Action">
    <ItemTemplate>

       

        <asp:LinkButton
            ID="btnDownload"
            runat="server"
            CssClass="btn btn-success btn-sm"
            CommandName="Download"
            CommandArgument='<%# Eval("DocumentID") %>'>

            <i class="fas fa-download"></i> Download

        </asp:LinkButton>

    </ItemTemplate>
</asp:TemplateField>

            </Columns>

        </asp:GridView>

    </div>

</div>

</div>
</div>

</asp:Content>