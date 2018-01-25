using RollsMary.Data.Infos.WebApi;
using RollsMary.Data.RequestModels.WebApi;
using RollsMary.Web.Helpers;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace RollsMary.Web.Api_For_UO {
    public partial class GetXiaoFeiByCardNo : System.Web.UI.Page {
        protected void Page_Load(object sender, EventArgs e) {

            NameValueCollection __valCollect;
            WebApiInfo _webApiInfo = new WebApiInfo();
            //RollsMary.Data.Infos.Base.BaseInfo _baseInfo = new RollsMary.Data.Infos.Base.BaseInfo();

            if (!IsPostBack) {
                string pSystemId = string.Empty;
                string pLicenseKey = string.Empty;
                string pCardNo = string.Empty;
                string pStartFrom = string.Empty;
                //
                string _postData = string.Empty;

                int? _errCode = 0;
                string _errMsg = "";

                if (Request.Form.Count > 0) {
                    __valCollect = Request.Form;
                    foreach (string _key in Request.Form.AllKeys) {
                        _postData += string.Format("{0}={1}&", _key, Request.Form.GetValues(_key)[0]);
                    }
                }
                else
                    __valCollect = SysUtil.Decrpt_And_Convert(Request.RawUrl, false);
                if (__valCollect["system_id"] is string) pSystemId = __valCollect["system_id"].ToString();
                if (__valCollect["license_key"] is string) pLicenseKey = __valCollect["license_key"].ToString();
                if (__valCollect["card_no"] is string) pCardNo = __valCollect["card_no"].ToString();
                if (__valCollect["start_from"] is string) pStartFrom = __valCollect["start_from"].ToString();

                //
                if (SysUtil.IsApiLicense_Ok(pSystemId, pLicenseKey)) {
               
                    WriteApiLogRt _log = new WriteApiLogRt() {
                        pCompNo = 99,
                        pSrc = "UOCard",
                        pPostData = _postData,
                        pTranType = "I",
                        pStatus = "O",
                        pApiName = System.IO.Path.GetFileName(Request.Path).Replace(".aspx", ""),
                        pQueryStr = SysUtil.Decrpt_And_ConvertToString(Request.RawUrl, false),

                    };
                    //__wcfSync.InserteAPILog(_log);
                    _webApiInfo.WriteApiLog(_log, ref _errCode, ref _errMsg);
                    //__wcf.WriteApiLog(99, _log.wApiName, _log.wQueryStr, _log.wPostData, _log.wTranType, _log.wSrc, _log.wResponse, _log.wReferRID);
                    ApiUOResult _result = new ApiUOResult() { wResponseCode = "1" };
                    if (string.IsNullOrEmpty(pCardNo)) {
                        _result.wResponseCode = "0"; _result.wErrorCode = "1001"; _result.wMessage = "Agent Card Number Not Provided";
                    }
                    else if (string.IsNullOrEmpty(pStartFrom)) {
                        _result.wResponseCode = "0"; _result.wErrorCode = "1001"; _result.wMessage = "Year month period not provided";
                    }
                    else {                        
                        _result = _webApiInfo.Process_GetXiaoFeiByCardNo(pCardNo, pStartFrom);
                        SysUtil.XmlResponse(_result);
                    }
                }
                else {
                    SysUtil.XmlResponse(null, false);
                }
            }
        }
    }
}