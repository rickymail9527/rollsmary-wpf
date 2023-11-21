using AcsFabric.Data.Helper;
using RollsMary.Data;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.WebAPI.TG.DataContext;
using RollsMary.WebAPI.TG.Models;
using System;
using System.Collections.Generic;
using System.Configuration;
using System.Linq;
using System.Web.Http;
using System.Web.Http.Results;
using System.Xml.Linq;

namespace RollsMary.WebAPI.TG.Controllers.V1 {
    public class ApiSunTripController : ApiController {
        //write db        
        public string __cs = ConfigurationManager.ConnectionStrings["RollsMaryConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["RollsMaryConnectionString"].ConnectionString;
        //readonly db
        public string __cs_API = ConfigurationManager.ConnectionStrings["RollsMaryApiConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["RollsMaryApiConnectionString"].ConnectionString;


        //1.2 GetPointBalance
        [HttpPost]
        public JsonResult<GetPointBalanceRp> GetPointBalance([FromBody] GetPointBalanceRt pRt) {
            string _msg = "";
            int? _errCode = 0;
            decimal _point = 0;

            GetPointBalanceRp _rtn = new GetPointBalanceRp();
            _rtn.wDatetime = DateTime.UtcNow;

            if (string.IsNullOrEmpty(pRt.pAgentCodeIn) || string.IsNullOrEmpty(pRt.pCurrCode)) {
                _rtn.wCode = 1000;
                _rtn.wSuccess = false;
                _rtn.wMessage = "ERR_REQUIRED_ATTR_MISSING";
            } else {
                try {
                    using (TGDataContext _dc = new TGDataContext(__cs_API)) {
                        SUNTrip_GetPointBalanceResult s = _dc.SUNTrip_GetPointBalance(pRt.pAgentCodeIn).ToList().FirstOrDefault();

                        List<GetAgentPointExp_V2Result> pLst = _dc.GetAgentPointExp_V2(s.wYearMth, s.wAgentCodeIn, "", ref _errCode, ref _msg).ToList();

                        if (pLst.Any(l => l.wType == "SHARE_POINT_REMAIN")) {
                            //取得匯率作轉換貨幣
                            List<GetMthEndCurrListResult> _currList = _dc.GetMthEndCurrList(s.wYearMth).ToList();

                            foreach (GetAgentPointExp_V2Result p in pLst.Where(p => p.wType == "SHARE_POINT_REMAIN").ToList()) {
                                if (p.wAmount_Share.GetValueOrDefault() != 0) {
                                    _point += p.wAmount_Share.GetValueOrDefault() / (_currList.Where(x => x.wCurrCode == p.wCurrCode && x.wToCurrCode == pRt.pCurrCode).Select(f => f.wFxRateDivideDaily).FirstOrDefault() ?? 1);
                                }
                            }
                        }
                    }

                    _rtn.wPoint = string.Format("{0:###0.####}", _point);
                    _rtn.wCode = _errCode ?? 0;
                    _rtn.wSuccess = _errCode == 0 ? true : false;
                    _rtn.wMessage = _errCode == 0 ? "" : _msg;

                } catch (Exception _ex) {
                    _rtn.wCode = 999;
                    _rtn.wSuccess = false;
                    _rtn.wMessage = _ex.Message;
                }
            }

            return Json(_rtn);
        }


        //1.3 Get AgentBal
        [HttpPost]
        public JsonResult<GetAgentBalRp> GetAgentBal([FromBody] GetAgentBalRt pRt) {
            GetAgentBalRp _rtn = new GetAgentBalRp();
            _rtn.wDatetime = DateTime.UtcNow;

            bool _isValid = true;
            //checking parameters
            if (pRt != null) {
                if (pRt.pAgentCodeIn == null) {
                    _rtn.wCode = 1000;
                    _rtn.wSuccess = false;
                    _rtn.wMessage = "ERR_REQUIRED_ATTR_MISSING";
                    _isValid = false;
                }
            } else if (pRt == null) {
                _rtn.wCode = 1000;
                _rtn.wSuccess = false;
                _rtn.wMessage = "ERR_REQUIRED_ATTR_MISSING";
                _isValid = false;
            }
            if (_isValid) {
                using (TGDataContext _dc = new TGDataContext(__cs_API)) {
                    List<GetAgentByCodeInResult> _agentInfo = _dc.GetAgentByCodeIn(pRt.pAgentCodeIn).ToList();

                    if (_agentInfo.Count == 0) {
                        _rtn.wCode = 1000;
                        _rtn.wSuccess = false;
                        _rtn.wMessage += "Agent Not Found;";
                        _isValid = false;
                    } else {
                        List<TG_GetAgentBalResult> _resultLst = _dc.TG_GetAgentBal(pRt.pAgentCodeIn).ToList();

                        foreach (TG_GetAgentBalResult _m in _resultLst) {
                            _rtn.wAmount = _m.wAmount;
                        }
                        _rtn.wSuccess = true;
                        _rtn.wMessage = "";

                    }
                }
            }


            return Json(_rtn);
        }

        //1.3 GetAuthPermission 
        [HttpPost]
        public JsonResult<GetAuthPermissionRp> GetAuthPermission([FromBody] GetAuthPermissionRt pRt) {
            string _msg = "";
            int? _errCode = 0;

            GetAuthPermissionRp _rtn = new GetAuthPermissionRp();

            if (string.IsNullOrEmpty(pRt.pAgentCodeIn) || string.IsNullOrEmpty(pRt.pAgentCodeInAuth)) {
                _rtn.wCode = 1000;
                _rtn.wSuccess = false;
                _rtn.wMessage = "ERR_REQUIRED_ATTR_MISSING";
            } else {
                try {
                    using (TGDataContext _dc = new TGDataContext(__cs_API)) {
                        _rtn.wLst = _dc.SUNTrip_GetAuthPermission(pRt.pAgentCodeInAuth, pRt.pAgentCodeIn, pRt.pDialCode, pRt.pTel).ToList();
                    }

                    _rtn.wCode = _errCode ?? 0;
                    _rtn.wSuccess = _errCode == 0 ? true : false;
                    _rtn.wMessage = _errCode == 0 ? "" : _msg;
                    _rtn.wDatetime = DateTime.UtcNow;

                } catch (Exception _ex) {
                    _rtn.wCode = 999;
                    _rtn.wSuccess = false;
                    _rtn.wMessage = _ex.Message;
                    _rtn.wDatetime = DateTime.UtcNow;
                }
            }

            return Json(_rtn);
        }

        //1.4 GetAuthAccess 
        [HttpPost]
        public JsonResult<GetAuthAccessRp> GetAuthAccess([FromBody] GetAuthAccessRt pRt) {
            //OP#19654 加入新API: 1.4   Get Auth Permission_New
            //欄位要求參考20180612 - SUN Trip_API_v4.docx   * Related to: *OP#19652
            string _msg = "";
            int? _errCode = 0;
            GetAuthAccessRp _rtn = new GetAuthAccessRp();

            if (string.IsNullOrEmpty(pRt.pAgentCodeIn) || string.IsNullOrEmpty(pRt.pAgentCodeInAuth)) {
                _rtn.wCode = 1000;
                _rtn.wSuccess = false;
                _rtn.wMessage = "ERR_REQUIRED_ATTR_MISSING";
            } else {
                try {
                    DateTime? expDate = null;

                    using (TGDataContext _dc = new TGDataContext(__cs_API)) {
                        _rtn.wLst = _dc.SUNTrip_GetAuthAccess(pRt.pAgentCodeInAuth, pRt.pAgentCodeIn, pRt.pDialCode, pRt.pTel, ref expDate, ref _msg, ref _errCode).ToList();
                    }
                    _rtn.wExpireDate = expDate;
                    _rtn.wCode = _errCode ?? 0;
                    _rtn.wSuccess = _errCode == 0 ? true : false;
                    _rtn.wMessage = _errCode == 0 ? "" : _msg;
                    _rtn.wDatetime = DateTime.UtcNow;

                } catch (Exception _ex) {
                    _rtn.wCode = 999;
                    _rtn.wSuccess = false;
                    _rtn.wMessage = _ex.Message;
                    _rtn.wDatetime = DateTime.UtcNow;
                }
            }

            return Json(_rtn);
        }

        //1.5   GetAgentCommission 
        [HttpPost]
        public JsonResult<GetAgentCommissionRp> GetAgentCommission([FromBody] GetAgentCommissionRt pRt) {
            //OP#19654 加入新API: 1.5   Get Auth Permission_New
            //欄位要求參考20180612 - SUN Trip_API_v4.docx   * Related to: *OP#19670
            string _msg = "";
            int? _errCode = 0;
            GetAgentCommissionRp _rtn = new GetAgentCommissionRp();

            if (string.IsNullOrEmpty(pRt.pAgentCodeIn)) {
                _rtn.wCode = 1000;
                _rtn.wSuccess = false;
                _rtn.wMessage = "ERR_REQUIRED_ATTR_MISSING";
            } else {
                try {
                    using (TGDataContext _dc = new TGDataContext(__cs_API)) {
                        _rtn.wAmount = _dc.SUNTrip_GetAgentCommission(pRt.pAgentCodeIn).Select(s => s.wFinalComm).FirstOrDefault() ?? 0;
                    }
                    _rtn.wCode = _errCode ?? 0;
                    _rtn.wSuccess = _errCode == 0 ? true : false;
                    _rtn.wMessage = _errCode == 0 ? "" : _msg;
                    _rtn.wDatetime = DateTime.UtcNow;

                } catch (Exception _ex) {
                    _rtn.wCode = 999;
                    _rtn.wSuccess = false;
                    _rtn.wMessage = _ex.Message;
                    _rtn.wDatetime = DateTime.UtcNow;
                }
            }

            return Json(_rtn);
        }

        //1.6 GetAgentLabel
        [HttpPost]
        public JsonResult<GetAgentLabelV2Rp> GetAgentLabel([FromBody] GetAgentLabelV2Rt pRt) {


            string _msg = "";
            int? _errCode = 0;
            GetAgentLabelV2Rp _rtn = new GetAgentLabelV2Rp();

            if (string.IsNullOrEmpty(pRt.pAgentCodeIn)) {
                _rtn.wCode = 1000;
                _rtn.wSuccess = false;
                _rtn.wMessage = "ERR_REQUIRED_ATTR_MISSING";
            } else {
                try {
                    using (TGDataContext _dc = new TGDataContext(__cs_API)) {
                        List<String> _getAgentLabelResult = _dc.SUNTrip_GetAgentLabel(pRt.pAgentCodeIn).Select(s => s.wLabel).ToList();
                        if (_getAgentLabelResult.Count() > 0) {
                            _rtn.MD = _getAgentLabelResult.Contains("MD_CLIENT") ? "Y" : "N";
                            _rtn.Player = _getAgentLabelResult.Contains("PLAYER") ? "Y" : "N";
                        } else {
                            _rtn.MD = "N";
                            _rtn.Player = "N";
                        }
                        _rtn.wCode = _errCode ?? 0;
                        _rtn.wSuccess = _errCode == 0 ? true : false;
                        _rtn.wMessage = _errCode == 0 ? "" : _msg;
                        _rtn.wDatetime = DateTime.UtcNow;
                    }
                } catch (Exception _ex) {
                    _rtn.wCode = 999;
                    _rtn.wSuccess = false;
                    _rtn.wMessage = _ex.Message;
                    _rtn.wDatetime = DateTime.UtcNow;
                }
            }

            return Json(_rtn);
        }


        //1.7 SetAuthAccess(應該已經沒用了,可能搬到了SC,看OP#24119)
        [HttpPost]
        public JsonResult<SetAuthAccessRp> SetAuthAccess([FromBody] SetAuthAccessRt pRt) {


            string _msg = "";
            int? _errCode = 0;
            SetAuthAccessRp _rtn = new SetAuthAccessRp();
            if (string.IsNullOrEmpty(pRt.pAgentCodeIn) && string.IsNullOrEmpty(pRt.pAgentCodeInAuth) && pRt.pLst.Count() == 0) {
                _rtn.wCode = 1000;
                _rtn.wSuccess = false;
                _rtn.wMessage = "ERR_REQUIRED_ATTR_MISSING";
            } else {
                try {

                    List<GetAgentAuthAccessLstResult> _tempAgentAuthAccessLstResult = new List<GetAgentAuthAccessLstResult>();
                    string _agentCodeIn = pRt.pAgentCodeInAuth;
                    long _updBy = 1000000000;
                    DateTime _updDt = DateTime.UtcNow.AddHours(8);
                    foreach (SUNTrip_GetAuthPermissionResult item in pRt.pLst) {
                        _tempAgentAuthAccessLstResult.Add(new GetAgentAuthAccessLstResult() {
                            wAgentCodeIn = _agentCodeIn,
                            wAuTypeCode = item.wType,
                            wValue = Convert.ToChar(item.wValue),
                            wUpdBy = _updBy,
                            wUpdDt = _updDt
                        });
                    }
                    using (TGDataContext _dc = new TGDataContext(__cs_API)) {

                        //1.Update Auth Right
                        XElement pXML = null;
                        string _pXMLStr = Transform.ToXML<GetAgentAuthAccessLstResult>(_tempAgentAuthAccessLstResult).InnerXml;
                        pXML = XElement.Parse(_pXMLStr);
                        _dc.SetAgentAuthAccess(pXML, 95, 0, "", ref _errCode, ref _msg);

                        ////2.Update ExpireDatetime
                        ////Generate GetAgent_ByKeyResult
                        //GetAgent_ByKeyResult _agentDtlResult = _dc.GetAgent_ByKey(pRt.pAgentCodeIn).FirstOrDefault();
                        //_agentDtlResult.wExpireDatetime = pRt.pExpireDate;
                        //List<GetAgent_ByKeyResult> _agentDtlResultList = new List<GetAgent_ByKeyResult>();
                        //_agentDtlResultList.Add(_agentDtlResult);

                        ////Generate GetUsrSMSTel_ByUserResult
                        //List<GetUsrSMSTel_ByUserResult> _usrSMSTelChangeList = new List<GetUsrSMSTel_ByUserResult>();

                        ////Generate UsrSMSGroupSet
                        //List<GetUsrSMSGroupSetResult> UsrSMSGroupSet = _dc.GetUsrSMSGroupSet(pRt.pAgentCodeInAuth, null).ToList();

                        //bool _isQLine = (_agentDtlResult.wLineGrp == "Q") ? true : false;
                        //bool _terminable = false;
                        //AgentInfo _info = new AgentInfo();
                        //if (_isQLine) {
                        //    Dictionary<string, string> _parameters = new Dictionary<string, string>()
                        //            {
                        //       {"apiName","CheckAgentTerminable"},
                        //       {"suncityAgentCodeIn", _agentDtlResult.wAgentCodeIn}
                        //   };

                        //    string _response = _info.PostDataImmediately("CaliApiURL", _parameters);
                        //    _terminable = (_response.Contains("true")) ? true : false;
                        //}

                        //// Check the record exist if exist can't terminate
                        //if (_agentDtlResult.wType != "AUTH" && _agentDtlResult.wStatus == 'T') {
                        //    var _anyTran = _dc.GetAgentAnyTran(_agentDtlResult.wAgentCodeIn, "N").FirstOrDefault();
                        //    //判斷Operate部分是否使用RollsMary_Operate
                        //    if (_info.IsOperateNewDbFlow()) {
                        //        Data.WS_OPDB.OPDB_GetValue_GetAgentAnyTranRt _valueRt = new Data.WS_OPDB.OPDB_GetValue_GetAgentAnyTranRt() { pAgentCodeIn = _agentDtlResult.wAgentCodeIn };
                        //        Data.WS_OPDB.OperateDbSoapClient _ops = new Data.WS_OPDB.OperateDbSoapClient();
                        //        int _valueResult = _ops.OPDB_GetValue_GetAgentAnyTran(_valueRt, ref _msg);
                        //        if (_msg == "OK") {
                        //            _anyTran.wOtherCnt = _valueResult;
                        //        }
                        //    }
                        //    if (_anyTran.wChipTranCnt != 0 || _anyTran.wExpTranCnt != 0 || _anyTran.wIOUTranCnt != 0 || _anyTran.wRollTranCnt != 0 ||
                        //        _anyTran.wDownAgentCnt != 0 || _anyTran.wOtherCnt != 0 || (_terminable == false && _isQLine)) {
                        //        throw new Exception(Lang.global_msgAgentHasTran);
                        //    }
                        //}

                        //XElement pXMLAgentDtl = null;
                        //string _pXMLStrAgentDtl = Transform.ToXML<GetAgent_ByKeyResult>(_agentDtlResultList).InnerXml;
                        //pXMLAgentDtl = XElement.Parse(_pXMLStr);

                        //XElement pXML_UsrSMSTel = null;
                        //string _pXMLStr_UsrSMSTel = Transform.ToXML<GetUsrSMSTel_ByUserResult>(_usrSMSTelChangeList).InnerXml;
                        //pXML_UsrSMSTel = XElement.Parse(_pXMLStr_UsrSMSTel);

                        //XElement pXML_UsrSMSGroupSet = null;
                        //string _pXMLStr_UsrSMSGroupSet = Transform.ToXML<GetUsrSMSGroupSetResult>(UsrSMSGroupSet).InnerXml;
                        //pXML_UsrSMSGroupSet = XElement.Parse(_pXMLStr_UsrSMSGroupSet);

                        //var agentCodeIn = _agentDtlResult.wAgentCodeIn;
                        //bool _success = _dc.SetAgentUpdate("", ref _errCode, ref _msg, 95, "U", pXML, true, pXML_UsrSMSTel, pXML_UsrSMSGroupSet) >= 0;
                        //if (!_success) {
                        //    int? _ErrorLogCode = 0;
                        //    string _ErrorMsg = "";
                        //    _dc.WriteErrorLog(95, 95, "MAgentUpdate", _msg, ref _ErrorLogCode, ref _ErrorMsg);
                        //}


                    }
                    _rtn.wCode = _errCode ?? 0;
                    _rtn.wSuccess = _errCode == 0 ? true : false;
                    _rtn.wMessage = _errCode == 0 ? "" : _msg;
                    _rtn.wDatetime = DateTime.UtcNow;

                } catch (Exception _ex) {
                    _rtn.wCode = 999;
                    _rtn.wSuccess = false;
                    _rtn.wMessage = _ex.Message;
                    _rtn.wDatetime = DateTime.UtcNow;
                }
            }

            return Json(_rtn);
        }


        //1.8 SetAgentAuth(應該已經沒用了,可能搬到了SC,看OP#24119)
        [HttpPost]
        public JsonResult<SetAgentAuthRp> SetAgentAuth([FromBody] SetAgentAuthRt pRt) {


            string _msg = "";
            int? _errorCode = 0;
            SetAgentAuthRp _rtn = new SetAgentAuthRp();
            string[] _byTel = pRt.pTel.Split(',');
            string[] _byTelCode = pRt.pTelCode.Split(',');

            if (string.IsNullOrEmpty(pRt.pAgentCodeIn) && string.IsNullOrEmpty(pRt.pName) && string.IsNullOrEmpty(pRt.pAgentType) && string.IsNullOrEmpty(pRt.pAuthIdentity) && _byTel.Length != _byTelCode.Length) {
                _rtn.wCode = 1000;
                _rtn.wSuccess = false;
                _rtn.wMessage = "ERR_REQUIRED_ATTR_MISSING";
            } else {
                try {
                    int _thisLv = 0;
                    int _Level_wo_ShareGrp = 0;

                    using (TGDataContext _dc = new TGDataContext(__cs_API)) {

                        //Generate UsrSMSGroupSet
                        List<GetUsrSMSGroupSetResult> UsrSMSGroupSet = new List<GetUsrSMSGroupSetResult>();
                        List<Option> _sMSGroupTypeLst = new List<Option>();
                        List<GetLookUpResult> _mlookup = _dc.GetLookUp().ToList();
                        foreach (GetLookUpResult item in _mlookup.Where(q => q.wType == "SMSTYPE_AGENT" && q.wLang == "CHN_T" && (q.wCanSelect == 'Y')).OrderBy(o => o.wSeqNo)) {
                            _sMSGroupTypeLst.Add(new Option() { Key = item.wCode, Title = item.wTitle });
                        }
                        foreach (var item in _sMSGroupTypeLst) {
                            UsrSMSGroupSet.Add(new GetUsrSMSGroupSetResult() { wSMSGrp = item.Key, wOutputType = "SMS_UO", wStatus = 'A', RecordState = "I" });
                            UsrSMSGroupSet.Add(new GetUsrSMSGroupSetResult() { wSMSGrp = item.Key, wOutputType = "APP_UO", wStatus = 'A', RecordState = "I" });
                        }

                        //Generate CountryCode List
                        List<GetCountryCodeResult> _getCountryCode = _dc.GetCountryCode().ToList();

                        //Generate GetUsrSMSTel_ByUserResult
                        List<GetUsrSMSTel_ByUserResult> _usrSMSTelChangeList = new List<GetUsrSMSTel_ByUserResult>();
                        GetUsrSMSTel_ByUserResult _usrSMSTelChangeListItem = new GetUsrSMSTel_ByUserResult();

                        if (!string.IsNullOrEmpty(pRt.pTel) && !string.IsNullOrEmpty(pRt.pTelCode)) {
                            for (int i = 0; i < _byTel.Length; i++) {
                                _usrSMSTelChangeListItem = new GetUsrSMSTel_ByUserResult() {
                                    RowID = 0,
                                    wAgentCodeIn = ".",
                                    wSMSGrp = "TEL_GRP_TEL",
                                    wType = "AUTH",
                                    RecordState = "I",
                                    wDialCode = _byTelCode[i],
                                    wTel = _byTel[i],
                                    wCountryCode = _getCountryCode.First(item => item.wDialCode == Int32.Parse(_byTelCode[i])).wCountryCode

                                };
                                _usrSMSTelChangeList.Add(_usrSMSTelChangeListItem);
                            }

                        }
                        //Generate AgentDtlResult
                        GetAgent_ByKeyResult _agentDtlResult = new GetAgent_ByKeyResult();
                        List<GetAgent_ByKeyResult> _agentDtlResultList = new List<GetAgent_ByKeyResult>();
                        GetAgent_ByKeyResult UpLvAgent = _dc.GetAgent_ByKey(pRt.pAgentCodeIn).FirstOrDefault();
                        if (UpLvAgent.RowID > 0) {
                            _thisLv = (Convert.ToInt32(UpLvAgent.wAgentLevel) + 1);
                            _Level_wo_ShareGrp = Convert.ToInt16(_thisLv) - (UpLvAgent.wShareLevel ?? 1);
                        }
                        _agentDtlResult = new GetAgent_ByKeyResult() {
                            RowID = 0,
                            wStatus = 'A',
                            wType = pRt.pAgentType,
                            wCompNo = 95,
                            wSex = 'M',
                            wLang1 = "CN",
                            wLang2 = "EN",
                            wCageCodeIn = "9500000001",
                            wGroupNo = UpLvAgent.wGroupNo,
                            wAgentNo = "",
                            wAgentCodeIn = ".",
                            wUpLvlAgentCodeIn = UpLvAgent.wAgentCodeIn,
                            wAgentLevel = _thisLv,
                            wRelateAgentCodeIn = "",
                            wAccountType = "1",
                            wStoreLock = 'N',
                            wStoreNegative = 'N',
                            wStoreNoInt = "N",
                            wCreateDate = LoginInfo.wInputDate ?? DateTime.Now.Date,
                            wIsShareGrp = _thisLv == 2 ? 'Y' : 'N',
                            wShareLevel = UpLvAgent.wShareLevel,
                            wShareGrp = UpLvAgent.wShareGrp,
                            wLineGrp = UpLvAgent.wLineGrp,
                            wCanBeElite = ' ',
                            wIsInterestedInGoft = ' ',
                            wIsBindingMobileSunApps = ' ',
                            wIsNameCardProvided = ' ',
                            wOverseasVIPExp = ' ',
                            wOverseasVIPExpDtl = "",
                            wSpokenLang = "",
                            wSpokenOther = "",
                            wWrittenLang = "",
                            wContactMethod = "",
                            wLevelType = "",
                            wHoldStoreCashChip = 0,
                            wStoreNegativeAmt = 0,
                            wIOUContractNo = "",
                            wCashIOUContractNo = "",
                            wIsDirectCreditAcc = 'N',
                            wNoIVR = "N",
                            wTelebetCurrCode = "CNY",
                            wTelbCashType = "CREDIT",
                            wCName = pRt.pName,
                            wAuthIdentity = pRt.pAuthIdentity,
                            wAgentType = pRt.pAgentType,
                            wIDType = pRt.pIdCardType,
                            wIDNo = pRt.pIdCardNo,
                            wUpdBy = 1000000000
                        };
                        _agentDtlResult.wType = "AUTH";
                        _agentDtlResult.wGroupNo = UpLvAgent.wGroupNo;
                        _agentDtlResult.wAgentNo = UpLvAgent.wAgentNo;
                        _agentDtlResult.wAgentCode = UpLvAgent.wAgentCode;
                        _agentDtlResult.wAgentCode_Src = UpLvAgent.wAgentCode_Src;
                        _agentDtlResult.wAgentCode_Old = UpLvAgent.wAgentCode_Old;
                        _agentDtlResult.wAgentCode_Display = UpLvAgent.wAgentCode_Display;
                        _agentDtlResult.wUpLvlAgentCodeIn = UpLvAgent.wAgentCodeIn;
                        _agentDtlResult.wAgentLevel = UpLvAgent.wAgentLevel;
                        _agentDtlResult.wStoreLock = 'N';
                        _agentDtlResult.wStoreNegative = 'N';
                        if (UpLvAgent.wAgentLevel.Equals("1")) {
                            _agentDtlResult.wIsShareGrp = 'Y';
                        }

                        _agentDtlResult.wEliteMember = "";


                        //InsertAgent2DB
                        _agentDtlResultList.Add(_agentDtlResult);
                        XElement pXML = null;
                        string _pXMLStr = Transform.ToXML<GetAgent_ByKeyResult>(_agentDtlResultList).InnerXml;
                        pXML = XElement.Parse(_pXMLStr);

                        XElement pXML_UsrSMSTel = null;
                        string _pXMLStr_UsrSMSTel = Transform.ToXML<GetUsrSMSTel_ByUserResult>(_usrSMSTelChangeList).InnerXml;
                        pXML_UsrSMSTel = XElement.Parse(_pXMLStr_UsrSMSTel);

                        XElement pXML_UsrSMSGroupSet = null;
                        string _pXMLStr_UsrSMSGroupSet = Transform.ToXML<GetUsrSMSGroupSetResult>(UsrSMSGroupSet).InnerXml;
                        pXML_UsrSMSGroupSet = XElement.Parse(_pXMLStr_UsrSMSGroupSet);

                        var agentCodeIn = _agentDtlResultList[0].wAgentCodeIn;
                        var obj = _dc.SetAgentInsert("", ref _errorCode, ref _msg, 95, pXML, true, pXML_UsrSMSTel, pXML_UsrSMSGroupSet).FirstOrDefault();
                        agentCodeIn = (obj == null) ? string.Empty : obj.wAgentCodeIn;
                        _rtn.wAgentCodeInAuth = agentCodeIn;
                        if (AcsUtils.IsOutputMessageOK(_msg, _errorCode)) {
                            _msg = "OK";
                        }


                        //Update Auth Right
                        if (pRt.pLst != null && pRt.pLst.Count > 0 && !string.IsNullOrEmpty(agentCodeIn)) {
                            List<GetAgentAuthAccessLstResult> _tempAgentAuthAccessLstResult = new List<GetAgentAuthAccessLstResult>();
                            string _agentCodeIn = agentCodeIn;
                            long _updBy = 1000000000;
                            DateTime _updDt = DateTime.UtcNow.AddHours(8);
                            foreach (SUNTrip_GetAuthPermissionResult item in pRt.pLst) {
                                _tempAgentAuthAccessLstResult.Add(new GetAgentAuthAccessLstResult() {
                                    wAgentCodeIn = _agentCodeIn,
                                    wAuTypeCode = item.wType,
                                    wValue = Convert.ToChar(item.wValue),
                                    wUpdBy = _updBy,
                                    wUpdDt = _updDt
                                });
                            }
                            XElement pXMLAuthAccess = null;
                            string _pXMLStrAuthAccess = Transform.ToXML<GetAgentAuthAccessLstResult>(_tempAgentAuthAccessLstResult).InnerXml;
                            pXMLAuthAccess = XElement.Parse(_pXMLStrAuthAccess);
                            _dc.SetAgentAuthAccess(pXMLAuthAccess, 95, 0, "", ref _errorCode, ref _msg);
                        }
                        //InsertIdPhoto2DB
                        if (!string.IsNullOrEmpty(pRt.pIdCardPhoto) && !string.IsNullOrEmpty(agentCodeIn)) {
                            List<GetDocumentResult> photoLst = new List<GetDocumentResult>();
                            photoLst.Add(new GetDocumentResult() {
                                RowID = 0,
                                wCageCodeIn = "9500000001",
                                wCompNo = 95,
                                wRefTable = "mAgent",
                                wRefRID = Convert.ToInt64(agentCodeIn),
                                wStatus = 'A',
                                wType = "ID",
                                wUpdDt = DateTime.UtcNow.AddHours(8),
                                wCategory = "AGENT",
                                wDesc = "",
                                wDocExt = "jpg",
                                wDocName = "IDPhoto",
                                wUpdBy = 1000000000,
                                wSysRemark = "",

                            });
                            SetDocumentRt rt = new SetDocumentRt() {
                                bActionType = 'I',
                                pDocumentModel = photoLst,
                                pByteFile = Convert.FromBase64String(pRt.pIdCardPhoto),
                                bMainCompNo = 95
                            };
                            string[] _fileExt = { "JPG", "JPEG", "PNG" };
                            if (rt.pDocumentModel.Any()) {
                                if (_fileExt.Contains(rt.pDocumentModel.FirstOrDefault().wDocExt.ToUpper()))
                                    rt.pByteFile = Share.Utils.ResampleJPG(rt.pByteFile);
                            }

                            List<SetDocumentResult> _rtnLst = null;
                            List<SetDocumentWithThumbnailResult> _rtnLst2 = null;
                            var _guid = string.IsNullOrEmpty(rt.pDocumentModel.Select(s => s.wGuid).FirstOrDefault()) ?
                                Share.Global.Func.GenGuid("DOC") :
                                rt.pDocumentModel.Select(s => s.wGuid).FirstOrDefault();

                            rt.pDocumentModel.Foreach(m => m.wGuid = _guid);

                            _dc.CommandTimeout = AcsUtils.GetTimeoutTime(rt);
                            XElement pXMLPhoto = null;
                            string _pXMLStrPhoto = Transform.ToXML<GetDocumentResult>(rt.pDocumentModel).InnerXml;


                            pXMLPhoto = XElement.Parse(_pXMLStrPhoto);
                            if (_fileExt.Contains(rt.pDocumentModel.FirstOrDefault().wDocExt.ToUpper()) && rt.bActionType == 'I' && rt.pDocumentModel.All(m => m.wSizeType == 'O' || m.wSizeType == null)) {
                                _rtnLst2 = _dc.SetDocumentWithThumbnail(pXMLPhoto, rt.bActionType, rt.bMainCompNo, rt.pByteFile, Utils.ResampleJPG(rt.pByteFile, 750), Utils.ResampleJPG(rt.pByteFile, 75), 'N', rt.bNonceToken, ref _errorCode, ref _msg).ToList();

                                if (_rtnLst2 != null && _rtnLst2.Count > 0)
                                    _rtnLst = _rtnLst2.Select(s => s.CastWithPropertyNames<SetDocumentResult>()).ToList();
                            } else {
                                _rtnLst = _dc.SetDocument(pXMLPhoto, rt.bActionType, rt.bMainCompNo, new System.Data.Linq.Binary(rt.pByteFile), 'N', rt.bNonceToken, ref _errorCode, ref _msg).ToList();
                            }
                        }
                    }
                    _rtn.wCode = _errorCode ?? 0;
                    _rtn.wSuccess = _errorCode == 0 ? true : false;
                    _rtn.wMessage = _errorCode == 0 ? "" : _msg;
                    _rtn.wDatetime = DateTime.UtcNow;

                } catch (Exception _ex) {
                    _rtn.wCode = 999;
                    _rtn.wSuccess = false;
                    _rtn.wMessage = _ex.Message;
                    _rtn.wDatetime = DateTime.UtcNow;
                }


            }
            return Json(_rtn);

        }

        //1.7 GetAgentCardCreditAmt 
        [HttpPost]
        public JsonResult<GetAgentCardCreditAmtRp> GetAgentCardCreditAmt([FromBody] GetAgentCardCreditAmtRt pRt) {
            string _msg = "";
            int? _errCode = 0;

            GetAgentCardCreditAmtRp _rtn = new GetAgentCardCreditAmtRp();

            if (string.IsNullOrEmpty(pRt.pCardCodeIn)) {
                _rtn.wCode = 1000;
                _rtn.wSuccess = false;
                _rtn.wMessage = "ERR_REQUIRED_ATTR_MISSING";
            } else {
                try {
                    using (TGDataContext _dc = new TGDataContext(__cs_API)) {
                        _rtn.wCreditAmt = _dc.SUNTrip_GetAgentCardCreditAmt(pRt.pCardCodeIn).Select(s => s.wCreditAmt).FirstOrDefault() ?? 0;
                    }

                    _rtn.wCode = _errCode ?? 0;
                    _rtn.wSuccess = _errCode == 0 ? true : false;
                    _rtn.wMessage = _errCode == 0 ? "" : _msg;
                    _rtn.wDatetime = DateTime.UtcNow;

                } catch (Exception _ex) {
                    _rtn.wCode = 999;
                    _rtn.wSuccess = false;
                    _rtn.wMessage = _ex.Message;
                    _rtn.wDatetime = DateTime.UtcNow;
                }
            }

            return Json(_rtn);
        }

    }
}
