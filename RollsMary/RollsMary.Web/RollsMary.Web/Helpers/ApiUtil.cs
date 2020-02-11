using System;
using System.Collections.Generic;
using System.Linq;
using System.Reflection;
using System.Text;
using System.Threading.Tasks;
using RollsMary.Web.Models;
using Newtonsoft.Json;
using System.Web;
using System.Collections.Specialized;

namespace RollsMary.Web.Helpers {
    /// <summary>
    ///  Rollex To Rollex Api
    /// </summary>
    public class ApiUtil {
        public ApiAgent DeserializeAgent(string _agentJson) {
            ApiAgent _agent = JsonConvert.DeserializeObject<ApiAgent>(_agentJson);
            return _agent;
        }

        public  Dictionary<string, string> GetPostDataDictionary(string pPostData, string pAction) {
            Dictionary<string, string> _dict = new Dictionary<string, string>();
            _dict.Add("data", pPostData);
            _dict.Add("system_id", SysUtil.SuncityToCaliSystemId);
            _dict.Add("license_key", SysUtil.SuncityToCaliLicenseKey);
            _dict.Add("action", pAction);
            return _dict;
        }

        public void HttpContextCurrentAppSet(string pKey, object pValue) {
            if (HttpContext.Current.Session[pKey] == null) {
                HttpContext.Current.Session.Add(pKey, pValue);
            }
            else {
                HttpContext.Current.Session[pKey] = pValue;
            }
        }

        public object HttpContextCurrentAppGet(string pKey) {
            try {
                return HttpContext.Current.Session[pKey];
            }
            catch {

            }
            return "";
        }

        public int GetCompMainNo() {
            try {
                return Convert.ToInt32(HttpContextCurrentAppGet("gbCompMainNo"));
            }
            catch {
                return -1;
            }
        }

        public int GetCompNo() {
            return Convert.ToInt32(HttpContextCurrentAppGet("gbCompNo"));
        }

        //public static string Decrpt_And_ConvertToString(string _rawUrl, bool _needDecrpt = true) {
        //    string _queryString = "";
        //    _queryString = _rawUrl;
        //    if (_queryString.IndexOf('?') >= 0) {
        //        _queryString = _queryString.Substring(_queryString.IndexOf('?') + 1);

        //        if (!_queryString.Equals("")) {
        //            if (_needDecrpt) {

        //                _queryString = decode(_queryString);
        //            }
        //        }
        //    }
        //    return _queryString;
        //}

        //public static string decode(String strData) {
        //    try {
        //        return strData;
        //    }
        //    catch { return ""; }
        //}

        //public static bool IsApiLicense_Ok(string pKey, string plicenseKey) {
        //    bool _ok = false;
        //    // For CRM
        //    if (pKey == "ACSRollex" && (plicenseKey == "26db0fb8-2462-4dde-9497-cf758d421d39")) {
        //        _ok = true;
        //    }

        //    // For SunCity
        //    if (pKey == "ACSRollex" && (plicenseKey == "f00362d6-4f81-4580-896b-a958f2cab5de")) {
        //        _ok = true;
        //    }

        //    // For UO APP
        //    if (pKey == "ACSUORollEx" && (plicenseKey == "slkdfh-dkas-1892363-ksajhdads-d8hdgfk")) {
        //        _ok = true;
        //    }

        //    return _ok;
        //}
    }
}

