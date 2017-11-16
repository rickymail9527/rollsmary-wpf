using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Web.Helpers;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.IO;
using System.Linq;
using System.Net;
using System.Text;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;
using System.Xml.Linq;

namespace RollsMary.Web.Api_For_UO {
    public partial class SmsTest : System.Web.UI.Page {
        protected void Page_Load(object sender, EventArgs e) {
            NameValueCollection __valCollect = null;
            DateTime __startCallDate = DateTime.Now;
            WebApiLogUtil _logUtil = new WebApiLogUtil();
            if (!IsPostBack) {
                try {
                    //Wcf __wcf = new Wcf();
                    __startCallDate = DateTime.Now;
                    XElement __responseXml = new XElement("Empty");
                    string _postData = string.Empty;
                    string _num = string.Empty;

                    if (Request.Form.Count > 0) {
                        __valCollect = Request.Form;
                        foreach (string _key in Request.Form.AllKeys) {
                            _postData += string.Format("{0}={1}&", _key, Request.Form.GetValues(_key)[0]);
                        }
                    } else
                        __valCollect = SysUtil.Decrpt_And_Convert(Request.RawUrl, false);


                    if (__valCollect["num"] is string)
                        _num = __valCollect["num"].ToString();
                    else
                        return;

                    string _timestamp = DateTime.UtcNow.AddHours(8).ToString("yyyyMMddHHmmss");
                    const int TOTAL = 50;
                    string _request = string.Empty;
                    string _rtn = string.Empty;
                    for (int i = 0; i <= TOTAL; i++) {
                        _request = "type=1&returnMode=1&username=test&password=test66&company=3&number=%2b" + _num.Replace(" ", "").Replace("+", "%2b").Replace(";", "%2b") + "&content=" + _timestamp + " Test%20Count:%20" + i + "&roomId=1";
                        _rtn = PostDataToRESTSimple("http://202.175.82.118:8083/ssms/send", _request);
                        //LogApi
                        _logUtil.LogApi("SmsTest", __startCallDate, __valCollect, _rtn);

                        Response.Write(string.Format("{0}\t{1}\r\n{2}\r\n\r\n", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME), _request, _rtn));
                    }
                } catch (Exception ex) {
                    string _responseStr = "[Err]" + ex.Message + "\r\n" + ex.StackTrace + "\r\n";
                    //LogApi         
                    _logUtil.LogApi("SmsTest", __startCallDate, __valCollect, string.Empty, ex);

                    //return
                    Response.Write(string.Format("{0}\t{1}\r\n{2}\r\n\r\n", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME), "", _responseStr));

                }
            }
        }

        #region Post Data
        public string PostDataToRESTSimple(string endPoint, string paramters) {
            string _responseStr = string.Empty;
            byte[] bytes = Encoding.UTF8.GetBytes(paramters);
            try {
                HttpWebRequest request = CreateWebRequest(endPoint, bytes.Length);
                if (endPoint.StartsWith("https")) {
                    ServicePointManager.ServerCertificateValidationCallback = delegate { return true; };
                    ServicePointManager.SecurityProtocol = SecurityProtocolType.Ssl3;
                    request.ProtocolVersion = HttpVersion.Version10;
                }
                using (var requestStream = request.GetRequestStream()) {
                    requestStream.Write(bytes, 0, bytes.Length);
                }

                HttpWebResponse _response = (HttpWebResponse)request.GetResponse();
                _responseStr = new StreamReader(_response.GetResponseStream()).ReadToEnd().ToString();
            } catch (Exception ex) {
                _responseStr = "[Err]" + ex.Message + "\r\n" + ex.StackTrace + "\r\n" + _responseStr;
            }

            return _responseStr;
        }

        private HttpWebRequest CreateWebRequest(string endPoint, Int32 contentLength) {
            var request = (HttpWebRequest)WebRequest.Create(endPoint);

            request.Method = "POST";
            request.ContentLength = contentLength;
            request.ContentType = "application/x-www-form-urlencoded";
            request.KeepAlive = true;
            request.Timeout = 5000;

            return request;
        }

        private string CreateFormattedPostRequest(ICollection<KeyValuePair<string, string>> values) {
            var paramterBuilder = new StringBuilder();
            var counter = 0;
            foreach (var value in values) {
                paramterBuilder.AppendFormat("{0}={1}", value.Key, HttpUtility.UrlEncode(value.Value, Encoding.UTF8));
                if (counter != values.Count - 1) {
                    paramterBuilder.Append("&");
                }

                counter++;
            }

            return paramterBuilder.ToString();
        }
        #endregion
    }
}