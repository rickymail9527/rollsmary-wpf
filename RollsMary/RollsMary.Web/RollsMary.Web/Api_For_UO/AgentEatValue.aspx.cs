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
    public partial class AgentEatValue : System.Web.UI.Page {
        protected void Page_Load(object sender, EventArgs e) {

            NameValueCollection __valCollect;
            WebApiInfo _webApiInfo = new WebApiInfo();
            //Data.Infos.Base.BaseInfo _baseInfo = new Data.Infos.Base.BaseInfo();

            if (!IsPostBack) {
                string pSystemId = string.Empty;
                string pLicenseKey = string.Empty;
                string pCardNo = string.Empty;
                string pYearMonth = string.Empty;
                //
                string _postData = string.Empty;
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
                if (__valCollect["YearMonth"] is string) pYearMonth = __valCollect["YearMonth"].ToString();
                //
                if (SysUtil.IsApiLicense_Ok(pSystemId, pLicenseKey)) {
                    
                    WriteApiLogRt _log = new WriteApiLogRt() {
                        pCompNo = 99,
                        pApiName = System.IO.Path.GetFileName(Request.Path).Replace(".aspx", ""),
                        pSrc = "UOCard",
                        pPostData = _postData,
                        pTranType = "I",
                        pStatus = "O",
                        pQueryStr = SysUtil.Decrpt_And_ConvertToString(Request.RawUrl, false)
                    };
                    //__wcfSync.InserteAPILog(_log);
                    //__wcf.WriteApiLog(99, _log.wApiName, _log.wQueryStr, _log.wPostData, _log.wTranType, _log.wSrc, _log.wResponse, _log.wReferRID);
                    int? __errCode = 0;
                    string __errMsg = "";
                    _webApiInfo.WriteApiLog(_log, ref __errCode, ref __errMsg);
                    ApiUOResult _result = _webApiInfo.Process_AgentEatValue(pCardNo, pYearMonth);
                    SysUtil.XmlResponse(_result);
                }
                else {
                    SysUtil.XmlResponse(null, false);
                }
            }
        }
    }
}