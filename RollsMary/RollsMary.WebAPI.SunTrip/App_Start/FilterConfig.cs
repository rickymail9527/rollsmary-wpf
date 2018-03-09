using System.Web;
using System.Web.Mvc;

namespace RollsMary.WebAPI.SunTrip {
    public class FilterConfig {
        public static void RegisterGlobalFilters(GlobalFilterCollection filters) {
            filters.Add(new HandleErrorAttribute());
        }
    }
}
