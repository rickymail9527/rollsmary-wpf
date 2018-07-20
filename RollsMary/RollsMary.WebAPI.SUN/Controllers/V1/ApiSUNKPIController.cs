using AcsFabric.Data.Helper;
using RollsMary.Data.Infos.SMS;
using RollsMary.Data.RequestModels.SMS;
using Newtonsoft.Json;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.WebAPI.SUNKPI.Models;
using RollsMary.WebAPI.SUN.DataContext.SUNKPIDataContext;
using System;
using System.Collections.Generic;
using System.Configuration;
using System.Linq;
using System.Web.Http;
using System.Web.Http.Results;
using System.Xml.Linq;
using RollsMary.Share.Models;
using System.Transactions;

namespace RollsMary.WebAPI.SUN.Controllers.V1 {
    public class ApiSUNKPIController : ApiController {
        //write db
        public string __cs = ConfigurationManager.ConnectionStrings["RollsMaryConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["RollsMaryConnectionString"].ConnectionString;
        //readonly db
        public string __cs_API = ConfigurationManager.ConnectionStrings["RollsMaryApiConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["RollsMaryApiConnectionString"].ConnectionString;

        [HttpPost]
        public string GetVersion() {
            return "V1";
        }



        //1.2 GetAgentSummaryDetail
        [HttpPost]
        public JsonResult<GetAgentSummaryDetailRp> GetAgentSummaryDetail([FromBody]GetAgentSummaryDetailRt pRt) {
            GetAgentSummaryDetailRp _rp = new GetAgentSummaryDetailRp();
            List<GetAgentSummaryDetailDataModel> _rp_wLst = new List<GetAgentSummaryDetailDataModel>();

            try {
                using (var _dc = new SUNKPIDataContext(__cs_API)) {


                    _rp.wLst = _rp_wLst;
                }
                _rp.wCode = 0;
                _rp.wSuccess = true;
                _rp.wMessage = "";
            } catch (Exception e) {
                _rp.wCode = 999;
                _rp.wSuccess = false;
                _rp.wMessage = e.Message;
            }
            return Json(_rp);
        }




        //1.3 出M,回M,全部
        [HttpPost]
        public JsonResult<GetAgentMarkerRp> GetAgentMarker([FromBody]GetAgentMarkerRt pRt) {
            GetAgentMarkerRp _rp = new GetAgentMarkerRp();
            List<GetAgentMarkerDataModel> _rp_wLst = new List<GetAgentMarkerDataModel>();

            try {
                using (var _dc = new SUNKPIDataContext(__cs_API)) {
                    //List<SUNKPI_GetAgentInLostLstResult> _dataLst = _dc.SUNKPI_GetAgentInLostLst(pRt.pUsrID, pYearMth).ToList();

                    //foreach (SUNKPI_GetAgentInLostLstResult data in _dataLst) {

                    //}
                    GetAgentMarkerDataModel fakeData = new GetAgentMarkerDataModel() {
                        wAgentCodeIn = "1000031235",
                        wAgentCode_Display = "(AA) 001組 9999",
                        wAgentCName = "戶口姓名AA9999",
                        wAgentNickName = "Agent Nick NameAA2",
                        wRefNo = "405145",
                        wAmount = 50000,
                        wAmountHKD = 80000,
                        wCurrCode = "HKD",
                        wCurMthSetAmt = 10000,
                        wCurMthSetAmtHKD = 80000,
                        wOutStandingAmt = 5000,
                        wOutStandingAmtHKD = 40000,
                        wCheckOutDateTime = DateTime.Now,
                        wLatestReturnDateTime = DateTime.Now,
                        wStatus = "A"
                        //wIsCurMthIOU = "Y",
                        //wIsCurMthRTN = "N"
                    };
                    _rp_wLst.Add(fakeData);
                    _rp.wLst = _rp_wLst;
                }
                _rp.wCode = 0;
                _rp.wSuccess = true;
                _rp.wMessage = "";
            } catch (Exception e) {
                _rp.wCode = 999;
                _rp.wSuccess = false;
                _rp.wMessage = e.Message;
            }
            return Json(_rp);
        }

        //1.4 入場,無入場,流失
        [HttpPost]
        public JsonResult<GetAgentInLostRp> GetAgentInLost([FromBody]GetAgentInLostRt pRt) {
            GetAgentInLostRp _rp = new GetAgentInLostRp();
            List<GetAgentInLostDataModel> _rp_LstIn = new List<GetAgentInLostDataModel>();
            List<GetAgentInLostDataModel> _rp_LstNotIn = new List<GetAgentInLostDataModel>();
            List<GetAgentInLostDataModel> _rp_LstLost = new List<GetAgentInLostDataModel>();

            try {
                using (var _dc = new SUNKPIDataContext(__cs_API)) {
                    //string pYearMth = DateTime.Now.Year.ToString() + DateTime.Now.Month.ToString("00");
                    List<SUNKPI_GetAgentInLostLstResult> _dataLst =  _dc.SUNKPI_GetAgentInLostLst(pRt.pUsrID, pRt.pYearMth).ToList();

                    foreach (SUNKPI_GetAgentInLostLstResult data in _dataLst) {
                        if (data.wIsLost == "Y") {
                            _rp_LstLost.Add(data.CastWithPropertyNames<GetAgentInLostDataModel>());
                        }
                        if (data.wIsCurMth == "Y") {
                            _rp_LstIn.Add(data.CastWithPropertyNames<GetAgentInLostDataModel>());
                        }
                        else if (data.wIsCurMth == "N") {
                            _rp_LstNotIn.Add(data.CastWithPropertyNames<GetAgentInLostDataModel>());
                        }
                    }
                    _rp.wLst_In = _rp_LstIn;
                    _rp.wLst_NotIn = _rp_LstNotIn;
                    _rp.wLst_Lost = _rp_LstLost;
                }
                _rp.wCode = 0;
                _rp.wSuccess = true;
                _rp.wMessage = "";
            } catch (Exception e) {
                _rp.wCode = 999;
                _rp.wSuccess = false;
                _rp.wMessage = e.Message;
            }
            return Json(_rp);
        }

       




    }

}