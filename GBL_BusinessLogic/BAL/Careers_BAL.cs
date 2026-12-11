using System;
using System.Collections.Generic;
using System.Data;
using System.Linq;
using System.Threading.Tasks;
using Microsoft.Extensions.Configuration;
using GBL_BusinessLogic.DAL;
using GBL_BusinessLogic.Entity;
using GBL_BusinessLogic;

namespace GBL_BusinessLogic.BAL
{
    public class Careers_BAL : BasePageBAL
    {
        public Careers_BAL(IConfiguration configuration) : base(configuration)
        {
        }

        public CareersModel GetLearningDevelopment_BAL(string pagename, int languageId, int geographyId)
        {
            var model = new CareersModel();
            DataSet? ds = null;

            foreach (var name in GetLearningDevelopmentPageNames(pagename))
            {
                ds = GetContentComponentData_DAL(name, languageId, geographyId);
                if (ds != null && ds.Tables.Count > 0 && ds.Tables[0].Rows.Count > 0)
                {
                    model.Content = MapContent(ds.Tables[0].Rows[0]);
                    if ((model.Content?.ContId ?? 0) > 0)
                    {
                        break;
                    }
                }
            }

            if (ds != null && ds.Tables.Count > 1 && ds.Tables[1].Rows.Count > 0)
            {
                var groupedData = GetGroupedComponents(ds.Tables[1]);
                model.Components = groupedData;

                // Alternate-split pages (regenerative-processes, manufacturing, our-subsidiaries, etc.)
                // Flatten every component sequence so 2+ / 4 blocks can L/R alternate.
                model.Learning_Development_List = MapAllSequenceComponents(groupedData);

                // Shared soft-template sequences (social and other reused pages)
                // 1 Empowering Growth (intro block + cards)
                // 2 Knowledge Sharing
                // 3 Expanding Professional Horizons
                // 4 Our Learning Philosophy
                model.Empowering_Growth_List = MapComponents(groupedData, 1);
                model.Knowledge_Sharing_List = MapComponents(groupedData, 2);
                model.Expanding_Horizons_List = MapComponents(groupedData, 3);
                model.Learning_Philosophy_List = MapComponents(groupedData, 4);
            }

            return model;
        }

        /// <summary>
        /// Dedicated binding for /careers/learning-and-development only.
        /// Does not alter GetLearningDevelopment_BAL used by social and other shared routes.
        /// CMS soft-template sequences:
        ///   1  Building Future — intro + cards
        ///   2  A Culture of Knowledge Sharing
        ///   3  Expanding Professional Horizons
        ///   4  Our Learning Philosophy
        ///   5  Ready to Shape the Future (same CTA as /careers)
        /// </summary>
        public CareersModel GetLearningDevIndex_BAL(string pagename, int languageId, int geographyId)
        {
            var model = new CareersModel();
            DataSet? ds = null;

            foreach (var name in GetLearningDevIndexPageNames(pagename))
            {
                ds = GetLearningDevIndexData_DAL(name, languageId, geographyId);
                if (ds != null && ds.Tables.Count > 0 && ds.Tables[0].Rows.Count > 0)
                {
                    model.Content = MapContent(ds.Tables[0].Rows[0]);
                    if ((model.Content?.ContId ?? 0) > 0)
                    {
                        break;
                    }
                }
            }

            if (ds != null && ds.Tables.Count > 1 && ds.Tables[1].Rows.Count > 0)
            {
                var groupedData = GetGroupedComponents(ds.Tables[1]);
                model.Components = groupedData;
                model.Learning_Development_List = MapAllSequenceComponents(groupedData);

                model.Empowering_Growth_List = MapComponents(groupedData, 1);
                model.Knowledge_Sharing_List = MapComponents(groupedData, 2);
                model.Expanding_Horizons_List = MapComponents(groupedData, 3);
                model.Learning_Philosophy_List = MapComponents(groupedData, 4);
                // Same Shape the Future CTA binding used by /careers (seq 5)
                model.Career_CTA_List = MapComponents(groupedData, 5);
            }

            return model;
        }

        private static IEnumerable<string> GetLearningDevIndexPageNames(string? pagename)
        {
            var requested = (pagename ?? "").Trim().TrimStart('/');
            var names = new List<string>();

            void Add(string? value)
            {
                var name = (value ?? "").Trim().TrimStart('/');
                if (string.IsNullOrWhiteSpace(name)) return;
                if (!names.Exists(x => x.Equals(name, StringComparison.OrdinalIgnoreCase)))
                {
                    names.Add(name);
                }
            }

            Add(requested);
            Add("learning-and-development");
            Add("careers/learning-and-development");
            Add("learning-development");
            Add("LearningDevelopment");

            var last = requested.Split('/', StringSplitOptions.RemoveEmptyEntries).LastOrDefault() ?? "";
            Add(last);
            if (!string.IsNullOrWhiteSpace(last))
            {
                Add("careers/" + last);
            }

            return names;
        }

        private static IEnumerable<string> GetLearningDevelopmentPageNames(string? pagename)
        {
            var requested = (pagename ?? "").Trim().TrimStart('/');
            var names = new List<string>();

            void Add(string? value)
            {
                var name = (value ?? "").Trim().TrimStart('/');
                if (string.IsNullOrWhiteSpace(name)) return;
                if (!names.Exists(x => x.Equals(name, StringComparison.OrdinalIgnoreCase)))
                {
                    names.Add(name);
                }
            }

            Add(requested);

            var last = requested.Split('/', StringSplitOptions.RemoveEmptyEntries).LastOrDefault() ?? "";
            Add(last);
            if (!string.IsNullOrWhiteSpace(last))
            {
                Add("careers/" + last);
                Add("sustainability/" + last);
                Add("about-us/" + last);
            }

            // Only for the Learning & Development page — do not bleed into wellbeing/social/etc.
            var isLearningDevelopment = last.Equals("learning-and-development", StringComparison.OrdinalIgnoreCase)
                || last.Equals("learning-development", StringComparison.OrdinalIgnoreCase)
                || requested.IndexOf("learning-and-development", StringComparison.OrdinalIgnoreCase) >= 0;

            if (isLearningDevelopment)
            {
                Add("learning-and-development");
                Add("careers/learning-and-development");
                Add("learning-development");
                Add("LearningDevelopment");
            }

            return names;
        }

        /// <summary>
        /// Maps every component sequence (ordered) into one list for alternate L/R layouts.
        /// </summary>
        private List<ComponentModel> MapAllSequenceComponents(List<ComponentGroup> groupedData)
        {
            var list = new List<ComponentModel>();
            if (groupedData == null || groupedData.Count == 0) return list;

            foreach (var seq in groupedData.Select(g => g.Sequence).Distinct().OrderBy(s => s))
            {
                foreach (var item in MapComponents(groupedData, seq))
                {
                    if (item.Sequence <= 0)
                        item.Sequence = seq;
                    list.Add(item);
                }
            }

            return list;
        }

        public CareersModel GetCareers_BAL(string pagename, int languageId, int geographyId)
        {
            var model = new CareersModel();
            var ds = GetContentComponentData_DAL(pagename, languageId, geographyId);

            // Content
            if (ds.Tables.Count > 0 && ds.Tables[0].Rows.Count > 0)
            {
                model.Content = MapContent(ds.Tables[0].Rows[0]);
            }

            if (ds.Tables.Count > 1 && ds.Tables[1].Rows.Count > 0)
            {
                var groupedData = GetGroupedComponents(ds.Tables[1]);
                model.Components = groupedData;

                // careers template sequences:
                // 1 Why Join, 2 Our People-Centric Culture, 3 People of Godavari,
                // 4 Life at Godavari, 5 Career CTA
                model.Why_Join_Godavari_Biorefineries_List = MapComponents(groupedData, 1);
               
                model.Life_at_Godavari_List = MapComponents(groupedData, 2);
                 model.People_Centric_Culture_List = MapComponents(groupedData, 3);
                model.People_of_Godavari_List = MapComponents(groupedData, 4);
                model.Career_CTA_List = MapComponents(groupedData, 5);
            }

            return model;
        }

        public CareersModel GetWorkWithUs_BAL(string pagename, int languageId, int geographyId)
        {
            var model = new CareersModel();
            var ds = GetContentComponentData_DAL(pagename, languageId, geographyId);

            if (ds.Tables.Count > 0 && ds.Tables[0].Rows.Count > 0)
            {
                model.Content = MapContent(ds.Tables[0].Rows[0]);
            }

            if (ds.Tables.Count > 1 && ds.Tables[1].Rows.Count > 0)
            {
                model.Components = GetGroupedComponents(ds.Tables[1]);
            }

            return model;
        }
    }
}
