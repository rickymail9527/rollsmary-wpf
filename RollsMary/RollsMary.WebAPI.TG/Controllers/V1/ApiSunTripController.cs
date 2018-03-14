using Microsoft.AspNet.WebApi.Extensions.Compression.Server.Attributes;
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

        //1.1 SyncExpense
        [HttpPost]
        [Compression(Enabled = true)]
        public JsonResult<SyncExpenseRp> SyncExpense([FromBody] SyncExpenseRt pRt) {
            SyncExpenseRp _rp = new SyncExpenseRp();
            long? _rtnRowId = 0;
            int? _rtnErrCd = 0;
            string _rtnMsg = string.Empty;


            if (string.IsNullOrEmpty(pRt.agentCodeIn)) {
                _rp.wCode = 1000;
                _rp.wSuccess = false;
                _rp.wMessage = "ERR_REQUIRED_ATTR_MISSING";
            } else {
                //if (HttpContext.Current.IsDebuggingEnabled) {
                //    if (string.IsNullOrEmpty(__cs_API)) {
                //        __cs_API = ConfigurationManager.ConnectionStrings["RollsMary.Data.Properties.Settings.RollsMaryApiConnectionString"].ConnectionString;
                //    }
                //}

                try {
                    using (TGDataContext _dc = new TGDataContext(__cs)) {
                        _dc.SunTrip_SetExpTran(pRt.acsRowId, pRt.referenceNo, pRt.compNo, pRt.agentCodeIn, pRt.customerName, pRt.expenseDatetime, pRt.type.ToString(), pRt.unit, pRt.unitPrice, pRt.debitAmount, pRt.expenseAmount, pRt.remark, pRt.expCategory.ToString(), pRt.dataSource, ref _rtnRowId, ref _rtnErrCd, ref _rtnMsg);
                    }

                    if (_rtnErrCd == 0) {
                        _rp.wCode = 0;
                        _rp.wSuccess = true;
                        _rp.wMessage = "SUCCESS";
                        _rp.wAcsRowId = _rtnRowId ?? 0;
                        _rp.wDatetime = DateTime.UtcNow;
                    } else {
                        throw new Exception(_rtnMsg);
                    }
                } catch (Exception _ex) {
                    _rp.wCode = _rtnErrCd ?? 999;
                    _rp.wSuccess = false;
                    _rp.wMessage = _ex.Message;
                    _rp.wAcsRowId = 0;
                    _rp.wDatetime = DateTime.UtcNow;
                }
            }
            return Json(_rp);
        }

        //1.2 GetPointBalance
        [HttpPost]
        public JsonResult<GetPointBalanceRp> GetPointBalance([FromBody] GetPointBalanceRt pRt) {
            string _msg = "";
            int? _errCode = 0;

            GetPointBalanceRp _rtn = new GetPointBalanceRp();

            if (string.IsNullOrEmpty(pRt.pAgentCodeIn) || string.IsNullOrEmpty(pRt.pCurrCode)) {
                _rtn.wCode = 1000;
                _rtn.wSuccess = false;
                _rtn.wMessage = "ERR_REQUIRED_ATTR_MISSING";
            } else {
                try {
                    using (TGDataContext _dc = new TGDataContext(__cs)) {
                        SUNTrip_GetPointBalanceResult s = _dc.SUNTrip_GetPointBalance(pRt.pAgentCodeIn).ToList().FirstOrDefault();

                        List<GetAgentPointExp_V2Result> pLst = _dc.GetAgentPointExp_V2(s.wYearMth, s.wAgentCodeIn, "", ref _errCode, ref _msg).ToList();

                        if (pLst.Any(l => l.wType == "SHARE_POINT_REMAIN")) {
                            _rtn.wPoint = pLst.Where(p => p.wCurrCode == pRt.pCurrCode && p.wType == "SHARE_POINT_REMAIN").ToList().Sum(p => p.wAmount_Share) ?? 0;
                        } else {
                            _rtn.wPoint = 0;
                        }

                    }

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
        public TG_GetAgentBalLst GetAgentBal([FromBody] GetAgentBalRt pRt) {
            TG_GetAgentBalLst _rtn = new TG_GetAgentBalLst();
            List<TG_GetAgentBal> _list = new List<TG_GetAgentBal>();
            bool _isValid = true;
            try {
                //checking parameters
                if (pRt != null) {
                    if (pRt.pAgentCodeIn == null) {
                        _rtn.wMsgNo = 1;
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: AgentId;";
                        _isValid = false;
                    }
                } else if (pRt == null) {
                    _rtn.wMsgNo = 2;
                    _rtn.wSuccess = false;
                    _rtn.wMsg += "Missing All parameters;";
                    _isValid = false;
                }
                if (_isValid) {
                    using (TGDataContext _dc = new TGDataContext(__cs_API)) {
                        List<GetAgentByCodeInResult> _agentInfo = _dc.GetAgentByCodeIn(pRt.pAgentCodeIn).ToList();

                        if (_agentInfo.Count == 0) {
                            _rtn.wMsgNo = 3;
                            _rtn.wSuccess = false;
                            _rtn.wMsg += "Agent Not Found;";
                            _isValid = false;
                        } else {
                            List<TG_GetAgentBalResult> _resultLst = _dc.TG_GetAgentBal(pRt.pAgentCodeIn).ToList();

                            foreach (TG_GetAgentBalResult _m in _resultLst) {
                                _list.Add(new TG_GetAgentBal() {
                                    //  AgentId = _m.wAgentCodeIn,
                                    // Currency = _m.wCurrCode,
                                    Status = _m.wStatus,
                                    Amount = _m.wAmount,
                                    RemainTime = _m.wRemainTime ?? 0
                                });
                            }
                            _rtn.data = _list;
                            _rtn.wSuccess = true;
                            _rtn.wMsgNo = 0;
                            _rtn.wMsg = "";
                        }
                    }
                }

            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }
            return _rtn;
        }

        //1.4 GetAuthPermission 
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
                        _rtn.wLst = _dc.SUNTrip_GetAuthPermission(pRt.pAgentCodeIn, pRt.pAgentCodeInAuth).ToList();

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