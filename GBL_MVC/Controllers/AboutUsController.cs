using Microsoft.AspNetCore.Mvc;
using GBL_BusinessLogic.BAL;
using GBL_BusinessLogic.Entity;
using GBL_MVC;

namespace GBL_MVC.Controllers;

public class AboutUsController : Controller
{
    private const int AwardCardCount = 6;

    private readonly AboutUs_BAL _bal;
    private readonly IConfiguration _configuration;

    public AboutUsController(IConfiguration configuration)
    {
        _configuration = configuration;
        _bal = new AboutUs_BAL(configuration);
    }

    public IActionResult Index(string title)
    {
        try
        {
             var data = _bal.GetAboutUs_Index_BAL("about-us",1,1);
             data.Awards_List = GetAwardCards();
             return View(data);
        }
        catch (Exception ex)
        {
            FileLogger.LogError("/Index :", ex);
            return View(new AboutModel());
        }
        finally
        {
            _bal.Dispose();
        }
    }

    // The page still renders without its award cards if they cannot be loaded.
    private List<ComponentModel> GetAwardCards()
    {
        var awardsBal = new AwardsCertifications_BAL(_configuration);
        try
        {
            return awardsBal.GetAwardsCertifications_BAL("awards-and-certifications", 1, 1).Sections
                .Where(s => !s.IsCertifications)
                .SelectMany(s => s.Groups)
                .SelectMany(g => g.Items)
                .Where(x => !string.IsNullOrWhiteSpace(x.ThumbnailImage) || !string.IsNullOrWhiteSpace(x.ComponentThumbnail))
                .Take(AwardCardCount)
                .ToList();
        }
        catch (Exception ex)
        {
            FileLogger.LogError("/AboutUs award cards :", ex);
            return new List<ComponentModel>();
        }
        finally
        {
            awardsBal.Dispose();
        }
    }

    public IActionResult AboutUs(string title)
    {
        try
        {
            var pageName = string.IsNullOrWhiteSpace(title) ? "about-us" : title;
            var data = _bal.GetAboutUs_BAL(pageName, 1, 1);
            return View(data);
        }
        catch (Exception ex)
        {
            FileLogger.LogError("/AboutUs :", ex);
            return View(new AboutModel());
        }
        finally
        {
            _bal.Dispose();
        }
    }

    public IActionResult OurLegacy(string title)
    {
        try
        {
            var pageName = string.IsNullOrWhiteSpace(title) ? "our-legacy" : title;
            var data = _bal.GetLegacyPage_BAL(pageName, 1, 1);
            return View("~/Views/OurLegacy/Index.cshtml", data);
        }
        catch (Exception ex)
        {
            FileLogger.LogError("/OurLegacy :", ex);
            return View("~/Views/OurLegacy/Index.cshtml", new AboutModel());
        }
        finally
        {
            _bal.Dispose();
        }
    }

    public IActionResult Leadership(string title)
    {
        try
        {
            var pageName = string.IsNullOrWhiteSpace(title) ? "leadership" : title;
            var data = _bal.GetLeadershipPage_BAL(pageName, 1, 1);
            return View("~/Views/Leadership/Index.cshtml", data);
        }
        catch (Exception ex)
        {
            FileLogger.LogError("/Leadership :", ex);
            return View("~/Views/Leadership/Index.cshtml", new AboutModel());
        }
        finally
        {
            _bal.Dispose();
        }
    }

    public IActionResult OurVision(string title)
    {
        try
        {
            var pageName = string.IsNullOrWhiteSpace(title) ? "our-vision" : title;
            var data = _bal.GetVisionPage_BAL(pageName, 1, 1);
            return View("~/Views/OurVision/Index.cshtml", data);
        }
        catch (Exception ex)
        {
            FileLogger.LogError("/OurVision :", ex);
            return View("~/Views/OurVision/Index.cshtml", new AboutModel());
        }
        finally
        {
            _bal.Dispose();
        }
    }
}
