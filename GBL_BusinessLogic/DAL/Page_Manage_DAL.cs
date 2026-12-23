using System;
using System.Collections.Generic;
using System.Data;
using System.Linq;
using System.Threading.Tasks;
using Microsoft.Extensions.Configuration;
using System.Globalization;
using Microsoft.Data.SqlClient;
using GBL_BusinessLogic.Entity;

namespace GBL_BusinessLogic.DAL
{
    public class Page_Manage_DAL : DBHelper
    {
        public Page_Manage_DAL(IConfiguration configuration) : base(configuration) //  call base class constructor 
        {
        }

        public DataSet GetContentComponentData_DAL(string pagename, int LanguageID, int GeographyID)
        {
            SqlParameter[] sqlParams =
            {
                new ("@pagename", string.IsNullOrWhiteSpace( pagename) ? null : pagename.Trim()),
                new ("@LanguageID", LanguageID >0 ? LanguageID : null),
                new ("@GeographyID", GeographyID >0 ? GeographyID : null),
            };

            return GetDataSet("sp_GetContentComponentData", sqlParams);
        }

        /// <summary>
        /// Dedicated DAL entry for /careers/learning-and-development (LearningDevindex).
        /// Kept separate so shared GetContentComponentData_DAL callers are untouched.
        /// </summary>
        public DataSet GetLearningDevIndexData_DAL(string pagename, int LanguageID, int GeographyID)
        {
            SqlParameter[] sqlParams =
            {
                new ("@pagename", string.IsNullOrWhiteSpace(pagename) ? null : pagename.Trim()),
                new ("@LanguageID", LanguageID > 0 ? LanguageID : null),
                new ("@GeographyID", GeographyID > 0 ? GeographyID : null),
            };

            return GetDataSet("sp_GetContentComponentData", sqlParams);
        }

        public DataSet Get_Blogs_List_DAL(int contentId, int page, int pageSize)
        {
            SqlParameter[] sqlParams =
            {
                new SqlParameter("@ContentId", contentId),
                new SqlParameter("@Page", page),
                new SqlParameter("@PageSize", pageSize)
            };

            return GetDataSet("Get_Blogs_List", sqlParams);
        }

        public DataSet GetContentComponentById_DAL(int ContentID, string Group_Id)
        {
            SqlParameter[] sqlParams =
            {
                new SqlParameter("@ContentID", ContentID),
                new SqlParameter("@Group_Id", @Group_Id)
            };

            return GetDataSet("GetContentComponentById", sqlParams);
        }


        public DataSet GetContentComponentListPaged_DAL(string pagename, int LanguageID, int GeographyID)
        {
            SqlParameter[] sqlParams =
            {
                new ("@pagename", string.IsNullOrWhiteSpace( pagename) ? null : pagename.Trim()),
                new ("@LanguageID", LanguageID >0 ? LanguageID : null),
                new ("@GeographyID", GeographyID >0 ? GeographyID : null),
            };

            return GetDataSet("GetContentComponentListPaged", sqlParams);
        }

        public DataSet GetContentComponentsPaging_DAL(int ContentID, int PageNumber, int PageSize)
        {
            SqlParameter[] sqlParams =
            {
                new SqlParameter("@Cont_id", ContentID),
                new SqlParameter("@LanguageID", 1),
                new SqlParameter("@GeographyID", 1),
                new SqlParameter("@PageNumber", PageNumber),
                new SqlParameter("@PageSize", PageSize)
            };

            return GetDataSet("GetContentComponentsPaging", sqlParams);
        }


        public DataSet GetEventsContent_DAL(string pagename, int LanguageID, int GeographyID)
        {
            SqlParameter[] sqlParams =
            {
                new ("@pagename", string.IsNullOrWhiteSpace( pagename) ? null : pagename.Trim()),
                new ("@LanguageID", LanguageID >0 ? LanguageID : null),
                new ("@GeographyID", GeographyID >0 ? GeographyID : null),
            };

            return GetDataSet("GetEventsContent", sqlParams);
        }


        public DataSet Get_PressRelease_page_wise_DAL(int contentId, int page, int pageSize, int? year = null, int? month = null, int? tagId = null)
        {
            SqlParameter[] sqlParams =
            {
                new SqlParameter("@ContentId", contentId),
                new SqlParameter("@PageNumber", page),
                new SqlParameter("@PageSize", pageSize),
                new SqlParameter("@Year", (object?)year ?? DBNull.Value),
                new SqlParameter("@Month", (object?)month ?? DBNull.Value),
                new SqlParameter("@TagId", (object?)tagId ?? DBNull.Value)
            };

            return GetDataSet("Get_PressReleases_Articles_List", sqlParams);
        }

        public DataSet Get_SustainabilityReports_page_wise_DAL(int contentId, int page, int pageSize, int? year = null, int? month = null, int? tagId = null)
        {
            SqlParameter[] sqlParams =
            {
                new SqlParameter("@ContentId", contentId),
                new SqlParameter("@PageSize", pageSize),
                new SqlParameter("@PageNumber", page)
            };

            return GetDataSet("Get_Sustainability_Reports_Articles_List", sqlParams);
        }

        public DataSet Get_Investor_Pdf_page_wise_DAL(int contentId, int page, int pageSize, int? year = null)
        {
            SqlParameter[] sqlParams =
            {
                new SqlParameter("@ContentId", contentId),
                new SqlParameter("@PageNumber", page),
                new SqlParameter("@PageSize", pageSize),
                new SqlParameter("@Year", (object?)year ?? DBNull.Value)
            };

            return GetDataSet("Get_Investor_Pdf_Articles_List", sqlParams);
        }

        /// <summary>
        /// /sustainability/governance only — no year filter; date DESC.
        /// Investor PDF pages continue to use Get_Investor_Pdf_page_wise_DAL.
        /// </summary>
        public DataSet Get_Sustainability_Governance_Articles_DAL(int contentId, int page = 1, int pageSize = 500)
        {
            SqlParameter[] sqlParams =
            {
                new SqlParameter("@ContentId", contentId),
                new SqlParameter("@PageNumber", page),
                new SqlParameter("@PageSize", pageSize)
            };

            return GetDataSet("Get_Sustainability_Governance_Articles_List", sqlParams);
        }

        public DataSet Get_Awards_Certifications_Page_DAL(string pagename, int languageId, int geographyId)
        {
            SqlParameter[] sqlParams =
            {
                new SqlParameter("@PageName", string.IsNullOrWhiteSpace(pagename) ? (object)DBNull.Value : pagename.Trim()),
                new SqlParameter("@LanguageID", languageId > 0 ? languageId : 1),
                new SqlParameter("@GeographyID", geographyId > 0 ? geographyId : 1)
            };

            return GetDataSet("Get_Awards_Certifications_Page", sqlParams);
        }

        /// <summary>
        /// /about-us awards carousel — latest award slides only.
        /// </summary>
        public DataSet Get_AboutUs_Awards_DAL(int topN, int languageId, int geographyId)
        {
            SqlParameter[] sqlParams =
            {
                new SqlParameter("@TopN", topN > 0 ? topN : 6),
                new SqlParameter("@LanguageID", languageId > 0 ? languageId : 1),
                new SqlParameter("@GeographyID", geographyId > 0 ? geographyId : 1)
            };

            return GetDataSet("Get_AboutUs_Awards", sqlParams);
        }

        public DataSet Get_Annual_Reports_page_wise_DAL(int contentId, int page, int pageSize)
        {
            SqlParameter[] sqlParams =
            {
                new SqlParameter("@ContentId", contentId),
                new SqlParameter("@PageNumber", page),
                new SqlParameter("@PageSize", pageSize)
            };

            return GetDataSet("Get_Annual_Reports_Articles_List", sqlParams);
        }

        public DataSet Get_Quarterly_Reports_Years_DAL(int contentId)
        {
            SqlParameter[] sqlParams =
            {
                new SqlParameter("@ContentId", contentId)
            };

            return GetDataSet("Get_Quarterly_Reports_Years_List", sqlParams);
        }

        public DataSet Get_Investor_Section_Children_DAL(int contentId)
        {
            SqlParameter[] sqlParams =
            {
                new SqlParameter("@ContentId", contentId)
            };

            return GetDataSet("Get_Investor_Section_Children", sqlParams);
        }

        /// <summary>
        /// /investors/disclosures-under-regulation-46 — parent page + children of cont_id 538.
        /// </summary>
        public DataSet Get_Regulation46_Disclosures_DAL(int contentId)
        {
            SqlParameter[] sqlParams =
            {
                new SqlParameter("@ContentId", contentId)
            };

            return GetDataSet("Get_Regulation46_Disclosures", sqlParams);
        }

        public DataSet Get_Investor_Relations_Home_DAL(
            int contentId,
            int pressParentId = 3,
            int mediaParentId = 7,
            int shareholderExtraParentId = 120,
            int updatesParentId = 19,
            int subsidiariesParentId = 114)
        {
            SqlParameter[] sqlParams =
            {
                new SqlParameter("@ContentId", contentId),
                new SqlParameter("@PressParentId", pressParentId),
                new SqlParameter("@MediaParentId", mediaParentId),
                new SqlParameter("@ShareholderExtraParentId", shareholderExtraParentId),
                new SqlParameter("@UpdatesParentId", updatesParentId),
                new SqlParameter("@SubsidiariesParentId", subsidiariesParentId)
            };

            return GetDataSet("Get_Investor_Relations_Home", sqlParams);
        }



        public DataTable ContactUs_Insert_DAL(ContactEntity model)
        {
            SqlParameter[] sqlParams =
            {
                new SqlParameter("@Name", string.IsNullOrWhiteSpace(model.Name) ? (object)DBNull.Value : model.Name),
                new SqlParameter("@CompanyName", string.IsNullOrWhiteSpace(model.CompanyName) ? (object)DBNull.Value : model.CompanyName),
                new SqlParameter("@PhoneNumber", string.IsNullOrWhiteSpace(model.PhoneNumber) ? (object)DBNull.Value : model.PhoneNumber),
                new SqlParameter("@EmailAddress", string.IsNullOrWhiteSpace(model.EmailAddress) ? (object)DBNull.Value : model.EmailAddress),
                new SqlParameter("@CountryId", model.CountryId),
                new SqlParameter("@SiteLocation",  string.IsNullOrWhiteSpace(model.SiteLocation)                        ? (object)DBNull.Value : model.SiteLocation),
                new SqlParameter("@Query", string.IsNullOrWhiteSpace(model.Query)  ? (object)DBNull.Value : model.Query),
                new SqlParameter("@IPAddress", string.IsNullOrWhiteSpace(model.IPAddress) ? (object)DBNull.Value : model.IPAddress),
                new SqlParameter("@Consent", model.Consent.HasValue ? (object)model.Consent.Value : DBNull.Value)
            };

            return GetDataSet("ContactUs_Insert", sqlParams).Tables[0];
        }


        public DataTable GetStateMaster()
        {
            return GetDataSet("GetStateMaster").Tables[0];
        }


        public DataTable GetCountryMaster()
        {
            return GetDataSet("GetCountryMaster").Tables[0];
        }

        public DataSet GetSubSectionFirstComponentData_DAL(int ContentId, int LanguageID)
        {
            SqlParameter[] sqlParams =
           {
                new ("@ContentId",ContentId.ToString()),
                new ("@LanguageID", LanguageID >0 ? LanguageID : null),
            };

            return GetDataSet("sp_GetSubSectionFirstComponentData", sqlParams);
        }

        public DataSet GetLegacyPageData_DAL(string pagename, int LanguageID, int GeographyID)
        {
            SqlParameter[] sqlParams =
            {
                new ("@pagename", string.IsNullOrWhiteSpace(pagename) ? null : pagename.Trim()),
                new ("@LanguageID", LanguageID > 0 ? LanguageID : null),
                new ("@GeographyID", GeographyID > 0 ? GeographyID : null),
            };

            return GetDataSet("sp_GetLegacyPageData", sqlParams);
        }

        public DataSet GetLeadershipPageData_DAL(string pagename, int LanguageID, int GeographyID)
        {
            SqlParameter[] sqlParams =
            {
                new ("@pagename", string.IsNullOrWhiteSpace(pagename) ? null : pagename.Trim()),
                new ("@LanguageID", LanguageID > 0 ? LanguageID : null),
                new ("@GeographyID", GeographyID > 0 ? GeographyID : null),
            };

            return GetDataSet("sp_GetLeadershipPageData", sqlParams);
        }

        public DataSet GetVisionPageData_DAL(string pagename, int LanguageID, int GeographyID)
        {
            SqlParameter[] sqlParams =
            {
                new ("@pagename", string.IsNullOrWhiteSpace(pagename) ? null : pagename.Trim()),
                new ("@LanguageID", LanguageID > 0 ? LanguageID : null),
                new ("@GeographyID", GeographyID > 0 ? GeographyID : null),
            };

            return GetDataSet("sp_GetVisionPageData", sqlParams);
        }

        public DataSet GetParentComponentData_DAL(string pagename, int LanguageID, int GeographyID)
        {
            SqlParameter[] sqlParams =
            {
                new ("@pagename", string.IsNullOrWhiteSpace( pagename) ? null : pagename.Trim()),
                new ("@LanguageID", LanguageID >0 ? LanguageID : null),
                new ("@GeographyID", GeographyID >0 ? GeographyID : null),
            };

            return GetDataSet("sp_GetParentComponentData", sqlParams);
        }



        public DataSet GetSubSections_AllComponents_DAL(int ContentId, int LanguageID)
        {
            SqlParameter[] sqlParams =
           {
                new ("@ContentId",ContentId.ToString()),
                new ("@LanguageID", LanguageID >0 ? LanguageID : null),
            };

            return GetDataSet("sp_GetSubSections_AllComponents", sqlParams);
        }
    }
}