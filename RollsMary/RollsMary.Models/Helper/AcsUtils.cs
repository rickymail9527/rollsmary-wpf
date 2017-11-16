using Newtonsoft.Json;
using RollsMary.Helpers;
using RollsMary.Share.Resources;
using System;
using System.Linq;
using System.Reflection;
using System.Runtime.CompilerServices;
using RollsMary.Models.RollsMaryService;
using RollsMary.Share;

namespace RollsMary.Models {

    public static class AcsUtils {
        private static NLog.Logger _Log = NLog.LogManager.GetCurrentClassLogger();

        #region common function

        public static string GetLoginInfoCtrlParam(string pItemCode) {
            if (!AcsShared.CompControlDict.Keys.Contains(pItemCode))
                return "";
            else
                return AcsShared.CompControlDict[pItemCode].ToString();
        }

        public static string GetLoginInfoCtrlParam(string pItemCode, string pLineGrp) {
            if (!string.IsNullOrEmpty(pLineGrp)) {
                pItemCode = pItemCode + "_" + pLineGrp;
            }
            if (!AcsShared.CompControlDict.Keys.Contains(pItemCode))
                return "";
            else
                return AcsShared.CompControlDict[pItemCode].ToString();
        }

        #endregion common function

        public static string GetLocalizedStr(string label) {
            System.Reflection.PropertyInfo _property = Type.GetType("Rollex.Web.Resources.Lang").GetProperty(label);
            if (_property != null) {
                return _property.GetValue(new object(), null).ToString();
            }
            else return "";
        }

        public static string SHA1(string str, string wSalt = "") {
            string _salt = DbLang.wSalt;
            if (!string.IsNullOrWhiteSpace(wSalt))
                _salt = wSalt;
            Hash _hash = new Hash(Hash.ServiceProviderEnum.SHA1);
            _hash.Salt = _salt;
            str = _hash.Encrypt(str);
            return str;
        }

        /// <summary>
        /// Only Clone Property
        /// </summary>
        public static T Clone<T>(T beClone) where T : new() {
            try {
                if (beClone == null) return default(T);
                T rtObj = new T();

                Type t1 = beClone.GetType();
                Type t2 = rtObj.GetType();
                foreach (var t1Info in t1.GetProperties()) {
                    var t2Info = t2.GetProperty(t1Info.Name);
                    t2Info.SetValue(rtObj, t1Info.GetValue(beClone));
                }

                return rtObj;
            }
            catch {
                return default(T);
            }
        }

        public static void CopyClassProperties(object CopyFrom, object CopyTo) {
            PropertyInfo[] _properties = CopyTo.GetType().GetProperties();
            object _value;
            foreach (PropertyInfo _prop in _properties) {
                if (_prop.Name != "SearchDisplayText" && _prop.Name != "EntityKey" && _prop.Name != "EntityState" && _prop.Name != "EntityConflict" && CopyFrom.GetType().GetProperty(_prop.Name) != null) {
                    if (_prop.GetType() == CopyFrom.GetType().GetProperty(_prop.Name).GetType()) {
                        try {
                            Type _t = Nullable.GetUnderlyingType(_prop.PropertyType) ?? _prop.PropertyType;
                            _value = CopyFrom.GetType().GetProperty(_prop.Name).GetValue(CopyFrom, null);
                            object _safeValue = (_value == null) ? null : Convert.ChangeType(_value, _t, null);
                            _prop.SetValue(CopyTo, _safeValue, null);
                        }
                        catch {
                        };
                    }
                    else {
                    }
                }
            }
        }

        private static RollsMaryServiceClient _client = new RollsMaryServiceClient();

        public static void WriteErrorLogAsync(Exception ex, object rt = null, [CallerMemberName] string memberName = "") {
            try {
                string _logStr = Utils.GetExceptionMsg(ex);
                var error = new WriteErrorLogRt() {
                    pMainCompNo = AcsShared.LoginInfo.wCompMainNo,
                    pCompNo = AcsShared.LoginInfo.wCompNo,
                    pLogCode = memberName,
                    pLogInfo = _logStr
                };
                if (rt != null) {
                    error.pParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
                }
                _client.WriteErrorLogAsync(error);
            }
            catch (Exception _ex) {
            }
        }

        public static void PopMessageLogException(Exception _ex, object pParam = null) {
            try {
                WriteEvtLog(_ex, pParam);
                string _msg = string.Empty;
                string _remark = string.Empty;
                if (_ex is CustomException) {
                    _msg = _ex.Message;
                }
                else {
                    _msg = AcsShared.SystemErrorMsg;
                    _remark = AcsUtils.GetExceptionMsg(_ex);
                }
                AppMessages.StatusMessage.Send(new StatusChangeMessage() { Message = _msg, Remark = _remark, IsError = true, IsPopup = true });
            }
            catch { }
        }

        /// <summary>
        /// write to db  async & NLog
        /// </summary>
        /// <param name="_ex"></param>
        public static void WriteEvtLog(Exception _ex, object pParam = null) {
            //db async
            try {
                WriteErrorLogAsync(_ex, pParam);
            }
            catch { }

            //Log
            try {
                _Log.Fatal(_ex);
            }
            catch { }
        }

        public static string GetExceptionMsg(Exception ex) {
            string _errMsg = string.Empty;
            try {
                _errMsg = ex.Message + Environment.NewLine + "-------" + Environment.NewLine + (ex.StackTrace ?? string.Empty);
                if (ex.InnerException != null) {
                    _errMsg += ex.InnerException.Message;
                    if (ex.InnerException.InnerException != null) {
                        _errMsg += ex.InnerException.InnerException.Message;
                        if (ex.InnerException.InnerException.InnerException != null) {
                            _errMsg += ex.InnerException.InnerException.InnerException.Message;
                        }
                    }
                }
            }
            catch (Exception subEx) {
                _errMsg = subEx.Message;
            }
            return _errMsg;
        }
    }
}