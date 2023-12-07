using Newtonsoft.Json;
using Org.BouncyCastle.Crypto.Parameters;
using Org.BouncyCastle.OpenSsl;
using Org.BouncyCastle.Security;
using RollsMary.Share.WebAPI.Models;
using RollsMary.Share.WebAPI.Models.Constants;
using RollsMary.WebAPI.Finance.DataContext;
using RollsMary.WebAPI.Finance.Models.V1;
using System;
using System.Configuration;
using System.IO;
using System.Linq;
using System.Net;
using System.Net.Http;
using System.Security.Cryptography;
using System.Web.Http;
using System.Web.Http.Controllers;
using System.Web.Http.Filters;

namespace RollsMary.WebAPI.Finance.Models.Filter {
    public class JwtAuthActionFilter : ActionFilterAttribute {
        public string __csMary = ConfigurationManager.ConnectionStrings["RollsMaryConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["RollsMaryConnectionString"].ConnectionString;
        public string __cs = ConfigurationManager.ConnectionStrings["SUNERPConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["SUNERPConnectionString"].ConnectionString;

        private static void Logging(string pApiName, DateTime pRequestTimeUTC, string pRequestBody, string pResponseBody, decimal pResponseStatus, long pUserRid, string pAdditionalKey, int? pErrCode = 0, string pErrMsg = "") {
            if (ConfigurationManager.AppSettings["ElasticSearchEndPoint"] != null) {
                string _elasticEndpoint = ConfigurationManager.AppSettings["ElasticSearchEndPoint"].ToString();
                string _indexName = "rollsmary-webapi-finance-" + Share.WebAPI.Helper.Utils.Now.ToString("yyyyMMdd");
                APICallLoggingModel _log = new APICallLoggingModel() {
                    RequestTimeUTC = pRequestTimeUTC,
                    ClientIP = System.Web.HttpContext.Current != null ? System.Web.HttpContext.Current.Request.UserHostAddress : "",
                    App = "SUNFinance",
                    Direction = LoggingDirection.IN,
                    ApiName = pApiName,
                    ClientRequestTime = new DateTime(1990, 1, 1),
                    ResponseTimeUTC = DateTime.UtcNow,
                    RequestHeader = System.Web.HttpContext.Current != null ? System.Web.HttpContext.Current?.Request?.Headers?.ToString() : "",
                    Authorization = System.Web.HttpContext.Current?.Request?.Headers["Authorization"] ?? string.Empty,
                    DeviceTag = System.Web.HttpContext.Current?.Request?.Headers["Device-Tag"] ?? string.Empty,
                    DeviceType = System.Web.HttpContext.Current?.Request?.Headers["Device-Type"] ?? string.Empty,
                    RequestBody = pRequestBody,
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
            string _accessCode = string.Empty;
            using (FinanceDataContext _dc = new FinanceDataContext(__csMary)) {
                _accessCode = _dc.GetSysTable_ByItemCode("FINANCEAPPS_API_LICENSE_KEY").Select(s => s.wValue).FirstOrDefault();
            }


            if (actionContext.Request.Headers.Authorization == null || actionContext.Request.Headers.Authorization.Scheme != "Bearer") {
                setErrorResponse(actionContext, (int)FinanceErrorCode.ERR_JWT_INVALID_TOKEN, FinanceErrorCode.ERR_JWT_INVALID_TOKEN.ToString());
            } else if (!string.IsNullOrEmpty(_accessCode) && actionContext.Request.Headers.Authorization.Parameter == ("#" + _accessCode + "#")) {
                //OK
            } else {
                try {
                    string _basePath = System.Web.Hosting.HostingEnvironment.ApplicationPhysicalPath;
                    string _filePath = _basePath + "Key\\publicKey.pem";
                    string _tokenUID = "";

                    string publicKey = File.ReadAllText(@_filePath);

                    var _jwtObject = DecodeToken(actionContext.Request.Headers.Authorization.Parameter, publicKey);

                    int _curDateTimeSecond = (Int32)(DateTime.UtcNow.Subtract(new DateTime(1970, 1, 1))).TotalSeconds;
                    JWTClaimsModel _jwtClaimsModel = new JWTClaimsModel();
                    _jwtClaimsModel = JsonConvert.DeserializeObject<JWTClaimsModel>(_jwtObject);

                    if (int.Parse(_jwtClaimsModel.exp) <= _curDateTimeSecond) {
                        setErrorResponse(actionContext, (int)FinanceErrorCode.ERR_JWT_TOKEN_EXPIRE, FinanceErrorCode.ERR_JWT_TOKEN_EXPIRE.ToString());
                    } else using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                            _dc.CommandTimeout = 45;

                            _tokenUID = _jwtClaimsModel.jti;
                            Finance_GetAgentInfoByJwtTokenResult _result = _dc.Finance_GetAgentInfoByJwtToken(_tokenUID).ToList().FirstOrDefault(); ;
                            if (_result == null) {
                                setErrorResponse(actionContext, (int)FinanceErrorCode.ERR_JWT_TOKEN_EXPIRE, FinanceErrorCode.ERR_JWT_TOKEN_EXPIRE.ToString());
                            } else {
                                actionContext.Request.Properties["agentInfo"] = _result;
                            }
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

        private static string DecodeToken(string token, string publicRsaKey) {
            RSAParameters rsaParams;

            using (var tr = new StringReader(publicRsaKey)) {
                var pemReader = new PemReader(tr);
                var publicKeyParams = pemReader.ReadObject() as RsaKeyParameters;
                if (publicKeyParams == null) {
                    throw new Exception("Could not read RSA public key");
                }
                rsaParams = DotNetUtilities.ToRSAParameters(publicKeyParams);
            }
            using (RSACryptoServiceProvider rsa = new RSACryptoServiceProvider()) {
                rsa.ImportParameters(rsaParams);
                // This will throw if the signature is invalid
                return Jose.JWT.Decode(token, rsa, Jose.JwsAlgorithm.RS256);
            }
        }



    }
}