using Newtonsoft.Json;
using RollsMary.Data.Infos.WebApi;
using RollsMary.Data.RequestModels.WebApi;
using RollsMary.Share.Helper;
using RollsMary.Web.Helpers;
using System;
using System.Collections.Specialized;

namespace RollsMary.Web.Api_For_UO {
    public partial class AgentCard : System.Web.UI.Page {

        WebApiInfo _webApiInfo = new WebApiInfo();
        ApiUtil _util = new ApiUtil();
        NameValueCollection __valCollect;
        DateTime __startCallDate = DateTime.Now;
        WebApiLogUtil _logUtil = new WebApiLogUtil();


        protected void Page_Load(object sender, EventArgs e) {
            //Ensure SessionID in order to prevent the folloing exception
            //when the Application Pool Recycles
            //[HttpException]: Session state has created a session id, but cannot
            //    save it because the response was already flushed by 
            string sessionId = Session.SessionID;
            //Data.Infos.Base.BaseInfo _baseInfo = new Data.Infos.Base.BaseInfo();

            if (!IsPostBack) {
                try {
                    string pSystemId = string.Empty;
                    string pLicenseKey = string.Empty;
                    string pCardNo = string.Empty;
                    string pOldCardNo = string.Empty;
                    string pNewCardNo = string.Empty;
                    string pCardType = string.Empty;
                    string pMethod = string.Empty;
                    string pAction = string.Empty;
                    string pAreaCode = string.Empty;
                    string pMobilePhone = string.Empty;
                    int pCasino = 0;
                    string pConsumptionType = string.Empty;

                    string pTxId = string.Empty;
                    string pAgentCode = string.Empty;
                    string pShopName = string.Empty;
                    string pInternalTx = string.Empty;
                    string pTypeStr = string.Empty;
                    DateTime pTxTime = new DateTime(1900, 1, 1);
                    string pTxYear = string.Empty;
                    string pTxMonth = string.Empty;
                    decimal pTotalPrice = 0;
                    string pCurrCode = string.Empty;
                    string pExpCategory = string.Empty;
                    string pCustName = string.Empty;
                    string pAuthorizer_CRM = string.Empty;
                    string pProductCategory = string.Empty;
                    string pProductDetail = string.Empty;


                    string _postData = string.Empty;
                    //2019-10-10_11:39:57 加上PostData Log到RollsMary_Sync.dbo.eAPILogDone
                    string _postDataLogStr = string.Empty;
                    if (Request.Form.Count > 0) {
                        __valCollect = Request.Form;
                        foreach (string _key in Request.Form.AllKeys) {
                            _postData += string.Format("{0}={1}&", _key, Request.Form.GetValues(_key)[0]);
                            _postDataLogStr += string.Format("[{0}={1}]&", _key, Request.Form.GetValues(_key)[0]);
                        }
                    } else
                        __valCollect = SysUtil.Decrpt_And_Convert(Request.RawUrl, false);
                    if (__valCollect["system_id"] is string) pSystemId = __valCollect["system_id"].ToString();
                    if (__valCollect["license_key"] is string) pLicenseKey = __valCollect["license_key"].ToString();
                    if (__valCollect["tx_id"] is string) pTxId = __valCollect["tx_id"].ToString();
                    if (__valCollect["card_no"] is string) pCardNo = __valCollect["card_no"].ToString();
                    if (__valCollect["card_type"] is string) pCardType = __valCollect["card_type"].ToString();
                    if (__valCollect["shop_name"] is string) pShopName = __valCollect["shop_name"].ToString();
                    if (__valCollect["internal_tx"] is string) pInternalTx = __valCollect["internal_tx"].ToString();
                    if (__valCollect["type_str"] is string) pTypeStr = __valCollect["type_str"].ToString();
                    if (__valCollect["tx_time"] is string) DateTime.TryParse(__valCollect["tx_time"].ToString(), out pTxTime);
                    if (__valCollect["tx_year"] is string) pTxYear = __valCollect["tx_year"].ToString();
                    if (__valCollect["tx_month"] is string) pTxMonth = __valCollect["tx_month"].ToString();
                    if (__valCollect["total_price"] is string) decimal.TryParse(__valCollect["total_price"].ToString(), out pTotalPrice);
                    if (__valCollect["casino"] is string) int.TryParse(__valCollect["casino"].ToString(), out pCasino);
                    if (__valCollect["consumption_type"] is string) pConsumptionType = __valCollect["consumption_type"].ToString();
                    if (__valCollect["currency"] is string) pCurrCode = __valCollect["currency"].ToString();
                    if (__valCollect["exp_category"] is string) pExpCategory = __valCollect["exp_category"].ToString();
                    if (__valCollect["customer_name"] is string) pCustName = __valCollect["customer_name"].ToString();
                    if (__valCollect["authorizer_name"] is string) pAuthorizer_CRM = __valCollect["authorizer_name"].ToString();
                    if (__valCollect["product_category"] is string) pProductCategory = __valCollect["product_category"].ToString();
                    if (__valCollect["product_detail"] is string) pProductDetail = __valCollect["product_detail"].ToString();


                    if (SysUtil.IsApiLicense_Ok(pSystemId, pLicenseKey)) {

                        //Wcf_Sync __wcfSync = new Wcf_Sync();
                        _util.HttpContextCurrentAppSet("gbFromUO", "Y");
                        //WriteApiLogRt _log = new WriteApiLogRt() {
                        //    pCompNo = 99,
                        //    pApiName = Path.GetFileName(Request.Path).Replace(".aspx", ""),
                        //    pSrc = "UOCard",
                        //    pPostData = _postData,
                        //    pTranType = "I",
                        //    pStatus = "O",
                        //    pQueryStr = SysUtil.Decrpt_And_ConvertToString(Request.RawUrl, false)
                        //};
                        //__wcfSync.InserteAPILog(_log);
                        //_webApiInfo.WriteApiLog(99, _log.wApiName, _log.wQueryStr, _log.wPostData, _log.wTranType, _log.wSrc, _log.wResponse, _log.wReferRID);

                        //int? __errCode = 0;
                        //string __errMsg = "";
                        //_webApiInfo.WriteApiLog(_log, ref __errCode, ref __errMsg);

                        RollsMary.Data.RequestModels.WebApi.Process_AgentCardRt _rt = new Data.RequestModels.WebApi.Process_AgentCardRt() {
                            pTxId = pTxId,
                            bMainCompNo = 99,
                            pCompNo = pCasino,
                            pCardNo = pCardNo,
                            pShopName = pShopName,
                            pInternalTx = pInternalTx,
                            pCardType = pTypeStr,
                            pTxTime = pTxTime,
                            pTxYear = pTxYear,
                            pTxMonth = pTxMonth,
                            pTotalPrice = pTotalPrice,
                            pCompsumptionType = pConsumptionType,
                            pCurrCode = pCurrCode,
                            pExpCategory = pExpCategory,
                            pCustName = pCustName ?? "",
                            pAuthorizer_CRM = pAuthorizer_CRM ?? "",
                            pProductCategory = pProductCategory ?? "",
                            pProductDetail = pProductDetail ?? ""
                        };
                        ApiUOResult _result = _webApiInfo.Process_AgentCard(_rt);
                        string _xmlResponse = SysUtil.XmlResponse(_result); // 2018-04-11 Fix Api_For_UO/AgentCard.aspx有2組XML OUTPUT 的Bug

                        _logUtil.LogApi("API_UO_Other", "AgentCard", "AgentCard", __startCallDate, __valCollect, _xmlResponse);
                        //2019-08-21 18:01:52 加API Log
                        try {
                            //2019-10-10_11:39:57 加上PostData Log到RollsMary_Sync.dbo.eAPILogDone
                            _webApiInfo.WriteApiLog(99, "AgentCard", Request.RawUrl, _postDataLogStr + JsonConvert.SerializeObject(__valCollect), "O", "API_UO_Other", _xmlResponse, 0, "C");
                        } finally { }
                    } else {
                        SysUtil.XmlResponse(null, false);
                    }
                } catch (Exception ex) {
                    _logUtil.LogApi("API_UO_Other", "AgentCard", "AgentCard", __startCallDate, __valCollect, "", ex);
                    try {
                        _webApiInfo.WriteApiLog(99, "AgentCard", Request.RawUrl, JsonConvert.SerializeObject(__valCollect), "O", "API_UO_Other", ex.Message + ex.StackTrace, 0, "C");
                    } finally { }
                }
            }
        }
    }
}