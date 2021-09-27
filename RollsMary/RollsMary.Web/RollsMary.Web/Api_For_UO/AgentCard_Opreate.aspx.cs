using RollsMary.Data.Infos.WebApi;
using RollsMary.Data.RequestModels.WebApi;
using RollsMary.Share.Helper;
using RollsMary.Web.Helpers;
using System;
using System.Collections.Specialized;

namespace RollsMary.Web.Api_For_UO {
    public partial class AgentCard_Opreate : System.Web.UI.Page {

        NameValueCollection __valCollect;
        WebApiInfo _webApiInfo = new WebApiInfo();
        DateTime __startCallDate = DateTime.Now;
        WebApiLogUtil _logUtil = new WebApiLogUtil();

        protected void Page_Load(object sender, EventArgs e) {
            //Data.Infos.Base.BaseInfo _baseInfo = new Data.Infos.Base.BaseInfo();
            if (!IsPostBack) {
                try {
                    string pSystemId = string.Empty;
                    string pLicenseKey = string.Empty;
                    string pCardNo = string.Empty;
                    string pAgentCode = string.Empty;
                    string pCardType = string.Empty;
                    string pMethod = string.Empty;
                    string pReceived = "Y";
                    //
                    string _postData = string.Empty;
                    if (Request.Form.Count > 0) {
                        __valCollect = Request.Form;
                        foreach (string _key in Request.Form.AllKeys) {
                            _postData += string.Format("{0}={1}&", _key, Request.Form.GetValues(_key)[0]);
                        }
                    } else
                        __valCollect = SysUtil.Decrpt_And_Convert(Request.RawUrl, false);
                    if (__valCollect["system_id"] is string) pSystemId = __valCollect["system_id"].ToString();
                    if (__valCollect["license_key"] is string) pLicenseKey = __valCollect["license_key"].ToString();
                    if (__valCollect["card_no"] is string) pCardNo = __valCollect["card_no"].ToString();
                    if (__valCollect["agent_code"] is string) pAgentCode = __valCollect["agent_code"].ToString();
                    if (__valCollect["card_type"] is string) pCardType = __valCollect["card_type"].ToString();
                    if (__valCollect["method"] is string) pMethod = __valCollect["method"].ToString();
                    if (__valCollect["received"] is string) pReceived = __valCollect["received"].ToString();
                    //
                    if (SysUtil.IsApiLicense_Ok(pSystemId, pLicenseKey)) {

                        //Wcf_Sync __wcfSync = new Wcf_Sync();

                        ApiUOResult _result = _webApiInfo.Process_AgentCardOperate(pAgentCode, pCardNo, pCardType, pMethod, pReceived);
                        string _response = SysUtil.XmlResponse(_result);

                        //WriteApiLogRt _log = new WriteApiLogRt() {
                        //    pCompNo = 99,
                        //    pApiName = System.IO.Path.GetFileName(Request.Path).Replace(".aspx", ""),
                        //    pSrc = "UOCard",
                        //    pPostData = _postData,
                        //    pTranType = "I",
                        //    pStatus = "O",
                        //    pQueryStr = SysUtil.Decrpt_And_ConvertToString(Request.RawUrl, false),
                        //    pResponse = _response,
                        //};

                        //int? __errCode = 0;
                        //string __errMsg = "";
                        //_webApiInfo.WriteApiLog(_log, ref __errCode, ref __errMsg);

                        //  __wcf.WriteApiLog(99, Path.GetFileName(Request.Path).Replace(".aspx", ""), Util.Decrpt_And_ConvertToString(Request.RawUrl, false),
                        // _postData, "I", "UOCard", _response, null);

                        _logUtil.LogApi("API_UO_Other", "AgentCard_Opreate", "AgentCard_Opreate", __startCallDate, __valCollect, _response);
                    } else {
                        SysUtil.XmlResponse(null, false);
                    }
                } catch (Exception ex) {
                    _logUtil.LogApi("API_UO_Other", "AgentCard_Opreate", "AgentCard_Opreate", __startCallDate, __valCollect, "", ex);
                }
            }
        }
    }
}
