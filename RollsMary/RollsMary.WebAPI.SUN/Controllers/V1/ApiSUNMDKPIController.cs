using RollsMary.Share;
using RollsMary.WebAPI.SUN.DataContext.SUNMDKPIDataContext;
using RollsMary.WebAPI.SUNMDKPI.Models;
using System;
using System.Collections.Generic;
using System.Configuration;
using System.Linq;
using System.Web.Http;
using System.Web.Http.Results;

namespace RollsMary.WebAPI.SUN.Controllers.V1 {
    public class ApiSUNMDKPIController : ApiController {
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
                using (var _dc = new SUNMDKPIDataContext(__cs_API)) {

                    GetAgentSummaryDetailDataModel fakeData = new GetAgentSummaryDetailDataModel() {
                        wTotalCommAmt = 100,
                        wCommM_Rate = 100,
                        wCommM_Amt = 200,
                        wCommM_Win_Amt = 200,
                        wCommM_Loss_Amt = 10,
                        wCommC_Rate = 300,
                        wCommC_Amt = 300,
                        wCommC_Win_Amt = 400,
                        wCommC_Loss_Amt = 200,
                        wTotalSettleMRate = 5,
                        wMarkerAmt = 600,
                        wSettleMarkerAmt = 700,
                        wTotalActiveRate = 2000,
                        wActiveRate = 5,
                        wActiveCount = 6,
                        wLossRate = 9,
                        wLossCount = 10,
                        wAgentCount = 10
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




        //1.3 出M,回M,全部
        [HttpPost]
        public JsonResult<GetAgentMarkerRp> GetAgentMarker([FromBody]GetAgentMarkerRt pRt) {
            GetAgentMarkerRp _rp = new GetAgentMarkerRp();
            List<GetAgentMarkerDataModel> _rp_wLst = new List<GetAgentMarkerDataModel>();

            try {
                using (var _dc = new SUNMDKPIDataContext(__cs_API)) {
                    List<SUNKPI_GetMarkerListResult> _dataLst = _dc.SUNKPI_GetMarkerList(pRt.pUsrID, pRt.pYearMth).ToList();

                    foreach (SUNKPI_GetMarkerListResult data in _dataLst) {


                        GetAgentMarkerDataModel Data = new GetAgentMarkerDataModel() {
                            wAgentCodeIn = data.wAgentCodeIn,
                            wAgentCode_Display = data.wAgentCode_Display,
                            wAgentCName = data.wAgentCName,
                            wAgentNickName = data.wAgentNickName,
                            wRefNo = data.wRefNo,
                            wAmount = data.wAmount ?? 0,
                            wAmountHKD = data.wAmountHKD ?? 0,
                            wCurrCode = data.wCurrCode,
                            wCurMthSetAmt = data.wCurMthSetAmt ?? 0,
                            wCurMthSetAmtHKD = data.wCurMthSetAmtHKD ?? 0,
                            wOutStandingAmt = data.wOutStandingAmt ?? 0,
                            wOutStandingAmtHKD = data.wOutStandingAmtHKD ?? 0,
                            wCheckOutDateTime = data.wCheckOutDateTime,
                            wLatestReturnDateTime = data.wLatestReturnDateTime,
                            wStatus = data.wStatus.ToString(),
                            wIsCurMthIOU = data.wIsCurMthIOU,
                            wIsCurMthRTN = data.wIsCurMthRTN
                        };
                        _rp_wLst.Add(Data);
                    }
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
                using (var _dc = new SUNMDKPIDataContext(__cs_API)) {
                    //string pYearMth = DateTime.Now.Year.ToString() + DateTime.Now.Month.ToString("00");
                    List<SUNKPI_GetAgentInLostLstResult> _dataLst = _dc.SUNKPI_GetAgentInLostLst(pRt.pUsrID, pRt.pYearMth).ToList();

                    foreach (SUNKPI_GetAgentInLostLstResult data in _dataLst) {
                        if (data.wIsLost == "Y") {
                            _rp_LstLost.Add(data.CastWithPropertyNames<GetAgentInLostDataModel>());
                        }
                        if (data.wIsCurMth == "Y") {
                            _rp_LstIn.Add(data.CastWithPropertyNames<GetAgentInLostDataModel>());
                        } else if (data.wIsCurMth == "N") {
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