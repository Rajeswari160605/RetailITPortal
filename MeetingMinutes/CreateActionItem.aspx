<%@ Page Title="Add Action Item"
    Language="C#"
    MasterPageFile="~/Site.master"
    AutoEventWireup="true"
    CodeFile="CreateActionItem.aspx.cs"
    Inherits="MeetingMinutes_CreateActionItem" %>

<asp:Content ID="Content1"
    ContentPlaceHolderID="MainContent"
    runat="server">

<div class="page-header d-flex justify-content-between align-items-center mb-4">

    <div>
        <h2 class="mb-0">
            <i class="bi bi-list-check me-2"></i>
            Add Action Item
        </h2>

        <nav aria-label="breadcrumb">
            <ol class="breadcrumb mb-0 mt-1">
                <li class="breadcrumb-item">
                    <a href="/Dashboard/Dashboard.aspx">Dashboard</a>
                </li>

                <li class="breadcrumb-item">
                    <a href="MeetingList.aspx">Meetings</a>
                </li>

                <li class="breadcrumb-item active">
                    Edit Action Item
                </li>

            </ol>
        </nav>

    </div>

</div>


<asp:Panel ID="pnlError"
    runat="server"
    Visible="false"
    CssClass="alert alert-danger">

    <asp:Literal
        ID="litError"
        runat="server" />

</asp:Panel>


<div class="card shadow-sm">

    <div class="card-header">

        <h5 class="mb-0">
            New Action Item
        </h5>

    </div>

    <div class="card-body">

        <div class="row g-3">

            <div class="col-12">

                <label class="form-label fw-semibold">
                    Action Description
                    <span class="text-danger">*</span>
                </label>

                <asp:TextBox
                    ID="txtDescription"
                    runat="server"
                    CssClass="form-control"
                    TextMode="MultiLine"
                    Rows="3" />

                <asp:RequiredFieldValidator
                    runat="server"
                    ControlToValidate="txtDescription"
                    ErrorMessage="Required"
                    CssClass="text-danger small" />

            </div>


            <div class="col-md-6">

                <label class="form-label fw-semibold">
                    Assigned To
                </label>

                <asp:DropDownList
                    ID="ddlAssignedTo"
                    runat="server"
                    CssClass="form-select select2" />

            </div>


            <div class="col-md-6">

                <label class="form-label fw-semibold">
                    Due Date
                </label>

                <asp:TextBox
                    ID="txtDueDate"
                    runat="server"
                    CssClass="form-control"
                    TextMode="Date" />

            </div>


            <div class="col-md-6">

                <label class="form-label fw-semibold">
                    Priority
                </label>

                <asp:DropDownList
                    ID="ddlPriority"
                    runat="server"
                    CssClass="form-select">

                    <asp:ListItem>Low</asp:ListItem>
                    <asp:ListItem>Medium</asp:ListItem>
                    <asp:ListItem>High</asp:ListItem>
                    <asp:ListItem>Critical</asp:ListItem>

                </asp:DropDownList>

            </div>


            <div class="col-md-6">

                <label class="form-label fw-semibold">
                    Status
                </label>

                <asp:DropDownList
                    ID="ddlStatus"
                    runat="server"
                    CssClass="form-select">

                    <asp:ListItem>Pending</asp:ListItem>
                    <asp:ListItem>In Progress</asp:ListItem>
                    <asp:ListItem>Completed</asp:ListItem>

                </asp:DropDownList>

            </div>


            <div class="col-12">

                <label class="form-label fw-semibold">
                    Notes
                </label>

                <asp:TextBox
                    ID="txtNotes"
                    runat="server"
                    CssClass="form-control"
                    TextMode="MultiLine"
                    Rows="5" />

            </div>


            <div class="col-12 text-end">

                <a href="javascript:history.back()"
                    class="btn btn-secondary me-2">

                    Cancel

                </a>

                <asp:Button
                    ID="btnSave"
                    runat="server"
                    Text="Create Action Item"
                    CssClass="btn btn-primary"
                    OnClick="btnSave_Click" />

            </div>

        </div>

    </div>

</div>

<script>

    $(function () {

        if (typeof $.fn.select2 !== 'undefined') {

            $('.select2').select2({

                width: '100%'

            });

        }

    });

</script>

</asp:Content>