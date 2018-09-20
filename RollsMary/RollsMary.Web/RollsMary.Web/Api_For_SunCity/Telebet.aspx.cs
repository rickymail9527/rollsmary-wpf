using RollsMary.Data;
using RollsMary.Data.DataContext.WebApiContext;
using RollsMary.Data.Infos;
using RollsMary.Data.RequestModels.SMS;
using RollsMary.Data.RequestModels.WebApi;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Resources;
using RollsMary.Web.Helpers;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Linq;
using System.Text.RegularExpressions;
using System.Web.UI.WebControls;
using System.Xml.Linq;

namespace RollsMary.Web.Api_For_SunCity {
    public partial class Telebet : System.Web.UI.Page {
        Data.Infos.SMS.SMSInfo _smsInfo = new Data.Infos.SMS.SMSInfo();
        Data.Infos.WebApi.WebApiInfo _webApiInfo = new Data.Infos.WebApi.WebApiInfo();
        //Data.Infos.Master.MasterInfo _masterInfo = new Data.Infos.Master.MasterInfo();

        NameValueCollection __valCollect;
        ApiUtil _util = new ApiUtil();
        XElement __responseXml = new XElement("Empty");

        int? __errCode = 0;
        string __errMsg = string.Empty;
        string __resultCode = string.Empty;
        long? __returnRid = 0;

        string __systemId = string.Empty;
        string __licenseKey = string.Empty;
        string __apiName = string.Empty;

        Int64 __sessionId = -1;
        string __custId = string.Empty;
        string __upLvlCustId = string.Empty;
        string __userId = string.Empty;
        //login
        string __password = string.Empty;
        //add Capital / exit
        Int64 __rolltranId = -1;
        Decimal __rollingAmt = -1;
        string __telSms = string.Empty;
        int __compNo = 0;
        string __cageCodeIn = "";
        string __zoneCd = string.Empty;
        //get Agent
        string __agentCode = string.Empty;
        string __byPassLogin = "N";

        string __custName = string.Empty;
        string __status = string.Empty;
        DateTime __lastUpdateFm = DateTime.MinValue;
        DateTime __lastUpdateTo = DateTime.MaxValue;
        DateTime __fromDate = DateTime.MinValue;
        DateTime __toDate = DateTime.MaxValue;
        DateTime __bettingTime = DateTime.MinValue;
        DateTime __reserveRollingTime = DateTime.MinValue;
        int __pageNumber = 1;
        int __pageSize = 2100000000;

        //Agent Login
        string __agentLoginID = string.Empty;
        string __agentLoginPW = string.Empty;
        string __loginUserType = string.Empty;

        string __telbCashType = string.Empty;
        string __custRemark = string.Empty;

        //Get customer list by agentCodein.
        string __agentCodeIn = string.Empty;

        //third party customer 
        string __thirdPartyCompCode = string.Empty;
        string __thirdPartyUserID = string.Empty;
        string __thirdPartyUserDesc = string.Empty;
        string __thirdPartyUserTelSms = string.Empty;
        string __bofoPayTranNo = string.Empty;
        string __custCName = string.Empty;
        string __custEName = string.Empty;
        string __custNickName = string.Empty;
        string __custStatus = string.Empty;
        string __custTelSms = string.Empty;
        string __userType = string.Empty;
        string __fundActionType = string.Empty;
        string __fundType = string.Empty;
        string __gunner = string.Empty;
        string __oldPw = string.Empty;
        string __newPw = string.Empty;
        string __smsType = string.Empty;
        string __smsLangCd = string.Empty;
        string __telbNotifyAgent = string.Empty;
        string __buyChipType = string.Empty;
        string __buyChipURL = string.Empty;
        string __buyChipPostData = string.Empty;
        string __actionType = string.Empty;
        string __isfirstLogin = string.Empty;
        string __isSCGunner = string.Empty;
        string __isTelbPremiumAcc = string.Empty;

        long __buyChipRequestRid = 0;
        long __reserveRollingRowId = 0;
        long __upLvlCustomerRid = 0;

        Decimal __bofoPayAmt = 0;
        Decimal __thirdPartyFundingAmt = 0;
        Decimal __custPointAmt = 0;
        Decimal __custWinLossAmt = 0;
        Decimal __custLiveWinLossAmt = 0;
        Decimal __capitalAmt = 0;
        Decimal __tableCheckOutAmt = 0;
        Decimal __telbBPlayRatio = 0;
        Decimal __telbAgentRollingPrevMth = 0;
        Decimal __telbAgentRollingCurrMth = 0;
        long __tranNo = 0;

        long __customerRid = 0;
        long __usrRid = 0;
        Decimal __custNewCreditAmt = 0;

        string pUserActionCode = string.Empty;

        //DateTime? _date = null;
        string _shift = string.Empty;
        //DateTime? _curDateTime = null;
        string _requestStatus = string.Empty;
        string _rollingStatus = string.Empty;
        string _extNo = string.Empty;
        string _type = string.Empty;
        string _rollType = string.Empty;
        string _operateType = string.Empty;
        string _rtnStatus = string.Empty;
        string _rtnResponse = string.Empty;
        string _currCode = string.Empty;
        string _cashType = string.Empty;
        string _clientType = string.Empty;
        string _hasTelbBPlayRatio = string.Empty;
        Int64 __rid = -1;
        string __filterStr = string.Empty;
        string __platform = string.Empty;
        string __isVoiceCall = string.Empty;

        //TableNo for telebet Operate
        string __tableNo = string.Empty;

        protected void Page_Load(object sender, EventArgs e) {
            DateTime __startCallDate = DateTime.Now;
            Share.Helper.WebApiLogUtil _logUtil = new Share.Helper.WebApiLogUtil();
            if (!IsPostBack) {
                try {
                    string _postData = string.Empty;
                    if (Request.Form.Count > 0) {
                        __valCollect = Request.Form;
                        foreach (string _key in Request.Form.AllKeys) {
                            _postData += string.Format("{0}={1}&", _key, Request.Form.GetValues(_key)[0]);
                        }
                    } else {
                        __valCollect = SysUtil.Decrpt_And_Convert(Request.RawUrl, false);
                    }

                    if (__valCollect["systemId"] is string) __systemId = __valCollect["systemId"].ToString();
                    if (__valCollect["licenseKey"] is string) __licenseKey = __valCollect["licenseKey"].ToString();
                    if (__valCollect["apiName"] is string) __apiName = __valCollect["apiName"].ToString();
                    if (__valCollect["sessionId"] is string) Int64.TryParse(__valCollect["sessionId"].ToString(), out __sessionId);
                    if (__valCollect["custId"] is string) __custId = __valCollect["custId"].ToString();
                    if (__valCollect["upLvlCustId"] is string) __upLvlCustId = __valCollect["upLvlCustId"].ToString();
                    if (__valCollect["rolltranId"] is string) Int64.TryParse(__valCollect["rolltranId"].ToString(), out __rolltranId);
                    if (__valCollect["RollingAmt"] is string) Decimal.TryParse(__valCollect["RollingAmt"].ToString(), out __rollingAmt);
                    if (__valCollect["telSms"] is string) __telSms = __valCollect["telSms"].ToString();
                    if (__valCollect["agentCode"] is string) __agentCode = __valCollect["agentCode"].ToString();
                    if (__valCollect["password"] is string) __password = __valCollect["password"].ToString();
                    //if (__valCollect["zoneCd"] is string) Int32.TryParse(__valCollect["zoneCd"].ToString(), out __compNo); // 當住compNo = 電投既zoneCd 先
                    if (__valCollect["zoneCd"] is string) __zoneCd = __valCollect["zoneCd"].ToString();
                    if (__valCollect["byPassLogin"] is string) __byPassLogin = __valCollect["byPassLogin"].ToString();

                    if (__valCollect["custName"] is string) __custName = __valCollect["custName"].ToString();
                    if (__valCollect["status"] is string) __status = __valCollect["status"].ToString();
                    if (__valCollect["lastUpdateFrom"] is string) {
                        if (!string.IsNullOrEmpty(__valCollect["lastUpdateFrom"].ToString())) {
                            DateTime.TryParse(__valCollect["lastUpdateFrom"].ToString(), out __lastUpdateFm);
                        }
                    }
                    if (__valCollect["lastUpdateTo"] is string) {
                        if (!string.IsNullOrEmpty(__valCollect["lastUpdateTo"].ToString())) {
                            DateTime.TryParse(__valCollect["lastUpdateTo"].ToString(), out __lastUpdateTo);
                        }
                    }
                    if (__valCollect["pNo"] is string) Int32.TryParse(__valCollect["pNo"].ToString(), out __pageNumber);
                    if (__valCollect["pSize"] is string) Int32.TryParse(__valCollect["pSize"].ToString(), out __pageSize);

                    if (__valCollect["actionCode"] is string) pUserActionCode = __valCollect["actionCode"].ToString();
                    if (__valCollect["type"] is string) _type = __valCollect["type"].ToString();
                    if (__valCollect["rollType"] is string) _rollType = __valCollect["rollType"].ToString();
                    if (__valCollect["operateType"] is string) _operateType = __valCollect["operateType"].ToString();
                    if (__valCollect["rtnStatus"] is string) _rtnStatus = __valCollect["rtnStatus"].ToString();
                    if (__valCollect["rowId"] is string) Int64.TryParse(__valCollect["rowId"].ToString(), out __rid);
                    if (__valCollect["currCode"] is string) _currCode = __valCollect["currCode"].ToString();
                    if (__valCollect["cashType"] is string) _cashType = __valCollect["cashType"].ToString();
                    if (__valCollect["clientType"] is string) _clientType = __valCollect["clientType"].ToString();

                    //Agent Login
                    if (__valCollect["agentLoginID"] is string) __agentLoginID = __valCollect["agentLoginID"].ToString();
                    if (__valCollect["agentLoginPW"] is string) __agentLoginPW = __valCollect["agentLoginPW"].ToString();
                    if (__valCollect["loginUserType"] is string) __loginUserType = __valCollect["loginUserType"].ToString();

                    if (__valCollect["telbCashType"] is string) __telbCashType = __valCollect["telbCashType"].ToString();
                    if (__valCollect["custRemark"] is string) __custRemark = __valCollect["custRemark"].ToString();


                    //Get customer list.
                    if (__valCollect["agentCodeIn"] is string) __agentCodeIn = __valCollect["agentCodeIn"].ToString();

                    if (__valCollect["customerRid"] is string) long.TryParse(__valCollect["customerRid"].ToString(), out __customerRid);
                    if (__valCollect["custNewCreditAmt"] is string) Decimal.TryParse(__valCollect["custNewCreditAmt"].ToString(), out __custNewCreditAmt);

                    //3rd party customer login
                    if (__valCollect["thirdPartyCompCode"] is string) __thirdPartyCompCode = __valCollect["thirdPartyCompCode"].ToString();
                    if (__valCollect["thirdPartyUserID"] is string) __thirdPartyUserID = __valCollect["thirdPartyUserID"].ToString();
                    if (__valCollect["thirdPartyUserDesc"] is string) __thirdPartyUserDesc = __valCollect["thirdPartyUserDesc"].ToString();
                    if (__valCollect["thirdPartyUserTelSms"] is string) __thirdPartyUserTelSms = __valCollect["thirdPartyUserTelSms"].ToString();

                    if (__valCollect["bofoPayTranNo"] is string) __bofoPayTranNo = __valCollect["bofoPayTranNo"].ToString();
                    if (__valCollect["bofoPayAmt"] is string) Decimal.TryParse(__valCollect["bofoPayAmt"].ToString(), out __bofoPayAmt);
                    if (__valCollect["tranNo"] is string) Int64.TryParse(__valCollect["tranNo"].ToString(), out __tranNo);
                    if (__valCollect["thirdPartyFundingAmt"] is string) Decimal.TryParse(__valCollect["thirdPartyFundingAmt"].ToString(), out __thirdPartyFundingAmt);
                    if (__valCollect["custPointAmt"] is string) Decimal.TryParse(__valCollect["custPointAmt"].ToString(), out __custPointAmt);
                    if (__valCollect["custWinLossAmt"] is string) Decimal.TryParse(__valCollect["custWinLossAmt"].ToString(), out __custWinLossAmt);
                    if (__valCollect["custLiveWinLossAmt"] is string) Decimal.TryParse(__valCollect["custLiveWinLossAmt"].ToString(), out __custLiveWinLossAmt);

                    if (__valCollect["custCName"] is string) __custCName = __valCollect["custCName"].ToString();
                    if (__valCollect["custEName"] is string) __custEName = __valCollect["custEName"].ToString();
                    if (__valCollect["custNickName"] is string) __custNickName = __valCollect["custNickName"].ToString();
                    if (__valCollect["custStatus"] is string) __custStatus = __valCollect["custStatus"].ToString();
                    if (__valCollect["custTelSms"] is string) __custTelSms = __valCollect["custTelSms"].ToString();

                    if (__valCollect["userId"] is string) __userId = __valCollect["userId"].ToString();
                    if (__valCollect["userType"] is string) __userType = __valCollect["userType"].ToString();
                    if (__valCollect["oldPw"] is string) __oldPw = __valCollect["oldPw"].ToString();
                    if (__valCollect["newPw"] is string) __newPw = __valCollect["newPw"].ToString();

                    if (__valCollect["fromDate"] is string) {
                        if (!string.IsNullOrEmpty(__valCollect["fromDate"].ToString())) {
                            DateTime.TryParse(__valCollect["fromDate"].ToString(), out __fromDate);
                        }
                    }
                    if (__valCollect["toDate"] is string) {
                        if (!string.IsNullOrEmpty(__valCollect["toDate"].ToString())) {
                            DateTime.TryParse(__valCollect["toDate"].ToString(), out __toDate);
                        }
                    }
                    if (__valCollect["fundActionType"] is string) __fundActionType = __valCollect["fundActionType"].ToString();
                    if (__valCollect["fundType"] is string) __fundType = __valCollect["fundType"].ToString();

                    if (__valCollect["capitalAmt"] is string) Decimal.TryParse(__valCollect["capitalAmt"].ToString(), out __capitalAmt);
                    if (__valCollect["gunner"] is string) __gunner = __valCollect["gunner"].ToString();
                    if (__valCollect["bettingTime"] is string) DateTime.TryParse(__valCollect["bettingTime"].ToString(), out __bettingTime);

                    if (__valCollect["telbBPlayRatio"] is string) Decimal.TryParse(__valCollect["telbBPlayRatio"].ToString(), out __telbBPlayRatio);
                    if (__valCollect["telbBPlayRatio"] is string) _hasTelbBPlayRatio = "Y";

                    if (__valCollect["telbAgentRollingPrevMth"] is string) Decimal.TryParse(__valCollect["telbAgentRollingPrevMth"].ToString(), out __telbAgentRollingPrevMth);
                    if (__valCollect["telbAgentRollingCurrMth"] is string) Decimal.TryParse(__valCollect["telbAgentRollingCurrMth"].ToString(), out __telbAgentRollingCurrMth);

                    if (__valCollect["smsType"] is string) __smsType = __valCollect["smsType"].ToString();
                    if (__valCollect["smsLangCd"] is string) __smsLangCd = __valCollect["smsLangCd"].ToString();
                    if (__valCollect["telbNotifyAgent"] is string) __telbNotifyAgent = __valCollect["telbNotifyAgent"].ToString();

                    if (__valCollect["buyChipType"] is string) __buyChipType = __valCollect["buyChipType"].ToString();
                    if (__valCollect["buyChipURL"] is string) __buyChipURL = __valCollect["buyChipURL"].ToString();
                    if (__valCollect["buyChipPostData"] is string) __buyChipPostData = __valCollect["buyChipPostData"].ToString();
                    if (__valCollect["buyChipRequestRid"] is string) Int64.TryParse(__valCollect["buyChipRequestRid"].ToString(), out __buyChipRequestRid);

                    if (__valCollect["extNo"] is string) _extNo = __valCollect["extNo"].ToString();

                    if (__valCollect["reserveRollingTime"] is string) DateTime.TryParse(__valCollect["reserveRollingTime"].ToString(), out __reserveRollingTime);
                    if (__valCollect["reserveRollingRowId"] is string) Int64.TryParse(__valCollect["reserveRollingRowId"].ToString(), out __reserveRollingRowId);
                    if (__valCollect["actionType"] is string) __actionType = __valCollect["actionType"].ToString();

                    if (__valCollect["isfirstLogin"] is string) __isfirstLogin = __valCollect["isfirstLogin"].ToString();

                    if (__valCollect["tableCheckOutAmt"] is string) Decimal.TryParse(__valCollect["tableCheckOutAmt"].ToString(), out __tableCheckOutAmt);

                    if (__valCollect["filterStr"] is string) __filterStr = __valCollect["filterStr"].ToString();

                    if (__valCollect["isSCGunner"] is string) __isSCGunner = __valCollect["isSCGunner"].ToString();

                    if (__valCollect["isTelbPremiumAcc"] is string) __isTelbPremiumAcc = __valCollect["isTelbPremiumAcc"].ToString();
                    if (__valCollect["upLvlCustomerRid"] is string) Int64.TryParse(__valCollect["upLvlCustomerRid"].ToString(), out __upLvlCustomerRid);
                    if (__valCollect["Platform"] is string) __platform = __valCollect["Platform"].ToString();

                    if (__valCollect["isVoiceCall"] is string) __isVoiceCall = __valCollect["isVoiceCall"].ToString();

                    if (__valCollect["tableNo"] is string) __tableNo = __valCollect["tableNo"].ToString();

                    //InitSysInfo.Instance.Init();

                    /*                eAPILog _log = new eAPILog() {
										wCurDateTime = DateTime.UtcNow.AddHours(8),
										wSrc = "SunCity",
										wTranType = "I",
										wApiName = __apiName,
										wQueryStr = Util.Decrpt_And_ConvertToString(Request.RawUrl, false),
										wPostData = _postData,
										wFailCnt = 0
									};
					*/
                    if (SysUtil.IsApiLicense_Ok(__systemId, __licenseKey) || true) {

                        _util.HttpContextCurrentAppSet("gbFromSC", "Y");

                        switch (__apiName) {
                            // For Gunner App
                            case "GunnerActionCodeAuth":
                                getActionCodeAuth();
                                break;
                            case "SetGunnerType":
                                SetGunnerType();
                                break;

                            // For Member site
                            case "CustLogin":
                                doCustLogin();
                                break;
                            case "CustBuyChip":
                                doCustBuyChip();
                                break;
                            case "CustPlayExit":
                                doCustPlayExit();
                                break;
                            case "StartTeleBetting":
                                StartTeleBetting();
                                break;
                            case "SetCustomerLoginPw":
                                SetCustomerLoginPw();
                                break;
                            case "EditExtNoMappingTel":
                                EditExtNoMappingTel();
                                break;
                            case "ReserveRolling":
                                ReserveRolling();
                                break;

                            // For GameOperator
                            case "ThirdPartyCustLogin":
                                doThirdPartyCustLogin();
                                break;
                            case "ThirdPartyFundInOut":
                                doThirdPartyFundInOut();
                                break;
                            case "Ping":
                                doPing();
                                break;

                            // For Admin site
                            case "GetCustLstByAgentCodeIn":
                                GetCustLstByAgentCodeIn();
                                break;
                            case "GetGameOperatorList":
                                GetGameOperatorList();
                                break;
                            case "GetVideoUserList":
                                GetVideoUserList();
                                break;

                            // For Agent site
                            case "AgentLogin":
                                doAgentLogin();
                                break;
                            case "SetAgentLoginPw":
                                SetAgentLoginPw();
                                break;
                            case "CustSummary":
                                getCustSummary();
                                break;
                            case "NewTelebCustomer":
                                NewTelebCustomer();
                                break;
                            case "UpdateCustomer":
                                UpdateCustomer();
                                break;
                            case "ResetPassword":
                                ResetPassword();
                                break;
                            case "ResendPassword":
                                ResendPassword();
                                break;
                            case "EditCustPoint":
                                EditCustPoint();
                                break;
                            case "EditCustWinLoss":
                                EditCustWinLoss();
                                break;
                            case "EditCustLiveWinLoss":
                                EditCustLiveWinLoss();
                                break;
                            case "GetReserveRollingLstById":
                                GetReserveRollingLstById();
                                break;
                            case "GetReserveRollingLst":
                                GetReserveRollingLst();
                                break;
                            case "GetCustListByCustID":
                                GetCustListByCustID();
                                break;
                            case "GetAgentDetails":
                                GetAgentDetails();
                                break;
                            case "GetTelebetFundTran":
                                GetTelebetFundTran();
                                break;
                            case "GetTelebetCustBal":
                                GetTelebetCustBal();
                                break;
                            case "GetTelbCustWinLossTran":
                                GetTelbCustWinLossTran();
                                break;
                            case "GetCustLiveWinLossByCustRid":
                                GetCustLiveWinLossByCustRid();
                                break;

                            // For All
                            case "SendTelebetSMS":
                                SendTelebetSMS();
                                break;
                            case "UpdateTelebetDataForRetry":
                                UpdateTelebetDataForRetry();
                                break;
                            case "DecryptPwd":
                                DecryptPwd();
                                break;

                            default:
                                break;
                        }
                    } else {
                        __errCode = 999;
                        __errMsg = "UnAuthorized";
                    }

                    if (__errCode != 0) {
                        __responseXml = new XElement("result",
                                        new XElement("resultCode", __errCode),
                                        new XElement("msg", __errMsg),
                                        new XElement("dateTime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME_LONG))
                                        );
                    }

                    //Log                    
                    _logUtil.LogApi("API_SC", "Telebet", __apiName, __startCallDate, __valCollect, __responseXml);

                    //_log.wResponse = __responseXml.ToString();
                    Response.Write(__responseXml.ToString());
                    //__wcf.WriteApiLog(99, _log.wApiName, _log.wQueryStr, _log.wPostData, _log.wTranType, _log.wSrc, _log.wResponse, _log.wReferRID);
                } catch (Exception ex) {
                    string _responseStr = "[Err]" + ex.Message + "\r\n" + ex.StackTrace + "\r\n";
                    Response.Write(string.Format("{0}\t{1}\r\n{2}\r\n\r\n", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME), "", _responseStr));
                    _logUtil.LogApi("API_SC", "Telebet", __apiName, __startCallDate, __valCollect, "", ex);
                }
            }
        }

        #region For Gunner App 
        private void getActionCodeAuth() {
            try {
                string _isValid = "N";
                long _userRid = 0;
                string _userId = "";
                string _userName = "";
                string _isSCGunner = "";

                string _sysValue = StaticSysInfo.mSysTable.Where(q => q.wType == "SYS" && q.wItemCode == "CUST_GUNNER_GROUP").Select(s => s.wValue).FirstOrDefault() ?? "";
                string[] _CustGunnerGrp = _sysValue.Split(',');

                if (!string.IsNullOrEmpty(pUserActionCode)) {
                    SymCryptography _symCrpt = new SymCryptography(SymCryptography.ServiceProviderEnum.AES);
                    _symCrpt.Salt = Lang.wSalt;
                    string _encrptActionCode = _symCrpt.Encrypt(pUserActionCode);
                    var _qUsr = _webApiInfo.GetMUser(new GetMUser_WebApiRt() { pLineGrp = "", pRoleCd = "", pStatus = "ACTIVE" }, ref __errMsg).Where(q => q.wActionCode == _encrptActionCode);
                    if (!_qUsr.Any()) {
                        _isValid = "N";
                    } else {
                        GetMUser_WebApiResult _recExist = _qUsr.FirstOrDefault();
                        _isValid = "Y";
                        _userRid = _recExist.RowID;
                        _userId = _recExist.wUsrId;
                        _userName = _recExist.wCName;
                        _isSCGunner = (!_CustGunnerGrp.Contains(_recExist.wRoleCd)) ? "Y" : "N";
                        // ActionCode Expiry
                        string _searchKey = "IS_ENABLE_USEREXPIRY" + ((_recExist.wLineGrp == "") ? "" : "_" + _recExist.wLineGrp);
                        var _checkExpire = RollsMary.Data.Infos.StaticSysInfo.mSysTable.Where(q => q.wType == "COMP_CTRL" && q.wItemCode == _searchKey).FirstOrDefault();
                        if (_checkExpire != null) {
                            if (_checkExpire.wValue == "Y") {
                                DateTime? _ACExpiryDate = _recExist.wACExpiryDate;
                                if (_ACExpiryDate != null) {
                                    if ((_ACExpiryDate <= DateTime.UtcNow.AddHours(8).Date)) {
                                        _isValid = "N";
                                    }
                                }
                            }
                        }
                    }
                } else {
                    throw new Exception("ActionCode missing");
                }

                if (__errCode == 0) {
                    __responseXml =
                        new XElement("result",
                                    new XElement("resultCode", 1),
                                    new XElement("msg", "Success"),
                                    new XElement("isValid", _isValid),
                                    new XElement("userRid", _userRid.ToString()),
                                    new XElement("userID", _userId),
                                    new XElement("userName", _userName),
                                    new XElement("isSCGunner", _isSCGunner),
                                    new XElement("dateTime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)));
                }
            } catch (Exception ex) {
                __errCode = 999;
                __errMsg = ex.Message;
            }
        }

        private void SetGunnerType() {
            try {
                if (__sessionId != -1 && __rolltranId != -1 && !string.IsNullOrEmpty(__isSCGunner)) {
                    _webApiInfo.SetGunnerType_Telebet(new SetGunnerType_TelebetRt() { pSessionID = __sessionId, pRollTranID = __rolltranId, pIsSCGunner = __isSCGunner[0] }, ref __errCode, ref __errMsg);
                    if (__errCode == 0) {
                        __resultCode = "0001";
                    } else {
                        __resultCode = __errCode.ToString();
                    }

                    __errMsg = getErrMessage(__resultCode);
                } else {
                    __resultCode = "1000";
                    __errMsg = "Invalid Input.";
                }

                if (__resultCode != "0001") {
                    __responseXml = new XElement("result",
                                        new XElement("resultCode", __resultCode),
                                        new XElement("msg", __errMsg),
                                        new XElement("datetime", DateTime.UtcNow.AddHours(8).ToString("yyyy-MM-dd HH:mm:ss")));
                } else {
                    __responseXml =
                        new XElement("result",
                                    new XElement("resultCode", __resultCode),
                                    new XElement("msg", "Success"),
                                    new XElement("dateTime", DateTime.UtcNow.AddHours(8).ToString("yyyy-MM-dd HH:mm:ss.fff"))
                                    );
                }
            } catch (Exception ex) {
                __errCode = 999;
                __errMsg = ex.Message;
            }
        }
        #endregion

        #region For Member site
        private void doCustLogin() {
            try {
                GetTelbCustLoginResult _result = null;
                string _encrptPassword = "";
                List<GetCustomerTelebetLogResult> _reserveRollingDataList = new List<GetCustomerTelebetLogResult>();

                if (!string.IsNullOrEmpty(__custId) && (!string.IsNullOrEmpty(__password) || __byPassLogin == "Y")) {
                    if (__byPassLogin != "Y") {
                        SymCryptography _symCrpt = new SymCryptography(SymCryptography.ServiceProviderEnum.AES);
                        _symCrpt.Salt = Lang.wSalt;
                        _encrptPassword = _symCrpt.Encrypt(__password);
                    }
                    if (string.IsNullOrEmpty(__platform))
                        __platform = "SCM";
                    _result = _webApiInfo.GetTelbCustLogin(
                                            new GetTelbCustLoginRt() {
                                                pTelbCustId = __custId,
                                                pTelbPw = _encrptPassword,
                                                pbyPassLogin = __byPassLogin,
                                                pPlatform = __platform
                                            },
                                            ref __errMsg
                                        ).FirstOrDefault();

                    _reserveRollingDataList = _webApiInfo.GetReserveRollingData(_result.wTelbCustomerId);

                    __resultCode = _result.wRtnCode ?? "999";

                    __errMsg = getErrMessage(__resultCode);
                } else {
                    __resultCode = "1000";
                    __errMsg = "Invalid Input.";
                }

                if (__resultCode != "0001") {
                    __responseXml = new XElement("result",
                                        new XElement("resultCode", __resultCode),
                                        new XElement("msg", __errMsg),
                                        new XElement("custId", __custId),
                                        new XElement("sessionId", __sessionId.ToString()),
                                        new XElement("rolltranId", __rolltranId.ToString()),
                                        new XElement("datetime", DateTime.UtcNow.AddHours(8).ToString("yyyy-MM-dd HH:mm:ss")));
                } else {
                    __responseXml =
                        new XElement("result",
                                    new XElement("resultCode", __resultCode),
                                    new XElement("msg", "Success"),
                                    new XElement("loginType", _result.wLoginType),
                                    new XElement("agentLoginId", _result.wAgentCode),
                                    new XElement("agentCodeIn", _result.wAgentCodeIn),
                                    new XElement("custId", _result.wTelbCustomerId),
                                    new XElement("customerIntRid", _result.wCustomerRid),
                                    new XElement("telbCustomerNumID", _result.wTelbCustomerNumId),
                                    new XElement("telbShadowLoginID", _result.wTelbShadowLoginId),
                                    new XElement("custName", _result.wCustName),
                                    new XElement("credit", (_result.wCredit ?? 0).ToString("#,##0.####")),
                                    new XElement("availCredit", (_result.wAvailCredit ?? 0).ToString("#,##0.####")),
                                    new XElement("telList", _result.wTelbSms),
                                    new XElement("sessionId", _result.wSessionID.ToString()),
                                    new XElement("sessionIdV2", _result.wSessionID_V2.ToString()),
                                    new XElement("rolltranId", _result.wRollTranID.ToString()),
                                    new XElement("currCode", _result.wTelbCurrCode),
                                    new XElement("isfirstLogin", _result.wIsFirstLogin),
                                    new XElement("upLvlCustomerRid", _result.wUpLvlCustomerRid ?? 0),
                                    new XElement("upLvlCustomerID", _result.wUpLvlCustomerID ?? ""),
                                    new XElement("dateTime", DateTime.UtcNow.AddHours(8).ToString("yyyy-MM-dd HH:mm:ss.fff")),
                                    new XElement("telbBPlayRatio", _result.wTelbBPlayRatio),
                                    new XElement("reserveRollingList",
                                    from p in _reserveRollingDataList
                                    select new XElement("reserveRollingData",
                                            new XElement("reserveRollingRowId", p.RowID),
                                            new XElement("wRolling", p.wRolling),
                                            new XElement("wActivationDt", p.wActivationDt),
                                            new XElement("wTel", p.wTelSMS),
                                            new XElement("zoneCd",
                                                (p.wCompNo == 36) ? "A" :
                                                (p.wCompNo == 33) ? "B" :
                                                (p.wCompNo == 30) ? "C" :
                                                (p.wCompNo == 34) ? "D" :
                                                (p.wCompNo == 51) ? "E" :
                                                (p.wCompNo == 41) ? "G" :
                                                (p.wCompNo == 39) ? "H" :
                                                (p.wCompNo == 43) ? "I" :
                                                (p.wCompNo == 52) ? "J" :
                                                ""),
                                                new XElement("isVoiceCall", p.wIsVoiceCall)
                                            )
                                            )
                                    );

                }
            } catch (Exception ex) {
                __errCode = 999;
                __errMsg = ex.Message;
                //string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
                //AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollsMaryService_UserLogin", ex, _exParam);
            }
        }

        private void doCustBuyChip() {
            try {
                List<GetCustomerTelebetLogResult> _reserveRollingDataList = new List<GetCustomerTelebetLogResult>();
                string _rtnTelSMS = string.Empty;

                if (!string.IsNullOrEmpty(__custId) && __sessionId != -1 && __rollingAmt != 0 && !string.IsNullOrEmpty(__zoneCd)) {
                    GetTelebetCompSet_WebApiResult _telebetCompSet = new GetTelebetCompSet_WebApiResult();
                    _telebetCompSet = _webApiInfo.GetTelebetCompSet_WebApi(0, "", __zoneCd, ref __errMsg).FirstOrDefault();
                    if (_telebetCompSet != null) {
                        __compNo = _telebetCompSet.wCompNo;
                        __cageCodeIn = _telebetCompSet.wCageCodeIn;
                    }

                    //var _zoneLst = StaticSysInfo.mSysTable.Where(q => q.wType == "SYS" && q.wItemCode.StartsWith("Telebet_CompNoByZoneCd")).ToList();

                    //__compNo = Convert.ToInt16(_zoneLst.Where(q => q.wItemCode.Substring(q.wItemCode.Length - 1, 1) == __zoneCd).FirstOrDefault().wValue);

                    _currCode = String.IsNullOrEmpty(_currCode) ? "CNY" : _currCode;

                    string _creditType = _cashType == "N" ? "IOU" : "CASH";

                    if (__reserveRollingRowId > 0) {
                        _reserveRollingDataList = _webApiInfo.GetReserveRollingData(__custId);

                        if (_reserveRollingDataList.Count == 1) {
                            _reserveRollingDataList.FirstOrDefault();
                            _webApiInfo.Process_TelebetReservation(
                                                    new WriteCustTelebetLogRt() {
                                                        pRowID = __reserveRollingRowId
                                                        , pRequestStatus = 'S'
                                                    },
                                                    ref __returnRid,
                                                    ref __errMsg);
                        } else {
                            __resultCode = "1070";
                        }
                    }

                    __resultCode = _webApiInfo.Process_TelebetMovement("I", "BUYCHIP", "LONGTERM", "CAGE", __custId, __sessionId, __rolltranId, __rollingAmt, __compNo, __cageCodeIn, _creditType, __telSms, _currCode, null, null, ref _rtnTelSMS);

                    __resultCode = string.IsNullOrEmpty(__resultCode) ? "999" : __resultCode;
                } else if (__rollingAmt == 0) {
                    __resultCode = "2000";
                } else if (string.IsNullOrEmpty(__zoneCd)) {
                    __resultCode = "1002";
                } else {
                    __resultCode = "1000";
                }



                __errMsg = getErrMessage(__resultCode);

                __responseXml = new XElement("result",
                                    new XElement("resultCode", __resultCode),
                                    new XElement("msg", __errMsg),
                                    new XElement("custId", __custId),
                                    new XElement("sessionId", __sessionId.ToString()),
                                    new XElement("rolltranId", __rolltranId.ToString()),
                                    new XElement("telSMS", (string.IsNullOrEmpty(__telSms)) ? _rtnTelSMS : ""),
                                    new XElement("datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)));
            } catch (Exception ex) {
                if (ex.Message.Contains("Timeout expired.")) {
                    __errCode = 0;
                    __responseXml = new XElement("result",
                                    new XElement("resultCode", "7008"),
                                    new XElement("msg", "Timeout expired."),
                                    new XElement("datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)));
                } else {
                    __errCode = 999;
                    __errMsg = ex.Message;
                }
            }
        }

        private void doCustPlayExit() {
            try {
                List<GetTelebCustListResult> _result = new List<GetTelebCustListResult>();
                GetCustomer_ByRowID_WebApiResult _cust = new GetCustomer_ByRowID_WebApiResult();
                string _rtnTelSMS = "";

                if (!string.IsNullOrEmpty(__custId) && __sessionId != -1 && __rolltranId != -1 && __tranNo != -1 && !string.IsNullOrEmpty(_currCode)) {

                    _result = _webApiInfo.GetTelebCustList(
                                new GetTelebCustListRt() {
                                    pCustId = __custId,
                                    pCustCName = __custName,
                                    pStatus = string.IsNullOrEmpty(__status) ? ' ' : __status[0],
                                    pLastUpdateFm = __fromDate,
                                    pLastUpdateTo = __toDate,
                                    bPageNum = __pageNumber,
                                    bPageSize = __pageSize,
                                    pAgentCodeIn = __agentCodeIn
                                },
                                ref __errMsg
                            ).ToList();

                    if (_result.Count == 0) {
                        __resultCode = "5004";
                        __errMsg = getErrMessage(__resultCode);
                    } else if (_result.Count > 1) {
                        __resultCode = "5009";
                        __errMsg = getErrMessage(__resultCode);
                    } else if (_result.Count == 1) {


                        _cust = _webApiInfo.GetCustomer_ByRowID(new RollsMary.Data.RequestModels.GetByRowIdRt() { RowID = _result.Select(s => s.RowId).FirstOrDefault() ?? 0 }, ref __errMsg);
                        if (_cust != null) {
                            //Call Telebet fund tran insert
                            _webApiInfo.Process_TelebetWinLossInOut(
                                                new TelebetWinLossInOutRt {
                                                    pSessionID = __sessionId,
                                                    pTranNo = __tranNo,
                                                    pActionType = "PLAY_EXIT",
                                                    pAgentCodeIn = _cust.wAgentCodeIn,
                                                    pTelbCustomerID = __custId,
                                                    pCurrCode = _currCode,
                                                    pAmount = __custWinLossAmt
                                                },
                                                ref __resultCode,
                                                ref __errMsg
                            );
                        }

                        if (__resultCode == "0001" || __resultCode == "7013") {
                            //TODO: CALL 電投API 離場
                            __resultCode = _webApiInfo.Process_TelebetMovement("I", "PLAYEXIT", null, null, __custId, __sessionId, __rolltranId, 0, null, null, null, __telSms, null, null, null, ref _rtnTelSMS);

                            //TODO: SEND 離場SMS
                            if (__resultCode == "0001") {
                                SetTransferSMSRt _smsRt = new SetTransferSMSRt();
                                _smsRt.bActionType = 'I';
                                _smsRt.bMainCompNo = 33;
                                _smsRt.pRowID = _cust.RowID;
                                _smsRt.pAgentCodeIn = _cust.wAgentCodeIn;
                                _smsRt.pCompNo = 33;
                                _smsRt.pCageCodeIn = "3300000001";
                                _smsRt.pRollTranID = __rolltranId;
                                _smsRt.pSMSType = SMSTemplateType.SMS_TELB_EXIT;
                                _smsRt.wCapitalAmt = __capitalAmt;
                                _smsRt.wTableCheckOutAmt = __tableCheckOutAmt;
                                _smsRt.wWinLossAmt = __custWinLossAmt;
                                _smsRt.pLineGrp = "";
                                _smsRt.pUpdBy = 0;

                                _smsInfo.SetTransferSMS(_smsRt, ref __errMsg);

                                // Call Telebet operate SMS
                                _webApiInfo.SCM_OpTeleBetSMS_Exit(__sessionId, __tableNo);
                            }
                        }
                    }
                    __resultCode = string.IsNullOrEmpty(__resultCode) ? "999" : __resultCode;
                } else {
                    __resultCode = "1000";
                }

                // GET Latest Customer info
                _result = _webApiInfo.GetTelebCustList(
                                new GetTelebCustListRt() {
                                    pCustId = __custId,
                                    pCustCName = __custName,
                                    pStatus = string.IsNullOrEmpty(__status) ? ' ' : __status[0],
                                    pLastUpdateFm = __fromDate,
                                    pLastUpdateTo = __toDate,
                                    bPageNum = __pageNumber,
                                    bPageSize = __pageSize,
                                    pAgentCodeIn = __agentCodeIn
                                },
                                ref __errMsg
                            ).ToList();

                __errMsg = getErrMessage(__resultCode);
                __responseXml = new XElement("result",
                                    new XElement("resultCode", __resultCode),
                                    new XElement("msg", __errMsg),
                                    new XElement("custId", __custId),
                                    new XElement("sessionId", __sessionId.ToString()),
                                    new XElement("rolltranId", __rolltranId.ToString()),
                                    new XElement("datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                    new XElement("memberDataList",
                                    from p in _result
                                    select new XElement("memberData",
                                            new XElement("agentLoginId", (string.IsNullOrEmpty(p.wAgentCode_Old)) ? p.wAgentCode : p.wAgentCode_Old),
                                            new XElement("agentCode", p.wAgentCode),
                                            new XElement("agentCodeIn", p.wAgentCodeIn),
                                            new XElement("custId", p.wTelbCustomerID),
                                            new XElement("customerIntRid", p.RowId),
                                            new XElement("custCName", p.wCustCName),
                                            new XElement("custEName", p.wCustEName),
                                            new XElement("custNickName", p.wNickName),
                                            new XElement("status", p.wStatus),
                                            new XElement("credit", (0).ToString("#,##0.####")),
                                            new XElement("telbCurrCode", p.wTelbCurrCode),
                                            new XElement("telbGameOpAmt", (p.wAmountGameOp ?? 0).ToString("#,##0.####")),
                                            new XElement("telbPointAmt", (p.wAmountPoint ?? 0).ToString("#,##0.####")),
                                            new XElement("telbWinLossAmt", (p.wAmountWinLoss ?? 0).ToString("#,##0.####")),
                                            new XElement("telbLiveWinLossAmt", (p.wAmountLiveWinLoss ?? 0).ToString("#,##0.####")),
                                            new XElement("availCredit", (p.wTotAmount ?? 0).ToString("#,##0.####")),
                                            new XElement("telbCustWallet", (p.wTelbCustWallet ?? 0).ToString("#,##0.####")),
                                            new XElement("telSms", _webApiInfo.ConvertTelNumberToSMSFormat(p.wTelbSMS)),
                                            new XElement("registerDate", p.wCreateDateTime != null ? ((DateTime)p.wCreateDateTime).ToString("yyyy-MM-dd HH:mm:ss") : ""),
                                            new XElement("lastUpdate", p.wUpdDt != null ? ((DateTime)p.wUpdDt).ToString("yyyy-MM-dd HH:mm:ss") : ""),
                                            new XElement("currentSessionId", p.wSessionID ?? -1),
                                            new XElement("currentRollTranId", p.wRollTranID ?? -1),
                                            new XElement("zoneCd", p.wZoneCd),
                                            new XElement("telbBPlayRatio", p.wTelbBPlayRatio),
                                            new XElement("telbCustomerNumID", p.wTelbCustomerNumID),
                                            new XElement("telbShadowLoginID", p.wTelbShadowLoginID),
                                            new XElement("telbWrittenLang", p.wTelbWrittenLang),
                                            new XElement("telbNotifyAgent", p.wTelbNotifyAgent ?? "NO_NEED"),
                                            new XElement("telbCashType", p.wTelbCreditType ?? ""),
                                            new XElement("isTelbPremiumAcc", p.wIsTelbPremiumAcc),
                                            new XElement("upLvlCustomerRid", p.wUpLvlCustomerRid ?? 0),
                                            new XElement("upLvlCustomerID", p.wUpLvlCustomerID ?? "")
                                            )
                                    )

                                );

            } catch (Exception ex) {
                __errCode = 999;
                __errMsg = ex.Message;
            }
        }

        private void StartTeleBetting() {
            try {
                List<GetTelebCustListResult> _lst = new List<GetTelebCustListResult>();
                GetCustomer_ByRowID_WebApiResult _cust = new GetCustomer_ByRowID_WebApiResult();
                string _custName = "";

                if (!string.IsNullOrEmpty(__custId) && __capitalAmt > 0 && !string.IsNullOrEmpty(__gunner) && __bettingTime != DateTime.MinValue) {
                    _lst = _webApiInfo.GetTelebCustList(
                                            new GetTelebCustListRt() {
                                                pCustId = __custId,
                                                pCustCName = __custName,
                                                pStatus = string.IsNullOrEmpty(__status) ? ' ' : __status[0],
                                                pLastUpdateFm = __fromDate,
                                                pLastUpdateTo = __toDate,
                                                bPageNum = __pageNumber,
                                                bPageSize = __pageSize,
                                                pAgentCodeIn = __agentCodeIn
                                            },
                                            ref __errMsg
                                        ).ToList();

                    if (_lst.Count == 0) {
                        __resultCode = "5004";
                        __errMsg = getErrMessage(__resultCode);
                    } else if (_lst.Count > 1) {
                        __resultCode = "5009";
                        __errMsg = getErrMessage(__resultCode);
                    } else if (_lst.Count == 1) {
                        _cust = _webApiInfo.GetCustomer_ByRowID(new RollsMary.Data.RequestModels.GetByRowIdRt() { RowID = _lst.Select(s => s.RowId).FirstOrDefault() ?? 0 }, ref __errMsg);

                        _custName = (!string.IsNullOrEmpty(_cust.wCustCName)) ? _cust.wCustCName : (!string.IsNullOrEmpty(_cust.wCustEName)) ? _cust.wCustEName : (!string.IsNullOrEmpty(_cust.wNickName)) ? _cust.wNickName : "";
                        if (!string.IsNullOrEmpty(_cust.wGameOpUserId)) {
                            __custId = _cust.wGameOpUserId;
                        }

                        SetTransferSMSRt _smsRt = new SetTransferSMSRt();
                        _smsRt.bActionType = 'I';
                        _smsRt.bMainCompNo = 33;
                        _smsRt.pRowID = _cust.RowID;
                        _smsRt.pAgentCodeIn = _cust.wAgentCodeIn;
                        _smsRt.pCompNo = 33;
                        _smsRt.pCageCodeIn = "3300000001";
                        _smsRt.pLineGrp = "";
                        _smsRt.pUpdBy = 0;
                        _smsRt.pSMSType = SMSTemplateType.SMS_TELB_STARTBET;
                        _smsRt.wTelbCustomerID = __custId;
                        _smsRt.wCustName = _custName;
                        _smsRt.wCapitalAmt = __capitalAmt;
                        _smsRt.wGunner = __gunner;
                        _smsRt.wBettingTime = __bettingTime;

                        _smsInfo.SetTransferSMS(_smsRt, ref __errMsg);
                        if (__errMsg == "OK") {
                            __resultCode = "0001";
                        } else {
                            __resultCode = "999";
                        }
                        __errMsg = getErrMessage(__resultCode);
                        //__wcf.Process_SendStartTelbettingSMS(_cust.RowID, __custId, _custName, __capitalAmt, __gunner, __bettingTime);
                    }

                } else {
                    __resultCode = "1000";
                    __errMsg = "Invalid Input.";
                }

                //Return response
                if (__resultCode != "0001") {
                    __responseXml = new XElement("result",
                                        new XElement("resultCode", __resultCode),
                                        new XElement("msg", __errMsg),
                                        new XElement("datetime", DateTime.UtcNow.AddHours(8).ToString("yyyy-MM-dd HH:mm:ss")));
                } else {
                    __responseXml = new XElement("result",
                                    new XElement("resultCode", __resultCode),
                                    new XElement("msg", "Success"),
                                    new XElement("dateTime", DateTime.UtcNow.AddHours(8).ToString("yyyy-MM-dd HH:mm:ss"))
                                    );

                }
            } catch (Exception ex) {
                __errCode = 999;
                __errMsg = ex.Message;
            }
        }

        private void SetCustomerLoginPw() {
            try {
                GetCustomer_ByRowID_WebApiResult _cust = new GetCustomer_ByRowID_WebApiResult();
                Random _rnd1 = new Random(Environment.TickCount + System.Diagnostics.Process.GetCurrentProcess().Id);
                bool _checkSuccess = true;

                if (string.IsNullOrEmpty(__userId) || string.IsNullOrEmpty(__oldPw) || string.IsNullOrEmpty(__newPw)) {
                    __resultCode = "1000";
                    __errMsg = "Invalid Input.";
                } else {
                    List<GetTelebCustListResult> _lst = _webApiInfo.GetTelebCustList(
                                            new GetTelebCustListRt() {
                                                pCustId = __userId,
                                                pCustCName = __custName,
                                                pStatus = string.IsNullOrEmpty(__status) ? ' ' : __status[0],
                                                pLastUpdateFm = __fromDate,
                                                pLastUpdateTo = __toDate,
                                                bPageNum = __pageNumber,
                                                bPageSize = __pageSize,
                                                pAgentCodeIn = __agentCodeIn
                                            },
                                            ref __errMsg
                                        ).ToList();

                    if (_lst.Count == 0) {
                        _checkSuccess = false;
                        __resultCode = "5004";
                        __errMsg = getErrMessage(__resultCode);
                    } else if (_lst.Count > 1) {
                        _checkSuccess = false;
                        __resultCode = "5009";
                        __errMsg = getErrMessage(__resultCode);
                    } else if (_lst.Count == 1) {
                        _cust = _webApiInfo.GetCustomer_ByRowID(new RollsMary.Data.RequestModels.GetByRowIdRt() { RowID = _lst.FirstOrDefault().RowId ?? 0 }, ref __errMsg);
                        if (_cust == null) {
                            _checkSuccess = false;
                            __resultCode = "5004";
                            __errMsg = getErrMessage(__resultCode);
                        }
                    }
                    if (__newPw.Length < 6) {
                        _checkSuccess = false;
                        __resultCode = "5016";
                        __errMsg = getErrMessage(__resultCode);
                    }

                    if (_checkSuccess) {
                        SymCryptography _symCrpt = new SymCryptography(SymCryptography.ServiceProviderEnum.AES);
                        _symCrpt.Salt = Lang.wSalt;

                        if (_cust.wTelbPw == _symCrpt.Encrypt(__oldPw)) {
                            //Set value in mcustomer
                            _cust.wTelbPw = _symCrpt.Encrypt(__newPw);
                            _cust.wIsSysTelbPw = 'N';

                            _webApiInfo.SetCustomer(new SetCustomerRt() {
                                bActionType = 'U',
                                bNonceToken = "",
                                pCustomerData = new List<GetCustomer_ByRowID_WebApiResult>() { _cust }
                            }, ref __errCode, ref __errMsg);

                            __resultCode = "0001";
                            __errMsg = getErrMessage(__resultCode);

                        } else {
                            __resultCode = "5020";
                            __errMsg = getErrMessage(__resultCode);
                        }
                    }
                    //Return response
                    if (__resultCode != "0001") {
                        __responseXml = new XElement("result",
                                            new XElement("resultCode", __resultCode),
                                            new XElement("msg", __errMsg),
                                            new XElement("datetime", DateTime.UtcNow.AddHours(8).ToString("yyyy-MM-dd HH:mm:ss")));
                    } else {
                        __responseXml =
                            new XElement("result",
                                        new XElement("resultCode", __resultCode),
                                        new XElement("msg", __errMsg),
                                        new XElement("custId", _cust.wTelbCustomerID),
                                        new XElement("dateTime", DateTime.UtcNow.AddHours(8).ToString("yyyy-MM-dd HH:mm:ss"))
                                        );

                    }

                }
            } catch (Exception ex) {
                __errCode = 999;
                __errMsg = ex.Message;
            }
        }

        private void EditExtNoMappingTel() {
            if (string.IsNullOrEmpty(__custId) || __sessionId == -1 || string.IsNullOrEmpty(__telSms) || string.IsNullOrEmpty(_extNo)) {
                __resultCode = "1000";
                __errMsg = "Invalid Input.";
            } else {
                string _isLive = AcsUtils.GetWebConfigValue("IsLive");
                string _testTelbExtNo = AcsUtils.GetWebConfigValue("TestTelbExtNo");
                bool _rtn = true;
                GetCustomerTelebetLogResult _custLog = _webApiInfo.GetCustomerTelebetLog(__sessionId);

                if (_isLive == "Y" || _testTelbExtNo == "Y") {
                    _rtn = _webApiInfo.CallTelebetExtNo(Int32.Parse(_extNo), __telSms, __sessionId, _custLog.wCompNo ?? 0, _custLog.wCageCodeIn ?? "");
                }
                if (_rtn) {
                    __resultCode = "0001";
                } else {
                    __resultCode = "7042";
                }
                __errMsg = getErrMessage(__resultCode);
            }

            //Return response
            if (__resultCode != "0001") {
                __responseXml = new XElement("result",
                                    new XElement("resultCode", __resultCode),
                                    new XElement("msg", __errMsg),
                                    new XElement("datetime", DateTime.UtcNow.AddHours(8).ToString("yyyy-MM-dd HH:mm:ss")));
            } else {
                __responseXml = new XElement("result",
                                    new XElement("resultCode", "0001"),
                                    new XElement("msg", __errMsg),
                                    new XElement("dateTime", DateTime.UtcNow.AddHours(8).ToString("yyyy-MM-dd HH:mm:ss"))
                                    );
            }
        }

        private void ReserveRolling() {
            try {
                if (string.IsNullOrEmpty(__actionType) || string.IsNullOrEmpty(__custId) || __reserveRollingRowId == 0) {
                    __resultCode = "1000";
                    __errMsg = "Invalid Input.";
                } else {
                    if ((string.IsNullOrEmpty(__telSms) || __rollingAmt == 0 || string.IsNullOrEmpty(__zoneCd) ||
                         string.IsNullOrEmpty(_currCode) || __reserveRollingTime == DateTime.MinValue)
                        && (__actionType == "A" || __actionType == "U")) {
                        __resultCode = "1000";
                        __errMsg = "Invalid Input.";
                    } else {
                        List<GetTelebCustListResult> _lst = _webApiInfo.GetTelebCustList(
                                                                    new GetTelebCustListRt() {
                                                                        pCustId = __custId,
                                                                        pCustCName = __custName,
                                                                        pStatus = 'A',
                                                                        pLastUpdateFm = DateTime.MinValue,
                                                                        pLastUpdateTo = DateTime.MaxValue,
                                                                        bPageNum = 1,
                                                                        bPageSize = 1,
                                                                        pAgentCodeIn = __agentCodeIn
                                                                    },
                                                                    ref __errMsg
                                                                ).ToList();
                        if (_lst.Count == 0) {
                            __resultCode = "5004";
                            __errMsg = getErrMessage(__resultCode);
                        } else if (_lst.Count > 1) {
                            __resultCode = "5009";
                            __errMsg = getErrMessage(__resultCode);
                        } else if (_lst.Count == 1) {
                            GetTelebetCompSet_WebApiResult _telebetCompSet = new GetTelebetCompSet_WebApiResult();
                            GetTelebCustListResult _cust = _lst.FirstOrDefault();
                            char _requestStatus = 'I';

                            _telebetCompSet = _webApiInfo.GetTelebetCompSet_WebApi(0, "", __zoneCd, ref __errMsg).FirstOrDefault();
                            if (_telebetCompSet != null) {
                                __compNo = _telebetCompSet.wCompNo;
                                __cageCodeIn = _telebetCompSet.wCageCodeIn;
                            }
                            //var _zoneLst = StaticSysInfo.mSysTable.Where(q => q.wType == "SYS" && q.wItemCode.StartsWith("Telebet_CompNoByZoneCd")).ToList();
                            //if (_zoneLst.Where(q => q.wItemCode.Substring(q.wItemCode.Length - 1, 1) == __zoneCd).Select(s => s.wValue).Any()) {
                            //    __compNo = Convert.ToInt16(_zoneLst.Where(q => q.wItemCode.Substring(q.wItemCode.Length - 1, 1) == __zoneCd).Select(s => s.wValue).FirstOrDefault());
                            //}

                            __resultCode = _webApiInfo.CheckTelebetLogReserveRolling(__actionType, _cust.wTelbCustomerID, __reserveRollingRowId, __reserveRollingTime);

                            //Get the agent type (Game Operator / Suncity)
                            List<GetTelebetCompResult> _telebetCompList = _webApiInfo.GetTelebetComp(ref __errMsg).ToList();
                            if (_telebetCompList.Where(w => w.wAgentCodeIn == _cust.wAgentCodeIn).Any()) {
                                char _isUnlimit = _telebetCompList.Where(w => w.wAgentCodeIn == _cust.wAgentCodeIn).Select(s => s.wIsUnlimit).FirstOrDefault();

                                if (_isUnlimit == 'N') {
                                    __resultCode = (__rollingAmt > _cust.wTotAmount) ? "2004" : __resultCode;
                                }
                            } else {
                                __resultCode = (__rollingAmt > _cust.wTotAmount) ? "2004" : __resultCode;
                            }

                            __resultCode = (_currCode != _cust.wTelbCurrCode) ? "1038" : __resultCode;

                            if (__resultCode == "0001") {
                                if (__actionType == "A") {
                                    _requestStatus = 'I';
                                } else if (__actionType == "C") {
                                    _requestStatus = 'F';
                                }

                                _webApiInfo.Process_TelebetReservation(
                                                        new WriteCustTelebetLogRt() {
                                                            pRowID = __reserveRollingRowId
                                                            , pCurDateTime = DateTime.UtcNow.AddHours(8)
                                                            , pAgentCodeIn = _cust.wAgentCodeIn
                                                            , pCustomerID = _cust.wTelbCustomerID
                                                            , pSessionID = -1
                                                            , pRollTranID = -1
                                                            , pType = "RESERVATION"
                                                            , pRequestStatus = _requestStatus
                                                            , pRolling = __rollingAmt
                                                            , pCompNo = __compNo
                                                            , pCageCodeIn = __cageCodeIn
                                                            , pCallBackStatus = 'O'
                                                            , pCreditType = ""
                                                            , pCustomerRid = _cust.RowId
                                                            , pTelSMS = __telSms
                                                            , pCurrCode = _currCode
                                                            , pUpdBy = 1000000001
                                                            , pActivationDt = __reserveRollingTime
                                                            , pTelbCreditAvaliable = 0
                                                            , pTelbCreditType = ""
                                                            , pTelbCashType = ""
                                                            , pTelbBPlayRatio = 0
                                                            , pTelbNotifyAgent = ""
                                                            , pRemark = ""
                                                            , pIsAddCapital = ""
                                                            , pIsVoiceCall = __isVoiceCall
                                                        },
                                                        ref __returnRid,
                                                        ref __errMsg);
                            }
                            __errMsg = getErrMessage(__resultCode);
                        }
                    }
                }

                //Return response
                if (__resultCode != "0001") {
                    __responseXml = new XElement("result",
                                        new XElement("resultCode", __resultCode),
                                        new XElement("msg", __errMsg),
                                        new XElement("datetime", DateTime.UtcNow.AddHours(8).ToString("yyyy-MM-dd HH:mm:ss")));
                } else {
                    __responseXml = new XElement("result",
                                        new XElement("resultCode", "0001"),
                                        new XElement("msg", __errMsg),
                                        new XElement("reserveRollingRowId", __returnRid),
                                        new XElement("dateTime", DateTime.UtcNow.AddHours(8).ToString("yyyy-MM-dd HH:mm:ss"))
                                        );
                }
            } catch (Exception ex) {
                __errCode = 999;
                __errMsg = ex.Message;
            }
        }

        #endregion

        #region For GameOperator
        private void doThirdPartyCustLogin() {
            try {
                if (!string.IsNullOrEmpty(__thirdPartyCompCode) && !string.IsNullOrEmpty(__thirdPartyUserID) && !string.IsNullOrEmpty(__thirdPartyUserDesc)) {
                    _webApiInfo.Process_TelebetGameOpCustLogin(
                                            new TelebetGameOpCustLoginRt() {
                                                pthirdPartyCompCode = __thirdPartyCompCode,
                                                pthirdPartyUserID = __thirdPartyUserID,
                                                pthirdPartyUserDesc = __thirdPartyUserDesc,
                                                pthirdPartyUserTelSms = __thirdPartyUserTelSms
                                            },
                                            ref __custId,
                                            ref __resultCode,
                                            ref __errMsg
                                        );

                    // Login with fundIn 
                    if (__tranNo != -1 && __thirdPartyFundingAmt > 0) {
                        if (__sessionId != -1 && !string.IsNullOrEmpty(_currCode)) {
                            _webApiInfo.Process_TelebetGameOpFundInOut(
                                                        new TelebetGameOpFundInOutRt() {
                                                            pSessionID = __sessionId,
                                                            pTranNo = __tranNo,
                                                            pActionType = "FUND_IN",
                                                            pthirdPartyCompCode = __thirdPartyCompCode,
                                                            pthirdPartyUserID = __thirdPartyUserID,
                                                            pCurrCode = _currCode,
                                                            pAmount = __thirdPartyFundingAmt
                                                        },
                                                        ref __custId,
                                                        ref __resultCode,
                                                        ref __errMsg
                                                    );

                        } else {
                            __resultCode = "1000";
                            __errMsg = "Invalid Input.";
                        }
                    }
                } else {
                    __resultCode = "1000";
                    __errMsg = "Invalid Input.";
                }

                if (__resultCode != "0001") {
                    __responseXml = new XElement("result",
                                        new XElement("resultCode", __resultCode),
                                        new XElement("msg", __errMsg),
                                        new XElement("datetime", DateTime.UtcNow.AddHours(8).ToString("yyyy-MM-dd HH:mm:ss")));
                } else {
                    List<GetTelebCustListResult> _result = _webApiInfo.GetTelebCustList(
                                                                new GetTelebCustListRt() {
                                                                    pCustId = __custId,
                                                                    pCustCName = __custName,
                                                                    pStatus = string.IsNullOrEmpty(__status) ? ' ' : __status[0],
                                                                    pLastUpdateFm = DateTime.MinValue,
                                                                    pLastUpdateTo = DateTime.MaxValue,
                                                                    bPageNum = 1,
                                                                    bPageSize = 1,
                                                                    pAgentCodeIn = __agentCodeIn
                                                                },
                                                                ref __errMsg
                                                            ).ToList();
                    __responseXml =
                        new XElement("result",
                                    new XElement("resultCode", __resultCode),
                                    new XElement("msg", "Success"),
                                    new XElement("memberDataList",
                                    from p in _result
                                    select new XElement("memberData",
                                            new XElement("agentLoginId", (string.IsNullOrEmpty(p.wAgentCode_Old)) ? p.wAgentCode : p.wAgentCode_Old),
                                            new XElement("agentCode", p.wAgentCode),
                                            new XElement("agentCodeIn", p.wAgentCodeIn),
                                            new XElement("custId", p.wTelbCustomerID),
                                            new XElement("customerIntRid", p.RowId),
                                            new XElement("custCName", p.wCustCName),
                                            new XElement("custEName", p.wCustEName),
                                            new XElement("custNickName", p.wNickName),
                                            new XElement("status", p.wStatus),
                                            new XElement("credit", (0).ToString("#,##0.####")),
                                            new XElement("telbCurrCode", p.wTelbCurrCode),
                                            new XElement("telbGameOpAmt", (p.wAmountGameOp ?? 0).ToString("#,##0.####")),
                                            new XElement("telbPointAmt", (p.wAmountPoint ?? 0).ToString("#,##0.####")),
                                            new XElement("telbWinLossAmt", (p.wAmountWinLoss ?? 0).ToString("#,##0.####")),
                                            new XElement("telbLiveWinLossAmt", (p.wAmountLiveWinLoss ?? 0).ToString("#,##0.####")),
                                            new XElement("availCredit", (p.wTotAmount ?? 0).ToString("#,##0.####")),
                                            new XElement("telbCustWallet", (p.wTelbCustWallet ?? 0).ToString("#,##0.####")),
                                            new XElement("telSms", _webApiInfo.ConvertTelNumberToSMSFormat(p.wTelbSMS)),
                                            new XElement("registerDate", p.wCreateDateTime != null ? ((DateTime)p.wCreateDateTime).ToString("yyyy-MM-dd HH:mm:ss") : ""),
                                            new XElement("lastUpdate", p.wUpdDt != null ? ((DateTime)p.wUpdDt).ToString("yyyy-MM-dd HH:mm:ss") : ""),
                                            new XElement("currentSessionId", p.wSessionID ?? -1),
                                            new XElement("currentRollTranId", p.wRollTranID ?? -1),
                                            new XElement("zoneCd", p.wZoneCd),
                                            new XElement("telbBPlayRatio", p.wTelbBPlayRatio),
                                            new XElement("telbCustomerNumID", p.wTelbCustomerNumID),
                                            new XElement("telbShadowLoginID", p.wTelbShadowLoginID),
                                            new XElement("telbWrittenLang", p.wTelbWrittenLang),
                                            new XElement("telbNotifyAgent", p.wTelbNotifyAgent ?? "NO_NEED"),
                                            new XElement("telbCashType", p.wTelbCreditType ?? ""),
                                            new XElement("isTelbPremiumAcc", p.wIsTelbPremiumAcc),
                                            new XElement("upLvlCustomerRid", p.wUpLvlCustomerRid ?? 0),
                                            new XElement("upLvlCustomerID", p.wUpLvlCustomerID ?? "")
                                            )
                                    ),
                                    new XElement("dateTime", DateTime.UtcNow.AddHours(8).ToString("yyyy-MM-dd HH:mm:ss.fff"))
                                    );

                }
            } catch (Exception ex) {
                __errCode = 999;
                __errMsg = ex.Message;
            }
        }

        private void doThirdPartyFundInOut() {
            try {
                string _actionType = "";

                if (__sessionId != -1 && __tranNo != -1 && !string.IsNullOrEmpty(__thirdPartyCompCode) && !string.IsNullOrEmpty(__thirdPartyUserID) && !string.IsNullOrEmpty(_currCode) && __thirdPartyFundingAmt != 0) {
                    if (__thirdPartyFundingAmt > 0) {
                        _actionType = "FUND_IN";
                    } else if (__thirdPartyFundingAmt < 0) {
                        _actionType = "FUND_OUT";
                    }
                    _webApiInfo.Process_TelebetGameOpFundInOut(
                                                        new TelebetGameOpFundInOutRt() {
                                                            pSessionID = __sessionId,
                                                            pTranNo = __tranNo,
                                                            pActionType = _actionType,
                                                            pthirdPartyCompCode = __thirdPartyCompCode,
                                                            pthirdPartyUserID = __thirdPartyUserID,
                                                            pCurrCode = _currCode,
                                                            pAmount = __thirdPartyFundingAmt
                                                        },
                                                        ref __custId,
                                                        ref __resultCode,
                                                        ref __errMsg
                                                    );

                } else {
                    __resultCode = "1000";
                    __errMsg = "Invalid Input.";
                }

                if (__resultCode != "0001") {
                    __responseXml = new XElement("result",
                                        new XElement("resultCode", __resultCode),
                                        new XElement("msg", __errMsg),
                                        new XElement("datetime", DateTime.UtcNow.AddHours(8).ToString("yyyy-MM-dd HH:mm:ss")));
                } else {
                    List<GetTelebCustListResult> _result = _webApiInfo.GetTelebCustList(
                                                                new GetTelebCustListRt() {
                                                                    pCustId = __custId,
                                                                    pCustCName = __custName,
                                                                    pStatus = string.IsNullOrEmpty(__status) ? ' ' : __status[0],
                                                                    pLastUpdateFm = DateTime.MinValue,
                                                                    pLastUpdateTo = DateTime.MaxValue,
                                                                    bPageNum = 1,
                                                                    bPageSize = 1,
                                                                    pAgentCodeIn = __agentCodeIn
                                                                },
                                                                ref __errMsg
                                                            ).ToList();

                    __responseXml =
                        new XElement("result",
                                    new XElement("resultCode", __resultCode),
                                    new XElement("msg", "Success"),
                                    new XElement("memberDataList",
                                    from p in _result
                                    select new XElement("memberData",
                                            new XElement("agentLoginId", (string.IsNullOrEmpty(p.wAgentCode_Old)) ? p.wAgentCode : p.wAgentCode_Old),
                                            new XElement("agentCode", p.wAgentCode),
                                            new XElement("agentCodeIn", p.wAgentCodeIn),
                                            new XElement("custId", p.wTelbCustomerID),
                                            new XElement("customerIntRid", p.RowId),
                                            new XElement("custCName", p.wCustCName),
                                            new XElement("custEName", p.wCustEName),
                                            new XElement("custNickName", p.wNickName),
                                            new XElement("status", p.wStatus),
                                            new XElement("credit", (0).ToString("#,##0.####")),
                                            new XElement("telbCurrCode", p.wTelbCurrCode),
                                            new XElement("telbGameOpAmt", (p.wAmountGameOp ?? 0).ToString("#,##0.####")),
                                            new XElement("telbPointAmt", (p.wAmountPoint ?? 0).ToString("#,##0.####")),
                                            new XElement("telbWinLossAmt", (p.wAmountWinLoss ?? 0).ToString("#,##0.####")),
                                            new XElement("telbLiveWinLossAmt", (p.wAmountLiveWinLoss ?? 0).ToString("#,##0.####")),
                                            new XElement("availCredit", (p.wTotAmount ?? 0).ToString("#,##0.####")),
                                            new XElement("telbCustWallet", (p.wTelbCustWallet ?? 0).ToString("#,##0.####")),
                                            new XElement("telSms", _webApiInfo.ConvertTelNumberToSMSFormat(p.wTelbSMS)),
                                            new XElement("registerDate", p.wCreateDateTime != null ? ((DateTime)p.wCreateDateTime).ToString("yyyy-MM-dd HH:mm:ss") : ""),
                                            new XElement("lastUpdate", p.wUpdDt != null ? ((DateTime)p.wUpdDt).ToString("yyyy-MM-dd HH:mm:ss") : ""),
                                            new XElement("currentSessionId", p.wSessionID ?? -1),
                                            new XElement("currentRollTranId", p.wRollTranID ?? -1),
                                            new XElement("zoneCd", p.wZoneCd),
                                            new XElement("telbBPlayRatio", p.wTelbBPlayRatio),
                                            new XElement("telbCustomerNumID", p.wTelbCustomerNumID),
                                            new XElement("telbShadowLoginID", p.wTelbShadowLoginID),
                                            new XElement("telbWrittenLang", p.wTelbWrittenLang),
                                            new XElement("telbNotifyAgent", p.wTelbNotifyAgent ?? "NO_NEED"),
                                            new XElement("telbCashType", p.wTelbCreditType ?? ""),
                                            new XElement("isTelbPremiumAcc", p.wIsTelbPremiumAcc),
                                            new XElement("upLvlCustomerRid", p.wUpLvlCustomerRid ?? 0),
                                            new XElement("upLvlCustomerID", p.wUpLvlCustomerID ?? "")
                                            )
                                    ),
                                    new XElement("dateTime", DateTime.UtcNow.AddHours(8).ToString("yyyy-MM-dd HH:mm:ss.fff"))
                                    );

                }
            } catch (Exception ex) {
                __errCode = 999;
                __errMsg = ex.Message;
            }
        }

        private void doPing() {
            __responseXml =
            new XElement("result",
                        new XElement("resultCode", "1"),
                        new XElement("msg", "Success"),
                        new XElement("dateTime", DateTime.UtcNow.AddHours(8).ToString("yyyy-MM-dd HH:mm:ss.fff"))
                        );

        }
        #endregion

        #region For Admin site
        private void GetCustLstByAgentCodeIn() {
            List<GetTelebCustListResult> _result = new List<GetTelebCustListResult>();
            int _recCnt = 0;

            if (string.IsNullOrEmpty(__agentCodeIn)) {
                __resultCode = "1000";
                __errMsg = "Invalid Input.";
            } else {
                //if (__lastUpdateFm == DateTime.MinValue) _fromDate = null; else _fromDate = __lastUpdateFm;
                //if (__lastUpdateTo == DateTime.MinValue) _toDate = null; else _toDate = __lastUpdateTo;
                _result = _webApiInfo.GetTelebCustList(
                                            new GetTelebCustListRt() {
                                                pCustId = __custId,
                                                pCustCName = __custName,
                                                pStatus = string.IsNullOrEmpty(__status) ? ' ' : __status[0],
                                                pLastUpdateFm = __fromDate,
                                                pLastUpdateTo = __toDate,
                                                bPageNum = __pageNumber,
                                                bPageSize = __pageSize,
                                                pAgentCodeIn = __agentCodeIn
                                            },
                                            ref __errMsg
                                        ).ToList();
                __resultCode = "0001";
            }

            if (__resultCode != "0001") {
                __responseXml = new XElement("result",
                                    new XElement("resultCode", __resultCode),
                                    new XElement("msg", "Fail"),
                                    new XElement("count", _result.Count),
                                    new XElement("datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)));
            } else {
                if (_result.Count > 0)
                    _recCnt = _result.FirstOrDefault().wTotRec ?? 0;

                __responseXml =
                    new XElement("result",
                                new XElement("resultCode", __resultCode),
                                new XElement("msg", "Success"),
                                new XElement("count", _recCnt),
                                new XElement("dateTime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                new XElement("memberDataList",
                                    from p in _result
                                    select new XElement("memberData",
                                            new XElement("agentLoginId", (string.IsNullOrEmpty(p.wAgentCode_Old)) ? p.wAgentCode : p.wAgentCode_Old),
                                            new XElement("agentCode", p.wAgentCode),
                                            new XElement("agentCodeIn", p.wAgentCodeIn),
                                            new XElement("custId", p.wTelbCustomerID),
                                            new XElement("customerIntRid", p.RowId),
                                            new XElement("custCName", p.wCustCName),
                                            new XElement("custEName", p.wCustEName),
                                            new XElement("custNickName", p.wNickName),
                                            new XElement("status", p.wStatus),
                                            new XElement("credit", (0).ToString("#,##0.####")),
                                            new XElement("telbCurrCode", p.wTelbCurrCode),
                                            new XElement("telbGameOpAmt", (p.wAmountGameOp ?? 0).ToString("#,##0.####")),
                                            new XElement("telbPointAmt", (p.wAmountPoint ?? 0).ToString("#,##0.####")),
                                            new XElement("telbWinLossAmt", (p.wAmountWinLoss ?? 0).ToString("#,##0.####")),
                                            new XElement("telbLiveWinLossAmt", (p.wAmountLiveWinLoss ?? 0).ToString("#,##0.####")),
                                            new XElement("availCredit", (p.wTotAmount ?? 0).ToString("#,##0.####")),
                                            new XElement("telbCustWallet", (p.wTelbCustWallet ?? 0).ToString("#,##0.####")),
                                            new XElement("telSms", _webApiInfo.ConvertTelNumberToSMSFormat(p.wTelbSMS)),
                                            new XElement("registerDate", p.wCreateDateTime != null ? ((DateTime)p.wCreateDateTime).ToString("yyyy-MM-dd HH:mm:ss") : ""),
                                            new XElement("lastUpdate", p.wUpdDt != null ? ((DateTime)p.wUpdDt).ToString("yyyy-MM-dd HH:mm:ss") : ""),
                                            new XElement("currentSessionId", p.wSessionID ?? -1),
                                            new XElement("currentRollTranId", p.wRollTranID ?? -1),
                                            new XElement("zoneCd", p.wZoneCd),
                                            new XElement("telbBPlayRatio", p.wTelbBPlayRatio),
                                            new XElement("telbCustomerNumID", p.wTelbCustomerNumID),
                                            new XElement("telbShadowLoginID", p.wTelbShadowLoginID),
                                            new XElement("telbWrittenLang", p.wTelbWrittenLang),
                                            new XElement("telbNotifyAgent", p.wTelbNotifyAgent ?? "NO_NEED"),
                                            new XElement("telbCashType", p.wTelbCreditType ?? ""),
                                            new XElement("isTelbPremiumAcc", p.wIsTelbPremiumAcc),
                                            new XElement("upLvlCustomerRid", p.wUpLvlCustomerRid ?? 0),
                                            new XElement("upLvlCustomerID", p.wUpLvlCustomerID ?? "")
                                            )
                                    )

                                );

            }
        }

        private void GetGameOperatorList() {
            try {
                List<GetTelebetCompResult> _result = _webApiInfo.GetTelebetComp(ref __errMsg).ToList();

                //Return response
                __responseXml =
                    new XElement("result",
                                new XElement("resultCode", __resultCode),
                                new XElement("msg", __errMsg),
                                new XElement("dateTime", DateTime.UtcNow.AddHours(8).ToString("yyyy-MM-dd HH:mm:ss")),
                                new XElement("telebetCompList",
                                                from p in _result
                                                select new XElement("telebetCompData",
                                                        new XElement("wType", p.wType),
                                                        new XElement("wStatus", p.wStatus),
                                                        new XElement("wAgentCodeIn", p.wAgentCodeIn),
                                                        new XElement("wCompanyCode", p.wCompanyCode),
                                                        new XElement("wCompanyName", p.wCompanyName),
                                                        new XElement("wCompCurrCode", p.wCompCurrCode),
                                                        new XElement("wCompTel", p.wCompTel)
                                                        )
                                             )
                                );

            } catch (Exception ex) {
                __errCode = 999;
                __errMsg = ex.Message;
            }
        }

        private void GetVideoUserList() {
            try {
                List<GetAgent_WebApiResult> _agentResult = new List<GetAgent_WebApiResult>();
                List<GetUsr_WebApiResult> _usrResult = new List<GetUsr_WebApiResult>();
                int _recCnt = 0;

                if (string.IsNullOrEmpty(__loginUserType)) {
                    __resultCode = "1000";
                    __errMsg = "Invalid Input.";
                } else {
                    if (__loginUserType == "AGENT") {
                        _agentResult = _webApiInfo.GetAgent_WebApi(__agentCodeIn, __filterStr, 'A', __pageNumber, __pageSize, ref __errMsg).ToList();
                        _recCnt = _agentResult.FirstOrDefault().wTotRec ?? 0;
                    } else if (__loginUserType == "CAGE") {
                        _usrResult = _webApiInfo.GetUsr_WebApi(__usrRid, __filterStr, "ACTIVE", __pageNumber, __pageSize, ref __errMsg).ToList();
                        _recCnt = _usrResult.FirstOrDefault().wTotRec ?? 0;
                    }
                    __resultCode = "0001";
                }

                if (__resultCode != "0001") {
                    __responseXml = new XElement("result",
                                        new XElement("resultCode", __resultCode),
                                        new XElement("msg", "Fail"),
                                        new XElement("datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)));
                } else {
                    if (__loginUserType == "AGENT") {
                        __responseXml = new XElement("result",
                                            new XElement("resultCode", __resultCode),
                                            new XElement("msg", "Success"),
                                            new XElement("count", _recCnt),
                                            new XElement("dateTime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                            new XElement("memberDataList",
                                            from p in _agentResult
                                            select new XElement("memberData",
                                                    new XElement("agentCodeIn", p.wAgentCodeIn),
                                                    new XElement("agentCName", p.wCName),
                                                    new XElement("agentLoginId", (string.IsNullOrEmpty(p.wAgentCode_Old)) ? p.wAgentCode : p.wAgentCode_Old)
                                                    )
                                                )

                                            );

                    } else if (__loginUserType == "CAGE") {
                        __responseXml = new XElement("result",
                                            new XElement("resultCode", __resultCode),
                                            new XElement("msg", "Success"),
                                            new XElement("count", _recCnt),
                                            new XElement("dateTime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)),
                                            new XElement("memberDataList",
                                            from p in _usrResult
                                            select new XElement("memberData",
                                                    new XElement("userRid", p.RowID),
                                                    new XElement("userCName", p.wCName),
                                                    new XElement("userLoginId", p.wUsrId)
                                                    )
                                                )

                                            );
                    }
                }

            } catch (Exception ex) {
                __errCode = 999;
                __errMsg = ex.Message;
            }
        }
        #endregion

        #region For Agent site
        private void doAgentLogin() {
            try {
                GetMUser_WebApiResult _user = new GetMUser_WebApiResult();

                if (!string.IsNullOrEmpty(__agentLoginID) && (!string.IsNullOrEmpty(__agentLoginPW)) && (!string.IsNullOrEmpty(__loginUserType))) {
                    __agentLoginID = __agentLoginID.ToUpper();
                    //Agent Login 
                    __resultCode = TelBetAgentLogin(__agentLoginID, __agentLoginPW, __loginUserType);

                    __errMsg = getErrMessage(__resultCode);

                } else {
                    __resultCode = "1000";
                    __errMsg = "Invalid Input.";
                }
                // Check Customer 0000 exist or not


                if (__resultCode != "0001") {
                    __responseXml = new XElement("result",
                                        new XElement("resultCode", __resultCode),
                                        new XElement("msg", __errMsg),
                                        new XElement("agentId", __agentLoginID),
                                        new XElement("datetime", DateTime.UtcNow.AddHours(8).ToString("yyyy-MM-dd HH:mm:ss"))
                                        );
                } else {
                    if (__loginUserType == "CAGE") {
                        List<GetMUser_WebApiResult> _lst = _webApiInfo.GetMUserByUsrId(
                                            new GetMUser_WebApiRt() {
                                                pRoleCd = "",
                                                pStatus = "ACTIVE",
                                                pLineGrp = ""
                                            },
                                            ref __errMsg
                                        );
                        _user = _lst.Where(q => q.wUsrId.ToUpper() == __agentLoginID.ToUpper()).FirstOrDefault();

                        if (_user != null) {
                            //Response
                            __responseXml = new XElement("result",
                                                new XElement("resultCode", __resultCode),
                                                new XElement("msg", "Success"),
                                                new XElement("wUsrRid", _user.RowID),
                                                new XElement("wUsrId", _user.wUsrId),
                                                new XElement("wCName", _user.wCName),
                                                new XElement("datetime", DateTime.UtcNow.AddHours(8).ToString("yyyy-MM-dd HH:mm:ss"))
                                                );
                        }

                    } else if (__loginUserType == "AGENT") {

                        if (__resultCode != "0001") {
                            __responseXml = new XElement("result",
                                                new XElement("resultCode", __resultCode),
                                                new XElement("msg", __errMsg),
                                                new XElement("agentId", __agentLoginID),
                                                new XElement("datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)));
                        } else {
                            GetMAgentByAgentCodeResult _agent = new GetMAgentByAgentCodeResult();
                            GetCustomerByTelbCustId_WebApiResult _cust = new GetCustomerByTelbCustId_WebApiResult();
                            string _customerIntRid = "0";
                            string _custId = "";

                            if (__agentLoginID.All(char.IsDigit) || __agentLoginID.Contains("-")) {
                                _cust = _webApiInfo.GetCustomerByTelbCustId_WebApi(new GetCustomerByTelbCustId_WebApiRt() { pCustId = __agentLoginID }, ref __errMsg).FirstOrDefault();
                                _agent = _webApiInfo.GetMAgentByAgentCode(new GetMAgentByAgentCodeRt() { pAgentCode = _cust.wAgentCode }, ref __errMsg).FirstOrDefault();

                                if (_cust != null) {
                                    _customerIntRid = _cust.RowID.ToString();
                                    _custId = _cust.wTelbCustomerID;
                                }
                            } else {
                                _agent = _webApiInfo.GetMAgentByAgentCode(new GetMAgentByAgentCodeRt() { pAgentCode = __agentLoginID }, ref __errMsg).FirstOrDefault();
                            }

                            //Get the agent type (Game Operator / Suncity)
                            List<GetTelebetCompResult> _telebetCompList = _webApiInfo.GetTelebetComp(ref __errMsg).ToList();
                            bool _isGameOp = _telebetCompList.Where(w => w.wAgentCodeIn == _agent.wAgentCodeIn).Any();

                            //Get all telebet customer by agent
                            var _lst = _webApiInfo.GetTelBCustomerByAgentCodeIn(new RollsMary.Data.RequestModels.GetByKeyRt() { pAgentCodeIn = _agent.wAgentCodeIn }, ref __errMsg).ToList();

                            //Get Agent credit 
                            decimal? _creditAmt = 0;
                            _webApiInfo.GetTelbAgentCreditByAgentCodeIn(_agent.wAgentCodeIn, ref _creditAmt);
                            var _agentCreditLst = new[] { new { wAgentCodeIn = _agent.wAgentCodeIn, wCurrCode = "HKD", wAgentCredit = _creditAmt } }.ToList();

                            //Get Agent ChipB data list
                            List<GetAgentBalResult> _lstChipB = new List<GetAgentBalResult>();
                            _lstChipB = _webApiInfo.GetAgentBal(_agent.wAgentCodeIn, -1, "");
                            var _storeCashChipLst = from p in _lstChipB
                                                    group p by new { p.wAgentCodeIn, p.wCurrCode } into g
                                                    select new { wAgentCodeIn = g.Key.wAgentCodeIn, wCurrCode = g.Key.wCurrCode, wStoreCashChip = g.Sum(p => p.wStoreCashChip) };

                            __responseXml =
                                new XElement("result",
                                            new XElement("resultCode", __resultCode),
                                            new XElement("msg", "Success"),
                                            new XElement("agentId", _agent.wAgentCode_Old),
                                            new XElement("agentCName", _agent.wCName),
                                            new XElement("agentCodeIn", _agent.wAgentCodeIn),
                                            new XElement("agentCode", _agent.wAgentCode),
                                            new XElement("nationality", _agent.wNationality),
                                            new XElement("telebetCurrCode", _agent.wTelebetCurrCode ?? "CNY"),
                                            new XElement("isGameOp", _isGameOp),
                                            new XElement("isSysTelbPw", _agent.wIsSysTelbPw ?? 'N'),
                                            new XElement("dateTime", DateTime.UtcNow.AddHours(8).ToString("yyyy-MM-dd HH:mm:ss.fff")),
                                            new XElement("totCustCnt", _lst.Count()),
                                            new XElement("telbCashType", _agent.wTelbCashType ?? "CREDIT"),
                                            new XElement("customerIntRid", _customerIntRid),
                                            new XElement("telbCustId", _custId),
                                            new XElement("agentCreditList",
                                            from p in _agentCreditLst
                                            select new XElement("agentCredit",
                                                    new XElement("wAgentCodeIn", p.wAgentCodeIn),
                                                    new XElement("wCurrCode", p.wCurrCode),
                                                    new XElement("wAgentCredit", p.wAgentCredit)
                                                    )
                                            ),
                                            new XElement("storeCashChipList",
                                            from p in _storeCashChipLst
                                            select new XElement("storeCashChipData",
                                                    new XElement("wAgentCodeIn", p.wAgentCodeIn),
                                                    new XElement("wCurrCode", p.wCurrCode),
                                                    new XElement("wStoreCashChip", p.wStoreCashChip)

                                                    )
                                            ),
                                            new XElement("memberDataList",
                                            from p in _lst
                                            select new XElement("memberData",
                                                    new XElement("custId", p.wTelbCustomerID),
                                                    new XElement("status", p.wStatus)
                                                    )
                                            )

                            );

                        }
                    }
                }
            } catch (Exception ex) {
                __errCode = 999;
                __errMsg = ex.Message;
            }

        }

        private void SetAgentLoginPw() {
            try {
                if (string.IsNullOrEmpty(__userId) || string.IsNullOrEmpty(__oldPw) || string.IsNullOrEmpty(__newPw)) {
                    __resultCode = "1000";
                    __errMsg = "Invalid Input.";
                } else {
                    GetAgent_ByKeyResult _agent = _webApiInfo.GetAgent_ByKey(
                                                new GetAgent_ByKeyRt {
                                                    pAgentCodeIn = __userId
                                                },
                                                ref __errMsg
                                            );
                    if (_agent != null) {
                        // Encrypt
                        SymCryptography _symCrpt = new SymCryptography(SymCryptography.ServiceProviderEnum.AES);
                        _symCrpt.Salt = Lang.wSaltAgentWebPassword;
                        string _oldWebPassword = _symCrpt.Encrypt(__oldPw);
                        string _newWebPassword = _symCrpt.Encrypt(__newPw);

                        _webApiInfo.Telb_SetAgentPassword(new Telb_SetAgentPasswordRt() {
                            pAgentCodeIn = _agent.wAgentCodeIn,
                            pOldWebPassword = _oldWebPassword,
                            pNewWebPassword = _newWebPassword
                        }, ref __resultCode, ref __errCode, ref __errMsg);
                        __errMsg = getErrMessage(__resultCode);
                    } else {
                        __resultCode = "5015";
                        __errMsg = getErrMessage(__resultCode);
                    }


                }
                //Return response
                if (__resultCode != "0001") {
                    __responseXml = new XElement("result",
                                        new XElement("resultCode", __resultCode),
                                        new XElement("msg", __errMsg),
                                        new XElement("datetime", DateTime.UtcNow.AddHours(8).ToString("yyyy-MM-dd HH:mm:ss")));
                } else {
                    __responseXml =
                        new XElement("result",
                                    new XElement("resultCode", __resultCode),
                                    new XElement("msg", __errMsg),
                                    new XElement("dateTime", DateTime.UtcNow.AddHours(8).ToString("yyyy-MM-dd HH:mm:ss"))
                                    );

                }

            } catch (Exception ex) {
                __errCode = 999;
                __errMsg = ex.Message;
            }
        }

        private void getCustSummary() {
            int _recCnt = 0;

            List<GetTelbCustSummaryResult> _result = _webApiInfo.GetTelbCustSummary(
                                                                new GetTelbCustSummaryRt() {
                                                                    pAgentCodeIn = __agentCodeIn,
                                                                    pCustId = __custId,
                                                                    pUpLvlCustomerRid = __upLvlCustomerRid,
                                                                    pStatus = string.IsNullOrEmpty(__status) ? ' ' : __status[0],
                                                                    pLastUpdateFm = __fromDate,
                                                                    pLastUpdateTo = __toDate,
                                                                    pPlatform = __platform,
                                                                    bPageNum = __pageNumber,
                                                                    bPageSize = __pageSize
                                                                },
                                                                ref __errMsg
                                                            ).ToList();

            if (__errCode != 0) {
                __responseXml = new XElement("result",
                                    new XElement("resultCode", __errCode),
                                    new XElement("msg", "Fail"),
                                    new XElement("count", _result.Count),
                                    new XElement("datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)));
            } else {
                if (_result.Count > 0)
                    _recCnt = _result.FirstOrDefault().wTotRec ?? 0;

                __responseXml =
                    new XElement("result",
                                new XElement("resultCode", "0001"),
                                new XElement("msg", "Success"),
                                new XElement("count", _recCnt),
                                new XElement("dateTime", DateTime.UtcNow.AddHours(8).ToString("yyyy-MM-dd HH:mm:ss")),
                                new XElement("memberDataList",
                                    from p in _result
                                    select new XElement("memberData",
                                            new XElement("agentLoginId", (string.IsNullOrEmpty(p.wAgentCode_Old)) ? p.wAgentCode : p.wAgentCode_Old),
                                            new XElement("agentCode", p.wAgentCode),
                                            new XElement("agentCodeIn", p.wAgentCodeIn),
                                            new XElement("custId", p.wTelbCustomerID),
                                            new XElement("customerIntRid", p.RowId),
                                            new XElement("custCName", p.wCustCName),
                                            new XElement("custEName", p.wCustEName),
                                            new XElement("custNickName", p.wNickName),
                                            new XElement("status", p.wStatus),
                                            new XElement("credit", (0).ToString("#,##0.####")),
                                            new XElement("telbCurrCode", p.wTelbCurrCode),
                                            new XElement("telbGameOpAmt", (p.wAmountGameOp ?? 0).ToString("#,##0.####")),
                                            new XElement("telbPointAmt", (p.wAmountPoint ?? 0).ToString("#,##0.####")),
                                            new XElement("telbWinLossAmt", (p.wAmountWinLoss ?? 0).ToString("#,##0.####")),
                                            new XElement("telbLiveWinLossAmt", (p.wAmountLiveWinLoss ?? 0).ToString("#,##0.####")),
                                            new XElement("availCredit", (p.wTotAmount ?? 0).ToString("#,##0.####")),
                                            new XElement("telbCustWallet", (p.wTelbCustWallet ?? 0).ToString("#,##0.####")),
                                            new XElement("telSms", _webApiInfo.ConvertTelNumberToSMSFormat(p.wTelbSMS)),
                                            new XElement("registerDate", p.wCreateDateTime != null ? ((DateTime)p.wCreateDateTime).ToString("yyyy-MM-dd HH:mm:ss") : ""),
                                            new XElement("lastUpdate", p.wUpdDt != null ? ((DateTime)p.wUpdDt).ToString("yyyy-MM-dd HH:mm:ss") : ""),
                                            new XElement("currentSessionId", p.wSessionID ?? -1),
                                            new XElement("currentSessionIdV2", p.wSessionID_V2 ?? -1),
                                            new XElement("currentRollTranId", p.wRollTranID ?? -1),
                                            new XElement("zoneCd", p.wZoneCd),
                                            new XElement("telbBPlayRatio", p.wTelbBPlayRatio),
                                            new XElement("telbCustomerNumID", p.wTelbCustomerNumID),
                                            new XElement("telbShadowLoginID", p.wTelbShadowLoginID),
                                            new XElement("telbWrittenLang", p.wTelbWrittenLang),
                                            new XElement("telbNotifyAgent", p.wTelbNotifyAgent ?? "NO_NEED"),
                                            new XElement("telbCashType", p.wTelbCreditType ?? ""),
                                            new XElement("gameOperatorID", p.wGameOpUserId ?? ""),
                                            new XElement("custRemark", p.wRemark ?? ""),
                                            new XElement("isTelbPremiumAcc", p.wIsTelbPremiumAcc),
                                            new XElement("upLvlCustomerRid", p.wUpLvlCustomerRid ?? 0),
                                            new XElement("upLvlCustomerID", p.wUpLvlCustomerID ?? "")
                                            )
                                    )

                                );

            }
        }

        private void NewTelebCustomer() {
            long _customerRid = 0;
            List<GetCustomer_ByRowID_WebApiResult> _newCustLst = new List<GetCustomer_ByRowID_WebApiResult>();
            List<GetUsrSMSGroupSet_WebApiResult> _newSMSGroupSetLst = new List<GetUsrSMSGroupSet_WebApiResult>();
            List<GetUsrSMSTel_ByUser_WebApiResult> _newSMSTelByUserLst = new List<GetUsrSMSTel_ByUser_WebApiResult>();
            GetCustomer_ByRowID_WebApiResult _cust = new GetCustomer_ByRowID_WebApiResult();
            __resultCode = "0001";
            string[] _platformLst = { "SCM", "SCDN", "SCPP" };
            if (string.IsNullOrEmpty(__platform))
                __platform = "SCM";

            if (string.IsNullOrEmpty(__agentCodeIn) || string.IsNullOrEmpty(__custCName) || string.IsNullOrEmpty(__custTelSms) || string.IsNullOrEmpty(_currCode) || string.IsNullOrEmpty(__smsLangCd) || string.IsNullOrEmpty(__telbNotifyAgent) || string.IsNullOrEmpty(__isTelbPremiumAcc)) {
                __resultCode = "1000";
                __errMsg = "Invalid Input.";
            } else if (__telbBPlayRatio < 0 || __telbBPlayRatio > 100) {
                __resultCode = "1000";
                __errMsg = "Invalid Input. Tele B Play Ratio";
            } else if (!_platformLst.Contains(__platform)) {
                __resultCode = "7073";
                __errMsg = getErrMessage(__resultCode);
            } else {
                //mAgent _agent = __wcf.GetMAgentByAgentCode(__agentLoginID);
                GetAgent_ByKeyResult _agent = _webApiInfo.GetAgent_ByKey(
                                                new GetAgent_ByKeyRt {
                                                    pAgentCodeIn = __agentCodeIn
                                                },
                                                ref __errMsg
                                            );

                if (_agent == null) {
                    __resultCode = "5015";
                    __errMsg = getErrMessage(__resultCode);
                }

                if (__upLvlCustomerRid != 0) {
                    // Check up level customer is not Premium account
                    GetCustomer_ByRowID_WebApiResult _upLvlCust = _webApiInfo.GetCustomer_ByRowID(new RollsMary.Data.RequestModels.GetByRowIdRt() { RowID = __upLvlCustomerRid }, ref __errMsg);
                    if (_upLvlCust.wIsTelbPremiumAcc == 'N') {
                        __resultCode = "1000";
                        __errMsg = "Invalid Input. Not is TelbPremium account";
                    }
                }

                if (__resultCode == "0001") {
                    GetCustomer_ByRowID_WebApiResult _newCust = new GetCustomer_ByRowID_WebApiResult();
                    _newCust.RowID = -1;
                    _newCust.wCompNo = 33;
                    _newCust.wCageCodeIn = "3300000001";
                    _newCust.wAgentCodeIn = _agent.wAgentCodeIn;
                    //_newCust.wAgentCode_Old = _agent.wAgentCode_Old;
                    _newCust.wCustCName = __custCName;
                    _newCust.wCustEName = __custEName;
                    _newCust.wNickName = __custNickName;
                    _newCust.wStatus = 'A';
                    _newCust.wIsTelbet = 'Y';
                    _newCust.wIsSetCustomerID = "Y";
                    _newCust.wIsSetPassword = "Y";
                    _newCust.wIsSetShadowPw = "Y";
                    _newCust.wTelbCreditType = __telbCashType;
                    _newCust.wTelbSMS = __custTelSms;
                    _newCust.wTelbCurrCode = _currCode ?? "CNY";
                    _newCust.wTelbWrittenLang = __smsLangCd;
                    _newCust.wTelbCredit = 0;
                    _newCust.wUpdBy = 1000000000;
                    _newCust.wUpdDt = DateTime.UtcNow.AddHours(8);
                    _newCust.wTelbBPlayRatio = _hasTelbBPlayRatio == "" ? 0 : __telbBPlayRatio;
                    _newCust.wTelbNotifyAgent = __telbNotifyAgent;
                    _newCust.wIsSysTelbPw = 'Y';
                    _newCust.wRemark = __custRemark;
                    _newCust.wIsTelbPremiumAcc = __isTelbPremiumAcc[0];
                    _newCust.wUpLvlCustomerRid = __upLvlCustomerRid;
                    _newCust.wTelbAcctVer = 1;
                    _newCust.wPlatform = __platform;

                    _newCustLst.Add(_newCust);

                    //Insert UsrSMSGroupSet - SMS
                    GetUsrSMSGroupSet_WebApiResult _newSMS_UO_GroupSet = new GetUsrSMSGroupSet_WebApiResult();
                    _newSMS_UO_GroupSet.RecordState = "I";
                    _newSMS_UO_GroupSet.RowID = 0;
                    _newSMS_UO_GroupSet.wSeq = 0;
                    _newSMS_UO_GroupSet.wStatus = 'A';
                    _newSMS_UO_GroupSet.wSMSGrp = "SMS_GRP_TELEBET";
                    _newSMS_UO_GroupSet.wOutputType = "SMS_UO";

                    //Insert UsrSMSGroupSet - APP
                    GetUsrSMSGroupSet_WebApiResult _newAPP_UO_GroupSet = new GetUsrSMSGroupSet_WebApiResult();
                    _newAPP_UO_GroupSet.RecordState = "I";
                    _newAPP_UO_GroupSet.RowID = 0;
                    _newAPP_UO_GroupSet.wSeq = 0;
                    _newAPP_UO_GroupSet.wStatus = 'A';
                    _newAPP_UO_GroupSet.wSMSGrp = "SMS_GRP_TELEBET";
                    _newAPP_UO_GroupSet.wOutputType = "APP_UO";

                    _newSMSGroupSetLst.Add(_newSMS_UO_GroupSet);
                    _newSMSGroupSetLst.Add(_newAPP_UO_GroupSet);

                    //Insert UsrSMSTel
                    GetUsrSMSTel_ByUser_WebApiResult _newSMSTelByUser = new GetUsrSMSTel_ByUser_WebApiResult();

                    string _tempTel = "";
                    string[] _telList = null;
                    List<int?> _dialCodeLst = _webApiInfo.GetCountryCode(ref __errMsg).Select(q => q.wDialCode).ToList<int?>();
                    Regex _regex = new Regex(@"\+(" + string.Join("|", _dialCodeLst.ToArray()) + ")");

                    foreach (Match match in _regex.Matches(__custTelSms)) {
                        _tempTel = __custTelSms.Replace(match.Value, match.Value + "-");
                        _tempTel = _tempTel.Replace("--", "-");
                        _tempTel = _tempTel.Replace(" ", "");
                        _tempTel = _tempTel.Replace("+", "");
                        _telList = _tempTel.Split('-');
                    }
                    if (_telList.Count() == 2) {
                        _newSMSTelByUser.RecordState = "I";
                        _newSMSTelByUser.RowID = 0;
                        _newSMSTelByUser.wCustomerRid = _newCust.RowID;
                        _newSMSTelByUser.wType = "CUST";
                        _newSMSTelByUser.wDialCode = _telList[0];
                        _newSMSTelByUser.wTel = _telList[1];
                        _newSMSTelByUser.wSMSGrp = "SMS_GRP_TELEBET";
                        /************************
                         R#41019, OP#14874 Bug 戶口電話區號更改 
                         這個參數要重新傳入 2017-12-20
                        **********************************/
                        _newSMSTelByUser.wCountryCode = "";//要傳的參數
                        _newSMSTelByUserLst.Add(_newSMSTelByUser);
                    }

                    _customerRid = _webApiInfo.NewTelebetCustomer(new SetCustomerRt {
                        pCustomerData = _newCustLst,
                        pUsrSMSGroupSetData = _newSMSGroupSetLst,
                        pUsrSMSTel_ByUserData = _newSMSTelByUserLst,
                        bMainCompNo = 33
                    }, ref __errCode, ref __errMsg);

                    if (__errMsg == "OK") {
                        //Send SMS to Customer
                        _webApiInfo.AddSMSRequestToApiLog("CreateLogin", _customerRid);
                        //__wcf.SendTelbSMS("CreateLogin", _newCust.RowID, 0, "Y", "", -1);

                        __resultCode = "0001";
                    }

                    _cust = _webApiInfo.GetCustomer_ByRowID(new RollsMary.Data.RequestModels.GetByRowIdRt() { RowID = _customerRid }, ref __errMsg);

                    if (__custPointAmt > 0 && __tranNo != -1 && __resultCode == "0001") {
                        _webApiInfo.Process_TelebetPointInOut(
                                                new TelebetPointInOutRt() {
                                                    pTranNo = __tranNo,
                                                    pActionType = "FUND_IN",
                                                    pAgentCodeIn = _cust.wAgentCodeIn,
                                                    pTelbCustomerID = _cust.wTelbCustomerID,
                                                    pCurrCode = _cust.wTelbCurrCode,
                                                    pAmount = __custPointAmt,
                                                    pUpLvlCustomerRid = __upLvlCustomerRid
                                                },
                                                ref __resultCode,
                                                ref __errMsg
                        );

                        if (__resultCode != "0001") {
                            // 成功開戶, 但餘額不足
                            __resultCode = "7060";
                        }
                    }
                }
            }

            __errMsg = getErrMessage(__resultCode);
            //Return response
            if (__resultCode != "0001" && __resultCode != "7060") {
                __responseXml = new XElement("result",
                                    new XElement("resultCode", __resultCode),
                                    new XElement("msg", __errMsg),
                                    new XElement("datetime", DateTime.UtcNow.AddHours(8).ToString("yyyy-MM-dd HH:mm:ss")));
            } else {
                __responseXml =
                    new XElement("result",
                                new XElement("resultCode", __resultCode),
                                new XElement("msg", __errMsg),
                                new XElement("custRid", _cust.RowID),
                                new XElement("custId", _cust.wTelbCustomerID),
                                new XElement("dateTime", DateTime.UtcNow.AddHours(8).ToString("yyyy-MM-dd HH:mm:ss"))
                                );

            }
        }

        private void UpdateCustomer() {
            GetCustomer_ByRowID_WebApiResult _cust = new GetCustomer_ByRowID_WebApiResult();
            List<GetCustomer_ByRowID_WebApiResult> _custLst = new List<GetCustomer_ByRowID_WebApiResult>();
            List<GetUsrSMSTel_ByUser_WebApiResult> _SMSTelByUserLst = new List<GetUsrSMSTel_ByUser_WebApiResult>();
            bool _checkSuccess = true;
            bool _telSMSHasUpdate = false;

            if (__customerRid == 0) {
                __resultCode = "1000";
                __errMsg = "Invalid Input.";
            } else if (__telbBPlayRatio < 0 || __telbBPlayRatio > 100) {
                __resultCode = "1000";
                __errMsg = "Invalid Input. Tele B Play Ratio";
            } else {
                _cust = _webApiInfo.GetCustomer_ByRowID(new RollsMary.Data.RequestModels.GetByRowIdRt() { RowID = __customerRid }, ref __errMsg);
                if (_cust == null) {
                    _checkSuccess = false;
                    __resultCode = "5004";
                    __errMsg = getErrMessage(__resultCode);
                }

                if (_checkSuccess) {
                    if (!string.IsNullOrEmpty(__custTelSms)) {
                        if (_cust.wTelbSMS != __custTelSms) {
                            _telSMSHasUpdate = true;
                        }
                    }

                    _cust.wTelbSMS = string.IsNullOrEmpty(__custTelSms) ? _cust.wTelbSMS : __custTelSms;
                    _cust.wCustCName = string.IsNullOrEmpty(__custCName) ? _cust.wCustCName : __custCName;
                    _cust.wCustEName = string.IsNullOrEmpty(__custEName) ? _cust.wCustEName : __custEName;
                    _cust.wNickName = string.IsNullOrEmpty(__custNickName) ? _cust.wNickName : __custNickName;
                    _cust.wStatus = string.IsNullOrEmpty(__custStatus) ? _cust.wStatus : __custStatus[0];
                    _cust.wTelbWrittenLang = string.IsNullOrEmpty(__smsLangCd) ? _cust.wTelbWrittenLang : __smsLangCd;
                    _cust.wTelbNotifyAgent = string.IsNullOrEmpty(__telbNotifyAgent) ? _cust.wTelbNotifyAgent : __telbNotifyAgent;
                    _cust.wTelbBPlayRatio = _hasTelbBPlayRatio == "" ? _cust.wTelbBPlayRatio : __telbBPlayRatio;
                    _cust.wTelbCreditType = string.IsNullOrEmpty(__telbCashType) ? _cust.wTelbCreditType : __telbCashType; ;
                    _cust.wRemark = __custRemark;
                    _cust.wIsTelbPremiumAcc = string.IsNullOrEmpty(__isTelbPremiumAcc) ? _cust.wIsTelbPremiumAcc : __isTelbPremiumAcc[0];

                    _custLst.Add(_cust);

                    if (_telSMSHasUpdate) {
                        //update UsrSMSTel
                        GetUsrSMS_WebApiRt _rt = new GetUsrSMS_WebApiRt();
                        _rt.pCustomerRid = __customerRid;

                        List<GetUsrSMSTel_ByUser_WebApiResult> GetUsrSMSTel_ByUser_TelbResult = _webApiInfo.GetUsrSMSTel_ByUser_WebApi(_rt, ref __errMsg);

                        GetUsrSMSTel_ByUser_WebApiResult _newSMSTelByUser = new GetUsrSMSTel_ByUser_WebApiResult();

                        string _tempTel = "";
                        string[] _telList = null;
                        List<int?> _dialCodeLst = _webApiInfo.GetCountryCode(ref __errMsg).Select(q => q.wDialCode).ToList<int?>();
                        Regex _regex = new Regex(@"\+(" + string.Join("|", _dialCodeLst.ToArray()) + ")");

                        foreach (Match match in _regex.Matches(__custTelSms)) {
                            _tempTel = __custTelSms.Replace(match.Value, match.Value + "-");
                            _tempTel = _tempTel.Replace("--", "-");
                            _tempTel = _tempTel.Replace(" ", "");
                            _tempTel = _tempTel.Replace("+", "");
                            _telList = _tempTel.Split('-');
                        }
                        if (_telList.Count() == 2) {
                            _newSMSTelByUser.RecordState = "I";
                            _newSMSTelByUser.RowID = 0;
                            _newSMSTelByUser.wCustomerRid = __customerRid;
                            _newSMSTelByUser.wType = "CUST";
                            _newSMSTelByUser.wDialCode = _telList[0];
                            _newSMSTelByUser.wTel = _telList[1];
                            _newSMSTelByUser.wSMSGrp = "SMS_GRP_TELEBET";
                            /************************
                             R#41019, OP#14874 Bug 戶口電話區號更改 
                            這個參數要重新傳入 2017-12-20
                            **********************************/
                            _newSMSTelByUser.wCountryCode = "";//要傳的參數
                            _SMSTelByUserLst.Add(_newSMSTelByUser);
                        }
                        //Delete Old record.
                        foreach (var item in GetUsrSMSTel_ByUser_TelbResult) {
                            item.RecordState = "D";
                            _SMSTelByUserLst.Add(item);
                        }

                    }

                    _webApiInfo.SetCustomer(new SetCustomerRt {
                        pCustomerData = _custLst,
                        pUsrSMSTel_ByUserData = _SMSTelByUserLst,
                        bActionType = 'U',
                        bMainCompNo = 33
                    }, ref __errCode, ref __errMsg);

                    __resultCode = "0001";
                    __errMsg = getErrMessage(__resultCode);
                }
            }
            //Return response
            if (__resultCode != "0001") {
                __responseXml = new XElement("result",
                                    new XElement("resultCode", __resultCode),
                                    new XElement("msg", __errMsg),
                                    new XElement("datetime", DateTime.UtcNow.AddHours(8).ToString("yyyy-MM-dd HH:mm:ss")));
            } else {
                __responseXml =
                    new XElement("result",
                                new XElement("resultCode", __resultCode),
                                new XElement("msg", __errMsg),
                                new XElement("custRid", _cust.RowID),
                                new XElement("custId", _cust.wTelbCustomerID),
                                new XElement("dateTime", DateTime.UtcNow.AddHours(8).ToString("yyyy-MM-dd HH:mm:ss"))
                                );

            }
        }

        private void ResetPassword() {
            List<GetCustomer_ByRowID_WebApiResult> _lst = new List<GetCustomer_ByRowID_WebApiResult>();
            GetCustomer_ByRowID_WebApiResult _cust = new GetCustomer_ByRowID_WebApiResult();
            Random _rnd1 = new Random(Environment.TickCount + System.Diagnostics.Process.GetCurrentProcess().Id);
            bool _checkSuccess = true;

            int _rndInt_shadowPw;
            string _shadowPw = "";
            string _encrptShadowPw = "";

            if (string.IsNullOrEmpty(__userId) || string.IsNullOrEmpty(__userType)) {
                __resultCode = "1000";
                __errMsg = "Invalid Input.";
            } else {
                if (__userType == "AGENT") {
                    GetAgent_ByKeyResult _agent = _webApiInfo.GetAgent_ByKey(
                                                new GetAgent_ByKeyRt {
                                                    pAgentCodeIn = __userId
                                                },
                                                ref __errMsg
                                            );

                    if (_agent != null) {
                        int _rndInt;
                        string _wWebPassword = "";
                        _rndInt = _rnd1.Next(100000, 999999);
                        // Action Code
                        _wWebPassword = _rndInt.ToString();
                        // Encrypt
                        SymCryptography _symCrpt = new SymCryptography(SymCryptography.ServiceProviderEnum.AES);
                        _symCrpt.Salt = Lang.wSaltAgentWebPassword;
                        _agent.wWebPassword = _symCrpt.Encrypt(_wWebPassword);
                        _agent.wIsSysTelbPw = 'Y';

                        List<GetAgent_ByKeyResult> _agentLst = new List<GetAgent_ByKeyResult>();
                        _agentLst.Add(_agent);

                        //Update mAgent
                        _webApiInfo.SetAgentUpdate(new SetAgentUpdateRt() {
                            bActionType = 'U',
                            bMainCompNo = 33,
                            bCageCodeIn = "300000001",
                            pAgentLstData = _agentLst
                        },
                                                ref __errCode,
                                                ref __errMsg);

                        //Send SMS to Agent.
                        SetTransferSMSRt _smsRt = new SetTransferSMSRt();
                        _smsRt.bActionType = 'I';
                        _smsRt.bMainCompNo = 33;
                        _smsRt.pAgentCodeIn = _agent.wAgentCodeIn;
                        _smsRt.pCompNo = 33;
                        _smsRt.pCageCodeIn = "3300000001";
                        _smsRt.pLineGrp = "";
                        _smsRt.pUpdBy = 0;
                        _smsRt.pSMSType = SMSTemplateType.SMS_TELB_AGENT_WEBPW;

                        _smsInfo.SetTransferSMS(_smsRt, ref __errMsg);
                        if (__errMsg == "OK") {
                            __resultCode = "0001";
                        } else {
                            __resultCode = "999";
                        }

                        __resultCode = "0001";
                        __errMsg = getErrMessage(__resultCode);
                    } else {
                        __resultCode = "5015";
                        __errMsg = getErrMessage(__resultCode);
                    }
                } else if (__userType == "CUST") {
                    List<GetTelebCustListResult> _result = new List<GetTelebCustListResult>();
                    _result = _webApiInfo.GetTelebCustList(
                                            new GetTelebCustListRt() {
                                                pCustId = __userId,
                                                pCustCName = __custName,
                                                pStatus = string.IsNullOrEmpty(__status) ? ' ' : __status[0],
                                                pLastUpdateFm = __fromDate,
                                                pLastUpdateTo = __toDate,
                                                bPageNum = __pageNumber,
                                                bPageSize = __pageSize,
                                                pAgentCodeIn = __agentCodeIn
                                            },
                                            ref __errMsg
                                        ).ToList();
                    _cust = _webApiInfo.GetCustomer_ByRowID(new RollsMary.Data.RequestModels.GetByRowIdRt() { RowID = _result.Select(s => s.RowId).FirstOrDefault() ?? 0 }, ref __errMsg);
                    if (_cust == null) {
                        _checkSuccess = false;
                        __resultCode = "5004";
                        __errMsg = getErrMessage(__resultCode);
                    }

                    if (_checkSuccess) {
                        int _rndInt;
                        string _actionCode = "";
                        string _encrptActionCode = "";

                        _rndInt = _rnd1.Next(100000, 999999);
                        _actionCode = _rndInt.ToString();
                        SymCryptography _symCrpt = new SymCryptography(SymCryptography.ServiceProviderEnum.AES);
                        _symCrpt.Salt = Lang.wSalt;
                        _encrptActionCode = _symCrpt.Encrypt(_actionCode);

                        //Set value in mcustomer
                        _cust.wTelbPw = _encrptActionCode;
                        _cust.wIsSysTelbPw = 'Y';

                        //check shadow account
                        if (_cust.wIsTelbet == 'Y' && string.IsNullOrEmpty(_cust.wTelbShadowLoginID)) {
                            _cust.wIsSetShadowPw = "Y";
                            //Create Shadow password.
                            _rndInt_shadowPw = _rnd1.Next(100000, 999999);
                            _shadowPw = _rndInt_shadowPw.ToString();
                            _encrptShadowPw = _symCrpt.Encrypt(_shadowPw);
                            _cust.wTelbShadowLoginPw = _encrptShadowPw;
                        }

                        _webApiInfo.SetCustomer(new SetCustomerRt() {
                            bActionType = 'U',
                            bNonceToken = "",
                            pCustomerData = new List<GetCustomer_ByRowID_WebApiResult>() { _cust }
                        }, ref __errCode, ref __errMsg);

                        //Send SMS to Customer
                        _webApiInfo.AddSMSRequestToApiLog("ResetPw", _cust.RowID);
                        //__wcf.SendTelbSMS("ResetPw", _cust.RowID, 0, "Y", "", -1);

                        __resultCode = "0001";
                        __errMsg = getErrMessage(__resultCode);
                    }
                } else if (__userType == "FOLL") {
                    List<GetTelebCustListResult> _result = new List<GetTelebCustListResult>();
                    _result = _webApiInfo.GetTelebCustList(
                                            new GetTelebCustListRt() {
                                                pCustId = __userId,
                                                pCustCName = __custName,
                                                pStatus = string.IsNullOrEmpty(__status) ? ' ' : __status[0],
                                                pLastUpdateFm = __fromDate,
                                                pLastUpdateTo = __toDate,
                                                bPageNum = __pageNumber,
                                                bPageSize = __pageSize,
                                                pAgentCodeIn = __agentCodeIn
                                            },
                                            ref __errMsg
                                        ).ToList();
                    _cust = _webApiInfo.GetCustomer_ByRowID(new RollsMary.Data.RequestModels.GetByRowIdRt() { RowID = _result.Select(s => s.RowId).FirstOrDefault() ?? 0 }, ref __errMsg);
                    if (_cust == null) {
                        _checkSuccess = false;
                        __resultCode = "5004";
                        __errMsg = getErrMessage(__resultCode);
                    }

                    if (_checkSuccess) {
                        int _rndInt;
                        string _actionCode = "";
                        string _encrptActionCode = "";
                        _rndInt = _rnd1.Next(100000, 999999);
                        _actionCode = _rndInt.ToString();
                        // Check Existed
                        SymCryptography _symCrpt = new SymCryptography(SymCryptography.ServiceProviderEnum.AES);
                        _symCrpt.Salt = Lang.wSalt;
                        _encrptActionCode = _symCrpt.Encrypt(_actionCode);

                        //Set value in mcustomer
                        _cust.wTelbShadowLoginPw = _encrptActionCode;

                        //check shadow account
                        if (_cust.wIsTelbet == 'Y' && string.IsNullOrEmpty(_cust.wTelbShadowLoginID)) {
                            _cust.wIsSetShadowPw = "Y";
                            //Create Shadow password.
                            _rndInt_shadowPw = _rnd1.Next(100000, 999999);
                            _shadowPw = _rndInt_shadowPw.ToString();
                            _encrptShadowPw = _symCrpt.Encrypt(_shadowPw);
                            _cust.wTelbShadowLoginPw = _encrptShadowPw;
                        }

                        _webApiInfo.SetCustomer(new SetCustomerRt() {
                            bActionType = 'U',
                            bNonceToken = "",
                            pCustomerData = new List<GetCustomer_ByRowID_WebApiResult>() { _cust }
                        }, ref __errCode, ref __errMsg);


                        //Send SMS to Customer
                        _webApiInfo.AddSMSRequestToApiLog("ResetShadowPw", _cust.RowID);
                        //__wcf.SendTelbSMS("ResetShadowPw", _cust.RowID, 0, "Y", "", -1);

                        __resultCode = "0001";
                        __errMsg = getErrMessage(__resultCode);
                    }
                }


            }
            //Return response
            if (__resultCode != "0001") {
                __responseXml = new XElement("result",
                                    new XElement("resultCode", __resultCode),
                                    new XElement("msg", __errMsg),
                                    new XElement("datetime", DateTime.UtcNow.AddHours(8).ToString("yyyy-MM-dd HH:mm:ss")));
            } else {
                __responseXml =
                    new XElement("result",
                                new XElement("resultCode", __resultCode),
                                new XElement("msg", __errMsg),
                                new XElement("dateTime", DateTime.UtcNow.AddHours(8).ToString("yyyy-MM-dd HH:mm:ss"))
                                );

            }
        }

        private void ResendPassword() {
            if (string.IsNullOrEmpty(__custId)) {
                __resultCode = "1000";
                __errMsg = "Invalid Input.";
            } else {
                List<GetTelebCustListByCustIDResult> _lst = _webApiInfo.GetTelebCustListByCustID(
                                                                new GetTelebCustListRt() {
                                                                    pCustId = __custId,
                                                                    pCustCName = __custName,
                                                                    pStatus = string.IsNullOrEmpty(__status) ? ' ' : __status[0],
                                                                    pLastUpdateFm = __fromDate,
                                                                    pLastUpdateTo = __toDate,
                                                                    bPageNum = __pageNumber,
                                                                    bPageSize = __pageSize,
                                                                    pAgentCodeIn = __agentCodeIn
                                                                },
                                                                ref __errMsg
                                                            ).ToList();

                if (_lst.Count == 0) {
                    __resultCode = "5004";
                    __errMsg = getErrMessage(__resultCode);
                } else if (_lst.Count > 1) {
                    __resultCode = "5009";
                    __errMsg = getErrMessage(__resultCode);
                } else if (_lst.Count == 1) {
                    __resultCode = "0001";
                    __errMsg = getErrMessage(__resultCode);
                    GetTelebCustListByCustIDResult _cust = _lst.FirstOrDefault();

                    SetTransferSMSRt _smsRt = new SetTransferSMSRt();
                    _smsRt.bActionType = 'I';
                    _smsRt.bMainCompNo = 33;
                    _smsRt.pRowID = _cust.RowId ?? 0;
                    _smsRt.pAgentCodeIn = _cust.wAgentCodeIn;
                    _smsRt.pCompNo = 33;
                    _smsRt.pCageCodeIn = "3300000001";
                    _smsRt.pLineGrp = "";
                    _smsRt.pUpdBy = 0;
                    _smsRt.pSMSType = SMSTemplateType.SMS_TELB_RESENDPW;

                    _smsInfo.SetTransferSMS(_smsRt, ref __errMsg);
                    if (__errMsg == "OK") {
                        __resultCode = "0001";
                    } else {
                        __resultCode = "999";
                    }
                    __errMsg = getErrMessage(__resultCode);
                }
            }

            //Return response
            if (__resultCode != "0001") {
                __responseXml = new XElement("result",
                                    new XElement("resultCode", __resultCode),
                                    new XElement("msg", __errMsg),
                                    new XElement("datetime", DateTime.UtcNow.AddHours(8).ToString("yyyy-MM-dd HH:mm:ss")));
            } else {
                __responseXml =
                    new XElement("result",
                                new XElement("resultCode", "0001"),
                                new XElement("msg", __errMsg),
                                new XElement("dateTime", DateTime.UtcNow.AddHours(8).ToString("yyyy-MM-dd HH:mm:ss"))
                                );

            }
        }

        private void EditCustPoint() {
            try {
                string _actionType = "";

                if (__tranNo != -1 && !string.IsNullOrEmpty(__agentCodeIn) && !string.IsNullOrEmpty(__custId) && !string.IsNullOrEmpty(_currCode) && __custPointAmt != 0) {
                    if (__custPointAmt > 0) {
                        _actionType = "FUND_IN";
                    } else if (__custPointAmt < 0) {
                        _actionType = "FUND_OUT";
                    }

                    _webApiInfo.Process_TelebetPointInOut(
                                                new TelebetPointInOutRt() {
                                                    pTranNo = __tranNo,
                                                    pActionType = _actionType,
                                                    pAgentCodeIn = __agentCodeIn,
                                                    pTelbCustomerID = __custId,
                                                    pCurrCode = _currCode,
                                                    pAmount = __custPointAmt,
                                                    pUpLvlCustomerRid = __upLvlCustomerRid
                                                },
                                                ref __resultCode,
                                                ref __errMsg
                        );

                } else {
                    __resultCode = "1000";
                    __errMsg = "Invalid Input.";
                }

                if (__resultCode != "0001") {
                    __responseXml = new XElement("result",
                                        new XElement("resultCode", __resultCode),
                                        new XElement("msg", __errMsg),
                                        new XElement("datetime", DateTime.UtcNow.AddHours(8).ToString("yyyy-MM-dd HH:mm:ss")));
                } else {
                    List<GetTelebCustListResult> _result = new List<GetTelebCustListResult>();

                    // Uplvl customer info.
                    if (__upLvlCustomerRid != 0 && !string.IsNullOrEmpty(__upLvlCustId)) {
                        List<GetTelebCustListResult> _upLvlCustList = _webApiInfo.GetTelebCustList(
                                                                    new GetTelebCustListRt() {
                                                                        pCustId = __upLvlCustId,
                                                                        pCustCName = "",
                                                                        pStatus = string.IsNullOrEmpty(__status) ? ' ' : __status[0],
                                                                        pLastUpdateFm = DateTime.MinValue,
                                                                        pLastUpdateTo = DateTime.MaxValue,
                                                                        bPageNum = 1,
                                                                        bPageSize = 1,
                                                                        pAgentCodeIn = __agentCodeIn
                                                                    },
                                                                    ref __errMsg
                                                                ).ToList();
                        if (_upLvlCustList.Any()) {
                            _result.Add(_upLvlCustList.FirstOrDefault());
                        }
                    }

                    // Target update customer info.
                    List<GetTelebCustListResult> _custList = _webApiInfo.GetTelebCustList(
                                                                new GetTelebCustListRt() {
                                                                    pCustId = __custId,
                                                                    pCustCName = __custName,
                                                                    pStatus = string.IsNullOrEmpty(__status) ? ' ' : __status[0],
                                                                    pLastUpdateFm = DateTime.MinValue,
                                                                    pLastUpdateTo = DateTime.MaxValue,
                                                                    bPageNum = 1,
                                                                    bPageSize = 1,
                                                                    pAgentCodeIn = __agentCodeIn
                                                                },
                                                                ref __errMsg
                                                            ).ToList();

                    if (_custList.Any()) {
                        _result.Add(_custList.FirstOrDefault());
                    }

                    __responseXml =
                        new XElement("result",
                                    new XElement("resultCode", __resultCode),
                                    new XElement("msg", "Success"),
                                    new XElement("memberDataList",
                                    from p in _result
                                    select new XElement("memberData",
                                            new XElement("agentLoginId", (string.IsNullOrEmpty(p.wAgentCode_Old)) ? p.wAgentCode : p.wAgentCode_Old),
                                            new XElement("agentCode", p.wAgentCode),
                                            new XElement("agentCodeIn", p.wAgentCodeIn),
                                            new XElement("custId", p.wTelbCustomerID),
                                            new XElement("customerIntRid", p.RowId),
                                            new XElement("custCName", p.wCustCName),
                                            new XElement("custEName", p.wCustEName),
                                            new XElement("custNickName", p.wNickName),
                                            new XElement("status", p.wStatus),
                                            new XElement("credit", (0).ToString("#,##0.####")),
                                            new XElement("telbCurrCode", p.wTelbCurrCode),
                                            new XElement("telbGameOpAmt", (p.wAmountGameOp ?? 0).ToString("#,##0.####")),
                                            new XElement("telbPointAmt", (p.wAmountPoint ?? 0).ToString("#,##0.####")),
                                            new XElement("telbWinLossAmt", (p.wAmountWinLoss ?? 0).ToString("#,##0.####")),
                                            new XElement("telbLiveWinLossAmt", (p.wAmountLiveWinLoss ?? 0).ToString("#,##0.####")),
                                            new XElement("availCredit", (p.wTotAmount ?? 0).ToString("#,##0.####")),
                                            new XElement("telbCustWallet", (p.wTelbCustWallet ?? 0).ToString("#,##0.####")),
                                            new XElement("telSms", _webApiInfo.ConvertTelNumberToSMSFormat(p.wTelbSMS)),
                                            new XElement("registerDate", p.wCreateDateTime != null ? ((DateTime)p.wCreateDateTime).ToString("yyyy-MM-dd HH:mm:ss") : ""),
                                            new XElement("lastUpdate", p.wUpdDt != null ? ((DateTime)p.wUpdDt).ToString("yyyy-MM-dd HH:mm:ss") : ""),
                                            new XElement("currentSessionId", p.wSessionID ?? -1),
                                            new XElement("currentRollTranId", p.wRollTranID ?? -1),
                                            new XElement("zoneCd", p.wZoneCd),
                                            new XElement("telbBPlayRatio", p.wTelbBPlayRatio),
                                            new XElement("telbCustomerNumID", p.wTelbCustomerNumID),
                                            new XElement("telbShadowLoginID", p.wTelbShadowLoginID),
                                            new XElement("telbWrittenLang", p.wTelbWrittenLang),
                                            new XElement("telbNotifyAgent", p.wTelbNotifyAgent ?? "NO_NEED"),
                                            new XElement("telbCashType", p.wTelbCreditType ?? ""),
                                            new XElement("isTelbPremiumAcc", p.wIsTelbPremiumAcc),
                                            new XElement("upLvlCustomerRid", p.wUpLvlCustomerRid ?? 0),
                                            new XElement("upLvlCustomerID", p.wUpLvlCustomerID ?? "")
                                            )
                                    ),
                                    new XElement("dateTime", DateTime.UtcNow.AddHours(8).ToString("yyyy-MM-dd HH:mm:ss.fff"))
                                    );

                }
            } catch (Exception ex) {
                __errCode = 999;
                __errMsg = ex.Message;
            }
        }

        private void EditCustWinLoss() {
            try {
                if (__tranNo != -1 && !string.IsNullOrEmpty(__agentCodeIn) && !string.IsNullOrEmpty(__custId) && !string.IsNullOrEmpty(_currCode) && __custWinLossAmt != 0) {

                    _webApiInfo.Process_TelebetWinLossInOut(
                                                new TelebetWinLossInOutRt {
                                                    pSessionID = null,
                                                    pTranNo = __tranNo,
                                                    pActionType = "AGENT_EDIT",
                                                    pAgentCodeIn = __agentCodeIn,
                                                    pTelbCustomerID = __custId,
                                                    pCurrCode = _currCode,
                                                    pAmount = __custWinLossAmt
                                                },
                                                ref __resultCode,
                                                ref __errMsg
                        );

                    //null, __tranNo, "AGENT_EDIT", __agentCodeIn, __custId, _currCode, __custWinLossAmt

                } else {
                    __resultCode = "1000";
                    __errMsg = "Invalid Input.";
                }

                if (__resultCode != "0001") {
                    __responseXml = new XElement("result",
                                        new XElement("resultCode", __resultCode),
                                        new XElement("msg", __errMsg),
                                        new XElement("datetime", DateTime.UtcNow.AddHours(8).ToString("yyyy-MM-dd HH:mm:ss")));
                } else {
                    List<GetTelebCustListResult> _result = _webApiInfo.GetTelebCustList(
                                                                new GetTelebCustListRt() {
                                                                    pCustId = __custId,
                                                                    pCustCName = __custName,
                                                                    pStatus = string.IsNullOrEmpty(__status) ? ' ' : __status[0],
                                                                    pLastUpdateFm = DateTime.MinValue,
                                                                    pLastUpdateTo = DateTime.MaxValue,
                                                                    bPageNum = 1,
                                                                    bPageSize = 1,
                                                                    pAgentCodeIn = __agentCodeIn
                                                                },
                                                                ref __errMsg
                                                            ).ToList();

                    __responseXml =
                        new XElement("result",
                                    new XElement("resultCode", __resultCode),
                                    new XElement("msg", "Success"),
                                    new XElement("memberDataList",
                                    from p in _result
                                    select new XElement("memberData",
                                            new XElement("agentLoginId", (string.IsNullOrEmpty(p.wAgentCode_Old)) ? p.wAgentCode : p.wAgentCode_Old),
                                            new XElement("agentCode", p.wAgentCode),
                                            new XElement("agentCodeIn", p.wAgentCodeIn),
                                            new XElement("custId", p.wTelbCustomerID),
                                            new XElement("customerIntRid", p.RowId),
                                            new XElement("custCName", p.wCustCName),
                                            new XElement("custEName", p.wCustEName),
                                            new XElement("custNickName", p.wNickName),
                                            new XElement("status", p.wStatus),
                                            new XElement("credit", (0).ToString("#,##0.####")),
                                            new XElement("telbCurrCode", p.wTelbCurrCode),
                                            new XElement("telbGameOpAmt", (p.wAmountGameOp ?? 0).ToString("#,##0.####")),
                                            new XElement("telbPointAmt", (p.wAmountPoint ?? 0).ToString("#,##0.####")),
                                            new XElement("telbWinLossAmt", (p.wAmountWinLoss ?? 0).ToString("#,##0.####")),
                                            new XElement("telbLiveWinLossAmt", (p.wAmountLiveWinLoss ?? 0).ToString("#,##0.####")),
                                            new XElement("availCredit", (p.wTotAmount ?? 0).ToString("#,##0.####")),
                                            new XElement("telbCustWallet", (p.wTelbCustWallet ?? 0).ToString("#,##0.####")),
                                            new XElement("telSms", _webApiInfo.ConvertTelNumberToSMSFormat(p.wTelbSMS)),
                                            new XElement("registerDate", p.wCreateDateTime != null ? ((DateTime)p.wCreateDateTime).ToString("yyyy-MM-dd HH:mm:ss") : ""),
                                            new XElement("lastUpdate", p.wUpdDt != null ? ((DateTime)p.wUpdDt).ToString("yyyy-MM-dd HH:mm:ss") : ""),
                                            new XElement("currentSessionId", p.wSessionID ?? -1),
                                            new XElement("currentRollTranId", p.wRollTranID ?? -1),
                                            new XElement("zoneCd", p.wZoneCd),
                                            new XElement("telbBPlayRatio", p.wTelbBPlayRatio),
                                            new XElement("telbCustomerNumID", p.wTelbCustomerNumID),
                                            new XElement("telbShadowLoginID", p.wTelbShadowLoginID),
                                            new XElement("telbWrittenLang", p.wTelbWrittenLang),
                                            new XElement("telbNotifyAgent", p.wTelbNotifyAgent ?? "NO_NEED"),
                                            new XElement("telbCashType", p.wTelbCreditType ?? ""),
                                            new XElement("isTelbPremiumAcc", p.wIsTelbPremiumAcc),
                                            new XElement("upLvlCustomerRid", p.wUpLvlCustomerRid ?? 0),
                                            new XElement("upLvlCustomerID", p.wUpLvlCustomerID ?? "")
                                            )
                                    ),
                                    new XElement("dateTime", DateTime.UtcNow.AddHours(8).ToString("yyyy-MM-dd HH:mm:ss.fff"))
                                    );

                }
            } catch (Exception ex) {
                __errCode = 999;
                __errMsg = ex.Message;
            }
        }

        private void EditCustLiveWinLoss() {
            try {
                if (__tranNo != -1 && !string.IsNullOrEmpty(__agentCodeIn) && !string.IsNullOrEmpty(__custId) && !string.IsNullOrEmpty(_currCode) && __custLiveWinLossAmt != 0) {
                    _webApiInfo.Process_TelebetLiveWinLossInOut(
                                                new TelebetLiveWinLossInOutRt {
                                                    pTranNo = __tranNo,
                                                    pActionType = "AGENT_EDIT",
                                                    pAgentCodeIn = __agentCodeIn,
                                                    pTelbCustomerID = __custId,
                                                    pCurrCode = _currCode,
                                                    pAmount = __custLiveWinLossAmt,
                                                    pRollingAmt = 0
                                                },
                                                ref __resultCode,
                                                ref __errMsg
                        );
                } else {
                    __resultCode = "1000";
                    __errMsg = "Invalid Input.";
                }

                if (__resultCode != "0001") {
                    __responseXml = new XElement("result",
                                        new XElement("resultCode", __resultCode),
                                        new XElement("msg", __errMsg),
                                        new XElement("datetime", DateTime.UtcNow.AddHours(8).ToString("yyyy-MM-dd HH:mm:ss")));
                } else {
                    List<GetTelebCustListResult> _result = _webApiInfo.GetTelebCustList(
                                                                new GetTelebCustListRt() {
                                                                    pCustId = __custId,
                                                                    pCustCName = __custName,
                                                                    pStatus = string.IsNullOrEmpty(__status) ? ' ' : __status[0],
                                                                    pLastUpdateFm = DateTime.MinValue,
                                                                    pLastUpdateTo = DateTime.MaxValue,
                                                                    bPageNum = 1,
                                                                    bPageSize = 1,
                                                                    pAgentCodeIn = __agentCodeIn
                                                                },
                                                                ref __errMsg
                                                            ).ToList();

                    __responseXml =
                        new XElement("result",
                                    new XElement("resultCode", __resultCode),
                                    new XElement("msg", "Success"),
                                    new XElement("memberDataList",
                                    from p in _result
                                    select new XElement("memberData",
                                            new XElement("agentLoginId", (string.IsNullOrEmpty(p.wAgentCode_Old)) ? p.wAgentCode : p.wAgentCode_Old),
                                            new XElement("agentCode", p.wAgentCode),
                                            new XElement("agentCodeIn", p.wAgentCodeIn),
                                            new XElement("custId", p.wTelbCustomerID),
                                            new XElement("customerIntRid", p.RowId),
                                            new XElement("custCName", p.wCustCName),
                                            new XElement("custEName", p.wCustEName),
                                            new XElement("custNickName", p.wNickName),
                                            new XElement("status", p.wStatus),
                                            new XElement("credit", (0).ToString("#,##0.####")),
                                            new XElement("telbCurrCode", p.wTelbCurrCode),
                                            new XElement("telbGameOpAmt", (p.wAmountGameOp ?? 0).ToString("#,##0.####")),
                                            new XElement("telbPointAmt", (p.wAmountPoint ?? 0).ToString("#,##0.####")),
                                            new XElement("telbWinLossAmt", (p.wAmountWinLoss ?? 0).ToString("#,##0.####")),
                                            new XElement("telbLiveWinLossAmt", (p.wAmountLiveWinLoss ?? 0).ToString("#,##0.####")),
                                            new XElement("availCredit", (p.wTotAmount ?? 0).ToString("#,##0.####")),
                                            new XElement("telbCustWallet", (p.wTelbCustWallet ?? 0).ToString("#,##0.####")),
                                            new XElement("telSms", _webApiInfo.ConvertTelNumberToSMSFormat(p.wTelbSMS)),
                                            new XElement("registerDate", p.wCreateDateTime != null ? ((DateTime)p.wCreateDateTime).ToString("yyyy-MM-dd HH:mm:ss") : ""),
                                            new XElement("lastUpdate", p.wUpdDt != null ? ((DateTime)p.wUpdDt).ToString("yyyy-MM-dd HH:mm:ss") : ""),
                                            new XElement("currentSessionId", p.wSessionID ?? -1),
                                            new XElement("currentRollTranId", p.wRollTranID ?? -1),
                                            new XElement("zoneCd", p.wZoneCd),
                                            new XElement("telbBPlayRatio", p.wTelbBPlayRatio),
                                            new XElement("telbCustomerNumID", p.wTelbCustomerNumID),
                                            new XElement("telbShadowLoginID", p.wTelbShadowLoginID),
                                            new XElement("telbWrittenLang", p.wTelbWrittenLang),
                                            new XElement("telbNotifyAgent", p.wTelbNotifyAgent ?? "NO_NEED"),
                                            new XElement("telbCashType", p.wTelbCreditType ?? ""),
                                            new XElement("isTelbPremiumAcc", p.wIsTelbPremiumAcc),
                                            new XElement("upLvlCustomerRid", p.wUpLvlCustomerRid ?? 0),
                                            new XElement("upLvlCustomerID", p.wUpLvlCustomerID ?? "")
                                            )
                                    ),
                                    new XElement("dateTime", DateTime.UtcNow.AddHours(8).ToString("yyyy-MM-dd HH:mm:ss.fff"))
                                    );

                }
            } catch (Exception ex) {
                __errCode = 999;
                __errMsg = ex.Message;
            }
        }

        private void GetReserveRollingLstById() {
            GetTelebetReserveRollingLstByIdResult _result = new GetTelebetReserveRollingLstByIdResult();
            try {
                if (string.IsNullOrEmpty(__custId)) {
                    __resultCode = "1000";
                    __errMsg = "Invalid Input.";
                } else {
                    _result = _webApiInfo.GetTelebetReserveRollingLstById(__custId, __platform, ref __errMsg).FirstOrDefault();

                    __resultCode = "0001";
                    __errMsg = getErrMessage(__resultCode);
                }

                //Return response
                if (__resultCode != "0001") {
                    __responseXml = new XElement("result",
                                        new XElement("resultCode", __resultCode),
                                        new XElement("msg", __errMsg),
                                        new XElement("datetime", DateTime.UtcNow.AddHours(8).ToString("yyyy-MM-dd HH:mm:ss"))
                                        );
                } else {
                    if (_result != null) {
                        __responseXml =
                        new XElement("result",
                                    new XElement("resultCode", __resultCode),
                                    new XElement("msg", __errMsg),
                                    new XElement("dateTime", DateTime.UtcNow.AddHours(8).ToString("yyyy-MM-dd HH:mm:ss")),
                                    new XElement("wType", _result.wType),
                                    new XElement("zoneCd",
                                                (_result.wCompNo == 36) ? "A" :
                                                (_result.wCompNo == 33) ? "B" :
                                                (_result.wCompNo == 30) ? "C" :
                                                (_result.wCompNo == 34) ? "D" :
                                                (_result.wCompNo == 51) ? "E" :
                                                (_result.wCompNo == 41) ? "G" :
                                                (_result.wCompNo == 39) ? "H" :
                                                (_result.wCompNo == 43) ? "I" :
                                                (_result.wCompNo == 52) ? "J" :
                                                ""),
                                    new XElement("reserveRollingRowId", _result.RowID),
                                    new XElement("wAgentCodeIn", _result.wAgentCodeIn),
                                    new XElement("wAgentCode", _result.wAgentCode),
                                    new XElement("wCustomerID", _result.wCustomerID),
                                    new XElement("telbCustomerNumID", _result.wTelbCustomerNumID),
                                    new XElement("wCustomerRid", _result.wCustomerRid),
                                    new XElement("wRolling", _result.wRolling),
                                    new XElement("wTelSMS", _result.wTelSMS),
                                    new XElement("wCurrCode", _result.wCurrCode),
                                    new XElement("rollingDatetime", _result.wActivationDt),
                                    new XElement("isVoiceCall", _result.wIsVoiceCall)
                                    );
                    } else {
                        __responseXml =
                        new XElement("result",
                                    new XElement("resultCode", __resultCode),
                                    new XElement("msg", __errMsg),
                                    new XElement("dateTime", DateTime.UtcNow.AddHours(8).ToString("yyyy-MM-dd HH:mm:ss"))
                                    );
                    }
                }
            } catch (Exception ex) {
                __errCode = 999;
                __errMsg = ex.Message;
            }
        }

        private void GetReserveRollingLst() {
            try {
                int _recCnt = 0;
                List<GetTelebetReserveRollingLstResult> _result = _webApiInfo.GetTelebetReserveRollingLst(__custId, __agentCodeIn, __platform, __pageNumber, __pageSize, ref __errMsg);

                __resultCode = "0001";
                __errMsg = getErrMessage(__resultCode);
                if (_result != null) {
                    if (_result.Count > 0)
                        _recCnt = _result.FirstOrDefault().wTotRec ?? 0;
                    //Return response
                    __responseXml =
                        new XElement("result",
                                    new XElement("resultCode", __resultCode),
                                    new XElement("count", _recCnt),
                                    new XElement("msg", __errMsg),
                                    new XElement("dateTime", DateTime.UtcNow.AddHours(8).ToString("yyyy-MM-dd HH:mm:ss")),
                                    new XElement("ReserveRollingLst",
                                            from p in _result
                                            select new XElement("ReserveRollingData",
                                                    new XElement("wType", p.wType),
                                                    new XElement("zoneCd",
                                                        (p.wCompNo == 36) ? "A" :
                                                        (p.wCompNo == 33) ? "B" :
                                                        (p.wCompNo == 30) ? "C" :
                                                        (p.wCompNo == 34) ? "D" :
                                                        (p.wCompNo == 51) ? "E" :
                                                        (p.wCompNo == 41) ? "G" :
                                                        (p.wCompNo == 39) ? "H" :
                                                        (p.wCompNo == 43) ? "I" :
                                                        (p.wCompNo == 52) ? "J" :
                                                        ""),
                                                    new XElement("reserveRollingRowId", p.RowID),
                                                    new XElement("wAgentCodeIn", p.wAgentCodeIn),
                                                    new XElement("wAgentCode", p.wAgentCode),
                                                    new XElement("wCustomerID", p.wCustomerID),
                                                    new XElement("telbCustomerNumID", p.wTelbCustomerNumID),
                                                    new XElement("wCustomerRid", p.wCustomerRid),
                                                    new XElement("wRolling", p.wRolling),
                                                    new XElement("wTelSMS", p.wTelSMS),
                                                    new XElement("wCurrCode", p.wCurrCode),
                                                    new XElement("rollingDatetime", p.wActivationDt),
                                                    new XElement("isVoiceCall", p.wIsVoiceCall)
                                                    )
                                         )

                                    );

                } else {
                    __responseXml =
                        new XElement("result",
                                    new XElement("resultCode", __resultCode),
                                    new XElement("msg", __errMsg),
                                    new XElement("dateTime", DateTime.UtcNow.AddHours(8).ToString("yyyy-MM-dd HH:mm:ss"))
                                    );
                }
            } catch (Exception ex) {
                __errCode = 999;
                __errMsg = ex.Message;
            }
        }

        private void GetCustListByCustID() {
            int _recCnt = 0;

            List<GetTelebCustListByCustIDResult> _result = _webApiInfo.GetTelebCustListByCustID(
                                                                new GetTelebCustListRt() {
                                                                    pCustId = __custId,
                                                                    pCustCName = __custName,
                                                                    pStatus = string.IsNullOrEmpty(__status) ? ' ' : __status[0],
                                                                    pLastUpdateFm = __fromDate,
                                                                    pLastUpdateTo = __toDate,
                                                                    pPlatform = __platform,
                                                                    bPageNum = __pageNumber,
                                                                    bPageSize = __pageSize,
                                                                    pAgentCodeIn = __agentCodeIn
                                                                },
                                                                ref __errMsg
                                                            ).ToList();

            if (__errCode != 0) {
                __responseXml = new XElement("result",
                                    new XElement("resultCode", __errCode),
                                    new XElement("msg", "Fail"),
                                    new XElement("count", _result.Count),
                                    new XElement("datetime", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME)));
            } else {
                if (_result.Count > 0)
                    _recCnt = _result.FirstOrDefault().wTotRec ?? 0;

                __responseXml =
                    new XElement("result",
                                new XElement("resultCode", "0001"),
                                new XElement("msg", "Success"),
                                new XElement("count", _recCnt),
                                new XElement("dateTime", DateTime.UtcNow.AddHours(8).ToString("yyyy-MM-dd HH:mm:ss")),
                                new XElement("memberDataList",
                                    from p in _result
                                    select new XElement("memberData",
                                            new XElement("agentLoginId", (string.IsNullOrEmpty(p.wAgentCode_Old)) ? p.wAgentCode : p.wAgentCode_Old),
                                            new XElement("agentCode", p.wAgentCode),
                                            new XElement("agentCodeIn", p.wAgentCodeIn),
                                            new XElement("custId", p.wTelbCustomerID),
                                            new XElement("customerIntRid", p.RowId),
                                            new XElement("custCName", p.wCustCName),
                                            new XElement("custEName", p.wCustEName),
                                            new XElement("custNickName", p.wNickName),
                                            new XElement("status", p.wStatus),
                                            new XElement("credit", (0).ToString("#,##0.####")),
                                            new XElement("telbCurrCode", p.wTelbCurrCode),
                                            new XElement("telbGameOpAmt", (p.wAmountGameOp ?? 0).ToString("#,##0.####")),
                                            new XElement("telbPointAmt", (p.wAmountPoint ?? 0).ToString("#,##0.####")),
                                            new XElement("telbWinLossAmt", (p.wAmountWinLoss ?? 0).ToString("#,##0.####")),
                                            new XElement("telbLiveWinLossAmt", (p.wAmountLiveWinLoss ?? 0).ToString("#,##0.####")),
                                            new XElement("availCredit", (p.wTotAmount ?? 0).ToString("#,##0.####")),
                                            new XElement("telbCustWallet", (p.wTelbCustWallet ?? 0).ToString("#,##0.####")),
                                            new XElement("telSms", _webApiInfo.ConvertTelNumberToSMSFormat(p.wTelbSMS)),
                                            new XElement("registerDate", p.wCreateDateTime != null ? ((DateTime)p.wCreateDateTime).ToString("yyyy-MM-dd HH:mm:ss") : ""),
                                            new XElement("lastUpdate", p.wUpdDt != null ? ((DateTime)p.wUpdDt).ToString("yyyy-MM-dd HH:mm:ss") : ""),
                                            new XElement("currentSessionId", p.wSessionID ?? -1),
                                            new XElement("currentRollTranId", p.wRollTranID ?? -1),
                                            new XElement("zoneCd", p.wZoneCd),
                                            new XElement("telbBPlayRatio", p.wTelbBPlayRatio),
                                            new XElement("telbCustomerNumID", p.wTelbCustomerNumID),
                                            new XElement("telbShadowLoginID", p.wTelbShadowLoginID),
                                            new XElement("telbWrittenLang", p.wTelbWrittenLang),
                                            new XElement("telbNotifyAgent", p.wTelbNotifyAgent ?? "NO_NEED"),
                                            new XElement("telbCashType", p.wTelbCreditType ?? ""),
                                            new XElement("isTelbPremiumAcc", p.wIsTelbPremiumAcc),
                                            new XElement("upLvlCustomerRid", p.wUpLvlCustomerRid ?? 0),
                                            new XElement("upLvlCustomerID", p.wUpLvlCustomerID ?? ""),
                                            new XElement("gameOperatorID", p.wGameOpUserId ?? ""),
                                            new XElement("custRemark", p.wRemark ?? "")
                                            )
                                    )

                                );

            }
        }

        private void GetAgentDetails() {
            try {
                GetAgentByAgentCode_WebApiResult _agent = new GetAgentByAgentCode_WebApiResult();
                if (string.IsNullOrEmpty(__agentLoginID)) {
                    __resultCode = "1000";
                    __errMsg = "Invalid Input.";
                } else {
                    _agent = _webApiInfo.GetAgentByAgentCode_WebApi(
                                            new GetAgentByAgentCodeRt {
                                                pLineGrp = "",
                                                pAgentCode = __agentLoginID,
                                                pAgentCodeIn = "",
                                                pCompNo = 0,
                                                pUserRid = 0,
                                                pIncludeTerminate = "",
                                                pLocation = "",
                                            },
                                            ref __errMsg
                                            ).FirstOrDefault();
                    if (_agent != null) {
                        __resultCode = "0001";
                        __errMsg = getErrMessage(__resultCode);
                    } else {
                        __resultCode = "5015";
                        __errMsg = getErrMessage(__resultCode);
                    }
                }
                //Return response
                if (__resultCode != "0001") {
                    __responseXml = new XElement("result",
                                        new XElement("resultCode", __resultCode),
                                        new XElement("msg", __errMsg),
                                        new XElement("datetime", DateTime.UtcNow.AddHours(8).ToString("yyyy-MM-dd HH:mm:ss")));
                } else {
                    __responseXml =
                        new XElement("result",
                                    new XElement("resultCode", __resultCode),
                                    new XElement("msg", __errMsg),
                                    new XElement("wAgentCodeIn", _agent.wAgentCodeIn),
                                    new XElement("wAgentCode", _agent.wAgentCode),
                                    new XElement("wAgentCode_Old", _agent.wAgentCode_Old),
                                    new XElement("wCName", _agent.wCName),
                                    new XElement("wEName", _agent.wEName),
                                    new XElement("nationality", _agent.wNationality),
                                    new XElement("dateTime", DateTime.UtcNow.AddHours(8).ToString("yyyy-MM-dd HH:mm:ss"))
                                    );

                }
            } catch (Exception ex) {
                __errCode = 999;
                __errMsg = ex.Message;
            }
        }

        private void GetTelebetFundTran() {
            try {
                int _recCnt = 0;
                decimal _totCustWinLossAmt = 0;
                decimal _totAgentWinLossAmt = 0;

                List<GetTelebetFundTranResult> _result = _webApiInfo.GetTelebetFundTran(
                                                                        new GetTelebetFundTranRt() {
                                                                            pAgentCodeIn = __agentCodeIn,
                                                                            pUpLvlCustomerRid = __upLvlCustomerRid,
                                                                            pTelbCustomerID = __custId,
                                                                            pFundType = __fundType,
                                                                            pFundActionType = __fundActionType,
                                                                            pFromDate = __fromDate,
                                                                            pToDate = __toDate,
                                                                            pPlatform = __platform,
                                                                            bPageNum = __pageNumber,
                                                                            bPageSize = __pageSize
                                                                        },
                                                                        ref __errMsg
                                                                    ).ToList();
                if (_result.Any()) {
                    _recCnt = _result.FirstOrDefault().RecCnt ?? 0;
                    _totCustWinLossAmt = _result.FirstOrDefault().wTotCustWinLossAmt ?? 0;
                    _totAgentWinLossAmt = _result.FirstOrDefault().wTotAgentWinLossAmt ?? 0;
                }

                __resultCode = "0001";

                //Return response
                if (__resultCode != "0001") {
                    __responseXml = new XElement("result",
                                        new XElement("resultCode", __resultCode),
                                        new XElement("msg", __errMsg),
                                        new XElement("datetime", DateTime.UtcNow.AddHours(8).ToString("yyyy-MM-dd HH:mm:ss")));
                } else {
                    __responseXml = new XElement("result",
                                        new XElement("resultCode", "0001"),
                                        new XElement("msg", "Success"),
                                        new XElement("count", _recCnt),
                                        new XElement("totCustWinLossAmt", _totCustWinLossAmt),
                                        new XElement("totAgentWinLossAmt", _totAgentWinLossAmt),
                                        new XElement("fundTranList",
                                        from p in _result
                                        select new XElement("fundTran",
                                                new XElement("wType", p.wType),
                                                new XElement("wActionType", p.wActionType),
                                                new XElement("wCurDateTime", p.wCurDateTime),
                                                new XElement("wAgentCodeIn", p.wAgentCodeIn),
                                                new XElement("wAgentCode", p.wAgentCode),
                                                new XElement("wAgentCName", p.wAgentCName),
                                                new XElement("wAgentEName", p.wAgentEName),
                                                new XElement("wCustomerRid", p.wCustomerRid),
                                                new XElement("wTelbCustomerID", p.wTelbCustomerID),
                                                new XElement("wCustCName", p.wCustCName),
                                                new XElement("wCustEName", p.wCustEName),
                                                new XElement("wCurrCode", p.wCurrCode),
                                                new XElement("wAmount", p.wAmount),
                                                new XElement("wTotSetAmt", p.wTotSetAmt),
                                                new XElement("wCompanyCode", p.wCompanyCode),
                                                new XElement("wSessionID", p.wSessionID ?? -1),
                                                new XElement("wTranNo", p.wTranNo ?? -1),
                                                new XElement("wRemark", p.wRemark),
                                                new XElement("wUpdDt", p.wUpdDt),
                                                new XElement("wTelbBPlayRatio", p.wTelbBPlayRatio),
                                                new XElement("wAgentWinLossAmt", p.wAgentWinLossAmt)
                                                )
                                        ),
                                        new XElement("dateTime", DateTime.UtcNow.AddHours(8).ToString("yyyy-MM-dd HH:mm:ss.fff"))
                                    );
                }
            } catch (Exception ex) {
                __errCode = 999;
                __errMsg = ex.Message;
            }
        }

        private void GetTelebetCustBal() {
            try {
                List<GetTelebetCustBalResult> _result = new List<GetTelebetCustBalResult>();
                if (!string.IsNullOrEmpty(__fundType)) {
                    _result = _webApiInfo.GetTelebetCustBal(
                                                new GetTelebetCustBalRt() {
                                                    pAgentCodeIn = __agentCodeIn,
                                                    pCustomerRid = __customerRid,
                                                    pType = __fundType,
                                                    pPlatform = __platform
                                                },
                                                ref __errMsg
                                            ).ToList();
                    __resultCode = "0001";
                } else {
                    __resultCode = "1000";
                    __errMsg = "Invalid Input.";
                }

                //Return response
                if (__resultCode != "0001") {
                    __responseXml = new XElement("result",
                                        new XElement("resultCode", __resultCode),
                                        new XElement("msg", __errMsg),
                                        new XElement("datetime", DateTime.UtcNow.AddHours(8).ToString("yyyy-MM-dd HH:mm:ss")));
                } else {
                    __responseXml = new XElement("result",
                                        new XElement("resultCode", "0001"),
                                        new XElement("msg", "Success"),
                                        new XElement("custBalanceList",
                                        from p in _result
                                        select new XElement("custBalance",
                                                new XElement("wType", p.wType),
                                                new XElement("wAgentCodeIn", p.wAgentCodeIn),
                                                new XElement("wCustomerRid", p.wCustomerRid),
                                                new XElement("wCurrCode", p.wCurrCode),
                                                new XElement("wAmount", p.wAmount),
                                                new XElement("wUpdDt", p.wUpdDt)
                                                )
                                        ),
                                        new XElement("dateTime", DateTime.UtcNow.AddHours(8).ToString("yyyy-MM-dd HH:mm:ss.fff"))
                                    );

                }
            } catch (Exception ex) {
                __errCode = 999;
                __errMsg = ex.Message;
            }
        }

        private void GetTelbCustWinLossTran() {
            try {
                int _recCnt = 0;
                //decimal _totCustWinLossAmt = 0;
                //decimal _totAgentWinLossAmt = 0;

                List<GetTelbCustWinLossTranResult> _result = _webApiInfo.GetTelbCustWinLossTran(
                                                                        new GetTelbCustWinLossTranRt() {
                                                                            pAgentCodeIn = __agentCodeIn,
                                                                            pUpLvlCustomerRid = __upLvlCustomerRid,
                                                                            pTelbCustomerID = __custId,
                                                                            pFundType = __fundType,
                                                                            pFundActionType = __fundActionType,
                                                                            pFromDate = __fromDate,
                                                                            pToDate = __toDate,
                                                                            pPlatform = __platform,
                                                                            bPageNum = __pageNumber,
                                                                            bPageSize = __pageSize
                                                                        },
                                                                        ref __errMsg
                                                                    ).ToList();
                if (_result.Any()) {
                    _recCnt = _result.FirstOrDefault().RecCnt ?? 0;
                    //_totCustWinLossAmt = _result.FirstOrDefault().wTotCustWinLossAmt ?? 0;
                    //_totAgentWinLossAmt = _result.FirstOrDefault().wTotAgentWinLossAmt ?? 0;
                }

                __resultCode = "0001";

                //Return response
                if (__resultCode != "0001") {
                    __responseXml = new XElement("result",
                                        new XElement("resultCode", __resultCode),
                                        new XElement("msg", __errMsg),
                                        new XElement("datetime", DateTime.UtcNow.AddHours(8).ToString("yyyy-MM-dd HH:mm:ss")));
                } else {
                    __responseXml = new XElement("result",
                                        new XElement("resultCode", "0001"),
                                        new XElement("msg", "Success"),
                                        new XElement("count", _recCnt),
                                        new XElement("custWinLossTranList",
                                        from p in _result
                                        select new XElement("custWinLossTran",
                                                new XElement("wCurDateTime", p.wCurDateTime),
                                                new XElement("wRollingAmt", p.wRollingAmt),
                                                new XElement("wWinLossAmt", p.wAmount),
                                                new XElement("wCurrCode", p.wCurrCode),
                                                new XElement("wTelbCustomerID", p.wTelbCustomerID),
                                                new XElement("wCustCName", p.wCustCName),
                                                new XElement("wCustEName", p.wCustEName)
                                                )
                                        ),
                                        new XElement("dateTime", DateTime.UtcNow.AddHours(8).ToString("yyyy-MM-dd HH:mm:ss.fff"))
                                    );
                }
            } catch (Exception ex) {
                __errCode = 999;
                __errMsg = ex.Message;
            }
        }

        private void GetCustLiveWinLossByCustRid() {
            if (__customerRid == 0) {
                __resultCode = "1000";
                __errMsg = "Invalid Input.";
            } else {
                List<GetCustomerWalletInfo_WebApiResult> _result = new List<GetCustomerWalletInfo_WebApiResult>();
                try {
                    _result = _webApiInfo.GetCustomerWalletInfo_WebApi(
                                           new GetCustomerWalletInfo_WebApiRt() {
                                               pAgentCodeIn = __agentCodeIn,
                                               pCustomerRid = __customerRid,
                                               pCurrCode = _currCode,
                                               pType = "LIVE_WIN_LOSS"
                                           },
                                           ref __errMsg
                                       ).ToList();
                    __resultCode = "0001";
                } catch (Exception ex) {
                    __errCode = 999;
                    __errMsg = ex.Message;
                }
                //Return response
                if (__resultCode != "0001") {
                    __responseXml = new XElement("result",
                                        new XElement("resultCode", __resultCode),
                                        new XElement("msg", __errMsg),
                                        new XElement("datetime", DateTime.UtcNow.AddHours(8).ToString("yyyy-MM-dd HH:mm:ss")));
                } else {
                    __responseXml = new XElement("result",
                                        new XElement("resultCode", "0001"),
                                        new XElement("msg", "Success"),
                                        new XElement("custLiveWinLossList",
                                        from p in _result
                                        select new XElement("custLiveWinLoss",
                                                new XElement("wCurrCode", p.wCurrCode),
                                                new XElement("wWinLossAmt", p.wAmount)
                                                )
                                        ),
                                        new XElement("dateTime", DateTime.UtcNow.AddHours(8).ToString("yyyy-MM-dd HH:mm:ss.fff"))
                                    );
                }
            }
        }
        #endregion

        #region For All 
        private void SendTelebetSMS() {
            if (string.IsNullOrEmpty(__smsType) || __customerRid == 0) {
                __resultCode = "1000";
                __errMsg = "Invalid Input.";
            } else {
                __resultCode = "0001";
                __errMsg = getErrMessage(__resultCode);

                GetCustomer_ByRowID_WebApiResult _cust = _webApiInfo.GetCustomer_ByRowID(new RollsMary.Data.RequestModels.GetByRowIdRt() { RowID = __customerRid }, ref __errMsg);

                SetTransferSMSRt _smsRt = new SetTransferSMSRt();
                _smsRt.bActionType = 'I';
                _smsRt.bMainCompNo = 33;
                _smsRt.pRowID = _cust.RowID;
                _smsRt.pAgentCodeIn = _cust.wAgentCodeIn;
                _smsRt.pCompNo = 33;
                _smsRt.pCageCodeIn = "3300000001";
                //_smsRt.pCageCName = LoginInfo.wLineGrpCompCName;
                //_smsRt.pCageEName = LoginInfo.wLineGrpCompEName;
                _smsRt.pLineGrp = "";
                _smsRt.pUpdBy = 0;

                if (__smsType == "CreateLogin") {
                    _smsRt.pSMSType = SMSTemplateType.SMS_TELB_NEWCUSTOMER;
                } else if (__smsType == "ResetPw") {
                    _smsRt.pSMSType = SMSTemplateType.SMS_TELB_RESETPW;
                } else if (__smsType == "ResetShadowPw") {
                    _smsRt.pSMSType = SMSTemplateType.SMS_TELB_RESET_SH_PW;
                } else if (__smsType == "Exit") {
                    _smsRt.pSMSType = SMSTemplateType.SMS_TELB_EXIT;
                }

                _smsInfo.SetTransferSMS(_smsRt, ref __errMsg);
                if (__errMsg == "OK") {
                    __resultCode = "0001";
                } else {
                    __resultCode = "999";
                }
                __errMsg = getErrMessage(__resultCode);
                //__wcf.HttpContextCurrentAppSet("gbFromRollexCompNo", 33);
                //__wcf.SendTelbSMS(__smsType, __customerRid, 0, "Y", "", -1);
            }

            //Return response
            if (__resultCode != "0001") {
                __responseXml = new XElement("result",
                                    new XElement("resultCode", __resultCode),
                                    new XElement("msg", __errMsg),
                                    new XElement("datetime", DateTime.UtcNow.AddHours(8).ToString("yyyy-MM-dd HH:mm:ss")));
            } else {
                __responseXml =
                    new XElement("result",
                                new XElement("resultCode", "0001"),
                                new XElement("msg", __errMsg),
                                new XElement("dateTime", DateTime.UtcNow.AddHours(8).ToString("yyyy-MM-dd HH:mm:ss"))
                                );

            }
        }

        private void UpdateTelebetDataForRetry() {
            string _res = string.Empty;

            if (string.IsNullOrEmpty(__buyChipType) || string.IsNullOrEmpty(__buyChipURL) || string.IsNullOrEmpty(__buyChipPostData) || __buyChipRequestRid == 0) {
                __resultCode = "1000";
                __errMsg = "Invalid Input.";
            } else {
                __resultCode = _webApiInfo.ProcessRetrySCM(__buyChipType, __buyChipURL, __buyChipPostData, __buyChipRequestRid);
                __errMsg = getErrMessage(__resultCode);
            }

            //Return response
            if (__resultCode != "0001") {
                __responseXml = new XElement("result",
                                    new XElement("resultCode", __resultCode),
                                    new XElement("msg", __errMsg),
                                    new XElement("datetime", DateTime.UtcNow.AddHours(8).ToString("yyyy-MM-dd HH:mm:ss")));
            } else {
                __responseXml = new XElement("result",
                                    new XElement("resultCode", "0001"),
                                    new XElement("msg", __errMsg),
                                    new XElement("dateTime", DateTime.UtcNow.AddHours(8).ToString("yyyy-MM-dd HH:mm:ss"))
                                    );
            }
        }

        private string TelBetAgentLogin(string pAgentLoginID, string pAgentLoginPW, string pLoginUserType) {
            string _rtnCode = "999";
            if (pLoginUserType == "CAGE") {
                //string _sysValue = StaticSysInfo.mSysTable.Where(q => q.wType == "SYS" && q.wItemCode == "SCM_AGENTSITE_LOGIN_GROUP").Select(s => s.wValue).FirstOrDefault() ?? "";
                //string[] _allowGrp = _sysValue.Split(',');

                List<GetMUser_WebApiResult> _lst = _webApiInfo.GetMUserByUsrId(
                                            new GetMUser_WebApiRt() {
                                                pRoleCd = "",
                                                pStatus = "ACTIVE",
                                                pLineGrp = ""
                                            },
                                            ref __errMsg
                                        );
                //GetMUser_WebApiResult _usr = _lst.Where(q => q.wUsrId.ToUpper() == pAgentLoginID && _allowGrp.Contains(q.wRoleCd)).FirstOrDefault();
                GetMUser_WebApiResult _usr = _lst.Where(q => q.wUsrId.ToUpper() == pAgentLoginID).FirstOrDefault();

                if (_usr == null) {
                    _rtnCode = "5004";  //User not found.
                } else {
                    //Check password.
                    Hash _hash = new Hash(Hash.ServiceProviderEnum.SHA1);
                    _hash.Salt = Lang.wSalt;
                    if (_usr.wPass.Equals(_hash.Encrypt(pAgentLoginPW))) {
                        _rtnCode = "0001";  //Success.
                    } else {
                        _rtnCode = "5003";  //Password mismatch.
                    }
                }

            } else if (pLoginUserType == "AGENT") {
                // Agent or Premium Account
                if (__agentLoginID.All(char.IsDigit) || __agentLoginID.Contains("-")) {
                    //Premium Account
                    var _cust = _webApiInfo.GetCustomerByTelbCustId_WebApi(
                                                        new GetCustomerByTelbCustId_WebApiRt() {
                                                            pCustId = __agentLoginID
                                                        },
                                                        ref __errMsg
                                                    ).FirstOrDefault();

                    if (_cust == null) {
                        _rtnCode = "5004";  //Agent not found.
                    } else if (_cust.wIsTelbPremiumAcc == 'N') {
                        _rtnCode = "1000";  //No permission to update
                    } else {
                        //Check password.
                        SymCryptography _symCrpt = new SymCryptography(SymCryptography.ServiceProviderEnum.AES);
                        _symCrpt.Salt = Lang.wSalt;
                        if (_cust.wTelbPw.Equals(_symCrpt.Encrypt(pAgentLoginPW))) {
                            _rtnCode = "0001";  //Success.
                        } else {
                            _rtnCode = "5003";  //Member / password mismatch.
                        }
                    }

                } else {
                    //Check Agent exist.
                    var _mAgent = _webApiInfo.GetMAgentByAgentCode(
                                                        new GetMAgentByAgentCodeRt() {
                                                            pAgentCode = __agentLoginID
                                                        },
                                                        ref __errMsg
                                                    ).FirstOrDefault();
                    if (_mAgent == null) {
                        _rtnCode = "5004";  //Agent not found.
                    } else {
                        //Check password.
                        SymCryptography _symCrpt = new SymCryptography(SymCryptography.ServiceProviderEnum.AES);
                        _symCrpt.Salt = Lang.wSaltAgentWebPassword;
                        if (_mAgent.wWebPassword.Equals(_symCrpt.Encrypt(pAgentLoginPW))) {
                            _rtnCode = "0001";  //Success.
                        } else {
                            _rtnCode = "5003";  //Member / password mismatch.
                        }
                    }

                }
            }

            return _rtnCode;
        }

        private void DecryptPwd() {
            try {
                SymCryptography _symCrpt = new SymCryptography(SymCryptography.ServiceProviderEnum.AES);
                _symCrpt.Salt = Lang.wSalt;

                //Hash _hash = new Hash(Hash.ServiceProviderEnum.SHA1);
                //_symCrpt.Salt = Lang.wSalt;
                __responseXml = new XElement("result",
                                    new XElement("resultCode", __resultCode),
                                    new XElement("msg", __errMsg),
                                    new XElement("password", _symCrpt.Decrypt(__password)),
                                        new XElement("datetime", DateTime.UtcNow.AddHours(8).ToString("yyyy-MM-dd HH:mm:ss")));

            } catch (Exception ex) {
                __errCode = 999;
                __errMsg = ex.Message;
            }
        }

        private string getErrMessage(string pErrCode) {
            string _msg = string.Empty;
            switch (pErrCode) {
                case "0001":
                    _msg = "Success";
                    break;
                case "1000":
                    _msg = "ERR_REQUIRED_ATTR_MISSING";
                    break;
                case "1001":
                    _msg = "ERR_INVALID_COMP_CD";
                    break;
                case "1002":
                    _msg = "ERR_INVALID_ZONE_CD";
                    break;
                case "1006":
                    _msg = "ERR_INVALID_USER_CODE";
                    break;
                case "1009":
                    _msg = "ERR_INVALID_FOLLOWER";
                    break;
                case "1038":
                    _msg = "Invalid value of Currency Code";
                    break;
                case "1039":
                    _msg = "Company not exist";
                    break;
                case "1067":
                    _msg = "Rolling Reservation Date is expired.";
                    break;
                case "1068":
                    _msg = "Rolling Reservation Date Exceed 2 days";
                    break;
                case "1070":
                    _msg = "Rolling Reservation ID not found";
                    break;
                case "2000":
                    _msg = "ERR_INVALID_BET_AMOUNT";
                    break;
                case "2003":
                    _msg = "ERR_INVALID_BET_RECORD";
                    break;
                case "2004":
                    _msg = "ERR_CREDIT_NOT_ENOUGH";
                    break;
                case "4003":
                    _msg = "Invalid Cash Amount";
                    break;
                case "4004":
                    _msg = "Credit not enough";
                    break;
                case "4007":
                    _msg = "ERR_ALREADY_BUY_CHIP";
                    break;
                case "4009":
                    _msg = "ERR_ALREADY_BUY_CHIP_ONCE";
                    break;
                case "5000":
                    _msg = "ERR_INVALID_LOGIN_INFO";
                    break;
                case "5001":
                    _msg = "ERR_INVALID_MEM_TYPE";
                    break;
                case "5002":
                    _msg = "ERR_INVALID_TOKEN";
                    break;
                case "5003":
                    _msg = "ERR_PASSWORD_MISMATCH";
                    break;
                case "5004":
                    _msg = "ERR_ACCOUNT_NOT_FOUND";
                    break;
                case "5005":
                    _msg = "ERR_ACCOUNT_NOT_ACTIVE";
                    break;
                case "5007":
                    _msg = "ERR_INVALID_MEMBER_INFO";
                    break;
                case "5009":
                    _msg = "Multi customer existing.";
                    break;
                case "5015":
                    _msg = "ERR_AGENT_NOT_FOUND";
                    break;
                case "5016":
                    _msg = "Password must be with minimum 6 characters";
                    break;
                case "5020":
                    _msg = "The old password is incorrect";
                    break;
                case "7001":
                    _msg = "ERR_INVALID_SESSION_ID";
                    break;
                case "7002":
                    _msg = "ERR_INVALID_ROLL_TRAN_ID";
                    break;
                case "7003":
                    _msg = "ERR_INVALID_ROLL_AMOUNT";
                    break;
                case "7004":
                    _msg = "ERR_MEMBER_EXIT_NOT_AVAILABLE";
                    break;
                case "7005":
                    _msg = "ERR_PREFUNDIN_MEMBER";
                    break;
                case "7006":
                    _msg = "ERR_MEMBER_ALREADY_EXIT";
                    break;
                case "7008":
                    _msg = "ERR_TIMEOUT_EXPIRED";
                    break;
                case "7013":
                    _msg = "Transaction has been done successfully already";
                    break;
                case "7032":
                    _msg = "Agent cannot decrease winloss when balance is equal or less than 0.";
                    break;
                case "7033":
                    _msg = "Agent cannot increase winloss when balance is equal or more than 0.";
                    break;
                case "7034":
                    _msg = "Invalid value edit customer winloss.";
                    break;
                case "7042":
                    _msg = "Rollex Register Telephone Fail.";
                    break;
                case "7043":
                    _msg = "You cannot make appointment for the member when he/she submitted Rolling request.";
                    break;
                case "7046":
                    _msg = "You have no appointment for modify or cancel.";
                    break;
                case "7047":
                    _msg = "Cannot add Rolling Reservation to this Member because there is one already.";
                    break;
                case "7057":
                    _msg = "Cannot update Rolling record because there is settle already.";
                    break;
                case "7060":
                    _msg = "Create Account Success but up level account credit not enough.";
                    break;
                case "7073":
                    _msg = "Invalid value of PlatformCd";
                    break;
                case "999":
                    _msg = "ERR_SYSTEM_FAILED";
                    break;


                default:
                    _msg = "ERR_UNHANDLE_ERR";
                    break;
            };
            return _msg;
        }
        #endregion

    }
}
