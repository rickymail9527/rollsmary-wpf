using Microsoft.AspNet.WebApi.Extensions.Compression.Server.Attributes;
using RollsMary.WebAPI.TG.DataContext;
using RollsMary.WebAPI.TG.Models;
using System;
using System.Configuration;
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
                    using (TGDataContext _dc = new TGDataContext(__cs_API)) {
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
    }
}