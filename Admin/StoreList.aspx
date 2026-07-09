<%@ Page Title="Store Management" Language="C#" MasterPageFile="~/Site.master" AutoEventWireup="true" CodeFile="StoreList.aspx.cs" Inherits="Admin_StoreList" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">

<div class="page-header d-flex justify-content-between align-items-center">

    <div>
        <h4 class="mb-0">
            <i class="bi bi-shop me-2"></i>
            Store Management
        </h4>

        <nav aria-label="breadcrumb">
            <ol class="breadcrumb mb-0 small">
                <li class="breadcrumb-item">
                    <a href="~/Dashboard/Dashboard.aspx" runat="server">
                        Dashboard
                    </a>
                </li>

                <li class="breadcrumb-item active">
                    Stores
                </li>
            </ol>
        </nav>
    </div>

    <button class="btn btn-primary btn-sm"
            data-bs-toggle="modal"
            data-bs-target="#storeModal"
            onclick="clearStoreForm()">

        <i class="bi bi-plus-circle me-1"></i>
        Add Store

    </button>

</div>

<asp:Label ID="lblMessage"
           runat="server"
           Visible="false"
           CssClass="alert d-block mb-3">
</asp:Label>

<!-- FILTER -->

<div class="card mb-3">

    <div class="card-body py-2">

        <div class="row g-2 align-items-end">

            <div class="col-md-3">

                <asp:TextBox ID="txtSearch"
                             runat="server"
                             CssClass="form-control form-control-sm"
                             placeholder="Search store code / name..." />

            </div>

            <div class="col-md-2">

                <asp:DropDownList ID="ddlZone"
                                  runat="server"
                                  CssClass="form-select form-select-sm">

                    <asp:ListItem Value="">
                        All Zones
                    </asp:ListItem>

                </asp:DropDownList>

            </div>

            <div class="col-md-2">

                <asp:DropDownList ID="ddlState"
                                  runat="server"
                                  CssClass="form-select form-select-sm">

                    <asp:ListItem Value="">
                        All States
                    </asp:ListItem>

                </asp:DropDownList>

            </div>

            <div class="col-md-2">

                <asp:DropDownList ID="ddlStatus"
                                  runat="server"
                                  CssClass="form-select form-select-sm">

                    <asp:ListItem Value="">
                        All Status
                    </asp:ListItem>

                    <asp:ListItem Value="1">
                        Active
                    </asp:ListItem>

                    <asp:ListItem Value="0">
                        Inactive
                    </asp:ListItem>

                </asp:DropDownList>

            </div>

            <div class="col-md-1">

                <asp:Button ID="btnFilter"
                            runat="server"
                            Text="Filter"
                            CssClass="btn btn-primary btn-sm w-100"
                            OnClick="btnFilter_Click" />

            </div>

            <div class="col-md-1">

                <asp:Label ID="lblCount"
                           runat="server"
                           CssClass="text-muted small">
                </asp:Label>

            </div>

        </div>

    </div>

</div>

<!-- GRID -->

<div class="card">

    <div class="card-body p-0">

        <div class="table-responsive">

           <asp:GridView ID="gvStores"
    runat="server"
    CssClass="table table-hover table-sm mb-0"
    AutoGenerateColumns="false"
    DataKeyNames="StoreID"
    OnRowCommand="gvStores_RowCommand">

    <Columns>

        <asp:BoundField DataField="StoreCode"
            HeaderText="Code" />

        <asp:BoundField DataField="StoreName"
            HeaderText="Store Name" />

        <asp:BoundField DataField="StoreCity"
            HeaderText="City" />

        <asp:BoundField DataField="StoreState"
            HeaderText="State" />

        <asp:BoundField DataField="StoreZone"
            HeaderText="Zone" />

        <asp:BoundField DataField="StoreRegion"
            HeaderText="Region" />

        <asp:TemplateField HeaderText="Status">

            <ItemTemplate>

                <asp:Label
                    ID="lblStatus"
                    runat="server"
                    Text='<%# Eval("IsActive") %>'
                    CssClass="badge bg-success">
                </asp:Label>

            </ItemTemplate>

        </asp:TemplateField>

        <asp:TemplateField HeaderText="Actions">

            <ItemTemplate>

                <asp:Button
                    ID="btnEdit"
                    runat="server"
                    Text="Edit"
                    CommandName="Edit"
                    CommandArgument='<%# Eval("StoreID") %>'
                    CssClass="btn btn-sm btn-primary" />

                &nbsp;

                <asp:Button
                    ID="btnToggle"
                    runat="server"
                    Text="Toggle"
                    CommandName="Toggle"
                    CommandArgument='<%# Eval("StoreID") %>'
                    CssClass="btn btn-sm btn-warning" />

            </ItemTemplate>

        </asp:TemplateField>

    </Columns>

</asp:GridView>

        </div>

    </div>

</div>

<!-- STORE MODAL -->

<div class="modal fade"
     id="storeModal"
     tabindex="-1">

    <div class="modal-dialog">

        <div class="modal-content">

            <div class="modal-header">

                <h5 class="modal-title">
                    Store Details
                </h5>

                <button type="button"
                        class="btn-close"
                        data-bs-dismiss="modal">
                </button>

            </div>

            <div class="modal-body">

                <asp:HiddenField ID="hfStoreID"
                                 runat="server"
                                 Value="0" />

                <div class="row g-3">

                    <div class="col-md-4">

                        <label class="form-label">
                            Store Code
                        </label>

                        <asp:TextBox ID="txtStoreCode"
                                     runat="server"
                                     CssClass="form-control"
                                     MaxLength="10" />

                    </div>

                    <div class="col-md-8">

                        <label class="form-label">
                            Store Name
                        </label>

                        <asp:TextBox ID="txtStoreName"
                                     runat="server"
                                     CssClass="form-control"
                                     MaxLength="150" />

                    </div>

                    <div class="col-md-6">

                        <label class="form-label">
                            City
                        </label>

                        <asp:TextBox ID="txtCity"
                                     runat="server"
                                     CssClass="form-control"
                                     MaxLength="100" />

                    </div>

                    <div class="col-md-6">

                        <label class="form-label">
                            State
                        </label>

                        <asp:TextBox ID="txtState"
                                     runat="server"
                                     CssClass="form-control"
                                     MaxLength="100" />

                    </div>

                    <div class="col-md-6">

                        <label class="form-label">
                            Zone
                        </label>

                        <asp:TextBox ID="txtZone"
                                     runat="server"
                                     CssClass="form-control"
                                     MaxLength="50" />

                    </div>

                    <div class="col-md-6">

                        <label class="form-label">
                            Region
                        </label>

                        <asp:TextBox ID="txtRegion"
                                     runat="server"
                                     CssClass="form-control"
                                     MaxLength="50" />

                    </div>

                </div>

            </div>

            <div class="modal-footer">

                <button type="button"
                        class="btn btn-outline-secondary"
                        data-bs-dismiss="modal">

                    Cancel

                </button>

                <asp:Button ID="btnSaveStore"
                            runat="server"
                            Text="Save Store"
                            CssClass="btn btn-primary"
                            OnClick="btnSaveStore_Click" />

            </div>

        </div>

    </div>

</div>

<script>

    function clearStoreForm() {

        document.getElementById('<%= hfStoreID.ClientID %>').value = '0';

    document.getElementById('<%= txtStoreCode.ClientID %>').value = '';

    document.getElementById('<%= txtStoreName.ClientID %>').value = '';

    document.getElementById('<%= txtCity.ClientID %>').value = '';

    document.getElementById('<%= txtState.ClientID %>').value = '';

    document.getElementById('<%= txtZone.ClientID %>').value = '';

    document.getElementById('<%= txtRegion.ClientID %>').value = '';
    }

</script>

</asp:Content>