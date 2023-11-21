using Newtonsoft.Json;
using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Text;
using System.Web;

namespace RollsMary.Share.Helper.GoogleTranslate {
    public class GoogleTranslate {
        /// <summary>
        /// 獲取對象的屬性值
        /// </summary>
        /// <param name="endPoint">google url</param>
        /// <param name="key">google api key</param>
        /// <param name="sourceStrList">翻譯源列表</param>
        /// <param name="targetLang">翻譯目標的語言,支持語言參考GoogleTranslateLang</param>
        /// <param name="sourceLang">翻譯源的語言,支持語言參考GoogleTranslateLang</param>
        public static GoogleTranslateMsg Translate(string endPoint, string key, List<string> sourceStrList, string targetLang, string sourceLang = "") {
            GoogleTranslateMsg _rtn = new GoogleTranslateMsg();

            List<Option> _params = new List<Option>();

            try {
                if (sourceStrList != null && sourceStrList.Count > 0) {
                    foreach (string temp in sourceStrList) {
                        _params.Add(new Option { Key = "q", Title = temp });
                    }
                } else {
                    _params.Add(new Option { Key = "q", Title = "" });
                }

                _params.Add(new Option { Key = "target", Title = targetLang });
                if (!string.IsNullOrEmpty(sourceLang)) {
                    _params.Add(new Option { Key = "source", Title = sourceLang });
                }
                _params.Add(new Option { Key = "key", Title = key });

                var paramterBuilder = new StringBuilder();
                var counter = 0;
                foreach (var value in _params) {
                    paramterBuilder.AppendFormat("{0}={1}", value.Key, HttpUtility.UrlEncode(value.Title, Encoding.UTF8));

                    if (counter != _params.Count - 1) {
                        paramterBuilder.Append("&");
                    }

                    counter++;
                }

                string _res = Utils.PostDataToRESTSimple(endPoint, paramterBuilder.ToString(), "BASE", 5000, true, "GoogleTranslate");

                if (!_res.StartsWith("[Err]")) {
                    _rtn = JsonConvert.DeserializeObject<GoogleTranslateMsg>(_res);
                } else {
                    _rtn.error = new GoogleTranslateError() {
                        code = 999,
                        message = _res
                    };
                }

                return _rtn;
            } catch (System.Exception _ex) {
                throw new Exception(_ex.Message);
            }

        }
    }
}
