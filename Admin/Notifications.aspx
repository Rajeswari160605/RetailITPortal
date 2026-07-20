
<%@ Page Title="Notifications" Language="C#" MasterPageFile="~/Site.master"
    AutoEventWireup="true" CodeFile="Notifications.aspx.cs"
    Inherits="Admin_Notifications" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">

<div class="page-header d-flex justify-content-between align-items-center">
    <div>
        <h4 class="mb-0">
            <i class="bi bi-bell me-2"></i>Notifications
        </h4>

        <nav aria-label="breadcrumb">
            <ol class="breadcrumb mb-0 small">
                <li class="breadcrumb-item">
                    <a href="../Dashboard/Dashboard.aspx">Dashboard</a>
                </li>
                <li class="breadcrumb-item active">Notifications</li>
            </ol>
        </nav>
    </div>

    <div>
        <asp:Button ID="btnMarkAll"
            runat="server"
            Text="Mark All as Read"
            CssClass="btn btn-sm btn-outline-primary"
            OnClick="btnMarkAll_Click" />
    </div>
</div>

<div class="card">
    <div class="card-body p-0">

        <asp:Repeater ID="rptNotifications"
            runat="server"
            OnItemCommand="rptNotifications_ItemCommand">

            <HeaderTemplate>
                <div class="list-group list-group-flush">
            </HeaderTemplate>

            <ItemTemplate>

                <div class='list-group-item list-group-item-action <%# Convert.ToBoolean(Eval("IsRead")) ? "" : "list-group-item-light fw-semibold" %>'
     onclick="window.location='<%# GetNotificationUrl(Eval("EntityType").ToString(), Eval("EntityID")) %>'"
     style="cursor:pointer;">

                    <div class="d-flex justify-content-between align-items-start">

                        <div class="flex-grow-1">

                            <div class="d-flex align-items-center gap-2 mb-1">

                                <%# Convert.ToBoolean(Eval("IsRead")) ? "" : "<span class='badge bg-primary'>New</span>" %>

                                <span><%# Eval("Title") %></span>

                            </div>

                            <p class="mb-1 text-muted small">
                             <a href='<%# GetNotificationUrl(Eval("EntityType").ToString(), Eval("EntityID")) %>'
                             class="text-decoration-none text-reset">
                             <%# Eval("Message") %>
                             </a>
                           </p>

                            <small class="text-muted">
                                <%# Eval("CreatedOn") %>
                            </small>

                        </div>

                        <div class="ms-3">

                            <asp:LinkButton
                                ID="lnkRead"
                                runat="server"
                                Text="Mark Read"
                                CssClass="btn btn-sm btn-outline-secondary"
                                CommandName="MarkRead"
                                CommandArgument='<%# Eval("NotificationID") %>'
                                Visible='<%# !Convert.ToBoolean(Eval("IsRead")) %>'>
                            </asp:LinkButton>

                        </div>

                    </div>

                </div>

            </ItemTemplate>

            <FooterTemplate>
                </div>
            </FooterTemplate>

        </asp:Repeater>

        <asp:Label ID="lblEmpty"
            runat="server"
            Visible="false"
            CssClass="text-muted text-center d-block p-4">
            No notifications.
        </asp:Label>

    </div>
</div>

</asp:Content>

