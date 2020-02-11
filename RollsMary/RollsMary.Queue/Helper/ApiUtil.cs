using Newtonsoft.Json;
using RollsMary.Web.Models;
using System;
using System.Collections.Generic;
using System.Reflection;


namespace RollsMary.Queue.Helper {
    /// <summary>
    ///  Rollex To Rollex Api
    /// from AcsRollexApi.Share.Helpers.ApiUtil
    /// </summary>
    public class ApiUtil {

        public const string SuncityToCaliSystemId = "ACSRollex2RollexApi";
        public const string SuncityToCaliLicenseKey = "slkdmf-skas-1892363-ksajhdads-d8hdgfk";

        public const string CaliToSuncitySystemId = "ACSRollex2RollexApi";
        public const string CaliToSuncityLIcenseKey = "slkdmf-skas-1892363-ksajhdads-d8hdgfk";

        public static bool IsDebug = false;

        public static int __Sms_UOCallTime = 0;
        public static int Sms_UOCallTime {
            get { return __Sms_UOCallTime; }
            set { __Sms_UOCallTime = value; }
        }

        /// <summary>
        /// 因為會multi thread call，避免不同的thread Call的時間同時，加了5個不同的Deplay Time(平均1 sec)
        /// </summary>
        /// <returns></returns>
        public static int GetSms_UODelayTimeOut() {
            int _mainDelay = 333;
            int _delay = 1000;
            Sms_UOCallTime = Sms_UOCallTime + 1;
            if (Sms_UOCallTime >5) {
                Sms_UOCallTime = 1;
            }
            int _time = Sms_UOCallTime;
            //delay timeOut
            if (_time == 1) {
                _delay = _mainDelay * 3;
            } else if (_time == 2) {
                _delay = _mainDelay * 4;
            } else if (_time == 3) {
                _delay = _mainDelay * 2;
            } else if (_time == 4) {
                _delay = _mainDelay * 5;
            } else if (_time == 5) {
                _delay = _mainDelay * 1;
            } else {
                _delay = _mainDelay;
            }
            return _delay ;
        }

        public static ApiAgent DeserializeAgent(string _agentJson) {
            ApiAgent _agent = JsonConvert.DeserializeObject<ApiAgent>(_agentJson);
            return _agent;
        }

        public static Dictionary<string, string> GetPostDataDictionary(string pPostData, string pAction) {
            Dictionary<string, string> _dict = new Dictionary<string, string>();
            _dict.Add("data", pPostData);
            _dict.Add("system_id", ApiUtil.SuncityToCaliSystemId);
            _dict.Add("license_key", ApiUtil.SuncityToCaliLicenseKey);
            _dict.Add("action", pAction);
            return _dict;
        }

        /// <summary>
        /// Not CopyRowID
        /// </summary>
        /// <param name="CopyFrom"></param>
        /// <param name="CopyTo"></param>
        public static void CopyClassProperties(object CopyFrom, object CopyTo) {
            CopyClassProperties(CopyFrom, CopyTo, false);
        }

        public static string GetStr(string str, int length) {
            if (string.IsNullOrEmpty(str)) return str;

            str = str.Trim();
            if (str.Length < length) {
                return str;
            }
            return str.Substring(0, length);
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
                        } catch {
                        };
                    }
                }
            }
        }
    }
}
