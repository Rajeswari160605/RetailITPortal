<%@ Page Title="Discussions" Language="C#" MasterPageFile="~/Site.master" AutoEventWireup="true" CodeFile="DiscussionList.aspx.cs" Inherits="Discussions_DiscussionList" %>
<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
<div class="page-header d-flex justify-content-between align-items-center mb-4">
  <div>
    <h2 class="mb-0"><i class="bi bi-chat-square-text me-2"></i>Discussions</h2>
    <nav aria-label="breadcrumb"><ol class="breadcrumb mb-0 mt-1">
      <li class="breadcrumb-item"><a href="/Dashboard/Dashboard.aspx">Dashboard</a></li>
      <li class="breadcrumb-item active">Discussions</li>
    </ol></nav>
  </div>
  <a href="CreateDiscussion.aspx" class="btn btn-primary"><i class="bi bi-plus-lg me-1"></i>New Discussion</a>
</div>
<div class="card shadow-sm mb-4">
  <div class="card-body py-2">
    <div class="row g-2 align-items-end">
      <div class="col-md-2"><label class="form-label small mb-1">Stage</label>
        <asp:DropDownList ID="ddlStage" runat="server" CssClass="form-select form-select-sm" /></div>
      <div class="col-md-2"><label class="form-label small mb-1">Department</label>
        <asp:DropDownList ID="ddlDept" runat="server" CssClass="form-select form-select-sm" /></div>
      <div class="col-md-2"><label class="form-label small mb-1">Priority</label>
        <asp:DropDownList ID="ddlPriority" runat="server" CssClass="form-select form-select-sm">
          <asp:ListItem Value="">All</asp:ListItem>
          <asp:ListItem>Low</asp:ListItem><asp:ListItem>Medium</asp:ListItem>
          <asp:ListItem>High</asp:ListItem><asp:ListItem>Critical</asp:ListItem>
        </asp:DropDownList></div>
      <div class="col-md-4"><label class="form-label small mb-1">Search</label>
        <asp:TextBox ID="txtSearch" runat="server" CssClass="form-control form-control-sm" placeholder="Title, topic..." /></div>
      <div class="col-md-2 d-flex gap-1">
        <asp:Button ID="btnFilter" runat="server" Text="Filter" CssClass="btn btn-primary btn-sm" OnClick="btnFilter_Click" />
        <asp:Button ID="btnReset" runat="server" Text="Reset" CssClass="btn btn-outline-secondary btn-sm" OnClick="btnReset_Click" />
      </div>
    </div>
  </div>
</div>
<div class="card shadow-sm">
  <div class="card-header d-flex justify-content-between align-items-center">
    <span class="fw-semibold">Discussions</span>
    <small class="text-muted"><asp:Literal ID="lblCount" runat="server" /></small>
  </div>
  <div class="card-body p-0">
    <asp:Repeater ID="rptDiscussions" runat="server">
     <ItemTemplate>

<div class="card shadow-sm mb-3 border-0 rounded-3">

    <div class="card-body">

        <div class="d-flex justify-content-between align-items-start">

           <!-- LEFT SIDE -->

<div style="width:75%;">

    <a href='DiscussionDetail.aspx?id=<%# Eval("DiscussionID") %>'
       class="fw-bold text-decoration-none fs-5">

        <%# Eval("Title") %>

    </a>

    <div class="mt-2">

        <span class="badge bg-primary me-1">
            <%# Eval("Category") %>
        </span>

        <span class="badge me-1"
              style='background-color:<%# Eval("StageColor") %>;color:white;'>

            <%# Eval("StageName") %>

        </span>

    </div>

    <p class="text-muted small mt-3 mb-2">

        <%#
        Eval("Description") != DBNull.Value
        ?
        Server.HtmlEncode(
            Eval("Description").ToString().Length > 150
            ?
            Eval("Description").ToString().Substring(0,150) + "..."
            :
            Eval("Description").ToString()
        )
        :
        ""
        %>

    </p>

</div>

            <!-- RIGHT SIDE -->

            <div class="text-end" style="min-width:140px;">

                <div class="small text-muted">

                    <%# Eval("CreatedOn","{0:dd-MM-yyyy}") %>

                </div>

                <div class="small text-muted mb-2">

                    <%# Eval("CreatedOn","{0:hh:mm tt}") %>

                </div>

                <div class="fw-semibold text-primary">

                    <i class="bi bi-chat-dots me-1"></i>

                    <%# Eval("ReplyCount") %> replies

                </div>

            </div>

        </div>

        <hr class="my-2" />

        <div class="small text-muted">

            Started by

            <strong>
                <%# Eval("CreatedByName") %>
            </strong>

        </div>

    </div>

</div>

</ItemTemplate>
      <FooterTemplate>
        <asp:Panel ID="pnlEmpty" Visible='<%# rptDiscussions.Items.Count == 0 %>' runat="server">
          <div class="p-4 text-center text-muted">No discussions found.</div>
        </asp:Panel>
      </FooterTemplate>
    </asp:Repeater>
  </div>
</div>
</asp:Content>
