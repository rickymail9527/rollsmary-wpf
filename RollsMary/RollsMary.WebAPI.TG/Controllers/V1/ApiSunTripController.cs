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
    }
}