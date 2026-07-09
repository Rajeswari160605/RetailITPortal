<%@ Page Title="Workflow Configuration" Language="C#" MasterPageFile="~/Site.master"
    AutoEventWireup="true" CodeFile="WorkflowConfig.aspx.cs"
    Inherits="Workflow_WorkflowConfig" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">

<div class="page-header d-flex justify-content-between align-items-center">
    <div>
        <h4 class="mb-0">
            <i class="bi bi-diagram-2 me-2"></i>Workflow Configuration
        </h4>

        <nav aria-label="breadcrumb">
            <ol class="breadcrumb mb-0 small">
                <li class="breadcrumb-item">
                    <a href="~/Dashboard/Dashboard.aspx" runat="server">Dashboard</a>
                </li>
                <li class="breadcrumb-item active">Workflow Config</li>
            </ol>
        </nav>
    </div>
</div>

<asp:Label ID="lblMessage"
    runat="server"
    Visible="false"
    CssClass="alert d-block mb-3">
</asp:Label>

<!-- Tabs -->
<ul class="nav nav-tabs mb-4" id="workflowTabs">
    <li class="nav-item">
        <button class="nav-link active"
            data-bs-toggle="tab"
            data-bs-target="#tabCR">
            Change Request
        </button>
    </li>

    <li class="nav-item">
        <button class="nav-link"
            data-bs-toggle="tab"
            data-bs-target="#tabTask">
            Task
        </button>
    </li>

    <li class="nav-item">
        <button class="nav-link"
            data-bs-toggle="tab"
            data-bs-target="#tabMeeting">
            Meeting
        </button>
    </li>

    <li class="nav-item">
        <button class="nav-link"
            data-bs-toggle="tab"
            data-bs-target="#tabDiscussion">
            Discussion
        </button>
    </li>

    <li class="nav-item">
        <button class="nav-link"
            data-bs-toggle="tab"
            data-bs-target="#tabRollout">
            Rollout
        </button>
    </li>
</ul>

<div class="tab-content">

    <!-- CR -->
    <div class="tab-pane fade show active" id="tabCR">

        <div class="card">
            <div class="card-header d-flex justify-content-between align-items-center">
                <h6 class="mb-0">Change Request Stages</h6>
                <small class="text-muted">
                    Workflow stages
                </small>
            </div>

            <div class="card-body p-0">
                <div class="table-responsive">

                    <asp:GridView ID="gvCR"
    runat="server"
    CssClass="table table-sm mb-0"
    AutoGenerateColumns="false">

                        <Columns>

                            <asp:BoundField DataField="StageOrder"
                                HeaderText="#" />

                            <asp:BoundField DataField="StageName"
                                HeaderText="Stage Name" />

                            <asp:TemplateField HeaderText="Final">
                                <ItemTemplate>

                                    <span class='badge <%# (bool)Eval("IsFinal") ? "bg-success" : "bg-secondary" %>'>

                                        <%# (bool)Eval("IsFinal") ? "Yes" : "No" %>

                                    </span>

                                </ItemTemplate>
                            </asp:TemplateField>

                        </Columns>

                    </asp:GridView>

                </div>
            </div>
        </div>

        <!-- Transition -->
        <div class="card mt-4">

            <div class="card-header">
                <h6 class="mb-0">Transition Map</h6>
            </div>

            <div class="card-body p-0">

                <div class="table-responsive">

                    <asp:GridView ID="gvCRTransitions"
                        runat="server"
                        CssClass="table table-sm mb-0"
                        AutoGenerateColumns="false">

                        <Columns>

                            <asp:BoundField DataField="FromStage"
                                HeaderText="From Stage" />

                            <asp:BoundField DataField="ToStage"
                                HeaderText="To Stage" />

                            <asp:BoundField DataField="TransitionLabel"
                                HeaderText="Button Label" />

                        </Columns>

                    </asp:GridView>

                </div>

            </div>

        </div>

    </div>

    <!-- TASK -->
    <div class="tab-pane fade" id="tabTask">

        <div class="card">

            <div class="card-header">
                <h6 class="mb-0">Task Stages</h6>
            </div>

            <div class="card-body p-0">

                <asp:GridView ID="gvTask"
                    runat="server"
                    CssClass="table table-sm mb-0"
                    AutoGenerateColumns="false">

                    <Columns>

                        <asp:BoundField DataField="StageOrder"
                            HeaderText="#" />

                        <asp:BoundField DataField="StageName"
                            HeaderText="Stage Name" />

                        <asp:TemplateField HeaderText="Final">
                            <ItemTemplate>

                                <span class='badge <%# (bool)Eval("IsFinal") ? "bg-success" : "bg-secondary" %>'>

                                    <%# (bool)Eval("IsFinal") ? "Yes" : "No" %>

                                </span>

                            </ItemTemplate>
                        </asp:TemplateField>

                    </Columns>

                </asp:GridView>

            </div>

        </div>

    </div>

    <!-- MEETING -->
    <div class="tab-pane fade" id="tabMeeting">

        <div class="card">

            <div class="card-header">
                <h6 class="mb-0">Meeting Stages</h6>
            </div>

            <div class="card-body p-0">

                <asp:GridView ID="gvMeeting"
                    runat="server"
                    CssClass="table table-sm mb-0"
                    AutoGenerateColumns="false">

                    <Columns>

                        <asp:BoundField DataField="StageOrder"
                            HeaderText="#" />

                        <asp:BoundField DataField="StageName"
                            HeaderText="Stage Name" />

                        <asp:TemplateField HeaderText="Final">
                            <ItemTemplate>

                                <span class='badge <%# (bool)Eval("IsFinal") ? "bg-success" : "bg-secondary" %>'>

                                    <%# (bool)Eval("IsFinal") ? "Yes" : "No" %>

                                </span>

                            </ItemTemplate>
                        </asp:TemplateField>

                    </Columns>

                </asp:GridView>

            </div>

        </div>

    </div>

    <!-- DISCUSSION -->
    <div class="tab-pane fade" id="tabDiscussion">

        <div class="card">

            <div class="card-header">
                <h6 class="mb-0">Discussion Stages</h6>
            </div>

            <div class="card-body p-0">

                <asp:GridView ID="gvDiscussion"
                    runat="server"
                    CssClass="table table-sm mb-0"
                    AutoGenerateColumns="false">

                    <Columns>

                        <asp:BoundField DataField="StageOrder"
                            HeaderText="#" />

                        <asp:BoundField DataField="StageName"
                            HeaderText="Stage Name" />

                        <asp:TemplateField HeaderText="Final">
                            <ItemTemplate>

                                <span class='badge <%# (bool)Eval("IsFinal") ? "bg-success" : "bg-secondary" %>'>

                                    <%# (bool)Eval("IsFinal") ? "Yes" : "No" %>

                                </span>

                            </ItemTemplate>
                        </asp:TemplateField>

                    </Columns>

                </asp:GridView>

            </div>

        </div>

    </div>

    <!-- ROLLOUT -->
    <div class="tab-pane fade" id="tabRollout">

        <div class="card">

            <div class="card-header d-flex justify-content-between align-items-center">

                <h6 class="mb-0">Rollout Stages</h6>

                <button class="btn btn-sm btn-primary"
                    data-bs-toggle="modal"
                    data-bs-target="#stageModal">

                    <i class="bi bi-plus-circle me-1"></i>
                    Add Stage

                </button>

            </div>

            <div class="card-body p-0">

                <asp:GridView ID="gvRollout"
                    runat="server"
                    CssClass="table table-sm mb-0"
                    AutoGenerateColumns="false">

                    <Columns>

                        <asp:BoundField DataField="StageOrder"
                            HeaderText="Order" />

                        <asp:TemplateField HeaderText="Stage Name">
                            <ItemTemplate>

                                <span class='badge'
                                    style='background-color:<%# Eval("StageColor") %>'>

                                    <%# Eval("StageName") %>

                                </span>

                            </ItemTemplate>
                        </asp:TemplateField>

                        <asp:TemplateField HeaderText="Final">
                            <ItemTemplate>

                                <span class='badge <%# (bool)Eval("IsFinal") ? "bg-success" : "bg-secondary" %>'>

                                    <%# (bool)Eval("IsFinal") ? "Yes" : "No" %>

                                </span>

                            </ItemTemplate>
                        </asp:TemplateField>

                    </Columns>

                </asp:GridView>

            </div>

        </div>

    </div>

</div>

<div class="alert alert-info mt-4">

    <i class="bi bi-info-circle me-2"></i>

    Workflow stages are pre-configured for your retail IT operations.

</div>

</asp:Content>