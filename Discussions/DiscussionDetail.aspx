
<%@ Page Title="Discussion"
    Language="C#"
    MasterPageFile="~/Site.master"
    AutoEventWireup="true"
    CodeFile="DiscussionDetail.aspx.cs"
    Inherits="Discussions_DiscussionDetail" %>

<asp:Content ID="Content1"
    ContentPlaceHolderID="MainContent"
    runat="server">

<div class="page-header d-flex justify-content-between align-items-center mb-3">

    <div>
        <h2 class="mb-0">
            <asp:Literal ID="litTitle" runat="server" />
        </h2>

        <div class="mt-1">
            <asp:Literal ID="litBadges" runat="server" />
        </div>
    </div>

    <a href="DiscussionList.aspx"
       class="btn btn-outline-secondary btn-sm">

        <i class="bi bi-arrow-left me-1"></i>

        Back

    </a>

</div>

<div class="row g-4">

    <!-- LEFT -->

    <div class="col-lg-8">

        <!-- DISCUSSION -->

        <div class="card shadow-sm mb-4">

            <div class="card-body">

                <p>
                    <asp:Literal ID="litDescription" runat="server" />
                </p>

                <div class="row g-2 mt-1 pt-2 border-top">

                    <div class="col-md-4">

                        <small class="text-muted d-block">
                            Started By
                        </small>

                        <strong>
                            <asp:Literal ID="litCreatedBy" runat="server" />
                        </strong>

                    </div>
                    <div class="col-md-4">

                           <small class="text-muted d-block">
                                 Project
                           </small>

                            <strong>
                                   <asp:Literal ID="litProject" runat="server" />
                           </strong>

                    </div>

                    <div class="col-md-4">

                        <small class="text-muted d-block">
                            Department
                        </small>

                        <strong>
                            <asp:Literal ID="litDept" runat="server" />
                        </strong>

                    </div>
                    
                    

                    <div class="col-md-4">

                           <small class="text-muted d-block">
                                      Priority
                           </small>

                           <strong>
                                     <asp:Literal ID="litPriority" runat="server" />
                           </strong>

                    </div>

                    <div class="col-md-4">

                         <small class="text-muted d-block">
                                        Created Date
                         </small>

                         <strong>
                              <asp:Literal ID="litCreatedDate" runat="server" />
                         </strong>

                   </div>

                    <div class="col-md-4">

                        <small class="text-muted d-block">
                            Linked CR
                        </small>

                        <strong>
                            <asp:Literal ID="litCR" runat="server" />
                        </strong>

                    </div>


                </div>

            </div>

        </div>

        <!-- MOVE STAGE -->

        <div class="card shadow-sm mb-4">

            <div class="card-header fw-semibold">
                Move Stage
            </div>

            <div class="card-body">

               
                    <asp:Repeater ID="rptNextStages"
                       runat="server"
                       OnItemCommand="rptNextStages_ItemCommand">





                    <ItemTemplate>

                        <asp:LinkButton
                            runat="server"
                            CommandName="MoveStage"
                            CommandArgument='<%# Eval("StageID") %>'
                            CssClass="btn btn-sm me-2 mb-2"
                            Style='<%# "background-color:" + Eval("StageColor") + ";color:#fff;border:none;" %>'>

                            <%# Eval("StageName") %>

                        </asp:LinkButton>

                    </ItemTemplate>

                </asp:Repeater>

            </div>

        </div>

        <!-- DISCUSSION THREAD -->
       <!-- DISCUSSION STAGES -->

<div class="card shadow-sm mb-4">

    <div class="card-header fw-semibold">
        Discussion Stages
    </div>

    <div class="card-body">

        <asp:Repeater ID="rptStages" runat="server">

            <ItemTemplate>

                <span class="badge bg-secondary me-2 mb-2">
                    <%# Eval("StageName") %>
                </span>

            </ItemTemplate>

        </asp:Repeater>

    </div>

</div>

        <div class="card shadow-sm mb-4">

            <div class="card-header fw-semibold">

                <i class="bi bi-chat me-2"></i>

                Discussion Thread

            </div>

            <div class="card-body">

                <asp:Repeater ID="rptReplies"
                    runat="server"
                    OnItemCommand="rptReplies_ItemCommand">

                    <ItemTemplate>

                        <div class="d-flex mb-4">

                            <div class="avatar-circle me-3"
                                 style="flex-shrink:0">

                                <%# Eval("FullName").ToString().Substring(0,1) %>

                            </div>

                            <div class="flex-grow-1 bg-light rounded p-3">

                                <div class="d-flex justify-content-between">

                                    <strong>
                                        <%# Eval("FullName") %>
                                    </strong>

                                    <small class="text-muted">
                                        <%# Eval("CreatedOn") %>
                                    </small>

                                </div>

                                <p class="mb-1 mt-2">

                                    <%# Server.HtmlEncode(
                                        Eval("ReplyMessage").ToString())
                                        .Replace("&#10;", "<br/>") %>

                                </p>

                                <asp:Panel ID="pnlConvert"
                                    runat="server"
                                    Visible='<%# Eval("TaskID")==DBNull.Value %>'>

                                    <asp:LinkButton
                                        runat="server"
                                        CommandName="ConvertToTask"
                                        CommandArgument='<%# Eval("ReplyID") %>'
                                        CssClass="btn btn-outline-success btn-sm">

                                        <i class="bi bi-arrow-right-circle me-1"></i>

                                        Convert to Task

                                    </asp:LinkButton>

                                </asp:Panel>

<asp:Panel ID="pnlTask"
    runat="server"
    Visible='<%# Eval("TaskID") != DBNull.Value %>'>

    <a runat="server"
       href='<%# "/Tasks/TaskDetail.aspx?id=" + Eval("TaskID").ToString() %>'
       class="btn btn-outline-secondary btn-sm">

        <i class="bi bi-check2 me-1"></i>

        Task Created

    </a>

</asp:Panel>



                            </div>

                        </div>

                    </ItemTemplate>

                </asp:Repeater>

                <hr />

                <div class="mb-2">

                    <label class="fw-semibold">
                        Add to Discussion
                    </label>

                    <asp:TextBox ID="txtReply"
                        runat="server"
                        CssClass="form-control"
                        TextMode="MultiLine"
                        Rows="4"
                        placeholder="Share your thoughts..." />

                </div>

                <asp:Button ID="btnReply"
                    runat="server"
                    Text="Post Reply"
                    CssClass="btn btn-primary"
                    OnClick="btnReply_Click" />

            </div>

        </div>

    </div>

    <!-- RIGHT -->

    <div class="col-lg-4">

        <!-- PARTICIPANTS -->

        <div class="card shadow-sm mb-3">

            <div class="card-header fw-semibold">
                Participants
            </div>

            <div class="card-body">

                <asp:Repeater ID="rptParticipants"
                    runat="server">

                    <ItemTemplate>

                        <div class="d-flex align-items-center mb-2">

                            

                            <span class="small">
                                <%# Eval("FullName") %>
                            </span>

                        </div>

                    </ItemTemplate>

                </asp:Repeater>

            </div>

        </div>

        <!-- STATS -->

        <div class="card shadow-sm">

            <div class="card-header fw-semibold">
                Stats
            </div>

            <div class="card-body">

                <div class="d-flex justify-content-between small mb-1">

                    <span class="text-muted">
                        Replies
                    </span>

                    <strong>
                        <asp:Literal ID="litReplyCount" runat="server" />
                    </strong>

                </div>
                <div class="d-flex justify-content-between small mb-1">

    <span class="text-muted">
        Participants
    </span>

    <strong>
        <asp:Literal ID="litParticipantCount" runat="server" />
    </strong>

</div>

                <div class="d-flex justify-content-between small mb-1">

                    <span class="text-muted">
                        Tasks Created
                    </span>

                    <strong>
                        <asp:Literal ID="litTaskCount" runat="server" />
                    </strong>

                </div>

            </div>

        </div>

    </div>

</div>

</asp:Content>

