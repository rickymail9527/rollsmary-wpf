using RollsMary.Data.DataContext.WebApiContext;
using RollsMary.Data.RequestModels.WebApi;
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
using System.Xml.Linq;

namespace RollsMary.Web.Api_For_UO {
    public partial class RefreshUsr : System.Web.UI.Page {
        NameValueCollection __valCollect;
        ApiUtil _util = new ApiUtil();
        //Data.Infos.Base.BaseInfo _baseInfo = new Data.Infos.Base.BaseInfo();
        Data.Infos.WebApi.WebApiInfo _WebApiInfo = new Data.Infos.WebApi.WebApiInfo();
        int? __errCode = 0;
        string __errMsg = string.Empty;
        protected void Page_Load(object sender, EventArgs e) {
            DateTime __startCallDate = DateTime.Now;
            WebApiLogUtil _logUtil = new WebApiLogUtil();
            if (!IsPostBack) {
                try {
                    //Wcf __wcf = new Wcf();
                    //Wcf_Sync __wcfSync = new Wcf_Sync();
                    XElement __responseXml = new XElement("Empty");
                    string _postData = string.Empty;
                    string _token = string.Empty;
                    int _resultCount = 0;
                    int _errorCode = 0;
                    string _errorMsg = "SUCCESS";

                    if (Request.Form.Count > 0) {
                        __valCollect = Request.Form;
                        foreach (string _key in Request.Form.AllKeys) {
                            _postData += string.Format("{0}={1}&", _key, Request.Form.GetValues(_key)[0]);
                        }
                    } else
                        __valCollect = SysUtil.Decrpt_And_Convert(Request.RawUrl, false);

                    if (__valCollect["token"] is string) _token = __valCollect["token"].ToString();

                    //WriteApiLogRt _log = new WriteApiLogRt() {
                    //    pCompNo = 99,
                    //    pSrc = "UOCard",
                    //    pTranType = "I",
                    //    pApiName = Path.GetFileName(Request.Path).Replace(".aspx", ""),
                    //    pQueryStr = SysUtil.Decrpt_And_ConvertToString(Request.RawUrl, false),
                    //    pPostData = _postData,
                    //    pFailCnt = 0,
                    //};

                    //Sync Once by PUSH API
                    //List<UOAPP_vwUsr> _usrLst = __wcf.GetUOAPP_vwUsr().ToList();
                    //foreach (UOAPP_vwUsr row in _usrLst)
                    //{
                    //    string _rtn = PostDataToRESTSimple("http://210.184.154.13:15181/apidemo.php?r=CustomerData/CustomerInformation",
                    //        string.Format("Id={0}&groupCd={1}&Name={2}&ActionType=I&Status={3}",
                    //        row.RowID, row.wDept, row.wCName, row.wStatus=="ACTIVE"?"A":"D")
                    //        );

                    //    Response.Write(_rtn + Environment.NewLine + Environment.NewLine);
                    //}

                    //return;

                    string __systableErrMsg = "";
                    string __UOAppAddress = _WebApiInfo.GetSysTable_ByItemCode(new GetSysTable_ByItemCodeRt() { pItemCode = "UOAPP_URL" }, ref __systableErrMsg).Select(s => s.wValue).FirstOrDefault() ?? "";
                    if (__UOAppAddress != "") {
                        try {
                            List<GetUOAPP_UsrResult> _result = _WebApiInfo.GetUOAPP_Usr(ref __errMsg);
                            _resultCount = _result.Count;
                            __responseXml = new XElement("result",
                                            new XElement("token", _token),
                                            new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                            from p in _result
                                            select new XElement("Data",
                                                    new XElement("acsid", p.RowID.ToString()),
                                                    new XElement("groupCd", p.wDept),
                                                    new XElement("usrId", p.wUsrId),
                                                    new XElement("name", p.wCName),
                                                    new XElement("status", p.wStatus == "ACTIVE" ? "A" : "D")
                                                )
                                            );

                            //_log.pResponse = __responseXml.ToString();


                            //SysUtil.GetWebConfigValue("UOAppProtocol") + "://" + SysUtil.GetWebConfigValue("UOAppAddress");

                            string _res = PostDataToRESTSimple(__UOAppAddress + "UserAuth/ClearUserInformation", "data=" + __responseXml.ToString());
                        } catch (Exception ex) {
                            _errorCode = 1;
                            _errorMsg = "Unhandled Exception: " + ex.Message;
                        }
                    }

                    __responseXml = new XElement("result",
                        new XElement("Code", _errorCode),
                        new XElement("Msg", _errorMsg),
                        new XElement("Count", _resultCount),
                        new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME))
                    );

                    ////__wcfSync.InserteAPILog(_log);
                    //_WebApiInfo.WriteApiLog(_log, ref __errCode, ref __errMsg);

                    //Log
                    _logUtil.LogApi("API_UO_Other", "RefreshUsr", "RefreshUsr", __startCallDate, __valCollect, __responseXml);
                    Response.Write(__responseXml.ToString());
                } catch (Exception ex) {
                    string _responseStr = "[Err]" + ex.Message + "\r\n" + ex.StackTrace + "\r\n";
                    Response.Write(string.Format("{0}\t{1}\r\n{2}\r\n\r\n", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME), "", _responseStr));
                    _logUtil.LogApi("API_UO_Other", "RefreshUsr", "RefreshUsr", __startCallDate, __valCollect, string.Empty, ex);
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