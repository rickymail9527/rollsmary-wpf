using AcsFabric.Data.Helper;
using Newtonsoft.Json;
using RollsMary.Share;
using RollsMary.Share.Helper;
using RollsMary.Share.Resources;
using RollsMary.WebAPI.SCM.DataContext;
using RollsMary.WebAPI.SCM.Models.RequestModels;
using RollsMary.WebAPI.SCM.Models.ResponseModels;
using System;
using System.Collections.Generic;
using System.Configuration;
using System.Linq;
using System.Text.RegularExpressions;
using System.Web.Http;
using System.Web.Http.Results;
using System.Xml.Linq;

namespace RollsMary.WebAPI.SCM.Controllers.V2 {
    public class SCMController : ApiController {
        public string __cs = ConfigurationManager.ConnectionStrings["RollsMaryConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["RollsMaryConnectionString"].ConnectionString;

        [ActionName("get_version")]
        [HttpGet, HttpPost]
        public string GetVersion() {
            return "V2";
        }

        [ActionName("telebet_cust_login")]
        [HttpPost]
        public JsonResult<TelebetCustLoginRp> TelebetCustLogin([FromBody] TelebetCustLoginRt pRt) {
            SCM_TelbCustLoginResult _result = new SCM_TelbCustLoginResult();
            TelebetCustLoginRp _rp = new TelebetCustLoginRp();
            string _encrptPassword = "";

            if (string.IsNullOrEmpty(pRt.pTelbCustomerID) || string.IsNullOrEmpty(pRt.pPassword)) {
                _rp.code = "1000";
                _rp.msg = "ERR_REQUIRED_ATTR_MISSING";
            } else {
                try {
                    using (SCMDataContext _dc = new SCMDataContext(__cs)) {
                        if ((pRt.pByPassLogin) != 'Y') {
                            SymCryptography _symCrpt = new SymCryptography(SymCryptography.ServiceProviderEnum.AES);
                            _symCrpt.Salt = Lang.wSalt;
                            _encrptPassword = _symCrpt.Encrypt(pRt.pPassword);
                        }
                        _result = _dc.SCM_TelbCustLogin(pRt.pTelbCustomerID, _encrptPassword, pRt.pByPassLogin).FirstOrDefault();

                        _rp.wData.wCustLoginInfoResult.wLoginType = _result.wLoginType;
                        _rp.wData.wCustLoginInfoResult.wAgentCode = _result.wAgentCode;
                        _rp.wData.wCustLoginInfoResult.wAgentCodeIn = _result.wAgentCodeIn;
                        _rp.wData.wCustLoginInfoResult.wTelbCustomerId = _result.wTelbCustomerId;
                        _rp.wData.wCustLoginInfoResult.wCustomerRid = _result.wCustomerRid ?? 0;
                        _rp.wData.wCustLoginInfoResult.wTelbCustomerNumId = _result.wTelbCustomerNumId;
                        _rp.wData.wCustLoginInfoResult.wTelbShadowLoginId = _result.wTelbShadowLoginId;
                        _rp.wData.wCustLoginInfoResult.wCustName = _result.wCustName;
                        _rp.wData.wCustLoginInfoResult.wCredit = _result.wCredit ?? 0;
                        _rp.wData.wCustLoginInfoResult.wAvailCredit = _result.wAvailCredit ?? 0;
                        _rp.wData.wCustLoginInfoResult.wTelbSms = _result.wTelbSms;
                        _rp.wData.wCustLoginInfoResult.wSessionID = _result.wSessionID ?? 0;
                        _rp.wData.wCustLoginInfoResult.wRollTranID = _result.wRollTranID ?? 0;
                        _rp.wData.wCustLoginInfoResult.wTelbCurrCode = _result.wTelbCurrCode;
                        _rp.wData.wCustLoginInfoResult.wIsFirstLogin = _result.wIsFirstLogin ?? 'Y';
                        _rp.wData.wCustLoginInfoResult.wUpLvlCustomerRid = _result.wUpLvlCustomerRid ?? 0;
                        _rp.wData.wCustLoginInfoResult.wUpLvlCustomerID = _result.wUpLvlCustomerID;

                        _rp.code = _result.wRtnCode;
                        _rp.msg = GetErrMessage(_result.wRtnCode);
                    }

                    return Json(_rp);
                } catch (Exception _ex) {
                    _rp.msg = _ex.Message;
                }
            }

            return Json(_rp);
        }

        [ActionName("new_TelebetRollingRequest")]
        [HttpPost]
        public JsonResult<NewTelebetRollingRequestRp> NewTelebetRollingRequest([FromBody] NewTelebetRollingRequestRt pRt) {
            int? __errCode = 0;
            string __errMsg = string.Empty;
            NewTelebetRollingRequestRp _rp = new NewTelebetRollingRequestRp();
            List<GetTelebetRollingRequestResult> _newTelebetRollingRequestLst = new List<GetTelebetRollingRequestResult>();

            _rp.code = "0001";

            if (string.IsNullOrEmpty(pRt.pCageCodeIn) || string.IsNullOrEmpty(pRt.pTranNo) || string.IsNullOrEmpty(pRt.pChipCode) || string.IsNullOrEmpty(pRt.pCurrCode)) {
                _rp.code = "1000";
                _rp.msg = "ERR_REQUIRED_ATTR_MISSING";
            } else {
                try {
                    using (SCMDataContext _dc = new SCMDataContext(__cs)) {

                        if (_rp.code == "0001") {
                            GetTelebetRollingRequestResult _newRequest = new GetTelebetRollingRequestResult();
                            _newRequest.RowID = -1;
                            _newRequest.wCompNo = pRt.pCompNo;
                            _newRequest.wCageCodeIn = pRt.pCageCodeIn;
                            _newRequest.wCurDateTime = DateTime.UtcNow.AddHours(8);
                            _newRequest.wTranNo = pRt.pTranNo;
                            _newRequest.wCustomerRid = pRt.pCustomerRid;
                            _newRequest.wRollTranRid = pRt.pRollTranRid;
                            _newRequest.wChipCode = pRt.pChipCode;
                            _newRequest.wCurrCode = pRt.pCurrCode;
                            _newRequest.wAmount = pRt.pAmount;
                            _newRequest.wStatus = 'O';
                            _newRequest.wTableDesc = pRt.pTableDesc;
                            _newRequest.wRequestUpdBy = pRt.pRequestUpdBy;
                            _newRequest.wUpdBy = pRt.pUpdBy;
                            _newRequest.wUpdDt = DateTime.UtcNow.AddHours(8);

                            _newTelebetRollingRequestLst.Add(_newRequest);

                            NewTelebetRollingRequest(new SetTelebetRollingRequestRt {
                                pTelebetRollingRequestData = _newTelebetRollingRequestLst
                            }, ref __errCode, ref __errMsg);

                            if (__errMsg == "OK") {
                                _rp.code = "0001";
                                _rp.msg = GetErrMessage("0001");
                            } else {
                                _rp.code = "999";
                                _rp.msg = __errMsg;
                            }

                        }

                    }

                    return Json(_rp);

                } catch (Exception _ex) {
                    _rp.msg = _ex.Message;
                }
            }

            return Json(_rp);

        }

        [ActionName("new_telebet_cust")]
        [HttpPost]
        public JsonResult<NewTelebetCustomerRp> NewTelebetCustomer([FromBody] NewTelebetCustomerRt pRt) {
            int? __errCode = 0;
            string __errMsg = string.Empty;
            long _customerRid = 0;
            NewTelebetCustomerRp _rp = new NewTelebetCustomerRp();
            List<GetCustomer_ByRowID_WebApiResult> _newCustLst = new List<GetCustomer_ByRowID_WebApiResult>();
            List<GetUsrSMSGroupSet_WebApiResult> _newSMSGroupSetLst = new List<GetUsrSMSGroupSet_WebApiResult>();
            List<GetUsrSMSTel_ByUser_WebApiResult> _newSMSTelByUserLst = new List<GetUsrSMSTel_ByUser_WebApiResult>();
            GetCustomer_ByRowID_WebApiResult _cust = new GetCustomer_ByRowID_WebApiResult();

            _rp.code = "0001";

            if (string.IsNullOrEmpty(pRt.pAgentCodeIn) || string.IsNullOrEmpty(pRt.pCustCName) || string.IsNullOrEmpty(pRt.pCustTelSms) || string.IsNullOrEmpty(pRt.pCurrCode) || string.IsNullOrEmpty(pRt.pSMSLangCd) || (pRt.pTelbBPlayRatio < 0 || pRt.pTelbBPlayRatio > 100)) {
                _rp.code = "1000";
                _rp.msg = "ERR_REQUIRED_ATTR_MISSING";
            } else {
                try {
                    using (SCMDataContext _dc = new SCMDataContext(__cs)) {
                        GetAgent_ByKeyResult _agent = _dc.GetAgent_ByKey(pRt.pAgentCodeIn).FirstOrDefault();

                        if (_agent == null) {
                            _rp.code = "5015";
                            _rp.msg = GetErrMessage("5015");
                        }

                        //if (pRt.pUpLvlCustomerRid != 0) {
                        //    // Check up level customer is not Premium account
                        //    GetCustomer_ByRowID_WebApiResult _upLvlCust = _dc.GetCustomer_ByRowID_WebApi(pRt.pUpLvlCustomerRid).FirstOrDefault();
                        //    if (_upLvlCust.wIsTelbPremiumAcc == 'N') {
                        //        _rp.code = "1000";
                        //        _rp.msg = GetErrMessage("1000");
                        //    }
                        //}

                        if (_rp.code == "0001") {
                            GetCustomer_ByRowID_WebApiResult _newCust = new GetCustomer_ByRowID_WebApiResult();
                            _newCust.RowID = -1;
                            _newCust.wCompNo = 33;
                            _newCust.wCageCodeIn = "3300000001";
                            _newCust.wAgentCodeIn = _agent.wAgentCodeIn;
                            //_newCust.wAgentCode_Old = _agent.wAgentCode_Old;
                            _newCust.wCustCName = pRt.pCustCName;
                            _newCust.wCustEName = pRt.pCustEName;
                            _newCust.wNickName = pRt.pCustNickName;
                            _newCust.wStatus = 'A';
                            _newCust.wIsTelbet = 'Y';
                            _newCust.wIsSetCustomerID = "Y";
                            _newCust.wIsSetPassword = "Y";
                            _newCust.wIsSetShadowPw = "Y";
                            _newCust.wTelbCreditType = pRt.pTelbCashType;
                            _newCust.wTelbSMS = pRt.pCustTelSms;
                            _newCust.wTelbCurrCode = pRt.pCurrCode ?? "CNY";
                            _newCust.wTelbWrittenLang = pRt.pSMSLangCd;
                            _newCust.wTelbCredit = 0;
                            _newCust.wUpdBy = 1000000000;
                            _newCust.wUpdDt = DateTime.UtcNow.AddHours(8);
                            _newCust.wTelbBPlayRatio = pRt.pTelbBPlayRatio;
                            _newCust.wTelbNotifyAgent = pRt.pTelbNotifyAgent;
                            _newCust.wIsSysTelbPw = 'Y';
                            _newCust.wRemark = pRt.pCustRemark;
                            _newCust.wIsTelbPremiumAcc = 'N';
                            _newCust.wUpLvlCustomerRid = pRt.pUpLvlCustomerRid;
                            _newCust.wTelbAcctVer = 2;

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
                            List<int?> _dialCodeLst = _dc.GetCountryCode().Select(q => q.wDialCode).ToList<int?>();
                            Regex _regex = new Regex(@"\+(" + string.Join("|", _dialCodeLst.ToArray()) + ")");

                            foreach (Match match in _regex.Matches(pRt.pCustTelSms)) {
                                _tempTel = pRt.pCustTelSms.Replace(match.Value, match.Value + "-");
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

                            _customerRid = NewTelebetCustomer(new SetCustomerRt {
                                pCustomerData = _newCustLst,
                                pUsrSMSGroupSetData = _newSMSGroupSetLst,
                                pUsrSMSTel_ByUserData = _newSMSTelByUserLst
                            }, ref __errCode, ref __errMsg);

                            if (__errMsg == "OK") {
                                _cust = _dc.GetCustomer_ByRowID_WebApi(_customerRid).FirstOrDefault();
                                if (_cust != null) {
                                    _rp.wData.wCustomerRid = _cust.RowID;
                                    _rp.wData.wTelbCustomerID = _cust.wTelbCustomerID;
                                    _rp.wData.wTelbCustomerNumID = _cust.wTelbCustomerNumID;

                                    _rp.code = "0001";
                                    _rp.msg = GetErrMessage("0001");
                                }
                                //Send SMS to Customer
                                AddSMSRequestToApiLog("CreateLogin", _customerRid);
                            } else {
                                _rp.code = "999";
                                _rp.msg = __errMsg;
                            }
                        }
                    }

                    return Json(_rp);
                } catch (Exception _ex) {
                    _rp.msg = _ex.Message;
                }
            }

            return Json(_rp);
        }

        [ActionName("update_telebet_cust")]
        [HttpPost]
        public JsonResult<UpdateTelebetCustomerRp> UpdateTelebetCustomer([FromBody] UpdateTelebetCustomerRt pRt) {
            UpdateTelebetCustomerRp _rp = new UpdateTelebetCustomerRp();
            GetCustomer_ByRowID_WebApiResult _cust = new GetCustomer_ByRowID_WebApiResult();
            List<GetCustomer_ByRowID_WebApiResult> _custLst = new List<GetCustomer_ByRowID_WebApiResult>();
            List<GetUsrSMSTel_ByUser_WebApiResult> _SMSTelByUserLst = new List<GetUsrSMSTel_ByUser_WebApiResult>();
            bool _checkSuccess = true;
            bool _telSMSHasUpdate = false;

            _rp.code = "0001";

            if (pRt.pCustomerRid == 0 || (pRt.pTelbBPlayRatio < 0 || pRt.pTelbBPlayRatio > 100)) {
                _rp.code = "1000";
                _rp.msg = "ERR_REQUIRED_ATTR_MISSING";
            } else {
                try {
                    XElement pXML = null;
                    long? _rtnRowId = -1;
                    int? _errCode = 0;
                    string _errMsg = string.Empty;

                    using (SCMDataContext _dc = new SCMDataContext(__cs)) {
                        _cust = _dc.GetCustomer_ByRowID_WebApi(pRt.pCustomerRid).FirstOrDefault();
                        if (_cust == null) {
                            _checkSuccess = false;
                            _rp.code = "5004";
                            _rp.msg = GetErrMessage("5004");
                        }

                        if (_checkSuccess) {
                            if (_cust.wTelbSMS != pRt.pCustTelSms) {
                                _telSMSHasUpdate = true;
                            }

                            _cust.wTelbSMS = string.IsNullOrEmpty(pRt.pCustTelSms) ? _cust.wTelbSMS : pRt.pCustTelSms;
                            _cust.wCustCName = string.IsNullOrEmpty(pRt.pCustCName) ? _cust.wCustCName : pRt.pCustCName;
                            _cust.wCustEName = string.IsNullOrEmpty(pRt.pCustEName) ? _cust.wCustEName : pRt.pCustEName;
                            _cust.wNickName = string.IsNullOrEmpty(pRt.pCustNickName) ? _cust.wNickName : pRt.pCustNickName;
                            _cust.wStatus = pRt.pStatus;
                            _cust.wTelbWrittenLang = string.IsNullOrEmpty(pRt.pSMSLangCd) ? _cust.wTelbWrittenLang : pRt.pSMSLangCd;
                            _cust.wTelbNotifyAgent = string.IsNullOrEmpty(pRt.pTelbNotifyAgent) ? _cust.wTelbNotifyAgent : pRt.pTelbNotifyAgent;
                            _cust.wTelbBPlayRatio = pRt.pTelbBPlayRatio;
                            _cust.wTelbCreditType = string.IsNullOrEmpty(pRt.pTelbCashType) ? _cust.wTelbCreditType : pRt.pTelbCashType; ;
                            _cust.wRemark = pRt.pCustRemark;
                            _cust.wIsTelbPremiumAcc = pRt.pIsTelbPremiumAcc;

                            _custLst.Add(_cust);

                            if (_telSMSHasUpdate) {
                                //update UsrSMSTel
                                List<GetUsrSMSTel_ByUser_WebApiResult> GetUsrSMSTel_ByUser_TelbResult = _dc.GetUsrSMSTel_ByUser_WebApi("", pRt.pCustomerRid).ToList();

                                GetUsrSMSTel_ByUser_WebApiResult _newSMSTelByUser = new GetUsrSMSTel_ByUser_WebApiResult();

                                string _tempTel = "";
                                string[] _telList = null;
                                List<int?> _dialCodeLst = _dc.GetCountryCode().Select(q => q.wDialCode).ToList<int?>();
                                Regex _regex = new Regex(@"\+(" + string.Join("|", _dialCodeLst.ToArray()) + ")");

                                foreach (Match match in _regex.Matches(pRt.pCustTelSms)) {
                                    _tempTel = pRt.pCustTelSms.Replace(match.Value, match.Value + "-");
                                    _tempTel = _tempTel.Replace("--", "-");
                                    _tempTel = _tempTel.Replace(" ", "");
                                    _tempTel = _tempTel.Replace("+", "");
                                    _telList = _tempTel.Split('-');
                                }
                                if (_telList.Count() == 2) {
                                    _newSMSTelByUser.RecordState = "I";
                                    _newSMSTelByUser.RowID = 0;
                                    _newSMSTelByUser.wCustomerRid = pRt.pCustomerRid;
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

                            string _pXMLStr = Transform.ToXML<GetCustomer_ByRowID_WebApiResult>(_custLst).InnerXml;
                            string _pXMLStr_UsrSMSTel_ByUser = Transform.ToXML<GetUsrSMSTel_ByUser_WebApiResult>(_SMSTelByUserLst, "DataSet", "UsrSMSTelRecord").InnerXml;

                            pXML = XElement.Parse(_pXMLStr);
                            pXML.Add(XElement.Parse(_pXMLStr_UsrSMSTel_ByUser));

                            _dc.SetCustomer(pXML, 'U', 33, "", 'Y', ref _rtnRowId, ref _errCode, ref _errMsg);

                            if (_errMsg != "") {
                                _rp.code = "999";
                                _rp.msg = _errMsg;
                            } else {
                                _rp.wData.wCustomerRid = _cust.RowID;
                                _rp.wData.wTelbCustomerID = _cust.wTelbCustomerID;
                                _rp.wData.wTelbCustomerNumID = _cust.wTelbCustomerNumID;

                                _rp.code = "0001";
                                _rp.msg = GetErrMessage("0001");
                            }
                        }
                    }

                    return Json(_rp);
                } catch (Exception _ex) {
                    _rp.msg = _ex.Message;
                }
            }

            return Json(_rp);
        }

        [ActionName("get_cust_summary")]
        [HttpPost]
        public JsonResult<GetCustSummaryRp> GetCustSummary([FromBody] GetCustSummaryRt pRt) {
            GetCustSummaryRp _rp = new GetCustSummaryRp();

            try {
                using (SCMDataContext _dc = new SCMDataContext(__cs)) {
                    _dc.CommandTimeout = 15;

                    List<SCM_GetCustSummaryResult> _lst = new List<SCM_GetCustSummaryResult>();
                    _lst = _dc.SCM_GetCustSummary(pRt.pSearchStr, pRt.pAgentCodeIn, pRt.pCustomerRid, pRt.pUpLvlCustomerRid, pRt.pStatus, pRt.pPageNumber, pRt.pPageSize).ToList();
                    foreach (var item in _lst) {
                        item.wTelbSMS = ConvertTelNumberToSMSFormat(item.wTelbSMS);
                    }

                    _rp.wData.wLst = _lst;

                    _rp.code = "0001";
                    _rp.msg = "Success";
                }

                return Json(_rp);
            } catch (Exception _ex) {
                _rp.msg = _ex.Message;
            }

            return Json(_rp);
        }

        [ActionName("cust_play_exit")]
        [HttpPost]
        public JsonResult<CustPlayExitRp> CustPlayExit([FromBody] CustPlayExitRt pRt) {
            CustPlayExitRp _rp = new CustPlayExitRp();
            long? _rtnRowId = -1;
            long? _rtnDtlRowId = -1;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            try {
                using (SCMDataContext _dc = new SCMDataContext(__cs)) {
                    _dc.CommandTimeout = 90;

                    //TelebetTranTranInfo
                    List<GetTelebetTranInfoResult> _lst = new List<GetTelebetTranInfoResult>();
                    GetTelebetTranInfoResult _tranInfo = new GetTelebetTranInfoResult();
                    _tranInfo.wSessionID = pRt.pDataList.Select(s => s.wSessionID).FirstOrDefault();
                    _tranInfo.wWinLossAmt = pRt.pDataList.Sum(s => s.wWinLoss);
                    _tranInfo.wSysStage = "208";
                    _tranInfo.wSysStatus = 'O';
                    _tranInfo.wAgentTotCustCurTableBal_HKD = pRt.wAgentTotCustCurTableBal_HKD;
                    _tranInfo.wAgentTotCustCurTableBal_CNY = pRt.wAgentTotCustCurTableBal_CNY;
                    _tranInfo.wAgentTotCustCurTableBal_PHP = pRt.wAgentTotCustCurTableBal_PHP;

                    _lst.Add(_tranInfo);

                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetTelebetTranInfoResult>(_lst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);

                    //TelebetTranCheckOut
                    XElement pXMLCheckOutData = null;
                    string _pXMLCheckOutDataStr = Transform.ToXML<SCM_GetTelebetTranCheckOutResult>(pRt.pDataList).InnerXml;
                    pXMLCheckOutData = XElement.Parse(_pXMLCheckOutDataStr);

                    _dc.SetProcessTelebetTran(pXML, pXMLCheckOutData, 'E', 1000000000, 10, "", ref _errCode, ref _errMsg, ref _rtnRowId, ref _rtnDtlRowId);

                    if (_errCode == 0) {
                        long _sessionID = pRt.pDataList.Select(s => s.wSessionID).FirstOrDefault();
                        _dc.SetQueProcsTelebetExit(10, "1000000001", "1", "", _sessionID, 1000000000, ref _errCode, ref _errMsg);

                        _dc.SetQueProcsEasyBetExchange(10, "1000000001", "1", "", _sessionID, 1000000000, ref _errCode, ref _errMsg);
                        //_dc.SetTelebetRolling(10, "1000000001", "1", "", pRt.pDataList.Select(s => s.wSessionID).FirstOrDefault(), 1000000000, ref _errCode, ref _errMsg);
                    }

                    SCM_GetTelebetTranLstResult _telebetTranLstResult = new SCM_GetTelebetTranLstResult();
                    List<SCM_GetTelebetTranLstResult> _telebetTranLstResultLst = _dc.SCM_GetTelebetTranLst(_tranInfo.wSessionID).ToList();
                    if (_telebetTranLstResultLst.Count > 0)
                        _telebetTranLstResult = _telebetTranLstResultLst.FirstOrDefault();

                    //_rp.wData.wLst = _lst;
                    if (_errCode == 0 || _errCode == 1012) {
                        _rp.code = "0001";
                        _rp.msg = "Success";
                    } else {
                        _rp.code = "999";
                        _rp.msg = _errMsg;
                    }
                    _rp.wData.wFxRate = _telebetTranLstResult.wFxRate;
                    _rp.wData.wFxRateDiv = _telebetTranLstResult.wFxRateDivide;
                }

                return Json(_rp);
            } catch (Exception _ex) {
                _rp.msg = _ex.Message;
            }

            return Json(_rp);
        }


        [ActionName("cust_fundout")]
        [HttpPost]
        public JsonResult<CustFundOutRp> CustFundOut([FromBody] CustFundOutRt pRt) {
            CustFundOutRp _rp = new CustFundOutRp();
            long? _rtnRowId = -1;
            long? _rtnDtlRowId = -1;
            int? _errCode = 0;
            string _errMsg = string.Empty;

            try {
                using (SCMDataContext _dc = new SCMDataContext(__cs)) {
                    _dc.CommandTimeout = 90;
                    SCM_GetTelebetTranLstResult _telebetTranLstResult = new SCM_GetTelebetTranLstResult();

                    if (pRt.pDataList.Any()) {
                        foreach (var item in pRt.pDataList) {
                            item.wAgentTotCustCurTableBal_HKD = pRt.wAgentTotCustCurTableBal_HKD;
                            item.wAgentTotCustCurTableBal_CNY = pRt.wAgentTotCustCurTableBal_CNY;
                            item.wAgentTotCustCurTableBal_PHP = pRt.wAgentTotCustCurTableBal_PHP;
                            item.wCustCurTableBal = pRt.wCustCurTableBal;
                        }
                    }

                    //TelebetTranTranInfo
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetCustFundOutDataModel>(pRt.pDataList).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);

                    _dc.SetProcessTelebetTran(pXML, null, 'O', 1000000000, 10, "", ref _errCode, ref _errMsg, ref _rtnRowId, ref _rtnDtlRowId);

                    long _sessionID = pRt.pDataList.Select(s => s.wSessionID).FirstOrDefault();
                    long _sRefRid = pRt.pDataList.Select(s => s.wRefRid).FirstOrDefault();

                    if (_errCode == 0) {
                        _dc.SetQueProcsEasyBetFundOut(10, "1000000001", "1", "", _sessionID, _sRefRid, 1000000000, ref _errCode, ref _errMsg);
                        //_dc.SetTelebetRolling(10, "1000000001", "1", "", pRt.pDataList.Select(s => s.wSessionID).FirstOrDefault(), 1000000000, ref _errCode, ref _errMsg);
                    }

                    if (pRt.pDataList.Count > 0) {
                        List<SCM_GetTelebetTranLstResult> _telebetTranLstResultLst = _dc.SCM_GetTelebetTranLst(pRt.pDataList.Select(s => s.wSessionID).FirstOrDefault()).ToList();
                        if (_telebetTranLstResultLst.Count > 0)
                            _telebetTranLstResult = _telebetTranLstResultLst.FirstOrDefault();
                    }
                    if (_errCode == 0) {
                        _rp.code = "0001";
                        _rp.msg = "Success";
                    } else if (_errCode == 1019) {
                        _rp.code = "7078";
                        _rp.msg = _errMsg;
                    } else if (_errCode == 1015 || _errCode == 1016) {
                        _rp.code = "7079";
                        _rp.msg = _errMsg;
                    } else {
                        _rp.code = "999";
                        _rp.msg = _errMsg;
                    }
                    _rp.wData.wFxRate = _telebetTranLstResult.wFxRate;
                    _rp.wData.wFxRateDiv = _telebetTranLstResult.wFxRateDivide;
                }

                return Json(_rp);
            } catch (Exception _ex) {
                _rp.msg = _ex.Message;
            }

            return Json(_rp);
        }

        [ActionName("sync_easybet_gameHist")]
        [HttpPost]
        public JsonResult<EasyBetGameHistRp> SetEasyBetGameHist([FromBody] EasyBetGameHistRt pRt) {
            EasyBetGameHistRp _rp = new EasyBetGameHistRp();
            int? _errCode = 0;
            string _errMsg = string.Empty;

            try {
                using (SCMDataContext _dc = new SCMDataContext(__cs)) {
                    _dc.CommandTimeout = 90;
                    SCM_GetTelebetTranLstResult _telebetTranLstResult = new SCM_GetTelebetTranLstResult();

                    //EasyBetGameHist
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetEasyBetGameHistDataModel>(pRt.pDataList).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);

                    _dc.SetEasyBetGameHist(pXML, "", ref _errCode, ref _errMsg);

                    if (_errCode == 0) {
                        _rp.code = "0001";
                        _rp.msg = "Success";
                    } else {
                        _rp.code = "999";
                        _rp.msg = _errMsg;
                    }
                }

                return Json(_rp);
            } catch (Exception _ex) {
                _rp.msg = _ex.Message;
            }

            return Json(_rp);
        }

        [ActionName("cust_daily_info")]
        [HttpPost]
        public JsonResult<CustDailyInfoRp> CustDailyInfo(string pData) {
            CustDailyInfoRt _rt = JsonConvert.DeserializeObject<CustDailyInfoRt>(pData);
            Dictionary<string, string> _dict = new Dictionary<string, string>();
            string _res = string.Empty;
            string _syncURL = string.Empty;

            CustDailyInfoRp _rp = new CustDailyInfoRp();
            string _errMsg = string.Empty;
            int? _errCode = 0;

            try {
                using (SCMDataContext _dc = new SCMDataContext(__cs)) {
                    _dc.CommandTimeout = 15;

                    _syncURL = _dc.GetSysTable().Where(w => w.wItemCode == "Telebet_API_URL").Select(s => s.wValue).FirstOrDefault();
                    _syncURL += "/api/V2/Rollex/GetMemberSessionListForSettleByDay";

                    _dict.Add("day", _rt.pDate.ToString("yyyy-MM-dd HH:mm:ss"));

                    _res = Utils.PostDataToREST_SCMV2(_syncURL, Utils.CreateFormattedPostRequest(_dict));
                    if (!_res.StartsWith("[Err]")) {
                        CustDailyInfoRp _resObj = JsonConvert.DeserializeObject<CustDailyInfoRp>(_res);
                        if (_resObj != null) {
                            //TelebetTranCheckOut
                            XElement pXML = null;
                            string _pXMLStr = Transform.ToXML<SCM_GetTelebetTranInfo_EasyBetResult>(_resObj.wLst).InnerXml;
                            pXML = XElement.Parse(_pXMLStr);

                            _dc.SetTelebetTranInfo_EasyBet(pXML, _rt.pDate, "", 'I', 10, "", ref _errCode, ref _errMsg);

                        }
                    } else {
                        if (!_res.Contains("Bad Request.")) {
                            //AddRetrySCMRequestToApiLog("FUNDIN_V2", _syncURL, Utils.CreateFormattedPostRequest(_dict), pTelebetTranDtlRid);
                        }
                    }

                    if (_errCode == 0) {
                        _rp.code = "0001";
                        _rp.msg = "Success";
                    } else {
                        _rp.code = "999";
                        _rp.msg = _errMsg;
                    }
                }

            } catch (Exception _ex) {
                _rp.msg = _ex.Message;
            }

            return Json(_rp);
        }


        /// <summary>
        /// OP#15556  [SCM] 入場記錄加入資料
        /// </summary>
        [ActionName("get_telebet_tran_info")]
        [HttpPost]
        public JsonResult<GetTelebetTranInfoRp> GetTelebetTranInfo([FromBody] GetTelebetTranInfoRt pRt) {
            GetTelebetTranInfoRp _rp = new GetTelebetTranInfoRp();

            try {
                using (SCMDataContext _dc = new SCMDataContext(__cs)) {
                    _dc.CommandTimeout = 15;

                    List<SCM_GetTelebetTranInfoResult> _lst = new List<SCM_GetTelebetTranInfoResult>();
                    _lst = _dc.SCM_GetTelebetTranInfo(pRt.pSessionID, pRt.pVersion).ToList();

                    SCM_GetTelebetTranInfoResult _main = _lst.Where(s => s.wType == "MAIN").FirstOrDefault();
                    List<SCM_GetTelebetTranInfoResult> _refNoList = _lst.Where(s => s.wType == "DTL").ToList();
                    if (_main != null) {
                        _rp.wData.wRatio = _main.wRatio ?? 0;
                        _rp.wData.wRealCapital = _main.wRealCapital ?? 0;
                        _rp.wData.wRefNoLst = new List<GetTelebetTranInfo_RefNo_Model>();
                        foreach (var item in _refNoList) {
                            _rp.wData.wRefNoLst.Add(new GetTelebetTranInfo_RefNo_Model() { wRefNo = item.wRefNo });
                        }

                        _rp.code = "0001";
                        _rp.msg = "Success";

                    } else {
                        _rp.code = "1000";
                        _rp.msg = string.Format(" SessionID Not exist pSessionID:{0},Version:{1}", pRt.pSessionID, pRt.pVersion);

                    }


                }

                return Json(_rp);
            } catch (Exception _ex) {
                _rp.msg = _ex.Message;
            }

            return Json(_rp);
        }

        private long NewTelebetRollingRequest(SetTelebetRollingRequestRt pRt, ref int? pErrCode, ref string pMsg) {
            long? _rtnRowId = -1;
            try {
                using (SCMDataContext _dc = new SCMDataContext(__cs)) {
                    _dc.CommandTimeout = 15;
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetTelebetRollingRequestResult>(pRt.pTelebetRollingRequestData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);

                    _dc.SetTelebetRollingRequest(pXML, 'I', 0, "", 'Y', 1000000000, ref pErrCode, ref pMsg, ref _rtnRowId);

                    if (pErrCode == null || pErrCode == 0) {
                        if (string.IsNullOrEmpty(pMsg)) {
                            pMsg = "OK";
                        } else if (pMsg.ToUpper() == "OK") {
                            pMsg = "OK";
                        }
                    }
                }
                return _rtnRowId ?? -1;

            } catch (Exception _ex) {
                pMsg = _ex.Message;
                //AcsUtils.WriteEvtLog("NewTelebetCustomer", _ex);
                throw new Exception(_ex.Message);
            }

        }

        private long NewTelebetCustomer(SetCustomerRt pRt, ref int? pErrCode, ref string pMsg) {
            long? _rtnRowId = -1;
            try {
                using (SCMDataContext _dc = new SCMDataContext(__cs)) {
                    _dc.CommandTimeout = 15;
                    XElement pXML = null;
                    //wTelbCustomer 電投客人
                    foreach (var row in pRt.pCustomerData) {
                        SymCryptography _symCrpt = new SymCryptography(SymCryptography.ServiceProviderEnum.AES);
                        _symCrpt.Salt = Lang.wSalt;
                        Random _rnd1 = new Random(Environment.TickCount + System.Diagnostics.Process.GetCurrentProcess().Id);
                        if (row.wIsSetPassword == "Y") {
                            //byte[] _rndByte = new byte[4];
                            int _rndInt;
                            int _genCount = 0;
                            string _actionCode = "";
                            string _encrptActionCode = "";
                            _rndInt = _rnd1.Next(100000, 999999);
                            _actionCode = _rndInt.ToString();
                            _genCount = _genCount + 1;
                            // Check Existed
                            _encrptActionCode = _symCrpt.Encrypt(_actionCode);
                            row.wTelbPw = _encrptActionCode;

                        }
                        if (row.wIsSetShadowPw == "Y") {
                            string _shadowPw = _rnd1.Next(100000, 999999).ToString();
                            row.wTelbShadowLoginPw = _symCrpt.Encrypt(_shadowPw);
                        }
                        GetSysTable_ByItemCodeResult _sendSmsResult = _dc.GetSysTable_ByItemCode("IS_ENABLE_SMS_AGENT_WEBPW").FirstOrDefault();
                        string _sendSMSRight = _sendSmsResult != null ? _sendSmsResult.wValue : "";
                    }
                    string _pXMLStr = Transform.ToXML<GetCustomer_ByRowID_WebApiResult>(pRt.pCustomerData).InnerXml;
                    string _pXMLStr_UsrSMSGroupSet_Telb = Transform.ToXML<GetUsrSMSGroupSet_WebApiResult>(pRt.pUsrSMSGroupSetData, "DataSet", "UsrSMSGroupSetRecord").InnerXml;
                    string _pXMLStr_UsrSMSTel_ByUser = Transform.ToXML<GetUsrSMSTel_ByUser_WebApiResult>(pRt.pUsrSMSTel_ByUserData, "DataSet", "UsrSMSTelRecord").InnerXml;

                    pXML = XElement.Parse(_pXMLStr);
                    pXML.Add(XElement.Parse(_pXMLStr_UsrSMSGroupSet_Telb));
                    pXML.Add(XElement.Parse(_pXMLStr_UsrSMSTel_ByUser));

                    _dc.SetCustomer(pXML, 'I', 33, "", 'Y', ref _rtnRowId, ref pErrCode, ref pMsg);

                    if (pErrCode == null || pErrCode == 0) {
                        if (string.IsNullOrEmpty(pMsg)) {
                            pMsg = "OK";
                        } else if (pMsg.ToUpper() == "OK") {
                            pMsg = "OK";
                        }
                    }
                }
                return _rtnRowId ?? -1;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                //AcsUtils.WriteEvtLog("NewTelebetCustomer", _ex);
                throw new Exception(_ex.Message);
            }
        }

        private long UpdateTelebtCustomer(SetCustomerRt pRt, ref int? pErrCode, ref string pMsg) {
            long? _rtnRowId = -1;
            try {
                return _rtnRowId ?? -1;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                //AcsUtils.WriteEvtLog("NewTelebetCustomer", _ex);
                throw new Exception(_ex.Message);
            }
        }

        [ActionName("sync_easybet_gameInfo")]
        [HttpPost]
        public JsonResult<EasyBetGameInfoRp> SetEasyBetGameInfo([FromBody] EasyBetGameInfoRt pRt) {
            EasyBetGameInfoRp _rp = new EasyBetGameInfoRp();
            int? _errCode = 0;
            string _errMsg = string.Empty;

            try {
                using (SCMDataContext _dc = new SCMDataContext(__cs)) {
                    _dc.CommandTimeout = 90;

                    //EasyBetGameInfo
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetEasyBetGameInfoDataModel>(pRt.pDataList).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);

                    _dc.SetEasyBetGameInfo(pXML, "", ref _errCode, ref _errMsg);

                    if (_errCode == 0) {
                        _rp.code = "0001";
                        _rp.msg = "Success";
                    } else {
                        _rp.code = "999";
                        _rp.msg = _errMsg;
                    }
                }

                return Json(_rp);
            } catch (Exception _ex) {
                _rp.msg = _ex.Message;
            }

            return Json(_rp);
        }

        private void AddSMSRequestToApiLog(string pSMSType, long pCustomerRid) {
            try {
                using (SCMDataContext _dc = new SCMDataContext(__cs)) {
                    string _smsProviderUrl = _dc.SCM_GetSysTable_ByItemCode("SMS_TELB_PROVIDER_URL").Select(s => s.wValue).FirstOrDefault() ?? string.Empty;
                    Dictionary<string, string> _dictInt = new Dictionary<string, string>();

                    // Internal SMS
                    _dictInt.Add("systemId", "ACSRollex");
                    _dictInt.Add("licenseKey", "4f59dbc7-f478-46a7-8090-cecd80532b0a");
                    _dictInt.Add("apiName", "SendTelebetSMS");
                    _dictInt.Add("smsType", pSMSType);
                    _dictInt.Add("customerRid", pCustomerRid.ToString());

                    string _populatedEndPoint = Utils.CreateFormattedPostRequest(_dictInt);
                    WriteApiLog(33, "sms_TelbRequest", _smsProviderUrl, _populatedEndPoint, "O", "Rollex", String.Empty, pCustomerRid, "O", DateTime.UtcNow.AddHours(8), "");
                }
            } catch (Exception _ex) {

                throw new Exception(_ex.Message);
            }

        }

        [ActionName("telebet_agent_assign_point")]
        [HttpPost]
        public JsonResult<TelebetAgentWalletAssignPointRequestRp> TelebetAgentWalletAssignPointRequest([FromBody] TelebetAgentWalletAssignPointRequestRt pRt) {
            int? __errCode = 0;
            string __errMsg = string.Empty;
            TelebetAgentWalletAssignPointRequestRp _rp = new TelebetAgentWalletAssignPointRequestRp();
            try {
                using (SCMDataContext _dc = new SCMDataContext(__cs)) {
                    _dc.CommandTimeout = 15;

                    //加上 OP#20113 好E投錢包SMS  -> 電投戶口錢包 2018-07-09
                    //這個是API Call,  操作成功后要寫到Queue發送"電投戶口錢包SMS"->錢包至電投戶口
                    SetTelebetAgentAssignPointResult _lst = new SetTelebetAgentAssignPointResult();
                    _lst = _dc.SetTelebetAgentAssignPoint(pRt.pSessionID, pRt.pAgentCodeIn, pRt.pCustomerRid, pRt.pCurrCode, pRt.pRatio, pRt.pAmount, pRt.pFundInRid, pRt.pCustCurTableBal, pRt.pAgentTotCustCurTableBal_HKD, pRt.pAgentTotCustCurTableBal_CNY, pRt.pAgentTotCustCurTableBal_PHP, ref __errCode, ref __errMsg).FirstOrDefault();

                    if (_lst != null) {
                        _rp.wData.wZoneCD = _lst.wZoneCD;
                        _rp.wData.wChipCode = _lst.wChipCode;
                        _rp.wData.wTelebetTranDtlRowID = _lst.wTelebetTranDtlRowID.GetValueOrDefault();
                        _rp.wData.wAmount_C = _lst.wAmount_C.GetValueOrDefault();
                        _rp.wData.wAmount_S = _lst.wAmount_S.GetValueOrDefault();
                        _rp.wData.wAmount_I = _lst.wAmount_I.GetValueOrDefault();
                        _rp.wData.wAmount_CI = _lst.wAmount_CI.GetValueOrDefault();
                        _rp.wData.wAmount_MI = _lst.wAmount_MI.GetValueOrDefault();
                    }
                    if (__errCode == 0) {
                        _rp.code = "0001";
                        _rp.msg = "Success";
                    } else {
                        _rp.code = __errCode.ToString();
                        _rp.msg = __errMsg;
                    }

                    // API Log
                    Dictionary<string, string> _dictInt = new Dictionary<string, string>();
                    _dictInt.Add("pSessionID", pRt.pSessionID.ToString());
                    _dictInt.Add("pAgentCodeIn", pRt.pAgentCodeIn);
                    _dictInt.Add("pCustomerRid", pRt.pCustomerRid.ToString());
                    _dictInt.Add("pCurrCode", pRt.pCurrCode);
                    _dictInt.Add("pRatio", pRt.pRatio.ToString());
                    _dictInt.Add("pAmount", pRt.pAmount.ToString());
                    _dictInt.Add("pFundInRid", pRt.pFundInRid.ToString());

                    string _paramIn = Utils.CreateFormattedPostRequest(_dictInt);
                    WriteApiLog(33, "telebet_agent_assign_point", "", _paramIn, "O", "Rollex", String.Empty, pRt.pFundInRid, "C", DateTime.UtcNow.AddHours(8), "");
                }

                return Json(_rp);
            } catch (Exception _ex) {
                _rp.msg = _ex.Message;
            }

            return Json(_rp);
        }

        /// <summary>
        /// OP#17393  [好e投] 會員管理網, 需要有一個API 比SCM 拎每個AGENT 的錢包金額, 分貨幣
        /// </summary>
        [ActionName("telebet_agent_walletBal")]
        [HttpPost]
        public JsonResult<GetTelebet_Agent_WalletBalRp> GetTelebet_Agent_WalletBal([FromBody] GetTelebet_Agent_WalletBalRt pRt) {
            GetTelebet_Agent_WalletBalRp _rp = new GetTelebet_Agent_WalletBalRp();

            try {
                using (SCMDataContext _dc = new SCMDataContext(__cs)) {
                    _dc.CommandTimeout = 15;

                    List<SCM_GetTelebet_Agent_WalletBalResult> _lst = new List<SCM_GetTelebet_Agent_WalletBalResult>();
                    _lst = _dc.SCM_GetTelebet_Agent_WalletBal(pRt.pAgentCodeIn).ToList();

                    if (_lst.Any()) {
                        _lst.ForEach(s => _rp.wData.wStoreCashChipList.Add(s.CastWithPropertyNames<GetTelebet_Agent_WalletBal_CashChipList_Model>()));
                    }
                    _rp.code = "0001";
                    _rp.msg = "Success";

                }

                return Json(_rp);
            } catch (Exception _ex) {
                _rp.msg = _ex.Message;
            }

            return Json(_rp);
        }

        [ActionName("telebet_premium_assign_point")]
        [HttpPost]
        public JsonResult<TelebetPremiumAssignPointRequestRp> TelebetPremiumAssignPointRequest([FromBody] TelebetPremiumAssignPointRequestRt pRt) {
            int? __errCode = 0;
            string __errMsg = string.Empty;
            TelebetPremiumAssignPointRequestRp _rp = new TelebetPremiumAssignPointRequestRp();
            TelebetPremiumAssignPointRequestDataModel _data = new TelebetPremiumAssignPointRequestDataModel();

            try {
                using (SCMDataContext _dc = new SCMDataContext(__cs)) {
                    _dc.CommandTimeout = 90;

                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<TelebetPremiumAssignPointDataModel>(pRt.pDataList).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);

                    SetTelebetPremiumAccAssignPointResult _lst = new SetTelebetPremiumAccAssignPointResult();
                    _lst = _dc.SetTelebetPremiumAccAssignPoint(pRt.wFmSessionID, pRt.wFmAgentCodeIn, pRt.wFmCustomerRid, pRt.wCurrCode, pRt.wRatio, pRt.wAmount, pRt.wToSessionID, pRt.wToCustomerRid,
                        pRt.wAmount_C, pRt.wAmount_S, pRt.wAmount_I, pRt.wAmount_CI, pRt.wAmount_MI, pRt.wAgentTotCustCurTableBal_HKD, pRt.wAgentTotCustCurTableBal_CNY, pRt.wAgentTotCustCurTableBal_PHP,
                        pRt.wFundInRid, pRt.wFmCustCurTableBal, pXML, ref __errCode, ref __errMsg).FirstOrDefault();


                    if (_lst != null) {
                        _rp.wData.wZoneCD = _lst.wZoneCD;
                        _rp.wData.wChipCode = _lst.wChipCode;
                        _rp.wData.wTelebetTranDtlRowID = _lst.wTelebetTranDtlRowID.GetValueOrDefault();
                        _rp.wData.wAmount_C = _lst.wAmount_C.GetValueOrDefault();
                        _rp.wData.wAmount_S = _lst.wAmount_S.GetValueOrDefault();
                        _rp.wData.wAmount_I = _lst.wAmount_I.GetValueOrDefault();
                        _rp.wData.wAmount_CI = _lst.wAmount_CI.GetValueOrDefault();
                        _rp.wData.wAmount_MI = _lst.wAmount_MI.GetValueOrDefault();
                    }

                    if (__errCode == 0) {
                        _rp.code = "0001";
                        _rp.msg = "Success";
                    } else {
                        _rp.code = __errCode.ToString();
                        _rp.msg = __errMsg;
                    }

                    // API Log
                    Dictionary<string, string> _dictInt = new Dictionary<string, string>();
                    _dictInt.Add("pFmSessionID", pRt.wFmSessionID.ToString());
                    _dictInt.Add("pFmAgentCodeIn", pRt.wFmAgentCodeIn);
                    _dictInt.Add("pFmCustomerRid", pRt.wFmCustomerRid.ToString());
                    _dictInt.Add("pCurrCode", pRt.wCurrCode);
                    _dictInt.Add("pRatio", pRt.wRatio.ToString());
                    _dictInt.Add("pAmount", pRt.wAmount.ToString());
                    _dictInt.Add("pToSessionID", pRt.wToSessionID.ToString());
                    _dictInt.Add("pToCustomerRid", pRt.wToCustomerRid.ToString());
                    _dictInt.Add("pAmount_C", pRt.wAmount_C.ToString());
                    _dictInt.Add("pAmount_S", pRt.wAmount_S.ToString());
                    _dictInt.Add("pAmount_I", pRt.wAmount_I.ToString());
                    _dictInt.Add("pAmount_CI", pRt.wAmount_CI.ToString());
                    _dictInt.Add("pAmount_MI", pRt.wAmount_MI.ToString());
                    _dictInt.Add("pAgentTotCustCurTableBal_HKD", pRt.wAgentTotCustCurTableBal_HKD.ToString());
                    _dictInt.Add("pAgentTotCustCurTableBal_CNY", pRt.wAgentTotCustCurTableBal_CNY.ToString());
                    _dictInt.Add("pAgentTotCustCurTableBal_PHP", pRt.wAgentTotCustCurTableBal_PHP.ToString());
                    _dictInt.Add("pFundInRid", pRt.wFundInRid.ToString());
                    _dictInt.Add("pFmCustCurTableBal", pRt.wFmCustCurTableBal.ToString());
                    _dictInt.Add("pXML", pXML.ToString());


                    string _paramIn = Utils.CreateFormattedPostRequest(_dictInt);
                    WriteApiLog(33, "telebet_premium_assign_point", "", _paramIn, "O", "Rollex", String.Empty, pRt.wFundInRid, "C", DateTime.UtcNow.AddHours(8), "");
                }

                return Json(_rp);
            } catch (Exception _ex) {
                _rp.msg = _ex.Message;
            }

            return Json(_rp);
        }

        [ActionName("telebet_agent_wallet_tran")]
        [HttpPost]
        public JsonResult<GetTelebetAgentWalletTranRp> GetTelebetAgentWalletTran([FromBody] GetTelebetAgentWalletTranRt pRt) {
            GetTelebetAgentWalletTranRp _rp = new GetTelebetAgentWalletTranRp();

            try {
                using (SCMDataContext _dc = new SCMDataContext(__cs)) {
                    _dc.CommandTimeout = 15;
                    //2018-07-19 Telebet_agent_wallet_tran API, 需要加兩個PARAMETER...pNo, pSize
                    List<SCM_GetTelebetAgentWalletTranResult> _lst = new List<SCM_GetTelebetAgentWalletTranResult>();
                    _lst = _dc.SCM_GetTelebetAgentWalletTran(pRt.pAgentCode, pRt.pCurrCode, pRt.pFDate, pRt.pTDate, "", pRt.pPageNumber, pRt.pPageSize).ToList();

                    if (_lst.Any()) {
                        _lst.ForEach(s => _rp.wData.wTelebetAgentWalletTranList.Add(s.CastWithPropertyNames<GetTelebetAgentWalletTranListModel>()));
                        _rp.wData.wRecordCount = _lst.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                    }
                    _rp.code = "0001";
                    _rp.msg = "Success";

                }

                return Json(_rp);
            } catch (Exception _ex) {
                _rp.msg = _ex.Message;
            }

            return Json(_rp);
        }


        //OP#20671  電投/好E投實時下水監察訊息
        [ActionName("telebet_monitoring_sms")]
        [HttpPost]
        public JsonResult<TelebetMonitoringSMSRp> TelebetMonitoringSMS([FromBody] TelebetMonitoringSMSRt pRt) {
            TelebetMonitoringSMSRp _rp = new TelebetMonitoringSMSRp();
            int? _errCode = 0;
            string _errMsg = string.Empty;
            try {
                using (SCMDataContext _dc = new SCMDataContext(__cs)) {
                    _dc.CommandTimeout = 15;
                    XElement pXML = null;
                    List<TelebetMonitoringSMSRt> _lst = new List<TelebetMonitoringSMSRt>();
                    _lst.Add(pRt);
                    string _pXMLStr = Transform.ToXML<TelebetMonitoringSMSRt>(_lst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _dc.SCM_GenTeleBetMonitoringSMS(pXML, ref _errCode, ref _errMsg);

                    if (_errCode == null || _errCode == 0) {
                        _rp.code = "0001";
                        _rp.msg = "Success";
                    } else {
                        _rp.code = "999";
                        _rp.msg = _errMsg;
                    }
                }

            } catch (Exception _ex) {

                _rp.msg = _ex.Message;
            }
            return Json(_rp);
        }

        [ActionName("GetSessionListForDaySettleSMS")]
        [HttpPost]
        public bool GetSessionListForDaySettleSMS([FromBody] CustDailyInfoRt _rt) {
            bool isMatch = true;
            Dictionary<string, string> _dict = new Dictionary<string, string>();
            string _res = string.Empty;
            string _syncURL = string.Empty;

            EasyBetSMSInfoRp _rp = new EasyBetSMSInfoRp();
            string _errMsg = string.Empty;

            DateTime _dayOne = new DateTime(2017, 8, 3);
            DateTime _lastDayOfPreMonth = new DateTime(DateTime.Now.Year, DateTime.Now.Month, 1).AddDays(-1);

            EasyBetDailyInfoRp _resObjDay = new EasyBetDailyInfoRp();
            EasyBetDailyInfoRp _resObjMth = new EasyBetDailyInfoRp();
            EasyBetDailyInfoRp _resObjSum = new EasyBetDailyInfoRp();

            List<GetEasyBetDailySMSInfoResult> dailyInfo = new List<GetEasyBetDailySMSInfoResult>();
            List<GetEasyBetDailySMSInfoResult> mthInfo = new List<GetEasyBetDailySMSInfoResult>();
            List<GetEasyBetDailySMSInfoResult> totalInfo = new List<GetEasyBetDailySMSInfoResult>();
            List<GetEasyBetDailySMSInfoResult> info = new List<GetEasyBetDailySMSInfoResult>();

            try {
                using (SCMDataContext _dc = new SCMDataContext(__cs)) {
                    _dc.CommandTimeout = 30;

                    _syncURL = _dc.GetSysTable().Where(w => w.wItemCode == "Telebet_API_URL").Select(s => s.wValue).FirstOrDefault();
                    _syncURL += "/api/V2/Rollex/GetMemberSessionListForSettleByDayGroupBySession";

                    // Get Day
                    _dict.Add("fromDate", _rt.pDate.ToString("yyyy-MM-dd HH:mm:ss"));
                    _dict.Add("toDate", _rt.pDate.ToString("yyyy-MM-dd HH:mm:ss"));

                    _res = Utils.PostDataToREST_SCMV2(_syncURL, Utils.CreateFormattedPostRequest(_dict));
                    if (!_res.StartsWith("[Err]")) {
                        _resObjDay = JsonConvert.DeserializeObject<EasyBetDailyInfoRp>(_res);
                    }

                    // Get Month
                    _dict.Clear();
                    _dict.Add("fromDate", _lastDayOfPreMonth.ToString("yyyy-MM-dd HH:mm:ss"));
                    _dict.Add("toDate", _rt.pDate.ToString("yyyy-MM-dd HH:mm:ss"));

                    _res = Utils.PostDataToREST_SCMV2(_syncURL, Utils.CreateFormattedPostRequest(_dict));
                    if (!_res.StartsWith("[Err]")) {
                        _resObjMth = JsonConvert.DeserializeObject<EasyBetDailyInfoRp>(_res);
                    }


                    // Get Total
                    _dict.Clear();
                    _dict.Add("fromDate", _dayOne.ToString("yyyy-MM-dd HH:mm:ss"));
                    _dict.Add("toDate", _rt.pDate.ToString("yyyy-MM-dd HH:mm:ss"));

                    _res = Utils.PostDataToREST_SCMV2(_syncURL, Utils.CreateFormattedPostRequest(_dict));
                    if (!_res.StartsWith("[Err]")) {
                        _resObjSum = JsonConvert.DeserializeObject<EasyBetDailyInfoRp>(_res);
                    }


                    if (_resObjDay != null) {
                        var _dailyInfo = from item in _resObjDay.wLst
                                         group item by new { item.wBPlayRatio } into x
                                         select new GetEasyBetDailySMSInfoResult {
                                             wType = x.Key.wBPlayRatio == 0 ? "ZeroRatio" : x.Key.wBPlayRatio == 50 ? "HalfRatio" : "FullRatio",
                                             wTotWinLoss_Date = x.Sum(q => q.wWinLossSum),
                                             wTotRolling_Date = x.Sum(q => q.wRollingSum),
                                             wBetCnt = x.Sum(q => q.wBetCnt),
                                             wFundInCnt = x.Sum(q => (q.wWithdrawal_CapitalSum + q.wWithdrawal_WinSum) > 0 ? 1 : 0),
                                             wTotFundInOutAmt_Date = x.Sum(q => (q.wCapitalSum + q.wTableCheckOutAmt > 0 ? q.wTableCheckOutAmt : (q.wWithdrawal_CapitalSum + q.wWithdrawal_WinSum)) * ((100 - q.wBplayRatioHold) / 100))
                                         };

                        dailyInfo = new List<GetEasyBetDailySMSInfoResult>(_dailyInfo.ToList());
                    }

                    if (_resObjMth != null) {
                        var _mthInfo = from item in _resObjMth.wLst
                                       group item by new { item.wBPlayRatio } into x
                                       select new GetEasyBetDailySMSInfoResult {
                                           wType = x.Key.wBPlayRatio == 0 ? "ZeroRatio" : x.Key.wBPlayRatio == 50 ? "HalfRatio" : "FullRatio",
                                           wTotWinLoss_Month = x.Sum(q => q.wWinLossSum),
                                           wTotRolling_Month = x.Sum(q => q.wRollingSum),
                                           wTotFundInOutAmt_Month = x.Sum(q => (q.wCapitalSum + q.wTableCheckOutAmt > 0 ? q.wTableCheckOutAmt : (q.wWithdrawal_CapitalSum + q.wWithdrawal_WinSum)) * ((100 - q.wBplayRatioHold) / 100))
                                       };

                        mthInfo = new List<GetEasyBetDailySMSInfoResult>(_mthInfo.ToList());
                    }

                    if (_resObjSum != null) {
                        var _totalInfo = from item in _resObjSum.wLst
                                         where (item.wIsExit == 0)
                                         group item by new { item.wBPlayRatio } into x
                                         select new GetEasyBetDailySMSInfoResult {
                                             wType = x.Key.wBPlayRatio == 0 ? "ZeroRatio" : x.Key.wBPlayRatio == 50 ? "HalfRatio" : "FullRatio",
                                             wTotTableCheckOutAmt = x.Sum(q => (q.wCapitalSum + q.wTableCheckOutAmt > 0 ? q.wTableCheckOutAmt : (q.wWithdrawal_CapitalSum + q.wWithdrawal_WinSum)) * ((100 - q.wBplayRatioHold) / 100))
                                         };

                        totalInfo = new List<GetEasyBetDailySMSInfoResult>(_totalInfo.ToList());
                    }

                    if (dailyInfo != null && mthInfo != null && totalInfo != null) {
                        var _info = from daily in dailyInfo
                                    join mth in mthInfo on daily.wType equals mth.wType
                                    join total in totalInfo on daily.wType equals total.wType
                                    select new GetEasyBetDailySMSInfoResult {
                                        wType = daily.wType,
                                        wTotWinLoss_Date = daily.wTotWinLoss_Date,
                                        wTotWinLoss_Month = mth.wTotWinLoss_Month,
                                        wTotRolling_Date = daily.wTotRolling_Date,
                                        wTotRolling_Month = mth.wTotRolling_Month,
                                        wBetCnt = daily.wBetCnt,
                                        wFundInCnt = daily.wFundInCnt,
                                        wTotFundInOutAmt_Date = daily.wTotFundInOutAmt_Date,
                                        wTotFundInOutAmt_Month = mth.wTotFundInOutAmt_Month,
                                        wTotTableCheckOutAmt = total.wTotTableCheckOutAmt
                                    };

                        var _allInfo = from all in _info
                                       group all by new { } into x
                                       select new GetEasyBetDailySMSInfoResult {
                                           wType = "ALL",
                                           wTotWinLoss_Date = x.Sum(q => q.wTotWinLoss_Date),
                                           wTotWinLoss_Month = x.Sum(q => q.wTotWinLoss_Month),
                                           wTotRolling_Date = x.Sum(q => q.wTotRolling_Date),
                                           wTotRolling_Month = x.Sum(q => q.wTotRolling_Month),
                                           wBetCnt = x.Sum(q => q.wBetCnt),
                                           wFundInCnt = x.Sum(q => q.wFundInCnt),
                                           wTotFundInOutAmt_Date = x.Sum(q => q.wTotFundInOutAmt_Date),
                                           wTotFundInOutAmt_Month = x.Sum(q => q.wTotFundInOutAmt_Month),
                                           wTotTableCheckOutAmt = x.Sum(q => q.wTotTableCheckOutAmt)
                                       };

                        info = new List<GetEasyBetDailySMSInfoResult>(_info.ToList());
                        info.AddRange(new List<GetEasyBetDailySMSInfoResult>(_allInfo.ToList()));


                        List<GetEasyBetDailySMSInfoResult> _smsInfo = _dc.GetEasyBetDailySMSInfo(_rt.pDate).ToList();

                        foreach (GetEasyBetDailySMSInfoResult item in _smsInfo) {
                            GetEasyBetDailySMSInfoResult _checkData = info.Where(q => q.wType == item.wType).FirstOrDefault();

                            if (item.wTotWinLoss_Date != _checkData.wTotWinLoss_Date ||
                                item.wTotWinLoss_Month != _checkData.wTotWinLoss_Month ||
                                item.wTotRolling_Date != _checkData.wTotRolling_Date ||
                                item.wTotRolling_Month != _checkData.wTotRolling_Month ||
                                item.wBetCnt != _checkData.wBetCnt ||
                                item.wFundInCnt != _checkData.wFundInCnt ||
                                item.wTotFundInOutAmt_Date != _checkData.wTotFundInOutAmt_Date ||
                                item.wTotFundInOutAmt_Month != _checkData.wTotFundInOutAmt_Month ||
                                item.wTotTableCheckOutAmt != _checkData.wTotTableCheckOutAmt)

                                isMatch = false;
                        }
                    }
                }

            } catch (Exception _ex) {
                _rp.msg = _ex.Message;
            }

            return isMatch;
        }

        private void WriteApiLog(int pCompNo, string pApiName, string pQueryStr, string pPostData, string pTranType, string pSrc, string pResponse, Int64? pReferRID, string pStatus = "O", DateTime? pActionDt = null, string pType = "") {
            int? _errCode = 0;
            string _errMessage = "";
            using (SCMDataContext _dc = new SCMDataContext(__cs)) {
                _dc.WriteApiLog(pCompNo, pApiName, pQueryStr, pPostData, pTranType, pSrc, pResponse, 0, pReferRID, pStatus, pActionDt, pType, ref _errCode, ref _errMessage);
            }
        }

        #region ConvertTelNumberToSMSFormat
        private string ConvertTelNumberToSMSFormat(string pTelNumber) {
            string _rtn = "";
            using (SCMDataContext _dc = new SCMDataContext(__cs)) {
                List<int?> _dialCodeLst = _dc.GetCountryCode().Select(q => q.wDialCode).ToList<int?>();
                Regex _regex = new Regex(@"\+(" + string.Join("|", _dialCodeLst.ToArray()) + ")");

                foreach (Match match in _regex.Matches(pTelNumber)) {
                    pTelNumber = pTelNumber.Replace(match.Value, match.Value + "-");
                    _rtn = pTelNumber.Replace("--", "-");
                }

            }
            return _rtn;
        }
        #endregion

        private string GetErrMessage(string pErrCode) {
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

                //case "7081":
                //    _msg = "Check sum not match";
                //    break;

                case "999":
                    _msg = "ERR_SYSTEM_FAILED";
                    break;


                default:
                    _msg = "ERR_UNHANDLE_ERR";
                    break;
            };
            return _msg;
        }

    }
}