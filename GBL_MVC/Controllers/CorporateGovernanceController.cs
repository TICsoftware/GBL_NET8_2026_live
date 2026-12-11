using Microsoft.AspNetCore.Mvc;
using GBL_MVC.Classes;
using GBL_BusinessLogic.BAL;
using GBL_BusinessLogic.Entity;
using GBL_MVC;

namespace GBL_MVC.Controllers;

public class CorporateGovernanceController : Controller
{
    private readonly ILogger<CorporateGovernanceController> _logger;
    private readonly CorporateGovernance_BAL _bal;

    public CorporateGovernanceController(ILogger<CorporateGovernanceController> logger, IConfiguration configuration)
    {
        _logger = logger;
        _bal = new CorporateGovernance_BAL(configuration);
    }

    /// <summary>
    /// /investors/corporate-governance — year dropdown hidden in Index.cshtml
    /// </summary>
    public IActionResult Index(string title)
    {
        try
        {
            var path = (Request?.Path.Value ?? "").Trim().Trim('/');
            var pageName = string.IsNullOrWhiteSpace(title)
                ? (string.IsNullOrWhiteSpace(path) ? "corporate-governance" : path)
                : title.Trim().TrimStart('/');

            if (!string.IsNullOrWhiteSpace(path)
                && path.StartsWith("investor-relations/", StringComparison.OrdinalIgnoreCase)
                && !pageName.StartsWith("investor-relations/", StringComparison.OrdinalIgnoreCase))
            {
                pageName = path;
            }

            var data = _bal.GetCorporateGovernance_BAL(pageName, 1, 1);
            return View(data);
        }
        catch (Exception ex)
        {
            FileLogger.LogError("/CorporateGovernance :", ex);
            return View(new CorporateGovernanceModel());
        }
        finally
        {
            _bal.Dispose();
        }
    }

    /// <summary>
    /// /investors/general-meeting/notice-of-meeting
    /// /investors/general-meeting/outcome-of-meeting
    /// Year dropdown shown in NoticeMeeting.cshtml
    /// </summary>
    public IActionResult NoticeMeeting(string title)
    {
        try
        {
            var path = (Request?.Path.Value ?? "").Trim().Trim('/');
            var pageName = string.IsNullOrWhiteSpace(title)
                ? (string.IsNullOrWhiteSpace(path) ? "notice-of-meeting" : path)
                : title.Trim().TrimStart('/');

            // Use full path for general-meeting URLs so known tabs resolve
            // (notice-of-meeting / outcome-of-meeting).
            if (!string.IsNullOrWhiteSpace(path)
                && path.Contains("general-meeting", StringComparison.OrdinalIgnoreCase))
            {
                pageName = path;
            }
            else if (!string.IsNullOrWhiteSpace(path)
                && path.StartsWith("investor-relations/", StringComparison.OrdinalIgnoreCase)
                && !pageName.StartsWith("investor-relations/", StringComparison.OrdinalIgnoreCase))
            {
                pageName = path;
            }

            var data = _bal.GetCorporateGovernance_BAL(pageName, 1, 1);

            // Ensure year dropdown can render for every article section.
            if (data?.Sections != null)
            {
                foreach (var section in data.Sections)
                {
                    if (section.IsCommitteeSection) continue;

                    if (section.Years == null || section.Years.Count == 0)
                    {
                        section.Years = section.Articles
                            .Select(CorporateGovernance_BAL.FinancialYearKey)
                            .Where(k => !string.IsNullOrWhiteSpace(k))
                            .Distinct(StringComparer.OrdinalIgnoreCase)
                            .OrderByDescending(k => k)
                            .Select(k => new DropdownModel
                            {
                                Value = k,
                                Text = CorporateGovernance_BAL.FinancialYearLabel(k)
                            })
                            .ToList();
                        section.SelectedYear = section.Years.FirstOrDefault()?.Value ?? "";
                    }

                    if (section.Articles.Count > 0 && section.Years.Count > 0)
                    {
                        section.ShowYearFilter = true;
                    }
                }
            }

            return View("NoticeMeeting", data);
        }
        catch (Exception ex)
        {
            FileLogger.LogError("/NoticeMeeting :", ex);
            return View("NoticeMeeting", new CorporateGovernanceModel());
        }
        finally
        {
            _bal.Dispose();
        }
    }
}
