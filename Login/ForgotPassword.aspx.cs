using RetailITPortal.App_Code;
using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;

public partial class Login_ForgotPassword : System.Web.UI.Page
{
    protected void Page_Load(object sender, EventArgs e)
    {

    }

    protected void btnSendOTP_Click(object sender, EventArgs e)
    {
        string userInput = txtUsername.Text.Trim();

        if (string.IsNullOrWhiteSpace(userInput))
        {
            pnlMessage.Visible = true;
            pnlMessage.CssClass = "alert alert-danger";
            lblMessage.Text = "Please enter your Username or Email.";
            return;
        }

        DataTable dt = DatabaseHelper.ExecuteDataTable(
            @"SELECT UserID,
                     Username,
                     Email
              FROM Users
              WHERE Username=@Value
                 OR Email=@Value",
            new List<SqlParameter>
            {
                DatabaseHelper.Param("@Value", userInput)
            });

        if (dt.Rows.Count == 0)
        {
            pnlMessage.Visible = true;
            pnlMessage.CssClass = "alert alert-danger";
            lblMessage.Text = "No account found.";
            return;
        }

        // User exists
        int userId = Convert.ToInt32(dt.Rows[0]["UserID"]);

        Random random = new Random();

        string otp = random.Next(100000, 999999).ToString();
        DatabaseHelper.ExecuteNonQuery(
@"
INSERT INTO PasswordResetOTP
(
    UserID,
    OTPCode,
    ExpiryTime,
    IsUsed
)
VALUES
(
    @UserID,
    @OTPCode,
    DATEADD(MINUTE,5,GETDATE()),
    0
)",
new List<SqlParameter>
{
    DatabaseHelper.Param("@UserID", userId),
    DatabaseHelper.Param("@OTPCode", otp)
});
        pnlResetPassword.Visible = true;
        string email = dt.Rows[0]["Email"].ToString();
        string userName = dt.Rows[0]["Username"].ToString();

        string error;

        bool sent = EmailHelper.SendOTP(
            email,
            userName,
            otp,
            out error);

        pnlMessage.Visible = true;

        if (sent)
        {
            pnlMessage.CssClass = "alert alert-success";
            lblMessage.Text = "OTP has been sent to your registered email address.";

            pnlResetPassword.Visible = true;
        }
        else
        {
            pnlMessage.CssClass = "alert alert-danger";
            lblMessage.Text = "Failed to send OTP.<br/>" + error;
        }
    }
    protected void btnResetPassword_Click(object sender, EventArgs e)
    {
        if (txtNewPassword.Text.Trim() != txtConfirmPassword.Text.Trim())
        {
            pnlMessage.Visible = true;
            pnlMessage.CssClass = "alert alert-danger";
            lblMessage.Text = "Passwords do not match.";
            return;
        }

        DataTable dt = DatabaseHelper.ExecuteDataTable(
        @"
    SELECT TOP 1
           o.UserID,
           o.OTPID
    FROM PasswordResetOTP o
    INNER JOIN Users u
        ON o.UserID = u.UserID
    WHERE
        (u.Username=@User OR u.Email=@User)
        AND o.OTPCode=@OTP
        AND o.IsUsed=0
        AND o.ExpiryTime>=GETDATE()
    ORDER BY o.CreatedOn DESC",
        new List<SqlParameter>
        {
        DatabaseHelper.Param("@User", txtUsername.Text.Trim()),
        DatabaseHelper.Param("@OTP", txtOTP.Text.Trim())
        });

        if (dt.Rows.Count == 0)
        {
            pnlMessage.Visible = true;
            pnlMessage.CssClass = "alert alert-danger";
            lblMessage.Text = "Invalid or expired OTP.";
            return;
        }

        int userId = Convert.ToInt32(dt.Rows[0]["UserID"]);
        int otpId = Convert.ToInt32(dt.Rows[0]["OTPID"]);

        // Generate new salt
        string newSalt = AuthHelper.GenerateSalt();

        // Generate new hash
        string newHash = AuthHelper.HashPassword(
            txtNewPassword.Text.Trim(),
            newSalt);
        DatabaseHelper.ExecuteNonQuery(
@"UPDATE PasswordResetOTP
SET IsUsed=1
WHERE OTPID=@OTPID",
new List<SqlParameter>
{
    DatabaseHelper.Param("@OTPID", otpId)
});

        // Update Users table
        DatabaseHelper.ExecuteNonQuery(
        @"UPDATE Users
  SET PasswordHash=@Hash,
      PasswordSalt=@Salt,
      ModifiedOn=GETDATE()
  WHERE UserID=@UserID",
        new List<SqlParameter>
        {
    DatabaseHelper.Param("@Hash", newHash),
    DatabaseHelper.Param("@Salt", newSalt),
    DatabaseHelper.Param("@UserID", userId)
        });

        DatabaseHelper.ExecuteNonQuery(
        @"UPDATE PasswordResetOTP
      SET IsUsed=1
      WHERE OTPID=@OTPID",
        new List<SqlParameter>
        {
        DatabaseHelper.Param("@OTPID", otpId)
        });

        pnlMessage.Visible = true;
        pnlMessage.CssClass = "alert alert-success";
        lblMessage.Text = "Password reset successfully. Redirecting to Login...";

        pnlResetPassword.Visible = false;

        ScriptManager.RegisterStartupScript(
            this,
            GetType(),
            "redirect",
            "setTimeout(function(){ window.location='Login.aspx'; },3000);",
            true);
    }
}