using RollsMary.Data.DataContext.WebApiContext;
using RollsMary.Data.Infos.WebApi;
using RollsMary.Data.RequestModels.WebApi;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Web.Helpers;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Linq;
using System.Xml.Linq;

namespace RollsMary.Web.Api_For_UO {
    public partial class BTMCard : System.Web.UI.Page {

        WebApiInfo _webApiInfo = new WebApiInfo();
        //RollsMary.Data.Infos.Base.BaseInfo _baseInfo = new Data.Infos.Base.BaseInfo();
        NameValueCollection __valCollect;

        XElement __responseXml = new XElement("Empty");

        string __systemId = string.Empty;
        string __licenseKey = string.Empty;
        string __apiName = string.Empty;
        string __agentCode = string.Empty;
        string __cardNo = string.Empty;
        string __yearMth = string.Empty;
        int __compNo = 0;
        string __cageCodeIn = string.Empty;
        string __vipRoomId = string.Empty;
        decimal __amount;
        string __cardType = string.Empty;
        string __txID = string.Empty;
        string __shopName = string.Empty;
        string __internalTx = string.Empty;
        string __typeStr = string.Empty;
        DateTime __txTime;
        string __consumptionType = string.Empty;
        int __drinkGrp = 0;
        string __expType = string.Empty;
        string __currCode = string.Empty;

        int __errCode = 0;
        string __errMsg = string.Empty;

        int? _errCode_wcf = 0;
        string _errMsg_wcf = "";

        protected void Page_Load(object sender, EventArgs e) {
            DateTime __startCallDate = DateTime.Now;
            WebApiLogUtil _logUtil = new WebApiLogUtil();
            // ***** For Elite Card (No Use Now) ******* //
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

                    if (__valCollect["systemId"] is string) __systemId = __valCollect["systemId"].ToString();
                    if (__valCollect["licenseKey"] is string) __licenseKey = __valCollect["licenseKey"].ToString();
                    if (__valCollect["apiName"] is string) __apiName = __valCollect["apiName"].ToString();
                    if (__valCollect["agentCode"] is string) __agentCode = __valCollect["agentCode"].ToString();
                    if (__valCollect["cardNo"] is string) __cardNo = __valCollect["cardNo"].ToString();
                    if (__valCollect["yearMth"] is string) __yearMth = __valCollect["yearMth"].ToString();
                    if (__valCollect["compNo"] is string) int.TryParse(__valCollect["compNo"].ToString(), out __compNo);
                    if (__valCollect["roomId"] is string) __vipRoomId = __valCollect["roomId"].ToString();
                    if (__valCollect["amount"] is string) decimal.TryParse(__valCollect["amount"].ToString(), out __amount);
                    if (__valCollect["cardType"] is string) __cardType = __valCollect["cardType"].ToString();
                    if (__valCollect["txID"] is string) __txID = __valCollect["txID"].ToString();
                    if (__valCollect["shopName"] is string) __shopName = __valCollect["shopName"].ToString();
                    if (__valCollect["internalTx"] is string) __internalTx = __valCollect["internalTx"].ToString();
                    if (__valCollect["typeStr"] is string) __typeStr = __valCollect["typeStr"].ToString();
                    if (__valCollect["txTime"] is string) DateTime.TryParse(__valCollect["txTime"].ToString(), out __txTime);
                    if (__valCollect["consumptionType"] is string) __consumptionType = __valCollect["consumptionType"].ToString();
                    if (__valCollect["drinkGrp"] is string) int.TryParse(__valCollect["drinkGrp"].ToString(), out __drinkGrp);
                    if (__valCollect["expType"] is string) __expType = __valCollect["expType"].ToString();
                    if (__valCollect["currency"] is string) __currCode = __valCollect["currency"].ToString();

                    //WriteApiLogRt _log = new WriteApiLogRt() {
                    //    pCompNo = 99,
                    //    pSrc = "BTM",
                    //    pPostData = _postData,
                    //    pTranType = "I",
                    //    pFailCnt = 0,
                    //    pStatus = "O",
                    //    pApiName = __apiName,
                    //    pQueryStr = SysUtil.Decrpt_And_ConvertToString(Request.RawUrl, false),

                    //};

                    if (SysUtil.IsApiLicense_Ok(__systemId, __licenseKey) || true) {

                        if (string.IsNullOrEmpty(__agentCode) && !string.IsNullOrEmpty(__cardNo)) {
                            GetAgentBySmartCardRt _agentRt = new GetAgentBySmartCardRt() { pCardNo = __cardNo };
                            string _errMsg = "";
                            List<GetAgentBySmartCardResult> _mAgent = _webApiInfo.GetAgentBySmartCard(_agentRt, ref _errMsg);
                            if (_mAgent.Any()) {
                                __agentCode = _mAgent.FirstOrDefault().wAgentCode;
                            }
                        }

                        switch (__apiName) {
                            case "HasEnoughPoints":
                                GetHasEnoughPoints();
                                break;
                            case "ExpTran":
                                ExpTran();
                                break;
                            default:
                                break;
                        }
                    } else {
                        __errCode = 1;
                        __errMsg = "No Access Right";
                    }

                    if (__errCode != 0) {
                        __responseXml = new XElement("result",
                                        new XElement("Code", __errCode),
                                        new XElement("Msg", __errMsg),
                                        new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME))
                                        );
                    }

                    //_log.pResponse = __responseXml.ToString();
                    //__wcfSync.InserteAPILog(_log);
                    //__wcf.WriteApiLog(98, _log.wApiName, _log.wQueryStr, _log.wPostData, _log.wTranType, _log.wSrc, _log.wResponse, _log.wReferRID);

                    //_webApiInfo.WriteApiLog(_log, ref _errCode_wcf, ref _errMsg_wcf);

                    //Log
                    _logUtil.LogApi("API_UO_Other", "BTMCard", __apiName, __startCallDate, __valCollect, __responseXml);
                    Response.Write(__responseXml.ToString());
                } catch (Exception ex) {
                    string _responseStr = "[Err]" + ex.Message + "\r\n" + ex.StackTrace + "\r\n";
                    Response.Write(string.Format("{0}\t{1}\r\n{2}\r\n\r\n", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME), "", _responseStr));
                    _logUtil.LogApi("API_UO_Other", "BTMCard", __apiName, __startCallDate, __valCollect, string.Empty, ex);
                }
            }
        }

        private void GetHasEnoughPoints() {
            if (string.IsNullOrEmpty(__cardNo) || string.IsNullOrEmpty(__yearMth) || string.IsNullOrEmpty(__cardType)) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else if (false) {
                // check elite card exsists
            } else {
                if (__cardType == "29" || __cardType == "30" || __cardType == "31") {
                    __cardType = "ELITE";
                } else
                    __cardType = "SUN";
                GetExpenseOsCreditByCardRt _creditRt = new GetExpenseOsCreditByCardRt() {
                    pCompNo = __compNo,
                    pCageCodeIn = __cageCodeIn,
                    pCardNo = __cardNo,
                    pType = __cardType,
                    pYearMth = __yearMth,
                    pExpDatetime = null,
                    pExpType = __expType,
                    pExpense = __amount
                };
                decimal? _result = _webApiInfo.GetExpenseOsCreditByCard(_creditRt, ref _errCode_wcf, ref _errMsg_wcf);

                if (__errCode == 0) {
                    __responseXml = new XElement("result",
                                    new XElement("Code", __errCode),
                                    new XElement("Msg", "Success"),
                                    new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                    new XElement("Count", 1),
                                    new XElement("Data",
                                            new XElement("IsEnough", _result >= 0 ? "Y" : "N")
                                            ));
                }
            }
        }

        private void ExpTran() {
            if (__compNo == 0 || (string.IsNullOrEmpty(__cardNo)) || string.IsNullOrEmpty(__yearMth) || string.IsNullOrEmpty(__cardType)) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else if (false) {
                // check elite card exsists
            } else {
                if (__cardType == "29" || __cardType == "30" || __cardType == "31") {
                    __cardType = "ELITE";
                } else
                    __cardType = "SUN";
                Process_AgentCardRt _rt = new Process_AgentCardRt() {
                    pTxId = __txID,
                    pCompNo = __compNo,
                    bMainCompNo = 99,
                    pCardNo = __cardNo,
                    pShopName = __shopName,
                    pInternalTx = __internalTx,
                    pCardType = __cardType,
                    pTxTime = __txTime,
                    pTxYear = __yearMth.Substring(0, 4),
                    pTxMonth = __yearMth.Substring(3, 2),
                    pTotalPrice = __amount,
                    pCompsumptionType = __consumptionType,
                    pCurrCode = __currCode,
                    pExpCategory = "",
                    pCustName = "",
                    pProductCategory = "",
                    pProductDetail = ""
                };
                ApiUOResult _result = _webApiInfo.Process_AgentCard(_rt);

                if (__errCode == 0) {
                    __responseXml = new XElement("result",
                                    new XElement("Code", _result.wErrorCode),
                                    new XElement("Msg", _result.wMessage),
                                    new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                    new XElement("Count", 1),
                                    new XElement("Data",
                                            new XElement("txID", _result.wTxID)
                                            ));
                }
            }
        }
    }
}