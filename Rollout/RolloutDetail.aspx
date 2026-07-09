<%@ Page Title="Store Rollout Detail" Language="C#" MasterPageFile="~/Site.master" AutoEventWireup="true" CodeFile="RolloutDetail.aspx.cs" Inherits="Rollout_RolloutDetail" %>
<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
<div class="page-header d-flex justify-content-between align-items-center mb-3">
  <div>
    <h2 class="mb-0"><asp:Literal ID="litStoreName" runat="server" /></h2>
    <small class="text-muted"><asp:Literal ID="litPlanName" runat="server" /></small>
  </div>
  <asp:HyperLink ID="lnkBack" runat="server" CssClass="btn btn-outline-secondary btn-sm"><i class="bi bi-arrow-left me-1"></i>Back to Plan</asp:HyperLink>
</div>
<div class="row g-4">
  <div class="col-md-8">
    <div class="card shadow-sm mb-4">
      <div class="card-header fw-semibold d-flex justify-content-between">
        <span>Current Stage</span><asp:Literal ID="litStageBadge" runat="server" />
      </div>
      <div class="card-body">
        <p class="text-muted small">Move this store to the next rollout stage:</p>
        <asp:Repeater ID="rptNextStages" runat="server" OnItemCommand="rptNextStages_ItemCommand">
          <ItemTemplate>
            <asp:LinkButton
    runat="server"
    CommandName="MoveStage"
    CommandArgument='<%# Eval("RolloutStageID") %>'
    CssClass="btn btn-primary btn-sm me-2 mb-2">

    <%# Eval("StageName") %>

</asp:LinkButton>
          </ItemTemplate>
        </asp:Repeater>
      </div>
    </div>

    <div class="card shadow-sm mb-4">
      <div class="card-header fw-semibold">Update Notes</div>
      <div class="card-body">
        <asp:TextBox ID="txtNotes" runat="server" CssClass="form-control mb-2" TextMode="MultiLine" Rows="3" placeholder="Add notes about this store's rollout status..." />
        <asp:Button ID="btnSaveNotes" runat="server" Text="Save Notes" CssClass="btn btn-primary btn-sm" OnClick="btnSaveNotes_Click" />
      </div>
    </div>

    <div class="card shadow-sm">
      <div class="card-header fw-semibold">Stage History</div>
      <div class="card-body">
        <asp:Repeater ID="rptHistory" runat="server">
          <ItemTemplate>
            <div class="d-flex align-items-center mb-3">
      <span class="badge bg-secondary me-3">

    <%# Eval("StageName") %>

</span>
              <div>
                <div class="small"><strong><%# Eval("ChangedBy") %></strong></div>
                <div class="small text-muted"><%# Eval("ChangedDate", "{0:dd-MMM-yyyy hh:mm tt}") %></div>
              </div>
            </div>
          </ItemTemplate>
        </asp:Repeater>
      </div>
    </div>
  </div>
  <div class="col-md-4">
    <div class="card shadow-sm mb-3">
      <div class="card-header fw-semibold">Store Info</div>
      <div class="card-body">
        <div class="mb-2"><small class="text-muted d-block">Store Code</small><strong><asp:Literal ID="litCode" runat="server" /></strong></div>
        <div class="mb-2"><small class="text-muted d-block">City</small><strong><asp:Literal ID="litCity" runat="server" /></strong></div>
        <div class="mb-2"><small class="text-muted d-block">State</small><strong><asp:Literal ID="litState" runat="server" /></strong></div>
        <div class="mb-2"><small class="text-muted d-block">Zone</small><strong><asp:Literal ID="litZone" runat="server" /></strong></div>
      </div>
    </div>
    <div class="card shadow-sm">
      <div class="card-header fw-semibold">All Rollout Stages</div>
      <div class="card-body p-2">
        <asp:Repeater ID="rptAllStages" runat="server">
          <ItemTemplate>
            <div class="d-flex align-items-center mb-2">
<div class="me-2 bg-secondary"
     style="width:12px;height:12px;border-radius:50%;">
</div>

<span class="small">

    <%# Eval("StageName") %>

</span>
            
            </div>
          </ItemTemplate>
        </asp:Repeater>
      </div>
    </div>
  </div>
</div>
</asp:Content>
