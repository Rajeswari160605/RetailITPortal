<%@ Page Title="Task Detail" Language="C#" MasterPageFile="~/Site.master"
    AutoEventWireup="true" CodeFile="TaskDetail.aspx.cs"
    Inherits="Tasks_TaskDetail" %>


<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    <h4 class="mb-3"> Task Detail </h4> <asp:Label ID="lblMessage" runat="server" Visible="false" CssClass="alert d-block mb-3"> </asp:Label>

<div class="container mt-3">
    


    <!-- HEADER -->
    <div class="d-flex justify-content-between mb-3">
        <h3><asp:Literal ID="litTaskNumber" runat="server" /></h3>

        <div>
            <asp:HyperLink ID="lnkEdit" runat="server" CssClass="btn btn-primary btn-sm">Edit</asp:HyperLink>
            <a href="/Tasks/TaskList.aspx" class="btn btn-secondary btn-sm">Back</a>
        </div>
    </div>

    <!-- TASK INFO -->
    <div class="card mb-3">
        <div class="card-header">Task Info</div>
        <div class="card-body">

            <h5><asp:Literal ID="litTitle" runat="server" /></h5>

            <p><asp:Literal ID="litDescription" runat="server" /></p>

            <div class="row">
                <div class="col-md-4">Type: <asp:Literal ID="litTaskType" runat="server" /></div>
                <div class="col-md-4">Assigned: <asp:Literal ID="litAssignee" runat="server" /></div>
                <div class="col-md-4">Department: <asp:Literal ID="litDept" runat="server" /></div>
                <div class="col-md-4">Due: <asp:Literal ID="litDueDate" runat="server" /></div>
                <div class="col-md-4">Estimated: <asp:Literal ID="litEstHours" runat="server" /></div>
                <div class="col-md-4">Actual: <asp:Literal ID="litActualHours" runat="server" /></div>
                <div class="col-md-4">Project: <asp:Literal ID="litProject" runat="server" /></div>
                <div class="col-md-4">Created By: <asp:Literal ID="litCreatedBy" runat="server" /></div>
                <div class="col-md-4">Created: <asp:Literal ID="litCreatedDate" runat="server" /></div>
            </div>

        </div>
    </div>
    <div class="card mb-3">

    <div class="card-header">
        <strong>Application Details Summary</strong>
    </div>

    <div class="card-body">

        <asp:GridView
            ID="gvApplications"
            runat="server"
            AutoGenerateColumns="false"
            CssClass="table table-bordered table-hover">

            <Columns>

                <asp:BoundField
                    DataField="ApplicationName"
                    HeaderText="Application" />

                <asp:BoundField
                    DataField="ModuleName"
                    HeaderText="Module" />

                <asp:BoundField
                    DataField="SubModuleName"
                    HeaderText="Sub Module" />

                <asp:BoundField
                    DataField="HostedServer"
                    HeaderText="Hosted Server" />

                <asp:BoundField
                    DataField="DatabaseServer"
                    HeaderText="Database Server" />

                <asp:BoundField
                    DataField="SchemaName"
                    HeaderText="Schema" />

            </Columns>

        </asp:GridView>

    </div>

</div>
    <!-- DOCUMENTS -->

<div class="card mb-3">

    <div class="card-header">
        Documents
    </div>

    <div class="card-body">

        <asp:GridView
    ID="gvDocuments"
    runat="server"
    AutoGenerateColumns="false"
    CssClass="table table-bordered table-hover"
    OnRowCommand="gvDocuments_RowCommand">

            <Columns>

                <asp:BoundField
                    DataField="OriginalFileName"
                    HeaderText="File Name" />

                <asp:BoundField
                    DataField="UploadedOn"
                    HeaderText="Uploaded On"
                    DataFormatString="{0:dd-MMM-yyyy HH:mm}" />

                <asp:TemplateField HeaderText="Download">

                    <ItemTemplate>

                       <asp:LinkButton
    ID="btnDownload"
    runat="server"
    Text="Download"
    CssClass="btn btn-sm btn-success"
    CommandName="Download"
    CommandArgument='<%# Eval("FilePath") %>' />

                    </ItemTemplate>

                </asp:TemplateField>

            </Columns>

        </asp:GridView>

    </div>

</div>

    <!-- STAGE -->
    <div class="card mb-3">
        <div class="card-header">
            Current Stage:
            <asp:Literal ID="litCurrentStage" runat="server" />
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
            CssClass="btn btn-sm btn-primary me-2 mb-2">

            <%# Eval("StageName") %>

        </asp:LinkButton>

    </ItemTemplate>

</asp:Repeater>

            <asp:Panel ID="pnlNoTransition" runat="server" Visible="false">
                No further transitions
            </asp:Panel>

        </div>
    </div>
   <!-- SUBTASKS -->

<!-- SUBTASKS -->

<div class="card mb-3">

    <div class="card-header">
        SubTasks
    </div>

    <div class="card-body">

        <asp:Literal ID="litTest" runat="server"></asp:Literal>

        <asp:GridView
    ID="gvSubTasks"
    runat="server"
    AutoGenerateColumns="false"
    GridLines="Both"
    Width="100%"
    OnRowCommand="gvSubTasks_RowCommand">
            <Columns>

                <asp:BoundField
                    DataField="SubTaskID"
                    HeaderText="ID" />

                <asp:BoundField
                    DataField="SubTaskTitle"
                    HeaderText="SubTask Title" />

                <asp:BoundField
                    DataField="AssignedToName"
                    HeaderText="Assigned To" />

                <asp:BoundField
                    DataField="Priority"
                    HeaderText="Priority" />

                <asp:BoundField
                    DataField="Status"
                    HeaderText="Status" />
  
                <asp:BoundField
                    DataField="DueDate"
                    HeaderText="Due Date"
                    DataFormatString="{0:dd-MMM-yyyy}" />
                <asp:BoundField
    DataField="DocumentCount"
    HeaderText="Documents" />
                <asp:TemplateField HeaderText="Actions">

<ItemTemplate>

    <asp:LinkButton
        ID="btnEditSubTask"
        runat="server"
        Text="Edit"
        CssClass="btn btn-sm btn-primary me-1"
        CommandName="EditSubTask"
        CommandArgument='<%# Eval("SubTaskID") %>' />

    <asp:LinkButton
        ID="btnDeleteSubTask"
        runat="server"
        Text="Delete"
        CssClass="btn btn-sm btn-danger"
        CommandName="DeleteSubTask"
        CommandArgument='<%# Eval("SubTaskID") %>'
        OnClientClick="return confirm('Delete this subtask?');" />
    
<asp:LinkButton
    ID="btnSubTaskBug"
    runat="server"
    Text="Bugs"
    CssClass="btn btn-sm btn-warning"
    CommandName="SubTaskBug"
    CommandArgument='<%# Eval("SubTaskID") %>' />



</ItemTemplate>
                   
</asp:TemplateField>

            </Columns>

        </asp:GridView>

    </div>

</div>  
    
<!-- EDIT SUBTASK PANEL -->

<asp:Panel
    ID="pnlEditSubTask"
    runat="server"
    Visible="false"
    CssClass="card mt-3">

    <div class="card-header">
        Edit SubTask
    </div>

    <div class="card-body">

        <asp:HiddenField
            ID="hfSubTaskID"
            runat="server" />

        <div class="mb-3">

            <label>SubTask Title</label>

            <asp:TextBox
                ID="txtEditSubTaskTitle"
                runat="server"
                CssClass="form-control" />

        </div>

        <div class="mb-3">

            <label>Priority</label>

            <asp:DropDownList
                ID="ddlEditPriority"
                runat="server"
                CssClass="form-select">

                <asp:ListItem>Low</asp:ListItem>
                <asp:ListItem>Medium</asp:ListItem>
                <asp:ListItem>High</asp:ListItem>
                <asp:ListItem>Critical</asp:ListItem>

            </asp:DropDownList>
            
<asp:DropDownList
    ID="ddlEditStatus"
    runat="server"
    CssClass="form-select">

    <asp:ListItem>Pending</asp:ListItem>

    <asp:ListItem>In Progress</asp:ListItem>

    <asp:ListItem>Completed</asp:ListItem>

</asp:DropDownList>




        </div>

        <div class="mb-3">

            <label>Due Date</label>

            <asp:TextBox
                ID="txtEditDueDate"
                runat="server"
                TextMode="Date"
                CssClass="form-control" />

        </div>
        <hr />

<h5>SubTask Documents</h5>

<asp:GridView
    ID="gvSubTaskDocuments"
    runat="server"
    AutoGenerateColumns="false"
    CssClass="table table-bordered table-hover"
    OnRowCommand="gvSubTaskDocuments_RowCommand">

    <Columns>

        <asp:BoundField
            DataField="OriginalFileName"
            HeaderText="File Name" />

        <asp:BoundField
            DataField="UploadedOn"
            HeaderText="Uploaded On"
            DataFormatString="{0:dd-MMM-yyyy HH:mm}" />

        <asp:TemplateField HeaderText="Download">

            <ItemTemplate>

                <asp:LinkButton
                    ID="btnDownloadSubTaskDocument"
                    runat="server"
                    Text="Download"
                    CssClass="btn btn-success btn-sm"
                    CommandName="Download"
                    CommandArgument='<%# Eval("FilePath") %>' />

            </ItemTemplate>


        </asp:TemplateField>
        <asp:TemplateField HeaderText="Delete">

    <ItemTemplate>

        <asp:LinkButton
            ID="btnDeleteSubTaskDocument"
            runat="server"
            Text="Delete"
            CssClass="btn btn-danger btn-sm"
            CommandName="DeleteDocument"
            CommandArgument='<%# Eval("DocumentID") %>'
            OnClientClick="return confirm('Delete this document?');" />

    </ItemTemplate>

</asp:TemplateField>

    </Columns>

</asp:GridView>

<br />

<label>Add More Documents</label>

<asp:FileUpload
    ID="fuEditSubTaskDocuments"
    runat="server"
    AllowMultiple="true"
    CssClass="form-control" />

        <asp:Button
            ID="btnUpdateSubTask"
            runat="server"
            Text="Update SubTask"
            CssClass="btn btn-success"
            OnClick="btnUpdateSubTask_Click" />

    </div>

</asp:Panel>


    <!-- COMMENTS -->
    <div class="card mb-3">
        <div class="card-header">Comments</div>
        <div class="card-body">

            <asp:Repeater ID="rptComments" runat="server">
                <ItemTemplate>
                    <div class="mb-2">
                        <strong><%# Eval("FullName") %></strong>
                        <small>
                           
<%# Eval("AddedOn", "{0:yyyy-MM-dd HH:mm}") %>

                        </small>
                        <div><%# Eval("CommentText") %></div>
                    </div>
                </ItemTemplate>
            </asp:Repeater>

            <hr />

            <asp:TextBox ID="txtComment" runat="server"
                CssClass="form-control"
                TextMode="MultiLine" Rows="3" />

            <br />

            <asp:Button ID="btnAddComment" runat="server"
                Text="Add Comment"
                CssClass="btn btn-primary btn-sm"
                OnClick="btnAddComment_Click" />

        </div>
    </div>

    <!-- TIME LOG -->
    <div class="card mb-3">
        <div class="card-header">Time Logs</div>
        <div class="card-body">

            <asp:GridView ID="gvTimeLogs" runat="server"
                AutoGenerateColumns="false"
                CssClass="table table-bordered">

                <Columns>
                    <asp:BoundField DataField="LogDate" HeaderText="Date" />
                    <asp:BoundField DataField="HoursSpent" HeaderText="Hours" />
                    <asp:BoundField DataField="Activity" HeaderText="Activity" />
                    <asp:BoundField DataField="FullName" HeaderText="User" />
                </Columns>
            </asp:GridView>

            <hr />

            <asp:TextBox ID="txtLogDate" runat="server" TextMode="Date" CssClass="form-control" />
            <asp:TextBox ID="txtLogHours" runat="server" CssClass="form-control" placeholder="Hours" />
            <asp:TextBox ID="txtLogActivity" runat="server" CssClass="form-control" placeholder="Activity" />

            <br />

            <asp:Button ID="btnLogTime" runat="server"
                Text="Log Time"
                CssClass="btn btn-success btn-sm"
                OnClick="btnLogTime_Click" />

        </div>
    </div>
   

   
<!-- BUGS -->

<div class="card mb-3">

    <div class="card-header d-flex justify-content-between">

        <h6 class="mb-0">

            <i class="bi bi-bug"></i>

            Bugs / Issues (

            <asp:Label
                ID="lblBugCount"
                runat="server"
                Text="0">
            </asp:Label>

            )

        </h6>

        <asp:Button
            ID="btnAddBug"
            runat="server"
            Text="+ Add Bug"
            CssClass="btn btn-danger btn-sm"
            OnClick="btnAddBug_Click" />

    </div>

    <div class="card-body">

        <asp:GridView
            ID="gvBugs"
            runat="server"
            AutoGenerateColumns="false"
            CssClass="table table-bordered"
            EmptyDataText="No bugs logged">

            <Columns>

                <asp:BoundField
                    DataField="BugID"
                    HeaderText="Bug #" />

                <asp:BoundField
                    DataField="BugTitle"
                    HeaderText="Bug Title" />

                <asp:BoundField
                    DataField="Priority"
                    HeaderText="Priority" />

                <asp:BoundField
                    DataField="Status"
                    HeaderText="Status" />

            </Columns>

        </asp:GridView>

    </div>

</div>




</div>

</asp:Content>