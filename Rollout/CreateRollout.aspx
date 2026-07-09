<%@ Page Title="Create Rollout Plan" Language="C#" MasterPageFile="~/Site.master" AutoEventWireup="true" CodeFile="CreateRollout.aspx.cs" Inherits="Rollout_CreateRollout" %>
<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
<div class="page-header d-flex justify-content-between align-items-center mb-4">
  <div><h2 class="mb-0"><i class="bi bi-shop-window me-2"></i>Create Rollout Plan</h2></div>
</div>
<asp:Panel ID="pnlError" runat="server" Visible="false" CssClass="alert alert-danger"><asp:Literal ID="litError" runat="server" /></asp:Panel>
<div class="card shadow-sm">
  <div class="card-body">
    <div class="row g-3">
      <div class="col-md-8">
        <label class="form-label fw-semibold">Rollout Plan Name <span class="text-danger">*</span></label>
        <asp:TextBox ID="txtName" runat="server" CssClass="form-control" placeholder="e.g. POS v3.0 Rollout - April 2024" />
        <asp:RequiredFieldValidator runat="server" ControlToValidate="txtName" ErrorMessage="Name required" CssClass="text-danger small" Display="Dynamic" />
      </div>
      <div class="col-md-4">
        <label class="form-label fw-semibold">Linked Change Request</label>
        <asp:DropDownList ID="ddlCR" runat="server" CssClass="form-select select2" />
      </div>
      <div class="col-12">
        <label class="form-label fw-semibold">Description</label>
        <asp:TextBox ID="txtDesc" runat="server" CssClass="form-control" TextMode="MultiLine" Rows="3" placeholder="What is being rolled out to stores?" />
      </div>
      <div class="col-md-4">
        <label class="form-label fw-semibold">Target Start Date</label>
        <asp:TextBox ID="txtStart" runat="server" CssClass="form-control" TextMode="Date" />
      </div>
      <div class="col-md-4">
        <label class="form-label fw-semibold">Target Completion Date</label>
        <asp:TextBox ID="txtEnd" runat="server" CssClass="form-control" TextMode="Date" />
      </div>
      <div class="col-12">
        <div class="alert alert-info">
          <i class="bi bi-info-circle me-2"></i>
          This will create rollout records for all <strong><asp:Literal ID="litStoreCount" runat="server" /></strong> stores automatically. You can then update each store's status individually.
        </div>
      </div>
      <div class="col-12">
        <label class="form-label fw-semibold">Select Stores to Include</label>
        <div class="mb-2">
          <button type="button" class="btn btn-outline-secondary btn-sm me-2" onclick="selectAll(true)">Select All</button>
          <button type="button" class="btn btn-outline-secondary btn-sm" onclick="selectAll(false)">Deselect All</button>
        </div>
        <div style="max-height:400px;overflow-y:auto;border:1px solid #dee2e6;border-radius:4px;padding:10px;">
          <div class="row" id="storeCheckboxes">
            <asp:Repeater ID="rptStores" runat="server">
              <ItemTemplate>
                <div class="col-md-3 col-sm-4 col-6 mb-1">
                  <div class="form-check">
                    <input type="checkbox" class="form-check-input store-cb" name="stores" value="<%# Eval("StoreID") %>" id="store_<%# Eval("StoreID") %>" checked="checked" />
                    <label class="form-check-label small" for="store_<%# Eval("StoreID") %>">
                      <%# Eval("StoreCode") %> - <%# Eval("StoreName") %>
                    </label>
                  </div>
                </div>
              </ItemTemplate>
            </asp:Repeater>
          </div>
        </div>
        <asp:HiddenField ID="hdnSelectedStores" runat="server" />
      </div>
      <div class="col-12 text-end">
        <a href="RolloutPlans.aspx" class="btn btn-secondary me-2">Cancel</a>
        <asp:Button ID="btnSave" runat="server" Text="Create Rollout Plan" CssClass="btn btn-primary px-4" OnClick="btnSave_Click" />
      </div>
    </div>
  </div>
</div>
<script>
function selectAll(v) {
    document.querySelectorAll('.store-cb').forEach(function(c){ c.checked=v; });
}
$('form').on('submit', function(){
    var ids = [];
    document.querySelectorAll('.store-cb:checked').forEach(function(c){ ids.push(c.value); });
    $('#<%= hdnSelectedStores.ClientID %>').val(ids.join(','));
});
</script>
</asp:Content>
