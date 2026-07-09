<%@ Page Title="Store Wise Status" Language="C#" MasterPageFile="~/Site.master" AutoEventWireup="true" CodeFile="StoreWiseStatus.aspx.cs" Inherits="Rollout_StoreWiseStatus" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">

<div class="page-header d-flex justify-content-between align-items-center mb-3">

    <div>

        <h2 class="mb-0">
            <asp:Literal ID="litPlanName" runat="server"></asp:Literal>
        </h2>

        <div class="mt-1 text-muted small">
            <asp:Literal ID="litPlanDesc" runat="server"></asp:Literal>
        </div>

    </div>

    <div>

        <a href="RolloutPlans.aspx"
           class="btn btn-outline-secondary btn-sm">

            <i class="bi bi-arrow-left me-1"></i>
            All Plans

        </a>

    </div>

</div>

<!-- Summary -->

<div class="d-flex gap-2 mb-3 flex-wrap">

    <asp:Repeater ID="rptStageSummary" runat="server">

        <ItemTemplate>

            <span class="badge px-3 py-2 bg-secondary">

                <%# Eval("StageName") %> :
                <strong><%# Eval("Count") %></strong>

            </span>

        </ItemTemplate>

    </asp:Repeater>

</div>

<!-- Progress -->

<div class="card shadow-sm mb-4">

    <div class="card-body py-2">

        <div class="d-flex justify-content-between small mb-1">

            <span>Overall Progress</span>

            <strong>
                <asp:Literal ID="litProgress" runat="server"></asp:Literal>
            </strong>

        </div>

        <div class="progress" style="height:12px">

            <div class="progress-bar bg-success"
                 id="mainProgressBar"
                 runat="server">
            </div>

        </div>

        <div class="d-flex gap-3 mt-1 small text-muted">

            <span>
                Total:
                <strong>
                    <asp:Literal ID="litTotal" runat="server"></asp:Literal>
                </strong>
            </span>

            <span>
                Live:
                <strong>
                    <asp:Literal ID="litLive" runat="server"></asp:Literal>
                </strong>
            </span>

            <span>
                Pending:
                <strong>
                    <asp:Literal ID="litPending" runat="server"></asp:Literal>
                </strong>
            </span>

        </div>

    </div>

</div>

<!-- Bulk Update -->

<div class="card shadow-sm mb-3">

    <div class="card-body py-2">

        <div class="row g-2 align-items-end">

            <div class="col-md-2">

                <label class="form-label small mb-1">
                    Filter Stage
                </label>

                <asp:DropDownList
                    ID="ddlFilterStage"
                    runat="server"
                    CssClass="form-select form-select-sm"
                    AutoPostBack="true"
                    OnSelectedIndexChanged="ddlFilterStage_Changed">
                </asp:DropDownList>

            </div>

            <div class="col-md-3">

                <label class="form-label small mb-1">
                    Search Store
                </label>

                <asp:TextBox
                    ID="txtSearch"
                    runat="server"
                    CssClass="form-control form-control-sm"
                    placeholder="Store code or name...">
                </asp:TextBox>

            </div>

            <div class="col-md-2">

                <asp:Button
                    ID="btnSearch"
                    runat="server"
                    Text="Search"
                    CssClass="btn btn-outline-primary btn-sm"
                    OnClick="btnSearch_Click" />

            </div>

            <div class="col-md-3 ms-auto">

                <label class="form-label small mb-1">
                    Bulk Move Selected To
                </label>

                <asp:DropDownList
                    ID="ddlBulkStage"
                    runat="server"
                    CssClass="form-select form-select-sm">
                </asp:DropDownList>

            </div>

            <div class="col-md-2">

                <asp:Button
                    ID="btnBulkUpdate"
                    runat="server"
                    Text="Update Selected"
                    CssClass="btn btn-warning btn-sm"
                    OnClick="btnBulkUpdate_Click" />

            </div>

        </div>

    </div>

</div>

<!-- Store Grid -->

<asp:Panel ID="pnlGrid" runat="server" Visible="true">

    <div class="card shadow-sm">

        <div class="card-body p-0">

            <div class="table-responsive">

                <table class="table table-hover table-sm mb-0"
                       id="storeTable">

                    <thead class="table-light">

                        <tr>

                            <th>
                                <input type="checkbox"
                                       id="chkAll"
                                       onchange="toggleAll(this)" />
                            </th>

                            <th>Store Code</th>
                            <th>Store Name</th>
                            <th>Current Stage</th>
                            <th>Last Updated</th>
                            <th>Updated By</th>
                            <th>Notes</th>
                            <th>Actions</th>

                        </tr>

                    </thead>

                    <tbody>

                        <asp:Repeater ID="rptStores" runat="server">

                            <ItemTemplate>

                                <tr>

                                    <td>

                                        <input type="checkbox"
                                               class="store-select"
                                               name="selectedStores" />

                                    </td>

                                    <td>

                                        <strong>
                                            <%# Eval("StoreCode") %>
                                        </strong>

                                    </td>

                                    <td>

                                        <%# Eval("StoreName") %>

                                    </td>

                                    <td>

                                        <span class="badge bg-secondary">

                                            <%# Eval("StageName") %>

                                        </span>

                                    </td>

                                    <td>

                                        <small class="text-muted">

                                            <%# Eval("ModifiedOn", "{0:dd-MMM-yyyy hh:mm tt}") %>

                                        </small>

                                    </td>

                                    <td>

                                        <small>

                                            <%# Eval("UpdatedByName") %>

                                        </small>

                                    </td>

                                    <td>

                                        <small class="text-muted">

                                            <%# Eval("Notes") %>

                                        </small>

                                    </td>

                                    <td>

                                        <a href='RolloutDetail.aspx?srid=<%# Eval("TrackingID") %>'
   class="btn btn-outline-primary btn-sm">

    Edit

</a>

                                    </td>

                                </tr>

                            </ItemTemplate>

                        </asp:Repeater>

                    </tbody>

                </table>

            </div>

        </div>

    </div>

</asp:Panel>

<asp:HiddenField ID="hdnSelectedIds" runat="server" />

<script type="text/javascript">

    function toggleAll(cb) {
        var checkboxes =
            document.getElementsByClassName('store-select');

        for (var i = 0; i < checkboxes.length; i++) {
            checkboxes[i].checked = cb.checked;
        }
    }

</script>

</asp:Content>