using System.Data;
using Microsoft.Data.SqlClient;
using Microsoft.Extensions.Configuration;
using GBL_BusinessLogic.Entity;

namespace GBL_BusinessLogic.DAL
{
    public class ProductSdsDownload_DAL : DBHelper
    {
        public ProductSdsDownload_DAL(IConfiguration configuration) : base(configuration)
        {
        }

        public DataTable AddProductSdsDownload_DAL(ProductSdsDownload model)
        {
            SqlParameter[] sqlParams =
            {
                new SqlParameter("@ProductName", string.IsNullOrWhiteSpace(model.ProductName) ? (object)DBNull.Value : model.ProductName),
                new SqlParameter("@ProductPageName", string.IsNullOrWhiteSpace(model.ProductPageName) ? (object)DBNull.Value : model.ProductPageName),
                new SqlParameter("@FullName", string.IsNullOrWhiteSpace(model.FullName) ? (object)DBNull.Value : model.FullName),
                new SqlParameter("@CompanyName", string.IsNullOrWhiteSpace(model.CompanyName) ? (object)DBNull.Value : model.CompanyName),
                new SqlParameter("@CompanyEmail", string.IsNullOrWhiteSpace(model.CompanyEmail) ? (object)DBNull.Value : model.CompanyEmail),
                new SqlParameter("@State", string.IsNullOrWhiteSpace(model.State) ? (object)DBNull.Value : model.State),
                new SqlParameter("@AcceptTerms", model.AcceptTerms),
                new SqlParameter("@NotRobot", model.NotRobot),
                new SqlParameter("@IPAddress", string.IsNullOrWhiteSpace(model.IPAddress) ? (object)DBNull.Value : model.IPAddress),
            };

            return GetDataSet("sp_AddProductSdsDownload", sqlParams).Tables[0];
        }
    }
}
