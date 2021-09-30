using Newtonsoft.Json;
using Org.BouncyCastle.Crypto.Parameters;
using Org.BouncyCastle.OpenSsl;
using Org.BouncyCastle.Security;
using RollsMary.Share.WebAPI.Models;
using RollsMary.Share.WebAPI.Models.Constants;
using RollsMary.WebAPI.Finance.DataContext;
using RollsMary.WebAPI.Finance.Models.V2;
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
    public class JwtAuthActionFilterV4 : ActionFilterAttribute {
        public string __csMary = ConfigurationManager.ConnectionStrings["RollsMaryConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["RollsMaryConnectionString"].ConnectionString;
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
                    ApiName = pApiName + " (JwtAuthAction)",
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

                    string _publicKey = File.ReadAllText(@_filePath);
                    var _jwtObject = DecodeToken(actionContext.Request.Headers.Authorization.Parameter, _publicKey);

                    //Get Request Base Model
                    BaseRt _brt = actionContext.ActionArguments.Values.FirstOrDefault() as BaseRt;

                    //Check user Appsid + DialCode + BaseTel
                    if (_brt == null || string.IsNullOrEmpty(_brt.pBaseAppsId) || string.IsNullOrEmpty(_brt.pBaseDialCode) || string.IsNullOrEmpty(_brt.pBaseTel)) {
                        setErrorResponse(actionContext, (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING, FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString());
                    } else {
                        //Check Jwt Expire datetime
                        int _curDateTimeSecond = (Int32)(DateTime.UtcNow.Subtract(new DateTime(1970, 1, 1))).TotalSeconds;
                        JWTClaimsModel _jwtClaimsModel = new JWTClaimsModel();
                        _jwtClaimsModel = JsonConvert.DeserializeObject<JWTClaimsModel>(_jwtObject);

                        using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                            _dc.CommandTimeout = 45;

                            _tokenUID = _jwtClaimsModel.jti;
                            FinApp_GetRefreshTokenResult _result = _dc.FinApp_GetRefreshToken(_brt.pBaseAppsId, _brt.pBaseDialCode, _brt.pBaseTel, _tokenUID).ToList().FirstOrDefault();
                            if (_result == null) {
                                setErrorResponse(actionContext, (int)FinanceErrorCode.ERR_JWT_INVALID_TOKEN, FinanceErrorCode.ERR_JWT_INVALID_TOKEN.ToString());
                            } else {
                                if (_result.RecStatus == 'A') {
                                    int? _errCode = 0;
                                    string _errMsg = string.Empty;
                                    BaseJsonModel _baseJsonModel = new BaseJsonModel() {
                                        TestMode = 0,
                                        NonceToken = "",
                                        LastUpdDT = DateTime.UtcNow
                                    };
                                    if (_result.ExpireDateTime <= DateTime.Now) {
                                        AutoExpireTokenModel _autoExpireTokenModel = new AutoExpireTokenModel() {
                                            AppsId = _brt.pBaseAppsId,
                                            DialCode = _brt.pBaseDialCode,
                                            Tel = _brt.pBaseTel,
                                            TokenUID = _tokenUID
                                        };
                                        _dc.FinApp_AutoExpireToken(JsonConvert.SerializeObject(_baseJsonModel), JsonConvert.SerializeObject(_autoExpireTokenModel), ref _errCode, ref _errMsg);
                                        if (_errCode == (int)FinanceErrorCode.NoError) {
                                            _errCode = (int)FinanceErrorCode.ERR_JWT_AUTO_EXPIRE;
                                            _errMsg = FinanceErrorCode.ERR_JWT_AUTO_EXPIRE.ToString();

                                            //logout rocketchat
                                            string _SFBOEndPoint = _dc.GetSysTableValue_ByItemCode("SFBO_API_URL").Select(s => s.ItemValue).FirstOrDefault();
                                            AgentLogoutChatRt _rt = new AgentLogoutChatRt() {
                                                CountryDialingCd = _brt.pBaseDialCode,
                                                PhoneNo = _brt.pBaseTel,
                                                AppType = _brt.pBaseAppType ?? "MACAU",
                                            };
                                            AgentLogoutChatRp _chatRp = RollsMary.Share.Utils.CallApi<AgentLogoutChatRp>(_SFBOEndPoint, "/api/mary/agent/chat/logout", _rt, 5000, Share.Utils.CallApiMethod.POST);
                                            //should not affect errCode return even if have error when calling logout rocketchat

                                        }
                                        setErrorResponse(actionContext, _errCode, _errMsg);
                                    } else {
                                        AutoExtendTokenModel _autoExtendTokenModel = new AutoExtendTokenModel() {
                                            AppsId = _brt.pBaseAppsId,
                                            DialCode = _brt.pBaseDialCode,
                                            Tel = _brt.pBaseTel,
                                            TokenUID = _tokenUID
                                        };
                                        _dc.FinApp_AutoExtendToken(JsonConvert.SerializeObject(_baseJsonModel), JsonConvert.SerializeObject(_autoExtendTokenModel), _brt.pBaseAppType ?? "MACAU", ref _errCode, ref _errMsg);
                                    }
                                } else if (_result.RecStatus == 'T') { //jwt terminated
                                    if (!string.IsNullOrEmpty(_result.ExpireReasonCd)) {
                                        int _errCode = int.Parse(_result.ExpireReasonCd);

                                        switch (_errCode) {
                                            case (int)FinanceErrorCode.ERR_JWT_DUPLICATE_LOGIN:
                                                setErrorResponse(actionContext, (int)FinanceErrorCode.ERR_JWT_DUPLICATE_LOGIN, FinanceErrorCode.ERR_JWT_DUPLICATE_LOGIN.ToString());
                                                break;
                                            case (int)FinanceErrorCode.ERR_JWT_AUTO_EXPIRE:
                                                setErrorResponse(actionContext, (int)FinanceErrorCode.ERR_JWT_AUTO_EXPIRE, FinanceErrorCode.ERR_JWT_AUTO_EXPIRE.ToString());
                                                break;
                                            case (int)FinanceErrorCode.ERR_JWT_ALREADY_LOGOUT:
                                                setErrorResponse(actionContext, (int)FinanceErrorCode.ERR_JWT_ALREADY_LOGOUT, FinanceErrorCode.ERR_JWT_ALREADY_LOGOUT.ToString());
                                                break;
                                            default:
                                                setErrorResponse(actionContext, int.Parse(_result.ExpireReasonCd), _result.ExpireReasonCd);
                                                break;
                                        }
                                    } else {
                                        setErrorResponse(actionContext, (int)FinanceErrorCode.ERR_JWT_INVALID_TOKEN, FinanceErrorCode.ERR_JWT_INVALID_TOKEN.ToString());
                                    }
                                }
                            }
                        }
                    }
                } catch (Exception ex) {
                    //setErrorResponse(actionContext, (int)FinanceErrorCode.SystemFailed, ex.Message);
                    setErrorResponse(actionContext, (int)FinanceErrorCode.ERR_JWT_INVALID_TOKEN, FinanceErrorCode.ERR_JWT_INVALID_TOKEN.ToString());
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
            Logging(_apiName, DateTime.UtcNow, rawRequest, string.Empty, errorCode == 0 ? 200 : 400, 0, "", errorCode, errorMessage);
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