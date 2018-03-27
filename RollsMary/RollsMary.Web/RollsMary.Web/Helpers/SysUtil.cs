using System;
using System.Linq;
using System.Collections.Generic;
using System.Text;
using System.Data;
using System.IO;
using System.Collections;
using System.Reflection;
using System.Diagnostics;
using System.Web.Security;
using System.Web;
using Newtonsoft.Json;
using RollsMary.Data.DataContext.StaticSysContext;
using System.Collections.Specialized;
using RollsMary.Web.Models;
using RollsMary.Data.RequestModels.WebApi;

namespace RollsMary.Web.Helpers {
    public class SysUtil {
        public const string SysAppName = "Rollex";
        public const string LogDefaultDir = "Log";
        public const string LogNotToDBAddDir = "NotToDB";      
        public const string SuncityToCaliSystemId = "ACSRollex2RollexApi";
        public const string SuncityToCaliLicenseKey = "slkdmf-skas-1892363-ksajhdads-d8hdgfk";
        public const string CaliToSuncitySystemId = "ACSRollex2RollexApi";
        public const string CaliToSuncityLIcenseKey = "slkdmf-skas-1892363-ksajhdads-d8hdgfk";
        public const int FromUOCompNo = 99;
        public const int FromCRMCompNo = 98;

        private static string m_CurrentPath;
        private static string __logReturnMsg;
        public static string LogReturnMsg {
            get { return __logReturnMsg; }
        }
        /// <summary>
        /// path
        /// </summary>
        public static string CurrentPath {
            get {
                // m_CurrentPath = Directory.GetCurrentDirectory();
                m_CurrentPath = HttpContext.Current.Server.MapPath("~/");
                return m_CurrentPath;
            }
        }

        public static string GetWebConfigValue(string pName) {
            string _rtn = string.Empty;
            if (System.Configuration.ConfigurationManager.AppSettings[pName] != null) {
                _rtn = System.Configuration.ConfigurationManager.AppSettings[pName].ToString();
            }

            return _rtn;
        }

        /// <summary>
        /// file
        /// </summary>
        /// <param name="pAddPath"></param>
        /// <param name="pContext"></param>
        /// <param name="pMsg"></param>
        /// <returns></returns>
        public static bool WriteTextToFile(string pFile, string pContext, ref string pMsg) {

            try {
                bool _isExistFile = File.Exists(pFile);
                if (!_isExistFile) {
                    string _path = string.Format("{0}{1}", SysUtil.CurrentPath, LogDefaultDir);

                    if (!Directory.Exists(_path)) {
                        Directory.CreateDirectory(_path);
                    }

                }

                //write
                using (StreamWriter sw = new StreamWriter(pFile, _isExistFile)) {
                    sw.WriteLine(pContext);
                    return true;
                }
            } catch (Exception ex) {
                pMsg = ex.Message;
            }
            return false;
        }
        //        
        public static bool WriteEvtLog(string pType, string pSource, Exception pEx) {
            return WriteEvtLog(pType, pSource, pEx, "");
        }

        public static bool WriteEvtLog(string pType, string pSource, Exception pEx, string pParam) {
            string pMsg = pEx.Source + "\r\n" + pEx.Message + "\r\n" + (pEx.InnerException == null ? "" : (pEx.InnerException.Message + "\r\n")) + pEx.StackTrace;
            return WriteEvtLog(pType, pSource, pMsg, pParam);
        }

        public static bool WriteEvtLog(string pType, string pSource, string pMsg) {
            return WriteEvtLog(pType, pSource, pMsg, "");
        }

        public static bool WriteEvtLog(string pType, string pSource, string pMsg, string pParam) {
            bool __isWriteError = false;
            string _loginName = string.Empty;
            try {
                if (HttpContext.Current != null && HttpContext.Current.User != null && HttpContext.Current.User.Identity.IsAuthenticated) _loginName = HttpContext.Current.User.Identity.Name;
            } catch { }
            //write to db

            try {
                __logReturnMsg = string.Empty;
                if (!string.IsNullOrEmpty(pParam)) pParam = "\r\n[Param] " + pParam;
                pMsg = pSource + "\r\n" + pMsg + pParam;
                WriteLogEvtToFile(pType, pMsg, _loginName);
                WriteLogEvtToFile(pType, pMsg, _loginName, LogNotToDBAddDir + (pType == "error" ? "" : pType));
                __isWriteError = true;
            } catch { }
            return !__isWriteError;
        }

        private static void WriteLogEvtToEntry(string pType, string pMsg, string pUser) {
            string _errMsg = pUser + "\r\n" + pMsg;

            if (!EventLog.SourceExists(SysAppName)) {
                EventLog.CreateEventSource(SysAppName, SysAppName + "ErrLog");
            }
            System.Diagnostics.EventLog _eventLog = new System.Diagnostics.EventLog();
            _eventLog.Source = SysAppName;
            _eventLog.WriteEntry(_errMsg, System.Diagnostics.EventLogEntryType.Error);
        }
        private static void WriteLogEvtToFile(string pType, string pMsg, string pUser) {
            string pAddDic = string.Empty;
            WriteLogEvtToFile(pType, pMsg, pUser, pAddDic);
        }
        private static void WriteLogEvtToFile(string pType, string pMsg, string pUser, string pAddDir) {
            try {
                //file
                string _timeInfo = string.Format("{0:yyyy-MM-dd H:mm:ss}", DateTime.UtcNow.AddHours(8));
                string _context = string.Format("{0} {1} / User:{2} / {3}", _timeInfo, pType, pUser, pMsg);

                string _file = CreateEvtLogFile(DateTime.UtcNow.AddHours(8), pAddDir);
                bool _isExistFile = File.Exists(_file);
                if (!_isExistFile) {
                    string _path = string.Format("{0}{1}", SysUtil.CurrentPath, LogDefaultDir + pAddDir);

                    if (!Directory.Exists(_path)) {
                        Directory.CreateDirectory(_path);
                    }
                }
                using (StreamWriter sw = new StreamWriter(_file, _isExistFile)) {
                    string _minTimeInfo = string.Format("{0:H:mm}", DateTime.UtcNow.AddHours(8));
                    string _spaceLine = "\r\n---------------" + _minTimeInfo + "---------------------------------------------------\r\n";
                    sw.WriteLine(_spaceLine);
                    sw.WriteLine(_context);
                }
            } catch {

            }
        }

        public static string CreateEvtLogFile(DateTime _dt, string pAddDir) {
            string _fileName = string.Format("LogEvt{0}{1:yyyy-MM-dd}.txt", pAddDir, _dt);
            string _file = string.Format("{0}{1}\\{2}", SysUtil.CurrentPath, LogDefaultDir + pAddDir, _fileName);
            return _file;
        }

        public static void WriteWcfErrorLogWithException(Exception pEx, string pFormId, object obj) {
            string param = (obj == null) ? string.Empty : JsonConvert.SerializeObject(obj);
            WriteWcfErrorLogWithException(pEx, pFormId, param);
        }

        public static void WriteWcfErrorLogWithException(Exception pEx, string pFormId, string param) {
            string _errorMsg = GetErrorMsg(pEx) + param ?? string.Empty;
            try {
                string _msg = String.Empty;
                int? _return = -1;
                using (StaticSysDataContext _db = new StaticSysDataContext()) {
                    _db.WriteErrorLog(-1, -1, pFormId, _errorMsg, ref _return, ref _msg);
                }
            }
            catch (Exception ex) {
            }
            throw new Exception(pEx.Message);
        }

        public static void WriteWcfErrorLog(Exception pEx, string pFormId, string param) {
            string _errorMsg = GetErrorMsg(pEx) + param ?? string.Empty;
            try {
                string _msg = String.Empty;
                int? _return = -1;
                using (StaticSysDataContext _db = new StaticSysDataContext()) {
                    _db.WriteErrorLog(-1, -1, pFormId, _errorMsg, ref _return, ref _msg);
                }
            }
            catch (Exception ex) {
            }
        }

        public static void WriteErrorLog(int? pMainCompNo, int? pCompNo, string pFormId, string pError) {
            try {
                string _msg = String.Empty;
                int? _return = -1;
                using (StaticSysDataContext _db = new StaticSysDataContext()) {
                    _db.WriteErrorLog(pMainCompNo, pCompNo, pFormId, pError, ref _return, ref _msg);
                }
            }
            catch (Exception ex) {
            }
        }

        public static string GetErrorMsg(Exception pEx) {
            string _errorMsg = pEx.Source + pEx.Message + pEx.StackTrace;
            if (pEx.InnerException != null) {
                _errorMsg += pEx.InnerException.Message;
                if (pEx.InnerException.InnerException != null) {
                    _errorMsg += pEx.InnerException.InnerException.Message;
                    if (pEx.InnerException.InnerException.InnerException != null) {
                        _errorMsg += pEx.InnerException.InnerException.InnerException.Message;
                    }
                }
            }
            return _errorMsg;
        }
        
        public static bool GetIsLogForTest() {
            try {
                string _isLogForTest = SysUtil.GetWebConfigValue("IsLogForTest");
                if (_isLogForTest != null && _isLogForTest.Trim().ToLower() == "true") {
                    return true;
                }

            } catch (Exception ex) {
            }
            return false;
        }

        public static string XmlResponse(ApiUOResult _result, bool pHaveLicence = true) {
            string _responseStr = string.Empty;
            HttpResponse _resp = HttpContext.Current.Response;
            _resp.ContentType = "text/xml";
            _resp.ContentEncoding = System.Text.Encoding.UTF8;
            _responseStr += "<?xml version=\"1.0\" encoding=\"UTF-8\"?>";
            _responseStr += "<ResultSet>";
            if (pHaveLicence) {
                _responseStr += "<ResponseCode>" + _result.wResponseCode + "</ResponseCode>";
                if (_result.wResponseCode == "0") {
                    _responseStr += "<ErrorCode>" + _result.wErrorCode + "</ErrorCode>";
                    _responseStr += "<Message>" + _result.wMessage + "</Message>";
                }
                else {
                    // 存碼查詢
                    if (_result.wStoreChip != null) _responseStr += "<Chips>" + _result.wStoreChip + "</Chips>";
                    if (_result.wStoreCashChip != null) _responseStr += "<Cashchips>" + _result.wStoreCashChip + "</Cashchips>";
                    // 卡交易接口, 禮品卡更新區號和手提號碼接口, 代理修改密碼接口, 代理卡號修改接口
                    // 遊澳卡系統記錄 (交易編號)
                    if (!string.IsNullOrEmpty(_result.wTxID)) _responseStr += "<TxNo>" + _result.wTxID + "</TxNo>";
                    // 佣金總數查詢, X線Z線傭金查詢
                    if (_result.wCommAmt != null) {
                        _responseStr += "<Data>";
                        _responseStr += "<yong>" + _result.wCommAmt + "</yong>";
                        _responseStr += "</Data>";
                    }
                    // 食額查詢
                    if (_result.DrinkCollect != null) {
                        _responseStr += "<Data>";
                        _responseStr += "<agents>";
                        // loop for agent and Company
                        foreach (ApiUOAgentDrinkLst _agent in _result.DrinkCollect.GroupBy(q => q.wAgentCode).Select(g => g.FirstOrDefault())
                                    .Select(z => new ApiUOAgentDrinkLst() { wAgentCodeIn = z.wAgentCodeIn, wAgentCode = z.wAgentCode })) {
                            _responseStr += "<agent>";
                            _responseStr += "<agentCode>" + _agent.wAgentCode + "</agentCode>";
                            _responseStr += "<eatValues>";
                            foreach (ApiUOAgentDrinkLst _rec in _result.DrinkCollect.Where(q => q.wAgentCodeIn == _agent.wAgentCodeIn)) {
                                _responseStr += "<eatValue>";
                                _responseStr += "<casino>" + _rec.wCompNo.ToString() + "</casino>";
                                _responseStr += "<year>" + _rec.wYear + "</year>";
                                _responseStr += "<month>" + _rec.wMonth + "</month>";
                                _responseStr += "<value>" + _rec.wDrinkAmt + "</value>";
                                _responseStr += "<used>" + _rec.wExpAmt + "</used>";
                                _responseStr += "<comm>" + _rec.wCommAmt + "</comm>";
                                _responseStr += "</eatValue>";
                            }
                            _responseStr += "</eatValues>";
                            _responseStr += "</agent>";
                        }
                        _responseStr += "</agents>";
                        _responseStr += "</Data>";
                    }
                }
            }
            else {
                _responseStr += "<ResponseCode>0</ResponseCode>";
                _responseStr += "<ErrorCode>1000</ErrorCode>";
                _responseStr += "<Message>No License</Message>";
            }
            _responseStr += "</ResultSet>";
            _resp.Write(_responseStr);
            _resp.Flush();

            return _responseStr;
        }

        #region "static function"
        /// <summary>
        /// Not CopyRowID
        /// </summary>
        /// <param name="CopyFrom"></param>
        /// <param name="CopyTo"></param>
        public static void CopyClassProperties(object CopyFrom, object CopyTo) {
            CopyClassProperties(CopyFrom, CopyTo, false);
        }

        public static void CopyClassProperties(object CopyFrom, object CopyTo, bool isCopyRowID) {
            PropertyInfo[] _properties = CopyTo.GetType().GetProperties();
            foreach (PropertyInfo _prop in _properties) {
                if ((_prop.Name != "RowID" || isCopyRowID) && _prop.Name != "SearchDisplayText" && _prop.Name != "EntityKey" && _prop.Name != "EntityState" && CopyFrom.GetType().GetProperty(_prop.Name) != null) {
                    if (_prop.GetType() == CopyFrom.GetType().GetProperty(_prop.Name).GetType()) {
                        try {
                            Type _t = Nullable.GetUnderlyingType(_prop.PropertyType) ?? _prop.PropertyType;
                            object _value = CopyFrom.GetType().GetProperty(_prop.Name).GetValue(CopyFrom, null);
                            object _safeValue = (_value == null) ? null : Convert.ChangeType(_value, _t);
                            _prop.SetValue(CopyTo, _safeValue, null);
                        }
                        catch {
                        };
                    }
                }
            }
        }

        public static NameValueCollection Decrpt_And_Convert(string _rawUrl, bool _needDecrpt = true) {
            string _key, _value;
            string _queryString = "";
            NameValueCollection _nameValCollect = new NameValueCollection();
            _queryString = _rawUrl;
            if (_queryString.IndexOf('?') >= 0) {
                _queryString = _queryString.Substring(_queryString.IndexOf('?') + 1);

                if (!_queryString.Equals("")) {
                    if (_needDecrpt) {
                        //SymCryptography _symCrpt;
                        //_symCrpt = new SymCryptography(SymCryptography.ServiceProviderEnum.AES);
                        //_symCrpt.Salt = Resources.Lang.wSalt;
                        //_queryString = _symCrpt.Decrypt(_queryString);
                        _queryString = decode(_queryString);
                    }
                    //
                    string[] _arrKey = _queryString.Split('&');
                    for (int i = 0; i < _arrKey.Length; i++) {
                        if (_arrKey[i].Contains('=')) {
                            _key = (_arrKey[i].Split('='))[0].ToString();
                            _value = HttpUtility.UrlDecode(_arrKey[i].Substring(_key.Length + 1));
                        }
                        else {
                            _key = _arrKey[i];
                            _value = string.Empty;
                        }
                        _nameValCollect.Add(_key, _value);
                    }
                }
            }
            return _nameValCollect;
        }

        public static string decode(String strData) {
            try {
                return strData;
                //strData = strData.Replace("SUNCITY", "=");
                //return System.Text.UTF8Encoding.UTF8.GetString(System.Convert.FromBase64String(strData));
                //return strData;
            }
            catch { return ""; }
        }

        public static string Decrpt_And_ConvertToString(string _rawUrl, bool _needDecrpt = true) {
            //string _key, _value;
            string _queryString = "";
            //NameValueCollection _nameValCollect = new NameValueCollection();
            _queryString = _rawUrl;
            if (_queryString.IndexOf('?') >= 0) {
                _queryString = _queryString.Substring(_queryString.IndexOf('?') + 1);

                if (!_queryString.Equals("")) {
                    if (_needDecrpt) {
                        //SymCryptography _symCrpt;
                        //_symCrpt = new SymCryptography(SymCryptography.ServiceProviderEnum.AES);
                        //_symCrpt.Salt = Resources.Lang.wSalt;
                        //_queryString = _symCrpt.Decrypt(_queryString);

                        _queryString = decode(_queryString);
                    }
                    //
                    //string[] _arrKey = _queryString.Split('&');
                    //for (int i = 0; i < _arrKey.Length; i++)
                    //{
                    //    _key = (_arrKey[i].Split('='))[0].ToString();
                    //    _value = (_arrKey[i].Split('='))[1].ToString();
                    //    _nameValCollect.Add(_key, _value);
                    //}
                }
            }
            return _queryString;
        }

        public static bool IsApiLicense_Ok(string pKey, string plicenseKey) {
            bool _ok = false;
            // For CRM
            if (pKey == "ACSRollex" && (plicenseKey == "26db0fb8-2462-4dde-9497-cf758d421d39")) {
                _ok = true;
            }

            // For SunCity
            if (pKey == "ACSRollex" && (plicenseKey == "f00362d6-4f81-4580-896b-a958f2cab5de")) {
                _ok = true;
            }

            // For UO APP
            if (pKey == "ACSUORollEx" && (plicenseKey == "slkdfh-dkas-1892363-ksajhdads-d8hdgfk")) {
                _ok = true;
            }

            return _ok;
        }

        private static string __MachineName = string.Empty;
        public static string MachineName {
            get {
                if (string.IsNullOrEmpty(__MachineName)) {
                    __MachineName = System.Environment.MachineName;
                }
                return __MachineName;
            }
        }

        public const string MachineNameTitle = "MachineName";

        public static void AddHostNameToResponse(ApiResult pApi) {
            if (pApi!=null) {
                pApi.MachineName = MachineName;
            }
        }
        #endregion "static function"
    }
}