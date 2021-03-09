using RollsMary.Share.WebAPI.Models;
using RollsMary.Share.WebAPI.Models.Constants;
using RollsMary.WebAPI.Finance.DataContext;
using System;
using System.Collections.Generic;
using System.Configuration;
using System.IO;
using System.Linq;
using System.Net;
using System.Net.Http;
using System.Web.Http;
using System.Web.Http.Controllers;
using System.Web.Http.Filters;


namespace RollsMary.WebAPI.Finance.Models.Filter {
    public class DeviceHashActionFilter : ActionFilterAttribute {
        public string __cs = ConfigurationManager.ConnectionStrings["SUNERPConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["SUNERPConnectionString"].ConnectionString;

        private static void Logging(string pApiName, DateTime pRequestTimeUTC, string pRequestBody, string pResponseBody, decimal pResponseStatus, long pUserRid, string pAdditionalKey, int? pErrCode = 0, string pErrMsg = "") {
            if (ConfigurationManager.AppSettings["ElasticSearchEndPoint"] != null) {
                string _elasticEndpoint = ConfigurationManager.AppSettings["ElasticSearchEndPoint"].ToString();
                string _indexName = "rollsmary-webapi-finance-" + Share.WebAPI.Helper.Utils.Now.ToString("yyyyMMdd");
                APICallLoggingModel _log = new APICallLoggingModel() {
                    RequestTimeUTC = pRequestTimeUTC,
                    ClientIP = System.Web.HttpContext.Current != null ? System.Web.HttpContext.Current.Request.UserHostAddress : "",
                    App = "SUNFinanceV2",
                    Direction = LoggingDirection.IN,
                    ApiName = pApiName,
                    ClientRequestTime = new DateTime(1990, 1, 1),
                    ResponseTimeUTC = DateTime.UtcNow,
                    RequestHeader = System.Web.HttpContext.Current != null ? System.Web.HttpContext.Current?.Request?.Headers?.ToString() : "",
                    Authorization = System.Web.HttpContext.Current?.Request?.Headers["Authorization"] ?? string.Empty,
                    DeviceTag = System.Web.HttpContext.Current?.Request?.Headers["Device-Tag"] ?? string.Empty,
                    DeviceType = System.Web.HttpContext.Current?.Request?.Headers["Device-Type"] ?? string.Empty,
                    RequestBody = (pRequestBody.Length < 5000) ? pRequestBody : pRequestBody.Substring(0, 5000),
                    ResponseStatus = pResponseStatus,
                    ResponseBody = (pResponseBody.Length < 5000) ? pResponseBody : pResponseBody.Substring(0, 5000), //1000000
                    UserRID = pUserRid,
                    AdditionalKey = pAdditionalKey,
                    ErrCode = (int)pErrCode,
                    ErrMsg = pErrMsg
                };

                Share.WebAPI.Helper.Utils.ElasticLoggingApiCall(_elasticEndpoint, _indexName, _log);
            }
        }

        public override void OnActionExecuting(HttpActionContext actionContext) {
            var headerValues = Enumerable.Empty<string>();
            actionContext.Request.Headers.TryGetValues("Device-Type", out headerValues);
            if (headerValues == null) {
                setErrorResponse(actionContext, (int)FinanceErrorCode.SystemFailed, FinanceErrorCode.SystemFailed.ToString());
            } else {
                try {
                    using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;

                        string _deviceType = headerValues.FirstOrDefault();
                        actionContext.Request.Headers.TryGetValues("Device-Tag", out headerValues);
                        if (headerValues == null) {
                            setErrorResponse(actionContext, (int)FinanceErrorCode.SystemFailed, FinanceErrorCode.SystemFailed.ToString());
                        }
                        string _deviceTag = headerValues.FirstOrDefault();

                        List<FinApp_GetDeviceHashResult> _result = _dc.FinApp_GetDeviceHash(_deviceType).ToList();
                        if (!_result.Any()) {
                            setErrorResponse(actionContext, (int)FinanceErrorCode.SystemFailed, FinanceErrorCode.SystemFailed.ToString());
                        } else {
                            if (!_result.Where(w => w.Hash == _deviceTag).Any()) {
                                //bypass device tag checking if db returned empty _result.Hash
                                setErrorResponse(actionContext, (int)FinanceErrorCode.SystemFailed, FinanceErrorCode.SystemFailed.ToString());
                            }
                        }

                        //if (_result == null) {
                        //    setErrorResponse(actionContext, (int)FinanceErrorCode.SystemFailed, FinanceErrorCode.SystemFailed.ToString());
                        //} else if (!string.IsNullOrEmpty(_result.Hash) && _result.Hash != _deviceTag) {
                        //    //bypass device tag checking if db returned empty _result.Hash
                        //    setErrorResponse(actionContext, (int)FinanceErrorCode.SystemFailed, FinanceErrorCode.SystemFailed.ToString());
                        //}
                    }
                } catch (Exception ex) {
                    setErrorResponse(actionContext, (int)FinanceErrorCode.SystemFailed, ex.Message);
                }
            }
            base.OnActionExecuting(actionContext);
        }

        private static void setErrorResponse(HttpActionContext actionContext, int? errorCode, string errorMessage) {
            if (errorCode <= 0) {
                errorCode = (int)FinanceErrorCode.SystemFailed;
            }
            var error = new HttpError();
            error.Add("errCd", errorCode);
            error.Add("errMsg", errorMessage);
            actionContext.Response = actionContext.Request.CreateErrorResponse(HttpStatusCode.Unauthorized, error);

            // JWT Error Logging
            string rawRequest;
            using (var stream = new StreamReader(actionContext.Request.Content.ReadAsStreamAsync().Result)) {
                stream.BaseStream.Position = 0;
                rawRequest = stream.ReadToEnd();
            }

            string _apiName = actionContext.ControllerContext.RouteData.Values["action"].ToString();
            Logging(_apiName, DateTime.Now, rawRequest, string.Empty, errorCode == 0 ? 200 : 400, 0, "", errorCode, errorMessage);
        }

    }
}