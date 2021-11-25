using AcsFabric.Data.Helper;
using Newtonsoft.Json;
using Org.BouncyCastle.Crypto;
using Org.BouncyCastle.Crypto.Parameters;
using Org.BouncyCastle.OpenSsl;
using Org.BouncyCastle.Security;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using RollsMary.Share.WebAPI.Helper;
using RollsMary.Share.WebAPI.Models;
using RollsMary.Share.WebAPI.Models.Constants;
using RollsMary.WebAPI.Finance.DataContext;
using RollsMary.WebAPI.Finance.Models.V2;
using StackExchange.Redis;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Configuration;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Drawing.Imaging;
using System.Globalization;
using System.IO;
using System.Linq;
using System.Security.Claims;
using System.Security.Cryptography;
using System.Text.RegularExpressions;
using System.Web;
using System.Web.UI.WebControls;
using System.Xml.Linq;

namespace RollsMary.WebAPI.Finance.Info {
    public class DataAccessObjectV5 {
        NameValueCollection __valCollect = new NameValueCollection();

        public string __cs = ConfigurationManager.ConnectionStrings["SUNERPConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["SUNERPConnectionString"].ConnectionString;
        public string __csMary = ConfigurationManager.ConnectionStrings["RollsMaryConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["RollsMaryConnectionString"].ConnectionString;

        private const string __privateKey_apps = "-----BEGIN RSA PRIVATE KEY-----"
                          + "MIICXQIBAAKBgQDEbxvoY8sITwkWhK2I8tvo9GXlFGYpM/MHTgF3w5x/N0/DwTGW"
                          + "kHoSqLEpAGzP9BfQ1yN+p8CA4AuJWDB0AT27mgnpI8PC6bRPyZIT34IzBriO/HUp"
                          + "6+0wo/BiNtNUPFafrGuZZg48wrZIj4dAxeJoQCEi9C8WVwYdMJ5xpu8+WQIDAQAB"
                          + "AoGBAJrrHdFrUqac3of533qQPks85FeEfQWlyNdL9/BiPzw9fRTfeqJKE1w/2miB"
                          + "w09GLLox0faDiliZWb/Z42y5xdqYb+mISLQL/Br6/Gud6TC8TbpDWu3NeaOaUQnN"
                          + "eGZs1zbop1d0sCGqwqrzd9TabjmrpR2LgFF1drkifc1MkkjhAkEA/HkbkCEdFm9f"
                          + "toC8/rcJ1joKlHjTcT/BvR7IVhKRhN8ZWur0aOjzNtSf6EXCOyVH5b0NXtrSlWqT"
                          + "ngdhkIEYDQJBAMctmEqgjlMsp0o3nPD+6piaidRNNFTR0ok+aF2JmENwprOestto"
                          + "cCfMv6yU1OahkUWatbheBG2xdNLQ1eNggH0CQBLwMrUZBsmMCS3zcjnZGQ/MwsZo"
                          + "WdQA6FN7X6O1ON0yrwA256aG8teGE4ik0vEE1uPQzpPy7iDvIauU+iiQxnECQHEC"
                          + "LaYp8pa+fyxc4W7bM7/h7tHF/Csj4ZB9GDn6F6osAGlpYZGbcAck5JvG1gUFJqeX"
                          + "YAN7VIfoZ6A1XSXlWwECQQCvLUsM4gz9wYUvt1GbMok3y+SVGg5bGSK4/e0P6V2E"
                          + "2sUg6QuNhpaNgcWzLsKV9F92zGIKcnDX5TWle/WtHOax"
                          + "-----END RSA PRIVATE KEY-----";


        #region Private Function
        private void InspectError(int? pErrCd, string pErrMsg) {
            if (pErrCd != (int)FinanceErrorCode.NoError)
                throw new FinanceException(pErrCd, pErrMsg);
        }


        private void Logging(string pApiName, DateTime pRequestTimeUTC, string pRequestBody, string pResponseBody, decimal pResponseStatus, long pUserRid, string pAdditionalKey, int? pErrCode = 0, string pErrMsg = "") {
            if (ConfigurationManager.AppSettings["ElasticSearchEndPoint"] != null) {
                string _elasticEndpoint = ConfigurationManager.AppSettings["ElasticSearchEndPoint"].ToString();
                string _indexName = "rollsmary-webapi-finance-" + Share.WebAPI.Helper.Utils.Now.ToString("yyyyMMdd");
                APICallLoggingModel _log = new APICallLoggingModel() {
                    RequestTimeUTC = pRequestTimeUTC,
                    ClientIP = HttpContext.Current != null ? HttpContext.Current.Request.UserHostAddress : "",
                    App = "SUNFinanceV2",
                    Direction = LoggingDirection.IN,
                    ApiName = pApiName,
                    ClientRequestTime = HttpContext.Current != null ? (System.DateTime)HttpContext.Current?.Timestamp : DateTime.Now, //new DateTime(1990, 1, 1), 
                    ResponseTimeUTC = DateTime.UtcNow,
                    RequestHeader = HttpContext.Current != null ? HttpContext.Current?.Request?.Headers?.ToString() : "",
                    Authorization = System.Web.HttpContext.Current?.Request?.Headers["Authorization"] ?? string.Empty,
                    RequestBody = (pRequestBody.Length < 5000) ? pRequestBody : pRequestBody.Substring(0, 5000),
                    ResponseStatus = pResponseStatus,
                    ResponseBody = (pResponseBody.Length < 5000) ? pResponseBody : pResponseBody.Substring(0, 5000), //1000000
                    UserRID = pUserRid,
                    AdditionalKey = pAdditionalKey,
                    ErrCode = (int)pErrCode,
                    ErrMsg = pErrMsg ?? ""
                };
                Share.WebAPI.Helper.Utils.ElasticLoggingApiCall(_elasticEndpoint, _indexName, _log);
            }
        }


        public void LoggingTask(string pApiName, DateTime pRequestTimeUTC, string pRequestBody, string pResponseBody, decimal pResponseStatus, long pUserRid, string pAdditionalKey, int? pErrCode = 0, string pErrMsg = "") {
            if (ConfigurationManager.AppSettings["ElasticSearchEndPoint"] != null) {
                string _elasticEndpoint = ConfigurationManager.AppSettings["ElasticSearchEndPoint"].ToString();
                string _indexName = "rollsmary-webapi-finance-" + Share.WebAPI.Helper.Utils.Now.ToString("yyyyMMdd");
                APICallLoggingModel _log = new APICallLoggingModel() {
                    RequestTimeUTC = pRequestTimeUTC,
                    ClientIP = string.Empty,
                    App = "SUNFinanceV2",
                    Direction = LoggingDirection.IN,
                    ApiName = pApiName,
                    ClientRequestTime = DateTime.Now, //new DateTime(1990, 1, 1), 
                    ResponseTimeUTC = DateTime.UtcNow,
                    RequestHeader = string.Empty,
                    Authorization = string.Empty,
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


        private string RefreshTokenJWTToken(string pAppsID, string pDialCode, string pTel, string pIsInactiveLogout, string pHashKey, string pDeviceType, string pDeviceName, bool pIsPrivateMode, string pAppType, ref int? pErrCode, ref string pErrMsg) {
            string _pBaseJson = string.Empty;
            string _pJson = string.Empty;
            string _basePath = System.Web.Hosting.HostingEnvironment.ApplicationPhysicalPath;
            string _filePath = _basePath + "Key\\privateKey.pem";

            string _privateKey = File.ReadAllText(@_filePath);
            int _expireTime = !string.IsNullOrEmpty(pIsInactiveLogout) && pIsInactiveLogout == "Y" ? 14 : 999; //x日Expire
            DateTime _expireDate = DateTime.UtcNow.AddDays(_expireTime);
            int _DateTimeNow = (Int32)(_expireDate.Subtract(new DateTime(1970, 1, 1))).TotalSeconds;
            var _claims = new List<Claim>();

            Guid _guid = Guid.NewGuid();
            string _jwtId = _guid + "|" + _DateTimeNow.ToString();
            _claims.Add(new Claim("iss", "SunFinance"));
            _claims.Add(new Claim("jti", _jwtId));
            _claims.Add(new Claim("exp", _DateTimeNow.ToString()));

            var _token = CreateToken(_claims, _privateKey);
            if (!string.IsNullOrEmpty(_token)) {
                using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                    _dc.CommandTimeout = 45;

                    BaseJsonModel _baseJsonModel = new BaseJsonModel() {
                        TestMode = 0,
                        NonceToken = "",
                        LastUpdDT = DateTime.UtcNow
                    };

                    FinanceAppsToken _FinanceAppsToken = new FinanceAppsToken() {
                        AppsId = pAppsID,
                        DialCode = pDialCode,
                        Tel = pTel,
                        TokenUID = _jwtId,
                        HashKey = pHashKey ?? string.Empty,
                        DeviceType = pDeviceType,
                        DeviceName = pDeviceName,
                        IsPrivateMode = pIsPrivateMode ? "Y" : "N",
                        ExpireDateTime = _expireDate
                    };
                    _pBaseJson = JsonConvert.SerializeObject(_baseJsonModel);
                    _pJson = JsonConvert.SerializeObject(_FinanceAppsToken);

                    _dc.FinApp_SetProccesRefreshToken(_pBaseJson, _pJson, pAppType, ref pErrCode, ref pErrMsg);
                    if (pErrCode != 0) {
                        _token = "";
                    }
                }
            }
            return _token;
        }

        private static string CreateToken(List<Claim> claims, string privateRsaKey) {
            RSAParameters rsaParams;
            using (var tr = new StringReader(privateRsaKey)) {
                var pemReader = new PemReader(tr);
                var keyPair = pemReader.ReadObject() as AsymmetricCipherKeyPair;
                if (keyPair == null) {
                    throw new Exception("Could not read RSA private key");
                }
                var privateRsaParams = keyPair.Private as RsaPrivateCrtKeyParameters;
                rsaParams = DotNetUtilities.ToRSAParameters(privateRsaParams);
            }
            using (RSACryptoServiceProvider rsa = new RSACryptoServiceProvider()) {
                rsa.ImportParameters(rsaParams);
                Dictionary<string, object> payload = claims.ToDictionary(k => k.Type, v => (object)v.Value);

                return Jose.JWT.Encode(payload, rsa, Jose.JwsAlgorithm.RS256);
            }
        }

        private int PdfPageCount(byte[] _rtnArr) {
            /*
            * Find the total number of pages in a pdf file 
            * @2020-02-05- Fix Empty page issue @SUNERP-6754
            * PrintKioskNotRecord ISSUE
            * Ref: https://stackoverflow.com/questions/21158067/how-to-get-page-count-of-pdf-byte-array-generated-through-ssrs
            */

            int pageCount = 0;
            if (_rtnArr == null)
                return pageCount;

            MemoryStream stream = new MemoryStream(_rtnArr);
            using (var r = new StreamReader(stream)) {
                string pdfText = r.ReadToEnd();
                System.Text.RegularExpressions.Regex regx = new Regex(@"/Type\s*/Page[^s]");
                System.Text.RegularExpressions.MatchCollection matches = regx.Matches(pdfText);
                pageCount = matches.Count;
            }

            return pageCount;
        }


        private string SMSMessageDecode(string _msg) {
            //Ref: RollsMary.WebAPI.SMS.Controllers.V1
            int sIndexStartM, sIndexEndM, sIndexStartUM, sIndexEndUM;
            string sMaskMessage, sUnMaskMessage, sMaskNameTag, sMaskName, sUnMaskNameTag, sUnMaskName;

            sUnMaskMessage = _msg;
            sMaskMessage = _msg;

            if (!string.IsNullOrEmpty(sUnMaskMessage)) {
                while (sUnMaskMessage.Contains("&#&") || sUnMaskMessage.Contains("&*&")) {
                    sMaskNameTag = "";
                    sMaskName = "";
                    sUnMaskNameTag = "";
                    sUnMaskName = "";

                    if (sUnMaskMessage.Contains("&*&")) {
                        sIndexStartM = sMaskMessage.IndexOf("&*&");
                        sIndexEndM = sMaskMessage.IndexOf("&*&", sIndexStartM + 3);
                        sMaskNameTag = sMaskMessage.Substring(sIndexStartM, ((sIndexEndM + 3) - sIndexStartM));
                        sMaskName = sMaskMessage.Substring(sIndexStartM + 3, (sIndexEndM - (sIndexStartM + 3)));
                    }

                    if (sUnMaskMessage.Contains("&#&")) {
                        sIndexStartUM = sUnMaskMessage.IndexOf("&#&");
                        sIndexEndUM = sUnMaskMessage.IndexOf("&#&", sIndexStartUM + 3);
                        sUnMaskNameTag = sUnMaskMessage.Substring(sIndexStartUM, ((sIndexEndUM + 3) - sIndexStartUM));
                        sUnMaskName = sUnMaskMessage.Substring(sIndexStartUM + 3, (sIndexEndUM - (sIndexStartUM + 3)));
                    }

                    if (!string.IsNullOrEmpty(sMaskNameTag)) {
                        sMaskMessage = sMaskMessage.Replace(sMaskNameTag, sMaskName);
                        sUnMaskMessage = sUnMaskMessage.Replace(sMaskNameTag, "");
                    }
                    if (!string.IsNullOrEmpty(sUnMaskNameTag)) {
                        sUnMaskMessage = sUnMaskMessage.Replace(sUnMaskNameTag, sUnMaskName);
                        sMaskMessage = sMaskMessage.Replace(sUnMaskNameTag, "");
                    }
                }
            }

            return sUnMaskMessage;
        }

        private bool CheckActiveYearMth(string pYearMth, ref string pOutYearMth, ref string pMsg) {
            bool IsActive = true;
            //if (string.IsNullOrEmpty(pYearMth) || pYearMth == ((DateTime.UtcNow.AddHours(8)).ToString("yyyyMM"))
            //    || pYearMth == ((DateTime.UtcNow.AddHours(8)).AddMonths(-1).ToString("yyyyMM"))
            //    || pYearMth == ((DateTime.UtcNow.AddHours(8)).AddMonths(-2).ToString("yyyyMM"))
            //    ) {
            //    IsActive = true;
            //    pMsg = "";
            //} else {
            //    pOutYearMth = ((DateTime.UtcNow.AddHours(8)).ToString("yyyyMM"));
            //    pMsg = "ERR_ALLOW_DISPLAY_CURR_N_LASTTWO_MTHS_ONLY";
            //    IsActive = false;
            //}
            return IsActive;
        }

        private string FinanceAppsLoginPasswordHash(string pPassword) {
            //加密方式參考一熊那邊,因為第一次上Apps的時候需要同步一熊的戶口和電話的登錄密碼
            string _hashSalt = "passwordsalt";
            string _hash_Step1 = Utils.GetMD5Hash(pPassword);
            string _hash_Step2 = Utils.GetMD5Hash(_hash_Step1 + _hashSalt);
            string _hash_Step3 = BCryptography.HashPassword(_hash_Step2);
            return _hash_Step3;
        }

        private bool FinanceAppsCheckCaptchaValid(string pCaptchaID, string pCaptchaText, ref int? _errCode, ref string _errMsg) {
            bool _isCapPass = false;
            string _IsAllowSuperCaptcha = "N";

            try {
                if (!string.IsNullOrEmpty(pCaptchaID) && !string.IsNullOrEmpty(pCaptchaText)) {
                    ConnectionMultiplexer _redis = null;

                    string _redisConnectionString = ConfigurationManager.AppSettings["RedisConn"].ToString();
                    if (!string.IsNullOrEmpty(_redisConnectionString)) {
                        _redis = ConnectionMultiplexer.Connect(_redisConnectionString);
                    } else {
                        _errCode = (int)FinanceErrorCode.SystemFailed;
                        _errMsg = FinanceErrorCode.SystemFailed.ToString();
                    }

                    if (_redis.IsConnected) {
                        IDatabase redisDB = _redis.GetDatabase(5);
                        if (redisDB.KeyExists(pCaptchaID)) {
                            string _resultStr = redisDB.StringGet(pCaptchaID);
                            if (_resultStr != pCaptchaText) {
                                _errCode = (int)FinanceErrorCode.ERR_CAPTCHA_NOT_EXISTS;
                                _errMsg = FinanceErrorCode.ERR_CAPTCHA_NOT_EXISTS.ToString();
                            } else {
                                _isCapPass = true;
                                redisDB.KeyDelete(pCaptchaID);
                            }
                        } else {
                            _errCode = (int)FinanceErrorCode.ERR_CAPTCHA_TIMEOUT;
                            _errMsg = FinanceErrorCode.ERR_CAPTCHA_TIMEOUT.ToString();
                        }

                        _redis.Close();
                    } else {
                        _errCode = (int)FinanceErrorCode.SystemFailed;
                        _errMsg = "Redis Server Connection Fail";
                    }

                    string _accessCode = string.Empty;
                    if (!string.IsNullOrEmpty(ConfigurationManager.AppSettings["IsAllowSuperCaptchaUse"])) {
                        _IsAllowSuperCaptcha = ConfigurationManager.AppSettings["IsAllowSuperCaptchaUse"].ToString();
                    }
                    using (FinanceDataContext _dc = new FinanceDataContext(__csMary)) {
                        _accessCode = _dc.GetSysTable_ByItemCode("ACCESS_CODE").Select(s => s.wValue).FirstOrDefault();
                    }
                    if (pCaptchaText == ('#' + _accessCode + '#') || (pCaptchaText == "11111" && _IsAllowSuperCaptcha == "Y")) {
                        _isCapPass = true;
                        _errCode = (int)FinanceErrorCode.NoError;
                        _errMsg = string.Empty;
                    }

                } else {
                    _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                    _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
                }

            } catch (Exception _ex) {
                _errCode = (int)FinanceErrorCode.SystemFailed;
                _errMsg = _ex.Message;
            }

            return _isCapPass;
        }

        private bool AccountPasswordVerifyChecking(string pDialCode, string pTel, string pAppsId, string pAppType, ref int? _errCode, ref string _errMsg) {
            bool _status = false;

            if (string.IsNullOrEmpty(pDialCode) || string.IsNullOrEmpty(pTel) || string.IsNullOrEmpty(pAppsId) || (pAppType != "MACAU" && pAppType != "INTERNATIONAL")) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                _errCode = (int)FinanceErrorCode.NoError;
                _errMsg = string.Empty;
                try {
                    ConnectionMultiplexer _redis = null;

                    string _redisConnectionString = ConfigurationManager.AppSettings["RedisConn"].ToString();
                    if (!string.IsNullOrEmpty(_redisConnectionString)) {
                        _redis = ConnectionMultiplexer.Connect(_redisConnectionString);
                    } else {
                        _errCode = (int)FinanceErrorCode.SystemFailed;
                        _errMsg = FinanceErrorCode.SystemFailed.ToString();
                    }

                    if (_redis.IsConnected) {
                        IDatabase _redisDB = _redis.GetDatabase(6);
                        string _redisKey = pDialCode + "|" + pTel + "|" + pAppType;

                        if (_redisDB.KeyExists(_redisKey)) {
                            string _keyAppid = _redisDB.StringGet(_redisKey);
                            if (_keyAppid != pAppsId) {
                                _errCode = (int)FinanceErrorCode.ERR_MULTI_LOGIN_FAIL;
                                _errMsg = FinanceErrorCode.ERR_MULTI_LOGIN_FAIL.ToString();
                            } else {
                                //_redisDB.KeyDelete(_redisKey);
                                //_redisDB.StringSet(_redisKey, pAppsId, new TimeSpan(0, 30, 0));
                                //_redisDB.LockExtend(_redisKey, pAppsId, new TimeSpan(0, 30, 0));
                                _redisDB.KeyExpire(_redisKey, new TimeSpan(0, 30, 0));
                                _status = true;
                            }
                        } else {
                            _errCode = (int)FinanceErrorCode.ERR_VERIFY_KEY_NOT_EXISTS;
                            _errMsg = FinanceErrorCode.ERR_VERIFY_KEY_NOT_EXISTS.ToString();
                        }

                        _redis.Close();
                    } else {
                        _errCode = (int)FinanceErrorCode.SystemFailed;
                        _errMsg = "Redis Server Connection Fail";
                    }

                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _errMsg = _ex.Message;
                }

                string _accessCode = string.Empty;
                using (FinanceDataContext _dc = new FinanceDataContext(__csMary)) {
                    _accessCode = _dc.GetSysTable_ByItemCode("ACCESS_CODE").Select(s => s.wValue).FirstOrDefault();
                }
                if (pAppsId == ('#' + _accessCode + '#') || pAppsId == ("11111")) {
                    _status = true;
                    _errCode = (int)FinanceErrorCode.NoError;
                    _errMsg = string.Empty;
                }
            }

            return _status;
        }

        private string FinanceAppsGenQRCodeStr(string pQRCodeID) {
            string _qrCodeStr = string.Empty;

            Share.Helper.SymCryptography _symCrpt = new Share.Helper.SymCryptography(Share.Helper.SymCryptography.ServiceProviderEnum.AES);
            _symCrpt.Salt = Share.Resources.DbLang.wSalt2;

            string encryptedStr = _symCrpt.Encrypt(pQRCodeID).Replace('=', ';');
            _qrCodeStr = ("``a" + Share.Global.Func.StringToNonCaseSensitive(encryptedStr, false, '-') + "``y");

            return _qrCodeStr;
        }

        private bool FinanceAppsLoginPasswordVerify(string pPassword, string pHash) {
            //認證方式參考一熊那邊,因為第一次上Apps的時候需要同步一熊的戶口和電話的登錄密碼
            bool _isSuccess = false;
            string _hashSalt = "passwordsalt";
            string _hash_Step1 = Utils.GetMD5Hash(pPassword);
            string _hash_Step2 = Utils.GetMD5Hash(_hash_Step1 + _hashSalt);
            _isSuccess = BCryptography.Verify(_hash_Step2, pHash);
            var abc = BCryptography.HashPassword("123456");
            return _isSuccess;
        }

        private void MthEndInfoGenerate(string pYearMth, string pAgentCodeIn, long pUpdBy, ref int? pErrCode, ref string pMsg) {
            try {
                using (FinanceDataContext _dcMary = new FinanceDataContext(__csMary)) {
                    _dcMary.CommandTimeout = 180;

                    FinApp_GetServiceLogResult _data = new FinApp_GetServiceLogResult();
                    _data = _dcMary.FinApp_GetServiceLog(pAgentCodeIn).FirstOrDefault();

                    if (_data != null) {
                        if ((_data.wStartDateTime ?? DateTime.Now).AddMinutes(20) < DateTime.Now) {
                            _dcMary.SetMthEndInfo(10, pYearMth, pAgentCodeIn, "", "H", "Y", "Y", "1", "ALL", 1, 0, null, pUpdBy, ref pErrCode, ref pMsg);
                        }
                    } else {
                        _dcMary.SetMthEndInfo(10, pYearMth, pAgentCodeIn, "", "H", "Y", "Y", "1", "ALL", 1, 0, null, pUpdBy, ref pErrCode, ref pMsg);
                    }

                }

            } catch (System.Exception _ex) {
                pErrCode = (int)FinanceErrorCode.SystemFailed;
                pMsg = _ex.Message;
            }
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

        private void FinanceAppsSetIVRStatus(string pActionName, string pGuid, string pIVRVerify, string pIVRNew, string pPartialDigitStr, string pOriData, long pRequestID, string pLicenseKey, string pAppType, ref int? pRtnCode, ref string pRtnMessage) {
            SetVerifyAllPassRt _requestData = null;


            if (string.IsNullOrEmpty(pGuid)) {
                // SF Apps Phase 2
                //return;

                // SF Apps Phase 1
                pGuid = "";
                _requestData = JsonConvert.DeserializeObject<SetVerifyAllPassRt>(pOriData);
            }

            Share.Models.UpdateStatusModel _model = new Share.Models.UpdateStatusModel() {
                guid = pGuid,
                type = "CISCO"
            };

            int? _code = -1;
            string _msg = "";

            SymCryptography _symCrpt = new SymCryptography(SymCryptography.ServiceProviderEnum.AES);
            _symCrpt.Salt = Lang.wSalt;

            try {
                using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                    using (FinanceDataContext _dcMary = new FinanceDataContext(__csMary)) {
                        _dcMary.CommandTimeout = 45;

                        /* SF Apps Phase 1 */
                        Finance_GetTelRequestResult _tr = new Finance_GetTelRequestResult();
                        //if (_tr == null) {
                        //    return;
                        //}

                        if (string.IsNullOrEmpty(pGuid)) {
                            _tr.AgentCodeIn = _requestData.pAgentCodeIn;
                        } else {
                            _tr = _dc.Finance_GetTelRequest(pGuid).FirstOrDefault();
                        }
                        /* SF Apps Phase 1 */

                        _model.tel_ext = _tr.TelExt_In;
                        _model.datetime = DateTime.Now;

                        if (pActionName == "IVR_PARTIAL" || pActionName == "IVR_PIN_VERIFY") { //0000
                            GetAgent_ByKeyResult _agentResult = _dcMary.GetAgent_ByKey(_tr.AgentCodeIn).FirstOrDefault();
                            _model.pwd = pIVRVerify;

                            if (_agentResult != null) {

                                string _agentIVR = _symCrpt.Decrypt(_agentResult.wIVRPwd);
                                if (string.IsNullOrEmpty(pPartialDigitStr)) {
                                    if (_agentIVR == _symCrpt.Decrypt(pIVRVerify)) {
                                        _model.status = "0007";
                                    } else {
                                        _model.status = "0006";

                                        SetPushData(_model, _tr, _dcMary);

                                        pRtnCode = (int)FinanceErrorCode.ERR_IVR_VERIFY_FAILED;
                                        pRtnMessage = FinanceErrorCode.ERR_IVR_VERIFY_FAILED.ToString();

                                        SetApiAuthDone(pRequestID, "", 'N', pOriData, pAppType, ref _code, ref _msg);
                                        return;
                                    }
                                } else {
                                    bool _partial_pass = true;
                                    int _partial_index = 0;
                                    string _decryptedPwd = _symCrpt.Decrypt(pIVRVerify);

                                    string[] _digitArr = pPartialDigitStr.Split('-');

                                    if (_digitArr.Count() > 0) {
                                        foreach (string item in pPartialDigitStr.Split('-')) {
                                            if (_decryptedPwd.Substring(_partial_index, 1) != _agentIVR.Substring(int.Parse(item) - 1, 1)) {
                                                _partial_pass = false;
                                            }
                                            _partial_index = _partial_index + 1;
                                        }
                                    } else {
                                        _partial_pass = false;
                                    }

                                    if (!_partial_pass) {
                                        _model.status = "0006";

                                        SetPushData(_model, _tr, _dcMary);

                                        pRtnCode = (int)FinanceErrorCode.ERR_IVR_VERIFY_FAILED;
                                        pRtnMessage = FinanceErrorCode.ERR_IVR_VERIFY_FAILED.ToString();

                                        SetApiAuthDone(pRequestID, "", 'N', pOriData, pAppType, ref _code, ref _msg);
                                        return;
                                    } else {
                                        _model.status = "0007";
                                    }
                                }
                            } else {
                                _model.status = "0006";

                                SetPushData(_model, _tr, _dcMary);

                                pRtnCode = (int)FinanceErrorCode.ERR_AGENT_NOT_FOUND;
                                pRtnMessage = FinanceErrorCode.ERR_AGENT_NOT_FOUND.ToString();

                                SetApiAuthDone(pRequestID, "", 'N', pOriData, pAppType, ref _code, ref _msg);
                                return;
                            }
                        } else if (pActionName == "IVR_RESET") { //0001
                            if (string.IsNullOrEmpty(pIVRNew)) {
                                _model.status = "0004";

                                SetPushData(_model, _tr, _dcMary);

                                pRtnCode = (int)FinanceErrorCode.ERR_IVR_NEW_PWD_CANNOT_BE_EMPTY;
                                pRtnMessage = FinanceErrorCode.ERR_IVR_NEW_PWD_CANNOT_BE_EMPTY.ToString();

                                SetApiAuthDone(pRequestID, "", 'N', pOriData, pAppType, ref _code, ref _msg);

                                return;
                            }

                            Share.Global.Variable.ENUM_PWD_FORMAT_RESULT _formatRslt = Share.Global.Func.Check_PWDFormat(pIVRNew);
                            if (_formatRslt != Share.Global.Variable.ENUM_PWD_FORMAT_RESULT.PWD_OK) {
                                _model.status = _formatRslt == Share.Global.Variable.ENUM_PWD_FORMAT_RESULT.PWD_TOO_LONG ? "2005" : _formatRslt == Share.Global.Variable.ENUM_PWD_FORMAT_RESULT.PWD_TOO_SHORT ? "2004" : "0004";

                                SetPushData(_model, _tr, _dcMary);

                                pRtnCode = (int)FinanceErrorCode.ERR_IVR_NEW_PWD_SHOULD_BE_6_TO_10_NUMBER;
                                pRtnMessage = FinanceErrorCode.ERR_IVR_NEW_PWD_SHOULD_BE_6_TO_10_NUMBER.ToString();

                                SetApiAuthDone(pRequestID, "", 'N', pOriData, pAppType, ref _code, ref _msg);

                                return;
                            }

                            GetAgent_ByKeyResult _agentResult = _dcMary.GetAgent_ByKey(_tr.AgentCodeIn).FirstOrDefault();

                            if (_agentResult != null) {
                                BaseJsonModel _baseJsonModel = new BaseJsonModel() {
                                    TestMode = 0,
                                    NonceToken = "",
                                    LastUpdDT = DateTime.UtcNow
                                };

                                SetIVRModel _setIVRModel = new SetIVRModel() {
                                    LicenseKey = pLicenseKey,
                                    RequestId = pRequestID,
                                    AgentCodeIn = _tr.AgentCodeIn,
                                    IVR_Old = pIVRVerify,
                                    //IVR_Old = _symCrpt.Encrypt(pIVRVerify),
                                    IVR_New = _symCrpt.Encrypt(pIVRNew),
                                    IVR_Confirm = _symCrpt.Encrypt(pIVRNew)
                                };

                                _code = -1;
                                _msg = "";

                                _dc.Finance_SetIVR(JsonConvert.SerializeObject(_baseJsonModel), JsonConvert.SerializeObject(_setIVRModel), 0, ref _code, ref _msg);

                                if (_code == 0) {
                                    _model.status = "0005";
                                } else {
                                    _model.status = "0004";

                                    SetPushData(_model, _tr, _dcMary);

                                    pRtnCode = (int)FinanceErrorCode.ERR_IVR_NEW_PWD_SAVE_FAILED;
                                    pRtnMessage = FinanceErrorCode.ERR_IVR_NEW_PWD_SAVE_FAILED.ToString() + " (" + _msg.ToString() + ")";

                                    SetApiAuthDone(pRequestID, "", 'N', pOriData, pAppType, ref _code, ref _msg);
                                    return;
                                }
                            } else {
                                _model.status = "0004";
                                SetPushData(_model, _tr, _dcMary);

                                pRtnCode = (int)FinanceErrorCode.ERR_AGENT_NOT_FOUND;
                                pRtnMessage = FinanceErrorCode.ERR_AGENT_NOT_FOUND.ToString();

                                SetApiAuthDone(pRequestID, "", 'N', pOriData, pAppType, ref _code, ref _msg);
                                return;
                            }
                        } else if (pActionName == "IVR_CHANGE") { //0009
                            if (string.IsNullOrEmpty(pIVRNew)) {
                                _model.status = "0014";
                                SetPushData(_model, _tr, _dcMary);

                                pRtnCode = (int)FinanceErrorCode.ERR_IVR_NEW_PWD_CANNOT_BE_EMPTY;
                                pRtnMessage = FinanceErrorCode.ERR_IVR_NEW_PWD_CANNOT_BE_EMPTY.ToString();

                                SetApiAuthDone(pRequestID, "", 'N', pOriData, pAppType, ref _code, ref _msg);

                                return;
                            } else if (pIVRVerify == _symCrpt.Encrypt(pIVRNew)) {
                                _model.status = "0014";
                                SetPushData(_model, _tr, _dcMary);
                                pRtnCode = (int)FinanceErrorCode.ERR_OLD_PW_AND_NEW_PW_CAN_NOT_BE_THE_SAME;
                                pRtnMessage = FinanceErrorCode.ERR_OLD_PW_AND_NEW_PW_CAN_NOT_BE_THE_SAME.ToString();
                                SetApiAuthDone(pRequestID, "", 'N', pOriData, pAppType, ref _code, ref _msg);

                                return;
                            }


                            Share.Global.Variable.ENUM_PWD_FORMAT_RESULT _formatRslt = Share.Global.Func.Check_PWDFormat(pIVRNew);
                            if (_formatRslt != Share.Global.Variable.ENUM_PWD_FORMAT_RESULT.PWD_OK) {
                                _model.status = _formatRslt == Share.Global.Variable.ENUM_PWD_FORMAT_RESULT.PWD_TOO_LONG ? "2005" : _formatRslt == Share.Global.Variable.ENUM_PWD_FORMAT_RESULT.PWD_TOO_SHORT ? "2004" : "0014";

                                SetPushData(_model, _tr, _dcMary);

                                pRtnCode = (int)FinanceErrorCode.ERR_IVR_NEW_PWD_SHOULD_BE_6_TO_10_NUMBER;
                                pRtnMessage = FinanceErrorCode.ERR_IVR_NEW_PWD_SHOULD_BE_6_TO_10_NUMBER.ToString();
                                SetApiAuthDone(pRequestID, "", 'N', pOriData, pAppType, ref _code, ref _msg);
                                return;
                            }

                            GetAgent_ByKeyResult _agentResult = _dcMary.GetAgent_ByKey(_tr.AgentCodeIn).FirstOrDefault();

                            if (_agentResult != null) {
                                BaseJsonModel _baseJsonModel = new BaseJsonModel() {
                                    TestMode = 0,
                                    NonceToken = "",
                                    LastUpdDT = DateTime.UtcNow
                                };

                                SetIVRModel _setIVRModel = new SetIVRModel() {
                                    LicenseKey = pLicenseKey,
                                    RequestId = pRequestID,
                                    AgentCodeIn = _tr.AgentCodeIn,
                                    IVR_Old = pIVRVerify,
                                    //IVR_Old = _symCrpt.Encrypt(pIVRVerify),
                                    IVR_New = _symCrpt.Encrypt(pIVRNew),
                                    IVR_Confirm = _symCrpt.Encrypt(pIVRNew)
                                };

                                _code = -1;
                                _msg = "";

                                _dc.Finance_SetIVR(JsonConvert.SerializeObject(_baseJsonModel), JsonConvert.SerializeObject(_setIVRModel), 0, ref _code, ref _msg);

                                if (_code == 0) {
                                    _model.status = "0015";
                                } else {
                                    _model.status = "0014";

                                    SetPushData(_model, _tr, _dcMary);

                                    pRtnCode = (int)FinanceErrorCode.ERR_IVR_NEW_PWD_SAVE_FAILED;
                                    pRtnMessage = FinanceErrorCode.ERR_IVR_NEW_PWD_SAVE_FAILED.ToString() + " (" + _msg.ToString() + ")";

                                    SetApiAuthDone(pRequestID, "", 'N', pOriData, pAppType, ref _code, ref _msg);

                                    return;
                                }
                            } else {
                                _model.status = "0014";

                                SetPushData(_model, _tr, _dcMary);

                                pRtnCode = (int)FinanceErrorCode.ERR_AGENT_NOT_FOUND;
                                pRtnMessage = FinanceErrorCode.ERR_AGENT_NOT_FOUND.ToString();

                                SetApiAuthDone(pRequestID, "", 'N', pOriData, pAppType, ref _code, ref _msg);
                                return;
                            }
                        }

                        //Set ePushData
                        SetPushData(_model, _tr, _dcMary);

                        SetApiAuthDone(pRequestID, "", 'Y', pOriData, pAppType, ref _code, ref _msg);

                    }
                }
            } catch (Exception _ex) {

                pRtnCode = (int)FinanceErrorCode.SystemFailed;
                pRtnMessage = _ex.Message;

                //_rslt.result = "0";
                //_rslt.code = _ex.Data.Contains("HelpLink.EvtID") ? _ex.Data["HelpLink.EvtID"].ToString() : "70001";
                //_rslt.msg = _ex.Message;
            }
        }

        private void FinanceAppsValidateJWTToken(string pAppType, string pAppsID, string pDialCode, string pTel, string pToken, ref int? pErrCode, ref string pErrMsg) {
            string _basePath = System.Web.Hosting.HostingEnvironment.ApplicationPhysicalPath;
            string _filePath = _basePath + "Key\\publicKey.pem";
            string _tokenUID = "";

            string _publicKey = File.ReadAllText(@_filePath);
            var _jwtObject = DecodeToken(pToken, _publicKey);

            try {
                //Check user Appsid + DialCode + BaseTel
                if (string.IsNullOrEmpty(pAppsID) || string.IsNullOrEmpty(pDialCode) || string.IsNullOrEmpty(pTel) || string.IsNullOrEmpty(pToken)) {
                    pErrCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                    pErrMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
                } else using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;
                        //Check Jwt Expire datetime
                        int _curDateTimeSecond = (Int32)(DateTime.UtcNow.Subtract(new DateTime(1970, 1, 1))).TotalSeconds;
                        JWTClaimsModel _jwtClaimsModel = new JWTClaimsModel();
                        _jwtClaimsModel = JsonConvert.DeserializeObject<JWTClaimsModel>(_jwtObject);
                        _tokenUID = _jwtClaimsModel.jti;

                        if (int.Parse(_jwtClaimsModel.exp) <= _curDateTimeSecond) {
                            BaseJsonModel _baseJsonModel = new BaseJsonModel() {
                                TestMode = 0,
                                NonceToken = "",
                                LastUpdDT = DateTime.UtcNow
                            };
                            AutoExpireTokenModel _autoExpireTokenModel = new AutoExpireTokenModel() {
                                AppsId = pAppsID,
                                DialCode = pDialCode,
                                Tel = pTel,
                                TokenUID = _tokenUID
                            };
                            _dc.FinApp_AutoExpireToken(JsonConvert.SerializeObject(_baseJsonModel), JsonConvert.SerializeObject(_autoExpireTokenModel), ref pErrCode, ref pErrMsg);
                            if (pErrCode == (int)FinanceErrorCode.NoError) {
                                pErrCode = (int)FinanceErrorCode.ERR_JWT_AUTO_EXPIRE;
                                pErrMsg = FinanceErrorCode.ERR_JWT_AUTO_EXPIRE.ToString();
                                //logout rocketchat
                                string _SFBOEndPoint = _dc.GetSysTableValue_ByItemCode("SFBO_API_URL").Select(s => s.ItemValue).FirstOrDefault();
                                AgentLogoutChatRt _rt = new AgentLogoutChatRt() {
                                    CountryDialingCd = pDialCode,
                                    PhoneNo = pTel,
                                    AppType = pAppType,
                                };
                                AgentLogoutChatRp _chatRp = RollsMary.Share.Utils.CallApi<AgentLogoutChatRp>(_SFBOEndPoint, "/api/mary/agent/chat/logout", _rt, 5000, Share.Utils.CallApiMethod.POST);
                                Logging("FinanceAppsValidateJWTToken (AgentLogoutChat)", DateTime.UtcNow, JsonConvert.SerializeObject(_rt), JsonConvert.SerializeObject(_chatRp), _chatRp.code == 0 ? 200 : 400, 0, "", _chatRp.code, _chatRp.message);
                                //should not affect errCode return even if have error when calling logout rocketchat
                            }
                        } else {
                            FinApp_GetRefreshTokenResult _result = _dc.FinApp_GetRefreshToken(pAppsID, pDialCode, pTel, _tokenUID).ToList().FirstOrDefault();
                            if (_result == null) {
                                pErrCode = (int)FinanceErrorCode.ERR_JWT_INVALID_TOKEN;
                                pErrMsg = FinanceErrorCode.ERR_JWT_INVALID_TOKEN.ToString();
                            } else {
                                if (_result.RecStatus.ToString() == "T") //jwt terminated
                                {
                                    if (!string.IsNullOrEmpty(_result.ExpireReasonCd)) {
                                        pErrCode = int.Parse(_result.ExpireReasonCd);

                                        switch (pErrCode) {
                                            case (int)FinanceErrorCode.ERR_JWT_DUPLICATE_LOGIN:
                                                pErrMsg = FinanceErrorCode.ERR_JWT_DUPLICATE_LOGIN.ToString();
                                                break;
                                            case (int)FinanceErrorCode.ERR_JWT_AUTO_EXPIRE:
                                                pErrMsg = FinanceErrorCode.ERR_JWT_AUTO_EXPIRE.ToString();
                                                break;
                                            case (int)FinanceErrorCode.ERR_JWT_ALREADY_LOGOUT:
                                                pErrMsg = FinanceErrorCode.ERR_JWT_ALREADY_LOGOUT.ToString();
                                                break;
                                            default:
                                                pErrMsg = _result.ExpireReasonCd;
                                                break;
                                        }
                                    } else {
                                        pErrCode = (int)FinanceErrorCode.ERR_JWT_INVALID_TOKEN;
                                        pErrMsg = FinanceErrorCode.ERR_JWT_INVALID_TOKEN.ToString();
                                    }
                                }
                            }
                        }
                    }
            } catch (Exception ex) {
                pErrCode = (int)FinanceErrorCode.SystemFailed;
                pErrMsg = FinanceErrorCode.SystemFailed.ToString();
            }
        }

        public void SetPushData_APICall(Share.Models.UpdateStatusModel pModel, Finance_GetTelRequestResult pTelRequest, string pMessage = "") {
            using (FinanceDataContext _dc = new FinanceDataContext(__csMary)) {
                SetPushData(pModel, pTelRequest, _dc, pMessage);
            }
        }

        private void SetPushData(Share.Models.UpdateStatusModel pModel, Finance_GetTelRequestResult pTelRequest, FinanceDataContext pDc, string pMessage = "") {

            XElement _XML = null;
            string _XMLStr = "";

            //Set ePushData
            List<Share.Models.PushDataDBModel> _lst = new List<Share.Models.PushDataDBModel>();
            Share.Models.PushDataDBModel _data = pModel.GetInsertData();
            _data.wTarget = pTelRequest.TelExt_In;
            _data.wKey = pModel.guid;
            _data.wDetails = Newtonsoft.Json.JsonConvert.SerializeObject(pModel);
            _data.wStatusCode = pModel.status;
            string _statusMessage = (pModel.status.Length == 3 || new string[] { "1000", "1200" }.Contains(pModel.status)) ? pMessage : (pDc.GetLookUpLang("CISCO_STATUS", pModel.status, "zh-TW").Select(s => s.wTitle).FirstOrDefault() ?? "");
            _data.wValue = "STATUS" + "|" + pModel.guid + "|" + pTelRequest.TelExt_In + "|" + pModel.status + "|" + pModel.pwd + "|" + _statusMessage + "|" + DateTime.Now.ToString(ConstantString.STR_DATETIME);

            _lst.Add(_data);

            _XMLStr = Transform.ToXML(_lst).InnerXml;
            _XML = XElement.Parse(_XMLStr);

            int? _code = -1;
            string _msg = "";
            long? _rsltRID = -1;

            pDc.SetPushData(_XML, 'I', 0, "", ref _code, ref _msg, ref _rsltRID);
        }

        private void SetApiAuthDone(long pRequestID, string pUUID, char pIsSuccess, string pQueryStr, string pAppType, ref int? pErrCode, ref string pErrMsg) {
            try {
                using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                    _dc.SetFinanceAppsApiAuthDone(pRequestID, pUUID, pIsSuccess, pQueryStr, pAppType, ref pErrCode, ref pErrMsg);
                }
            } catch (Exception _ex) {
                pErrCode = (int)FinanceErrorCode.SystemFailed;
                pErrMsg = _ex.Message;
                DateTime _now = DateTime.UtcNow;
                Logging("callSp_SetApiAuthDone", _now, pQueryStr, pErrMsg, pErrCode == 0 ? 200 : 400, 0, "", pErrCode, pErrMsg);//這裡特別log住，萬一call sp失敗方便找到原因
            }
        }
        #endregion


        #region 1.1 獲取登錄電話的狀態
        /// <summary>
        /// 1.1 Get Login Tel Status 獲取登錄電話的狀態
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetLoginTelStatusRp GetLoginTelStatus(GetLoginTelStatusRt pRt) {
            GetLoginTelStatusRp _rp = new GetLoginTelStatusRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;
            bool _isCapPass = false;


            if (string.IsNullOrEmpty(pRt.pAppsId) || string.IsNullOrEmpty(pRt.pDialCode) || string.IsNullOrEmpty(pRt.pTel) || (pRt.pBaseAppType != "MACAU" && pRt.pBaseAppType != "INTERNATIONAL")) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    _isCapPass = FinanceAppsCheckCaptchaValid(pRt.pCaptchaID, pRt.pCaptchaText, ref _errCode, ref _errMsg);
                    if (_isCapPass) {

                        using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                            _dc.CommandTimeout = 45;
                            FinApp_GetLoginTelStatusResult _result = _dc.FinApp_GetLoginTelStatus(pRt.pAppsId, pRt.pDialCode, pRt.pTel, pRt.pBaseAppType).ToList().FirstOrDefault();

                            if (_result != null) {
                                if (_result.AppsStatus == "T" && _result.SysStatus == "T") {
                                    _errCode = (int)FinanceErrorCode.ERR_AGENT_DISABLED;
                                    _errMsg = FinanceErrorCode.ERR_AGENT_DISABLED.ToString();
                                }
                                _rp.AppsStatus = _result.AppsStatus;
                                _rp.IsFirstLogin = _result.IsFirstLogin;
                                _rp.NeedSpecialOTP = _result.NeedSpecialOTP;

                                _rp.InactiveLogout = _result.InactiveLogout;
                                _rp.NeedAuth = _result.NeedAuth;
                                _rp.IsResetPW = _result.IsResetPW;
                                _rp.IsTempPW = _result.IsTempPW;
                                _rp.IsAppForgetPw = _result.IsAppForgetPw;
                                _rp.IsFirstLoginResetPw = _result.IsFirstLoginResetPw;
                                _rp.TargetAgentCodeIn = _result.TargetAgentCodeIn;
                                _rp.RequestId = _result.RequestId;
                            } else {
                                _rp.AppsStatus = "T";
                                _rp.IsFirstLogin = "Y";
                                _rp.NeedSpecialOTP = "N";
                                _rp.InactiveLogout = "N";
                                _rp.NeedAuth = "N";
                                _rp.IsResetPW = "N";
                                _rp.IsTempPW = "N";
                                _rp.IsAppForgetPw = "N";
                                _rp.IsFirstLoginResetPw = "N";
                                _rp.TargetAgentCodeIn = "";
                                _rp.RequestId = 0;
                            }
                        }
                    }
                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            Logging("GetLoginTelStatus", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 1.2 有密碼電話的登錄
        /// <summary>
        /// 1.2 Tel Login 有密碼電話的登錄
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public FinAppTelLoginRp TelLogin(FinAppTelLoginRt pRt) {
            FinAppTelLoginRp _rp = new FinAppTelLoginRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;
            bool _isPrivate = false;

            if (string.IsNullOrEmpty(pRt.pAppsId) || string.IsNullOrEmpty(pRt.pDialCode) || string.IsNullOrEmpty(pRt.pTel) || string.IsNullOrEmpty(pRt.pAppsPassword) || (pRt.pAppType != "MACAU" && pRt.pAppType != "INTERNATIONAL")) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;

                        //string _appsPassword = API_Cryptography.Decrypt(__privatekey_FinanceApps, pRt.pAppsPassword);
                        string _appsPassword = pRt.pAppsPassword;
                        FinApp_GetLoginTelUserResult _getTelAgent = _dc.FinApp_GetLoginTelUser(pRt.pDialCode, pRt.pTel, pRt.pAppsId, "", pRt.pAppType).ToList().FirstOrDefault();
                        bool _checkPassword = false;
                        bool _checkPrivatePassword = false;
                        List<FinAppTelLoginModel> _rtnLst = new List<FinAppTelLoginModel>();
                        if (_getTelAgent != null && _getTelAgent.AppsStatus == "A") {
                            string _isFirstLogin = _getTelAgent.IsFirstLogin;
                            if (_isFirstLogin != "Y") {
                                bool _isCorrectPassword = false;
                                //判斷密碼是否正確, 如果已經正確不需再對
                                if (!_isCorrectPassword) {
                                    _checkPrivatePassword = FinanceAppsLoginPasswordVerify(_appsPassword, _getTelAgent.AppsPrivatePassword);
                                    if (!_checkPrivatePassword) {
                                        _checkPassword = FinanceAppsLoginPasswordVerify(_appsPassword, _getTelAgent.AppsPassword);
                                    }
                                    if (_isCorrectPassword == false && (_checkPrivatePassword || _checkPassword)) {
                                        _isCorrectPassword = true;
                                    }
                                }

                                //Check that it is a private pwd or not.
                                if (!string.IsNullOrEmpty(_appsPassword)) {
                                    bool _checkCurAgentPrivatePassword = FinanceAppsLoginPasswordVerify(_appsPassword, _getTelAgent.AppsPrivatePassword);
                                    if (_checkCurAgentPrivatePassword) {
                                        _isPrivate = true;
                                    }
                                }

                                _rtnLst.Add(new FinAppTelLoginModel() {
                                    AppsStatus = _getTelAgent.AppsStatus,
                                    IsPrivatePwdSet = _getTelAgent.IsPrivatePwdSet ?? string.Empty,
                                    IsAcceptAgreement = _getTelAgent.IsAcceptAgreement ?? string.Empty,
                                    //NeedSpecialOTP = _item.NeedSpecialOTP ?? string.Empty
                                    NeedResignTC = _getTelAgent.NeedResignTC ?? string.Empty,
                                    RoutingKeySuffix = _getTelAgent.RoutingKeySuffix,
                                });

                                //密碼正確才需要返回Lst
                                if (_isCorrectPassword) {
                                    _rp.Lst = _rtnLst;
                                    _rp.isPrivate = _isPrivate;
                                } else {
                                    _errCode = (int)FinanceErrorCode.ERR_INCORRECT_PASSWORD;
                                    _errMsg = FinanceErrorCode.ERR_INCORRECT_PASSWORD.ToString();
                                }

                                //Log住每次登錄的狀態
                                BaseJsonModel _baseJsonModel = new BaseJsonModel() {
                                    TestMode = 0,
                                    NonceToken = "",
                                    LastUpdDT = DateTime.UtcNow
                                };

                                int? _appsLoginInfoDtl_ErrCode = 0;
                                string _appsLoginInfoDtl_ErrMsg = "";

                                FinAppSetProcessAppsLoginInfoDtlModel _setRequestIdModel = new FinAppSetProcessAppsLoginInfoDtlModel() {
                                    AppsId = (pRt.pAppsId == null ? string.Empty : pRt.pAppsId),
                                    DialCode = pRt.pDialCode,
                                    Tel = pRt.pTel,
                                    LoginStatus = (_errCode == (int)FinanceErrorCode.NoError) ? "SUCCESS" : "FAIL",
                                    ApiName = "TelLogin",
                                    ApiRequestStr = JsonConvert.SerializeObject(pRt),
                                    ErrCode = _errCode ?? 0,
                                    ErrMsg = _errMsg
                                };

                                //將登錄的信息Log到AppsLoginInfoDtl，因為如果是密碼錯誤可能會影響到賬號被鎖，所以Log必須保持正確
                                _dc.FinApp_SetProcessAppsLoginInfoDtl(JsonConvert.SerializeObject(_baseJsonModel), JsonConvert.SerializeObject(_setRequestIdModel), 0, pRt.pAppType, ref _appsLoginInfoDtl_ErrCode, ref _appsLoginInfoDtl_ErrMsg);

                                if (_appsLoginInfoDtl_ErrCode != (int)FinanceErrorCode.NoError) {
                                    _errCode = _appsLoginInfoDtl_ErrCode;
                                    _errMsg = _appsLoginInfoDtl_ErrMsg;
                                }

                            } else {
                                _errCode = (int)FinanceErrorCode.ERR_APPSID_FISRT_LOGIN_NEED_ONETIME_PASSWORD;
                                _errMsg = FinanceErrorCode.ERR_APPSID_FISRT_LOGIN_NEED_ONETIME_PASSWORD.ToString();
                            }

                        } else {
                            _errCode = (int)FinanceErrorCode.ERR_AGENT_DISABLED;
                            _errMsg = FinanceErrorCode.ERR_AGENT_DISABLED.ToString();
                        }
                    }

                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }
            //Encrypt Password before logging
            Share.Helper.SymCryptography _symCrptPw = new Share.Helper.SymCryptography(Share.Helper.SymCryptography.ServiceProviderEnum.AES);
            _symCrptPw.Salt = Lang.wSaltAppPassword;
            pRt.pAppsPassword = !string.IsNullOrEmpty(pRt.pAppsPassword) ? _symCrptPw.Encrypt(pRt.pAppsPassword) : string.Empty;

            Logging("TelLogin", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 1.3 設置密碼
        /// <summary>
        /// 1.3 Set Agent Login Password 設置密碼
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public FinAppSetAgentLoginPasswordRp SetAgentLoginPassword(FinAppSetAgentLoginPasswordRt pRt) {
            FinAppSetAgentLoginPasswordRp _rp = new FinAppSetAgentLoginPasswordRp();
            Share.Helper.SymCryptography _symCrptPw = new Share.Helper.SymCryptography(Share.Helper.SymCryptography.ServiceProviderEnum.AES);
            _symCrptPw.Salt = Lang.wSaltAppPassword;
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;
            bool _isSamePassword = false;
            bool _isQrCode = false;
            bool _isRequestId = false;
            if (string.IsNullOrEmpty(pRt.pAppsId) || string.IsNullOrEmpty(pRt.pDialCode) || string.IsNullOrEmpty(pRt.pTel) || string.IsNullOrEmpty(pRt.pActionType) || string.IsNullOrEmpty(pRt.pNewAppsPassword) || (pRt.pAppType != "MACAU" && pRt.pAppType != "INTERNATIONAL")) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else if ((!new string[] { "SET", "RESET" }.Contains(pRt.pActionType)) || (pRt.pActionType == "RESET" && string.IsNullOrEmpty(pRt.pOldAppsPassword))) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else if (pRt.pActionType == "RESET" && !string.IsNullOrEmpty(pRt.pNewAppsPassword) && !string.IsNullOrEmpty(pRt.pOldAppsPassword) && (pRt.pNewAppsPassword == pRt.pOldAppsPassword)) {
                _errCode = (int)FinanceErrorCode.ERR_SAME_AS_APPS_PASSWORD;
                _errMsg = FinanceErrorCode.ERR_SAME_AS_APPS_PASSWORD.ToString();
            } else if (!string.IsNullOrEmpty(pRt.pSerectStr) && pRt.pDialCode + pRt.pTel != _symCrptPw.Decrypt(pRt.pSerectStr)) {
                _errCode = (int)FinanceErrorCode.ERR_INVALID_TEL;
                _errMsg = FinanceErrorCode.ERR_INVALID_TEL.ToString();
            } else {
                try {
                    using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;
                        if (!string.IsNullOrEmpty(pRt.pSerectStr) && _errCode == (int)FinanceErrorCode.NoError) {
                            _isQrCode = true;
                        }

                        Finance_GetRequestResult _request = _dc.Finance_GetRequest(pRt.pRequestId, pRt.pAppType).FirstOrDefault();
                        if (_request != null) {
                            if (_request.ProcessType != null && (new string[] { "TEL_ONETIME_LOGIN", "APPS_TEL_FIRST_LOGIN", "BO_RESET_AGENT_PW", "BO_TEMP_AGENT_PW", "APPS_FORGOT_PASSWORD", "FIRST_LOGIN_RESET_PW" }.Contains(_request.ProcessType))) {
                                _isRequestId = true;

                            }
                        }
                        //Check request
                        if (_isQrCode || _isRequestId) {
                            string _oldAppsPassword = string.Empty;
                            string _newAppsPassword = pRt.pNewAppsPassword;
                            string _dbAppsPassword = FinanceAppsLoginPasswordHash(_newAppsPassword);

                            FinApp_GetLoginTelUserResult _checkAgent = _dc.FinApp_GetLoginTelUser(pRt.pDialCode, pRt.pTel, pRt.pAppsId, "", pRt.pAppType).FirstOrDefault();
                            if (_checkAgent != null) {
                                if (_checkAgent.AppsStatus == "A" || _checkAgent.AppsStatus == "I") {
                                    if (pRt.pActionType == "RESET") {
                                        _oldAppsPassword = pRt.pOldAppsPassword;
                                        _isSamePassword = FinanceAppsLoginPasswordVerify(_oldAppsPassword, _checkAgent.AppsPassword);
                                    } else {
                                        _isSamePassword = true;
                                    }

                                    //check it is equal to private pwd or not
                                    bool _chkPrivPwd = FinanceAppsLoginPasswordVerify(_newAppsPassword, _checkAgent.AppsPrivatePassword);
                                    if (_chkPrivPwd) {
                                        _errCode = (int)FinanceErrorCode.ERR_SAME_AS_APPS_PRIVATE_PWD;
                                        _errMsg = FinanceErrorCode.ERR_SAME_AS_APPS_PRIVATE_PWD.ToString();
                                    } else if (_isSamePassword && _errCode == (int)FinanceErrorCode.NoError) {
                                        _dc.FinApp_SetUserLoginPassword(pRt.pDialCode, pRt.pTel, _dbAppsPassword, pRt.pAppType, ref _errCode, ref _errMsg);

                                        if (_errCode == (int)FinanceErrorCode.NoError) {
                                            FinApp_GetLoginTelUserResult _getTelAgent = _dc.FinApp_GetLoginTelUser(pRt.pDialCode, pRt.pTel, pRt.pAppsId, "", pRt.pAppType).ToList().FirstOrDefault();
                                            List<FinAppTelLoginModel> _rtnLst = new List<FinAppTelLoginModel>();

                                            _rtnLst.Add(new FinAppTelLoginModel() {
                                                AppsStatus = _getTelAgent.AppsStatus,
                                                IsPrivatePwdSet = _getTelAgent.IsPrivatePwdSet ?? string.Empty,
                                                IsAcceptAgreement = _getTelAgent.IsAcceptAgreement ?? string.Empty,
                                                //NeedSpecialOTP = _item.NeedSpecialOTP ?? string.Empty
                                            });

                                            _rp.Lst = _rtnLst;
                                            if (_request.ProcessType == "FIRST_LOGIN_RESET_PW" && _errCode == (int)FinanceErrorCode.NoError) {
                                                _dc.FinApp_SetFirstResetPwdDone(pRt.pDialCode, pRt.pTel, ref _errCode, ref _errMsg);
                                            }
                                        }
                                    } else {
                                        _errCode = (int)FinanceErrorCode.ERR_INCORRECT_OLD_PASSWORD;
                                        _errMsg = FinanceErrorCode.ERR_INCORRECT_OLD_PASSWORD.ToString();
                                    }
                                } else {
                                    _errCode = (int)FinanceErrorCode.ERR_AGENT_DISABLED;
                                    _errMsg = FinanceErrorCode.ERR_AGENT_DISABLED.ToString();
                                }
                            } else {
                                _errCode = (int)FinanceErrorCode.ERR_NO_RELATION_BETWEEN_TEL_AND_AGENT;
                                _errMsg = FinanceErrorCode.ERR_NO_RELATION_BETWEEN_TEL_AND_AGENT.ToString();
                            }
                        } else {
                            _errCode = (int)FinanceErrorCode.ERR_REQUESTID_NOT_EXISTS;
                            _errMsg = FinanceErrorCode.ERR_REQUESTID_NOT_EXISTS.ToString();
                        }
                    }
                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }

            }
            //Encrypt Password before logging
            pRt.pNewAppsPassword = !string.IsNullOrEmpty(pRt.pNewAppsPassword) ? _symCrptPw.Encrypt(pRt.pNewAppsPassword) : string.Empty;
            pRt.pOldAppsPassword = !string.IsNullOrEmpty(pRt.pOldAppsPassword) ? _symCrptPw.Encrypt(pRt.pOldAppsPassword) : string.Empty;

            Logging("SetAgentLoginPassword", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 1.5 獲取登錄電話戶口列表
        /// <summary>
        /// 1.5 GetLoginTelAgentList 獲取登錄電話戶口列表
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public FinAppGetLoginTelAgentListRp GetLoginTelAgentList(FinAppGetLoginTelAgentListRt pRt) {
            FinAppGetLoginTelAgentListRp _rp = new FinAppGetLoginTelAgentListRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (string.IsNullOrEmpty(pRt.pDialCode) || string.IsNullOrEmpty(pRt.pTel)) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;

                        string _agentCodeIn = string.Empty;
                        //string _agentCodeIn = string.IsNullOrEmpty(pRt.pAgentCodeIn) ? string.Empty : pRt.pAgentCodeIn;

                        List<FinApp_GetLoginTelAgentListResult> _getLoginTelAgentLst = _dc.FinApp_GetLoginTelAgentList(pRt.pDialCode, pRt.pTel).ToList();
                        List<FinAppGetLoginTelAgentListModel> _rtnLst = new List<FinAppGetLoginTelAgentListModel>();

                        //get app auth

                        if (_getLoginTelAgentLst != null && _getLoginTelAgentLst.Any()) {

                            List<Supreme_AgentInfo> _agents = new List<Supreme_AgentInfo>();
                            _getLoginTelAgentLst.ForEach(s => {
                                _agents.Add(s.CastWithPropertyNames<Supreme_AgentInfo>());
                            });
                            var agentInfoJson = JsonConvert.SerializeObject(_agents);

                            //get permission from dotnet core api
                            Supreme_AgentPermissionListRt _rt = new Supreme_AgentPermissionListRt() {
                                BaseRequest = new BaseRequestModel() {
                                    MacAddress = "MacAddress",
                                    IpAddr = "IpAddr",
                                    Datetime = DateTime.Now,
                                    UpdBy = 0,
                                    LastUpdDt = null,
                                    AppType = pRt.pBaseAppType,
                                },
                                AgentJson = _agents,
                                DialCode = pRt.pDialCode,
                                Tel = pRt.pTel
                            };
                            string _supremeEndPoint = _dc.GetSysTableValue_ByItemCode("SUPREME_CORE_API_URL").Select(s => s.ItemValue).FirstOrDefault();
                            Supreme_GetAgentsPermissionListResult _agentPermissionList = RollsMary.Share.Utils.CallApi<Supreme_GetAgentsPermissionListResult>(_supremeEndPoint, "/sunsupreme/v1/AgentInfo/get_agent_permission_list", _rt);
                            Logging("GetLoginTelAgentList (Supreme_GetAgentsPermissionList_core)", _now, JsonConvert.SerializeObject(_rt), JsonConvert.SerializeObject(_agentPermissionList), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);

                            if (_agentPermissionList != null && _agentPermissionList.BaseRp != null && _agentPermissionList.BaseRp.ErrCode != "0") {
                                _errCode = Int32.Parse(_agentPermissionList.BaseRp.ErrCode);
                                _errMsg = _agentPermissionList.BaseRp.ErrMsg;
                            } else if (_agentPermissionList != null && _agentPermissionList.Result != null && _agentPermissionList.Result.Count > 0) { //have result
                                foreach (var _item in _getLoginTelAgentLst) {
                                    List<string> _permissions = new List<string>();
                                    _permissions = _agentPermissionList.Result.Where(x => x.AgentCodeIn == _item.AgentCodeIn).Select(y => y.FunctionCode).ToList();

                                    _rtnLst.Add(new FinAppGetLoginTelAgentListModel() {
                                        ParentAgentCodeIn = _item.ParentAgentCodeIn,
                                        ParentAgentCode_Old = _item.ParentAgentCode_Old,
                                        ParentAgentCode = _item.ParentAgentCode,
                                        ParentAgentCode_Display = _item.ParentAgentCode_Display,
                                        ParentAgentCName = _item.ParentAgentCName,
                                        AgentCodeIn = _item.AgentCodeIn,
                                        AgentCode_Old = _item.AgentCode_Old,
                                        AgentCode = _item.AgentCode,
                                        AgentCode_Display = _item.AgentCode_Display,
                                        AgentCName = _item.AgentCName,
                                        AccountType = _item.AccountType,
                                        AccountTypeCName = _item.AccountTypeCName,
                                        Type = _item.Type,
                                        IsPrivatePwdSet = _item.IsPrivatePwdSet,
                                        AuthCode = _item.AuthCode,
                                        AuthIdentity = _item.AuthIdentity,
                                        IsForSwitchAcct = _item.IsForSwitchAcct ?? false,
                                        Permissions = _permissions,
                                    });
                                }
                                _rp.Lst = _rtnLst;
                            }
                        } else {
                            _errCode = (int)FinanceErrorCode.ERR_AGENT_NOT_FOUND;
                            _errMsg = FinanceErrorCode.ERR_AGENT_NOT_FOUND.ToString();
                        }
                    }

                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            Logging("GetLoginTelAgentList", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 1.6 [BO] 核對槍手行動碼
        /// <summary>
        /// 1.6 [BO] Get User Info By Action Code 核對槍手行動碼
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetUserInfoByActionCodeRp GetUserInfoByActionCode(GetUserInfoByActionCodeRt pRt) {

            GetUserInfoByActionCodeRp _rp = new GetUserInfoByActionCodeRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (pRt == null || string.IsNullOrEmpty(pRt.pActionCode)) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;

                        SymCryptography _symCrpt = new SymCryptography(SymCryptography.ServiceProviderEnum.AES);
                        _symCrpt.Salt = Lang.wSalt;

                        List<GetUserInfoByActionCodeResult> _lst = new List<GetUserInfoByActionCodeResult>();
                        _lst = _dc.GetUserInfoByActionCode(_symCrpt.Encrypt(pRt.pActionCode), ref _errCode, ref _errMsg).ToList();
                        if (_lst.Any() && _errCode == (int)FinanceErrorCode.NoError) {
                            _rp = _lst.FirstOrDefault().CastWithPropertyNames<GetUserInfoByActionCodeRp>();
                        }
                    }
                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            Logging("GetUserInfoByActionCode", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 1.7 獲取驗證碼
        /// <summary>
        /// 1.7 Get Captcha 獲取驗證碼
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetCaptchaRp GetCaptcha(GetCaptchaRt pRt) {
            GetCaptchaRp _rp = new GetCaptchaRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            string _base64String = string.Empty;
            string _captchaVerify = string.Empty;

            int imageWidth = (pRt != null && pRt.pImageWidth > 0) ? pRt.pImageWidth : 135;
            int imageHeight = (pRt != null && pRt.pImageHeight > 0) ? pRt.pImageHeight : 50;
            int fontSize = (pRt != null && pRt.pFontSize > 0) ? pRt.pFontSize : 30;
            int fontX = (pRt != null && pRt.pFontX > 0) ? pRt.pFontX : 1;
            int fontY = (pRt != null && pRt.pFontY > 0) ? pRt.pFontY : 5;

            string returnID = string.Empty;
            try {
                //Connect to redis server
                string _redisConnectionString = ConfigurationManager.AppSettings["RedisConn"].ToString();

                ConnectionMultiplexer _redis = null;

                if (!string.IsNullOrEmpty(_redisConnectionString)) {
                    _redis = ConnectionMultiplexer.Connect(_redisConnectionString);
                }

                if (_redis != null && _redis.IsConnected) {
                    /* Gen Capture image */
                    Bitmap objBitmap = new Bitmap(imageWidth, imageHeight);
                    Graphics objGraphics = Graphics.FromImage(objBitmap);
                    objGraphics.Clear(Color.White);
                    Random objRandom = new Random();
                    objGraphics.DrawLine(Pens.Black, objRandom.Next(0, 50), objRandom.Next(10, 30), objRandom.Next(0, 200), objRandom.Next(0, 50));
                    objGraphics.DrawRectangle(Pens.Blue, objRandom.Next(0, 20), objRandom.Next(0, 20), objRandom.Next(50, 80), objRandom.Next(0, 20));
                    objGraphics.DrawLine(Pens.Blue, objRandom.Next(0, 20), objRandom.Next(10, 50), objRandom.Next(100, 200), objRandom.Next(0, 80));
                    Brush objBrush = default(Brush);

                    //create background style
                    HatchStyle[] aHatchStyles = new HatchStyle[] {
                        HatchStyle.BackwardDiagonal, HatchStyle.Cross, HatchStyle.DashedDownwardDiagonal, HatchStyle.DashedHorizontal, HatchStyle.DashedUpwardDiagonal, HatchStyle.DashedVertical,
                        HatchStyle.DiagonalBrick, HatchStyle.DiagonalCross, HatchStyle.Divot, HatchStyle.DottedDiamond, HatchStyle.DottedGrid, HatchStyle.ForwardDiagonal, HatchStyle.Horizontal,
                        HatchStyle.HorizontalBrick, HatchStyle.LargeCheckerBoard, HatchStyle.LargeConfetti, HatchStyle.LargeGrid, HatchStyle.LightDownwardDiagonal, HatchStyle.LightHorizontal
                    };

                    //create rectangular area
                    RectangleF oRectangleF = new RectangleF(0, 0, 300, 300);
                    //objBrush = new HatchBrush(aHatchStyles[objRandom.Next(aHatchStyles.Length - 3)],
                    //                         Color.FromArgb((objRandom.Next(100, 255)), (objRandom.Next(100, 255)), (objRandom.Next(100, 255))), Color.White);

                    string _ImgForeColorCode = pRt.pImgForeColorCode ?? pRt.pImgForeColorCode;
                    int _foreColorARGB = Int32.Parse(_ImgForeColorCode.Replace("#", ""), NumberStyles.HexNumber);
                    Color _foreColor = string.IsNullOrEmpty(_ImgForeColorCode) ?
                                            Color.FromArgb((objRandom.Next(100, 255)), (objRandom.Next(100, 255)), (objRandom.Next(100, 255)))
                                            : Color.FromArgb(_foreColorARGB);

                    string _ImgBackColorCode = pRt.pImgBackColorCode ?? pRt.pImgBackColorCode;
                    int _backColorARGB = Int32.Parse(_ImgBackColorCode.Replace("#", ""), NumberStyles.HexNumber);
                    Color _backColor = string.IsNullOrEmpty(_ImgForeColorCode) ? Color.White : Color.FromArgb(_backColorARGB);

                    objBrush = new HatchBrush(aHatchStyles[objRandom.Next(aHatchStyles.Length - 3)], _foreColor, _backColor);
                    objGraphics.FillRectangle(objBrush, oRectangleF);

                    //Generate the image for captcha
                    string captchaText = string.Format("{0:X}", objRandom.Next(100000, 999999));

                    //add the captcha value in session
                    _captchaVerify = captchaText.ToLower();

                    Font objFont = new Font("Courier New", fontSize, FontStyle.Bold);

                    //Draw the image for captcha
                    objGraphics.DrawString(_captchaVerify, objFont, Brushes.White, fontX, fontY);

                    MemoryStream memoryStream = new MemoryStream();
                    objBitmap.Save(memoryStream, ImageFormat.Gif);
                    memoryStream.Position = 0;
                    byte[] byteBuffer = memoryStream.ToArray();
                    memoryStream.Close();
                    _base64String = Convert.ToBase64String(byteBuffer);
                    byteBuffer = null;

                    /* store into redis server */
                    IDatabase _redisDB = _redis.GetDatabase(5);

                    Guid _guid = Guid.NewGuid();
                    returnID = _guid.ToString();

                    _redisDB.StringSet(returnID, _captchaVerify, new TimeSpan(0, 3, 0));

                    _redis.Close();
                } else {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = "Redis Server Connection Fail";
                }

                _rp.CaptchaID = returnID;
                _rp.CaptchaImage = _base64String;

            } catch (Exception _ex) {
                _errCode = (int)FinanceErrorCode.SystemFailed;
                _errMsg = _ex.Message;
            }

            Logging("GetCaptcha", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 1.8 一次性密碼認證請求
        /// <summary>
        /// 1.8 Set RequestId 一次性密碼認證請求
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public SetRequestIdRp SetRequestId(SetRequestIdRt pRt) {
            SetRequestIdRp _rp = new SetRequestIdRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            string[] _FinanceApps_SysFunction_Lst = { "TEL_ONETIME_LOGIN", "APPS_TEL_FIRST_LOGIN", "TEL_FORGOT_PASSWORD", "OTP_LOGIN", "SET_TRANSFER_CENTRE", "SET_PRIVATE_PASSWORD", "SET_AGENT_PRIVATE_PERM", "RESET_PRIVATE_PASSWORD", "RESET_AGENT_LOGIN_PW", "BO_RESET_AGENT_PW", "BO_TEMP_AGENT_PW", "IVR_PIN_VERIFY", "IVR_PIN_RESET", "FIRST_LOGIN_RESET_PW", "SET_PIT_REQUEST", "SET_PIT_REQUEST_NON_CHECKIN" };

            if (pRt == null || string.IsNullOrEmpty(pRt.pLicenseKey) || string.IsNullOrEmpty(pRt.pSysSource) || string.IsNullOrEmpty(pRt.pSysFunction) || (pRt.pAppType != "MACAU" && pRt.pAppType != "INTERNATIONAL") ||
                (pRt.pSysSource == "SFAPPS" && (new string[] { "TEL_ONETIME_LOGIN", "APPS_TEL_FIRST_LOGIN", "TEL_FORGOT_PASSWORD", "SET_TRANSFER_CENTRE", "SET_AGENT_PRIVATE_PERM", "SET_PRIVATE_PASSWORD", "RESET_AGENT_LOGIN_PW", "BO_RESET_AGENT_PW", "BO_TEMP_AGENT_PW", "FIRST_LOGIN_RESET_PW" }.Contains(pRt.pSysFunction) && (string.IsNullOrEmpty(pRt.pAppsId) || string.IsNullOrEmpty(pRt.pDialCode) || string.IsNullOrEmpty(pRt.pTel)))) ||
                (pRt.pSysSource == "SFAPPS" && (new string[] { "SET_PIT_REQUEST", "SET_PIT_REQUEST_NON_CHECKIN", "OTP_LOGIN", "RESET_AGENT_LOGIN_PW" }.Contains(pRt.pSysFunction) && (string.IsNullOrEmpty(pRt.pAppsId))))
            ) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else if (!(pRt.pSysSource == "SFAPPS" && _FinanceApps_SysFunction_Lst.Contains(pRt.pSysFunction))) {
                _errCode = (int)FinanceErrorCode.ERR_SYSSOURCE_AND_SYSFUNCTION_NOT_MATCH;
                _errMsg = FinanceErrorCode.ERR_SYSSOURCE_AND_SYSFUNCTION_NOT_MATCH.ToString();
            }

            /* Data Integrity Checking */

            using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                _dc.CommandTimeout = 45;
                switch (pRt.pSysFunction) {
                    case "SET_TRANSFER_CENTRE":
                        #region SET_TRANSFER_CENTRE
                        if ((pRt == null || pRt.pSFAppsSetTransferCentreData == null || !pRt.pSFAppsSetTransferCentreData.Any() || string.IsNullOrEmpty(pRt.pTel) || string.IsNullOrEmpty(pRt.pDialCode) || string.IsNullOrEmpty(pRt.pAgentCodeIn))) {
                            _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                            _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
                        } else {

                            List<FinApp_GetLoginTelAgentListResult> _getLoginTelAgentlst = _dc.FinApp_GetLoginTelAgentList(pRt.pDialCode, pRt.pTel).ToList();
                            if (_getLoginTelAgentlst.Count > 0) {
                                List<string> _agentCodeInList = new List<string>();
                                foreach (var item in _getLoginTelAgentlst) {
                                    Console.WriteLine(item.AgentCodeIn);
                                    _agentCodeInList.Add(item.AgentCodeIn);
                                }

                                string _agentCodeIns = JsonConvert.SerializeObject(_agentCodeInList);

                                string _validAgentCodeInList = string.Empty;

                                // CheckAgentPermission from dotnet core api
                                Supreme_CheckAgentPermissionRt _rt = new Supreme_CheckAgentPermissionRt() {
                                    BaseRequest = new BaseRequestModel() {
                                        MacAddress = "MacAddress",
                                        IpAddr = "IpAddr",
                                        Datetime = DateTime.Now,
                                        UpdBy = 0,
                                        LastUpdDt = null,
                                        AppType = pRt.pAppType,
                                    },
                                    AgentCodeInJson = _agentCodeIns,
                                    DialCode = pRt.pDialCode,
                                    Tel = pRt.pTel,
                                    Permission = "Transfer"
                                };
                                string _supremeEndPoint = _dc.GetSysTableValue_ByItemCode("SUPREME_CORE_API_URL").Select(s => s.ItemValue).FirstOrDefault();
                                Supreme_CheckAgentPermissionResult _permissionRp = RollsMary.Share.Utils.CallApi<Supreme_CheckAgentPermissionResult>(_supremeEndPoint, "/sunsupreme/v1/AgentInfo/check_agent_permission", _rt);
                                Logging("SetRequestId (Supreme_CheckAgentPermission_core)", _now, JsonConvert.SerializeObject(_rt), JsonConvert.SerializeObject(_permissionRp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);

                                if (_permissionRp != null && _permissionRp.BaseRp != null && _permissionRp.BaseRp.ErrCode != "0") {
                                    _errCode = Int32.Parse(_permissionRp.BaseRp.ErrCode);
                                    _errMsg = _permissionRp.BaseRp.ErrMsg;
                                } else if (_permissionRp.Result[0].agentExternalIds == null) {
                                    _errCode = (int)FinanceErrorCode.ERR_PERMISSION_DENIED;
                                    _errMsg = FinanceErrorCode.ERR_PERMISSION_DENIED.ToString();
                                } else {

                                    // checking agent bal & tel
                                    if (pRt.pSFAppsSetTransferCentreData != null && pRt.pSFAppsSetTransferCentreData.Any()) {

                                        //RollsMary SP checking
                                        foreach (var item in pRt.pSFAppsSetTransferCentreData) {
                                            if (!(new string[] { "HKD", "CNY", "PHP", "KRW", "AUD", "TWD", "USD", "VND" }.Contains(item.wCurrCode))) {
                                                _errCode = (int)FinanceErrorCode.ERR_INVALID_CURR_CODE;
                                                _errMsg = FinanceErrorCode.ERR_INVALID_CURR_CODE.ToString();
                                            } else if (item.wAmount <= 0) {
                                                _errCode = (int)FinanceErrorCode.ERR_INVALID_INPUT;
                                                _errMsg = FinanceErrorCode.ERR_INVALID_INPUT.ToString();
                                            }

                                            if (item.Sub_Data != null && item.Sub_Data.Any()) {
                                                decimal _toAmt = 0; // check amt

                                                foreach (var subItem in item.Sub_Data) {

                                                    _toAmt += (decimal)subItem.wAmount;

                                                    if (pRt.pAgentCodeIn == subItem.wAgentCodeIn) {
                                                        _errCode = (int)FinanceErrorCode.ERR_INVALID_INPUT;
                                                        _errMsg = FinanceErrorCode.ERR_INVALID_INPUT.ToString();
                                                    }
                                                    if (!(new string[] { "HKD", "CNY", "PHP", "KRW", "AUD", "TWD", "USD", "VND" }.Contains(subItem.wCurrCode))) {
                                                        _errCode = (int)FinanceErrorCode.ERR_INVALID_CURR_CODE;
                                                        _errMsg = FinanceErrorCode.ERR_INVALID_CURR_CODE.ToString();
                                                    } else if (string.IsNullOrEmpty(subItem.wAgentCodeIn)) {
                                                        _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                                                        _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
                                                    } else if (!string.IsNullOrEmpty(subItem.wLocation)) {
                                                        List<Finance_GetCompanyListResult> _locationLst = _dc.Finance_GetCompanyList(subItem.wLocation, "").ToList();
                                                        if ((_locationLst == null || !_locationLst.Any() | _locationLst.Count == 0)) {
                                                            _errCode = (int)FinanceErrorCode.ERR_LOCATION_IS_MISSING;
                                                            _errMsg = FinanceErrorCode.ERR_LOCATION_IS_MISSING.ToString();
                                                        }
                                                    } else if (subItem.wAmount <= 0) {
                                                        _errCode = (int)FinanceErrorCode.ERR_INVALID_INPUT;
                                                        _errMsg = FinanceErrorCode.ERR_INVALID_INPUT.ToString();
                                                    }

                                                    List<FinApp_GetAgentStoreCashChipByLocationResult> _balSubLst = _dc.FinApp_GetAgentStoreCashChipByLocation(pRt.pAgentCodeIn, subItem.wLocation, subItem.wCurrCode, pRt.pAppType).ToList();
                                                    if (_balSubLst == null || _balSubLst.FirstOrDefault() == null || _balSubLst.FirstOrDefault().wAmount == null || _balSubLst.FirstOrDefault().wAmount < subItem.wAmount) {
                                                        _errCode = 9017;
                                                        _errMsg = subItem.wLocation + "地區" + item.wCurrCode + "結存不足 (金額:" + subItem.wAmount + "結存:" + _balSubLst.FirstOrDefault().wAmount + ")";
                                                    }
                                                }

                                                if (item.Sub_Data.Where(s => s.wLocation == null || s.wLocation == string.Empty).Count() != 0 && item.Sub_Data.Where(s => s.wLocation != null && s.wLocation != string.Empty).Count() != 0) {
                                                    _errCode = (int)FinanceErrorCode.ERR_LOCATION_IS_MISSING;
                                                    _errMsg = FinanceErrorCode.ERR_LOCATION_IS_MISSING.ToString();
                                                } else if (item.wAmount != _toAmt) {
                                                    _errCode = 9020;
                                                    _errMsg = "轉帳金額不符";
                                                }
                                            }
                                        }
                                    }

                                    // DB checing
                                    if (_errCode == (int)FinanceErrorCode.NoError) {
                                        List<SetTransferModel> _fromData = new List<SetTransferModel>();
                                        List<SetTransferModel> _toData = new List<SetTransferModel>();

                                        string _agentCodeInFrom = !string.IsNullOrEmpty(pRt.pAgentCodeIn) ? pRt.pAgentCodeIn : "0";
                                        string _agnetCNameFrom = string.Empty;
                                        string _agentCodeInFromAuth = string.Empty;
                                        string _agnetCNameFromAuth = string.Empty;
                                        string _agentCodeInTo = string.Empty;
                                        string _agnetCNameTo = string.Empty;

                                        List<Finance_GetAgentAuthByAgentCodeInResult> _rtnFAgentAuthList = _dc.Finance_GetAgentAuthByAgentCodeIn(_agentCodeInFrom, ref _errCode, ref _errMsg).ToList();
                                        if (_rtnFAgentAuthList != null && _rtnFAgentAuthList.Any()) {

                                            foreach (var item in _rtnFAgentAuthList) {
                                                if (item.wType == "AUTH") {
                                                    _agentCodeInFromAuth = item.wAgentCodeIn;
                                                    _agnetCNameFromAuth = item.wAgentCName;
                                                } else if (item.wType == "AGENT") {
                                                    _agentCodeInFrom = item.wAgentCodeIn;
                                                    _agnetCNameFrom = item.wAgentCName;
                                                }
                                            }
                                        }

                                        foreach (var item in pRt.pSFAppsSetTransferCentreData) {
                                            _fromData.Add(new SetTransferModel() {
                                                wAgentCodeIn = _agentCodeInFrom ?? string.Empty,
                                                wAgentCodeIn_Auth = _agentCodeInFromAuth ?? string.Empty,
                                                wCName = _agnetCNameFrom ?? string.Empty,
                                                wCName_Auth = _agnetCNameFromAuth ?? string.Empty,
                                                wAmount = item.wAmount,
                                                wCurrCode = item.wCurrCode,
                                                wUpdBy = 1000000000,
                                                wAuthBy = 1000000000
                                            });

                                            foreach (var Subitem in item.Sub_Data) {
                                                _agentCodeInTo = Subitem.wAgentCodeIn;
                                                List<Finance_GetAgentByAgentCodeInResult> _rtnTAgentList = _dc.Finance_GetAgentByAgentCodeIn(_agentCodeInTo, ref _errCode, ref _errMsg).ToList();
                                                if (_rtnTAgentList != null && _rtnTAgentList.Any()) {
                                                    _agentCodeInTo = _rtnTAgentList.FirstOrDefault()?.AgentCodeIn;
                                                    _agnetCNameTo = _rtnTAgentList.FirstOrDefault()?.CName;
                                                }

                                                _toData.Add(new SetTransferModel() {
                                                    wAgentCodeIn = _agentCodeInTo ?? string.Empty,
                                                    wCName = _agnetCNameTo ?? string.Empty,
                                                    wAmount = Subitem.wAmount,
                                                    wCurrCode = Subitem.wCurrCode,
                                                    wLocation = Subitem.wLocation
                                                });
                                            }
                                        }

                                        XElement _pXML_fm = null;
                                        string _XMLStr_fm = Transform.ToXML<SetTransferModel>(_fromData).InnerXml;
                                        _pXML_fm = XElement.Parse(_XMLStr_fm);

                                        XElement _pXML_to = null;
                                        string _XMLStr_to = Transform.ToXML<SetTransferModel>(_toData).InnerXml;
                                        _pXML_to = XElement.Parse(_XMLStr_to);


                                        _dc.Finance_GetTransferPreview(pRt.pLicenseKey, _pXML_fm, _pXML_to, pRt.pAppType, ref _errCode, ref _errMsg).ToList();

                                    }

                                }
                            }
                        }
                        #endregion
                        break;


                    case "SET_PIT_REQUEST":
                        #region SET_PIT_REQUEST
                        if (pRt.pSFAppsSetPitRequestData != null && pRt.pSFAppsSetPitRequestData.Any()) {
                            if (pRt.pSFAppsSetPitRequestData.Count > 5) {
                                _errCode = (int)FinanceErrorCode.ERR_OVER_LIMIT_RECORDS;
                                _errMsg = FinanceErrorCode.ERR_OVER_LIMIT_RECORDS.ToString();
                            }

                            // check tel
                            bool _cDCdContainsInt = !string.IsNullOrEmpty(pRt.pDialCode) ? pRt.pDialCode.All(char.IsDigit) : false;
                            bool _cTelContainsInt = !string.IsNullOrEmpty(pRt.pTel) ? pRt.pTel.All(char.IsDigit) : false;

                            if ((!_cDCdContainsInt && !string.IsNullOrEmpty(pRt.pDialCode)) || (!_cTelContainsInt && !string.IsNullOrEmpty(pRt.pTel))) {
                                _errCode = (int)FinanceErrorCode.ERR_INVALID_TEL;
                                _errMsg = FinanceErrorCode.ERR_INVALID_TEL.ToString();
                            }

                            bool isCreate = false;

                            List<Finance_GetAppointmentPitRequestDtlResult> _appointmentDtl = new List<Finance_GetAppointmentPitRequestDtlResult>();

                            foreach (var item in pRt.pSFAppsSetPitRequestData) {
                                if (string.IsNullOrEmpty(item.Title) || string.IsNullOrEmpty(item.TranType) || string.IsNullOrEmpty(item.AgentCodeIn) || string.IsNullOrEmpty(item.AgentName)) {
                                    _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                                    _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
                                } else if (item.TranType != "PAYCOMM" && !(new string[] { "HKD", "CNY", "PHP", "KRW", "AUD", "TWD", "USD", "VND" }.Contains(item.CurrCode))) {
                                    _errCode = (int)FinanceErrorCode.ERR_INVALID_CURR_CODE;
                                    _errMsg = FinanceErrorCode.ERR_INVALID_CURR_CODE.ToString();
                                } else if (!(new string[] { "PAYCOMM", "DEPOSIT", "CASHCHECKIN", "MARKERCHECKIN", "WITHDRAWAL" }.Contains(item.TranType))) {
                                    _errCode = (int)FinanceErrorCode.ERR_INVALID_INPUT;
                                    _errMsg = FinanceErrorCode.ERR_INVALID_INPUT.ToString();
                                } else if ((new string[] { "CASHCHECKIN", "MARKERCHECKIN" }.Contains(item.TranType)) && (pRt.pSFAppsSetPitRequestData.Count > 1)) {
                                    _errCode = (int)FinanceErrorCode.ERR_PIT_REQUEST_PROGRESS_FAIL;
                                    _errMsg = FinanceErrorCode.ERR_PIT_REQUEST_PROGRESS_FAIL.ToString();
                                } else if (!item.CustTel.Any(char.IsDigit) && !string.IsNullOrEmpty(item.CustTel)) {
                                    _errCode = (int)FinanceErrorCode.ERR_INVALID_TEL;
                                    _errMsg = FinanceErrorCode.ERR_INVALID_TEL.ToString();
                                }

                                if (item.RowID == 0) {
                                    isCreate = true;
                                } else {
                                    _appointmentDtl = _dc.Finance_GetAppointmentPitRequestDtl("", item.RowID).ToList();

                                    if (_appointmentDtl == null || !_appointmentDtl.Any() || _appointmentDtl.FirstOrDefault() == null || _appointmentDtl.FirstOrDefault()?.RowID != item.RowID) {
                                        _errCode = (int)FinanceErrorCode.ERR_ACTIVE_RECORDS_NOT_FOUND;
                                        _errMsg = FinanceErrorCode.ERR_ACTIVE_RECORDS_NOT_FOUND.ToString();
                                    }
                                }
                            }

                            // create mode
                            if (isCreate) {
                                List<Finance_GetActiveAppointmentPitRequestListResult> _lst = _dc.Finance_GetActiveAppointmentPitRequestList(pRt.pAgentCodeIn, pRt.pDialCode, pRt.pTel).ToList();
                                if (_lst != null && _lst.Any() && _lst.Count > 0 && _lst.FirstOrDefault()?.TotalActive > 0) {
                                    _errCode = (int)FinanceErrorCode.ERR_ACTIVE_RECORD_ALREADY_EXISTS;
                                    _errMsg = FinanceErrorCode.ERR_ACTIVE_RECORD_ALREADY_EXISTS.ToString();
                                }
                            }


                        } else {
                            _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                            _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
                        }
                        #endregion
                        break;
                    case "SET_PIT_REQUEST_NON_CHECKIN":
                        #region SET_PIT_REQUEST_NON_CHECKIN
                        if (pRt.pSFAppsSetPitRequestNonCheckInData != null && pRt.pSFAppsSetPitRequestNonCheckInData.Any()) {

                            // Limit each agent request one active record only
                            List<Finance_GetActiveAppointmentPitRequestListResult> _lst = _dc.Finance_GetActiveAppointmentPitRequestList(pRt.pAgentCodeIn, pRt.pDialCode, pRt.pTel).ToList();
                            if (_lst != null && _lst.Any() && _lst.Count > 0 && _lst.FirstOrDefault()?.TotalActive > 0) {
                                _errCode = (int)FinanceErrorCode.ERR_ACTIVE_RECORD_ALREADY_EXISTS;
                                _errMsg = FinanceErrorCode.ERR_ACTIVE_RECORD_ALREADY_EXISTS.ToString();
                            }

                            int _recordCount = 0;
                            foreach (var item in pRt.pSFAppsSetPitRequestNonCheckInData) {
                                if (item == null || string.IsNullOrEmpty(item.UUID) || string.IsNullOrEmpty(item.Title) || item.AppointmentDT == null || item.AppointmentDT == DateTime.MinValue || item.CompNo == null || string.IsNullOrEmpty(item.CageCodeIn)) {
                                    _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                                    _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
                                } else {
                                    List<Finance_GetLivePitRequestDtlResult> _livePitLst = _dc.Finance_GetLivePitRequestDtl(item.UUID).ToList();
                                    if (_livePitLst == null || !_livePitLst.Any() || _livePitLst.FirstOrDefault() == null || _livePitLst.FirstOrDefault()?.UUID != item.UUID) {
                                        _errCode = (int)FinanceErrorCode.ERR_ACTIVE_RECORDS_NOT_FOUND;
                                        _errMsg = FinanceErrorCode.ERR_ACTIVE_RECORDS_NOT_FOUND.ToString();
                                    } else if (_livePitLst.Where(s => s.TranType == "CASHCHECKIN" || s.TranType == "MARKERCHECKIN").Any() && (_livePitLst.Count > 1 || pRt.pSFAppsSetPitRequestNonCheckInData.Count > 1)) {
                                        _errCode = (int)FinanceErrorCode.ERR_PIT_REQUEST_PROGRESS_FAIL;
                                        _errMsg = FinanceErrorCode.ERR_PIT_REQUEST_PROGRESS_FAIL.ToString();
                                    }

                                    _recordCount += _livePitLst.Count;
                                }
                            }

                            if (_recordCount > 5) {
                                _errCode = (int)FinanceErrorCode.ERR_OVER_LIMIT_RECORDS;
                                _errMsg = FinanceErrorCode.ERR_OVER_LIMIT_RECORDS.ToString();
                            }
                        } else {
                            _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                            _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
                        }
                        #endregion
                        break;
                    case "BO_RESET_AGENT_PW":
                        #region BO_RESET_AGENT_PW
                        List<FinApp_CheckResetAgentPasswordStatusResult> _resetlst = _dc.FinApp_CheckResetAgentPasswordStatus(pRt.pAgentCodeIn, pRt.pDialCode, pRt.pTel, ref _errCode, ref _errMsg).ToList();
                        #endregion
                        break;
                    case "BO_TEMP_AGENT_PW":
                        #region BO_TEMP_AGENT_PW
                        List<FinApp_CheckTempAgentPasswordStatusResult> _templst = _dc.FinApp_CheckTempAgentPasswordStatus(pRt.pAgentCodeIn, pRt.pDialCode, pRt.pTel, ref _errCode, ref _errMsg).ToList();
                        #endregion
                        break;
                }


                //獲取IVR密碼,並生成動態的部分密碼的位,例如：1-2-3-6,表示需要輸入IVR密碼的第1、2、3、6位
                if (_errCode == (int)FinanceErrorCode.NoError && pRt.pSysSource == "SFAPPS" && new string[] {
                                    "SET_AUTH_ACCESS", "SET_TRANSFER_CENTRE",
                                    "SET_AGENT_AUTH", "SET_PIT_REQUEST", "SET_PIT_REQUEST_NON_CHECKIN", "SET_AGENT_PRIVATE_PERM", "RESET_PRIVATE_PASSWORD",
                                    "SET_AGENT_PRIVATE_PERM", "UPDATE_AGENT_AUTH",  "SET_PRIVATE_PASSWORD" , "RESET_PRIVATE_PASSWORD", "IVR_PIN_RESET"
                            }.Contains(pRt.pSysFunction)) {
                    Finance_GetAgentIVRResult _ivr = _dc.Finance_GetAgentIVR(string.IsNullOrEmpty(pRt.pAgentCodeIn_Auth) ? pRt.pAgentCodeIn : pRt.pAgentCodeIn_Auth).FirstOrDefault();
                    if (_ivr != null) {
                        if (!string.IsNullOrEmpty(_ivr.wIVRPwd)) {
                            pRt.pVerifyDigits = Share.Global.Func.GetVerifyDigits(_ivr.wIVRPwd, 4, Share.Global.Constants.IVRType.CHECKING_PWD);
                            _rp.VerifyDigits = pRt.pVerifyDigits;

                            if (string.IsNullOrEmpty(pRt.pVerifyDigits)) {
                                _errCode = (int)FinanceErrorCode.ERR_IVR_VERIFY_FAILED;
                                _errMsg = FinanceErrorCode.ERR_IVR_VERIFY_FAILED.ToString();
                            }
                        } else {
                            _errCode = (int)FinanceErrorCode.ERR_AGENT_HAS_NOT_IVR_PASSWORD;
                            _errMsg = FinanceErrorCode.ERR_AGENT_HAS_NOT_IVR_PASSWORD.ToString();

                        }
                    } else {
                        _errCode = (int)FinanceErrorCode.ERR_AGENT_NOT_FOUND;
                        _errMsg = FinanceErrorCode.ERR_AGENT_NOT_FOUND.ToString();
                    }
                }
            }

            if (_errCode == (int)FinanceErrorCode.NoError) {
                try {
                    using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;

                        /* Data Integrity Checking */

                        //獲取IVR密碼,並生成動態的部分密碼的位,例如：1-2-3-6,表示需要輸入IVR密碼的第1、2、3、6位

                        if (_errCode == (int)FinanceErrorCode.NoError) {
                            BaseJsonModel _baseJsonModel = new BaseJsonModel() {
                                TestMode = 0,
                                NonceToken = "",
                                LastUpdDT = DateTime.UtcNow
                            };

                            SetRequestIdModel _setRequestIdModel = new SetRequestIdModel() {
                                LicenseKey = pRt.pLicenseKey,
                                RecType = pRt.pSysSource,
                                ProcessType = pRt.pSysFunction,
                                AppsId = pRt.pAppsId,
                                DialCode = pRt.pDialCode,
                                Tel = pRt.pTel,
                                AgentCodeIn = pRt.pAgentCodeIn,
                                AgentCodeIn_Auth = pRt.pAgentCodeIn_Auth,
                                ReferGuid = pRt.pRefGuid,
                                PasswordType = pRt.pPasswordType,
                                QueryStr = JsonConvert.SerializeObject(pRt),
                            };

                            List<FinApp_SetRequestIdResult> _lst = _dc.FinApp_SetRequestId(JsonConvert.SerializeObject(_baseJsonModel), JsonConvert.SerializeObject(_setRequestIdModel), 0, 'Y', pRt.pAppType, ref _errCode, ref _errMsg).ToList();

                            if (_lst != null && _lst.Any() && _errCode == (int)FinanceErrorCode.NoError) {
                                _rp.RequestId = _lst.Select(s => s.RequestId ?? 0).FirstOrDefault();

                                // Get One Time Password Timeout count
                                string _SysTableItemCode = "ONE_TIME_PWD_TIMEOUT"; //180s
                                if (pRt.pSysSource == "SFAPPS" && (new string[] { "TEL_ONETIME_LOGIN", "APPS_TEL_FIRST_LOGIN", "OTP_LOGIN" }.Contains(pRt.pSysFunction))) {
                                    _SysTableItemCode = "LOGIN_ONE_TIME_PWD_TIMEOUT"; //180s
                                } else if (pRt.pSysSource == "SFAPPS" && (new string[] { "BO_TEMP_AGENT_PW", "BO_RESET_AGENT_PW" }.Contains(pRt.pSysFunction))) {
                                    _SysTableItemCode = "TEMP_PWD_TIMEOUT"; //86400s
                                }
                                string _getTimeout = _dc.GetSysTableValue_ByItemCode(_SysTableItemCode).Select(s => s.ItemValue).FirstOrDefault();

                                _rp.OTPTimeoutSecond = !string.IsNullOrEmpty(_getTimeout) ? Int64.Parse(_getTimeout) : 180;
                            }
                        }
                    }

                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            Logging("SetRequestId", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 1.9 一次性密碼認證的確認
        /// <summary>
        /// 1.9 Set Verify All Pass 一次性密碼認證的確認
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public SetVerifyAllPassRp SetVerifyAllPass(SetVerifyAllPassRt pRt) {
            SetVerifyAllPassRp _rp = new SetVerifyAllPassRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;
            int? _apiDone_ErrCode = 0;
            string _apiDone_ErrMsg = "";
            string _oneTimePassword = string.Empty;
            string _IVRPassword_PARTIAL = string.Empty;
            string _IVRPassword = string.Empty;
            string _IVRPasswordNew = string.Empty;
            string _partialDigitStr = string.Empty;
            bool _isValid = true;
            string _guid = string.Empty;
            string _pBaseJson = string.Empty;
            string _pJson = string.Empty;
            bool _IsPARTIAL_IVR = false;
            bool _isSamePassword = false;
            bool _isSameAppsPassword = false;

            // get request ID in this stage as PBX api cannot pass request ID to SFApps for Apps Forgot pass
            if (pRt.pSysSource == "PBX_API"
                && pRt.pSysFunction == "APPS_FORGOT_PASSWORD"
                && !string.IsNullOrEmpty(pRt.pTel)
                && !string.IsNullOrEmpty(pRt.pDialCode)
                && (pRt.pAppType == "MACAU" || pRt.pAppType == "INTERNATIONAL")) {
                using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                    _dc.CommandTimeout = 10;

                    Finance_GetRequestIDResult _requestID = _dc.Finance_GetRequestID(pRt.pTel, pRt.pDialCode, pRt.pSysSource, pRt.pSysFunction, pRt.pAppType).First();
                    pRt.pRequestId = _requestID?.RequestId ?? 0;
                }
            }

            string[] _FinacneAPPS_SysFunction_Lst = { "TEL_ONETIME_LOGIN", "APPS_TEL_FIRST_LOGIN", "TEL_FORGOT_PASSWORD", "OTP_LOGIN", "SET_TRANSFER_CENTRE", "RESET_AGENT_LOGIN_PW", "SET_PRIVATE_PASSWORD", "SET_AGENT_PRIVATE_PERM", "RESET_PRIVATE_PASSWORD", "BO_RESET_AGENT_PW", "BO_TEMP_AGENT_PW", "IVR_PIN_VERIFY", "IVR_PIN_RESET", "FIRST_LOGIN_RESET_PW", "SET_PIT_REQUEST", "SET_PIT_REQUEST_NON_CHECKIN" };
            string[] _PBXApiFunctionLst = { "APPS_FORGOT_PASSWORD" };
            if (string.IsNullOrEmpty(pRt.pLicenseKey)
                || string.IsNullOrEmpty(pRt.pSysSource)
                || string.IsNullOrEmpty(pRt.pSysFunction)
                || string.IsNullOrEmpty(pRt.pOneTimePassword)
                || (pRt.pAppType != "MACAU" && pRt.pAppType != "INTERNATIONAL")
                ||
                (pRt.pSysSource == "SFAPPS" && pRt.pSysFunction == "TEL_ONETIME_LOGIN" && (string.IsNullOrEmpty(pRt.pAppsId) || string.IsNullOrEmpty(pRt.pDialCode) || string.IsNullOrEmpty(pRt.pTel))) ||
                (pRt.pSysSource == "SFAPPS" && pRt.pSysFunction == "APPS_TEL_FIRST_LOGIN" && (string.IsNullOrEmpty(pRt.pAppsId) || string.IsNullOrEmpty(pRt.pDialCode) || string.IsNullOrEmpty(pRt.pTel) || string.IsNullOrEmpty(pRt.pAppsPassword))) ||
                (pRt.pSysSource == "SFAPPS" && pRt.pSysFunction == "TEL_FORGOT_PASSWORD" && (string.IsNullOrEmpty(pRt.pAppsId) || string.IsNullOrEmpty(pRt.pDialCode) || string.IsNullOrEmpty(pRt.pTel))) ||
                (pRt.pSysSource == "SFAPPS" && pRt.pSysFunction == "OTP_LOGIN" && (string.IsNullOrEmpty(pRt.pAppsId))) ||
                (pRt.pSysSource == "SFAPPS" && pRt.pSysFunction == "SET_TRANSFER_CENTRE" && (string.IsNullOrEmpty(pRt.pAppsId))) ||
                (pRt.pSysSource == "SFAPPS" && pRt.pSysFunction == "TEL_FORGOT_PASSWORD" && (string.IsNullOrEmpty(pRt.pAppsId) || string.IsNullOrEmpty(pRt.pDialCode) || string.IsNullOrEmpty(pRt.pTel))) ||
                (pRt.pSysSource == "SFAPPS" && pRt.pSysFunction == "RESET_PRIVATE_PASSWORD" && (string.IsNullOrEmpty(pRt.pAppsId) || string.IsNullOrEmpty(pRt.pNewAppsPrivatePassword))) ||
                (pRt.pSysSource == "SFAPPS" && pRt.pSysFunction == "SET_AGENT_PRIVATE_PERM" && (string.IsNullOrEmpty(pRt.pAppsId) || string.IsNullOrEmpty(pRt.pDialCode) || string.IsNullOrEmpty(pRt.pTel))) ||
                (pRt.pSysSource == "SFAPPS" && pRt.pSysFunction == "SET_PIT_REQUEST" && (string.IsNullOrEmpty(pRt.pAppsId) || string.IsNullOrEmpty(pRt.pDialCode) || string.IsNullOrEmpty(pRt.pTel) || string.IsNullOrEmpty(pRt.pAgentCodeIn))) ||
                (pRt.pSysSource == "SFAPPS" && pRt.pSysFunction == "SET_PIT_REQUEST_NON_CHECKIN" && (string.IsNullOrEmpty(pRt.pAppsId) || string.IsNullOrEmpty(pRt.pDialCode) || string.IsNullOrEmpty(pRt.pTel) || string.IsNullOrEmpty(pRt.pAgentCodeIn))) ||
                (pRt.pSysSource == "SFAPPS" && pRt.pSysFunction == "SET_PRIVATE_PASSWORD" && (string.IsNullOrEmpty(pRt.pAppsId) || string.IsNullOrEmpty(pRt.pDialCode) || string.IsNullOrEmpty(pRt.pTel) || string.IsNullOrEmpty(pRt.pNewAppsPrivatePassword))) ||
                (pRt.pSysSource == "SFAPPS" && pRt.pSysFunction == "RESET_AGENT_LOGIN_PW" && (string.IsNullOrEmpty(pRt.pAppsId) || string.IsNullOrEmpty(pRt.pDialCode) || string.IsNullOrEmpty(pRt.pTel) || string.IsNullOrEmpty(pRt.pActionType) || string.IsNullOrEmpty(pRt.pNewAppsPassword))) ||
                (pRt.pSysSource == "SFAPPS" && pRt.pSysFunction == "BO_RESET_AGENT_PW" && (string.IsNullOrEmpty(pRt.pAppsId) || string.IsNullOrEmpty(pRt.pDialCode) || string.IsNullOrEmpty(pRt.pTel))) ||
                (pRt.pSysSource == "SFAPPS" && pRt.pSysFunction == "BO_TEMP_AGENT_PW" && (string.IsNullOrEmpty(pRt.pAppsId) || string.IsNullOrEmpty(pRt.pDialCode) || string.IsNullOrEmpty(pRt.pTel))) ||
                (pRt.pSysSource == "SFAPPS" && pRt.pSysFunction == "IVR_PIN_VERIFY" && (string.IsNullOrEmpty(pRt.pAppsId) || string.IsNullOrEmpty(pRt.pDialCode) || string.IsNullOrEmpty(pRt.pTel) || string.IsNullOrEmpty(pRt.pAgentCodeIn) || string.IsNullOrEmpty(pRt.pIVRPassword))) ||
                (pRt.pSysSource == "SFAPPS" && pRt.pSysFunction == "IVR_PIN_RESET" && (string.IsNullOrEmpty(pRt.pAppsId) || string.IsNullOrEmpty(pRt.pDialCode) || string.IsNullOrEmpty(pRt.pTel) || string.IsNullOrEmpty(pRt.pAgentCodeIn) || string.IsNullOrEmpty(pRt.pIVRPassword))) ||
                (pRt.pSysSource == "SFAPPS" && pRt.pSysFunction == "FIRST_LOGIN_RESET_PW" && (string.IsNullOrEmpty(pRt.pAppsId) || string.IsNullOrEmpty(pRt.pDialCode) || string.IsNullOrEmpty(pRt.pTel))) ||
                (pRt.pSysSource == "PBX_API" && pRt.pSysFunction == "APPS_FORGOT_PASSWORD" && (string.IsNullOrEmpty(pRt.pDialCode) || string.IsNullOrEmpty(pRt.pTel)))
            ) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
                _isValid = false;
            } else if (pRt.pRequestId <= 0) {
                _errCode = (int)FinanceErrorCode.ERR_REQUESTID_NOT_EXISTS;
                _errMsg = FinanceErrorCode.ERR_REQUESTID_NOT_EXISTS.ToString() + " (RequestID: " + pRt.pRequestId + ")";
                _isValid = false;
            } else if (!(pRt.pSysSource == "SFAPPS" && _FinacneAPPS_SysFunction_Lst.Contains(pRt.pSysFunction))
                     && !(pRt.pSysSource == "PBX_API" && _PBXApiFunctionLst.Contains(pRt.pSysFunction))) {
                _errCode = (int)FinanceErrorCode.ERR_SYSSOURCE_AND_SYSFUNCTION_NOT_MATCH;
                _errMsg = FinanceErrorCode.ERR_SYSSOURCE_AND_SYSFUNCTION_NOT_MATCH.ToString();
                _isValid = false;
            }

            if (pRt.pRequestId > 0 && (pRt.pAppType == "MACAU" || pRt.pAppType == "INTERNATIONAL")) {//因為有case,參數錯誤的情況下還要做相關的處理，例如有關IVR部分，如果有wGuid的話，參數錯誤要Close
                try {
                    using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;

                        Finance_GetRequestResult _request = _dc.Finance_GetRequest(pRt.pRequestId, pRt.pAppType).FirstOrDefault();
                        SetRequestIdRt _requestQueryData = null;
                        Data.RequestModels.IVR.SetAPIPinVerifyRt _requestData = null;

                        if (_request != null) {
                            _requestQueryData = JsonConvert.DeserializeObject<SetRequestIdRt>(_request.QueryStr);
                            _guid = _requestQueryData.pRefGuid;
                        } else {
                            _errCode = (int)FinanceErrorCode.ERR_REQUESTID_NOT_EXISTS;
                            _errMsg = FinanceErrorCode.ERR_REQUESTID_NOT_EXISTS.ToString();
                            _isValid = false;
                        }

                        if (_isValid) {
                            //IVR密碼認證
                            if (_request != null
                                && !string.IsNullOrEmpty(_request.wIVRPwd)
                                && pRt.pSysSource == "SFAPPS"
                                && new string[] { "SET_TRANSFER_CENTRE", "SET_PRIVATE_PASSWORD", "RESET_PRIVATE_PASSWORD", "SET_PIT_REQUEST", "SET_PIT_REQUEST_NON_CHECKIN" }.Contains(pRt.pSysFunction)) {
                                Share.Helper.SymCryptography _symCrpt = new Share.Helper.SymCryptography(Share.Helper.SymCryptography.ServiceProviderEnum.AES);
                                _symCrpt.Salt = Lang.wSalt;

                                if (pRt.pSysSource == "SFAPPS" && new string[] { "IVR_PIN_RESET" }.Contains(pRt.pSysFunction)) {
                                    //pRt.pIVRPassword = API_Cryptography.Encrypt(__publickey_FinanceApps, _symCrpt.Decrypt(_request.wIVRPwd));
                                    pRt.pIVRPassword = _symCrpt.Decrypt(_request.wIVRPwd);
                                }

                                if (_requestQueryData != null) {

                                    //獲取db Verify_digits
                                    if (!string.IsNullOrEmpty(_requestQueryData.pVerifyDigits)) {
                                        _partialDigitStr = _requestQueryData.pVerifyDigits;
                                        _IsPARTIAL_IVR = true;

                                        if (string.IsNullOrEmpty(pRt.pIVRPassword)) {
                                            _IVRPassword_PARTIAL = "";
                                        } else {
                                            //_IVRPassword_PARTIAL = API_Cryptography.Decrypt(__privatekey_FinanceApps, pRt.pIVRPassword);
                                            _IVRPassword_PARTIAL = pRt.pIVRPassword;
                                        }

                                        bool _partial_pass = true;
                                        int _partial_index = 0;

                                        foreach (string item in _requestQueryData.pVerifyDigits.Split('-')) {
                                            if (_IVRPassword_PARTIAL.Substring(_partial_index, 1) != _symCrpt.Decrypt(_request.wIVRPwd).Substring(int.Parse(item) - 1, 1)) {
                                                _partial_pass = false;
                                            }
                                            _partial_index = _partial_index + 1;
                                        }

                                        _IVRPassword_PARTIAL = _symCrpt.Encrypt(_IVRPassword_PARTIAL);

                                        if (_partial_pass) {
                                            _IVRPassword = _request.wIVRPwd;
                                        } else {
                                            //SetVerifyAllPass mark it to fail.
                                            _IVRPassword = _IVRPassword_PARTIAL;
                                        }
                                    }

                                    //表示不是部分位的IVR認證，是全的IVR認證
                                    if (!_IsPARTIAL_IVR) {
                                        if (string.IsNullOrEmpty(pRt.pIVRPassword)) {
                                            _IVRPassword = "";
                                        } else {
                                            //_IVRPassword = _symCrpt.Encrypt(API_Cryptography.Decrypt(__privatekey_FinanceApps, pRt.pIVRPassword));
                                            _IVRPassword = _symCrpt.Encrypt(pRt.pIVRPassword);
                                        }
                                    }

                                    if (!string.IsNullOrEmpty(pRt.pIVRPasswordNew)) {
                                        //_IVRPasswordNew = API_Cryptography.Decrypt(__privatekey_FinanceApps, pRt.pIVRPasswordNew);
                                        _IVRPasswordNew = _symCrpt.Encrypt(pRt.pIVRPasswordNew);
                                    }
                                } else {
                                    _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                                    _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
                                }

                                // Add Finance Apps Account Info
                                long? _returnID = 0;
                                int? _logErrCode = 0;
                                string _logErrMsg = string.Empty;

                                string _isIVRPass = (_errCode == (int)FinanceErrorCode.NoError) ? "S" : "F";
                                SetProcessFinanceAppsAccountInfo(pRt.pDialCode, pRt.pTel, pRt.pAgentCodeIn, "PW_AUTH", _isIVRPass, pRt.pAppType, ref _logErrCode, ref _logErrMsg, ref _returnID);
                                if (_logErrCode != (int)FinanceErrorCode.NoError) {
                                    _errCode = _logErrCode;
                                    _errMsg = _logErrMsg;
                                }

                            }

                            //Check OTP
                            if (_errCode == (int)FinanceErrorCode.NoError) {
                                BaseJsonModel _baseJsonModel = new BaseJsonModel() {
                                    TestMode = 0,
                                    NonceToken = "",
                                    LastUpdDT = DateTime.UtcNow
                                };

                                //_oneTimePassword = API_Cryptography.Decrypt(__privatekey_FinanceApps, pRt.pOneTimePassword);
                                _oneTimePassword = pRt.pOneTimePassword;

                                SetVerifyAllPassModel _setVerifyAllPassJsonModel = new SetVerifyAllPassModel() {
                                    LicenseKey = pRt.pLicenseKey,
                                    RecType = pRt.pSysSource,
                                    ProcessType = pRt.pSysFunction,
                                    AppsId = pRt.pAppsId,
                                    DialCode = pRt.pDialCode,
                                    Tel = pRt.pTel,
                                    AgentCodeIn = pRt.pAgentCodeIn,
                                    AgentCodeIn_Auth = pRt.pAgentCodeIn_Auth,
                                    RequestID = pRt.pRequestId,
                                    OneTimePassword = _oneTimePassword,
                                    IVRPassword = _IVRPassword,
                                    QueryStr = JsonConvert.SerializeObject(pRt)
                                };

                                _pBaseJson = JsonConvert.SerializeObject(_baseJsonModel);
                                _pJson = JsonConvert.SerializeObject(_setVerifyAllPassJsonModel);
                                _dc.Finance_SetVerifyAllPass(_pBaseJson, _pJson, 99, pRt.pAppType, ref _errCode, ref _errMsg);
                            }

                            if (_errCode == (int)FinanceErrorCode.NoError) {
                                FinApp_GetLoginTelUserResult _getTelAgent = new FinApp_GetLoginTelUserResult();
                                FinAppSetProcessAppsLoginInfoDtlModel _setRequestIdModel = new FinAppSetProcessAppsLoginInfoDtlModel();
                                string _appsPassword = string.Empty;
                                string _appsPrivatePassword = string.Empty;
                                int? _appsLoginInfoDtl_ErrCode = 0;
                                string _appsLoginInfoDtl_ErrMsg = "";
                                bool _checkPassword = false;
                                string _dbAppsPassword = string.Empty;
                                switch (pRt.pSysSource) {
                                    case "SFAPPS":
                                        switch (pRt.pSysFunction) {
                                            case "TEL_ONETIME_LOGIN":
                                                #region TEL_ONETIME_LOGIN
                                                _getTelAgent = _dc.FinApp_GetLoginTelUser(pRt.pDialCode, pRt.pTel, pRt.pAppsId, "", pRt.pAppType).ToList().FirstOrDefault();

                                                if (_getTelAgent != null) {
                                                    if (_getTelAgent.AppsStatus != "A") {
                                                        List<FinAppTelLoginModel> _rtnLst = new List<FinAppTelLoginModel>();
                                                        _rtnLst.Add(new FinAppTelLoginModel() {
                                                            AppsStatus = _getTelAgent.AppsStatus,
                                                            IsPrivatePwdSet = _getTelAgent.IsPrivatePwdSet ?? string.Empty,
                                                            IsAcceptAgreement = _getTelAgent.IsAcceptAgreement ?? string.Empty,
                                                            //NeedSpecialOTP = _item.NeedSpecialOTP ?? string.Empty
                                                            NeedResignTC = _getTelAgent.NeedResignTC,
                                                            RoutingKeySuffix = _getTelAgent.RoutingKeySuffix,
                                                        });
                                                        _rp.Data = JsonConvert.SerializeObject(_rtnLst);
                                                    } else {
                                                        _errCode = (int)FinanceErrorCode.ERR_TEL_EXISTS_PASSWORD_CANNOT_ONETIME_LOGIN;
                                                        _errMsg = FinanceErrorCode.ERR_TEL_EXISTS_PASSWORD_CANNOT_ONETIME_LOGIN.ToString();
                                                    }

                                                } else {
                                                    _errCode = (int)FinanceErrorCode.ERR_TEL_NOT_EXISTS;
                                                    _errMsg = FinanceErrorCode.ERR_TEL_NOT_EXISTS.ToString();
                                                }

                                                _setRequestIdModel = new FinAppSetProcessAppsLoginInfoDtlModel() {
                                                    AppsId = pRt.pAppsId,
                                                    DialCode = pRt.pDialCode,
                                                    Tel = pRt.pTel,
                                                    LoginStatus = (_errCode == (int)FinanceErrorCode.NoError) ? "SUCCESS" : "FAIL",
                                                    ApiName = "setVerifyAllPass",
                                                    ApiRequestStr = JsonConvert.SerializeObject(pRt),
                                                    ErrCode = _errCode ?? 0,
                                                    ErrMsg = _errMsg
                                                };


                                                //將登錄的信息Log到AppsLoginInfoDtl，因為如果是密碼錯誤可能會影響到賬號被鎖，所以Log必須保持正確
                                                _dc.FinApp_SetProcessAppsLoginInfoDtl(_pBaseJson, JsonConvert.SerializeObject(_setRequestIdModel), 0, pRt.pAppType, ref _appsLoginInfoDtl_ErrCode, ref _appsLoginInfoDtl_ErrMsg);

                                                if (_appsLoginInfoDtl_ErrCode != (int)FinanceErrorCode.NoError) {
                                                    _errCode = _appsLoginInfoDtl_ErrCode;
                                                    _errMsg = _appsLoginInfoDtl_ErrMsg;
                                                }

                                                //一次性密碼認證之後就不可以再用了
                                                SetApiAuthDone(pRt.pRequestId, "", _errCode == (int)FinanceErrorCode.NoError ? 'Y' : 'N', JsonConvert.SerializeObject(pRt), pRt.pAppType, ref _apiDone_ErrCode, ref _apiDone_ErrMsg);
                                                #endregion
                                                break;
                                            case "APPS_TEL_FIRST_LOGIN":
                                                #region APPS_TEL_FIRST_LOGIN
                                                //_appsPassword = API_Cryptography.Decrypt(__privatekey_FinanceApps, pRt.pAppsPassword);
                                                _appsPassword = pRt.pAppsPassword;
                                                _getTelAgent = _dc.FinApp_GetLoginTelUser(pRt.pDialCode, pRt.pTel, pRt.pAppsId, "", pRt.pAppType).ToList().FirstOrDefault();

                                                if (_getTelAgent != null) {
                                                    bool _isCorrectPassword = false;//判斷密碼是否正確，條件是密碼一樣，並且AppsStatus="A"
                                                    List<FinAppTelLoginModel> _rtnLst = new List<FinAppTelLoginModel>();
                                                    _checkPassword = FinanceAppsLoginPasswordVerify(_appsPassword, _getTelAgent.AppsPassword);

                                                    if (_isCorrectPassword == false && _checkPassword && _getTelAgent.AppsStatus == "A") {
                                                        _isCorrectPassword = true;
                                                    }

                                                    _rtnLst.Add(new FinAppTelLoginModel() {
                                                        AppsStatus = _getTelAgent.AppsStatus,
                                                        IsPrivatePwdSet = _getTelAgent.IsPrivatePwdSet ?? string.Empty,
                                                        IsAcceptAgreement = _getTelAgent.IsAcceptAgreement ?? string.Empty,
                                                        //NeedSpecialOTP = _item.NeedSpecialOTP ?? string.Empty
                                                        NeedResignTC = _getTelAgent.NeedResignTC,
                                                        RoutingKeySuffix = _getTelAgent.RoutingKeySuffix,
                                                    });


                                                    //密碼正確才需要返回Lst
                                                    if (_isCorrectPassword) {
                                                        _rp.Data = JsonConvert.SerializeObject(_rtnLst);
                                                    } else {
                                                        _errCode = (int)FinanceErrorCode.ERR_INCORRECT_PASSWORD;
                                                        _errMsg = FinanceErrorCode.ERR_INCORRECT_PASSWORD.ToString();
                                                    }
                                                } else {
                                                    _errCode = (int)FinanceErrorCode.ERR_TEL_NOT_EXISTS;
                                                    _errMsg = FinanceErrorCode.ERR_TEL_NOT_EXISTS.ToString();
                                                }

                                                _setRequestIdModel = new FinAppSetProcessAppsLoginInfoDtlModel() {
                                                    AppsId = pRt.pAppsId,
                                                    DialCode = pRt.pDialCode,
                                                    Tel = pRt.pTel,
                                                    LoginStatus = (_errCode == (int)FinanceErrorCode.NoError) ? "SUCCESS" : "FAIL",
                                                    ApiName = "setVerifyAllPass",
                                                    ApiRequestStr = JsonConvert.SerializeObject(pRt),
                                                    ErrCode = _errCode ?? 0,
                                                    ErrMsg = _errMsg
                                                };

                                                //將登錄的信息Log到AppsLoginInfoDtl，因為如果是密碼錯誤可能會影響到賬號被鎖，所以Log必須保持正確
                                                _dc.FinApp_SetProcessAppsLoginInfoDtl(_pBaseJson, JsonConvert.SerializeObject(_setRequestIdModel), 0, pRt.pAppType, ref _appsLoginInfoDtl_ErrCode, ref _appsLoginInfoDtl_ErrMsg);

                                                if (_appsLoginInfoDtl_ErrCode != (int)FinanceErrorCode.NoError) {
                                                    _errCode = _appsLoginInfoDtl_ErrCode;
                                                    _errMsg = _appsLoginInfoDtl_ErrMsg;
                                                }

                                                //一次性密碼認證之後就不可以再用了
                                                SetApiAuthDone(pRt.pRequestId, "", _errCode == (int)FinanceErrorCode.NoError ? 'Y' : 'N', JsonConvert.SerializeObject(pRt), pRt.pAppType, ref _apiDone_ErrCode, ref _apiDone_ErrMsg);
                                                #endregion
                                                break;
                                            case "OTP_LOGIN":
                                                #region OTP_LOGIN
                                                bool _checkPrivatePassword = false;
                                                bool _isPrivate = false;

                                                //_appsPassword = API_Cryptography.Decrypt(__privatekey_FinanceApps, pRt.pAppsPassword);
                                                _appsPassword = pRt.pAppsPassword;
                                                _getTelAgent = _dc.FinApp_GetLoginTelUser(pRt.pDialCode, pRt.pTel, pRt.pAppsId, "", pRt.pAppType).ToList().FirstOrDefault();

                                                if (_getTelAgent != null) {
                                                    bool _isCorrectPassword = false;//判斷密碼是否正確，條件是密碼一樣，並且AppsStatus="A"
                                                    List<FinAppTelLoginModel> _rtnLst = new List<FinAppTelLoginModel>();

                                                    _checkPassword = FinanceAppsLoginPasswordVerify(_appsPassword, _getTelAgent.AppsPassword);
                                                    _checkPrivatePassword = FinanceAppsLoginPasswordVerify(_appsPassword, _getTelAgent.AppsPrivatePassword);

                                                    if (_isCorrectPassword == false && (_checkPrivatePassword || _checkPassword) && _getTelAgent.AppsStatus == "A") {
                                                        _isCorrectPassword = true;
                                                    }


                                                    //Check that it is a private pwd or not.
                                                    if (!string.IsNullOrEmpty(_appsPassword)) {
                                                        bool _checkCurAgentPrivatePassword = FinanceAppsLoginPasswordVerify(_appsPassword, _getTelAgent.AppsPrivatePassword);
                                                        if (_checkCurAgentPrivatePassword) {
                                                            _isPrivate = true;
                                                        }
                                                    }

                                                    _rtnLst.Add(new FinAppTelLoginModel() {
                                                        AppsStatus = _getTelAgent.AppsStatus,
                                                        IsPrivatePwdSet = _getTelAgent.IsPrivatePwdSet ?? string.Empty,
                                                        IsAcceptAgreement = _getTelAgent.IsAcceptAgreement ?? string.Empty,
                                                        //NeedSpecialOTP = _item.NeedSpecialOTP ?? string.Empty
                                                        NeedResignTC = _getTelAgent.NeedResignTC,
                                                        RoutingKeySuffix = _getTelAgent.RoutingKeySuffix,
                                                    });



                                                    //密碼正確才需要返回Lst
                                                    if (_isCorrectPassword) {
                                                        FinAppOTPLoginModel _otpRp = new FinAppOTPLoginModel();
                                                        _otpRp.IsPrivate = _isPrivate;
                                                        _otpRp.DataList = _rtnLst;

                                                        _rp.Data = JsonConvert.SerializeObject(_otpRp);
                                                    } else {
                                                        _errCode = (int)FinanceErrorCode.ERR_INCORRECT_PASSWORD;
                                                        _errMsg = FinanceErrorCode.ERR_INCORRECT_PASSWORD.ToString();
                                                    }
                                                } else {
                                                    _errCode = (int)FinanceErrorCode.ERR_TEL_NOT_EXISTS;
                                                    _errMsg = FinanceErrorCode.ERR_TEL_NOT_EXISTS.ToString();
                                                }

                                                _setRequestIdModel = new FinAppSetProcessAppsLoginInfoDtlModel() {
                                                    AppsId = pRt.pAppsId,
                                                    DialCode = pRt.pDialCode,
                                                    Tel = pRt.pTel,
                                                    LoginStatus = (_errCode == (int)FinanceErrorCode.NoError) ? "SUCCESS" : "FAIL",
                                                    ApiName = "setVerifyAllPass",
                                                    ApiRequestStr = JsonConvert.SerializeObject(pRt),
                                                    ErrCode = _errCode ?? 0,
                                                    ErrMsg = _errMsg
                                                };

                                                //將登錄的信息Log到AppsLoginInfoDtl，因為如果是密碼錯誤可能會影響到賬號被鎖，所以Log必須保持正確
                                                _dc.FinApp_SetProcessAppsLoginInfoDtl(_pBaseJson, JsonConvert.SerializeObject(_setRequestIdModel), 0, pRt.pAppType, ref _appsLoginInfoDtl_ErrCode, ref _appsLoginInfoDtl_ErrMsg);

                                                if (_appsLoginInfoDtl_ErrCode != (int)FinanceErrorCode.NoError) {
                                                    _errCode = _appsLoginInfoDtl_ErrCode;
                                                    _errMsg = _appsLoginInfoDtl_ErrMsg;
                                                }

                                                //一次性密碼認證之後就不可以再用了
                                                SetApiAuthDone(pRt.pRequestId, "", _errCode == (int)FinanceErrorCode.NoError ? 'Y' : 'N', JsonConvert.SerializeObject(pRt), pRt.pAppType, ref _apiDone_ErrCode, ref _apiDone_ErrMsg);
                                                #endregion
                                                break;
                                            case "SET_PIT_REQUEST":
                                                #region SET_PIT_REQUEST

                                                if (_requestQueryData.pSFAppsSetPitRequestData != null && _requestQueryData.pSFAppsSetPitRequestData.Any() && _requestQueryData.pSFAppsSetPitRequestData.Count > 0) {

                                                    List<GetSysTableValue_ByItemCodeResult> _sysCompLst = _dc.GetSysTableValue_ByItemCode("SF_API_DEFAULT_COMP").ToList();
                                                    string _defaultComp = _sysCompLst.Select(s => s.ItemValue).FirstOrDefault();

                                                    int _defaultMainCompNo = !string.IsNullOrEmpty(_defaultComp) ? Int32.Parse(_defaultComp) : 97;

                                                    /* Start - Insert Appointment Records into  FinanceAppsPitRequest */

                                                    List<DataLivePitRequestModel> _dataList = new List<DataLivePitRequestModel>();

                                                    bool isCreate = false;

                                                    string _appCode = "";
                                                    bool _checkAppCode = false;

                                                    foreach (var item in _requestQueryData.pSFAppsSetPitRequestData) {
                                                        /* Handle Appointment Code */
                                                        List<GetFinanceAppsAppointmentCodeResult> _appCodeList = new List<GetFinanceAppsAppointmentCodeResult>();
                                                        var end = DateTimeOffset.UtcNow.Add(TimeSpan.FromSeconds(45));

                                                        while ((string.IsNullOrEmpty(_appCode) || _checkAppCode) && DateTimeOffset.UtcNow < end) {
                                                            _appCodeList = _dc.GetFinanceAppsAppointmentCode("").ToList();
                                                            _appCode = _appCodeList.FirstOrDefault()?.AppointmentCode;

                                                            _checkAppCode = _dataList.Where(s => s.wAppointmentCode == _appCode).Any();
                                                            if (_checkAppCode) {
                                                                _appCode = string.Empty;
                                                            }
                                                        }

                                                        /* Checking */
                                                        if (string.IsNullOrEmpty(item.TranType) || string.IsNullOrEmpty(item.AgentCodeIn) || string.IsNullOrEmpty(item.AgentName)) {
                                                            _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                                                            _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
                                                        }


                                                        bool _telContainsInt = item.CustTel.Any(char.IsDigit);
                                                        if (!_telContainsInt && !string.IsNullOrEmpty(item.CustTel)) {
                                                            _errCode = (int)FinanceErrorCode.ERR_INVALID_INPUT;
                                                            _errMsg = FinanceErrorCode.ERR_INVALID_INPUT.ToString();
                                                        }

                                                        if (item.RowID == 0) {
                                                            isCreate = true;
                                                        }

                                                        _dataList.Add(new DataLivePitRequestModel() {
                                                            wRowID = item.RowID >= 0 ? item.RowID : 0,
                                                            //wQRCodeID = string.Empty,
                                                            wRequestType = "APPOINTMENT",
                                                            wCreateAgentCodeIn = pRt.pAgentCodeIn ?? string.Empty,
                                                            wCreateDialCode = pRt.pDialCode ?? string.Empty,
                                                            wCreateTel = pRt.pTel ?? string.Empty,
                                                            wTitle = item.Title ?? string.Empty,
                                                            wCompNo = item.CompNo >= 0 ? item.CompNo : 0,
                                                            wCageCodeIn = item.CageCodeIn ?? string.Empty,
                                                            wAgentCodeIn = item.AgentCodeIn ?? string.Empty,
                                                            wAgentName = item.AgentName ?? string.Empty,
                                                            wCustReferRID = item.CustReferRID >= 0 ? item.CustReferRID : 0,
                                                            wCustName = item.CustName ?? string.Empty,
                                                            wCustTel = item.CustTel ?? string.Empty,
                                                            wLoginAppAgentCodeIn = item.LoginAgentCodeIn,
                                                            wTranType = item.TranType ?? string.Empty,
                                                            wSeqNo = item.SeqNo >= 1 ? item.SeqNo : 1,
                                                            wTableTranRID = item.TableTranRID >= 0 ? item.TableTranRID : 0,
                                                            wShowType = "A",
                                                            wCurrCode = item.CurrCode ?? string.Empty,
                                                            wAmt = item.Amt,
                                                            wResponseRemark = item.ResponseRemark ?? string.Empty,
                                                            wAppointmentCode = _appCode ?? string.Empty,
                                                            wAppointmentDT = item.AppointmentDT != null ? item.AppointmentDT : DateTime.MinValue,
                                                            wRequestID = pRt.pRequestId >= 0 ? pRt.pRequestId : 0,
                                                            wAuthAgentCodeIn = !string.IsNullOrEmpty(item.AuthAgentCodeIn) ? item.AuthAgentCodeIn : (pRt.pAgentCodeIn ?? string.Empty),
                                                            wIVRType = "MARY",
                                                            wIVRPwd = _IVRPassword ?? string.Empty,
                                                            wUUID = string.Empty,
                                                            //wTicketNumber = string.Empty,
                                                            wUpdBy = item.UpdBy >= 1 ? item.UpdBy : 1000000000
                                                        });

                                                        _appCode = "";
                                                        _checkAppCode = false;
                                                    }

                                                    string _pXML_dataList = JsonConvert.SerializeObject(_dataList);
                                                    List<Finance_SetPitRequestResult> _lst = new List<Finance_SetPitRequestResult>();

                                                    /* Checking */
                                                    if (isCreate) {
                                                        List<Finance_GetActiveAppointmentPitRequestListResult> _appPitReqLst = _dc.Finance_GetActiveAppointmentPitRequestList(pRt.pAgentCodeIn, pRt.pDialCode, pRt.pTel).ToList();
                                                        if (_appPitReqLst != null && _appPitReqLst.Any() && _appPitReqLst.Count > 0 && _appPitReqLst.FirstOrDefault().TotalActive > 0) {
                                                            _errCode = (int)FinanceErrorCode.ERR_ACTIVE_RECORD_ALREADY_EXISTS;
                                                            _errMsg = FinanceErrorCode.ERR_ACTIVE_RECORD_ALREADY_EXISTS.ToString();
                                                        }
                                                    }

                                                    if (_errCode == (int)FinanceErrorCode.NoError) {
                                                        _lst = _dc.Finance_SetPitRequest(_pXML_dataList, ref _errCode, ref _errMsg).ToList();
                                                    }
                                                    /* End - Insert Appointment Records into  FinanceAppsPitRequest */


                                                    /* Start - Set SetPitRequestApiAction */
                                                    if (_lst != null && _lst.Any() && _errCode == (int)FinanceErrorCode.NoError && _lst.FirstOrDefault() != null && _lst.FirstOrDefault()?.RowID != null) {

                                                        List<SFAppsSetPitRequestBaseModel> _baseData = new List<SFAppsSetPitRequestBaseModel>();
                                                        _baseData.Add(new SFAppsSetPitRequestBaseModel() {
                                                            TestMode = 0,
                                                            NonceToken = ""
                                                        });

                                                        List<SetPitRequestApiActionModel> _subData = new List<SetPitRequestApiActionModel>();
                                                        List<SetPitRequestApiActionReturnModel> _rt = new List<SetPitRequestApiActionReturnModel>();

                                                        foreach (var _pitRequestItem in _lst) {

                                                            _subData.Add(new SetPitRequestApiActionModel() {
                                                                RowID = _pitRequestItem.PitTranApiRid != null && _pitRequestItem.PitTranApiRid >= 0 ? (long)_pitRequestItem.PitTranApiRid : 0,
                                                                CompNo = _pitRequestItem.CompNo != null && _pitRequestItem.CompNo >= 0 ? (int)_pitRequestItem.CompNo : 0,
                                                                CageCodeIn = _pitRequestItem.CageCodeIn ?? string.Empty,
                                                                AgentCodeIn = _pitRequestItem.AgentCodeIn ?? string.Empty,
                                                                AuthAgentCodeIn = _pitRequestItem.AuthAgentCodeIn ?? string.Empty,
                                                                CustReferRID = _pitRequestItem.CustReferRID != null && _pitRequestItem.CustReferRID >= 0 ? (long)_pitRequestItem.CustReferRID : 0,
                                                                CustName = _pitRequestItem.CustName ?? string.Empty,
                                                                CustTel = _pitRequestItem.CustTel ?? string.Empty,
                                                                TranType = _pitRequestItem.TranType ?? string.Empty,
                                                                RecStatus = _pitRequestItem.RecStatus != null ? _pitRequestItem.RecStatus.ToString() : string.Empty,
                                                                ResponseRemark = _pitRequestItem.ResponseRemark ?? string.Empty,
                                                                IVRPwd = _IVRPassword ?? string.Empty,
                                                                SeqNo = _pitRequestItem.SeqNo != null && _pitRequestItem.SeqNo >= 1 ? (int)_pitRequestItem.SeqNo : 1,
                                                                ImportRID = _pitRequestItem.RowID,
                                                                IVRType = _pitRequestItem.IVRType ?? string.Empty,
                                                                AppointmentDT = _pitRequestItem.AppointmentDT != null ? (DateTime)_pitRequestItem.AppointmentDT : DateTime.MinValue,
                                                                RequestID = pRt.pRequestId >= 0 ? pRt.pRequestId : 0,
                                                                TableTranRID = _pitRequestItem.TableTranRID != null && _pitRequestItem.TableTranRID >= 0 ? (long)_pitRequestItem.TableTranRID : 0,
                                                                AppointmentCode = _pitRequestItem.AppointmentCode ?? string.Empty,
                                                                Title = _pitRequestItem.Title ?? string.Empty,
                                                                AppointmentContent = string.Empty,
                                                                CurrCode = _pitRequestItem.CurrCode ?? string.Empty,
                                                                Amt = _pitRequestItem.Amt != null ? (decimal)_pitRequestItem.Amt : 0,
                                                                LoginAppAgentCodeIn = _pitRequestItem.LoginAppAgentCodeIn ?? string.Empty,
                                                                UpdBy = _pitRequestItem.UpdBy != null && _pitRequestItem.UpdBy >= 1 ? (long)_pitRequestItem.UpdBy : 1000000000,
                                                                UpdDT = DateTime.Now,
                                                                AgentName = _pitRequestItem.AgentName ?? string.Empty
                                                            });

                                                            _rt.Add(new SetPitRequestApiActionReturnModel() {
                                                                UUID = _pitRequestItem.UUID,
                                                                RowID = _pitRequestItem.RowID
                                                            });

                                                        }

                                                        string _baseJSON = JsonConvert.SerializeObject(_baseData);
                                                        string _subDataJSON = JsonConvert.SerializeObject(_subData);

                                                        List<Finance_SetPitRequestApiActionResult> _rtn = _dc.Finance_SetPitRequestApiAction(_baseJSON, _subDataJSON, _defaultMainCompNo, 'Y', ref _errCode, ref _errMsg).ToList();

                                                        if (_rt != null && _rt.Any() && _errCode == (int)FinanceErrorCode.NoError) {
                                                            _rp.Data = JsonConvert.SerializeObject(_rt);
                                                        }

                                                    }

                                                    /* End - Set SetPitRequestApiAction */
                                                }
                                                SetApiAuthDone(pRt.pRequestId, "", _errCode == (int)FinanceErrorCode.NoError ? 'Y' : 'N', JsonConvert.SerializeObject(pRt), pRt.pAppType, ref _apiDone_ErrCode, ref _apiDone_ErrMsg);
                                                #endregion
                                                break;
                                            case "SET_PIT_REQUEST_NON_CHECKIN":
                                                #region SET_PIT_REQUEST_NON_CHECKIN
                                                List<GetSysTableValue_ByItemCodeResult> _sysCompList = _dc.GetSysTableValue_ByItemCode("SF_API_DEFAULT_COMP").ToList();
                                                string _sysDefaultComp = _sysCompList.Select(s => s.ItemValue).FirstOrDefault();

                                                int _mainCompNoNCheckIn = !string.IsNullOrEmpty(_sysDefaultComp) ? Int32.Parse(_sysDefaultComp) : 97;

                                                List<SFAppsSetPitRequestBaseModel> _baseDataNonCheckIn = new List<SFAppsSetPitRequestBaseModel>();
                                                _baseDataNonCheckIn.Add(new SFAppsSetPitRequestBaseModel() {
                                                    TestMode = 0,
                                                    NonceToken = ""
                                                });


                                                List<DataLivePitRequestModel> _pitRequestDataList = new List<DataLivePitRequestModel>();
                                                if (_requestQueryData.pSFAppsSetPitRequestNonCheckInData != null && _requestQueryData.pSFAppsSetPitRequestNonCheckInData.Any() && _requestQueryData.pSFAppsSetPitRequestNonCheckInData.Count > 0) {

                                                    /* Checking */
                                                    // Limit each agent request one active record only
                                                    List<Finance_GetActiveAppointmentPitRequestListResult> _appPitReqLst = _dc.Finance_GetActiveAppointmentPitRequestList(pRt.pAgentCodeIn, pRt.pDialCode, pRt.pTel).ToList();
                                                    if (_appPitReqLst != null && _appPitReqLst.Any() && _appPitReqLst.Count > 0 && _appPitReqLst.FirstOrDefault().TotalActive > 0) {
                                                        _errCode = (int)FinanceErrorCode.ERR_ACTIVE_RECORD_ALREADY_EXISTS;
                                                        _errMsg = FinanceErrorCode.ERR_ACTIVE_RECORD_ALREADY_EXISTS.ToString();
                                                    }


                                                    foreach (var _nonCheckinData in _requestQueryData.pSFAppsSetPitRequestNonCheckInData) {

                                                        if (!string.IsNullOrEmpty(_nonCheckinData.UUID)) {
                                                            string _tmpUUID = _nonCheckinData.UUID;

                                                            /* Get Current Live Pit Request List */
                                                            List<Finance_GetLivePitRequestDtlResult> _livePitLst = _dc.Finance_GetLivePitRequestDtl(_tmpUUID).ToList();

                                                            if (_livePitLst != null && _livePitLst.Any()) {
                                                                string _appCode = "";
                                                                bool _checkAppCode = false;

                                                                foreach (var _liveLstItem in _livePitLst) {

                                                                    /* Handle Appointment Code */
                                                                    List<GetFinanceAppsAppointmentCodeResult> _appCodeList = new List<GetFinanceAppsAppointmentCodeResult>();

                                                                    var end = DateTimeOffset.UtcNow.Add(TimeSpan.FromSeconds(45));
                                                                    while ((string.IsNullOrEmpty(_appCode) || _checkAppCode) && DateTimeOffset.UtcNow < end) {
                                                                        _appCodeList = _dc.GetFinanceAppsAppointmentCode("").ToList();
                                                                        _appCode = _appCodeList.FirstOrDefault()?.AppointmentCode;

                                                                        _checkAppCode = _pitRequestDataList.Where(s => s.wAppointmentCode == _appCode).Any();
                                                                        if (_checkAppCode) {
                                                                            _appCode = string.Empty;
                                                                        }
                                                                    }


                                                                    _pitRequestDataList.Add(new DataLivePitRequestModel() {
                                                                        wRowID = 0,
                                                                        //wQRCodeID = string.Empty,
                                                                        wRequestType = "APPOINTMENT",
                                                                        wCreateAgentCodeIn = pRt.pAgentCodeIn ?? string.Empty,
                                                                        wCreateDialCode = pRt.pDialCode ?? string.Empty,
                                                                        wCreateTel = pRt.pTel ?? string.Empty,
                                                                        wTitle = _nonCheckinData.Title ?? string.Empty,
                                                                        wCompNo = _nonCheckinData.CompNo,
                                                                        wCageCodeIn = _nonCheckinData.CageCodeIn ?? string.Empty,
                                                                        wAgentCodeIn = _liveLstItem.AgentCodeIn ?? string.Empty,
                                                                        wAgentName = _liveLstItem.AgentName ?? string.Empty,
                                                                        wCustReferRID = _liveLstItem.CustReferRID != null && _liveLstItem.CustReferRID >= 0 ? (long)_liveLstItem.CustReferRID : 0,
                                                                        wCustName = _liveLstItem.CustName ?? string.Empty,
                                                                        wCustTel = _liveLstItem.CustTel ?? string.Empty,
                                                                        wLoginAppAgentCodeIn = !string.IsNullOrEmpty(_liveLstItem.LoginAppAgentCodeIn) ? long.Parse(_liveLstItem.LoginAppAgentCodeIn) : 0,
                                                                        wTranType = _liveLstItem.TranType ?? string.Empty,
                                                                        wSeqNo = _liveLstItem.SeqNo != null && _liveLstItem.SeqNo >= 1 ? (int)_liveLstItem.SeqNo : 1,
                                                                        wTableTranRID = _liveLstItem.TableTranRID != null && _liveLstItem.TableTranRID >= 0 ? (long)_liveLstItem.TableTranRID : 0,
                                                                        wShowType = "A",
                                                                        wCurrCode = _liveLstItem.CurrCode ?? string.Empty,
                                                                        wAmt = _liveLstItem.Amt != null ? (decimal)_liveLstItem.Amt : 0,
                                                                        wResponseRemark = _liveLstItem.ResponseRemark ?? string.Empty,
                                                                        wAppointmentCode = _appCode ?? string.Empty,
                                                                        wAppointmentDT = _nonCheckinData.AppointmentDT,
                                                                        wRequestID = pRt.pRequestId >= 0 ? pRt.pRequestId : 0,
                                                                        wAuthAgentCodeIn = pRt.pAgentCodeIn ?? string.Empty,
                                                                        wIVRType = "MARY",
                                                                        wIVRPwd = _IVRPassword ?? string.Empty,
                                                                        wUUID = string.Empty,
                                                                        wImportUUID = _liveLstItem.UUID,
                                                                        //wTicketNumber = string.Empty,
                                                                        wUpdBy = 1000000000
                                                                    });

                                                                    _appCode = "";
                                                                    _checkAppCode = false;

                                                                }

                                                            } else {
                                                                _errCode = (int)FinanceErrorCode.ERR_ACTIVE_RECORDS_NOT_FOUND;
                                                                _errMsg = FinanceErrorCode.ERR_ACTIVE_RECORDS_NOT_FOUND.ToString();
                                                            }

                                                        } else {
                                                            _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                                                            _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
                                                        }
                                                    }

                                                    /* Insert Appointment Pit Request Data  */
                                                    if (_errCode == (int)FinanceErrorCode.NoError) {
                                                        if (_pitRequestDataList != null && _pitRequestDataList.Any() && _pitRequestDataList.Count > 5) {
                                                            _errCode = (int)FinanceErrorCode.ERR_OVER_LIMIT_RECORDS;
                                                            _errMsg = FinanceErrorCode.ERR_OVER_LIMIT_RECORDS.ToString();
                                                        } else {
                                                            string _pXML_dataList = JsonConvert.SerializeObject(_pitRequestDataList);
                                                            //Insert into SF Pit Request DB
                                                            List<Finance_SetPitRequestResult> _pitRequestRtnLst = _dc.Finance_SetPitRequest(_pXML_dataList, ref _errCode, ref _errMsg).ToList();

                                                            /* Start - Set SetPitRequestApiAction */
                                                            if (_pitRequestRtnLst != null && _pitRequestRtnLst.Any() && _errCode == (int)FinanceErrorCode.NoError && _pitRequestRtnLst.FirstOrDefault() != null && _pitRequestRtnLst.FirstOrDefault()?.RowID != null) {

                                                                List<SFAppsSetPitRequestBaseModel> _baseData = new List<SFAppsSetPitRequestBaseModel>();
                                                                _baseData.Add(new SFAppsSetPitRequestBaseModel() {
                                                                    TestMode = 0,
                                                                    NonceToken = ""
                                                                });

                                                                List<SetPitRequestApiActionModel> _subData = new List<SetPitRequestApiActionModel>();
                                                                List<SetPitRequestApiActionReturnModel> _rt = new List<SetPitRequestApiActionReturnModel>();
                                                                foreach (var _pitRequestItem in _pitRequestRtnLst) {
                                                                    _subData.Add(new SetPitRequestApiActionModel() {
                                                                        RowID = 0,
                                                                        CompNo = _pitRequestItem.CompNo != null && _pitRequestItem.CompNo >= 0 ? (int)_pitRequestItem.CompNo : 0,
                                                                        CageCodeIn = _pitRequestItem.CageCodeIn ?? string.Empty,
                                                                        AgentCodeIn = _pitRequestItem.AgentCodeIn ?? string.Empty,
                                                                        AuthAgentCodeIn = pRt.pAgentCodeIn ?? string.Empty,
                                                                        CustReferRID = _pitRequestItem.CustReferRID != null && _pitRequestItem.CustReferRID >= 0 ? (long)_pitRequestItem.CustReferRID : 0,
                                                                        CustName = _pitRequestItem.CustName ?? string.Empty,
                                                                        CustTel = _pitRequestItem.CustTel ?? string.Empty,
                                                                        TranType = _pitRequestItem.TranType ?? string.Empty,
                                                                        RecStatus = _pitRequestItem.RecStatus != null ? _pitRequestItem.RecStatus.ToString() : string.Empty,
                                                                        ResponseRemark = _pitRequestItem.ResponseRemark ?? string.Empty,
                                                                        IVRPwd = _IVRPassword ?? string.Empty,
                                                                        SeqNo = _pitRequestItem.SeqNo != null && _pitRequestItem.SeqNo >= 1 ? (int)_pitRequestItem.SeqNo : 1,
                                                                        ImportRID = _pitRequestItem.RowID,
                                                                        IVRType = _pitRequestItem.IVRType ?? string.Empty,
                                                                        AppointmentDT = _pitRequestItem.AppointmentDT != null ? (DateTime)_pitRequestItem.AppointmentDT : DateTime.MinValue,
                                                                        RequestID = pRt.pRequestId >= 0 ? pRt.pRequestId : 0,
                                                                        TableTranRID = _pitRequestItem.TableTranRID != null && _pitRequestItem.TableTranRID >= 0 ? (long)_pitRequestItem.TableTranRID : 0,
                                                                        AppointmentCode = _pitRequestItem.AppointmentCode ?? string.Empty,
                                                                        Title = _pitRequestItem.Title ?? string.Empty,
                                                                        AppointmentContent = string.Empty,
                                                                        CurrCode = _pitRequestItem.CurrCode ?? string.Empty,
                                                                        Amt = _pitRequestItem.Amt != null ? (decimal)_pitRequestItem.Amt : 0,
                                                                        LoginAppAgentCodeIn = _pitRequestItem.LoginAppAgentCodeIn ?? string.Empty,
                                                                        UpdBy = _pitRequestItem.UpdBy != null ? (long)_pitRequestItem.UpdBy : 1000000000,
                                                                        UpdDT = DateTime.Now,
                                                                        AgentName = _pitRequestItem.AgentName ?? string.Empty
                                                                    });

                                                                    _rt.Add(new SetPitRequestApiActionReturnModel() {
                                                                        UUID = _pitRequestItem.UUID,
                                                                        RowID = _pitRequestItem.RowID
                                                                    });
                                                                }

                                                                string _baseJSON = JsonConvert.SerializeObject(_baseData);
                                                                string _subDataJSON = JsonConvert.SerializeObject(_subData);

                                                                List<Finance_SetPitRequestApiActionResult> _setPitActionRtnLst = _dc.Finance_SetPitRequestApiAction(_baseJSON, _subDataJSON, _mainCompNoNCheckIn, 'Y', ref _errCode, ref _errMsg).ToList();

                                                                if (_rt != null && _rt.Any() && _errCode == (int)FinanceErrorCode.NoError) {
                                                                    _rp.Data = JsonConvert.SerializeObject(_rt);
                                                                }
                                                            }
                                                        }
                                                    }
                                                }
                                                SetApiAuthDone(pRt.pRequestId, "", _errCode == (int)FinanceErrorCode.NoError ? 'Y' : 'N', JsonConvert.SerializeObject(pRt), pRt.pAppType, ref _apiDone_ErrCode, ref _apiDone_ErrMsg);
                                                #endregion
                                                break;
                                            case "SET_TRANSFER_CENTRE":
                                                #region SET_TRANSFER_CENTRE
                                                string _FinAppsUpdateBy; //default agent code
                                                using (FinanceDataContext _dcMary = new FinanceDataContext(__csMary)) {
                                                    _dc.CommandTimeout = 180;
                                                    try {

                                                        List<GetSysTable_ByItemCodeResult> _rtnList = _dcMary.GetSysTable_ByItemCode("SYSTEM_USER_RID").ToList();
                                                        _FinAppsUpdateBy = _rtnList.Select(s => s.wValue).FirstOrDefault();

                                                        if (string.IsNullOrEmpty(_FinAppsUpdateBy)) {
                                                            _FinAppsUpdateBy = "1000000000";
                                                        }

                                                    } catch (Exception _ex) {
                                                        _errCode = (int)FinanceErrorCode.SystemFailed;
                                                        _errMsg = "Update User Not Found" + _ex.Message;
                                                    } finally { _FinAppsUpdateBy = "1000000000"; }
                                                }

                                                List<SetTransferModel> _fromData = new List<SetTransferModel>();
                                                List<SetTransferModel> _toData = new List<SetTransferModel>();
                                                List<SetTransferModel> _previewData = new List<SetTransferModel>();
                                                List<TransferReceiverModel> _receiverData = new List<TransferReceiverModel>();

                                                string _agentCodeInFrom = !string.IsNullOrEmpty(_requestQueryData.pAgentCodeIn) ? _requestQueryData.pAgentCodeIn : "0";
                                                string _agnetCNameFrom = string.Empty;
                                                string _agentCodeInFromAuth = string.Empty;
                                                string _agnetCNameFromAuth = string.Empty;
                                                string _agentCodeInTo = string.Empty;
                                                string _agnetCNameTo = string.Empty;

                                                List<FinApp_GetLoginTelAgentListResult> _getLoginTelAgentlst = _dc.FinApp_GetLoginTelAgentList(pRt.pDialCode, pRt.pTel).ToList();
                                                if (_getLoginTelAgentlst.Count > 0) {
                                                    List<string> _agentCodeInList = new List<string>();
                                                    foreach (var item in _getLoginTelAgentlst) {
                                                        _agentCodeInList.Add(item.AgentCodeIn);
                                                    }

                                                    string _agentCodeIns = JsonConvert.SerializeObject(_agentCodeInList);

                                                    string _validAgentCodeInList = string.Empty;
                                                    // CheckAgentPermission from dotnet core api
                                                    Supreme_CheckAgentPermissionRt _crt = new Supreme_CheckAgentPermissionRt() {
                                                        BaseRequest = new BaseRequestModel() {
                                                            MacAddress = "MacAddress",
                                                            IpAddr = "IpAddr",
                                                            Datetime = DateTime.Now,
                                                            UpdBy = 0,
                                                            LastUpdDt = null,
                                                            AppType = pRt.pAppType,
                                                        },
                                                        AgentCodeInJson = _agentCodeIns,
                                                        DialCode = pRt.pDialCode,
                                                        Tel = pRt.pTel,
                                                        Permission = "Transfer"
                                                    };
                                                    string _supremeEndPoint = _dc.GetSysTableValue_ByItemCode("SUPREME_CORE_API_URL").Select(s => s.ItemValue).FirstOrDefault();
                                                    Supreme_CheckAgentPermissionResult _permissionRp = RollsMary.Share.Utils.CallApi<Supreme_CheckAgentPermissionResult>(_supremeEndPoint, "/sunsupreme/v1/AgentInfo/check_agent_permission", _crt);
                                                    Logging("SetVerifyAllPass Transfer (Supreme_CheckAgentPermission_core)", _now, JsonConvert.SerializeObject(_crt), JsonConvert.SerializeObject(_permissionRp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);

                                                    if (_permissionRp != null && _permissionRp.BaseRp != null && _permissionRp.BaseRp.ErrCode != "0") {
                                                        _errCode = Int32.Parse(_permissionRp.BaseRp.ErrCode);
                                                        _errMsg = _permissionRp.BaseRp.ErrMsg;
                                                    } else if (_permissionRp.Result[0].agentExternalIds == null) {
                                                        _errCode = (int)FinanceErrorCode.ERR_PERMISSION_DENIED;
                                                        _errMsg = FinanceErrorCode.ERR_PERMISSION_DENIED.ToString();
                                                    } else {
                                                        _validAgentCodeInList = JsonConvert.SerializeObject(_permissionRp.Result[0].agentExternalIds);

                                                        // Get Agent & Auth Data By AgentCodeIn
                                                        List<Finance_GetAgentAuthByAgentCodeInResult> _rtnFAgentAuthList = _dc.Finance_GetAgentAuthByAgentCodeIn(_agentCodeInFrom, ref _errCode, ref _errMsg).ToList();
                                                        if (_rtnFAgentAuthList != null && _rtnFAgentAuthList.Any()) {

                                                            foreach (var item in _rtnFAgentAuthList) {
                                                                if (item.wType == "AUTH") {
                                                                    _agentCodeInFromAuth = item.wAgentCodeIn;
                                                                    _agnetCNameFromAuth = item.wAgentCName;
                                                                } else if (item.wType == "AGENT") {
                                                                    _agentCodeInFrom = item.wAgentCodeIn;
                                                                    _agnetCNameFrom = item.wAgentCName;
                                                                }
                                                            }
                                                        } else {
                                                            // Get Agent Data By AgentCodeIn
                                                            List<Finance_GetAgentByAgentCodeInResult> _rtnFAgentList = _dc.Finance_GetAgentByAgentCodeIn(_agentCodeInFrom, ref _errCode, ref _errMsg).ToList();
                                                            if (_rtnFAgentList != null && _rtnFAgentList.Any()) {
                                                                _agentCodeInFrom = _rtnFAgentList.FirstOrDefault()?.AgentCodeIn;
                                                                _agnetCNameFrom = _rtnFAgentList.FirstOrDefault()?.CName;
                                                            }
                                                        }

                                                        // Prepare Transfer Centre Data
                                                        foreach (var item in _requestQueryData.pSFAppsSetTransferCentreData) {
                                                            //Transfer From Data
                                                            _fromData.Add(new SetTransferModel() {
                                                                wAgentCodeIn = _agentCodeInFrom ?? string.Empty,
                                                                wAgentCodeIn_Auth = string.IsNullOrEmpty(_agentCodeInFromAuth) ? _agentCodeInFrom : _agentCodeInFromAuth,
                                                                wCName = _agnetCNameFrom ?? string.Empty,
                                                                wCName_Auth = string.IsNullOrEmpty(_agnetCNameFromAuth) ? _agnetCNameFrom : _agnetCNameFromAuth,
                                                                wAmount = item.wAmount,
                                                                wCurrCode = item.wCurrCode ?? string.Empty,
                                                                wUpdBy = long.Parse(_FinAppsUpdateBy),
                                                                wAuthBy = long.Parse(_FinAppsUpdateBy)
                                                            });

                                                            //Transfer To Data
                                                            if (item != null && item.Sub_Data != null && item.Sub_Data.Count > 0) {
                                                                foreach (var Subitem in item.Sub_Data) {
                                                                    // Get Agent Data By AgentCodeIn
                                                                    _agentCodeInTo = !string.IsNullOrEmpty(Subitem.wAgentCodeIn) ? Subitem.wAgentCodeIn : "0";


                                                                    List<Finance_GetAgentByAgentCodeInResult> _rtnTAgentList = _dc.Finance_GetAgentByAgentCodeIn(_agentCodeInTo, ref _errCode, ref _errMsg).ToList();
                                                                    if (_rtnTAgentList != null && _rtnTAgentList.Any()) {
                                                                        _agentCodeInTo = _rtnTAgentList.FirstOrDefault()?.AgentCodeIn;
                                                                        _agnetCNameTo = _rtnTAgentList.FirstOrDefault()?.CName;
                                                                    }

                                                                    _toData.Add(new SetTransferModel() {
                                                                        wAgentCodeIn = _agentCodeInTo ?? string.Empty,
                                                                        wCName = _agnetCNameTo ?? string.Empty,
                                                                        wAmount = Subitem.wAmount,
                                                                        wCurrCode = Subitem.wCurrCode ?? string.Empty,
                                                                        wLocation = Subitem.wLocation ?? string.Empty
                                                                    });

                                                                    _previewData.Add(new SetTransferModel() {
                                                                        wAgentCodeIn = _agentCodeInTo ?? string.Empty,
                                                                        wAmount = Subitem.wAmount,
                                                                        wCurrCode = Subitem.wCurrCode ?? string.Empty,
                                                                        wLocation = Subitem.wLocation ?? string.Empty
                                                                    });

                                                                    _receiverData.Add(new TransferReceiverModel() {
                                                                        wAgentCodeDisplay = _rtnTAgentList.FirstOrDefault()?.AgentCodeDisplay
                                                                    });


                                                                }

                                                            } else {
                                                                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                                                                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString() + "Set Transfer Centre Data Sub_Data";
                                                            }
                                                        }

                                                    }

                                                    List<FinApp_SetTransferCentreResult> _transferCentreResultLst = new List<FinApp_SetTransferCentreResult>();
                                                    List<Share.Models.SMS.SMSTransferCentreModel> _transferCentreModel = new List<Share.Models.SMS.SMSTransferCentreModel>();

                                                    string _pJSON_fm = JsonConvert.SerializeObject(_fromData);
                                                    string _pJSON_to = JsonConvert.SerializeObject(_toData);
                                                    string _pJSON_preview = JsonConvert.SerializeObject(_previewData);
                                                    string _tel = !string.IsNullOrEmpty(_requestQueryData.pTel) ? _requestQueryData.pTel : "0";
                                                    string _dialCode = !string.IsNullOrEmpty(_requestQueryData.pDialCode) ? _requestQueryData.pDialCode : "0";


                                                    if (_errCode == (int)FinanceErrorCode.NoError) {
                                                        long? _historyID = 0;
                                                        _transferCentreResultLst = _dc.FinApp_SetTransferCentre(pRt.pLicenseKey, _pJSON_fm, _pJSON_to, _pJSON_preview, pRt.pRequestId, _dialCode, _tel, pRt.pAppType, ref _historyID, ref _errCode, ref _errMsg).ToList();

                                                        var _requestItem = _requestQueryData?.pSFAppsSetTransferCentreData?.FirstOrDefault();

                                                        #region Push Notification
                                                        try {
                                                            var _msg = "";
                                                            if (_requestQueryData != null && !string.IsNullOrEmpty(_requestItem.rclanguageCd)) {
                                                                string _targetResiver = _receiverData?.FirstOrDefault()?.wAgentCodeDisplay.ToString() ?? "";
                                                                var _fromVal = _fromData?.FirstOrDefault();

                                                                var _amt = _fromVal.wAmount != null && _fromVal.wAmount > 0 ? (_fromVal.wAmount / 10000) : 0;

                                                                if (_transferCentreResultLst != null && _transferCentreResultLst.Count > 0 && !string.IsNullOrEmpty(_transferCentreResultLst.FirstOrDefault().wGuid)) {
                                                                    switch (_requestItem?.rclanguageCd) {
                                                                        case "TH":
                                                                            if (_receiverData.Count == 1) {
                                                                                _msg = "คุณโอนเงิน " + _fromVal.wCurrCode + _amt + "เป็น" + _targetResiver + "สำเร็จแล้ว";
                                                                            } else {
                                                                                _msg = "คุณมี" + _receiverData.Count + "โอนสำเร็จ";
                                                                            }
                                                                            break;
                                                                        case "ENG":
                                                                            if (_receiverData.Count == 1) {
                                                                                _msg = "You have successfully transferred " + _fromVal.wCurrCode + _fromVal.wAmount + " to account " + _targetResiver;
                                                                            } else {
                                                                                _msg = "You have " + _receiverData.Count + " successful transfers";
                                                                            }
                                                                            break;
                                                                        case "JPN":
                                                                            if (_receiverData.Count == 1) {
                                                                                _msg = _fromVal.wCurrCode + _fromVal.wAmount + "の送金に成功しました" + _targetResiver;
                                                                            } else {
                                                                                _msg = _receiverData.Count + "つの送金に成功しました";
                                                                            }
                                                                            break;
                                                                        case "CHN":
                                                                            if (_receiverData.Count == 1) {
                                                                                _msg = "您已成功转账" + _fromVal.wCurrCode + _amt + "万至户口" + _targetResiver;
                                                                            } else {
                                                                                _msg = "你有" + _receiverData.Count + "笔成功转账";
                                                                            }
                                                                            break;
                                                                        case "KOR":
                                                                            if (_receiverData.Count == 1) {
                                                                                _msg = _fromVal.wCurrCode + _amt + "을 " + _targetResiver + " 계정으로 이체했습니다.";
                                                                            } else {
                                                                                _msg = _receiverData.Count + "성공적인 전송이 있습니다.";
                                                                            }
                                                                            break;
                                                                        default:
                                                                            if (_receiverData.Count == 1) {
                                                                                _msg = "你已成功轉賬" + _fromVal.wCurrCode + _amt + "萬至戶口" + _targetResiver;
                                                                            } else {
                                                                                _msg = "你有" + _receiverData.Count + "筆成功轉賬";
                                                                            }
                                                                            break;
                                                                    }
                                                                } else {
                                                                    switch (_requestItem?.rclanguageCd) {
                                                                        case "TH":
                                                                            if (_receiverData.Count == 1) {
                                                                                _msg = "การโอนเงิน " + _fromVal.wCurrCode + _fromVal.wAmount + " ของคุณล้มเหลว";
                                                                            } else {
                                                                                _msg = "คุณมี" + _receiverData.Count + "การโอนล้มเหลว";
                                                                            }
                                                                            break;
                                                                        case "ENG":
                                                                            if (_receiverData.Count == 1) {
                                                                                _msg = "Unable to transfer " + _fromVal.wCurrCode + _fromVal.wAmount + "to  " + _targetResiver;
                                                                            } else {
                                                                                _msg = "You have " + _receiverData.Count + " failed transfers";
                                                                            }
                                                                            break;
                                                                        case "JPN":
                                                                            if (_receiverData.Count == 1) {
                                                                                _msg = _fromVal.wCurrCode + _fromVal.wAmount + "の送金に失敗しました";
                                                                            } else {
                                                                                _msg = _receiverData.Count + "つの送金に失敗しました";
                                                                            }
                                                                            break;
                                                                        case "CHN":
                                                                            if (_receiverData.Count == 1) {
                                                                                _msg = "你转账至" + _targetResiver + _fromVal.wCurrCode + _amt + "萬已失败....";
                                                                            } else {
                                                                                _msg = "你有" + _receiverData.Count + "笔失败转账";
                                                                            }
                                                                            break;
                                                                        case "KOR":
                                                                            if (_receiverData.Count == 1) {
                                                                                _msg = _fromVal.wCurrCode + _fromVal.wAmount + " 이체 실패";
                                                                            } else {
                                                                                _msg = _receiverData.Count + "실패한 전송이 있습니다.";
                                                                            }
                                                                            break;
                                                                        default:
                                                                            if (_receiverData.Count == 1) {
                                                                                _msg = "你轉賬至" + _targetResiver + _fromVal.wCurrCode + _amt + "萬已失敗....";
                                                                            } else {
                                                                                _msg = "你有" + _receiverData.Count + "筆失敗轉賬";
                                                                            }
                                                                            break;
                                                                    }
                                                                }
                                                            }
                                                            var _rt = new AgentRocketChatMessageRt() {
                                                                appsId = pRt.pAppsId,
                                                                chatRoomId = _requestItem?.rcChatRoomId ?? "0",
                                                                messageId = _historyID?.ToString(),
                                                                languageCd = _requestItem?.rclanguageCd ?? "HKG",
                                                                message = _msg,
                                                                type = "transfer",
                                                                maryKey = _historyID?.ToString()
                                                            };
                                                            string _SFBOEndPoint = _dc.GetSysTableValue_ByItemCode("SFBO_API_URL").Select(s => s.ItemValue).FirstOrDefault();
                                                            AgentRocketChatMessageRp __arcmRp = RollsMary.Share.Utils.CallApi<AgentRocketChatMessageRp>(_SFBOEndPoint, "/api/mary/agent/chat/message", _rt, 5000, Share.Utils.CallApiMethod.POST);
                                                            Logging("SetVerifyAllPass (AgentRocketChatMessage)", _now, JsonConvert.SerializeObject(_rt), JsonConvert.SerializeObject(__arcmRp), __arcmRp.code == 0 ? 200 : 400, 0, "", __arcmRp.code, __arcmRp.message);

                                                        } catch (Exception _ex) {
                                                            _errCode = (int)FinanceErrorCode.SystemFailed;
                                                            _errMsg = _ex.Message;
                                                        }
                                                        #endregion

                                                        if (_errCode == (int)FinanceErrorCode.NoError && _transferCentreResultLst != null && _transferCentreResultLst.Count > 0 && _transferCentreResultLst.LastOrDefault() != null) {
                                                            //return Data
                                                            _rp.Data = JsonConvert.SerializeObject(_transferCentreResultLst);

                                                            //Handle Web SMS Centre
                                                            _transferCentreModel = _transferCentreResultLst.Select(s => s.CastWithPropertyNames<Share.Models.SMS.SMSTransferCentreModel>()).ToList();

                                                            Data.Infos.SMS.SMSInfo _smsInfo = new RollsMary.Data.Infos.SMS.SMSInfo();
                                                            _smsInfo.WebSMSCentre(_transferCentreModel);
                                                        }
                                                    } else {
                                                        _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                                                        _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString() + "Set Transfer Centre Data Sub_Data";
                                                    }
                                                }

                                                //一次性密碼認證之後就不可以再用了
                                                SetApiAuthDone(pRt.pRequestId, "", _errCode == (int)FinanceErrorCode.NoError ? 'Y' : 'N', JsonConvert.SerializeObject(pRt), pRt.pAppType, ref _apiDone_ErrCode, ref _apiDone_ErrMsg);
                                                #endregion
                                                break;
                                            case "SET_AGENT_PRIVATE_PERM":
                                                #region SET_AGENT_PRIVATE_PERM
                                                if (_requestQueryData != null) {
                                                    // Call Update Agent Private Permission
                                                    string _SFBOEndPointURL = _dc.GetSysTableValue_ByItemCode("SFBO_API_URL").Select(s => s.ItemValue).FirstOrDefault();

                                                    List<string> _appPrivatePermsLst = new List<string>();
                                                    if (_requestQueryData.pSFAppsSetAgentPrivatePermData != null && _requestQueryData.pSFAppsSetAgentPrivatePermData.Any() && _requestQueryData.pSFAppsSetAgentPrivatePermData.Count > 0) {
                                                        foreach (var item in _requestQueryData.pSFAppsSetAgentPrivatePermData) {
                                                            _appPrivatePermsLst.Add(item.permissions);
                                                        }
                                                    }

                                                    SetAgentPrivatePermissionRt _priPermRt = new SetAgentPrivatePermissionRt() {
                                                        countryDialingCd = pRt.pDialCode,
                                                        phoneNo = pRt.pTel,
                                                        permissions = _appPrivatePermsLst
                                                    };


                                                    SetAgentPermission _setAgentPrivatePermRtn = RollsMary.Share.Utils.CallApi<SetAgentPermission>(_SFBOEndPointURL, "/api/mary/agent/permission/private", _priPermRt, 5000, RollsMary.Share.Utils.CallApiMethod.POST);
                                                    Logging("SetVerifyAllPass (SetAgentPermission)", _now, JsonConvert.SerializeObject(_priPermRt), JsonConvert.SerializeObject(_setAgentPrivatePermRtn), _setAgentPrivatePermRtn.code == 0 ? 200 : 400, 0, "", _setAgentPrivatePermRtn.code, _setAgentPrivatePermRtn.message);
                                                    if (_setAgentPrivatePermRtn != null && !string.IsNullOrEmpty(_setAgentPrivatePermRtn.message)) {
                                                        _errCode = _setAgentPrivatePermRtn.code;
                                                        _errMsg = _setAgentPrivatePermRtn.message;
                                                    }
                                                }
                                                SetApiAuthDone(pRt.pRequestId, "", _errCode == (int)FinanceErrorCode.NoError ? 'Y' : 'N', JsonConvert.SerializeObject(pRt), pRt.pAppType, ref _apiDone_ErrCode, ref _apiDone_ErrMsg);
                                                #endregion
                                                break;
                                            case "SET_PRIVATE_PASSWORD":
                                                #region SET_PRIVATE_PASSWORD

                                                string _appsPrivatePwd = pRt.pNewAppsPrivatePassword;
                                                _getTelAgent = _dc.FinApp_GetLoginTelUser(pRt.pDialCode, pRt.pTel, pRt.pAppsId, "", pRt.pAppType).FirstOrDefault();
                                                if (_getTelAgent != null) {
                                                    if (_getTelAgent.AppsStatus == "A") {

                                                        _isSameAppsPassword = FinanceAppsLoginPasswordVerify(_appsPrivatePwd, _getTelAgent.AppsPassword);
                                                        if (!_isSameAppsPassword) {

                                                            _appsPrivatePwd = FinanceAppsLoginPasswordHash(_appsPrivatePwd);

                                                            _dc.FinApp_SetUserPrivateLoginPassword(pRt.pDialCode, pRt.pTel, _appsPrivatePwd, ref _errCode, ref _errMsg);

                                                            if (_errCode == (int)FinanceErrorCode.NoError) {

                                                                // Call Update Agent Private Permission
                                                                string _SFBOEndPoint = _dc.GetSysTableValue_ByItemCode("SFBO_API_URL").Select(s => s.ItemValue).FirstOrDefault();

                                                                List<string> _appPermissionsLst = new List<string>();
                                                                if (_requestQueryData.pSFAppsSetAgentPrivatePermData != null && _requestQueryData.pSFAppsSetAgentPrivatePermData.Any() && _requestQueryData.pSFAppsSetAgentPrivatePermData.Count > 0) {
                                                                    foreach (var item in _requestQueryData.pSFAppsSetAgentPrivatePermData) {
                                                                        _appPermissionsLst.Add(item.permissions);
                                                                    }
                                                                }

                                                                SetAgentPrivatePermissionRt _rt = new SetAgentPrivatePermissionRt() {
                                                                    countryDialingCd = pRt.pDialCode,
                                                                    phoneNo = pRt.pTel,
                                                                    permissions = _appPermissionsLst
                                                                };


                                                                SetAgentPermission _rtn = RollsMary.Share.Utils.CallApi<SetAgentPermission>(_SFBOEndPoint, "/api/mary/agent/permission/private", _rt, 5000, RollsMary.Share.Utils.CallApiMethod.POST);
                                                                Logging("SetVerifyAllPass (SetAgentPermission)", _now, JsonConvert.SerializeObject(_rt), JsonConvert.SerializeObject(_rtn), _rtn.code == 0 ? 200 : 400, 0, "", _rtn.code, _rtn.message);

                                                                if (_rtn != null && !string.IsNullOrEmpty(_rtn.message)) {
                                                                    _errCode = _rtn.code;
                                                                    _errMsg = _rtn.message;
                                                                }

                                                                SetApiAuthDone(pRt.pRequestId, "", _errCode == (int)FinanceErrorCode.NoError ? 'Y' : 'N', JsonConvert.SerializeObject(pRt), pRt.pAppType, ref _apiDone_ErrCode, ref _apiDone_ErrMsg);
                                                            }
                                                        } else {
                                                            _errCode = (int)FinanceErrorCode.ERR_SAME_AS_APPS_PASSWORD;
                                                            _errMsg = FinanceErrorCode.ERR_SAME_AS_APPS_PASSWORD.ToString();
                                                        }
                                                    } else {
                                                        _errCode = (int)FinanceErrorCode.ERR_AGENT_DISABLED;
                                                        _errMsg = FinanceErrorCode.ERR_AGENT_DISABLED.ToString();
                                                    }
                                                } else {
                                                    _errCode = (int)FinanceErrorCode.ERR_NO_RELATION_BETWEEN_TEL_AND_AGENT;
                                                    _errMsg = FinanceErrorCode.ERR_NO_RELATION_BETWEEN_TEL_AND_AGENT.ToString();
                                                }

                                                //一次性密碼認證之後就不可以再用了
                                                SetApiAuthDone(pRt.pRequestId, "", _errCode == (int)FinanceErrorCode.NoError ? 'Y' : 'N', JsonConvert.SerializeObject(pRt), pRt.pAppType, ref _apiDone_ErrCode, ref _apiDone_ErrMsg);

                                                #endregion
                                                break;
                                            case "RESET_PRIVATE_PASSWORD":
                                                #region RESET_PRIVATE_PASSWORD
                                                string _newAppsPrivatePassword = pRt.pNewAppsPrivatePassword;
                                                _getTelAgent = _dc.FinApp_GetLoginTelUser(pRt.pDialCode, pRt.pTel, pRt.pAppsId, "", pRt.pAppType).FirstOrDefault();
                                                if (_getTelAgent != null) {
                                                    if (_getTelAgent.AppsStatus == "A") {
                                                        _isSameAppsPassword = FinanceAppsLoginPasswordVerify(_newAppsPrivatePassword, _getTelAgent.AppsPassword);
                                                        if (!_isSameAppsPassword) {
                                                            _dbAppsPassword = FinanceAppsLoginPasswordHash(_newAppsPrivatePassword);
                                                            _dc.FinApp_SetUserPrivateLoginPassword(pRt.pDialCode, pRt.pTel, _dbAppsPassword, ref _errCode, ref _errMsg);
                                                        } else {
                                                            _errCode = (int)FinanceErrorCode.ERR_SAME_AS_APPS_PASSWORD;
                                                            _errMsg = FinanceErrorCode.ERR_SAME_AS_APPS_PASSWORD.ToString();
                                                        }
                                                    } else {
                                                        _errCode = (int)FinanceErrorCode.ERR_AGENT_DISABLED;
                                                        _errMsg = FinanceErrorCode.ERR_AGENT_DISABLED.ToString();
                                                    }
                                                } else {
                                                    _errCode = (int)FinanceErrorCode.ERR_NO_RELATION_BETWEEN_TEL_AND_AGENT;
                                                    _errMsg = FinanceErrorCode.ERR_NO_RELATION_BETWEEN_TEL_AND_AGENT.ToString();
                                                }


                                                //一次性密碼認證之後就不可以再用了
                                                SetApiAuthDone(pRt.pRequestId, "", _errCode == (int)FinanceErrorCode.NoError ? 'Y' : 'N', JsonConvert.SerializeObject(pRt), pRt.pAppType, ref _apiDone_ErrCode, ref _apiDone_ErrMsg);
                                                #endregion
                                                break;
                                            case "RESET_AGENT_LOGIN_PW":
                                                #region RESET_AGENT_LOGIN_PW
                                                if (!new string[] { "SET", "RESET" }.Contains(pRt.pActionType)) {
                                                    _errCode = (int)FinanceErrorCode.ERR_INVALID_INPUT;
                                                    _errMsg = FinanceErrorCode.ERR_INVALID_INPUT.ToString();
                                                } else if (pRt.pActionType == "RESET" && string.IsNullOrEmpty(pRt.pOldAppsPassword)) {
                                                    _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                                                    _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
                                                } else if (pRt.pActionType == "RESET" && !string.IsNullOrEmpty(pRt.pNewAppsPassword) && !string.IsNullOrEmpty(pRt.pOldAppsPassword) && (pRt.pNewAppsPassword == pRt.pOldAppsPassword)) {
                                                    _errCode = (int)FinanceErrorCode.ERR_SAME_AS_APPS_PASSWORD;
                                                    _errMsg = FinanceErrorCode.ERR_SAME_AS_APPS_PASSWORD.ToString();
                                                } else {

                                                    string _oldAppsPassword = string.Empty;

                                                    //string _newAppsPassword = API_Cryptography.Decrypt(__privatekey_FinanceApps, pRt.pNewAppsPassword);
                                                    string _newAppsPassword = pRt.pNewAppsPassword;
                                                    string _dbOrgAppsPassword = FinanceAppsLoginPasswordHash(_newAppsPassword);

                                                    _getTelAgent = _dc.FinApp_GetLoginTelUser(pRt.pDialCode, pRt.pTel, pRt.pAppsId, "", pRt.pAppType).FirstOrDefault();
                                                    if (_getTelAgent != null) {
                                                        if (_getTelAgent.AppsStatus == "A") {
                                                            if (pRt.pActionType == "RESET") {
                                                                //_oldAppsPassword = API_Cryptography.Decrypt(__privatekey_FinanceApps, pRt.pOldAppsPassword);
                                                                _oldAppsPassword = pRt.pOldAppsPassword;
                                                                _isSamePassword = FinanceAppsLoginPasswordVerify(_oldAppsPassword, _getTelAgent.AppsPassword);
                                                            } else {
                                                                _isSamePassword = true;
                                                            }

                                                            //check it is equal to private pwd or not
                                                            bool _chkPrivPwd = FinanceAppsLoginPasswordVerify(_newAppsPassword, _getTelAgent.AppsPrivatePassword);
                                                            if (_chkPrivPwd) {
                                                                _errCode = (int)FinanceErrorCode.ERR_SAME_AS_APPS_PRIVATE_PWD;
                                                                _errMsg = FinanceErrorCode.ERR_SAME_AS_APPS_PRIVATE_PWD.ToString();
                                                            } else if (_isSamePassword && _errCode == (int)FinanceErrorCode.NoError) {
                                                                _dc.FinApp_SetUserLoginPassword(pRt.pDialCode, pRt.pTel, _dbOrgAppsPassword, pRt.pAppType, ref _errCode, ref _errMsg);

                                                                if (_errCode == (int)FinanceErrorCode.NoError) {
                                                                    List<FinAppTelLoginModel> _rtnLst = new List<FinAppTelLoginModel>();

                                                                    _rtnLst.Add(new FinAppTelLoginModel() {
                                                                        AppsStatus = _getTelAgent.AppsStatus,
                                                                        //NeedSpecialOTP = _item.NeedSpecialOTP ?? string.Empty
                                                                    });

                                                                    _rp.Data = JsonConvert.SerializeObject(_rtnLst);

                                                                }
                                                            } else {
                                                                _errCode = (int)FinanceErrorCode.ERR_INCORRECT_OLD_PASSWORD;
                                                                _errMsg = FinanceErrorCode.ERR_INCORRECT_OLD_PASSWORD.ToString();
                                                            }
                                                        } else {
                                                            _errCode = (int)FinanceErrorCode.ERR_AGENT_DISABLED;
                                                            _errMsg = FinanceErrorCode.ERR_AGENT_DISABLED.ToString();
                                                        }
                                                    } else {
                                                        _errCode = (int)FinanceErrorCode.ERR_NO_RELATION_BETWEEN_TEL_AND_AGENT;
                                                        _errMsg = FinanceErrorCode.ERR_NO_RELATION_BETWEEN_TEL_AND_AGENT.ToString();
                                                    }


                                                }
                                                //一次性密碼認證之後就不可以再用了
                                                SetApiAuthDone(pRt.pRequestId, "", _errCode == (int)FinanceErrorCode.NoError ? 'Y' : 'N', JsonConvert.SerializeObject(pRt), pRt.pAppType, ref _apiDone_ErrCode, ref _apiDone_ErrMsg);
                                                #endregion
                                                break;
                                            case "BO_RESET_AGENT_PW":
                                                #region BO_RESET_AGENT_PW
                                                _setRequestIdModel = new FinAppSetProcessAppsLoginInfoDtlModel() {
                                                    AppsId = pRt.pAppsId,
                                                    DialCode = pRt.pDialCode,
                                                    Tel = pRt.pTel,
                                                    LoginStatus = (_errCode == (int)FinanceErrorCode.NoError) ? "SUCCESS" : "FAIL",
                                                    ApiName = "setVerifyAllPass",
                                                    ApiRequestStr = JsonConvert.SerializeObject(pRt),
                                                    ErrCode = _errCode ?? 0,
                                                    ErrMsg = _errMsg
                                                };

                                                //將登錄的信息Log到AppsLoginInfoDtl，因為如果是密碼錯誤可能會影響到賬號被鎖，所以Log必須保持正確
                                                _dc.FinApp_SetProcessAppsLoginInfoDtl(_pBaseJson, JsonConvert.SerializeObject(_setRequestIdModel), 0, pRt.pAppType, ref _appsLoginInfoDtl_ErrCode, ref _appsLoginInfoDtl_ErrMsg);

                                                if (_appsLoginInfoDtl_ErrCode != (int)FinanceErrorCode.NoError) {
                                                    _errCode = _appsLoginInfoDtl_ErrCode;
                                                    _errMsg = _appsLoginInfoDtl_ErrMsg;
                                                }


                                                //一次性密碼認證之後就不可以再用了
                                                SetApiAuthDone(pRt.pRequestId, "", 'Y', JsonConvert.SerializeObject(pRt), pRt.pAppType, ref _apiDone_ErrCode, ref _apiDone_ErrMsg);
                                                #endregion
                                                break;
                                            case "BO_TEMP_AGENT_PW":
                                                #region BO_TEMP_AGENT_PW
                                                _setRequestIdModel = new FinAppSetProcessAppsLoginInfoDtlModel() {
                                                    AppsId = pRt.pAppsId,
                                                    DialCode = pRt.pDialCode,
                                                    Tel = pRt.pTel,
                                                    LoginStatus = (_errCode == (int)FinanceErrorCode.NoError) ? "SUCCESS" : "FAIL",
                                                    ApiName = "setVerifyAllPass",
                                                    ApiRequestStr = JsonConvert.SerializeObject(pRt),
                                                    ErrCode = _errCode ?? 0,
                                                    ErrMsg = _errMsg
                                                };

                                                //將登錄的信息Log到AppsLoginInfoDtl，因為如果是密碼錯誤可能會影響到賬號被鎖，所以Log必須保持正確
                                                _dc.FinApp_SetProcessAppsLoginInfoDtl(_pBaseJson, JsonConvert.SerializeObject(_setRequestIdModel), 0, pRt.pAppType, ref _appsLoginInfoDtl_ErrCode, ref _appsLoginInfoDtl_ErrMsg);

                                                if (_appsLoginInfoDtl_ErrCode != (int)FinanceErrorCode.NoError) {
                                                    _errCode = _appsLoginInfoDtl_ErrCode;
                                                    _errMsg = _appsLoginInfoDtl_ErrMsg;
                                                }

                                                //一次性密碼認證之後就不可以再用了
                                                SetApiAuthDone(pRt.pRequestId, "", 'Y', JsonConvert.SerializeObject(pRt), pRt.pAppType, ref _apiDone_ErrCode, ref _apiDone_ErrMsg);
                                                #endregion
                                                break;
                                            case "IVR_PIN_VERIFY":
                                                #region IVR_PIN_VERIFY
                                                FinanceAppsSetIVRStatus(pRt.pSysFunction, _guid, _request.wIVRPwd, _IVRPasswordNew, _partialDigitStr, JsonConvert.SerializeObject(pRt), pRt.pRequestId, pRt.pLicenseKey, pRt.pAppType, ref _errCode, ref _errMsg);
                                                #endregion
                                                break;
                                            case "IVR_PIN_RESET":
                                                #region IVR_PIN_VERIFY
                                                FinanceAppsSetIVRStatus(pRt.pSysFunction, _guid, _request.wIVRPwd, _IVRPasswordNew, _partialDigitStr, JsonConvert.SerializeObject(pRt), pRt.pRequestId, pRt.pLicenseKey, pRt.pAppType, ref _errCode, ref _errMsg);
                                                #endregion
                                                break;
                                            case "FIRST_LOGIN_RESET_PW":
                                                #region FIRST_LOGIN_RESET_PW
                                                List<FinApp_GetLoginTelAgentListResult> _getLoginTelAgentLst = _dc.FinApp_GetLoginTelAgentList(pRt.pDialCode, pRt.pTel).ToList();
                                                List<FinAppGetLoginTelAgentListModel> _agentLst = new List<FinAppGetLoginTelAgentListModel>();

                                                if (_getLoginTelAgentLst != null && _getLoginTelAgentLst.Any()) {

                                                    List<Supreme_AgentInfo> _agents = new List<Supreme_AgentInfo>();
                                                    _getLoginTelAgentLst.ForEach(s => {
                                                        _agents.Add(s.CastWithPropertyNames<Supreme_AgentInfo>());
                                                    });
                                                    var agentInfoJson = JsonConvert.SerializeObject(_agents);

                                                    //get permission from dotnet core api
                                                    Supreme_AgentPermissionListRt _rt = new Supreme_AgentPermissionListRt() {
                                                        BaseRequest = new BaseRequestModel() {
                                                            MacAddress = "MacAddress",
                                                            IpAddr = "IpAddr",
                                                            Datetime = DateTime.Now,
                                                            UpdBy = 0,
                                                            LastUpdDt = null,
                                                            AppType = pRt.pAppType,
                                                        },
                                                        AgentJson = _agents,
                                                        DialCode = pRt.pDialCode,
                                                        Tel = pRt.pTel
                                                    };
                                                    string _supremeEndPoint = _dc.GetSysTableValue_ByItemCode("SUPREME_CORE_API_URL").Select(s => s.ItemValue).FirstOrDefault();
                                                    Supreme_GetAgentsPermissionListResult _agentPermissionList = RollsMary.Share.Utils.CallApi<Supreme_GetAgentsPermissionListResult>(_supremeEndPoint, "/sunsupreme/v1/AgentInfo/get_agent_permission_list", _rt);
                                                    Logging("GetLoginTelAgentList (Supreme_GetAgentsPermissionList_core)", _now, JsonConvert.SerializeObject(_rt), JsonConvert.SerializeObject(_agentPermissionList), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);

                                                    if (_agentPermissionList != null && _agentPermissionList.BaseRp != null && _agentPermissionList.BaseRp.ErrCode != "0") {
                                                        _errCode = Int32.Parse(_agentPermissionList.BaseRp.ErrCode);
                                                        _errMsg = _agentPermissionList.BaseRp.ErrMsg;
                                                    } else if (_agentPermissionList != null && _agentPermissionList.Result != null && _agentPermissionList.Result.Count > 0) { //have result
                                                        foreach (var _item in _getLoginTelAgentLst) {
                                                            List<string> _permissions = new List<string>();
                                                            _permissions = _agentPermissionList.Result.Where(x => x.AgentCodeIn == _item.AgentCodeIn).Select(y => y.FunctionCode).ToList();

                                                            _agentLst.Add(new FinAppGetLoginTelAgentListModel() {
                                                                ParentAgentCodeIn = _item.ParentAgentCodeIn,
                                                                ParentAgentCode_Old = _item.ParentAgentCode_Old,
                                                                ParentAgentCode = _item.ParentAgentCode,
                                                                ParentAgentCode_Display = _item.ParentAgentCode_Display,
                                                                ParentAgentCName = _item.ParentAgentCName,
                                                                AgentCodeIn = _item.AgentCodeIn,
                                                                AgentCode_Old = _item.AgentCode_Old,
                                                                AgentCode = _item.AgentCode,
                                                                AgentCode_Display = _item.AgentCode_Display,
                                                                AgentCName = _item.AgentCName,
                                                                AccountType = _item.AccountType,
                                                                AccountTypeCName = _item.AccountTypeCName,
                                                                Type = _item.Type,
                                                                IsPrivatePwdSet = _item.IsPrivatePwdSet,
                                                                AuthCode = _item.AuthCode,
                                                                AuthIdentity = _item.AuthIdentity,
                                                                Permissions = _permissions,
                                                            });
                                                        }
                                                        _rp.Data = JsonConvert.SerializeObject(_agentLst);
                                                    }
                                                } else {
                                                    _errCode = (int)FinanceErrorCode.ERR_AGENT_NOT_FOUND;
                                                    _errMsg = FinanceErrorCode.ERR_AGENT_NOT_FOUND.ToString();
                                                }
                                                #endregion
                                                break;
                                        }
                                        break;
                                    case "PBX_API":
                                        switch (pRt.pSysFunction) {
                                            case "APPS_FORGOT_PASSWORD":
                                                #region APPS_FORGOT_PASSWORD
                                                _setRequestIdModel = new FinAppSetProcessAppsLoginInfoDtlModel() {
                                                    AppsId = pRt.pAppsId,
                                                    DialCode = pRt.pDialCode,
                                                    Tel = pRt.pTel,
                                                    LoginStatus = (_errCode == (int)FinanceErrorCode.NoError) ? "SUCCESS" : "FAIL",
                                                    ApiName = "setVerifyAllPass",
                                                    ApiRequestStr = JsonConvert.SerializeObject(pRt),
                                                    ErrCode = _errCode ?? 0,
                                                    ErrMsg = _errMsg
                                                };

                                                //將登錄的信息Log到AppsLoginInfoDtl，因為如果是密碼錯誤可能會影響到賬號被鎖，所以Log必須保持正確
                                                _dc.FinApp_SetProcessAppsLoginInfoDtl(_pBaseJson, JsonConvert.SerializeObject(_setRequestIdModel), 0, pRt.pAppType, ref _appsLoginInfoDtl_ErrCode, ref _appsLoginInfoDtl_ErrMsg);

                                                if (_appsLoginInfoDtl_ErrCode != (int)FinanceErrorCode.NoError) {
                                                    _errCode = _appsLoginInfoDtl_ErrCode;
                                                    _errMsg = _appsLoginInfoDtl_ErrMsg;
                                                }


                                                //一次性密碼認證之後就不可以再用了
                                                SetApiAuthDone(pRt.pRequestId, "", 'Y', JsonConvert.SerializeObject(pRt), pRt.pAppType, ref _apiDone_ErrCode, ref _apiDone_ErrMsg);
                                                #endregion
                                                break;
                                        }
                                        break;
                                }
                            }
                        }
                    }

                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                    SetApiAuthDone(pRt.pRequestId, "", 'N', "pErrCode:" + _errCode.ToString() + ",pErrMsg:" + _errMsg + ",pRequest:" + JsonConvert.SerializeObject(pRt), pRt.pAppType, ref _apiDone_ErrCode, ref _apiDone_ErrMsg);
                }
            }
            //Encrypt Password before logging
            Share.Helper.SymCryptography _symCrptPw = new Share.Helper.SymCryptography(Share.Helper.SymCryptography.ServiceProviderEnum.AES);
            _symCrptPw.Salt = Lang.wSaltAppPassword;
            pRt.pAppsPassword = !string.IsNullOrEmpty(pRt.pAppsPassword) ? _symCrptPw.Encrypt(pRt.pAppsPassword) : string.Empty;
            pRt.pIVRPassword = !string.IsNullOrEmpty(pRt.pIVRPassword) ? _symCrptPw.Encrypt(pRt.pIVRPassword) : string.Empty;
            pRt.pIVRPasswordNew = !string.IsNullOrEmpty(pRt.pIVRPasswordNew) ? _symCrptPw.Encrypt(pRt.pIVRPasswordNew) : string.Empty;
            pRt.pAppsPrivatePassword = !string.IsNullOrEmpty(pRt.pAppsPrivatePassword) ? _symCrptPw.Encrypt(pRt.pAppsPrivatePassword) : string.Empty;
            pRt.pNewAppsPrivatePassword = !string.IsNullOrEmpty(pRt.pNewAppsPrivatePassword) ? _symCrptPw.Encrypt(pRt.pNewAppsPrivatePassword) : string.Empty;
            pRt.pOldAppsPassword = !string.IsNullOrEmpty(pRt.pOldAppsPassword) ? _symCrptPw.Encrypt(pRt.pOldAppsPassword) : string.Empty;
            pRt.pNewAppsPassword = !string.IsNullOrEmpty(pRt.pNewAppsPassword) ? _symCrptPw.Encrypt(pRt.pNewAppsPassword) : string.Empty;

            Logging("SetVerifyAllPass", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }

        public void SetProcessFinanceAppsAccountInfo(string pDialCode, string pTel, string pAgentCodeIn, string pActionType, string pActionStatus, string pAppType, ref int? pErrCode, ref string pErrMsg, ref long? pReturnRID) {
            try {
                using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                    _dc.Finance_SetAppsAccountInfo(pDialCode, pTel, pAgentCodeIn, pActionType, pActionStatus, pAppType, ref pErrCode, ref pErrMsg, ref pReturnRID);
                }
            } catch (Exception _ex) {
                pErrCode = (int)FinanceErrorCode.SystemFailed;
                pErrMsg = _ex.Message;
                Logging("SetProcessFinanceAppsAccountInfo", DateTime.UtcNow, string.Empty, string.Empty, pErrCode == 0 ? 200 : 400, 0, "", pErrCode, pErrMsg);
            }
        }
        #endregion

        #region 1.10 重設一次性密碼
        /// <summary>
        /// 1.10 Reset One Time Password 重設一次性密碼
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public ResetOneTimePasswordRp ResetOneTimePassword(ResetOneTimePasswordRt pRt) {
            ResetOneTimePasswordRp _rp = new ResetOneTimePasswordRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (string.IsNullOrEmpty(pRt.pLicenseKey) || string.IsNullOrEmpty(pRt.pSysSource) || (pRt.pBaseAppType != "MACAU" && pRt.pBaseAppType != "INTERNATIONAL")) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else if (pRt.pRequestId <= 0) {
                _errCode = (int)FinanceErrorCode.ERR_REQUESTID_NOT_EXISTS;
                _errMsg = FinanceErrorCode.ERR_REQUESTID_NOT_EXISTS.ToString() + " (RequestID: " + pRt.pRequestId + ")";
            } else {
                try {
                    using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;
                        _dc.Finance_ResetOneTimePassword(pRt.pLicenseKey, pRt.pSysSource, pRt.pRequestId, pRt.pBaseAppType, ref _errCode, ref _errMsg);
                    }
                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            Logging("ResetOneTimePassword", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 1.11 獲取戶口帳戶 (按搜索字符串)
        /// <summary>
        /// 1.11 Get Agent By Search Str 獲取戶口帳戶 (按搜索字符串)
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetAgentBySearchStrRp GetAgentBySearchStr(GetAgentBySearchStrRt pRt) {
            GetAgentBySearchStrRp _rp = new GetAgentBySearchStrRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (string.IsNullOrEmpty(pRt.pAgentCode)) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;

                        List<Finance_GetAgentBySearchStrResult> _getAgentAcclst = _dc.Finance_GetAgentBySearchStr(pRt.pAgentCode).ToList();

                        if (_getAgentAcclst != null && _getAgentAcclst.Any()) {
                            _rp = _getAgentAcclst.FirstOrDefault()?.CastWithPropertyNames<GetAgentBySearchStrRp>();
                        } else {
                            _errCode = (int)FinanceErrorCode.ERR_AGENT_NOT_FOUND;
                            _errMsg = FinanceErrorCode.ERR_AGENT_NOT_FOUND.ToString();
                        }
                    }

                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            Logging("GetAgentBySearchStr", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 1.12 跳過一次性密碼認證的確認
        /// <summary>
        /// 1.12 Set Skip Verify All Pass 跳過一次性密碼認證的確認
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public SetVerifyAllPassRp SetSkipVerifyAllPass(SetVerifyAllPassRt pRt) {
            SetVerifyAllPassRp _rp = new SetVerifyAllPassRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;
            int? _apiDone_ErrCode = 0;
            string _apiDone_ErrMsg = "";
            string _guid = string.Empty;

            string[] _FinacneAPPS_SysFunction_Lst = { "SET_PIT_REQUEST", "SET_PIT_REQUEST_NON_CHECKIN" };
            if (string.IsNullOrEmpty(pRt.pLicenseKey) || string.IsNullOrEmpty(pRt.pSysSource) || string.IsNullOrEmpty(pRt.pSysFunction) || (pRt.pAppType != "MACAU" && pRt.pAppType != "INTERNATIONAL") ||
                (pRt.pSysSource == "SFAPPS" && pRt.pSysFunction == "SET_PIT_REQUEST" && (string.IsNullOrEmpty(pRt.pAppsId) || string.IsNullOrEmpty(pRt.pDialCode) || string.IsNullOrEmpty(pRt.pTel) || string.IsNullOrEmpty(pRt.pAgentCodeIn))) ||
                (pRt.pSysSource == "SFAPPS" && pRt.pSysFunction == "SET_PIT_REQUEST_NON_CHECKIN" && (string.IsNullOrEmpty(pRt.pAppsId) || string.IsNullOrEmpty(pRt.pDialCode) || string.IsNullOrEmpty(pRt.pTel) || string.IsNullOrEmpty(pRt.pAgentCodeIn)))
            ) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else if (pRt.pRequestId <= 0) {
                _errCode = (int)FinanceErrorCode.ERR_REQUESTID_NOT_EXISTS;
                _errMsg = FinanceErrorCode.ERR_REQUESTID_NOT_EXISTS.ToString() + " (RequestID: " + pRt.pRequestId + ")";
            } else if (!(pRt.pSysSource == "SFAPPS" && _FinacneAPPS_SysFunction_Lst.Contains(pRt.pSysFunction))) {
                _errCode = (int)FinanceErrorCode.ERR_SYSSOURCE_AND_SYSFUNCTION_NOT_MATCH;
                _errMsg = FinanceErrorCode.ERR_SYSSOURCE_AND_SYSFUNCTION_NOT_MATCH.ToString();
            }

            if (pRt.pRequestId > 0 && _errCode == (int)FinanceErrorCode.NoError) {//因為有case,參數錯誤的情況下還要做相關的處理，例如有關IVR部分，如果有wGuid的話，參數錯誤要Close
                try {
                    using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;

                        Finance_GetRequestResult _request = _dc.Finance_GetRequest(pRt.pRequestId, pRt.pAppType).FirstOrDefault();
                        SetRequestIdRt _requestQueryData = null;

                        if (_request != null) {
                            _requestQueryData = JsonConvert.DeserializeObject<SetRequestIdRt>(_request.QueryStr);
                            _guid = _requestQueryData.pRefGuid;
                        } else {
                            _errCode = (int)FinanceErrorCode.ERR_REQUESTID_NOT_EXISTS;
                            _errMsg = FinanceErrorCode.ERR_REQUESTID_NOT_EXISTS.ToString();
                        }


                        //Check Request
                        if (_errCode == (int)FinanceErrorCode.NoError) {
                            BaseJsonModel _baseJsonModel = new BaseJsonModel() {
                                TestMode = 0,
                                NonceToken = "",
                                LastUpdDT = DateTime.UtcNow
                            };


                            SetVerifyAllPassModel _setVerifyAllPassJsonModel = new SetVerifyAllPassModel() {
                                LicenseKey = pRt.pLicenseKey,
                                RecType = pRt.pSysSource,
                                ProcessType = pRt.pSysFunction,
                                AppsId = pRt.pAppsId,
                                DialCode = pRt.pDialCode,
                                Tel = pRt.pTel,
                                AgentCodeIn = pRt.pAgentCodeIn,
                                AgentCodeIn_Auth = pRt.pAgentCodeIn_Auth,
                                RequestID = pRt.pRequestId,
                                QueryStr = JsonConvert.SerializeObject(pRt)
                            };

                            string _pBaseJson = JsonConvert.SerializeObject(_baseJsonModel);
                            string _pJson = JsonConvert.SerializeObject(_setVerifyAllPassJsonModel);
                            _dc.Finance_SetSkipVerifyAllPass(_pBaseJson, _pJson, 99, ref _errCode, ref _errMsg);
                        }

                        if (_request != null && _requestQueryData != null && _errCode == (int)FinanceErrorCode.NoError) {
                            switch (pRt.pSysSource) {
                                case "SFAPPS":
                                    FinAppSetProcessAppsLoginInfoDtlModel _setRequestIdModel = new FinAppSetProcessAppsLoginInfoDtlModel();

                                    switch (pRt.pSysFunction) {
                                        case "SET_PIT_REQUEST":
                                            #region SET_PIT_REQUEST

                                            if (_requestQueryData.pSFAppsSetPitRequestData != null && _requestQueryData.pSFAppsSetPitRequestData.Any() && _requestQueryData.pSFAppsSetPitRequestData.Count > 0) {

                                                List<GetSysTableValue_ByItemCodeResult> _sysCompLst = _dc.GetSysTableValue_ByItemCode("SF_API_DEFAULT_COMP").ToList();
                                                string _defaultComp = _sysCompLst.Select(s => s.ItemValue).FirstOrDefault();

                                                int _defaultMainCompNo = !string.IsNullOrEmpty(_defaultComp) ? Int32.Parse(_defaultComp) : 97;

                                                /* Start - Insert Appointment Records into  FinanceAppsPitRequest */

                                                List<DataLivePitRequestModel> _dataList = new List<DataLivePitRequestModel>();

                                                bool isCreate = false;

                                                string _appCode = "";
                                                bool _checkAppCode = false;

                                                foreach (var item in _requestQueryData.pSFAppsSetPitRequestData) {
                                                    /* Handle Appointment Code */
                                                    List<GetFinanceAppsAppointmentCodeResult> _appCodeList = new List<GetFinanceAppsAppointmentCodeResult>();
                                                    var end = DateTimeOffset.UtcNow.Add(TimeSpan.FromSeconds(45));

                                                    while ((string.IsNullOrEmpty(_appCode) || _checkAppCode) && DateTimeOffset.UtcNow < end) {
                                                        _appCodeList = _dc.GetFinanceAppsAppointmentCode("").ToList();
                                                        _appCode = _appCodeList.FirstOrDefault()?.AppointmentCode;

                                                        _checkAppCode = _dataList.Where(s => s.wAppointmentCode == _appCode).Any();
                                                        if (_checkAppCode) {
                                                            _appCode = string.Empty;
                                                        }
                                                    }

                                                    /* Checking */
                                                    if (string.IsNullOrEmpty(item.TranType) || string.IsNullOrEmpty(item.CurrCode) || string.IsNullOrEmpty(item.AgentCodeIn) || string.IsNullOrEmpty(item.AgentName)) {
                                                        _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                                                        _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
                                                    }


                                                    bool _telContainsInt = item.CustTel.Any(char.IsDigit);
                                                    if (!_telContainsInt && !string.IsNullOrEmpty(item.CustTel)) {
                                                        _errCode = (int)FinanceErrorCode.ERR_INVALID_INPUT;
                                                        _errMsg = FinanceErrorCode.ERR_INVALID_INPUT.ToString();
                                                    }

                                                    if (item.RowID == 0) {
                                                        isCreate = true;
                                                    }

                                                    _dataList.Add(new DataLivePitRequestModel() {
                                                        wRowID = item.RowID >= 0 ? item.RowID : 0,
                                                        wRequestType = "APPOINTMENT",
                                                        wCreateAgentCodeIn = pRt.pAgentCodeIn ?? string.Empty,
                                                        wCreateDialCode = pRt.pDialCode ?? string.Empty,
                                                        wCreateTel = pRt.pTel ?? string.Empty,
                                                        wTitle = item.Title ?? string.Empty,
                                                        wCompNo = item.CompNo >= 0 ? item.CompNo : 0,
                                                        wCageCodeIn = item.CageCodeIn ?? string.Empty,
                                                        wAgentCodeIn = item.AgentCodeIn ?? string.Empty,
                                                        wAgentName = item.AgentName ?? string.Empty,
                                                        wCustReferRID = item.CustReferRID >= 0 ? item.CustReferRID : 0,
                                                        wCustName = item.CustName ?? string.Empty,
                                                        wCustTel = item.CustTel ?? string.Empty,
                                                        wLoginAppAgentCodeIn = item.LoginAgentCodeIn,
                                                        wTranType = item.TranType ?? string.Empty,
                                                        wSeqNo = item.SeqNo >= 1 ? item.SeqNo : 1,
                                                        wTableTranRID = item.TableTranRID >= 0 ? item.TableTranRID : 0,
                                                        wShowType = "A",
                                                        wCurrCode = item.CurrCode ?? string.Empty,
                                                        wAmt = item.Amt,
                                                        wResponseRemark = item.ResponseRemark ?? string.Empty,
                                                        wAppointmentCode = _appCode ?? string.Empty,
                                                        wAppointmentDT = item.AppointmentDT != null ? item.AppointmentDT : DateTime.MinValue,
                                                        wRequestID = pRt.pRequestId >= 0 ? pRt.pRequestId : 0,
                                                        wAuthAgentCodeIn = !string.IsNullOrEmpty(item.AuthAgentCodeIn) ? item.AuthAgentCodeIn : (pRt.pAgentCodeIn ?? string.Empty),
                                                        wIVRType = string.Empty,
                                                        wIVRPwd = string.Empty,
                                                        wUUID = string.Empty,
                                                        wUpdBy = item.UpdBy != null && item.UpdBy >= 1 ? item.UpdBy : 1000000000
                                                    });

                                                    _appCode = "";
                                                    _checkAppCode = false;
                                                }

                                                string _pXML_dataList = JsonConvert.SerializeObject(_dataList);
                                                List<Finance_SetPitRequestResult> _lst = new List<Finance_SetPitRequestResult>();

                                                /* Checking */
                                                if (isCreate) {
                                                    List<Finance_GetActiveAppointmentPitRequestListResult> _appPitReqLst = _dc.Finance_GetActiveAppointmentPitRequestList(pRt.pAgentCodeIn, pRt.pDialCode, pRt.pTel).ToList();
                                                    if (_appPitReqLst != null && _appPitReqLst.Any() && _appPitReqLst.Count > 0 && _appPitReqLst.FirstOrDefault().TotalActive > 0) {
                                                        _errCode = (int)FinanceErrorCode.ERR_ACTIVE_RECORD_ALREADY_EXISTS;
                                                        _errMsg = FinanceErrorCode.ERR_ACTIVE_RECORD_ALREADY_EXISTS.ToString();
                                                    }
                                                }


                                                if (_errCode == (int)FinanceErrorCode.NoError) {
                                                    _lst = _dc.Finance_SetPitRequest(_pXML_dataList, ref _errCode, ref _errMsg).ToList();
                                                }
                                                /* End - Insert Appointment Records into  FinanceAppsPitRequest */


                                                /* Start - Set SetPitRequestApiAction */
                                                if (_lst != null && _lst.Any() && _errCode == (int)FinanceErrorCode.NoError && _lst.FirstOrDefault() != null && _lst.FirstOrDefault()?.RowID != null) {

                                                    List<SFAppsSetPitRequestBaseModel> _baseData = new List<SFAppsSetPitRequestBaseModel>();
                                                    _baseData.Add(new SFAppsSetPitRequestBaseModel() {
                                                        TestMode = 0,
                                                        NonceToken = ""
                                                    });


                                                    List<SetPitRequestApiActionModel> _subData = new List<SetPitRequestApiActionModel>();
                                                    List<SetPitRequestApiActionReturnModel> _rt = new List<SetPitRequestApiActionReturnModel>();

                                                    foreach (var _pitRequestItem in _lst) {

                                                        _subData.Add(new SetPitRequestApiActionModel() {
                                                            RowID = _pitRequestItem.PitTranApiRid != null && _pitRequestItem.PitTranApiRid >= 0 ? (long)_pitRequestItem.PitTranApiRid : 0,
                                                            CompNo = _pitRequestItem.CompNo != null && _pitRequestItem.CompNo >= 0 ? (int)_pitRequestItem.CompNo : 0,
                                                            CageCodeIn = _pitRequestItem.CageCodeIn ?? string.Empty,
                                                            AgentCodeIn = _pitRequestItem.AgentCodeIn ?? string.Empty,
                                                            AuthAgentCodeIn = _pitRequestItem.AuthAgentCodeIn ?? string.Empty,
                                                            CustReferRID = _pitRequestItem.CustReferRID != null && _pitRequestItem.CustReferRID >= 0 ? (long)_pitRequestItem.CustReferRID : 0,
                                                            CustName = _pitRequestItem.CustName ?? string.Empty,
                                                            CustTel = _pitRequestItem.CustTel ?? string.Empty,
                                                            TranType = _pitRequestItem.TranType ?? string.Empty,
                                                            RecStatus = _pitRequestItem.RecStatus != null ? _pitRequestItem.RecStatus.ToString() : string.Empty,
                                                            ResponseRemark = _pitRequestItem.ResponseRemark ?? string.Empty,
                                                            IVRPwd = string.Empty,
                                                            SeqNo = _pitRequestItem.SeqNo != null && _pitRequestItem.SeqNo >= 1 ? (int)_pitRequestItem.SeqNo : 1,
                                                            ImportRID = _pitRequestItem.RowID,
                                                            IVRType = _pitRequestItem.IVRType ?? string.Empty,
                                                            AppointmentDT = _pitRequestItem.AppointmentDT != null ? (DateTime)_pitRequestItem.AppointmentDT : DateTime.MinValue,
                                                            RequestID = pRt.pRequestId >= 0 ? pRt.pRequestId : 0,
                                                            TableTranRID = _pitRequestItem.TableTranRID != null && _pitRequestItem.TableTranRID >= 0 ? (long)_pitRequestItem.TableTranRID : 0,
                                                            AppointmentCode = _pitRequestItem.AppointmentCode ?? string.Empty,
                                                            Title = _pitRequestItem.Title ?? string.Empty,
                                                            AppointmentContent = string.Empty,
                                                            CurrCode = _pitRequestItem.CurrCode ?? string.Empty,
                                                            Amt = _pitRequestItem.Amt != null ? (decimal)_pitRequestItem.Amt : 0,
                                                            LoginAppAgentCodeIn = _pitRequestItem.LoginAppAgentCodeIn ?? string.Empty,
                                                            UpdBy = _pitRequestItem.UpdBy != null && _pitRequestItem.UpdBy >= 1 ? (long)_pitRequestItem.UpdBy : 1000000000,
                                                            UpdDT = DateTime.Now,
                                                            AgentName = _pitRequestItem.AgentName ?? string.Empty
                                                        });

                                                        _rt.Add(new SetPitRequestApiActionReturnModel() {
                                                            UUID = _pitRequestItem.UUID,
                                                            RowID = _pitRequestItem.RowID
                                                        });

                                                    }

                                                    string _baseJSON = JsonConvert.SerializeObject(_baseData);
                                                    string _subDataJSON = JsonConvert.SerializeObject(_subData);

                                                    List<Finance_SetPitRequestApiActionResult> _rtn = _dc.Finance_SetPitRequestApiAction(_baseJSON, _subDataJSON, _defaultMainCompNo, 'Y', ref _errCode, ref _errMsg).ToList();

                                                    if (_rt != null && _rt.Any() && _errCode == (int)FinanceErrorCode.NoError) {
                                                        _rp.Data = JsonConvert.SerializeObject(_rt);
                                                    }

                                                }

                                                /* End - Set SetPitRequestApiAction */
                                            }
                                            SetApiAuthDone(pRt.pRequestId, "", _errCode == (int)FinanceErrorCode.NoError ? 'Y' : 'N', JsonConvert.SerializeObject(pRt), pRt.pAppType, ref _apiDone_ErrCode, ref _apiDone_ErrMsg);
                                            #endregion
                                            break;
                                        case "SET_PIT_REQUEST_NON_CHECKIN":
                                            #region SET_PIT_REQUEST_NON_CHECKIN
                                            List<GetSysTableValue_ByItemCodeResult> _sysCompList = _dc.GetSysTableValue_ByItemCode("SF_API_DEFAULT_COMP").ToList();
                                            string _sysDefaultComp = _sysCompList.Select(s => s.ItemValue).FirstOrDefault();

                                            int _mainCompNoNCheckIn = !string.IsNullOrEmpty(_sysDefaultComp) ? Int32.Parse(_sysDefaultComp) : 97;

                                            List<SFAppsSetPitRequestBaseModel> _baseDataNonCheckIn = new List<SFAppsSetPitRequestBaseModel>();
                                            _baseDataNonCheckIn.Add(new SFAppsSetPitRequestBaseModel() {
                                                TestMode = 0,
                                                NonceToken = ""
                                            });


                                            List<DataLivePitRequestModel> _pitRequestDataList = new List<DataLivePitRequestModel>();
                                            if (_requestQueryData.pSFAppsSetPitRequestNonCheckInData != null && _requestQueryData.pSFAppsSetPitRequestNonCheckInData.Any() && _requestQueryData.pSFAppsSetPitRequestNonCheckInData.Count > 0) {

                                                /* Checking */
                                                // Limit each agent request one active record only
                                                List<Finance_GetActiveAppointmentPitRequestListResult> _appPitReqLst = _dc.Finance_GetActiveAppointmentPitRequestList(pRt.pAgentCodeIn, pRt.pDialCode, pRt.pTel).ToList();
                                                if (_appPitReqLst != null && _appPitReqLst.Any() && _appPitReqLst.Count > 0 && _appPitReqLst.FirstOrDefault().TotalActive > 0) {
                                                    _errCode = (int)FinanceErrorCode.ERR_ACTIVE_RECORD_ALREADY_EXISTS;
                                                    _errMsg = FinanceErrorCode.ERR_ACTIVE_RECORD_ALREADY_EXISTS.ToString();
                                                }


                                                foreach (var _nonCheckinData in _requestQueryData.pSFAppsSetPitRequestNonCheckInData) {

                                                    if (!string.IsNullOrEmpty(_nonCheckinData.UUID)) {
                                                        string _tmpUUID = _nonCheckinData.UUID;

                                                        /* Get Current Live Pit Request List */
                                                        List<Finance_GetLivePitRequestDtlResult> _livePitLst = _dc.Finance_GetLivePitRequestDtl(_tmpUUID).ToList();

                                                        if (_livePitLst != null && _livePitLst.Any()) {
                                                            string _appCode = "";
                                                            bool _checkAppCode = false;

                                                            foreach (var _liveLstItem in _livePitLst) {

                                                                /* Handle Appointment Code */
                                                                List<GetFinanceAppsAppointmentCodeResult> _appCodeList = new List<GetFinanceAppsAppointmentCodeResult>();

                                                                var end = DateTimeOffset.UtcNow.Add(TimeSpan.FromSeconds(45));
                                                                while ((string.IsNullOrEmpty(_appCode) || _checkAppCode) && DateTimeOffset.UtcNow < end) {
                                                                    _appCodeList = _dc.GetFinanceAppsAppointmentCode("").ToList();
                                                                    _appCode = _appCodeList.FirstOrDefault()?.AppointmentCode;

                                                                    _checkAppCode = _pitRequestDataList.Where(s => s.wAppointmentCode == _appCode).Any();
                                                                    if (_checkAppCode) {
                                                                        _appCode = string.Empty;
                                                                    }
                                                                }


                                                                _pitRequestDataList.Add(new DataLivePitRequestModel() {
                                                                    wRowID = 0,
                                                                    //wQRCodeID = string.Empty,
                                                                    wRequestType = "APPOINTMENT",
                                                                    wCreateAgentCodeIn = pRt.pAgentCodeIn ?? string.Empty,
                                                                    wCreateDialCode = pRt.pDialCode ?? string.Empty,
                                                                    wCreateTel = pRt.pTel ?? string.Empty,
                                                                    wTitle = _nonCheckinData.Title ?? string.Empty,
                                                                    wCompNo = _nonCheckinData.CompNo,
                                                                    wCageCodeIn = _nonCheckinData.CageCodeIn ?? string.Empty,
                                                                    wAgentCodeIn = _liveLstItem.AgentCodeIn ?? string.Empty,
                                                                    wAgentName = _liveLstItem.AgentName ?? string.Empty,
                                                                    wCustReferRID = _liveLstItem.CustReferRID != null && _liveLstItem.CustReferRID >= 0 ? (long)_liveLstItem.CustReferRID : 0,
                                                                    wCustName = _liveLstItem.CustName ?? string.Empty,
                                                                    wCustTel = _liveLstItem.CustTel ?? string.Empty,
                                                                    wLoginAppAgentCodeIn = !string.IsNullOrEmpty(_liveLstItem.LoginAppAgentCodeIn) ? long.Parse(_liveLstItem.LoginAppAgentCodeIn) : 0,
                                                                    wTranType = _liveLstItem.TranType ?? string.Empty,
                                                                    wSeqNo = _liveLstItem.SeqNo != null && _liveLstItem.SeqNo >= 1 ? (int)_liveLstItem.SeqNo : 1,
                                                                    wTableTranRID = _liveLstItem.TableTranRID != null && _liveLstItem.TableTranRID >= 0 ? (long)_liveLstItem.TableTranRID : 0,
                                                                    wShowType = "A",
                                                                    wCurrCode = _liveLstItem.CurrCode ?? string.Empty,
                                                                    wAmt = _liveLstItem.Amt != null ? (decimal)_liveLstItem.Amt : 0,
                                                                    wResponseRemark = _liveLstItem.ResponseRemark ?? string.Empty,
                                                                    wAppointmentCode = _appCode ?? string.Empty,
                                                                    wAppointmentDT = _nonCheckinData.AppointmentDT,
                                                                    wRequestID = pRt.pRequestId >= 0 ? pRt.pRequestId : 0,
                                                                    wAuthAgentCodeIn = pRt.pAgentCodeIn ?? string.Empty,
                                                                    wIVRType = string.Empty,
                                                                    wIVRPwd = string.Empty,
                                                                    wUUID = string.Empty,
                                                                    wImportUUID = _liveLstItem.UUID,
                                                                    //wTicketNumber = string.Empty,
                                                                    wUpdBy = 1000000000
                                                                });

                                                                _appCode = "";
                                                                _checkAppCode = false;

                                                            }

                                                        } else {
                                                            _errCode = (int)FinanceErrorCode.ERR_ACTIVE_RECORDS_NOT_FOUND;
                                                            _errMsg = FinanceErrorCode.ERR_ACTIVE_RECORDS_NOT_FOUND.ToString();
                                                        }

                                                    } else {
                                                        _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                                                        _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
                                                    }
                                                }

                                                /* Insert Appointment Pit Request Data  */
                                                if (_errCode == (int)FinanceErrorCode.NoError) {
                                                    if (_pitRequestDataList != null && _pitRequestDataList.Any() && _pitRequestDataList.Count > 5) {
                                                        _errCode = (int)FinanceErrorCode.ERR_OVER_LIMIT_RECORDS;
                                                        _errMsg = FinanceErrorCode.ERR_OVER_LIMIT_RECORDS.ToString();
                                                    } else {
                                                        string _pXML_dataList = JsonConvert.SerializeObject(_pitRequestDataList);
                                                        //Insert into SF Pit Request DB
                                                        List<Finance_SetPitRequestResult> _pitRequestRtnLst = _dc.Finance_SetPitRequest(_pXML_dataList, ref _errCode, ref _errMsg).ToList();

                                                        /* Start - Set SetPitRequestApiAction */
                                                        if (_pitRequestRtnLst != null && _pitRequestRtnLst.Any() && _errCode == (int)FinanceErrorCode.NoError && _pitRequestRtnLst.FirstOrDefault() != null && _pitRequestRtnLst.FirstOrDefault()?.RowID != null) {

                                                            List<SFAppsSetPitRequestBaseModel> _baseData = new List<SFAppsSetPitRequestBaseModel>();
                                                            _baseData.Add(new SFAppsSetPitRequestBaseModel() {
                                                                TestMode = 0,
                                                                NonceToken = ""
                                                            });

                                                            List<SetPitRequestApiActionModel> _subData = new List<SetPitRequestApiActionModel>();
                                                            List<SetPitRequestApiActionReturnModel> _rt = new List<SetPitRequestApiActionReturnModel>();
                                                            foreach (var _pitRequestItem in _pitRequestRtnLst) {
                                                                _subData.Add(new SetPitRequestApiActionModel() {
                                                                    RowID = 0,
                                                                    CompNo = _pitRequestItem.CompNo != null && _pitRequestItem.CompNo >= 0 ? (int)_pitRequestItem.CompNo : 0,
                                                                    CageCodeIn = _pitRequestItem.CageCodeIn ?? string.Empty,
                                                                    AgentCodeIn = _pitRequestItem.AgentCodeIn ?? string.Empty,
                                                                    AuthAgentCodeIn = pRt.pAgentCodeIn ?? string.Empty,
                                                                    CustReferRID = _pitRequestItem.CustReferRID != null && _pitRequestItem.CustReferRID >= 0 ? (long)_pitRequestItem.CustReferRID : 0,
                                                                    CustName = _pitRequestItem.CustName ?? string.Empty,
                                                                    CustTel = _pitRequestItem.CustTel ?? string.Empty,
                                                                    TranType = _pitRequestItem.TranType ?? string.Empty,
                                                                    RecStatus = _pitRequestItem.RecStatus != null ? _pitRequestItem.RecStatus.ToString() : string.Empty,
                                                                    ResponseRemark = _pitRequestItem.ResponseRemark ?? string.Empty,
                                                                    IVRPwd = string.Empty,
                                                                    SeqNo = _pitRequestItem.SeqNo != null && _pitRequestItem.SeqNo >= 1 ? (int)_pitRequestItem.SeqNo : 1,
                                                                    ImportRID = _pitRequestItem.RowID,
                                                                    IVRType = string.Empty,
                                                                    AppointmentDT = _pitRequestItem.AppointmentDT != null ? (DateTime)_pitRequestItem.AppointmentDT : DateTime.MinValue,
                                                                    RequestID = pRt.pRequestId >= 0 ? pRt.pRequestId : 0,
                                                                    TableTranRID = _pitRequestItem.TableTranRID != null && _pitRequestItem.TableTranRID >= 0 ? (long)_pitRequestItem.TableTranRID : 0,
                                                                    AppointmentCode = _pitRequestItem.AppointmentCode ?? string.Empty,
                                                                    Title = _pitRequestItem.Title ?? string.Empty,
                                                                    AppointmentContent = string.Empty,
                                                                    CurrCode = _pitRequestItem.CurrCode ?? string.Empty,
                                                                    Amt = _pitRequestItem.Amt != null ? (decimal)_pitRequestItem.Amt : 0,
                                                                    LoginAppAgentCodeIn = _pitRequestItem.LoginAppAgentCodeIn ?? string.Empty,
                                                                    UpdBy = _pitRequestItem.UpdBy != null ? (long)_pitRequestItem.UpdBy : 1000000000,
                                                                    UpdDT = DateTime.Now,
                                                                    AgentName = _pitRequestItem.AgentName ?? string.Empty
                                                                });

                                                                _rt.Add(new SetPitRequestApiActionReturnModel() {
                                                                    UUID = _pitRequestItem.UUID,
                                                                    RowID = _pitRequestItem.RowID
                                                                });
                                                            }

                                                            string _baseJSON = JsonConvert.SerializeObject(_baseData);
                                                            string _subDataJSON = JsonConvert.SerializeObject(_subData);

                                                            List<Finance_SetPitRequestApiActionResult> _setPitActionRtnLst = _dc.Finance_SetPitRequestApiAction(_baseJSON, _subDataJSON, _mainCompNoNCheckIn, 'Y', ref _errCode, ref _errMsg).ToList();

                                                            if (_rt != null && _rt.Any() && _errCode == (int)FinanceErrorCode.NoError) {
                                                                _rp.Data = JsonConvert.SerializeObject(_rt);
                                                            }
                                                        }
                                                    }
                                                }
                                                SetApiAuthDone(pRt.pRequestId, "", _errCode == (int)FinanceErrorCode.NoError ? 'Y' : 'N', JsonConvert.SerializeObject(pRt), pRt.pAppType, ref _apiDone_ErrCode, ref _apiDone_ErrMsg);
                                            }

                                            #endregion
                                            break;
                                    }

                                    break;
                            }
                        } else {
                            //這裡暫時不需要處理，因為如果失敗了，Finance_SetVerifyAllPass的sp已經有改變ApiAuthTran的狀態，不會rollback
                            if (!string.IsNullOrEmpty(_guid)) {
                                Finance_GetTelRequestResult _tr = _dc.Finance_GetTelRequest(_guid).FirstOrDefault();

                                if (_tr != null) {
                                    Share.Models.UpdateStatusModel _model = new Share.Models.UpdateStatusModel() {
                                        guid = _guid,
                                        type = "CISCO",
                                        tel_ext = _tr.TelExt_In,
                                        datetime = DateTime.Now,
                                        status = "1200"
                                    };

                                    switch (_errCode) {
                                        case 9012:
                                        case 9014:
                                            _model.status = "0006";
                                            break;
                                        case 99999: // IVR Fail 3 Times.
                                            _errCode = 9014;
                                            _model.status = "1000";
                                            break;
                                        default:
                                            _model.status = "1200";
                                            break;
                                    }

                                    SetPushData_APICall(_model, _tr, _errMsg);
                                }
                            }

                        }


                    }

                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                    SetApiAuthDone(pRt.pRequestId, "", 'N', "pErrCode:" + _errCode.ToString() + ",pErrMsg:" + _errMsg + ",pRequest:" + JsonConvert.SerializeObject(pRt), pRt.pAppType, ref _apiDone_ErrCode, ref _apiDone_ErrMsg);
                }
            }


            Logging("setSkipVerifyAllPass", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }

        #endregion

        #region 1.15 登入拿取Token及權限
        /// <summary>
        /// 1.15 User Tel Login 登入拿取Token及權限
        /// Login flow get JWT token and user permission
        /// and login rocket chat
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public Supreme_UserTelLoginRp UserTelLogin(UserTelLoginRt pRt) {
            Supreme_UserTelLoginRp _rp = new Supreme_UserTelLoginRp();
            Supreme_AgentPermissionListRt _rt = new Supreme_AgentPermissionListRt();
            LoginChatRoomRt _loginRt = new LoginChatRoomRt();
            DateTime _now = DateTime.UtcNow;
            int _curDateTimeSecond = (Int32)(DateTime.UtcNow.Subtract(new DateTime(1970, 1, 1))).TotalSeconds;
            int? _errCode = 0;
            string _errMsg = string.Empty;
            bool _isPrivate = false;

            if (string.IsNullOrEmpty(pRt.pAppsId) || string.IsNullOrEmpty(pRt.pDialCode) || string.IsNullOrEmpty(pRt.pTel) || string.IsNullOrEmpty(pRt.pAppsPassword) || (pRt.pAppType != "MACAU" && pRt.pAppType != "INTERNATIONAL")) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                if (!string.IsNullOrEmpty(pRt.pDeviceType) && pRt.pDeviceType != "IOS" && pRt.pDeviceType != "ANDROID") { //copy the checking from [spa].[SetProcessFinanceAppsAccountInfo]
                    _errCode = (int)FinanceErrorCode.ERR_INVALID_INPUT;
                    _errMsg = FinanceErrorCode.ERR_INVALID_INPUT.ToString();
                } else {
                    try {
                        using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                            _dc.CommandTimeout = 45;
                            List<FinApp_GetLoginTelUserResult> _userLst = _dc.FinApp_GetLoginTelUser(pRt.pDialCode, pRt.pTel, pRt.pAppsId, "", pRt.pAppType).ToList();
                            FinApp_GetLoginTelUserResult _getTelAgent = _userLst.FirstOrDefault();

                            string _appsPassword = pRt.pAppsPassword;
                            if (_getTelAgent != null) {
                                if (_getTelAgent.AppsStatus == "T") { //terminate
                                    _errCode = (int)FinanceErrorCode.ERR_AGENT_DISABLED;
                                    _errMsg = FinanceErrorCode.ERR_AGENT_DISABLED.ToString();
                                } else if (_getTelAgent.AppsStatus == "I") {  //inactive
                                    _errCode = (int)FinanceErrorCode.ERR_AGENT_IS_INACTIVE;
                                    _errMsg = FinanceErrorCode.ERR_AGENT_IS_INACTIVE.ToString();
                                } else if (_getTelAgent.AppsStatus == "A") { //active
                                    if (!string.IsNullOrEmpty(_appsPassword)) {
                                        bool _checkCurAgentPrivatePassword = FinanceAppsLoginPasswordVerify(_appsPassword, _getTelAgent.AppsPrivatePassword);
                                        if (_checkCurAgentPrivatePassword) {
                                            _isPrivate = true;
                                        } else {
                                            bool _checkCurAgentPassword = FinanceAppsLoginPasswordVerify(_appsPassword, _getTelAgent.AppsPassword);
                                            if (!_checkCurAgentPassword) {
                                                _errCode = (int)FinanceErrorCode.ERR_INCORRECT_PASSWORD;
                                                _errMsg = FinanceErrorCode.ERR_INCORRECT_PASSWORD.ToString();
                                            } else {
                                                #region Set redis key for SunChat
                                                try {
                                                    //Connect to redis server
                                                    string _redisConnectionString = ConfigurationManager.AppSettings["RedisConn"].ToString();

                                                    ConnectionMultiplexer _redis = null;

                                                    if (!string.IsNullOrEmpty(_redisConnectionString)) {
                                                        _redis = ConnectionMultiplexer.Connect(_redisConnectionString);
                                                    }

                                                    if (_redis != null && _redis.IsConnected) {
                                                        /* store into redis server */
                                                        IDatabase _redisDB = _redis.GetDatabase(6);
                                                        Guid _guid = Guid.NewGuid();

                                                        string _redisKey = pRt.pDialCode + "|" + pRt.pTel + "|" + pRt.pAppType;

                                                        if (!_redisDB.KeyExists(_redisKey)) {
                                                            _redisDB.StringSet(_redisKey, pRt.pAppsId, new TimeSpan(0, 30, 0));
                                                        } else {
                                                            string _keyAppid = _redisDB.StringGet(_redisKey);
                                                            if (_keyAppid == pRt.pAppsId) {
                                                                //_redisDB.LockExtend(_redisKey, pRt.pAppsId, new TimeSpan(0, 30, 0));
                                                                //_redisDB.KeyDelete(_redisKey);
                                                                //_redisDB.StringSet(_redisKey, pRt.pAppsId, new TimeSpan(0, 30, 0));
                                                                _redisDB.KeyExpire(_redisKey, new TimeSpan(0, 30, 0));
                                                            } else {
                                                                // _redisDB.KeyDelete(_redisKey);
                                                                _redisDB.StringSet(_redisKey, pRt.pAppsId, new TimeSpan(0, 30, 0));
                                                            }
                                                        }

                                                    } else {
                                                        _errCode = (int)FinanceErrorCode.SystemFailed;
                                                        _errMsg = "Redis Server Connection Fail";
                                                    }
                                                    _redis.Close();
                                                } catch (Exception _ex) {
                                                    _errCode = (int)FinanceErrorCode.SystemFailed;
                                                    _errMsg = _ex.Message;
                                                }
                                                #endregion
                                            }
                                        }
                                    }
                                    //JWT Decrypt success or password correct
                                    if (_errCode == (int)FinanceErrorCode.NoError) {
                                        //Get Inactive Logout
                                        string _isInactiveLogout = _getTelAgent?.InactiveLogout ?? "N";
                                        long? _returnID = 0;
                                        int? _logErrCode = 0;
                                        string _logErrMsg = string.Empty;

                                        SetProcessFinanceAppsAccountInfo(pRt.pDialCode, pRt.pTel, "", "APPS_LOGIN", "S", pRt.pAppType, ref _logErrCode, ref _logErrMsg, ref _returnID);
                                        if (_logErrCode != (int)FinanceErrorCode.NoError) {
                                            _errCode = _logErrCode;
                                            _errMsg = _logErrMsg;
                                        }

                                        _rp.isPrivate = _isPrivate;
                                        _rp.token = RefreshTokenJWTToken(pRt.pAppsId, pRt.pDialCode, pRt.pTel, _isInactiveLogout, pRt.pHashKey, pRt.pDeviceType, pRt.pDeviceName, _isPrivate, pRt.pAppType, ref _errCode, ref _errMsg);

                                        //Call API Get Permission and Update Rocketchat
                                        string _SFBOEndPoint = _dc.GetSysTableValue_ByItemCode("SFBO_API_URL").Select(s => s.ItemValue).FirstOrDefault();
                                        string _supremeEndPoint = _dc.GetSysTableValue_ByItemCode("SUPREME_CORE_API_URL").Select(s => s.ItemValue).FirstOrDefault();

                                        List<Supreme_AgentInfo> _agents = new List<Supreme_AgentInfo>();
                                        string _rcUserLogin = "";
                                        List<string> _rcUserCodeList = new List<string>();
                                        string _rcUserCode = "";
                                        _userLst.ForEach(s => {
                                            if (s.AppsStatus == "A") {
                                                _agents.Add(s.CastWithPropertyNames<Supreme_AgentInfo>());
                                                string _userLogin = s.AgentCode_Display + " | " + s.AuthIdentityLookup;
                                                _rcUserLogin = string.IsNullOrEmpty(_rcUserLogin) ? _userLogin : _rcUserLogin + "," + _userLogin;

                                                // _rcUserCodeList need to save the distinct value, so ignore duplicated data
                                                if (!_rcUserCodeList.Any() || !_rcUserCodeList.Exists(u => u == s.AgentCode_Old)) {
                                                    _rcUserCodeList.Add(s.AgentCode_Old);
                                                }
                                            }
                                        });

                                        _rcUserCodeList.ForEach(s => {
                                            _rcUserCode = string.IsNullOrEmpty(_rcUserCode) ? s : _rcUserCode + "," + s;
                                        });
                                        var agentInfoJson = JsonConvert.SerializeObject(_agents);

                                        _rt = new Supreme_AgentPermissionListRt() {
                                            BaseRequest = new BaseRequestModel() {
                                                MacAddress = "MacAddress",
                                                IpAddr = "IpAddr",
                                                Datetime = DateTime.Now,
                                                UpdBy = 0,
                                                LastUpdDt = null,
                                                AppType = pRt.pAppType,
                                            },
                                            DialCode = pRt.pDialCode,
                                            Tel = pRt.pTel,
                                            AgentJson = _agents
                                        };
                                        Supreme_GetAgentSelfPermissionResult _agentPermissionList = RollsMary.Share.Utils.CallApi<Supreme_GetAgentSelfPermissionResult>(_supremeEndPoint, "/sunsupreme/v1/AgentInfo/get_agent_self_permission", _rt);
                                        Logging("UserTelLogin (Supreme_GetAgentSelfPermission_core)", _now, JsonConvert.SerializeObject(_rt), JsonConvert.SerializeObject(_rp.agentPermission), Int32.Parse(_agentPermissionList.BaseRp.ErrCode) == 0 ? 200 : 400, 0, "", Int32.Parse(_agentPermissionList.BaseRp.ErrCode), _agentPermissionList.BaseRp.ErrMsg);
                                        _rp.agentPermission = _agentPermissionList.Result != null && _agentPermissionList.Result.Count > 0 ? _agentPermissionList.Result.Select(x => (string)x.FunctionCode).ToList() : null;

                                        if (_rp.agentPermission != null && _agentPermissionList.BaseRp != null && _agentPermissionList.BaseRp.ErrCode != "0") {
                                            _errCode = Int32.Parse(_agentPermissionList.BaseRp.ErrCode);
                                            _errMsg = _agentPermissionList.BaseRp.ErrMsg;
                                        } else if (_rp.agentPermission != null) { //have result
                                            _loginRt = new LoginChatRoomRt() {
                                                type = _getTelAgent.Type,
                                                countryDialingCd = pRt.pDialCode,
                                                phoneNo = pRt.pTel,
                                                userLogin = _rcUserLogin,
                                                userCode = _rcUserCode,
                                                userName = _getTelAgent.AgentCName,
                                                appsId = pRt.pAppType != "INTERNATIONAL" ? pRt.pAppsId : "",
                                                globalAppsId = pRt.pAppType == "INTERNATIONAL" ? pRt.pAppsId : "",
                                                languageCd = string.IsNullOrEmpty(_getTelAgent.WrittenLang) ? "HKG" : _getTelAgent.WrittenLang,
                                            };
                                            List<FinApp_GetAgentDefaultChatUserListResult> _Lst = _dc.FinApp_GetAgentDefaultChatUserList(pRt.pDialCode, pRt.pTel).ToList();
                                            _loginRt.chatUsers = JsonConvert.SerializeObject(_Lst);
                                            _rp.rocketChat = RollsMary.Share.Utils.CallApi<LoginChatRoomRp>(_SFBOEndPoint, "/api/mary/agent/chat/login", _loginRt, 15000, Share.Utils.CallApiMethod.POST);
                                            Logging("UserTelLogin (LoginChatRoom)", _now, JsonConvert.SerializeObject(_loginRt), JsonConvert.SerializeObject(_rp.rocketChat), _rp.rocketChat.code == 0 ? 200 : 400, 0, "", _rp.rocketChat.code, _rp.rocketChat.message);
                                        } else {
                                            _errCode = (int)FinanceErrorCode.ERR_ACTIVE_RECORDS_NOT_FOUND;
                                            _errMsg = FinanceErrorCode.ERR_ACTIVE_RECORDS_NOT_FOUND.ToString();
                                        }
                                    }
                                } else {
                                    _errCode = (int)FinanceErrorCode.ERR_AGENT_DISABLED;
                                    _errMsg = FinanceErrorCode.ERR_AGENT_DISABLED.ToString();
                                }
                            } else {
                                _errCode = (int)FinanceErrorCode.ERR_NO_RELATION_BETWEEN_TEL_AND_AGENT;
                                _errMsg = FinanceErrorCode.ERR_NO_RELATION_BETWEEN_TEL_AND_AGENT.ToString();
                            }
                            //Log住每次登錄的狀態
                            BaseJsonModel _baseJsonModel = new BaseJsonModel() {
                                TestMode = 0,
                                NonceToken = "",
                                LastUpdDT = DateTime.UtcNow
                            };

                            int? _appsLoginInfoDtl_ErrCode = 0;
                            string _appsLoginInfoDtl_ErrMsg = "";

                            FinAppSetProcessAppsLoginInfoDtlModel _setRequestIdModel = new FinAppSetProcessAppsLoginInfoDtlModel() {
                                AppsId = (pRt.pAppsId == null ? string.Empty : pRt.pAppsId),
                                DialCode = pRt.pDialCode,
                                Tel = pRt.pTel,
                                LoginStatus = (_errCode == (int)FinanceErrorCode.NoError) ? "SUCCESS" : "FAIL",
                                ApiName = "UserTelLogin",
                                ApiRequestStr = JsonConvert.SerializeObject(pRt),
                                ErrCode = _errCode ?? 0,
                                ErrMsg = _errMsg
                            };

                            //將登錄的信息Log到AppsLoginInfoDtl，因為如果是密碼錯誤可能會影響到賬號被鎖，所以Log必須保持正確
                            _dc.FinApp_SetProcessAppsLoginInfoDtl(JsonConvert.SerializeObject(_baseJsonModel), JsonConvert.SerializeObject(_setRequestIdModel), 0, pRt.pAppType, ref _appsLoginInfoDtl_ErrCode, ref _appsLoginInfoDtl_ErrMsg);

                            if (_appsLoginInfoDtl_ErrCode != (int)FinanceErrorCode.NoError) {
                                _errCode = _appsLoginInfoDtl_ErrCode;
                                _errMsg = _appsLoginInfoDtl_ErrMsg;
                            }

                        }
                    } catch (Exception _ex) {
                        _errCode = (int)FinanceErrorCode.SystemFailed;
                        _errMsg = _ex.Message;
                    }
                }
            }

            //Encrypt Password before logging
            Share.Helper.SymCryptography _symCrptPw = new Share.Helper.SymCryptography(Share.Helper.SymCryptography.ServiceProviderEnum.AES);
            _symCrptPw.Salt = Lang.wSaltAppPassword;
            pRt.pAppsPassword = !string.IsNullOrEmpty(pRt.pAppsPassword) ? _symCrptPw.Encrypt(pRt.pAppsPassword) : string.Empty;

            Logging("UserTelLogin", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 1.16 獲取場館列表
        /// <summary>
        /// 1.16 Get Company List 獲取場館列表
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetCompanyListRp GetCompanyList(GetCompanyListRt pRt) {
            GetCompanyListRp _rp = new GetCompanyListRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            try {
                using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                    _dc.CommandTimeout = 45;

                    List<Finance_GetCompanyListResult> _resultLst = _dc.Finance_GetCompanyList(pRt.pLocation, pRt.pLang).ToList();
                    if (_resultLst != null && _resultLst.Any()) {
                        _resultLst.ForEach(s => _rp.DataLst.Add(s.CastWithPropertyNames<CompanyListModel>()));
                    }
                }
            } catch (Exception _ex) {
                _errCode = (int)FinanceErrorCode.SystemFailed;
                _errMsg = _ex.Message;
            }

            Logging("GetCompanyList", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 1.17 設置戶口配置權限 [APPS管理選單]
        /// <summary>
        /// 1.17 Set Agent Config Permission 設置戶口配置權限 [APPS管理選單]
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public SetAgentConfigPermissionRp SetAgentConfigPermission(SetAgentConfigPermissionRt pRt) {
            SetAgentConfigPermissionRp _rp = new SetAgentConfigPermissionRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (string.IsNullOrEmpty(pRt.pAgentCodeIn) || string.IsNullOrEmpty(pRt.pDialCode) || string.IsNullOrEmpty(pRt.pTel)) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;

                        List<Finance_GetAgentInfoByAgentCodeInResult> _agentLst = _dc.Finance_GetAgentInfoByAgentCodeIn(pRt.pAgentCodeIn).ToList();
                        if (_agentLst != null && _agentLst.Any()) {
                            string _SFBOEndPoint = _dc.GetSysTableValue_ByItemCode("SFBO_API_URL").Select(s => s.ItemValue).FirstOrDefault();

                            List<string> _appPermissionsLst = new List<string>();

                            if (pRt != null && pRt.PermissionLst != null && pRt.PermissionLst.Any()) {
                                foreach (var item in pRt.PermissionLst) {
                                    _appPermissionsLst.Add(item.permissions);
                                }
                            }

                            SetAgentConfigPermissionModel _rt = new SetAgentConfigPermissionModel() {
                                agentExternalId = _agentLst.FirstOrDefault()?.wAgentCodeIn,
                                agentLogin = _agentLst.FirstOrDefault()?.wAgentCode_Old,
                                countryDialingCd = pRt.pDialCode,
                                phoneNo = pRt.pTel,
                                permissions = _appPermissionsLst
                            };

                            GetAgentPermission _apiRtn = RollsMary.Share.Utils.CallApi<GetAgentPermission>(_SFBOEndPoint, "/api/mary/agent/permission/config", _rt, 5000, RollsMary.Share.Utils.CallApiMethod.POST);
                            Logging("SetAgentConfigPermission (GetAgentPermission)", _now, JsonConvert.SerializeObject(_rt), JsonConvert.SerializeObject(_apiRtn), _apiRtn.code == 0 ? 200 : 400, 0, "", _apiRtn.code, _apiRtn.message);

                            if (_apiRtn != null && !string.IsNullOrEmpty(_apiRtn.message)) {
                                _errCode = _apiRtn.code;
                                _errMsg = _apiRtn.message;
                            }

                        } else {
                            _errCode = (int)FinanceErrorCode.ERR_AGENT_NOT_FOUND;
                            _errMsg = FinanceErrorCode.ERR_AGENT_NOT_FOUND.ToString();
                        }
                    }
                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            Logging("SetAgentConfigPermission", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 1.18 獲取戶口帳戶資料 (按搜索戶口)
        /// <summary>
        /// 1.18 Get Agent Info By AgentCodeIn 獲取戶口帳戶資料 (按搜索戶口)
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetAgentInfoByAgentCodeInRp GetAgentInfoByAgentCodeIn(GetAgentInfoByAgentCodeInRt pRt) {
            GetAgentInfoByAgentCodeInRp _rp = new GetAgentInfoByAgentCodeInRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (string.IsNullOrEmpty(pRt.pAgentCodeIn)) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;

                        List<Finance_GetAgentInfoByAgentCodeInResult> _rtn = _dc.Finance_GetAgentInfoByAgentCodeIn(pRt.pAgentCodeIn).ToList();

                        if (_rtn != null && _rtn.Any()) {
                            _rp = _rtn.FirstOrDefault()?.CastWithPropertyNames<GetAgentInfoByAgentCodeInRp>();
                        } else {
                            _errCode = (int)FinanceErrorCode.ERR_AGENT_NOT_FOUND;
                            _errMsg = FinanceErrorCode.ERR_AGENT_NOT_FOUND.ToString();
                        }
                    }

                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            Logging("GetAgentInfoByAgentCodeIn", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 1.19 設置戶口接受Apps協議
        /// <summary>
        /// 1.19 Set Accept App Agreement 設置戶口接受Apps協議
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public SetAcceptAppAgreementRp SetAcceptAppAgreement(SetAcceptAppAgreementRt pRt) {
            SetAcceptAppAgreementRp _rp = new SetAcceptAppAgreementRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (string.IsNullOrEmpty(pRt.pDialCode) || string.IsNullOrEmpty(pRt.pTel) || string.IsNullOrEmpty(pRt.pIsAgree)) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;

                        _dc.FinApp_SetAcceptAppAggreement(pRt.pDialCode, pRt.pTel, pRt.pIsAgree, ref _errCode, ref _errMsg).ToList();
                    }

                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            Logging("SetAcceptAppAgreement", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 1.20 獲取最新登錄的最新資料
        /// <summary>
        /// 1.20 Get Latest Login Info  獲取最新登錄的最新資料
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetLatestLoginInfoRp GetLatestLoginInfo(GetLatestLoginInfoRt pRt) {
            GetLatestLoginInfoRp _rp = new GetLatestLoginInfoRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (string.IsNullOrEmpty(pRt.pDialCode) || string.IsNullOrEmpty(pRt.pTel)) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;

                        List<Finance_GetLatestLoginInfoResult> _rtn = _dc.Finance_GetLatestLoginInfo(pRt.pDialCode, pRt.pTel, "").ToList();

                        if (_rtn != null && _rtn.Any()) {
                            _rp = _rtn.FirstOrDefault()?.CastWithPropertyNames<GetLatestLoginInfoRp>();
                        }
                    }

                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            Logging("GetLatestLoginInfo", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 1.22 二維碼激活戶口
        /// <summary>
        /// 1.22 Agent Active Account By QRCode 二維碼激活戶口
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public FinAppUserActiveAccountByQRCodeRp UserActiveAccountByQRCode(FinAppUserActiveAccountByQRCodeRt pRt) {
            FinAppUserActiveAccountByQRCodeRp _rp = new FinAppUserActiveAccountByQRCodeRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;
            string _pBaseJson = string.Empty;
            int? _appsLoginInfoDtl_ErrCode = 0;
            string _appsLoginInfoDtl_ErrMsg = "";

            if (string.IsNullOrEmpty(pRt.pQRCodeStr) || string.IsNullOrEmpty(pRt.pAppsId) || string.IsNullOrEmpty(pRt.pDeviceType) || string.IsNullOrEmpty(pRt.pDialCode) || string.IsNullOrEmpty(pRt.pTel) || (pRt.pAppType != "MACAU" && pRt.pAppType != "INTERNATIONAL")) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;

                        /* Sample qrcode content */
                        //qrCodeStr Result = "1000031235||853||62352001||20201009193219"
                        //string qrCodeStr = "Af98nJgVAWJOcm3Kv4NKw5fINAiqw8DvuZf4QDBphDytAFYEh37GTX/RbPFEYjzTCQQqx6xZ0wjAqHTBK9w0flfzf9"+
                        //                   "p7Xgc237A9wOtM7/JGZpxBWDJE/gNHxXak09tWesYI4g7In5yxBXtuT65qP1FIthOKghz3p7OD7qQ5Oto=";

                        string _decryptedStr = Share.Helper.API_Cryptography.DecryptAppsQRCode(__privateKey_apps, pRt.pQRCodeStr);

                        QRCodeContentDataForActiveAgentModel qrCodeInfo = null;
                        if (!string.IsNullOrEmpty(_decryptedStr)) {
                            string[] separatingStrings = { "||" };

                            string[] words = _decryptedStr.Split(separatingStrings, System.StringSplitOptions.RemoveEmptyEntries);

                            if (words != null && words.Any() && words.Length == 4) {
                                qrCodeInfo = new QRCodeContentDataForActiveAgentModel();
                                qrCodeInfo.pDialCode = words[1] ?? string.Empty;
                                qrCodeInfo.pTel = words[2] ?? string.Empty;
                                qrCodeInfo.pExpireTimeStr = words[3] ?? string.Empty;
                            } else {
                                _errCode = (int)FinanceErrorCode.ERR_QRCODE_FAIL;
                                _errMsg = FinanceErrorCode.ERR_QRCODE_FAIL.ToString();
                            }
                        }

                        if (!string.IsNullOrEmpty(qrCodeInfo.pExpireTimeStr)) {
                            DateTime _expireDT = DateTime.ParseExact(qrCodeInfo.pExpireTimeStr, "yyyyMMddHHmmss", System.Globalization.CultureInfo.InvariantCulture);

                            if (DateTime.Now > _expireDT) {
                                _errCode = (int)FinanceErrorCode.ERR_QRCODE_EXPIRED;
                                _errMsg = FinanceErrorCode.ERR_QRCODE_EXPIRED.ToString();
                            }
                        }

                        if (qrCodeInfo != null) {
                            if (!string.IsNullOrEmpty(qrCodeInfo.pDialCode) && !string.IsNullOrEmpty(qrCodeInfo.pTel)) {
                                if (qrCodeInfo.pDialCode != pRt.pDialCode || qrCodeInfo.pTel != pRt.pTel) {
                                    _errCode = (int)FinanceErrorCode.ERR_INVALID_TEL;
                                    _errMsg = FinanceErrorCode.ERR_INVALID_TEL.ToString();
                                } else {
                                    Share.Helper.SymCryptography _symCrptPw = new Share.Helper.SymCryptography(Share.Helper.SymCryptography.ServiceProviderEnum.AES);
                                    _symCrptPw.Salt = Lang.wSaltAppPassword;
                                    _rp.SerectStr = _symCrptPw.Encrypt(qrCodeInfo.pDialCode + qrCodeInfo.pTel);
                                }
                            }
                        }

                        BaseJsonModel _baseJsonModel = new BaseJsonModel() {
                            TestMode = 0,
                            NonceToken = "",
                            LastUpdDT = DateTime.UtcNow
                        };
                        _pBaseJson = JsonConvert.SerializeObject(_baseJsonModel);

                        FinAppSetProcessAppsLoginInfoDtlModel _setRequestIdModel = new FinAppSetProcessAppsLoginInfoDtlModel() {
                            AppsId = pRt.pAppsId,
                            DialCode = pRt.pDialCode,
                            Tel = pRt.pTel,
                            LoginStatus = (_errCode == (int)FinanceErrorCode.NoError) ? "SUCCESS" : "FAIL",
                            ApiName = "UserActiveAccountByQRCode",
                            ApiRequestStr = JsonConvert.SerializeObject(pRt),
                            ErrCode = _errCode ?? 0,
                            ErrMsg = _errMsg
                        };
                        _dc.FinApp_SetProcessAppsLoginInfoDtl(_pBaseJson, JsonConvert.SerializeObject(_setRequestIdModel), 0, pRt.pAppType, ref _appsLoginInfoDtl_ErrCode, ref _appsLoginInfoDtl_ErrMsg);

                        if (_appsLoginInfoDtl_ErrCode != (int)FinanceErrorCode.NoError) {
                            _errCode = _appsLoginInfoDtl_ErrCode;
                            _errMsg = _appsLoginInfoDtl_ErrMsg;
                        }

                    }
                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            Logging("UserActiveAccountByQRCode", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 1.23 登出電話戶口及取消JWT Token
        /// <summary>
        /// 1.23 Logout and expire current JWT Token 登出電話戶口及取消JWT Token
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public LogoutAndExpireCurrentJWTTokenRp LogoutAndExpireCurrentJWTToken(LogoutAndExpireCurrentJWTTokenRt pRt) {
            LogoutAndExpireCurrentJWTTokenRp _rp = new LogoutAndExpireCurrentJWTTokenRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (string.IsNullOrEmpty(pRt.pAppsId) || string.IsNullOrEmpty(pRt.pDialCode) || string.IsNullOrEmpty(pRt.pTel) || (pRt.pAppType != "MACAU" && pRt.pAppType != "INTERNATIONAL")) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;
                        _dc.FinApp_LogoutAndExpireCurrentJWTToken(pRt.pDialCode, pRt.pTel, pRt.pAppsId, pRt.pAppType, ref _errCode, ref _errMsg);

                        #region Remove Redis Key
                        ConnectionMultiplexer _redis = null;

                        string _redisConnectionString = ConfigurationManager.AppSettings["RedisConn"].ToString();
                        if (!string.IsNullOrEmpty(_redisConnectionString)) {
                            _redis = ConnectionMultiplexer.Connect(_redisConnectionString);
                        } else {
                            _errCode = (int)FinanceErrorCode.SystemFailed;
                            _errMsg = FinanceErrorCode.SystemFailed.ToString();
                        }

                        if (_redis.IsConnected) {
                            IDatabase redisDB = _redis.GetDatabase(6);
                            string _redisKey = pRt.pDialCode + "|" + pRt.pTel + "|" + pRt.pAppType;

                            if (redisDB.KeyExists(_redisKey)) {
                                string _keyAppid = redisDB.StringGet(_redisKey);
                                if (_keyAppid == pRt.pAppsId) {
                                    redisDB.KeyDelete(_redisKey);
                                }
                            }
                            _redis.Close();
                        } else {
                            _errCode = (int)FinanceErrorCode.SystemFailed;
                            _errMsg = "Redis Server Connection Fail";
                        }
                        #endregion


                        //logout rocketchat
                        if (_errCode == (int)FinanceErrorCode.NoError) {
                            string _SFBOEndPoint = _dc.GetSysTableValue_ByItemCode("SFBO_API_URL").Select(s => s.ItemValue).FirstOrDefault();
                            AgentLogoutChatRt _rt = new AgentLogoutChatRt() {
                                CountryDialingCd = pRt.pDialCode,
                                PhoneNo = pRt.pTel,
                                AppType = pRt.pAppType,
                            };
                            AgentLogoutChatRp _chatRp = RollsMary.Share.Utils.CallApi<AgentLogoutChatRp>(_SFBOEndPoint, "/api/mary/agent/chat/logout", _rt, 5000, Share.Utils.CallApiMethod.POST);
                            Logging("LogoutAndExpireCurrentJWTToken (AgentLogoutChat)", _now, JsonConvert.SerializeObject(_rt), JsonConvert.SerializeObject(_chatRp), _chatRp.code == 0 ? 200 : 400, 0, "", _chatRp.code, _chatRp.message);
                            if (_chatRp != null && !string.IsNullOrEmpty(_chatRp.message)) {
                                _errCode = _chatRp.code;
                                _errMsg = _chatRp.message;
                            }
                        }
                    }
                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            Logging("LogoutAndExpireCurrentJWTToken", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 1.24 戶口密碼認證
        /// <summary>
        /// 1.24 Account Password Verify 戶口密碼認證
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public AccountPasswordVerifyRp AccountPasswordVerify(AccountPasswordVerifyRt pRt) {
            AccountPasswordVerifyRp _rp = new AccountPasswordVerifyRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (string.IsNullOrEmpty(pRt.pAppsId) || string.IsNullOrEmpty(pRt.pDialCode) || string.IsNullOrEmpty(pRt.pTel) || string.IsNullOrEmpty(pRt.pAppsPassword) || (pRt.pBaseAppType != "MACAU" && pRt.pBaseAppType != "INTERNATIONAL")) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;

                        bool _checkPassword = false;
                        bool _checkPrivatePassword = false;
                        bool _isByPass = false;
                        string _appsPassword = pRt.pAppsPassword;
                        string returnID = string.Empty;

                        FinApp_GetLoginTelUserResult _result = _dc.FinApp_GetLoginTelUser(pRt.pDialCode, pRt.pTel, pRt.pAppsId, "", pRt.pBaseAppType).ToList().FirstOrDefault();

                        //Check that it is a app pwd or not.
                        if (!string.IsNullOrEmpty(_appsPassword)) {
                            _checkPassword = FinanceAppsLoginPasswordVerify(_appsPassword, _result.AppsPassword);
                            //_checkPrivatePassword = FinanceAppsLoginPasswordVerify(_appsPassword, _result.AppsPrivatePassword); --R#6260, Block Private Pwd Login
                        }

                        //Backdoor
                        string _accessCode = string.Empty;
                        using (FinanceDataContext _dcMary = new FinanceDataContext(__csMary)) {
                            _accessCode = _dcMary.GetSysTable_ByItemCode("ACCESS_CODE").Select(s => s.wValue).FirstOrDefault();
                        }
                        if (pRt.pAppsPassword == ('#' + _accessCode + '#')) {
                            _isByPass = true;
                        }

                        //if it is a app pw or private pw
                        if (_checkPassword || _checkPrivatePassword || _isByPass) {
                            //Connect to redis server
                            string _redisConnectionString = ConfigurationManager.AppSettings["RedisConn"].ToString();

                            ConnectionMultiplexer _redis = null;

                            if (!string.IsNullOrEmpty(_redisConnectionString)) {
                                _redis = ConnectionMultiplexer.Connect(_redisConnectionString);
                            }

                            if (_redis != null && _redis.IsConnected) {
                                /* store into redis server */
                                IDatabase _redisDB = _redis.GetDatabase(6);
                                Guid _guid = Guid.NewGuid();

                                string _redisKey = pRt.pDialCode + "|" + pRt.pTel + "|" + pRt.pBaseAppType;

                                if (!_redisDB.KeyExists(_redisKey)) {
                                    _redisDB.StringSet(_redisKey, pRt.pAppsId, new TimeSpan(0, 30, 0));
                                } else {
                                    string _keyAppid = _redisDB.StringGet(_redisKey);
                                    if (_keyAppid != pRt.pAppsId) {
                                        _errCode = (int)FinanceErrorCode.ERR_MULTI_LOGIN_FAIL;
                                        _errMsg = FinanceErrorCode.ERR_MULTI_LOGIN_FAIL.ToString();
                                    } else {
                                        //_redisDB.KeyDelete(_redisKey);
                                        //_redisDB.StringSet(_redisKey, pRt.pAppsId, new TimeSpan(0, 30, 0));
                                        //_redisDB.LockExtend(_redisKey, pRt.pAppsId, new TimeSpan(0, 30, 0));
                                        _redisDB.KeyExpire(_redisKey, new TimeSpan(0, 30, 0));

                                        //TimeSpan? _keyTimeSpan = _redisDB.KeyTimeToLive(_redisKey);
                                        //System.DateTime today = System.DateTime.Now;
                                        //_rp.pKeyDeadline = _keyTimeSpan != null ? today.Add((TimeSpan)_keyTimeSpan) : DateTime.MaxValue;
                                    }
                                }

                            } else {
                                _errCode = (int)FinanceErrorCode.SystemFailed;
                                _errMsg = "Redis Server Connection Fail";
                            }

                            _redis.Close();
                        } else {
                            _errCode = (int)FinanceErrorCode.ERR_INCORRECT_PASSWORD;
                            _errMsg = FinanceErrorCode.ERR_INCORRECT_PASSWORD.ToString();
                        }


                    }
                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            Logging("AccountPasswordVerify", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 1.25 延長戶口密碼已認證有效時間
        /// <summary>
        /// 1.25 Extend TimeSpan of Verified Account Password  延長戶口密碼已認證有效時間
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public ExtendTimeSpanOfVerifiedAcPwdRp ExtendTimeSpanOfVerifiedAcPwd(ExtendTimeSpanOfVerifiedAcPwdRt pRt) {
            ExtendTimeSpanOfVerifiedAcPwdRp _rp = new ExtendTimeSpanOfVerifiedAcPwdRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (string.IsNullOrEmpty(pRt.pAppsId) || string.IsNullOrEmpty(pRt.pDialCode) || string.IsNullOrEmpty(pRt.pTel) || (pRt.pBaseAppType != "MACAU" && pRt.pBaseAppType != "INTERNATIONAL")) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;

                        ConnectionMultiplexer _redis = null;

                        string _redisConnectionString = ConfigurationManager.AppSettings["RedisConn"].ToString();
                        if (!string.IsNullOrEmpty(_redisConnectionString)) {
                            _redis = ConnectionMultiplexer.Connect(_redisConnectionString);
                        } else {
                            _errCode = (int)FinanceErrorCode.SystemFailed;
                            _errMsg = FinanceErrorCode.SystemFailed.ToString();
                        }

                        if (_redis.IsConnected) {
                            IDatabase _redisDB = _redis.GetDatabase(6);

                            string _redisKey = pRt.pDialCode + "|" + pRt.pTel + "|" + pRt.pBaseAppType;

                            if (!_redisDB.KeyExists(_redisKey)) {
                                _redisDB.StringSet(_redisKey, pRt.pAppsId, new TimeSpan(0, 30, 0));
                            } else {
                                string _keyAppid = _redisDB.StringGet(_redisKey);
                                if (_keyAppid == pRt.pAppsId) {
                                    //_redisDB.LockExtend(_redisKey, pRt.pAppsId, new TimeSpan(0, 30, 0));
                                    //_redisDB.KeyDelete(_redisKey);
                                    //_redisDB.StringSet(_redisKey, pRt.pAppsId, new TimeSpan(0, 30, 0));
                                    _redisDB.KeyExpire(_redisKey, new TimeSpan(0, 30, 0));
                                } else {
                                    // _redisDB.KeyDelete(_redisKey);
                                    _redisDB.StringSet(_redisKey, pRt.pAppsId, new TimeSpan(0, 30, 0));
                                }
                            }
                            _redis.Close();
                        } else {
                            _errCode = (int)FinanceErrorCode.SystemFailed;
                            _errMsg = "Redis Server Connection Fail";
                        }

                    }
                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            Logging("ExtendTimeSpanOfVerifiedAcPwd", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 1.26 設置戶口登錄App設定
        /// <summary>
        /// 1.26 Set Login App Settings 設置戶口登錄設定
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public SetLoginAppSettingsRp SetLoginAppSettings(SetLoginAppSettingsRt pRt) {
            SetLoginAppSettingsRp _rp = new SetLoginAppSettingsRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (string.IsNullOrEmpty(pRt.pDialCode) || string.IsNullOrEmpty(pRt.pTel) || string.IsNullOrEmpty(pRt.pNeedSpecialOTP)) {
                _errCode = (int)SCMv3ErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = SCMv3ErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else if (!(new string[] { "Y", "N" }.Contains(pRt.pNeedSpecialOTP))) {
                _errCode = (int)FinanceErrorCode.ERR_INVALID_INPUT;
                _errMsg = FinanceErrorCode.ERR_INVALID_INPUT.ToString();
            } else {
                try {
                    using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;

                        SetLoginAppSettingsModel _list = new SetLoginAppSettingsModel() {
                            DialCode = pRt.pDialCode,
                            Tel = pRt.pTel,
                            RecordState = "U",
                            NeedSpecialOTP = pRt.pNeedSpecialOTP,
                            InactiveLogout = pRt.InactiveLogout,
                            NeedAuth = pRt.NeedAuth,
                            UpdBy = 1000000000
                        };

                        BaseJsonModel _baseJsonModel = new BaseJsonModel() {
                            TestMode = 0,
                            NonceToken = "",
                            LastUpdDT = DateTime.UtcNow
                        };

                        string _baseJson = JsonConvert.SerializeObject(_baseJsonModel);
                        string _listJson = JsonConvert.SerializeObject(_list);

                        List<SetProcessFinAppsLoginInfoResult> _lst = _dc.SetProcessFinAppsLoginInfo("UPDATE_LOGIN_INFO", _baseJson, _listJson, 97, ref _errCode, ref _errMsg).ToList();

                        if (_lst != null && _lst.Any()) {
                            _rp = _lst.FirstOrDefault().CastWithPropertyNames<SetLoginAppSettingsRp>();
                        }
                    }

                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            Logging("SetLoginAppSettings", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 1.27 獲取戶口登錄App設定
        /// <summary>
        /// 1.27 Get Login App Settings 獲取戶口登錄設定
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetLoginAppSettingsRp GetLoginAppSettings(GetLoginAppSettingsRt pRt) {
            GetLoginAppSettingsRp _rp = new GetLoginAppSettingsRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (string.IsNullOrEmpty(pRt.pDialCode) || string.IsNullOrEmpty(pRt.pTel) || string.IsNullOrEmpty(pRt.pAppsId) || (pRt.pBaseAppType != "MACAU" && pRt.pBaseAppType != "INTERNATIONAL")) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;
                        FinApp_GetLoginTelStatusResult _result = _dc.FinApp_GetLoginTelStatus(pRt.pAppsId, pRt.pDialCode, pRt.pTel, pRt.pBaseAppType).ToList().FirstOrDefault();

                        if (_result != null) {
                            _rp.NeedSpecialOTP = _result?.NeedSpecialOTP ?? "N";
                            _rp.InactiveLogout = _result?.InactiveLogout ?? "N";
                            _rp.NeedAuth = _result?.NeedAuth ?? "N";
                        } else {
                            _rp.NeedSpecialOTP = "N";
                            _rp.InactiveLogout = "N";
                            _rp.NeedAuth = "N";
                        }
                    }
                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            Logging("GetLoginAppSettings", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 1.29 查詢戶口密碼認證狀態
        /// <summary>
        /// 1.29 Get Account Password Verify Status 查詢戶口密碼認證狀態
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetAccountPasswordVerifyStatusRp GetAccountPasswordVerifyStatus(GetAccountPasswordVerifyStatusRt pRt) {
            GetAccountPasswordVerifyStatusRp _rp = new GetAccountPasswordVerifyStatusRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;
            bool _keyExists = false;
            string _keyStatus = string.Empty;
            TimeSpan? _keyTimeSpan = TimeSpan.Zero;

            if (string.IsNullOrEmpty(pRt.pAppsId) || string.IsNullOrEmpty(pRt.pDialCode) || string.IsNullOrEmpty(pRt.pTel) || (pRt.pBaseAppType != "MACAU" && pRt.pBaseAppType != "INTERNATIONAL")) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;


                        //Connect to redis server
                        string _redisConnectionString = ConfigurationManager.AppSettings["RedisConn"].ToString();

                        ConnectionMultiplexer _redis = null;

                        if (!string.IsNullOrEmpty(_redisConnectionString)) {
                            _redis = ConnectionMultiplexer.Connect(_redisConnectionString);
                        }

                        if (_redis != null && _redis.IsConnected) {
                            /* store into redis server */
                            IDatabase _redisDB = _redis.GetDatabase(6);
                            Guid _guid = Guid.NewGuid();

                            string _redisKey = pRt.pDialCode + "|" + pRt.pTel + "|" + pRt.pBaseAppType;
                            if (_redisDB.KeyExists(_redisKey)) {
                                string _keyAppid = _redisDB.StringGet(_redisKey);

                                if (_keyAppid != pRt.pAppsId) {
                                    _keyStatus = "MUTI_LOGIN";
                                    _keyExists = false;
                                } else {
                                    _keyStatus = "OK";
                                    _keyExists = true;
                                    _keyTimeSpan = _redisDB.KeyTimeToLive(_redisKey);
                                }
                            } else {
                                _keyStatus = "KEY_NOT_EXIST_OR_KET_TIMEOUT";
                                _keyExists = false;
                            }

                        } else {
                            _errCode = (int)FinanceErrorCode.SystemFailed;
                            _errMsg = "Redis Server Connection Fail";
                        }
                        _redis.Close();
                    }
                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            _rp.pExists = _keyExists;
            _rp.pStatus = _keyStatus;
            _rp.pKeyTimeToLive = _keyTimeSpan;

            System.DateTime today = System.DateTime.Now;
            _rp.pKeyDeadline = _keyExists && _keyTimeSpan != null ? today.Add((TimeSpan)_keyTimeSpan) :
                                (!_keyExists ? DateTime.MinValue : DateTime.MaxValue);

            Logging("GetAccountPasswordVerifyStatus", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 1.30 查詢交易密碼認證狀態
        /// <summary>
        /// 1.30 Check IVR Status 查詢交易密碼認證狀態
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public FinAppGetIVRStatusRp CheckIVRStatus(FinAppGetIVRStatusRt pRt) {
            FinAppGetIVRStatusRp _rp = new FinAppGetIVRStatusRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (string.IsNullOrEmpty(pRt.pAppsId) || string.IsNullOrEmpty(pRt.pDialCode) || string.IsNullOrEmpty(pRt.pTel) || string.IsNullOrEmpty(pRt.pAgentCodeIn) || string.IsNullOrEmpty(pRt.pActionType)) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;
                        FinApp_GetIVRInfoResult _result = _dc.FinApp_GetIVRInfo(pRt.pTel, pRt.pDialCode, pRt.pAgentCodeIn, pRt.pAppsId, pRt.pActionType).ToList().FirstOrDefault();
                        if (_result != null) {
                            _rp.pRefGuid = _result.RefGuid;
                        } else {
                            _errCode = (int)FinanceErrorCode.ERR_RECORD_NOT_EXIST;
                            _errMsg = FinanceErrorCode.ERR_RECORD_NOT_EXIST.ToString();
                        }
                    }
                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }

            }
            Logging("GetIVRStatus", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 1.31 檢查交易密碼
        /// <summary>
        /// 1.31 Check IVR Password 檢查交易密碼
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public FinAppCheckIVRPwdRp CheckIVRPwd(FinAppCheckIVRPwdRt pRt) {
            FinAppCheckIVRPwdRp _rp = new FinAppCheckIVRPwdRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (string.IsNullOrEmpty(pRt.pAgentCodeIn) || string.IsNullOrEmpty(pRt.pIVRPassword)) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;
                        Share.Helper.SymCryptography _symCrpt = new Share.Helper.SymCryptography(Share.Helper.SymCryptography.ServiceProviderEnum.AES);
                        _symCrpt.Salt = Lang.wSalt;
                        pRt.pIVRPassword = _symCrpt.Encrypt(pRt.pIVRPassword);
                        _dc.FinApp_CheckIVRPwd(pRt.pAgentCodeIn, pRt.pIVRPassword, ref _errCode, ref _errMsg);
                    }
                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }

            }
            Logging("CheckIVRPwd", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 1.32 設置交易密碼輸入提示短訊
        /// <summary>
        /// 1.32 Set SMS IVR Input 設置交易密碼輸入提示短訊
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public FinAppSetSMSIVRInputRtRp SetSMSIVRInput(FinAppSetSMSIVRInputRt pRt) {
            FinAppSetSMSIVRInputRtRp _rp = new FinAppSetSMSIVRInputRtRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;
            if (pRt.pAppType != "MACAU" && pRt.pAppType != "INTERNATIONAL") {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;
                        Finance_GetRequestResult _request = _dc.Finance_GetRequest(pRt.pRequestId, pRt.pAppType).FirstOrDefault();
                        if (_request == null) {
                            _errCode = (int)FinanceErrorCode.ERR_REQUESTID_NOT_EXISTS;
                            _errMsg = FinanceErrorCode.ERR_REQUESTID_NOT_EXISTS.ToString();
                        } else {
                            _dc.FinApp_SetSMSIVRInputRemind(pRt.pRequestId, ref _errCode, ref _errMsg);
                        }

                    }
                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }
            Logging("SetSMSIVRInput", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 1.33 查詢戶口權限
        /// <summary>
        /// 1.33 Get Agent Permission 查詢戶口權限
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public Supreme_GetAgentPermissionRp GetAgentPermission(GetAgentPermissionRt pRt) {
            Supreme_GetAgentPermissionRp _rp = new Supreme_GetAgentPermissionRp();
            Supreme_AgentPermissionListRt _rt = new Supreme_AgentPermissionListRt();
            LoginChatRoomRt _loginRt = new LoginChatRoomRt();
            DateTime _now = DateTime.UtcNow;
            int _curDateTimeSecond = (Int32)(DateTime.UtcNow.Subtract(new DateTime(1970, 1, 1))).TotalSeconds;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (string.IsNullOrEmpty(pRt.pAppsId) || string.IsNullOrEmpty(pRt.pDialCode) || string.IsNullOrEmpty(pRt.pTel) || (pRt.pAppType != "MACAU" && pRt.pAppType != "INTERNATIONAL")) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;
                        List<FinApp_GetLoginTelUserResult> _userLst = _dc.FinApp_GetLoginTelUser(pRt.pDialCode, pRt.pTel, pRt.pAppsId, pRt.pAgentCodeIn, pRt.pAppType).ToList();

                        if (_userLst.Any()) {
                            //Call API Get Permission and Update Rocketchat
                            string _SFBOEndPoint = _dc.GetSysTableValue_ByItemCode("SFBO_API_URL").Select(s => s.ItemValue).FirstOrDefault();
                            string _supremeEndPoint = _dc.GetSysTableValue_ByItemCode("SUPREME_CORE_API_URL").Select(s => s.ItemValue).FirstOrDefault();

                            List<Supreme_AgentInfo> _agents = new List<Supreme_AgentInfo>();
                            _userLst.ForEach(s => {
                                if (s.AppsStatus == "A") {
                                    _agents.Add(s.CastWithPropertyNames<Supreme_AgentInfo>());
                                }
                            });

                            var agentInfoJson = JsonConvert.SerializeObject(_agents);

                            _rt = new Supreme_AgentPermissionListRt() {
                                BaseRequest = new BaseRequestModel() {
                                    MacAddress = "MacAddress",
                                    IpAddr = "IpAddr",
                                    Datetime = DateTime.Now,
                                    UpdBy = 0,
                                    LastUpdDt = null,
                                    AppType = pRt.pAppType,
                                },
                                DialCode = pRt.pDialCode,
                                Tel = pRt.pTel,
                                AgentJson = _agents
                            };
                            Supreme_GetAgentSelfPermissionResult _agentPermissionList = RollsMary.Share.Utils.CallApi<Supreme_GetAgentSelfPermissionResult>(_supremeEndPoint, "/sunsupreme/v1/AgentInfo/get_agent_self_permission", _rt);
                            _rp.agentPermission = _agentPermissionList.Result != null && _agentPermissionList.Result.Count > 0 ? _agentPermissionList.Result.Select(x => (string)x.FunctionCode).ToList() : null;

                            Logging("GetAgentPermission (Supreme_GetAgentSelfPermission_core)", _now, JsonConvert.SerializeObject(_rt), JsonConvert.SerializeObject(_rp.agentPermission), Int32.Parse(_agentPermissionList.BaseRp.ErrCode) == 0 ? 200 : 400, 0, "", Int32.Parse(_agentPermissionList.BaseRp.ErrCode), _agentPermissionList.BaseRp.ErrMsg);

                            if (_agentPermissionList.BaseRp != null && !string.IsNullOrEmpty(_agentPermissionList.BaseRp.ErrMsg)) {
                                _errCode = Int32.Parse(_agentPermissionList.BaseRp.ErrCode);
                                _errMsg = _agentPermissionList.BaseRp.ErrMsg;
                            }

                        }
                    }
                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }

            }


            Logging("GetAgentPermission", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 2.1 訊息功能-訊息組別及項目
        /// <summary>
        /// 2.1 Get SMS Group Options List 訊息功能-訊息組別及項目
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetSMSGroupOptionsListRp GetSMSGroupOptionsList(GetSMSGroupOptionsListRt pRt) {
            GetSMSGroupOptionsListRp _rp = new GetSMSGroupOptionsListRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            string _temp = string.Empty;
            try {
                using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                    _dc.CommandTimeout = 60;

                    List<Finance_GetSMSGrpOptionListResult> _lst = _dc.Finance_GetSMSGrpOptionList("", "").ToList();
                    if (_lst != null && _lst.Any()) {
                        foreach (Finance_GetSMSGrpOptionListResult _m in _lst) {
                            if (_temp == string.Empty || _temp != _m.wCode) {
                                SMSGroupListModel _data = new SMSGroupListModel();
                                _data.wSMSGrp = _temp = _m.wCode;
                                _data.wSMSGrpTitle = _m.wTitle;
                                _data.wSMSGrpSeq = _m.wSeqNo;

                                /*List<SMSTypeListModel> _subList = new List<SMSTypeListModel>();

                                _lst.Where(s => s.wCode == _m.wCode).ToList().ForEach(
                                    s => _subList.Add(new SMSTypeListModel() {
                                        wSMSType = s.wSMSType,
                                        wDesc = s.wDesc
                                    }
                                ));

                                _data.SubList = _subList;
                                */
                                _rp.Lst.Add(_data);
                            }
                        }
                    }
                }
            } catch (Exception _ex) {
                _errCode = (int)FinanceErrorCode.SystemFailed;
                _errMsg = _ex.Message;
            }

            Logging("GetSMSGroupOptionsList", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 2.2 訊息功能-訊息列表 (可過濾內容)
        /// <summary>
        /// 2.2 Get Agent SMS By Tel With Filter 訊息功能-訊息列表 (可過濾內容)
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetAgentSMSByTelWithFilterRp GetAgentSMSByTelWithFilter(GetAgentSMSByTelWithFilterRt pRt) {
            GetAgentSMSByTelWithFilterRp _rp = new GetAgentSMSByTelWithFilterRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;
            string _temp = string.Empty;

            if (string.IsNullOrEmpty(pRt.pDialCode) || string.IsNullOrEmpty(pRt.pTel)) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
                //} else if (!AccountPasswordVerifyChecking(pRt.pDialCode, pRt.pTel, pRt.pAppsId, pRt.pBaseAppType, ref _errCode, ref _errMsg)) {
            } else {
                try {
                    using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 60;

                        List<SMSGrpFilterListModel> _dataList = new List<SMSGrpFilterListModel>();

                        if (pRt != null && pRt.pSMSGrpFilterList != null && pRt.pSMSGrpFilterList.Any()) {
                            foreach (var item in pRt.pSMSGrpFilterList) {
                                if (item != null && !string.IsNullOrEmpty(item.smsGrp)) {
                                    _dataList.Add(new SMSGrpFilterListModel() { smsGrp = item.smsGrp });
                                }
                            }
                        }

                        List<CompanyFilterListModel> _compList = new List<CompanyFilterListModel>();

                        if (pRt != null && pRt.pCompanyFilterList != null && pRt.pCompanyFilterList.Any()) {
                            foreach (var item in pRt.pCompanyFilterList) {
                                if (item != null && item.compNo > 0) {
                                    _compList.Add(new CompanyFilterListModel() { compNo = item.compNo });
                                }
                            }
                        }

                        string _pXML_dataList = JsonConvert.SerializeObject(_dataList);
                        string _pXML_compList = JsonConvert.SerializeObject(_compList);
                        string _pKeywords = pRt.pMsgKeywords == null ? "[]" : JsonConvert.SerializeObject(pRt.pMsgKeywords);

                        //Get dialCode, tel related agentCodeIn and check SF BO SMS permission
                        List<FinApp_GetLoginTelAgentListResult> _getLoginTelAgentlst = _dc.FinApp_GetLoginTelAgentList(pRt.pDialCode, pRt.pTel).ToList();
                        if (_getLoginTelAgentlst.Count > 0) {
                            List<string> _agentCodeInList = new List<string>();
                            foreach (var item in _getLoginTelAgentlst) {
                                _agentCodeInList.Add(item.AgentCodeIn);
                            }

                            string _agentCodeIns = JsonConvert.SerializeObject(_agentCodeInList);

                            string _validAgentCodeInList = string.Empty;

                            // CheckAgentPermission from dotnet core api
                            Supreme_CheckAgentPermissionRt _rt = new Supreme_CheckAgentPermissionRt() {
                                BaseRequest = new BaseRequestModel() {
                                    MacAddress = "MacAddress",
                                    IpAddr = "IpAddr",
                                    Datetime = DateTime.Now,
                                    UpdBy = 0,
                                    LastUpdDt = null,
                                    AppType = pRt.pBaseAppType,
                                },
                                AgentCodeInJson = _agentCodeIns,
                                DialCode = pRt.pDialCode,
                                Tel = pRt.pTel,
                                Permission = "SMS"
                            };
                            string _supremeEndPoint = _dc.GetSysTableValue_ByItemCode("SUPREME_CORE_API_URL").Select(s => s.ItemValue).FirstOrDefault();
                            Supreme_CheckAgentPermissionResult _permissionRp = RollsMary.Share.Utils.CallApi<Supreme_CheckAgentPermissionResult>(_supremeEndPoint, "/sunsupreme/v1/AgentInfo/check_agent_permission", _rt);
                            Logging("GetAgentSMSByTelWithFilter (Supreme_CheckAgentPermission_core)", _now, JsonConvert.SerializeObject(_rt), JsonConvert.SerializeObject(_permissionRp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);



                            if (_permissionRp != null && _permissionRp.BaseRp != null && _permissionRp.BaseRp.ErrCode != "0") {
                                _errCode = Int32.Parse(_permissionRp.BaseRp.ErrCode);
                                _errMsg = _permissionRp.BaseRp.ErrMsg;
                            } else if (_permissionRp.Result[0].agentExternalIds == null) {
                                _errCode = (int)FinanceErrorCode.ERR_PERMISSION_DENIED;
                                _errMsg = FinanceErrorCode.ERR_PERMISSION_DENIED.ToString();
                            } else {
                                _validAgentCodeInList = JsonConvert.SerializeObject(_permissionRp.Result[0].agentExternalIds);

                                List<FinApp_GetAgentSMSByTelWithFilterResult> _lst = _dc.FinApp_GetAgentSMSByTelWithFilter(_validAgentCodeInList, pRt.pDialCode, pRt.pTel, pRt.pFromDate, pRt.pToDate, pRt.pTop, _pKeywords, _pXML_dataList, _pXML_compList, pRt.pBaseAppType).ToList();
                                //List<FinApp_GetAgentSMSByTelWithFilterV2Result> _lst = _dc.FinApp_GetAgentSMSByTelWithFilterV2(_validAgentCodeInList, pRt.pFromDate, pRt.pToDate, pRt.pTop, _pKeywords, _pXML_dataList, _pXML_compList).ToList();

                                if (_lst != null && _lst.Any()) {
                                    foreach (var item in _lst) {
                                        if (!string.IsNullOrEmpty(item.wMessage)) {
                                            string _msg = SMSMessageDecode(item?.wMessage);
                                            item.wMessage = _msg;
                                        }
                                    }

                                    List<AgentSMSByTelWithFilterModel> _rpDataList = new List<AgentSMSByTelWithFilterModel>();
                                    _lst.ForEach(s => _rpDataList.Add(s.CastWithPropertyNames<AgentSMSByTelWithFilterModel>()));
                                    _rp.Lst = _rpDataList;
                                }
                            }
                        }
                    }
                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            Logging("GetAgentSMSByTelWithFilter", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 2.3 訊息功能-訊息詳情 (可過濾內容)
        /// <summary>
        /// 10.3 Get Agent SMS By CompNo With Filter 訊息功能-訊息詳情  (可過濾內容)
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetAgentSMSByCompNoWithFilterRp GetAgentSMSByCompNoWithFilter(GetAgentSMSByCompNoWithFilterRt pRt) {
            GetAgentSMSByCompNoWithFilterRp _rp = new GetAgentSMSByCompNoWithFilterRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (string.IsNullOrEmpty(pRt.pDialCode) || string.IsNullOrEmpty(pRt.pTel) || pRt.pCompNo == null) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
                //} else if (!AccountPasswordVerifyChecking(pRt.pDialCode, pRt.pTel, pRt.pAppsId, pRt.pBaseAppType, ref _errCode, ref _errMsg)) {
            } else {
                try {
                    using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 60;

                        pRt.pPageNum = pRt.pPageNum <= 0 ? 1 : pRt.pPageNum;
                        pRt.pPageSize = pRt.pPageSize <= 0 ? 50 : pRt.pPageSize;

                        string _telNo = '+' + pRt.pDialCode + '-' + pRt.pTel;

                        List<AgentSMSByCompNoSMSGrpFilterListModel> _dataList = new List<AgentSMSByCompNoSMSGrpFilterListModel>();

                        if (pRt != null && pRt.pSMSGrpFilterList != null && pRt.pSMSGrpFilterList.Any()) {
                            foreach (var item in pRt.pSMSGrpFilterList) {
                                if (item != null && !string.IsNullOrEmpty(item.smsGrp)) {
                                    _dataList.Add(new AgentSMSByCompNoSMSGrpFilterListModel() { smsGrp = item.smsGrp });
                                }
                            }
                        }

                        string _pXML_dataList = _dataList == null ? "[]" : JsonConvert.SerializeObject(_dataList);
                        string _pXML_msgKeywordsList = pRt.pMsgKeywords == null ? "[]" : JsonConvert.SerializeObject(pRt.pMsgKeywords);

                        //Get dialCode, tel related agentCodeIn and check SF BO SMS permission
                        List<FinApp_GetLoginTelAgentListResult> _getLoginTelAgentlst = _dc.FinApp_GetLoginTelAgentList(pRt.pDialCode, pRt.pTel).ToList();
                        if (_getLoginTelAgentlst.Count > 0) {
                            List<string> _agentCodeInList = new List<string>();
                            foreach (var item in _getLoginTelAgentlst) {
                                _agentCodeInList.Add(item.AgentCodeIn);
                            }

                            string _agentCodeIns = JsonConvert.SerializeObject(_agentCodeInList);

                            string _validAgentCodeInList = string.Empty;

                            // CheckAgentPermission from dotnet core api
                            Supreme_CheckAgentPermissionRt _rt = new Supreme_CheckAgentPermissionRt() {
                                BaseRequest = new BaseRequestModel() {
                                    MacAddress = "MacAddress",
                                    IpAddr = "IpAddr",
                                    Datetime = DateTime.Now,
                                    UpdBy = 0,
                                    LastUpdDt = null,
                                    AppType = pRt.pBaseAppType,
                                },
                                AgentCodeInJson = _agentCodeIns,
                                DialCode = pRt.pDialCode,
                                Tel = pRt.pTel,
                                Permission = "SMS"
                            };
                            string _supremeEndPoint = _dc.GetSysTableValue_ByItemCode("SUPREME_CORE_API_URL").Select(s => s.ItemValue).FirstOrDefault();
                            Supreme_CheckAgentPermissionResult _permissionRp = RollsMary.Share.Utils.CallApi<Supreme_CheckAgentPermissionResult>(_supremeEndPoint, "/sunsupreme/v1/AgentInfo/check_agent_permission", _rt);
                            Logging("GetAgentSMSByCompNoWithFilter (Supreme_CheckAgentPermission_core)", _now, JsonConvert.SerializeObject(_rt), JsonConvert.SerializeObject(_permissionRp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);

                            if (_permissionRp != null && _permissionRp.BaseRp != null && _permissionRp.BaseRp.ErrCode != "0") {
                                _errCode = Int32.Parse(_permissionRp.BaseRp.ErrCode);
                                _errMsg = _permissionRp.BaseRp.ErrMsg;
                            } else if (_permissionRp.Result[0].agentExternalIds == null) {

                                _errCode = (int)FinanceErrorCode.ERR_PERMISSION_DENIED;
                                _errMsg = FinanceErrorCode.ERR_PERMISSION_DENIED.ToString();
                            } else {
                                _validAgentCodeInList = JsonConvert.SerializeObject(_permissionRp.Result[0].agentExternalIds);

                                List<FinApp_GetAgentSMSByCompNoWithFilterResult> _lst = _dc.FinApp_GetAgentSMSByCompNoWithFilter(_validAgentCodeInList, _telNo, pRt.pCompNo, pRt.pFromDate, pRt.pToDate, _pXML_msgKeywordsList, _pXML_dataList, pRt.pBaseAppType, pRt.pPageNum, pRt.pPageSize).ToList();
                                //List<FinApp_GetAgentSMSByCompNoWithFilterV2Result> _lst = _dc.FinApp_GetAgentSMSByCompNoWithFilterV2(_validAgentCodeInList, pRt.pCompNo, pRt.pFromDate, pRt.pToDate, _pXML_msgKeywordsList, _pXML_dataList, pRt.pPageNum, pRt.pPageSize).ToList();


                                if (_lst != null && _lst.Any()) {
                                    foreach (var item in _lst) {
                                        if (!string.IsNullOrEmpty(item.wMessage)) {
                                            string _msg = SMSMessageDecode(item?.wMessage);
                                            item.wMessage = _msg;
                                        }
                                    }

                                    List<AgentSMSByCompNoModel> _rpDataList = new List<AgentSMSByCompNoModel>();
                                    _lst.ForEach(s => _rpDataList.Add(s.CastWithPropertyNames<AgentSMSByCompNoModel>()));
                                    _rp.Lst = _rpDataList;
                                }
                            }
                        }

                    }
                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            Logging("GetAgentSMSByCompNoWithFilter", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 2.4 訊息功能-設置已讀訊息
        /// <summary>
        /// 10.4 Set SMS Read By MessageId 訊息功能-設置已讀訊息
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public SetSMSReadByMessageIdRp SetSMSReadByMessageId(SetSMSReadByMessageIdRt pRt) {
            SetSMSReadByMessageIdRp _rp = new SetSMSReadByMessageIdRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (pRt == null || pRt.pSMSReadByMessageIdList == null || !pRt.pSMSReadByMessageIdList.Any() || string.IsNullOrEmpty(pRt.pAgentCodeIn) ||
                string.IsNullOrEmpty(pRt.pDialCode) || string.IsNullOrEmpty(pRt.pTel) || pRt.pCompNo == null) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    bool _telContainsInt = pRt.pTel.Any(char.IsDigit);
                    bool _dialCodeContainsInt = pRt.pDialCode.Any(char.IsDigit);
                    if (!_telContainsInt || !_dialCodeContainsInt) {
                        _errCode = (int)FinanceErrorCode.ERR_INVALID_TEL;
                        _errMsg = FinanceErrorCode.ERR_INVALID_TEL.ToString();
                    }

                    using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;

                        if (pRt != null && pRt.pSMSReadByMessageIdList != null && pRt.pSMSReadByMessageIdList.Any() && _errCode == (int)FinanceErrorCode.NoError) {
                            foreach (var item in pRt.pSMSReadByMessageIdList) {
                                if (item != null && !string.IsNullOrEmpty(item.messageId)) {
                                    _dc.Finance_SetSMSReadByMessageId(pRt.pAgentCodeIn, pRt.pDialCode, pRt.pTel, pRt.pCompNo, item.messageId, item.smsType, ref _errCode, ref _errMsg).ToList();
                                }
                            }
                        }
                    }

                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            Logging("SetSMSReadByMessageId", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 2.5 訊息功能-獲取未讀訊息總數
        /// <summary>
        /// 2.5 Get SMS Total Unread By Tel 訊息功能-獲取未讀訊息總數
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetSMSTotUnreadByTelRp GetSMSTotUnreadByTel(GetSMSTotUnreadByTelRt pRt) {
            GetSMSTotUnreadByTelRp _rp = new GetSMSTotUnreadByTelRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (string.IsNullOrEmpty(pRt.pDialCode) || string.IsNullOrEmpty(pRt.pTel)) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();

                //} else if (!AccountPasswordVerifyChecking(pRt.pDialCode, pRt.pTel, pRt.pAppsId, ref _errCode, ref _errMsg)) {
            } else {
                try {
                    using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;

                        //Get dialCode, tel related agentCodeIn and check SF BO SMS permission
                        List<FinApp_GetLoginTelAgentListResult> _getLoginTelAgentlst = _dc.FinApp_GetLoginTelAgentList(pRt.pDialCode, pRt.pTel).ToList();
                        if (_getLoginTelAgentlst.Count > 0) {
                            List<string> _agentCodeInList = new List<string>();
                            foreach (var item in _getLoginTelAgentlst) {
                                _agentCodeInList.Add(item.AgentCodeIn);
                            }

                            string _agentCodeIns = JsonConvert.SerializeObject(_agentCodeInList);

                            string _validAgentCodeInList = string.Empty;
                            // CheckAgentPermission from dotnet core api
                            Supreme_CheckAgentPermissionRt _rt = new Supreme_CheckAgentPermissionRt() {
                                BaseRequest = new BaseRequestModel() {
                                    MacAddress = "MacAddress",
                                    IpAddr = "IpAddr",
                                    Datetime = DateTime.Now,
                                    UpdBy = 0,
                                    LastUpdDt = null,
                                    AppType = pRt.pBaseAppType,
                                },
                                AgentCodeInJson = _agentCodeIns,
                                DialCode = pRt.pDialCode,
                                Tel = pRt.pTel,
                                Permission = "SMS"
                            };
                            string _supremeEndPoint = _dc.GetSysTableValue_ByItemCode("SUPREME_CORE_API_URL").Select(s => s.ItemValue).FirstOrDefault();
                            Supreme_CheckAgentPermissionResult _permissionRp = RollsMary.Share.Utils.CallApi<Supreme_CheckAgentPermissionResult>(_supremeEndPoint, "/sunsupreme/v1/AgentInfo/check_agent_permission", _rt);
                            Logging("GetSMSTotUnreadByTel (Supreme_CheckAgentPermission_core)", _now, JsonConvert.SerializeObject(_rt), JsonConvert.SerializeObject(_permissionRp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);




                            if (_permissionRp != null && _permissionRp.BaseRp != null && _permissionRp.BaseRp.ErrCode != "0") {
                                _errCode = Int32.Parse(_permissionRp.BaseRp.ErrCode);
                                _errMsg = _permissionRp.BaseRp.ErrMsg;
                            } else if (_permissionRp.Result[0].agentExternalIds == null) {

                                _rp.wTotUnreadCnt = 0;
                            } else {
                                _validAgentCodeInList = JsonConvert.SerializeObject(_permissionRp.Result[0].agentExternalIds);

                                List<FinApp_GetSMSTotUnreadByTelResult> _lst = _dc.FinApp_GetSMSTotUnreadByTel(_validAgentCodeInList, pRt.pDialCode, pRt.pTel).ToList();

                                if (_lst != null && _lst.Any()) {
                                    _rp.wTotUnreadCnt = _lst.FirstOrDefault()?.wTotUnreadCnt;
                                } else {
                                    _rp.wTotUnreadCnt = 0;
                                }
                            }
                        } else {
                            _rp.wTotUnreadCnt = 0;
                        }
                    }
                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            Logging("GetSMSTotUnreadByTel", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 2.6 訊息功能-訊息內容
        /// <summary>
        /// 2.6 Get Agent SMS By MessageId  訊息功能-訊息內容
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetAgentSMSByMessageIdRp GetAgentSMSByMessageId(GetAgentSMSByMessageIdRt pRt) {
            GetAgentSMSByMessageIdRp _rp = new GetAgentSMSByMessageIdRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (string.IsNullOrEmpty(pRt.pMessageID) || string.IsNullOrEmpty(pRt.pSMSType) || string.IsNullOrEmpty(pRt.pTel)) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 60;

                        string _telNo = pRt.pTel;
                        if (!string.IsNullOrEmpty(pRt.pDialCode) && !string.IsNullOrEmpty(pRt.pTel)) {
                            _telNo = '+' + pRt.pDialCode + '-' + pRt.pTel;
                        }

                        List<Finance_GetAgentSMSByMessageIdResult> _lst = _dc.Finance_GetAgentSMSByMessageId(pRt.pMessageID, _telNo, pRt.pSMSType).ToList();

                        if (_lst != null && _lst.Any()) {

                            //Get dialCode, tel related agentCodeIn and check SF BO SMS permission
                            List<FinApp_GetLoginTelAgentListResult> _getLoginTelAgentlst = _dc.FinApp_GetLoginTelAgentList(pRt.pDialCode, pRt.pTel).ToList();
                            List<string> _agentCodeInList = new List<string>();
                            foreach (var item in _getLoginTelAgentlst) {
                                _agentCodeInList.Add(item.AgentCodeIn);
                            }

                            string _agentCodeIns = _agentCodeInList == null ? "[]" : JsonConvert.SerializeObject(_agentCodeInList);

                            // CheckAgentPermission from dotnet core api
                            Supreme_CheckAgentPermissionRt _rt = new Supreme_CheckAgentPermissionRt() {
                                BaseRequest = new BaseRequestModel() {
                                    MacAddress = "MacAddress",
                                    IpAddr = "IpAddr",
                                    Datetime = DateTime.Now,
                                    UpdBy = 0,
                                    LastUpdDt = null,
                                    AppType = pRt.pBaseAppType,
                                },
                                AgentCodeInJson = _agentCodeIns,
                                DialCode = pRt.pDialCode,
                                Tel = pRt.pTel,
                                Permission = "SMS"
                            };
                            string _supremeEndPoint = _dc.GetSysTableValue_ByItemCode("SUPREME_CORE_API_URL").Select(s => s.ItemValue).FirstOrDefault();
                            Supreme_CheckAgentPermissionResult _permissionRp = RollsMary.Share.Utils.CallApi<Supreme_CheckAgentPermissionResult>(_supremeEndPoint, "/sunsupreme/v1/AgentInfo/check_agent_permission", _rt);
                            Logging("GetAgentSMSByMessageId (Supreme_CheckAgentPermission_core)", _now, JsonConvert.SerializeObject(_rt), JsonConvert.SerializeObject(_permissionRp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);



                            if (_permissionRp != null && _permissionRp.BaseRp != null && _permissionRp.BaseRp.ErrCode != "0") {
                                _errCode = Int32.Parse(_permissionRp.BaseRp.ErrCode);
                                _errMsg = _permissionRp.BaseRp.ErrMsg;
                            } else if (_permissionRp.Result[0].agentExternalIds == null) {
                                _errCode = (int)FinanceErrorCode.ERR_PERMISSION_DENIED;
                                _errMsg = FinanceErrorCode.ERR_PERMISSION_DENIED.ToString();
                            } else {
                                string _msg = SMSMessageDecode(_lst.FirstOrDefault()?.wMessage);
                                _rp.wMessageID = _lst.FirstOrDefault()?.wMessageId;
                                _rp.wMessage = _msg;
                                _rp.wSendDateTime = _lst.FirstOrDefault()?.wSendDateTime;
                                _rp.wAgentCodeIn = _lst.FirstOrDefault()?.wAgentCodeIn;
                                _rp.wTel = _lst.FirstOrDefault()?.wTel;
                                _rp.wCompNo = _lst.FirstOrDefault()?.wCompNo;
                                _rp.wCompCName = _lst.FirstOrDefault()?.wCompCName;
                            }
                        } else {
                            _errCode = (int)FinanceErrorCode.ERR_ACTIVE_RECORDS_NOT_FOUND;
                            _errMsg = FinanceErrorCode.ERR_ACTIVE_RECORDS_NOT_FOUND.ToString();
                        }
                    }
                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            Logging("GetAgentSMSByMessageId", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 2.7 訊息功能-全部訊息詳情
        /// <summary>
        /// 2.7 Get All SMS By CompNo 訊息功能-全部訊息詳情
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetAllSMSByCompNoRp GetAllSMSByCompNo(GetAllSMSByCompNoRt pRt) {
            GetAllSMSByCompNoRp _rp = new GetAllSMSByCompNoRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (string.IsNullOrEmpty(pRt.pDialCode) || string.IsNullOrEmpty(pRt.pTel) || pRt.pCompNo == null) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
                //} else if (!AccountPasswordVerifyChecking(pRt.pDialCode, pRt.pTel, pRt.pAppsId, pRt.pBaseAppType, ref _errCode, ref _errMsg)) {
            } else {
                try {
                    using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 60;

                        string _telNo = '+' + pRt.pDialCode + '-' + pRt.pTel;
                        char _pStartDateMin = (pRt.pStartDate == DateTime.MinValue || pRt.pStartDate == null) ? _pStartDateMin = 'Y' : 'N';
                        char _pEndDateMax = (pRt.pEndDate == DateTime.MaxValue || pRt.pEndDate == null) ? _pEndDateMax = 'Y' : 'N';

                        pRt.pTop = (pRt.pTop <= 0) ? pRt.pTop = 50 : pRt.pTop;


                        //Get dialCode, tel related agentCodeIn and check SF BO SMS permission
                        List<FinApp_GetLoginTelAgentListResult> _getLoginTelAgentlst = _dc.FinApp_GetLoginTelAgentList(pRt.pDialCode, pRt.pTel).ToList();
                        if (_getLoginTelAgentlst.Count > 0) {
                            List<string> _agentCodeInList = new List<string>();
                            foreach (var item in _getLoginTelAgentlst) {
                                _agentCodeInList.Add(item.AgentCodeIn);
                            }

                            string _agentCodeIns = _agentCodeInList == null ? "[]" : JsonConvert.SerializeObject(_agentCodeInList);
                            string _validAgentCodeInList = string.Empty;


                            // CheckAgentPermission from dotnet core api
                            Supreme_CheckAgentPermissionRt _rt = new Supreme_CheckAgentPermissionRt() {
                                BaseRequest = new BaseRequestModel() {
                                    MacAddress = "MacAddress",
                                    IpAddr = "IpAddr",
                                    Datetime = DateTime.Now,
                                    UpdBy = 0,
                                    LastUpdDt = null,
                                    AppType = pRt.pBaseAppType,
                                },
                                AgentCodeInJson = _agentCodeIns,
                                DialCode = pRt.pDialCode,
                                Tel = pRt.pTel,
                                Permission = "SMS"
                            };
                            string _supremeEndPoint = _dc.GetSysTableValue_ByItemCode("SUPREME_CORE_API_URL").Select(s => s.ItemValue).FirstOrDefault();
                            Supreme_CheckAgentPermissionResult _permissionRp = RollsMary.Share.Utils.CallApi<Supreme_CheckAgentPermissionResult>(_supremeEndPoint, "/sunsupreme/v1/AgentInfo/check_agent_permission", _rt);
                            Logging("GetAllSMSByCompNo (Supreme_CheckAgentPermission_core)", _now, JsonConvert.SerializeObject(_rt), JsonConvert.SerializeObject(_permissionRp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);

                            if (_permissionRp != null && _permissionRp.BaseRp != null && _permissionRp.BaseRp.ErrCode != "0") {
                                _errCode = Int32.Parse(_permissionRp.BaseRp.ErrCode);
                                _errMsg = _permissionRp.BaseRp.ErrMsg;
                            } else if (_permissionRp.Result[0].agentExternalIds == null) {
                                _errCode = (int)FinanceErrorCode.ERR_PERMISSION_DENIED;
                                _errMsg = FinanceErrorCode.ERR_PERMISSION_DENIED.ToString();
                            } else {
                                _validAgentCodeInList = JsonConvert.SerializeObject(_permissionRp.Result[0].agentExternalIds);

                                List<FinApp_GetAllSMSByCompNoResult> _lst = _dc.FinApp_GetAllSMSByCompNo(_validAgentCodeInList, _telNo, pRt.pCompNo, pRt.pTop, pRt.pStartDate, pRt.pEndDate, _pStartDateMin, _pEndDateMax, pRt.pBaseAppType).ToList();
                                // List<FinApp_GetAllSMSByCompNoV2Result> _lst = _dc.FinApp_GetAllSMSByCompNoV2(_validAgentCodeInList, pRt.pCompNo, pRt.pTop, pRt.pStartDate, pRt.pEndDate, _pStartDateMin, _pEndDateMax).ToList();



                                if (_lst != null && _lst.Any()) {

                                    foreach (var item in _lst) {
                                        if (!string.IsNullOrEmpty(item.wMessage)) {
                                            string _msg = SMSMessageDecode(item?.wMessage);
                                            item.wMessage = _msg;
                                        }
                                    }

                                    List<AllSMSByCompNoModel> _rpDataList = new List<AllSMSByCompNoModel>();
                                    _lst.ForEach(s => _rpDataList.Add(s.CastWithPropertyNames<AllSMSByCompNoModel>()));
                                    _rp.Lst = _rpDataList;
                                }
                            }
                        }
                    }
                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            Logging("GetAllSMSByCompNo", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 2.8 訊息功能-全部訊息詳情 (最新十條和未讀加上下五條)
        /// <summary>
        /// 2.8 Get Latest And Unread SMS 訊息功能-全部訊息詳情 (最新十條和未讀加上下五條)
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetLatestAndUnreadSMSRp GetLatestAndUnreadSMS(GetLatestAndUnreadSMSRt pRt) {
            GetLatestAndUnreadSMSRp _rp = new GetLatestAndUnreadSMSRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (string.IsNullOrEmpty(pRt.pDialCode) || string.IsNullOrEmpty(pRt.pTel) || pRt.pCompNo == null) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
                //} else if (!AccountPasswordVerifyChecking(pRt.pDialCode, pRt.pTel, pRt.pAppsId, pRt.pBaseAppType, ref _errCode, ref _errMsg)) {
            } else {
                try {
                    using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 60;

                        //Get dialCode, tel related agentCodeIn and check SF BO SMS permission
                        List<FinApp_GetLoginTelAgentListResult> _getLoginTelAgentlst = _dc.FinApp_GetLoginTelAgentList(pRt.pDialCode, pRt.pTel).ToList();
                        if (_getLoginTelAgentlst.Count > 0) {
                            List<string> _agentCodeInList = new List<string>();
                            foreach (var item in _getLoginTelAgentlst) {
                                Console.WriteLine(item.AgentCodeIn);
                                _agentCodeInList.Add(item.AgentCodeIn);
                            }

                            string _agentCodeIns = JsonConvert.SerializeObject(_agentCodeInList);
                            string _validAgentCodeInList = string.Empty;
                            // CheckAgentPermission from dotnet core api
                            Supreme_CheckAgentPermissionRt _rt = new Supreme_CheckAgentPermissionRt() {
                                BaseRequest = new BaseRequestModel() {
                                    MacAddress = "MacAddress",
                                    IpAddr = "IpAddr",
                                    Datetime = DateTime.Now,
                                    UpdBy = 0,
                                    LastUpdDt = null,
                                    AppType = pRt.pBaseAppType,
                                },
                                AgentCodeInJson = _agentCodeIns,
                                DialCode = pRt.pDialCode,
                                Tel = pRt.pTel,
                                Permission = "SMS"
                            };
                            string _supremeEndPoint = _dc.GetSysTableValue_ByItemCode("SUPREME_CORE_API_URL").Select(s => s.ItemValue).FirstOrDefault();
                            Supreme_CheckAgentPermissionResult _permissionRp = RollsMary.Share.Utils.CallApi<Supreme_CheckAgentPermissionResult>(_supremeEndPoint, "/sunsupreme/v1/AgentInfo/check_agent_permission", _rt);
                            Logging("GetLatestAndUnreadSMS (Supreme_CheckAgentPermission_core)", _now, JsonConvert.SerializeObject(_rt), JsonConvert.SerializeObject(_permissionRp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);

                            if (_permissionRp != null && _permissionRp.BaseRp != null && _permissionRp.BaseRp.ErrCode != "0") {
                                _errCode = Int32.Parse(_permissionRp.BaseRp.ErrCode);
                                _errMsg = _permissionRp.BaseRp.ErrMsg;
                            } else if (_permissionRp.Result[0].agentExternalIds == null) {
                                _errCode = (int)FinanceErrorCode.ERR_PERMISSION_DENIED;
                                _errMsg = FinanceErrorCode.ERR_PERMISSION_DENIED.ToString();
                            } else {
                                _validAgentCodeInList = JsonConvert.SerializeObject(_permissionRp.Result[0].agentExternalIds);

                                List<FinApp_GetLatestAndUnreadSMSResult> _lst = _dc.FinApp_GetLatestAndUnreadSMS(_validAgentCodeInList, pRt.pDialCode, pRt.pTel, pRt.pCompNo, pRt.pBaseAppType).ToList();
                                //List<FinApp_GetLatestAndUnreadSMSV2Result> _lst = _dc.FinApp_GetLatestAndUnreadSMSV2(_validAgentCodeInList, pRt.pDialCode, pRt.pTel, pRt.pCompNo).ToList();


                                if (_lst != null && _lst.Any()) {
                                    foreach (var item in _lst) {
                                        if (!string.IsNullOrEmpty(item.wMessage)) {
                                            string _msg = SMSMessageDecode(item?.wMessage);
                                            item.wMessage = _msg;
                                        }
                                    }

                                    _lst.Where(s => s.type == "UNREAD").ToList().ForEach(s => _rp.UnreadLst.Add(s.CastWithPropertyNames<LatestAndUnreadSMSModel>()));
                                    _lst.Where(s => s.type == "LATEST").ToList().ForEach(s => _rp.LatestLst.Add(s.CastWithPropertyNames<LatestAndUnreadSMSModel>()));
                                }
                            }
                        }
                    }
                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            Logging("GetLatestAndUnreadSMS", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 2.9 訊息功能-設置已讀訊息 (按場館)
        /// <summary>
        /// 2.9 Set SMS As Read By CompNo 訊息功能-設置已讀訊息 (按場館)
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public SetSMSReadByCompNoRp SetSMSReadByCompNo(SetSMSReadByCompNoRt pRt) {
            SetSMSReadByCompNoRp _rp = new SetSMSReadByCompNoRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (string.IsNullOrEmpty(pRt.pDialCode) || string.IsNullOrEmpty(pRt.pTel) || pRt.pCompNo == null) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {

                    bool _telContainsInt = pRt.pTel.Any(char.IsDigit);
                    bool _dialCodeContainsInt = pRt.pDialCode.Any(char.IsDigit);
                    if (!_telContainsInt || !_dialCodeContainsInt) {
                        _errCode = (int)FinanceErrorCode.ERR_INVALID_TEL;
                        _errMsg = FinanceErrorCode.ERR_INVALID_TEL.ToString();
                    }

                    if (_errCode == (int)FinanceErrorCode.NoError) {
                        using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                            _dc.CommandTimeout = 45;
                            _dc.Finance_SetSMSReadByCompNo(pRt.pDialCode, pRt.pTel, pRt.pCompNo, pRt.pBaseAppType, ref _errCode, ref _errMsg).ToList();
                        }
                    }

                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            Logging("SetSMSReadByCompNo", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 2.10 訊息功能-全部訊息詳情 (上下五條)
        /// <summary>
        /// 2.10 Get Ten Messages By MessageId 訊息功能-全部訊息詳情 (上下五條)
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetTenMessageByMessageIdRp GetTenMessageByMessageId(GetTenMessageByMessageIdRt pRt) {
            GetTenMessageByMessageIdRp _rp = new GetTenMessageByMessageIdRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (string.IsNullOrEmpty(pRt.pDialCode) || string.IsNullOrEmpty(pRt.pTel) || string.IsNullOrEmpty(pRt.pMessageId) || string.IsNullOrEmpty(pRt.pSMSType) || pRt.pCompNo == null) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
                //} else if (!AccountPasswordVerifyChecking(pRt.pDialCode, pRt.pTel, pRt.pAppsId, pRt.pBaseAppType, ref _errCode, ref _errMsg)) {
            } else {
                try {
                    using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 60;
                        //Get dialCode, tel related agentCodeIn and check SF BO SMS permission
                        List<FinApp_GetLoginTelAgentListResult> _getLoginTelAgentlst = _dc.FinApp_GetLoginTelAgentList(pRt.pDialCode, pRt.pTel).ToList();
                        if (_getLoginTelAgentlst.Count > 0) {
                            List<string> _agentCodeInList = new List<string>();
                            foreach (var item in _getLoginTelAgentlst) {
                                Console.WriteLine(item.AgentCodeIn);
                                _agentCodeInList.Add(item.AgentCodeIn);
                            }

                            string _agentCodeIns = JsonConvert.SerializeObject(_agentCodeInList);

                            string _validAgentCodeInList = string.Empty;
                            // CheckAgentPermission from dotnet core api

                            Supreme_CheckAgentPermissionRt _rt = new Supreme_CheckAgentPermissionRt() {
                                BaseRequest = new BaseRequestModel() {
                                    MacAddress = "MacAddress",
                                    IpAddr = "IpAddr",
                                    Datetime = DateTime.Now,
                                    UpdBy = 0,
                                    LastUpdDt = null,

                                    AppType = pRt.pBaseAppType,
                                },
                                AgentCodeInJson = _agentCodeIns,
                                DialCode = pRt.pDialCode,
                                Tel = pRt.pTel,
                                Permission = "SMS"
                            };
                            string _supremeEndPoint = _dc.GetSysTableValue_ByItemCode("SUPREME_CORE_API_URL").Select(s => s.ItemValue).FirstOrDefault();
                            Supreme_CheckAgentPermissionResult _permissionRp = RollsMary.Share.Utils.CallApi<Supreme_CheckAgentPermissionResult>(_supremeEndPoint, "/sunsupreme/v1/AgentInfo/check_agent_permission", _rt);
                            Logging("GetTenMessageByMessageId (Supreme_CheckAgentPermission_core)", _now, JsonConvert.SerializeObject(_rt), JsonConvert.SerializeObject(_permissionRp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);

                            if (_permissionRp != null && _permissionRp.BaseRp != null && _permissionRp.BaseRp.ErrCode != "0") {
                                _errCode = Int32.Parse(_permissionRp.BaseRp.ErrCode);
                                _errMsg = _permissionRp.BaseRp.ErrMsg;
                            } else if (_permissionRp.Result[0].agentExternalIds == null) {
                                _errCode = (int)FinanceErrorCode.ERR_PERMISSION_DENIED;
                                _errMsg = FinanceErrorCode.ERR_PERMISSION_DENIED.ToString();
                            } else {
                                _validAgentCodeInList = JsonConvert.SerializeObject(_permissionRp.Result[0].agentExternalIds);
                                List<FinApp_GetTenMessageByMessageIdResult> _lst = _dc.FinApp_GetTenMessageByMessageId(_validAgentCodeInList, pRt.pDialCode, pRt.pTel, pRt.pCompNo, pRt.pMessageId, pRt.pSMSType, pRt.pBaseAppType).ToList();
                                //List<FinApp_GetTenMessageByMessageIdV2Result> _lst = _dc.FinApp_GetTenMessageByMessageV2Id(_validAgentCodeInList, pRt.pDialCode, pRt.pTel, pRt.pCompNo, pRt.pMessageId, pRt.pSMSType).ToList();
                                if (_lst != null && _lst.Any()) {
                                    foreach (var item in _lst) {
                                        if (!string.IsNullOrEmpty(item.wMessage)) {
                                            string _msg = SMSMessageDecode(item?.wMessage);
                                            item.wMessage = _msg;
                                        }
                                    }

                                    _lst.ForEach(s => _rp.Lst.Add(s.CastWithPropertyNames<GetTenMessageByMessageIdModel>()));
                                }
                            }
                        }
                    }
                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            Logging("GetTenMessageByMessageId", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 2.11 訊息功能-訊息列表詳情 (可過濾內容)
        /// <summary>
        /// 2.11 Get Agent SMS By Tel With Filter Detail 訊息功能-訊息列表詳情 (可過濾內容)
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetAgentSMSByTelWithFilterDtlRp GetAgentSMSByTelWithFilterDtl(GetAgentSMSByTelWithFilterDtlRt pRt) {
            GetAgentSMSByTelWithFilterDtlRp _rp = new GetAgentSMSByTelWithFilterDtlRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;
            string _temp = string.Empty;

            if (string.IsNullOrEmpty(pRt.pDialCode) || string.IsNullOrEmpty(pRt.pTel)) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
                //} else if (!AccountPasswordVerifyChecking(pRt.pDialCode, pRt.pTel, pRt.pAppsId, pRt.pBaseAppType, ref _errCode, ref _errMsg)) {
            } else {
                try {
                    using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 60;

                        List<SMSGrpFilterListModel> _dataList = new List<SMSGrpFilterListModel>();

                        if (pRt != null && pRt.pSMSGrpFilterList != null && pRt.pSMSGrpFilterList.Any()) {
                            foreach (var item in pRt.pSMSGrpFilterList) {
                                if (item != null && !string.IsNullOrEmpty(item.smsGrp)) {
                                    _dataList.Add(new SMSGrpFilterListModel() { smsGrp = item.smsGrp });
                                }
                            }
                        }


                        string _pXML_dataList = JsonConvert.SerializeObject(_dataList);
                        string _pKeywords = pRt.pMsgKeywords == null ? "[]" : JsonConvert.SerializeObject(pRt.pMsgKeywords);

                        //Get dialCode, tel related agentCodeIn and check SF BO SMS permission
                        List<FinApp_GetLoginTelAgentListResult> _getLoginTelAgentlst = _dc.FinApp_GetLoginTelAgentList(pRt.pDialCode, pRt.pTel).ToList();
                        if (_getLoginTelAgentlst.Count > 0) {
                            List<string> _agentCodeInList = new List<string>();
                            foreach (var item in _getLoginTelAgentlst) {
                                _agentCodeInList.Add(item.AgentCodeIn);
                            }

                            string _agentCodeIns = JsonConvert.SerializeObject(_agentCodeInList);

                            string _validAgentCodeInList = string.Empty;
                            // CheckAgentPermission from dotnet core api
                            Supreme_CheckAgentPermissionRt _rt = new Supreme_CheckAgentPermissionRt() {
                                BaseRequest = new BaseRequestModel() {
                                    MacAddress = "MacAddress",
                                    IpAddr = "IpAddr",
                                    Datetime = DateTime.Now,
                                    UpdBy = 0,
                                    LastUpdDt = null,
                                    AppType = pRt.pBaseAppType,
                                },
                                AgentCodeInJson = _agentCodeIns,
                                DialCode = pRt.pDialCode,
                                Tel = pRt.pTel,
                                Permission = "SMS"
                            };
                            string _supremeEndPoint = _dc.GetSysTableValue_ByItemCode("SUPREME_CORE_API_URL").Select(s => s.ItemValue).FirstOrDefault();
                            Supreme_CheckAgentPermissionResult _permissionRp = RollsMary.Share.Utils.CallApi<Supreme_CheckAgentPermissionResult>(_supremeEndPoint, "/sunsupreme/v1/AgentInfo/check_agent_permission", _rt);
                            Logging("GetAgentSMSByTelWithFilterDtl (Supreme_CheckAgentPermission_core)", _now, JsonConvert.SerializeObject(_rt), JsonConvert.SerializeObject(_permissionRp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);

                            if (_permissionRp != null && _permissionRp.BaseRp != null && _permissionRp.BaseRp.ErrCode != "0") {
                                _errCode = Int32.Parse(_permissionRp.BaseRp.ErrCode);
                                _errMsg = _permissionRp.BaseRp.ErrMsg;
                            } else if (_permissionRp.Result[0].agentExternalIds == null) {
                                _errCode = (int)FinanceErrorCode.ERR_PERMISSION_DENIED;
                                _errMsg = FinanceErrorCode.ERR_PERMISSION_DENIED.ToString();
                            } else {

                                pRt.pPageNum = pRt.pPageNum <= 0 ? 1 : pRt.pPageNum;
                                pRt.pPageSize = pRt.pPageSize <= 0 ? 50 : pRt.pPageSize;

                                _validAgentCodeInList = JsonConvert.SerializeObject(_permissionRp.Result[0].agentExternalIds);

                                List<FinApp_GetAgentSMSByTelWithFilterDtlResult> _lst = _dc.FinApp_GetAgentSMSByTelWithFilterDtl(_validAgentCodeInList, pRt.pDialCode, pRt.pTel, pRt.pFromDate, pRt.pToDate, _pKeywords, _pXML_dataList, pRt.pCompNo, pRt.pBaseAppType, pRt.pPageNum, pRt.pPageSize).ToList();
                                //List<FinApp_GetAgentSMSByTelWithFilterDtlV2Result> _lst = _dc.FinApp_GetAgentSMSByTelWithFilterDtlV2(_validAgentCodeInList, pRt.pFromDate, pRt.pToDate, _pKeywords, _pXML_dataList, pRt.pCompNo, pRt.pPageNum, pRt.pPageSize).ToList();

                                if (_lst != null && _lst.Any()) {
                                    foreach (var item in _lst) {
                                        if (!string.IsNullOrEmpty(item.wMessage)) {
                                            string _msg = SMSMessageDecode(item.wMessage);
                                            item.wMessage = _msg;
                                        }
                                    }

                                    List<AgentSMSByTelWithFilterDtlModel> _rpDataList = new List<AgentSMSByTelWithFilterDtlModel>();
                                    _lst.ForEach(s => _rpDataList.Add(s.CastWithPropertyNames<AgentSMSByTelWithFilterDtlModel>()));
                                    _rp.Lst = _rpDataList;
                                }
                            }
                        }
                    }
                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }


            Logging("GetAgentSMSByTelWithFilterDtl", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 3.1 轉賬-戶口存卡結餘
        /// <summary>
        /// 3.1 Get Agent StoreCashChip 轉賬-戶口存卡結餘
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetAgentStoreCashChipRp GetAgentStoreCashChip(GetAgentStoreCashChipRt pRt) {
            GetAgentStoreCashChipRp _rp = new GetAgentStoreCashChipRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (string.IsNullOrEmpty(pRt.pAgentCodeIn)) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;
                        List<FinApp_GetAgentStoreCashChipResult> _lst = new List<FinApp_GetAgentStoreCashChipResult>();
                        _lst = _dc.FinApp_GetAgentStoreCashChip(pRt.pAgentCodeIn, pRt.pLocation, pRt.pCurrCode, pRt.pBaseAppType).ToList();

                        if (_lst != null && _lst.Any()) {
                            _rp = _lst.FirstOrDefault()?.CastWithPropertyNames<GetAgentStoreCashChipRp>();
                        }
                    }

                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }


            Logging("GetAgentStoreCashChip", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 3.2 轉賬-戶口地區存卡結餘
        /// <summary>
        /// 3.2 Get Agent Store Cash Chip By Location 轉賬-戶口地區存卡結餘
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetAgentStoreCashChipByLocationRp GetAgentStoreCashChipByLocation(GetAgentStoreCashChipByLocationRt pRt) {
            GetAgentStoreCashChipByLocationRp _rp = new GetAgentStoreCashChipByLocationRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (string.IsNullOrEmpty(pRt.pAgentCodeIn)) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;
                        List<FinApp_GetAgentStoreCashChipByLocationResult> _lst = new List<FinApp_GetAgentStoreCashChipByLocationResult>();
                        _lst = _dc.FinApp_GetAgentStoreCashChipByLocation(pRt.pAgentCodeIn, pRt.pLocation, pRt.pCurrCode, pRt.pBaseAppType).ToList();

                        if (_lst != null && _lst.Any()) {
                            _lst.ForEach(s => _rp.Lst.Add(s.CastWithPropertyNames<AgentStoreCashChipByLocationModel>()));
                        }
                    }

                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            Logging("GetAgentStoreCashChipByLocation", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 3.3 轉賬-轉帳詳情
        /// <summary>
        /// 3.3 Get Transfer Centre Detail 轉賬-轉帳詳情
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetTransferCentreDetailRp GetTransferCentreDetail(GetTransferCentreDetailRt pRt) {
            GetTransferCentreDetailRp _rp = new GetTransferCentreDetailRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (string.IsNullOrEmpty(pRt.pRowId)) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;
                        List<FinApp_GetTransferCentreDetailResult> _lst = new List<FinApp_GetTransferCentreDetailResult>();
                        _lst = _dc.FinApp_GetTransferCentreDetail(pRt.pRowId).ToList();

                        if (_lst != null && _lst.Any()) {
                            _rp = _lst.FirstOrDefault().CastWithPropertyNames<GetTransferCentreDetailRp>();
                            _lst.ForEach(s => _rp.Lst.Add(s.CastWithPropertyNames<GetTransferCentreDetailModel>()));
                        } else {
                            _errCode = (int)FinanceErrorCode.ERR_RECORD_NOT_EXIST;
                            _errMsg = FinanceErrorCode.ERR_RECORD_NOT_EXIST.ToString();
                        }
                    }


                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            Logging("GetTransferCentreDetail", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 3.4 轉賬-轉帳預覽
        /// <summary>
        /// 3.4 Get Transfer Preview 轉賬-轉帳預覽
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetTransferPreviewRp GetTransferPreview(GetTransferPreviewRt pRt) {
            GetTransferPreviewRp _rp = new GetTransferPreviewRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (string.IsNullOrEmpty(pRt.pLicenseKey) || string.IsNullOrEmpty(pRt.pDialCode) || string.IsNullOrEmpty(pRt.pTel) || string.IsNullOrEmpty(pRt.pAgentCodeIn)) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;
                        List<SetTransferModel> _fromData = new List<SetTransferModel>();
                        List<SetTransferModel> _toData = new List<SetTransferModel>();

                        string _agentCodeInFrom = !string.IsNullOrEmpty(pRt.pAgentCodeIn) ? pRt.pAgentCodeIn : "0";
                        string _agnetCNameFrom = string.Empty;
                        string _agentCodeInFromAuth = string.Empty;
                        string _agnetCNameFromAuth = string.Empty;
                        string _agentCodeInTo = string.Empty;
                        string _agnetCNameTo = string.Empty;

                        List<Finance_GetAgentAuthByAgentCodeInResult> _rtnFAgentAuthList = _dc.Finance_GetAgentAuthByAgentCodeIn(_agentCodeInFrom, ref _errCode, ref _errMsg).ToList();
                        if (_rtnFAgentAuthList != null && _rtnFAgentAuthList.Any()) {

                            foreach (var item in _rtnFAgentAuthList) {
                                if (item.wType == "AUTH") {
                                    _agentCodeInFromAuth = item.wAgentCodeIn;
                                    _agnetCNameFromAuth = item.wAgentCName;
                                } else if (item.wType == "AGENT") {
                                    _agentCodeInFrom = item.wAgentCodeIn;
                                    _agnetCNameFrom = item.wAgentCName;
                                }
                            }
                        }

                        if (pRt.pSFAppsSetTransferCentreData != null && pRt.pSFAppsSetTransferCentreData.Count > 0) {
                            foreach (var item in pRt.pSFAppsSetTransferCentreData) {
                                _fromData.Add(new SetTransferModel() {
                                    wAgentCodeIn = _agentCodeInFrom ?? string.Empty,
                                    wAgentCodeIn_Auth = _agentCodeInFromAuth ?? string.Empty,
                                    wCName = _agnetCNameFrom ?? string.Empty,
                                    wCName_Auth = _agnetCNameFromAuth ?? string.Empty,
                                    wAmount = item.wAmount,
                                    wCurrCode = item.wCurrCode,
                                    wUpdBy = 1000000000,
                                    wAuthBy = 1000000000
                                });

                                if (item.Sub_Data != null && item.Sub_Data.Count > 0) {
                                    foreach (var Subitem in item.Sub_Data) {
                                        _agentCodeInTo = Subitem.wAgentCodeIn;
                                        List<Finance_GetAgentByAgentCodeInResult> _rtnTAgentList = _dc.Finance_GetAgentByAgentCodeIn(_agentCodeInTo, ref _errCode, ref _errMsg).ToList();
                                        if (_rtnTAgentList != null && _rtnTAgentList.Any()) {
                                            _agentCodeInTo = _rtnTAgentList.FirstOrDefault()?.AgentCodeIn;
                                            _agnetCNameTo = _rtnTAgentList.FirstOrDefault()?.CName;
                                        }

                                        _toData.Add(new SetTransferModel() {
                                            wAgentCodeIn = _agentCodeInTo ?? string.Empty,
                                            wCName = _agnetCNameTo ?? string.Empty,
                                            wAmount = Subitem.wAmount,
                                            wCurrCode = Subitem.wCurrCode,
                                            wLocation = Subitem.wLocation
                                        });
                                    }
                                } else {
                                    _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                                    _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
                                }
                            }
                        } else {
                            _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                            _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
                        }

                        if (_fromData != null && _toData != null && _errCode == (int)FinanceErrorCode.NoError) {
                            XElement _pXML_fm = null;
                            string _XMLStr_fm = Transform.ToXML<SetTransferModel>(_fromData).InnerXml;
                            _pXML_fm = XElement.Parse(_XMLStr_fm);

                            XElement _pXML_to = null;
                            string _XMLStr_to = Transform.ToXML<SetTransferModel>(_toData).InnerXml;
                            _pXML_to = XElement.Parse(_XMLStr_to);

                            List<Finance_GetTransferPreviewResult> _lst = _dc.Finance_GetTransferPreview(pRt.pLicenseKey, _pXML_fm, _pXML_to, pRt.pBaseAppType, ref _errCode, ref _errMsg).ToList();

                            if (_lst != null && _lst.Any()) {
                                _lst.ForEach(s => _rp.Lst.Add(s.CastWithPropertyNames<GetTransferPreviewModel>()));
                            }
                        }
                    }
                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            Logging("GetTransferPreview", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 3.5 轉帳-我的好友
        /// <summary>
        /// 3.5 Get Agent Friend Lst 轉帳-我的好友
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetAgentFriendLstRp GetAgentFriendLst(GetAgentFriendLstRt pRt) {
            GetAgentFriendLstRp _rp = new GetAgentFriendLstRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (string.IsNullOrEmpty(pRt.pAgentCodeIn)) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;

                        List<Finance_GetAgentFriendLstResult> _lst = _dc.Finance_GetAgentFriendLst(pRt.pAgentCodeIn).ToList();

                        if (_lst != null && _lst.Any()) {
                            List<AgentFriendLstModel> _dataList = new List<AgentFriendLstModel>();
                            _lst.ForEach(s => _dataList.Add(s.CastWithPropertyNames<AgentFriendLstModel>()));
                            _rp.Lst = _dataList;
                        }
                    }
                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            Logging("GetAgentFriendLst", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 3.6 轉帳-新增好友
        /// <summary>
        /// 3.6 Set Agent Friend Lst 轉帳-新增好友
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public SetAgentFriendLstRp SetAgentFriendLst(SetAgentFriendLstRt pRt) {
            SetAgentFriendLstRp _rp = new SetAgentFriendLstRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (string.IsNullOrEmpty(pRt.pAgentCodeIn) || string.IsNullOrEmpty(pRt.pAgentCodeIn_Friend) || string.IsNullOrEmpty(pRt.pAgentCName_Friend)) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;
                        _dc.Finance_SetAgentFriendLst(pRt.pAgentCodeIn, pRt.pAgentCodeIn_Friend, pRt.pAgentCName_Friend, "Y", ref _errCode, ref _errMsg);
                    }
                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            Logging("SetAgentFriendLst", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 3.7 轉帳-刪除好友
        /// <summary>
        /// 3.7 Delete Agent Friend Lst 轉帳-刪除好友
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public RemoveAgentFriendLstRp RemoveAgentFriendLst(RemoveAgentFriendLstRt pRt) {
            RemoveAgentFriendLstRp _rp = new RemoveAgentFriendLstRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (string.IsNullOrEmpty(pRt.pAgentCodeIn) || string.IsNullOrEmpty(pRt.pAgentCodeIn_Friend)) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;
                        _dc.Finance_RemoveAgentFriendLst(pRt.pAgentCodeIn, pRt.pAgentCodeIn_Friend, ref _errCode, ref _errMsg);
                    }
                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            Logging("RemoveAgentFriendLst", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 3.8 轉帳-戶口歷史
        /// <summary>
        /// 3.8 Get Transfer Centre Account History 轉帳-戶口歷史
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetTransferCentreAccHistoryRp GetTransferCentreAccHistory(GetTransferCentreAccHistoryRt pRt) {
            GetTransferCentreAccHistoryRp _rp = new GetTransferCentreAccHistoryRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (string.IsNullOrEmpty(pRt.pAgentCodeIn)) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;

                        List<Finance_GetTransferCentreAccHistoryResult> _lst = _dc.Finance_GetTransferCentreAccHistory(pRt.pAgentCodeIn).ToList();

                        if (_lst != null && _lst.Any()) {
                            string _uuid = string.Empty;

                            _rp.AgentCodeIn_From = _lst.FirstOrDefault()?.wAgentCodeIn;

                            foreach (Finance_GetTransferCentreAccHistoryResult _m in _lst) {
                                TransferCentreHistoryAccListModel _data = new TransferCentreHistoryAccListModel();
                                _data.AgentCodeIn_To = _m.wAgentCodeIn_To ?? string.Empty;
                                _data.AgentCodeOld_To = _m.wAgentCodeOld_To ?? string.Empty;
                                _data.AgentCName_To = _m.wAgentCName_To ?? string.Empty;
                                _data.IsAgentFriend = _m.wIsFriend ?? string.Empty;

                                _rp.Lst.Add(_data);
                            }
                        }
                    }
                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            Logging("GetTransferCentreAccHistory", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 3.9 轉帳-獲取戶口帳戶列表 (連好友關係)
        /// <summary>
        /// 3.9 Get Agent Account with friends relationship List 轉帳-獲取戶口帳戶列表 (連好友關係)
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetAgentAccAndFrdRelListRp GetAgentAccWithFrdRelList(GetAgentAccWithFrdRelListRt pRt) {
            GetAgentAccAndFrdRelListRp _rp = new GetAgentAccAndFrdRelListRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (string.IsNullOrEmpty(pRt.pAgentCodeIn) && string.IsNullOrEmpty(pRt.pAgentCode_Target)) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;

                        List<Finance_GetAgentAccWithFrdRelListResult> _getAgentAcclst = _dc.Finance_GetAgentAccWithFrdRelList(pRt.pAgentCodeIn, pRt.pAgentCode_Target).ToList();
                        List<AgentAccAndFrdRelListModel> _rtnLst = new List<AgentAccAndFrdRelListModel>();
                        if (_getAgentAcclst != null && _getAgentAcclst.Any()) {
                            foreach (var _item in _getAgentAcclst) {
                                _rtnLst.Add(new AgentAccAndFrdRelListModel() {
                                    AgentCodeIn = _item.wAgentCodeIn ?? string.Empty,
                                    AgentCode_Old = _item.wAgentCode_Old ?? string.Empty,
                                    CName = _item.wCName ?? string.Empty,
                                    AccountType = _item.wType ?? string.Empty,
                                    AuthIdentity = _item.wAuthIdentity ?? string.Empty,
                                    IsFriend = _item.wIsFriend ?? string.Empty,
                                    AgentCName_Friend = _item.wAgentCName_Friend ?? string.Empty
                                });
                            }
                            _rp.Lst = _rtnLst;
                        } else {
                            _errCode = (int)FinanceErrorCode.ERR_AGENT_NOT_FOUND;
                            _errMsg = FinanceErrorCode.ERR_AGENT_NOT_FOUND.ToString();
                        }
                    }

                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            Logging("GetAgentAccWithFrdRelList", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 3.10 轉帳-刪除戶口歷史
        /// <summary>
        /// 3.10 Set Cancel Transfer Centre Account History 轉帳-刪除戶口歷史
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public SetCancelTransferCentreAccHistoryRp SetCancelTransferCentreAccHistory(SetCancelTransferCentreAccHistoryRt pRt) {
            SetCancelTransferCentreAccHistoryRp _rp = new SetCancelTransferCentreAccHistoryRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (string.IsNullOrEmpty(pRt.pAgentCodeIn) || string.IsNullOrEmpty(pRt.pAgentCodeIn_Friend)) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;
                        _dc.Finance_SetCancelTransferCentreAccHistory(pRt.pAgentCodeIn, pRt.pAgentCodeIn_Friend, ref _errCode, ref _errMsg);
                    }
                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            Logging("SetCancelTransferCentreAccHistory", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 4.1 私密帳戶-獲取私密帳戶配置權限[APPS管理選單]
        /// <summary>
        /// 4.1 Get Private Account Config Permission 私密帳戶-獲取私密帳戶配置權限[APPS管理選單]
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetPrivateAccConfigPermissionRp GetPrivateAccConfigPermission(GetPrivateAccConfigPermissionRt pRt) {
            GetPrivateAccConfigPermissionRp _rp = new GetPrivateAccConfigPermissionRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (string.IsNullOrEmpty(pRt.pAgentCodeIn) || string.IsNullOrEmpty(pRt.pDialCode) || string.IsNullOrEmpty(pRt.pTel)) {
                _errCode = (int)SCMv3ErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = SCMv3ErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;

                        List<Finance_GetAgentInfoByAgentCodeInResult> _agentInfo = _dc.Finance_GetAgentInfoByAgentCodeIn(pRt.pAgentCodeIn).ToList();
                        if (_agentInfo != null && _agentInfo.Any()) {
                            string _SFBOEndPoint = _dc.GetSysTableValue_ByItemCode("SFBO_API_URL").Select(s => s.ItemValue).FirstOrDefault();

                            GetPrivateAccConfigPermissionModel _rt = new GetPrivateAccConfigPermissionModel() {
                                agentExternalId = _agentInfo.FirstOrDefault()?.wAgentCodeIn ?? string.Empty,
                                agentLogin = _agentInfo.FirstOrDefault()?.wAgentCode_Old ?? string.Empty,
                                agentName = _agentInfo.FirstOrDefault()?.wCName ?? string.Empty,
                                agentTypeCd = _agentInfo.FirstOrDefault()?.wType ?? string.Empty,
                                agentAuthIdentity = _agentInfo.FirstOrDefault()?.wAuthIdentity ?? string.Empty,
                                countryDialingCd = pRt.pDialCode,
                                phoneNo = pRt.pTel
                            };

                            GetPrivateAccConfigPermission _appPermissions = RollsMary.Share.Utils.CallApi_JsonStr<GetPrivateAccConfigPermission>(_SFBOEndPoint, "/api/mary/agent/permission/private", _rt, 5000, 0);
                            Logging("GetPrivateAccConfigPermission (GetPrivateAccConfigPermission)", _now, JsonConvert.SerializeObject(_rt), JsonConvert.SerializeObject(_appPermissions), _appPermissions.code == 0 ? 200 : 400, 0, "", _appPermissions.code, _appPermissions.message);

                            if (_appPermissions != null && !string.IsNullOrEmpty(_appPermissions.message)) {
                                _errCode = _appPermissions.code;
                                _errMsg = _appPermissions.message;
                            } else if (_appPermissions != null && _appPermissions.permissions != null && _appPermissions.permissions.Any()) {
                                _rp.permissionsLst = _appPermissions.permissions;
                            } else {
                                _errCode = (int)FinanceErrorCode.ERR_ACTIVE_RECORDS_NOT_FOUND;
                                _errMsg = FinanceErrorCode.ERR_ACTIVE_RECORDS_NOT_FOUND.ToString();
                            }

                        } else {
                            _errCode = (int)FinanceErrorCode.ERR_AGENT_NOT_FOUND;
                            _errMsg = FinanceErrorCode.ERR_AGENT_NOT_FOUND.ToString();
                        }
                    }
                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            Logging("GetPrivateAccConfigPermission", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region  6.1 報表-借貸現況表
        /// <summary>
        /// 6.1 Get Marker Report  報表-借貸現況表
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetReportRp GetReportMarker(GetReportMarkerRt pRt) {
            GetReportRp _rp = new GetReportRp();
            RollsMary.Data.Infos.ReportInfo _reportInfo = new RollsMary.Data.Infos.ReportInfo();
            RollsMary.Data.Infos.WebApi.WebApiInfo _webApiInfo = new RollsMary.Data.Infos.WebApi.WebApiInfo();

            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;
            _rp.RtnArr = new byte[0];

            if (string.IsNullOrEmpty(pRt.pReturnType) || string.IsNullOrEmpty(pRt.pIncludeDown) || string.IsNullOrEmpty(pRt.pShowOverdueOnly)) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    string _lang = String.IsNullOrEmpty(pRt.pLanguage) ? "zh-TW" : pRt.pLanguage;
                    string _date = (pRt.pDate ?? new DateTime(1900, 1, 1)).ToString(ConstantString.STR_DATE);

                    pRt.pCompNoStr = _webApiInfo.GetCompLst(pRt.pCompNoStr);
                    string _strExtend = string.Format(
                        "pReport={0}&pAgentCodeIn={1}&pIOUType={2}&pSearchType={3}&pCompanies={4}&pRefNo={5}&" +
                        "pSettleDate={6}&pLineGrp={7}&pShift={8}&pAgentID={9}&pAgentCName={10}&" +
                        "pShowSubLevel={11}&pShowOverDueOnly={12}&pAgentSubLevelCName={13}&pShowLevel={14}&pShowLineGrp={15}&" +
                        "pIncludeOthLineGrp={16}&pOverDueDays={17}&pType={18}&pLocation={19}&pLocationName={20}&" +
                        "pLocationGrp={21}&pLangCode={22}&pKioskType={23}&pIncludeInactiveAccount={24}",

                        "RMARKERRPT", pRt.pAgentCodeIn, pRt.pMarkerType, pRt.pReturnType, pRt.pCompNoStr, "",
                        _date, "", "", "", "",
                        pRt.pIncludeDown, pRt.pShowOverdueOnly, "", 0, "",
                        "Y", null, "IOU", "", "",
                        "", _lang, "N", "Y"
                    );

                    if (_strExtend != "") {
                        __valCollect = HttpUtility.ParseQueryString(_strExtend);
                    }

                    string _token = _webApiInfo.GenToken(_strExtend);

                    byte[] _rtnArr = _reportInfo.GetActiveReport(_token);
                    int? _pageCount = PdfPageCount(_rtnArr);
                    _rp.RtnArr = (_rtnArr == null || _pageCount == 0) ? new byte[0] : _rtnArr;
                    _rp.PageCount = _pageCount;

                    //System.IO.File.WriteAllBytes(@"D:\temp\GetReportMarker.pdf", _rp.RtnArr); //For Testing

                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            LoggingTask("GetReportMarker", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 6.2 報表-借貸提存表
        /// <summary>
        /// 6.2 Get Marker Tran Report  報表-借貸提存表
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetReportRp GetReportMarkerTran(GetReportMarkerTranRt pRt) {
            GetReportRp _rp = new GetReportRp();
            RollsMary.Data.Infos.ReportInfo _reportInfo = new RollsMary.Data.Infos.ReportInfo();
            RollsMary.Data.Infos.WebApi.WebApiInfo _webApiInfo = new RollsMary.Data.Infos.WebApi.WebApiInfo();

            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            _rp.RtnArr = new byte[0];

            if (string.IsNullOrEmpty(pRt.pIncludeDown)) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else if (pRt.pDateTo >= DateTime.Now) {
                _errCode = (int)FinanceErrorCode.ERR_INVALID_DATETIME;
                _errMsg = FinanceErrorCode.ERR_INVALID_DATETIME.ToString();
            } else {
                try {
                    pRt.pCompNoStr = _webApiInfo.GetCompLst(pRt.pCompNoStr);
                    string _startDate = (pRt.pDateFrom == null) ? "" : ((DateTime)pRt.pDateFrom).ToString("yyyy-MM-dd hh:mm:ss");
                    string _endDate = (pRt.pDateTo == null) ? "" : ((DateTime)pRt.pDateTo).ToString("yyyy-MM-dd hh:mm:ss");
                    string _lang = string.IsNullOrEmpty(pRt.pLanguage) ? "zh-TW" : pRt.pLanguage;

                    string _strExtend = string.Format(
                        "pReport={0}&pAgentCodeIn={1}&pCompanies={2}&pFDate={3}&pTDate={4}&pIOUType={5}&" +
                        "pRefNo={6}&pLineGrp={7}&pAgentID={8}&pAgentCName={9}&pShowSubLevel={10}&" +
                        "pKioskType={11}&pLangCode={12}&pIsFromAPI={13}&pIncludeInactiveAccount={14}",

                         "RMARKERTRANRPT", pRt.pAgentCodeIn, pRt.pCompNoStr, _startDate, _endDate, pRt.pMarkerType,
                         "", "", "", "", pRt.pIncludeDown,
                         "N", _lang, "Y", "Y"
                    );

                    if (_strExtend != "") {
                        __valCollect = HttpUtility.ParseQueryString(_strExtend);
                    }

                    string _token = _webApiInfo.GenToken(_strExtend);

                    byte[] _rtnArr = _reportInfo.GetActiveReport(_token);
                    int? _pageCount = PdfPageCount(_rtnArr);
                    _rp.RtnArr = (_rtnArr == null || _pageCount == 0) ? new byte[0] : _rtnArr;
                    _rp.PageCount = _pageCount;

                    //System.IO.File.WriteAllBytes(@"D:\temp\GetReportMarkerTran.pdf", _rp.RtnArr); //For Testing

                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            LoggingTask("GetReportMarkerTran", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 6.3 報表-存碼細數表
        /// <summary>
        /// 6.3 Get Store Report  報表-存碼細數表
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetReportRp GetReportStore(GetReportStoreRt pRt) {
            GetReportRp _rp = new GetReportRp();
            RollsMary.Data.Infos.ReportInfo _reportInfo = new RollsMary.Data.Infos.ReportInfo();
            RollsMary.Data.Infos.WebApi.WebApiInfo _webApiInfo = new RollsMary.Data.Infos.WebApi.WebApiInfo();

            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            _rp.RtnArr = new byte[0];

            if (string.IsNullOrEmpty(pRt.pReturnType)) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else if (pRt.pDateTo >= DateTime.Now) {
                _errCode = (int)FinanceErrorCode.ERR_INVALID_DATETIME;
                _errMsg = FinanceErrorCode.ERR_INVALID_DATETIME.ToString();
            } else {
                try {
                    string _startDate = (pRt.pDateFrom == null) ? "" : ((DateTime)pRt.pDateFrom).ToString("yyyy-MM-dd hh:mm:ss");
                    string _endDate = (pRt.pDateTo == null) ? "" : ((DateTime)pRt.pDateTo).ToString("yyyy-MM-dd hh:mm:ss");
                    string _lang = string.IsNullOrEmpty(pRt.pLanguage) ? "zh-TW" : pRt.pLanguage;

                    string _strExtend = string.Format(
                        "pReport={0}&pCompNo={1}&pCageCodeIn={2}&pAgentCodeIn={3}&pTAgentCode={4}&pFDate={5}&" +
                        "pTDate={6}&pType={7}&pSearchType={8}&pLineGrp={9}&pCompanies={10}&" +
                        "pVoucherNo={11}&pIsInternal={12}&pKioskType={13}&pLangCode={14}&pIncludeInactiveAccount={15}&pShowPJHold={16}&pShowStoreHoldM={17}",

                        "CHIPSTORE1RPT", pRt.pCompNo.ToString(), "", pRt.pAgentCodeIn, "", _startDate,
                        _endDate, "DTL", pRt.pReturnType, "", "",
                        "", "N", "Y", _lang, "Y", "N", "N"
                    );

                    if (_strExtend != "") {
                        __valCollect = HttpUtility.ParseQueryString(_strExtend);
                    }

                    string _token = _webApiInfo.GenToken(_strExtend);

                    byte[] _rtnArr = _reportInfo.GetActiveReport(_token);
                    int? _pageCount = PdfPageCount(_rtnArr);
                    _rp.RtnArr = (_rtnArr == null || _pageCount == 0) ? new byte[0] : _rtnArr;
                    _rp.PageCount = _pageCount;

                    //System.IO.File.WriteAllBytes(@"D:\temp\GetReportStore.pdf", _rp.RtnArr); //For Testing


                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            LoggingTask("GetReportStore", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 6.4 報表-轉碼總數表
        /// <summary>
        /// 6.4 Get Rolling Summary Report  報表-轉碼總數表
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetReportRp GetReportRollingSummary(GetReportRollingSummaryRt pRt) {
            GetReportRp _rp = new GetReportRp();
            RollsMary.Data.Infos.ReportInfo _reportInfo = new RollsMary.Data.Infos.ReportInfo();
            RollsMary.Data.Infos.WebApi.WebApiInfo _webApiInfo = new RollsMary.Data.Infos.WebApi.WebApiInfo();

            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            _rp.RtnArr = new byte[0];

            if (string.IsNullOrEmpty(pRt.pPeriod) || string.IsNullOrEmpty(pRt.pIncludeDown)) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    string _lang = string.IsNullOrEmpty(pRt.pLanguage) ? "zh-TW" : pRt.pLanguage;

                    pRt.pCompNoStr = _webApiInfo.GetCompLst(pRt.pCompNoStr);
                    string _strExtend = string.Format(
                        "pReport={0}&pAgentLevel={1}&pAgentCodeIn={2}&pCompanies={3}&pShowSubLevel={4}&pFDate={5}&" +
                        "pTDate={6}&pYearMth={7}&pAmt={8}&pLineGrp={9}&pAgentCName={10}&" +
                        "pAgentSubLevelCName={11}&pAgentCode={12}&pIncludeOthLineGrp={13}&pShowLineGrp={14}&pGroupByCardCode={15}&" +
                        "pKioskType={16}&pRtnCur={17}&pLocationGrp={18}&pLangCode={19}&pIsFromAPI={20}&" +
                        "pIsCompAcc={21}&pIsSCMTelB={22}&pCurrCode={23}&pIncludeProgramRolling={24}&pIncludeInactiveAccount={25}",

                        "ROLLING1RPT",        //pReport
                        0,                    //pAgentLevel
                        pRt.pAgentCodeIn,     //pAgentCodeIn
                        pRt.pCompNoStr,       //pCompanies
                        pRt.pIncludeDown,     //pShowSubLevel
                        null,                 //pFDate

                        null,                 //pTDate
                        pRt.pPeriod,          //pYearMth
                        null,                 //pAmt
                        "",                   //pLineGrp
                        "",                   //pAgentCName

                        "",                   //pAgentSubLevelCName
                        "",                   //pAgentCode
                        "Y",                  //pIncludeOthLineGrp
                        "",                   //pShowLineGrp
                        "Y",                  //pGroupByCardCode

                        "N",                  //KiokskType
                        "",                   //pRtnCur
                        "", _lang, "Y",

                        "N", "N", pRt.pCurrCode, "Y", "Y"
                    );

                    if (_strExtend != "") {
                        __valCollect = HttpUtility.ParseQueryString(_strExtend);
                    }

                    string _token = _webApiInfo.GenToken(_strExtend);

                    byte[] _rtnArr = _reportInfo.GetActiveReport(_token);
                    int? _pageCount = PdfPageCount(_rtnArr);
                    _rp.RtnArr = (_rtnArr == null || _pageCount == 0) ? new byte[0] : _rtnArr;
                    _rp.PageCount = _pageCount;

                    //System.IO.File.WriteAllBytes(@"D:\temp\GetReportRollingSummary.pdf", _rp.RtnArr); //For Testing

                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            LoggingTask("GetReportRollingSummary", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 6.5 報表-轉碼細數表
        /// <summary>
        /// 6.5 Get Rolling Detail Report  報表-轉碼細數表
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetReportRp GetReportRollingDetail(GetReportRollingDetailRt pRt) {
            GetReportRp _rp = new GetReportRp();
            RollsMary.Data.Infos.ReportInfo _reportInfo = new RollsMary.Data.Infos.ReportInfo();
            RollsMary.Data.Infos.WebApi.WebApiInfo _webApiInfo = new RollsMary.Data.Infos.WebApi.WebApiInfo();

            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            _rp.RtnArr = new byte[0];

            if (string.IsNullOrEmpty(pRt.pPeriod)) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    string _lang = string.IsNullOrEmpty(pRt.pLanguage) ? "zh-TW" : pRt.pLanguage;

                    string _strExtend = string.Format(
                        "pReport={0}&pAgentCodeIn={1}&pCompanies={2}&pFDate={3}&pTDate={4}&pYearMth={5}&" +
                        "pAmt={6}&pLevelSet={7}&pLineGrp={8}&pGroupByCardCode={9}&pKioskType={10}&" +
                        "pLangCode={11}&pCurrCode={12}&pIncludeProgramRolling={13}&pIncludeInactiveAccount={14}",

                        "Rolling2", pRt.pAgentCodeIn, pRt.pCompNo.ToString(), null, null, pRt.pPeriod,
                        null, 0, "", "N", "N",
                        _lang, pRt.pCurrCode, "Y", "Y"
                    );

                    if (_strExtend != "") {
                        __valCollect = HttpUtility.ParseQueryString(_strExtend);
                    }

                    string _token = _webApiInfo.GenToken(_strExtend);

                    byte[] _rtnArr = _reportInfo.GetActiveReport(_token);
                    int? _pageCount = PdfPageCount(_rtnArr);
                    _rp.RtnArr = (_rtnArr == null || _pageCount == 0) ? new byte[0] : _rtnArr;
                    _rp.PageCount = _pageCount;

                    //System.IO.File.WriteAllBytes(@"D:\temp\GetReportRollingDetail.pdf", _rp.RtnArr); //For Testing

                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            LoggingTask("GetReportRollingDetail", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 6.6 報表-消費報表
        /// <summary>
        /// 6.6 Get Expenses Report  報表-消費報表
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetReportRp GetReportExpense(GetReportExpenseRt pRt) {
            GetReportRp _rp = new GetReportRp();
            RollsMary.Data.Infos.ReportInfo _reportInfo = new RollsMary.Data.Infos.ReportInfo();
            RollsMary.Data.Infos.WebApi.WebApiInfo _webApiInfo = new RollsMary.Data.Infos.WebApi.WebApiInfo();

            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            _rp.RtnArr = new byte[0];

            try {
                string _startDate = (pRt.pFDate == null) ? (DateTime.MinValue).ToString("yyyy-MM-dd hh:mm:ss") : ((DateTime)pRt.pFDate).ToString("yyyy-MM-dd hh:mm:ss");
                string _endDate = (pRt.pTDate == null) ? (DateTime.MaxValue).ToString("yyyy-MM-dd hh:mm:ss") : ((DateTime)pRt.pTDate).ToString("yyyy-MM-dd hh:mm:ss");
                string _lang = string.IsNullOrEmpty(pRt.pLanguage) ? "zh-TW" : pRt.pLanguage;

                string _strExtend = string.Format("pReport={0}&pCompNo={1}&pCageCodeIn={2}&pExpCode={3}&pPrtGrp={4}" +
                                            "&pFDate={5}&pTDate={6}&pLineGrp={7}&pAgentCode={8}&pYearMth={9}&pVoucherNo={10}" +
                                            "&pRoomNo={11}&pExpSite={12}&&pKioskType={13}&pLangCode={14}"
                                            , "rExpenseTranKioskReport", pRt.pCompNo, "", "", ""
                                            , _startDate, _endDate
                                            , "", pRt.pAgentCodeIn, "", "", "", "", "Y",
                                            String.IsNullOrEmpty(pRt.pLanguage) ? "zh-TW" : pRt.pLanguage);

                if (_strExtend != "") {
                    __valCollect = HttpUtility.ParseQueryString(_strExtend);
                }

                string _token = _webApiInfo.GenToken(_strExtend);

                byte[] _rtnArr = _reportInfo.GetActiveReport(_token);
                int? _pageCount = PdfPageCount(_rtnArr);
                _rp.RtnArr = (_rtnArr == null || _pageCount == 0) ? new byte[0] : _rtnArr;
                _rp.PageCount = _pageCount;

                //System.IO.File.WriteAllBytes(@"D:\temp\GetReportExpense.pdf", _rp.RtnArr); //For Testing

            } catch (Exception _ex) {
                _errCode = (int)FinanceErrorCode.SystemFailed;
                _errMsg = _ex.Message;
            }

            LoggingTask("GetReportExpense", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 6.7 報表-出糧報表
        /// <summary>
        /// 6.7 Get Commission Report   報表-出糧報表
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetReportRp GetReportCommission(GetReportCommissionRt pRt) {
            GetReportRp _rp = new GetReportRp();
            RollsMary.Data.Infos.ReportInfo _reportInfo = new RollsMary.Data.Infos.ReportInfo();
            RollsMary.Data.Infos.WebApi.WebApiInfo _webApiInfo = new RollsMary.Data.Infos.WebApi.WebApiInfo();

            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            _rp.RtnArr = new byte[0];

            if (string.IsNullOrEmpty(pRt.pPeriod)) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    Data.DataContext.ReportContext.GetSalaryPDF_ByAgentCodeInResult _salaryRtn = null;

                    List<RollsMary.Data.DataContext.WebApiContext.GetSettleTranByAgentCodeInYearMthResult> _Lst = _webApiInfo.GetSettleTranByAgentCodeInYearMth(pRt.pAgentCodeIn, pRt.pPeriod);

                    if (_Lst.Any()) {
                        RollsMary.Data.DataContext.WebApiContext.GetSettleTranByAgentCodeInYearMthResult _workingRecord = new RollsMary.Data.DataContext.WebApiContext.GetSettleTranByAgentCodeInYearMthResult();
                        RollsMary.Data.DataContext.WebApiContext.GetSettleTranByAgentCodeInYearMthResult _temp = _Lst.FirstOrDefault();
                        _workingRecord.wAgentCodeIn = _temp.wAgentCodeIn.ToString();
                        _workingRecord.wYearMth = _temp.wYearMth.ToString();
                        _workingRecord.wPaidCompNo = _temp.wPaidCompNo;
                        _workingRecord.wLineGrp = _temp.wLineGrp.ToString();
                        _workingRecord.wPaidBy = _temp.wPaidBy;
                        _workingRecord.wLocationGrp = _Lst.Where(q => q.wLocationGrp == "mac01").Any() ? "mac01" : _temp.wLocationGrp;

                        string _strExtend = "";
                        string _lang = string.IsNullOrEmpty(pRt.pLanguage) ? "zh-TW" : pRt.pLanguage;

                        if (string.Compare(_workingRecord.wYearMth, "201508") <= 0) {
                            _strExtend = string.Format(
                                "pReport={0}&pAgentCodeIns={1}&pYearMth={2}&pCompNo={3}&pLineGrp={4}&pUpdBy={5}&" +
                                "pKioskType={6}&pLocationGrp={7}&pIsIncludeSummaryDownDtl={8}&pIsIncludeFoodDrinkBF={9}&pIsIncludeMarkerRpt={10}&" +
                                "pIsIncludeExpenseBF={11}&pWatermark={12}",

                                "rSalarySummary", _workingRecord.wAgentCodeIn, _workingRecord.wYearMth, _workingRecord.wPaidCompNo, _workingRecord.wLineGrp, _workingRecord.wPaidBy,
                                "N", _workingRecord.wLocationGrp, "Y", "Y", "Y",
                                "Y", "PREVIEW"
                            );
                        } else {
                            string _reportName = "";

                            if (string.Compare(_workingRecord.wYearMth, "201512") < 0)
                                _reportName = "rSalaryComplex";
                            else if (string.Compare(_workingRecord.wYearMth, "201512") >= 0 && string.Compare(_workingRecord.wYearMth, "201604") < 0)
                                _reportName = "rSalaryComplex2";
                            else {
                                _reportName = "rSalaryStatement";
                                _salaryRtn = _reportInfo.GetSalaryPDF_ByAgentCodeIn(_workingRecord.wAgentCodeIn, _workingRecord.wYearMth, "SALARY_PREVIEW").FirstOrDefault();
                            }

                            _strExtend = string.Format(
                                "pReport={0}&pAgentCodeIns={1}&pYearMth={2}&pCompNo={3}&pLineGrp={4}&pUpdBy={5}&" +
                                "pUseOldFormat={6}&pReprint=1&pPreview=1&pLocationGrp={7}&pTryRunMode={8}&pIsIncludeSummaryDownDtl={9}&pIsIncludeFoodDrinkBF={10}" +
                                "&pIsIncludeMarkerRpt={11}&pIsIncludeExpenseBF={12}&pIsIncludeMthEndExpense={13}&pLangCode={14}&pLocationGrpDtl={15}&" +
                                "pWatermark={16}",

                                _reportName,
                                _workingRecord.wAgentCodeIn,
                                _workingRecord.wYearMth,
                                "97",           //SC那邊是用中央賬房,但UE是沒有的,所以用環球客服先 //  __workingRecord.wPaidCompNo,
                                _workingRecord.wLineGrp,
                                _workingRecord.wPaidBy,

                                "N",
                                "",
                                "N",           // TryRunMode
                                "Y",
                                "Y",

                                "Y",
                                "Y",
                                "Y",
                                _lang,
                                "",

                                "PREVIEW"
                             );
                        }

                        if (_strExtend != "") {
                            __valCollect = HttpUtility.ParseQueryString(_strExtend);
                        }

                        if (_salaryRtn == null || _salaryRtn.wFileData == null) {
                            string _token = _webApiInfo.GenToken(_strExtend);

                            byte[] _rtnArr = _reportInfo.GetActiveReport(_token);
                            int? _pageCount = PdfPageCount(_rtnArr);
                            _rp.RtnArr = (_rtnArr == null || _pageCount == 0) ? new byte[0] : _rtnArr;
                            _rp.PageCount = _pageCount;

                        } else {

                            byte[] _rtnArr = _salaryRtn.wFileData.ToArray();

                            int? _pageCount = PdfPageCount(_rtnArr);
                            _rp.RtnArr = (_rtnArr == null || _pageCount == 0) ? new byte[0] : _rtnArr;
                            _rp.PageCount = _pageCount;

                        }

                        //System.IO.File.WriteAllBytes(@"D:\temp\GetReportCommission.pdf", _rp.RtnArr); //For Testing
                    }
                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            LoggingTask("GetReportCommission", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region  6.8-6.14 發送報表(Rocketchat)
        /// <summary>
        /// 6.8-6.14 Send Report 發送報表(Rocketchat)
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public AgentFollowRocketChatMessageRp SendReportMessage(SendReportRt pRt, Exception ex) {
            AgentFollowRocketChatMessageRp _rp = new AgentFollowRocketChatMessageRp();

            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (string.IsNullOrEmpty(pRt.pChatRoomId) || string.IsNullOrEmpty(pRt.pReportType)) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;

                        //Call API Share Agent Post
                        string _SFBOEndPoint = _dc.GetSysTableValue_ByItemCode("SFBO_API_URL").Select(s => s.ItemValue).FirstOrDefault();

                        string reportName = "";
                        switch (pRt.pReportType) {
                            case "RMARKERRPT":
                                reportName = "借貸現況表";
                                break;
                            case "RMARKERTRANRPT":
                                reportName = "借貸提存表";
                                break;
                            case "CHIPSTORE1RPT":
                                reportName = "存碼細數表";
                                break;
                            case "ROLLING1RPT":
                                reportName = "轉碼總數表";
                                break;
                            case "Rolling2":
                                reportName = "轉碼細數表";
                                break;
                            case "rExpenseTranKioskReport":
                                reportName = "消費報表";
                                break;
                            case "rSalarySummary":
                                reportName = "出糧報表";
                                break;
                        }
                        string _message = "";
                        if (pRt.pMessage == "START") {
                            _message = "生成中";
                        } else if (pRt.pMessage == "FAIL") {
                            if (ex == null) {
                                _message = "生成失敗 - 沒有紀錄";
                            } else {
                                _message = "生成失敗";
                                LoggingTask("SendReportMessage", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, ex.Message);
                            }
                        }
                        var _rt = new AgentFollowRocketChatMessageRt() {
                            userExternalId = pRt.pUserExternalId,
                            messageId = "ReportMsg_" + Guid.NewGuid().ToString(),
                            chatRoomId = pRt.pChatRoomId,
                            message = reportName + _message,
                            type = "report",
                        };
                        var _sendReportRp = new AgentFollowRocketChatMessageRp();
                        _sendReportRp = RollsMary.Share.Utils.CallApi<AgentFollowRocketChatMessageRp>(_SFBOEndPoint, "/api/mary/agent/follow/chat/message", _rt, 5000, Share.Utils.CallApiMethod.POST);
                        Logging("SendReportMessage (AgentFollowRocketChatMessage)", _now, JsonConvert.SerializeObject(_rt), JsonConvert.SerializeObject(_sendReportRp), _sendReportRp.code == 0 ? 200 : 400, 0, "", _sendReportRp.code, _sendReportRp.message ?? "");

                        if (_sendReportRp != null && !string.IsNullOrEmpty(_sendReportRp.message)) {
                            _errCode = _sendReportRp.code;
                            _errMsg = _sendReportRp.message;
                        }
                    }

                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            LoggingTask("SendReportMessage", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }

        public SendReportRp SendReport(SendReportRt pRt) {
            SendReportRp _rp = new SendReportRp();
            RollsMary.Data.Infos.ReportInfo _reportInfo = new RollsMary.Data.Infos.ReportInfo();
            RollsMary.Data.Infos.WebApi.WebApiInfo _webApiInfo = new RollsMary.Data.Infos.WebApi.WebApiInfo();

            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (string.IsNullOrEmpty(pRt.pChatRoomId) || pRt.pRtnArr.Length == 0 || string.IsNullOrEmpty(pRt.pReportType)) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;

                        //Call API Share Agent Post
                        string _SFBOEndPoint = _dc.GetSysTableValue_ByItemCode("SFBO_API_URL").Select(s => s.ItemValue).FirstOrDefault();

                        string reportName = "";
                        switch (pRt.pReportType) {
                            case "RMARKERRPT":
                                reportName = "借貸現況表";
                                break;
                            case "RMARKERTRANRPT":
                                reportName = "借貸提存表";
                                break;
                            case "CHIPSTORE1RPT":
                                reportName = "存碼細數表";
                                break;
                            case "ROLLING1RPT":
                                reportName = "轉碼總數表";
                                break;
                            case "Rolling2":
                                reportName = "轉碼細數表";
                                break;
                            case "rExpenseTranKioskReport":
                                reportName = "消費報表";
                                break;
                            case "rSalarySummary":
                                reportName = "出糧報表";
                                break;
                        }
                        var _rt = new AgentFollowSendReportRt() {
                            userExternalId = pRt.pUserExternalId,
                            fileStr = Convert.ToBase64String(pRt.pRtnArr, 0, pRt.pRtnArr.Length),
                            messageId = "Report_" + Guid.NewGuid().ToString(),
                            chatRoomId = pRt.pChatRoomId,
                            filename = reportName + "_" + DateTime.UtcNow.ToString("yyyy-MM-ddTHH:mm:ss.fffffffK") + ".pdf",
                            fileType = "application/pdf",
                        };
                        var _sendReportRp = new AgentFollowSendReportRp();
                        _sendReportRp = RollsMary.Share.Utils.CallApi<AgentFollowSendReportRp>(_SFBOEndPoint, "/api/mary/agent/follow/chat/report", _rt, 5000, Share.Utils.CallApiMethod.POST);
                        Logging("SendReport (AgentFollowSendReport)", _now, JsonConvert.SerializeObject(_rt), JsonConvert.SerializeObject(_sendReportRp), _sendReportRp.code == 0 ? 200 : 400, 0, "", _sendReportRp.code, _sendReportRp.message ?? "");

                        if (_sendReportRp != null && !string.IsNullOrEmpty(_sendReportRp.message)) {
                            _errCode = _sendReportRp.code;
                            _errMsg = _sendReportRp.message;
                        }
                    }

                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            LoggingTask("SendReport", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 7.1 戶口概況 [折算成HKD]
        /// <summary>
        /// 7.1 Get Agent Summary In HKD 戶口概況 [折算成HKD]
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetAgentSummaryInHKDRp GetAgentSummaryInHKD(GetAgentSummaryInHKDRt pRt) {
            GetAgentSummaryInHKDRp _rp = new GetAgentSummaryInHKDRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (string.IsNullOrEmpty(pRt.pAgentCodeIn) || (pRt.pBaseAppType != "MACAU" && pRt.pBaseAppType != "INTERNATIONAL")) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    if (string.IsNullOrEmpty(pRt.pYearMth)) pRt.pYearMth = "";

                    string pOutYearMth = "";
                    string pMsg = "";
                    if (!CheckActiveYearMth(pRt.pYearMth, ref pOutYearMth, ref _errMsg) && pRt.pType != "IOU") {
                        _errCode = (int)FinanceErrorCode.ERR_ALLOW_DISPLAY_CURR_N_LASTTWO_MTHS_ONLY;
                        pRt.pYearMth = pOutYearMth;
                    } else {
                        using (FinanceDataContext _dc = new FinanceDataContext(__csMary)) {
                            _dc.CommandTimeout = 180;

                            if (string.IsNullOrEmpty(pRt.pYearMth)) {
                                GetCompShiftResult _compShift = _dc.GetCompShift(10, "", "", 20, 1)?.OrderByDescending(q => q.wYear)?.ThenByDescending(q => q.wMonth)?.FirstOrDefault();
                                pRt.pYearMth = _compShift.wYear + _compShift.wMonth;
                            }
                            //2021 Add AppType -kim
                            //List<Finance_GetAgentSummaryInHKDResult> _resultLst = _dc.Finance_GetAgentSummaryInHKD(pRt.pAgentCodeIn, pRt.pYearMth, pRt.pType).ToList();
                            List<Finance_GetAgentSummaryInHKDResult> _resultLst = _dc.Finance_GetAgentSummaryInHKD(pRt.pAgentCodeIn, pRt.pYearMth, pRt.pType, pRt.pBaseAppType).ToList();

                            if (_resultLst != null && _resultLst.Any()) {
                                _resultLst.ForEach(s => _rp.Lst.Add(s.CastWithPropertyNames<AgentSummaryInHKDModel>()));
                            }
                        }
                    }

                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            Logging("GetAgentSummaryInHKD", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 7.2 戶口概況-戶口總貸款 [折算成HKD]
        /// <summary>
        /// 7.2 Get Agent Marker In HKD  戶口概況-戶口總貸款 [折算成HKD]
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetAgentMarkerInHKDRp GetAgentMarkerInHKD(GetAgentMarkerInHKDRt pRt) {
            GetAgentMarkerInHKDRp _rp = new GetAgentMarkerInHKDRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (string.IsNullOrEmpty(pRt.pAgentCodeIn) || (pRt.pBaseAppType != "MACAU" && pRt.pBaseAppType != "INTERNATIONAL")) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    if (string.IsNullOrEmpty(pRt.pYearMth)) pRt.pYearMth = "";

                    using (FinanceDataContext _dc = new FinanceDataContext(__csMary)) {
                        _dc.CommandTimeout = 180;

                        if (string.IsNullOrEmpty(pRt.pYearMth)) {
                            GetCompShiftResult _compShift = _dc.GetCompShift(10, "", "", 20, 1)?.OrderByDescending(q => q.wYear)?.ThenByDescending(q => q.wMonth)?.FirstOrDefault();
                            pRt.pYearMth = _compShift.wYear + _compShift.wMonth;
                        }
                        //2021 Add AppType -kim
                        //List<Finance_GetAgentMarkerInHKDResult> _resultLst = _dc.Finance_GetAgentMarkerInHKD(pRt.pAgentCodeIn, pRt.pYearMth).ToList();
                        List<Finance_GetAgentMarkerInHKDResult> _resultLst = _dc.Finance_GetAgentMarkerInHKD(pRt.pAgentCodeIn, pRt.pYearMth, pRt.pBaseAppType).ToList();
                        if (_resultLst != null && _resultLst.Any()) {
                            _resultLst.ForEach(s => _rp.Lst.Add(s.CastWithPropertyNames<AgentMarkerInHKDModel>()));
                        }
                    }


                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            Logging("GetAgentMarkerInHKD", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 7.3 戶口概況-戶口轉碼/戶口上下數
        /// <summary>
        /// 7.3 Get Agent Summary List 戶口概況-戶口轉碼/戶口上下數
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetAgentSummaryListRp GetAgentSummaryList(GetAgentSummaryListRt pRt) {
            GetAgentSummaryListRp _rp = new GetAgentSummaryListRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (string.IsNullOrEmpty(pRt.pAgentCodeIn) || string.IsNullOrEmpty(pRt.pType) || (pRt.pBaseAppType != "MACAU" && pRt.pBaseAppType != "INTERNATIONAL")) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;

                        List<Finance_GetAgentSummaryListResult> _lst = _dc.Finance_GetAgentSummaryList(pRt.pAgentCodeIn, pRt.pType, pRt.pBaseAppType).ToList();

                        if (_lst != null && _lst.Any()) {
                            _rp.TotalAmountHKDCurMth = _lst.Select(s => s.TotalAmountHKDCurMth).FirstOrDefault();
                            _rp.TotalAmountHKDLastMth = _lst.Select(s => s.TotalAmountHKDLastMth).FirstOrDefault();

                            List<string> _currCodeLst = _lst.Select(s => s.CurrCode).Distinct().ToList();
                            foreach (string _currCode in _currCodeLst) {
                                AgentSummaryListDataLstModel _data = new AgentSummaryListDataLstModel();
                                _data.CurrCode = _currCode;
                                _data.AmountCurMth = _lst.Where(s => s.CurrCode == _currCode).Select(p => p.AmountCurMth).FirstOrDefault();
                                _data.AmountLastMth = _lst.Where(s => s.CurrCode == _currCode).Select(p => p.AmountLastMth).FirstOrDefault();
                                _data.AmountAPlayCurMth = _lst.Where(s => s.CurrCode == _currCode).Select(p => p.AmountAPlayCurMth).FirstOrDefault();
                                _data.AmountAPlayLastMth = _lst.Where(s => s.CurrCode == _currCode).Select(p => p.AmountAPlayLastMth).FirstOrDefault();
                                _data.AmountBPlayCurMth = _lst.Where(s => s.CurrCode == _currCode).Select(p => p.AmountBPlayCurMth).FirstOrDefault();
                                _data.AmountBPlayLastMth = _lst.Where(s => s.CurrCode == _currCode).Select(p => p.AmountBPlayLastMth).FirstOrDefault();
                                _lst.Where(s => s.CurrCode == _currCode).ToList().ForEach(s => _data.DetailLst.Add(s.CastWithPropertyNames<AgentSummaryListDetailLstModel>()));
                                _rp.DataLst.Add(_data);
                            }
                        }
                    }
                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed; ;
                    _errMsg = _ex.Message;
                }
            }

            Logging("GetAgentSummaryList", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 7.4 戶口概況(概覽) [折算成HKD]
        /// <summary>
        /// 7.4 Get Agent Summary Total in HKD 戶口概況(概覽) [折算成HKD]
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetAgentSummaryTotalInHKDRp GetAgentSummaryTotalInHKD(GetAgentSummaryTotalInHKDRt pRt) {
            GetAgentSummaryTotalInHKDRp _rp = new GetAgentSummaryTotalInHKDRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (string.IsNullOrEmpty(pRt.pAgentCodeIn) || (pRt.pBaseAppType != "MACAU" && pRt.pBaseAppType != "INTERNATIONAL")) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;
                        List<Finance_GetAgentSummaryTotInHKDResult> _lst = new List<Finance_GetAgentSummaryTotInHKDResult>();
                        _lst = _dc.Finance_GetAgentSummaryTotInHKD(pRt.pAgentCodeIn, pRt.pBaseAppType).ToList();

                        if (_lst != null && _lst.Any()) {
                            _rp = _lst.FirstOrDefault()?.CastWithPropertyNames<GetAgentSummaryTotalInHKDRp>();
                        }
                    }

                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            Logging("GetAgentSummaryTotalInHKD", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 7.5 戶口概況-戶口轉碼/戶口上下數(詳情)
        /// <summary>
        /// 7.5 Get Agent Summary Detail 戶口概況-戶口轉碼/戶口上下數(詳情)
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetAgentSummaryDetailRp GetAgentSummaryDetail(GetAgentSummaryDetailRt pRt) {
            GetAgentSummaryDetailRp _rp = new GetAgentSummaryDetailRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (string.IsNullOrEmpty(pRt.pAgentCodeIn) || string.IsNullOrEmpty(pRt.pShowType) || string.IsNullOrEmpty(pRt.pMthType) || string.IsNullOrEmpty(pRt.pPlayType) || string.IsNullOrEmpty(pRt.pCurrCode) || string.IsNullOrEmpty(pRt.pIncludeDown) || (pRt.pBaseAppType != "MACAU" && pRt.pBaseAppType != "INTERNATIONAL")) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;

                        List<Finance_GetAgentSummaryDetailResult> _lst = _dc.Finance_GetAgentSummaryDetail(pRt.pAgentCodeIn, pRt.pShowType, pRt.pMthType, pRt.pPlayType, pRt.pCurrCode, pRt.pIncludeDown, pRt.pBaseAppType).ToList();

                        if (_lst != null && _lst.Any()) {
                            _rp.TotalAmount = _lst.Select(s => s.TotalAmount).FirstOrDefault();
                            _lst.ForEach(s => _rp.DataLst.Add(s.CastWithPropertyNames<AgentSummaryDetailDataLstModel>()));
                        }
                    }
                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            Logging("GetAgentSummaryDetail", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 7.6 戶口概況-獲取戶口(會員卡)二維碼
        /// <summary>
        /// 7.6 Get Agent QR Code 戶口概況-獲取戶口(會員卡)二維碼
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetAgentQRCodeRp GetAgentQRCode(GetAgentQRCodeRt pRt) {
            GetAgentQRCodeRp _rp = new GetAgentQRCodeRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (string.IsNullOrEmpty(pRt.pAgentCodeIn) || (pRt.pBaseAppType != "MACAU" && pRt.pBaseAppType != "INTERNATIONAL")) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;

                        Finance_GetAgentResult _resultLst = _dc.Finance_GetAgent(pRt.pAgentCodeIn, "", null, pRt.pBaseAppType)?.FirstOrDefault();

                        if (_resultLst != null) {
                            var createdDateTime = DateTime.Now;
                            var _str =
                                _resultLst.wAgentCode + "|" + string.Empty + "|" +
                                _resultLst.wCName + "|" + string.Empty + "|" +
                                _resultLst.wMemberCardNo + "|" + string.Empty + "|" +
                                createdDateTime.ToString("yyyy - MM - dd HH: mm:ss.fffffff") + "|" + string.Empty + "|" +
                                pRt.pAgentCodeIn + "|" + string.Empty + "|" +
                                pRt.pDeviceId + "|" + string.Empty + "|" +
                                pRt.pSysSource;

                            Share.Helper.SymCryptography _symCrpt = new Share.Helper.SymCryptography(Share.Helper.SymCryptography.ServiceProviderEnum.AES);
                            _symCrpt.Salt = Share.Resources.DbLang.wSalt2;
                            string _encryptedStr = _symCrpt.Encrypt(_str).Replace('=', ';');

                            string qrCodeStr = "``a" + Share.Global.Func.StringToNonCaseSensitive(_encryptedStr, false, '-') + "``z";

                            // var _qrCode = Share.Utils.StringToQRCode(qrCodeStr);
                            //System.Drawing.ImageConverter converter = new System.Drawing.ImageConverter();
                            //_rp.qrCode = (byte[])converter.ConvertTo(_qrCode.GetGraphic(4), typeof(byte[]));

                            _rp.qrCodeStr = qrCodeStr;
                            _rp.wCardNo = _resultLst.wCardNo;
                        }
                    }

                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            Logging("GetAgentQRCode", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 7.7 戶口概況-戶口消費明細
        /// <summary>
        /// 7.7 Get Agent Expense Detail 戶口概況-戶口消費明細
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetAgentExpenseDetailRp GetAgentExpenseDetail(GetAgentExpenseDetailRt pRt) {
            GetAgentExpenseDetailRp _rp = new GetAgentExpenseDetailRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (string.IsNullOrEmpty(pRt.pAgentCodeIn) || (pRt.pBaseAppType != "MACAU" && pRt.pBaseAppType != "INTERNATIONAL")) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;

                        List<Finance_GetAgentExpenseDetailResult> _lst = _dc.Finance_GetAgentExpenseDetail(pRt.pAgentCodeIn, pRt.pCurrCode, pRt.pYearMth, pRt.pExpType, pRt.pBaseAppType).ToList();

                        if (_lst != null && _lst.Any()) {
                            _rp.wTotalAmt = _lst.FirstOrDefault()?.wTotalAmt ?? 0;
                            _rp.wTotalExpAmt = _lst.FirstOrDefault()?.wTotalExpAmt ?? 0;
                            _rp.wTotalCardExpAmt = _lst.FirstOrDefault()?.wTotalCardExpAmt ?? 0;
                            _lst.Where(s => s.wExpType == "Exp").ToList().ForEach(s => _rp.expList.Add(s.CastWithPropertyNames<AgentExpenseDetailModel>()));
                            _lst.Where(s => s.wExpType == "CardExp").ToList().ForEach(s => _rp.cardExpList.Add(s.CastWithPropertyNames<AgentExpenseDetailModel>()));
                        }
                    }
                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            Logging("GetAgentExpenseDetail", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 7.8 戶口概況-戶口積分/消費概況
        /// <summary>
        /// 7.8 Get Agent Point 戶口概況-戶口積分/消費概況
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetAgentPointRp GetAgentPoint(GetAgentPointRt pRt) {
            GetAgentPointRp _rp = new GetAgentPointRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (string.IsNullOrEmpty(pRt.pAgentCodeIn) || (pRt.pBaseAppType != "MACAU" && pRt.pBaseAppType != "INTERNATIONAL")) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (FinanceDataContext _dcMary = new FinanceDataContext(__csMary)) {
                        _dcMary.CommandTimeout = 45;
                        using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                            _dc.CommandTimeout = 45;

                            int? _rmErrCode = 0;
                            string _rmErrMsg = string.Empty;
                            List<GetAgentPointExp_V2Result> _agentPointLst = _dcMary.GetAgentPointExp_V2(pRt.pYearMth, pRt.pAgentCodeIn, "", ref _rmErrCode, ref _rmErrMsg).ToList();
                            if (_errCode != (int)FinanceErrorCode.NoError) {
                                _errCode = _rmErrCode;
                                _errMsg = _rmErrMsg;
                            }

                            if (_agentPointLst != null && _agentPointLst.Any() && _agentPointLst.FirstOrDefault() != null) {
                                List<Finance_GetAgentPointResult> _lst = _dc.Finance_GetAgentPoint(pRt.pAgentCodeIn, pRt.pYearMth, JsonConvert.SerializeObject(_agentPointLst), pRt.pBaseAppType).ToList();
                                if (_lst != null && _lst.Any() && _lst.FirstOrDefault() != null) {
                                    _rp.wTotalExpenseinHKD = _lst.FirstOrDefault()?.wTotalExpenseinHKD ?? 0;
                                    _rp.wTotalSharePointinHKD = _lst.FirstOrDefault()?.wTotalSharePointinHKD ?? 0;
                                    _rp.wTotalNonSharePointinHKD = _lst.FirstOrDefault()?.wTotalNonSharePointinHKD ?? 0;
                                    _lst.ForEach(s => _rp.Lst.Add(s.CastWithPropertyNames<GetAgentPointModel>()));
                                }
                            }
                        }
                    }
                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            Logging("GetAgentPoint", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 7.9 戶口概況-戶口(本月)積分明細
        /// <summary>
        /// 7.9 Get Agent Current Month Detail Summary 戶口概況-戶口(本月)積分明細
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetAgentPointDtlByMthRp GetAgentPointDtlByMth(GetAgentPointDtlByMthRt pRt) {
            GetAgentPointDtlByMthRp _rp = new GetAgentPointDtlByMthRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (string.IsNullOrEmpty(pRt.pAgentCodeIn) || string.IsNullOrEmpty(pRt.pCurrCode) || (pRt.pBaseAppType != "MACAU" && pRt.pBaseAppType != "INTERNATIONAL")) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    if (string.IsNullOrEmpty(pRt.pYearMth)) {
                        using (FinanceDataContext _dcMary = new FinanceDataContext(__csMary)) {
                            _dcMary.CommandTimeout = 180;
                            GetCompShiftResult _compShift = _dcMary.GetCompShift(95, "", "", 20, 1)?.OrderByDescending(q => q.wYear)?.ThenByDescending(q => q.wMonth)?.FirstOrDefault();
                            pRt.pYearMth = _compShift?.wYear + _compShift?.wMonth;
                        }
                    }

                    int? _mthErrCode = 0;
                    string _mthErrMsg = string.Empty;

                    //MthEndInfoGenerate(pRt.pYearMth, pRt.pAgentCodeIn, 1000000000, ref _mthErrCode, ref _mthErrMsg);

                    if (_mthErrCode == (int)FinanceErrorCode.NoError) {
                        using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                            _dc.CommandTimeout = 45;
                            List<Finance_GetAgentPointDtlByMthResult> _lst = _dc.Finance_GetAgentPointDtlByMth(pRt.pAgentCodeIn, pRt.pYearMth, pRt.pCurrCode, pRt.pBaseAppType).ToList();
                            if (_lst != null && _lst.Any()) {
                                _lst.ForEach(s => _rp.Lst.Add(s.CastWithPropertyNames<AgentPointDtlByMthModel>()));
                            }
                        }
                    } else {
                        _errCode = _mthErrCode;
                        _errMsg = _mthErrMsg;
                    }

                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            Logging("GetAgentPointDtlByMth", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 7.10 戶口概況-戶口(累計)積分狀況明細
        /// <summary>
        /// 7.10 Get Agent B/F Point Detail Summary  戶口概況-戶口(累計)積分狀況明細
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetAgentBFPointSummaryRp GetAgentBFPointSummary(GetAgentBFPointSummaryRt pRt) {
            GetAgentBFPointSummaryRp _rp = new GetAgentBFPointSummaryRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (string.IsNullOrEmpty(pRt.pAgentCodeIn) || string.IsNullOrEmpty(pRt.pCurrCode) || string.IsNullOrEmpty(pRt.pExpiryType) || (pRt.pBaseAppType != "MACAU" && pRt.pBaseAppType != "INTERNATIONAL")) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;

                        List<Finance_GetAgentBFSummaryResult> _lst = _dc.Finance_GetAgentBFSummary(pRt.pAgentCodeIn, "DRINK", pRt.pCurrCode, pRt.pExpiryType, pRt.pYearMth, "", pRt.pBaseAppType).ToList();

                        if (_lst != null && _lst.Any() && _lst.FirstOrDefault() != null) {
                            _rp.wTotalExp = _lst.FirstOrDefault()?.wTotalExp;
                            _lst.ForEach(s => _rp.Lst.Add(s.CastWithPropertyNames<AgentBFPointSummaryModel>()));
                        }
                    }
                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            Logging("GetAgentBFPointSummary", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 7.11 戶口概況-戶口欠前消費明細
        /// <summary>
        /// 7.11 Get Agent B/F Expense Detail Summary  戶口概況-戶口欠前消費明細
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetAgentBFExpenseSummaryRp GetAgentBFExpenseSummary(GetAgentBFExpenseSummaryRt pRt) {
            GetAgentBFExpenseSummaryRp _rp = new GetAgentBFExpenseSummaryRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (string.IsNullOrEmpty(pRt.pAgentCodeIn) || string.IsNullOrEmpty(pRt.pCurrCode) || (pRt.pBaseAppType != "MACAU" && pRt.pBaseAppType != "INTERNATIONAL")) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;

                        List<Finance_GetAgentBFSummaryResult> _lst = _dc.Finance_GetAgentBFSummary(pRt.pAgentCodeIn, "BFEXP", pRt.pCurrCode, "", pRt.pYearMth, "", pRt.pBaseAppType).ToList();

                        if (_lst != null && _lst.Any() && _lst.FirstOrDefault() != null) {
                            _rp.wTotalExp = _lst.FirstOrDefault()?.wTotalExp;
                            _rp.wTotalBFExp = _lst.FirstOrDefault()?.wTotalBFExp;
                            _rp.wTotalBFCardExp = _lst.FirstOrDefault()?.wTotalBFCardExp;

                            _lst.Where(s => s.wExpType == "BFExp").ToList().ForEach(s => _rp.BFExpList.Add(s.CastWithPropertyNames<AgentBFExpenseSummaryModel>()));
                            _lst.Where(s => s.wExpType == "BFCardExp").ToList().ForEach(s => _rp.BFCardExpList.Add(s.CastWithPropertyNames<AgentBFExpenseSummaryModel>()));
                        }
                    }
                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            Logging("GetAgentBFExpenseSummary", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 7.12 戶口概況-戶口總回贈 (上月/本月)
        /// <summary>
        /// 7.12  Get Agent total commission 戶口概況-戶口總回贈 (上月/本月)
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetAgentTotCommissionRp GetAgentTotCommission(GetAgentTotCommissionRt pRt) {
            GetAgentTotCommissionRp _rp = new GetAgentTotCommissionRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (string.IsNullOrEmpty(pRt.pAgentCodeIn) || string.IsNullOrEmpty(pRt.pBaseAppType) || (pRt.pBaseAppType != "MACAU" && pRt.pBaseAppType != "INTERNATIONAL")) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    string _yearMth = "";
                    using (FinanceDataContext _dcMary = new FinanceDataContext(__csMary)) {
                        _dcMary.CommandTimeout = 180;
                        GetCompShiftResult _compShift = _dcMary.GetCompShift(95, "", "", 20, 1)?.OrderByDescending(q => q.wYear)?.ThenByDescending(q => q.wMonth)?.FirstOrDefault();
                        _yearMth = _compShift?.wYear + _compShift?.wMonth;
                    }

                    int? _mthErrCode = 0;
                    string _mthErrMsg = string.Empty;

                    //MthEndInfoGenerate(_yearMth, pRt.pAgentCodeIn, 1000000000, ref _mthErrCode, ref _mthErrMsg);

                    if (_mthErrCode == (int)FinanceErrorCode.NoError) {
                        using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                            _dc.CommandTimeout = 45;

                            List<FinApp_GetAgentTotCommissionResult> _lst = _dc.FinApp_GetAgentTotCommission(pRt.pAgentCodeIn, pRt.pBaseAppType).ToList();

                            if (_lst != null && _lst.Any() && _lst.FirstOrDefault() != null) {

                                _rp.TotalPrevMthCommHKD = _lst.FirstOrDefault()?.TotalPrevMthCommHKD ?? 0;
                                _rp.TotalCurMthCommHKD = _lst.FirstOrDefault()?.TotalCurMthCommHKD ?? 0;
                            }
                        }
                    } else {
                        _errCode = _mthErrCode;
                        _errMsg = _mthErrMsg;
                    }

                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            Logging("GetAgentTotCommission", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 7.13 戶口概況-戶口總回贈明細 (上月/本月)
        /// <summary>
        /// 7.13  Get Agent total commission detail 戶口概況-戶口總回贈明細 (上月/本月)
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetAgentTotCommissionDtlRp GetAgentTotCommissionDtl(GetAgentTotCommissionDtlRt pRt) {
            GetAgentTotCommissionDtlRp _rp = new GetAgentTotCommissionDtlRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (string.IsNullOrEmpty(pRt.pAgentCodeIn) || string.IsNullOrEmpty(pRt.pBaseAppType) || (pRt.pBaseAppType != "MACAU" && pRt.pBaseAppType != "INTERNATIONAL")) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;

                        List<FinApp_GetAgentTotCommissionResult> _lst = _dc.FinApp_GetAgentTotCommission(pRt.pAgentCodeIn, pRt.pBaseAppType).ToList();
                        List<FinApp_GetAgentTotCommissionDtlResult> _dtlLst = _dc.FinApp_GetAgentTotCommissionDtl(pRt.pAgentCodeIn, pRt.pBaseAppType).ToList();

                        if (_lst != null && _lst.Any() && _lst.FirstOrDefault() != null) {
                            _rp.TotalPrevMthCommHKD = _lst.FirstOrDefault()?.TotalPrevMthCommHKD ?? 0;
                            _rp.TotalCurMthCommHKD = _lst.FirstOrDefault()?.TotalCurMthCommHKD ?? 0;
                        }
                        if (_dtlLst != null && _dtlLst.Any() && _dtlLst.FirstOrDefault() != null) {
                            _dtlLst.ForEach(s => _rp.Lst.Add(s.CastWithPropertyNames<GetAgentTotCommissionDtlModel>()));
                        }
                    }
                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            Logging("GetAgentTotCommissionDtl", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region  8.1 戶口股本
        /// <summary>
        /// 8.1 Get Agent Capital 戶口股本
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetAgentCapitalRp GetAgentCapital(GetAgentCapitalRt pRt) {
            GetAgentCapitalRp _rp = new GetAgentCapitalRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (string.IsNullOrEmpty(pRt.pAgentCodeIn) || (pRt.pBaseAppType != "MACAU" && pRt.pBaseAppType != "INTERNATIONAL")) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 180;

                        List<Finance_GetAgentCapitalResult> _resultLst = _dc.Finance_GetAgentCapital(pRt.pAgentCodeIn, pRt.pBaseAppType).ToList();
                        if (_resultLst != null && _resultLst.Any()) {

                            Finance_GetAgentCapitalResult _getAgentInfo = _resultLst.Where(s => s.JsonType == "TOTAL").FirstOrDefault();

                            if (_getAgentInfo != null) {
                                List<AgentCapitalModel> _dataList = new List<AgentCapitalModel>();

                                _resultLst.Where(s => s.JsonType == "CURRLST").ToList().ForEach(
                                    s => _dataList.Add(new AgentCapitalModel() {
                                        CurrCode = s.CurrCode ?? string.Empty,
                                        Amount = s.Amount
                                    }
                                ));

                                _rp.AgentCodeIn = _getAgentInfo.AgentCodeIn;
                                _rp.TotalAmountHKD = _getAgentInfo.TotalAmountHKD;
                                _rp.Lst = _dataList;
                            }
                        }
                    }
                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            Logging("GetAgentCapital", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 9.1 戶口動態
        /// <summary>
        /// 9.1 Get Agent In House Summary  戶口動態
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetAgentInHouseSummaryRp GetAgentInHouseSummary(GetAgentInHouseSummaryRt pRt) {
            GetAgentInHouseSummaryRp _rp = new GetAgentInHouseSummaryRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (string.IsNullOrEmpty(pRt.pAgentCodeIn) || pRt.pCompNo == null) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;

                        bool _firstOrDefault = false;
                        List<RollingCageTotalLstModel> _rollingCageTotalInHKD = new List<RollingCageTotalLstModel>();
                        List<RollingCageTotalLstModel> _rollingCageTotal = new List<RollingCageTotalLstModel>();
                        List<Finance_GetAgentInHouseSummaryResult> _resultLst = _dc.Finance_GetAgentInHouseSummary(pRt.pAgentCodeIn, pRt.pCrtTimestamp, pRt.pCompNo, pRt.pCageCodeIn, 0, 10000, pRt.pType).ToList();

                        if (_resultLst != null && _resultLst.Any()) {
                            if (_firstOrDefault == false) {
                                _firstOrDefault = true;
                                _rp.wCustomer_In = _resultLst.Where(q => q.wCompNo > 0).FirstOrDefault()?.wCustomer_In ?? 0;
                                _rp.wCustomer_Out = _resultLst.Where(q => q.wCompNo > 0).FirstOrDefault()?.wCustomer_Out ?? 0;
                                _rp.wCustomer_Total = _resultLst.Where(q => q.wCompNo > 0).FirstOrDefault()?.wCustomer_Total ?? 0;
                            }

                            foreach (Finance_GetAgentInHouseSummaryResult _m in _resultLst.Where(q => q.wCompNo == 0 && q.RowID == 0)) {
                                _rollingCageTotal.Add(new RollingCageTotalLstModel() {
                                    wCurrCode = _m.wCurrCode ?? string.Empty,
                                    wRoll = (decimal)_m.wRoll,
                                    wRollA = (decimal)_m.wRollA,
                                    wRollB = (decimal)_m.wRollB,
                                    wType = _m.wType ?? string.Empty
                                });
                            }
                            _rp.RollCageTotLst = _rollingCageTotal;


                            foreach (Finance_GetAgentInHouseSummaryResult _m in _resultLst.Where(q => q.wCompNo == 0 && q.RowID == -1)) {
                                _rollingCageTotalInHKD.Add(new RollingCageTotalLstModel() {
                                    wCurrCode = _m.wCurrCode ?? string.Empty,
                                    wRoll = (decimal)_m.wRoll,
                                    wRollA = (decimal)_m.wRollA,
                                    wRollB = (decimal)_m.wRollB,
                                    wType = _m.wType ?? string.Empty
                                });
                            }
                            _rp.RollCageTotLstInHKD = _rollingCageTotalInHKD;


                            List<AgentSummaryPlaceModel> _list = new List<AgentSummaryPlaceModel>();

                            foreach (Finance_GetAgentInHouseSummaryResult _m in _resultLst.Where(q => q.wCompNo > 0 && q.wTranType == "")) {
                                List<CustWinLossRemarkLstModel> _remarklist = new List<CustWinLossRemarkLstModel>();
                                foreach (Finance_GetAgentInHouseSummaryResult _r in _resultLst.Where(q => q.wTranType == "D" && q.wRollTranNo == _m.wRollTranNo).OrderByDescending(q => q.wDateTime)) {
                                    _remarklist.Add(new CustWinLossRemarkLstModel() {
                                        wDatetime = _r.wDateTime,
                                        wType = _r.wActionType ?? string.Empty,
                                        wRemark = _r.wRemark ?? string.Empty
                                    });
                                }

                                _list.Add(new AgentSummaryPlaceModel() {
                                    wAgentCode = _m.wAgentCode ?? string.Empty,
                                    wAgentCode_Display = _m.wAgentCode_Display ?? string.Empty,
                                    wAgentCodeIn = _m.wAgentCodeIn ?? string.Empty,
                                    wAgentCName = _m.wAgentCName ?? string.Empty,
                                    wCompNo = _m.wCompNo ?? 0,
                                    wCompCName = _m.wCompCName ?? string.Empty,
                                    wCustCName = _m.wCustCName ?? string.Empty,
                                    wCurrCode = _m.wCurrCode ?? string.Empty,
                                    wCurrCName = _m.wCurrCName ?? string.Empty,
                                    wWinLoss = (_m.wOutDateTime != null) ? (_m.wWinLoss ?? 0) : 0, //未離場的不顯示輸贏數
                                    wRoll = _m.wRoll ?? 0,
                                    wRollA = _m.wRollA ?? 0,
                                    wRollB = _m.wRollB ?? 0,
                                    wInDateTime = _m.wInDateTime,
                                    wOutDateTime = _m.wOutDateTime,
                                    wIsBPlay = _m.wIsBPlay ?? string.Empty,
                                    wIsTelebet = _m.wIsTelebet ?? string.Empty,
                                    wIsOperate = _m.wIsOperate ?? string.Empty,
                                    CapitalRemarkLst = _remarklist,
                                    wCustomerCount = _m.wCustomerCount ?? 0,
                                    wCageCodeIn = _m.wCageCodeIn ?? string.Empty,
                                    wCageCName = _m.wCageCName ?? string.Empty,
                                    wType = _m.wType ?? string.Empty
                                });
                            }

                            _rp.AgentSumPlace = _list;
                        }

                    }

                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            Logging("GetAgentInHouseSummary", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 9.2 戶口動態-貴賓廳
        /// <summary>
        /// 9.2 Get Agent In House Summary By Cage  戶口動態-貴賓廳
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetAgentInHouseSummaryByCageRp GetAgentInHouseSummaryByCage(GetAgentInHouseSummaryByCageRt pRt) {
            GetAgentInHouseSummaryByCageRp _rp = new GetAgentInHouseSummaryByCageRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (string.IsNullOrEmpty(pRt.pAgentCodeIn)) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (FinanceDataContext _dc = new FinanceDataContext(__csMary)) {
                        _dc.CommandTimeout = 45;

                        List<Finance_GetAgentInHouseSummaryByCageResult> _resultLst = _dc.Finance_GetAgentInHouseSummaryByCage(pRt.pAgentCodeIn, "", "", pRt.pYearMth).ToList();

                        if (_resultLst != null && _resultLst.Any()) {
                            List<AgentInHouseSummaryByCageModel> _dataList = new List<AgentInHouseSummaryByCageModel>();
                            _resultLst.ForEach(s => _dataList.Add(s.CastWithPropertyNames<AgentInHouseSummaryByCageModel>()));
                            _rp.Lst = _dataList;
                        }
                    }
                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            Logging("GetAgentInHouseSummaryByCage", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 10.1 戶口貸款
        /// <summary>
        /// 10.1 Get Agent Marker Summary  戶口貸款
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetAgentMarkerSummaryRp GetAgentMarkerSummary(GetAgentMarkerSummaryRt pRt) {
            GetAgentMarkerSummaryRp _rp = new GetAgentMarkerSummaryRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (string.IsNullOrEmpty(pRt.pAgentCodeIn) || (pRt.pBaseAppType != "MACAU" && pRt.pBaseAppType != "INTERNATIONAL")) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (FinanceDataContext _dc = new FinanceDataContext(__csMary)) {
                        _dc.CommandTimeout = 180;

                        List<AgentSummaryIOUModel> _list = new List<AgentSummaryIOUModel>();

                        List<Finance_GetAgentMarkerSummaryResult> _resultLst = _dc.Finance_GetAgentMarkerSummary(pRt.pAgentCodeIn, pRt.pBaseAppType).ToList();

                        if (_resultLst != null && _resultLst.Any()) {
                            _rp.wTotalMarkerinHKD = _resultLst.FirstOrDefault()?.wTotalMarkerinHKD;

                            foreach (Finance_GetAgentMarkerSummaryResult _m in _resultLst) {
                                _list.Add(new AgentSummaryIOUModel() {
                                    currency_code = _m.wCurrCode,
                                    credit_total = (_m.wCreditTotal ?? 0),
                                    credit = _m.wCredit ?? 0,
                                    credit_operate = _m.wCreditO ?? 0,
                                    credit_foreign = _m.wCreditF ?? 0,
                                    credit_capital = _m.wCapital ?? 0,
                                    credit_mthinterest = _m.wMthInterest ?? 0,
                                    credit_mastercasino = _m.wMasterCasinoCredit ?? 0,
                                    credit_cashloan = _m.wCreditC ?? 0,
                                    marker_total = (_m.wIOU ?? 0) + (_m.wIOUDnLvl ?? 0),
                                    marker = _m.wIOU ?? 0,
                                    marker_under = _m.wIOUDnLvl ?? 0,
                                    marker_overdue_total = (_m.wIOUOverdue ?? 0) + (_m.wIOUOverdueDnLvl ?? 0),
                                    marker_overdue = _m.wIOUOverdue ?? 0,
                                    marker_overdue_under = _m.wIOUOverdueDnLvl ?? 0,
                                    penalty_interest_total = (_m.wIOUPenalty ?? 0) + (_m.wIOUPenaltyDnLvl ?? 0),
                                    penalty_interest = _m.wIOUPenalty ?? 0,
                                    penalty_interest_under = _m.wIOUPenaltyDnLvl ?? 0,
                                    freeze_marker_total = _m.wFreezeAmtTotal ?? 0,
                                    freeze_marker_self = _m.wFreezeAmt ?? 0,
                                    freeze_marker_sub = _m.wFreezeAmtUnderLine ?? 0,
                                    freeze_penalty_total = _m.wFreezePenaltyTotal ?? 0,
                                    freeze_penalty = _m.wFreezePenalty ?? 0,
                                    freeze_penalty_sub = _m.wFreezePenaltyUnderLine ?? 0
                                });
                            }
                        }
                        _rp.Lst = _list;
                    }

                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            Logging("GetAgentMarkerSummary", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 10.2 戶口貸款-貸款/過期貸款明細
        /// <summary>
        /// 10.2 Get Agent Marker Detail by Type  戶口貸款-貸款/過期貸款明細
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetAgentMarkerDetailByTypeRp GetAgentMarkerDetailByType(GetAgentMarkerDetailByTypeRt pRt) {
            GetAgentMarkerDetailByTypeRp _rp = new GetAgentMarkerDetailByTypeRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (string.IsNullOrEmpty(pRt.pAgentCodeIn) || string.IsNullOrEmpty(pRt.pShowType) || string.IsNullOrEmpty(pRt.pIncludeDown) || (pRt.pBaseAppType != "MACAU" && pRt.pBaseAppType != "INTERNATIONAL")) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (FinanceDataContext _dc = new FinanceDataContext(__csMary)) {
                        _dc.CommandTimeout = 45;

                        List<Finance_GetAgentMarkerDetailByTypeResult> _lst = _dc.Finance_GetAgentMarkerDetailByType(pRt.pAgentCodeIn, pRt.pCurrCode, pRt.pShowType, pRt.pIncludeDown, pRt.pBaseAppType).ToList();

                        if (_lst != null && _lst.Any() && _lst.FirstOrDefault() != null) {
                            _rp.TotalIouAmount = _lst.Select(s => s.TotalIouAmount).FirstOrDefault();

                            List<string> _markerTypeLst = _lst.Select(s => s.MarkerType).Distinct().ToList();
                            foreach (string _markerType in _markerTypeLst) {
                                AgentMarkerDetailDataLstModel _data = new AgentMarkerDetailDataLstModel();
                                _data.MarkerType = _markerType;
                                _data.MarkerTypeTotalIouAmt = _lst.Where(s => s.MarkerType == _markerType).Select(p => p.MarkerTypeTotalIouAmt).FirstOrDefault();
                                _lst.Where(s => s.MarkerType == _markerType).ToList().ForEach(s => _data.DetailLst.Add(s.CastWithPropertyNames<AgentMarkerDetailDetailLstModel>()));

                                _rp.DataLst.Add(_data);
                            }
                        }
                    }

                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            Logging("GetAgentMarkerDetailByType", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 10.3 戶口貸款-凍結貸款明細
        /// <summary>
        /// 10.3 Get Freeze Marker Detail  戶口貸款-凍結貸款明細
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetFreezeMarkerDtlRp GetFreezeMarkerDtl(GetFreezeMarkerDtlRt pRt) {
            GetFreezeMarkerDtlRp _rp = new GetFreezeMarkerDtlRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (string.IsNullOrEmpty(pRt.pAgentCodeIn) || string.IsNullOrEmpty(pRt.pCurrCode) || string.IsNullOrEmpty(pRt.pIncludeDown) || (pRt.pBaseAppType != "MACAU" && pRt.pBaseAppType != "INTERNATIONAL")) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (FinanceDataContext _dc = new FinanceDataContext(__csMary)) {
                        _dc.CommandTimeout = 180;

                        List<Finance_GetFreezeMarkerDtlResult> _lst = _dc.Finance_GetFreezeMarkerDtl(pRt.pAgentCodeIn, pRt.pCurrCode, pRt.pIncludeDown, pRt.pBaseAppType).ToList();

                        if (_lst != null && _lst.Any() && _lst.FirstOrDefault() != null) {
                            _rp.TotalFreezeAmount = _lst.Select(s => s.TotalFreezeAmount).FirstOrDefault();

                            List<string> _markerTypeLst = _lst.Select(s => s.MarkerType).Distinct().ToList();
                            foreach (string _markerType in _markerTypeLst) {
                                FreezeMarkerDetailDataLstModel _data = new FreezeMarkerDetailDataLstModel();
                                _data.MarkerType = _markerType;
                                _data.MarkerTypeTotalFreezeAmt = _lst.Where(s => s.MarkerType == _markerType).Select(p => p.MarkerTypeTotalFreezeAmt).FirstOrDefault();
                                _lst.Where(s => s.MarkerType == _markerType).ToList().ForEach(s => _data.DetailLst.Add(s.CastWithPropertyNames<FreezeMarkerDetailDetailLstModel>()));

                                _rp.DataLst.Add(_data);
                            }
                        }
                    }


                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            Logging("GetFreezeMarkerDtl", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 10.4 戶口貸款-罰息明細
        /// <summary>
        /// 10.4 Get Agent Penalty Detail  戶口貸款-罰息明細
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetPenaltyDetailRp GetPenaltyDetail(GetPenaltyDetailRt pRt) {
            GetPenaltyDetailRp _rp = new GetPenaltyDetailRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (string.IsNullOrEmpty(pRt.pAgentCodeIn) || string.IsNullOrEmpty(pRt.pShowType) || (pRt.pBaseAppType != "MACAU" && pRt.pBaseAppType != "INTERNATIONAL")) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (FinanceDataContext _dc = new FinanceDataContext(__csMary)) {
                        _dc.CommandTimeout = 180;

                        List<Finance_GetPenaltySummaryResult> _resultLst = _dc.Finance_GetPenaltySummary(pRt.pAgentCodeIn, pRt.pCurrCode, pRt.pShowType, pRt.pBaseAppType).ToList();

                        if (_resultLst != null && _resultLst.Any()) {
                            _rp.wTotalAmount = _resultLst.FirstOrDefault()?.wTotalAmount;
                            _rp.wTotalPenaltyAmt = _resultLst.FirstOrDefault()?.wTotalPenaltyAmt;

                            _resultLst.ForEach(s => _rp.Lst.Add(s.CastWithPropertyNames<PenaltySummaryModel>()));
                        }

                    }
                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            Logging("GetPenaltyDetail", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 11.1 戶口存款
        /// <summary>
        /// 11.1 Get Agent Bal 戶口存款
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetAgentBalRp GetAgentBal(GetAgentBalRt pRt) {
            GetAgentBalRp _rp = new GetAgentBalRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (string.IsNullOrEmpty(pRt.pAgentCodeIn) || (pRt.pBaseAppType != "MACAU" && pRt.pBaseAppType != "INTERNATIONAL")) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;

                        List<Finance_GetAgentBalResult> _lst = _dc.Finance_GetAgentBal(pRt.pAgentCodeIn, pRt.pLocation, pRt.pCurrCode, pRt.pBaseAppType).ToList();

                        if (_lst.Any()) {

                            Finance_GetAgentBalResult _getAgentInfo = _lst.Where(s => s.JsonType == "TOTAL").FirstOrDefault();

                            if (_getAgentInfo != null) {
                                List<AgentBalModel> _dataList = new List<AgentBalModel>();

                                _lst.Where(s => s.JsonType == "CURRLST").ToList().ForEach(
                                    s => _dataList.Add(new AgentBalModel() {
                                        CurrCode = s.CurrCode ?? string.Empty,
                                        Amount = s.Amount,
                                        ChipIAmt = s.ChipIAmt,
                                        ChipBAmt = s.ChipBAmt,
                                        MthInterestAmt = s.MthInterestAmt,
                                        CapitalAmt = s.CapitalAmt
                                    })
                                );

                                _rp.AgentCodeIn = _getAgentInfo.AgentCodeIn ?? string.Empty;
                                _rp.TotalAmountHKD = _getAgentInfo.TotalAmountHKD;
                                _rp.Lst = _dataList;
                            }
                        }
                    }
                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            Logging("GetAgentBal", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 11.2 戶口存款-存款結餘
        /// <summary>
        /// 11.2 Get Agent Chip Tran Detail 戶口存款-存款結餘
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetAgentChipTranDetailRp GetAgentChipTranDetail(GetAgentChipTranDetailRt pRt) {
            GetAgentChipTranDetailRp _rp = new GetAgentChipTranDetailRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (string.IsNullOrEmpty(pRt.pAgentCodeIn) || (pRt.pBaseAppType != "MACAU" && pRt.pBaseAppType != "INTERNATIONAL")) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;

                        List<Finance_GetAgentChipTranDetailResult> _lst = _dc.Finance_GetAgentChipTranDetail(pRt.pAgentCodeIn, pRt.pCurrCode, pRt.pChipType, pRt.pBaseAppType).ToList();

                        if (_lst != null && _lst.Any()) {

                            Finance_GetAgentChipTranDetailResult _getAgentInfo = _lst.Where(s => s.JsonType == "TOTAL").FirstOrDefault();

                            if (_getAgentInfo != null) {
                                List<AgentChipTranDetailModel> _dataList = new List<AgentChipTranDetailModel>();

                                _lst.Where(s => s.JsonType == "DATALIST").ToList().ForEach(
                                    s => _dataList.Add(new AgentChipTranDetailModel() {
                                        CurDateTime = s.CurDateTime,
                                        TranType = s.TranType ?? string.Empty,
                                        CustCName = s.CustCName ?? string.Empty,
                                        StoreType = s.StoreType ?? string.Empty,
                                        CashChipAmt = s.CashChipAmt,
                                        Balance = s.Balance,
                                        CompCName = s.CompCName ?? string.Empty,
                                        UpdByCName = s.UpdByCName ?? string.Empty,
                                        Remark = s.Remark ?? string.Empty
                                    })
                                 );

                                _rp.AgentCName = _getAgentInfo.AgentCName ?? string.Empty;
                                _rp.TotalBalance = _getAgentInfo.TotalBalance;
                                _rp.Lst = _dataList.OrderByDescending(o => o.CurDateTime).ToList();
                            }
                        }
                    }
                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            Logging("GetAgentChipTranDetail", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 13.1 戶口交易-設置戶口交易服務
        /// <summary>
        /// 13.1 Set Live Pit Request  戶口交易-設置戶口交易服務
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public SetLivePitRequestRp SetLivePitRequest(SetLivePitRequestRt pRt) {
            SetLivePitRequestRp _rp = new SetLivePitRequestRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;
            bool _isCapPass = false;

            bool _cDCdContainsInt = !string.IsNullOrEmpty(pRt.pCreateDialCode) ? pRt.pCreateDialCode.All(char.IsDigit) : false;
            bool _cTelContainsInt = !string.IsNullOrEmpty(pRt.pCreateTel) ? pRt.pCreateTel.All(char.IsDigit) : false;

            if ((!_cDCdContainsInt && !string.IsNullOrEmpty(pRt.pCreateDialCode)) || (!_cTelContainsInt && !string.IsNullOrEmpty(pRt.pCreateTel))) {
                _errCode = (int)FinanceErrorCode.ERR_INVALID_TEL;
                _errMsg = FinanceErrorCode.ERR_INVALID_TEL.ToString();
            } else if (string.IsNullOrEmpty(pRt.pTitle)) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else if (string.IsNullOrEmpty(pRt.pCaptchaID) || string.IsNullOrEmpty(pRt.pCaptchaText)) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {

                    _isCapPass = FinanceAppsCheckCaptchaValid(pRt.pCaptchaID, pRt.pCaptchaText, ref _errCode, ref _errMsg);

                    if (_isCapPass) {
                        using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                            _dc.CommandTimeout = 45;

                            /* Handle QRCodeID (Gen QrCodeId for first time only)*/
                            string _qrCodeID = string.Empty;

                            List<GetFinanceAppsAppointmentCodeResult> _QRCodeList = _dc.GetFinanceAppsAppointmentCode("QR").ToList();
                            if (_QRCodeList != null && _QRCodeList.Any()) {
                                _qrCodeID = _QRCodeList.FirstOrDefault()?.AppointmentCode;
                            }

                            List<DataLivePitRequestModel> _dataList = new List<DataLivePitRequestModel>();
                            if (pRt != null && pRt.pLivePitRequestList != null && pRt.pLivePitRequestList.Any()) {

                                if (pRt.pLivePitRequestList.Count <= 5) {

                                    string _appCode = "";
                                    bool _checkAppCode = false;

                                    foreach (var item in pRt.pLivePitRequestList) {
                                        /* Handle Appointment Code */
                                        List<GetFinanceAppsAppointmentCodeResult> _appCodeList = new List<GetFinanceAppsAppointmentCodeResult>();

                                        var end = DateTimeOffset.UtcNow.Add(TimeSpan.FromSeconds(45));
                                        while ((string.IsNullOrEmpty(_appCode) || _checkAppCode) && DateTimeOffset.UtcNow < end) {
                                            _appCodeList = _dc.GetFinanceAppsAppointmentCode("").ToList();
                                            _appCode = _appCodeList.FirstOrDefault()?.AppointmentCode;

                                            _checkAppCode = _dataList.Where(s => s.wAppointmentCode == _appCode).Any();
                                            if (_checkAppCode) {
                                                _appCode = string.Empty;
                                            }
                                        }

                                        if (string.IsNullOrEmpty(_appCode) || string.IsNullOrEmpty(_qrCodeID)) {
                                            _errCode = (int)FinanceErrorCode.SystemFailed;
                                            _errMsg = FinanceErrorCode.SystemFailed.ToString();
                                        } else {

                                            /* checking */

                                            if (string.IsNullOrEmpty(item.wTranType) || string.IsNullOrEmpty(item.wAgentCodeIn) || string.IsNullOrEmpty(item.wAgentName)) {
                                                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                                                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
                                            } else if (!(new string[] { "PAYCOMM", "DEPOSIT", "CASHCHECKIN", "MARKERCHECKIN", "WITHDRAWAL" }.Contains(item.wTranType))) {
                                                _errCode = (int)FinanceErrorCode.ERR_INVALID_INPUT;
                                                _errMsg = FinanceErrorCode.ERR_INVALID_INPUT.ToString();
                                            } else if (item.wTranType != "PAYCOMM" && !(new string[] { "HKD", "CNY", "PHP", "KRW", "AUD", "TWD", "USD", "VND" }.Contains(item.wCurrCode))) {
                                                _errCode = (int)FinanceErrorCode.ERR_INVALID_CURR_CODE;
                                                _errMsg = FinanceErrorCode.ERR_INVALID_CURR_CODE.ToString();
                                            } else if ((new string[] { "CASHCHECKIN", "MARKERCHECKIN" }.Contains(item.wTranType)) && (pRt.pLivePitRequestList.Count > 1)) {
                                                _errCode = (int)FinanceErrorCode.ERR_PIT_REQUEST_PROGRESS_FAIL;
                                                _errMsg = FinanceErrorCode.ERR_PIT_REQUEST_PROGRESS_FAIL.ToString();
                                            }

                                            bool _telContainsInt = item.wCustTel.Any(char.IsDigit);
                                            if (!_telContainsInt && !string.IsNullOrEmpty(item.wCustTel)) {
                                                _errCode = (int)FinanceErrorCode.ERR_INVALID_TEL;
                                                _errMsg = FinanceErrorCode.ERR_INVALID_TEL.ToString();
                                            }

                                            _dataList.Add(new DataLivePitRequestModel() {
                                                wRowID = item.wRowID >= 0 ? item.wRowID : 0,
                                                wQRCodeID = _qrCodeID ?? string.Empty,
                                                wRequestType = "LIVE",
                                                wCreateAgentCodeIn = pRt.pCreateAgentCodeIn ?? string.Empty,
                                                wCreateDialCode = pRt.pCreateDialCode ?? string.Empty,
                                                wCreateTel = pRt.pCreateTel ?? string.Empty,
                                                wTitle = pRt.pTitle ?? string.Empty,
                                                wCompNo = item.wCompNo >= 0 ? item.wCompNo : 0,
                                                wCageCodeIn = item.wCageCodeIn ?? string.Empty,
                                                wAgentCodeIn = item.wAgentCodeIn ?? string.Empty,
                                                wAgentName = item.wAgentName ?? string.Empty,
                                                wCustReferRID = item.wCustReferRID >= 0 ? item.wCustReferRID : 0,
                                                wCustName = item.wCustName ?? string.Empty,
                                                wCustTel = item.wCustTel ?? string.Empty,
                                                wLoginAppAgentCodeIn = item.wLoginAgentCodeIn >= 0 ? item.wLoginAgentCodeIn : 0,
                                                wTranType = item.wTranType ?? string.Empty,
                                                wSeqNo = item.wSeqNo >= 1 ? item.wSeqNo : 1,
                                                wTableTranRID = 0,
                                                wShowType = "A",
                                                wCurrCode = item.wCurrCode ?? string.Empty,
                                                wAmt = item.wAmt >= 0 ? item.wAmt : 0,
                                                wResponseRemark = item.wResponseRemark ?? string.Empty,
                                                wAppointmentCode = _appCode,
                                                wAppointmentDT = DateTime.MinValue,
                                                //wRequestID = 0,
                                                wAuthAgentCodeIn = item.wAuthAgentCodeIn ?? string.Empty,
                                                //wIVRType = "MARY",
                                                //wIVRPwd = string.Empty,
                                                wUUID = string.Empty,
                                                //wTicketNumber = string.Empty,
                                                wUpdBy = item.wUpdBy >= 1 ? item.wUpdBy : 1000000001
                                            });
                                        }

                                        _appCode = "";
                                        _checkAppCode = false;
                                    }
                                } else {
                                    _errCode = (int)FinanceErrorCode.ERR_OVER_LIMIT_RECORDS;
                                    _errMsg = FinanceErrorCode.ERR_OVER_LIMIT_RECORDS.ToString();
                                }


                                if (_errCode == (int)FinanceErrorCode.NoError) {
                                    string _pXML_dataList = JsonConvert.SerializeObject(_dataList);
                                    List<Finance_SetPitRequestResult> _lst = _dc.Finance_SetPitRequest(_pXML_dataList, ref _errCode, ref _errMsg).ToList();

                                    if (_lst != null && _lst.Any()) {
                                        Finance_SetPitRequestResult _item = _lst.FirstOrDefault();

                                        List<LivePitRequestRecordsModel> _rpDataList = new List<LivePitRequestRecordsModel>();
                                        _lst.ForEach(s => _rpDataList.Add(s.CastWithPropertyNames<LivePitRequestRecordsModel>()));
                                        _rp.Lst = _rpDataList;

                                        if (!string.IsNullOrEmpty(_item?.QRCodeID)) {
                                            _rp.qrCodeStr = FinanceAppsGenQRCodeStr(_item.QRCodeID);
                                        }
                                    }
                                }
                            }

                        }
                    }
                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            Logging("SetLivePitRequest", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 13.2 戶口交易-取消戶口交易服務
        /// <summary>
        /// 13.2 Cancel Live Pit Request  戶口交易-取消戶口交易服務
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public CancelLivePitRequestRp CancelLivePitRequest(CancelLivePitRequestRt pRt) {
            CancelLivePitRequestRp _rp = new CancelLivePitRequestRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;


            if (string.IsNullOrEmpty(pRt.pUUID)) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;
                        _dc.Finance_UpdateLivePitRequest(pRt.pUUID, "CANCEL_PIT_RECORD", ref _errCode, ref _errMsg);
                    }
                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            Logging("CancelLivePitRequest", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 13.3 戶口交易-獲取戶口交易服務列表
        /// <summary>
        /// 13.3 Get Live Pit Request List  戶口交易-獲取戶口交易服務列表
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetLivePitRequestListRp GetLivePitRequestList(GetLivePitRequestListRt pRt) {
            GetLivePitRequestListRp _rp = new GetLivePitRequestListRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (string.IsNullOrEmpty(pRt.pCreateAgentCodeIn)) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;

                        char _pStartDateMin = 'N', _pEndDateMax = 'N';

                        if (pRt.pStartDate == DateTime.MinValue) {
                            _pStartDateMin = 'Y';
                        }

                        if (pRt.pEndDate == DateTime.MaxValue) {
                            _pEndDateMax = 'Y';
                        }

                        List<Finance_GetLivePitRequestListResult> _lst = _dc.Finance_GetLivePitRequestList(pRt.pCreateAgentCodeIn, pRt.pCreateDialCode, pRt.pCreateTel, pRt.pTop, pRt.pStartDate, pRt.pEndDate, _pStartDateMin, _pEndDateMax).ToList();

                        string _tempUUID = string.Empty;
                        if (_lst != null && _lst.Any()) {
                            List<LivePitRequestListModel> _dataList = new List<LivePitRequestListModel>();

                            foreach (var item in _lst) {
                                if (_tempUUID == string.Empty || _tempUUID != item.UUID) {

                                    List<LivePitRequest_ServiceLstModel> _AppointmentCodeList = new List<LivePitRequest_ServiceLstModel>();
                                    _lst.Where(s => s.UUID == item.UUID).ToList().ForEach(s => _AppointmentCodeList.Add(s.CastWithPropertyNames<LivePitRequest_ServiceLstModel>()));

                                    _dataList.Add(new LivePitRequestListModel() {
                                        AgentCodeIn = item.AgentCodeIn ?? string.Empty,
                                        Title = item.Title ?? string.Empty,
                                        CustReferRID = item.CustReferRID,
                                        ResponseRemark = item.ResponseRemark ?? string.Empty,
                                        UpdDT = item.UpdDT,
                                        UUID = item.UUID ?? string.Empty,
                                        ServiceLst = _AppointmentCodeList
                                    });

                                }
                                _tempUUID = item.UUID;
                            }
                            _rp.DataLst = _dataList;
                        }
                    }
                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            Logging("GetLivePitRequestList", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 13.4 戶口交易-獲取戶口交易服務詳情
        /// <summary>
        /// 13.4 Get Live Pit Request Detail  戶口交易-獲取戶口交易服務詳情
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetLivePitRequestDtlRp GetLivePitRequestDtl(GetLivePitRequestDtlRt pRt) {
            GetLivePitRequestDtlRp _rp = new GetLivePitRequestDtlRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (string.IsNullOrEmpty(pRt.pUUID)) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;


                        List<Finance_GetLivePitRequestDtlResult> _lst = _dc.Finance_GetLivePitRequestDtl(pRt.pUUID).ToList();

                        if (_lst != null && _lst.Any()) {

                            _lst.ForEach(s => _rp.DataLst.Add(s.CastWithPropertyNames<LivePitRequestDtlModel>()));

                            Finance_GetLivePitRequestDtlResult _item = _lst.FirstOrDefault();
                            if (!string.IsNullOrEmpty(_item.QRCodeID)) {
                                _rp.qrCodeStr = FinanceAppsGenQRCodeStr(_item.QRCodeID);
                            }
                        } else {
                            _errCode = (int)FinanceErrorCode.ERR_ACTIVE_RECORDS_NOT_FOUND;
                            _errMsg = FinanceErrorCode.ERR_ACTIVE_RECORDS_NOT_FOUND.ToString();
                        }
                    }
                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            Logging("GetLivePitRequestDtl", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 13.5 戶口交易-獲取戶口預約服務列表
        /// <summary>
        /// 13.5 Get Appointment Pit Request Service List 戶口交易-獲取戶口預約服務列表
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetAppointmentPitRequestListRp GetAppointmentPitRequestList(GetAppointmentPitRequestListRt pRt) {
            GetAppointmentPitRequestListRp _rp = new GetAppointmentPitRequestListRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (string.IsNullOrEmpty(pRt.pCreateAgentCodeIn) || string.IsNullOrEmpty(pRt.pCreateDialCode) || string.IsNullOrEmpty(pRt.pCreateTel)) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;

                        char _pStartDateMin = 'N', _pEndDateMax = 'N';

                        if (pRt.pStartDate == DateTime.MinValue) {
                            _pStartDateMin = 'Y';
                        }

                        if (pRt.pEndDate == DateTime.MaxValue) {
                            _pEndDateMax = 'Y';
                        }

                        List<Finance_GetAppointmentPitRequestListResult> _lst = _dc.Finance_GetAppointmentPitRequestList(pRt.pCreateAgentCodeIn, pRt.pCreateDialCode, pRt.pCreateTel, pRt.pTop, pRt.pStartDate, pRt.pEndDate, _pStartDateMin, _pEndDateMax).ToList();
                        string _tempUUID = string.Empty;
                        if (_lst != null && _lst.Any()) {

                            List<AppointmentPitRequestListModel> _dataList = new List<AppointmentPitRequestListModel>();

                            foreach (var item in _lst) {
                                if (_tempUUID == string.Empty || _tempUUID != item.UUID) {

                                    List<AppPitRequest_ServiceListModel> _ServiceList = new List<AppPitRequest_ServiceListModel>();
                                    _lst.Where(s => s.UUID == item.UUID).ToList().ForEach(s => _ServiceList.Add(s.CastWithPropertyNames<AppPitRequest_ServiceListModel>()));

                                    _dataList.Add(new AppointmentPitRequestListModel() {
                                        CompCName = item.CompCName ?? string.Empty,
                                        TicketNumber = item.TicketNumber ?? string.Empty,
                                        AppointmentDT = (DateTime)item.AppointmentDT,
                                        AgentCodeIn = item.AgentCodeIn ?? string.Empty,
                                        Title = item.Title ?? string.Empty,
                                        CustReferRID = (long)item.CustReferRID,
                                        RequestStatus = item.RequestStatus ?? string.Empty,
                                        UpdDT = (DateTime)item.UpdDT,
                                        UUID = item.UUID ?? string.Empty,
                                        ServiceList = _ServiceList
                                    });

                                }
                                _tempUUID = item.UUID;
                            }
                            _rp.DataLst = _dataList;
                        }
                    }
                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            Logging("GetAppointmentPitRequestList", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 13.6 戶口交易-獲取戶口預約服務詳情
        /// <summary>
        /// 13.6 Get Appointment Pit Request Detail 戶口交易-獲取戶口預約服務詳情
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetAppointmentPitRequestDtlRp GetAppointmentPitRequestDtl(GetAppointmentPitRequestDtlRt pRt) {
            GetAppointmentPitRequestDtlRp _rp = new GetAppointmentPitRequestDtlRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (string.IsNullOrEmpty(pRt.pUUID)) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;

                        List<Finance_GetAppointmentPitRequestDtlResult> _lst = _dc.Finance_GetAppointmentPitRequestDtl(pRt.pUUID, 0).ToList();

                        if (_lst != null && _lst.Any()) {
                            _lst.ForEach(s => _rp.DataLst.Add(s.CastWithPropertyNames<AppointmentPitRequestDtlModel>()));
                        } else {
                            _errCode = (int)FinanceErrorCode.ERR_ACTIVE_RECORDS_NOT_FOUND;
                            _errMsg = FinanceErrorCode.ERR_ACTIVE_RECORDS_NOT_FOUND.ToString();
                        }
                    }
                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            Logging("GetAppointmentPitRequestDtl", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region  13.7 戶口交易-取消戶口預約服務
        /// <summary>
        /// 13.7 Set Cancel Appointment Pit Request  戶口交易-取消戶口預約服務
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public SetCancelAppointmentPitRequestRp SetCancelAppointmentPitRequest(SetCancelAppointmentPitRequestRt pRt) {
            SetCancelAppointmentPitRequestRp _rp = new SetCancelAppointmentPitRequestRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;


            if (pRt == null || pRt.Lst == null || !pRt.Lst.Any()) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;

                        string _subDataJSON = JsonConvert.SerializeObject(pRt.Lst);

                        _dc.Finance_SetCancelAppointmentPitRequest(_subDataJSON, ref _errCode, ref _errMsg);
                    }
                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            Logging("SetCancelAppointmentPitRequest", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 13.8 戶口交易-獲取生效中戶口預約服務列表
        /// <summary>
        /// 13.8 Get Active Appointment Pit Request Service List 戶口交易-獲取生效中戶口預約服務列表
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetActiveAppointmentPitRequestListRp GetActiveAppointmentPitRequestList(GetActiveAppointmentPitRequestListRt pRt) {
            GetActiveAppointmentPitRequestListRp _rp = new GetActiveAppointmentPitRequestListRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (string.IsNullOrEmpty(pRt.pCreateAgentCodeIn) || string.IsNullOrEmpty(pRt.pCreateDialCode) || string.IsNullOrEmpty(pRt.pCreateTel)) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;

                        List<Finance_GetActiveAppointmentPitRequestListResult> _lst = _dc.Finance_GetActiveAppointmentPitRequestList(pRt.pCreateAgentCodeIn, pRt.pCreateDialCode, pRt.pCreateTel).ToList();
                        List<ActiveAppointmentPitRequestListModel> _dataList = new List<ActiveAppointmentPitRequestListModel>();

                        string _tempUUID = string.Empty;
                        int? _totolActive = 0;

                        if (_lst != null && _lst.Any()) {
                            foreach (var item in _lst) {
                                if (_tempUUID == string.Empty || _tempUUID != item.UUID) {
                                    _dataList.Add(new ActiveAppointmentPitRequestListModel() {
                                        Title = item.Title ?? string.Empty,
                                        UUID = item.UUID ?? string.Empty,
                                    });
                                }
                                _tempUUID = item.UUID;
                            }
                            _totolActive = _lst.FirstOrDefault()?.TotalActive;

                        }
                        _rp.DataLst = _dataList;
                        _rp.TotalActive = _totolActive;
                    }
                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            Logging("GetActiveAppointmentPitRequestList", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 14.1 實時包房-獲取貴賓廳賭枱列表
        /// <summary>
        /// 14.1 Get Table Tran List 實時包房-獲取貴賓廳賭枱列表
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetTableTranListRp GetTableTranList(GetTableTranListRt pRt) {
            GetTableTranListRp _rp = new GetTableTranListRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (pRt.pCompNo <= 0) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 60;

                        if (string.IsNullOrEmpty(pRt.pSizeType)) {
                            pRt.pSizeType = "M";
                        } else {
                            pRt.pSizeType = pRt.pSizeType.ToUpper();
                        }

                        if (!(new string[] { "O", "M", "S" }.Contains(pRt.pSizeType))) {
                            _errCode = (int)FinanceErrorCode.ERR_INVALID_INPUT;
                            _errMsg = FinanceErrorCode.ERR_INVALID_INPUT.ToString();
                        }

                        List<Finance_GetTableTranListResult> _lst = _dc.Finance_GetTableTranList(pRt.pCompNo, pRt.pSizeType).ToList();

                        if (_lst != null && _lst.Any()) {
                            _lst.ForEach(s => _rp.DataLst.Add(s.CastWithPropertyNames<TableTranListModel>()));
                        } else {
                            _errCode = (int)FinanceErrorCode.ERR_ACTIVE_RECORDS_NOT_FOUND;
                            _errMsg = FinanceErrorCode.ERR_ACTIVE_RECORDS_NOT_FOUND.ToString();
                        }
                    }
                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            Logging("GetTableTranList", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 14.2 實時包房-獲取貴賓廳列表
        /// <summary>
        /// 14.2 Get Table Summary 實時包房-獲取貴賓廳列表
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetTableSummaryRp GetTableSummary(GetTableSummaryRt pRt) {
            GetTableSummaryRp _rp = new GetTableSummaryRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (pRt.pCompNo < 0) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 60;

                        string _lang = pRt.pLang ?? pRt.pLang.ToLower();
                        switch (_lang) {
                            case "zh-tw":
                                _lang = "zh-TW";
                                break;
                            case "th-th":
                                _lang = "th-TH";
                                break;
                            case "ja-jp":
                                _lang = "ja-JP";
                                break;
                            case "en-gb":
                                _lang = "en-GB";
                                break;
                            case "ko-kr":
                                _lang = "ko-KR";
                                break;
                            default:
                                _lang = "zh-TW";
                                break;
                        }


                        if (string.IsNullOrEmpty(pRt.pSizeType)) {
                            pRt.pSizeType = "M";
                        } else {
                            pRt.pSizeType = pRt.pSizeType.ToUpper();
                        }

                        if (!(new string[] { "O", "M", "S" }.Contains(pRt.pSizeType))) {
                            _errCode = (int)FinanceErrorCode.ERR_INVALID_INPUT;
                            _errMsg = FinanceErrorCode.ERR_INVALID_INPUT.ToString();
                        }

                        List<Finance_GetTableSummaryResult> _lst = _dc.Finance_GetTableSummary(pRt.pCompNo, pRt.pLocation, pRt.pLang, pRt.pSizeType).ToList();
                        List<TableSummaryModel> _list = new List<TableSummaryModel>();

                        if (_lst != null && _lst.Any()) {
                            foreach (Finance_GetTableSummaryResult item in _lst) {
                                _list.Add(new TableSummaryModel() {
                                    wImageKey = item.wImageKey,
                                    wCageCodeIn = item.wCageCodeIn ?? string.Empty,
                                    wCompNo = item.wCompNo,
                                    wCurrCodeAvailable = item.wCurrCodeAvailable ?? string.Empty,
                                    wCompCName = item.wCompCName ?? string.Empty,
                                    wCageCName = item.wCageCName ?? string.Empty,
                                    //wOccupied = item.wOccupied?? (int)item.wOccupied,
                                    //wBooked = item.wBooked?? (int)item.wBooked,
                                    wUnAvailable = ((int)item.wOccupied + (int)item.wBooked),
                                    wAvailable = item.wAvailable ?? 0,
                                    wTotal = ((int)item.wOccupied + (int)item.wBooked + (int)item.wAvailable),
                                    CageAddress = item.CageAddress ?? string.Empty,
                                    CageDesc = item.CageDesc ?? string.Empty,
                                    CageUpdDt = item.CageUpdDt
                                });
                            }
                        } else {
                            _errCode = (int)FinanceErrorCode.ERR_ACTIVE_RECORDS_NOT_FOUND;
                            _errMsg = FinanceErrorCode.ERR_ACTIVE_RECORDS_NOT_FOUND.ToString();
                        }

                        _rp.DataLst = _list;
                    }
                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            Logging("GetTableSummary", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 14.3 實時包房-獲取貴賓廳列表/貴賓廳賭枱列表 圖
        /// <summary>
        /// 14.3 Get Table Image By Key 實時包房-獲取貴賓廳列表/貴賓廳賭枱列表 圖
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetImageByKeyRp GetImageByKey(GetImageByKeyRt pRt) {
            GetImageByKeyRp _rp = new GetImageByKeyRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (pRt.pImageKey <= 0) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 60;

                        List<Finance_GetImageByKeyResult> _lst = _dc.Finance_GetImageByKey(pRt.pImageKey).ToList();

                        if (_lst != null && _lst.Any()) {
                            foreach (var item in _lst) {
                                _rp.FileData = item.wFileData;
                            }
                        } else {
                            _errCode = (int)FinanceErrorCode.ERR_ACTIVE_RECORDS_NOT_FOUND;
                            _errMsg = FinanceErrorCode.ERR_ACTIVE_RECORDS_NOT_FOUND.ToString();
                        }
                    }
                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            Logging("GetImageByKey", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 15.1 [BO] 獲取戶口的電話列表
        /// <summary>
        /// 15.1 Get Agent Tel List [BO] 獲取戶口的電話列表
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetAgentTelListRp GetAgentTelList(GetAgentTelListRt pRt) {

            GetAgentTelListRp _rp = new GetAgentTelListRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;
            int? _totalCount = 0;
            if (string.IsNullOrEmpty(pRt.pSearchOption)) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;

                        List<FinApp_GetAgentTelListResult> _lst = new List<FinApp_GetAgentTelListResult>();
                        List<GetAgentTelListModel> _telList = new List<GetAgentTelListModel>();
                        _lst = _dc.FinApp_GetAgentTelList(pRt.pType, pRt.pAuthIdentity, pRt.pStatus, pRt.pSearchOption, pRt.pPageNo, pRt.pPageSize, ref _totalCount).ToList();
                        if (_lst.Any()) {
                            _rp = _lst.FirstOrDefault().CastWithPropertyNames<GetAgentTelListRp>();
                            _lst.ForEach(s => {
                                _rp.Lst.Add(s.CastWithPropertyNames<GetAgentTelListAgentModel>());
                                _telList.Add(s.CastWithPropertyNames<GetAgentTelListModel>());
                            });
                            _rp.Lst = _rp.Lst.GroupBy(s => s.wAgentCodeIn).Select(y => y.First()).ToList();
                            _rp.Lst.ForEach(s => s.Lst = _telList.Where(x => x.wAgentCodeIn == s.wAgentCodeIn && !string.IsNullOrEmpty(x.wDialCode) && !string.IsNullOrEmpty(x.wTel)).ToList());
                        }
                        _rp.TotalCount = _totalCount;
                    }
                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }
            Logging("GetAgentTelList", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 15.2 [BO] 新增或修改戶口電話綁定手機
        /// <summary>
        /// 15.2 Set Agent Tel [BO] 新增或修改戶口電話綁定手機
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public SetAgentTelRp SetAgentTel(SetAgentTelRt pRt) {
            SetAgentTelRp _rp = new SetAgentTelRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;
            long? _updBy = 0;
            List<string> _curTelLst = new List<string>();
            List<string> _newTelLst = new List<string>();
            List<string> _updateTelLst = new List<string>();
            string _curTel = "";
            string _updTelLst = "";
            string _appliedReason = Environment.NewLine;
            bool _isUnBind = false;
            bool _isBind = false;

            if (string.IsNullOrEmpty(pRt.pActionCode) || pRt.pDataList == null || pRt.pDataList.Count == 0 || pRt.pDataList.Where(s => string.IsNullOrEmpty(s.AgentCodeIn) || s.Seq < 0 || string.IsNullOrEmpty(s.CountryCode) || string.IsNullOrEmpty(s.DialCode) || string.IsNullOrEmpty(s.Tel) || (s.SunBinding != 'N' && s.SunBinding != 'Y')).Any()) {
                _errCode = (int)SCMv3ErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = SCMv3ErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;
                        _rp.Message = "";
                        //check application exist
                        string AlterAgentCodeIn = pRt.pDataList.FirstOrDefault().AgentCodeIn;
                        CheckAccountInfoApplicationByAgentCodeInResult _chk = _dc.CheckAccountInfoApplicationByAgentCodeIn(AlterAgentCodeIn, AlterAgentCodeIn).FirstOrDefault();
                        if (_chk == null) {
                            //if not appliction exist start gether info to apply application
                            //Get current tel list of this agentcodein
                            List<FinApp_GetAgentCurrentTelListResult> _curTelList = _dc.FinApp_GetAgentCurrentTelList(AlterAgentCodeIn).ToList();
                            if (pRt.pDataList.Where(s => s.SunBinding == 'Y').Any()) {
                                _isBind = true;
                            } else {
                                _isUnBind = true;
                            }
                            //Change tel list format
                            foreach (var item in _curTelList) {
                                _curTelLst.Add("+" + item.wDialCode + "-" + item.wTel);
                                _updateTelLst.Add("+" + item.wDialCode + "-" + item.wTel);
                            }
                            foreach (var item in pRt.pDataList) {
                                _newTelLst.Add("+" + item.DialCode + "-" + item.Tel);
                            }
                            //Bind or UnBind tel list
                            foreach (var item in _newTelLst) {
                                if (_isBind && !_curTelLst.Contains(item)) {
                                    _updateTelLst.Add(item);
                                }
                                if (_isUnBind && _curTelLst.Contains(item)) {
                                    _updateTelLst.Remove(item);
                                }
                            }
                            for (int i = 0; i < _curTelLst.Count; i++) {
                                if (!string.IsNullOrEmpty(_curTelLst[i])) {
                                    string[] _temp = _curTelLst[i].Split('-');
                                    var _blind = _temp[1].Replace(_temp[1].Substring(0, _temp[1].Length - 4), string.Concat(Enumerable.Repeat("X", _temp[1].Length - 4)));
                                    _curTelLst[i] = _temp[0] + _blind;
                                }
                            }
                            for (int i = 0; i < _updateTelLst.Count; i++) {
                                if (!string.IsNullOrEmpty(_updateTelLst[i])) {
                                    string[] _temp = _updateTelLst[i].Split('-');
                                    var _blind = _temp[1].Replace(_temp[1].Substring(0, _temp[1].Length - 4), string.Concat(Enumerable.Repeat("X", _temp[1].Length - 4)));
                                    _updateTelLst[i] = _temp[0] + _blind;
                                }
                            }
                            //Applied Reason string
                            if (_curTelList.Count != 0) {
                                _curTel = String.Join(", ", _curTelLst.ToArray());
                            }
                            _updTelLst = String.Join(", ", _updateTelLst.ToArray());
                            if (string.IsNullOrEmpty(_curTel)) {
                                _appliedReason += "APP電話：" + _updTelLst + Environment.NewLine;
                            } else {
                                _appliedReason += "APP電話 " + Environment.NewLine + "由" + _curTel + " 改為 " + _updTelLst + Environment.NewLine;
                            }
                            //Apply Application
                            SymCryptography _symCrpt = new SymCryptography(SymCryptography.ServiceProviderEnum.AES);
                            _symCrpt.Salt = Lang.wSalt;

                            List<GetUserInfoByActionCodeResult> _lst = new List<GetUserInfoByActionCodeResult>();
                            _lst = _dc.GetUserInfoByActionCode(_symCrpt.Encrypt(pRt.pActionCode), ref _errCode, ref _errMsg).ToList();
                            if (_lst.Any() && _errCode == (int)FinanceErrorCode.NoError) {
                                _updBy = _lst.FirstOrDefault().UserRID;

                                SetUpdateTelList _setUpdateList = new SetUpdateTelList();
                                List<SetAgentTelModel> _agentTel = new List<SetAgentTelModel>();
                                pRt.pDataList.ForEach(s => _agentTel.Add(s.CastWithPropertyNames<SetAgentTelModel>()));
                                _agentTel.ForEach(s => s.UpdBy = _updBy);
                                _setUpdateList.data = _agentTel;
                                string _agentTelList = _setUpdateList == null ? "{}" : JsonConvert.SerializeObject(_setUpdateList);

                                _dc.SetProcessAccountInfoApplication(95, "9500000001", AlterAgentCodeIn, AlterAgentCodeIn, "", "", "", "", "", _appliedReason, "", _agentTelList, _updBy, 0, ref _errCode, ref _errMsg);
                            }
                            if (_errCode == (int)FinanceErrorCode.NoError) {
                                _rp.Message = "Success";
                            }
                            if (_errCode == 214) {
                                _errCode = (int)FinanceErrorCode.ERR_USER_CANNOT_CREATE_APPLICATION;
                                _errMsg = FinanceErrorCode.ERR_USER_CANNOT_CREATE_APPLICATION.ToString();
                            }
                        }
                    }
                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            Logging("SetAgentTel", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 15.3 [BO] 獲取戶口搜索結果
        /// <summary>
        /// 15.3 Get Agent Search Result [BO] 獲取戶口搜索結果
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetAgentSearchRp GetAgentSearch(GetAgentSearchRt pRt) {
            GetAgentSearchRp _rp = new GetAgentSearchRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (string.IsNullOrEmpty(pRt.pAgentCode)) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                        pRt.pTop = pRt.pTop <= 0 ? 50 : pRt.pTop;

                        _dc.CommandTimeout = 45;
                        List<Finance_GetAgentSearchResult> _getAgentAcclst = _dc.Finance_GetAgentSearch(pRt.pAgentCode, pRt.pTop).ToList();
                        if (_getAgentAcclst.Any()) {
                            _getAgentAcclst.ForEach(s => _rp.Lst.Add(s.CastWithPropertyNames<GetAgentSearchModel>()));
                        } else {
                            _errCode = (int)FinanceErrorCode.ERR_AGENT_NOT_FOUND;
                            _errMsg = FinanceErrorCode.ERR_AGENT_NOT_FOUND.ToString();
                        }
                    }

                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            Logging("GetAgentSearch", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 15.4 [BO] 獲取電話區號列表
        /// <summary>
        /// 15.4 [BO] 獲取電話區號列表
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetDialCodeListRp GetDialCodeList(GetDialCodeListRt pRt) {
            GetDialCodeListRp _rp = new GetDialCodeListRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;
            try {
                using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                    _dc.CommandTimeout = 45;
                    List<Finance_GetDialCodeListResult> _Lst = _dc.Finance_GetDialCodeList().ToList();
                    if (_Lst.Any()) {
                        _Lst.ForEach(s => _rp.Lst.Add(s.CastWithPropertyNames<GetDialCodeListModel>()));
                    }
                }
            } catch (Exception _ex) {
                _errCode = (int)FinanceErrorCode.SystemFailed;
                _errMsg = _ex.Message;
            }

            Logging("GetDialCodeList", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 15.5 [BO] 停用/啟用戶口電話號碼
        /// <summary>
        /// 15.5 [BO] 停用/啟用戶口電話號碼
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public SetAgentTelSysStatusRp SetAgentTelSysStatus(SetAgentTelSysStatusRt pRt) {
            SetAgentTelSysStatusRp _rp = new SetAgentTelSysStatusRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;
            long? _updBy = 0;

            if (string.IsNullOrEmpty(pRt.pActionCode) || string.IsNullOrEmpty(pRt.pAgentCodeIn) || string.IsNullOrEmpty(pRt.pDialCode) || string.IsNullOrEmpty(pRt.pTel) || string.IsNullOrEmpty(pRt.pSysStatus)) {
                _errCode = (int)SCMv3ErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = SCMv3ErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;

                        SymCryptography _symCrpt = new SymCryptography(SymCryptography.ServiceProviderEnum.AES);
                        _symCrpt.Salt = Lang.wSalt;

                        List<GetUserInfoByActionCodeResult> _lst = new List<GetUserInfoByActionCodeResult>();
                        _lst = _dc.GetUserInfoByActionCode(_symCrpt.Encrypt(pRt.pActionCode), ref _errCode, ref _errMsg).ToList();
                        if (_lst.Any() && _errCode == (int)FinanceErrorCode.NoError) {
                            _updBy = _lst.FirstOrDefault().UserRID;
                            _dc.FinApp_SetAgentTelSysStatus(pRt.pAgentCodeIn, pRt.pDialCode, pRt.pTel, pRt.pSysStatus, _updBy, ref _errCode, ref _errMsg);
                        }
                        //logout rocketchat
                        if (_errCode == (int)FinanceErrorCode.NoError && pRt.pSysStatus == "T") {
                            string _SFBOEndPoint = _dc.GetSysTableValue_ByItemCode("SFBO_API_URL").Select(s => s.ItemValue).FirstOrDefault();
                            AgentLogoutChatRt _rt = new AgentLogoutChatRt() {
                                CountryDialingCd = pRt.pDialCode,
                                PhoneNo = pRt.pTel,
                                AppType = "",
                            };
                            AgentLogoutChatRp _chatRp = RollsMary.Share.Utils.CallApi<AgentLogoutChatRp>(_SFBOEndPoint, "/api/mary/agent/chat/logout", _rt, 5000, Share.Utils.CallApiMethod.POST);
                            Logging("SetAgentTelSysStatus (AgentLogoutChatRp)", _now, JsonConvert.SerializeObject(_rt), JsonConvert.SerializeObject(_chatRp), _chatRp.code == 0 ? 200 : 400, 0, "", _chatRp.code, _chatRp.message);
                            if (_chatRp != null && !string.IsNullOrEmpty(_chatRp.message)) {
                                _errCode = _chatRp.code;
                                _errMsg = _chatRp.message;
                            }
                        }
                    }
                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            Logging("SetAgentTelSysStatus", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 15.6 [BO] 登出戶口電話號碼
        /// <summary>
        /// 15.6 [BO] 登出戶口電話號碼
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public LogoutAgentTelRp LogoutAgentTel(LogoutAgentTelRt pRt) {
            LogoutAgentTelRp _rp = new LogoutAgentTelRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;
            long? _updBy = 0;
            if (string.IsNullOrEmpty(pRt.pActionCode) || pRt.pRowID <= 0) {
                _errCode = (int)SCMv3ErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = SCMv3ErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;

                        SymCryptography _symCrpt = new SymCryptography(SymCryptography.ServiceProviderEnum.AES);
                        _symCrpt.Salt = Lang.wSalt;

                        List<GetUserInfoByActionCodeResult> _lst = new List<GetUserInfoByActionCodeResult>();
                        _lst = _dc.GetUserInfoByActionCode(_symCrpt.Encrypt(pRt.pActionCode), ref _errCode, ref _errMsg).ToList();
                        if (_lst.Any() && _errCode == (int)FinanceErrorCode.NoError) {
                            _updBy = _lst.FirstOrDefault().UserRID;
                            _dc.FinApp_LogoutAgentTel(pRt.pRowID, _updBy, ref _errCode, ref _errMsg);
                        }
                    }
                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            Logging("LogoutAgentTel", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 15.7 [BO]  獲取電話登入設備列表
        /// <summary>
        /// 15.7 Get Tel Login Device List [BO] 獲取電話登入設備列表
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetTelLoginDeviceListRp GetTelLoginDeviceList(GetTelLoginDeviceListRt pRt) {

            GetTelLoginDeviceListRp _rp = new GetTelLoginDeviceListRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;
            if (string.IsNullOrEmpty(pRt.pDialCode) || string.IsNullOrEmpty(pRt.pTel)) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                        pRt.pPageNum = pRt.pPageNum <= 0 ? 1 : pRt.pPageNum;
                        pRt.pPageSize = pRt.pPageSize <= 0 ? 50 : pRt.pPageSize;

                        _dc.CommandTimeout = 45;
                        List<FinApp_GetTelLoginDeviceListResult> _lst = new List<FinApp_GetTelLoginDeviceListResult>();
                        List<GetAgentTelListModel> _telList = new List<GetAgentTelListModel>();
                        _lst = _dc.FinApp_GetTelLoginDeviceList(pRt.pDialCode, pRt.pTel, pRt.pPageSize, pRt.pPageNum).ToList();
                        if (_lst != null && _lst.Any()) {
                            _lst.ForEach(s => {
                                _rp.Lst.Add(s.CastWithPropertyNames<GetTelLoginDeviceModel>());
                            });
                            _rp.TotalCount = _lst.FirstOrDefault().TotalCount.GetValueOrDefault();
                        }
                    }
                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }
            Logging("GetTelLoginDeviceList", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 15.8 [BO] 獲取戶口的電話詳情
        /// <summary>
        /// 15.8 Get Agent Tel Detail [BO] 獲取戶口的電話詳情
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetAgentTelDetailRp GetAgentTelDetail(GetAgentTelDetailRt pRt) {

            GetAgentTelDetailRp _rp = new GetAgentTelDetailRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;
            if (string.IsNullOrEmpty(pRt.pAgentCodeIn) || string.IsNullOrEmpty(pRt.pDialCode) || string.IsNullOrEmpty(pRt.pTel)) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {

                        DateTime? _crtTimestamp = null, _activateDt = null, _lastResetPwDt = null, _lastLoginDt = null;
                        _dc.CommandTimeout = 45;
                        _dc.FinApp_GetAgentTelDetail(pRt.pAgentCodeIn, pRt.pDialCode, pRt.pTel, ref _crtTimestamp, ref _activateDt, ref _lastResetPwDt, ref _lastLoginDt, ref _errCode, ref _errMsg);
                        _rp.CrtTimestamp = _crtTimestamp.GetValueOrDefault();
                        _rp.ActivateDt = _activateDt;
                        _rp.LastResetPwDt = _lastResetPwDt;
                        _rp.LastLoginDt = _lastLoginDt;
                    }
                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }
            Logging("GetAgentTelLoginDeviceList", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 15.9 [BO] 設置戶口登錄需要兩步驗證
        /// <summary>
        /// 15.9 Set Login Need Special OTP [BO] 設置戶口登錄需要兩步驗證
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public SetLoginNeedSpecialOTPRp BoSetLoginNeedSpecialOTP(SetLoginNeedSpecialOTPRt pRt) {
            SetLoginNeedSpecialOTPRp _rp = new SetLoginNeedSpecialOTPRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;
            long? _updBy = 0;

            if (string.IsNullOrEmpty(pRt.pActionCode) || string.IsNullOrEmpty(pRt.pDialCode) || string.IsNullOrEmpty(pRt.pTel) || string.IsNullOrEmpty(pRt.pNeedSpecialOTP)) {
                _errCode = (int)SCMv3ErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = SCMv3ErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else if (!(new string[] { "Y", "N" }.Contains(pRt.pNeedSpecialOTP))) {
                _errCode = (int)FinanceErrorCode.ERR_INVALID_INPUT;
                _errMsg = FinanceErrorCode.ERR_INVALID_INPUT.ToString();
            } else {
                try {
                    using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;

                        SymCryptography _symCrpt = new SymCryptography(SymCryptography.ServiceProviderEnum.AES);
                        _symCrpt.Salt = Lang.wSalt;

                        List<GetUserInfoByActionCodeResult> _userInfo = new List<GetUserInfoByActionCodeResult>();
                        _userInfo = _dc.GetUserInfoByActionCode(_symCrpt.Encrypt(pRt.pActionCode), ref _errCode, ref _errMsg).ToList();
                        if (_userInfo.Any() && _errCode == (int)FinanceErrorCode.NoError) {
                            _updBy = _userInfo.FirstOrDefault().UserRID;

                            SetLoginNeedSpecialOTPModel _list = new SetLoginNeedSpecialOTPModel() {
                                DialCode = pRt.pDialCode,
                                Tel = pRt.pTel,
                                RecordState = "U",
                                NeedSpecialOTP = pRt.pNeedSpecialOTP,
                                UpdBy = _updBy
                            };

                            BaseJsonModel _baseJsonModel = new BaseJsonModel() {
                                TestMode = 0,
                                NonceToken = "",
                                LastUpdDT = DateTime.UtcNow
                            };

                            string _baseJson = JsonConvert.SerializeObject(_baseJsonModel);
                            string _listJson = JsonConvert.SerializeObject(_list);

                            List<SetProcessFinAppsLoginInfoResult> _lst = _dc.SetProcessFinAppsLoginInfo("UPDATE_LOGIN_INFO", _baseJson, _listJson, 97, ref _errCode, ref _errMsg).ToList();

                            if (_lst != null && _lst.Any()) {
                                _rp = _lst.FirstOrDefault().CastWithPropertyNames<SetLoginNeedSpecialOTPRp>();
                            }
                        }

                    }

                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            Logging("SetLoginNeedSpecialOTP", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 15.10 [BO] 獲取戶口查數易賬戶記錄
        /// <summary>
        /// 15.10 Get Account Info Setting [BO] 獲取戶口查數易賬戶記錄
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetAccountInfoSettingRp GetAccountInfoSetting(GetAccountInfoSettingRt pRt) {

            GetAccountInfoSettingRp _rp = new GetAccountInfoSettingRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;
            if (string.IsNullOrEmpty(pRt.pAgentCodeIn)) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {

                        _dc.CommandTimeout = 45;
                        List<Finance_GetFinanceAppsAccountInfoSettingResult> _Lst = _dc.Finance_GetFinanceAppsAccountInfoSetting(pRt.pAgentCodeIn, ref _errCode, ref _errMsg).ToList();
                        if (_Lst.Any()) {
                            _Lst.ForEach(s => _rp.Lst.Add(s.CastWithPropertyNames<AccountInfoSetting>()));
                        }
                    }
                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }
            Logging("GetAccountInfoSetting", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 15.11 [BO] 設置戶口查數易賬戶記錄
        /// <summary>
        /// 15.11 Set Account Info Setting [BO] 設置戶口查數易賬戶記錄
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public SetAccountInfoSettingRp SetAccountInfoSetting(SetAccountInfoSettingRt pRt) {
            SetAccountInfoSettingRp _rp = new SetAccountInfoSettingRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;
            long? _updBy = 0;

            if (string.IsNullOrEmpty(pRt.pActionCode) || string.IsNullOrEmpty(pRt.pAgentCodeIn)) {
                _errCode = (int)SCMv3ErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = SCMv3ErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;

                        SymCryptography _symCrpt = new SymCryptography(SymCryptography.ServiceProviderEnum.AES);
                        _symCrpt.Salt = Lang.wSalt;

                        List<GetUserInfoByActionCodeResult> _userInfo = new List<GetUserInfoByActionCodeResult>();
                        _userInfo = _dc.GetUserInfoByActionCode(_symCrpt.Encrypt(pRt.pActionCode), ref _errCode, ref _errMsg).ToList();
                        if (_userInfo.Any() && _errCode == (int)FinanceErrorCode.NoError) {
                            _updBy = _userInfo.FirstOrDefault().UserRID;
                            _dc.Finance_SetFinanceAppsAccountInfoSetting(pRt.pAgentCodeIn, JsonConvert.SerializeObject(pRt.pActionTypes), _updBy, ref _errCode, ref _errMsg);
                        }

                    }

                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            Logging("SetAccountInfoSetting", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 15.12 [BO] 獲取戶口電話鎖定狀態
        /// <summary>
        /// 15.12 Get Agent Tel Lock Status [BO] 獲取戶口電話鎖定狀態
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetAgentTelLockStatusRp GetAgentTelLockStatus(GetAgentTelLockStatusRt pRt) {
            GetAgentTelLockStatusRp _rp = new GetAgentTelLockStatusRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;
            long? _updBy = 0;

            if (string.IsNullOrEmpty(pRt.pAgentCodeIn) || string.IsNullOrEmpty(pRt.pDialCode) || string.IsNullOrEmpty(pRt.pTel))  // TOCONFIRM: need pass all??
            {
                _errCode = (int)SCMv3ErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = SCMv3ErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;

                        List<FinApp_GetAgentTelLockResult> _Lst = _dc.FinApp_GetAgentTelLock(pRt.pAgentCodeIn, pRt.pDialCode, pRt.pTel).ToList();
                        if (_Lst.Any()) {
                            _Lst.ForEach(s => _rp.Lst.Add(s.CastWithPropertyNames<LockStatusModel>()));
                        }
                    }
                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            Logging("GetAgentTelLockStatus", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 15.13 [BO] 帳房員工資料
        /// <summary>
        /// 15.13 Get Cage Details [BO] 帳房員工資料
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetCageDetailsRp GetCageDetails(GetCageDetailsRt pRt) {
            GetCageDetailsRp _rp = new GetCageDetailsRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (string.IsNullOrEmpty(pRt.pUsrId)) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;
                        List<Finance_GetUsrByUsrIdResult> _lst = new List<Finance_GetUsrByUsrIdResult>();
                        _lst = _dc.Finance_GetUsrByUsrId(pRt.pUsrId, ref _errCode, ref _errMsg).ToList();

                        if (_lst != null && _lst.Any() && _errCode == (int)FinanceErrorCode.NoError) {
                            _rp = _lst.FirstOrDefault().CastWithPropertyNames<GetCageDetailsRp>();
                        }
                    }

                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            Logging("GetCageDetails", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }

        #endregion

        #region 15.14 [BO] 帳房登入
        /// <summary>
        /// 15.14 Cage Login [BO] 帳房登入
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public CageLoginRp CageLogin(CageLoginRt pRt) {
            CageLoginRp _rp = new CageLoginRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (string.IsNullOrEmpty(pRt.LoginID) || string.IsNullOrEmpty(pRt.LoginPW)) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;

                        List<Finance_ActionCageLoginResult> _lst = new List<Finance_ActionCageLoginResult>();
                        Finance_ActionCageLoginResult _data = new Finance_ActionCageLoginResult();
                        Hash _hash = new Hash(Hash.ServiceProviderEnum.SHA1);
                        _hash.Salt = Lang.wSalt;
                        _lst = _dc.Finance_ActionCageLogin(pRt.LoginID, _hash.Encrypt(pRt.LoginPW), ref _errCode, ref _errMsg).ToList();

                        if (_lst != null && _lst.Any() && _errCode == 0) {
                            _rp = _lst.FirstOrDefault().CastWithPropertyNames<CageLoginRp>();
                        }
                    }
                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            Logging("CageLogin", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 15.15 [BO] 電話操作 - 解鎖
        /// <summary>
        /// 15.15 Unlock Agent Tel [BO] 電話操作 - 解鎖
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public UnlockAgentTelRp UnlockAgentTel(UnlockAgentTelRt pRt) {
            UnlockAgentTelRp _rp = new UnlockAgentTelRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;
            long? _updBy = 0;

            if (string.IsNullOrEmpty(pRt.pActionCode) || string.IsNullOrEmpty(pRt.pAgentCodeIn) || string.IsNullOrEmpty(pRt.pDialCode) || string.IsNullOrEmpty(pRt.pTel) || (pRt.pAppType != "MACAU" && pRt.pAppType != "INTERNATIONAL")) {
                _errCode = (int)SCMv3ErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = SCMv3ErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;

                        SymCryptography _symCrpt = new SymCryptography(SymCryptography.ServiceProviderEnum.AES);
                        _symCrpt.Salt = Lang.wSalt;

                        List<GetUserInfoByActionCodeResult> _lst = new List<GetUserInfoByActionCodeResult>();
                        _lst = _dc.GetUserInfoByActionCode(_symCrpt.Encrypt(pRt.pActionCode), ref _errCode, ref _errMsg).ToList();
                        if (_lst.Any() && _errCode == (int)FinanceErrorCode.NoError) {
                            _updBy = _lst.FirstOrDefault().UserRID;
                            _dc.FinApp_UnlockAgentTel(pRt.pAgentCodeIn, pRt.pDialCode, pRt.pTel, pRt.pProcessID, _updBy, pRt.pAppType, ref _errCode, ref _errMsg);
                        }
                    }
                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            Logging("UnlockAgentTel", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 15.16 [BO] 電話操作 - 臨時驗證碼
        /// <summary>
        /// 15.16 Temp One Time Password [BO] 電話操作 - 臨時驗證碼
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public TempOneTimePasswordRp TempOneTimePassword(TempOneTimePasswordRt pRt) {
            TempOneTimePasswordRp _rp = new TempOneTimePasswordRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;
            long? _updBy = 0;

            if (string.IsNullOrEmpty(pRt.pActionCode) || pRt.pRequestId <= 0 || (pRt.pAppType != "MACAU" && pRt.pAppType != "INTERNATIONAL")) {
                _errCode = (int)SCMv3ErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = SCMv3ErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;

                        SymCryptography _symCrpt = new SymCryptography(SymCryptography.ServiceProviderEnum.AES);
                        _symCrpt.Salt = Lang.wSalt;

                        List<GetUserInfoByActionCodeResult> _lst = new List<GetUserInfoByActionCodeResult>();
                        _lst = _dc.GetUserInfoByActionCode(_symCrpt.Encrypt(pRt.pActionCode), ref _errCode, ref _errMsg).ToList();
                        if (_lst.Any() && _errCode == (int)FinanceErrorCode.NoError) {
                            _updBy = _lst.FirstOrDefault().UserRID;
                            _dc.Finance_TempOneTimePassword(pRt.pRequestId, _updBy, pRt.pAppType, ref _errCode, ref _errMsg);
                        }
                    }
                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            Logging("TempOneTimePassword", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 15.17 [BO] 獲取戶口的電話列表 - 授權身份列表
        /// <summary>
        /// 15.17 Get Agent Type List [BO] 獲取戶口的電話列表 - 授權身份列表
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetAgentTypeListRp GetAgentTypeList(GetAgentTypeListRt pRt) {

            GetAgentTypeListRp _rp = new GetAgentTypeListRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;
            try {
                using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                    _dc.CommandTimeout = 45;

                    List<FinApp_GetAgentTypeListResult> _lst = _dc.FinApp_GetAgentTypeList().ToList();
                    if (_lst.Any()) {
                        _rp = _lst.FirstOrDefault().CastWithPropertyNames<GetAgentTypeListRp>();
                        _lst.ForEach(s => {
                            _rp.Lst.Add(s.CastWithPropertyNames<AgentTypeListModel>());
                        });
                    }
                }
            } catch (Exception _ex) {
                _errCode = (int)FinanceErrorCode.SystemFailed;
                _errMsg = _ex.Message;
            }

            Logging("GetAgentTypeList", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 15.18 [BO] 帳房登入密碼加密版
        /// <summary>
        /// 15.18 Cage Login with encrypted password [BO] 帳房登入密碼加密版
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public CageLoginRp CageLoginEncrypted(CageLoginRt pRt) {
            CageLoginRp _rp = new CageLoginRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (string.IsNullOrEmpty(pRt.LoginID) || string.IsNullOrEmpty(pRt.LoginPW)) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;

                        List<Finance_ActionCageLoginResult> _lst = _dc.Finance_ActionCageLogin(pRt.LoginID, pRt.LoginPW, ref _errCode, ref _errMsg).ToList();

                        if (_lst != null && _lst.Any() && _errCode == 0) {
                            _rp = _lst.FirstOrDefault().CastWithPropertyNames<CageLoginRp>();
                        }
                    }
                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            Logging("CageLoginEncrypted", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 17.1 下線管理-下線貸款
        /// <summary>
        /// 17.1 Get Sub Agent Marker 下線管理-下線貸款
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetSubAgentMarkerDetailRp GetSubAgentMarkerDetail(GetSubAgentMarkerDetailRt pRt) {
            GetSubAgentMarkerDetailRp _rp = new GetSubAgentMarkerDetailRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (string.IsNullOrEmpty(pRt.pAgentCodeIn) || string.IsNullOrEmpty(pRt.pCurrCode) || string.IsNullOrEmpty(pRt.pIncludeDown) || (pRt.pBaseAppType != "MACAU" && pRt.pBaseAppType != "INTERNATIONAL")) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 180;

                        List<Finance_GetSubAgentMarkerDetailResult> _lst = _dc.Finance_GetSubAgentMarkerDetail(pRt.pAgentCodeIn, pRt.pCurrCode, pRt.pIncludeDown, pRt.pBaseAppType).ToList();

                        if (_lst != null && _lst.Any() && _lst.FirstOrDefault() != null) {
                            _rp.TotalIouAmount = _lst.Select(s => s.TotalIouAmount).FirstOrDefault();

                            List<string> _markerTypeLst = _lst.Select(s => s.MarkerType).Distinct().ToList();
                            foreach (string _markerType in _markerTypeLst) {
                                SubAgentMarkerDetailDataLstModel _data = new SubAgentMarkerDetailDataLstModel();
                                _data.MarkerType = _markerType;
                                _data.MarkerTypeTotalIouAmt = _lst.Where(s => s.MarkerType == _markerType).Select(p => p.MarkerTypeTotalIouAmt).FirstOrDefault();
                                _data.MarkerTypeTotalPenalty = _lst.Where(s => s.MarkerType == _markerType).Select(p => p.MarkerTypeTotalPenalty).FirstOrDefault();
                                _lst.Where(s => s.MarkerType == _markerType).ToList().ForEach(s => _data.DetailLst.Add(s.CastWithPropertyNames<SubAgentMarkerDetailDetailLstModel>()));

                                _rp.DataLst.Add(_data);
                            }
                        }
                    }
                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            Logging("GetSubAgentMarkerDetail", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region  17.2 下線管理-下線轉碼
        /// <summary>
        /// 17.2 Get Sub Agent Rolling 下線管理-下線轉碼
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetSubAgentRollingDetailRp GetSubAgentRollingDetail(GetSubAgentRollingDetailRt pRt) {
            GetSubAgentRollingDetailRp _rp = new GetSubAgentRollingDetailRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (string.IsNullOrEmpty(pRt.pAgentCodeIn) || string.IsNullOrEmpty(pRt.pType) || string.IsNullOrEmpty(pRt.pIncludeDown) || string.IsNullOrEmpty(pRt.pCurrCode) || (pRt.pBaseAppType != "MACAU" && pRt.pBaseAppType != "INTERNATIONAL")) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 350;

                        List<Finance_GetSubAgentRollingDetailResult> _lst = _dc.Finance_GetSubAgentRollingDetail(pRt.pAgentCodeIn, pRt.pCurrCode, pRt.pType, pRt.pIncludeDown, pRt.pBaseAppType).ToList();

                        if (_lst != null && _lst.Any() && _lst.FirstOrDefault() != null) {
                            _rp.TotalRolling = _lst.Select(s => s.TotalRolling).FirstOrDefault();
                            _rp.DataLst = new List<SubAgentRollingDetailModel>();
                            _lst.ForEach(s =>
                               _rp.DataLst.Add(new SubAgentRollingDetailModel() {
                                   Type = s.Type,
                                   AgentCodeIn = s.AgentCodeIn,
                                   AgentCode_Display = s.AgentCode_Display,
                                   AgentCName = s.AgentCName,
                                   CheckInDateTime = s.CheckInDateTime,
                                   CheckOutDateTime = s.CheckOutDateTime,
                                   CurrCode = s.CurrCode,
                                   Rolling = s.Rolling,
                                   WinLoss = s.WinLoss,
                                   CustCName = s.CustCName
                               })
                            );
                        }
                    }
                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            Logging("GetSubAgentRollingDetail", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region  17.3 下線管理-下線收益/共通積分/永利積分
        /// <summary>
        /// 17.3 Get Sub Agent Commission 下線管理-下線收益/共通積分/永利積分
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetSubAgentCommissionRp GetSubAgentCommission(GetSubAgentCommissionRt pRt) {
            GetSubAgentCommissionRp _rp = new GetSubAgentCommissionRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (string.IsNullOrEmpty(pRt.pAgentCodeIn) || (pRt.pBaseAppType != "MACAU" && pRt.pBaseAppType != "INTERNATIONAL")) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (FinanceDataContext _dc = new FinanceDataContext(__csMary)) {
                        _dc.CommandTimeout = 180;

                        List<SubAgentCommissionDtlModel> _list = new List<SubAgentCommissionDtlModel>();
                        List<Finance_GetSubAgentInfoByTypeDtlResult> _resultLst = _dc.Finance_GetSubAgentInfoByTypeDtl(pRt.pAgentCodeIn, pRt.pDnAgentCodeIn, pRt.pYearmth, pRt.pCompNo, pRt.pSelectType, pRt.pCurrCode, pRt.pLocationGrp, pRt.pBaseAppType).ToList();

                        if (_resultLst != null && _resultLst.Any()) {
                            _rp.wTotDrinkShare = _resultLst.FirstOrDefault().wTotDrinkShare;
                            _rp.wTotDrinkNonShare = _resultLst.FirstOrDefault().wTotDrinkNonShare;

                            foreach (Finance_GetSubAgentInfoByTypeDtlResult _m in _resultLst.ToList()) {
                                _list.Add(new SubAgentCommissionDtlModel() {
                                    agent_name = _m.wAgentCName,
                                    agent_code = _m.wAgentCode,
                                    agent_code_display = _m.wAgentCode_Display,
                                    agent_codein = _m.wAgentCodeIn,
                                    company_no = _m.wCompNo ?? 0,
                                    company_name = _m.wCompCName,
                                    currency_code = _m.wCurrCode,
                                    rolling_amount = (_m.wRolling) ?? 0,
                                    commission_amount = _m.wComm ?? 0,
                                    drink_share = _m.wDrinkShare ?? 0,
                                    drink_wynn = _m.wDrinkNonShare ?? 0
                                });
                            }
                        }

                        _rp.Lst = _list;
                    }
                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            Logging("GetSubAgentCommission", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region  17.4 下線管理-管理列表 [依類型]
        /// <summary>
        /// 17.4 Get Sub Agent Latest List 下線管理-下線管理列表 [依類型]
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetSubAgentLatestListRp GetSubAgentLatestList(GetSubAgentLatestListRt pRt) {
            GetSubAgentLatestListRp _rp = new GetSubAgentLatestListRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (string.IsNullOrEmpty(pRt.pAgentCodeIn) || string.IsNullOrEmpty(pRt.pShowType) || (pRt.pBaseAppType != "MACAU" && pRt.pBaseAppType != "INTERNATIONAL")) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (FinanceDataContext _dc = new FinanceDataContext(__csMary)) {
                        _dc.CommandTimeout = 180;

                        _rp.wAgentCodeIn_up = pRt.pAgentCodeIn;

                        GetAgentByCodeInResult _agent = _dc.GetAgentByCodeIn(pRt.pAgentCodeIn, pRt.pBaseAppType)?.FirstOrDefault();
                        if (_agent != null) {
                            _rp.wAgentCode_up = _agent.wAgentCode;
                            _rp.wAgentCName_up = _agent.wCName;
                            _rp.wAgentCode_Display_up = _agent.wAgentCode_Display;
                        }

                        List<Finance_GetSubAgentLatestListResult> _resultLst = _dc.Finance_GetSubAgentLatestList(pRt.pAgentCodeIn, pRt.pCurrCode, pRt.pShowType, "", pRt.pAgentCName, pRt.pType, pRt.pBaseAppType).ToList();

                        if (_resultLst != null && _resultLst.Any()) {
                            Finance_GetSubAgentLatestListResult _agent_up = _resultLst.FirstOrDefault();
                            _rp.wAgentCodeIn_up = _agent_up.wAgentCodeIn_up;
                            _rp.wAgentCode_up = _agent_up.wAgentCode_up;
                            _rp.wAgentCName_up = _agent_up.wAgentCName_up;
                            _rp.wAgentLevel_up = _agent_up.wAgentLevel_up;

                            _resultLst.ForEach(s => _rp.Lst.Add(s.CastWithPropertyNames<SubAgentLatestListModel>()));
                        }


                    }
                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            Logging("GetSubAgentLatestList", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region  17.5 下線管理-下線戶口資料
        /// <summary>
        /// 17.5 Get Sub Agent Info 下線管理-下線戶口資料
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetSubAgentInfoRp GetSubAgentInfo(GetSubAgentInfoRt pRt) {
            GetSubAgentInfoRp _rp = new GetSubAgentInfoRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (string.IsNullOrEmpty(pRt.pAgentCodeIn) || (pRt.pBaseAppType != "MACAU" && pRt.pBaseAppType != "INTERNATIONAL")) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (FinanceDataContext _dc = new FinanceDataContext(__csMary)) {
                        _dc.CommandTimeout = 180;

                        Finance_GetAgentInfoResult _result = _dc.Finance_GetAgentInfo(pRt.pAgentCodeIn, pRt.pBaseAppType)?.FirstOrDefault();

                        if (_result != null) {
                            _rp.wAgentCode = _result.wAgentCode ?? string.Empty;
                            _rp.wAgentCode_Display = _result?.wAgentCode_Display ?? string.Empty;
                            _rp.wAgentCodeIn = _result?.wAgentCodeIn ?? string.Empty;
                            _rp.wCName = _result.wCName ?? string.Empty;
                            _rp.wNationalityCode = _result.wNationalityCode ?? string.Empty;
                            _rp.wNationality = _result.wNationality ?? string.Empty;
                            _rp.wSex = _result.wSex != null ? _result.wSex.ToString() : "";
                            _rp.wAccountTypeCode = _result.wAccountTypeCode ?? string.Empty;
                            _rp.wAccountType = _result.wAccountType ?? string.Empty;
                            _rp.wCreateDate = _result.wCreateDate;
                            _rp.wTel = _result.wTel ?? string.Empty;
                            _rp.wTelSMS = _result.wTelSMS ?? string.Empty;
                            _rp.wTelSMSRoll = _result.wTelSMS_Roll ?? string.Empty;
                            _rp.wIDNo = _result.wIDNo ?? string.Empty;
                        }

                    }
                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            Logging("GetSubAgentInfo", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region  17.6 下線管理-下線戶口資料-批額資料
        /// <summary>
        /// 17.6 Get Sub Agent Credit 下線管理-下線戶口資料-批額資料
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetSubAgentCreditRp GetSubAgentCredit(GetSubAgentCreditRt pRt) {
            GetSubAgentCreditRp _rp = new GetSubAgentCreditRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (string.IsNullOrEmpty(pRt.pAgentCodeIn) || (pRt.pBaseAppType != "MACAU" && pRt.pBaseAppType != "INTERNATIONAL")) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (FinanceDataContext _dc = new FinanceDataContext(__csMary)) {
                        _dc.CommandTimeout = 180;

                        List<Finance_GetSubAgentCreditResult> _resultLst = _dc.Finance_GetSubAgentCredit(pRt.pAgentCodeIn, pRt.pCurrCode, "", pRt.pBaseAppType).ToList();

                        List<SubAgentCreditModel> _list = new List<SubAgentCreditModel>();
                        if (_resultLst != null && _resultLst.Any()) {
                            foreach (Finance_GetSubAgentCreditResult _m in _resultLst) {
                                _list.Add(new SubAgentCreditModel() {
                                    wAgentCode = _m.wAgentCode ?? string.Empty,
                                    wAgentCode_Display = _m.wAgentCode_Display ?? string.Empty,
                                    wAgentCodeIn = _m.wAgentCodeIn ?? string.Empty,
                                    wAgentCName = _m.wAgentCName ?? string.Empty,
                                    currency_code = _m.wCurrCode,
                                    credit = _m.wCredit ?? 0,
                                    credit_operate = _m.wCredit_Y.GetValueOrDefault(),
                                    credit_foreign = _m.wCredit_F.GetValueOrDefault(),
                                    credit_capital = _m.wCapital ?? 0,
                                    month_interest = _m.wMthInterest.GetValueOrDefault(),
                                    marker = _m.wIOU.GetValueOrDefault(),
                                    credit_balace = ((_m.wCredit ?? 0) + _m.wCredit_F + _m.wCredit_Y + (_m.wCapital ?? 0) + _m.wMthInterest - _m.wIOU).GetValueOrDefault()
                                });
                            }
                        }
                        _rp.Lst = _list;
                    }
                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            Logging("GetSubAgentCredit", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region  17.7 下線管理–下線戶口資料–最近3個月轉碼
        /// <summary>
        /// 17.7 Get Sub Agent Rolling By Months 下線管理–下線戶口資料–最近3個月轉碼
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetSubAgentRollingByMonthsRp GetSubAgentRollingByMonths(GetSubAgentRollingByMonthsRt pRt) {
            GetSubAgentRollingByMonthsRp _rp = new GetSubAgentRollingByMonthsRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (string.IsNullOrEmpty(pRt.pAgentCodeIn) || (pRt.pBaseAppType != "MACAU" && pRt.pBaseAppType != "INTERNATIONAL")) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (FinanceDataContext _dc = new FinanceDataContext(__csMary)) {
                        _dc.CommandTimeout = 180;

                        if (pRt.pShowMth == 0) {
                            pRt.pShowMth = 3;
                        }

                        List<Finance_GetAgentRollingByMonthsResult> _resultLst = _dc.Finance_GetAgentRollingByMonths(pRt.pAgentCodeIn, pRt.pShowMth, pRt.pType, pRt.pBaseAppType).ToList();

                        List<AgentRollingByMonthsModel> _list = new List<AgentRollingByMonthsModel>();
                        if (_resultLst != null && _resultLst.Any()) {
                            _resultLst.ForEach(s => _rp.Lst.Add(s.CastWithPropertyNames<AgentRollingByMonthsModel>()));
                        }

                    }
                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            Logging("GetSubAgentRollingByMonths", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region  17.8 下線管理-下線列表
        /// <summary>
        /// 17.8 Get Sub Agent Level Info 下線管理-下線列表
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetSubAgentLevelInfoRp GetSubAgentLevelInfo(GetSubAgentLevelInfoRt pRt) {
            GetSubAgentLevelInfoRp _rp = new GetSubAgentLevelInfoRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (string.IsNullOrEmpty(pRt.pAgentCodeIn) || (pRt.pBaseAppType != "MACAU" && pRt.pBaseAppType != "INTERNATIONAL")) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (FinanceDataContext _dc = new FinanceDataContext(__csMary)) {
                        _dc.CommandTimeout = 180;

                        List<GetAgentByCodeInResult> _agentInfo = _dc.GetAgentByCodeIn(pRt.pAgentCodeIn, pRt.pBaseAppType).ToList();
                        if (_agentInfo != null && _agentInfo.Any()) {
                            List<Finance_GetSubAgentLevelInfoResult> _resultLst = _dc.Finance_GetSubAgentLevelInfo(pRt.pAgentCodeIn, 0, 200, pRt.pBaseAppType).ToList();
                            if (_resultLst != null || _resultLst.Any()) {

                                Finance_GetSubAgentLevelInfoResult _hdr = _resultLst.Where(q => q.wLevel == 0)?.FirstOrDefault();
                                _rp.wAgentCode = _hdr.wAgentCode;
                                _rp.wAgentCode_Display = _hdr.wAgentCode_Display;
                                _rp.wAgentCodeIn = _hdr.wAgentCodeIn;
                                _rp.wAgentCName = _hdr.wAgentCName;
                                _rp.wAgentLevel = _hdr.wAgentLevel ?? 0;
                                _rp.wLevel = _hdr.wLevel ?? 0;
                                _rp.wDirectDownLine = _hdr.wDirectDownLine ?? 0;
                                _rp.wTotalDownLine = _hdr.wTotalDownLine ?? 0;

                                List<SubAgentLevelInfoModel> _list = new List<SubAgentLevelInfoModel>();
                                foreach (Finance_GetSubAgentLevelInfoResult _m in _resultLst.Where(q => q.wLevel > 0)) {
                                    _list.Add(new SubAgentLevelInfoModel() {
                                        wAgentCode_Up = _m.wAgentCode_Up,
                                        wAgentCode_Display_Up = _m.wAgentCode_Display_Up,
                                        wAgentCodeIn_Up = _m.wAgentCodeIn_Up,
                                        wAgentCName_Up = _m.wAgentCName_Up,
                                        wAgentLevel_Up = _m.wAgentLevel_Up ?? 0,
                                        wAgentCode = _m.wAgentCode,
                                        wAgentCodeIn = _m.wAgentCodeIn,
                                        wAgentCName = _m.wAgentCName,
                                        wAgentLevel = _m.wAgentLevel ?? 0,
                                        wLevel = _m.wLevel ?? 0,
                                        wDirectDownLine = _m.wDirectDownLine ?? 0,
                                        wTotalDownLine = _m.wTotalDownLine ?? 0,
                                        wCreateDate = _m.wCreateDate
                                    });
                                }

                                _rp.Lst = _list;
                            }

                        }
                    }
                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            Logging("GetSubAgentLevelInfo", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region  17.9 下線管理-下線收益(詳情)
        /// <summary>
        /// 17.9 Get Sub Agent Comm Detail 下線管理-下線收益(詳情)
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetSubAgentCommDetailRp GetSubAgentCommDetail(GetSubAgentCommDetailRt pRt) {
            GetSubAgentCommDetailRp _rp = new GetSubAgentCommDetailRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (string.IsNullOrEmpty(pRt.pAgentCodeIn) || string.IsNullOrEmpty(pRt.pCurrCode) || string.IsNullOrEmpty(pRt.pIncludeDown) || (pRt.pBaseAppType != "MACAU" && pRt.pBaseAppType != "INTERNATIONAL")) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;

                        List<Finance_GetSubAgentCommDetailResult> _lst = _dc.Finance_GetSubAgentCommDetail(pRt.pAgentCodeIn, pRt.pCurrCode, pRt.pIncludeDown, pRt.pBaseAppType).ToList();

                        if (_lst != null && _lst.Any()) {
                            _rp.TotalComm = _lst.Select(s => s.TotalComm).FirstOrDefault();
                            _rp.DataLst = new List<SubAgentCommDetailModel>();
                            _lst.ForEach(s =>
                                _rp.DataLst.Add(new SubAgentCommDetailModel() {
                                    AgentCodeIn = s.AgentCodeIn,
                                    AgentCode_Display = s.AgentCode_Display,
                                    AgentCName = s.AgentCName,
                                    RollingCurMth = s.RollingCurMth,
                                    CommCurMth = s.CommCurMth,
                                    CompNo = s.CompNo,
                                    CompCName = s.CompCName
                                })
                            );
                        }
                    }
                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            Logging("GetSubAgentCommDetail", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 17.10 下線管理-總批額
        /// <summary>
        /// 17.10 Get Sub Agent Credit Total 下線管理-總批額
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetSubAgentCreditTotalRp GetSubAgentCreditTotal(GetSubAgentCreditTotalRt pRt) {
            GetSubAgentCreditTotalRp _rp = new GetSubAgentCreditTotalRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (string.IsNullOrEmpty(pRt.pAgentCodeIn) || (pRt.pBaseAppType != "MACAU" && pRt.pBaseAppType != "INTERNATIONAL")) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;

                        List<Finance_GetSubAgentCreditTotalResult> _lst = _dc.Finance_GetSubAgentCreditTotal(pRt.pAgentCodeIn, pRt.pBaseAppType).ToList();

                        if (_lst != null && _lst.Any()) {
                            _lst.ForEach(s => _rp.Lst.Add(s.CastWithPropertyNames<AgentCreditTotalModel>()));
                        }
                    }
                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            Logging("GetSubAgentCreditTotal", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 17.11 下線管理-下線最新記錄
        /// <summary>
        /// 17.11 Get Sub Agent Latest Records 下線管理-下線最新記錄
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetSubAgentLatestRecordsRp GetSubAgentLatestRecords(GetSubAgentLatestRecordsRt pRt) {
            GetSubAgentLatestRecordsRp _rp = new GetSubAgentLatestRecordsRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (string.IsNullOrEmpty(pRt.pAgentCodeIn) || (pRt.pBaseAppType != "MACAU" && pRt.pBaseAppType != "INTERNATIONAL")) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;
                        List<Finance_GetSubAgentLatestRecordsResult> _lst = _dc.Finance_GetSubAgentLatestRecords(pRt.pAgentCodeIn, pRt.pBaseAppType).ToList();
                        if (_lst != null && _lst.Any()) {
                            _rp.Lst = _lst.Select(s => s.CastWithPropertyNames<SubAgentLatestRecordsModel>()).ToList();
                        }
                    }
                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            Logging("GetSubAgentLatestRecords", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 17.12 下線管理-下線貸款/下線轉碼/下線收益(詳情)
        /// <summary>
        /// 17.12 Get Sub Agent Info Dtl By Type 下線管理-下線貸款/下線轉碼/下線收益(詳情)
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetSubAgentInfoDtlByTypeRp GetSubAgentInfoDtlByType(GetSubAgentInfoDtlByTypeRt pRt) {
            GetSubAgentInfoDtlByTypeRp _rp = new GetSubAgentInfoDtlByTypeRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (string.IsNullOrEmpty(pRt.pAgentCodeIn) || (pRt.pBaseAppType != "MACAU" && pRt.pBaseAppType != "INTERNATIONAL")) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;

                        List<Finance_GetSubAgentInfoDtlByTypeResult> _lst = _dc.Finance_GetSubAgentInfoDtlByType(pRt.pAgentCodeIn, pRt.pShowType, pRt.pCurrCode, pRt.pBaseAppType).ToList();

                        if (_lst != null && _lst.Any()) {
                            Finance_GetSubAgentInfoDtlByTypeResult _healder = _lst.Where(s => s.AgentCodeIn == pRt.pAgentCodeIn).FirstOrDefault();
                            if (_healder != null) {
                                _rp.AgentCodeIn = _healder.AgentCodeIn;
                                _rp.AgentCode_Display = _healder.AgentCode_Display;
                                _rp.AgentCName = _healder.AgentCName;
                                _rp.TotalAmount = _healder.TotalAmount;
                                _rp.SelfAmount = _healder.SelfAmount;
                                _rp.SubDirectDownCount = _healder.SubDirectDownCount;
                                _rp.SubAmount = _healder.SubAmount;
                                _rp.AmountAPlay = _healder.AmountAPlay;
                                _rp.AmountBPlay = _healder.AmountBPlay;
                            }
                            _lst.Where(s => s.AgentCodeIn != pRt.pAgentCodeIn).ToList().ForEach(s => _rp.Lst.Add(s.CastWithPropertyNames<SubAgentInfoDtlByTypeModel>()));
                        }
                    }
                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            Logging("GetSubAgentInfoDtlByType", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 17.13 下線管理-下線貸款/下線轉碼/下線收益(總數)
        /// <summary>
        /// 17.13 Get Sub Agent Info By Type 下線管理-下線貸款/下線轉碼/下線收益(總數)
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetSubAgentInfoByTypeRp GetSubAgentInfoByType(GetSubAgentInfoByTypeRt pRt) {
            GetSubAgentInfoByTypeRp _rp = new GetSubAgentInfoByTypeRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (string.IsNullOrEmpty(pRt.pAgentCodeIn) || (pRt.pBaseAppType != "MACAU" && pRt.pBaseAppType != "INTERNATIONAL")) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;

                        List<Finance_GetSubAgentInfoByTypeResult> _lst = _dc.Finance_GetSubAgentInfoByType(pRt.pAgentCodeIn, pRt.pShowType, pRt.pBaseAppType).ToList();

                        if (_lst != null && _lst.Any()) {
                            _rp.AmountHKD = _lst.Select(s => s.AmountHKD).FirstOrDefault();

                            List<string> _currCodeLst = _lst.Select(s => s.CurrCode).Distinct().ToList();
                            foreach (string _currCode in _currCodeLst) {
                                SubAgentInfoByTypeDataListModel _data = new SubAgentInfoByTypeDataListModel();
                                _data.CurrCode = _currCode ?? string.Empty;
                                _data.Amount = _lst.Where(s => s.CurrCode == _currCode).Select(p => p.Amount).FirstOrDefault();
                                _lst.Where(s => s.CurrCode == _currCode).ToList().ForEach(s => _data.DetailLst.Add(s.CastWithPropertyNames<SubAgentInfoByTypeDetailListModel>()));

                                _rp.DataLst.Add(_data);
                            }
                        }
                    }
                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            Logging("GetSubAgentInfoByType", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 17.14 下線管理-概覽
        /// <summary>
        /// 17.14 Get Sub Agent Summary 下線管理-概覽
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetSubAgentSummaryRp GetSubAgentSummary(GetSubAgentSummaryRt pRt) {
            GetSubAgentSummaryRp _rp = new GetSubAgentSummaryRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (string.IsNullOrEmpty(pRt.pAgentCodeIn) || (pRt.pBaseAppType != "MACAU" && pRt.pBaseAppType != "INTERNATIONAL")) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;
                        Finance_GetSubAgentSummaryResult _result = _dc.Finance_GetSubAgentSummary(pRt.pAgentCodeIn, pRt.pBaseAppType).FirstOrDefault();
                        if (_result != null) {
                            _rp = _result.CastWithPropertyNames<GetSubAgentSummaryRp>();
                        }
                    }
                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            Logging("GetSubAgentSummary", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 18.1 意見箱-提交意見
        /// <summary>
        /// 18.1 Add App Opinion 意見箱-提交意見
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public AddAppOpinionRp AddAppOpinion(AddAppOpinionRt pRt) {
            AddAppOpinionRp _rp = new AddAppOpinionRp();
            DateTime _now = DateTime.UtcNow;
            string _dialCd = "";
            string _tel = "";
            int _curDateTimeSecond = (Int32)(DateTime.UtcNow.Subtract(new DateTime(1970, 1, 1))).TotalSeconds;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (string.IsNullOrEmpty(pRt.pTitle) || string.IsNullOrEmpty(pRt.pContent) || string.IsNullOrEmpty(pRt.pAgentCodeIn) || pRt.isSendEmail == null || string.IsNullOrEmpty(pRt.pBaseAppsId)) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;

                        List<FinApp_GetLoginTelAgentListResult> _getLoginTelAgentlst = _dc.FinApp_GetLoginTelAgentList(pRt.pBaseDialCode, pRt.pBaseTel).ToList();
                        if (_getLoginTelAgentlst.Exists(agent => agent.AgentCodeIn == pRt.pAgentCodeIn)) {
                            //Call API Add Agent App Opinion
                            string _SFBOEndPoint = _dc.GetSysTableValue_ByItemCode("SFBO_API_URL").Select(s => s.ItemValue).FirstOrDefault();

                            var _rt = new AgentAddAppOpinionRt() {
                                title = pRt.pTitle,
                                content = pRt.pContent,
                                agentExternalId = pRt.pAgentCodeIn,
                                agentGroupName = pRt.pAgentCode,
                                agentLogin = pRt.pAgentCode_Old,
                                agentName = pRt.pCName,
                                agentTypeCd = pRt.pAccountType,
                                agentAuthIdentity = pRt.pAuthIdentity,
                                countryDialingCd = pRt.pBaseDialCode,
                                phoneNo = pRt.pBaseTel,
                                isSendEmail = pRt.isSendEmail,
                                appsId = pRt.pBaseAppsId,
                            };
                            var __rp = new AgentAddAppOpinionRp();
                            __rp = RollsMary.Share.Utils.CallApi<AgentAddAppOpinionRp>(_SFBOEndPoint, "/api/mary/agent/opinion", _rt, 5000, Share.Utils.CallApiMethod.POST);
                            Logging("AddAppOpinion (AgentAddAppOpinion)", _now, JsonConvert.SerializeObject(_rt), JsonConvert.SerializeObject(__rp), __rp.code == 0 ? 200 : 400, 0, "", __rp.code, __rp.message);
                            if (__rp != null && !string.IsNullOrEmpty(__rp.message)) {
                                _errCode = __rp.code;
                                _errMsg = __rp.message;
                            };
                        } else {
                            _errCode = (int)FinanceErrorCode.ERR_AGENT_NOT_FOUND;
                            _errMsg = FinanceErrorCode.ERR_AGENT_NOT_FOUND.ToString();
                        }
                    }
                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            Logging("AddAppOpinion", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 19.1 廣告-獲取首頁廣告
        /// <summary>
        /// 19.1 Get Agent Post 廣告-獲取首頁廣告
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetPostRp GetPost(GetPostRt pRt, string token) {
            GetPostRp _rp = new GetPostRp();
            DateTime _now = DateTime.UtcNow;
            string _dialCd = "";
            string _tel = "";
            int _curDateTimeSecond = (Int32)(DateTime.UtcNow.Subtract(new DateTime(1970, 1, 1))).TotalSeconds;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (string.IsNullOrEmpty(pRt.pLangCd) || (pRt.pBaseAppType != "MACAU" && pRt.pBaseAppType != "INTERNATIONAL")) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;

                        if (!string.IsNullOrEmpty(token)) {
                            FinanceAppsValidateJWTToken(pRt.pBaseAppType, pRt.pBaseAppsId, pRt.pBaseDialCode, pRt.pBaseTel, token, ref _errCode, ref _errMsg);
                            if (_errCode == (int)FinanceErrorCode.NoError) {
                                _dialCd = pRt.pBaseDialCode;
                                _tel = pRt.pBaseTel;
                            }
                        }

                        if (_errCode == (int)FinanceErrorCode.NoError) {
                            //Call API Get Agent Post
                            string _SFBOEndPoint = _dc.GetSysTableValue_ByItemCode("SFBO_API_URL").Select(s => s.ItemValue).FirstOrDefault();

                            var _rt = new GetAgentPostRt() {
                                PageNo = pRt.pPageNo,
                                PageSize = pRt.pPageSize,
                                DialCd = _dialCd,
                                Tel = _tel,
                                LanguageCd = pRt.pLangCd,
                                ShowType = pRt.pBaseAppType
                            };
                            var __rp = new GetAgentPostRp();
                            __rp = RollsMary.Share.Utils.CallApi_JsonStr<GetAgentPostRp>(_SFBOEndPoint, "/api/mary/agent/post", _rt, 5000, Share.Utils.CallApiMethod.GET);
                            Logging("GetPost (GetAgentPost)", _now, JsonConvert.SerializeObject(_rt), JsonConvert.SerializeObject(__rp), __rp.code == 0 ? 200 : 400, 0, "", __rp.code, __rp.message);

                            if (__rp != null && !string.IsNullOrEmpty(__rp.message)) {
                                _errCode = __rp.code;
                                _errMsg = __rp.message;
                            } else if (__rp != null) {
                                _rp.Banners = __rp.Banners;
                                _rp.Posts = __rp.Posts;
                                _rp.Total = __rp.Total;
                                _rp.PageNo = _rt.PageNo;
                            } else {
                                _errCode = (int)FinanceErrorCode.ERR_ACTIVE_RECORDS_NOT_FOUND;
                                _errMsg = FinanceErrorCode.ERR_ACTIVE_RECORDS_NOT_FOUND.ToString();
                            }
                        }
                    }
                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            Logging("GetPost", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 19.2 廣告-獲取啟動廣告
        /// <summary>
        /// 19.2 Get Agent Popup Post 廣告-獲取啟動廣告
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetPopupPostRp GetPopupPost(GetPopupPostRt pRt, string token) {
            GetPopupPostRp _rp = new GetPopupPostRp();
            DateTime _now = DateTime.UtcNow;
            string _dialCd = "";
            string _tel = "";
            int _curDateTimeSecond = (Int32)(DateTime.UtcNow.Subtract(new DateTime(1970, 1, 1))).TotalSeconds;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (string.IsNullOrEmpty(pRt.pLangCd) || (pRt.pBaseAppType != "MACAU" && pRt.pBaseAppType != "INTERNATIONAL")) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;

                        if (!string.IsNullOrEmpty(token)) {
                            FinanceAppsValidateJWTToken(pRt.pBaseAppType, pRt.pBaseAppsId, pRt.pBaseDialCode, pRt.pBaseTel, token, ref _errCode, ref _errMsg);
                            if (_errCode == (int)FinanceErrorCode.NoError) {
                                _dialCd = pRt.pBaseDialCode;
                                _tel = pRt.pBaseTel;
                            }
                        }

                        if (_errCode == (int)FinanceErrorCode.NoError) {
                            //Call API Get Agent Post
                            string _SFBOEndPoint = _dc.GetSysTableValue_ByItemCode("SFBO_API_URL").Select(s => s.ItemValue).FirstOrDefault();

                            var _rt = new GetAgentPopupPostRt() {
                                DialCd = _dialCd,
                                Tel = _tel,
                                LanguageCd = pRt.pLangCd
                            };
                            var __rp = new GetAgentPopupPostRp();
                            __rp = RollsMary.Share.Utils.CallApi_JsonStr<GetAgentPopupPostRp>(_SFBOEndPoint, "/api/mary/agent/post/popup", _rt, 5000, Share.Utils.CallApiMethod.GET);
                            Logging("GetPopupPost (GetAgentPopupPost)", _now, JsonConvert.SerializeObject(_rt), JsonConvert.SerializeObject(__rp), __rp.code == 0 ? 200 : 400, 0, "", __rp.code, __rp.message);

                            if (__rp != null && !string.IsNullOrEmpty(__rp.message)) {
                                _errCode = __rp.code;
                                _errMsg = __rp.message;
                            } else if (__rp != null && __rp.PostId > 0) {
                                _rp.PostId = __rp.PostId;
                                _rp.CreateTime = __rp.CreateTime;
                                _rp.Title = __rp.Title;
                                _rp.PopupFile = __rp.PopupFile;
                                _rp.LikeCount = __rp.LikeCount;
                                _rp.IsLiked = __rp.IsLiked;
                            }
                        }
                    }
                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            Logging("GetPopupPost", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 19.3 廣告-獲取廣告詳情
        /// <summary>
        /// 19.3 Get Agent Post Detail 廣告-獲取廣告詳情
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetPostDetailRp GetPostDetail(GetPostDetailRt pRt, string token) {
            GetPostDetailRp _rp = new GetPostDetailRp();
            DateTime _now = DateTime.UtcNow;
            string _dialCd = "";
            string _tel = "";
            int _curDateTimeSecond = (Int32)(DateTime.UtcNow.Subtract(new DateTime(1970, 1, 1))).TotalSeconds;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (string.IsNullOrEmpty(pRt.pLangCd) || (pRt.pBaseAppType != "MACAU" && pRt.pBaseAppType != "INTERNATIONAL")) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;

                        if (!string.IsNullOrEmpty(token)) {
                            FinanceAppsValidateJWTToken(pRt.pBaseAppType, pRt.pBaseAppsId, pRt.pBaseDialCode, pRt.pBaseTel, token, ref _errCode, ref _errMsg);
                            if (_errCode == (int)FinanceErrorCode.NoError) {
                                _dialCd = pRt.pBaseDialCode;
                                _tel = pRt.pBaseTel;
                            }
                        }

                        if (_errCode == (int)FinanceErrorCode.NoError) {
                            //Call API Get Agent Post Detail
                            string _SFBOEndPoint = _dc.GetSysTableValue_ByItemCode("SFBO_API_URL").Select(s => s.ItemValue).FirstOrDefault();

                            var _rt = new GetAgentPostDetailRt() {
                                DialCd = _dialCd,
                                Tel = _tel,
                                PostId = pRt.pPostId,
                                LanguageCd = pRt.pLangCd
                            };
                            var __rp = new GetAgentPostDetailRp();
                            __rp = RollsMary.Share.Utils.CallApi_JsonStr<GetAgentPostDetailRp>(_SFBOEndPoint, "/api/mary/agent/post/detail", _rt, 5000, Share.Utils.CallApiMethod.GET);
                            Logging("GetPostDetail (GetAgentPostDetail)", _now, JsonConvert.SerializeObject(_rt), JsonConvert.SerializeObject(__rp), __rp.code == 0 ? 200 : 400, 0, "", __rp.code, __rp.message);

                            if (__rp != null && !string.IsNullOrEmpty(__rp.message)) {
                                _errCode = __rp.code;
                                _errMsg = __rp.message;
                            } else if (__rp != null && __rp.PostId > 0) {
                                _rp.PostId = __rp.PostId;
                                _rp.CreateTime = __rp.CreateTime;
                                _rp.Title = __rp.Title;
                                _rp.SubTitle = __rp.SubTitle;
                                _rp.LikeCount = __rp.LikeCount;
                                _rp.IsLiked = __rp.IsLiked;
                                _rp.IsPublic = __rp.IsPublic;
                                _rp.ISBanner = __rp.ISBanner;
                            }
                        }
                    }
                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            Logging("GetPopupDetail", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 19.4 廣告-分享廣告
        /// <summary>
        /// 19.4 Share Agent Post 廣告-分享廣告
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public SharePostRp SharePost(SharePostRt pRt, string token) {
            SharePostRp _rp = new SharePostRp();
            DateTime _now = DateTime.UtcNow;
            string _dialCd = "";
            string _tel = "";
            int _curDateTimeSecond = (Int32)(DateTime.UtcNow.Subtract(new DateTime(1970, 1, 1))).TotalSeconds;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (pRt.pPostId == null || pRt.pPostId == 0 || (pRt.pBaseAppType != "MACAU" && pRt.pBaseAppType != "INTERNATIONAL")) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;

                        if (!string.IsNullOrEmpty(token)) {
                            FinanceAppsValidateJWTToken(pRt.pBaseAppType, pRt.pBaseAppsId, pRt.pBaseDialCode, pRt.pBaseTel, token, ref _errCode, ref _errMsg);
                            if (_errCode == (int)FinanceErrorCode.NoError) {
                                _dialCd = pRt.pBaseDialCode;
                                _tel = pRt.pBaseTel;
                            }
                        }

                        if (_errCode == (int)FinanceErrorCode.NoError) {
                            //Call API Share Agent Post
                            string _SFBOEndPoint = _dc.GetSysTableValue_ByItemCode("SFBO_API_URL").Select(s => s.ItemValue).FirstOrDefault();

                            var _rt = new ShareAgentPostRt() {
                                CountryDialingCd = _dialCd,
                                PhoneNo = _tel,
                                PostId = pRt.pPostId,
                            };
                            var __rp = new ShareAgentPostRp();
                            __rp = RollsMary.Share.Utils.CallApi<ShareAgentPostRp>(_SFBOEndPoint, "/api/mary/agent/post/share", _rt, 5000, Share.Utils.CallApiMethod.POST);
                            Logging("SharePost (ShareAgentPost)", _now, JsonConvert.SerializeObject(_rt), JsonConvert.SerializeObject(__rp), __rp.code == 0 ? 200 : 400, 0, "", __rp.code, __rp.message);

                            if (__rp != null && !string.IsNullOrEmpty(__rp.message)) {
                                _errCode = __rp.code;
                                _errMsg = __rp.message;
                            }
                        }
                    }
                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }
            Logging("SharePost", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 19.5 廣告-讚好廣告
        /// <summary>
        /// 19.5 Like Agent Post 廣告-讚好廣告
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public LikePostRp LikePost(LikePostRt pRt, string token) {
            LikePostRp _rp = new LikePostRp();
            DateTime _now = DateTime.UtcNow;
            int _curDateTimeSecond = (Int32)(DateTime.UtcNow.Subtract(new DateTime(1970, 1, 1))).TotalSeconds;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (string.IsNullOrEmpty(token)) {
                _errCode = (int)FinanceErrorCode.ERR_JWT_INVALID_TOKEN;
                _errMsg = FinanceErrorCode.ERR_JWT_INVALID_TOKEN.ToString();
            } else if (pRt.pPostId == null || pRt.pPostId == 0) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;

                        //Call API Share Agent Post
                        string _SFBOEndPoint = _dc.GetSysTableValue_ByItemCode("SFBO_API_URL").Select(s => s.ItemValue).FirstOrDefault();

                        var _rt = new LikeAgentPostRt() {
                            CountryDialingCd = pRt.pBaseDialCode,
                            PhoneNo = pRt.pBaseTel,
                            PostId = pRt.pPostId,
                        };
                        var __rp = new LikeAgentPostRp();
                        __rp = RollsMary.Share.Utils.CallApi<LikeAgentPostRp>(_SFBOEndPoint, "/api/mary/agent/post/like", _rt, 5000, Share.Utils.CallApiMethod.POST);
                        Logging("LikePost (LikeAgentPost)", _now, JsonConvert.SerializeObject(_rt), JsonConvert.SerializeObject(__rp), __rp.code == 0 ? 200 : 400, 0, "", __rp.code, __rp.message);

                        if (__rp != null && !string.IsNullOrEmpty(__rp.message)) {
                            _errCode = __rp.code;
                            _errMsg = __rp.message;
                        } else {
                            _rp.PostId = __rp.PostId;
                            _rp.LikeCount = __rp.LikeCount;
                            _rp.IsLiked = __rp.IsLiked;
                        }

                    }
                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            Logging("LikePost", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 19.6 廣告-取消讚好廣告
        /// <summary>
        /// 19.6 Unlike Agent Post 廣告-取消讚好廣告
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public LikePostRp UnlikePost(LikePostRt pRt, string token) {
            LikePostRp _rp = new LikePostRp();
            DateTime _now = DateTime.UtcNow;
            int _curDateTimeSecond = (Int32)(DateTime.UtcNow.Subtract(new DateTime(1970, 1, 1))).TotalSeconds;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (string.IsNullOrEmpty(token)) {
                _errCode = (int)FinanceErrorCode.ERR_JWT_INVALID_TOKEN;
                _errMsg = FinanceErrorCode.ERR_JWT_INVALID_TOKEN.ToString();
            } else if (pRt.pPostId == null || pRt.pPostId == 0) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;

                        //Call API Share Agent Post
                        string _SFBOEndPoint = _dc.GetSysTableValue_ByItemCode("SFBO_API_URL").Select(s => s.ItemValue).FirstOrDefault();

                        var _rt = new LikeAgentPostRt() {
                            CountryDialingCd = pRt.pBaseDialCode,
                            PhoneNo = pRt.pBaseTel,
                            PostId = pRt.pPostId,
                        };
                        var __rp = new LikeAgentPostRp();
                        __rp = RollsMary.Share.Utils.CallApi<LikeAgentPostRp>(_SFBOEndPoint, "/api/mary/agent/post/unlike", _rt, 5000, Share.Utils.CallApiMethod.POST);
                        Logging("UnlikePost (LikeAgentPost)", _now, JsonConvert.SerializeObject(_rt), JsonConvert.SerializeObject(__rp), __rp.code == 0 ? 200 : 400, 0, "", __rp.code, __rp.message);

                        if (__rp != null && !string.IsNullOrEmpty(__rp.message)) {
                            _errCode = __rp.code;
                            _errMsg = __rp.message;
                        } else {
                            _rp.PostId = __rp.PostId;
                            _rp.LikeCount = __rp.LikeCount;
                            _rp.IsLiked = __rp.IsLiked;
                        }
                    }
                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }
            Logging("UnlikePost", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 20.1 客服-獲取用戶及助理列表
        /// <summary>
        /// 20.1 Agent Get Chat User List 客服-獲取用戶及助理列表
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetRocketChatUserListRp AgentGetChatUserList(AgentGetChatUserListRt pRt) {
            GetRocketChatUserListRp _rp = new GetRocketChatUserListRp();
            DateTime _now = DateTime.UtcNow;
            int _curDateTimeSecond = (Int32)(DateTime.UtcNow.Subtract(new DateTime(1970, 1, 1))).TotalSeconds;
            int? _errCode = 0;
            string _errMsg = string.Empty;
            string _dialCode = string.Empty;
            string _tel = string.Empty;
            Guid _guid = Guid.NewGuid();

            if (string.IsNullOrEmpty(pRt.pToken)) {
                _errCode = (int)FinanceErrorCode.ERR_JWT_INVALID_TOKEN;
                _errMsg = FinanceErrorCode.ERR_JWT_INVALID_TOKEN.ToString();
            } else {
                try {
                    using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;

                        //Call SF API Get RocketChat User List
                        string _SFBOEndPoint = _dc.GetSysTableValue_ByItemCode("SFBO_API_URL").Select(s => s.ItemValue).FirstOrDefault();

                        var _rt = new GetChatUserListRt();

                        var _agentFollows = new List<string>();
                        var _agentAuths = new List<string>();

                        List<FinApp_GetAgentDefaultChatUserListResult> _Lst = _dc.FinApp_GetAgentDefaultChatUserList(pRt.pBaseDialCode, pRt.pBaseTel).ToList();

                        if (_Lst != null && _Lst.Count > 0) {
                            int _loopCount = 0, _totCount = _Lst.Count(), _maxItem = 1000;
                            GetRocketChatUserListRp _tempLst = new GetRocketChatUserListRp();

                            foreach (var item in _Lst) {

                                if (item.wType == "AGENT") {
                                    if (!string.IsNullOrEmpty(item.wDialCode) && !string.IsNullOrEmpty(item.wTel)) {
                                        _agentAuths.Add(item.wDialCode + "-" + item.wTel);
                                    }
                                } else if (item.wType == "AGENTFOLLOW") {
                                    string wUserRid = item.wUserRid != null && item.wUserRid != 0 ? item.wUserRid.ToString() : string.Empty;
                                    if (!string.IsNullOrEmpty(wUserRid)) {
                                        _agentFollows.Add(wUserRid);
                                    }
                                }

                                _loopCount++;

                                if (_loopCount == _maxItem || (_totCount <= _maxItem && _loopCount == _totCount)) {
                                    _rt.AgentFollows = JsonConvert.SerializeObject(_agentFollows);
                                    _rt.AgentAuths = JsonConvert.SerializeObject(_agentAuths);
                                    _rt.IsIncludeCSManagers = false;

                                    if (_tempLst.ClubManagers.Count == 0 && _tempLst.CsManagers.Count == 0) {
                                        _rt.IsIncludeCSManagers = true; //get CSManagers once only
                                    }

                                    try {
                                        _tempLst = RollsMary.Share.Utils.CallApi<GetRocketChatUserListRp>(_SFBOEndPoint, "/api/mary/agent/chat/userList", _rt, 5000, Share.Utils.CallApiMethod.POST);
                                    } catch (Exception _ex) {
                                        _rp.code = (int)FinanceErrorCode.SystemFailed;
                                        _rp.message = _ex.Message + "(Call Out API Err)";
                                    }

                                    Logging("AgentGetChatUserList (GetRocketChatUserList)", _now, JsonConvert.SerializeObject(_rt), JsonConvert.SerializeObject(_tempLst), _tempLst.code == 0 ? 200 : 400, 0, "{Request Temp ID: " + _guid + "}", _tempLst.code, _tempLst.message);

                                    if (_tempLst.AgentFollows != null && _tempLst.AgentFollows.Count > 0) {
                                        if (_rp.AgentFollows == null) {
                                            _rp.AgentFollows = _tempLst.AgentFollows;
                                        } else {
                                            _rp.AgentFollows = _rp.AgentFollows.Concat(_tempLst.AgentFollows).GroupBy(x => x.Key, t => t.Value).ToDictionary(group => group.Key, group => group.SelectMany(y => y).ToList());
                                        };
                                    }


                                    if (_tempLst.ClubManagers != null && _tempLst.ClubManagers.Count > 0) {
                                        _rp.ClubManagers = _rp.ClubManagers.Concat(_tempLst.ClubManagers).Distinct().ToList();
                                    }


                                    if (_tempLst.CsManagers != null && _tempLst.CsManagers.Count > 0) {
                                        _rp.CsManagers = _rp.CsManagers.Concat(_tempLst.CsManagers).Distinct().ToList();
                                    }


                                    if (_tempLst.Agents != null && _tempLst.Agents.Count > 0) {
                                        _rp.Agents = _rp.Agents.Concat(_tempLst.Agents).Distinct().ToList();
                                    }

                                    _totCount -= _loopCount;
                                    _loopCount = 0;
                                    _agentFollows = new List<string>();
                                    _agentAuths = new List<string>();
                                }

                            }

                            if (_rp != null && !string.IsNullOrEmpty(_rp.message)) {
                                _errCode = _rp.code;
                                _errMsg = _rp.message;
                            } else if (_rp != null) {
                                _rp.Agents.ForEach(s => {
                                    string _agentLogin = "", _phoneNo = "", countryDialingCd = "";
                                    bool ok = s.CustomFields.TryGetValue("agentLogin", out _agentLogin);
                                    if (ok) {
                                        s.AgentLogin = _agentLogin;
                                    }

                                    //OP#42926,R#7186, 客人查詢的地方要能做查詢
                                    s.CustomFields.TryGetValue("countryDialingCd", out countryDialingCd);
                                    s.CustomFields.TryGetValue("phoneNo", out _phoneNo);

                                    var _tmpLst = _Lst.Where(u => u.wDialCode == countryDialingCd && u.wTel == _phoneNo).ToList().FirstOrDefault();

                                    s.AgentCName = _tmpLst.wCName;
                                    s.AgentEName = _tmpLst.wEName;
                                    s.AgentCode_Old = _tmpLst.wAgentCode_Old;
                                    s.AgentCode_Src = _tmpLst.wAgentCode_Src;
                                    s.UserRid = _tmpLst.wUserRid ?? 0;
                                });


                                //OP#42926,R#7186, 客人查詢的地方要能做查詢
                                if (_rp.AgentFollows != null) {
                                    foreach (var item in _rp.AgentFollows) {
                                        foreach (var subItem in item.Value) {
                                            string _userCodeIn = subItem.Username;
                                            if (!string.IsNullOrEmpty(subItem.Username) && subItem.Username.Length > 1) {
                                                _userCodeIn = _userCodeIn.Substring(1);

                                                if (!string.IsNullOrEmpty(_userCodeIn)) {
                                                    var _tmpLst = _Lst.Where(u => u.wUserRid.ToString() == _userCodeIn).ToList().FirstOrDefault();
                                                    subItem.AgentCName = _tmpLst.wCName;
                                                    subItem.AgentEName = _tmpLst.wEName;
                                                    subItem.AgentCode_Old = _tmpLst.wAgentCode_Old;
                                                    subItem.AgentCode_Src = _tmpLst.wAgentCode_Src;
                                                    subItem.UserRid = _tmpLst.wUserRid ?? 0;
                                                }
                                            }
                                        }
                                    }
                                }

                                if (_rp.AgentFollows == null) {
                                    _rp.AgentFollows = new Dictionary<string, List<RocketChatUserInfo>>();
                                }
                            }
                        }


                    }
                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            Logging("AgentGetChatUserList", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "{Request Temp ID: " + _guid + "}", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 20.2 客服-獲取跟進用戶及助理列表
        /// <summary>
        /// 20.2 [Sunpeople] Agent Follow Get Chat User List 客服-獲取跟進用戶及助理列表
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetRocketChatUserListRp AgentFollowGetChatUserList(AgentFollowGetChatUserListRt pRt) {
            GetRocketChatUserListRp _rp = new GetRocketChatUserListRp();
            DateTime _now = DateTime.UtcNow;
            int _curDateTimeSecond = (Int32)(DateTime.UtcNow.Subtract(new DateTime(1970, 1, 1))).TotalSeconds;
            int? _errCode = 0;
            string _errMsg = string.Empty;
            Guid _guid = Guid.NewGuid();

            if (pRt.pRowID <= 0) {
                _errCode = (int)FinanceErrorCode.ERR_INVALID_INPUT;
                _errMsg = FinanceErrorCode.ERR_INVALID_INPUT.ToString();
            } else {
                try {
                    using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;

                        //Call SF API Get RocketChat User List
                        string _SFBOEndPoint = _dc.GetSysTableValue_ByItemCode("SFBO_API_URL").Select(s => s.ItemValue).FirstOrDefault();

                        var _rt = new GetChatUserListRt();
                        var _agentFollows = new List<string>();
                        var _agentAuths = new List<string>();

                        List<FinApp_GetAgentFollowDefaultChatUserListResult> _Lst = _dc.FinApp_GetAgentFollowDefaultChatUserList(pRt.pRowID).ToList();

                        if (_Lst != null && _Lst.Count > 0) {
                            int _loopCount = 0, _totCount = _Lst.Count(), _maxItem = 100;
                            GetRocketChatUserListRp _tempLst = new GetRocketChatUserListRp();

                            foreach (var item in _Lst) {

                                if (item.wType == "AGENT") {
                                    if (!string.IsNullOrEmpty(item.wDialCode) && !string.IsNullOrEmpty(item.wTel)) {
                                        _agentAuths.Add(item.wDialCode + "-" + item.wTel);
                                    }
                                } else if (item.wType == "AGENTFOLLOW") {
                                    string wUserRid = item.wUserRid != null && item.wUserRid != 0 ? item.wUserRid.ToString() : string.Empty;
                                    if (!string.IsNullOrEmpty(wUserRid)) {
                                        _agentFollows.Add(wUserRid);
                                    }
                                }

                                _loopCount++;

                                if (_loopCount == _maxItem || (_totCount <= _maxItem && _loopCount == _totCount)) {
                                    _rt.AgentFollows = JsonConvert.SerializeObject(_agentFollows);
                                    _rt.AgentAuths = JsonConvert.SerializeObject(_agentAuths);
                                    _rt.IsIncludeCSManagers = false;

                                    try {
                                        _tempLst = RollsMary.Share.Utils.CallApi<GetRocketChatUserListRp>(_SFBOEndPoint, "/api/mary/agent/chat/userList", _rt, 5000, Share.Utils.CallApiMethod.POST);
                                    } catch (Exception _ex) {
                                        _rp.code = (int)FinanceErrorCode.SystemFailed;
                                        _rp.message = _ex.Message + "(Call Out API Err)";
                                    }

                                    Logging("AgentFollowGetChatUserList (GetRocketChatUserList)", _now, JsonConvert.SerializeObject(_rt), JsonConvert.SerializeObject(_tempLst), _tempLst.code == 0 ? 200 : 400, 0, "{Request Temp ID: " + _guid + "}", _tempLst.code, _tempLst.message);

                                    if (_tempLst.AgentFollows != null && _tempLst.AgentFollows.Count > 0) {
                                        if (_rp.AgentFollows == null) {
                                            _rp.AgentFollows = _tempLst.AgentFollows;
                                        } else {
                                            _rp.AgentFollows = _rp.AgentFollows.Concat(_tempLst.AgentFollows).GroupBy(x => x.Key, t => t.Value).ToDictionary(group => group.Key, group => group.SelectMany(y => y).ToList());
                                        };
                                    }


                                    if (_tempLst.Agents != null && _tempLst.Agents.Count > 0) {
                                        _rp.Agents = _rp.Agents.Concat(_tempLst.Agents).Distinct().ToList();
                                    }

                                    _totCount -= _loopCount;
                                    _loopCount = 0;
                                    _agentFollows = new List<string>();
                                    _agentAuths = new List<string>();
                                }

                            }

                            if (_rp != null && !string.IsNullOrEmpty(_rp.message)) {
                                _errCode = _rp.code;
                                _errMsg = _rp.message;
                            } else if (_rp != null) {
                                _rp.Agents.ForEach(s => {
                                    string _agentLogin = "", _phoneNo = "", countryDialingCd = "";
                                    bool ok = s.CustomFields.TryGetValue("agentLogin", out _agentLogin);
                                    if (ok) {
                                        s.AgentLogin = _agentLogin;
                                    }

                                    //OP#42926,R#7186, 客人查詢的地方要能做查詢
                                    s.CustomFields.TryGetValue("countryDialingCd", out countryDialingCd);
                                    s.CustomFields.TryGetValue("phoneNo", out _phoneNo);

                                    var _tmpLst = _Lst.Where(u => u.wDialCode == countryDialingCd && u.wTel == _phoneNo).ToList().FirstOrDefault();

                                    s.AgentCName = _tmpLst.wCName;
                                    s.AgentEName = _tmpLst.wEName;
                                    s.AgentCode_Old = _tmpLst.wAgentCode_Old;
                                    s.AgentCode_Src = _tmpLst.wAgentCode_Src;
                                    s.UserRid = _tmpLst.wUserRid ?? 0;
                                });


                                //OP#42926,R#7186, 客人查詢的地方要能做查詢
                                foreach (var item in _rp.AgentFollows) {
                                    foreach (var subItem in item.Value) {
                                        string _userCodeIn = subItem.Username;
                                        if (!string.IsNullOrEmpty(subItem.Username) && subItem.Username.Length > 1) {
                                            _userCodeIn = _userCodeIn.Substring(1);

                                            if (!string.IsNullOrEmpty(_userCodeIn)) {
                                                var _tmpLst = _Lst.Where(u => u.wUserRid.ToString() == _userCodeIn).ToList().FirstOrDefault();
                                                subItem.AgentCName = _tmpLst.wCName;
                                                subItem.AgentEName = _tmpLst.wEName;
                                                subItem.AgentCode_Old = _tmpLst.wAgentCode_Old;
                                                subItem.AgentCode_Src = _tmpLst.wAgentCode_Src;
                                                subItem.UserRid = _tmpLst.wUserRid ?? 0;
                                            }
                                        }
                                    }
                                }

                                if (_rp.AgentFollows == null) {
                                    _rp.AgentFollows = new Dictionary<string, List<RocketChatUserInfo>>();
                                }
                            }
                        }
                    }
                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            Logging("AgentFollowGetChatUserList", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "{Request Temp ID: " + _guid + "}", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 20.3 客服-跟進人登入
        /// <summary>
        /// 20.3 [Sunpeople] Agent Follow Chat Login 客服-跟進人登入
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public AgentFollowChatLoginRp AgentFollowChatLogin(AgentFollowChatLoginRt pRt) {
            AgentFollowChatLoginRp _rp = new AgentFollowChatLoginRp();
            DateTime _now = DateTime.UtcNow;
            int _curDateTimeSecond = (Int32)(DateTime.UtcNow.Subtract(new DateTime(1970, 1, 1))).TotalSeconds;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (pRt.pRowID <= 0) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;

                        //Call SF API Login RocketChat
                        string _SFBOEndPoint = _dc.GetSysTableValue_ByItemCode("SFBO_API_URL").Select(s => s.ItemValue).FirstOrDefault();

                        FinApp_AgentFollowLoginResult _agentFollow = new FinApp_AgentFollowLoginResult();
                        _agentFollow = _dc.FinApp_AgentFollowLogin(pRt.pRowID, ref _errCode, ref _errMsg).FirstOrDefault();

                        if (_errCode == (int)FinanceErrorCode.NoError) {
                            var _loginRt = new LoginChatRoomRt() {
                                type = "AGENTFOLLOW",
                                userLogin = _agentFollow.wDeptCode_Display,
                                userExternalId = _agentFollow.wUserCodeIn,
                                userName = _agentFollow.wCName,
                                appsId = pRt.pAppsId,
                                globalAppsId = "",
                                adAccount = _agentFollow.wADAccount,
                            };

                            List<FinApp_GetAgentFollowDefaultChatUserListResult> _Lst = _dc.FinApp_GetAgentFollowDefaultChatUserList(pRt.pRowID).ToList();
                            _loginRt.chatUsers = JsonConvert.SerializeObject(_Lst);

                            _rp.RocketChat = RollsMary.Share.Utils.CallApi<LoginChatRoomRp>(_SFBOEndPoint, "/api/mary/agent/follow/chat/login", _loginRt, 15000, Share.Utils.CallApiMethod.POST);
                            Logging("AgentFollowChatLogin (LoginChatRoom)", _now, JsonConvert.SerializeObject(_loginRt), JsonConvert.SerializeObject(_rp), _rp.RocketChat.code == 0 ? 200 : 400, 0, "", _rp.RocketChat.code, _rp.RocketChat.message);

                            if (_rp.RocketChat != null && !string.IsNullOrEmpty(_rp.RocketChat.message)) {
                                _errCode = _rp.RocketChat.code;
                                _errMsg = _rp.RocketChat.message;
                            }
                        }
                    }
                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            Logging("AgentFollowChatLogin", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 20.4 客服-戶口登入
        /// <summary>
        /// 20.4 Agent Chat Login 客服-戶口登入
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public AgentChatLoginRp AgentChatLogin(AgentChatLoginRt pRt) {
            AgentChatLoginRp _rp = new AgentChatLoginRp();
            DateTime _now = DateTime.UtcNow;
            int _curDateTimeSecond = (Int32)(DateTime.UtcNow.Subtract(new DateTime(1970, 1, 1))).TotalSeconds;
            LoginChatRoomRt _loginRt = new LoginChatRoomRt();
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (string.IsNullOrEmpty(pRt.pToken)) {
                _errCode = (int)FinanceErrorCode.ERR_JWT_INVALID_TOKEN;
                _errMsg = FinanceErrorCode.ERR_JWT_INVALID_TOKEN.ToString();
            } else {
                try {
                    using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;

                        List<FinApp_GetLoginTelUserResult> _userLst = _dc.FinApp_GetLoginTelUser(pRt.pBaseDialCode, pRt.pBaseTel, pRt.pBaseAppsId, "", "MACAU").ToList();
                        FinApp_GetLoginTelUserResult _getTelAgent = _userLst.FirstOrDefault();
                        if (_getTelAgent == null) {
                            _errCode = (int)FinanceErrorCode.ERR_INVALID_INPUT;
                            _errMsg = FinanceErrorCode.ERR_INVALID_INPUT.ToString();
                        }
                        if (_errCode == (int)FinanceErrorCode.NoError) {
                            //Call SF API Login RocketChat
                            string _SFBOEndPoint = _dc.GetSysTableValue_ByItemCode("SFBO_API_URL").Select(s => s.ItemValue).FirstOrDefault();

                            string _rcUserLogin = "";
                            _userLst.ForEach(s => {
                                string _userLogin = s.AgentCode_Display + " | " + s.AuthIdentityLookup;
                                _rcUserLogin = string.IsNullOrEmpty(_rcUserLogin) ? _userLogin : _rcUserLogin + "," + _userLogin;
                            });

                            _loginRt = new LoginChatRoomRt() {
                                type = _getTelAgent.Type,
                                countryDialingCd = pRt.pBaseDialCode,
                                phoneNo = pRt.pBaseTel,
                                userLogin = _rcUserLogin,
                                userName = _getTelAgent.AgentCName,
                                appsId = pRt.pBaseAppsId != "INTERNATIONAL" ? pRt.pBaseAppsId : "",
                                globalAppsId = pRt.pBaseAppsId == "INTERNATIONAL" ? pRt.pBaseAppsId : "",
                                languageCd = string.IsNullOrEmpty(_getTelAgent.WrittenLang) ? "HKG" : _getTelAgent.WrittenLang,
                            };
                            List<FinApp_GetAgentDefaultChatUserListResult> _Lst = _dc.FinApp_GetAgentDefaultChatUserList(pRt.pBaseDialCode, pRt.pBaseTel).ToList();
                            _loginRt.chatUsers = JsonConvert.SerializeObject(_Lst);
                            _rp.RocketChat = RollsMary.Share.Utils.CallApi<LoginChatRoomRp>(_SFBOEndPoint, "/api/mary/agent/chat/login", _loginRt, 15000, Share.Utils.CallApiMethod.POST);
                            Logging("AgentChatLogin (LoginChatRoom)", _now, JsonConvert.SerializeObject(_loginRt), JsonConvert.SerializeObject(_rp.RocketChat), _rp.RocketChat.code == 0 ? 200 : 400, 0, "", _rp.RocketChat.code, _rp.RocketChat.message);

                        }
                    }
                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            Logging("AgentChatLogin", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 20.5 客服-獲取用戶資料
        /// <summary>
        /// 20.5 [Sunpeople] Agent Follow Get Chat User Info 客服-獲取用戶資料
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public AgentFollowGetChatUserInfoRp AgentFollowGetChatUserInfo(AgentFollowGetChatUserInfoRt pRt) {
            AgentFollowGetChatUserInfoRp _rp = new AgentFollowGetChatUserInfoRp();
            DateTime _now = DateTime.UtcNow;
            int _curDateTimeSecond = (Int32)(DateTime.UtcNow.Subtract(new DateTime(1970, 1, 1))).TotalSeconds;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (string.IsNullOrEmpty(pRt.pUsername)) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;

                        //Call SF API Login RocketChat
                        string _SFBOEndPoint = _dc.GetSysTableValue_ByItemCode("SFBO_API_URL").Select(s => s.ItemValue).FirstOrDefault();

                        var _rt = new GetRocketChatUserInfoRt() {
                            Username = pRt.pUsername
                        };
                        GetRocketChatUserInfoRp _rcUserInfo = RollsMary.Share.Utils.CallApi_JsonStr<GetRocketChatUserInfoRp>(_SFBOEndPoint, "/api/mary/agent/chat/info", _rt, 5000, Share.Utils.CallApiMethod.GET);
                        Logging("AgentFollowGetChatUserInfo (GetRocketChatUserInfo)", _now, JsonConvert.SerializeObject(_rt), JsonConvert.SerializeObject(_rcUserInfo), _rcUserInfo.code == 0 ? 200 : 400, 0, "", _rcUserInfo.code, _rcUserInfo.message);

                        if (_rcUserInfo != null && !string.IsNullOrEmpty(_rcUserInfo.message)) {
                            _errCode = _rcUserInfo.code;
                            _errMsg = _rcUserInfo.message;
                        } else if (_rcUserInfo != null) {
                            _rp.CName = _rcUserInfo.UserName;
                            _rp.DialCode = _rcUserInfo.CountryDialingCd;
                            _rp.Tel = _rcUserInfo.PhoneNo;

                            List<FinApp_GetTelAgentListResult> _lst = _dc.FinApp_GetTelAgentList(_rp.DialCode, _rp.Tel).ToList();
                            if (_lst.Any()) {
                                _lst.ForEach(s => {
                                    string _agentCodeDisplay = s.AgentCode_Display + " | " + s.AuthIdentityLookup;
                                    _rp.Lst.Add(new ChatUserInfoModel() {
                                        CName = s.CName,
                                        AgentCodeIn = s.AgentCodeIn,
                                        AgentCode_Display = _agentCodeDisplay
                                    });
                                });

                            }
                        }

                    }
                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            Logging("AgentFollowGetChatUserInfo", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 20.6 客服-獲取跟進人個人資料
        /// <summary>
        /// 20.6 [Sunpeople] Agent Follow Get Self Info 客服-獲取跟進人個人資料
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public AgentFollowGetSelfInfoRp AgentFollowGetSelfInfo(AgentFollowGetSelfInfoRt pRt) {
            AgentFollowGetSelfInfoRp _rp = new AgentFollowGetSelfInfoRp();
            DateTime _now = DateTime.UtcNow;
            int _curDateTimeSecond = (Int32)(DateTime.UtcNow.Subtract(new DateTime(1970, 1, 1))).TotalSeconds;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (pRt.pRowID == 0) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;

                        FinApp_AgentFollowLoginResult _agentFollow = _dc.FinApp_AgentFollowLogin(pRt.pRowID, ref _errCode, ref _errMsg).FirstOrDefault();
                        if (_errCode == (int)FinanceErrorCode.NoError) {
                            //Call SF API Login RocketChat
                            string _SFBOEndPoint = _dc.GetSysTableValue_ByItemCode("SFBO_API_URL").Select(s => s.ItemValue).FirstOrDefault();

                            var _rt = new UpdateRocketChatUserInfoRt() {
                                userExternalId = pRt.pRowID,
                                deptCode = _agentFollow.wDeptCode_Display,
                            };
                            GetRocketChatUserInfoRp _rcUserInfo = RollsMary.Share.Utils.CallApi<GetRocketChatUserInfoRp>(_SFBOEndPoint, "/api/mary/agent/follow/chat/info", _rt, 5000, Share.Utils.CallApiMethod.POST);
                            Logging("AgentFollowGetSelfInfo (GetRocketChatUserInfo)", _now, JsonConvert.SerializeObject(_rt), JsonConvert.SerializeObject(_rcUserInfo), _rcUserInfo.code == 0 ? 200 : 400, 0, "", _rcUserInfo.code, _rcUserInfo.message);

                            if (_rcUserInfo != null && !string.IsNullOrEmpty(_rcUserInfo.message)) {
                                _errCode = _rcUserInfo.code;
                                _errMsg = _rcUserInfo.message;
                            } else if (_rcUserInfo != null) {
                                _rp.CName = _rcUserInfo.UserName;
                                _rp.DialCode = _agentFollow.wDialCode;
                                _rp.Tel = _agentFollow.wTel;
                                _rp.Username = _rcUserInfo.Username;
                            }
                        }
                    }
                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            Logging("AgentFollowGetSelfInfo", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 20.7 客服-獲取代理戶口列表
        /// <summary>
        /// 20.7 [Sunpeople] Agent Follow Get User Agent List 客服-獲取代理戶口列表
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public AgentFollowGetChatUserInfoRp AgentFollowGetUserAgentList(AgentFollowGetChatUserInfoRt pRt) {
            AgentFollowGetChatUserInfoRp _rp = new AgentFollowGetChatUserInfoRp();
            DateTime _now = DateTime.UtcNow;
            int _curDateTimeSecond = (Int32)(DateTime.UtcNow.Subtract(new DateTime(1970, 1, 1))).TotalSeconds;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (string.IsNullOrEmpty(pRt.pUsername)) {
                _errCode = (int)FinanceErrorCode.ERR_INVALID_INPUT;
                _errMsg = FinanceErrorCode.ERR_INVALID_INPUT.ToString();
            } else {
                try {
                    using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;

                        //Call SF API Login RocketChat
                        string _SFBOEndPoint = _dc.GetSysTableValue_ByItemCode("SFBO_API_URL").Select(s => s.ItemValue).FirstOrDefault();

                        var _rt = new GetRocketChatUserInfoRt() {
                            Username = pRt.pUsername
                        };
                        GetRocketChatUserInfoRp _rcUserInfo = RollsMary.Share.Utils.CallApi_JsonStr<GetRocketChatUserInfoRp>(_SFBOEndPoint, "/api/mary/agent/chat/info", _rt, 5000, Share.Utils.CallApiMethod.GET);
                        Logging("AgentFollowGetUserAgentList (GetRocketChatUserInfo)", _now, JsonConvert.SerializeObject(_rt), JsonConvert.SerializeObject(_rcUserInfo), _rcUserInfo.code == 0 ? 200 : 400, 0, "", _rcUserInfo.code, _rcUserInfo.message);

                        if (_rcUserInfo != null && !string.IsNullOrEmpty(_rcUserInfo.message)) {
                            _errCode = _rcUserInfo.code;
                            _errMsg = _rcUserInfo.message;
                        } else if (_rcUserInfo != null) {
                            _rp.CName = _rcUserInfo.UserName;
                            _rp.DialCode = _rcUserInfo.CountryDialingCd;
                            _rp.Tel = _rcUserInfo.PhoneNo;

                            List<FinApp_GetTelReportAgentListResult> _lst = _dc.FinApp_GetTelReportAgentList(_rp.DialCode, _rp.Tel).ToList();
                            if (_lst.Any()) {
                                _lst.ForEach(s => {
                                    _rp.Lst.Add(new ChatUserInfoModel() {
                                        CName = s.CName,
                                        AgentCodeIn = s.AgentCodeIn,
                                        AgentCode_Display = s.AgentCode_Display + " | " + s.AuthIdentityLookup,
                                    });
                                });
                            }
                        }

                    }
                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            Logging("AgentFollowGetUserAgentList", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 20.8 客服-獲取隊伍跟進用戶列表
        /// <summary>
        /// 20.8 [Sunpeople] Agent Follow Get Team Chat User List 客服-獲取隊伍跟進用戶列表
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetRocketChatUserListRp AgentFollowGetTeamChatUserList(AgentFollowGetTeamChatUserListRt pRt) {
            GetRocketChatUserListRp _rp = new GetRocketChatUserListRp();
            DateTime _now = DateTime.UtcNow;
            int _curDateTimeSecond = (Int32)(DateTime.UtcNow.Subtract(new DateTime(1970, 1, 1))).TotalSeconds;
            int? _errCode = 0;
            string _errMsg = string.Empty;
            Guid _guid = Guid.NewGuid();

            if (pRt.pRowID <= 0) {
                _errCode = (int)FinanceErrorCode.ERR_INVALID_INPUT;
                _errMsg = FinanceErrorCode.ERR_INVALID_INPUT.ToString();
            } else {
                try {
                    using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;

                        //Call SF API Get RocketChat User List
                        string _SFBOEndPoint = _dc.GetSysTableValue_ByItemCode("SFBO_API_URL").Select(s => s.ItemValue).FirstOrDefault();

                        var _rt = new GetChatUserListRt();
                        var _agentFollows = new List<string>();
                        var _agentAuths = new List<string>();
                        List<FinApp_GetAgentFollowTeamChatUserListResult> _Lst = _dc.FinApp_GetAgentFollowTeamChatUserList(pRt.pRowID).ToList();

                        if (_Lst != null && _Lst.Count > 0) {

                            int _loopCount = 0, _totCount = _Lst.Count(), _maxItem = 100;
                            GetRocketChatUserListRp _tempLst = new GetRocketChatUserListRp();

                            foreach (var item in _Lst) {

                                if (item.wType == "AGENTFOLLOW") {
                                    string wUserRid = item.wUserRid != null && item.wUserRid != 0 ? item.wUserRid.ToString() : string.Empty;
                                    if (!string.IsNullOrEmpty(wUserRid)) {
                                        _agentFollows.Add(wUserRid);
                                    }

                                    _loopCount++;

                                    if (_loopCount == _maxItem || (_totCount <= _maxItem && _loopCount == _totCount)) {
                                        _rt.AgentFollows = JsonConvert.SerializeObject(_agentFollows);
                                        _rt.AgentAuths = JsonConvert.SerializeObject(_agentAuths);
                                        _rt.IsIncludeCSManagers = false;

                                        try {
                                            _tempLst = RollsMary.Share.Utils.CallApi<GetRocketChatUserListRp>(_SFBOEndPoint, "/api/mary/agent/chat/userList", _rt, 5000, Share.Utils.CallApiMethod.POST);
                                        } catch (Exception _ex) {
                                            _rp.code = (int)FinanceErrorCode.SystemFailed;
                                            _rp.message = _ex.Message + "(Call Out API Err)";
                                        }
                                        Logging("AgentFollowGetTeamChatUserList (GetRocketChatUserList)", _now, JsonConvert.SerializeObject(_rt), JsonConvert.SerializeObject(_tempLst), _tempLst.code == 0 ? 200 : 400, 0, "{Request Temp ID: " + _guid + "}", _tempLst.code, _tempLst.message);

                                        if (_rp.AgentFollows == null) {
                                            _rp.AgentFollows = _tempLst.AgentFollows;
                                        } else {
                                            _rp.AgentFollows = _rp.AgentFollows.Concat(_tempLst.AgentFollows).GroupBy(x => x.Key, t => t.Value).ToDictionary(group => group.Key, group => group.SelectMany(y => y).ToList());
                                        };

                                        _totCount -= _loopCount;
                                        _loopCount = 0;
                                        _agentFollows = new List<string>();
                                        _agentAuths = new List<string>();

                                    }
                                }
                            }


                            if (_rp != null && !string.IsNullOrEmpty(_rp.message)) {
                                _errCode = _rp.code;
                                _errMsg = _rp.message;
                            } else if (_rp != null) {
                                _rp.Agents.ForEach(s => {
                                    string _agentLogin = "", _phoneNo = "", countryDialingCd = "";
                                    bool ok = s.CustomFields.TryGetValue("agentLogin", out _agentLogin);
                                    if (ok) {
                                        s.AgentLogin = _agentLogin;
                                    }

                                    //OP#42926,R#7186, 客人查詢的地方要能做查詢
                                    s.CustomFields.TryGetValue("countryDialingCd", out countryDialingCd);
                                    s.CustomFields.TryGetValue("phoneNo", out _phoneNo);

                                    var _tmpLst = _Lst.Where(u => u.wDialCode == countryDialingCd && u.wTel == _phoneNo).ToList().FirstOrDefault();

                                    s.AgentCName = _tmpLst.wCName;
                                    s.AgentEName = _tmpLst.wEName;
                                    s.AgentCode_Old = _tmpLst.wAgentCode_Old;
                                    s.AgentCode_Src = _tmpLst.wAgentCode_Src;
                                    s.UserRid = _tmpLst.wUserRid ?? 0;
                                });

                                //OP#42926,R#7186, 客人查詢的地方要能做查詢
                                foreach (var item in _rp.AgentFollows) {
                                    foreach (var subItem in item.Value) {
                                        string _userCodeIn = subItem.Username;
                                        if (!string.IsNullOrEmpty(subItem.Username) && subItem.Username.Length > 1) {
                                            _userCodeIn = _userCodeIn.Substring(1);

                                            if (!string.IsNullOrEmpty(_userCodeIn)) {
                                                var _tmpLst = _Lst.Where(u => u.wUserRid.ToString() == _userCodeIn).ToList().FirstOrDefault();
                                                subItem.AgentCName = _tmpLst.wCName;
                                                subItem.AgentEName = _tmpLst.wEName;
                                                subItem.AgentCode_Old = _tmpLst.wAgentCode_Old;
                                                subItem.AgentCode_Src = _tmpLst.wAgentCode_Src;
                                                subItem.UserRid = _tmpLst.wUserRid ?? 0;
                                            }

                                        }
                                    }
                                }

                                if (_rp.AgentFollows == null) {
                                    _rp.AgentFollows = new Dictionary<string, List<RocketChatUserInfo>>();
                                }
                            }
                        }
                    }
                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            Logging("AgentFollowGetTeamChatUserList", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "{Request Temp ID: " + _guid + "}", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 21.1 系統維護-獲取維護詳情
        /// <summary>
        /// 21.1 Get System Maintenance 系統維護-獲取維護詳情
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetSystemMaintenance_Rp GetSystemMaintenance(GetSystemMaintenanceRt pRt) {
            GetSystemMaintenance_Rp _rp = new GetSystemMaintenance_Rp();
            DateTime _now = DateTime.UtcNow;
            int _curDateTimeSecond = (Int32)(DateTime.UtcNow.Subtract(new DateTime(1970, 1, 1))).TotalSeconds;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            try {
                using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                    _dc.CommandTimeout = 45;

                    GetSystemMaintenanceApiRt _apiRt = new GetSystemMaintenanceApiRt()
                    {
                        BaseRequest = new BaseRequestModel()
                        {
                            MacAddress = "MacAddress",
                            IpAddr = "IpAddr",
                            Datetime = DateTime.Now,
                            UpdBy = 0,
                            LastUpdDt = null,
                            AppType = pRt.pBaseAppType,
                        },
                        LangCode = pRt.pLangCd,
                    };

                    string _supremeEndPoint =
                        //"http://localhost:20003";
                        _dc.GetSysTableValue_ByItemCode("SUPREME_CORE_API_URL").Select(s => s.ItemValue).FirstOrDefault();
                    GetSystemMaintenancResult _systemMaintenanc = RollsMary.Share.Utils.CallApi<GetSystemMaintenancResult>(_supremeEndPoint, "/sunsupreme/v1/master/get_system_maintenance", _apiRt);
                    Logging("GetSystemMaintenanc (Supreme_GetSystemMaintenanc_core)", _now, JsonConvert.SerializeObject(_apiRt), JsonConvert.SerializeObject(_systemMaintenanc), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);

                    if (_systemMaintenanc != null) {
                        _rp.Lst = _systemMaintenanc.Result;
                        _rp.message = "Success";
                    } else {
                        _errCode = (int)FinanceErrorCode.ERR_RECORD_NOT_EXIST;
                        _errMsg = FinanceErrorCode.ERR_RECORD_NOT_EXIST.ToString(); 
                        }
                    }

            } catch (Exception _ex) {
                _errCode = (int)FinanceErrorCode.SystemFailed;
                _errMsg = _ex.Message;
            }

            Logging("GetSystemMaintenance", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 21.2 系統維護-維護設定
        /// <summary>
        /// 21.2 [BO] Set System Maintenance 系統維護-維護設定
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public SetSystemMaintenanceRp SetSystemMaintenance(SetSystemMaintenanceRt pRt) {
            SetSystemMaintenanceRp _rp = new SetSystemMaintenanceRp();
            DateTime _now = DateTime.UtcNow;
            int _curDateTimeSecond = (Int32)(DateTime.UtcNow.Subtract(new DateTime(1970, 1, 1))).TotalSeconds;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            try {
                using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                    _dc.CommandTimeout = 45;
                    _dc.FinApp_SetSysMaint(pRt.pIsMaintenance, pRt.pData, ref _errCode, ref _errMsg);
                }
            } catch (Exception _ex) {
                _errCode = (int)FinanceErrorCode.SystemFailed;
                _errMsg = _ex.Message;
            }

            Logging("SetSystemMaintenance", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 22.1 帳戶紀錄-獲取帳戶行動紀錄
        /// <summary>
        /// 22.1 Get Account Action History With Filter  帳戶紀錄-獲取帳戶行動紀錄
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetAccountActionHistWithFilterRp GetAccountActionHistWithFilter(GetAccountActionHistWithFilterRt pRt) {
            GetAccountActionHistWithFilterRp _rp = new GetAccountActionHistWithFilterRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if ((string.IsNullOrEmpty(pRt.pAgentCodeIn) && (string.IsNullOrEmpty(pRt.pDialCode) || string.IsNullOrEmpty(pRt.pTel))) || string.IsNullOrEmpty(pRt.pActionStatus)) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;

                        if (pRt.pTop <= 0) {
                            pRt.pTop = 50;
                        }

                        if (pRt.pActionStatus.ToUpper() != "F" && pRt.pActionStatus.ToUpper() != "S") {
                            pRt.pActionStatus = "ALL";
                        }

                        List<Finance_GetAccountActionHistWithFilterResult> _lst = _dc.Finance_GetAccountActionHistWithFilter(pRt.pAgentCodeIn, pRt.pDialCode, pRt.pTel, pRt.pActionStatus, pRt.pFromDate, pRt.pToDate, pRt.pTop, JsonConvert.SerializeObject(pRt.pMsgKeywords), pRt.pBaseAppType).ToList();

                        if (_lst != null && _lst.Any()) {
                            List<AccountActionHistListModel> _rpDataList = new List<AccountActionHistListModel>();
                            _lst.ForEach(s => _rpDataList.Add(s.CastWithPropertyNames<AccountActionHistListModel>()));
                            _rp.Lst = _rpDataList;
                            _rp.AgentCodeIn = _lst.FirstOrDefault()?.AgentCodeIn;
                        }
                    }
                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            Logging("GetAccountActionHistWithFilter", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 23.1 [BO] 確定條款
        /// <summary>
        /// 23.1 [BO] 確定條款
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public ConfirmAppTermsRp ConfirmAppTerms(ConfirmAppTermsRt pRt) {
            ConfirmAppTermsRp _rp = new ConfirmAppTermsRp();
            string _pBaseJson = string.Empty;
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;
            long? _updBy = 0;

            if (string.IsNullOrEmpty(pRt.pActionCode) || pRt.pRowID == 0) {
                _errCode = (int)SCMv3ErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = SCMv3ErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                //Apply Application
                SymCryptography _symCrpt = new SymCryptography(SymCryptography.ServiceProviderEnum.AES);
                _symCrpt.Salt = Lang.wSalt;

                try {
                    using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;
                        List<GetUserInfoByActionCodeResult> _lst = new List<GetUserInfoByActionCodeResult>();
                        _lst = _dc.GetUserInfoByActionCode(_symCrpt.Encrypt(pRt.pActionCode), ref _errCode, ref _errMsg).ToList();
                        if (_lst.Any() && _errCode == (int)FinanceErrorCode.NoError) {
                            _updBy = _lst.FirstOrDefault().UserRID;
                        }

                        BaseJsonModel _baseJsonModel = new BaseJsonModel() {
                            TestMode = 0,
                            NonceToken = ""
                        };
                        _pBaseJson = JsonConvert.SerializeObject(_baseJsonModel);

                        _dc.FinApp_ConfirmAppTerms(_pBaseJson, pRt.pRowID, _updBy, ref _errCode, ref _errMsg);
                        if (_errCode == (int)FinanceErrorCode.NoError) {
                            _rp.Message = "Success";
                        } else {
                            _errCode = (int)FinanceErrorCode.ERR_USER_CANNOT_CREATE_APPLICATION;
                            _errMsg = FinanceErrorCode.ERR_USER_CANNOT_CREATE_APPLICATION.ToString();
                        }
                    }
                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            Logging("ConfirmAppTerms", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 23.2 最新條款
        /// <summary>
        /// 23.2 最新條款
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetLastFinAppTermsRp GetLastFinAppTerms(GetLastFinAppTermsRt pRt) {
            GetLastFinAppTermsRp _rp = new GetLastFinAppTermsRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            try {
                using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                    _dc.CommandTimeout = 45;

                    string _supremeEndPoint =
                        //"http://localhost:20003";
                        _dc.GetSysTableValue_ByItemCode("SUPREME_CORE_API_URL").Select(s => s.ItemValue).FirstOrDefault();


                    GetLastFinAppTermsApiRt _apiRt = new GetLastFinAppTermsApiRt()
                    {
                        BaseRequest = new BaseRequestModel()
                        {
                            MacAddress = "MacAddress",
                            IpAddr = "IpAddr",
                            Datetime = DateTime.Now,
                            UpdBy = 0,
                            LastUpdDt = null,
                            AppType = pRt.pBaseAppType,
                        },
                        TermType = pRt.pTermType,

                    };

                    GetLastFinAppTermsResult _GetLastFinAppTerms = RollsMary.Share.Utils.CallApi<GetLastFinAppTermsResult>(_supremeEndPoint, "/sunsupreme/v1/AppTerms/get_last_fin_app_terms", _apiRt, 10000);
                    Logging("GetLastFinAppTerms (Supreme_GetLastFinAppTerms_core)", _now, JsonConvert.SerializeObject(_apiRt), JsonConvert.SerializeObject(_GetLastFinAppTerms), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);

                    if (_GetLastFinAppTerms != null) {
                        _rp.Lst = _GetLastFinAppTerms.Result;
                    } else {
                        _errCode = (int)FinanceErrorCode.ERR_RECORD_NOT_EXIST;
                        _errMsg = FinanceErrorCode.ERR_RECORD_NOT_EXIST.ToString();
                    }
                }

            } catch (Exception _ex) {
                _errCode = (int)FinanceErrorCode.SystemFailed;
                _errMsg = _ex.Message;
            }

            Logging("GetLastFinAppTerms", _now, "", JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 23.3 [BO] 新增/修改條款
        /// <summary>
        /// 23.3 [BO] 新增/修改條款
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public SetFinAppTermsRp SetFinAppTerms(SetFinAppTermsRt pRt) {
            SetFinAppTermsRp _rp = new SetFinAppTermsRp();
            string _pBaseJson = string.Empty;
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;
            long _updBy = 0;

            if (string.IsNullOrEmpty(pRt.pActionCode) || pRt.pDataList == null || pRt.pDataList.Count == 0 || pRt.pDataList.Where(s => s.RecStatus != 'A' || s.IsConfirm != 'N' || (s.RowID == 0 && s.TermsVer != 0) || (s.RowID != 0 && s.TermsVer == 0)).Any()) {
                _errCode = (int)SCMv3ErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = SCMv3ErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                //Apply Application
                SymCryptography _symCrpt = new SymCryptography(SymCryptography.ServiceProviderEnum.AES);
                _symCrpt.Salt = Lang.wSalt;

                try {
                    using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;
                        List<GetUserInfoByActionCodeResult> _lst = new List<GetUserInfoByActionCodeResult>();
                        _lst = _dc.GetUserInfoByActionCode(_symCrpt.Encrypt(pRt.pActionCode), ref _errCode, ref _errMsg).ToList();
                        if (_lst.Any() && _errCode == (int)FinanceErrorCode.NoError) {
                            _updBy = _lst.FirstOrDefault().UserRID ?? 0;

                            pRt.pDataList.ForEach(s => s.UpdBy = _updBy);
                        }

                        BaseJsonModel _baseJsonModel = new BaseJsonModel() {
                            TestMode = 0,
                            NonceToken = ""
                        };

                        List<SetFinAppTermsModel> _modelLst = new List<SetFinAppTermsModel>();

                        pRt.pDataList.ForEach(s => {
                            _modelLst.Add(new SetFinAppTermsModel() {
                                RowID = s.RowID,
                                DtlRowID = s.DtlRowID,
                                TermsVer = s.TermsVer,
                                RecStatus = s.RecStatus,
                                TermType = s.TermType,
                                IsConfirm = s.IsConfirm,
                                TermsValue = s.TermsValue,
                                LangCode = s.LangCode,
                                UpdBy = s.UpdBy,
                            });
                        });

                        _pBaseJson = JsonConvert.SerializeObject(_baseJsonModel);
                        string _listJson = JsonConvert.SerializeObject(_modelLst);

                        _dc.FinApp_SetFinAppTerms(_pBaseJson, _listJson, ref _errCode, ref _errMsg).FirstOrDefault();
                        if (_errCode == (int)FinanceErrorCode.NoError) {
                            _rp.Message = "Success";
                        } else {
                            _errCode = (int)FinanceErrorCode.ERR_USER_CANNOT_CREATE_APPLICATION;
                            _errMsg = FinanceErrorCode.ERR_USER_CANNOT_CREATE_APPLICATION.ToString();
                        }
                    }
                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            Logging("SetFinAppTerms", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 23.4 新增條款Log
        /// <summary>
        /// 23.4 新增條款Log
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public SetFinAppTermsLog_Rp SetFinAppTermsLog(SetFinAppTermsLogRt pRt) {
            SetFinAppTermsLog_Rp _rp = new SetFinAppTermsLog_Rp();
            string _pBaseJson = string.Empty;
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (pRt.pDataList == null || pRt.pDataList.Count == 0 || pRt.pDataList.Where(s => s.TermsVer < 0 || s.LangCode == "" || s.DialCode == "" || s.Tel == "").Any()) {
                _errCode = (int)SCMv3ErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = SCMv3ErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                        _dc.CommandTimeout = 45;


                        string _supremeEndPoint =
                            //"http://localhost:20003";
                            _dc.GetSysTableValue_ByItemCode("SUPREME_CORE_API_URL").Select(s => s.ItemValue).FirstOrDefault();

                        SetFinAppTermsLogApiRt _apiRt = new SetFinAppTermsLogApiRt()
                        {
                            BaseRequest = new BaseRequestModel()
                            {
                                MacAddress = "MacAddress",
                                IpAddr = "IpAddr",
                                Datetime = DateTime.Now,
                                UpdBy = 0,
                                LastUpdDt = null,
                                AppType = pRt.pBaseAppType,
                            },
                            Json = pRt.pDataList,
                            ActionType = "I",
                            MainCompNo = 95,
                            IsReturnRID = "Y",
                        };

                        SetFinAppTermsLog_Result _setFinAppTermsLog = RollsMary.Share.Utils.CallApi<SetFinAppTermsLog_Result>(_supremeEndPoint, "/sunsupreme/v1/AppTerms/set_fin_app_terms_log", _apiRt, 10000);
                        Logging("SetFinAppTermsLog (Supreme_SetFinAppTermsLog_core)", _now, JsonConvert.SerializeObject(_apiRt), JsonConvert.SerializeObject(_setFinAppTermsLog), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);


                        if (_setFinAppTermsLog != null) {
                            _rp.Lst = _setFinAppTermsLog.Result;
                            _rp.Message = "Success";
                        } else {
                            _errCode = (int)FinanceErrorCode.ERR_USER_CANNOT_CREATE_APPLICATION;
                            _errMsg = FinanceErrorCode.ERR_USER_CANNOT_CREATE_APPLICATION.ToString();
                        }
                    }


                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }
            }

            Logging("SetFinAppTermsLog", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;


        }
        #endregion

        #region 24.1 Setting
        /// <summary>
        /// 24.1 Setting
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetSupremeSysSettingRp GetSupremeSysSetting() {
            GetSupremeSysSettingRp _rp = new GetSupremeSysSettingRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            try {
                using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                    _dc.CommandTimeout = 45;

                    List<SupremeApp_GetSupremeSysSettingResult> _lst = _dc.SupremeApp_GetSupremeSysSetting().ToList();

                    if (_lst.Any()) {
                        _lst.ForEach(s => {
                            _rp.Lst.Add(new GetSupremeSysSettingModel() {
                                ItemCode = s.ItemCode,
                                ItemValue = s.ItemValue,
                            });
                        });
                    }
                }
            } catch (Exception _ex) {
                _errCode = (int)FinanceErrorCode.SystemFailed;
                _errMsg = _ex.Message;
            }

            Logging("GetSupremeSysSetting", _now, "", JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 24.2 Lookup
        /// <summary>
        /// 24.2 Lookup
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetSupremeLookUpRp GetSupremeLookUp() {
            GetSupremeLookUpRp _rp = new GetSupremeLookUpRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            try {
                using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                    _dc.CommandTimeout = 45;

                    List<SupremeApp_GetSupremeLookUpResult> _lst = _dc.SupremeApp_GetSupremeLookUp().ToList();

                    if (_lst.Any()) {
                        _lst.ForEach(s => {
                            _rp.Lst.Add(new GetSupremeLookUpModel() {
                                RecType = s.RecType,
                                RecCode = s.RecCode,
                                SeqNo = s.SeqNo,
                                Title = s.Title,
                            });
                        });
                    }
                }
            } catch (Exception _ex) {
                _errCode = (int)FinanceErrorCode.SystemFailed;
                _errMsg = _ex.Message;
            }

            Logging("GetSupremeLookUp", _now, "", JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 25.1 Gift 會員訊息 - 禮遇記錄功能 
        /// <summary>
        /// 25.1 Gift List
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetAgentGiftListRp GetAgentGiftList(FinAppGetAgentGiftListRt pRt) {
            GetAgentGiftListRp _rp = new GetAgentGiftListRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            try {
                using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                    _dc.CommandTimeout = 45;


                    FinAppGetAgentGiftListApiRt _apiRt = new FinAppGetAgentGiftListApiRt() {
                        BaseRequest = new BaseRequestModel() {
                            MacAddress = "MacAddress",
                            IpAddr = "IpAddr",
                            Datetime = DateTime.Now,
                            UpdBy = 0,
                            LastUpdDt = null,
                            AppType = pRt.pBaseAppType,
                        },
                        AgentCodeIn = pRt.AgentCodeIn,
                        Type = pRt.Type,
                        CurDateTime = pRt.CurDateTime,
                        IsNew = pRt.IsNew,
                        RecordFm = pRt.RecordFm,
                        RecordCount = pRt.RecordCount,
                    };


                    string _supremeEndPoint = _dc.GetSysTableValue_ByItemCode("SUPREME_CORE_API_URL").Select(s => s.ItemValue).FirstOrDefault();
                    GetAgentGiftListResult _agentsGiftList = RollsMary.Share.Utils.CallApi<GetAgentGiftListResult>(_supremeEndPoint, "/sunsupreme/v1/Booking/get_agent_gift_list", _apiRt, 10000);
                    Logging("GetAgentGiftList (Supreme_GetAgentGiftList_core)", _now, JsonConvert.SerializeObject(_apiRt), JsonConvert.SerializeObject(_agentsGiftList), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);

                    if (_agentsGiftList != null) {
                        _rp.Lst = _agentsGiftList.Result;
                        _rp.RecordCount = _agentsGiftList.RecordCount;
                        _rp.TotalCount = _agentsGiftList.TotalCount;
                    } else {
                        _errCode = (int)FinanceErrorCode.ERR_RECORD_NOT_EXIST;
                        _errMsg = FinanceErrorCode.ERR_RECORD_NOT_EXIST.ToString();
                    }
                }
            } catch (Exception _ex) {
                _errCode = (int)FinanceErrorCode.SystemFailed;
                _errMsg = _ex.Message;
            }

            Logging("GetAgentGiftList", _now, "", JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 25.2 Gift Detail 會員訊息 - 禮遇記錄功能 詳細
        /// <summary>
        /// 25.2 Gift Detail 會員訊息 - 禮遇記錄功能 詳細
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetAgentGiftByRowIDRp GetAgentGiftByRowID(GetAgentGiftByRowIDRt pRt) {
            GetAgentGiftByRowIDRp _rp = new GetAgentGiftByRowIDRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            try {
                using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                    _dc.CommandTimeout = 45;

                    GetAgentGiftByRowIDApiRt _apiRt = new GetAgentGiftByRowIDApiRt() {
                        BaseRequest = new BaseRequestModel() {
                            MacAddress = "MacAddress",
                            IpAddr = "IpAddr",
                            Datetime = DateTime.Now,
                            UpdBy = 0,
                            LastUpdDt = null,
                            AppType = pRt.pBaseAppType,
                        },
                        RowID = pRt.RowID,
                        RecType = pRt.RecType,
                    };


                    string _supremeEndPoint = _dc.GetSysTableValue_ByItemCode("SUPREME_CORE_API_URL").Select(s => s.ItemValue).FirstOrDefault();
                    GetAgentGiftByRowIDResult _agentGiftByRowID = RollsMary.Share.Utils.CallApi<GetAgentGiftByRowIDResult>(_supremeEndPoint, "/sunsupreme/v1/Booking/get_agent_gift_by_rowid", _apiRt);
                    Logging("GetAgentGiftByRowID (Supreme_GetAgentGiftByRowID_core)", _now, JsonConvert.SerializeObject(_apiRt), JsonConvert.SerializeObject(_agentGiftByRowID), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);

                    if (_agentGiftByRowID != null) {
                        _rp.Lst = _agentGiftByRowID.Result;
                    } else {
                        _errCode = (int)FinanceErrorCode.ERR_RECORD_NOT_EXIST;
                        _errMsg = FinanceErrorCode.ERR_RECORD_NOT_EXIST.ToString();
                    }
                }
            } catch (Exception _ex) {
                _errCode = (int)FinanceErrorCode.SystemFailed;
                _errMsg = _ex.Message;
            }

            Logging("GetAgentGiftByRowID", _now, "", JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }

        #endregion  

        #region 25.3 Agent Booking List 會員資訊 - 訂務記錄功能
        /// <summary>
        /// 25.3 Agent Booking List
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetAgentBookingListRp GetAgentBookingList(FinAppGetAgentBookingListRt pRt) {
            GetAgentBookingListRp _rp = new GetAgentBookingListRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            try {
                using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                    _dc.CommandTimeout = 45;

                    FinAppGetAgentBookingListApiRt _apiRt = new FinAppGetAgentBookingListApiRt() {
                        BaseRequest = new BaseRequestModel() {
                            MacAddress = "MacAddress",
                            IpAddr = "IpAddr",
                            Datetime = DateTime.Now,
                            UpdBy = 0,
                            LastUpdDt = null,
                            AppType = pRt.pBaseAppType,
                        },
                        AgentCodeIn = pRt.AgentCodeIn,
                        Type = pRt.Type,
                        IsNew = pRt.IsNew,
                        RecordFm = pRt.RecordFm,
                        RecordCount = pRt.RecordCount,
                    };


                    string _supremeEndPoint = _dc.GetSysTableValue_ByItemCode("SUPREME_CORE_API_URL").Select(s => s.ItemValue).FirstOrDefault();
                    GetAgentBookingListResult _agentsGiftList = RollsMary.Share.Utils.CallApi<GetAgentBookingListResult>(_supremeEndPoint, "/sunsupreme/v1/Booking/get_agent_booking_list", _apiRt, 10000);
                    Logging("GetAgentBookingList (Supreme_GetAgentBookingList_core)", _now, JsonConvert.SerializeObject(_apiRt), JsonConvert.SerializeObject(_agentsGiftList), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);

                    if (_agentsGiftList != null) {
                        _rp.Lst = _agentsGiftList.Result;
                        _rp.RecordCount = _agentsGiftList.RecordCount;
                        _rp.TotalCount = _agentsGiftList.TotalCount;
                    } else {
                        _errCode = (int)FinanceErrorCode.ERR_RECORD_NOT_EXIST;
                        _errMsg = FinanceErrorCode.ERR_RECORD_NOT_EXIST.ToString();
                    }
                }
            } catch (Exception _ex) {
                _errCode = (int)FinanceErrorCode.SystemFailed;
                _errMsg = _ex.Message;
            }

            Logging("GetAgentBookingList", _now, "", JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region  25.4 Get Agent Total Commission 戶口回贈顯示修改 - 總回增
        /// <summary>
        /// 25.4 Get Agent Total Commission
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetAgentTotalCommissionRp GetAgentTotalCommission(GetAgentTotalCommissionRt pRt) {
            GetAgentTotalCommissionRp _rp = new GetAgentTotalCommissionRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            try {
                using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                    _dc.CommandTimeout = 45;

                    string _supremeEndPoint = _dc.GetSysTableValue_ByItemCode("SUPREME_CORE_API_URL").Select(s => s.ItemValue).FirstOrDefault();


                    GetAgentTotalCommissionApiRt _apiRt = new GetAgentTotalCommissionApiRt() {
                        BaseRequest = new BaseRequestModel() {
                            MacAddress = "MacAddress",
                            IpAddr = "IpAddr",
                            Datetime = DateTime.Now,
                            UpdBy = 0,
                            LastUpdDt = null,
                            AppType = pRt.pBaseAppType,
                        },
                        AgentCodeIn = pRt.AgentCodeIn,
                    };

                    GetAgentTotalCommissionResult _totalCommissionList = RollsMary.Share.Utils.CallApi<GetAgentTotalCommissionResult>(_supremeEndPoint, "/sunsupreme/v1/AgentInfo/get_agent_total_commission", _apiRt, 10000);
                    Logging("GetAgentTotalCommission (Supreme_GetAgentTotalCommission_core)", _now, JsonConvert.SerializeObject(_apiRt), JsonConvert.SerializeObject(_totalCommissionList), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);

                    if (_totalCommissionList != null) {
                        _rp.Lst = _totalCommissionList.Result;
                    } else {
                        _errCode = (int)FinanceErrorCode.ERR_RECORD_NOT_EXIST;
                        _errMsg = FinanceErrorCode.ERR_RECORD_NOT_EXIST.ToString();
                    }
                }
            } catch (Exception _ex) {
                _errCode = (int)FinanceErrorCode.SystemFailed;
                _errMsg = _ex.Message;
            }

            Logging("GetAgentTotalCommission", _now, "", JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 25.5 Get Agent Commission Summary 戶口回贈顯示修改 - 概況
        /// <summary>
        /// 25.5 Get Agent Commission Summary
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        /// 
        public GetAgentCommissionSummaryRp GetAgentCommissionSummary(GetAgentCommissionSummaryRt pRt) {
            GetAgentCommissionSummaryRp _rp = new GetAgentCommissionSummaryRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            try {
                using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                    _dc.CommandTimeout = 45;

                    string _supremeEndPoint = _dc.GetSysTableValue_ByItemCode("SUPREME_CORE_API_URL").Select(s => s.ItemValue).FirstOrDefault();


                    GetAgentCommissionSummaryApiRt _apiRt = new GetAgentCommissionSummaryApiRt() {
                        BaseRequest = new BaseRequestModel() {
                            MacAddress = "MacAddress",
                            IpAddr = "IpAddr",
                            Datetime = DateTime.Now,
                            UpdBy = 0,
                            LastUpdDt = null,
                            AppType = pRt.pBaseAppType,
                        },
                        AgentCodeIn = pRt.AgentCodeIn,
                    };

                    GetAgentCommissionSummaryResult _commissionSummaryList = RollsMary.Share.Utils.CallApi<GetAgentCommissionSummaryResult>(_supremeEndPoint, "/sunsupreme/v1/AgentInfo/get_agent_commission_summary", _apiRt, 10000);
                    Logging("GetAgentCommissionSummary (Supreme_GetAgentCommissionSummary_core)", _now, JsonConvert.SerializeObject(_apiRt), JsonConvert.SerializeObject(_commissionSummaryList), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);

                    if (_commissionSummaryList != null) {
                        _rp.Lst = _commissionSummaryList.Result;
                    } else {
                        _errCode = (int)FinanceErrorCode.ERR_RECORD_NOT_EXIST;
                        _errMsg = FinanceErrorCode.ERR_RECORD_NOT_EXIST.ToString();
                    }
                }
            } catch (Exception _ex) {
                _errCode = (int)FinanceErrorCode.SystemFailed;
                _errMsg = _ex.Message;
            }

            Logging("GetAgentCommissionSummary", _now, "", JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }

        #endregion

        #region 25.6 Get Agent Commission Detail 戶口回贈顯示修改 - 詳細
        /// <summary>
        /// 25.5 Get Agent Commission Detail
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        /// 
        public GetAgentCommissionDetailRp GetAgentCommissionDetail(GetAgentCommissionDetailRt pRt) {
            GetAgentCommissionDetailRp _rp = new GetAgentCommissionDetailRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            try {
                using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                    _dc.CommandTimeout = 45;

                    string _supremeEndPoint = _dc.GetSysTableValue_ByItemCode("SUPREME_CORE_API_URL").Select(s => s.ItemValue).FirstOrDefault();


                    GetAgentCommissionDetailApiRt _apiRt = new GetAgentCommissionDetailApiRt() {
                        BaseRequest = new BaseRequestModel() {
                            MacAddress = "MacAddress",
                            IpAddr = "IpAddr",
                            Datetime = DateTime.Now,
                            UpdBy = 0,
                            LastUpdDt = null,
                            AppType = pRt.pBaseAppType,
                        },
                        AgentCodeIn = pRt.AgentCodeIn,
                        YearMth = pRt.YearMth,
                        CurrCode = pRt.CurrCode,
                    };

                    GetAgentCommissionDetailResult _commissionDetailList = RollsMary.Share.Utils.CallApi<GetAgentCommissionDetailResult>(_supremeEndPoint, "/sunsupreme/v1/AgentInfo/get_agent_commission_detail", _apiRt, 10000);
                    Logging("GetAgentCommissionDetail (Supreme_GetAgentCommissionDetail_core)", _now, JsonConvert.SerializeObject(_apiRt), JsonConvert.SerializeObject(_commissionDetailList), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);

                    if (_commissionDetailList != null) {
                        _rp.Lst = _commissionDetailList.Result;
                    } else {
                        _errCode = (int)FinanceErrorCode.ERR_RECORD_NOT_EXIST;
                        _errMsg = FinanceErrorCode.ERR_RECORD_NOT_EXIST.ToString();
                    }
                }
            } catch (Exception _ex) {
                _errCode = (int)FinanceErrorCode.SystemFailed;
                _errMsg = _ex.Message;
            }

            Logging("GetAgentCommissionDetail", _now, "", JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }


        #endregion

        #region 25.7 需求申請
        /// <summary>
        /// 25.7 需求申請
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetRequestOrderListRp GetRequestOrderList (GetRequestOrderListRt pRt) {
            GetRequestOrderListRp _rp = new GetRequestOrderListRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            try {
                using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                    _dc.CommandTimeout = 45;

                    string _supremeEndPoint =
                        //"http://localhost:20003";
                        _dc.GetSysTableValue_ByItemCode("SUPREME_CORE_API_URL").Select(s => s.ItemValue).FirstOrDefault();


                    GetRequestOrderListApiRt _apiRt = new GetRequestOrderListApiRt()
                    {
                        BaseRequest = new BaseRequestModel()
                        {
                            MacAddress = "MacAddress",
                            IpAddr = "IpAddr",
                            Datetime = DateTime.Now,
                            UpdBy = 0,
                            LastUpdDt = null,
                            AppType = pRt.pBaseAppType,
                        },
                        AgentCodeIn = pRt.AgentCodeIn,
                        DialCode = pRt.DialCode,
                        Tel = pRt.Tel,
                        ReqAgentCodeIn = pRt.ReqAgentCodeIn,
                        Type = pRt.Type

                    };

                    GetRequestOrderListResult _GetRequestOrderList = RollsMary.Share.Utils.CallApi<GetRequestOrderListResult>(_supremeEndPoint, "/sunsupreme/v1/booking/get_request_order_list", _apiRt, 10000);
                    Logging("GetRequestOrderList (Supreme_GetRequestOrderList_core)", _now, JsonConvert.SerializeObject(_apiRt), JsonConvert.SerializeObject(_GetRequestOrderList), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);

                    if (_GetRequestOrderList != null) {
                        _rp.Lst = _GetRequestOrderList.Result;
                    } else {
                        _errCode = (int)FinanceErrorCode.ERR_RECORD_NOT_EXIST;
                        _errMsg = FinanceErrorCode.ERR_RECORD_NOT_EXIST.ToString();
                    }
                }

            } catch (Exception _ex) {
                _errCode = (int)FinanceErrorCode.SystemFailed;
                _errMsg = _ex.Message;
            }

            Logging("GetRequestOrderList", _now, "", JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 26.1 Get Agent App Auth Permission 查詢戶口授權權限
        /// <summary>
        /// 26.1 Get Agent Auth Permission 查詢戶口授權權限
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public Supreme_GetAppAuthPermissionRp GetAgentAppAuthPermission(Supreme_GetAppAuthPermissionRt pRt) {
            Supreme_GetAppAuthPermissionRp _rp = new Supreme_GetAppAuthPermissionRp();

            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (string.IsNullOrEmpty(pRt.AgentCodeIn) || string.IsNullOrEmpty(pRt.DialCode) || string.IsNullOrEmpty(pRt.Tel)) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {

                        _dc.CommandTimeout = 45;

                        //get permission from dotnet core api
                        var _rt = new Supreme_GetAppAuthPermission_APIRt() {
                            BaseRequest = new BaseRequestModel() {
                                MacAddress = "MacAddress",
                                IpAddr = "IpAddr",
                                Datetime = DateTime.Now,
                                UpdBy = 0,
                                LastUpdDt = null,
                                AppType = pRt.pBaseAppType,
                            },
                            AgentCodeIn = pRt.AgentCodeIn,
                            DialCode = pRt.DialCode,
                            Tel = pRt.Tel,
                            AuthAgentCodeIn = pRt.AuthAgentCodeIn,
                            AuthDialCode = pRt.AuthDialCode,
                            AuthTel = pRt.AuthTel,
                        };
                        string _supremeEndPoint = _dc.GetSysTableValue_ByItemCode("SUPREME_CORE_API_URL").Select(s => s.ItemValue).FirstOrDefault();
                        Supreme_GetAppAuthPermissionResult _agentAuthPermission = RollsMary.Share.Utils.CallApi<Supreme_GetAppAuthPermissionResult>(_supremeEndPoint, "/sunsupreme/v1/AgentInfo/get_agent_app_auth_permission", _rt);
                        Logging("GetAgentAppAuthPermission (Supreme_GetAppAuthPermission_Core)", _now, JsonConvert.SerializeObject(_rt), JsonConvert.SerializeObject(_agentAuthPermission), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);

                        if (_agentAuthPermission != null && _agentAuthPermission.BaseRp != null && _agentAuthPermission.BaseRp.ErrCode != "0") {
                            _errCode = Int32.Parse(_agentAuthPermission.BaseRp.ErrCode);
                            _errMsg = _agentAuthPermission.BaseRp.ErrMsg;
                        } else if (_agentAuthPermission != null && _agentAuthPermission.Result != null && _agentAuthPermission.Result.Count > 0) { //have result
                            _rp.Lst = _agentAuthPermission.Result;

                        }
                    }
                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }

            }

            Logging("GetAgentAppAuthPermission", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 26.2 Set Agent App Auth Permission 更新戶口授權權限
        /// <summary>
        /// 26.1 Set Agent Auth Permission 更新戶口授權權限
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public Supreme_SetProcessAgentAuthWithPermissionRp SetAgentAppAuthPermission(Supreme_SetProcessAgentAuthWithPermission_Rt pRt) {
            Supreme_SetProcessAgentAuthWithPermissionRp _rp = new Supreme_SetProcessAgentAuthWithPermissionRp();

            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (string.IsNullOrEmpty(pRt.AgentCodeIn) || string.IsNullOrEmpty(pRt.DialCode) || string.IsNullOrEmpty(pRt.Tel) || string.IsNullOrEmpty(pRt.AuthProcessType)) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {

                        _dc.CommandTimeout = 45;

                        //get permission from dotnet core api
                        var _rt = new Supreme_SetProcessAgentAuthWithPermission_APIRt() {
                            BaseRequest = new BaseRequestModel() {
                                MacAddress = "MacAddress",
                                IpAddr = "IpAddr",
                                Datetime = DateTime.Now,
                                UpdBy = 0,
                                LastUpdDt = null,
                                AppType = pRt.pBaseAppType,
                            },
                            AgentCodeIn = pRt.AgentCodeIn,
                            DialCode = pRt.DialCode,
                            Tel = pRt.Tel,
                            AgentPermission = pRt.AgentPermission,

                            AuthAgentCodeIn = pRt.AuthAgentCodeIn,
                            AuthDialCode = pRt.AuthDialCode,
                            AuthTel = pRt.AuthTel,
                            AuthName = pRt.AuthName,
                            AuthProcessType = pRt.AuthProcessType,
                            UpdBy = pRt.UpdBy
                        };
                        string _supremeEndPoint = _dc.GetSysTableValue_ByItemCode("SUPREME_CORE_API_URL").Select(s => s.ItemValue).FirstOrDefault();
                        Supreme_SetProcessAgentAuthWithPermissionResult _agentAuthPermission = RollsMary.Share.Utils.CallApi<Supreme_SetProcessAgentAuthWithPermissionResult>(_supremeEndPoint, "/sunsupreme/v1/AgentInfo/set_agent_auth_with_permission", _rt);
                        Logging("SetAgentAppAuthPermission (Supreme_SetProcessAgentAuthWithPermissionResult_Core)", _now, JsonConvert.SerializeObject(_rt), JsonConvert.SerializeObject(_agentAuthPermission), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);

                        if (_agentAuthPermission != null && _agentAuthPermission.BaseRp != null && _agentAuthPermission.BaseRp.ErrCode != "0") {
                            _errCode = Int32.Parse(_agentAuthPermission.BaseRp.ErrCode);
                            _errMsg = _agentAuthPermission.BaseRp.ErrMsg;
                        } else if (_agentAuthPermission != null && _agentAuthPermission.Result != null && _agentAuthPermission.Result.Count > 0) { //have result
                            _rp.Lst = _agentAuthPermission.Result;

                        }
                    }
                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }

            }

            Logging("SetAgentAppAuthPermission", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 26.3 Get Agent App Auth List 查詢戶口授權列表
        /// <summary>
        /// 26.3 Get Agent App Auth List  查詢戶口授權列表
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetAgentAppAuthListRp GetAgentAppAuthList(GetAgentAppAuthList_Rt pRt) {
            GetAgentAppAuthListRp _rp = new GetAgentAppAuthListRp();

            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            if (string.IsNullOrEmpty(pRt.AgentCodeIn) || string.IsNullOrEmpty(pRt.DialCode) || string.IsNullOrEmpty(pRt.Tel)) {
                _errCode = (int)FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _errMsg = FinanceErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {

                        _dc.CommandTimeout = 45;

                        //get permission from dotnet core api
                        var _rt = new Supreme_GetAppAuthSettingList_ByTe_APIRt() {
                            BaseRequest = new BaseRequestModel() {
                                MacAddress = "MacAddress",
                                IpAddr = "IpAddr",
                                Datetime = DateTime.Now,
                                UpdBy = 0,
                                LastUpdDt = null,
                                AppType = pRt.pBaseAppType,
                            },
                            AgentCodeIn = pRt.AgentCodeIn,
                            DialCode = pRt.DialCode,
                            Tel = pRt.Tel,
                        };
                        string _supremeEndPoint = _dc.GetSysTableValue_ByItemCode("SUPREME_CORE_API_URL").Select(s => s.ItemValue).FirstOrDefault();
                        Supreme_GetAppAuthSettingList_ByTelResult _agentAuth = RollsMary.Share.Utils.CallApi<Supreme_GetAppAuthSettingList_ByTelResult>(_supremeEndPoint, "/sunsupreme/v1/AgentInfo/get_agent_app_auth_list", _rt);
                        Logging("GetAgentAppAuthList (Supreme_GetAppAuthSettingList_ByTel_Core)", _now, JsonConvert.SerializeObject(_rt), JsonConvert.SerializeObject(_agentAuth), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);

                        if (_agentAuth != null && _agentAuth.BaseRp != null && _agentAuth.BaseRp.ErrCode != "0") {
                            _errCode = Int32.Parse(_agentAuth.BaseRp.ErrCode);
                            _errMsg = _agentAuth.BaseRp.ErrMsg;
                        } else if (_agentAuth != null && _agentAuth.Result != null && _agentAuth.Result.Count > 0) { //have result
                            _rp.Lst = _agentAuth.Result;

                        }
                    }
                } catch (Exception _ex) {
                    _errCode = (int)FinanceErrorCode.SystemFailed;
                    _errMsg = _ex.Message;
                }

            }

            Logging("GetAgentAppAuthList", _now, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }
        #endregion

        #region 27.1 Set Share Article 分享廣告
        /// <summary>
        /// 27.1 Set Share Article 分享廣告
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        /// 
        public SetShareArticleRp SetShareArticle(SetShareArticleRt pRt) {
            SetShareArticleRp _rp = new SetShareArticleRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            try {
                using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                    _dc.CommandTimeout = 45;

                    string _supremeEndPoint = _dc.GetSysTableValue_ByItemCode("SUPREME_CORE_API_URL").Select(s => s.ItemValue).FirstOrDefault();


                    SetShareArticleApiRt _apiRt = new SetShareArticleApiRt() {
                        BaseRequest = new BaseRequestModel() {
                            MacAddress = "MacAddress",
                            IpAddr = "IpAddr",
                            Datetime = DateTime.Now,
                            UpdBy = 0,
                            LastUpdDt = null,
                            AppType = pRt.pBaseAppType,
                        },
                        ArticleRID = pRt.ArticleRID,
                    };

                    SetShareArticleResult _setShareArticleList = RollsMary.Share.Utils.CallApi<SetShareArticleResult>(_supremeEndPoint, "/sunsupreme/v1/Article/set_share_article", _apiRt, 10000);
                    Logging("SetShareArticle (Supreme_SetShareArticle_core)", _now, JsonConvert.SerializeObject(_apiRt), JsonConvert.SerializeObject(_setShareArticleList), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);

                    if (_setShareArticleList != null) {
                        _rp.Lst = _setShareArticleList.Result;
                    } else {
                        _errCode = (int)FinanceErrorCode.ERR_RECORD_NOT_EXIST;
                        _errMsg = FinanceErrorCode.ERR_RECORD_NOT_EXIST.ToString();
                    }
                }
            } catch (Exception _ex) {
                _errCode = (int)FinanceErrorCode.SystemFailed;
                _errMsg = _ex.Message;
            }

            Logging("SetShareArticle", _now, "", JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }

        #endregion

        #region 27.2 Set toggle like Article 分享廣告
        /// <summary>
        /// 27.2 Set toggle like Article 分享廣告
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        /// 
        public SetToggleLikeArticleRp SetToggleLikeArticle(SetToggleLikeArticleRt pRt) {
            SetToggleLikeArticleRp _rp = new SetToggleLikeArticleRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            try {
                using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                    _dc.CommandTimeout = 45;

                    string _supremeEndPoint = _dc.GetSysTableValue_ByItemCode("SUPREME_CORE_API_URL").Select(s => s.ItemValue).FirstOrDefault();


                    SetToggleLikeArticleApiRt _apiRt = new SetToggleLikeArticleApiRt() {
                        BaseRequest = new BaseRequestModel() {
                            MacAddress = "MacAddress",
                            IpAddr = "IpAddr",
                            Datetime = DateTime.Now,
                            UpdBy = 0,
                            LastUpdDt = null,
                            AppType = pRt.pBaseAppType,
                        },
                        ArticleRID = pRt.ArticleRID,
                        DialCode = pRt.DialCode,
                        Tel = pRt.Tel,
                    };

                    SetToggleLikeArticleResult _SetToggleLikeArticleList = RollsMary.Share.Utils.CallApi<SetToggleLikeArticleResult>(_supremeEndPoint, "/sunsupreme/v1/Article/set_toggle_like_article", _apiRt, 10000);
                    Logging("SetToggleLikeArticle (Supreme_SetToggleLikeArticle_core)", _now, JsonConvert.SerializeObject(_apiRt), JsonConvert.SerializeObject(_SetToggleLikeArticleList), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);

                    if (_SetToggleLikeArticleList != null) {
                        _rp.Lst = _SetToggleLikeArticleList.Result;
                    } else {
                        _errCode = (int)FinanceErrorCode.ERR_RECORD_NOT_EXIST;
                        _errMsg = FinanceErrorCode.ERR_RECORD_NOT_EXIST.ToString();
                    }
                }
            } catch (Exception _ex) {
                _errCode = (int)FinanceErrorCode.SystemFailed;
                _errMsg = _ex.Message;
            }

            Logging("SetToggleLikeArticle", _now, "", JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }

        #endregion

        #region 27.3 Get article list APP 廣告 LIST
        /// <summary>
        /// 27.3 Get article list APP 廣告 LIST
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        /// 
        public GetArticleListRp GetArticleList(GetArticleListRt pRt) {
            GetArticleListRp _rp = new GetArticleListRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            try {
                using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                    _dc.CommandTimeout = 45;

                    string _supremeEndPoint = _dc.GetSysTableValue_ByItemCode("SUPREME_CORE_API_URL").Select(s => s.ItemValue).FirstOrDefault();


                    GetArticleListApiRt _apiRt = new GetArticleListApiRt() {
                        BaseRequest = new BaseRequestModel() {
                            MacAddress = "MacAddress",
                            IpAddr = "IpAddr",
                            Datetime = DateTime.Now,
                            UpdBy = 0,
                            LastUpdDt = null,
                            AppType = pRt.pBaseAppType,
                        },
                        DialCode = pRt.DialCode,
                        Tel = pRt.Tel,
                        LangCode = pRt.LangCode,
                        Filters = pRt.Filters,
                        SortBy = pRt.SortBy,
                        PageNum = pRt.PageNum,
                        PageSize = pRt.PageSize,
                    };

                    GetArticleListResult _GetArticleListList = RollsMary.Share.Utils.CallApi<GetArticleListResult>(_supremeEndPoint, "/sunsupreme/v1/Article/get_article_list", _apiRt, 10000);
                    Logging("GetArticleList (Supreme_GetArticleList_core)", _now, JsonConvert.SerializeObject(_apiRt), JsonConvert.SerializeObject(_GetArticleListList), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);

                    if (_GetArticleListList != null) {
                        _rp.Lst = _GetArticleListList.Result;
                    } else {
                        _errCode = (int)FinanceErrorCode.ERR_RECORD_NOT_EXIST;
                        _errMsg = FinanceErrorCode.ERR_RECORD_NOT_EXIST.ToString();
                    }
                }
            } catch (Exception _ex) {
                _errCode = (int)FinanceErrorCode.SystemFailed;
                _errMsg = _ex.Message;
            }

            Logging("GetArticleList", _now, "", JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }

        #endregion

        #region 27.4 Get article by rowID APP 廣告 detail
        /// <summary>
        /// 27.4 Get article by rowID APP 廣告 detail
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        /// 
        public GetArticleByRowIDRp GetArticleByRowID(GetArticleByRowIDRt pRt) {
            GetArticleByRowIDRp _rp = new GetArticleByRowIDRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            try {
                using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                    _dc.CommandTimeout = 45;

                    string _supremeEndPoint = _dc.GetSysTableValue_ByItemCode("SUPREME_CORE_API_URL").Select(s => s.ItemValue).FirstOrDefault();


                    GetArticleByRowIDApiRt _apiRt = new GetArticleByRowIDApiRt() {
                        BaseRequest = new BaseRequestModel() {
                            MacAddress = "MacAddress",
                            IpAddr = "IpAddr",
                            Datetime = DateTime.Now,
                            UpdBy = 0,
                            LastUpdDt = null,
                            AppType = pRt.pBaseAppType,
                        },
                        DialCode = pRt.DialCode,
                        Tel = pRt.Tel,
                        LangCode = pRt.LangCode,
                        RowID = pRt.RowID,
                    };

                    GetArticleByRowIDResult _GetArticleByRowIDList = RollsMary.Share.Utils.CallApi<GetArticleByRowIDResult>(_supremeEndPoint, "/sunsupreme/v1/Article/get_article_by_rowID", _apiRt, 10000);
                    Logging("GetArticleByRowID (Supreme_GetArticleByRowID_core)", _now, JsonConvert.SerializeObject(_apiRt), JsonConvert.SerializeObject(_GetArticleByRowIDList), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);

                    if (_GetArticleByRowIDList != null) {
                        _rp.Lst = _GetArticleByRowIDList.Result;
                    } else {
                        _errCode = (int)FinanceErrorCode.ERR_RECORD_NOT_EXIST;
                        _errMsg = FinanceErrorCode.ERR_RECORD_NOT_EXIST.ToString();
                    }
                }
            } catch (Exception _ex) {
                _errCode = (int)FinanceErrorCode.SystemFailed;
                _errMsg = _ex.Message;
            }

            Logging("GetArticleByRowID", _now, "", JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }

        #endregion

        #region 27.5 Get article display by rowID APP 廣告 detail (no preview photo)
        /// <summary>
        /// 27.5 Get article display by rowID APP 廣告 detail (no preview photo)
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        /// 
        public GetArticleByRowIDRp GetArticleDisplayByRowID(GetArticleByRowIDRt pRt) {
            GetArticleByRowIDRp _rp = new GetArticleByRowIDRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            try {
                using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                    _dc.CommandTimeout = 45;

                    string _supremeEndPoint = _dc.GetSysTableValue_ByItemCode("SUPREME_CORE_API_URL").Select(s => s.ItemValue).FirstOrDefault();


                    GetArticleByRowIDApiRt _apiRt = new GetArticleByRowIDApiRt() {
                        BaseRequest = new BaseRequestModel() {
                            MacAddress = "MacAddress",
                            IpAddr = "IpAddr",
                            Datetime = DateTime.Now,
                            UpdBy = 0,
                            LastUpdDt = null,
                            AppType = pRt.pBaseAppType,
                        },
                        DialCode = pRt.DialCode,
                        Tel = pRt.Tel,
                        LangCode = pRt.LangCode,
                        RowID = pRt.RowID,
                    };

                    GetArticleByRowIDResult _GetArticleDisplayByRowIDList = RollsMary.Share.Utils.CallApi<GetArticleByRowIDResult>(_supremeEndPoint, "/sunsupreme/v1/Article/get_article_display_by_rowID", _apiRt, 10000);
                    Logging("GetArticleDisplayByRowID (Supreme_GetArticleDisplayByRowID_core)", _now, JsonConvert.SerializeObject(_apiRt), JsonConvert.SerializeObject(_GetArticleDisplayByRowIDList), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);

                    if (_GetArticleDisplayByRowIDList != null) {
                        _rp.Lst = _GetArticleDisplayByRowIDList.Result;
                    } else {
                        _errCode = (int)FinanceErrorCode.ERR_RECORD_NOT_EXIST;
                        _errMsg = FinanceErrorCode.ERR_RECORD_NOT_EXIST.ToString();
                    }
                }
            } catch (Exception _ex) {
                _errCode = (int)FinanceErrorCode.SystemFailed;
                _errMsg = _ex.Message;
            }

            Logging("GetArticleDisplayByRowID", _now, "", JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }

        #endregion

        #region 27.6 Get article doc file APP 廣告 媒體 
        /// <summary>
        /// 27.6 Get article doc file APP 廣告 媒體 
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        /// 
        public GetArticleDocFileRp GetArticleDocFile(GetArticleDocFileRt pRt) {
            GetArticleDocFileRp _rp = new GetArticleDocFileRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            try {
                using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                    _dc.CommandTimeout = 45;

                    string _supremeEndPoint = _dc.GetSysTableValue_ByItemCode("SUPREME_CORE_API_URL").Select(s => s.ItemValue).FirstOrDefault();


                    GetArticleDocFileApiRt _apiRt = new GetArticleDocFileApiRt() {
                        BaseRequest = new BaseRequestModel() {
                            MacAddress = "MacAddress",
                            IpAddr = "IpAddr",
                            Datetime = DateTime.Now,
                            UpdBy = 0,
                            LastUpdDt = null,
                            AppType = pRt.pBaseAppType,
                        },
                        FullName = pRt.FullName,
                       
                    };

                    GetArticleDocFileResult _GetArticleDocFileList = RollsMary.Share.Utils.CallApi<GetArticleDocFileResult>(_supremeEndPoint, "/sunsupreme/v1/Article/get_article_doc_file", _apiRt, 10000);
                    Logging("GetArticleDocFile (Supreme_GetArticleDocFile_core)", _now, JsonConvert.SerializeObject(_apiRt), JsonConvert.SerializeObject(_GetArticleDocFileList), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);

                    if (_GetArticleDocFileList != null) {
                        _rp.Lst = _GetArticleDocFileList.Result;
                    } else {
                        _errCode = (int)FinanceErrorCode.ERR_RECORD_NOT_EXIST;
                        _errMsg = FinanceErrorCode.ERR_RECORD_NOT_EXIST.ToString();
                    }
                }
            } catch (Exception _ex) {
                _errCode = (int)FinanceErrorCode.SystemFailed;
                _errMsg = _ex.Message;
            }

            Logging("GetArticleDocFile", _now, "", JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }

        #endregion

        #region 28.1 Get Supreme Contact Us List 聯絡我們
        /// <summary>
        /// 28.1 Get Supreme Contact Us List 聯絡我們
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        /// 
        public GetSupremeContactUsListRp GetSupremeContactUsList(GetSupremeContactUsListRt pRt) {
            GetSupremeContactUsListRp _rp = new GetSupremeContactUsListRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            try {
                using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                    _dc.CommandTimeout = 45;

                    string _supremeEndPoint = //"http://localhost:20003";
                     _dc.GetSysTableValue_ByItemCode("SUPREME_CORE_API_URL").Select(s => s.ItemValue).FirstOrDefault();


                    GetSupremeContactUsListApiRt _apiRt = new GetSupremeContactUsListApiRt()
                    {
                        BaseRequest = new BaseRequestModel()
                        {
                            MacAddress = "MacAddress",
                            IpAddr = "IpAddr",
                            Datetime = DateTime.Now,
                            UpdBy = 0,
                            LastUpdDt = null,
                            AppType = pRt.pBaseAppType,
                        },
                        LangCode = pRt.LangCode,

                    };

                    GetSupremeContactUsListResult _GetSupremeContactUsList = RollsMary.Share.Utils.CallApi<GetSupremeContactUsListResult>(_supremeEndPoint, "/sunsupreme/v1/Master/get_supreme_contact_us_list", _apiRt, 10000);
                    Logging("GetSupremeContactUsList (Supreme_GetSupremeContactUsList_core)", _now, JsonConvert.SerializeObject(_apiRt), JsonConvert.SerializeObject(_GetSupremeContactUsList), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);

                    if (_GetSupremeContactUsList != null) {
                        _rp.Lst = _GetSupremeContactUsList.Result;
                        _rp.message = "Success";
                    } else {
                        _errCode = (int)FinanceErrorCode.ERR_RECORD_NOT_EXIST;
                        _errMsg = FinanceErrorCode.ERR_RECORD_NOT_EXIST.ToString();
                    }
                }
            } catch (Exception _ex) {
                _errCode = (int)FinanceErrorCode.SystemFailed;
                _errMsg = _ex.Message;
            }

            Logging("GetSupremeContactUsList", _now, "", JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }

        #endregion

        #region 29.1 Get Limo Recent Check Point List  訂車 出發地/目的地 - 搜尋
        /// <summary>
        /// 29.1 Get Limo Recent Check Point List  訂車 出發地/目的地 - 搜尋
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        /// 
        public GetLimoRecentCheckPointListRp GetLimoRecentCheckPointList(GetLimoRecentCheckPointListRt pRt) {
            GetLimoRecentCheckPointListRp _rp = new GetLimoRecentCheckPointListRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            try {
                using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                    _dc.CommandTimeout = 45;

                    string _supremeEndPoint = _dc.GetSysTableValue_ByItemCode("SUPREME_CORE_API_URL").Select(s => s.ItemValue).FirstOrDefault();


                    GetLimoRecentCheckPointListApiRt _apiRt = new GetLimoRecentCheckPointListApiRt() {
                        BaseRequest = new BaseRequestModel() {
                            MacAddress = "MacAddress",
                            IpAddr = "IpAddr",
                            Datetime = DateTime.Now,
                            UpdBy = 0,
                            LastUpdDt = null,
                            AppType = pRt.pBaseAppType,
                        },
                        DialCode = pRt.DialCode,
                        Tel = pRt.Tel,

                    };

                    GetLimoRecentCheckPointListResult _GetLimoRecentCheckPointList = RollsMary.Share.Utils.CallApi<GetLimoRecentCheckPointListResult>(_supremeEndPoint, "/sunsupreme/v1/Limo/get_limo_recent_check_point_list", _apiRt, 10000);
                    Logging("GetLimoRecentCheckPointList (Supreme_GetLimoRecentCheckPointList_core)", _now, JsonConvert.SerializeObject(_apiRt), JsonConvert.SerializeObject(_GetLimoRecentCheckPointList), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);

                    if (_GetLimoRecentCheckPointList != null) {
                        _rp.Lst = _GetLimoRecentCheckPointList.Result;
                    } else {
                        _errCode = (int)FinanceErrorCode.ERR_RECORD_NOT_EXIST;
                        _errMsg = FinanceErrorCode.ERR_RECORD_NOT_EXIST.ToString();
                    }
                }
            } catch (Exception _ex) {
                _errCode = (int)FinanceErrorCode.SystemFailed;
                _errMsg = _ex.Message;
            }

            Logging("GetLimoRecentCheckPointList", _now, "", JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }

        #endregion

        #region 29.2 Set Supreme Search History  訂車 出發地/目的地 - 搜尋記錄
        /// <summary>
        /// 29.2 Set Supreme Search History  訂車 出發地/目的地 - 搜尋記錄
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        /// 
        public SetSupremeSearchHistoryRp SetSupremeSearchHistory(SetSupremeSearchHistoryRt pRt) {
            SetSupremeSearchHistoryRp _rp = new SetSupremeSearchHistoryRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            try {
                using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                    _dc.CommandTimeout = 45;

                    string _supremeEndPoint = _dc.GetSysTableValue_ByItemCode("SUPREME_CORE_API_URL").Select(s => s.ItemValue).FirstOrDefault();


                    SetSupremeSearchHistoryApiRt _apiRt = new SetSupremeSearchHistoryApiRt() {
                        BaseRequest = new BaseRequestModel() {
                            MacAddress = "MacAddress",
                            IpAddr = "IpAddr",
                            Datetime = DateTime.Now,
                            UpdBy = 0,
                            LastUpdDt = null,
                            AppType = pRt.pBaseAppType,
                        },
                        Json = pRt.Json,
                        

                    };

                    SetSupremeSearchHistoryResult _SetSupremeSearchHistoryList = RollsMary.Share.Utils.CallApi<SetSupremeSearchHistoryResult>(_supremeEndPoint, "/sunsupreme/v1/Master/set_search_history", _apiRt, 10000);
                    Logging("SetSupremeSearchHistory (Supreme_SetSupremeSearchHistory_core)", _now, JsonConvert.SerializeObject(_apiRt), JsonConvert.SerializeObject(_SetSupremeSearchHistoryList), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);

                    if (_SetSupremeSearchHistoryList != null) {
                        _rp.Lst = _SetSupremeSearchHistoryList.Result;
                    } else {
                        _errCode = (int)FinanceErrorCode.ERR_RECORD_NOT_EXIST;
                        _errMsg = FinanceErrorCode.ERR_RECORD_NOT_EXIST.ToString();
                    }
                }
            } catch (Exception _ex) {
                _errCode = (int)FinanceErrorCode.SystemFailed;
                _errMsg = _ex.Message;
            }

            Logging("SetSupremeSearchHistory", _now, "", JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }

        #endregion

        #region 29.3 Set Supreme Update Limo Status  訂車 更改limo order status
        /// <summary>
        /// 29.3 Set Supreme Update Limo Status  訂車 更改limo order status
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        /// 
        public SetUpdateLimoStatusRp Supreme_SetUpdateLimoStatus(SetUpdateLimoStatusRt pRt) {
            SetUpdateLimoStatusRp _rp = new SetUpdateLimoStatusRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            try {
                using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                    _dc.CommandTimeout = 45;

                    string _supremeEndPoint = //"http://localhost:20003";
                           _dc.GetSysTableValue_ByItemCode("SUPREME_CORE_API_URL").Select(s => s.ItemValue).FirstOrDefault();


                    SetUpdateLimoStatusApiRt _apiRt = new SetUpdateLimoStatusApiRt()
                    {
                        BaseRequest = new BaseRequestModel()
                        {
                            MacAddress = "MacAddress",
                            IpAddr = "IpAddr",
                            Datetime = DateTime.Now,
                            UpdBy = 0,
                            LastUpdDt = null,
                            AppType = pRt.pBaseAppType,
                        },
                        OrderRID = pRt.OrderRID,
                        LimoStatus = pRt.LimoStatus,
                    };

                    SetUpdateLimoStatusResult _SetUpdateLimoStatusList = RollsMary.Share.Utils.CallApi<SetUpdateLimoStatusResult>(_supremeEndPoint, "/sunsupreme/v1/Limo/set_update_limo_status", _apiRt, 10000);
                    Logging("SetUpdateLimoStatus (Supreme_SetUpdateLimoStatus_core)", _now, JsonConvert.SerializeObject(_apiRt), JsonConvert.SerializeObject(_SetUpdateLimoStatusList), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);

                    if (_SetUpdateLimoStatusList != null) {
                        _rp.Lst = _SetUpdateLimoStatusList.Result;
                    } else {
                        _errCode = (int)FinanceErrorCode.ERR_RECORD_NOT_EXIST;
                        _errMsg = FinanceErrorCode.ERR_RECORD_NOT_EXIST.ToString();
                    }
                }
            } catch (Exception _ex) {
                _errCode = (int)FinanceErrorCode.SystemFailed;
                _errMsg = _ex.Message;
            }

            Logging("SetUpdateLimoStatus", _now, "", JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }

        #endregion

        #region 29.4 Get Limo Check Point List  訂車 出發地/目的地 list
        /// <summary>
        /// 29.4 Get Limo Check Point List  訂車 出發地/目的地 list
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        /// 
        public GetLimoCheckPointListRp GetLimoCheckPointList(GetLimoCheckPointListRt pRt) {
            GetLimoCheckPointListRp _rp = new GetLimoCheckPointListRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            try {
                using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                    _dc.CommandTimeout = 45;

                    string _supremeEndPoint = _dc.GetSysTableValue_ByItemCode("SUPREME_CORE_API_URL").Select(s => s.ItemValue).FirstOrDefault();


                    GetLimoCheckPointListApiRt _apiRt = new GetLimoCheckPointListApiRt() {
                        BaseRequest = new BaseRequestModel() {
                            MacAddress = "MacAddress",
                            IpAddr = "IpAddr",
                            Datetime = DateTime.Now,
                            UpdBy = 0,
                            LastUpdDt = null,
                            AppType = pRt.pBaseAppType,
                        },

                    };

                    GetLimoCheckPointListResult _GetLimoCheckPointList = RollsMary.Share.Utils.CallApi<GetLimoCheckPointListResult>(_supremeEndPoint, "/sunsupreme/v1/Limo/get_limo_check_point_list", _apiRt, 10000);
                    Logging("GetLimoCheckPointList (Supreme_GetLimoCheckPointList_core)", _now, JsonConvert.SerializeObject(_apiRt), JsonConvert.SerializeObject(_GetLimoCheckPointList), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);

                    if (_GetLimoCheckPointList != null) {
                        _rp.Lst = _GetLimoCheckPointList.Result;
                    } else {
                        _errCode = (int)FinanceErrorCode.ERR_RECORD_NOT_EXIST;
                        _errMsg = FinanceErrorCode.ERR_RECORD_NOT_EXIST.ToString();
                    }
                }
            } catch (Exception _ex) {
                _errCode = (int)FinanceErrorCode.SystemFailed;
                _errMsg = _ex.Message;
            }

            Logging("GetLimoCheckPointList", _now, "", JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }

        #endregion

        #region 29.5 Clear Limo Redis  訂車 清redis
        /// <summary>
        /// 29.5 Clear Limo Redis  訂車 清redis
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        /// 
        public ClearLimoPointRedisRp ClearLimoPointRedis(ClearLimoPointRedisRt pRt) {
            ClearLimoPointRedisRp _rp = new ClearLimoPointRedisRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            try {
                using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                    _dc.CommandTimeout = 45;

                    string _supremeEndPoint = _dc.GetSysTableValue_ByItemCode("SUPREME_CORE_API_URL").Select(s => s.ItemValue).FirstOrDefault();


                    ClearLimoPointRedisApiRt _apiRt = new ClearLimoPointRedisApiRt() {
                        BaseRequest = new BaseRequestModel() {
                            MacAddress = "MacAddress",
                            IpAddr = "IpAddr",
                            Datetime = DateTime.Now,
                            UpdBy = 0,
                            LastUpdDt = null,
                            AppType = pRt.pBaseAppType,
                        },

                    };

                    ClearLimoPointRedisResult _ClearLimoPointRedis = RollsMary.Share.Utils.CallApi<ClearLimoPointRedisResult>(_supremeEndPoint, "/sunsupreme/v1/Limo/clear_limo_point_redis", _apiRt, 10000);
                    Logging("ClearLimoPointRedis (Supreme_ClearLimoPointRedis_core)", _now, JsonConvert.SerializeObject(_apiRt), JsonConvert.SerializeObject(_ClearLimoPointRedis), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);

                    if (_ClearLimoPointRedis != null) {
                        _rp.Lst = _ClearLimoPointRedis.Result;
                    } else {
                        _errCode = (int)FinanceErrorCode.ERR_RECORD_NOT_EXIST;
                        _errMsg = FinanceErrorCode.ERR_RECORD_NOT_EXIST.ToString();
                    }
                }
            } catch (Exception _ex) {
                _errCode = (int)FinanceErrorCode.SystemFailed;
                _errMsg = _ex.Message;
            }

            Logging("ClearLimoPointRedis", _now, "", JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }

        #endregion

        #region 29.6 Get Limo Order By RowID   訂車 訂車記錄 By RowID
        /// <summary>
        /// 29.6 Get Limo Order By RowID   訂車 訂車記錄 By RowID
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        /// 
        public GetLimoOrder_ByRowIDRp GetLimoOrder_ByRowID(GetLimoOrder_ByRowIDRt pRt) {
            GetLimoOrder_ByRowIDRp _rp = new GetLimoOrder_ByRowIDRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            try {
                using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                    _dc.CommandTimeout = 45;

                    string _supremeEndPoint =// "http://localhost:20003";
                      _dc.GetSysTableValue_ByItemCode("SUPREME_CORE_API_URL").Select(s => s.ItemValue).FirstOrDefault();


                    GetLimoOrder_ByRowIDApiRt _apiRt = new GetLimoOrder_ByRowIDApiRt()
                    {
                        BaseRequest = new BaseRequestModel()
                        {
                            MacAddress = "MacAddress",
                            IpAddr = "IpAddr",
                            Datetime = DateTime.Now,
                            UpdBy = 0,
                            LastUpdDt = null,
                            AppType = pRt.pBaseAppType,
                        },
                        RowID = pRt.RowID,

                    };

                    GetLimoOrder_ByRowIDResult _GetLimoOrder_ByRowID = RollsMary.Share.Utils.CallApi<GetLimoOrder_ByRowIDResult>(_supremeEndPoint, "/sunsupreme/v1/Limo/get_limo_order_by_rowid", _apiRt, 10000);
                    Logging("GetLimoOrder_ByRowID (Supreme_GetLimoOrder_ByRowID_core)", _now, JsonConvert.SerializeObject(_apiRt), JsonConvert.SerializeObject(_GetLimoOrder_ByRowID), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);

                    if (_GetLimoOrder_ByRowID != null) {
                        _rp.Lst = _GetLimoOrder_ByRowID.Result;
                    } else {
                        _errCode = (int)FinanceErrorCode.ERR_RECORD_NOT_EXIST;
                        _errMsg = FinanceErrorCode.ERR_RECORD_NOT_EXIST.ToString();
                    }
                }
            } catch (Exception _ex) {
                _errCode = (int)FinanceErrorCode.SystemFailed;
                _errMsg = _ex.Message;
            }

            Logging("GetLimoOrder_ByRowID", _now, "", JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }

        #endregion

        #region 29.7 Set Cancel Limo Order 取消訂車
        /// <summary>
        /// 29.7 Set Cancel Limo Order 取消訂車
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        /// 
        public SetCancelLimoOrderRp SetCancelLimoOrder(SetCancelLimoOrderRt pRt) {
            SetCancelLimoOrderRp _rp = new SetCancelLimoOrderRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            try {
                using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                    _dc.CommandTimeout = 45;

                    string _supremeEndPoint = //"http://localhost:20003";
                           _dc.GetSysTableValue_ByItemCode("SUPREME_CORE_API_URL").Select(s => s.ItemValue).FirstOrDefault();


                    SetCancelLimoOrderApiRt _apiRt = new SetCancelLimoOrderApiRt()
                    {
                        BaseRequest = new BaseRequestModel()
                        {
                            MacAddress = "MacAddress",
                            IpAddr = "IpAddr",
                            Datetime = DateTime.Now,
                            UpdBy = 0,
                            LastUpdDt = null,
                            AppType = pRt.pBaseAppType,
                        },
                        OrderRid = pRt.OrderRid,
                        RowID = pRt.RowID,
                    };

                    SetCancelLimoOrderResult _SetCancelLimoOrder = RollsMary.Share.Utils.CallApi<SetCancelLimoOrderResult>(_supremeEndPoint, "/sunsupreme/v1/Limo/setCancelLimoOrder", _apiRt, 10000);
                    Logging("SetCancelLimoOrder (Supreme_SetCancelLimoOrder_core)", _now, JsonConvert.SerializeObject(_apiRt), JsonConvert.SerializeObject(_SetCancelLimoOrder), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);

                    if (_SetCancelLimoOrder != null) {
                        _rp.Lst = _SetCancelLimoOrder.Result;
                    } else {
                        _errCode = (int)FinanceErrorCode.ERR_RECORD_NOT_EXIST;
                        _errMsg = FinanceErrorCode.ERR_RECORD_NOT_EXIST.ToString();
                    }
                }
            } catch (Exception _ex) {
                _errCode = (int)FinanceErrorCode.SystemFailed;
                _errMsg = _ex.Message;
            }

            Logging("SetCancelLimoOrder", _now, "", JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }

        #endregion

        #region 29.8 Set Process Limo Order 訂車
        /// <summary>
        /// 29.8 Set Process Limo Order 訂車
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        /// 
        public SetProcessLimoRp SetProcessLimo(SetProcessLimoRt pRt) {
            SetProcessLimoRp _rp = new SetProcessLimoRp();
            DateTime _now = DateTime.UtcNow;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            try {
                using (Finance_SUNERPDataContext _dc = new Finance_SUNERPDataContext(__cs)) {
                    _dc.CommandTimeout = 45;

                    string _supremeEndPoint = //"http://localhost:20003";
                           _dc.GetSysTableValue_ByItemCode("SUPREME_CORE_API_URL").Select(s => s.ItemValue).FirstOrDefault();


                    SetProcessLimoApiRt _apiRt = new SetProcessLimoApiRt()
                    {
                        BaseRequest = new BaseRequestModel()
                        {
                            MacAddress = "MacAddress",
                            IpAddr = "IpAddr",
                            Datetime = DateTime.Now,
                            UpdBy = 0,
                            LastUpdDt = null,
                            AppType = pRt.pBaseAppType,
                        },
                        ContactName = pRt.ContactName,
                        Gender = pRt.Gender,
                        Data = pRt.Data,
                        DtlData = pRt.DtlData
                    };

                    SetProcessLimoResult _SetProcessLimo = RollsMary.Share.Utils.CallApi<SetProcessLimoResult>(_supremeEndPoint, "/sunsupreme/v1/Limo/SetProcessLimo", _apiRt, 10000);
                    Logging("SetProcessLimo (Supreme_SetProcessLimo_core)", _now, JsonConvert.SerializeObject(_apiRt), JsonConvert.SerializeObject(_SetProcessLimo), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);

                    if (_SetProcessLimo != null) {
                        _rp.Lst = _SetProcessLimo.Result;
                    } else {
                        _errCode = (int)FinanceErrorCode.ERR_RECORD_NOT_EXIST;
                        _errMsg = FinanceErrorCode.ERR_RECORD_NOT_EXIST.ToString();
                    }
                }
            } catch (Exception _ex) {
                _errCode = (int)FinanceErrorCode.SystemFailed;
                _errMsg = _ex.Message;
            }

            Logging("SetProcessLimo", _now, "", JsonConvert.SerializeObject(_rp), _errCode == 0 ? 200 : 400, 0, "", _errCode, _errMsg);
            InspectError(_errCode, _errMsg);
            return _rp;
        }

        #endregion
    }
}
