using System.Web.Http;

//using RollsMary.Data.Infos.WebApi;
//using RollsMary.Data.DataContext.WebApiContext;
//using RollsMary.Data.RequestModels.WebApi;


namespace RollsMary.WebAPI.SC.Controllers.V2 {

    public class ApiSCController : ApiController {
        //WebApiInfo _webApiInfo = new WebApiInfo();
        private string __errMsg = string.Empty;

        [HttpPost]
        public string GetVersion() {
            return "v2";
        }

    }
}
