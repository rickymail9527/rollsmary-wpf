using Newtonsoft.Json;
using Newtonsoft.Json.Linq;
using RollsMary.Share.Global;
using RollsMary.Share.Resources;
using RollsMary.WebAPI.BTM.DataContext;
using RollsMary.WebAPI.BTM.Models;
using RollsMary.WebAPI.BTM.Service;
using System;
using System.Collections.Generic;
using System.Configuration;
using System.Linq;
using System.Web.Http;
using System.Web.Http.Results;

namespace RollsMary.WebAPI.BTM.Controllers.V1 {
    public class ApiBTMController : ApiController {
        //write db        
        public string __cs = ConfigurationManager.ConnectionStrings["RollsMaryConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["RollsMaryConnectionString"].ConnectionString;
        //readonly db
        public string __cs_API = ConfigurationManager.ConnectionStrings["RollsMaryApiConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["RollsMaryApiConnectionString"].ConnectionString;

        //private const string __publickey_BTM = "BgIAAACkAABSU0ExAAQAAAEAAQB9E4Jxn3kSwDlpAtwvhanHXckMzmefIP0Aa/niokISCu+uoGcnBeR3Uy4yA7jxEDS/remmf//d15LRRRb1gYm2s0t+gDe+WnZ/1etQevau8ckeD0WObWVI+bNFgXNSsTQPf/50/r4T4zDH2XdwyeQsyKS/QC6SQAPUEuTRtQMK0w==";
        //private const string __privatekey_BTM = "BwIAAACkAABSU0EyAAQAAAEAAQB9E4Jxn3kSwDlpAtwvhanHXckMzmefIP0Aa/niokISCu+uoGcnBeR3Uy4yA7jxEDS/remmf//d15LRRRb1gYm2s0t+gDe+WnZ/1etQevau8ckeD0WObWVI+bNFgXNSsTQPf/50/r4T4zDH2XdwyeQsyKS/QC6SQAPUEuTRtQMK06d5MpeSrIiRObIFLM6t/2Eh7hHciwcrWr0RCSANm2li83cZ7B/YRczXCExmcYCfU/DSBHpAtDWxFlr/9bdFBfg75kwORObPpnFDDVslEjeQlrjJJKYem6cFvCVwhd69ocEajaVgY2ilSjfLcAopAoXxJdwifbNV3bEuj2OCKNTZyQ8sAnTp6Eu4FFHV1eEncNwmw24yBT/ZaToe/8ZyNRgByVX4NlgatfZ4IRJMhI4660/vg/7WBDPzWLyhXko/03PQCrC3Q7LjBdXY0E2vAsTKgXpjP4aIdhv5lv429dP6XMY3cz410EH17NmXyZLICCr/ZLaDkEIykYTN6iq8S2+YXgx6O+YuazPwegCzu8fxeyjLJYzC6ndJsVrKxHKREnTw6F30//9sNf/g3Wdub4eXbh0iSk3kq25CVN//Zp2L7cdvj2HsEI82F/LVaC2SlSRMg+h0dIjptEdnBSXpvFQMqNpjDPVSTng+Fr9QDZB0fBKaUhzx4Rqq8kYOHCZNmTP2OTAUrYhi/a/QYT5X6P9YK0AtH3oglmCg584ElzQidrgl3hPzP1DF5x8mfFDewThrnGu5bMNYY5kAFOq00Jo=";

        [HttpPost]
        public JsonResult<GetAgentInfoByQRRp> GetAgentInfoByQR([FromBody] GetAgentInfoByQRRt _pRt) {
            //Let wQRString to be byte array: AGENT_CODE | Card Code | AGENT_NAME || BTM_CARD_NO || Request Datetime || agentCodeIn
            string[] parameters = Func.DecryptAgentQRCode(_pRt.wQRString);

            DateTime createdDateTime = DateTime.UtcNow.AddDays(-10);

            if (!string.IsNullOrEmpty(parameters[3])) {
                createdDateTime = Convert.ToDateTime(parameters[3]);
            }


            GetAgentInfoByQRRp _rtn = new GetAgentInfoByQRRp();

            if (_pRt == null || !ModelState.IsValid) {
                _rtn.wCode = 0;
                _rtn.wMessage = "ERR_REQUIRED_ATTR_MISSING";

            } else {
                try {
                    if (createdDateTime.AddMinutes(1000) < DateTime.UtcNow.AddHours(8)) {
                        _rtn.wCode = 20002001;
                        _rtn.wMessage = "QR code expired";
                    } else if (string.IsNullOrEmpty(parameters[4])) {
                        _rtn.wCode = 20002002;
                        _rtn.wMessage = "Missing AgentCodeIn";
                    } else {
                        using (BTMDataContext _dc = new BTMDataContext(__cs_API)) {
                            List<BTM_GetAgentInfoByQRResult> _lst = _dc.BTM_GetAgentInfoByQR(long.Parse(parameters[4])).ToList();//use agent code to search agent info
                            if (_lst != null && _lst.Count() > 0) {
                                BTM_GetAgentInfoByQRResult _result = new BTM_GetAgentInfoByQRResult();
                                _result = _lst.FirstOrDefault();

                                _rtn.wAgentCodeIn = _result.wAgentCodeIn;
                                _rtn.wAgentCodeIn_Auth = _result.wAgentCodeIn_Auth;
                                _rtn.wAgentCode = _result.wAgentCode;
                                _rtn.wIdentity = _result.wType;
                                _rtn.wAgentName = _result.wCName;
                                _rtn.wAuSunTrip = _result.wAuSunTrip;
                                _rtn.wAuShopping = _result.wAuShopping;
                                _rtn.wAuRest = _result.wAuRest;
                                _rtn.wOutLine = _result.wOutLine;
                                _rtn.wIVRLocked = _result.wIVRLocked;
                                _rtn.wCode = 0;
                                _rtn.wMessage = "Success";
                            } else {
                                _rtn.wCode = 20002003;
                                _rtn.wMessage = "Fail to find the agent";
                            }
                        }

                    }
                } catch (Exception _ex) {
                    AcsUtils.WriteEvtLog("GetAgentInfoByQR", _ex);
                    _rtn.wCode = 999;
                    _rtn.wMessage = _ex.Message;
                }
            }

            return Json(_rtn);
        }

        [HttpPost]
        public JsonResult<CheckExpenseRp> CheckExpense([FromBody] CheckExpenseRt pRt) {

            CheckExpenseRp _rtn = new CheckExpenseRp();
            //_rtn.wDatetime = DateTime.UtcNow;
            if (pRt == null || !ModelState.IsValid) {
                _rtn.wCode = 0;
                _rtn.wMessage = "ERR_REQUIRED_ATTR_MISSING";

            } else {
                try {
                    using (BTMDataContext _dc = new BTMDataContext(__cs_API)) {
                        var result = _dc.BTM_GetCheckExpense(pRt.wRequestId).FirstOrDefault();//use agent code to search agent info
                        //to be define
                        if (result != null) {
                            switch (result.wProcessID) {
                                case "RESPONSE_SUCCESS":
                                    _rtn.wCode = 1;
                                    _rtn.wMessage = "Success";
                                    break;
                                case "RESPONSE_ERROR":
                                    _rtn.wCode = 0;
                                    _rtn.wMessage = "Error";
                                    break;
                                case "REQUEST_CHECKING":
                                    _rtn.wCode = 1000;
                                    _rtn.wMessage = Lang.txtRequestChecking;
                                    break;
                                //to be further determine.
                                case "RESPONSE_FAIL":
                                    _rtn.wCode = 2000;
                                    _rtn.wMessage = Lang.txtNotEnoughPoint;
                                    break;
                            }
                            if (result.wQueryStr != null) {
                                var data = (JObject)JsonConvert.DeserializeObject(result.wQueryStr);
                                if (data != null)
                                    _rtn.wDetail = data.SelectToken("BTM_SubmitExpense_Data").ToObject<CheckExpenseDetail[]>();
                            }
                        } else {
                            _rtn.wCode = 20000011;
                            _rtn.wMessage = "RequestID Not Found";
                        }
                    }

                } catch (Exception _ex) {
                    AcsUtils.WriteEvtLog("CheckExpense", _ex);
                    _rtn.wCode = 999;
                    _rtn.wMessage = _ex.Message;
                }
            }

            return Json(_rtn);
        }

        [HttpPost]
        public JsonResult<CheckAgentPointRp> CheckAgentPoint([FromBody] CheckAgentPointRt pRt) {

            CheckAgentPointRp _rtn = new CheckAgentPointRp();
            //_rtn.wDatetime = DateTime.UtcNow;
            if (pRt == null || !ModelState.IsValid || string.IsNullOrEmpty(pRt.wAgentCodeIn)) {
                _rtn.wCode = 0;
                _rtn.wMessage = "ERR_REQUIRED_ATTR_MISSING";

            } else {
                try {
                    string _yearMth = DateTime.Now.ToString("yyyyMM");
                    int? _code = 0;
                    string _msg = "";
                    decimal pFxRate_HKD = 1;
                    decimal pFxRate_CNY = 1;
                    decimal pFxRate_PHP = 1;
                    decimal pFxRate_AUD = 1;
                    decimal pFxRate_KRW = 1;
                    decimal pFxRate_USD = 1;

                    using (BTMDataContext _dc = new BTMDataContext(__cs_API)) {
                        List<GetMthEndCurrListResult> _currList = new List<GetMthEndCurrListResult>();
                        _currList = _dc.GetMthEndCurrList(_yearMth).ToList();
                        if (_currList != null) {
                            pFxRate_HKD = _currList.Where(x => x.wCurrCode == "HKD" && x.wToCurrCode == "HKD").Select(s => s.wFxRateDivideDaily).FirstOrDefault() ?? 0;
                            pFxRate_CNY = _currList.Where(x => x.wCurrCode == "CNY" && x.wToCurrCode == "HKD").Select(s => s.wFxRateDivideDaily).FirstOrDefault() ?? 0;
                            pFxRate_PHP = _currList.Where(x => x.wCurrCode == "PHP" && x.wToCurrCode == "HKD").Select(s => s.wFxRateDivideDaily).FirstOrDefault() ?? 0;
                            pFxRate_AUD = _currList.Where(x => x.wCurrCode == "AUD" && x.wToCurrCode == "HKD").Select(s => s.wFxRateDivideDaily).FirstOrDefault() ?? 0;
                            pFxRate_KRW = _currList.Where(x => x.wCurrCode == "KRW" && x.wToCurrCode == "HKD").Select(s => s.wFxRateDivideDaily).FirstOrDefault() ?? 0;
                            pFxRate_USD = _currList.Where(x => x.wCurrCode == "USD" && x.wToCurrCode == "HKD").Select(s => s.wFxRateDivideDaily).FirstOrDefault() ?? 0;
                        }

                        List<GetAgentPointExp_V2Result> _AgentPointExp_V2Result = new List<GetAgentPointExp_V2Result>();
                        _AgentPointExp_V2Result = _dc.GetAgentPointExp_V2(_yearMth, pRt.wAgentCodeIn, "", ref _code, ref _msg).ToList();

                        _rtn.wOutstandingPoints =
                        _AgentPointExp_V2Result.Where(x => x.wCurrCode == "HKD" && x.wType == "SHARE_POINT_REMAIN").Sum(s => s.wAmount_Share).GetValueOrDefault() / ((pFxRate_HKD == 0) ? 1 : pFxRate_HKD) +
                        _AgentPointExp_V2Result.Where(x => x.wCurrCode == "CNY" && x.wType == "SHARE_POINT_REMAIN").Sum(s => s.wAmount_Share).GetValueOrDefault() / ((pFxRate_CNY == 0) ? 1 : pFxRate_CNY) +
                        _AgentPointExp_V2Result.Where(x => x.wCurrCode == "PHP" && x.wType == "SHARE_POINT_REMAIN").Sum(s => s.wAmount_Share).GetValueOrDefault() / ((pFxRate_PHP == 0) ? 1 : pFxRate_PHP) +
                        _AgentPointExp_V2Result.Where(x => x.wCurrCode == "AUD" && x.wType == "SHARE_POINT_REMAIN").Sum(s => s.wAmount_Share).GetValueOrDefault() / ((pFxRate_AUD == 0) ? 1 : pFxRate_AUD) +
                        _AgentPointExp_V2Result.Where(x => x.wCurrCode == "KRW" && x.wType == "SHARE_POINT_REMAIN").Sum(s => s.wAmount_Share).GetValueOrDefault() / ((pFxRate_KRW == 0) ? 1 : pFxRate_KRW) +
                        _AgentPointExp_V2Result.Where(x => x.wCurrCode == "USD" && x.wType == "SHARE_POINT_REMAIN").Sum(s => s.wAmount_Share).GetValueOrDefault() / ((pFxRate_USD == 0) ? 1 : pFxRate_USD);

                        decimal _totalNonSharePoint =
                        _AgentPointExp_V2Result.Where(x => x.wCurrCode == "HKD" && x.wType == "NON_SHARE_REMAIN").Sum(s => s.wAmount_NonShare).GetValueOrDefault() / ((pFxRate_HKD == 0) ? 1 : pFxRate_HKD) +
                        _AgentPointExp_V2Result.Where(x => x.wCurrCode == "CNY" && x.wType == "NON_SHARE_REMAIN").Sum(s => s.wAmount_NonShare).GetValueOrDefault() / ((pFxRate_CNY == 0) ? 1 : pFxRate_CNY) +
                        _AgentPointExp_V2Result.Where(x => x.wCurrCode == "PHP" && x.wType == "NON_SHARE_REMAIN").Sum(s => s.wAmount_NonShare).GetValueOrDefault() / ((pFxRate_PHP == 0) ? 1 : pFxRate_PHP) +
                        _AgentPointExp_V2Result.Where(x => x.wCurrCode == "AUD" && x.wType == "NON_SHARE_REMAIN").Sum(s => s.wAmount_NonShare).GetValueOrDefault() / ((pFxRate_AUD == 0) ? 1 : pFxRate_AUD) +
                        _AgentPointExp_V2Result.Where(x => x.wCurrCode == "KRW" && x.wType == "NON_SHARE_REMAIN").Sum(s => s.wAmount_NonShare).GetValueOrDefault() / ((pFxRate_KRW == 0) ? 1 : pFxRate_KRW) +
                        _AgentPointExp_V2Result.Where(x => x.wCurrCode == "USD" && x.wType == "NON_SHARE_REMAIN").Sum(s => s.wAmount_NonShare).GetValueOrDefault() / ((pFxRate_USD == 0) ? 1 : pFxRate_USD);

                        //OP#23539,消費計算機的問題，如果永利分Column的總數為負數，才需要加到餘額，否則不需要加
                        if (_totalNonSharePoint < 0) {
                            _rtn.wOutstandingPoints = _rtn.wOutstandingPoints + _totalNonSharePoint;
                        }

                        //OP#23539,消費計算機的問題,積分餘額為負數的時候，不需要改變積分餘額的數，改的是購物餘額，詳情看OP#18807
                        //if (_rtn.wOutstandingPoints < 0)
                        //    _rtn.wOutstandingPoints *= 0.8m;   //2018-08-29 OP#18807,當有剔卡外消費且積分餘額為負數時，需 *0.8

                        if (_rtn.wOutstandingPoints >= 0) {
                            _rtn.wOutstandingShoping = _rtn.wOutstandingPoints * 0.8m;   //2018-08-29 OP#18807,當積分餘額為正數時，需 *0.8
                        } else {
                            _rtn.wOutstandingShoping = _rtn.wOutstandingPoints;
                        }

                        //OP#37124, [新會籍] 手機Apps查數易上QR code 消費
                        decimal _aentCardLimit = 0;
                        _aentCardLimit = _dc.BTM_GetAgentCardLimit(pRt.wAgentCodeIn).FirstOrDefault().wAgentCardLimitAmt ?? 0;

                        _rtn.wOutstandingPoints = _rtn.wOutstandingPoints + _aentCardLimit;
                        _rtn.wOutstandingShoping = _rtn.wOutstandingShoping + _aentCardLimit;

                        if (_code == 0) {
                            _rtn.wCode = _code ?? 0;
                            _rtn.wMessage = "";
                        }
                    }

                } catch (Exception _ex) {
                    AcsUtils.WriteEvtLog("CheckExpense", _ex);
                    _rtn.wCode = 999;
                    _rtn.wMessage = _ex.Message;
                }
            }

            return Json(_rtn);
        }
    }
}