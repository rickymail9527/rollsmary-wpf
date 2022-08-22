using AcsFabric.Data.Helper;
using Newtonsoft.Json;
using RollsMary.Data.DataContext.WebApiContext;
using RollsMary.Data.RequestModels;
using RollsMary.Data.RequestModels.WebApi;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Resources;
using RollsMary.Web.Helpers;
using RollsMary.Web.Models;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Linq;
using System.Web.UI.WebControls;
using System.Xml;
using System.Xml.Linq;

namespace RollsMary.Web.Api_For_CRM {
    public partial class ForeignTran : System.Web.UI.Page {
        ApiUtil _util = new ApiUtil();
        //Data.Infos.Base.BaseInfo _baseInfo = new Data.Infos.Base.BaseInfo();
        //Data.Infos.Agent.AgentInfo _AgentInfo = new Data.Infos.Agent.AgentInfo();
        //Data.Infos.Core.CoreInfo _CoreInfo = new Data.Infos.Core.CoreInfo();
        Data.Infos.WebApi.WebApiInfo _WebApiInfo = new Data.Infos.WebApi.WebApiInfo();
        NameValueCollection __valCollect;

        XElement __responseXml = new XElement("Empty");

        string __systemId = string.Empty;
        string __licenseKey = string.Empty;
        string __apiName = string.Empty;
        string __agentCode = string.Empty;
        string __agentCodeIn = string.Empty;
        string __cardNo = string.Empty;
        string __tourNo = string.Empty;
        string __tourType = string.Empty;
        string __gameSite = string.Empty;
        DateTime __startDate = DateTime.MinValue;
        string __tourRemark = string.Empty;
        string __customerID = string.Empty;
        string __customerInfo = null;
        List<CustomerInfo> __customerInfoLst = null;
        List<mForeignTourDtl> __foreignTourDtlLst = new List<mForeignTourDtl>();
        int? __errCode = 0;
        string __errMsg = string.Empty;

        protected void Page_Load(object sender, EventArgs e) {
            DateTime __startCallDate = DateTime.Now;
            WebApiLogUtil _logUtil = new WebApiLogUtil();
            if (!IsPostBack) {
                try {
                    __startCallDate = DateTime.Now;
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
                    if (__valCollect["agentCodeIn"] is string) __agentCodeIn = __valCollect["agentCodeIn"].ToString();
                    if (__valCollect["cardNo"] is string) __cardNo = __valCollect["cardNo"].ToString();
                    if (__valCollect["tourNo"] is string) __tourNo = __valCollect["tourNo"].ToString();
                    if (__valCollect["tourType"] is string) __tourType = __valCollect["tourType"].ToString();
                    if (__valCollect["gameSite"] is string) __gameSite = __valCollect["gameSite"].ToString();
                    if (__valCollect["startDate"] is string) DateTime.TryParse(__valCollect["startDate"].ToString(), out __startDate);
                    if (__valCollect["tourRemark"] is string) __tourRemark = __valCollect["tourRemark"].ToString();
                    if (__valCollect["customerInfo"] is string) __customerInfo = __valCollect["customerInfo"].ToString();
                    if (__valCollect["customerID"] is string) __customerID = __valCollect["customerID"].ToString();

                    //WriteApiLogRt _log = new WriteApiLogRt() {
                    //    pCompNo = 99,
                    //    pSrc = "CRM",
                    //    pApiName = __apiName,
                    //    pQueryStr = SysUtil.Decrpt_And_ConvertToString(Request.RawUrl, false),
                    //    pPostData = _postData,
                    //    pTranType = "I",
                    //    pFailCnt = 0,
                    //    pStatus = "O",
                    //    pActionDt = null,
                    //    pType = String.Empty
                    //};

                    if (SysUtil.IsApiLicense_Ok(__systemId, __licenseKey) || true) {
                        _util.HttpContextCurrentAppSet("gbFromUO", "Y");
                        if (string.IsNullOrEmpty(__agentCode) && !string.IsNullOrEmpty(__cardNo)) {
                            List<GetAgentBySmartCardResult> _mAgent = _WebApiInfo.GetAgentBySmartCard(new GetAgentBySmartCardRt() { pCardNo = __cardNo }, ref __errMsg); //--- call [spq].[GetAgentBySmartCard] 獲取 wAgentCode. need to do
                            if (_mAgent.Any()) {
                                __agentCodeIn = _mAgent.FirstOrDefault().wAgentCodeIn;
                            }
                        }

                        if (string.IsNullOrEmpty(__agentCodeIn) && !string.IsNullOrEmpty(__agentCode)) {
                            //  "UpdateForeignTour" Special Case: CRM pass 入來的agentCode, 其實是AgentCodeIn, 因要解決wAgentCode_old 是Empty String 問題(外線)
                            if (__apiName == "UpdateForeignTour") {
                                int _codein;
                                List<GetAgentByCodeInResult> _agent = new List<GetAgentByCodeInResult>();
                                if (int.TryParse(__agentCode, out _codein)) {
                                    _agent = _WebApiInfo.GetAgentByCodeIn(__agentCode);
                                    if (_agent != null && _agent.Count > 0)
                                        __agentCodeIn = _agent.Select(s => s.wAgentCodeIn).FirstOrDefault();
                                    else {
                                        __errCode = 2;
                                        __errMsg = "Invalid parameter(s) provided (Agent ID)";
                                    }
                                } else {
                                    __errCode = 2;
                                    __errMsg = "Invalid parameter(s) provided (Agent ID)";
                                }
                            } else {
                                __agentCodeIn = _WebApiInfo.GetAgentByAgentCode_ForApi(__agentCode).Select(s => s.wAgentCodeIn).FirstOrDefault();
                            }
                        }

                        if (__errCode == 0) {
                            switch (__apiName) {
                                case "UpdateForeignTour":
                                    UpdateForeignTour();
                                    break;
                                case "UpdateForeignExpType":
                                    UpdateForeignExpType();
                                    break;
                                case "GetForeignSiteList":
                                    GetForeignSiteList();
                                    break;
                                case "GetForeignTourTranInfo":
                                    GetForeignTourTranInfo();
                                    break;
                                case "GetForeignTourInOut":
                                    GetForeignTourInOut();
                                    break;
                                case "GetForeignTourSettle":
                                    GetForeignTourSettle();
                                    break;
                                case "GetForeignTourInfo":
                                    GetForeignTourInfo();
                                    break;
                                default:
                                    break;
                            }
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
                    //_WebApiInfo.WriteApiLog(_log, ref __errCode, ref __errMsg);

                    //Log
                    _logUtil.LogApi("API_CRM", "ForeignTran", __apiName, __startCallDate, __valCollect, __responseXml);
                    Response.Write(__responseXml.ToString());
                } catch (Exception ex) {
                    string _responseStr = "[Err]" + ex.Message + "\r\n" + ex.StackTrace + "\r\n";
                    Response.Write(string.Format("{0}\t{1}\r\n{2}\r\n\r\n", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME), "", _responseStr));
                    _logUtil.LogApi("API_CRM", "ForeignTran", __apiName, __startCallDate, __valCollect, string.Empty, ex);
                }
            }
        }

        // update or create foreign tour
        private void UpdateForeignTour() {
            if (string.IsNullOrEmpty(__tourNo) || __customerInfo == null) {
                __errCode = 2;
                __errMsg = Lang.glabal_msgInvalidTourNoOrCustomerInfo;
            } else {

                __customerInfoLst = (List<CustomerInfo>)JsonConvert.DeserializeObject(__customerInfo, typeof(List<CustomerInfo>));

                foreach (CustomerInfo _cust in __customerInfoLst) {
                    mForeignTourDtl _ftd = new mForeignTourDtl {
                        wCustExtID = _cust.CustomerID,
                        wCustExtName = _cust.CustomerName,
                        wCapitalAmt = Convert.ToDecimal(_cust.CapitalAmt),
                        wCapitalType = _cust.CapitalType,
                        wRemark = _cust.CustomerRemark,
                        wUpdDt = DateTime.UtcNow.AddHours(8)
                    };
                    __foreignTourDtlLst.Add(_ftd);
                }

                XmlDocument _foreignTourDtlXML = Transform.ToXML(__foreignTourDtlLst);
                string _xmlstring = _foreignTourDtlXML.InnerXml;

                // --- use [spa].[SetForeignTour] need to do
                SetForeignTourRt _rt = new SetForeignTourRt();
                _rt.pTourNo = __tourNo;
                _rt.pTourType = __tourType;
                _rt.pGameSite = __gameSite;
                _rt.pAgentCodeIn = __agentCodeIn;
                _rt.pStartDate = __startDate;
                _rt.pTourRemark = __tourRemark;
                _rt.pXMLCustomerInfo = _xmlstring;
                _WebApiInfo.SetForeignTour(_rt, ref __errCode, ref __errMsg);

                //spaUpdateForeignTourResult _tour = _tourResult.FirstOrDefault();
                //__errCode = (int)_tour.wReturnCode;
                //__errMsg = _tour.wErrMessage;

                __responseXml = new XElement("result",
                                        new XElement("Code", __errCode > 0 ? "Failed" : "Success"),
                                        new XElement("Msg", __errMsg),
                                        new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME))
                                        );
            }
        }

        // update or create foreign Expense Type
        private void UpdateForeignExpType() {
            string _expTypeCode = String.Empty;
            string _expTypeName = String.Empty;
            if (__valCollect["expTypeCode"] is string) _expTypeCode = __valCollect["expTypeCode"].ToString();
            if (__valCollect["expTypeName"] is string) _expTypeName = __valCollect["expTypeName"].ToString();

            if (string.IsNullOrEmpty(_expTypeCode)) {
                __errCode = 2;
                __errMsg = "Expense Type Code must not be empty";
            } else {
                GetLookUpByTypeByActiveResult _data = new GetLookUpByTypeByActiveResult();  // mLookUp 用 [spq].[GetLookUpByTypeByActive] 的返回值的 class 代替.
                try {
                    var _qExpType = _WebApiInfo.GetLookUpByTypeByActive(new GetLookUpByTypeByActiveRt() { pType = "FOREIGN_EXPTYPE", pCode = _expTypeCode }, ref __errMsg); // [spq].[GetLookUpByTypeByActive](FOREIGN_EXPTYPE, _expTypeCode) need to do.
                    if (_qExpType.Any()) {
                        _data = _qExpType.FirstOrDefault();
                        _data.wTitle = _expTypeName;
                        List<GetLookUpByTypeByActiveResult> _Lst = new List<GetLookUpByTypeByActiveResult>();
                        _Lst.Add(_data);
                        _WebApiInfo.SetLookUp(new SetLookUpRt() { pData = _Lst, bActionType = 'U' }, ref __errCode, ref __errMsg);  // [spa].[SetLookUp]  need to do
                    } else {
                        _data = new GetLookUpByTypeByActiveResult() {
                            wType = "FOREIGN_EXPTYPE",
                            wCode = _expTypeCode,
                            wSeqNo = 0,
                            wTitle = _expTypeName,
                            wDescr = null,
                            wActive = 'Y',
                            wUpdBy = 1000001713,
                            wUpdDt = DateTime.UtcNow.AddHours(8),
                            wUserLineGrp = "",
                            wParentCode = null
                        };
                        List<GetLookUpByTypeByActiveResult> _Lst = new List<GetLookUpByTypeByActiveResult>();
                        _Lst.Add(_data);
                        _WebApiInfo.SetLookUp(new SetLookUpRt() { pData = _Lst, bActionType = 'I' }, ref __errCode, ref __errMsg);  // [spa].[SetLookUp]  need to do
                    }
                    __responseXml = new XElement("result",
                                        new XElement("Code", "Success"),
                                        new XElement("Msg", ""),
                                        new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME))
                                        );
                } catch (Exception ex) {
                    __errCode = 4;
                    __errMsg = "Unhandled DB exception" +
                                (ex.InnerException != null ? ex.InnerException.Message : "") + Environment.NewLine + ex.Message + ex.StackTrace + Environment.NewLine + Environment.NewLine;
                }
            }
        }

        private void GetForeignSiteList() {
            List<GetForeignGameSiteResult> _result = _WebApiInfo.GetForeignGameSite(new GetByRowIdRt() { RowID = 0 }, ref __errMsg);  //[spq].[GetForeignGameSite] @pRowId 傳 null 或者 0 進去.. sp 已經排序好了. need to do
            __responseXml = new XElement("result",
                                    new XElement("Code", __errCode),
                                    new XElement("Msg", "Success"),
                                    new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                    new XElement("Count", _result.Count),
                                    from p in _result
                                    select new XElement("Data",
                                            new XElement("SiteNo", p.wGameSiteCode),
                                            new XElement("SiteCName", p.wGameSiteCName),
                                            new XElement("SiteCurrencyCode", p.wCurrCode),
                                            new XElement("CapitalExchangeRate", p.wCustFxRate),
                                            new XElement("CapitalExchangeRateDiv", p.wCustFxRateDiv)
                                            ));
        }

        private void GetForeignTourTranInfo() {
            if ((string.IsNullOrEmpty(__tourNo))) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                List<GetForeignTranDtlResult> _result = _WebApiInfo.GetForeignTranDtl(new GetForeignTranDtlRt() { pAgentCodeIn = null, pLocation = null, pForeignTourNo = __tourNo }, ref __errMsg).Where(w => w.wForeignTourNo == __tourNo).ToList();
                // [spq].[GetForeignTranDtl] @pAgentCodeIn = null, @pLocation= null, @pForeignTourNo = __tourNo 數據出來後再用 linq Where(w => w.wForeignTourNo == __tourNo) 一下，在 sp 中是使用 like 查詢 need to do

                if (__errCode == 0) {
                    __responseXml = new XElement("result",
                                    new XElement("Code", __errCode),
                                    new XElement("Msg", "Success"),
                                    new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                    new XElement("Count", _result.Count),
                                    from p in _result
                                    select new XElement("Data",
                                            new XElement("TourNo", p.wForeignTourNo),
                                            new XElement("AgentCodeIn", p.wAgentCodeIn),
                                            new XElement("AgentCode", p.wAgentCode),
                                            new XElement("CustomerID", p.wCustExtID),
                                            new XElement("ForeignTranRefNo", p.wRefNo),
                                            new XElement("CapitalType", p.wCapitalType),
                                            new XElement("CapitalAmount", p.wCapital),
                                            new XElement("MarkerNo", p.wSPIOURefNo),
                                            new XElement("SeqNo", p.wSeqNo),
                                            new XElement("Status", (p.wStatusForeign.Equals("1")) ? Lang.txtSetting
                                                                 : (p.wStatusForeign.Equals("2")) ? Lang.txtStatusOperateOpen
                                                                 : (p.wStatusForeign.Equals("9")) ? Lang.wStatusOperateCancel
                                                                 : (p.wStatusForeign.Equals("10")) ? Lang.wStatusOperateExit
                                                                 : (p.wStatusForeign.Equals("11")) ? Lang.wStatusOperateSettle
                                                                 : ""),
                                            new XElement("Rolling", p.wRolling),
                                            new XElement("WinLoss", p.wWinLoss)
                                            ));
                }
            }
        }

        private void GetForeignTourInOut() {
            if ((string.IsNullOrEmpty(__tourNo))) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                //[spq].[GetForeignTranDtlInOut] @pCustExtId= __customerID, @pForeignTourNo = __tourNo   need to do
                List<GetForeignTranDtlInOutResult> _result = _WebApiInfo.GetForeignTranDtlInOut(new GetForeignTranDtlInOutRt() {
                    //pCustExtID = __customerID, 2020-04-22_12:04:18 因爲SP(spq.GetForeignTranDtlInOut)有改， @pCustExtId-->@pRefNo， 而這個API又沒有再用， 所以comment掉這個參數.
                    pForeignTourNo = __tourNo }, ref __errMsg);

                if (__errCode == 0) {
                    __responseXml = new XElement("result",
                                    new XElement("Code", __errCode),
                                    new XElement("Msg", "Success"),
                                    new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                    new XElement("Count", _result.Count),
                                    from p in _result
                                    select new XElement("Data",
                                            new XElement("TourNo", p.wForeignTourNo),
                                            new XElement("CustomerID", p.wCustExtID),
                                            new XElement("TranDateTime", p.wCurDateTime.ToString(ConstantString.STR_DATETIME)),
                                            new XElement("Type", p.wInOutType),
                                            new XElement("ExpType", p.wExpType),
                                            new XElement("Amount", p.wAmount)
                                            ));
                }
            }
        }

        // list out settle info
        private void GetForeignTourSettle() {
            if ((string.IsNullOrEmpty(__tourNo))) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                //[spq].[GetForeignTranSettleByTourNo] @pForeignTourNo = __tourNo  need to do
                List<GetForeignTranSettleByTourNoResult> _result = _WebApiInfo.GetForeignTranSettleByTourNo(new GetForeignTranSettleByTourNoRt() { pForeignTourNo = __tourNo }, ref __errMsg);

                if (__errCode == 0) {
                    __responseXml = new XElement("result",
                                    new XElement("Code", __errCode),
                                    new XElement("Msg", "Success"),
                                    new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                    new XElement("Count", _result.Count),
                                    from p in _result
                                    select new XElement("Data",
                                            new XElement("SettleDateTime", p.wSettleDateTime),
                                            new XElement("AgentCodeIn", p.wAgentCodeIn),
                                            new XElement("AgentCode", p.wAgentCode),
                                            new XElement("CustomerID", p.wCustExtID),
                                            new XElement("ForeignTranRefNo", p.wRefNo),
                                            new XElement("Capital", p.wCapital),
                                            new XElement("WinLoss", p.wWinLoss),
                                            new XElement("Rolling", p.wRolling),
                                            new XElement("CommRate", p.wCommRate),
                                            new XElement("DrinkRate", p.wDrinkRate),
                                            new XElement("DiscountRebateRate", p.wDiscountRebateRate),
                                            new XElement("AirTicketRebate", p.wAirTicketRebate),
                                            new XElement("Commission", p.wCustCommission),
                                            new XElement("Drink", p.wCapitalDrink),
                                            new XElement("Expense", p.wExpense),
                                            new XElement("DiscountRebate", p.wCapitalDiscountRebate),
                                            new XElement("Cash", p.wCashOut),
                                            new XElement("Ratio", p.wRatio),
                                            new XElement("RealWinLoss", p.wCapitalRealWinLoss),
                                            new XElement("Currency", p.wCapitalCurrCode),
                                            new XElement("SettleCurrency", p.wCustCurrCode),
                                            new XElement("ExchangeRate", "0"),
                                            new XElement("RealWinLoss_Fx", p.wCustRealWinLoss),
                                            new XElement("Remark", "")

                                            ));
                }
            }
        }

        //list out customer info and status
        private void GetForeignTourInfo() {
            if ((string.IsNullOrEmpty(__agentCode))) {
                __errCode = 2;
                __errMsg = "Invalid parameter(s) provided";
            } else {
                //// [spq].[GetForeignTranDtl] @pAgentCodeIn = null, @pLocation= null, @pForeignTourNo = __tourNo 數據出來後再用 linq Where(w => w.wForeignTourNo == __tourNo) 一下，在 sp 中是使用 like 查詢 need to do
                List<GetForeignTranDtlResult> _result =
                    _WebApiInfo.GetForeignTranDtl(new GetForeignTranDtlRt() { pAgentCodeIn = null, pLocation = null, pForeignTourNo = __tourNo }, ref __errMsg)
                    .Where(w => w.wForeignTourNo == __tourNo).ToList();

                if (__errCode == 0) {
                    __responseXml = new XElement("result",
                                    new XElement("Code", __errCode),
                                    new XElement("Msg", "Success"),
                                    new XElement("Datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                    new XElement("Count", _result.Count),
                                    from p in _result
                                    select new XElement("Data",
                                            new XElement("GameSite", p.wGameSite),
                                            new XElement("TourType", p.wForeignTourNo),
                                            new XElement("AgentCode", p.wAgentCode),
                                            new XElement("AgentName", p.wAgentCName),
                                            new XElement("StartDateTime", Convert.ToDateTime(p.wCurDateTime).ToString(ConstantString.STR_DATEMINUTE)),
                                            new XElement("CustomerID", p.wCustExtID),
                                            new XElement("CustomerName", p.wCustExtName),
                                            new XElement("CapitalType", p.wCapitalType),
                                            new XElement("Capital", Math.Round(p.wCapital, 0, MidpointRounding.AwayFromZero)),
                                            new XElement("Status", p.wStatusForeign),
                                            new XElement("Remark", p.wRemark)
                                            ));
                }
            }
        }
    }

    public class CustomerInfo {
        public string CustomerID { get; set; }
        public string CustomerName { get; set; }
        public string CapitalType { get; set; }
        public string CapitalAmt { get; set; }
        public string CustomerRemark { get; set; }
    }
}