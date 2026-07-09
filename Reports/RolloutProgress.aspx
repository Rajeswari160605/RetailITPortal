
<%@ Page Title="Rollout Progress Report"
    Language="C#"
    MasterPageFile="~/Site.master"
    AutoEventWireup="true"
    CodeFile="RolloutProgress.aspx.cs"
    Inherits="Reports_RolloutProgress" %>

<asp:Content ID="Content1"
    ContentPlaceHolderID="MainContent"
    runat="server">

<div class="page-header d-flex justify-content-between align-items-center">

    <div>

        <h4 class="mb-0">
            <i class="bi bi-diagram-3 me-2"></i>
            Rollout Progress Report
        </h4>

        <nav aria-label="breadcrumb">
            <ol class="breadcrumb mb-0 small">

                <li class="breadcrumb-item">
                    <a href="~/Dashboard/Dashboard.aspx" runat="server">
                        Dashboard
                    </a>
                </li>

                <li class="breadcrumb-item active">
                    Rollout Progress
                </li>

            </ol>
        </nav>

    </div>

</div>

<!-- FILTER -->
<div class="card mb-4">

    <div class="card-body">

        <div class="row g-3 align-items-end">

            <div class="col-md-4">

                <label class="form-label">
                    Rollout Plan
                </label>

                <asp:DropDownList
                    ID="ddlRollout"
                    runat="server"
                    CssClass="form-select"
                    AutoPostBack="true"
                    OnSelectedIndexChanged="LoadRolloutReport">

                    <asp:ListItem Value="0">
                        -- Select Rollout Plan --
                    </asp:ListItem>

                </asp:DropDownList>

            </div>

            <div class="col-md-3">

                <label class="form-label">
                    Zone
                </label>

                <asp:DropDownList
                    ID="ddlZone"
                    runat="server"
                    CssClass="form-select"
                    AutoPostBack="true"
                    OnSelectedIndexChanged="LoadRolloutReport">

                    <asp:ListItem Value="">
                        All Zones
                    </asp:ListItem>

                </asp:DropDownList>

            </div>

            <div class="col-md-3">

                <label class="form-label">
                    Stage
                </label>

                <asp:DropDownList
                    ID="ddlStage"
                    runat="server"
                    CssClass="form-select"
                    AutoPostBack="true"
                    OnSelectedIndexChanged="LoadRolloutReport">

                    <asp:ListItem Value="0">
                        All Stages
                    </asp:ListItem>

                </asp:DropDownList>

            </div>

        </div>

    </div>

</div>

<asp:Panel ID="pnlReport"
    runat="server"
    Visible="false">

    <!-- SUMMARY -->
    <div class="row g-3 mb-4">

        <div class="col-md-3">

            <div class="card stat-card border-primary">

                <div class="card-body">

                    <div class="stat-label">
                        Total Stores
                    </div>

                    <div class="stat-value">

                        <asp:Label
                            ID="lblTotal"
                            runat="server">
                            0
                        </asp:Label>

                    </div>

                </div>

            </div>

        </div>

        <div class="col-md-3">

            <div class="card stat-card border-success">

                <div class="card-body">

                    <div class="stat-label">
                        Completed
                    </div>

                    <div class="stat-value text-success">

                        <asp:Label
                            ID="lblCompleted"
                            runat="server">
                            0
                        </asp:Label>

                    </div>

                </div>

            </div>

        </div>

        <div class="col-md-3">

            <div class="card stat-card border-info">

                <div class="card-body">

                    <div class="stat-label">
                        In Progress
                    </div>

                    <div class="stat-value text-info">

                        <asp:Label
                            ID="lblInProgress"
                            runat="server">
                            0
                        </asp:Label>

                    </div>

                </div>

            </div>

        </div>

        <div class="col-md-3">

            <div class="card stat-card border-warning">

                <div class="card-body">

                    <div class="stat-label">
                        Not Started
                    </div>

                    <div class="stat-value text-warning">

                        <asp:Label
                            ID="lblNotStarted"
                            runat="server">
                            0
                        </asp:Label>

                    </div>

                </div>

            </div>

        </div>

    </div>

    <!-- PROGRESS BAR -->
    <div class="card mb-4">

        <div class="card-body">

            <div class="d-flex justify-content-between mb-1">

                <span>
                    Overall Rollout Progress
                </span>

                <span>

                    <asp:Label
                        ID="lblPct"
                        runat="server">
                        0
                    </asp:Label>%

                </span>

            </div>

            <div class="progress" style="height:24px;">

                <asp:Label
                    ID="lblProgressBar"
                    runat="server">
                </asp:Label>

            </div>

        </div>

    </div>

    <!-- CHARTS -->
    <div class="row g-4 mb-4">

        <div class="col-md-5">

            <div class="card h-100">

                <div class="card-header">
                    <h6 class="mb-0">
                        Progress by Stage
                    </h6>
                </div>

                <div class="card-body">
                    <canvas id="stageChart" height="280"></canvas>
                </div>

            </div>

        </div>

        <div class="col-md-7">

            <div class="card h-100">

                <div class="card-header">
                    <h6 class="mb-0">
                        Progress by Zone
                    </h6>
                </div>

                <div class="card-body">
                    <canvas id="zoneChart" height="280"></canvas>
                </div>

            </div>

        </div>

    </div>


<!-- STORE TABLE -->
<div class="card">

    <div class="card-header">
        <h6 class="mb-0">
            Store-wise Status
        </h6>
    </div>

    <div class="card-body p-0">

        <div class="table-responsive">

            <asp:GridView
                ID="gvStores"
                runat="server"
                CssClass="table table-sm table-hover mb-0"
                AutoGenerateColumns="false"
                EmptyDataText="No stores found.">

                <Columns>

                    <asp:BoundField
                        DataField="StoreCode"
                        HeaderText="Code" />

                    <asp:BoundField
                        DataField="StoreName"
                        HeaderText="Store" />

                    <asp:BoundField
                        DataField="StoreZone"
                        HeaderText="Zone" />

                    <asp:TemplateField HeaderText="Stage">

                        <ItemTemplate>

                            <span class="badge"
                                style='<%# "background-color:" + Eval("StageColor") %>'>

                                <%# Eval("StageName") %>

                            </span>

                        </ItemTemplate>

                    </asp:TemplateField>

                    <asp:BoundField
                        DataField="ModifiedOn"
                        HeaderText="Last Updated"
                        DataFormatString="{0:dd-MMM-yyyy}" />

                </Columns>

            </asp:GridView>

        </div>

    </div>

</div>



</asp:Panel>

<asp:Label
    ID="lblSelectPrompt"
    runat="server"
    CssClass="text-muted text-center d-block mt-5 py-5">

    <i class="bi bi-arrow-up-circle fs-1 d-block mb-2"></i>

    Please select a rollout plan above to view the progress report.

</asp:Label>

<asp:HiddenField
    ID="hfStageData"
    runat="server" />

<asp:HiddenField
    ID="hfZoneData"
    runat="server" />

<script>

    document.addEventListener('DOMContentLoaded', function () {

        var sd =
            document.getElementById(
            '<%= hfStageData.ClientID %>').value;

    var zd =
        document.getElementById(
            '<%= hfZoneData.ClientID %>').value;

    if (!sd)
        return;

    var stageData = JSON.parse(sd);

    var zoneData =
        JSON.parse(zd || '{"labels":[],"data":[]}');

    new Chart(
        document.getElementById('stageChart'),
        {
            type: 'doughnut',

            data:
            {
                labels: stageData.labels,

                datasets:
                    [{
                        data: stageData.data,
                        backgroundColor: stageData.colors
                    }]
            }
        });

    new Chart(
        document.getElementById('zoneChart'),
        {
            type: 'bar',

            data:
            {
                labels: zoneData.labels,

                datasets:
                    [
                        {
                            label: 'Completed',
                            data: zoneData.done,
                            backgroundColor: '#198754'
                        },

                        {
                            label: 'In Progress',
                            data: zoneData.inprog,
                            backgroundColor: '#0d6efd'
                        },

                        {
                            label: 'Not Started',
                            data: zoneData.notStarted,
                            backgroundColor: '#dee2e6'
                        }
                    ]
            },

            options:
            {
                scales:
                {
                    x: { stacked: true },
                    y: { stacked: true }
                }
            }
        });

});

</script>

</asp:Content>

