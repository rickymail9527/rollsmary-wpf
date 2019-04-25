using Rollsmary.WebAPI.Route.DataContext;
using Rollsmary.WebAPI.Route.Helper;
using Rollsmary.WebAPI.Route.Models.ApiSUNERP;
using System;
using System.Configuration;
using System.Linq;
using System.Web.Http;
using System.Web.Http.Results;
using System.Xml.Linq;

namespace Rollsmary.WebAPI.Route.Controllers.V1 {
    public class ApiRouteController : ApiController {
        private static readonly string __cs_api = ConfigurationManager.ConnectionStrings["SUNERPApiConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["SUNERPApiConnectionString"].ConnectionString;

        [HttpGet]
        [HttpPost]
        public string GetVersion() {
            return "v1";
        }

        [HttpPost]
        public JsonResult<SetTurnoverTranBetHistRp> SetTurnoverTranBetHist([FromBody]SetTurnoverTranBetHistRt[] lst) {
            var _rp = new SetTurnoverTranBetHistRp() {
                wCode = 0,
                wMessage = string.Empty
            };

            try {
                if (lst?.Length > 0) {
                    var _errMsg = string.Empty;
                    var _errCode = default(int?);
                    var _xml = Xml.Serializer(lst);

                    using (var _dc = new SUNERPDataContext(__cs_api)) {
                        var _result = _dc.SUNERP_SetTurnoverTranBetHist(XElement.Parse(_xml), ref _errCode, ref _errMsg).FirstOrDefault();

                        _rp.wCode = _errCode.GetValueOrDefault();
                        _rp.wMessage = _errMsg;
                    }
                }
            } catch (Exception e) {
                _rp.wCode = 999;
                _rp.wMessage = e.Message;
            }

            return Json(_rp);
        }
    }
}
