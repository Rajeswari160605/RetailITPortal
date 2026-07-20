using System;
using System.Net;
using System.Net.Configuration;
using System.Net.Mail;
using System.Configuration;

namespace RetailITPortal.App_Code
{
    public static class EmailHelper
    {
        public static bool SendOTP(string toEmail, string userName, string otp, out string error)
        {
            error = "";

            try
            {
                MailMessage mail = new MailMessage();

                mail.To.Add(toEmail);

                mail.Subject = "Retail IT Portal - Password Reset OTP";

                mail.IsBodyHtml = true;

                mail.Body = @"
                <html>
                <body style='font-family:Arial'>
                    <h2>Retail IT Portal</h2>

                    <p>Hello <b>" + userName + @"</b>,</p>

                    <p>Your Password Reset OTP is:</p>

                    <h1 style='color:#0d6efd'>" + otp + @"</h1>

                    <p>This OTP is valid for <b>5 minutes</b>.</p>

                    <p>If you didn't request this password reset,
                    please ignore this email.</p>

                    <br/>

                    <p>Regards,<br/>
                    Retail IT Portal Team</p>

                </body>
                </html>";

                SmtpClient smtp = new SmtpClient();

                smtp.Send(mail);

                return true;
            }
            catch (Exception ex)
            {
                error = ex.Message;
                return false;
            }
        }
    }
}