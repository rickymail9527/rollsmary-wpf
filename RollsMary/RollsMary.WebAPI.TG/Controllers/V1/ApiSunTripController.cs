using RollsMary.Data.DataContext.WebApiContext;
using RollsMary.Data.Infos.WebApi;
using RollsMary.WebAPI.TG.DataContext;
using RollsMary.WebAPI.TG.Models;
using System;
using System.Collections.Generic;
using System.Configuration;
using System.Web.Http;
using System.Web.Http.Results;

namespace RollsMary.WebAPI.TG.Controllers.V1 {
    public class ApiSunTripController : ApiController {

        WebApiInfo _webApiInfo = new WebApiInfo();
        private string __errMsg = string.Empty;
        private int? __errNo = 0;
        private string __msg = string.Empty;
        private int? __codeNo = 0;

        //write db        
        public string __cs = ConfigurationManager.ConnectionStrings["RollsMaryConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["RollsMaryConnectionString"].ConnectionString;
        //readonly db
        public string __cs_API = ConfigurationManager.ConnectionStrings["RollsMaryApiConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["RollsMaryApiConnectionString"].ConnectionString;

        [HttpPost]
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
                try {
                    using (TGDataContext _dc = new TGDataContext(__cs_API)) {
                        _dc.SunTrip_SetExpTran(pRt.acsRowId, pRt.referenceNo, pRt.compNo, pRt.agentCodeIn, pRt.customerName, pRt.expenseDatetime, pRt.type.ToString(), pRt.unit, pRt.unitPrice, pRt.debitAmount, pRt.expenseAmount, pRt.remark, pRt.expCategory.ToString(), pRt.dataSource, ref _rtnRowId, ref _rtnErrCd, ref _rtnMsg);
                    }

                    _rp.wCode = 0;
                    _rp.wSuccess = true;
                    _rp.wMessage = "";

                } catch (Exception _ex) {
                    _rp.wCode = 999;
                    _rp.wSuccess = false;
                    _rp.wMessage = _ex.Message;
                    _rp.wAcsRowId = _rtnRowId ?? 0;
                    _rp.wDatetime = DateTime.UtcNow;
                }
            }
            return Json(_rp);
        }

        //1.2 Get AgentBal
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
                    List<GetAgentByCodeInResult> _agentInfo = _webApiInfo.GetAgentByCodeIn(pRt.pAgentCodeIn);
                    if (_agentInfo.Count == 0) {
                        _rtn.wMsgNo = 3;
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Agent Not Found;";
                        _isValid = false;
                    } else {
                        List<TG_GetAgentBalResult> _resultLst = _webApiInfo.TG_GetAgentBal(new Data.RequestModels.WebApi.TG_GetAgentBalRt() { AgentId = pRt.pAgentCodeIn }, ref __errMsg);

                        foreach (TG_GetAgentBalResult _m in _resultLst) {
                            _list.Add(new TG_GetAgentBal() {
                                //  AgentId = _m.wAgentCodeIn,
                                // Currency = _m.wCurrCode,
                                Status = _m.wStatus,
                                Amount = _m.wAmount ?? 0,
                                RemainTime = _m.wRemainTime ?? 0
                            });
                        }
                        _rtn.data = _list;
                        _rtn.wSuccess = true;
                        _rtn.wMsgNo = 0;
                        _rtn.wMsg = "";
                    }
                }

            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }
            return _rtn;
        }
    }
}