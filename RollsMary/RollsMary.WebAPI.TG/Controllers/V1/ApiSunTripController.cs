using RollsMary.WebAPI.TG.DataContext;
using RollsMary.WebAPI.TG.Models;
using System;
using System.Collections.Generic;
using System.Configuration;
using System.Linq;
using System.Web.Http;
using System.Web.Http.Results;

namespace RollsMary.WebAPI.TG.Controllers.V1 {
    public class ApiSUNTripController : ApiController {
        public string __cs = ConfigurationManager.ConnectionStrings["RollsMaryConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["RollsMaryConnectionString"].ConnectionString;
        private string __errMsg = string.Empty;
        private string __msg = string.Empty;

        [HttpPost]
        public string GetVersion() {
            return "v1";
        }

        //    1.1 Get Point Balance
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