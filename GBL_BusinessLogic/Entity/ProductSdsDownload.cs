namespace GBL_BusinessLogic.Entity
{
    public class ProductSdsDownload
    {
        public int SdsDownloadId { get; set; }
        public string? ProductName { get; set; }
        public string? ProductPageName { get; set; }
        public string? FullName { get; set; }
        public string? CompanyName { get; set; }
        public string? CompanyEmail { get; set; }
        public string? State { get; set; }
        public bool AcceptTerms { get; set; }
        public bool NotRobot { get; set; }
        public string? IPAddress { get; set; }
    }

    public class ProductSdsDownloadPageModel
    {
        public string? ProductName { get; set; }
        public string? ProductPageName { get; set; }
    }
}
