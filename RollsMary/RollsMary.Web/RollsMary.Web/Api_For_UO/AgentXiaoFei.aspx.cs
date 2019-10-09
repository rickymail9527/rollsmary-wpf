using RollsMary.Data.Infos.WebApi;
using RollsMary.Data.RequestModels.WebApi;
using RollsMary.Share.Helper;
using RollsMary.Web.Helpers;
using System;
using System.Collections.Specialized;

namespace RollsMary.Web.Api_For_UO {
    public partial class AgentXiaoFei : System.Web.UI.Page {

        NameValueCollection __valCollect;
        WebApiInfo _webApiInfo = new WebApiInfo();
        DateTime __startCallDate = DateTime.Now;
        WebApiLogUtil _logUtil = new WebApiLogUtil();

        protected void Page_Load(object sender, EventArgs e) {
            //RollsMary.Data.Infos.Base.BaseInfo _baseInfo = new Data.Infos.Base.BaseInfo();

            if (!IsPostBack) {
                try {
                    string pSystemId = string.Empty;
                    string pLicenseKey = string.Empty;
                    string pCardNo = string.Empty;
                    string pYear = string.Empty;
                    string pMonth = string.Empty;
                    string pMoney = string.Empty;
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
                    if (__valCollect["year"] is string) pYear = __valCollect["year"].ToString();
                    if (__valCollect["month"] is string) pMonth = __valCollect["month"].ToString();
                    if (__valCollect["money"] is string) pMoney = __valCollect["money"].ToString();

                    ApiUOResult _result = new ApiUOResult();
                    decimal _money = 0;

                    if (string.IsNullOrEmpty(pMoney) || !decimal.TryParse(pMoney, out _money)) {
                        _result.wResponseCode = "0"; _result.wErrorCode = "1001"; _result.wMessage = "Amount not provided";
                    } else if (SysUtil.IsApiLicense_Ok(pSystemId, pLicenseKey)) {
                        //WriteApiLogRt _log = new WriteApiLogRt() {
                        //    pCompNo = 99,
                        //    pApiName = System.IO.Path.GetFileName(Request.Path).Replace(".aspx", ""),
                        //    pSrc = "UOCard",
                        //    pPostData = _postData,
                        //    pTranType = "I",
                        //    pStatus = "O",
                        //    pQueryStr = SysUtil.Decrpt_And_ConvertToString(Request.RawUrl, false)
                        //};
                        ////__wcf.WriteApiLog(99, _log.wApiName, _log.wQueryStr, _log.wPostData, _log.wTranType, _log.wSrc, _log.wResponse, _log.wReferRID);
                        //int? __errCode = 0;
                        //string __errMsg = "";
                        //_webApiInfo.WriteApiLog(_log, ref __errCode, ref __errMsg);

                        _result = _webApiInfo.Process_GetYongValue(pCardNo, pYear + pMonth);
                        _result.wResponseCode = (_result.wCommAmt >= _money) ? "1" : "0";
                        SysUtil.XmlResponse(_result);

                        _logUtil.LogApi("API_UO_Other", "AgentXiaoFei", "AgentXiaoFei", __startCallDate, __valCollect, SysUtil.XmlResponse(_result));
                    } else {
                        SysUtil.XmlResponse(null, false);
                    }
                } catch (Exception ex) {
                    _logUtil.LogApi("API_UO_Other", "AgentXiaoFei", "AgentXiaoFei", __startCallDate, __valCollect, "", ex);
                }
            }
        }
    }
}