<%@ Page Title="Create Meeting" Language="C#" MasterPageFile="~/Site.master" AutoEventWireup="true" CodeFile="CreateMeeting.aspx.cs" Inherits="MeetingMinutes_CreateMeeting" %>
<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
<div class="page-header d-flex justify-content-between align-items-center mb-4">
  <div>
    <h2 class="mb-0"><i class="bi bi-journal-plus me-2"></i>New Meeting Minutes</h2>
    <nav aria-label="breadcrumb"><ol class="breadcrumb mb-0 mt-1">
      <li class="breadcrumb-item"><a href="/Dashboard/Dashboard.aspx">Dashboard</a></li>
      <li class="breadcrumb-item"><a href="MeetingList.aspx">Meetings</a></li>
      <li class="breadcrumb-item active">Create</li>
    </ol></nav>
  </div>
</div>
<asp:Panel ID="pnlError" runat="server" Visible="false" CssClass="alert alert-danger"><asp:Literal ID="litError" runat="server" /></asp:Panel>
<div class="card shadow-sm">
  <div class="card-body">
    <div class="row g-3">
      <div class="col-md-8">
        <label class="form-label fw-semibold">Meeting Title <span class="text-danger">*</span></label>
        <asp:TextBox ID="txtTitle" runat="server" CssClass="form-control" placeholder="e.g. Weekly IT Sync - Week 18" />
        <asp:RequiredFieldValidator runat="server" ControlToValidate="txtTitle" ErrorMessage="Title required" CssClass="text-danger small" Display="Dynamic" />
      </div>
      <div class="col-md-4">
        <label class="form-label fw-semibold">Meeting Date <span class="text-danger">*</span></label>
        <asp:TextBox ID="txtDate" runat="server" CssClass="form-control" TextMode="Date" />
        <asp:RequiredFieldValidator runat="server" ControlToValidate="txtDate" ErrorMessage="Date required" CssClass="text-danger small" Display="Dynamic" />
      </div>
      <div class="col-md-4">
        <label class="form-label fw-semibold">Department</label>
        <asp:DropDownList ID="ddlDept" runat="server" CssClass="form-select" />
      </div>
      <div class="col-md-4">
        <label class="form-label fw-semibold">Organizer</label>
        <asp:DropDownList ID="ddlOrganizer" runat="server" CssClass="form-select select2" />
      </div>
      <div class="col-md-4">
        <label class="form-label fw-semibold">Linked Project</label>
        <asp:DropDownList ID="ddlProject" runat="server" CssClass="form-select select2" />
      </div>
      <div class="col-12">
        <label class="form-label fw-semibold">Agenda</label>
        <asp:TextBox ID="txtAgenda" runat="server" CssClass="form-control" TextMode="MultiLine" Rows="4" placeholder="Meeting agenda items..." />
      </div>
      <div class="col-12">
        <label class="form-label fw-semibold">Meeting Notes / Minutes</label>
        <asp:TextBox ID="txtNotes" runat="server" CssClass="form-control" TextMode="MultiLine" Rows="6" placeholder="Record what was discussed..." />
      </div>
      <div class="col-12">
        <label class="form-label fw-semibold">Attendees</label>
        <asp:CheckBoxList ID="cblAttendees" runat="server" CssClass="row" RepeatLayout="Flow" RepeatDirection="Horizontal">
        </asp:CheckBoxList>
      </div>

    <!-- Action Items Section -->
<asp:Panel ID="pnlActionItems" runat="server">

    <div class="col-12 mt-3">

        <div class="d-flex justify-content-between align-items-center mb-2">
            <h6 class="mb-0 fw-semibold">Action Items</h6>

            <button type="button"
                class="btn btn-outline-primary btn-sm"
                onclick="addActionItem()">
                <i class="bi bi-plus me-1"></i>Add Item
            </button>
        </div>

        <asp:Literal ID="litExistingActionItems" runat="server"></asp:Literal>

        <div id="actionItemsContainer">

            <div class="row g-2 mb-2 action-item-row">

                <input type="hidden"
                    class="ai-id"
                    value="0" />

                <div class="col-md-5">
                    <input type="text"
                        name="aiTitle[]"
                        class="form-control form-control-sm"
                        placeholder="Action item description" />
                </div>

                <div class="col-md-3">
                    <select name="aiAssignee[]"
                        class="form-select form-select-sm ai-assignee">
                        <asp:Literal ID="litAssigneeOptions" runat="server" />
                    </select>
                </div>

                <div class="col-md-3">
                    <input type="date"
                        name="aiDue[]"
                        class="form-control form-control-sm" />
                </div>

                <div class="col-md-1">
                    <button type="button"
        class="btn btn-outline-danger btn-sm"
        onclick="removeRow(this)">
    Remove
</button>
                </div>

            </div>

        </div>

        <asp:HiddenField
            ID="hdnActionItems"
            runat="server" />

    </div>

</asp:Panel>
      <div class="col-12 text-end mt-3">
      <asp:HyperLink
    ID="lnkCancel"
    runat="server"
    CssClass="btn btn-secondary me-2">
    Cancel
</asp:HyperLink>
       <asp:Button ID="btnSave"
    runat="server"
    Text="Save Meeting"
    CssClass="btn btn-primary px-4"
    OnClientClick="saveActionItems();"
    OnClick="btnSave_Click" />
      </div>
    </div>
  </div>
</div>
    

    
<script>
    

function addActionItem() {
    var c = document.getElementById('actionItemsContainer');
    var tmpl = c.querySelector('.action-item-row').cloneNode(true);
    tmpl.querySelectorAll('input').forEach(function(i){i.value='';});
    c.appendChild(tmpl);
}
function removeRow(btn) {
    var rows = document.querySelectorAll('.action-item-row');
    if (rows.length > 1) btn.closest('.action-item-row').remove();
    }

   /* $(function () {

        if (typeof $.fn.select2 !== 'undefined')
            $('.select2').select2({ width: '100%' });

    });*/

    function saveActionItems() {

        var items = [];

        var rows = document.querySelectorAll('.action-item-row');

        rows.forEach(function (row) {

            var title = row.querySelector('[name="aiTitle[]"]').value;
            var assignee = row.querySelector('[name="aiAssignee[]"]').value;
            var due = row.querySelector('[name="aiDue[]"]').value;
            var id = row.querySelector('.ai-id').value;

            if (title.trim() !== "") {

                items.push({
                    id: id,
                    title: title,
                    assignee: assignee,
                    due: due
                });

            }

        });

        document.getElementById('<%= hdnActionItems.ClientID %>').value =
           JSON.stringify(items);
   }

</script>
</asp:Content>
