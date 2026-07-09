<%@ Page Title="Rollout Plans" Language="C#" MasterPageFile="~/Site.master" AutoEventWireup="true" CodeFile="RolloutPlans.aspx.cs" Inherits="Rollout_RolloutPlans" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">

<div class="page-header d-flex justify-content-between align-items-center mb-4">
    
    <div>
        <h2 class="mb-0">
            <i class="bi bi-shop me-2"></i>
            Store Rollout Tracking
        </h2>

        <nav aria-label="breadcrumb">
            <ol class="breadcrumb mb-0 mt-1">
                <li class="breadcrumb-item">
                    <a href="/Dashboard/Dashboard.aspx">
                        Dashboard
                    </a>
                </li>

                <li class="breadcrumb-item active">
                    Rollout
                </li>
            </ol>
        </nav>
    </div>

    <asp:HyperLink
        ID="lnkNew"
        runat="server"
        NavigateUrl="CreateRollout.aspx"
        CssClass="btn btn-primary">

        <i class="bi bi-plus-lg me-1"></i>
        New Rollout Plan

    </asp:HyperLink>

</div>

<div class="row g-4">

    <asp:Repeater ID="rptPlans" runat="server">

        <ItemTemplate>

            <div class="col-md-6">

                <div class="card shadow-sm h-100">

                    <div class="card-body">

                        <div class="d-flex justify-content-between align-items-start mb-2">

                            <h6 class="mb-0">
                                <%# Eval("PlanName") %>
                            </h6>

                            <span class='badge <%# Eval("IsActive").ToString()=="True"?"bg-success":"bg-secondary" %>'>

                                <%# Eval("IsActive").ToString()=="True"?"Active":"Closed" %>

                            </span>

                        </div>

                        <p class="text-muted small mb-2">

                            <%# Eval("Notes") != DBNull.Value ? Eval("Notes").ToString() : "" %>

                        </p>

                        <div class="row g-1 text-center mt-2">

                            <div class="col-3">
                                <div class="bg-light rounded p-2">

                                    <div class="fw-bold text-primary">
                                        <%# Eval("TotalStores") %>
                                    </div>

                                    <small class="text-muted">
                                        Total
                                    </small>

                                </div>
                            </div>

                            <div class="col-3">
                                <div class="bg-light rounded p-2">

                                    <div class="fw-bold text-success">
                                        <%# Eval("LiveStores") %>
                                    </div>

                                    <small class="text-muted">
                                        Live
                                    </small>

                                </div>
                            </div>

                            <div class="col-3">
                                <div class="bg-light rounded p-2">

                                    <div class="fw-bold text-warning">
                                        <%# Eval("InProgressStores") %>
                                    </div>

                                    <small class="text-muted">
                                        In Progress
                                    </small>

                                </div>
                            </div>

                            <div class="col-3">
                                <div class="bg-light rounded p-2">

                                    <div class="fw-bold text-secondary">
                                        <%# Eval("PendingStores") %>
                                    </div>

                                    <small class="text-muted">
                                        Pending
                                    </small>

                                </div>
                            </div>

                        </div>

                        <!-- Progress -->

                        <div class="mt-3">

                            <div class="d-flex justify-content-between small mb-1">

                                <span class="text-muted">
                                    Completion
                                </span>

                                <span>
                                    <%# Eval("CompletionPct") %>%
                                </span>

                            </div>

                            <div class="progress" style="height:8px">

                                <div class="progress-bar bg-success"
                                     style='width:<%# Eval("CompletionPct") %>%'>

                                </div>

                            </div>

                        </div>

                    </div>

                    <div class="card-footer bg-transparent py-2 d-flex justify-content-between">

                        <small class="text-muted">

                            Created
                            <%# Eval("CreatedOn", "{0:dd-MMM-yyyy}") %>

                        </small>

                        <a href='StoreWiseStatus.aspx?rid=<%# Eval("RolloutPlanID") %>'
                           class="btn btn-outline-primary btn-sm">

                            View Stores

                        </a>

                    </div>

                </div>

            </div>

        </ItemTemplate>

    </asp:Repeater>

</div>

<asp:Panel ID="pnlEmpty" runat="server" Visible="false">

    <div class="text-center py-5 text-muted">

        <i class="bi bi-shop display-1 d-block mb-3"></i>

        No rollout plans yet.

        <a href="CreateRollout.aspx">
            Create your first rollout plan
        </a>

    </div>

</asp:Panel>

</asp:Content>