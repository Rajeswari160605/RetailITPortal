<%@ Page Language="C#" AutoEventWireup="true" CodeFile="Login.aspx.cs" Inherits="Login_Login" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <title>Login | Retail IT Portal</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/css/bootstrap.min.css" rel="stylesheet" />
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css" rel="stylesheet" />
    <link href="<%=ResolveUrl("~/Assets/css/site.css")%>" rel="stylesheet" />
</head>
    
<body>
    <form id="form1" runat="server">
<div class="login-wrapper">
    <div class="login-card">
        <div class="login-logo">
            <i class="fas fa-store-alt fa-2x text-primary mb-2"></i>
            <h2>Retail IT Portal</h2>
            <p>Project &amp; Task Management System</p>
        </div>

        <asp:Panel ID="pnlError" runat="server" Visible="false" CssClass="alert alert-danger py-2 mb-3" role="alert">
            <i class="fas fa-exclamation-triangle me-2"></i>
            <asp:Label ID="lblError" runat="server"></asp:Label>
        </asp:Panel>

        <div class="mb-3">
            <label for="txtUsername" class="form-label">Username</label>
            <div class="input-group">
                <span class="input-group-text"><i class="fas fa-user text-muted"></i></span>
                <asp:TextBox ID="txtUsername" runat="server" CssClass="form-control"
                             placeholder="Enter username" autocomplete="username" />
            </div>
            <asp:RequiredFieldValidator ID="rfvUser" runat="server" ControlToValidate="txtUsername"
                ErrorMessage="Username is required." CssClass="text-danger" Display="Dynamic" ForeColor="" Style="font-size:.75rem" />
        </div>

        <div class="mb-4">
            <label for="txtPassword" class="form-label">Password</label>
            <div class="input-group">
                <span class="input-group-text"><i class="fas fa-lock text-muted"></i></span>
                <asp:TextBox ID="txtPassword" runat="server" TextMode="Password"
                             CssClass="form-control" placeholder="Enter password" autocomplete="current-password" />
                <button class="btn btn-outline-secondary" type="button" id="togglePwd" tabindex="-1">
                    <i class="fas fa-eye" id="pwdIcon"></i>
                </button>
            </div>

            <div class="text-end mb-3">

    <asp:HyperLink
    ID="lnkForgotPassword"
    runat="server"
    NavigateUrl="~/Login/ForgotPassword.aspx"
    CssClass="text-decoration-none small">

    Forgot Password?

</asp:HyperLink>

</div>
            <asp:RequiredFieldValidator ID="rfvPwd" runat="server" ControlToValidate="txtPassword"
                ErrorMessage="Password is required." CssClass="text-danger" Display="Dynamic" ForeColor="" Style="font-size:.75rem" />
        </div>

        <div class="d-grid">
            <asp:Button ID="btnLogin" runat="server" Text="Sign In" CssClass="btn btn-primary btn-lg"
                        OnClick="btnLogin_Click" />
        </div>

        <hr class="my-3" />
        <p class="text-center text-muted mb-0" style="font-size:.72rem">
            &copy; <%= DateTime.Now.Year %> Retail IT Division. All rights reserved.
        </p>
    </div>
</div>

<script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
<script>
    $('#togglePwd').click(function () {
        var $p = $('#<%= txtPassword.ClientID %>');
        if ($p.attr('type') === 'password') {
            $p.attr('type', 'text');
            $('#pwdIcon').removeClass('fa-eye').addClass('fa-eye-slash');
        } else {
            $p.attr('type', 'password');
            $('#pwdIcon').removeClass('fa-eye-slash').addClass('fa-eye');
        }
    });
    // Enter key
    $('#<%= txtPassword.ClientID %>').keypress(function (e) {
        if (e.which === 13) $('#<%= btnLogin.ClientID %>').click();
    });
</script>
        </form>
</body>
</html>
