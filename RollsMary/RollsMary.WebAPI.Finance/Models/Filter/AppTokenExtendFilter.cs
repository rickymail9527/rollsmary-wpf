using RollsMary.Share.WebAPI.Models;
using RollsMary.Share.WebAPI.Models.Constants;
using RollsMary.WebAPI.Finance.Models.V2;
using StackExchange.Redis;
using System;
using System.Configuration;
using System.IO;
using System.Linq;
using System.Net;
using System.Net.Http;
using System.Web.Http;
using System.Web.Http.Controllers;
using System.Web.Http.Filters;

namespace RollsMary.WebAPI.Finance.Models.Filter {
    public class AppTokenExtendFilter : ActionFilterAttribute {

        private static void Logging(string pApiName, DateTime pRequestTimeUTC, string pRequestBody, string pResponseBody, decimal pResponseStatus, long pUserRid, string pAdditionalKey, int? pErrCode = 0, string pErrMsg = "") {
            if (ConfigurationManager.AppSettings["ElasticSearchEndPoint"] != null) {
                string _elasticEndpoint = ConfigurationManager.AppSettings["ElasticSearchEndPoint"].ToString();
                string _indexName = "rollsmary-webapi-finance-" + Share.WebAPI.Helper.Utils.Now.ToString("yyyyMMdd");
                APICallLoggingModel _log = new APICallLoggingModel() {
                    RequestTimeUTC = pRequestTimeUTC,
                    ClientIP = System.Web.HttpContext.Current != null ? System.Web.HttpContext.Current.Request.UserHostAddress : "",
                    App = "SUNFinanceV2",
                    Direction = LoggingDirection.IN,
                    ApiName = pApiName + " (AppTokenExtend)",
                    ClientRequestTime = new DateTime(1990, 1, 1),
                    ResponseTimeUTC = DateTime.UtcNow,
                    RequestHeader = System.Web.HttpContext.Current != null ? System.Web.HttpContext.Current?.Request?.Headers?.ToString() : "",
                    Authorization = System.Web.HttpContext.Current?.Request?.Headers["Authorization"] ?? string.Empty,
                    DeviceTag = System.Web.HttpContext.Current?.Request?.Headers["DeviceTag"] ?? string.Empty,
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
            try {
                //Get Request Base Model
                BaseRt _brt = actionContext.ActionArguments.Values.FirstOrDefault() as BaseRt;

                //Check user Appsid + DialCode + BaseTel
                if (_brt == null || string.IsNullOrEmpty(_brt.pBaseAppsId) || string.IsNullOrEmpty(_brt.pBaseDialCode) || string.IsNullOrEmpty(_brt.pBaseTel) || (_brt.pBaseAppType != "MACAU" && _brt.pBaseAppType != "INTERNATIONAL")) {
                    setErrorResponse(actionContext, (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING, FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString());
                } else {
                    //Connect to redis server
                    string _redisConnectionString = ConfigurationManager.AppSettings["RedisConn"].ToString();

                    ConnectionMultiplexer _redis = null;

                    if (!string.IsNullOrEmpty(_redisConnectionString)) {
                        _redis = ConnectionMultiplexer.Connect(_redisConnectionString);
                    }

                    if (_redis != null && _redis.IsConnected) {
                        /* store into redis server */
                        IDatabase _redisDB = _redis.GetDatabase(6);

                        string _redisKey = _brt.pBaseDialCode + "|" + _brt.pBaseTel + "|" + _brt.pBaseAppType;
                        if (_redisDB.KeyExists(_redisKey)) {
                            string _keyAppid = _redisDB.StringGet(_redisKey);
                            if (_keyAppid == _brt.pBaseAppsId) {
                                _redisDB.KeyExpire(_redisKey, new TimeSpan(0, 30, 0));
                            }
                        }

                    } else {
                        setErrorResponse(actionContext, (int)FinanceErrorCode.SystemFailed, "Redis Server Connection Fail");
                    }
                    _redis.Close();
                }
            } catch (Exception ex) {
                setErrorResponse(actionContext, (int)FinanceErrorCode.SystemFailed, ex.Message);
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

            // Error Logging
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