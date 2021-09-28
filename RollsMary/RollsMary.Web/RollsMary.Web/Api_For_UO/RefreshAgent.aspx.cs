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
using System.Web.UI.WebControls;
using System.Xml.Linq;

namespace RollsMary.Web.Api_For_UO {
    public partial class RefreshAgent : System.Web.UI.Page {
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

                    XElement __responseXml = new XElement("Empty");
                    string _postData = string.Empty;
                    string _token = string.Empty;
                    DateTime? _updDt = null;
                    string _agentCodeIn = string.Empty;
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
                    if (__valCollect["updDateTime"] is string) {
                        DateTime dt = DateTime.Now;
                        if (DateTime.TryParse(__valCollect["updDateTime"].ToString(), out dt)) {
                            _updDt = dt;
                        }
                    }

                    if (__valCollect["agentCodeIn"] is string) {
                        _agentCodeIn = __valCollect["agentCodeIn"].ToString();
                    }

                    _util.HttpContextCurrentAppSet("gbFromUO", "Y");
                    //WriteApiLogRt _log = new WriteApiLogRt() {
                    //    pCompNo = 99,
                    //    pSrc = "UOApps",
                    //    pTranType = "I",
                    //    pApiName = "RefreshAgent",
                    //    pQueryStr = SysUtil.Decrpt_And_ConvertToString(Request.RawUrl, false),
                    //    pPostData = _postData,
                    //    pFailCnt = 0,
                    //};

                    //Sync Once by PUSH API
                    //List<UOAPP_vwAgent> _agentLst = __wcf.GetUOAPP_vwAgent().OrderBy(q => q.wAgentCode).ToList();
                    //foreach (UOAPP_vwAgent row in _agentLst)
                    //{
                    //    string _param = string.Format("acsid={0}&AgentType={1}&AgentCode={2}&CardNo={3}&AgentCName={4}&AgentEName={5}&Sex={6}&Nationality={7}&BirthDate={8}&IdCardNo={9}&IdCardType={10}&ActionType=I&Status={11}",
                    //        row.wAgentCodeIn, row.wType, row.wAgentCode, row.wCardNo, HttpUtility.UrlEncodeUnicode(row.wCName), row.wEName, row.wSex, row.wNationality,
                    //        row.wBirthDate == null ? "" : row.wBirthDate.Value.ToString("yyyy-MM-dd"), row.wIDNo, row.wIDType, row.wStatus == "A" ? "A" : "D");

                    //    string _rtn = PostDataToRESTSimple("http://10.200.63.11/account.php?r=CustomerData/CustomerInformation", _param);

                    //    Response.Write(_rtn + Environment.NewLine + Environment.NewLine);
                    //}

                    //return;


                    string _res = string.Empty;
                    string __systableErrMsg = "";
                    string __UOAppAddress = _WebApiInfo.GetSysTable_ByItemCode(new GetSysTable_ByItemCodeRt() { pItemCode = "UOAPP_URL" }, ref __systableErrMsg).Select(s => s.wValue).FirstOrDefault() ?? "";
                    if (__UOAppAddress != "") {
                        try {
                            List<GetUOAPP_AgentResult> _result = _WebApiInfo.GetUOAPP_Agent(new GetUOAPP_AgentRt() { pUpdDt = _updDt, pAgentCodeIn = _agentCodeIn }, ref _errorMsg);
                            List<GetUOAPP_AgentResult> _result500 = _result.Take(500).ToList();
                            _resultCount = _result.Count;
                            double _totalPage = Math.Ceiling(_result.Count / 500.0);
                            int i = 0;
                            while (_result500.Count > 0) {
                                i = i + 1;
                                __responseXml = new XElement("result",
                                                new XElement("token", _token),
                                                new XElement("totalPage", _totalPage),
                                                new XElement("page", i),
                                                new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                                from p in _result500
                                                select new XElement("Data",
                                                        new XElement("acsid", p.wAgentCodeIn),
                                                        new XElement("AgentType", p.wType),
                                                        new XElement("AgentCode", p.wAgentCode),
                                                        new XElement("CardNo", p.wCardNo),
                                                        new XElement("AgentCName", p.wCName),
                                                        new XElement("AgentEName", p.wEName),
                                                        new XElement("Sex", p.wSex),
                                                        new XElement("AccountTypeName", p.wAccountTypeName),
                                                        new XElement("Nationality", p.wNationality),
                                                        new XElement("BirthDate", (p.wBirthDate == null ? "" : p.wBirthDate.Value.ToString(ConstantString.STR_DATE))),
                                                        new XElement("IdCardNo", p.wIDNo),
                                                        new XElement("IdCardType", p.wIDType),
                                                        new XElement("ActionType", "I"),
                                                        new XElement("Tel", p.wBossTel),
                                                        new XElement("Status", p.wStatus == 'A' ? "A" : "D"),
                                                        new XElement("IsShareHolder", (p.wCapitalAmt ?? 0) > 0 ? "Y" : "N")
                                                    )
                                                );

                                _result.RemoveRange(0, _result500.Count);
                                _result500 = _result.Take(500).ToList();

                                //SysUtil.GetWebConfigValue("UOAppProtocol") + "://" + SysUtil.GetWebConfigValue("UOAppAddress");

                                _res = PostDataToRESTSimple(__UOAppAddress + "CustomerData/ClearCustomerInformation", "data=" + __responseXml.ToString());
                                //_log.pResponse += _res + Environment.NewLine;
                            }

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
                    ////__wcf.SaveChanges();//这个应该是不用处理

                    //Log
                    _logUtil.LogApi("API_UO_Other", "RefreshAgent", "RefreshAgent", __startCallDate, __valCollect, __responseXml);
                    Response.Write(__responseXml.ToString());
                } catch (Exception ex) {
                    string _responseStr = "[Err]" + ex.Message + "\r\n" + ex.StackTrace + "\r\n";
                    Response.Write(string.Format("{0}\t{1}\r\n{2}\r\n\r\n", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME), "", _responseStr));
                    _logUtil.LogApi("API_UO_Other", "RefreshAgent", "RefreshAgent", __startCallDate, __valCollect, string.Empty, ex);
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