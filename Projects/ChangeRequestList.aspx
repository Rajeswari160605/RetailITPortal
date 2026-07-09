<%@ Page Language="C#" MasterPageFile="~/Site.master" AutoEventWireup="true"
         CodeFile="ChangeRequestList.aspx.cs" Inherits="Projects_ChangeRequestList" %>

<asp:Content ContentPlaceHolderID="PageTitle" runat="server">Change Requests</asp:Content>
<asp:Content ContentPlaceHolderID="MainContent" runat="server">

<div class="breadcrumb-bar"><a href="../Dashboard/Dashboard.aspx">Home</a> / Change Requests</div>
<div class="page-header">
    <h1><i class="fas fa-code-branch me-2 text-danger"></i>Change Requests</h1>
    <div class="page-actions">
        <a href="CreateCR.aspx" class="btn btn-primary btn-sm"><i class="fas fa-plus me-1"></i>New CR</a>
    </div>
</div>

<!-- Filters -->
<div class="filter-bar">
    <div class="row g-2 align-items-end">
        <div class="col-md-3">
            <label class="form-label mb-1">Search</label>
            <input type="text" id="txtSearch" class="form-control form-control-sm table-search" data-target="#gvCR" placeholder="CR No, Title, App..." />
        </div>
        <div class="col-md-2">
            <label class="form-label mb-1">Stage</label>
            <asp:DropDownList ID="ddlStage" runat="server" CssClass="form-select form-select-sm" AutoPostBack="true" OnSelectedIndexChanged="Filter_Changed" />
        </div>
        <div class="col-md-2">
            <label class="form-label mb-1">Priority</label>
            <asp:DropDownList ID="ddlPriority" runat="server" CssClass="form-select form-select-sm" AutoPostBack="true" OnSelectedIndexChanged="Filter_Changed">
                <asp:ListItem Value="">All Priorities</asp:ListItem>
                <asp:ListItem>Critical</asp:ListItem>
                <asp:ListItem>High</asp:ListItem>
                <asp:ListItem>Medium</asp:ListItem>
                <asp:ListItem>Low</asp:ListItem>
            </asp:DropDownList>
        </div>
        <div class="col-md-2">
            <label class="form-label mb-1">App Type</label>
            <asp:DropDownList ID="ddlAppType" runat="server" CssClass="form-select form-select-sm" AutoPostBack="true" OnSelectedIndexChanged="Filter_Changed">
                <asp:ListItem Value="">All Types</asp:ListItem>
                <asp:ListItem>Oracle</asp:ListItem>
                <asp:ListItem>.NET Web</asp:ListItem>
                <asp:ListItem>.NET Windows</asp:ListItem>
                <asp:ListItem>Android</asp:ListItem>
                <asp:ListItem>Flutter</asp:ListItem>
            </asp:DropDownList>
        </div>
        <div class="col-md-2">
            <label class="form-label mb-1">Assigned To</label>
            <asp:DropDownList ID="ddlAssignee" runat="server" CssClass="form-select form-select-sm" AutoPostBack="true" OnSelectedIndexChanged="Filter_Changed" />
        </div>
        <div class="col-md-1 text-end">
            <asp:LinkButton ID="btnReset" runat="server" CssClass="btn btn-sm btn-outline-secondary" OnClick="btnReset_Click">
                <i class="fas fa-undo"></i>
            </asp:LinkButton>
        </div>
    </div>
</div>

<div class="card">
    <div class="card-header justify-content-between">
        <span><i class="fas fa-list me-1"></i>
            <asp:Label ID="lblCount" runat="server" Text="All Change Requests"></asp:Label>
        </span>
        <div class="d-flex gap-2">
            <a href="ExportCRs.aspx" class="btn btn-sm btn-outline-success"><i class="fas fa-file-excel me-1"></i>Export</a>
        </div>
    </div>
    <div class="table-responsive">
        <asp:GridView ID="gvCR" runat="server" AutoGenerateColumns="false"
            CssClass="table table-hover mb-0" GridLines="None"
            EmptyDataText="<div class='empty-state py-4'><i class='fas fa-inbox fa-2x'></i><p>No change requests found.</p></div>">
            <Columns>
                <asp:TemplateField HeaderText="CR Number" SortExpression="CRNumber">
                    <ItemTemplate>
                        <a href="CRDetail.aspx?id=<%# Eval("CRID") %>" class="fw-bold"><%# Eval("CRNumber") %></a>
                    </ItemTemplate>
                </asp:TemplateField>
                <asp:TemplateField HeaderText="Title">
                    <ItemTemplate>
                        <a href="CRDetail.aspx?id=<%# Eval("CRID") %>">
                            <span class="text-truncate-2" style="max-width:250px;display:block"><%# Eval("CRTitle") %></span>
                        </a>
                    </ItemTemplate>
                </asp:TemplateField>
                <asp:TemplateField HeaderText="Application">
                    <ItemTemplate>
                        <small><%# Eval("ApplicationName") %></small><br/>
                        <small class="badge bg-light text-dark border"><%# Eval("ApplicationType") %></small>
                    </ItemTemplate>
                </asp:TemplateField>
                <asp:TemplateField HeaderText="Priority">
                    <ItemTemplate>
                        <span class="priority-badge bg-<%# RetailITPortal.App_Code.Utilities.GetPriorityBadge(Eval("Priority").ToString()) %> text-white">
                            <%# Eval("Priority") %>
                        </span>
                    </ItemTemplate>
                </asp:TemplateField>
                <asp:TemplateField HeaderText="Stage">
                    <ItemTemplate>
                        <span class="stage-badge" style="background:<%# Eval("StageColor") %>">
                            <%# Eval("StageName") %>
                        </span>
                    </ItemTemplate>
                </asp:TemplateField>
                <asp:TemplateField HeaderText="Assigned To">
                    <ItemTemplate>
                        <div class="d-flex align-items-center gap-1">
                            <div class="avatar"><%# GetInitials(Eval("AssigneeName").ToString()) %></div>
                            <small><%# Eval("AssigneeName") %></small>
                        </div>
                    </ItemTemplate>
                </asp:TemplateField>
                <asp:TemplateField HeaderText="Requested By">
                    <ItemTemplate><small><%# Eval("RequesterName") %></small></ItemTemplate>
                </asp:TemplateField>
                <asp:TemplateField HeaderText="Delivery">
                    <ItemTemplate>
                        <small class='<%# IsOverdue(Eval("PlannedDelivery"),Eval("StageFinal")) ? "text-danger fw-bold" : "text-muted" %>'>
                            <%# RetailITPortal.App_Code.Utilities.FormatDate(Eval("PlannedDelivery")) %>
                        </small>
                    </ItemTemplate>
                </asp:TemplateField>
                <asp:TemplateField HeaderText="Created">
                    <ItemTemplate><small class="text-muted"><%# RetailITPortal.App_Code.Utilities.FormatDate(Eval("CreatedOn")) %></small></ItemTemplate>
                </asp:TemplateField>
                <asp:TemplateField HeaderText="" ItemStyle-Width="80px">
                    <ItemTemplate>
                        <a href="CRDetail.aspx?id=<%# Eval("CRID") %>" class="btn btn-sm btn-outline-primary btn-icon" title="View"><i class="fas fa-eye"></i></a>
                        <asp:HyperLink runat="server" NavigateUrl='<%# "EditCR.aspx?id=" + Eval("CRID") %>'
                            CssClass="btn btn-sm btn-outline-secondary btn-icon" ToolTip="Edit"><i class="fas fa-edit"></i></asp:HyperLink>
                    </ItemTemplate>
                </asp:TemplateField>
            </Columns>
        </asp:GridView>
    </div>
</div>

</asp:Content>
