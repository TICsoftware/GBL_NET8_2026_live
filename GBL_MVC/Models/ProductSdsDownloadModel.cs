using System.ComponentModel.DataAnnotations;

namespace GBL_MVC.Models
{
    public class ProductSdsDownloadModel
    {
        [StringLength(500, ErrorMessage = "Product name cannot exceed 500 characters")]
        public string? ProductName { get; set; }

        [Required(ErrorMessage = "Product is required")]
        [StringLength(300, ErrorMessage = "Product page name cannot exceed 300 characters")]
        public string? ProductPageName { get; set; }

        [Required(ErrorMessage = "Please enter your name")]
        [StringLength(100, ErrorMessage = "Name cannot exceed 100 characters")]
        [RegularExpression(@"^(?=.*[a-zA-Z])[a-zA-Z][a-zA-Z\s.]*$", ErrorMessage = "Only alphabets, spaces and '.' are allowed")]
        public string? FullName { get; set; }

        [Required(ErrorMessage = "Please enter company name")]
        [StringLength(200, ErrorMessage = "Company name cannot exceed 200 characters")]
        [RegularExpression(@"^[^`\^~<>{}]*$", ErrorMessage = "Please enter valid characters")]
        public string? CompanyName { get; set; }

        [Required(ErrorMessage = "Please enter company email ID")]
        [EmailAddress(ErrorMessage = "Enter a valid company email ID")]
        [StringLength(500, ErrorMessage = "Company email ID cannot exceed 500 characters")]
        [RegularExpression(@"^[a-zA-Z0-9][a-zA-Z0-9._%+-]*[a-zA-Z0-9]@[a-zA-Z0-9][a-zA-Z0-9-]*[a-zA-Z0-9](?:\.[a-zA-Z0-9][a-zA-Z0-9-]*[a-zA-Z0-9])*\.[a-zA-Z]{2,}$", ErrorMessage = "Enter a valid company email ID")]
        public string? CompanyEmail { get; set; }

        [StringLength(200, ErrorMessage = "State cannot exceed 200 characters")]
        [RegularExpression(@"^[^`\^~<>{}]*$", ErrorMessage = "Please enter valid characters")]
        public string? State { get; set; }

        [Range(typeof(bool), "true", "true", ErrorMessage = "Please accept the privacy policy and terms of use.")]
        public bool AcceptTerms { get; set; }

        [Range(typeof(bool), "true", "true", ErrorMessage = "Please confirm you are not a robot.")]
        public bool NotRobot { get; set; }

        public string? IPAddress { get; set; }
    }
}
