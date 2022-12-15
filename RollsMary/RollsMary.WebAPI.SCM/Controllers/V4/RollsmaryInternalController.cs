using System.Configuration;
using System.Web.Http;

namespace RollsMary.WebAPI.SCM.Controllers.V4 {
    public class RollsmaryInternalController : ApiController {
        public string __cs = ConfigurationManager.ConnectionStrings["SUNERPConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["SUNERPConnectionString"].ConnectionString;
        public string __csMary = ConfigurationManager.ConnectionStrings["RollsMaryConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["RollsMaryConnectionString"].ConnectionString;

        [ActionName("getVersion")]
        [HttpGet, HttpPost]
        public string GetVersion() {
            return "RollsmaryInternal";
        }

        
    }
}