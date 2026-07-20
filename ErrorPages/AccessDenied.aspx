<%@ Page Language="C#" AutoEventWireup="true"
    CodeFile="AccessDenied.aspx.cs"
    Inherits="ErrorPages_AccessDenied" %>

<!DOCTYPE html>

<html>
<head runat="server">
    <title>Access Denied</title>

    <link href="../Content/bootstrap.min.css" rel="stylesheet" />

    <style>
        body {
            background: #f8f9fa;
        }

        .access-card {
            max-width: 600px;
            margin: 100px auto;
            text-align: center;
            padding: 40px;
            border-radius: 12px;
            background: white;
            box-shadow: 0 2px 10px rgba(0,0,0,.1);
        }

        .icon {
            font-size: 70px;
            color: #dc3545;
        }
    </style>
</head>

<body>

<form runat="server">

    <div class="access-card">

        <div class="icon">
            🚫
        </div>

        <h2 class="mt-3">
            Access Denied
        </h2>

        <p class="text-muted mt-3">
            You don't have permission to view this page.
        </p>

        <a href="../Dashboard/Dashboard.aspx"
           class="btn btn-primary mt-3">

            Back to Dashboard

        </a>

    </div>

</form>

</body>
</html>