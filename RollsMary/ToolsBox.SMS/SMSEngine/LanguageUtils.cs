using SMSEngine.Models;
using System.Globalization;
using System.Resources;

namespace SMSEngine {

    public static class LanguageUtils {

        public static string GetTranslateString(this string r, string lang) {
            ResourceManager rm = new ResourceManager(typeof(Lang.Lang));
            return rm.GetString(r, new CultureInfo(lang));
        }

        public static string GetTranslateString(this string r, LangList lang) {
            ResourceManager rm = new ResourceManager(typeof(Lang.Lang));
            return rm.GetString(r, new CultureInfo(lang.ToString().Replace("_", "-")));
        }

        public static string GetTranslateString(this string r, LangListOld lang) {
            ResourceManager rm = new ResourceManager(typeof(Lang.Lang));
            return rm.GetString(r, new CultureInfo(lang.ToLangList2().ToString().Replace("_", "-")));
        }

        public static LangList ToLangList2(this LangListOld r) {
            LangList result = LangList.en_US;
            switch (r) {
                case LangListOld.ENG:
                    result = LangList.en_US;
                    break;

                case LangListOld.CNY:
                    result = LangList.zh_CN;
                    break;

                case LangListOld.HKG:
                    result = LangList.zh_TW;
                    break;

                case LangListOld.JPN:
                    result = LangList.jp_JP;
                    break;

                case LangListOld.KOR:
                    result = LangList.ko_KR;
                    break;

                case LangListOld.TH:
                    result = LangList.th_TH;
                    break;
            }
            return result;
        }

        public static string CountryCodeToLangCode(string pCountryCode) {
            string _rtn = pCountryCode;
            switch (pCountryCode) {
                case "ENG":
                    _rtn = "en-US";
                    break;

                case "CHN":
                    _rtn = "zh-CN";
                    break;

                case "HKG":
                    _rtn = "zh-TW";
                    break;

                case "JPN":
                    _rtn = "jp-JP";
                    break;

                case "KOR":
                    _rtn = "ko-KO";
                    break;

                case "TH":
                    _rtn = "th-TH";
                    break;
            }
            return _rtn;
        }

        public static string LangCodeToCountryCode(string pLangCode) {
            string _rtn = pLangCode;
            switch (pLangCode) {
                case "en-US":
                    _rtn = "ENG";
                    break;

                case "zh-CN":
                    _rtn = "CHN";
                    break;

                case "zh-TW":
                    _rtn = "HKG";
                    break;

                case "jp-JP":
                    _rtn = "JPN";
                    break;

                case "ko-KR":
                    _rtn = "KOR";
                    break;

                case "th-TH":
                    _rtn = "TH";
                    break;
            }
            return _rtn;
        }
    }
}