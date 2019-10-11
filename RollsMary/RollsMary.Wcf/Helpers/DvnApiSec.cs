using RollsMary.Share.Global.Constants;
using System;
using System.IO;
using System.Net;
using System.Security.Cryptography;
using System.ServiceModel.Channels;
using System.ServiceModel.Web;
using System.Text;
using System.Web;

namespace RollsMary.Wcf {

    public static class DvnApiSec {

        //从WebConfig读取接口url
        public static string SENDSMSURL = System.Configuration.ConfigurationManager.AppSettings["smsUrl"];

        public static string ISTEST = System.Configuration.ConfigurationManager.AppSettings["isTest"];

        //private static string SECRETKEY = System.Configuration.ConfigurationManager.AppSettings["secretKey"];
        private static string SECRETKEY = "dvnpassword";

        /// <summary>
        /// 普通 asp.NET 頁面進行 check
        /// use for aspx page
        /// </summary>
        /// <param name="pRequest"></param>
        /// <param name="pServer"></param>
        /// <returns></returns>
        public static string CheckRequest(HttpRequest pRequest, HttpServerUtility pServer) {
            string _queryStr = "";
            string _connector = "";
            foreach (string _key in pRequest.Form.AllKeys) {
                _queryStr += _connector + _key + "=" + pServer.UrlEncode(pRequest.Form[_key]);
                _connector = "&";
            }
            string _checkSignature = "DVNAUTH:" + getSignature(string.Format("{0},{1},{2}", pRequest.Headers["If-Modified-Since"], pRequest.Url.PathAndQuery, getMD5Hash(_queryStr.ToUpper())));

            if (_checkSignature == pRequest.Headers["Authorization"]) {
                return ResultMsg.OK.ToString();
            }
            else {
                return ResultMsg.err_AUTHENTICATION_FAILED.ToString();
            }
        }

        /// <summary>
        /// wcf service 頁面進行 check using HttpRequest
        /// if [AspNetCompatibilityRequirements(RequirementsMode = AspNetCompatibilityRequirementsMode.Allowed)]
        /// </summary>
        /// <param name="pIncomWebRequest"></param>
        /// <param name="pQueryStr"></param>
        /// <param name="pFunctionName"></param>
        /// <returns></returns>
        public static string CheckRequest(HttpRequest pIncomWebRequest) {
            string _ifModified = pIncomWebRequest.Headers["If-Modified-Since"];
            string _urlPathQuery = pIncomWebRequest.Path;
            string _authorization = pIncomWebRequest.Headers["Authorization"];
            string _json = pIncomWebRequest.InputStream.Length.ToString();
            string _md5str = getMD5Hash(_json.ToUpper());
            string _checkSignature = "DVNAUTH:" + getSignature(string.Format("{0},{1},{2}", _ifModified, _urlPathQuery, _md5str));

            if (_checkSignature == _authorization) {
                return ResultMsg.OK.ToString();
            }
            else {
                return ResultMsg.err_AUTHENTICATION_FAILED.ToString();
            }
        }

        /// <summary>
        /// wcf service 頁面進行 check
        /// [SelfContextBehaviorAttribute]
        /// </summary>
        /// <param name="pIncomWebRequest"></param>
        /// <param name="pQueryStr"></param>
        /// <param name="pFunctionName"></param>
        /// <returns></returns>
        public static string CheckRequest(HttpRequestMessageProperty pIncomWebRequest, string pJsonContent, string pUrlPath) {
            string _ifModified = pIncomWebRequest.Headers["If-Modified-Since"];
            string _urlPathQuery = pUrlPath;
            string _authorization = pIncomWebRequest.Headers["Authorization"];
            string _md5str = getMD5Hash(pJsonContent.ToUpper());
            string _checkSignature = "DVNAUTH:" + getSignature(string.Format("{0},{1},{2}", _ifModified, _urlPathQuery, _md5str));

            if (_checkSignature == _authorization) {
                return ResultMsg.OK.ToString();
            }
            else {
                return ResultMsg.err_AUTHENTICATION_FAILED.ToString();
            }
        }

        /// <summary>
        /// wcf service 頁面進行 check
        /// WebOperationContext.Current.IncomingRequest
        /// </summary>
        /// <param name="pIncomWebRequest"></param>
        /// <param name="pQueryStr"></param>
        /// <param name="pFunctionName"></param>
        /// <returns></returns>
        public static string CheckRequest(IncomingWebRequestContext pIncomWebRequest, string pQueryStr, string pFunctionName) {
            string _urlPathQuery = pIncomWebRequest.UriTemplateMatch.BaseUri.PathAndQuery;

            if (ISTEST.ToLower().Equals(true.ToString().ToLower())) {
                _urlPathQuery += "/" + pFunctionName;
            }
            else {
                _urlPathQuery = pFunctionName;
            }

            string _ifModified = pIncomWebRequest.Headers["If-Modified-Since"];
            string _authorization = pIncomWebRequest.Headers["Authorization"];
            string _md5str = getMD5Hash(pQueryStr.ToUpper());
            string _checkSignature = "DVNAUTH:" + getSignature(string.Format("{0},{1},{2}", _ifModified, _urlPathQuery, _md5str));

            if (_checkSignature == _authorization) {
                return ResultMsg.OK.ToString();
            }
            else {
                return ResultMsg.err_AUTHENTICATION_FAILED.ToString();
            }
        }

        public static string SendRequest(string pServAddr, string pScriptUrl, string pPostContent) {
            StringBuilder _sb = new StringBuilder();
            try {
                DateTime _requestTime = DateTime.UtcNow;
                string _now = _requestTime.ToString("R");
                string _tobeSigned = string.Format("{0},{1},{2}", _now, pScriptUrl, getMD5Hash(pPostContent.ToUpper()));

                string _signature = "DVNAUTH:" + getSignature(_tobeSigned);
                HttpWebRequest _request = (HttpWebRequest)WebRequest.Create(pServAddr + pScriptUrl);

                _request.Headers.Add("Authorization", _signature);
                _request.IfModifiedSince = _requestTime;
                _request.Method = "POST";
                _request.ContentType = "application/json";
                //_request.ContentType = "application/x-www-form-urlencoded";

                byte[] _bs = Encoding.UTF8.GetBytes(pPostContent);
                _request.ContentLength = _bs.Length;
                Stream _stream = _request.GetRequestStream();
                _stream.Write(_bs, 0, _bs.Length);
                _stream.Close();

                HttpWebResponse _response = (HttpWebResponse)_request.GetResponse();

                _stream = _response.GetResponseStream();

                _sb.Append(getStreamToString(_stream));
            }
            catch (WebException ex) {
                WebExceptionStatus status = ex.Status;
                if (status == WebExceptionStatus.ProtocolError) {
                    HttpWebResponse httpResponse = (HttpWebResponse)ex.Response;
                    switch ((int)httpResponse.StatusCode) {
                        case 400:
                            _sb.Append("bad request");
                            break;

                        case 403:
                            _sb.Append("login failed");
                            break;
                    }
                }
            }
            return _sb.ToString();
        }

        private static string getSignature(string request) {
            HashAlgorithm _hasher = new HMACSHA1(Encoding.UTF8.GetBytes(SECRETKEY));
            byte[] _request = Encoding.UTF8.GetBytes(request);
            byte[] _digest = _hasher.ComputeHash(_request, 0, _request.Length);

            string _ret = Convert.ToBase64String(_digest);
            return _ret;
        }

        private static string getMD5Hash(string input) {
            MD5CryptoServiceProvider _md5 = new MD5CryptoServiceProvider();
            byte[] _bs = System.Text.Encoding.UTF8.GetBytes(input);
            _bs = _md5.ComputeHash(_bs);
            System.Text.StringBuilder s = new System.Text.StringBuilder();
            foreach (byte b in _bs) {
                s.Append(b.ToString("x2").ToLower());
            }
            string _ret = s.ToString();
            return _ret;
        }

        private static string getStreamToString(Stream pIncomingStream) {
            StringBuilder _sb = new StringBuilder();
            byte[] _buf = new byte[8192];
            string _string = null;
            int _count = 0;
            do {
                _count = pIncomingStream.Read(_buf, 0, _buf.Length);
                if (_count != 0) {
                    _string = Encoding.UTF8.GetString(_buf, 0, _count);
                    _sb.Append(_string);
                }
            }
            while (_count > 0);

            return _sb.ToString();
        }
    }
}