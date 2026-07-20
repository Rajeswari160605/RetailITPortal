<%@ Page Language="C#" AutoEventWireup="true"
    CodeFile="ForgotPassword.aspx.cs"
    Inherits="Login_ForgotPassword" %>

<!DOCTYPE html>

<html lang="en">

<head runat="server">
    
    <meta charset="utf-8" />

    <meta name="viewport" content="width=device-width, initial-scale=1" />

    <title>Forgot Password | Retail IT Portal</title>

    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/css/bootstrap.min.css" rel="stylesheet" />

    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css" rel="stylesheet" />

    <link href="<%=ResolveUrl("~/Assets/css/site.css")%>" rel="stylesheet" />

</head>

<body>

<form id="form1" runat="server">

<div class="login-wrapper">

<div class="login-card">

    <div class="login-logo">

        <i class="fas fa-key fa-2x text-primary mb-2"></i>

        <h2>Forgot Password</h2>

        <p>Reset your Retail IT Portal password</p>

    </div>

    <asp:Panel
        ID="pnlMessage"
        runat="server"
        Visible="false"
        CssClass="alert alert-info">

        <asp:Label
            ID="lblMessage"
            runat="server" />

    </asp:Panel>

    <div class="mb-3">

        <label class="form-label">

            Username or Email

        </label>

        <div class="input-group">

            <span class="input-group-text">

                <i class="fas fa-user"></i>

            </span>

            <asp:TextBox
                ID="txtUsername"
                runat="server"
                CssClass="form-control"
                placeholder="Enter Username or Email" />

        </div>

    </div>

    <div class="d-grid">

        <asp:Button
            ID="btnSendOTP"
            runat="server"
            Text="Send OTP"
            CssClass="btn btn-primary btn-lg"
            OnClick="btnSendOTP_Click" />

    </div>
    <asp:Panel
    ID="pnlResetPassword"
    runat="server"
    Visible="false">

    <div class="mt-4">

        <label class="form-label">Enter OTP</label>

        <asp:TextBox
            ID="txtOTP"
            runat="server"
            CssClass="form-control"
            MaxLength="6" />

    </div>

    <div class="mt-3">

        <label class="form-label">New Password</label>

        <asp:TextBox
            ID="txtNewPassword"
            runat="server"
            TextMode="Password"
            CssClass="form-control" />

    </div>

    <div class="mt-3">

        <label class="form-label">Confirm Password</label>

        <asp:TextBox
            ID="txtConfirmPassword"
            runat="server"
            TextMode="Password"
            CssClass="form-control" />

    </div>

    <div class="d-grid mt-4">

        <asp:Button
            ID="btnResetPassword"
            runat="server"
            Text="Reset Password"
            CssClass="btn btn-success"
            OnClick="btnResetPassword_Click" />

    </div>

</asp:Panel>

    <div class="text-center mt-3">

        <asp:HyperLink
            ID="lnkBack"
            runat="server"
            NavigateUrl="~/Login/Login.aspx">

            ← Back to Login

        </asp:HyperLink>

    </div>

</div>

</div>

</form>

</body>

</html>