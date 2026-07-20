<%@ Page Title="Meeting Detail" Language="C#" MasterPageFile="~/Site.master" AutoEventWireup="true" CodeFile="MeetingDetail.aspx.cs" Inherits="MeetingMinutes_MeetingDetail" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">

<div class="page-header d-flex justify-content-between align-items-center mb-3">
  <div>
    <h2 class="mb-0"><asp:Literal ID="litMtgNumber" runat="server" /></h2>
    <small class="text-muted"><asp:Literal ID="litMtgDate" runat="server" /></small>
  </div>
  <div>
    <asp:HyperLink ID="lnkEdit" runat="server" CssClass="btn btn-outline-primary btn-sm me-2">Edit</asp:HyperLink>
    <a href="MeetingList.aspx" class="btn btn-outline-secondary btn-sm">Back</a>
  </div>
</div>

<div class="row g-4">

  <!-- LEFT SIDE -->
  <div class="col-lg-8">

    <!-- DETAILS -->
    <div class="card shadow-sm mb-4">
      <div class="card-header fw-semibold d-flex justify-content-between">
        <span>Meeting Details</span>
        <asp:Literal ID="litStageBadge" runat="server" />
      </div>

      <div class="card-body">
        <h5><asp:Literal ID="litTitle" runat="server" /></h5>

        <div class="row g-2 mt-1 mb-3">
          <div class="col-md-4">
            <small class="text-muted d-block">Organizer</small>
            <strong><asp:Literal ID="litOrganizer" runat="server" /></strong>
          </div>

          <div class="col-md-4">
            <small class="text-muted d-block">Department</small>
            <strong><asp:Literal ID="litDept" runat="server" /></strong>
          </div>

          <div class="col-md-4">
            <small class="text-muted d-block">Project</small>
            <strong><asp:Literal ID="litProject" runat="server" /></strong>
          </div>
        </div>

        <h6 class="fw-semibold">Agenda</h6>
        <p class="text-muted"><asp:Literal ID="litAgenda" runat="server" /></p>

        <h6 class="fw-semibold mt-3">Minutes / Notes</h6>
        <p><asp:Literal ID="litNotes" runat="server" /></p>
      </div>
    </div>

    <!-- STAGE TRANSITION -->
    <div class="card shadow-sm mb-4">
      <div class="card-header fw-semibold">Move Stage</div>
      <div class="card-body">

        <asp:Repeater ID="rptNextStages"
    runat="server"
    OnItemCommand="rptNextStages_ItemCommand">

    <ItemTemplate>

    <asp:LinkButton
        ID="btnMove"
        runat="server"
        CssClass="btn btn-primary btn-sm me-2"
        CommandName="MoveStage"
        CommandArgument='<%# Eval("StageID") %>'
        Text='<%# Eval("TransitionLabel") %>'>

    </asp:LinkButton>

</ItemTemplate>

</asp:Repeater>

        <asp:Panel ID="pnlNoTransition" runat="server" Visible="false">
          <span class="text-muted small">No further transitions</span>
        </asp:Panel>

      </div>
    </div>

    <!-- ATTENDEES -->
    <div class="card shadow-sm mb-4">
      <div class="card-header fw-semibold">Attendees</div>
      <div class="card-body">

        <asp:Repeater ID="rptAttendees" runat="server">
          <ItemTemplate>
            <span class="badge bg-light text-dark border me-2 mb-2 p-2">
              <%# Eval("FullName") %>
            </span>
          </ItemTemplate>
        </asp:Repeater>

      </div>
    </div>

    <!-- ACTION ITEMS -->
    <div class="card shadow-sm mb-4">
     <div class="card-header d-flex justify-content-between align-items-center">

    <span class="fw-semibold">
        Action Items
    </span>

    <a href='CreateActionItem.aspx?meetingid=<%= _meetingId %>'
       class="btn btn-sm btn-primary">

        <i class="bi bi-plus"></i>

        Add Action Item

    </a>

</div>

      <div class="card-body p-0">
        <asp:GridView ID="gvActionItems" runat="server"
            CssClass="table table-sm mb-0"
            AutoGenerateColumns="false">

          <Columns>
            <asp:BoundField DataField="ActionDescription" HeaderText="Action Item" />
            <asp:BoundField DataField="AssigneeName" HeaderText="Assigned To" />
            <asp:BoundField DataField="DueDate" HeaderText="Due" DataFormatString="{0:dd-MMM-yyyy}" />

            <asp:TemplateField HeaderText="Status">
              <ItemTemplate>
                <span class='badge <%# (Eval("Status").ToString()=="Completed" ? "bg-success" : "bg-warning text-dark") %>'>
                  <%# Eval("Status") %>
                </span>
              </ItemTemplate>
            </asp:TemplateField>
              <asp:TemplateField HeaderText="Action">
    <ItemTemplate>

        <a href='EditActionItem.aspx?id=<%# Eval("ActionID") %>'
           class="btn btn-sm btn-outline-primary">

            Edit

        </a>

    </ItemTemplate>
</asp:TemplateField>

          </Columns>

        </asp:GridView>
      </div>
    </div>

    <!-- COMMENTS -->
    <div class="card shadow-sm">
      <div class="card-header fw-semibold">Comments</div>

      <div class="card-body">

        <asp:Repeater ID="rptComments" runat="server">
          <ItemTemplate>
            <div class="mb-3">
              <strong><%# Eval("FullName") %></strong>
              <small class="text-muted ms-2">
                <%# Eval("AddedOn", "{0:dd MMM yyyy hh:mm tt}") %>
              </small>
              <p class="mb-0"><%# Eval("CommentText") %></p>
            </div>
          </ItemTemplate>
        </asp:Repeater>

        <hr />

        <asp:TextBox ID="txtComment" runat="server"
            CssClass="form-control mb-2"
            TextMode="MultiLine"
            Rows="2" />

        <asp:Button ID="btnComment" runat="server"
            Text="Post Comment"
            CssClass="btn btn-primary btn-sm"
            OnClick="btnComment_Click" />

      </div>
    </div>

  </div>

  <!-- RIGHT SIDE -->
  <div class="col-lg-4">

    <!-- STAGE TIMELINE -->
    <div class="card shadow-sm mb-3">
      <div class="card-header fw-semibold">Stage Timeline</div>

      <div class="card-body p-2">

        <asp:Repeater ID="rptStageProgress" runat="server">
          <ItemTemplate>
            <div class="d-flex align-items-center mb-2">

            <div class="me-2"
     style='<%# "width:12px;height:12px;border-radius:50%;background-color:" + 
              (Eval("Completed") != DBNull.Value ? Eval("StageColor").ToString() : "#dee2e6") + ";" %>'>
</div>

              <span class="small"><%# Eval("StageName") %></span>

            </div>
          </ItemTemplate>
        </asp:Repeater>

      </div>
    </div>
      <div class="card shadow-sm">
  <div class="card-header fw-semibold">Summary</div>

  <div class="card-body">

    <!-- ADD THIS -->
    <div class="d-flex justify-content-between small mb-1">
      <span>Action Items</span>
      <strong>
        <asp:Literal ID="litActionCount" runat="server"></asp:Literal>
      </strong>
    </div>

    <!-- ALREADY EXISTS -->
    <div class="d-flex justify-content-between small mb-1">
      <span>Attendees</span>
      <strong>
        <asp:Literal ID="litAttendeeCount" runat="server"></asp:Literal>
      </strong>
    </div>

  </div>
</div>

  </div>
</div>

  
</asp:Content>