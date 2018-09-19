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

        //private const string __publicKey = "BgIAAACkAABSU0ExAAQAAAEAAQBHpmHGiJOnYAdxpvGJOEYw39WQwHFWtjAlEki+qS9KmDuaF/K4blZHpN3Woa9Q9YQgqF5XPon+J63Kdwpa8PDOy8m1z3u8NhToOJ7A4p8yMAhC+DBSaOcAMIhqCtfQsyiIN5sSQEUDRs5Qb1NnovD1W4nJn4BrblZ0ibXSnr6gqw=="
        private const string __privateKey = "BwIAAACkAABSU0EyAAQAAAEAAQBHpmHGiJOnYAdxpvGJOEYw39WQwHFWtjAlEki+qS9KmDuaF/K4blZHpN3Woa9Q9YQgqF5XPon+J63Kdwpa8PDOy8m1z3u8NhToOJ7A4p8yMAhC+DBSaOcAMIhqCtfQsyiIN5sSQEUDRs5Qb1NnovD1W4nJn4BrblZ0ibXSnr6gq7HBIOr6aXZ5y1cm2MQXnCSbOFipS4PqhFtRZxbxU71kmUrhp9KWga+4YUY3aACZllVZyG2wrhf8LJjWSQwd3dt3rTO48BrYMELLTZzP1EoZ9eMNabclVLfGlog0hcZlL3cwRpY8QNpKpNniUd5oyI8FHKjeVzdh1JVHmuQxFdbHUWZxMLeXGQN3Wg983CtPc/hhB3PaInLFH9/UU3wwEQsxaTv2hgdKuUaMjGJkktBKAeIJD2U8sH62j0gt52Z2pGWAq2pQMkuN95xnE+V3XYPftArnRyhN0e4rK96f9LA2WjOVUkNE8WweDl21k6F/4xeB3/zHpqyI9i4H5MQYWVmiMIcBU4da5xPKGSaG8FO8Huh7xFJjzBGwv+lxC0UApK8qNT7n1na7lCoFDL/nqsXEONVBRGGhEG19JRqt9sEkoeWp0qzJG76vb1eT3EbTXq06p+uM8QNaU5tn+NYYNz5wUzVPyvhfk904a6fUG7hV3tOm9V8VG3vntN/hAPhXLF7VzTqklkwUFVkEaya70SCEeqOTKQo0czJJOxW9FuFDHvcH/b569e/JPrGPeqJdrQemypaGDIuLOkMA69n94Fc=";

        [HttpPost]
        public JsonResult<GetAgentInfoByQRRp> GetAgentInfoByQR([FromBody] GetAgentInfoByQRRt _pRt) {
            //Let wQRString to be byte array: AGENT_CODE | | AGENT_NAME | | BTM_CARD_NO || RSA_TOKEN

            Share.Helper.SymCryptography _symCrpt = new Share.Helper.SymCryptography(Share.Helper.SymCryptography.ServiceProviderEnum.AES);
            _symCrpt.Salt = Share.Resources.DbLang.wSalt2;
            var _encryptedQRstring = Func.StringToCaseSensitive(_pRt.wQRString, false, '-').Replace("``a", "").Replace("``z", "").Replace(';', '=');
            string _decryptedQRString = _symCrpt.Decrypt(_encryptedQRstring);

            string[] parameters = _decryptedQRString.Split(new string[] { "||" }, StringSplitOptions.None);

            //string createdDateTimeStr = Share.Helper.API_Cryptography.Decrypt(__privateKey, parameters[3]);
            DateTime createdDateTime = Convert.ToDateTime(parameters[3]);

            GetAgentInfoByQRRp _rtn = new GetAgentInfoByQRRp();

            if (_pRt == null || !ModelState.IsValid) {
                _rtn.wCode = 0;
                _rtn.wMessage = "ERR_REQUIRED_ATTR_MISSING";

            } else {
                try {
                    if (createdDateTime.AddMinutes(5) < DateTime.UtcNow.AddHours(8)) {
                        _rtn.wCode = 0;
                        _rtn.wMessage = "QR code expired";
                    } else {
                        using (BTMDataContext _dc = new BTMDataContext(__cs_API)) {
                            var result = _dc.GetAgentInfoByQR(parameters[0]).FirstOrDefault();//use agent code to search agent info
                            if (result != null) {
                                _rtn.wAgentCodeIn = result.wAgentCodeIn;
                                _rtn.wAgentCode = result.wAgentCode;
                                _rtn.wIdentity = result.wType;
                                _rtn.wAgentName = result.wCName;
                                _rtn.wCode = 1;
                                _rtn.wMessage = "Success";
                            } else {
                                _rtn.wCode = 0;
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