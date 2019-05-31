using RollsMary.Data.RequestModels.WebApi;
using RollsMary.Share.Helper;
using RollsMary.Web.Helpers;
using System;
using System.Collections.Specialized;

namespace RollsMary.Web.Api_For_UO {
    public partial class UpdateCardInfo : System.Web.UI.Page {

        ApiUtil _util = new ApiUtil();
        NameValueCollection __valCollect;
        DateTime __startCallDate = DateTime.Now;
        WebApiLogUtil _logUtil = new WebApiLogUtil();

        //Data.Infos.Base.BaseInfo _baseInfo = new Data.Infos.Base.BaseInfo();
        Data.Infos.WebApi.WebApiInfo _WebApiInfo = new Data.Infos.WebApi.WebApiInfo();

        int? __errCode = 0;
        string __errMsg = string.Empty;
        ApiUOResult _result = new ApiUOResult();
        protected void Page_Load(object sender, EventArgs e) {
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
                    string pPriCardNo = (__valCollect["pri_card_no"] is string) ? __valCollect["pri_card_no"].ToString() : string.Empty;
                    string pCardType = (__valCollect["card_type"] is string) ? __valCollect["card_type"].ToString() : string.Empty;
                    string pFirstName = (__valCollect["first_name"] is string) ? __valCollect["first_name"].ToString() : string.Empty;
                    string pLastName = (__valCollect["last_name"] is string) ? __valCollect["last_name"].ToString() : string.Empty;
                    string pEFirstName = (__valCollect["e_first_name"] is string) ? __valCollect["e_first_name"].ToString() : string.Empty;
                    string pELastName = (__valCollect["e_last_name"] is string) ? __valCollect["e_last_name"].ToString() : string.Empty;
                    string pBirthday = (__valCollect["birthday"] is string) ? __valCollect["birthday"].ToString() : string.Empty;
                    string pIdNo = (__valCollect["tx_id"] is string) ? __valCollect["tx_id"].ToString() : string.Empty;
                    string pTelCountryCode = (__valCollect["tel_country_code"] is string) ? __valCollect["tel_country_code"].ToString() : string.Empty;
                    string pTelNum = (__valCollect["tel_num"] is string) ? __valCollect["tel_num"].ToString() : string.Empty;

                    if (SysUtil.IsApiLicense_Ok(pSystemId, pLicenseKey)) {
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


                        if (!(string.IsNullOrEmpty(pCardNo))) {
                            _result = _WebApiInfo.Process_UpdateCardInfo(pCardNo, pPriCardNo, pCardType, pFirstName, pLastName, pEFirstName, pELastName, pBirthday, pIdNo, pTelCountryCode, pTelNum);
                        } else {
                            _result = new ApiUOResult() { wResponseCode = "0", wErrorCode = "1", wMessage = "Required parameter(s) missing" };
                        }

                        _logUtil.LogApi("API_UO_Other", "UpdateCardInfo", "UpdateCardInfo", __startCallDate, __valCollect, _result);
                    } else {
                        _result = new ApiUOResult() { wResponseCode = "0", wErrorCode = "0", wMessage = "Not authorize" };
                    }
                    SysUtil.XmlResponse(_result);
                } catch (Exception ex) {
                    _logUtil.LogApi("API_UO_Other", "UpdateCardInfo", "UpdateCardInfo", __startCallDate, __valCollect, "", ex);
                }
            }
        }
    }
}