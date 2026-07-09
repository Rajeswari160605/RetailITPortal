<%@ Page Title="Meeting Minutes" Language="C#" MasterPageFile="~/Site.master" AutoEventWireup="true" CodeFile="MeetingList.aspx.cs" Inherits="MeetingMinutes_MeetingList" %>
<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
<div class="page-header d-flex justify-content-between align-items-center mb-4">
  <div>
    <h2 class="mb-0"><i class="bi bi-journal-text me-2"></i>Meeting Minutes</h2>
    <nav aria-label="breadcrumb"><ol class="breadcrumb mb-0 mt-1">
      <li class="breadcrumb-item"><a href="/Dashboard/Dashboard.aspx">Dashboard</a></li>
      <li class="breadcrumb-item active">Meetings</li>
    </ol></nav>
  </div>
  <a href="CreateMeeting.aspx" class="btn btn-primary"><i class="bi bi-plus-lg me-1"></i>New Meeting</a>
</div>
<!-- Filters -->
<div class="card shadow-sm mb-4">
  <div class="card-body py-2">
    <div class="row g-2 align-items-end">
      <div class="col-md-3"><label class="form-label small mb-1">Stage</label>
        <asp:DropDownList ID="ddlStage" runat="server" CssClass="form-select form-select-sm" /></div>
      <div class="col-md-2"><label class="form-label small mb-1">Department</label>
        <asp:DropDownList ID="ddlDept" runat="server" CssClass="form-select form-select-sm" /></div>
      <div class="col-md-3"><label class="form-label small mb-1">Date From</label>
        <asp:TextBox ID="txtFrom" runat="server" CssClass="form-control form-control-sm" TextMode="Date" /></div>
      <div class="col-md-3"><label class="form-label small mb-1">Search</label>
        <asp:TextBox ID="txtSearch" runat="server" CssClass="form-control form-control-sm" placeholder="Title, agenda..." /></div>
      <div class="col-md-1 d-flex gap-1">
        <asp:Button ID="btnFilter" runat="server" Text="Go" CssClass="btn btn-primary btn-sm" OnClick="btnFilter_Click" />
       <asp:LinkButton ID="btnReset"
    runat="server"
    CssClass="btn btn-outline-secondary btn-sm px-2"
    ToolTip="Reset Filters"
    OnClick="btnReset_Click">
    <i class="bi bi-arrow-counterclockwise"></i>
</asp:LinkButton>
      </div>
    </div>
  </div>
</div>
<div class="card shadow-sm">
  <div class="card-header d-flex justify-content-between align-items-center">
    <span class="fw-semibold">Meetings</span>
    <small class="text-muted"><asp:Literal ID="lblCount" runat="server" /></small>
  </div>
  <div class="card-body p-0">
    <asp:GridView ID="gvMeetings" runat="server" CssClass="table table-hover table-sm mb-0" AutoGenerateColumns="false"
  EmptyDataText="No meetings found." GridLines="None">
  <Columns>

    <asp:TemplateField HeaderText="Meeting #">
      <ItemTemplate>
        <a href='MeetingDetail.aspx?id=<%# Eval("MeetingID") %>'>
          <%# Eval("MeetingNumber") %>
        </a>
      </ItemTemplate>
    </asp:TemplateField>

   <asp:BoundField DataField="Title" HeaderText="Meeting Title" />
    <asp:BoundField DataField="MeetingDate" HeaderText="Date" DataFormatString="{0:dd-MMM-yyyy}" />
   
    <asp:TemplateField HeaderText="Stage">
      <ItemTemplate>
    <span class="badge"
          style='background-color:<%# Eval("StageColor") %>;color:white;'>

        <%# Eval("StageName") %>

    </span>
</ItemTemplate>
    </asp:TemplateField>

    <asp:BoundField DataField="AttendeesCount" HeaderText="Attendees" />
    <asp:BoundField DataField="ActionItemsCount" HeaderText="Action Items" />
    <asp:BoundField DataField="OrganizerName" HeaderText="Organizer" />

    <asp:TemplateField HeaderText="">
      <ItemTemplate>
        <a href='MeetingDetail.aspx?id=<%# Eval("MeetingID") %>' 
           class="btn btn-outline-primary btn-sm">View</a>
      </ItemTemplate>
    </asp:TemplateField>

  </Columns>
</asp:GridView>
  </div>
</div>
</asp:Content>
