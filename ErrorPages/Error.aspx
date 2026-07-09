<%@ Page Language="C#" AutoEventWireup="true" CodeFile="Error.aspx.cs" Inherits="ErrorPages_Error" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <title>Error — Retail IT Portal</title>
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" />
    <style>
        body { background: #f8f9fa; display: flex; align-items: center; justify-content: center; min-height: 100vh; }
        .error-box { text-align: center; padding: 60px 40px; background: #fff; border-radius: 12px; box-shadow: 0 4px 24px rgba(0,0,0,0.08); max-width: 500px; }
        .error-code { font-size: 72px; font-weight: 700; color: #dc3545; line-height: 1; }
    </style>
</head>
<body>
    <div class="error-box">
        <div class="error-code">500</div>
        <h2 class="mt-3">Something Went Wrong</h2>
        <p class="text-muted">An unexpected error occurred. Please try again or contact the IT team if the problem persists.</p>
        <a href="~/Dashboard/Dashboard.aspx" runat="server" class="btn btn-primary mt-3">Go to Dashboard</a>
    </div>
</body>
</html>
