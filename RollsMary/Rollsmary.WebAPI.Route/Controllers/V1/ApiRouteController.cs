using Newtonsoft.Json;
using Rollsmary.WebAPI.Route.DataContext;
using Rollsmary.WebAPI.Route.Helper;
using Rollsmary.WebAPI.Route.Models.ApiSUNERP;
using RollsMary.Share.WebAPI.Helper;
using RollsMary.Share.WebAPI.Models;
using System;
using System.Collections.Generic;
using System.Configuration;
using System.Linq;
using System.Web;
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
            DateTime _now = DateTime.UtcNow;

            var _rp = new SetTurnoverTranBetHistRp() {
                wCode = 0,
                wMessage = string.Empty
            };

            try {
                if (lst?.Length > 0) {
                    var _errMsg = string.Empty;
                    var _errCode = default(int?);
                    var _xml = Xml.Serializer(lst);

                    using (var _dc = new ROUTEDataContext(__cs_api)) {
                        var _result = _dc.ROUTE_SetTurnoverTranBetHist(XElement.Parse(_xml), ref _errCode, ref _errMsg).FirstOrDefault();

                        _rp.wCode = _errCode.GetValueOrDefault();
                        _rp.wMessage = _errMsg;
                    }
                }
            } catch (Exception e) {
                _rp.wCode = 999;
                _rp.wMessage = e.Message;
            }

            Logging("SetTurnoverTranBetHist", _now, JsonConvert.SerializeObject(lst), JsonConvert.SerializeObject(_rp), _rp.wCode == 0 ? 200 : 400, 0, string.Empty);
            return Json(_rp);
        }

        //對槍手行動碼
        [ActionName("getUserInfoByActionCode")]
        [HttpPost]
        public JsonResult<GetUserInfoByActionCodeRp> GetUserInfoByActionCode([FromBody] GetUserInfoByActionCodeRt pRt) {
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = "";

            var _rp = new GetUserInfoByActionCodeRp() {
                wCode = 0,
                wMessage = string.Empty
            };

            if (pRt == null || string.IsNullOrEmpty(pRt.pActionCode)) {
                _rp.wCode = 1000;
                _rp.wMessage = "ERR_REQUIRED_ATTR_MISSING";
            } else {
                try {
                    using (ROUTEDataContext _dc = new ROUTEDataContext(__cs_api)) {
                        _dc.CommandTimeout = 45;

                        SymCryptography _symCrpt = new SymCryptography(SymCryptography.ServiceProviderEnum.AES);
                        _symCrpt.Salt = "RollexSamLin";

                        List<GetUserInfoByActionCodeResult> _lst = new List<GetUserInfoByActionCodeResult>();
                        _lst = _dc.GetUserInfoByActionCode(_symCrpt.Encrypt(pRt.pActionCode), ref _errCode, ref _errMsg).ToList();
                        if (_lst.Any() && _errCode == 0) {
                            _rp = _lst.FirstOrDefault().CastWithPropertyNames<GetUserInfoByActionCodeRp>();
                        }
                    }
                } catch (Exception _ex) {
                    _rp.wCode = 999;
                    _rp.wMessage = _ex.Message;
                }
            }

            Logging("GetUserInfoByActionCode", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _rp.wCode == 0 ? 200 : 400, 0, string.Empty);
            return Json(_rp);
        }

        private void Logging(string pApiName, DateTime pRequestTimeUTC, string pRequestBody, string pResponseBody, decimal pResponseStatus, long pUserRid, string pAdditionalKey) {
            if (ConfigurationManager.AppSettings["ElasticSearchEndPoint"] != null) {
                string _elasticEndpoint = ConfigurationManager.AppSettings["ElasticSearchEndPoint"].ToString();
                string _indexName = "rollsmary-webapi-route-" + Utils.Now.ToString("yyyyMMdd");
                APICallLoggingModel _log = new APICallLoggingModel() {
                    RequestTimeUTC = pRequestTimeUTC,
                    ClientIP = HttpContext.Current != null ? HttpContext.Current.Request.UserHostAddress : "",
                    App = "ROUTE",
                    Direction = LoggingDirection.IN,
                    ApiName = pApiName,
                    ClientRequestTime = new DateTime(1990, 1, 1),
                    ResponseTimeUTC = DateTime.UtcNow,
                    RequestBody = pRequestBody,
                    ResponseStatus = pResponseStatus,
                    ResponseBody = pResponseBody,
                    UserRID = pUserRid,
                    AdditionalKey = pAdditionalKey
                };

                Utils.ElasticLoggingApiCall(_elasticEndpoint, _indexName, _log);
            }
        }
    }
}
