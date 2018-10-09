using RollsMary.Share.Global;
using RollsMary.Share.Resources;
using RollsMary.WebAPI.BTM.DataContext;
using RollsMary.WebAPI.BTM.Models;
using RollsMary.WebAPI.BTM.Service;
using System;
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
            //Let wQRString to be byte array: AGENT_CODE | Card Code | AGENT_NAME || BTM_CARD_NO || RSA_TOKEN || agentCodeIn

            Share.Helper.SymCryptography _symCrpt = new Share.Helper.SymCryptography(Share.Helper.SymCryptography.ServiceProviderEnum.AES);
            _symCrpt.Salt = Share.Resources.DbLang.wSalt2;
            var _encryptedQRstring = Func.StringToCaseSensitive(_pRt.wQRString, false, '-').Replace("``a", "").Replace("``z", "").Replace(';', '=');
            string _decryptedQRString = _symCrpt.Decrypt(_encryptedQRstring);

            string[] parameters = _decryptedQRString.Split(new string[] { "||" }, StringSplitOptions.None);

            //string createdDateTimeStr = Share.Helper.API_Cryptography.Decrypt(__privateKey, parameters[3]);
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
                    if (createdDateTime.AddMinutes(5) < DateTime.UtcNow.AddHours(8)) {
                        _rtn.wCode = 20002001;
                        _rtn.wMessage = "QR code expired";
                    } else if (string.IsNullOrEmpty(parameters[4])) {
                        _rtn.wCode = 20002002;
                        _rtn.wMessage = "Missing AgentCodeIn";
                    } else {
                        using (BTMDataContext _dc = new BTMDataContext(__cs_API)) {
                            var result = _dc.GetAgentInfoByQR(long.Parse(parameters[4])).ToList();//use agent code to search agent info
                            if (result != null && result.Count() > 0) {
                                _rtn.wAgentCodeIn = result[0].wAgentCodeIn;
                                _rtn.wAgentCode = result[0].wAgentCode;
                                _rtn.wIdentity = result[0].wType;
                                _rtn.wAgentName = result[0].wCName;
                                _rtn.wCode = 1;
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
                        var result = _dc.GetBTMCheckExpense(pRt.wRequestId).FirstOrDefault();//use agent code to search agent info
                        //to be define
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
        public JsonResult<NotifyBTMExpenseRp> NotifyBTMExpense([FromBody] NotifyBTMExpenseRt pRt) {

            NotifyBTMExpenseRp _rtn = new NotifyBTMExpenseRp();

            if (pRt == null || !ModelState.IsValid) {
                _rtn.wCode = 0;
                _rtn.wMessage = "ERR_REQUIRED_ATTR_MISSING";

            } else {
                try {
                    using (BTMDataContext _dc = new BTMDataContext(__cs_API)) {
                        //to be define
                    }

                    _rtn.wCode = 1;
                    _rtn.wMessage = "Success";

                } catch (Exception _ex) {
                    AcsUtils.WriteEvtLog("NotifyBTMExpense", _ex);
                    _rtn.wCode = 999;
                    _rtn.wMessage = _ex.Message;
                }
            }

            return Json(_rtn);
        }
    }
}