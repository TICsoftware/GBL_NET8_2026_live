using System;
using System.Data;
using System.Net;
using System.Net.Mail;
using Microsoft.Extensions.Configuration;
using GBL_BusinessLogic.DAL;
using GBL_BusinessLogic.Entity;

namespace GBL_BusinessLogic.BAL
{
    public class ProductSdsDownload_BAL : ProductSdsDownload_DAL
    {
        private readonly IConfiguration _configuration;

        public ProductSdsDownload_BAL(IConfiguration configuration) : base(configuration)
        {
            _configuration = configuration;
        }

        public DataTable SubmitSdsDownload_BAL(ProductSdsDownload model)
        {
            DataTable dt = new DataTable();
            try
            {
                dt = AddProductSdsDownload_DAL(model);
                if (dt.Rows.Count > 0 && string.Equals(dt.Rows[0][0]?.ToString(), "updated", StringComparison.OrdinalIgnoreCase))
                {
                    try
                    {
                        var productLabel = string.IsNullOrWhiteSpace(model.ProductName) ? "product" : model.ProductName;
                        SendMail(MailSdsContent(model), "SDS download for " + productLabel);
                    }
                    catch (Exception mailEx)
                    {
                        System.Diagnostics.Debug.WriteLine("ProductSdsDownload mail failed: " + mailEx.Message);
                    }
                }
            }
            catch (Exception ex)
            {
                if (dt.Columns.Count == 0)
                {
                    dt.Columns.Add("Result");
                    dt.Rows.Add(ex.Message);
                }
                else if (dt.Rows.Count == 0)
                {
                    dt.Rows.Add(ex.Message);
                }
                else
                {
                    dt.Rows[0][0] = ex.Message;
                }
            }

            return dt;
        }

        public void SendMail(string emailContent, string subject)
        {
            var settings = _configuration.GetSection("MailSetting");

            string host = settings["hostname"] ?? string.Empty;
            string username = settings["mailusername"] ?? string.Empty;
            string password = settings["mailpassword"] ?? string.Empty;
            string from = settings["From"] ?? username;
            string to = settings["Enquiry"] ?? settings["ContactUs"] ?? string.Empty;
            string displayName = settings["DisplayName"] ?? "Godavari Biorefineries";

            int.TryParse(settings["Port"], out int port);

            if (string.IsNullOrWhiteSpace(host) ||
                string.IsNullOrWhiteSpace(username) ||
                string.IsNullOrWhiteSpace(password) ||
                string.IsNullOrWhiteSpace(from) ||
                string.IsNullOrWhiteSpace(to))
            {
                throw new Exception("Mail settings are missing or invalid. Set MailSetting:mailpassword and MailSetting:Enquiry.");
            }

            using var message = new MailMessage();
            message.From = new MailAddress(from, displayName);

            foreach (var email in to.Split(',', StringSplitOptions.RemoveEmptyEntries))
            {
                message.To.Add(email.Trim());
            }

            message.Subject = subject ?? string.Empty;
            message.Body = emailContent ?? string.Empty;
            message.IsBodyHtml = true;

            using var smtp = new SmtpClient(host)
            {
                Port = port > 0 ? port : 587,
                EnableSsl = true,
                UseDefaultCredentials = false,
                Credentials = new NetworkCredential(username, password)
            };

            smtp.Send(message);
        }

        public string MailSdsContent(ProductSdsDownload obj)
        {
            return
                "<h4>Dear Team,</h4>" +
                "<p>Please find below the Safety Data Sheet download submitted through the website.</p>" +
                "<table border='1' cellpadding='6' cellspacing='0' style='border-collapse:collapse;width:100%;'>" +
                "<tbody>" +
                "<tr><td><strong>Product</strong></td><td>" + obj.ProductName + "</td></tr>" +
                (!string.IsNullOrWhiteSpace(obj.ProductPageName)
                    ? "<tr><td><strong>Product page</strong></td><td>" + obj.ProductPageName + "</td></tr>"
                    : "") +
                "<tr><td><strong>Name</strong></td><td>" + obj.FullName + "</td></tr>" +
                "<tr><td><strong>Company Name</strong></td><td>" + obj.CompanyName + "</td></tr>" +
                "<tr><td><strong>Company Email</strong></td><td>" + obj.CompanyEmail + "</td></tr>" +
                (!string.IsNullOrWhiteSpace(obj.State)
                    ? "<tr><td><strong>State</strong></td><td>" + obj.State + "</td></tr>"
                    : "") +
                "<tr><td><strong>Privacy policy and terms</strong></td><td>" + (obj.AcceptTerms ? "Accepted" : "Not accepted") + "</td></tr>" +
                "<tr><td><strong>Not a robot</strong></td><td>" + (obj.NotRobot ? "Confirmed" : "Not confirmed") + "</td></tr>" +
                (!string.IsNullOrWhiteSpace(obj.IPAddress)
                    ? "<tr><td><strong>IP Address</strong></td><td>" + obj.IPAddress + "</td></tr>"
                    : "") +
                "</tbody></table>" +
                "<br/><p><strong>Regards,</strong><br/><strong>Godavari Biorefineries Website</strong></p>";
        }
    }
}
