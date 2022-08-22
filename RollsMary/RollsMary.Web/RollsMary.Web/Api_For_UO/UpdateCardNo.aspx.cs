using RollsMary.Data.RequestModels.WebApi;
using RollsMary.Share.Helper;
using RollsMary.Web.Helpers;
using System;
using System.Collections.Specialized;

namespace RollsMary.Web.Api_For_UO {
    public partial class UpdateCardNo : System.Web.UI.Page {

        NameValueCollection __valCollect;
        DateTime __startCallDate = DateTime.Now;
        WebApiLogUtil _logUtil = new WebApiLogUtil();

        protected void Page_Load(object sender, EventArgs e) {
            ApiUtil _util = new ApiUtil();
            //Data.Infos.Base.BaseInfo _baseInfo = new Data.Infos.Base.BaseInfo();
            Data.Infos.WebApi.WebApiInfo _WebApiInfo = new Data.Infos.WebApi.WebApiInfo();

            int? __errCode = 0;
            string __errMsg = string.Empty;
            ApiUOResult _result = new ApiUOResult() { wResponseCode = "0" };//need to do

            if (!IsPostBack) {
                try {
                    string _postData = string.Empty;
                    if (Request.Form.Count > 0) {
                        __valCollect = Request.Form;
                        foreach (string _key in Request.Form.AllKeys) {
                            _postData += string.Format("{0}={1}&", _key, Request.Form.GetValues(_key)[0]);
                        }
                    } else
                        __valCollect = SysUtil.Decrpt_And_Convert(Request.RawUrl, false);

                    string pSystemId = (__valCollect["system_id"] is string) ? __valCollect["system_id"].ToString() : string.Empty;
                    string pLicenseKey = (__valCollect["license_key"] is string) ? __valCollect["license_key"].ToString() : string.Empty;
                    string pCardNo = (__valCollect["card_no"] is string) ? __valCollect["card_no"].ToString() : string.Empty;
                    string pOldCardNo = (__valCollect["oldcard_no"] is string) ? __valCollect["oldcard_no"].ToString() : string.Empty;
                    string pType = (__valCollect["type"] is string) ? __valCollect["type"].ToString() : string.Empty;
                    string pReceived = (__valCollect["received"] is string) ? __valCollect["received"].ToString() : "Y";

                    if (SysUtil.IsApiLicense_Ok(pSystemId, pLicenseKey)) {
                        _util.HttpContextCurrentAppSet("gbFromUO", "Y");
                        //WriteApiLogRt _log = new WriteApiLogRt() {
                        //    pCompNo = 99,
                        //    pSrc = "UOCard",
                        //    pTranType = "I",
                        //    pApiName = Path.GetFileName(Request.Path).Replace(".aspx", ""),
                        //    pQueryStr = SysUtil.Decrpt_And_ConvertToString(Request.RawUrl, false),
                        //    pPostData = _postData,
                        //    pFailCnt = 0,
                        //};
                        //_WebApiInfo.WriteApiLog(_log, ref __errCode, ref __errMsg);


                        if (!(string.IsNullOrEmpty(pCardNo) || string.IsNullOrEmpty(pOldCardNo) || string.IsNullOrEmpty(pType))) {
                            _result = _WebApiInfo.Process_UpdateCardNo(pCardNo, pOldCardNo, pType, pReceived);
                        } else {
                            _result = new ApiUOResult() { wResponseCode = "0", wErrorCode = "1", wMessage = "Required parameter(s) missing" };
                        }
                        _logUtil.LogApi("API_UO_Other", "UpdateCardNo", "UpdateCardNo", __startCallDate, __valCollect, _result);
                    } else {
                        _result = new ApiUOResult() { wResponseCode = "0", wErrorCode = "0", wMessage = "Not authorize" };
                    }

                    SysUtil.XmlResponse(_result);
                } catch (Exception ex) {
                    _logUtil.LogApi("API_UO_Other", "UpdateCardNo", "UpdateCardNo", __startCallDate, __valCollect, "", ex);
                }
            }
        }
    }
}