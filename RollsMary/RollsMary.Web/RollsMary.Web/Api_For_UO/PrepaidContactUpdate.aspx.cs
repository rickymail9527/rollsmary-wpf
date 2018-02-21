using RollsMary.Data.RequestModels.WebApi;
using RollsMary.Share.Helper;
using RollsMary.Web.Helpers;
using System;
using System.Collections.Specialized;

namespace RollsMary.Web.Api_For_UO {
    public partial class PrepaidContactUpdate : System.Web.UI.Page {

        NameValueCollection __valCollect;
        DateTime __startCallDate = DateTime.Now;
        WebApiLogUtil _logUtil = new WebApiLogUtil();

        protected void Page_Load(object sender, EventArgs e) {

            //Data.Infos.Base.BaseInfo _baseInfo = new Data.Infos.Base.BaseInfo();
            Data.Infos.WebApi.WebApiInfo _WebApiInfo = new Data.Infos.WebApi.WebApiInfo();
            ApiUtil _util = new ApiUtil();
            int? __errCode = 0;
            string __errMsg = string.Empty;
            ApiUOResult _result = new ApiUOResult();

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
                    string pAreaCode = (__valCollect["areaCode"] is string) ? __valCollect["areaCode"].ToString() : string.Empty;
                    string pMobilePhone = (__valCollect["mobilePhone"] is string) ? __valCollect["mobilePhone"].ToString() : string.Empty;

                    //
                    if (SysUtil.IsApiLicense_Ok(pSystemId, pLicenseKey)) {
                        //Wcf __wcf = new Wcf();
                        //Wcf_Sync __wcfSync = new Wcf_Sync();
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
                        ////__wcfSync.InserteAPILog(_log);
                        //_WebApiInfo.WriteApiLog(_log, ref __errCode, ref __errMsg);
                        ////__wcf.WriteApiLog(99, _log.wApiName, _log.wQueryStr, _log.wPostData, _log.wTranType, _log.wSrc, _log.wResponse, _log.wReferRID);


                        if (!(string.IsNullOrEmpty(pCardNo) || string.IsNullOrEmpty(pAreaCode) || string.IsNullOrEmpty(pMobilePhone))) {
                            _result = _WebApiInfo.Process_PrepaidContactUpdate(pCardNo, pAreaCode, pMobilePhone);
                        } else {
                            _result = new ApiUOResult() { wResponseCode = "0", wErrorCode = "1", wMessage = "Required parameter(s) missing" };
                        }
                    } else {
                        _result = new ApiUOResult() { wResponseCode = "0", wErrorCode = "0", wMessage = "Not authorize" };
                    }

                    _logUtil.LogApi("API_UO_Other", "PrepaidContactUpdate", "PrepaidContactUpdate", __startCallDate, __valCollect, _result);

                    SysUtil.XmlResponse(_result);
                } catch (Exception ex) {
                    _logUtil.LogApi("API_UO_Other", "PrepaidContactUpdate", "PrepaidContactUpdate", __startCallDate, __valCollect, "", ex);
                }
            }
        }
    }
}