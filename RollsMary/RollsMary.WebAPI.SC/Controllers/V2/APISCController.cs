using RollsMary.Data.Infos.WebApi;
using System.Web.Http;

namespace RollsMary.WebAPI.SC.Controllers.V2 {

    public class ApiSCController : ApiController {
        WebApiInfo _webApiInfo = new WebApiInfo();
        private string __errMsg = string.Empty;

        [HttpPost]
        public string GetVersion() {
            return "v2";
        }

    }
}
