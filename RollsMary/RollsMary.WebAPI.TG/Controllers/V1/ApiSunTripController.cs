using RollsMary.WebAPI.TG.DataContext;
using RollsMary.WebAPI.TG.Models;
using System;
using System.Collections.Generic;
using System.Configuration;
using System.Linq;
using System.Web.Http;
using System.Web.Http.Results;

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
            //OP#19654 加入新API: 1.4	Get Auth Permission_New
            //欄位要求參考20180612 - SUN Trip_API_v4.docx   * Related to: *OP#19652
            string _msg = "";
            int? _errCode = 0;
            GetAuthAccessRp _rtn = new GetAuthAccessRp();

            if (string.IsNullOrWhiteSpace(pRt.pAgentCodeIn) || string.IsNullOrWhiteSpace(pRt.pAgentCodeInAuth)) {
                _rtn.wCode = 1000;
                _rtn.wSuccess = false;
                _rtn.wMessage = "ERR_REQUIRED_ATTR_MISSING";
            } else {
                try {
                    DateTime? expDate = null;             
                    
                    using (TGDataContext _dc = new TGDataContext(__cs_API)) {
                        _rtn.wLst = _dc.SUNTrip_GetAuthAccess(pRt.pAgentCodeInAuth, pRt.pAgentCodeIn, pRt.pDialCode, pRt.pTel, ref expDate,ref _msg,ref _errCode).ToList();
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

        //1.5	GetAgentCommission 
        [HttpPost]
        public JsonResult<GetAgentCommissionRp> GetAgentCommission([FromBody] GetAgentCommissionRt pRt) {
            //OP#19654 加入新API: 1.5	Get Auth Permission_New
            //欄位要求參考20180612 - SUN Trip_API_v4.docx   * Related to: *OP#19670
            string _msg = "";
            int? _errCode = 0;
            GetAgentCommissionRp _rtn = new GetAgentCommissionRp();

            if (string.IsNullOrWhiteSpace(pRt.pAgentCodeIn)) {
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
    }
}