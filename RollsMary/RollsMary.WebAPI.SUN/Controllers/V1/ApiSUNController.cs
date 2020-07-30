using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Configuration;
using System.Data.Linq;
using System.Drawing;
using System.Linq;
using System.Threading.Tasks;
using System.Web;
using System.Web.Http;
using System.Web.Http.Results;
using System.Xml.Linq;
using AcsFabric.Data.Helper;
using Newtonsoft.Json;
using RollsMary.Data;
using RollsMary.Data.Infos.WebApi;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using RollsMary.WebAPI.SUN.DataContext.SUN_SUNERPDataContext;
using RollsMary.WebAPI.SUN.DataContext.SUNCRMDataContext;
using RollsMary.WebAPI.SUN.DataContext.SUNDataContext;
using RollsMary.WebAPI.SUN.Models;
using RollsMary.WebAPI.SUN.Models.ApiSUN.RequestModels;
using RollsMary.WebAPI.SUN.Models.ApiSUN.ResponseModels;
using RollsMary.WebAPI.SUN.Models.ApiSUNCRM;
using RollsMary.WebAPI.SUN.Models.RequestModels;
using RollsMary.WebAPI.SUN.Models.ResponseModels.SUNPOS;
using GetAgentByCodeInResult = RollsMary.WebAPI.SUN.DataContext.SUNDataContext.GetAgentByCodeInResult;

namespace RollsMary.WebAPI.SUN.Controllers.V1 {
    public class ApiSUNController : ApiController {
        WebApiInfo _webApiInfo = new WebApiInfo();
        private string __errMsg = string.Empty;
        private int? __errNo = 0;
        private decimal __amtBase = 10000;
        NameValueCollection __valCollect = new NameValueCollection();

        public static string __cs = ConfigurationManager.ConnectionStrings["RollsMaryConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["RollsMaryConnectionString"].ConnectionString;
        public static string __cs_rpt = ConfigurationManager.ConnectionStrings["RollsMaryRptConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["RollsMaryRptConnectionString"].ConnectionString;
        public static string __cs_api = ConfigurationManager.ConnectionStrings["RollsMaryApiConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["RollsMaryApiConnectionString"].ConnectionString;
        public static string __cs_sunerp = ConfigurationManager.ConnectionStrings["SUNERPConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["SUNERPConnectionString"].ConnectionString;
        public static string __cs_api_sunerp = ConfigurationManager.ConnectionStrings["SUNERPApiConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["SUNERPApiConnectionString"].ConnectionString;
        public static string __cs_rpt_sunerp = ConfigurationManager.ConnectionStrings["SUNERPRptConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["SUNERPRptConnectionString"].ConnectionString;
        //private const string __publickey_BTM = "BgIAAACkAABSU0ExAAQAAAEAAQB9E4Jxn3kSwDlpAtwvhanHXckMzmefIP0Aa/niokISCu+uoGcnBeR3Uy4yA7jxEDS/remmf//d15LRRRb1gYm2s0t+gDe+WnZ/1etQevau8ckeD0WObWVI+bNFgXNSsTQPf/50/r4T4zDH2XdwyeQsyKS/QC6SQAPUEuTRtQMK0w==";
        //private const string __privatekey_BTM = "BwIAAACkAABSU0EyAAQAAAEAAQB9E4Jxn3kSwDlpAtwvhanHXckMzmefIP0Aa/niokISCu+uoGcnBeR3Uy4yA7jxEDS/remmf//d15LRRRb1gYm2s0t+gDe+WnZ/1etQevau8ckeD0WObWVI+bNFgXNSsTQPf/50/r4T4zDH2XdwyeQsyKS/QC6SQAPUEuTRtQMK06d5MpeSrIiRObIFLM6t/2Eh7hHciwcrWr0RCSANm2li83cZ7B/YRczXCExmcYCfU/DSBHpAtDWxFlr/9bdFBfg75kwORObPpnFDDVslEjeQlrjJJKYem6cFvCVwhd69ocEajaVgY2ilSjfLcAopAoXxJdwifbNV3bEuj2OCKNTZyQ8sAnTp6Eu4FFHV1eEncNwmw24yBT/ZaToe/8ZyNRgByVX4NlgatfZ4IRJMhI4660/vg/7WBDPzWLyhXko/03PQCrC3Q7LjBdXY0E2vAsTKgXpjP4aIdhv5lv429dP6XMY3cz410EH17NmXyZLICCr/ZLaDkEIykYTN6iq8S2+YXgx6O+YuazPwegCzu8fxeyjLJYzC6ndJsVrKxHKREnTw6F30//9sNf/g3Wdub4eXbh0iSk3kq25CVN//Zp2L7cdvj2HsEI82F/LVaC2SlSRMg+h0dIjptEdnBSXpvFQMqNpjDPVSTng+Fr9QDZB0fBKaUhzx4Rqq8kYOHCZNmTP2OTAUrYhi/a/QYT5X6P9YK0AtH3oglmCg584ElzQidrgl3hPzP1DF5x8mfFDewThrnGu5bMNYY5kAFOq00Jo=";


        public SUNDataContext _dc = new SUNDataContext(__cs);
        public SUNDataContext _dc_api = new SUNDataContext(__cs_api);
        public SUNDataContext _dc_api_sunerp = new SUNDataContext(__cs_api_sunerp);
        public SUNDataContext _dc_rpt_sunerp = new SUNDataContext(__cs_rpt_sunerp);

        public SUN_SUNERPDataContext _dc_sun_sunerp = new SUN_SUNERPDataContext(__cs_sunerp);
        public SUN_SUNERPDataContext _dc_api_sun_sunerp = new SUN_SUNERPDataContext(__cs_api_sunerp);
        public SUN_SUNERPDataContext _dc_rpt_sun_sunerp = new SUN_SUNERPDataContext(__cs_rpt_sunerp);



        public static NLog.Logger _Log = NLog.LogManager.GetCurrentClassLogger();

        public SUNCRMDataContext _dc_CRM = new SUNCRMDataContext(__cs_api);


        public bool CheckActiveYearMth(string pYearMth, ref string pOutYearMth, ref string pMsg) {
            bool IsActive = true;
            if (string.IsNullOrEmpty(pYearMth) || pYearMth == ((DateTime.UtcNow.AddHours(8)).ToString("yyyyMM"))
                || pYearMth == ((DateTime.UtcNow.AddHours(8)).AddMonths(-1).ToString("yyyyMM"))
                || pYearMth == ((DateTime.UtcNow.AddHours(8)).AddMonths(-2).ToString("yyyyMM"))
                ) {
                IsActive = true;
                pMsg = "";
            } else {
                pOutYearMth = ((DateTime.UtcNow.AddHours(8)).ToString("yyyyMM"));
                pMsg = "只提供本月及兩個月前之記錄查緝";
                IsActive = false;
            }
            return IsActive;
        }

        public bool CheckDateTime(DateTime? pDatetime, ref DateTime pOutDateTime, ref string pMsg) {
            bool IsActive = true;
            if (pDatetime >= (DateTime.Parse(DateTime.Now.AddMonths(-2).ToString("yyyy-MM-01")))) {
                IsActive = true;
                pMsg = "";
            } else {
                pOutDateTime = ((DateTime.UtcNow.AddHours(8)));
                pMsg = "只提供本月及兩個月前之記錄查緝";
                IsActive = false;
            }
            return IsActive;
        }

        public bool CheckDateTime(DateTime? pDatetime, DateTime? pToDateTime, ref DateTime pOutDateTime, ref DateTime pOutToDateTime, ref string pMsg) {
            bool IsActive = true;
            pOutDateTime = pDatetime ?? (DateTime.UtcNow.AddHours(8));
            if (pDatetime >= (DateTime.Parse(DateTime.Now.AddMonths(-2).ToString("yyyy-MM-01")))) {

                IsActive = true;
                pMsg = "";

            } else {
                if (pToDateTime >= (DateTime.Parse(DateTime.Now.AddMonths(-2).ToString("yyyy-MM-01")))) {
                    IsActive = true;
                    pMsg = "";
                    pOutDateTime = pToDateTime ?? ((DateTime.UtcNow.AddHours(8)));
                    pOutToDateTime = pToDateTime ?? ((DateTime.UtcNow.AddHours(8)));
                } else {
                    pOutToDateTime = ((DateTime.UtcNow.AddHours(8)));
                    pOutDateTime = ((DateTime.UtcNow.AddHours(8)));
                    IsActive = false;
                }
                pMsg = "只提供本月及兩個月前之記錄查緝";
            }
            return IsActive;
        }

        public bool CheckReportDateTime(DateTime? pDatetime, DateTime? pToDateTime, ref DateTime pOutDateTime, ref DateTime pOutToDateTime, ref string pMsg) {
            bool IsActive = false;
            pOutDateTime = pDatetime ?? (DateTime.UtcNow.AddHours(8));
            pOutToDateTime = pToDateTime ?? (DateTime.UtcNow.AddHours(8));
            if (pDatetime >= (DateTime.Parse(DateTime.Now.AddMonths(-2).ToString("yyyy-MM-01")))) {
                IsActive = true;
                pMsg = "";

            } else {
                if (pToDateTime >= (DateTime.Parse(DateTime.Now.AddMonths(-2).ToString("yyyy-MM-01")))) {
                    IsActive = true;
                    pMsg = "";
                    pOutDateTime = DateTime.Parse(DateTime.Now.AddMonths(-2).ToString("yyyy-MM-01"));
                    pOutToDateTime = pToDateTime ?? ((DateTime.UtcNow.AddHours(8)));
                } else {
                    pOutToDateTime = ((DateTime.UtcNow.AddHours(8)));
                    pOutDateTime = ((DateTime.UtcNow.AddHours(8)));
                }
                pMsg = "只提供本月及兩個月前之記錄查緝";
            }
            return IsActive;

        }

        [HttpPost]
        public string GetVersion() {
            return "v1";
        }


        // 1.1   Get Agent Summary (戶口概況)
        [HttpPost]
        public JsonResult<AgentSummaryLst> GetAgentSummary(string pData) {
            AgentSummaryLst _rtn = new AgentSummaryLst();
            List<AgentSummary> _list = new List<AgentSummary>();
            bool _isValid = true;
            try {
                GetAgentSummaryRt _rt = JsonConvert.DeserializeObject<GetAgentSummaryRt>(pData);

                //checking parameters
                if (_rt != null) {
                    if (String.IsNullOrEmpty(_rt.pAgentCodeIn)) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: agent_codein; ";
                        _isValid = false;
                    }
                    if (string.IsNullOrEmpty(_rt.pYearMth))
                        _rt.pYearMth = "";
                }

                string pOutYearMth = "";
                string pMsg = "";
                if (!CheckActiveYearMth(_rt.pYearMth, ref pOutYearMth, ref pMsg) && _rt.pType != "IOU") {
                    _rtn.wSuccess = true;
                    _rtn.wMsg += pMsg;
                    _rt.pYearMth = pOutYearMth;
                    return Json(_rtn);
                }

                if (_isValid) {
                    List<SUN_GetAgentSummaryResult> _resultLst = new List<SUN_GetAgentSummaryResult>();

                    _resultLst = _dc_api.SUN_GetAgentSummary(_rt.pAgentCodeIn, _rt.pYearMth, _rt.pType).ToList();


                    if (_resultLst == null || _resultLst.Count() == 0) {
                        _rtn.wSuccess = true;
                        _rtn.wMsg += "Record Not Found";
                        return Json(_rtn);
                    }

                    foreach (SUN_GetAgentSummaryResult _m in _resultLst) {
                        _list.Add(new AgentSummary() {
                            agent_codein = _m.wAgentCodeIn,
                            currency_code_TT = _m.wCurrCode_TT,
                            currency_code = _m.wCurrCode,
                            marker = _m.wIOU ?? 0,
                            marker_overdue = _m.wIOUOverdue ?? 0,
                            penalty_interest = _m.wIOUPenalty ?? 0,
                            saving_balance = _m.wChipB ?? 0,
                            savingbill_balance = _m.wChipI ?? 0,
                            monthly_deposit = _m.wMthInterestAmt ?? 0,
                            capital_deposit = _m.wCapitalAmt ?? 0,
                            rolling_self = _m.wRoll ?? 0,
                            rolling_sub = _m.wRollDnLvl ?? 0,
                            //  points_share = _m.wDrinkShare ?? 0,
                            //  points_nonshare = _m.wDrinkNonShare ?? 0,
                            //  points_bonus = _m.wBonusPoint ?? 0,
                            win_loss_self = _m.wWinLoss ?? 0,
                            win_loss_sub = _m.wWinLossDnLvl ?? 0,
                            //  expense = _m.wExp ?? 0,
                            freeze_deposit = _m.wHoldChipAmt ?? 0,
                            //  freeze_marker_total = _m.wFreezeAmtTotal ?? 0,
                            freeze_marker_self = _m.wFreezeAmt ?? 0,
                            //   freeze_marker_sub = _m.wFreezeAmtUnderLine ?? 0,
                            rolling_instant_self = _m.wRoll_Instant ?? 0,
                            rolling_instant_sub = _m.wRollDnLvl_Instant ?? 0,
                            type = _m.wType //2018-05-29 OP#19300  Feature [一熊API] 加返回轉碼數, 即出轉碼和上下數 A, B數Type
                        });
                    }

                    _rtn.data = _list;
                    _rtn.wSuccess = true;
                    _rtn.wMsg = "";
                }

            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }

            return Json(_rtn);
        }

        //1.2.1   Get Agent Rolling Detail (戶口概況- 轉碼明細) 
        //1.2.2   Get Agent Win Loss Detail(戶口概況-上下數明細)
        //1.2.3  Get Agent Rolling Detail (戶口概況- 即出轉碼明細)
        [HttpPost]
        public AgentSummaryDtlLst GetAgentSummaryDetail(string pData) {
            AgentSummaryDtlLst _rtn = new AgentSummaryDtlLst();
            List<AgentSummaryDtl> _list = new List<AgentSummaryDtl>();
            bool _isValid = true;
            try {

                SUN_AgentSummaryDetailRt _rp = JsonConvert.DeserializeObject<SUN_AgentSummaryDetailRt>(pData);

                //checking parameters
                if (_rp != null) {
                    if (String.IsNullOrEmpty(_rp.agent_codein)) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: agent_codein; ";
                        _isValid = false;
                    }
                    if (String.IsNullOrEmpty(_rp.show_type)) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: show_type; ";
                        _isValid = false;
                    }
                    if (string.IsNullOrEmpty(_rp.yearmth))
                        _rp.yearmth = "";

                }



                string pOutYearMth = "";
                string pMsg = "";


                if (!CheckActiveYearMth(_rp.yearmth, ref pOutYearMth, ref pMsg) && _rp.type != "IOU") {
                    _rtn.wSuccess = true;
                    _rtn.wMsg += pMsg;
                    _rp.yearmth = pOutYearMth;
                    return _rtn;
                }




                if (_isValid) {
                    List<SUN_GetAgentSummaryDetailResult> _resultLst = _dc_api_sunerp.SUN_GetAgentSummaryDetail(
                        _rp.agent_codein, _rp.currency_code, _rp.show_type, _rp.show_sub, _rp.yearmth, _rp.type
                        ).ToList();

                    if (_resultLst == null || _resultLst.Count() == 0) {
                        _rtn.wSuccess = true;
                        _rtn.wMsg += "Record Not Found";
                        return _rtn;
                    }
                    foreach (SUN_GetAgentSummaryDetailResult _m in _resultLst) {
                        _list.Add(new AgentSummaryDtl() {
                            agent_code = _m.wAgentCode,
                            agent_codein = _m.wAgentCodeIn,
                            agent_name = _m.wAgentCName,
                            currency_code_TT = _m.wCurrCode_TT,
                            currency_code = _m.wCurrCode,
                            currency_name = _m.wCurrCName,
                            amount = _m.wAmt ?? 0,
                            date = _m.wDate,
                            type = _m.wType//2018-05-28 OP#19300  Feature [一熊API] 加返回轉碼數, 即出轉碼和上下數 A, B數Type
                        });
                    }

                    _rtn.data = _list;
                    _rtn.wSuccess = true;
                    _rtn.wMsg = "";
                }

            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }

            return _rtn;
        }


        //1.4   Get Agent Card Balance (戶口結餘)
        [HttpPost]
        public AgentCardBalLst GetAgentCardBal(string pData) {
            List<AgentCardBal> _list = new List<AgentCardBal>();
            AgentCardBalLst _rtn = new AgentCardBalLst();
            bool _isValid = true;
            try {
                SUN_AgentCardBalRt _rp = JsonConvert.DeserializeObject<SUN_AgentCardBalRt>(pData);
                //checking parameters
                if (_rp != null) {
                    if (String.IsNullOrEmpty(_rp.agent_codein)) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: agent_codein; ";
                        _isValid = false;
                    }
                    if (string.IsNullOrEmpty(_rp.yearmth))
                        _rp.yearmth = "";
                }


                string pOutYearMth = "";
                string pMsg = "";
                if (!CheckActiveYearMth(_rp.yearmth, ref pOutYearMth, ref pMsg)) {
                    _rtn.wSuccess = true;
                    _rtn.wMsg += pMsg;
                    _rp.yearmth = pOutYearMth;
                    return _rtn;
                }



                if (_isValid) {
                    List<SUN_GetAgentCardBalResult> _resultLst = _dc_api.SUN_GetAgentCardBal(_rp.agent_codein, _rp.yearmth).ToList();
                    if (_resultLst == null || _resultLst.Count() == 0) {
                        _rtn.wSuccess = true;
                        _rtn.wMsg += "Record Not Found";
                        return _rtn;
                    }
                    foreach (SUN_GetAgentCardBalResult _m in _resultLst) {
                        _list.Add(new AgentCardBal() {
                            amount = _m.wAmount,
                            currency_code = _m.wCurrCode
                        });
                    }
                    _rtn.data = _list;
                    _rtn.wSuccess = true;
                    _rtn.wMsg = "";
                }

            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }

            return _rtn;
        }

        // 1.5   Get Agent Saving Details (戶口存咭明細)
        [HttpPost]
        public AgentSavingDetailLst GetAgentSavingDetail(string pData) {
            AgentSavingDetailLst _rtn = new AgentSavingDetailLst();
            List<AgentSavingDetail> _list = new List<AgentSavingDetail>();
            bool _isValid = true;
            try {
                SUN_AgentSavingDetailRt _rp = JsonConvert.DeserializeObject<SUN_AgentSavingDetailRt>(pData);

                //checking parameters
                if (_rp != null) {
                    if (String.IsNullOrEmpty(_rp.agent_codein)) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: agent_codein; ";
                        _isValid = false;
                    }
                    if (string.IsNullOrEmpty(_rp.yearmth))
                        _rp.yearmth = "";
                }

                string pOutYearMth = "";
                string pMsg = "";
                if (!CheckActiveYearMth(_rp.yearmth, ref pOutYearMth, ref pMsg)) {
                    _rtn.wSuccess = true;
                    _rtn.wMsg += pMsg;
                    _rp.yearmth = pOutYearMth;
                    return _rtn;
                }


                if (_isValid) {
                    List<SUN_GetAgentSavingDetailResult> _resultLst = _dc_api.SUN_GetAgentSavingDetail(_rp.agent_codein, _rp.currency_code, _rp.yearmth).ToList();
                    if (_resultLst == null || _resultLst.Count() == 0) {
                        _rtn.wSuccess = true;
                        _rtn.wMsg += "Record Not Found";
                        return _rtn;
                    }
                    foreach (SUN_GetAgentSavingDetailResult _m in _resultLst) {
                        _list.Add(new AgentSavingDetail() {
                            depositor_name = _m.wDepositorCName,
                            company_no_TT = _m.wCompNo_TT,
                            company_no = _m.wCompNo,
                            company_name = _m.wCompCName,
                            process_type_TT = _m.wActionCode_TT,
                            process_type_code = _m.wActionCode,
                            process_time = _m.wCurDateTime,
                            process_type = _m.wAction,
                            deposit_type_code_TT = _m.wStoreTypeCode_TT,
                            deposit_type_code = _m.wStoreTypeCode,
                            deposit_type = _m.wStoreDesc,
                            currency_code_TT = _m.wCurrCode_TT,
                            currency_code = _m.wCurrCode,
                            amount = _m.wCashChip,
                            balance = _m.wGrpTotAmt_Cash ?? 0,
                            update_by_name = _m.wUpdByCName,
                            remark = _m.wRemark
                        });
                    }
                    _rtn.data = _list;
                    _rtn.wSuccess = true;
                    _rtn.wMsg = "";
                }

            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }

            return _rtn;
        }

        // 1.6   Get Agent Expense Detail (戶口消費明細)
        [HttpPost]
        public AgentExpenseDetailLst GetAgentExpenseDetail(string pData) {
            AgentExpenseDetailLst _rtn = new AgentExpenseDetailLst();
            List<AgentExpenseDetail> _list = new List<AgentExpenseDetail>();
            bool _isValid = true;
            try {
                SUN_AgentExpenseDetailRt _rp = JsonConvert.DeserializeObject<SUN_AgentExpenseDetailRt>(pData);

                //checking parameters
                if (_rp != null) {
                    if (String.IsNullOrEmpty(_rp.agent_codein)) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: agent_codein; ";
                        _isValid = false;
                    }
                    // exp_type 可以選填 20180312
                    //if (String.IsNullOrEmpty(_rp.exp_type)) {
                    //    _rtn.wSuccess = false;
                    //    _rtn.wMsg += "Missing parameter: exp_type; ";
                    //    _isValid = false;
                    //}
                    if (string.IsNullOrEmpty(_rp.yearmth))
                        _rp.yearmth = "";
                }

                string pOutYearMth = "";
                string pMsg = "";
                if (!CheckActiveYearMth(_rp.yearmth, ref pOutYearMth, ref pMsg)) {
                    _rtn.wSuccess = true;
                    _rtn.wMsg += pMsg;
                    _rp.yearmth = pOutYearMth;
                    return _rtn;

                }

                if (_isValid) {
                    List<SUN_GetAgentExpenseDetailResult> _resultLst = _dc_api.SUN_GetAgentExpenseDetail(_rp.agent_codein, _rp.currency_code, _rp.yearmth, "").ToList();
                    if (_resultLst == null || _resultLst.Count() == 0) {
                        _rtn.wSuccess = true;
                        _rtn.wMsg += "Record Not Found";
                        return _rtn;
                    }
                    foreach (SUN_GetAgentExpenseDetailResult _m in _resultLst) {
                        _list.Add(new AgentExpenseDetail() {
                            process_time = _m.wCurDateTime,
                            customer_Name = _m.wCustName,
                            exp_type = _m.wExpType,
                            company_no_TT = _m.wCompNo_TT,
                            company_no = _m.wCompNo,
                            company_name = _m.wCompCName,
                            voucher_no = _m.wVoucherNo,
                            currency_code_TT = _m.wCurrCode_TT,
                            currency_code = _m.wCurrCode,
                            amount = _m.wAmount ?? 0,
                            expense_type_code_TT = _m.wExpTypeCode_TT,
                            expense_type_code = _m.wExpTypeCode,
                            expense_type = _m.wExpTypeDesc,
                            shop_name = _m.wShopName,
                            bonus_point_type_TT = _m.wBonusPtType_TT,
                            bonus_point_type = _m.wBonusPtType ?? 0,
                            cage_code_in_TT = _m.wCageCodeIn_TT,
                            cage_code_in = _m.wCageCodeIn,
                            cage_name = _m.wCageCName
                        });
                    }
                    _rtn.data = _list;
                    _rtn.wSuccess = true;
                    _rtn.wMsg = "";
                }

            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }

            return _rtn;
        }

        // 1.7  Get Agent Current Month Detail Summary (本月積分明細)
        [HttpPost]
        public AgentPointDtlByMthLst GetAgentPointDtlByMth(string pData, bool pIsUnitTestMode = false) {
            AgentPointDtlByMthLst _rtn = new AgentPointDtlByMthLst();
            List<AgentPointDtlByMth> _list = new List<AgentPointDtlByMth>();
            bool _isValid = true;
            try {
                SUN_AgentPointDtlByMthRt _rp = JsonConvert.DeserializeObject<SUN_AgentPointDtlByMthRt>(pData);
                List<SUN_GetAgentPointDtlByMthResult> _resultLst = null;


                //checking parameters
                if (_rp != null) {
                    if (String.IsNullOrEmpty(_rp.agent_codein)) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: agent_codein; ";
                        _isValid = false;
                    } else if (String.IsNullOrEmpty(_rp.currency_code)) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: currency_code; ";
                        _isValid = false;
                    } else if (_rp.points_type > 1) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Invalid parameter: points_type; ";
                        _isValid = false;
                    }

                    if (string.IsNullOrEmpty(_rp.yearmth))
                        _rp.yearmth = "";
                }

                string pOutYearMth = "";
                string pMsg = "";
                if (!CheckActiveYearMth(_rp.yearmth, ref pOutYearMth, ref pMsg)) {
                    _rtn.wSuccess = true;
                    _rtn.wMsg += pMsg;
                    _rp.yearmth = pOutYearMth;
                    return _rtn;

                }


                if (_isValid) {

                    //  string pMsg = "";
                    try {

                        //Call Month end sp to calculate

                        int? ErrCode = 0;

                        //string _yearMth = "";
                        if (string.IsNullOrEmpty(_rp.yearmth)) {
                            GetCompShiftResult _compShift = _dc_api.GetCompShift(10, "", "", 20, 1).OrderByDescending(q => q.wYear).ThenByDescending(q => q.wMonth).FirstOrDefault();
                            //_yearMth = _compShift.wYear + _compShift.wMonth;
                            _rp.yearmth = _compShift.wYear + _compShift.wMonth;
                        }

                        if (pIsUnitTestMode == false) {
                            MthEndInfoGenerate(_rp.yearmth, _rp.agent_codein, 1000000000, ref ErrCode, ref pMsg);
                        } else {
                            pMsg = "OK";
                        }

                        if (pMsg == "OK") {
                            pMsg = "";
                            _resultLst = _dc_api.SUN_GetAgentPointDtlByMth(_rp.agent_codein, _rp.yearmth, _rp.currency_code, _rp.points_type).ToList();
                            pMsg = "OK";
                        }

                    } catch (Exception _ex) {
                        pMsg = _ex.Message;
                        WriteEvtLog("SUN_GetAgentPointDtlByMth", _ex);
                        throw new Exception(_ex.Message);
                    }

                    if (_resultLst == null || _resultLst.Count() == 0) {
                        _rtn.wSuccess = true;
                        _rtn.wMsg += "Record Not Found";
                        return _rtn;
                    }
                    foreach (SUN_GetAgentPointDtlByMthResult _m in _resultLst) {
                        _list.Add(new AgentPointDtlByMth() {
                            company_no_TT = _m.wCompNo_TT,
                            company_no = _m.wCompNo,
                            company_name = _m.wCompCName,
                            agent_codein = _m.wAgentCodeIn,
                            agent_code = _m.wAgentCode,
                            agent_Name = _m.wAgentCName,
                            currency_code_TT = _m.wCurrCode_TT,
                            currency_code = _m.wCurrCode,
                            point_amount = _m.wDrinkAmt ?? 0,
                            rolling_amount = _m.wRollAmt ?? 0
                        });
                    }
                    _rtn.data = _list;
                    _rtn.wSuccess = true;
                    _rtn.wMsg = "";
                }

            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }

            return _rtn;
        }

        private void MthEndInfoGenerate(string pYearMth, string pAgentCodeIn, long pUpdBy, ref int? pErrCode, ref string pMsg) {
            try {

                _dc.CommandTimeout = 180;
                for (int i = 0; i < 10; i++) {
                    _dc.SetMthEndInfo(10, pYearMth, pAgentCodeIn, "", "H", "Y", "Y", "1", "ALL", 1, 0, null, pUpdBy, ref pErrCode, ref pMsg);
                    if (pMsg == "OK") {
                        break;
                    } else {
                        System.Threading.Thread.Sleep(5000);
                    }
                }

            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                WriteEvtLog("MthEndInfoGenerate", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public static void WriteEvtLog(string pSrc, Exception ex) {
            WriteEvtLog(string.Empty, pSrc, ex);
        }

        public static void WriteEvtLog(string pType, string pSrc, Exception ex) {
            try {
                WriteEvtLog(pType, pSrc, ex, "");
                // _Log.Fatal(ex);
            } catch (Exception _ex) {// can not wirte data to database
                try {

                    _Log.Fatal(_ex);
                } catch { }
            }
        }

        public static void WriteEvtLog(string pType, string pSrc, Exception ex, string pParam, int? bMainCompNo = null, int? pCompNo = null) {
            string _msg = String.Empty;
            int? _return = -1;
            try {
                pSrc = GetPrexString(pSrc, 30);
                pType = pType ?? string.Empty;
                pParam = pParam ?? string.Empty;
                string _exInfo = GetExceptionMsg(ex);
                string _info = pType + "\r\n" + _exInfo + "\r\n" + pParam;

                using (SUNDataContext _dc = new SUNDataContext(__cs)) {
                    _dc.WriteErrorLog(bMainCompNo ?? -1, pCompNo ?? -1, pSrc ?? string.Empty, _info, ref _return, ref _msg);
                }
            } catch (Exception) {// can not wirte data to database
            }

            try {
                _Log.Fatal(ex);
            } catch (Exception) {
            }
        }

        public static string GetPrexString(string pStr, int pSize) {
            try {
                if (string.IsNullOrEmpty(pStr) || pStr.Trim().Length <= pSize) {
                    return pStr;
                }
                return pStr.Trim().Substring(0, pSize);
            } catch (Exception _ex) {
                _Log.Fatal(_ex);
            }
            return string.Empty;
        }

        public static string GetExceptionMsg(Exception ex) {
            string _errMsg = string.Empty;
            try {
                _errMsg = (ex.Message ?? string.Empty) + Environment.NewLine + "-------" + Environment.NewLine + (ex.StackTrace ?? string.Empty);
                if (ex.InnerException != null) {
                    _errMsg += ex.InnerException.Message ?? string.Empty;
                    if (ex.InnerException.InnerException != null) {
                        _errMsg += ex.InnerException.InnerException.Message ?? string.Empty;
                        if (ex.InnerException.InnerException.InnerException != null) {
                            _errMsg += ex.InnerException.InnerException.InnerException.Message ?? string.Empty;
                        }
                    }
                }
            } catch (Exception subEx) {
                _errMsg = subEx.Message;
            }
            return _errMsg;
        }

        // 1.8 Get Agent B/F Point Detail Summary   累計積分狀況明細 
        [HttpPost]
        public AgentBFSummaryPointLst GetAgentBFPointSummary(string pData) {
            AgentBFSummaryPointLst _rtn = new AgentBFSummaryPointLst();
            List<AgentBFSummaryPoint> _list = new List<AgentBFSummaryPoint>();
            bool _isValid = true;
            try {
                SUN_AgentBFSummaryRt _rp = JsonConvert.DeserializeObject<SUN_AgentBFSummaryRt>(pData);

                //checking parameters
                if (_rp != null) {
                    if (String.IsNullOrEmpty(_rp.agent_codein)) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: agent_codein; ";
                        _isValid = false;
                    } else if (String.IsNullOrEmpty(_rp.currency_code)) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: currency_code; ";
                        _isValid = false;
                    } else if (_rp.points_type > 1) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Invalid parameter: points_type; ";
                        _isValid = false;
                    } else if (String.IsNullOrEmpty(_rp.expiry_type)) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Invalid parameter: expiry_type; ";
                        _isValid = false;
                    }
                    _rp.item_type = "DRINK";
                    if (string.IsNullOrEmpty(_rp.yearmth))
                        _rp.yearmth = "";

                }


                string pOutYearMth = "";
                string pMsg = "";
                if (!CheckActiveYearMth(_rp.yearmth, ref pOutYearMth, ref pMsg)) {
                    _rtn.wSuccess = true;
                    _rtn.wMsg += pMsg;
                    _rp.yearmth = pOutYearMth;
                    return _rtn;

                }



                if (_isValid) {

                    List<SUN_GetAgentBFSummaryResult> _resultLst = _dc_api.SUN_GetAgentBFSummary(
                        _rp.agent_codein, _rp.item_type, _rp.currency_code, _rp.points_type, _rp.expiry_type, _rp.yearmth, "").ToList();
                    if (_resultLst == null || _resultLst.Count() == 0) {
                        _rtn.wSuccess = true;
                        _rtn.wMsg += "Record Not Found";
                        return _rtn;
                    }
                    foreach (SUN_GetAgentBFSummaryResult _m in _resultLst) {
                        _list.Add(new AgentBFSummaryPoint() {
                            period = _m.wYearMth,
                            company_no_TT = _m.wCompNo_TT,
                            company_no = _m.wCompNo,
                            company_name = _m.wCompCName,
                            currency_code_TT = _m.wCurrCode_TT,
                            currency_code = _m.wCurrCode,
                            point_amount = _m.wBal ?? 0,
                            expiry_yearmth = _m.wExpirePeriod,
                            cage_code_in_TT = _m.wCageCodeIn_TT,
                            cage_code_in = _m.wCageCodeIn,
                            cage_name = _m.wCageCName
                        });
                    }
                    _rtn.data = _list;
                    _rtn.wSuccess = true;
                    _rtn.wMsg = "";
                }

            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }
            return _rtn;
        }

        // 1.9  Get Agent B/F Expense Detail Summary 欠前消費明細 
        [HttpPost]
        public AgentBFSummaryExpLst GetAgentBFExpenseSummary(string pData) {
            AgentBFSummaryExpLst _rtn = new AgentBFSummaryExpLst();
            List<AgentBFSummaryExp> _list = new List<AgentBFSummaryExp>();
            bool _isValid = true;
            try {
                SUN_AgentBFSummaryRt _rp = JsonConvert.DeserializeObject<SUN_AgentBFSummaryRt>(pData);

                //checking parameters
                if (_rp != null) {
                    if (String.IsNullOrEmpty(_rp.agent_codein)) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: agent_codein; ";
                        _isValid = false;
                    } else if (String.IsNullOrEmpty(_rp.currency_code)) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: currency_code; ";
                        _isValid = false;
                    } else if (_rp.points_type > 1) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Invalid parameter: points_type; ";
                        _isValid = false;
                    }
                    _rp.item_type = "BFEXP";
                    _rp.expiry_type = "";

                    if (string.IsNullOrEmpty(_rp.yearmth))
                        _rp.yearmth = "";
                }

                string pOutYearMth = "";
                string pMsg = "";
                if (!CheckActiveYearMth(_rp.yearmth, ref pOutYearMth, ref pMsg)) {
                    _rtn.wSuccess = true;
                    _rtn.wMsg += pMsg;
                    _rp.yearmth = pOutYearMth;
                    return _rtn;

                }


                if (_isValid) {
                    List<SUN_GetAgentBFSummaryResult> _resultLst = _dc_api.SUN_GetAgentBFSummary(
                        _rp.agent_codein, _rp.item_type, _rp.currency_code, _rp.points_type, _rp.expiry_type, _rp.yearmth, "").ToList();

                    if (_resultLst == null || _resultLst.Count() == 0) {
                        _rtn.wSuccess = true;
                        _rtn.wMsg += "Record Not Found";
                        return _rtn;
                    }
                    foreach (SUN_GetAgentBFSummaryResult _m in _resultLst) {
                        _list.Add(new AgentBFSummaryExp() {
                            period = _m.wYearMth,
                            exp_type = _m.wExpType,
                            company_no_TT = _m.wCompNo_TT,
                            company_no = _m.wCompNo,
                            company_name = _m.wCompCName,
                            currency_code_TT = _m.wCurrCode_TT,
                            currency_code = _m.wCurrCode,
                            amount = _m.wBal ?? 0,
                            cage_code_in_TT = _m.wCageCodeIn_TT,
                            cage_code_in = _m.wCageCodeIn,
                            cage_name = _m.wCageCName
                        });
                    }
                    _rtn.data = _list;
                    _rtn.wSuccess = true;
                    _rtn.wMsg = "";
                }

            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }
            return _rtn;
        }

        // 1.10   Get Agent Point Summary (積分概況)
        #region 1.10   Get Agent Point Summary(積分概況)
        [HttpPost]
        public AgentPointLst GetAgentPoint(string pData) {
            AgentPointLst _rtn = new AgentPointLst();
            List<AgentPoint> _list = new List<AgentPoint>();
            bool _isValid = true;
            string _lineGrp = string.Empty;
            try {
                SUN_AgentPointRt _rp = JsonConvert.DeserializeObject<SUN_AgentPointRt>(pData);

                //checking parameters
                if (_rp != null) {
                    if (String.IsNullOrEmpty(_rp.agent_codein)) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: agent_codein; ";
                        _isValid = false;
                    }
                    if (string.IsNullOrEmpty(_rp.yearmth))
                        _rp.yearmth = "";
                }
                if (_isValid) {

                    //List<SUN_GetAgentPointResult> _resultLst = _webApiInfo.SUN_GetAgentPoint(_rp, ref __errMsg);
                    _dc_api.CommandTimeout = 180;
                    List<SUN_GetAgentPointResult> _resultLst = _dc_api.SUN_GetAgentPoint(_rp.agent_codein, _rp.yearmth).ToList();

                    #region OP#11788 需要ROLLBACK 到之前的版本然後 把卡消費的數字*1.25 再扣  20180323
                    //API(OP#11788) 積分消費分拆卡消費和加入八折邏輯顯示 20180224 
                    // List<SUN_GetAgentPointResult> _resultLst = _webApiInfo.SUN_GetAgentPoint(_rp, ref __errMsg);
                    //if (!string.IsNullOrEmpty(_rp.agent_codein)) {
                    //    GetAgentByCodeInResult _agent = _webApiInfo.GetAgentByCodeIn(_rp.agent_codein).FirstOrDefault();
                    //    _lineGrp = _agent.wLineGrp;
                    //}
                    //GetAgentPointExp_V2Rt _rt = new GetAgentPointExp_V2Rt() {
                    //    pAgentCodeIn = _rp.agent_codein,
                    //    pLineGrp = _lineGrp,
                    //    pYearMth = _rp.yearmth
                    //};
                    //List<GetAgentPointExp_V2Result> _resultLst = _webApiInfo.GetAgentPointExp_V2(_rt, ref __errMsg);

                    //if (_resultLst != null && _resultLst.Count() > 0) {
                    //    _list = (from o in _resultLst
                    //                 //where o.wCurrCode == "HKD" || o.wCurrCode == "CNY" || o.wCurrCode == "PHP" || o.wCurrCode == "AUD" || o.wCurrCode == "KRW"
                    //             group o by new { o.wAgentCodeIn, o.wAgentCode_Display, o.wCName, o.wCurrCode } into g
                    //             select new AgentPoint {
                    //                 currency_code_TT = "TT_CURRENCY",
                    //                 currency_code = g.Key.wCurrCode,
                    //                 share_netpoint = CalculatePointsByType("NETPOINT", true, _resultLst.Where(r => r.wCurrCode == g.Key.wCurrCode).ToList()),
                    //                 share_point = CalculatePointsByType("POINT", true, _resultLst.Where(r => r.wCurrCode == g.Key.wCurrCode).ToList()),
                    //                 share_current_exp = CalculatePointsByType("CURRENTEXP", true, _resultLst.Where(r => r.wCurrCode == g.Key.wCurrCode).ToList()),
                    //                 share_bfexp = CalculatePointsByType("BFEXP", true, _resultLst.Where(r => r.wCurrCode == g.Key.wCurrCode).ToList()),
                    //                 nonshare_netpoint = CalculatePointsByType("NETPOINT", false, _resultLst.Where(r => r.wCurrCode == g.Key.wCurrCode).ToList()),
                    //                 nonshare_point = CalculatePointsByType("POINT", false, _resultLst.Where(r => r.wCurrCode == g.Key.wCurrCode).ToList()),
                    //                 nonshare_current_exp = CalculatePointsByType("CURRENTEXP", false, _resultLst.Where(r => r.wCurrCode == g.Key.wCurrCode).ToList()),
                    //                 nonshare_bfexp = CalculatePointsByType("BFEXP", false, _resultLst.Where(r => r.wCurrCode == g.Key.wCurrCode).ToList())
                    //             }).ToList();
                    //} 
                    #endregion

                    //if (__errMsg != "OK") {
                    //    _rtn.wSuccess = false;
                    //    _rtn.wMsg += __errMsg;
                    //    return _rtn;
                    //}
                    if (_resultLst == null || _resultLst.Count() == 0) {
                        _rtn.wSuccess = true;
                        _rtn.wMsg += "Record Not Found";
                        return _rtn;
                    }

                    foreach (SUN_GetAgentPointResult _m in _resultLst) {
                        _list.Add(new AgentPoint() {
                            currency_code_TT = _m.wCurrCode_TT,
                            currency_code = _m.wCurrCode,
                            share_netpoint = _m.wShareNetPoint ?? 0,
                            share_point = _m.wSharePoint ?? 0,
                            share_current_exp = _m.wShareCurrentExp ?? 0,
                            share_bfexp = _m.wShareBFExp ?? 0,
                            nonshare_netpoint = _m.wNonShareNetPoint ?? 0,
                            nonshare_point = _m.wNonSharePoint ?? 0,
                            nonshare_current_exp = _m.wNonShareCurrentExp ?? 0,
                            nonshare_bfexp = _m.wNonShareBFExp ?? 0
                        });
                    }

                    _rtn.data = _list;
                    _rtn.wSuccess = true;
                    _rtn.wMsg = "";
                }

            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }

            return _rtn;
        }

        private decimal CalculatePointsByType(string type, bool isShare, List<Data.DataContext.WebApiContext.GetAgentPointExp_V2Result> list) {
            decimal _totalPoints = 0;
            decimal _sharePoints = 0;
            decimal _nonSharePoints = 0;

            switch (type) {
                case "NETPOINT":
                    _sharePoints = list.Where(r => r.wType == "SHARE_POINT_REMAIN").Sum(s => s.wAmount_Share).Value;
                    _nonSharePoints = list.Where(r => r.wType == "NON_SHARE_REMAIN").Sum(s => s.wAmount_NonShare).Value;
                    break;
                case "POINT":
                    _sharePoints = list.Where(r => r.wType == "BONUS_POINT" || r.wType == "FREE_POINT" || r.wType == "MTHINT_POINT" || r.wType == "BF_TELB_POINT" || r.wType == "BF_POINT" || r.wType == "CURRENT_POINT" || r.wType == "CUR_TELB_POINT").Sum(s => s.wAmount_Share).Value;
                    _nonSharePoints = list.Where(r => r.wType == "BONUS_POINT" || r.wType == "FREE_POINT" || r.wType == "MTHINT_POINT" || r.wType == "BF_TELB_POINT" || r.wType == "BF_POINT" || r.wType == "CURRENT_POINT" || r.wType == "CUR_TELB_POINT").Sum(s => s.wAmount_NonShare).Value;
                    break;
                case "CURRENTEXP":
                    _sharePoints = list.Where(r => r.wType == "CUR_EXP" || r.wType == "NEGPOINT_EXP" || r.wType == "BPOINT_EXP").Sum(s => s.wAmount_Share).Value;
                    _nonSharePoints = list.Where(r => r.wType == "CUR_EXP" || r.wType == "NEGPOINT_EXP" || r.wType == "BPOINT_EXP").Sum(s => s.wAmount_NonShare).Value;
                    break;
                case "BFEXP":
                    _sharePoints = list.Where(r => r.wType == "BF_EXP" || r.wType == "BF_EXP_CARD").Sum(s => s.wAmount_Share).Value;
                    _nonSharePoints = list.Where(r => r.wType == "BF_EXP" || r.wType == "BF_EXP_CARD").Sum(s => s.wAmount_NonShare).Value;
                    break;
                default:
                    break;
            }
            _totalPoints = isShare ? _sharePoints : _nonSharePoints;
            return _totalPoints;
        }
        #endregion

        // 1.11 Get Deposit Detail 凍結存款明細
        [HttpPost]
        public FreezeDepositDtlLst GetFreezeDepositDtl(string pData) {
            FreezeDepositDtlLst _rtn = new FreezeDepositDtlLst();
            List<FreezeDepositDtl> _list = new List<FreezeDepositDtl>();
            bool _isValid = true;
            try {
                SUN_GetFreezeDepositDtlRt _rp = JsonConvert.DeserializeObject<SUN_GetFreezeDepositDtlRt>(pData);

                //checking parameters
                if (_rp != null) {
                    if (String.IsNullOrEmpty(_rp.agent_codein)) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: agent_codein; ";
                        _isValid = false;
                    }
                }



                if (_isValid) {

                    List<SUN_GetFreezeDepositDtlResult> _resultLst = _dc_api.SUN_GetFreezeDepositDtl(_rp.agent_codein, _rp.currency_code).ToList();
                    if (_resultLst == null || _resultLst.Count() == 0) {
                        _rtn.wSuccess = true;
                        _rtn.wMsg += "Record Not Found";
                        return _rtn;
                    }
                    foreach (SUN_GetFreezeDepositDtlResult _m in _resultLst) {
                        _list.Add(new FreezeDepositDtl() {
                            process_type_TT = _m.wAction_TT,
                            process_type = _m.wAction,
                            process_time = _m.wCurDateTime,
                            company_no_TT = _m.wCompNo_TT,
                            company_no = _m.wCompNo,
                            company_name = _m.wCompCName,
                            depositor = _m.wDepositor,
                            reference_no = _m.wRefNo,
                            currency_code_TT = _m.wCurrCode_TT,
                            currency_code = _m.wCurrCode,
                            freeze_deposit = _m.wHoldChipAmt ?? 0,
                            remark = _m.wRemark
                        });
                    }
                    _rtn.data = _list;
                    _rtn.wSuccess = true;
                    _rtn.wMsg = "";
                }

            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }

            return _rtn;
        }

        // 1.12   Get Agent Commission (戶口個人佣金)
        [HttpPost]
        public AgentCommissionLst GetAgentCommission(string pData) {
            AgentCommissionLst _rtn = new AgentCommissionLst();
            List<AgentCommission> _list = new List<AgentCommission>();
            bool _isValid = true;
            try {
                SUN_AgentCommissionRt _rp = JsonConvert.DeserializeObject<SUN_AgentCommissionRt>(pData);

                //checking parameters
                if (_rp != null) {
                    if (String.IsNullOrEmpty(_rp.agent_codein)) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: agent_codein; ";
                        _isValid = false;
                    }
                    if (string.IsNullOrEmpty(_rp.yearmth))
                        _rp.yearmth = "";
                }


                string pOutYearMth = "";
                string pMsg = "";
                if (!CheckActiveYearMth(_rp.yearmth, ref pOutYearMth, ref pMsg)) {
                    _rtn.wSuccess = true;
                    _rtn.wMsg += pMsg;
                    _rp.yearmth = pOutYearMth;
                    return _rtn;

                }
                if (_isValid) {
                    List<SUN_GetAgentCommissionResult> _resultLst = _dc_api.SUN_GetAgentCommission(_rp.agent_codein, _rp.yearmth).ToList();
                    if (_resultLst == null || _resultLst.Count() == 0) {
                        _rtn.wSuccess = true;
                        _rtn.wMsg += "Record Not Found";
                        return _rtn;
                    }
                    foreach (SUN_GetAgentCommissionResult _m in _resultLst) {
                        _list.Add(new AgentCommission() {
                            agent_codein = _m.wAgentCodeIn,
                            currency_code_TT = _m.wCurrCode_TT,
                            currency_code = _m.wCurrCode,
                            commission = _m.wComm ?? 0
                        });
                    }

                    _rtn.data = _list;
                    _rtn.wSuccess = true;
                    _rtn.wMsg = "";
                }

            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }

            return _rtn;
        }

        // 1.13   Get Agent Summary In HKD (戶口概況-折算成HKD) 
        [HttpPost]
        public AgentSummaryInHKDLst GetAgentSummaryInHKD(string pData) {
            AgentSummaryInHKDLst _rtn = new AgentSummaryInHKDLst();
            List<AgentSummaryInHKD> _list = new List<AgentSummaryInHKD>();
            bool _isValid = true;
            try {
                SUN_GetAgentSummaryInHKDRt _rp = JsonConvert.DeserializeObject<SUN_GetAgentSummaryInHKDRt>(pData);

                //checking parameters
                if (_rp != null) {
                    if (String.IsNullOrEmpty(_rp.agent_codein)) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: agent_codein; ";
                        _isValid = false;
                    }
                    if (string.IsNullOrEmpty(_rp.yearmth))
                        _rp.yearmth = "";
                }



                string pOutYearMth = "";
                string pMsg = "";
                if (!CheckActiveYearMth(_rp.yearmth, ref pOutYearMth, ref pMsg) && _rp.type != "IOU") {
                    _rtn.wSuccess = true;
                    _rtn.wMsg += pMsg;
                    _rp.yearmth = pOutYearMth;
                    return _rtn;



                }
                if (_isValid) {

                    if (string.IsNullOrEmpty(_rp.yearmth)) {
                        GetCompShiftResult _compShift = _dc_api.GetCompShift(10, "", "", 20, 1).OrderByDescending(q => q.wYear).ThenByDescending(q => q.wMonth).FirstOrDefault();
                        _rp.yearmth = _compShift.wYear + _compShift.wMonth;
                    }
                    _dc_api.CommandTimeout = 180;

                    List<SUN_GetAgentSummaryInHKDResult> _resultLst = _dc_api.SUN_GetAgentSummaryInHKD(_rp.agent_codein, _rp.yearmth, _rp.type).ToList();
                    if (_resultLst == null || _resultLst.Count() == 0) {
                        _rtn.wSuccess = true;
                        _rtn.wMsg += "Record Not Found";
                        return _rtn;
                    }
                    foreach (SUN_GetAgentSummaryInHKDResult _m in _resultLst) {
                        _list.Add(new AgentSummaryInHKD() {
                            agent_codein = _m.wAgentCodeIn,
                            currency_code = _m.wCurrCode,
                            capital_deposit = _m.wSumCapital ?? 0,
                            deposit = _m.wSumChip ?? 0,
                            rolling = _m.wSumRoll ?? 0,
                            win_loss = _m.wSumWinLoss ?? 0,
                            expense = _m.wExpense ?? 0,
                            type = _m.wType //2018-05-29 OP#19300  Feature [一熊API] 加返回轉碼數, 即出轉碼和上下數 A, B數Type
                        });
                    }

                    _rtn.data = _list;
                    _rtn.wSuccess = true;
                    _rtn.wMsg = "";
                }

            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }

            return _rtn;
        }


        // 1.14   Get Agent Marker In HKD (戶口總貸款-折算成HKD)
        [HttpPost]
        public AgentMarkerInHKDLst GetAgentMarkerInHKD(string pData) {
            AgentMarkerInHKDLst _rtn = new AgentMarkerInHKDLst();
            List<AgentMarkerInHKD> _list = new List<AgentMarkerInHKD>();
            bool _isValid = true;
            try {
                SUN_GetAgentMarkerInHKDRt _rp = JsonConvert.DeserializeObject<SUN_GetAgentMarkerInHKDRt>(pData);

                //checking parameters
                if (_rp != null) {
                    if (String.IsNullOrEmpty(_rp.agent_codein)) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: agent_codein; ";
                        _isValid = false;
                    }
                    if (string.IsNullOrEmpty(_rp.yearmth))
                        _rp.yearmth = "";
                }


                if (_isValid) {
                    if (string.IsNullOrEmpty(_rp.yearmth)) {
                        GetCompShiftResult _compShift = _dc_api.GetCompShift(10, "", "", 20, 1).OrderByDescending(q => q.wYear).ThenByDescending(q => q.wMonth).FirstOrDefault();
                        _rp.yearmth = _compShift.wYear + _compShift.wMonth;
                    }
                    _dc_api.CommandTimeout = 180;

                    List<SUN_GetAgentMarkerInHKDResult> _resultLst = _dc_api.SUN_GetAgentMarkerInHKD(_rp.agent_codein, _rp.yearmth).ToList();
                    if (_resultLst == null || _resultLst.Count() == 0) {
                        _rtn.wSuccess = true;
                        _rtn.wMsg += "Record Not Found";
                        return _rtn;
                    }
                    foreach (SUN_GetAgentMarkerInHKDResult _m in _resultLst) {
                        _list.Add(new AgentMarkerInHKD() {
                            agent_codein = _m.wAgentCodeIn,
                            currency_code = _m.wCurrCode,
                            marker = _m.wSumIOU ?? 0
                        });
                    }

                    _rtn.data = _list;
                    _rtn.wSuccess = true;
                    _rtn.wMsg = "";
                }

            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }

            return _rtn;
        }

        // 1.15   Get Agent Net Point In HKD (戶口積分餘額-折算成HKD)
        #region  1.15   Get Agent Net Point In HKD (戶口積分餘額-折算成HKD)
        [HttpPost]
        public AgentNetPointInHKDLst GetAgentNetPointInHKD(string pData) {
            AgentNetPointInHKDLst _rtn = new AgentNetPointInHKDLst();
            List<AgentNetPointInHKD> _list = new List<AgentNetPointInHKD>();
            bool _isValid = true;
            string _lineGrp = string.Empty;
            try {
                SUN_GetAgentNetPointInHKDRt _rp = JsonConvert.DeserializeObject<SUN_GetAgentNetPointInHKDRt>(pData);

                //checking parameters
                if (_rp != null) {
                    if (String.IsNullOrEmpty(_rp.agent_codein)) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: agent_codein; ";
                        _isValid = false;
                    }
                    if (string.IsNullOrEmpty(_rp.yearmth))
                        _rp.yearmth = "";
                }


                string pOutYearMth = "";
                string pMsg = "";
                if (!CheckActiveYearMth(_rp.yearmth, ref pOutYearMth, ref pMsg)) {
                    _rtn.wSuccess = true;
                    _rtn.wMsg += pMsg;
                    _rp.yearmth = pOutYearMth;
                    return _rtn;





                }
                if (_isValid) {
                    //API(OP#11788) 積分消費分拆卡消費和加入八折邏輯顯示
                    // List<SUN_GetAgentNetPointInHKDResult> _resultLst = _webApiInfo.SUN_GetAgentNetPointInHKD(_rp, ref __errMsg);
                    if (!string.IsNullOrEmpty(_rp.agent_codein)) {
                        GetAgentByCodeInResult _agent = _dc_api.GetAgentByCodeIn(_rp.agent_codein).FirstOrDefault();
                        _lineGrp = _agent.wLineGrp;
                    }
                    Data.RequestModels.WebApi.GetAgentPointExp_V2Rt _rt = new Data.RequestModels.WebApi.GetAgentPointExp_V2Rt() {
                        pAgentCodeIn = _rp.agent_codein,
                        pLineGrp = _lineGrp,
                        pYearMth = _rp.yearmth
                    };
                    List<Data.DataContext.WebApiContext.GetAgentPointExp_V2Result> _resultLst = _webApiInfo.GetAgentPointExp_V2(_rt, ref __errMsg);

                    if (_resultLst == null || _resultLst.Count() == 0) {
                        _rtn.wSuccess = true;
                        _rtn.wMsg += "Record Not Found";
                        return _rtn;
                    }
                    Data.RequestModels.WebApi.GetMthEndCurrListRt _getMthEndCurrListRt = new Data.RequestModels.WebApi.GetMthEndCurrListRt() { pYearMth = _rp.yearmth };
                    List<Data.DataContext.WebApiContext.GetMthEndCurrListResult> _getMthEndCurrList = _webApiInfo.GetMthEndCurrList(_getMthEndCurrListRt, ref __errMsg);
                    if (__errMsg == "OK" && _getMthEndCurrList != null && _getMthEndCurrList.Count() > 0) {
                        List<AgentNetPointInHKD> _result = (from o in _resultLst
                                                            group o by new { o.wType, o.wAgentCodeIn, o.wCurrCode } into g
                                                            where g.Key.wType == "SHARE_POINT_REMAIN" || g.Key.wType == "NON_SHARE_REMAIN"
                                                            select new AgentNetPointInHKD() {
                                                                agent_codein = g.Key.wAgentCodeIn,
                                                                currency_code = "HKD",
                                                                net_point = (g.Sum(s => s.wAmount_NonShare).Value + g.Sum(s => s.wAmount_Share).Value) / GetFxRate(_getMthEndCurrList, g.Key.wCurrCode),
                                                                //20180516 OP#18500 API 1.15 GetAgentNetPointInHKD 加兩個return 1. 共用積分餘額 [share_point_remain] 2. 永利積分餘額 [nonshare_point_remain] [branch: GZ-LitterTask]
                                                                nonshare_point_remain = g.Sum(s => s.wAmount_NonShare).Value / GetFxRate(_getMthEndCurrList, g.Key.wCurrCode),
                                                                share_point_remain = g.Sum(s => s.wAmount_Share).Value / GetFxRate(_getMthEndCurrList, g.Key.wCurrCode)
                                                            }).ToList();
                        if (_result != null && _result.Count() > 0) {
                            _list = (from o in _result
                                     group o by o.agent_codein into g
                                     select new AgentNetPointInHKD() {
                                         agent_codein = g.Key,
                                         currency_code = "HKD",
                                         net_point = Math.Round(g.Sum(s => s.net_point), 4),
                                         //20180516 OP#18500 API 1.15 GetAgentNetPointInHKD 加兩個return 1. 共用積分餘額 [share_point_remain] 2. 永利積分餘額 [nonshare_point_remain] [branch: GZ-LitterTask]
                                         nonshare_point_remain = Math.Round(g.Sum(s => s.nonshare_point_remain), 4),
                                         share_point_remain = Math.Round(g.Sum(s => s.share_point_remain), 4)
                                     }).ToList();

                        }
                    }

                    //foreach (GetAgentPointExp_V2Result _m in _resultLst) {
                    //    _list.Add(new AgentNetPointInHKD() {
                    //        agent_codein = _m.wAgentCodeIn,
                    //        currency_code = _m.wCurrCode,
                    //        net_point = _m.wNetPoint ?? 0
                    //    });
                    //}

                    _rtn.data = _list;
                    _rtn.wSuccess = true;
                    _rtn.wMsg = "";
                }

            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }

            return _rtn;
        }
        private decimal GetFxRate(List<Data.DataContext.WebApiContext.GetMthEndCurrListResult> lst, string currCode) {
            decimal _fxRate = 0;
            _fxRate = lst.Where(r => r.wCurrCode == currCode && r.wToCurrCode == "HKD").Select(s => s.wFxRateDivideDaily).FirstOrDefault() ?? 0;
            return _fxRate == 0 ? 1 : _fxRate;
        }
        #endregion

        // 1.16   Get CHIPI Detail (存單明細)
        [HttpPost]
        public CHIPIDtlLst GetChipiDtl(string pData) {
            CHIPIDtlLst _rtn = new CHIPIDtlLst();
            List<CHIPIData> _list = new List<CHIPIData>();
            bool _isValid = true;
            try {
                SUN_GetCHIPIDetailRt _rp = JsonConvert.DeserializeObject<SUN_GetCHIPIDetailRt>(pData);

                //checking parameters
                if (_rp != null) {
                    if (String.IsNullOrEmpty(_rp.agent_codein)) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: agent_codein; ";
                        _isValid = false;
                    }
                    if (string.IsNullOrEmpty(_rp.currency_code))
                        _rp.currency_code = "";

                    if (string.IsNullOrEmpty(_rp.yearmth))
                        _rp.yearmth = "";
                }


                string pOutYearMth = "";
                string pMsg = "";
                if (!CheckActiveYearMth(_rp.yearmth, ref pOutYearMth, ref pMsg)) {
                    _rtn.wSuccess = true;
                    _rtn.wMsg += pMsg;
                    _rp.yearmth = pOutYearMth;
                    return _rtn;





                }
                if (_isValid) {
                    List<SUN_GetChipiDtlResult> _resultLst = _dc_api.SUN_GetChipiDtl(_rp.agent_codein, _rp.currency_code, _rp.yearmth).ToList();
                    if (_resultLst == null || _resultLst.Count() == 0) {
                        _rtn.wSuccess = true;
                        _rtn.wMsg += "Record Not Found";
                        return _rtn;
                    }
                    foreach (SUN_GetChipiDtlResult _m in _resultLst) {
                        _list.Add(new CHIPIData() {
                            company_name = _m.wCompCName,
                            company_no = _m.wCompNo,
                            company_no_TT = _m.wcompany_no_TT,
                            currency_code = _m.wCurrCode,
                            currency_code_TT = _m.wcurrency_code_TT,
                            depositor = _m.wDepositor,
                            freeze_deposit = _m.wCashChip,
                            process_time = _m.wCurDateTime,
                            process_type = _m.wTranType,
                            process_type_TT = _m.wprocess_type_TT,
                            reference_no = _m.wRefNo,
                            remark = _m.wRemark
                        });
                    }

                    _rtn.data = _list;
                    _rtn.wSuccess = true;
                    _rtn.wMsg = "";
                }

            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }

            return _rtn;
        }

        //1.17 Get Agent Spec Diff Commission(戶口個人特批佣金差額)  OP#21934 
        [HttpPost]
        public AgentSpecDiffCommissionLst GetAgentSpecDiffCommission(string pData) {
            AgentSpecDiffCommissionLst _rtn = new AgentSpecDiffCommissionLst();
            List<AgentSpecDiffCommission> _list = new List<AgentSpecDiffCommission>();
            bool _isValid = true;
            try {
                SUN_GetAgentSpecDiffCommissionRt _rt = JsonConvert.DeserializeObject<SUN_GetAgentSpecDiffCommissionRt>(pData);

                //checking parameters
                if (_rt != null) {
                    if (String.IsNullOrEmpty(_rt.agent_codein)) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: agent_codein; ";
                        _isValid = false;
                    }
                    if (string.IsNullOrEmpty(_rt.yearmth))
                        _rt.yearmth = "";
                }


                string pOutYearMth = "";
                string pMsg = "";
                if (!CheckActiveYearMth(_rt.yearmth, ref pOutYearMth, ref pMsg)) {
                    _rtn.wSuccess = true;
                    _rtn.wMsg += pMsg;
                    _rt.yearmth = pOutYearMth;
                    return _rtn;
                }

                if (_isValid) {
                    List<SUN_GetAgentSpecDiffCommissionResult> _resultLst = _dc_api.SUN_GetAgentSpecDiffCommission(_rt.agent_codein, _rt.yearmth).ToList();
                    if (_resultLst == null || _resultLst.Count() == 0) {
                        _rtn.wSuccess = true;
                        _rtn.wMsg += "Record Not Found";
                        return _rtn;
                    }
                    foreach (SUN_GetAgentSpecDiffCommissionResult _m in _resultLst) {
                        _list.Add(new AgentSpecDiffCommission() {
                            agent_codein = _m.wAgentCodeIn,
                            currency_code_TT = _m.wCurrCode_TT,
                            currency_code = _m.wCurrCode,
                            diff_commission = _m.wDiffComm ?? 0
                        });
                    }

                    _rtn.data = _list;
                    _rtn.wSuccess = true;
                    _rtn.wMsg = "";
                }

            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }

            return _rtn;
        }

        //1.18 Get Agent Spec Diff Comm Detail By Type M特批佣差明細API 返回加上佣差 OP#21934 
        [HttpPost]
        public AgentSpecDiffCommDetailByTypeLst GetAgentSpecDiffCommDetailByType(string pData) {
            AgentSpecDiffCommDetailByTypeLst _rtn = new AgentSpecDiffCommDetailByTypeLst();
            List<AgentSpecDiffCommDetailByType> _list = new List<AgentSpecDiffCommDetailByType>();
            //OP#21934 API [一熊API] M特批佣金差額和明細Details
            bool _isValid = true;
            try {
                SUN_GetAgentSpecDiffCommDetailByTypeRt _rt = JsonConvert.DeserializeObject<SUN_GetAgentSpecDiffCommDetailByTypeRt>(pData);

                //Checking parameters
                if (_rt != null) {
                    if (string.IsNullOrEmpty(_rt.agent_codein)) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: agent_codein;";
                        _isValid = false;
                    }
                    if (string.IsNullOrEmpty(_rt.currency_code)) {
                        _rt.currency_code = "";
                    }
                    if (string.IsNullOrEmpty(_rt.yearmth)) {
                        _rt.yearmth = "";
                    }
                }

                string pOutYearMth = "";
                string pMsg = "";
                if (!CheckActiveYearMth(_rt.yearmth, ref pOutYearMth, ref pMsg)) {
                    _rtn.wSuccess = true;
                    _rtn.wMsg += pMsg;
                    _rt.yearmth = pOutYearMth;
                    return _rtn;
                }



                if (_isValid) {
                    List<SUN_GetAgentSpecDiffCommDetailByTypeResult> _resultLst = _dc.SUN_GetAgentSpecDiffCommDetailByType(_rt.agent_codein, _rt.currency_code, _rt.yearmth).ToList();
                    if (_resultLst == null || _resultLst.Count() == 0) {
                        _rtn.wSuccess = true;
                        _rtn.wMsg += "Record Not Found";
                        return _rtn;
                    }
                    foreach (SUN_GetAgentSpecDiffCommDetailByTypeResult _m in _resultLst) {
                        _list.Add(new AgentSpecDiffCommDetailByType() {
                            //iou_type = _m.wIOUType,
                            //marker_type = _m.wTranType,                       

                            //參考 4.2  因Apps 問題, 所以特別處理, 互轉個Fields iou_type<--->marker_type
                            iou_type_TT = _m.wTranType_TT,
                            iou_type = _m.wTranType,
                            marker_type_TT = _m.wIOUType_TT,
                            marker_type = _m.wIOUType,

                            datetime = _m.wCurDateTime,
                            agent_code = _m.wAgentCode,
                            agent_codein = _m.wAgentCodeIn,
                            agent_name = _m.wAgentCName,
                            currency_code_TT = _m.wCurrCode_TT,
                            currency_code = _m.wCurrCode,
                            amount = _m.wAmt ?? 0,
                            diff_amount = _m.wDiffAmount ?? 0,
                            reference_no = _m.wRefNo,
                            credit_day = _m.wCreditDay,
                            passed_day = _m.wDayPassed,
                            borrower = _m.wBorrower,
                            outstanding = _m.wOutstanding,
                            company_no_TT = _m.wCompNo_TT,
                            company_no = _m.wCompNo,
                            company_name = _m.wCompCName,
                            update_by_name = _m.wUpdByCName,
                            is_expired = _m.wIsExpired,
                            penalty = _m.wPenalty,
                            remark = _m.wRemark
                        });
                    }
                    _rtn.data = _list;
                    _rtn.wSuccess = true;
                    _rtn.wMsg = "";
                }

            } catch (Exception _ex) {
                _rtn.ThrowException(_ex);
            }
            return _rtn;
        }
        //2. Get Agent(一熊戶口同步后獲取戶口資料)
        [HttpPost]
        public AgentInfoLst GetAgent(string pData) {
            AgentInfoLst _rtn = new AgentInfoLst();
            List<AgentInfo> _list = new List<AgentInfo>();
            bool _isValid = true;
            try {
                SUN_GetAgentRt _rp = JsonConvert.DeserializeObject<SUN_GetAgentRt>(pData);

                //checking parameters
                //if (_rp != null) {
                //    if (String.IsNullOrEmpty(_rp.agentcodein)) {
                //        _rtn.wSuccess = false;
                //        _rtn.wMsg += "Missing parameter: agentcodein; ";
                //        _isValid = false;
                //    }
                //}
                /*
                 string pOutYearMth = "";
                string pMsg = "";
                if (!CheckActiveYearMth(_rp.StartDatetime, ref pOutYearMth, ref pMsg)) {
                    _rtn.wSuccess = true;
                    _rtn.wMsg += pMsg;
                    _rp.StartDatetime = pOutYearMth;
                    return _rtn;
                }

                */


                if (_isValid) {
                    List<SUN_GetAgentResult> _resultLst = _dc_api.SUN_GetAgent(_rp.agentcodein, _rp.agentcode, _rp.StartDatetime).ToList();
                    if (_resultLst == null || _resultLst.Count() == 0) {
                        _rtn.wSuccess = true;
                        _rtn.wMsg += "Record Not Found";
                        return _rtn;
                    }
                    //foreach (SUN_GetAgentResult _m in _resultLst) {
                    //    _list.Add(new AgentInfo() {
                    //        acsid = _m.wAgentCodeIn,
                    //        agent_type = _m.wType,
                    //        agent_code_in = _m.wAgentCodeIn,
                    //        old_agent_code = _m.wAgentCode_Old,
                    //        agent_code = _m.wAgentCode,
                    //        agent_cn_name = _m.wCName,
                    //        agent_en_name = _m.wEName,
                    //        sex = _m.wSex.ToString(),
                    //        account_type_name = AgentAccountTypeLst.Options.Where(w => w.Key == _m.wAccountType).Select(s => s.Title).FirstOrDefault() ?? "",
                    //        nationality = _m.wNationality,
                    //        birth_date = _m.wBirthDate,
                    //        id_card_no = _m.wIDNo,
                    //        id_card_type = _m.wIDType,
                    //        // R#24861 一熊戶口同步  取得tel和telCode  From  dbo.eUsrSMSTel eust WHERE eust.wSMSGrp IN('TEL_GRP_OTHERS', 'TEL_GRP_TEL')
                    //        tel_code = Share.Global.Func.GetStringRemoveLastStr(_m.wDialCode, ",") ?? "", //去掉Tel_cole后面的","號
                    //        tel = Share.Global.Func.GetStringRemoveLastStr(_m.wTel, ",") ?? ""    //去掉Tel后面的","號
                    //    });
                    //}
                    //2019-11-11 OP#34700, FEATURE [新會籍] apiSUN/V1 API 需要update
                    //2019-11-25 OP#34700, FEATURE [新會籍] apiSUN/V1 API  Update 獲取跟進人sp轉[apiGet].[SUN_GetAgentFollower]
                    string _pAgentList = string.Empty;
                    List<AgentFollowerList> agentFollowerList = new List<AgentFollowerList>();
                    foreach (SUN_GetAgentResult _r in _resultLst) {
                        agentFollowerList.Add(new AgentFollowerList() {
                            wAgentCodeIn = _r.wAgentCodeIn
                        });
                    }
                    _pAgentList = JsonConvert.SerializeObject(agentFollowerList);
                    List<SUN_GetAgentFollowerResult> _AgentFollowerLst = _dc_api.SUN_GetAgentFollower(_pAgentList).ToList();

                    foreach (SUN_GetAgentResult _m in _resultLst) {
                        List<MdMainFollowerGroup> mdMainFollowerGroup = new List<MdMainFollowerGroup>();
                        List<VipMainFollowerGroup> vipMainFollowerGroup = new List<VipMainFollowerGroup>();
                        if (_AgentFollowerLst != null || _AgentFollowerLst.Count() > 0) {
                            _AgentFollowerLst.Where(s => s.wMainFollowerGroup == "MD" && s.wAgentCodeIn == _m.wAgentCodeIn).ToList().ForEach(s =>
                                                    mdMainFollowerGroup.Add(new MdMainFollowerGroup() {
                                                        mdMainFollwer = s.wMainFollower
                                                    }));
                            _AgentFollowerLst.Where(s => s.wMainFollowerGroup == "VIP" && s.wAgentCodeIn == _m.wAgentCodeIn).ToList().ForEach(s =>
                                           vipMainFollowerGroup.Add(new VipMainFollowerGroup() {
                                               vipMainFollwer = s.wMainFollower
                                           }));
                        }
                        _list.Add(new AgentInfo() {
                            acsid = _m.wAgentCodeIn,
                            agent_type = _m.wType,
                            agent_code_in = _m.wAgentCodeIn,
                            old_agent_code = _m.wAgentCode_Old,
                            account_type_code = _m.wAccountType,
                            agent_code = _m.wAgentCode,
                            agent_cn_name = _m.wCName,
                            agent_en_name = _m.wEName,
                            sex = _m.wSex.ToString(),
                            account_type_name = _m.wAccountTypeName,//AgentAccountTypeLst.Options_All.Where(w => w.Key == _m.wAccountType).Select(s => s.Title).FirstOrDefault() ?? "",
                            account_subtype_name = _m.wAccountSubTypeName,
                            highly_valued = _m.wHighlyValued ?? 'N',
                            card_no = _m.wCardNo,
                            nationality = _m.wNationality,
                            birth_date = _m.wBirthDate,
                            id_card_no = _m.wIDNo,
                            id_card_type = _m.wIDType,
                            // R#24861 一熊戶口同步  取得tel和telCode  From  dbo.eUsrSMSTel eust WHERE eust.wSMSGrp IN('TEL_GRP_OTHERS', 'TEL_GRP_TEL')
                            tel_code = Share.Global.Func.GetStringRemoveLastStr(_m.wDialCode, ",") ?? "", //去掉Tel_cole后面的","號
                            tel = Share.Global.Func.GetStringRemoveLastStr(_m.wTel, ",") ?? "",    //去掉Tel后面的","號
                            //tel_status = Share.Global.Func.GetStringRemoveLastStr(_m.wTelStatus, ",") ?? "",    //去掉TelStatus后面的","號
                            bindingSunApp = Share.Global.Func.GetStringRemoveLastStr(_m.wSunBinding, ",") ?? "",
                            sms_language = Share.Global.Func.CountryCodeToLangCode(_m.wWrittenLang),
                            status = _m.wStatus.ToString(),
                            location = _m.wLocation,
                            company_no = _m.wCompNo ?? 0,
                            company_name = _m.wCompCName,
                            agent_tiers = _m.wAgentTiers,
                            is_activate_poker = _m.wIsActivatePoker ?? 'N',
                            mthend_account_type_name = _m.wMthEnd_AccountTypeName,
                            mthend_account_subtype_name = _m.wMthEnd_AccountSubTypeName,
                            mthend_account_type_code = _m.wMthEnd_AccountTypeCode,
                            arrears_100_days = _m.wArrears_100_days,
                            membership_due_dateTime = _m.wmembership_due_dateTime,
                            membership_level_dueDateTime = _m.wmembership_level_dueDateTime,
                            bigPlayer_1000 = _m.wBigPlayer_1000,
                            bigPlayer_3000 = _m.wBigPlayer_3000,
                            bigPlayer_5000 = _m.wBigPlayer_5000,
                            agentFollower = new List<AgentFollower>() {
                                    new AgentFollower(){
                                        mdMainFollowerGroup =mdMainFollowerGroup,
                                        vipMainFollowerGroup=vipMainFollowerGroup
                                    }
                        }
                        });
                    }
                }

                _rtn.data = _list;
                _rtn.wSuccess = true;
                _rtn.wMsg = "";

            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }

            return _rtn;
        }
        //2019-12-13 OP#35685,一熊API特批會籍解凍狀態sync過mary
        //1.1.1 Sync Account Status(一熊戶口同步特批會籍解凍狀態)
        [HttpPost]
        public RequestRtn SyncAccountStatus(string pData) {
            RequestRtn _rtn = new RequestRtn();
            string __errMsg = String.Empty;
            int? __errCode = 0;
            string _pBaseJson = string.Empty;
            bool _isValid = true;
            try {
                if (_isValid) {
                    BaseJsonModel _baseJsonModel = new BaseJsonModel() {
                        TestMode = "",
                        NonceToken = "",
                        LastUpdDT = ""
                    };
                    _pBaseJson = JsonConvert.SerializeObject(_baseJsonModel);
                    _dc.SUN_SyncAccountStatus(_pBaseJson, pData, 'N', ref __errCode, ref __errMsg);
                    if (__errCode != 0) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += __errMsg;
                    } else {
                        _rtn.wSuccess = true;
                        _rtn.wMsg = "";
                    }
                }
            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }
            return _rtn;
        }

        //3.1   Get Agent In House Summary(戶口動態)
        [HttpPost]
        public AgentSummaryPlaceLst GetAgentInHouseSummary(string pData) {
            AgentSummaryPlaceLst _rtn = new AgentSummaryPlaceLst();
            List<AgentSummaryPlace> _list = new List<AgentSummaryPlace>();

            bool _isValid = true;
            try {
                SUN_AgentInHouseSummaryRt _rp = JsonConvert.DeserializeObject<SUN_AgentInHouseSummaryRt>(pData);

                //checking parameters
                if (_rp != null) {
                    if (String.IsNullOrEmpty(_rp.agent_codein)) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: agent_codein; ";
                        _isValid = false;
                    }
                    if (_rp.date == null && _rp.company_no == 0) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: either date or company_no must have value; ";
                        _isValid = false;
                    }
                }

                DateTime pOutDateTime = new DateTime();
                string pMsg = "";


                if (!CheckDateTime(_rp.date, ref pOutDateTime, ref pMsg) && _rp.type != "IOU") {
                    _rtn.wSuccess = true;
                    _rtn.wMsg += pMsg;
                    _rp.date = pOutDateTime;
                    return _rtn;
                }


                if (_isValid) {
                    bool _firstOrDefault = false;
                    List<RollingCageTotalLst> _rollingCageTotal = new List<RollingCageTotalLst>();
                    List<SUN_GetAgentInHouseSummaryResult> _resultLst = _dc_api_sunerp.SUN_GetAgentInHouseSummary(_rp.agent_codein, _rp.date, _rp.company_no, _rp.cage_codein, 0, 10000, _rp.type).ToList();
                    if (_resultLst == null || _resultLst.Count() == 0 || _resultLst.Where(q => q.wCompNo > 0).Count() == 0) {
                        _rtn.wSuccess = true;
                        _rtn.wMsg += "Record Not Found";
                        return _rtn;
                    }
                    if (_firstOrDefault == false) {
                        _firstOrDefault = true;
                        _rtn.num_customer_in = _resultLst.Where(q => q.wCompNo > 0).FirstOrDefault().wCustomer_In ?? 0;
                        _rtn.num_customer_out = _resultLst.Where(q => q.wCompNo > 0).FirstOrDefault().wCustomer_Out ?? 0;
                        _rtn.num_customer_total = _resultLst.Where(q => q.wCompNo > 0).FirstOrDefault().wCustomer_Total ?? 0;
                    }
                    /*
                    var _grpResult= from p in _resultLst
                          group p by new { p.wCurrCode} into g
                          select new { wCurrCode = g.Key.wCurrCode, wRolling = g.Sum(p => p.wRoll)};
                    foreach (var _m in _grpResult.Where(q=>q.wRolling!=0).OrderBy(q=>q.wCurrCode)) {
                        //if ((decimal)_m.wRolling != 0) {
                            _rollingCageTotal.Add(new RollingCageTotalLst() {
                                currency_code = _m.wCurrCode,
                                rolling = (decimal)_m.wRolling 
                            });
                        //}
                    }
                    */
                    foreach (SUN_GetAgentInHouseSummaryResult _m in _resultLst.Where(q => q.wCompNo == 0 && q.RowID == 0)) {
                        _rollingCageTotal.Add(new RollingCageTotalLst() {
                            currency_code = _m.wCurrCode,
                            rolling = (decimal)_m.wRoll,
                            type = _m.wType
                        });
                    }
                    _rtn.rolling_cage_total = _rollingCageTotal;

                    foreach (SUN_GetAgentInHouseSummaryResult _m in _resultLst.Where(q => q.wCompNo > 0 && q.wTranType == "")) {
                        List<CustWinLossRemarkLst> _remarklist = new List<CustWinLossRemarkLst>();
                        foreach (SUN_GetAgentInHouseSummaryResult _r in _resultLst.Where(q => q.wTranType == "D" && q.wRollTranNo == _m.wRollTranNo).OrderByDescending(q => q.wDateTime)) {
                            _remarklist.Add(new CustWinLossRemarkLst() {
                                datetime = _r.wDateTime,
                                type_TT = _r.wActionType_TT,
                                type = _r.wActionType,
                                remark = _r.wRemark
                            });
                        }

                        /*
                        List<SUN_GetAgentInHouseSummaryRemarkResult> _resultRemarkLst = _webApiInfo.SUN_GetAgentInHouseSummaryRemark(_m.RowID, _rp.date, ref __errMsg);



                        foreach (SUN_GetAgentInHouseSummaryRemarkResult _r in _resultRemarkLst) {
                            _remarklist.Add(new CustWinLossRemarkLst() {
                                datetime = _r.wDateTime,
                                type = _r.wActionType,
                                remark = _r.wRemark
                            });
                        }
                        */
                        _list.Add(new AgentSummaryPlace() {
                            agent_code = _m.wAgentCode,
                            agent_codein = _m.wAgentCodeIn,
                            agent_name = _m.wAgentCName,
                            company_no_TT = _m.wCompNo_TT,
                            company_no = _m.wCompNo,
                            company_name = _m.wCompCName,
                            customer_name = _m.wCustCName,
                            currency_code_TT = _m.wCurrCode_TT,
                            currency_code = _m.wCurrCode,
                            currency_name = _m.wCurrCName,
                            win_loss = _m.wWinLoss ?? 0,
                            rolling = _m.wRoll ?? 0,
                            checkin_time = _m.wInDateTime,
                            exit_time = _m.wOutDateTime,
                            is_bplay = _m.wIsBPlay,
                            is_telebet = _m.wIsTelebet,
                            is_operate = _m.wIsOperate,
                            capital_remark = _remarklist,             // _m.wCapitalRemark
                            customer_count = _m.wCustomerCount ?? 0,
                            cage_code_in_TT = _m.wCageCodeIn_TT,
                            cage_code_in = _m.wCageCodeIn,
                            cage_name = _m.wCageCName,
                            type = _m.wType
                        });
                    }

                    _rtn.data = _list;
                    _rtn.wSuccess = true;
                    _rtn.wMsg = "";
                }

            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }

            return _rtn;
        }

        //3.2   Get Agent In House SummaryByCage (戶口動態
        [HttpPost]
        public AgentSummaryPlaceByCageLst GetAgentInHouseSummaryByCage(string pData) {
            AgentSummaryPlaceByCageLst _rtn = new AgentSummaryPlaceByCageLst();
            List<AgentSummaryPlaceByCage> _list = new List<AgentSummaryPlaceByCage>();
            bool _isValid = true;
            try {
                SUN_AgentInHouseSummaryByCageRt _rp = JsonConvert.DeserializeObject<SUN_AgentInHouseSummaryByCageRt>(pData);

                //checking parameters
                if (_rp != null) {
                    if (String.IsNullOrEmpty(_rp.agent_codein)) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: agent_codein; ";
                        _isValid = false;
                    }
                }



                if (_isValid) {
                    List<SUN_GetAgentInHouseSummaryByCageResult> _resultLst = _dc_api.SUN_GetAgentInHouseSummaryByCage(_rp.agent_codein, "", "", _rp.type).ToList();
                    if (_resultLst == null || _resultLst.Count() == 0) {
                        _rtn.wSuccess = true;
                        _rtn.wMsg += "Record Not Found";
                        return _rtn;
                    }
                    foreach (SUN_GetAgentInHouseSummaryByCageResult _m in _resultLst) {
                        _list.Add(new AgentSummaryPlaceByCage() {
                            company_no_TT = _m.wCompNo_TT,
                            company_no = _m.wCompNo,
                            company_name = _m.wCompCName,
                            currency_code_TT = _m.wCurrCode_TT,
                            currency_code = _m.wCurrCode,
                            rolling = _m.wRollingAmount ?? 0,
                            cage_code_in_TT = _m.wCageCodeIn_TT,
                            cage_code_in = _m.wCageCodeIn,
                            cage_name = _m.wCageCName,
                            type = _m.wType //2018-05-29 OP#19300  Feature [一熊API] 加返回轉碼數, 即出轉碼和上下數 A, B數Type
                        });
                    }

                    _rtn.data = _list;
                    _rtn.wSuccess = true;
                    _rtn.wMsg = "";
                }

            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }

            return _rtn;
        }

        //4.1   Get Agent Marker Summary (貸款批額)
        [HttpPost]
        public AgentSummaryIOULst GetAgentMarkerSummary(string pData) {
            AgentSummaryIOULst _rtn = new AgentSummaryIOULst();
            List<AgentSummaryIOU> _list = new List<AgentSummaryIOU>();
            bool _isValid = true;
            try {




                SUN_AgentMarkerSummaryRt _rp = JsonConvert.DeserializeObject<SUN_AgentMarkerSummaryRt>(pData);
                //checking parameters
                if (_rp != null) {
                    if (String.IsNullOrEmpty(_rp.agent_codein)) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: agent_codein; ";
                        _isValid = false;
                    }
                }





                if (_isValid) {

                    List<SUN_GetAgentMarkerSummaryResult> _resultLst = _dc_api.SUN_GetAgentMarkerSummary(_rp.agent_codein).ToList();
                    if (_resultLst == null || _resultLst.Count() == 0) {
                        _rtn.wSuccess = true;
                        _rtn.wMsg += "Record Not Found";
                        return _rtn;
                    }
                    foreach (SUN_GetAgentMarkerSummaryResult _m in _resultLst) {
                        _list.Add(new AgentSummaryIOU() {
                            currency_code_TT = _m.wCurrCode_TT,
                            currency_code = _m.wCurrCode,
                            credit_total = (_m.wCreditTotal ?? 0),
                            // credit_total = (_m.wCredit ?? 0) + (_m.wCreditO ?? 0) + (_m.wCreditF ?? 0),                   
                            credit = _m.wCredit ?? 0,
                            credit_operate = _m.wCreditO ?? 0,
                            credit_foreign = _m.wCreditF ?? 0,
                            credit_capital = _m.wCapital ?? 0,
                            credit_mthinterest = _m.wMthInterest ?? 0,
                            credit_mastercasino = _m.wMasterCasinoCredit ?? 0,
                            credit_cashloan = _m.wCreditC ?? 0,
                            marker_total = (_m.wIOU ?? 0) + (_m.wIOUDnLvl ?? 0),
                            marker = _m.wIOU ?? 0,
                            marker_under = _m.wIOUDnLvl ?? 0,
                            marker_overdue_total = (_m.wIOUOverdue ?? 0) + (_m.wIOUOverdueDnLvl ?? 0),
                            marker_overdue = _m.wIOUOverdue ?? 0,
                            marker_overdue_under = _m.wIOUOverdueDnLvl ?? 0,
                            penalty_interest_total = (_m.wIOUPenalty ?? 0) + (_m.wIOUPenaltyDnLvl ?? 0),
                            penalty_interest = _m.wIOUPenalty ?? 0,
                            penalty_interest_under = _m.wIOUPenaltyDnLvl ?? 0,
                            freeze_marker_total = _m.wFreezeAmtTotal ?? 0,
                            freeze_marker_self = _m.wFreezeAmt ?? 0,
                            freeze_marker_sub = _m.wFreezeAmtUnderLine ?? 0,
                            freeze_penalty_total = _m.wFreezePenaltyTotal ?? 0,
                            freeze_penalty = _m.wFreezePenalty ?? 0,
                            freeze_penalty_sub = _m.wFreezePenaltyUnderLine ?? 0
                        });
                    }

                    _rtn.data = _list;
                    _rtn.wSuccess = true;
                    _rtn.wMsg = "";
                }
            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }

            return _rtn;
        }

        //4.2Get Agent Marker Detail by Type (貸款批額-Marker明細)
        [HttpPost]
        public AgentSummaryIOUDtlLst GetAgentMarkerDetailByType(string pData) {
            AgentSummaryIOUDtlLst _rtn = new AgentSummaryIOUDtlLst();
            List<AgentSummaryIOUDtl> _list = new List<AgentSummaryIOUDtl>();
            bool _isValid = true;
            try {

                SUN_AgentMarkerDetailByTypeRt _rp = JsonConvert.DeserializeObject<SUN_AgentMarkerDetailByTypeRt>(pData);
                //checking parameters
                if (_rp != null) {
                    if (String.IsNullOrEmpty(_rp.agent_codein)) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: agent_codein; ";
                        _isValid = false;
                    }
                    if (String.IsNullOrEmpty(_rp.show_type)) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: show_type; ";
                        _isValid = false;
                    }
                }



                if (_isValid) {

                    List<SUN_GetAgentMarkerDetailByTypeResult> _resultLst = _dc_api.SUN_GetAgentMarkerDetailByType(_rp.agent_codein, _rp.currency_code, _rp.show_type, 0, 10000).ToList();
                    if (_resultLst == null || _resultLst.Count() == 0) {
                        _rtn.wSuccess = true;
                        _rtn.wMsg += "Record Not Found";
                        return _rtn;
                    }
                    foreach (SUN_GetAgentMarkerDetailByTypeResult _m in _resultLst) {
                        _list.Add(new AgentSummaryIOUDtl() {
                            //iou_type = _m.wIOUType,
                            //marker_type = _m.wTranType,                       

                            // 因Apps 問題, 所以特別處理, 互轉個Fields iou_type<--->marker_type
                            iou_type_TT = _m.wTranType_TT,
                            iou_type = _m.wTranType,
                            marker_type_TT = _m.wIOUType_TT,
                            marker_type = _m.wIOUType,

                            datetime = _m.wCurDateTime,
                            agent_code = _m.wAgentCode,
                            agent_codein = _m.wAgentCodeIn,
                            agent_name = _m.wAgentCName,
                            currency_code_TT = _m.wCurrCode_TT,
                            currency_code = _m.wCurrCode,
                            amount = _m.wAmt ?? 0,
                            reference_no = _m.wRefNo,
                            credit_day = _m.wCreditDay,
                            passed_day = _m.wDayPassed,
                            borrower = _m.wBorrower,
                            outstanding = _m.wOutstanding,
                            company_no_TT = _m.wCompNo_TT,
                            company_no = _m.wCompNo,
                            company_name = _m.wCompCName,
                            update_by_name = _m.wUpdByCName,
                            is_expired = _m.wIsExpired,
                            penalty = _m.wPenalty,
                            ioupenalty_ch_expirydate = _m.wIOUPenalty_CH_ExpiryDate,  //2020-06-30 OP#38950, 加罰息到期日（個人）
                            remark = _m.wRemark
                        });
                    }

                    _rtn.data = _list;
                    _rtn.wSuccess = true;
                    _rtn.wMsg = "";
                }

            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }

            return _rtn;
        }


        //4.4   Get Agent Penalty Detail (貸款批額--罰息明細)
        [HttpPost]
        public PenaltySummaryLst GetPenaltyDetail(string pData) {
            PenaltySummaryLst _rtn = new PenaltySummaryLst();
            List<PenaltySummary> _list = new List<PenaltySummary>();
            bool _isValid = true;
            try {

                SUN_GetPenaltySummaryRt _rp = JsonConvert.DeserializeObject<SUN_GetPenaltySummaryRt>(pData);
                //checking parameters
                if (_rp != null) {
                    if (String.IsNullOrEmpty(_rp.agent_codein)) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: agent_codein; ";
                        _isValid = false;
                    }
                    if (String.IsNullOrEmpty(_rp.show_type)) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: show_type; ";
                        _isValid = false;
                    }
                }

                if (_isValid) {

                    List<SUN_GetPenaltySummaryResult> _resultLst = _dc_api.SUN_GetPenaltySummary(_rp.agent_codein, _rp.currency_code, _rp.show_type).ToList();
                    if (_resultLst == null || _resultLst.Count() == 0) {
                        _rtn.wSuccess = true;
                        _rtn.wMsg += "Record Not Found";
                        return _rtn;
                    }
                    foreach (SUN_GetPenaltySummaryResult _m in _resultLst) {
                        _list.Add(new PenaltySummary() {
                            trantype_TT = _m.wType_TT,
                            trantype = _m.wType,
                            datetime = _m.wCurDateTime,
                            borrower = _m.wBorrowerCName,
                            reference_no = _m.wRefNo,
                            currency_code_TT = _m.wCurrCode_TT,
                            currency_code = _m.wCurrCode,
                            amount = _m.wAmount ?? 0,
                            penalty_amount = _m.wPenaltyAmt ?? 0
                        });
                    }

                    _rtn.data = _list;
                    _rtn.wSuccess = true;
                    _rtn.wMsg = "";
                }

            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }

            return _rtn;
        }

        //4.5   Get Freeze Marker Detail 凍結貸款明細
        [HttpPost]
        public FreezeMarkerDtlLst GetFreezeMarkerDtl(string pData) {
            FreezeMarkerDtlLst _rtn = new FreezeMarkerDtlLst();
            List<FreezeMarkerDtl> _list = new List<FreezeMarkerDtl>();
            bool _isValid = true;
            try {
                SUN_GetFreezeMarkerDtlRt _rp = JsonConvert.DeserializeObject<SUN_GetFreezeMarkerDtlRt>(pData);

                //checking parameters
                if (_rp != null) {
                    if (String.IsNullOrEmpty(_rp.agent_codein)) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: agent_codein; ";
                        _isValid = false;
                    } else if (String.IsNullOrEmpty(_rp.show_subsidiary)) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: show_subsidiary; ";
                        _isValid = false;
                    }
                    //else if (String.IsNullOrEmpty(_rp.currency_code)) {
                    //    _rtn.wSuccess = false;
                    //    _rtn.wMsg += "Missing parameter: currency_code; ";
                    //    _isValid = false;
                    //}
                }



                if (_isValid) {

                    List<SUN_GetFreezeMarkerDtlResult> _resultLst = _dc_api.SUN_GetFreezeMarkerDtl(_rp.agent_codein, _rp.currency_code, _rp.show_subsidiary).ToList();
                    if (_resultLst == null || _resultLst.Count() == 0) {
                        _rtn.wSuccess = true;
                        _rtn.wMsg += "Record Not Found";
                        return _rtn;
                    }
                    foreach (SUN_GetFreezeMarkerDtlResult _m in _resultLst) {
                        _list.Add(new FreezeMarkerDtl() {
                            process_type_TT = _m.wAction_TT,
                            process_type = _m.wAction,
                            process_date = _m.wStartDate,
                            agent_codein = _m.wIOUAgentCodeIn,
                            agent_code = _m.wIOUAgentCode,
                            agent_name = _m.wIOUAgentCode_Display,
                            company_no_TT = _m.wCompNo_TT,
                            company_no = _m.wCompNo,
                            company_name = _m.wCompCName,
                            reference_no = _m.wRefNo,
                            currency_code_TT = _m.wCurrCode_TT,
                            currency_code = _m.wCurrCode,
                            marker_type_TT = _m.wIOUType_TT,
                            marker_type = _m.wIOUType,
                            iou_type = _m.wTranType,
                            freeze_marker = _m.wFreezeAmt ?? 0,
                            //freeze_day = _m.wFreezeDay ?? 0,
                            //penalty_amount = _m.wPenaltyAmt ?? 0,
                            remark = _m.wRemark
                        });
                    }
                    _rtn.data = _list;
                    _rtn.wSuccess = true;
                    _rtn.wMsg = "";
                }

            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }

            return _rtn;
        }

        //4.6  GetFreezePenaltyDetail凍結罰息明細
        //http://localhost/RollsMary.WebAPI.UO//apiUO/v1/GetFreezePenaltyDetail/?pData={"agent_codein":"1000010180","show_type":"A","currency_code":"HKD"} 
        [HttpPost]
        public FreezePenaltySummaryLst GetFreezePenaltyDetail(string pData) {
            FreezePenaltySummaryLst _rtn = new FreezePenaltySummaryLst();
            List<FreezePenaltySummary> _list = new List<FreezePenaltySummary>();
            bool _isValid = true;
            try {

                SUN_GetFreezePenaltySummaryRt _rp = JsonConvert.DeserializeObject<SUN_GetFreezePenaltySummaryRt>(pData);
                //checking parameters
                if (_rp != null) {
                    if (String.IsNullOrEmpty(_rp.agent_codein)) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: agent_codein; ";
                        _isValid = false;
                    }
                    if (String.IsNullOrEmpty(_rp.show_type)) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: show_type; ";
                        _isValid = false;
                    }
                }




                if (_isValid) {

                    List<SUN_GetFreezePenaltySummaryResult> _resultLst = _dc_api.SUN_GetFreezePenaltySummary(_rp.agent_codein, _rp.currency_code ?? "", _rp.show_type).ToList();
                    if (_resultLst == null || _resultLst.Count() == 0) {
                        _rtn.wSuccess = true;
                        _rtn.wMsg += "Record Not Found";
                        return _rtn;
                    }
                    foreach (SUN_GetFreezePenaltySummaryResult _m in _resultLst) {
                        _list.Add(new FreezePenaltySummary() {
                            agent_code = _m.wAgentCode,
                            agent_name = _m.wCName,
                            iou_agent_code = _m.wIOUAgentCode,
                            iou_agent_name = _m.wIOUCName,
                            reference_no = _m.wRefNo,
                            currency_code_TT = _m.wCurrCode_TT,
                            currency_code = _m.wCurrCode,
                            freeze_amount = _m.wNetFreezeAmt ?? 0,
                            penalty_freeze_amount = _m.wNetFreezePenaltyAmt ?? 0
                        }
                        );
                    }

                    _rtn.data = _list;
                    _rtn.wSuccess = true;
                    _rtn.wMsg = "";
                }

            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }

            return _rtn;
        }

        //// 5.1   Get Marker Report (報表- 借貸現況表)
        //[HttpPost]
        ////public HttpResponseMessage GetReportMarker(string pData) {
        //public byte[] GetReportMarker(string pData)
        //{

        //    ReportRepository _reportInfo = new ReportRepository();

        //    byte[] _rtnArr = new byte[0];
        //    bool _isValid = true;
        //    SUN_ReportMarkerRt _rp = JsonConvert.DeserializeObject<SUN_ReportMarkerRt>(pData);
        //    //checking parameters
        //    if (_rp != null)
        //    {
        //        //if (String.IsNullOrEmpty(_rp.agent_codein)) {
        //        //    //ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _grp.msg);
        //        //    _isValid = false;
        //        //}
        //    }
        //    if (_isValid)
        //    {
        //        _rp.company_no = GetCompLst(_rp.company_no);
        //        string strExtend = string.Format("pReport={0}&pAgentCodeIn={1}&pIOUType={2}&pSearchType={3}&pCompanies={4}&pRefNo={5}&pSettleDate={6}&pLineGrp={7}&pShift={8}&pAgentID={9}&" +
        //                             "pAgentCName={10}&pShowSubLevel={11}&pShowOverDueOnly={12}&pAgentSubLevelCName={13}&pShowLevel={14}&pShowLineGrp={15}&pIncludeOthLineGrp={16}&" +
        //                             "pOverDueDays={17}&pType={18}&pLocation={19}&pLocationName={20}&pLocationGrp={21}&pLangCode={22}&pKioskType={23}",
        //                "RMARKERRPT", _rp.agent_codein, _rp.marker_type, _rp.return_type,
        //                _rp.company_no, "", _rp.date, "", "",
        //                "",
        //                "",
        //                _rp.include_under, _rp.show_overdue_only,
        //                "", 0, "", "Y", null,
        //                "IOU", "", "", "", String.IsNullOrEmpty(_rp.language) ? "zh-TW" : _rp.language, "N");

        //        //string strExtend = "pReport=RMARKERRPT&pAgentCodeIn=7000029576&pIOUType=N&pSearchType=O&pCompanies=10,15,16,17,18,19,21,22,23,25,26,40,50,60,70,90&pRefNo=&pSettleDate=2012-08-09&pLineGrp=&pShift=3&pAgentID=&" +
        //        //         "pAgentCName=&pShowSubLevel=N&pShowOverDueOnly=N&pAgentSubLevelCName=&pShowLevel=0&pShowLineGrp=&pIncludeOthLineGrp=Y&" +
        //        //         "pOverDueDays=-5&pType=IOU&pLocation=&pLocationName=&pLocationGrp=&pLangCode=HKG";

        //        if (strExtend != "")
        //        {
        //            __valCollect = HttpUtility.ParseQueryString(strExtend);
        //        }


        //        string _token = GenToken(strExtend);

        //        Data.RequestModels.GetExcelExportRt rt = new Data.RequestModels.GetExcelExportRt();
        //        var rp = _reportInfo.ActiveRptAsync(rt);

        //        _rtnArr = rp.pData;
        //    }

        //    // Test Output
        //    //StreamByteToPDF(_rtnArr);

        //    return _rtnArr;
        //}

        //public string GetCompLst(string pCompLst)
        //{
        //    string _rtn = "";

        //    _rtn = (pCompLst == "0" || pCompLst == "") ? string.Join(",", _dc.GetCompany("", 999, 1, null).Where(q => q.wStatus == 'A' && q.wNotForRolling == 0).Select(q => q.wCompNo).ToArray<int>()).ToString()
        //        : pCompLst;
        //    return _rtn;
        //}

        //public string GenToken(string param)
        //{
        //    string _token = ToGenAccessToken(param);
        //    return _token;
        //}



        //private string ToGenAccessToken(string pParam)
        //{
        //    string __errMsg_wcf = "";
        //    RollsMary.Data.RequestModels.GenAccessTokenRt _rt = new Data.RequestModels.GenAccessTokenRt() { pParam = pParam };
        //    string _token = GenAccessToken(_rt, ref __errMsg_wcf);
        //    //Run_ActiveReport("token=" + _token);
        //    return _token;
        //}

        //public string GenAccessToken(GenAccessTokenRt pRt, ref string pMsg)
        //{
        //    try
        //    {
        //        string _token = System.Guid.NewGuid().ToString();
        //        string _msg = string.Empty;
        //        DateTime _dtCur = DateTime.UtcNow.AddHours(8);
        //        string _valid = "Y";

        //        _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
        //        _dc.SetTokenInsert(_token, _dtCur, _valid, pRt.bUsrId, pRt.pParam, pRt.bIp, ref _msg);

        //        //pMsg = _msg;
        //        pMsg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
        //        return _token;
        //    }
        //    catch (System.Exception _ex)
        //    {
        //        pMsg = _ex.Message;
        //        AcsUtils.WriteEvtLog("UtilInfo.GenAccessToken", _ex);
        //        throw new Exception(_ex.Message);
        //    }
        //}



        // 5.1   Get Marker Report (報表- 借貸現況表)

        [HttpPost]
        //5.1  Get Marker Report (報表- 借貸現況表)
        public byte[] GetReportMarker(string pData) {

            RollsMary.Data.Infos.ReportInfo _reportInfo = new RollsMary.Data.Infos.ReportInfo();

            byte[] _rtnArr = new byte[0];
            bool _isValid = true;
            SUN_ReportMarkerRt _rp = JsonConvert.DeserializeObject<SUN_ReportMarkerRt>(pData);
            //checking parameters
            if (_rp != null) {
                //if (String.IsNullOrEmpty(_rp.agent_codein)) {
                //    //ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _grp.msg);
                //    _isValid = false;
                //}
            }







            if (_isValid) {
                _rp.company_no = _webApiInfo.GetCompLst(_rp.company_no);
                string strExtend = string.Format("pReport={0}&pAgentCodeIn={1}&pIOUType={2}&pSearchType={3}&pCompanies={4}&pRefNo={5}&pSettleDate={6}&pLineGrp={7}&pShift={8}&pAgentID={9}&" +
                                     "pAgentCName={10}&pShowSubLevel={11}&pShowOverDueOnly={12}&pAgentSubLevelCName={13}&pShowLevel={14}&pShowLineGrp={15}&pIncludeOthLineGrp={16}&" +
                                     "pOverDueDays={17}&pType={18}&pLocation={19}&pLocationName={20}&pLocationGrp={21}&pLangCode={22}&pKioskType={23}",
                        "RMARKERRPT", _rp.agent_codein, _rp.marker_type, _rp.return_type,
                        _rp.company_no, "", (_rp.date ?? new DateTime(1900, 1, 1)).ToString(ConstantString.STR_DATE), "", "",
                        "",
                        "",
                        _rp.include_under, _rp.show_overdue_only,
                        "", 0, "", "Y", null,
                        "IOU", "", "", "", String.IsNullOrEmpty(_rp.language) ? "zh-TW" : _rp.language, "N");

                //string strExtend = "pReport=RMARKERRPT&pAgentCodeIn=7000029576&pIOUType=N&pSearchType=O&pCompanies=10,15,16,17,18,19,21,22,23,25,26,40,50,60,70,90&pRefNo=&pSettleDate=2012-08-09&pLineGrp=&pShift=3&pAgentID=&" +
                //         "pAgentCName=&pShowSubLevel=N&pShowOverDueOnly=N&pAgentSubLevelCName=&pShowLevel=0&pShowLineGrp=&pIncludeOthLineGrp=Y&" +
                //         "pOverDueDays=-5&pType=IOU&pLocation=&pLocationName=&pLocationGrp=&pLangCode=HKG";

                if (strExtend != "") {
                    __valCollect = HttpUtility.ParseQueryString(strExtend);
                }

                string _token = _webApiInfo.GenToken(strExtend);

                _rtnArr = _reportInfo.GetActiveReport(_token);
            }

            // Test Output
            //StreamByteToPDF(_rtnArr);

            return _rtnArr;
        }


        // 5.2   Get Marker Tran Report (報表- 借貸提存表)
        [HttpPost]
        public byte[] GetReportMarkerTran(string pData) {

            RollsMary.Data.Infos.ReportInfo _reportInfo = new RollsMary.Data.Infos.ReportInfo();
            byte[] _rtnArr = new byte[0];
            bool _isValid = true;
            RollsMary.Data.RequestModels.WebApi.SUN_ReportMarkerTranRt _rp = JsonConvert.DeserializeObject<RollsMary.Data.RequestModels.WebApi.SUN_ReportMarkerTranRt>(pData);
            //checking parameters
            if (_rp != null) {
            }




            if (_isValid) {
                _rp.company_no = _webApiInfo.GetCompLst(_rp.company_no);
                string _startDate = (_rp.date_from == null) ? "" : ((DateTime)_rp.date_from).ToString("yyyy-MM-dd");
                string _endDate = (_rp.date_to == null) ? "" : ((DateTime)_rp.date_to).ToString("yyyy-MM-dd");



                string strExtend = string.Format("pReport={0}&pAgentCodeIn={1}&pCompanies={2}&pFDate={3}&pTDate={4}&pIOUType={5}&pRefNo={6}&pLineGrp={7}&pAgentID={8}&" +
                                 "pAgentCName={9}&pShowSubLevel={10}&pKioskType={11}&pLangCode={12}&pIsFromAPI={13}",
                                "RMARKERTRANRPT", _rp.agent_codein, _rp.company_no, _startDate, _endDate, _rp.marker_type, "", "", "", "", _rp.include_under, "Y",
                                String.IsNullOrEmpty(_rp.language) ? "zh-TW" : _rp.language, "Y");

                if (strExtend != "") {
                    __valCollect = HttpUtility.ParseQueryString(strExtend);
                }

                string _token = _webApiInfo.GenToken(strExtend);
                _rtnArr = _reportInfo.GetActiveReport(_token);
            }
            // Test Output
            //StreamByteToPDF(_rtnArr);
            return _rtnArr;
        }


        // 5.3   Get Store Report (報表- 存碼細數表)
        [HttpPost]
        public byte[] GetReportStore(string pData) {

            RollsMary.Data.Infos.ReportInfo _reportInfo = new RollsMary.Data.Infos.ReportInfo();
            byte[] _rtnArr = new byte[0];
            bool _isValid = true;
            RollsMary.Data.RequestModels.WebApi.SUN_ReportStoreRt _rp = JsonConvert.DeserializeObject<RollsMary.Data.RequestModels.WebApi.SUN_ReportStoreRt>(pData);
            //checking parameters
            if (_rp != null) {
            }




            DateTime pToDateTime = new DateTime();
            DateTime pFromDateTime = new DateTime();
            string pMsg = "";


            if (!CheckReportDateTime(_rp.date_from, _rp.date_to, ref pFromDateTime, ref pToDateTime, ref pMsg)) {
                SUNCRMApiResponseBase _rtn = new SUNCRMApiResponseBase();
                _rtn.wSuccess = true;
                _rtn.wMessage += pMsg;
                _rp.date_from = pFromDateTime;
                _rp.date_to = pToDateTime;

                byte[] byteArray = Convert.FromBase64String("77u/PD94bWwgdmVyc2lvbj0iMS4wIiBlbmNvZGluZz0idXRmLTgiPz4NCjxyZXN1bHQ+DQogIDxNc2c+U3VjY2VzczwvTXNnPg0KICA8RGF0ZXRpbWU+MjAyMC0wNy0yOCAxNzowMDoyNDwvRGF0ZXRpbWU+DQogIDxDb3VudD4wPC9Db3VudD4NCjwvcmVzdWx0Pg==");
                return byteArray;
            } else {

                _rp.date_from = pFromDateTime;
                _rp.date_to = pToDateTime;
            }


            if (_isValid) {
                //_rp.company_no = _webApiInfo.GetCompLst(_rp.company_no);
                string _startDate = (_rp.date_from == null) ? "" : ((DateTime)_rp.date_from).ToString("yyyy-MM-dd");
                string _endDate = (_rp.date_to == null) ? "" : ((DateTime)_rp.date_to).ToString("yyyy-MM-dd");

                string strExtend = string.Format("pReport={0}&pCompNo={1}&pCageCodeIn={2}&pAgentCodeIn={3}&pTAgentCode={4}&pFDate={5}&pTDate={6}&pType={7}&pSearchType={8}&pLineGrp={9}&" +
                                          "pCompanies={10}&pVoucherNo={11}&pIsInternal={12}&pKioskType={13}&pLangCode={14}",
                                   "CHIPSTORE1RPT_NOLINEGRP", _rp.company_no.ToString(), "", _rp.agent_codein, "", _startDate,
                                   _endDate, "DTL", _rp.return_type, "", "", "", "N", "Y",
                                   String.IsNullOrEmpty(_rp.language) ? "zh-TW" : _rp.language);
                if (strExtend != "") {
                    __valCollect = HttpUtility.ParseQueryString(strExtend);
                }

                string _token = _webApiInfo.GenToken(strExtend);

                _rtnArr = _reportInfo.GetActiveReport(_token);
            }
            // Test Output
            //StreamByteToPDF(_rtnArr);
            return _rtnArr;
        }

        // 5.4   Get Rolling Summary Report (報表- 轉碼總數表)
        [HttpPost]
        public byte[] GetReportRollingSummary(string pData) {

            RollsMary.Data.Infos.ReportInfo _reportInfo = new RollsMary.Data.Infos.ReportInfo();
            byte[] _rtnArr = new byte[0];
            bool _isValid = true;
            RollsMary.Data.RequestModels.WebApi.SUN_ReportRollingSummaryRt _rp = JsonConvert.DeserializeObject<RollsMary.Data.RequestModels.WebApi.SUN_ReportRollingSummaryRt>(pData);
            //checking parameters
            if (_rp != null) {
            }


            string pOutYearMth = "";
            string pMsg = "";
            if (!CheckActiveYearMth(_rp.period, ref pOutYearMth, ref pMsg)) {
                SUNCRMApiResponseBase _rtn = new SUNCRMApiResponseBase();
                _rtn.wSuccess = true;
                _rtn.wMessage += pMsg;
                _rp.period = pOutYearMth;
                byte[] byteArray = Convert.FromBase64String("77u/PD94bWwgdmVyc2lvbj0iMS4wIiBlbmNvZGluZz0idXRmLTgiPz4NCjxyZXN1bHQ+DQogIDxNc2c+U3VjY2VzczwvTXNnPg0KICA8RGF0ZXRpbWU+MjAyMC0wNy0yOCAxNzowMDoyNDwvRGF0ZXRpbWU+DQogIDxDb3VudD4wPC9Db3VudD4NCjwvcmVzdWx0Pg==");
              
                return byteArray;
            }




            if (_isValid) {
                _rp.company_no = _webApiInfo.GetCompLst(_rp.company_no);
                string strExtend = string.Format("pReport={0}&pAgentLevel={1}&pAgentCodeIn={2}&pCompanies={3}&pShowSubLevel={4}&pFDate={5}&pTDate={6}&pYearMth={7}&pAmt={8}&pLineGrp={9}&" +
                                          "pAgentCName={10}&pAgentSubLevelCName={11}&pAgentCode={12}&pIncludeOthLineGrp={13}&pShowLineGrp={14}&pGroupByCardCode={15}&pKioskType={16}&" +
                                          "pRtnCur={17}&pLocationGrp={18}&pLangCode={19}&pIsFromAPI={20}&pIsCompAcc={21}&pIsSCMTelB={22}&pCurrCode={23}",
                                          "ROLLING1RPT",        //pReport
                                          0,                    //pAgentLevel 
                                          _rp.agent_codein,     //pAgentCodeIn
                                          _rp.company_no,       //pCompanies
                                          _rp.include_under,    //pShowSubLevel
                                          null,                 //pFDate
                                          null,                 //pTDate
                                          _rp.period,           //pYearMth
                                          null,                 //pAmt
                                          "",                   //pLineGrp
                                          "",                   //pAgentCName
                                          "",                   //pAgentSubLevelCName
                                          "",                   //pAgentCode
                                          "Y",                  //pIncludeOthLineGrp
                                          "",                   //pShowLineGrp
                                          "Y",                  //pGroupByCardCode
                                          "Y",                  // KiokskType
                                          "",                   //pRtnCur
                                          "", String.IsNullOrEmpty(_rp.language) ? "zh-TW" : _rp.language, "Y", "N", "N", _rp.currency_code);

                if (strExtend != "") {
                    __valCollect = HttpUtility.ParseQueryString(strExtend);
                }

                string _token = _webApiInfo.GenToken(strExtend);

                _rtnArr = _reportInfo.GetActiveReport(_token);
            }
            // Test Output
            //StreamByteToPDF(_rtnArr);
            return _rtnArr;
        }

        // 5.5   Get Rolling Detail Report (報表- 轉碼細數表)
        [HttpPost]
        public byte[] GetReportRollingDetail(string pData) {

            RollsMary.Data.Infos.ReportInfo _reportInfo = new RollsMary.Data.Infos.ReportInfo();
            byte[] _rtnArr = new byte[0];
            bool _isValid = true;
            RollsMary.Data.RequestModels.WebApi.SUN_ReportRollingDetailRt _rp = JsonConvert.DeserializeObject<RollsMary.Data.RequestModels.WebApi.SUN_ReportRollingDetailRt>(pData);
            //checking parameters
            if (_rp != null) {
            }



            string pOutYearMth = "";
            string pMsg = "";
            if (!CheckActiveYearMth((_rp.period), ref pOutYearMth, ref pMsg)) {
                SUNCRMApiResponseBase _rtn = new SUNCRMApiResponseBase();
                _rtn.wSuccess = true;
                _rtn.wMessage += pMsg;

                byte[] byteArray = Convert.FromBase64String("77u/PD94bWwgdmVyc2lvbj0iMS4wIiBlbmNvZGluZz0idXRmLTgiPz4NCjxyZXN1bHQ+DQogIDxNc2c+U3VjY2VzczwvTXNnPg0KICA8RGF0ZXRpbWU+MjAyMC0wNy0yOCAxNzowMDoyNDwvRGF0ZXRpbWU+DQogIDxDb3VudD4wPC9Db3VudD4NCjwvcmVzdWx0Pg==");
              
               
                return byteArray;

            }

            if (_isValid) {
                //_rp.company_no = _webApiInfo.GetCompLst(_rp.company_no);
                string strExtend = string.Format("pReport={0}&pAgentCodeIn={1}&pCompanies={2}&pFDate={3}&pTDate={4}&pYearMth={5}&pAmt={6}&pLevelSet={7}&pLineGrp={8}&pGroupByCardCode={9}&pKioskType={10}&pLangCode={11}&pCurrCode={12}",
                                "Rolling2", _rp.agent_codein, _rp.company_no, null, null, _rp.period, null,
                                0, "", "N", "Y",
                                String.IsNullOrEmpty(_rp.language) ? "zh-TW" : _rp.language, _rp.currency_code);

                if (strExtend != "") {
                    __valCollect = HttpUtility.ParseQueryString(strExtend);
                }

                string _token = _webApiInfo.GenToken(strExtend);

                _rtnArr = _reportInfo.GetActiveReport(_token);
            }

            // Test Output
            //StreamByteToPDF(_rtnArr);
            return _rtnArr;
        }

        // 5.6   Get Expenses Report (報表-消費報表)
        [HttpPost]
        public byte[] GetReportExpense(string pData) {

            RollsMary.Data.Infos.ReportInfo _reportInfo = new RollsMary.Data.Infos.ReportInfo();
            byte[] _rtnArr = new byte[0];
            bool _isValid = true;
            RollsMary.Data.RequestModels.WebApi.SUN_ReportExpenseRt _rp = JsonConvert.DeserializeObject<RollsMary.Data.RequestModels.WebApi.SUN_ReportExpenseRt>(pData);
            //checking parameters
            if (_rp != null) {
            }



            DateTime pToDateTime = new DateTime();
            DateTime pFromDateTime = new DateTime();
            string pMsg = "";


            if (!CheckReportDateTime(_rp.date_from, _rp.date_to, ref pFromDateTime, ref pToDateTime, ref pMsg)) {
                SUNCRMApiResponseBase _rtn = new SUNCRMApiResponseBase();
                _rtn.wSuccess = true;
                _rtn.wMessage += pMsg;
                _rp.date_from = pFromDateTime;

                _rp.date_to = pToDateTime;
                 byte[] byteArray = Convert.FromBase64String("77u/PD94bWwgdmVyc2lvbj0iMS4wIiBlbmNvZGluZz0idXRmLTgiPz4NCjxyZXN1bHQ+DQogIDxNc2c+U3VjY2VzczwvTXNnPg0KICA8RGF0ZXRpbWU+MjAyMC0wNy0yOCAxNzowMDoyNDwvRGF0ZXRpbWU+DQogIDxDb3VudD4wPC9Db3VudD4NCjwvcmVzdWx0Pg==");
              
                return byteArray;
            } else {

                _rp.date_from = pFromDateTime;
                _rp.date_to = pToDateTime;
            }




            if (_isValid) {
                //_rp.company_no = _webApiInfo.GetCompLst(_rp.company_no);
                string _startDate = (_rp.date_from == null) ? "" : ((DateTime)_rp.date_from).ToString("yyyy-MM-dd");
                string _endDate = (_rp.date_to == null) ? "" : ((DateTime)_rp.date_to).ToString("yyyy-MM-dd");
                string strExtend = string.Format("pReport={0}&pCompNo={1}&pCageCodeIn={2}&pExpCode={3}&pPrtGrp={4}" +
                                               "&pFDate={5}&pTDate={6}&pLineGrp={7}&pAgentCode={8}&pYearMth={9}&pVoucherNo={10}" +
                                               "&pRoomNo={11}&pExpSite={12}&&pKioskType={13}&pLangCode={14}"
                                               , "rExpenseTranKioskReport", _rp.company_no, "", "", ""
                                               , _startDate, _endDate
                                               , "", _rp.agent_codein, "", "", "", "", "Y",
                                               String.IsNullOrEmpty(_rp.language) ? "zh-TW" : _rp.language);

                if (strExtend != "") {
                    __valCollect = HttpUtility.ParseQueryString(strExtend);
                }

                string _token = _webApiInfo.GenToken(strExtend);

                _rtnArr = _reportInfo.GetActiveReport(_token);
            }
            // Test Output
            //StreamByteToPDF(_rtnArr);
            return _rtnArr;
        }

        // 5.7   Get Commission Report (報表-出糧報表)
        [HttpPost]
        public byte[] GetReportCommission(string pData) {

            RollsMary.Data.Infos.ReportInfo _reportInfo = new RollsMary.Data.Infos.ReportInfo();
            byte[] _rtnArr = new byte[0];
            bool _isValid = true;
            RollsMary.Data.RequestModels.WebApi.SUN_ReportCommissionRt _rp = JsonConvert.DeserializeObject<RollsMary.Data.RequestModels.WebApi.SUN_ReportCommissionRt>(pData);
            Data.DataContext.ReportContext.GetSalaryPDF_ByAgentCodeInResult _salaryRtn = null;
            //checking parameters
            if (_rp != null) {
            }


            string pOutYearMth = "";
            string pMsg = "";
            if (!CheckActiveYearMth(_rp.period, ref pOutYearMth, ref pMsg)) {
                SUNCRMApiResponseBase _rtn = new SUNCRMApiResponseBase();
                _rtn.wSuccess = true;
                _rtn.wMessage += pMsg;
                _rp.period = pOutYearMth;

                byte[] byteArray = Convert.FromBase64String("77u/PD94bWwgdmVyc2lvbj0iMS4wIiBlbmNvZGluZz0idXRmLTgiPz4NCjxyZXN1bHQ+DQogIDxNc2c+U3VjY2VzczwvTXNnPg0KICA8RGF0ZXRpbWU+MjAyMC0wNy0yOCAxNzowMDoyNDwvRGF0ZXRpbWU+DQogIDxDb3VudD4wPC9Db3VudD4NCjwvcmVzdWx0Pg==");
              return byteArray;
            }



            if (_isValid) {
                //_rp.company_no = _webApiInfo.GetCompLst(_rp.company_no);
                List<RollsMary.Data.DataContext.WebApiContext.GetSettleTranByAgentCodeInYearMthResult> _Lst = _webApiInfo.GetSettleTranByAgentCodeInYearMth(_rp.agent_codein, _rp.period);
                if (_Lst.Any()) {

                    RollsMary.Data.DataContext.WebApiContext.GetSettleTranByAgentCodeInYearMthResult __workingRecord = new RollsMary.Data.DataContext.WebApiContext.GetSettleTranByAgentCodeInYearMthResult();
                    RollsMary.Data.DataContext.WebApiContext.GetSettleTranByAgentCodeInYearMthResult _temp = _Lst.FirstOrDefault();
                    __workingRecord.wAgentCodeIn = _temp.wAgentCodeIn.ToString();
                    __workingRecord.wYearMth = _temp.wYearMth.ToString();
                    __workingRecord.wPaidCompNo = _temp.wPaidCompNo;
                    __workingRecord.wLineGrp = _temp.wLineGrp.ToString();
                    __workingRecord.wPaidBy = _temp.wPaidBy;
                    __workingRecord.wLocationGrp = _Lst.Where(q => q.wLocationGrp == "mac01").Any() ? "mac01" : _temp.wLocationGrp;
                    string strExtend = "";

                    // For Testing, must REMOVE in LIVE
                    //_salaryRtn = _reportInfo.GetSalaryPDF_ByAgentCodeIn(__workingRecord.wAgentCodeIn, __workingRecord.wYearMth, "SALARY_PREVIEW").FirstOrDefault();

                    if (string.Compare(__workingRecord.wYearMth, "201508") <= 0) {
                        strExtend = string.Format("pReport={0}&pAgentCodeIns={1}&pYearMth={2}&pCompNo={3}&pLineGrp={4}&pUpdBy={5}&pKioskType={6}&pLocationGrp={7}&" +
                                                        "pIsIncludeSummaryDownDtl={8}&pIsIncludeFoodDrinkBF={9}&pIsIncludeMarkerRpt={10}&pIsIncludeExpenseBF={11}&pWatermark={12}",
                                           "rSalarySummary", __workingRecord.wAgentCodeIn,
                                           __workingRecord.wYearMth,
                                           __workingRecord.wPaidCompNo,
                                           __workingRecord.wLineGrp,
                                           __workingRecord.wPaidBy, "Y", __workingRecord.wLocationGrp,
                                           "Y", "Y", "Y", "Y", "PREVIEW"
                                           );
                    } else {
                        string _reportName = "";
                        //_reportName = string.Compare(__workingRecord.wYearMth, "201512") >= 0 ? "rSalaryComplex2" : "rSalaryComplex";
                        if (string.Compare(__workingRecord.wYearMth, "201512") < 0)
                            _reportName = "rSalaryComplex";
                        else if (string.Compare(__workingRecord.wYearMth, "201512") >= 0 && string.Compare(__workingRecord.wYearMth, "201604") < 0)
                            _reportName = "rSalaryComplex2";
                        else {
                            _reportName = "rSalaryStatement";

                            _salaryRtn = _reportInfo.GetSalaryPDF_ByAgentCodeIn(__workingRecord.wAgentCodeIn, __workingRecord.wYearMth, "SALARY_PREVIEW").FirstOrDefault();
                        }

                        strExtend = string.Format("pReport={0}&pAgentCodeIns={1}&pYearMth={2}&pCompNo={3}&pLineGrp={4}&pUpdBy={5}&pUseOldFormat={6}&pReprint=1&pPreview=1&" +
                                                  "pLocationGrp={7}&pTryRunMode={8}&" +
                                                  "pIsIncludeSummaryDownDtl={9}&pIsIncludeFoodDrinkBF={10}&pIsIncludeMarkerRpt={11}&pIsIncludeExpenseBF={12}&pIsIncludeMthEndExpense={13}&pLangCode={14}&pLocationGrpDtl={15}&pWatermark={16}",
                                          _reportName, __workingRecord.wAgentCodeIn,
                                          __workingRecord.wYearMth,
                                          "95",         //中中央賬房 //  __workingRecord.wPaidCompNo,                                                        
                                          __workingRecord.wLineGrp,
                                          __workingRecord.wPaidBy,
                                          "N",
                                          "",
                                          "N",     // TryRunMode
                                          "Y",
                                          "Y",
                                          "Y",
                                          "Y",
                                          "Y",
                                          String.IsNullOrEmpty(_rp.language) ? "zh-TW" : _rp.language,
                                           "",
                                           "PREVIEW"
                                          );
                    }
                    if (strExtend != "") {
                        __valCollect = HttpUtility.ParseQueryString(strExtend);
                    }

                    if (_salaryRtn == null) {
                        string _token = _webApiInfo.GenToken(strExtend);
                        _rtnArr = _reportInfo.GetActiveReport(_token);
                    } else {
                        // return file from eDocumnet if exist
                        _rtnArr = _salaryRtn.wFileData.ToArray();
                    }

                }

            }
            // Test Output
            //StreamByteToPDF(_rtnArr);
            return _rtnArr;
        }

        // 5.8   Get Marker Report (報表- 借貸現況表 (海外))
        [HttpPost]
        //http://localhost/RollsMary.WebAPI.UO/apiUO/v1/GetReportMarkerForeign/?pData={"agent_codein":"","return_type":"O","include_under":"N","show_overdue_only":"N","company_no":"10,15,16,17,18,19,21,22,23,25,26,40,50,60,70,90","date":"2014-04-20","language":"zh-TW"}
        public byte[] GetReportMarkerForeign(string pData) {

            RollsMary.Data.Infos.ReportInfo _reportInfo = new RollsMary.Data.Infos.ReportInfo();
            byte[] _rtnArr = new byte[0];
            bool _isValid = true;
            RollsMary.Data.RequestModels.WebApi.SUN_ReportSpecialMarkerRt _rp = JsonConvert.DeserializeObject<RollsMary.Data.RequestModels.WebApi.SUN_ReportSpecialMarkerRt>(pData);
            //checking parameters
            if (_rp != null) {
                //if (String.IsNullOrEmpty(_rp.agent_codein)) {
                //    //ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _grp.msg);
                //    _isValid = false;
                //}
            }
            if (_isValid) {
                _rp.company_no = _webApiInfo.GetCompLst(_rp.company_no);
                string strExtend =

                string.Format(string.Concat("pReport={0}&pAgentCodeIn={1}&pSearchType={2}&pShowSubLevel={3}&pShowOverDueOnly={4}&pCompanies={5}&pRefNo={6}",
                    "&pSettleDate={7}&pShift={8}&pShowLevel={9}&pShowLineGrp={10}&pIncludeOthLineGrp={11}&pOverDueDays={12}&pLineGrp={13}",
                    "&pShowNonSettle={14}&pOperateRefNo={15}&pForeignTourNo={16}&pLangCode={17}"),
                    "RFORSPECIALMARKERRPT", _rp.agent_codein, _rp.return_type, _rp.include_under, _rp.show_overdue_only, _rp.company_no, "",
                    _rp.date, "3", 0, "", "Y", null, "", "N", "", "", String.IsNullOrEmpty(_rp.language) ? "zh-TW" : _rp.language
                    );

                if (strExtend != "") {
                    __valCollect = HttpUtility.ParseQueryString(strExtend);
                }

                string _token = _webApiInfo.GenToken(strExtend);

                _rtnArr = _reportInfo.GetActiveReport(_token);
            }

            // Test Output
            //StreamByteToPDF(_rtnArr);
            return _rtnArr;
        }

        // 5.9   Get Marker Report (報表- 借貸現況表 (營運))
        //http://localhost/RollsMary.WebAPI.UO/apiUO/v1/GetReportMarkerOperate/?pData={"agent_codein":"","return_type":"O","include_under":"N","show_overdue_only":"","company_no":"10,40,50,90,27,16,86,19,21,24,29,22,60,70,18,61,15,23,25,26,80,28,85,62,95","date":"2015-09-17","language":"zh-TW"}
        [HttpPost]
        public byte[] GetReportMarkerOperate(string pData) {

            RollsMary.Data.Infos.ReportInfo _reportInfo = new RollsMary.Data.Infos.ReportInfo();
            byte[] _rtnArr = new byte[0];
            bool _isValid = true;
            RollsMary.Data.RequestModels.WebApi.SUN_ReportSpecialMarkerRt _rp = JsonConvert.DeserializeObject<RollsMary.Data.RequestModels.WebApi.SUN_ReportSpecialMarkerRt>(pData);
            //checking parameters
            if (_rp != null) {
                //if (String.IsNullOrEmpty(_rp.agent_codein)) {
                //    //ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _grp.msg);
                //    _isValid = false;
                //}
            }
            if (_isValid) {
                _rp.company_no = _webApiInfo.GetCompLst(_rp.company_no);
                string strExtend =

                string.Format(string.Concat("pReport={0}&pAgentCodeIn={1}&pSearchType={2}&pShowSubLevel={3}&pShowOverDueOnly={4}&pCompanies={5}&pRefNo={6}",
                    "&pSettleDate={7}&pShift={8}&pShowLevel={9}&pShowLineGrp={10}&pIncludeOthLineGrp={11}&pOverDueDays={12}&pLineGrp={13}",
                    "&pShowNonSettle={14}&pOperateRefNo={15}&pForeignTourNo={16}&pLangCode={17}"),
                    "RSPECIALMARKERRPT", _rp.agent_codein, _rp.return_type, _rp.include_under, _rp.show_overdue_only, _rp.company_no, "",
                    _rp.date, "3", 0, "", "Y", null, "", "N", "", "", String.IsNullOrEmpty(_rp.language) ? "zh-TW" : _rp.language
                    );

                if (strExtend != "") {
                    __valCollect = HttpUtility.ParseQueryString(strExtend);
                }

                string _token = _webApiInfo.GenToken(strExtend);

                _rtnArr = _reportInfo.GetActiveReport(_token);
            }
            // Test Output
            //StreamByteToPDF(_rtnArr);
            return _rtnArr;
        }

        // 6.1   Get Agent SMS By Phone No By Sequence. (SMS 查詢 依 Phone No.)
        [HttpPost]
        public AgentSMSByPhoneNoBySequenceLst GetAgentSMSByPhoneNoBySequence(string pData) {
            AgentSMSByPhoneNoBySequenceLst _rtn = new AgentSMSByPhoneNoBySequenceLst();
            List<AgentSMSByPhoneNoBySequence> _list = new List<AgentSMSByPhoneNoBySequence>();
            bool _isValid = true;
            try {
                SUN_GetAgentSMSByPhoneNoBySequenceRt _rp = JsonConvert.DeserializeObject<SUN_GetAgentSMSByPhoneNoBySequenceRt>(pData);

                //checking parameters
                if (_rp != null) {
                    if (String.IsNullOrEmpty(_rp.dial_code)) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: dial_code; ";
                        _isValid = false;
                    } else if (String.IsNullOrEmpty(_rp.phone_no)) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: phone_no; ";
                        _isValid = false;
                    }
                    if (_rp.top <= 0) {
                        _rp.top = 50;
                    }
                }


                DateTime pToDateTime = new DateTime();
                DateTime pFromDateTime = new DateTime();
                string pMsg = "";




                if (!CheckDateTime(_rp.datetime_from, _rp.datetime_to, ref pFromDateTime, ref pToDateTime, ref pMsg)) {

                    _rtn.wSuccess = true;
                    _rtn.wMsg += pMsg;
                    _rp.datetime_from = pFromDateTime;
                    _rp.datetime_to = pToDateTime;

                    return _rtn;
                }










                if (_isValid) {
                    List<SUN_GetAgentSMSByPhoneNoBySequenceResult> _resultLst = _dc_api.SUN_GetAgentSMSByPhoneNoBySequence(_rp.dial_code, _rp.phone_no, _rp.datetime_from, _rp.datetime_to, _rp.top, _rp.sms_type, _rp.sms_grp, _rp.company_no, _rp.message_contain).ToList();
                    if (_resultLst == null || _resultLst.Count() == 0) {
                        _rtn.wSuccess = true;
                        _rtn.wMsg += "Record Not Found";
                        return _rtn;
                    }
                    int sIndexStartM;
                    int sIndexEndM;
                    int sIndexStartUM;
                    int sIndexEndUM;
                    string sMaskMessage;
                    string sUnMaskMessage;
                    string sMaskNameTag;
                    string sMaskName;
                    string sUnMaskNameTag;
                    string sUnMaskName;
                    foreach (SUN_GetAgentSMSByPhoneNoBySequenceResult _m in _resultLst) {
                        sUnMaskMessage = _m.wMessage;
                        sMaskMessage = _m.wMessage;
                        while (sUnMaskMessage.Contains("&#&") || sUnMaskMessage.Contains("&*&")) {
                            sMaskNameTag = "";
                            sMaskName = "";
                            sUnMaskNameTag = "";
                            sUnMaskName = "";

                            if (sUnMaskMessage.Contains("&*&")) {
                                sIndexStartM = sMaskMessage.IndexOf("&*&");

                                sIndexEndM = sMaskMessage.IndexOf("&*&", sIndexStartM + 3);

                                sMaskNameTag = sMaskMessage.Substring(sIndexStartM, ((sIndexEndM + 3) - sIndexStartM));

                                sMaskName = sMaskMessage.Substring(sIndexStartM + 3, (sIndexEndM - (sIndexStartM + 3)));
                            }

                            if (sUnMaskMessage.Contains("&#&")) {
                                sIndexStartUM = sUnMaskMessage.IndexOf("&#&");

                                sIndexEndUM = sUnMaskMessage.IndexOf("&#&", sIndexStartUM + 3);

                                sUnMaskNameTag = sUnMaskMessage.Substring(sIndexStartUM, ((sIndexEndUM + 3) - sIndexStartUM));

                                sUnMaskName = sUnMaskMessage.Substring(sIndexStartUM + 3, (sIndexEndUM - (sIndexStartUM + 3)));

                            }

                            if (!string.IsNullOrEmpty(sMaskNameTag)) {
                                sMaskMessage = sMaskMessage.Replace(sMaskNameTag, sMaskName);
                                sUnMaskMessage = sUnMaskMessage.Replace(sMaskNameTag, "");
                            }
                            if (!string.IsNullOrEmpty(sUnMaskNameTag)) {
                                sUnMaskMessage = sUnMaskMessage.Replace(sUnMaskNameTag, sUnMaskName);
                                sMaskMessage = sMaskMessage.Replace(sUnMaskNameTag, "");
                            }
                        }

                        _list.Add(new AgentSMSByPhoneNoBySequence() {
                            agent_codein = _m.wAgentCodeIn,
                            datetime = _m.wSendDateTime,
                            sms_type_TT = _m.wSMSType_TT,
                            sms_type = _m.wSMSType,
                            sms_grp_TT = _m.wSMSGrp_TT,
                            sms_grp = _m.wSMSGrp,
                            company_no_TT = _m.wCompNo_TT,
                            company_no = _m.wCompNo.GetValueOrDefault(),
                            messageid = _m.wMessageId.GetValueOrDefault(),
                            company_name = _m.wCompCName,
                            sms_message = sUnMaskMessage
                        });
                    }

                    _rtn.data = _list;
                    _rtn.wSuccess = true;
                    _rtn.wMsg = "";
                }

            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }

            return _rtn;
        }

        //public void GetReportMarker(string pData)
        //{
        //    bool _isValid = true;
        //    try
        //    {
        //        SUN_ReportMarkerRt _rp = JsonConvert.DeserializeObject<SUN_ReportMarkerRt>(pData);

        //        //checking parameters
        //        if (_rp != null)
        //        {
        //            if (String.IsNullOrEmpty(_rp.agent_codein))
        //            {
        //                //ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _grp.msg);
        //                _isValid = false;
        //            }
        //        }
        //        if (_isValid)
        //        {
        //            _dc.SUN_GetRptMarker(_rp, ref __errMsg);
        //            SUN_ReportParamRt _result = _webApiInfo.SUN_GetRptMarker(_rp, ref __errMsg);
        //            Here i need to redirect to a aspx page.
        //            var response = Request.CreateResponse(HttpStatusCode.Moved);
        //            response.Headers.Location = new Uri(String.Format("http://{0}/Rollex.Web/ActiveReport.aspx?token={1}", _result.uri_host + ":" + _result.uri_port, _result.token));
        //            return response;
        //        }
        //    }
        //    catch (Exception ex)
        //    {
        //        //_rtn.ThrowException(ex);
        //        //ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _grp.msg);
        //    }

        //}

        //    // Get SMS Notify Settting
        //    /*
        //    [HttpPost]
        //    public SMSNotifySettingLst GetSMSNotifySetting(string pData) {
        //        List<SMSNotifySetting> _list = new List<SMSNotifySetting>();
        //        SMSNotifySettingLst _rtn = new SMSNotifySettingLst();

        //        bool _isValid = true;
        //        try {
        //            SUN_SMSNotifySettingRt _rp = JsonConvert.DeserializeObject<SUN_SMSNotifySettingRt>(pData);

        //            //checking parameters
        //            if (_rp != null) {
        //                if (String.IsNullOrEmpty(_rp.agent_codein)) {
        //                    _rtn.wSuccess = false;
        //                    _rtn.wMsg += "Missing parameter: agent_codein; ";
        //                    _isValid = false;
        //                }
        //            }
        //            if (_isValid) {
        //                List<SUN_GetSMSNotifySettingResult> _resultLst = _webApiInfo.SUN_GetSMSSetting(_rp, ref __errMsg);
        //                if (_resultLst == null) {
        //                    _rtn.wSuccess = false;
        //                    _rtn.wMsg += "Agent Not Found; ";
        //                    _isValid = false;
        //                    return _rtn;
        //                }
        //                foreach (SUN_GetSMSNotifySettingResult _m in _resultLst) {
        //                    _list.Add(new SMSNotifySetting() {
        //                        GroupID = _m.wGrpID,
        //                        Type = _m.wType,
        //                        Status = _m.wStatus
        //                    });
        //                }
        //                _rtn.data = _list;
        //                _rtn.wSuccess = true;
        //                _rtn.wMsg = "";
        //            }

        //        } catch (Exception ex) {
        //            _rtn.ThrowException(ex);
        //        }

        //        return _rtn;
        //    }
        //    */


        [HttpPost]
        //7.1Get Sub Agent Latest (下線管理列表-依類型) - - agent 輸入自己
        public AgentInfoByTypeLst GetSubAgentLatest(string pData) {
            AgentInfoByTypeLst _rtn = new AgentInfoByTypeLst();
            List<AgentInfoByType> _list = new List<AgentInfoByType>();
            bool _isValid = true;
            try {
                SUN_AgentInfoByTypeRt _rp = JsonConvert.DeserializeObject<SUN_AgentInfoByTypeRt>(pData);

                //checking parameters
                if (_rp != null) {
                    if (String.IsNullOrEmpty(_rp.agent_codein)) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: agent_codein; ";
                        _isValid = false;
                    }
                    if (String.IsNullOrEmpty(_rp.show_type)) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: show_type; ";
                        _isValid = false;
                    }
                }



                if (_isValid) {
                    _rtn.agent_codein_up = _rp.agent_codein;
                    GetAgentByCodeInResult _agent = _dc_api.GetAgentByCodeIn(_rp.agent_codein).FirstOrDefault();
                    if (_agent != null) {
                        _rtn.agent_code_up = _agent.wAgentCode;
                        _rtn.agent_name_up = _agent.wCName;
                    }

                    List<SUN_GetSubAgentInfoByTypeResult> _resultLst = _dc_api.SUN_GetSubAgentInfoByType(_rp.agent_codein, _rp.currency_code, _rp.show_type, "", _rp.agent_name, _rp.type).ToList();
                    if (_resultLst == null || _resultLst.Count() == 0) {
                        _rtn.wSuccess = true;
                        _rtn.wMsg += "Record Not Found";
                        return _rtn;
                    }
                    SUN_GetSubAgentInfoByTypeResult _agent_up = _resultLst.FirstOrDefault();
                    _rtn.agent_codein_up = _agent_up.wAgentCodeIn_up;
                    _rtn.agent_code_up = _agent_up.wAgentCode_up;
                    _rtn.agent_name_up = _agent_up.wAgentCName_up;
                    _rtn.agent_level_up = _agent_up.wAgentLevel_up;

                    foreach (SUN_GetSubAgentInfoByTypeResult _m in _resultLst) {
                        _list.Add(new AgentInfoByType() {
                            //直屬上線                        
                            agent_code_uplevel = _m.wUpLvlAgentCode,
                            agent_codein_uplevel = _m.wUpLvlAgentCodeIn,
                            agent_name_uplevel = _m.wUpLvlAgentCName,
                            agent_level_uplevel = _m.wUpLvlAgentLevel,

                            agent_code = _m.wAgentCode,
                            agent_codein = _m.wAgentCodeIn,
                            agent_level = _m.wAgentLevel,
                            agent_name = _m.wAgentCName,
                            currency_code_TT = _m.wCurrCode_TT,
                            currency_code = _m.wCurrCode,
                            amount = _m.wAmount ?? 0,
                            latest_transaction_datetime = _m.wLatest_Tran_DateTime,
                            type = _m.wType //20180528 OP#19300 Feature [一熊API] 加返回轉碼數, 即出轉碼和上下數 A, B數Type

                        });
                    }

                    _rtn.data = _list;
                    _rtn.wSuccess = true;
                    _rtn.wMsg = "";
                }

            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }

            return _rtn;
        }

        //7.2   Get Sub Agent Information(下線管理 – 下線戶口資料)
        [HttpPost]
        public AgentInfoDtl GetSubAgentInfo(string pData) {
            AgentInfoDtl _rtn = new AgentInfoDtl();
            bool _isValid = true;
            try {
                SUN_AgentSummaryRt _rp = JsonConvert.DeserializeObject<SUN_AgentSummaryRt>(pData);

                //checking parameters
                if (_rp != null) {
                    if (String.IsNullOrEmpty(_rp.agent_codein)) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: agent_codein; ";
                        _isValid = false;
                    }
                }

                string pOutYearMth = "";
                string pMsg = "";
                if (!CheckActiveYearMth(_rp.yearmth, ref pOutYearMth, ref pMsg)) {
                    _rtn.wSuccess = true;
                    _rtn.wMsg += pMsg;
                    _rp.yearmth = pOutYearMth;
                    return _rtn;
                }



                if (_isValid) {
                    SUN_GetAgentInfoResult _result = _dc_api.SUN_GetAgentInfo(_rp.agent_codein).FirstOrDefault();
                    if (_result == null) {
                        _rtn.wSuccess = true;
                        _rtn.wMsg += "Record Not Found";
                        return _rtn;
                    }
                    if (_result != null) {
                        _rtn.agent_code = _result.wAgentCode;
                        _rtn.agent_codein = _result.wAgentCodeIn;
                        _rtn.agent_name = _result.wCName;
                        _rtn.nationality_code_TT = _result.wNationalityCode_TT;
                        _rtn.nationality_code = _result.wNationalityCode;
                        _rtn.nationality = _result.wNationality;
                        _rtn.gender = _result.wSex.ToString();
                        _rtn.account_type_code_TT = _result.wAccountTypeCode_TT;
                        _rtn.account_type_code = _result.wAccountTypeCode;
                        _rtn.account_type = _result.wAccountType;
                        _rtn.create_date = _result.wCreateDate;
                        _rtn.phone_no = _result.wTel;
                        _rtn.sms_no = _result.wTelSMS;
                        _rtn.sms_no_rolling = _result.wTelSMS_Roll;
                        _rtn.id_no = _result.wIDNo;
                        _rtn.agent_tiers = _result.wAgentTiers;

                    }
                    _rtn.wSuccess = true;
                    _rtn.wMsg = "";
                }

            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }

            return _rtn;
        }


        //7.2.1   Get Agent Level Info (上線列表)–輸入下線查找上線層級
        [HttpPost]
        public AgentLevelInfoLst GetAgentLevelInfo(string pData) {
            AgentLevelInfoLst _rtn = new AgentLevelInfoLst();
            List<AgentLevelInfo> _list = new List<AgentLevelInfo>();
            bool _isValid = true;
            try {
                SUN_AgentLevelInfoRt _rp = JsonConvert.DeserializeObject<SUN_AgentLevelInfoRt>(pData);

                //checking parameters
                if (_rp != null) {
                    if (String.IsNullOrEmpty(_rp.agent_codein)) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: agent_codein; ";
                        _isValid = false;
                    }
                }
                if (_isValid) {
                    List<SUN_GetAgentLevelInfoResult> _resultLst = _dc_api.SUN_GetAgentLevelInfo(_rp.agent_codein).ToList();

                    if (_resultLst == null || _resultLst.Count() == 0) {
                        _rtn.wSuccess = true;
                        _rtn.wMsg += "Record Not Found";
                        return _rtn;
                    }
                    foreach (SUN_GetAgentLevelInfoResult _m in _resultLst) {
                        _list.Add(new AgentLevelInfo() {
                            agent_code = _m.wAgentCode,
                            agent_codein = _m.wAgentCodeIn,
                            agent_name = _m.wAgentCName,
                            agent_level = _m.wAgentLevel,
                            agent_signup_datetime = _m.wCreateDate
                        });
                    }

                    _rtn.data = _list;
                    _rtn.wSuccess = true;
                    _rtn.wMsg = "";
                }

            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }

            return _rtn;
        }

        //    //  Set SMS Notify Settting
        //    /*
        //    [HttpPost]
        //    public RequestRtn SetSMSNotifySetting(string pData) {
        //        List<SMSSetNotifySetting> _list = new List<SMSSetNotifySetting>();
        //        RequestRtn _rtn = new RequestRtn();

        //        bool _isValid = true;
        //        try {
        //            SMSSetNotifySettingLst _rp = JsonConvert.DeserializeObject<SMSSetNotifySettingLst>(pData);

        //            //checking parameters
        //            if (_rp != null) {
        //                if (String.IsNullOrEmpty(_rp.agent_codein)) {
        //                    _rtn.wSuccess = false;
        //                    _rtn.wMsg += "Missing parameter: agent_codein; ";
        //                    _isValid = false;
        //                }
        //                if (_rp.data.Count() == 0) {
        //                    _rtn.wSuccess = false;
        //                    _rtn.wMsg += "Not Record to update; ";
        //                    _isValid = false;
        //                }
        //            }
        //            if (_isValid) {
        //                foreach (SMSNotifySetting _m in _rp.data) {
        //                    _list.Add(new SMSSetNotifySetting() {
        //                        wGroupID = _m.GroupID,
        //                        wType = _m.Type,
        //                        wStatus = _m.Status
        //                    });
        //                }
        //                XElement _sXML = null;
        //                string _sXMLStr = Transform.ToXML<SMSSetNotifySetting>(_list).InnerXml;
        //                _sXML = XElement.Parse(_sXMLStr);
        //                List<SUN_SetSMSNotifySettingResult> _resultLst = _webApiInfo.SUN_SetSMSSetting(_rp.agent_codein, _sXML, ref __errNo, ref __errMsg);
        //                if (_resultLst == null) {
        //                    _rtn.wSuccess = false;
        //                    _rtn.wMsg += "Agent Not Found; ";
        //                    _isValid = false;
        //                    return _rtn;
        //                }

        //                _rtn.wSuccess = true;
        //                _rtn.wMsg = "";
        //            }
        //        } catch (Exception ex) {
        //            _rtn.ThrowException(ex);
        //        }
        //        return _rtn;
        //    }
        //    */

        //    //  Get Agent SMS (SMS 查詢)
        //    /*
        //    [HttpPost]
        //    public AgentSMSLst GetAgentSMS(string pData) {
        //        AgentSMSLst _rtn = new AgentSMSLst();
        //        List<AgentSMS> _list = new List<AgentSMS>();
        //        bool _isValid = true;
        //        try {
        //            SUN_GetAgentSMSRt _rp = JsonConvert.DeserializeObject<SUN_GetAgentSMSRt>(pData);

        //            //checking parameters
        //            if (_rp != null) {
        //                if (String.IsNullOrEmpty(_rp.agent_codein)) {
        //                    _rtn.wSuccess = false;
        //                    _rtn.wMsg += "Missing parameter: agent_codein; ";
        //                    _isValid = false;
        //                }
        //                if (_rp.datetime_from == DateTime.MinValue || _rp.datetime_to == DateTime.MinValue) {
        //                    _rtn.wSuccess = false;
        //                    _rtn.wMsg += "Missing parameter: datetime_from & datetime_to must have values; ";
        //                    _isValid = false;
        //                }
        //            }
        //            if (_isValid) {
        //                List<SUN_GetAgentSMSResult> _resultLst = _webApiInfo.SUN_GetAgentSMS(_rp, ref __errMsg);
        //                if (_resultLst == null || _resultLst.Count() == 0) {
        //                    _rtn.wSuccess = true;
        //                    _rtn.wMsg += "Record Not Found";
        //                    return _rtn;
        //                }
        //                foreach (SUN_GetAgentSMSResult _m in _resultLst) {
        //                    _list.Add(new AgentSMS() {
        //                        datetime = _m.wSendDateTime,
        //                        sms_type_TT = _m.wSMSType_TT,
        //                        sms_type = _m.wSMSType,
        //                        sms_grp_TT = _m.wSMSGrp_TT,
        //                        sms_grp = _m.wSMSGrp,
        //                        company_no_TT = _m.wCompNo_TT,
        //                        company_no = _m.wCompNo,
        //                        company_name = _m.wCompCName,
        //                        sms_message = _m.wMessage
        //                    });
        //                }

        //                _rtn.data = _list;
        //                _rtn.wSuccess = true;
        //                _rtn.wMsg = "";
        //            }

        //        } catch (Exception ex) {
        //            _rtn.ThrowException(ex);
        //        }

        //        return _rtn;
        //    }
        //    */

        //1.34   Get Sub Agent Credit (下線管理 – 下線戶口資料 – 批額資料)
        [HttpPost]
        //7.3 Get Sub Agent Credit(下線管理–下線戶口資料–批額資料)
        public AgentCreditLst GetSubAgentCredit(string pData) {
            AgentCreditLst _rtn = new AgentCreditLst();
            List<AgentCredit> _list = new List<AgentCredit>();
            bool _isValid = true;
            try {
                SUN_AgentCreditRt _rp = JsonConvert.DeserializeObject<SUN_AgentCreditRt>(pData);

                //checking parameters
                if (_rp != null) {
                    if (String.IsNullOrEmpty(_rp.agent_codein)) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: agent_codein; ";
                        _isValid = false;
                    }
                }
                if (_isValid) {
                    List<SUN_GetSubAgentCreditResult> _resultLst = _dc_api.SUN_GetSubAgentCredit(_rp.agent_codein, _rp.currency_code, "").ToList();
                    if (_resultLst == null || _resultLst.Count() == 0) {
                        _rtn.wSuccess = true;
                        _rtn.wMsg += "Record Not Found";
                        return _rtn;
                    }
                    foreach (SUN_GetSubAgentCreditResult _m in _resultLst) {
                        _list.Add(new AgentCredit() {
                            agent_code = _m.wAgentCode,
                            agent_codein = _m.wAgentCodeIn,
                            agent_name = _m.wAgentCName,
                            currency_code_TT = _m.wCurrCode_TT,
                            currency_code = _m.wCurrCode,
                            credit = _m.wCredit ?? 0,
                            credit_operate = _m.wCredit_Y.GetValueOrDefault(),
                            credit_foreign = _m.wCredit_F.GetValueOrDefault(),
                            credit_capital = _m.wCapital ?? 0,
                            month_interest = _m.wMthInterest.GetValueOrDefault(),
                            marker = _m.wIOU.GetValueOrDefault(),
                            credit_balace = ((_m.wCredit ?? 0) + _m.wCredit_F + _m.wCredit_Y + (_m.wCapital ?? 0) + _m.wMthInterest - _m.wIOU).GetValueOrDefault()
                        });
                    }

                    _rtn.data = _list;
                    _rtn.wSuccess = true;
                    _rtn.wMsg = "";
                }

            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }

            return _rtn;
        }

        //7.4 Get Sub Agent Rolling By Months(下線管理–下線戶口資料–最近3個月轉碼)
        [HttpPost]
        public AgentRollingByMonthLst GetSubAgentRollingByMonths(string pData) {
            AgentRollingByMonthLst _rtn = new AgentRollingByMonthLst();
            List<AgentRollingByMonth> _list = new List<AgentRollingByMonth>();
            bool _isValid = true;
            try {

                SUN_AgentRollingByMonthRt _rp = JsonConvert.DeserializeObject<SUN_AgentRollingByMonthRt>(pData);
                //checking parameters
                if (_rp != null) {
                    if (String.IsNullOrEmpty(_rp.agent_codein)) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: agent_codein; ";
                        _isValid = false;
                    }

                    if (_rp.show_months == 0) {
                        _rp.show_months = 3;
                    }
                }


                if (_isValid) {

                    List<SUN_GetAgentRollingByMonthsResult> _resultLst = _dc_api.SUN_GetAgentRollingByMonths(_rp.agent_codein, _rp.show_months, _rp.type).ToList();
                    if (_resultLst == null || _resultLst.Count() == 0) {
                        _rtn.wSuccess = true;
                        _rtn.wMsg += "Record Not Found";
                        return _rtn;
                    }
                    foreach (SUN_GetAgentRollingByMonthsResult _m in _resultLst) {
                        _list.Add(new AgentRollingByMonth() {
                            month = _m.wMonth ?? 0,
                            currency_code_TT = _m.wCurrCode_TT,
                            currency_code = _m.wCurrCode,
                            rolling = _m.wRoll ?? 0,
                            type = _m.wType           //20180528 OP#19300 Feature [一熊API] 加返回轉碼數, 即出轉碼和上下數 A, B數Type
                        });
                    }

                    _rtn.data = _list;
                    _rtn.wSuccess = true;
                    _rtn.wMsg = "";
                }

            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }

            return _rtn;
        }

        //7.5   Get Sub Agent Level Info (下線列表)
        [HttpPost]
        public SubAgentLevelInfoLst GetSubAgentLevelInfo(string pData) {
            SubAgentLevelInfoLst _rtn = new SubAgentLevelInfoLst();
            List<SubAgentLevelInfo> _list = new List<SubAgentLevelInfo>();
            bool _isValid = true;
            try {

                SUN_GetSubAgentLevelInfoRt _rp = JsonConvert.DeserializeObject<SUN_GetSubAgentLevelInfoRt>(pData);
                //checking parameters
                if (_rp != null) {
                    if (String.IsNullOrEmpty(_rp.agent_codein)) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: agent_codein; ";
                        _isValid = false;
                    }
                }
                if (_isValid) {
                    List<GetAgentByCodeInResult> _agentInfo = _dc_api.GetAgentByCodeIn(_rp.agent_codein).ToList();
                    if (_agentInfo.Count == 0) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Agent Not Found;";
                        _isValid = false;
                    } else {
                        List<SUN_GetSubAgentLevelInfoResult> _resultLst = _dc_api.SUN_GetSubAgentLevelInfo(_rp.agent_codein, 0, 200).ToList();
                        if (_resultLst == null || _resultLst.Count() == 0) {
                            _rtn.wSuccess = true;
                            _rtn.wMsg += "Record Not Found";
                            return _rtn;
                        }
                        foreach (SUN_GetSubAgentLevelInfoResult _m in _resultLst.Where(q => q.wLevel > 0)) {
                            _list.Add(new SubAgentLevelInfo() {
                                agent_code_uplevel = _m.wAgentCode_Up,
                                agent_codein_uplevel = _m.wAgentCodeIn_Up,
                                agent_name_uplevel = _m.wAgentCName_Up,
                                agent_level_uplevel = _m.wAgentLevel_Up ?? 0,
                                agent_code = _m.wAgentCode,
                                agent_codein = _m.wAgentCodeIn,
                                agent_name = _m.wAgentCName,
                                agent_level = _m.wAgentLevel ?? 0,
                                level = _m.wLevel ?? 0,
                                sub_under = _m.wDirectDownLine ?? 0,
                                sub_under_total = _m.wTotalDownLine ?? 0,
                                agent_signup_datetime = _m.wCreateDate

                            });
                        }
                        SUN_GetSubAgentLevelInfoResult _hdr = _resultLst.Where(q => q.wLevel == 0).FirstOrDefault();

                        _rtn.agent_code = _hdr.wAgentCode;
                        _rtn.agent_codein = _hdr.wAgentCodeIn;
                        _rtn.agent_name = _hdr.wAgentCName;
                        _rtn.agent_level = _hdr.wAgentLevel ?? 0;
                        _rtn.level = _hdr.wLevel ?? 0;
                        _rtn.sub_under = _hdr.wDirectDownLine ?? 0;
                        _rtn.sub_under_total = _hdr.wTotalDownLine ?? 0;
                        _rtn.data = _list;
                        _rtn.wSuccess = true;
                        _rtn.wMsg = "";
                    }
                }

            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }

            return _rtn;
        }

        // Get Agent SMS By Phone No. (SMS 查詢 依開Phone No.)
        /*
        [HttpPost]
        public AgentSMSByPhoneNoLst GetAgentSMSByPhoneNo(string pData) {
            AgentSMSByPhoneNoLst _rtn = new AgentSMSByPhoneNoLst();
            List<AgentSMSByPhoneNo> _list = new List<AgentSMSByPhoneNo>();
            bool _isValid = true;
            try {
                SUN_GetAgentSMSByPhoneNoRt _rp = JsonConvert.DeserializeObject<SUN_GetAgentSMSByPhoneNoRt>(pData);

                //checking parameters
                if (_rp != null) {
                    if (String.IsNullOrEmpty(_rp.dial_code)) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: dial_code; ";
                        _isValid = false;
                    } else if (String.IsNullOrEmpty(_rp.phone_no)) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: phone_no; ";
                        _isValid = false;
                    }
                    if (_rp.datetime_from == DateTime.MinValue || _rp.datetime_to == DateTime.MinValue) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: datetime_from & datetime_to must have values; ";
                        _isValid = false;
                    }
                }
                if (_isValid) {
                    List<SUN_GetAgentSMSByPhoneNoResult> _resultLst = _webApiInfo.SUN_GetAgentSMSByPhoneNo(_rp, ref __errMsg);
                    if (_resultLst == null || _resultLst.Count() == 0) {
                        _rtn.wSuccess = true;
                        _rtn.wMsg += "Record Not Found";
                        return _rtn;
                    }
                    foreach (SUN_GetAgentSMSByPhoneNoResult _m in _resultLst) {
                        _list.Add(new AgentSMSByPhoneNo() {
                            agent_codein = _m.wAgentCodeIn,
                            datetime = _m.wSendDateTime,
                            sms_type_TT = _m.wSMSType_TT,
                            sms_type = _m.wSMSType,
                            sms_grp_TT = _m.wSMSGrp_TT,
                            sms_grp = _m.wSMSGrp,
                            company_no_TT = _m.wCompNo_TT,
                            company_no = _m.wCompNo,
                            company_name = _m.wCompCName,
                            sms_message = _m.wMessage
                        });
                    }

                    _rtn.data = _list;
                    _rtn.wSuccess = true;
                    _rtn.wMsg = "";
                }

            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }

            return _rtn;
        }
        */

        // 8.1   Get Sub Agent Marker (下線管理 - 下線貸款/下線營運 /下線海外)
        [HttpPost]
        public AgentMarkerLst GetSubAgentMarker(string pData) {
            AgentMarkerLst _rtn = new AgentMarkerLst();
            List<AgentMarker> _list = new List<AgentMarker>();
            bool _isValid = true;
            try {

                SUN_AgentMarkerRt _rp = JsonConvert.DeserializeObject<SUN_AgentMarkerRt>(pData);
                //checking parameters
                if (_rp != null) {
                    if (String.IsNullOrEmpty(_rp.agent_codein)) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: agent_codein; ";
                        _isValid = false;
                    }
                }
                if (_isValid) {

                    List<SUN_GetSubAgentMarkerResult> _resultLst = _dc_api.SUN_GetSubAgentMarker(_rp.agent_codein, _rp.currency_code, _rp.iou_type, _rp.include_under).ToList();
                    if (_resultLst == null || _resultLst.Count() == 0) {
                        _rtn.wSuccess = true;
                        _rtn.wMsg += "Record Not Found";
                        return _rtn;
                    }
                    foreach (SUN_GetSubAgentMarkerResult _m in _resultLst) {
                        _list.Add(new AgentMarker() {
                            agent_codein = _m.wAgentCodeIn,
                            agent_code = _m.wAgentCode,
                            agent_name = _m.wAgentCName,
                            iou_type_TT = _m.wIOUType_TT,
                            iou_type = _m.wIOUType,
                            marker_type_TT = _m.wTranType_TT,
                            marker_type = _m.wTranType,
                            marker_datetime = _m.wCurDateTime,
                            currency_code_TT = _m.wCurrCode_TT,
                            currency_code = _m.wCurrCode,
                            marker = _m.wIOU,
                            reference_no = _m.wRefNo,
                            credit_day = _m.wCreditDay,
                            passed_day = _m.wDayPassed,
                            borrower = _m.wBorrower,
                            outstanding = _m.wOutstanding,
                            company_no_TT = _m.wCompNo_TT,
                            company_no = _m.wCompNo,
                            company_name = _m.wCompCName,
                            update_by_name = _m.wUpdByCName,
                            is_expired = _m.wIsExpired,
                            penalty = _m.wPenalty,
                            remark = _m.wRemark
                        });
                    }

                    _rtn.data = _list;
                    _rtn.wSuccess = true;
                    _rtn.wMsg = "";
                }

            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }

            return _rtn;
        }

        // 8.2   Get Sub Agent Rolling (下線管理 - 下線轉碼)
        [HttpPost]
        public AgentRollingLst GetSubAgentRolling(string pData) {
            AgentRollingLst _rtn = new AgentRollingLst();
            List<AgentRolling> _list = new List<AgentRolling>();
            bool _isValid = true;
            try {

                SUN_AgentRollingRt _rp = JsonConvert.DeserializeObject<SUN_AgentRollingRt>(pData);
                //checking parameters
                if (_rp != null) {
                    if (String.IsNullOrEmpty(_rp.agent_codein)) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: agent_codein; ";
                        _isValid = false;
                    }
                }
                if (_isValid) {

                    List<SUN_GetSubAgentRollingResult> _resultLst = _dc_api_sunerp.SUN_GetSubAgentRolling(_rp.agent_codein, _rp.currency_code, _rp.include_under, _rp.type).ToList();
                    if (_resultLst == null || _resultLst.Count() == 0) {
                        _rtn.wSuccess = true;
                        _rtn.wMsg += "Record Not Found";
                        return _rtn;
                    }
                    foreach (SUN_GetSubAgentRollingResult _m in _resultLst) {
                        _list.Add(new AgentRolling() {
                            agent_codein = _m.wAgentCodeIn,
                            agent_code = _m.wAgentCode,
                            agent_name = _m.wAgentCName,
                            company_no = _m.wCompNo,
                            company_no_TT = _m.wCompNo_TT,
                            currency_code_TT = _m.wCurrCode_TT,
                            currency_code = _m.wCurrCode,
                            rolling = _m.wRoll,
                            win_loss = _m.wWinLoss,
                            checkin_time = _m.wCheckInDateTime,
                            exit_time = _m.wCheckOutDateTime,
                            customer_name = _m.wCustCName,
                            cage_code_in_TT = _m.wCageCodeIn_TT,
                            cage_code_in = _m.wCageCodeIn,
                            cage_name = _m.wCageCName,
                            //20180528 OP#19300 Feature [一熊API] 加返回轉碼數, 即出轉碼和上下數 A, B數Type
                            type = _m.wType,
                            //20180605 OP#19539  Feature [一熊API] 加返回轉碼數, 即出轉碼和上下數 轉碼類型
                            //第一點on hold  --roll_type = string.IsNullOrWhiteSpace(_m.wRollType) ? "" : RollTypeCodeLst.Options.Where(w => w.Key == _m.wRollType).Select(s => s.Title).FirstOrDefault() ?? ""
                        });
                    }
                    if (!String.IsNullOrEmpty(_rp.currency_code))
                        _rtn.currency_code = _rp.currency_code;
                    _rtn.data = _list;
                    _rtn.wSuccess = true;
                    _rtn.wMsg = "";
                }

            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }

            return _rtn;
        }

        // Get Sub Agent By Create Date (下線管理列表-依開戶日期)
        /*
        [HttpPost]
        public SubAgentInfoLst GetSubAgentByCreateDate(string pData) {
            SubAgentInfoLst _rtn = new SubAgentInfoLst();
            List<SubAgentInfo> _list = new List<SubAgentInfo>();
            bool _isValid = true;
            try {
                SUN_AgentInfoRt _rp = JsonConvert.DeserializeObject<SUN_AgentInfoRt>(pData);

                //checking parameters
                if (_rp != null) {
                    if (String.IsNullOrEmpty(_rp.agent_codein) && String.IsNullOrEmpty(_rp.agent_name)) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: agent_codein; ";
                        _isValid = false;
                    }
                }
                if (_isValid) {
                    List<SUN_GetSubAgentInfoResult> _resultLst = _webApiInfo.SUN_GetSubAgentInfo(_rp, ref __errMsg);

                    if (_resultLst == null || _resultLst.Count() == 0) {
                        _rtn.wSuccess = true;
                        _rtn.wMsg += "Record Not Found";
                        return _rtn;
                    }
                    SUN_GetSubAgentInfoResult _agent_up = _resultLst.FirstOrDefault();
                    _rtn.agent_codein_up = _agent_up.wAgentCodeIn_up;
                    _rtn.agent_code_up = _agent_up.wAgentCode_up;
                    _rtn.agent_name_up = _agent_up.wAgentCName_up;
                    _rtn.agent_level_up = _agent_up.wAgentLevel_up;

                    foreach (SUN_GetSubAgentInfoResult _m in _resultLst) {
                        _list.Add(new SubAgentInfo() {

                            //直屬上線                        
                            agent_code_uplevel = _m.wUpLvlAgentCode,
                            agent_codein_uplevel = _m.wUpLvlAgentCodeIn,
                            agent_name_uplevel = _m.wUpLvlAgentCName,
                            agent_level_uplevel = _m.wUpLvlAgentLevel,

                            agent_code = _m.wAgentCode,
                            agent_codein = _m.wAgentCodeIn,
                            agent_name = _m.wAgentCName,
                            create_date = _m.wCreateDate,
                            agent_level = _m.wAgentLevel
                        });
                    }

                    _rtn.data = _list;
                    _rtn.wSuccess = true;
                    _rtn.wMsg = "";
                }

            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }

            return _rtn;
        }
        */
        // Get Sub Agent Detail Latest (下線管理列表-各種類型)
        /*
        [HttpPost]
        public SubAgentInfoSummaryLst GetSubAgentInfoSummary(string pData) {
            SubAgentInfoSummaryLst _rtn = new SubAgentInfoSummaryLst();
            List<SubAgentInfoSummary> _list = new List<SubAgentInfoSummary>();
            bool _isValid = true;
            try {
                SUN_AgentInfoSummaryRt _rp = JsonConvert.DeserializeObject<SUN_AgentInfoSummaryRt>(pData);

                //checking parameters
                if (_rp != null) {
                    if (String.IsNullOrEmpty(_rp.agent_codein)) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: agent_codein; ";
                        _isValid = false;
                    }
                }
                if (_isValid) {
                    List<SUN_GetSubAgentInfoSummaryResult> _resultLst = _webApiInfo.SUN_GetSubAgentInfoSummary(_rp, ref __errMsg);
                    if (_resultLst == null || _resultLst.Count() == 0) {
                        _rtn.wSuccess = true;
                        _rtn.wMsg += "Record Not Found";
                        return _rtn;
                    }
                    foreach (SUN_GetSubAgentInfoSummaryResult _m in _resultLst) {
                        _list.Add(new SubAgentInfoSummary() {
                            agent_code = _m.wAgentCode,
                            agent_codein = _m.wAgentCodeIn,
                            agent_name = _m.wAgentCName,
                            currency_code_TT = _m.wCurrCode_TT,
                            currency_code = _m.wCurrCode,
                            iou_amount = _m.wIOU_Amount ?? 0,
                            penality_amount = _m.wPenaltyAmt ?? 0,
                            penality_operate_amount = _m.wPenaltyOperateAmt ?? 0,
                            penality_foreign_amount = _m.wPenaltyForeignAmt ?? 0,
                            operate_amount = _m.wOperateAmt ?? 0,
                            foreign_amount = _m.wForeignAmt ?? 0,
                            rolling_amount = _m.wRollingAmt ?? 0,
                            commission_amount = _m.wCommissionAmt ?? 0,
                            sharepoint = _m.wSharePointAmt ?? 0,
                            nonsharepoint = _m.wNonSharePointAmt ?? 0
                        });
                    }
                    _rtn.data = _list;
                    _rtn.wSuccess = true;
                    _rtn.wMsg = "";
                }

            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }

            return _rtn;
        }
        //    */

        //8.3 Commission from sub agent (下線收益, 共通積分, 永利積分) 
        [HttpPost]
        public CompCommDrinkDtlByAgentLst GetCompanyCommByAgent(string pData) {
            CompCommDrinkDtlByAgentLst _rtn = new CompCommDrinkDtlByAgentLst();
            List<CompCommDrinkDtlByAgent> _list = new List<CompCommDrinkDtlByAgent>();
            bool _isValid = true;
            try {
                SUN_GetCompCommDrinkDtlByAgentRt _rp = JsonConvert.DeserializeObject<SUN_GetCompCommDrinkDtlByAgentRt>(pData);
                //checking parameters
                if (_rp != null) {
                    if (String.IsNullOrEmpty(_rp.agent_codein)) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: agent_codein; ";
                        _isValid = false;
                    }
                }


                string pOutYearMth = "";
                string pMsg = "";
                if (!CheckActiveYearMth(_rp.yearmth, ref pOutYearMth, ref pMsg)) {
                    _rtn.wSuccess = true;
                    _rtn.wMsg += pMsg;
                    _rp.yearmth = pOutYearMth;
                    return _rtn;
                }

                if (_isValid) {
                    /* List<SUN_GetCompCommDrinkDtlByAgentResult> _resultLst = _dc_api.SUN_GetCompCommDrinkDtlByAgent(_rp.company_no, _rp.yearmth, _rp.agent_codein, _rp.dnagent_codein, _rp.select_type, _rp.currency_code, _rp.locationgrp).ToList();
                     if (_resultLst == null || _resultLst.Count() == 0) {
                         _rtn.wSuccess = true;
                         _rtn.wMsg += "Record Not Found";
                         return _rtn;
                     }
                     foreach (SUN_GetCompCommDrinkDtlByAgentResult _m in _resultLst) {
                         _list.Add(new CompCommDrinkDtlByAgent() {
                             agent_name = _m.wAgentCName,
                             agent_code = _m.wAgentCode,
                             agent_codein = _m.wAgentCodeIn,
                             company_no_TT = _m.wCompNo_TT,
                             company_no = _m.wCompNo ?? 0,
                             company_name = _m.wCompCName,
                             currency_code_TT = _m.wCurrCode_TT,
                             currency_code = _m.wCurrCode,
                             rolling_amount = _m.wRolling ?? 0,
                             commission_amount = _m.wComm ?? 0,
                             drink_share = _m.wDrinkShare ?? 0,
                             drink_wynn = _m.wDrinkNonShare ?? 0
                         });
                     }*/
                    //_rp.dnagent_codein,
                    //_rp.currency_code
                    // _rp.selecttype
                    //decimal _drinkShare = 0;
                    //decimal _drinkNonShare = 0;
                    /*
                    List<GetMthEndCommResult> _resultLst = _dc_api.GetMthEndComm(_rp.company_no, _rp.yearmth, _rp.agent_codein, _rp.locationgrp).ToList()
                                                                        .Where(q => (q.wDnAgentCodeIn == _rp.dnagent_codein || (_rp.dnagent_codein ?? "") == "") &&
                                                                        (q.wCurrCode == _rp.currency_code || (_rp.currency_code ?? "") == "") &&
                                                                        (_rp.select_type == "A" ||
                                                                            (q.wAgentCodeIn == q.wDnAgentCodeIn && _rp.select_type == "P") ||
                                                                            (q.wAgentCodeIn != q.wDnAgentCodeIn && _rp.select_type == "S")) &&
                                                                            (q.wCompNo == _rp.company_no || (_rp.company_no ?? 0) == 0)).ToList(); */
                    List<SUN_GetSubAgentInfoByTypeDtlResult> _resultLst = _dc_api.SUN_GetSubAgentInfoByTypeDtl(_rp.agent_codein, _rp.dnagent_codein, _rp.yearmth, _rp.company_no, _rp.select_type, _rp.currency_code, _rp.locationgrp).ToList();
                    if (_resultLst == null || _resultLst.Count() == 0) {
                        _rtn.wSuccess = true;
                        _rtn.wMsg += "Record Not Found";
                        return _rtn;
                    }

                    //  int? _errCode = 0;
                    //  string _errMsg = "";
                    // List<GetAgentPointExpByCompResult> _resultLst_AgentPointExp = _dc_api.GetAgentPointExpByComp(_rp.yearmth, "", _rp.agent_codein, "", ref _errCode, ref _errMsg).ToList();

                    foreach (SUN_GetSubAgentInfoByTypeDtlResult _m in _resultLst.ToList()) {
                        // _drinkShare = 0;
                        // _drinkNonShare = 0;

                        //   GetAgentPointExpByCompResult _agentpoint = _resultLst_AgentPointExp.Where(q => q.wCompNo == _m.wCompNo &&



                        //                                                                                   q.wAgentCodeIn == _m.wDnAgentCodeIn &&
                        //                                                                                  q.wCurrCode == _m.wCurrCode &&
                        //                                                                                  q.wType == "SHARE_POINT_REMAIN").FirstOrDefault();
                        // if (_agentpoint != null) {
                        //      _drinkShare = _agentpoint.wAmount_Share ?? 0;
                        //      _drinkNonShare = _agentpoint.wAmount_NonShare ?? 0;

                        //  }
                        _list.Add(new CompCommDrinkDtlByAgent() {
                            agent_name = _m.wAgentCName,
                            agent_code = _m.wAgentCode,
                            agent_codein = _m.wAgentCodeIn,
                            company_no_TT = "TT_COMPANY",
                            company_no = _m.wCompNo ?? 0,
                            company_name = _m.wCompCName,
                            currency_code_TT = "TT_CURRENCY",
                            currency_code = _m.wCurrCode,
                            rolling_amount = (_m.wRolling) ?? 0,
                            commission_amount = _m.wComm ?? 0,
                            drink_share = _m.wDrinkShare ?? 0,
                            drink_wynn = _m.wDrinkNonShare ?? 0
                        });
                    }
                    _rtn.data = _list;
                    _rtn.wSuccess = true;
                    _rtn.wMsg = "";
                }

            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }

            return _rtn;
        }


        //SUN_GetRollingRatingByPeriod -- API for SunFinance : 每週至尊大獎
        [HttpPost]
        public GetRollingRatingByPeriodRp SUN_GetRollingRatingByPeriod(GetRollingRatingByPeriodRt _rt) {
            GetRollingRatingByPeriodRp _rtn = new GetRollingRatingByPeriodRp();
            bool _isValid = true;
            try {
                //checking parameters
                if (_rt != null) {



                    DateTime pToDateTime = new DateTime();
                    DateTime pFromDateTime = new DateTime();
                    string pMsg = "";


                    if (!CheckDateTime(_rt.StartGamingDate, _rt.EndGamingDate, ref pFromDateTime, ref pToDateTime, ref pMsg)) {
                        _rtn.wSuccess = true;
                        _rtn.wMessage += pMsg;

                        _rt.StartGamingDate = pFromDateTime;
                        _rt.EndGamingDate = pToDateTime;

                        return _rtn;
                    }



                    if (_isValid) {


                        try {
                            List<SUN_GetRollingRatingByPeriodResult> result = _dc_api.SUN_GetRollingRatingByPeriod(_rt.AgentCodeIn, _rt.StartGamingDate, _rt.EndGamingDate).ToList();
                            SUN_GetRollingRatingByPeriodResult AgentRollingdtl = result.Where(a => a.Rating == 0).FirstOrDefault();
                            List<SUN_GetRollingRatingByPeriodResult> Top3AgentRollingdtl = result.Where(a => a.Rating > 0).ToList();
                            AgentRollingDtl userdata = new AgentRollingDtl() {
                                agentCodeIn = AgentRollingdtl.wAgentCodeIn,
                                agentCode = AgentRollingdtl.wAgentCode,
                                totalRolling = Convert.ToInt64(Math.Floor(AgentRollingdtl.RollingHKD ?? 0)),
                                currCode = AgentRollingdtl.currCode,
                                startGamingDate = AgentRollingdtl.StartGamingDate?.ToString("yyyy/MM/dd"),
                                endGamingDate = AgentRollingdtl.EndGamingDate?.ToString("yyyy/MM/dd")
                            };

                            List<AgentRollingRaing> RollingratingAgentInfo = new List<AgentRollingRaing>();
                            foreach (SUN_GetRollingRatingByPeriodResult topAgentRollingdtl in Top3AgentRollingdtl) {

                                AgentRollingRaing topRollingdata = new AgentRollingRaing() {
                                    ranking = topAgentRollingdtl.Rating,
                                    agentCodeIn = topAgentRollingdtl.wAgentCodeIn,
                                    agentCode = topAgentRollingdtl.wAgentCode,
                                    totalRolling = Convert.ToInt64(Math.Floor(topAgentRollingdtl.RollingHKD ?? 0)),
                                    currCode = topAgentRollingdtl.currCode,
                                    startGamingDate = topAgentRollingdtl.StartGamingDate?.ToString("yyyy/MM/dd"),
                                    endGamingDate = topAgentRollingdtl.EndGamingDate?.ToString("yyyy/MM/dd")
                                };
                                RollingratingAgentInfo.Add(topRollingdata);
                            }
                            _rtn.user = userdata;

                            _rtn.leaderboard = RollingratingAgentInfo;
                            _rtn.wSuccess = true;
                            _rtn.wMessage = "";


                        } catch (Exception _ex) {
                            WriteEvtLog("SUN_GetRollingRatingByPeriod", _ex);
                            //throw new Exception(_ex.Message);
                            _rtn.wSuccess = false;
                            _rtn.wMessage = "Exception " + _ex.Message;
                        }
                    }
                }
            } catch (Exception ex) {
                WriteEvtLog("SUN_GetRollingRatingByPeriod", ex);
                //throw new Exception(ex.Message);
                _rtn.wSuccess = false;
                _rtn.wMessage = "Exception " + ex.Message;
            }
            return _rtn;

        }


        /*
        // Get Sub Agent ID Copy  (下線管理 – 下線戶口資料 – 證件副本)
        [HttpPost]
        public byte[] GetAgentIDCopy(string pData) {
            byte[] _rtnArr = new byte[0];
            bool _isValid = true;
            SUN_AgentCodeInRt _rp = JsonConvert.DeserializeObject<SUN_AgentCodeInRt>(pData);
            SUN_GetAgentPhotoByAgentCodeInWithTypeResult _resultLst = new SUN_GetAgentPhotoByAgentCodeInWithTypeResult();

            //checking parameters
            if (_rp != null) {
            }
            if (_isValid) {
                _resultLst = _webApiInfo.SUN_GetAgentPhotoByAgentCodeInWithType(_rp.agent_codein, "ID", ref __errMsg);
                if (_resultLst != null && _resultLst.wFileData != null)
                    _rtnArr = _resultLst.wFileData.ToArray();

            }
            return _rtnArr;
        }

        */

        /*
                        mAgentPhoto _c = __wcf.GetMAgentPhotoByAgentCodeIn(__agentCodeIn).FirstOrDefault();
                if (_c != null) {
                    if (_c.wIDCopy != null) {
                        Response.ContentType = "Image/jpg";
                        Response.OutputStream.Write(_c.wIDCopy, 0, _c.wIDCopy.Length);
                        Response.OutputStream.Flush();
                        Response.End();
                    }
                }
        */

        //    Get Sub Agent Penalty List (下線管理 –下線罰息)
        /*
        [HttpPost]
        public AgentPenaltyLst GetSubAgentPenaltyLst(string pData) {
            AgentPenaltyLst _rtn = new AgentPenaltyLst();
            List<AgentPenalty> _list = new List<AgentPenalty>();
            bool _isValid = true;
            try {

                SUN_GetAgentPenaltyRt _rp = JsonConvert.DeserializeObject<SUN_GetAgentPenaltyRt>(pData);
                //checking parameters
                if (_rp != null) {
                    if (String.IsNullOrEmpty(_rp.agent_codein)) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: agent_codein; ";
                        _isValid = false;
                    }
                }
                if (_isValid) {

                    List<SUN_GetAgentPenaltyLstResult> _resultLst = _webApiInfo.SUN_GetSubAgentPenalty(_rp, ref __errMsg);
                    if (_resultLst == null || _resultLst.Count() == 0) {
                        _rtn.wSuccess = true;
                        _rtn.wMsg += "Record Not Found";
                        return _rtn;
                    }
                    foreach (SUN_GetAgentPenaltyLstResult _m in _resultLst) {
                        _list.Add(new AgentPenalty() {
                            agent_codein = _m.wAgentCodeIn,
                            penalty_type_TT = _m.wType_TT,
                            penalty_type = (_m.wType == "IOU" ? "I" : _m.wType == "Y" ? "O" : "F"),
                            datetime = _m.wCurDateTime,
                            borrower = _m.wBorrowerCName,
                            reference_no = _m.wRefNo,
                            company_no_TT = _m.wCompNo_TT,
                            company_no = _m.wCompNo,
                            company_name = _m.wCompCName,
                            currency_code_TT = _m.wCurrCode_TT,
                            currency_code = _m.wCurrCode,
                            amount = _m.wAmount ?? 0,
                            penalty = _m.wPenaltyAmt ?? 0
                        });
                    }

                    _rtn.data = _list;
                    _rtn.wSuccess = true;
                    _rtn.wMsg = "";

                }

            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }

            return _rtn;
        }
        */

        //    // Get IOU Record History (下線管理 –詳細罰息)
        //    /*
        //    [HttpPost]
        //    public IOURecordHistLst GetIOURecordHis(string pData) {
        //        IOURecordHistLst _rtn = new IOURecordHistLst();
        //        List<IOURecordHist> _list = new List<IOURecordHist>();
        //        bool _isValid = true;
        //        try {
        //            SUN_GetIOURecordHisRt _rp = JsonConvert.DeserializeObject<SUN_GetIOURecordHisRt>(pData);
        //            //checking parameters
        //            if (_rp != null) {
        //                if (String.IsNullOrEmpty(_rp.reference_no)) {
        //                    _rtn.wSuccess = false;
        //                    _rtn.wMsg += "Missing parameter: reference_no; ";
        //                    _isValid = false;
        //                }
        //            }
        //            if (_isValid) {

        //                List<SUN_GetIOURecordHisResult> _resultLst = _webApiInfo.SUN_GetIOURecordHis(_rp, ref __errMsg);
        //                if (_resultLst == null || _resultLst.Count() == 0) {
        //                    _rtn.wSuccess = true;
        //                    _rtn.wMsg += "Record Not Found";
        //                    return _rtn;
        //                }
        //                foreach (SUN_GetIOURecordHisResult _m in _resultLst) {
        //                    _list.Add(new IOURecordHist() {
        //                        datetime = _m.wCurDateTime,
        //                        penalty = _m.wPenaltyAmt ?? 0,
        //                        amount = _m.wAmount ?? 0
        //                    });
        //                }

        //                _rtn.data = _list;
        //                _rtn.wSuccess = true;
        //                _rtn.wMsg = "";

        //            }

        //        } catch (Exception ex) {
        //            _rtn.ThrowException(ex);
        //        }

        //        return _rtn;
        //    }
        //    */




        //    // 9.3  Get Sub Agent IOU Summary (下線管理-貸款概覽/營運概覽/海外概覽)
        //    /*
        //    [HttpPost]
        //    public IOUSummaryLst GetIOUSummary(string pData) {
        //        IOUSummaryLst _rtn = new IOUSummaryLst();
        //        List<IOUSummary> _list = new List<IOUSummary>();
        //        bool _isValid = true;
        //        try {
        //            SUN_GetIOUSummaryRt _rp = JsonConvert.DeserializeObject<SUN_GetIOUSummaryRt>(pData);
        //            //checking parameters
        //            if (_rp != null) {
        //                if (String.IsNullOrEmpty(_rp.agent_codein)) {
        //                    _rtn.wSuccess = false;
        //                    _rtn.wMsg += "Missing parameter: agent_codein; ";
        //                    _isValid = false;
        //                }
        //            }
        //            if (_isValid) {
        //                if (_rp.iou_type == "N") {
        //                    List<SUN_GetIOUSummaryResult> _resultLst = _webApiInfo.SUN_GetIOUSummary(_rp, ref __errMsg);
        //                    if (_resultLst == null || _resultLst.Count() == 0) {
        //                        _rtn.wSuccess = true;
        //                        _rtn.wMsg += "Record Not Found";
        //                        return _rtn;
        //                    }

        //                    if (_rp.ispenalty_or_overdue  == "Y") {
        //                        _resultLst = _resultLst.Where(q => q.wIsOverDue > 0 || q.wPenaltyAmt > 0).ToList();
        //                    }
        //                    if (_resultLst.Count > 0) {
        //                         _resultLst.Insert(0, new SUN_GetIOUSummaryResult() {
        //                             wAgentCName = Lang.txtTotal,
        //                             wAgentCode = "Total",
        //                             wAgentCodeIn = "-1",
        //                             wAmount = _resultLst.Sum(q => q.wAmount),
        //                             wIsOverDue = _resultLst.Where(q => q.wIsOverDue > 0).Count(),
        //                             wPenaltyAmt = _resultLst.Sum(q => q.wPenaltyAmt)
        //                         });                            
        //                    }
        //                    foreach (SUN_GetIOUSummaryResult _m in _resultLst) {
        //                        _list.Add(new IOUSummary() {
        //                            agent_codein = _m.wAgentCodeIn,
        //                            agent_code = _m.wAgentCode,
        //                            agent_name = _m.wAgentCName,                              
        //                            iou_amount = _m.wAmount ?? 0,
        //                            penalty_amount = _m.wPenaltyAmt ?? 0,
        //                            isoverdue = _m.wIsOverDue > 0 ? "Y" : "N"
        //                        });
        //                    }

        //                } else {
        //                    SUN_GetSpecialIOUSummaryRt _rpSpecial = JsonConvert.DeserializeObject<SUN_GetSpecialIOUSummaryRt>(pData);
        //                    List<SUN_GetSpecialIOUSummaryResult> _resultLst = _webApiInfo.SUN_GetSpecialIOUSummary(_rpSpecial, ref __errMsg);
        //                    if (_resultLst == null || _resultLst.Count() == 0) {
        //                        _rtn.wSuccess = true;
        //                        _rtn.wMsg += "Record Not Found";
        //                        return _rtn;
        //                    }
        //                    if (_rp.ispenalty_or_overdue == "Y") {
        //                        _resultLst = _resultLst.Where(q => q.wIsOverDue > 0 || q.wPenaltyAmt > 0).ToList();
        //                    }
        //                    if (_resultLst.Count > 0) {
        //                        _resultLst.Insert(0, new SUN_GetSpecialIOUSummaryResult() {
        //                            wAgentCName = Lang.txtTotal,
        //                            wAgentCode = "Total",
        //                            wAgentCodeIn = "-1",
        //                            wAmount = _resultLst.Sum(q => q.wAmount),
        //                            wIsOverDue = _resultLst.Where(q => q.wIsOverDue > 0).Count(),
        //                            wPenaltyAmt = _resultLst.Sum(q => q.wPenaltyAmt)
        //                        });
        //                    }
        //                    foreach (SUN_GetSpecialIOUSummaryResult _m in _resultLst) {
        //                        _list.Add(new IOUSummary() {
        //                            agent_codein = _m.wAgentCodeIn,
        //                            agent_code = _m.wAgentCode,
        //                            agent_name = _m.wAgentCName,
        //                            iou_amount = _m.wAmount ?? 0,
        //                            penalty_amount = _m.wPenaltyAmt ?? 0,
        //                            isoverdue = _m.wIsOverDue> 0 ? "Y" : "N"
        //                        });
        //                    }

        //                }

        //                _rtn.data = _list;
        //                _rtn.wSuccess = true;
        //                _rtn.wMsg = "";
        //            }

        //        } catch (Exception ex) {
        //            _rtn.ThrowException(ex);
        //        }

        //        return _rtn;
        //    }
        //    */
        //    /*
        //    // 9.4  Get Sub Agent IOU Operate List (下線管理-營運單)
        //    [HttpPost]
        //    public AgentSPIOUYLst GetAgentSPIouList_Y(string pData) {
        //        AgentSPIOUYLst _rtn = new AgentSPIOUYLst();
        //        List<AgentSPIOUY> _list = new List<AgentSPIOUY>();
        //        bool _isValid = true;
        //        try {
        //            SUN_GetSpecialIOUByCageByAgentRt _rp = JsonConvert.DeserializeObject<SUN_GetSpecialIOUByCageByAgentRt>(pData);
        //            //checking parameters
        //            if (_rp != null) {
        //                if (String.IsNullOrEmpty(_rp.agent_codein)) {
        //                    _rtn.wSuccess = false;
        //                    _rtn.wMsg += "Missing parameter: agent_codein; ";
        //                    _isValid = false;
        //                }
        //            }
        //            if (_isValid) {                   
        //                    List<SUN_GetSpecialIOUByCageByAgentResult> _resultLst = _webApiInfo.SUN_GetAgentSPIouList(_rp, "Y", ref __errMsg);
        //                    if (_resultLst == null || _resultLst.Count() == 0) {
        //                        _rtn.wSuccess = true;
        //                        _rtn.wMsg += "Record Not Found";
        //                        return _rtn;
        //                    }                     
        //                    foreach (SUN_GetSpecialIOUByCageByAgentResult _m in _resultLst) {
        //                        _list.Add(new AgentSPIOUY() {
        //                            rowid = _m.RowID ,
        //                            agent_codein = _m.wAgentCodeIn,
        //                            borrower_cname = _m.wBorrower,
        //                            borrower_iou_amount = _m.wAmount ?? 0,
        //                            pending_amount = (_m.wAmount ?? 0) - (_m.wTotSetAmt ?? 0),
        //                            bet_location = _m.wBetLocation,
        //                            refNo = _m.wRefNo,
        //                            curdatetime = _m.wCurDateTime,
        //                            creditday= _m.wCreditDay
        //                        });
        //                    }                  

        //                _rtn.data = _list;
        //                _rtn.wSuccess = true;
        //                _rtn.wMsg = "";
        //            }

        //        } catch (Exception ex) {
        //            _rtn.ThrowException(ex);
        //        }

        //        return _rtn;
        //    }
        //    */
        //    // 9.5  Get Sub Agent IOU Foreign List   (下線管理-海外單)
        //    /*
        //    [HttpPost]
        //    public AgentSPIOUFLst GetAgentSPIouList_F(string pData) {
        //        AgentSPIOUFLst _rtn = new AgentSPIOUFLst();
        //        List<AgentSPIOUF> _list = new List<AgentSPIOUF>();
        //        bool _isValid = true;
        //        try {
        //            SUN_GetSpecialIOUByCageByAgentRt _rp = JsonConvert.DeserializeObject<SUN_GetSpecialIOUByCageByAgentRt>(pData);
        //            //checking parameters
        //            if (_rp != null) {
        //                if (String.IsNullOrEmpty(_rp.agent_codein)) {
        //                    _rtn.wSuccess = false;
        //                    _rtn.wMsg += "Missing parameter: agent_codein; ";
        //                    _isValid = false;
        //                }
        //            }
        //            if (_isValid) {
        //                List<SUN_GetSpecialIOUByCageByAgentResult> _resultLst = _webApiInfo.SUN_GetAgentSPIouList(_rp, "F", ref __errMsg);
        //                if (_resultLst == null || _resultLst.Count() == 0) {
        //                    _rtn.wSuccess = true;
        //                    _rtn.wMsg += "Record Not Found";
        //                    return _rtn;
        //                }
        //                foreach (SUN_GetSpecialIOUByCageByAgentResult _m in _resultLst) {
        //                    _list.Add(new AgentSPIOUF() {
        //                        rowid = _m.RowID,
        //                        agent_codein = _m.wAgentCodeIn,
        //                        borrower_cname = _m.wBorrower,
        //                        borrower_iou_amount = _m.wAmount ?? 0,
        //                        pending_amount = (_m.wAmount ?? 0) - (_m.wTotSetAmt ?? 0),
        //                        siteName =_m.wSiteName,
        //                        bet_location = _m.wBetLocation,
        //                        refno = _m.wRefNo,
        //                        curdatetime = _m.wCurDateTime,
        //                        creditday = _m.wCreditDay,
        //                        dayspassed = DateTime.UtcNow.AddHours(8).Date.Subtract(((DateTime)_m.wCurDateTime).Date).Days + 1
        //                });
        //                }
        //                _rtn.data = _list;
        //                _rtn.wSuccess = true;
        //                _rtn.wMsg = "";
        //            }

        //        } catch (Exception ex) {
        //            _rtn.ThrowException(ex);
        //        }

        //        return _rtn;
        //    }
        //    */
        //    // 9.6 Special IOU Record Detail Y (營運單記錄明細) 
        //    /*
        //    [HttpPost]
        //    public BorrowerSpecialIOURecYLst GetBorrowerIOURecord_Y(string pData) {
        //        BorrowerSpecialIOURecYLst _rtn = new BorrowerSpecialIOURecYLst();
        //        List<BorrowerSpecialIOURecY> _list = new List<BorrowerSpecialIOURecY>();
        //        bool _isValid = true;
        //        try {
        //            SUN_GetBorrowerSpecialIOURecRt _rp = JsonConvert.DeserializeObject<SUN_GetBorrowerSpecialIOURecRt>(pData);
        //            //checking parameters
        //            if (_rp != null) {
        //                if (String.IsNullOrEmpty(_rp.agent_codein)) {
        //                    _rtn.wSuccess = false;
        //                    _rtn.wMsg += "Missing parameter: agent_codein; ";
        //                    _isValid = false;
        //                }
        //            }
        //            if (_isValid) {
        //                List<SUN_GetBorrowerSpecialIouRecordResult> _resultLst = _webApiInfo.SUN_GetBorrowerSpecialIOURecord(_rp, "Y", ref __errMsg);
        //                if (_resultLst == null || _resultLst.Count() == 0) {
        //                    _rtn.wSuccess = true;
        //                    _rtn.wMsg += "Record Not Found";
        //                    return _rtn;
        //                }
        //                foreach (SUN_GetBorrowerSpecialIouRecordResult _m in _resultLst) {
        //                    _list.Add(new BorrowerSpecialIOURecY() {                            
        //                        borrower_cname= _m.wBorrower,
        //                        borrower_iou_amount= _m.wAmount ?? 0,
        //                        pending_amount = _m.wOutStandingAmount ?? 0,
        //                        penalty_amount = _m.wPenaltyAmt ?? 0,
        //                        company_name = _m.wCompName,
        //                        org_datetime = _m.wOrgDate,
        //                        bet_location = _m.wBetLocation,
        //                        reference_no = _m.wRefNo,
        //                        credit_day = _m.wCreditDay ?? 0,
        //                        dayspassed = _m.wDaysPassed ?? 0,
        //                        trantype = _m.wTranType.Substring(0, _m.wTranType.Length - 1),                            
        //                        updbyname = _m.wUpDByCName,
        //                        remark = _m.wRemark
        //                    });
        //                }
        //                _rtn.data = _list;
        //                _rtn.wSuccess = true;
        //                _rtn.wMsg = "";
        //            }

        //        } catch (Exception ex) {
        //            _rtn.ThrowException(ex);
        //        }

        //        return _rtn;
        //    }
        //    */
        //    // 9.7 Special IOU Record Detail F (海外單記錄明細) 
        //    /*
        //    [HttpPost]
        //    public BorrowerSpecialIOURecFLst GetBorrowerIOURecord_F(string pData) {
        //        BorrowerSpecialIOURecFLst _rtn = new BorrowerSpecialIOURecFLst();
        //        List<BorrowerSpecialIOURecF> _list = new List<BorrowerSpecialIOURecF>();
        //        bool _isValid = true;
        //        try {
        //            SUN_GetBorrowerSpecialIOURecRt _rp = JsonConvert.DeserializeObject<SUN_GetBorrowerSpecialIOURecRt>(pData);
        //            //checking parameters
        //            if (_rp != null) {
        //                if (String.IsNullOrEmpty(_rp.agent_codein)) {
        //                    _rtn.wSuccess = false;
        //                    _rtn.wMsg += "Missing parameter: agent_codein; ";
        //                    _isValid = false;
        //                }
        //            }
        //            if (_isValid) {
        //                List<SUN_GetBorrowerSpecialIouRecordResult> _resultLst = _webApiInfo.SUN_GetBorrowerSpecialIOURecord(_rp, "F", ref __errMsg);
        //                if (_resultLst == null || _resultLst.Count() == 0) {
        //                    _rtn.wSuccess = true;
        //                    _rtn.wMsg += "Record Not Found";
        //                    return _rtn;
        //                }
        //                foreach (SUN_GetBorrowerSpecialIouRecordResult _m in _resultLst) {
        //                    _list.Add(new BorrowerSpecialIOURecF() {
        //                        borrower_cname = _m.wBorrower,
        //                        borrower_iouamount = _m.wAmount ?? 0,
        //                        pending_amount = _m.wOutStandingAmount ?? 0,
        //                        penalty_amount = _m.wPenaltyAmt ?? 0,
        //                        company_name = _m.wCompName,
        //                        org_datetime = _m.wOrgDate,
        //                        site_name = _m.wSiteName,
        //                        reference_no = _m.wRefNo,
        //                        credit_day = _m.wCreditDay ?? 0,
        //                        dayspassed = _m.wDaysPassed ?? 0,
        //                        trantype = _m.wTranType.Substring(0, _m.wTranType.Length - 1),
        //                        updbyname = _m.wUpDByCName,
        //                        remark = _m.wRemark
        //                    });
        //                }
        //                _rtn.data = _list;
        //                _rtn.wSuccess = true;
        //                _rtn.wMsg = "";
        //            }

        //        } catch (Exception ex) {
        //            _rtn.ThrowException(ex);
        //        }

        //        return _rtn;
        //    }
        //    */

        //    // 9.9 Agent Commission by Company (下線帳戶)
        //    /*
        //    [HttpPost]
        //    public AgentCommByCompLst GetAgentCommByComp(string pData) {
        //        AgentCommByCompLst _rtn = new AgentCommByCompLst();
        //        List<AgentCommByComp> _list = new List<AgentCommByComp>();
        //        bool _isValid = true;
        //        try {
        //            SUN_GetAgentCommByCompRt _rp = JsonConvert.DeserializeObject<SUN_GetAgentCommByCompRt>(pData);
        //            //checking parameters
        //            if (_rp != null) {
        //                if (String.IsNullOrEmpty(_rp.agent_codein)) {
        //                    _rtn.wSuccess = false;
        //                    _rtn.wMsg += "Missing parameter: agent_codein; ";
        //                    _isValid = false;
        //                }
        //            }
        //            if (_isValid) {
        //                List<SUN_GetAgentCommByCompResult> _resultLst = _webApiInfo.SUN_GetAgentCommByComp(_rp, ref __errMsg);
        //                if (_resultLst == null || _resultLst.Count() == 0) {
        //                    _rtn.wSuccess = true;
        //                    _rtn.wMsg += "Record Not Found";
        //                    return _rtn;
        //                }
        //                foreach (SUN_GetAgentCommByCompResult _m in _resultLst) {
        //                    _list.Add(new AgentCommByComp() {
        //                        company_no = _m.wCompNo ?? 0,
        //                        company_cname = _m.wCompCName,
        //                        commission_amount = _m.wComm ?? 0
        //                    });
        //                }
        //                _rtn.data = _list;
        //                _rtn.wSuccess = true;
        //                _rtn.wMsg = "";
        //            }

        //        } catch (Exception ex) {
        //            _rtn.ThrowException(ex);
        //        }
        //        return _rtn;
        //    }
        //    */

        //9.1 getCodeDict

        [HttpPost]
        //9.1   Get Code Dict(API for code 語言)
        public LookUpLangLst GetCodeDict(string pData) {
            LookUpLangLst _rtn = new LookUpLangLst();
            List<LookUpLang> _list = new List<LookUpLang>();
            bool _isValid = true;
            try {
                SUN_GetCodeDictRt _rp = JsonConvert.DeserializeObject<SUN_GetCodeDictRt>(pData);
                //Checking parameters
                if (_rp != null) {
                    if (string.IsNullOrEmpty(_rp.key)) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: key; ";
                        _isValid = false;
                    }
                    if (string.IsNullOrEmpty(_rp.lang)) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: lang; ";
                        _isValid = false;
                    }
                }
                if (_isValid) {
                    List<SUN_GetCodeDictResult> _resultLst = _dc_api.SUN_GetCodeDict(_rp.key, _rp.lang).ToList();
                    if (_resultLst == null || _resultLst.Count() == 0) {
                        _rtn.wSuccess = true;
                        _rtn.wMsg += "Record Not Found";
                        return _rtn;
                    }

                    foreach (SUN_GetCodeDictResult _m in _resultLst) {
                        _list.Add(new LookUpLang() {
                            Key = _m.wType,
                            Code = _m.wCode,
                            Lang = _m.wLang,
                            Value = _m.wTitle
                        });
                    }
                    _rtn.data = _list;
                    _rtn.wSuccess = true;
                    _rtn.wMsg = "";
                }

            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }
            return _rtn;
        }

        //10.1   Get Agent QR Code(API for Agent QR Code Image)
        [HttpPost]
        public byte[] GetAgentQRCode(string pData) {
            byte[] _rtn = new byte[0];

            try {

                //GetAgentQRCodeRt
                GetAgentQRCodeRt _rp = JsonConvert.DeserializeObject<GetAgentQRCodeRt>(pData);



                SUN_GetAgentRt _rt = new SUN_GetAgentRt {
                    agentcode = "",
                    agentcodein = _rp.agent_codein,
                    StartDatetime = null

                };


                SUN_GetAgentResult _resultLst = _dc_api.SUN_GetAgent(_rt.agentcodein, _rt.agentcode, _rt.StartDatetime).FirstOrDefault();
                if (_resultLst != null) {

                    var createdDateTime = DateTime.Now;
                    var _str =
                        _resultLst.wAgentCode + "|" + string.Empty + "|" +
                        _resultLst.wCName + "|" + string.Empty + "|" +
                        _resultLst.wMemberCardNo + "|" + string.Empty + "|" +
                        createdDateTime.ToString("yyyy - MM - dd HH: mm:ss.fffffff") + "|" + string.Empty + "|" +
                        _rp.agent_codein + "|" + string.Empty + "|" +
                        _rp.device_id + "|" + string.Empty + "|" +
                        _rp.sys_source;

                    Share.Helper.SymCryptography _symCrpt = new Share.Helper.SymCryptography(Share.Helper.SymCryptography.ServiceProviderEnum.AES);
                    _symCrpt.Salt = Share.Resources.DbLang.wSalt2;
                    string _encryptedStr = _symCrpt.Encrypt(_str).Replace('=', ';');
                    var _qrCode = Utils.StringToQRCode("``a" + Func.StringToNonCaseSensitive(_encryptedStr, false, '-') + "``z");

                    ImageConverter converter = new ImageConverter();
                    _rtn = (byte[])converter.ConvertTo(_qrCode.GetGraphic(4), typeof(byte[]));

                    int? _eCode = 0;
                    string _eMsg = "";
                    using (SUNDataContext _dc = new SUNDataContext(__cs)) {
                        _dc.SetQRCodeToken(_rp.agent_codein, createdDateTime, createdDateTime.ToString("yyyyMMddHHmmssfffffff"), 0, 'I', ref _eCode, ref _eMsg);
                    }

                }

            } catch (Exception ex) {
                throw ex;
            }


            return _rtn;



        }

        //10.1   Get Agent QR Code(API for Agent QR Code Image)
        [HttpPost]
        public string GetAgentQRCodeTest(string pData) {
            //byte[] _rtn = new byte[0];
            string _rtn = "";
            try {

                //GetAgentQRCodeRt
                GetAgentQRCodeRt _rp = JsonConvert.DeserializeObject<GetAgentQRCodeRt>(pData);

                SUN_GetAgentRt _rt = new SUN_GetAgentRt {
                    agentcode = "",
                    agentcodein = _rp.agent_codein,
                    StartDatetime = null

                };

                SUN_GetAgentResult _resultLst = _dc_api.SUN_GetAgent(_rt.agentcodein, _rt.agentcode, _rt.StartDatetime).FirstOrDefault();
                if (_resultLst != null) {

                    var createdDateTime = DateTime.Now;
                    var _str =
                        _resultLst.wAgentCode + "|" + string.Empty + "|" +
                        _resultLst.wCName + "|" + string.Empty + "|" +
                        _resultLst.wMemberCardNo + "|" + string.Empty + "|" +
                        createdDateTime.ToString("yyyy - MM - dd HH: mm:ss.fffffff") + "|" + string.Empty + "|" +
                        _rp.agent_codein + "|" + string.Empty + "|" +
                        _rp.device_id + "|" + string.Empty + "|" +
                        _rp.sys_source;
                    Share.Helper.SymCryptography _symCrpt = new Share.Helper.SymCryptography(Share.Helper.SymCryptography.ServiceProviderEnum.AES);
                    _symCrpt.Salt = Share.Resources.DbLang.wSalt2;
                    string _encryptedStr = _symCrpt.Encrypt(_str).Replace('=', ';');
                    var _qrCode = Utils.StringToQRCode("``a" + Func.StringToNonCaseSensitive(_encryptedStr, false, '-') + "``z");

                    //ImageConverter converter = new ImageConverter();
                    //_rtn = (byte[])converter.ConvertTo(_qrCode.GetGraphic(4), typeof(byte[]));
                    _rtn = "``a" + Func.StringToNonCaseSensitive(_encryptedStr, false, '-') + "``z";

                    int? _eCode = 0;
                    string _eMsg = "";
                    using (SUNDataContext _dc = new SUNDataContext(__cs)) {
                        _dc.SetQRCodeToken(_rp.agent_codein, createdDateTime, createdDateTime.ToString("yyyyMMddHHmmssfffffff"), 0, 'I', ref _eCode, ref _eMsg);
                    }

                }

            } catch (Exception ex) {
                throw ex;
            }


            return _rtn;



        }

        [HttpPost]
        public JsonResult<GetAgentInfoByQRRp> GetAgentInfoByQR([FromBody] GetAgentInfoByQRRt _pRt) {
            //Let wQRString to be byte array: AGENT_CODE | Card Code | AGENT_NAME || BTM_CARD_NO || Request Datetime || agentCodeIn
            string[] parameters = Func.DecryptAgentQRCode(_pRt.wQRString);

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
                    if (createdDateTime.AddMinutes(1000) < DateTime.UtcNow.AddHours(8)) {
                        _rtn.wCode = 20002001;
                        _rtn.wMessage = "QR code expired";
                    } else if (string.IsNullOrEmpty(parameters[4])) {
                        _rtn.wCode = 20002002;
                        _rtn.wMessage = "Missing AgentCodeIn";
                    } else {
                        using (SUNDataContext _dc = new SUNDataContext(__cs_api)) {
                            var result = _dc.SUN_GetAgentInfoByQR(long.Parse(parameters[4])).FirstOrDefault();//use agent code to search agent info
                            if (result != null) {
                                _rtn.wAgentCodeIn = result.wAgentCodeIn;
                                _rtn.wAgentCode = result.wAgentCode;
                                _rtn.wAgentName = result.wCName;
                                _rtn.wCode = 0;
                                _rtn.wSuccess = true;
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

        //[HttpPost]
        //public byte[] GetAgentQRCodeEncrypted(string pData) {
        //    byte[] _rtn = new byte[0];

        //    try {

        //        //GetAgentQRCodeRt
        //        GetAgentQRCodeRt _rp = JsonConvert.DeserializeObject<GetAgentQRCodeRt>(pData);

        //        SUN_GetAgentRt _rt = new SUN_GetAgentRt {
        //            agentcode = "",
        //            agentcodein = _rp.agent_codein,
        //            StartDatetime = null

        //        };

        //        SUN_GetAgentResult _resultLst = _dc_api.SUN_GetAgent(_rt.agentcodein, _rt.agentcode, _rt.StartDatetime).FirstOrDefault();
        //        if (_resultLst != null) {
        //            var createdDateTime = DateTime.Now;
        //            string encryptedDateTime = Share.Helper.API_Cryptography.Encrypt(__publickey_BTM, createdDateTime.ToString("yyyy - MM - dd HH: mm:ss.fffffff"));
        //            var _str = _resultLst.wAgentCode + "|" + string.Empty + "|" + _resultLst.wCName + "|" + string.Empty + "|" + _resultLst.wMemberCardNo + "|" + string.Empty + "|" + encryptedDateTime;
        //            Share.Helper.SymCryptography _symCrpt = new Share.Helper.SymCryptography(Share.Helper.SymCryptography.ServiceProviderEnum.AES);
        //            _symCrpt.Salt = Share.Resources.DbLang.wSalt2;
        //            string _encryptedStr = _symCrpt.Encrypt(_str).Replace('=', ';');
        //            var _qrCode = Utils.StringToQRCode("``a" + Func.StringToNonCaseSensitive(_encryptedStr, false, '-') + "``z");

        //            ImageConverter converter = new ImageConverter();
        //            _rtn = (byte[])converter.ConvertTo(_qrCode.GetGraphic(4), typeof(byte[]));

        //            int? _eCode = 0;
        //            string _eMsg = "";
        //            using (SUNDataContext _dc = new SUNDataContext(__cs)) {
        //                _dc.SetQRCodeToken(_rp.agent_codein, createdDateTime, createdDateTime.ToString("yyyyMMddHHmmssfffffff"), 0, 'I', ref _eCode, ref _eMsg);
        //            }
        //        }

        //    } catch (Exception ex) {
        //        throw ex;
        //    }
        //    return _rtn;
        //}

        //11.1   SetBindingSunAppTel (Apps後台解綁 / 綁定電話同步到系統)
        [HttpPost]
        public RequestRtn SetBindingSunAppTel(string pData/*string agent_codein, List<string> Lst*/) {
            RequestRtn _rtn = new RequestRtn();
            bool _isValid = true;
            try {
                SUN_SetBindingSunAppTelRt _rp = JsonConvert.DeserializeObject<SUN_SetBindingSunAppTelRt>(pData);
                //checking parameters
                if (String.IsNullOrEmpty(_rp.agent_codein)) {
                    _rtn.wSuccess = false;
                    _rtn.wMsg += "Missing parameter: agent_codein; ";
                    _isValid = false;
                }

                if (_isValid) {
                    string _pXMLTelStr = Transform.ToXML<SUN_SunAppTelModel>(_rp.Lst).InnerXml;
                    XElement pXML = null;
                    pXML = XElement.Parse(_pXMLTelStr);

                    List<SUN_SetBindingSunAppTelResult> _resultLst = _dc.SUN_SetBindingSunAppTel(_rp.agent_codein, pXML, ref __errNo, ref __errMsg).ToList();


                    if (_resultLst == null) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Agent Not Found; ";
                        _isValid = false;
                        return _rtn;
                    }
                    _rtn.wSuccess = true;
                    _rtn.wMsg = "Success.";
                }
            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }
            return _rtn;
        }

        /// <summary>
        /// 10.4 SUNPOS_GetAgentQRCodeImage 
        /// OP#39743,SUNPOS API,參考 GetAgentQRCode
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        [HttpPost]
        public SUNPOS_GetAgentQRCodeImageRp SUNPOS_GetAgentQRCodeImage([FromBody] SUNPOS_GetAgentQRCodeImageRt pRt) {

            SUNPOS_GetAgentQRCodeImageRp _rtn = new SUNPOS_GetAgentQRCodeImageRp();
            _rtn.wQRCode = new byte[0];

            if (pRt == null || !ModelState.IsValid || string.IsNullOrEmpty(pRt.wAgentCodeIn) || string.IsNullOrEmpty(pRt.wDeviceId) || string.IsNullOrEmpty(pRt.wSysSource)) {
                _rtn.wMsgNo = (int)SUNPOSErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _rtn.wMsg = SUNPOSErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    SUN_GetAgentResult _resultLst = _dc_api.SUN_GetAgent(pRt.wAgentCodeIn, "", null).FirstOrDefault();

                    if (_resultLst != null) {
                        var _createdDateTime = DateTime.Now;
                        var _str =
                            _resultLst.wAgentCode + "|" + string.Empty + "|" +
                            _resultLst.wCName + "|" + string.Empty + "|" +
                            _resultLst.wMemberCardNo + "|" + string.Empty + "|" +
                            _createdDateTime.ToString("yyyy - MM - dd HH: mm:ss.fffffff") + "|" + string.Empty + "|" +
                            pRt.wAgentCodeIn + "|" + string.Empty + "|" +
                            pRt.wDeviceId + "|" + string.Empty + "|" +
                            pRt.wSysSource;

                        Share.Helper.SymCryptography _symCrpt = new Share.Helper.SymCryptography(Share.Helper.SymCryptography.ServiceProviderEnum.AES);
                        _symCrpt.Salt = Share.Resources.DbLang.wSalt2;
                        string _encryptedStr = _symCrpt.Encrypt(_str).Replace('=', ';');
                        var _qrCode = Utils.StringToQRCode("``a" + Func.StringToNonCaseSensitive(_encryptedStr, false, '-') + "``z");

                        ImageConverter converter = new ImageConverter();
                        _rtn.wQRCode = (byte[])converter.ConvertTo(_qrCode.GetGraphic(4), typeof(byte[]));

                        int? _eCode = 0;
                        string _eMsg = "";
                        using (SUNDataContext _dc = new SUNDataContext(__cs)) {
                            _dc.SetQRCodeToken(pRt.wAgentCodeIn, _createdDateTime, _createdDateTime.ToString("yyyyMMddHHmmssfffffff"), 0, 'I', ref _eCode, ref _eMsg);
                            if (_eCode != (int)SUNPOSErrorCode.NoError) {
                                _rtn.wMsgNo = _eCode ?? 0;
                                _rtn.wMsg = _eMsg;
                            }
                        }
                    } else {
                        _rtn.wMsgNo = (int)SUNPOSErrorCode.ERR_AGENT_NOT_FOUND;
                        _rtn.wMsg = SUNPOSErrorCode.ERR_AGENT_NOT_FOUND.ToString();
                    }
                } catch (Exception _ex) {
                    AcsUtils.WriteEvtLog("SUNPOS_GetAgentQRCodeImage", _ex);
                    _rtn.ThrowException(_ex);
                }
            }

            return _rtn;
        }

        /// <summary>
        /// 10.4 SUNPOS_GetAgentQRCodeImage 
        /// OP#39743,SUNPOS API,參考 GetAgentQRCode
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        [HttpPost]
        public SUNPOS_GetAgentQRCodeStrRp SUNPOS_GetAgentQRCodeStr([FromBody] SUNPOS_GetAgentQRCodeStrRt pRt) {

            SUNPOS_GetAgentQRCodeStrRp _rtn = new SUNPOS_GetAgentQRCodeStrRp();

            if (pRt == null || !ModelState.IsValid || string.IsNullOrEmpty(pRt.wAgentCodeIn) || string.IsNullOrEmpty(pRt.wDeviceId) || string.IsNullOrEmpty(pRt.wSysSource)) {
                _rtn.wMsgNo = (int)SUNPOSErrorCode.ERR_REQUIRED_ATTR_MISSING;
                _rtn.wMsg = SUNPOSErrorCode.ERR_REQUIRED_ATTR_MISSING.ToString();
            } else {
                try {
                    SUN_GetAgentResult _resultLst = _dc_api.SUN_GetAgent(pRt.wAgentCodeIn, "", null).FirstOrDefault();

                    if (_resultLst != null) {
                        var _createdDateTime = DateTime.Now;
                        var _str =
                            _resultLst.wAgentCode + "|" + string.Empty + "|" +
                            _resultLst.wCName + "|" + string.Empty + "|" +
                            _resultLst.wMemberCardNo + "|" + string.Empty + "|" +
                            _createdDateTime.ToString("yyyy - MM - dd HH: mm:ss.fffffff") + "|" + string.Empty + "|" +
                            pRt.wAgentCodeIn + "|" + string.Empty + "|" +
                            pRt.wDeviceId + "|" + string.Empty + "|" +
                            pRt.wSysSource;

                        Share.Helper.SymCryptography _symCrpt = new Share.Helper.SymCryptography(Share.Helper.SymCryptography.ServiceProviderEnum.AES);
                        _symCrpt.Salt = Share.Resources.DbLang.wSalt2;
                        string _encryptedStr = _symCrpt.Encrypt(_str).Replace('=', ';');
                        var _qrCode = Utils.StringToQRCode("``a" + Func.StringToNonCaseSensitive(_encryptedStr, false, '-') + "``z");

                        _rtn.wQRCode = "``a" + Func.StringToNonCaseSensitive(_encryptedStr, false, '-') + "``z";

                        int? _eCode = 0;
                        string _eMsg = "";
                        using (SUNDataContext _dc = new SUNDataContext(__cs)) {
                            _dc.SetQRCodeToken(pRt.wAgentCodeIn, _createdDateTime, _createdDateTime.ToString("yyyyMMddHHmmssfffffff"), 0, 'I', ref _eCode, ref _eMsg);
                            if (_eCode != (int)SUNPOSErrorCode.NoError) {
                                _rtn.wMsgNo = _eCode ?? 0;
                                _rtn.wMsg = _eMsg;
                            }
                        }
                    } else {
                        _rtn.wMsgNo = (int)SUNPOSErrorCode.ERR_AGENT_NOT_FOUND;
                        _rtn.wMsg = SUNPOSErrorCode.ERR_AGENT_NOT_FOUND.ToString();
                    }
                } catch (Exception _ex) {
                    AcsUtils.WriteEvtLog("SUNPOS_GetAgentQRCodeImage", _ex);
                    _rtn.ThrowException(_ex);
                }
            }

            return _rtn;
        }

        //----------------------------------------------------------------------------------------------------------------------------------------

        //12.1   Get Credit Control Notice By RowID 
        [HttpPost]
        public GetCreditControlNotice_ByRowIDRp GetCreditControlNotice_ByRowID(GetCreditControlNotice_ByRowIDRt _rt) {
            GetCreditControlNotice_ByRowIDRp _rtn = new GetCreditControlNotice_ByRowIDRp();
            bool _isValid = true;
            try {


                //checking parameters
                if (_rt != null) {
                    if (_rt.RowID == 0) {
                        _isValid = false;
                    }


                    if (_isValid) {


                        try {
                            _rtn.result = _dc_api_sun_sunerp.SUN_GetCreditControlNotice_ByRowID(_rt.RowID).ToList();
                            _rtn.wCode = 1;
                            _rtn.wSuccess = true;
                            _rtn.wMessage = "Success";

                        } catch (Exception _ex) {
                            WriteEvtLog("SUN_GetCreditControlNotice_ByRowID", _ex);
                            //throw new Exception(_ex.Message);
                            _rtn.wSuccess = false;
                            _rtn.wMessage = "Exception " + _ex.Message;
                        }

                    } else {
                        _rtn.wSuccess = false;
                        _rtn.wMessage = "User not find";
                    }
                }
            } catch (Exception ex) {
                WriteEvtLog("SUN_GetCreditControlNotice_ByRowID", ex);
                //throw new Exception(ex.Message);
                _rtn.wSuccess = false;
                _rtn.wMessage = "Exception " + ex.Message;
            }
            return _rtn;

        }

        //12.2   Get CrediControl Notice By NoticeGrp 
        [HttpPost]
        public GetCreditControlNotice_ByNoticeGrpRp GetCreditControlNotice_ByNoticeGrp(GetCreditControlNotice_ByNoticeGrpRt _rt) {
            GetCreditControlNotice_ByNoticeGrpRp _rtn = new GetCreditControlNotice_ByNoticeGrpRp();
            bool _isValid = true;
            try {


                //checking parameters
                if (_rt != null) {
                    if (String.IsNullOrEmpty(_rt.ApproveStatusKeys) || !Enum.IsDefined(typeof(AgentApplicationStatus), _rt.ApproveStatusKeys)) {
                        _isValid = false;
                        _rtn.wSuccess = false;
                        _rtn.wMessage = "Status not find";
                    }

                    if (_rt.UsrID == 0) {
                        _isValid = false;
                        _rtn.wSuccess = false;
                        _rtn.wMessage = "User not find";
                    }

                    if (_isValid) {


                        try {
                            _rtn.result = _dc_api_sun_sunerp.SUN_GetCreditControlNotice_ByNoticeGrp(_rt.NoticeGrp, _rt.UsrID, _rt.ApproveStatusKeys, _rt.Keywords, _rt.Page, _rt.PageSize).ToList();
                            _rtn.RecordCount = _rtn.result.Select(s => s.RecordCount).FirstOrDefault() ?? 0;
                            _rtn.wCode = 1;
                            _rtn.wSuccess = true;
                            _rtn.wMessage = "Success";

                        } catch (Exception _ex) {
                            WriteEvtLog("SUN_GetCreditControlNotice_ByNoticeGrp", _ex);
                            //throw new Exception(_ex.Message);
                            _rtn.wSuccess = false;
                            _rtn.wMessage = "Exception " + _ex.Message;
                        }
                    }
                }
            } catch (Exception ex) {
                WriteEvtLog("SUN_GetCreditControlNotice_ByNoticeGrp", ex);
                //throw new Exception(ex.Message);
                _rtn.wSuccess = false;
                _rtn.wMessage = "Exception " + ex.Message;
            }
            return _rtn;

        }

        // 12.3 Set Credit Control Notice 
        [HttpPost]
        public SetCreditControlNoticeRp SetCreditControlNotice(SetCreditControlNoticeRt _rt) {
            SetCreditControlNoticeRp _rtn = new SetCreditControlNoticeRp();
            bool _isValid = true;
            string pMsg = "";
            int? ErrCode = 0;
            try {


                //checking parameters
                if (_rt != null) {
                    //if (!Enum.IsDefined(typeof(CreditApplicationStatus), _rt.ApprovalStatusKey)) {
                    //    _isValid = false;
                    //    _rtn.wSuccess = false;
                    //    _rtn.wMessage = "Param not valid";
                    //}


                    if (_isValid) {

                        _rt.CompNo = 10;
                        _rt.CageCodeIn = "1000000001";
                        _rt.RecordState = _rt.RowID <= 0 ? "I" : "U";
                        //_rt.ApprovalStatus = (char)(CreditApplicationStatus)Enum.Parse(typeof(CreditApplicationStatus), _rt.ApprovalStatusKey);

                        string json = JsonConvert.SerializeObject(_rt);

                        try {

                            _rtn.result = _dc_sun_sunerp.SUN_SetCreditControlNotice("{}", json, 10, 'Y', ref ErrCode, ref pMsg).ToList();


                            if (ErrCode == 0) {

                                _rtn.wCode = 1;
                                _rtn.wSuccess = true;
                                _rtn.wMessage = "Success";


                            } else {
                                _rtn.wCode = ErrCode ?? 0;
                                _rtn.wSuccess = false;
                                _rtn.wMessage = pMsg;
                            }

                        } catch (Exception _ex) {
                            pMsg = _ex.Message;
                            WriteEvtLog("SUN_SetCreditControlNotice", _ex);
                            //throw new Exception(_ex.Message);
                            _rtn.wSuccess = false;
                            _rtn.wMessage = pMsg;
                        }

                    }
                }
            } catch (Exception ex) {
                pMsg = ex.Message;
                WriteEvtLog("SUN_SetCreditControlNotice", ex);
                //throw new Exception(ex.Message);
                _rtn.wSuccess = false;
                _rtn.wMessage = pMsg;
            }
            return _rtn;

        }

        //12.4   SUN_GetTotalCreditApplicationsResult
        [HttpPost]
        public GetTotalCreditApplicationsRp GetTotalCreditApplications(GetTotalCreditApplicationsRt _rt) {
            GetTotalCreditApplicationsRp _rtn = new GetTotalCreditApplicationsRp();
            bool _isValid = true;
            try {



                //checking parameters
                if (_rt != null) {
                    if (_rt.UsrID == 0) {
                        _isValid = false;
                    }


                    if (_isValid) {


                        try {
                            _rtn.result = _dc_api_sun_sunerp.SUN_GetTotalCreditApplications(_rt.UsrID).ToList();
                            _rtn.wCode = 1;
                            _rtn.wSuccess = true;
                            _rtn.wMessage = "Success";

                        } catch (Exception _ex) {
                            WriteEvtLog("SUN_GetTotalCreditApplications", _ex);
                            //throw new Exception(_ex.Message);
                            _rtn.wSuccess = false;
                            _rtn.wMessage = "Exception " + _ex.Message;
                        }

                    } else {
                        _rtn.wSuccess = false;
                        _rtn.wMessage = "User not find";
                    }
                }
            } catch (Exception ex) {
                WriteEvtLog("SUN_GetTotalCreditApplications", ex);
                //throw new Exception(ex.Message);
                _rtn.wSuccess = false;
                _rtn.wMessage = "Exception " + ex.Message;
            }
            return _rtn;

        }


        //12.5   SUN_GetCreditNoticeGroupListResult
        [HttpPost]
        public GetCreditNoticeGroupListRp GetCreditNoticeGroupList() {
            GetCreditNoticeGroupListRp _rtn = new GetCreditNoticeGroupListRp();
            try {

                try {
                    _rtn.result = _dc_api_sun_sunerp.SUN_GetCreditNoticeGroupList().ToList();
                    _rtn.wCode = 1;
                    _rtn.wSuccess = true;
                    _rtn.wMessage = "Success";

                } catch (Exception _ex) {
                    WriteEvtLog("SUN_GetCreditNoticeGroupList", _ex);
                    //throw new Exception(_ex.Message);

                    _rtn.wSuccess = false;
                    _rtn.wMessage = "Exception " + _ex.Message;
                }

            } catch (Exception ex) {
                WriteEvtLog("SUN_GetCreditNoticeGroupList", ex);
                //throw new Exception(ex.Message);
                _rtn.wSuccess = false;
                _rtn.wMessage = "Exception " + ex.Message;
            }
            return _rtn;

        }


        //12.6   Get CrediControl Notice By NoticeGrp (Version 2)
        [HttpPost]
        public GetCreditControlNotice_ByNoticeGrpV2Rp GetCreditControlNotice_ByNoticeGrpV2(GetCreditControlNotice_ByNoticeGrpV2Rt _rt) {
            GetCreditControlNotice_ByNoticeGrpV2Rp _rtn = new GetCreditControlNotice_ByNoticeGrpV2Rp();
            bool _isValid = true;
            try {


                //checking parameters
                if (_rt != null) {
                    if (String.IsNullOrEmpty(_rt.ApproveStatusKeys) || !Enum.IsDefined(typeof(CreditNoticeApprovalStatus), _rt.ApproveStatusKeys)) {
                        _isValid = false;
                        _rtn.wSuccess = false;
                        _rtn.wMessage = "Status not find";
                    }

                    if (_rt.UsrID == 0) {
                        _isValid = false;
                        _rtn.wSuccess = false;
                        _rtn.wMessage = "User not find";
                    }

                    if (_isValid) {


                        try {
                            _rtn.result = _dc_api_sun_sunerp.SUN_GetCreditControlNotice_ByNoticeGrpV2(_rt.NoticeGrp, _rt.UsrID, _rt.ApproveStatusKeys, _rt.Keywords, _rt.Page, _rt.PageSize).ToList();
                            _rtn.RecordCount = _rtn.result.Select(s => s.RecordCount).FirstOrDefault() ?? 0;
                            _rtn.wCode = 1;
                            _rtn.wSuccess = true;
                            _rtn.wMessage = "Success";

                        } catch (Exception _ex) {
                            WriteEvtLog("SUN_GetCreditControlNotice_ByNoticeGrpV2", _ex);
                            //throw new Exception(_ex.Message);
                            _rtn.wSuccess = false;
                            _rtn.wMessage = "Exception " + _ex.Message;
                        }
                    }
                }
            } catch (Exception ex) {
                WriteEvtLog("SUN_GetCreditControlNotice_ByNoticeGrpV2", ex);
                //throw new Exception(ex.Message);
                _rtn.wSuccess = false;
                _rtn.wMessage = "Exception " + ex.Message;
            }
            return _rtn;

        }

        //12.7   GetCreditControlNoticeAndApproverLst_ByRowID
        [HttpPost]
        public GetCreditControlNoticeAndApproverLst_ByRowIDRp GetCreditControlNoticeAndApproverLst_ByRowID(GetCreditControlNoticeAndApproverLst_ByRowIDRt _rt) {
            GetCreditControlNoticeAndApproverLst_ByRowIDRp _rtn = new GetCreditControlNoticeAndApproverLst_ByRowIDRp();
            bool _isValid = true;
            try {


                //checking parameters
                if (_rt != null) {
                    if (_rt.RowID == 0) {
                        _isValid = false;
                    }


                    if (_isValid) {


                        try {
                            _rtn.result = _dc_api_sun_sunerp.SUN_GetCreditControlNoticeAndApproverLst_ByRowID(_rt.RowID, _rt.UsrRID).ToList();
                            _rtn.wCode = 1;
                            _rtn.wSuccess = true;
                            _rtn.wMessage = "Success";

                        } catch (Exception _ex) {
                            WriteEvtLog("SUN_GetCreditControlNoticeAndApproverLst_ByRowID", _ex);
                            //throw new Exception(_ex.Message);
                            _rtn.wSuccess = false;
                            _rtn.wMessage = "Exception " + _ex.Message;
                        }

                    } else {
                        _rtn.wSuccess = false;
                        _rtn.wMessage = "User not find";
                    }
                }
            } catch (Exception ex) {
                WriteEvtLog("SUN_GetCreditControlNoticeAndApproverLst_ByRowID", ex);
                //throw new Exception(ex.Message);
                _rtn.wSuccess = false;
                _rtn.wMessage = "Exception " + ex.Message;
            }
            return _rtn;

        }



        //12.8   GetCreditControlContactPastSolution  歷史方案

        [HttpPost]
        public GetCreditControlContactPastSolutionRp GetCreditControlContactPastSolution(GetCreditControlContactPastSolutionRt _rt) {
            GetCreditControlContactPastSolutionRp _rtn = new GetCreditControlContactPastSolutionRp();
            bool _isValid = true;
            try {

                //checking parameters
                if (_rt != null) {
                    if (_rt.AgentCodeIn == "") {
                        _isValid = false;
                    }


                    if (_isValid) {
                        try {

                            _rtn.result = _dc_api_sun_sunerp.GetCreditControlContactPastSolution(_rt.AgentCodeIn, _rt.IsShowAll).ToList();
                            _rtn.wCode = 1;
                            _rtn.wSuccess = true;
                            _rtn.wMessage = "Success";

                        } catch (Exception _ex) {
                            WriteEvtLog("GetCreditControlContactPastSolution", _ex);
                            //throw new Exception(_ex.Message);
                            _rtn.wSuccess = false;
                            _rtn.wMessage = "Exception " + _ex.Message;
                        }

                    } else {
                        _rtn.wSuccess = false;
                        _rtn.wMessage = "Agent not find";
                    }
                }
            } catch (Exception ex) {
                WriteEvtLog("GetCreditControlContactPastSolution", ex);
                //throw new Exception(ex.Message);
                _rtn.wSuccess = false;
                _rtn.wMessage = "Exception " + ex.Message;
            }
            return _rtn;

        }


        //12.9   GetCreditControlNoticeDocument_ByRowID  審批版面加幕佬/戶主相

        [HttpPost]
        public GetCreditControlNoticeDocument_ByRowIDRp GetCreditControlNoticeDocument_ByRowID(GetCreditControlNoticeDocument_ByRowIDRt _rt) {
            GetCreditControlNoticeDocument_ByRowIDRp _rtn = new GetCreditControlNoticeDocument_ByRowIDRp();
            bool _isValid = true;
            try {

                //checking parameters
                if (_rt != null) {
                    if (_rt.RowID == 0) {
                        _isValid = false;
                    }


                    if (_isValid) {
                        try {

                            _rtn.result = _dc_api_sun_sunerp.SUN_GetCreditControlNoticeDocument_ByRowID(_rt.RowID).ToList();
                            _rtn.wCode = 1;
                            _rtn.wSuccess = true;
                            _rtn.wMessage = "Success";

                        } catch (Exception _ex) {
                            WriteEvtLog("GetCreditControlNoticeDocument_ByRowID", _ex);
                            //throw new Exception(_ex.Message);
                            _rtn.wSuccess = false;
                            _rtn.wMessage = "Exception " + _ex.Message;
                        }

                    } else {
                        _rtn.wSuccess = false;
                        _rtn.wMessage = "RowID not find";
                    }
                }
            } catch (Exception ex) {
                WriteEvtLog("GetCreditControlNoticeDocument_ByRowID", ex);
                //throw new Exception(ex.Message);
                _rtn.wSuccess = false;
                _rtn.wMessage = "Exception " + ex.Message;
            }
            return _rtn;

        }
        //----------------------------------------------------------------------------------------------------------------------------------------





        //13.1   GetGroupContact_ByAgentCodeIn 集團接觸
        [HttpPost]
        public GetGroupContact_ByAgentCodeInRp GetGroupContact_ByAgentCodeIn([FromBody] GetGroupContact_ByAgentCodeInRt pRt) {
            //GetGroupContact_ByAgentCodeInRt _rt = new GetGroupContact_ByAgentCodeInRt();
            GetGroupContact_ByAgentCodeInRp _rtn = new GetGroupContact_ByAgentCodeInRp();
            bool _isValid = true;
            try {



                //checking parameters
                if (pRt != null) {
                    if (String.IsNullOrEmpty(pRt.AgentCodeIn)) {
                        _isValid = false;
                    }

                    if (_isValid) {

                        try {
                            _rtn.result = _dc_api_sunerp.GetGroupContact_ByAgentCodeIn(pRt.AgentCodeIn, pRt.CompNo).ToList();
                            _rtn.wCode = 1;
                            _rtn.wSuccess = true;
                            _rtn.wMessage = "Success";

                        } catch (Exception _ex) {
                            WriteEvtLog("GetGroupContact_ByAgentCodeIn", _ex);
                            //throw new Exception(_ex.Message);
                            _rtn.wSuccess = false;
                            _rtn.wMessage = "Exception " + _ex.Message;
                        }

                    } else {
                        _rtn.wSuccess = false;
                        _rtn.wMessage = "Agent not find";
                    }
                }
            } catch (Exception ex) {
                WriteEvtLog("GetGroupContact_ByAgentCodeIn", ex);

                //throw new Exception(ex.Message);
                _rtn.wSuccess = false;
                _rtn.wMessage = "Exception " + ex.Message;
            }
            return _rtn;

        }



        //----------------------------------------------------------------------------------------------------------------------------------------

        //14.1   信貸跟進監控  GetCreditFollowSnapshot -- 欠款概況
        [HttpPost]
        public GetCreditFollowSnapshotRp GetCreditFollowSnapshot(GetCreditFollowSnapshotRt _rt) {
            GetCreditFollowSnapshotRp _rtn = new GetCreditFollowSnapshotRp();
            bool _isValid = true;
            try {
                //checking parameters
                if (_rt != null) {



                    if (_isValid) {

                        try {
                            _rtn.result = _dc_api_sun_sunerp.SUN_GetCreditFollowSnapshot(_rt.RecDate, _rt.UsrID, _rt.DashBoard).ToList();
                            _rtn.wCode = 1;
                            _rtn.wSuccess = true;
                            _rtn.wMessage = "Success";

                        } catch (Exception _ex) {
                            WriteEvtLog("SUN_GetCreditFollowSnapshot", _ex);
                            //throw new Exception(_ex.Message);
                            _rtn.wSuccess = false;
                            _rtn.wMessage = "Exception " + _ex.Message;
                        }
                    }
                }
            } catch (Exception ex) {
                WriteEvtLog("SUN_GetCreditFollowSnapshot", ex);
                //throw new Exception(ex.Message);
                _rtn.wSuccess = false;
                _rtn.wMessage = "Exception " + ex.Message;
            }
            return _rtn;

        }

        //14.2   信貸跟進監控  SUN_GetCreditFollowSnapshotAgentList -- Agent欠款概況
        [HttpPost]
        public GetCreditFollowSnapshotAgentListRp GetCreditFollowSnapshotAgentList(GetCreditFollowSnapshotAgentListRt _rt) {
            GetCreditFollowSnapshotAgentListRp _rtn = new GetCreditFollowSnapshotAgentListRp();
            bool _isValid = true;
            try {
                //checking parameters
                if (_rt != null) {




                    if (_isValid) {

                        try {
                            _rtn.result = _dc_api_sun_sunerp.SUN_GetCreditFollowSnapshotAgentList(_rt.RecDate, _rt.UsrID, +_rt.TeamRID).ToList();
                            _rtn.wCode = 1;
                            _rtn.wSuccess = true;
                            _rtn.wMessage = "Success";

                        } catch (Exception _ex) {
                            WriteEvtLog("SUN_GetCreditFollowSnapshotAgentList", _ex);
                            //throw new Exception(_ex.Message);
                            _rtn.wSuccess = false;
                            _rtn.wMessage = "Exception " + _ex.Message;
                        }
                    }
                }
            } catch (Exception ex) {
                WriteEvtLog("SUN_GetCreditFollowSnapshotAgentList", ex);
                //throw new Exception(ex.Message);
                _rtn.wSuccess = false;
                _rtn.wMessage = "Exception " + ex.Message;
            }
            return _rtn;

        }

        //14.3   信貸跟進監控  SUN_GetCreditControlFollowReportByAgentCodeIn -- 戶口跟進報告
        [HttpPost]
        public GetCreditControlFollowReportByAgentCodeInRp GetCreditControlFollowReportByAgentCodeIn(GetCreditControlFollowReportByAgentCodeInRt _rt) {
            GetCreditControlFollowReportByAgentCodeInRp _rtn = new GetCreditControlFollowReportByAgentCodeInRp();
            bool _isValid = true;
            try {
                //checking parameters
                if (_rt != null) {



                    if (_isValid) {

                        try {
                            _rtn.result = _dc_api_sun_sunerp.SUN_GetCreditControlFollowReportByAgentCodeIn(_rt.AgentCodeIn, _rt.RecDate).ToList();
                            _rtn.wCode = 1;
                            _rtn.wSuccess = true;
                            _rtn.wMessage = "Success";

                        } catch (Exception _ex) {
                            WriteEvtLog("SUN_GetCreditControlFollowReportByAgentCodeIn", _ex);
                            //throw new Exception(_ex.Message);
                            _rtn.wSuccess = false;
                            _rtn.wMessage = "Exception " + _ex.Message;
                        }
                    }
                }
            } catch (Exception ex) {
                WriteEvtLog("SUN_GetCreditControlFollowReportByAgentCodeIn", ex);
                //throw new Exception(ex.Message);
                _rtn.wSuccess = false;
                _rtn.wMessage = "Exception " + ex.Message;
            }
            return _rtn;

        }

        //14.4   信貸跟進監控  SUN_GetCreditControlDashboard -- 信貸系統Dashboard
        [HttpPost]
        public GetCreditControlDashboardRp GetCreditControlDashboard() {
            GetCreditControlDashboardRp _rtn = new GetCreditControlDashboardRp();
            bool _isValid = true;
            try {
                if (_isValid) {

                    try {
                        _rtn.result = _dc_api_sun_sunerp.SUN_GetCreditControlDashboard().ToList();
                        _rtn.wCode = 1;
                        _rtn.wSuccess = true;
                        _rtn.wMessage = "Success";

                    } catch (Exception _ex) {
                        WriteEvtLog("SUN_GetCreditControlDashboard", _ex);
                        //throw new Exception(_ex.Message);
                        _rtn.wSuccess = false;
                        _rtn.wMessage = "Exception " + _ex.Message;
                    }
                }

            } catch (Exception ex) {
                WriteEvtLog("SUN_GetCreditControlDashboard", ex);
                //throw new Exception(ex.Message);
                _rtn.wSuccess = false;
                _rtn.wMessage = "Exception " + ex.Message;
            }
            return _rtn;

        }




        //----------------------------------------------------------------------------------------------------------------------------------------


        #region No Doc API
        // 1.17 Get Share Dashboard Top10 Rolling (戶口簡報-十大股東組轉碼)
        [HttpPost]
        public ShareRollingRankLst GetShareRollingRank(string pData) {
            ShareRollingRankLst _rtn = new ShareRollingRankLst();
            List<ShareRollingRank> _list = new List<ShareRollingRank>();
            bool _isValid = true;
            try {

                SUN_ShareRollingRankRt _rp = JsonConvert.DeserializeObject<SUN_ShareRollingRankRt>(pData);




                string pOutYearMth = "";
                string pMsg = "";
                if (!CheckActiveYearMth(_rp.period, ref pOutYearMth, ref pMsg)) {
                    _rtn.wSuccess = true;
                    _rtn.wMsg += pMsg;
                    _rp.period = pOutYearMth;
                    return _rtn;
                }





                //checking parameters
                if (_rp != null) {
                    if (String.IsNullOrEmpty(_rp.agent_codein)) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: agent_codein; ";
                        _isValid = false;
                    }
                    if (String.IsNullOrEmpty(_rp.period)) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: period; ";
                        _isValid = false;
                    }
                }
                if (_isValid) {
                    List<SUN_GetShareRollingRankResult> _resultLst = _dc_api.SUN_GetShareRollingRank(_rp.agent_codein, _rp.period, _rp.recordNo).ToList();
                    if (_resultLst == null || _resultLst.Count() == 0) {
                        _rtn.wSuccess = true;
                        _rtn.wMsg += "Record Not Found";
                        return _rtn;
                    }
                    foreach (SUN_GetShareRollingRankResult _m in _resultLst) {
                        _list.Add(new ShareRollingRank() {
                            rank = _m.wRank ?? 0,
                            share_group_TT = _m.wShareGrp_TT,
                            share_group = _m.wShareGrpName,
                            share_name = _m.wShareCName,
                            rolling = _m.wRoll ?? 0
                        });
                    }

                    _rtn.data = _list;
                    _rtn.wSuccess = true;
                    _rtn.wMsg = "";
                }
            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }

            return _rtn;
        }

        // 1.18 Get Agent Dashboard Top5 Rolling (戶口簡報-五大下線轉碼)
        [HttpPost]
        public AgentRollingRankLst GetAgentRollingRank(string pData) {
            AgentRollingRankLst _rtn = new AgentRollingRankLst();
            List<AgentRollingRank> _list = new List<AgentRollingRank>();
            bool _isValid = true;
            try {

                SUN_AgentRollingRankRt _rp = JsonConvert.DeserializeObject<SUN_AgentRollingRankRt>(pData);
                //checking parameters
                if (_rp != null) {
                    if (String.IsNullOrEmpty(_rp.agent_codein)) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: agent_codein; ";
                        _isValid = false;
                    }
                    if (String.IsNullOrEmpty(_rp.period)) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: period; ";
                        _isValid = false;
                    }
                }


                string pOutYearMth = "";
                string pMsg = "";
                if (!CheckActiveYearMth(_rp.period, ref pOutYearMth, ref pMsg)) {
                    _rtn.wSuccess = true;
                    _rtn.wMsg += pMsg;
                    _rp.period = pOutYearMth;
                    return _rtn;
                }




                if (_isValid) {
                    List<SUN_GetAgentRollingRankResult> _resultLst = _dc_api.SUN_GetAgentRollingRank(_rp.agent_codein, _rp.period, _rp.recordNo).ToList();
                    if (_resultLst == null || _resultLst.Count() == 0) {
                        _rtn.wSuccess = true;
                        _rtn.wMsg += "Record Not Found";
                        return _rtn;
                    }
                    foreach (SUN_GetAgentRollingRankResult _m in _resultLst) {
                        _list.Add(new AgentRollingRank() {
                            rank = _m.wRank ?? 0,
                            agent_code = _m.wAgentCode,
                            agent_codein = _m.wAgentCodeIn,
                            agent_name = _m.wAgentCName,
                            rolling = _m.wRoll ?? 0
                        });
                    }

                    _rtn.data = _list;
                    _rtn.wSuccess = true;
                    _rtn.wMsg = "";
                }
            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }

            return _rtn;
        }

        // 1.19 Get Agent Dashboard Top5 Active (戶口簡報-五大最活躍戶口)
        [HttpPost]
        public AgentCheckInRankLst GetAgentActiveRank(string pData) {
            AgentCheckInRankLst _rtn = new AgentCheckInRankLst();
            List<AgentCheckInRank> _list = new List<AgentCheckInRank>();
            bool _isValid = true;
            try {

                SUN_AgentActiveRankRt _rp = JsonConvert.DeserializeObject<SUN_AgentActiveRankRt>(pData);

                //checking parameters
                if (_rp != null) {
                    if (String.IsNullOrEmpty(_rp.agent_codein)) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: agent_codein; ";
                        _isValid = false;
                    }
                    if (String.IsNullOrEmpty(_rp.period)) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: period; ";
                        _isValid = false;
                    }
                }


                string pOutYearMth = "";
                string pMsg = "";
                if (!CheckActiveYearMth(_rp.period, ref pOutYearMth, ref pMsg)) {
                    _rtn.wSuccess = true;
                    _rtn.wMsg += pMsg;
                    _rp.period = pOutYearMth;
                    return _rtn;
                }



                if (_isValid) {
                    List<SUN_GetAgentActiveRankResult> _resultLst = _dc_api.SUN_GetAgentActiveRank(_rp.agent_codein, _rp.period, _rp.recordNo).ToList();
                    if (_resultLst == null || _resultLst.Count() == 0) {
                        _rtn.wSuccess = true;
                        _rtn.wMsg += "Record Not Found";
                        return _rtn;
                    }
                    foreach (SUN_GetAgentActiveRankResult _m in _resultLst) {
                        _list.Add(new AgentCheckInRank() {
                            rank = _m.wRank ?? 0,
                            agent_code = _m.wAgentCode,
                            agent_codein = _m.wAgentCodeIn,
                            agent_name = _m.wAgentCName,
                            checkin_count = _m.wCheckInCnt ?? 0
                        });
                    }

                    _rtn.data = _list;
                    _rtn.wSuccess = true;
                    _rtn.wMsg = "";
                }
            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }

            return _rtn;
        }

        // 1.20 Get Agent Dashboard Top5 Win / Loss (戶口簡報-五大下線贏/輸)
        [HttpPost]
        public AgentWinlossRankLst GetAgentWinlossRank(string pData) {
            AgentWinlossRankLst _rtn = new AgentWinlossRankLst();
            List<AgentWinlossRank> _list = new List<AgentWinlossRank>();
            bool _isValid = true;
            try {

                SUN_AgentWinLossRankRt _rp = JsonConvert.DeserializeObject<SUN_AgentWinLossRankRt>(pData);
                //checking parameters
                if (_rp != null) {
                    if (String.IsNullOrEmpty(_rp.agent_codein)) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: agent_codein; ";
                        _isValid = false;
                    }
                    if (String.IsNullOrEmpty(_rp.period)) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: period; ";
                        _isValid = false;
                    }
                }


                string pOutYearMth = "";
                string pMsg = "";
                if (!CheckActiveYearMth(_rp.period, ref pOutYearMth, ref pMsg)) {
                    _rtn.wSuccess = true;
                    _rtn.wMsg += pMsg;
                    _rp.period = pOutYearMth;
                    return _rtn;
                }




                if (_isValid) {
                    List<SUN_GetAgentWinLossRankResult> _resultLst = _dc_api_sunerp.SUN_GetAgentWinLossRank(_rp.agent_codein, _rp.period, _rp.show_type, _rp.recordNo).ToList();
                    if (_resultLst == null || _resultLst.Count() == 0) {
                        _rtn.wSuccess = true;
                        _rtn.wMsg += "Record Not Found";
                        return _rtn;
                    }
                    foreach (SUN_GetAgentWinLossRankResult _m in _resultLst) {
                        _list.Add(new AgentWinlossRank() {
                            rank = _m.wRank ?? 0,
                            agent_code = _m.wAgentCode,
                            agent_codein = _m.wAgentCodeIn,
                            agent_name = _m.wAgentCName,
                            win_loss = _m.wWinLoss ?? 0
                        });
                    }

                    _rtn.data = _list;
                    _rtn.wSuccess = true;
                    _rtn.wMsg = "";
                }
            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }

            return _rtn;
        }

        // 1.21 Get Agent Dashboard Top5 Marker (戶口簡報-五大下線貸款)
        [HttpPost]
        public AgentIOURankLst GetAgentMarkerRank(string pData) {
            AgentIOURankLst _rtn = new AgentIOURankLst();
            List<AgentIOURank> _list = new List<AgentIOURank>();
            bool _isValid = true;
            try {

                SUN_AgentMarkerRankRt _rp = JsonConvert.DeserializeObject<SUN_AgentMarkerRankRt>(pData);

                //checking parameters
                if (_rp != null) {
                    if (String.IsNullOrEmpty(_rp.agent_codein)) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: agent_codein; ";
                        _isValid = false;
                    }
                    if (String.IsNullOrEmpty(_rp.period)) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: period; ";
                        _isValid = false;
                    }
                }


                if (_isValid) {
                    List<SUN_GetAgentMarkerRankResult> _resultLst = _dc_api.SUN_GetAgentMarkerRank(_rp.agent_codein, _rp.period, _rp.recordNo).ToList();
                    if (_resultLst == null || _resultLst.Count() == 0) {
                        _rtn.wSuccess = true;
                        _rtn.wMsg += "Record Not Found";
                        return _rtn;
                    }
                    foreach (SUN_GetAgentMarkerRankResult _m in _resultLst) {
                        _list.Add(new AgentIOURank() {
                            rank = _m.wRank ?? 0,
                            agent_code = _m.wAgentCode,
                            agent_codein = _m.wAgentCodeIn,
                            agent_name = _m.wAgentCName,
                            marker = _m.wIOU ?? 0
                        });
                    }

                    _rtn.data = _list;
                    _rtn.wSuccess = true;
                    _rtn.wMsg = "";
                }

            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }
            return _rtn;
        }

        // 1.26  Get Agent Credit Interest Calc  (貸款批額-計算利息小工具)
        [HttpPost]
        public AgentInterest GetAgentInterestCalc(string pData) {
            AgentInterest _rtn = new AgentInterest();
            bool _isValid = true;
            try {
                SUN_AgentInterestCalcRt _rp = JsonConvert.DeserializeObject<SUN_AgentInterestCalcRt>(pData);
                //checking parameters
                if (_rp != null) {
                    if (String.IsNullOrEmpty(_rp.agent_codein)) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: agent_codein; ";
                        _isValid = false;
                    }
                    if (String.IsNullOrEmpty(_rp.currency_code)) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: currency_code; ";
                        _isValid = false;
                    }
                    if (_rp.credit_date == DateTime.MinValue || _rp.return_date == DateTime.MinValue) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: credit_date & return_date must have values; ";
                        _isValid = false;
                    }
                }
                if (_isValid) {
                    SUN_GetAgentInterestCalcResult _result = _dc_api.SUN_GetAgentInterestCalc(_rp.agent_codein, _rp.credit_date, _rp.return_date, _rp.currency_code, _rp.credit_amount).FirstOrDefault();

                    _rtn.interest = _result.wInterest ?? 0;
                    _rtn.wSuccess = true;
                    _rtn.wMsg = "";
                }

            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }

            return _rtn;
        }

        // 1.50  Get Check AgentCode is Store Card
        [HttpPost]
        public SUN_GetAgent_ExistRp GetAgentStore(string pData) {
            SUN_GetAgent_ExistRp _rtn = new SUN_GetAgent_ExistRp() { IsAgentExist = "N", IsStoreCard = "N" };
            bool _isValid = true;
            try {
                SUN_GetAgent_ExistRt _rt = JsonConvert.DeserializeObject<SUN_GetAgent_ExistRt>(pData);
                //checking parameters
                if (_rt != null) {
                    if (String.IsNullOrEmpty(_rt.agentcode)) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: agent_code; ";
                        _isValid = false;
                    }
                }
                if (_isValid) {
                    SUN_GetAgent_ExistResult _result = _dc_api.SUN_GetAgent_Exist(_rt.agentcode).FirstOrDefault();

                    _rtn = new SUN_GetAgent_ExistRp() {
                        AgentCodeIn = _result.wAgentCodeIn,
                        IsAgentExist = string.IsNullOrEmpty(_result.wAgentCodeIn) ? "N" : "Y",
                        IsStoreCard = (_result.wType == "STORE") ? "Y" : "N"
                    };
                    _rtn.wSuccess = true;
                    _rtn.wMsg = "";
                }

            } catch (Exception ex) {
                _rtn.wSuccess = false;
                _rtn.ThrowException(ex);

            }

            return _rtn;
        }



        //10.1  MD Win Loss      MD  殺數報表
        #region 10.1  MD Win Loss      MD  殺數報表
        [HttpPost]
        public AgentWinLossLst GetAgentMDWinLoss(string pData) {
            AgentWinLossLst _rtn = new AgentWinLossLst();
            List<DataSet_Info> _DataSet_Info = new List<DataSet_Info>();
            List<DataSet_Credit> _DataSet_Credit = new List<DataSet_Credit>();
            List<DataSet_WinLossDtl> _DataSet_WinLossDtl = new List<DataSet_WinLossDtl>();
            string _agentCode = "";
            bool _isValid = true;
            try {
                SUN_GetAgentMDWinLossRt _rt = JsonConvert.DeserializeObject<SUN_GetAgentMDWinLossRt>(pData);
                //Checking parameters
                if (_rt != null) {
                    if (String.IsNullOrEmpty(_rt.agent_codein)) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: agent_codein; ";
                        _isValid = false;
                    }
                    if (String.IsNullOrEmpty(_rt.showsublevel)) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: showsublevel; ";
                        _isValid = false;
                    }
                    if (!string.IsNullOrEmpty(_rt.agent_codein)) {
                        List<GetAgentByCodeInResult> _agentInfo = _dc_api.GetAgentByCodeIn(_rt.agent_codein).ToList();
                        if (_agentInfo.Count == 0) {
                            _rtn.wSuccess = false;
                            _rtn.wMsg += "Agent Not Found;";
                            _isValid = false;
                        } else {
                            _agentCode = _agentInfo.FirstOrDefault().wAgentCode;
                        }
                    }
                }
                if (_isValid) {

                    List<GetRptMDWinLossInfoResult> _infoLst = _dc_api.GetRptMDWinLossInfo(_rt.agent_codein, _rt.showsublevel).ToList();
                    if (_infoLst != null) {
                        foreach (GetRptMDWinLossInfoResult _m in _infoLst) {
                            byte[] wBossPhoto = null;
                            if (!string.IsNullOrEmpty(_m.wMDBossCodeIn)) {
                                wBossPhoto = GetPhoto(Convert.ToInt64(_m.wMDBossCodeIn), FileCategory.AGENT.ToString(), FileType.PHOTO.ToString(), 20, 1);
                            }
                            _DataSet_Info.Add(new DataSet_Info() {
                                wAgentCode = _agentCode,
                                wAgentCode_Old = _m.wAgentCode_Old,
                                wCName = _m.wCName,
                                wProvince = _m.wProvince,
                                wAgentType = _m.wAgentType,
                                wTeamFollow = _m.wTeamFollow,
                                wCreateDate = _m.wCreateDate,
                                wBAmount = _m.wBAmount ?? 0,
                                wCredit_SUM = _m.wCredit_SUM ?? 0,
                                wCapitalAmt = _m.wCapitalAmt ?? 0,
                                wMthInterestAmt = _m.wMthInterestAmt ?? 0,
                                wFreezeAmt = _m.wFreezeAmt ?? 0,
                                wIOUPenalty = _m.wIOUPenalty ?? 0,
                                wOutstanding_SUM = _m.wOutstanding_SUM ?? 0,
                                wOutstanding_M = _m.wOutstanding_M ?? 0,
                                wOutstanding_F = _m.wOutstanding_F ?? 0,
                                wOutstanding_Y = _m.wOutstanding_Y ?? 0,
                                wBackDate = _m.wBackDate,
                                wSolution = _m.wSolution,
                                wOutstanding_SUM_N = _m.wOutstanding_SUM_N ?? 0,
                                wOutstanding_M_N = _m.wOutstanding_M_N ?? 0,
                                wOutstanding_F_N = _m.wOutstanding_F_N ?? 0,
                                wOutstanding_Y_N = _m.wOutstanding_Y_N ?? 0,
                                wBirthDate = _m.wBirthDate,
                                wPlaceOfIssue = _m.wPlaceOfIssue,
                                wULOutstanding_SUM = _m.wULOutstanding_SUM ?? 0,
                                wULOutstanding_M = _m.wULOutstanding_M ?? 0,
                                wULOutstanding_F = _m.wULOutstanding_F ?? 0,
                                wULOutstanding_Y = _m.wULOutstanding_Y ?? 0,
                                wULOutstanding_SUM_N = _m.wULOutstanding_SUM_N ?? 0,
                                wULOutstanding_M_N = _m.wULOutstanding_M_N ?? 0,
                                wULOutstanding_F_N = _m.wULOutstanding_F_N ?? 0,
                                wULOutstanding_Y_N = _m.wULOutstanding_Y_N ?? 0,
                                wHiddenBoss = _m.wMDBossName,
                                wHiddenBossPhoto = wBossPhoto
                            });
                        }
                    }

                    List<GetAgentCredit_AgentCodeInResult> _creditLst = _dc_api.GetAgentCredit_AgentCodeIn(_rt.agent_codein, "", "MD").ToList();
                    if (_creditLst != null) {
                        foreach (GetAgentCredit_AgentCodeInResult _m in _creditLst) {
                            _DataSet_Credit.Add(new DataSet_Credit() {
                                wCurrCode = _m.wCurrCode,
                                wCreditAmt = _m.wCreditAmt,
                                wCreditCapitalAmt = _m.wCreditCapitalAmt,
                                wCapitalAmt = _m.wCapitalAmt,
                                wForeignCapitalAmt = _m.wForeignCapitalAmt,
                                wMthInterestAmt = _m.wMthInterestAmt,
                                wMasterCasinoCreditAmt = _m.wMasterCasinoCreditAmt,
                                wCashLoanAmt = _m.wCashLoanAmt,
                                wUpdDt = _m.wUpdDt
                            });
                        }
                    }

                    List<SUN_GetAgentMDWinLossMthDtlResult> _winlossdtlLst = _dc_api.SUN_GetAgentMDWinLossMthDtl(_rt.agent_codein, _rt.showsublevel).ToList();
                    if (_winlossdtlLst != null) {
                        foreach (SUN_GetAgentMDWinLossMthDtlResult _m in _winlossdtlLst) {
                            _DataSet_WinLossDtl.Add(new DataSet_WinLossDtl() {
                                wType = _m.wShowType,
                                wPeriod = _m.wYearMth,
                                wRolling = _m.wRolling ?? 0,
                                wWinloss = _m.wWinloss ?? 0,
                                wExpireDue = _m.wExpireDue ?? 0,
                                wPlaceCnt = _m.wPlaceCnt ?? 0,
                                wMaxCustCapital = _m.wMaxCustCapital ?? 0,
                                wReturnM = _m.wReturnM ?? 0
                            });
                        }
                    }
                    _rtn.DataSet_Info = _DataSet_Info;
                    _rtn.DataSet_Credit = _DataSet_Credit;
                    _rtn.DataSet_WinLossDtl = _DataSet_WinLossDtl;
                    _rtn.wSuccess = true;
                    _rtn.wMsg = "";
                }

            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }
            return _rtn;
        }

        private byte[] GetPhoto(long pRefID, string pCatgory, string pType, int? pPageSize, int? pPageNum) {
            List<byte[]> wByteFileLst;
            byte[] wBytePhoto;
            string __errMsg = String.Empty;
            List<GetDocumentByCategoryTypeResult> LstDCTR = _dc_CRM.GetDocumentByCategoryType(pRefID, pCatgory, pType, pPageSize, pPageNum).ToList();

            wByteFileLst = new System.Collections.Generic.List<byte[]>();
            if (LstDCTR.Count() > 0) {
                foreach (GetDocumentByCategoryTypeResult wResult in LstDCTR) {
                    Binary bin = wResult.wFileData;
                    wByteFileLst.Add(bin.ToArray());
                }

                wBytePhoto = wByteFileLst[0];

                return wBytePhoto;
            }

            return null;
        }
        #endregion

        //10.2  MD Win Loss V2     MD  殺數報表 V2
        #region 10.2  MD Win Loss V2     MD  殺數報表 V2
        public List<GetRptMDWinLossInfoV2Result> GetRptMDWinLossInfoV2(SUN_GetAgentMDWinLossRt _rt) {
            List<GetRptMDWinLossInfoV2Result> result = null;
            using (SUNDataContext dc = new SUNDataContext(__cs_api)) {
                result = dc.GetRptMDWinLossInfoV2(_rt.agent_codein, _rt.showsublevel).ToList();
            }
            return result;
        }

        public List<GetAgentRelationResult> GetAgentRelation(SUN_GetAgentMDWinLossRt _rt) {
            List<GetAgentRelationResult> result = null;
            using (SUNDataContext dc = new SUNDataContext(__cs_api)) {
                result = dc.GetAgentRelation(_rt.agent_codein, 'N').ToList();
            }
            return result;
        }

        public List<GetAgentCredit_AgentCodeIn_V2Result> GetAgentCredit_AgentCodeIn_V2(SUN_GetAgentMDWinLossRt _rt) {
            List<GetAgentCredit_AgentCodeIn_V2Result> result = null;
            using (SUNDataContext dc = new SUNDataContext(__cs_api)) {
                result = dc.GetAgentCredit_AgentCodeIn_V2(_rt.agent_codein, "", "MD").ToList();
            }
            return result;
        }

        public List<SUN_GetAgentMDWinLossMthDtlResult> SUN_GetAgentMDWinLossMthDtl(SUN_GetAgentMDWinLossRt _rt) {
            List<SUN_GetAgentMDWinLossMthDtlResult> result = null;
            using (SUNDataContext dc = new SUNDataContext(__cs_rpt)) {
                dc.CommandTimeout = 300;
                result = dc.SUN_GetAgentMDWinLossMthDtl(_rt.agent_codein, _rt.showsublevel).ToList();
            }
            return result;
        }

        public List<GetAgentContactDtlResult> GetAgentContactDtl(SUN_GetAgentMDWinLossRt _rt) {
            List<GetAgentContactDtlResult> result = null;
            using (SUNDataContext dc = new SUNDataContext(__cs_api)) {
                result = dc.GetAgentContactDtl(_rt.agent_codein, 5, "zh-tw").ToList();
            }
            return result;
        }

        public List<GetRptMDLastCheckInResult> GetRptMDLastCheckIn(SUN_GetAgentMDWinLossRt _rt) {
            List<GetRptMDLastCheckInResult> result = null;
            using (SUNDataContext dc = new SUNDataContext(__cs_api)) {
                result = dc.GetRptMDLastCheckIn(_rt.agent_codein).ToList();
            }
            return result;
        }

        public List<GetRptMDWinLossRateResult> GetRptMDWinLossRate(SUN_GetAgentMDWinLossRt _rt) {
            List<GetRptMDWinLossRateResult> result = null;
            using (SUNDataContext dc = new SUNDataContext(__cs_api)) {
                result = dc.GetRptMDWinLossRate(_rt.agent_codein).ToList();
            }
            return result;
        }

        public List<GetRptMDLastCheckInRemarkResult> GetRptMDLastCheckInRemark(SUN_GetAgentMDWinLossRt _rt) {
            List<GetRptMDLastCheckInRemarkResult> result = null;
            using (SUNDataContext dc = new SUNDataContext(__cs_api)) {
                result = dc.GetRptMDLastCheckInRemark(_rt.agent_codein).ToList();
            }
            return result;
        }

        public List<SUNCRM_GetAgentLastEntryGiftResult> SUNCRM_GetAgentLastEntryGift(SUN_GetAgentMDWinLossRt _rt) {
            List<SUNCRM_GetAgentLastEntryGiftResult> result = null;
            using (SUNDataContext dc = new SUNDataContext(__cs_api)) {
                result = dc.SUNCRM_GetAgentLastEntryGift(_rt.agent_codein).ToList();
            }
            return result;
        }

        [HttpPost]
        public AgentWinLossLstV2 GetAgentMDWinLossV2(string pData) {
            AgentWinLossLstV2 _rtn = new AgentWinLossLstV2();
            List<DataSet_InfoV2> _DataSet_InfoV2 = new List<DataSet_InfoV2>();
            List<DataSet_CreditV2> _DataSet_CreditV2 = new List<DataSet_CreditV2>();
            List<DataSet_WinLossDtl> _DataSet_WinLossDtl = new List<DataSet_WinLossDtl>();
            List<DataSet_CreditPreset> _DataSet_CreditPreset = new List<DataSet_CreditPreset>();
            List<DataSet_MDLabel> _DataSet_MDLabel = new List<DataSet_MDLabel>();
            List<DataSet_RelationAccount> _DataSet_RelationAccount = new List<DataSet_RelationAccount>();
            List<DataSet_ContactCount> _DataSet_ContactCount = new List<DataSet_ContactCount>();
            List<DataSet_ContactDtl> _DataSet_ContactDtl = new List<DataSet_ContactDtl>();
            List<LASTCHECKIN_DATA> _LASTCHECKIN_DATA = new List<LASTCHECKIN_DATA>();
            List<LASTCHECKIN_COMPDATA> _LASTCHECKIN_COMPDATA = new List<LASTCHECKIN_COMPDATA>();

            string _agentCode = "";
            bool _isValid = true;
            try {
                SUN_GetAgentMDWinLossRt _rt = JsonConvert.DeserializeObject<SUN_GetAgentMDWinLossRt>(pData);
                //Checking parameters
                if (_rt != null) {
                    if (String.IsNullOrEmpty(_rt.agent_codein)) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: agent_codein; ";
                        _isValid = false;
                    }
                    if (String.IsNullOrEmpty(_rt.showsublevel)) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: showsublevel; ";
                        _isValid = false;
                    }
                    if (!string.IsNullOrEmpty(_rt.agent_codein)) {
                        List<GetAgentByCodeInResult> _agentInfo = _dc_api.GetAgentByCodeIn(_rt.agent_codein).ToList();
                        if (_agentInfo.Count == 0) {
                            _rtn.wSuccess = false;
                            _rtn.wMsg += "Agent Not Found;";
                            _isValid = false;
                        } else {
                            _agentCode = _agentInfo.FirstOrDefault().wAgentCode;
                        }
                    }
                }
                if (_isValid) {
                    var Task1 = new Task<List<GetRptMDWinLossInfoV2Result>>(() => GetRptMDWinLossInfoV2(_rt).ToList());
                    var Task2 = new Task<List<GetAgentRelationResult>>(() => GetAgentRelation(_rt).ToList());
                    var Task3 = new Task<List<GetAgentCredit_AgentCodeIn_V2Result>>(() => GetAgentCredit_AgentCodeIn_V2(_rt).ToList());
                    var Task4 = new Task<List<SUN_GetAgentMDWinLossMthDtlResult>>(() => SUN_GetAgentMDWinLossMthDtl(_rt).ToList());
                    var Task5 = new Task<List<GetAgentContactDtlResult>>(() => GetAgentContactDtl(_rt).ToList());
                    var Task6 = new Task<List<GetRptMDLastCheckInResult>>(() => GetRptMDLastCheckIn(_rt).ToList());
                    var Task7 = new Task<List<GetRptMDWinLossRateResult>>(() => GetRptMDWinLossRate(_rt).ToList());
                    var Task8 = new Task<List<GetRptMDLastCheckInRemarkResult>>(() => GetRptMDLastCheckInRemark(_rt).ToList());
                    var Task9 = new Task<List<SUNCRM_GetAgentLastEntryGiftResult>>(() => SUNCRM_GetAgentLastEntryGift(_rt).ToList());

                    Task1.Start();
                    Task2.Start();
                    Task3.Start();
                    Task4.Start();
                    Task5.Start();
                    Task6.Start();
                    Task7.Start();
                    Task8.Start();
                    Task9.Start();

                    Task.WaitAll(Task1, Task2, Task3, Task4, Task5, Task6, Task7, Task8, Task9);

                    List<GetRptMDWinLossInfoV2Result> _infoLst = Task1.Result;
                    List<GetAgentRelationResult> _relationLst = Task2.Result;
                    List<GetAgentCredit_AgentCodeIn_V2Result> _creditLst = Task3.Result;
                    List<SUN_GetAgentMDWinLossMthDtlResult> _winlossdtlLst = Task4.Result;
                    List<GetAgentContactDtlResult> _agentContactDtlLst = Task5.Result;
                    List<GetRptMDLastCheckInResult> _rptMDLastCheckInLst = Task6.Result;
                    List<GetRptMDWinLossRateResult> _rptMDWinLossRateLst = Task7.Result;
                    List<GetRptMDLastCheckInRemarkResult> _rptMDLastCheckInRemarkLst = Task8.Result;
                    List<SUNCRM_GetAgentLastEntryGiftResult> _agentLastEntryGiftLst = Task9.Result;

                    if (_infoLst != null) {
                        foreach (GetRptMDWinLossInfoV2Result _m in _infoLst) {
                            byte[] wBossPhoto = null;
                            byte[] wAgentPhoto = null;
                            if (!string.IsNullOrEmpty(_m.wMDBossCodeIn)) {
                                wBossPhoto = GetPhoto(Convert.ToInt64(_m.wMDBossCodeIn), FileCategory.AGENT.ToString(), FileType.PHOTO.ToString(), 20, 1);
                            }

                            wAgentPhoto = GetPhoto(Convert.ToInt64(_m.wAgentCodeIn), FileCategory.AGENT.ToString(), FileType.PHOTO.ToString(), 20, 1);

                            _DataSet_InfoV2.Add(new DataSet_InfoV2() {
                                wAgentCode = _agentCode,
                                wAgentCode_Old = _m.wAgentCode_Old,
                                wCName = _m.wCName,
                                wNickName = _m.wNickName,
                                wProvince = _m.wProvince,
                                wAgentType = AgentGamblersOptLst.Options.Where(k => k.Key == _m.wAgentType).Select(k => k.Title).FirstOrDefault() ?? "",
                                wAgentIdentity = AgentIdentityDtlLst.Options.Where(w => w.Key == _m.wAgentIdentity).Select(s => s.Title).FirstOrDefault() ?? "",
                                wTeamFollow = _m.wTeamFollow,
                                wCreateDate = _m.wCreateDate,
                                wBAmount = _m.wBAmount ?? 0,
                                wCredit_SUM = _m.wCredit_SUM ?? 0,
                                wCapitalAmt = _m.wCapitalAmt ?? 0,
                                wMthInterestAmt = _m.wMthInterestAmt ?? 0,
                                wFreezeAmt = _m.wFreezeAmt ?? 0,
                                wIOUPenalty = _m.wIOUPenalty ?? 0,
                                wOutstanding_SUM = _m.wOutstanding_SUM ?? 0,
                                wOutstanding_M = _m.wOutstanding_M ?? 0,
                                wOutstanding_F = _m.wOutstanding_F ?? 0,
                                wOutstanding_Y = _m.wOutstanding_Y ?? 0,
                                wBackDate = _m.wBackDate,
                                wSolution = _m.wSolution,
                                wOutstanding_SUM_OD = _m.wOutstanding_SUM_OD ?? 0,
                                wOutstanding_M_OD = _m.wOutstanding_M_OD ?? 0,
                                wOutstanding_F_OD = _m.wOutstanding_F_OD ?? 0,
                                wOutstanding_Y_OD = _m.wOutstanding_Y_OD ?? 0,
                                wBirthDate = _m.wBirthDate,
                                wPlaceOfIssue = _m.wPlaceOfIssue,
                                wULOutstanding_SUM = _m.wULOutstanding_SUM ?? 0,
                                wULOutstanding_M = _m.wULOutstanding_M ?? 0,
                                wULOutstanding_F = _m.wULOutstanding_F ?? 0,
                                wULOutstanding_Y = _m.wULOutstanding_Y ?? 0,
                                wULOutstanding_SUM_OD = _m.wULOutstanding_SUM_OD ?? 0,
                                wULOutstanding_M_OD = _m.wULOutstanding_M_OD ?? 0,
                                wULOutstanding_F_OD = _m.wULOutstanding_F_OD ?? 0,
                                wULOutstanding_Y_OD = _m.wULOutstanding_Y_OD ?? 0,
                                wUplvlAgentCode_Display = _m.wUplvlAgentCode_Display,
                                wUplvlAgentCName = _m.wUplvlAgentCName,
                                wUplvlAgentLevel = _m.wUplvlAgentLevel ?? 0,
                                wAgentPhoto = wAgentPhoto,
                                wHiddenBoss = _m.wMDBossName,
                                wHiddenNickName = _m.wMDBossNickName,
                                wHiddenBossPhoto = wBossPhoto,
                                wMDBossBirthDate = _m.wMDBossBirthDate,
                                wMDBossAge = _m.wMDBossAge,
                                wUplvlAgentIdentity = AgentIdentityDtlLst.Options.Where(w => w.Key == _m.wUplvlAgentIdentity).Select(s => s.Title).FirstOrDefault() ?? "",
                                wUplvlAgentNickName = _m.wUplvlAgentNickName,
                                wUplvlMDBossCName = _m.wUplvlMDBossCName,
                                wUplvlMDBossNickName = _m.wUplvlMDBossNickName,
                                wIOUContractNo = _m.wIOUContractNo
                            });
                        }
                    }

                    //_DataSet_RelatedAccount

                    if (_relationLst != null) {
                        foreach (GetAgentRelationResult _m in _relationLst) {
                            _DataSet_RelationAccount.Add(new DataSet_RelationAccount {
                                wCName = _m.wCName,
                                wNickName = _m.wNickName,
                                wRelation = _m.wRelation,
                                wAgentCode_Display = _m.wAgentCode_Display,
                                wMDBossCName = _m.wMDBossCName,
                                wMDBossNickName = _m.wNickName

                            });
                        }
                    }


                    if (_creditLst != null) {
                        foreach (GetAgentCredit_AgentCodeIn_V2Result _m in _creditLst) {
                            _DataSet_CreditV2.Add(new DataSet_CreditV2() {
                                wCurrCode = _m.wCurrCode,
                                wURemark = Share.Global.OptionLst.CreditTranPresetURemarkOpt.Options.Where(k => k.Key == _m.wURemark).Select(k => k.Title).FirstOrDefault() ?? "",
                                wCreditAmt = _m.wCreditAmt,
                                wCreditCapitalAmt = _m.wCreditCapitalAmt,
                                wCapitalAmt = _m.wCapitalAmt,
                                wForeignCapitalAmt = _m.wForeignCapitalAmt,
                                wMthInterestAmt = _m.wMthInterestAmt,
                                wMasterCasinoCreditAmt = _m.wMasterCasinoCreditAmt,
                                wCashLoanAmt = _m.wCashLoanAmt,
                                wUpdDt = _m.wUpdDt
                            });
                        }
                    }

                    if (_winlossdtlLst != null) {
                        foreach (SUN_GetAgentMDWinLossMthDtlResult _m in _winlossdtlLst) {
                            _DataSet_WinLossDtl.Add(new DataSet_WinLossDtl() {
                                wType = _m.wShowType,
                                wPeriod = _m.wYearMth,
                                wRolling = _m.wRolling ?? 0,
                                wWinloss = _m.wWinloss ?? 0,
                                wExpireDue = _m.wExpireDue ?? 0,
                                wPlaceCnt = _m.wPlaceCnt ?? 0,
                                wMaxCustCapital = _m.wMaxCustCapital ?? 0,
                                wReturnM = _m.wReturnM ?? 0
                            });
                        }
                    }

                    List<GetAgentCreditPreset_AgentCodeInResult> _creditPresetLst = _dc_api.GetAgentCreditPreset_AgentCodeIn(_rt.agent_codein).ToList();
                    if (_creditPresetLst != null) {
                        int _rowNum = 1;
                        foreach (GetAgentCreditPreset_AgentCodeInResult _m in _creditPresetLst) {
                            _DataSet_CreditPreset.Add(new DataSet_CreditPreset() {
                                wRowNum = _rowNum,
                                wCurrCode = _m.wCurrCode,
                                wCreditStartDate = _m.wCreditStartDate,
                                wCreditEndDate = _m.wCreditEndDate,
                                wCreditCaptialAmt = _m.wCreditCapitalAmt,
                                wRemark = _m.wRemark
                            });

                            _rowNum++;

                        }

                    }

                    List<GetRptMDLabelResult> _mdlabelLst = _dc_api.GetRptMDLabel(_rt.agent_codein).ToList();
                    if (_mdlabelLst != null) {
                        int _rowNum = 1;
                        foreach (GetRptMDLabelResult _m in _mdlabelLst) {
                            _DataSet_MDLabel.Add(new DataSet_MDLabel() {
                                wColorA = _m.wColorA,
                                wColorB = _m.wColorB,
                                wLabel = _m.wLabel,
                                wSeq = _m.wSeq,
                                wTextColor = _m.wTextColor,
                                wTitle = _m.wTitle
                            });

                            _rowNum++;

                        }

                    }

                    List<GetAgentContactCountResult> _agentContactCountLst = _dc_api.GetAgentContactCount(_rt.agent_codein, "zh-tw").ToList();
                    if (_agentContactCountLst != null) {
                        int _rowNum = 1;
                        int _totalContactCount = _agentContactCountLst.Sum(c => c.wConactCount ?? 0);

                        foreach (GetAgentContactCountResult _m in _agentContactCountLst) {
                            _DataSet_ContactCount.Add(new DataSet_ContactCount() {
                                wTitle = _m.wTitle,
                                wConactCount = string.Format("{0}({1:P0})", _m.wConactCount, _totalContactCount == 0 ? 0 : ((decimal)_m.wConactCount / _totalContactCount))
                            });

                            _rowNum++;

                        }

                        //總數約見包括 01(部門約見), 03（華哥約見）, 06(總監約見), 07(高經理約見), 08(經理約見)
                        string[] _meetCodeLst = { "01", "03", "06", "07", "08" };

                        //總數飯局包括 04(華哥飯局), 05（總監飯局）
                        string[] _diningCodeLst = { "04", "05" };

                        //應酬次數包括 02(部門應酬), 09（Cold Call 應酬）, 10(應酬幕老應酬), 11(高經理約見生日應酬), 12(經理約見戶口需求應酬)
                        string[] _entertainCodeLst = { "02", "09", "10", "11", "12" };

                        //接觸次數包括所有

                        _DataSet_ContactCount.Add(new DataSet_ContactCount() {
                            wTitle = Lang.txtTotalMeetCnt,//總數約見
                            wConactCount = _agentContactCountLst.Where(s => _meetCodeLst.Contains(s.wCode)).Sum(c => c.wConactCount ?? 0).ToString()
                        });

                        _DataSet_ContactCount.Add(new DataSet_ContactCount() {
                            wTitle = Lang.txtTotalDiningCnt,//總數飯局
                            wConactCount = _agentContactCountLst.Where(s => _diningCodeLst.Contains(s.wCode)).Sum(c => c.wConactCount ?? 0).ToString()
                        });

                        _DataSet_ContactCount.Add(new DataSet_ContactCount() {
                            wTitle = Lang.txtTotalEntertainCnt,//應酬次數
                            wConactCount = _agentContactCountLst.Where(s => _entertainCodeLst.Contains(s.wCode)).Sum(c => c.wConactCount ?? 0).ToString()
                        });

                        _DataSet_ContactCount.Add(new DataSet_ContactCount() {
                            wTitle = Lang.txtCRMContactCnt,//接觸次數
                            wConactCount = _totalContactCount.ToString()
                        });
                    }


                    if (_agentContactDtlLst != null) {
                        int _rowNum = 1;

                        foreach (GetAgentContactDtlResult _m in _agentContactDtlLst) {
                            _DataSet_ContactDtl.Add(new DataSet_ContactDtl() {
                                wContentDate = _m.wContentDate.ToString(ConstantString.STR_DATE_YEAR_MONTH_DAY),
                                wType = _m.wType,
                                wContactTypeName = _m.wContactTypeName,
                                wFollowCName = _m.wFollowCName,
                                wContent = _m.wContent
                            });

                            _rowNum++;

                        }

                    }


                    if (_rptMDLastCheckInLst != null) {
                        int _rowNum = 1;

                        foreach (GetRptMDLastCheckInResult _m in _rptMDLastCheckInLst) {
                            _LASTCHECKIN_DATA.Add(new LASTCHECKIN_DATA() {
                                LASTECHECKIN_DATE = _m.wLastCheckinDt,
                                LASTCHECKIN_CURRENCY = _m.wCurrCode,
                                LASTCHECKIN_CAPITAL = _m.wRollingKey,
                                LASTCHECKIN_WINLOSS = _m.wWinLoss,
                                LASTCHECKIN_HASCOMP = _m.wHasComp.GetValueOrDefault()
                            });

                            _rowNum++;

                        }

                    }

                    decimal _totalAmount = 0;
                    if (_rptMDLastCheckInLst != null) {
                        int _rowNum = 1;

                        foreach (SUNCRM_GetAgentLastEntryGiftResult _m in _agentLastEntryGiftLst) {
                            /*
                                4- LASTCHECKIN_COMPROWID 
                                4- LASTCHECKIN_COMPCATEGORY [上次入場禮遇類型]
                                4- LASTCHECKIN_COMPSUBCATEGORY [上次入場禮遇子類型]
                                4- LASTCHECKIN_COMPDATETIME [上次入場禮遇日期時間]
                                4- LASTCHECKIN_COMPBY [上次入場禮遇負責人] 
                                4- LASTCHECKIN_COMPCONTENT [上次入場禮遇內容]
                                4- LASTCHECKIN_COMPRECEIVED [上次入場禮遇已接收]
                                4- LASTCHECKIN_COMPSTATUS [上次入場禮遇狀態] 
                            */

                            _LASTCHECKIN_COMPDATA.Add(new LASTCHECKIN_COMPDATA() {
                                LASTCHECKIN_COMPROWID = _m.RowID,
                                LASTCHECKIN_COMPCATEGORY = _m.wTitle,
                                LASTCHECKIN_COMPSUBCATEGORY = _m.wSubTitle,
                                LASTCHECKIN_COMPDATETIME = _m.wUpdDt,
                                LASTCHECKIN_COMPBY = _m.wUpdByName,
                                LASTCHECKIN_COMPCONTENT = _m.wRemark,
                                LASTCHECKIN_COMPRECEIVED = _m.wIsReceived,
                                LASTCHECKIN_COMPSTATUS = _m.wStatus
                            });

                            _totalAmount += _m.wAmount;

                            _rowNum++;

                        }

                    }

                    _rtn.LASTCHECKIN_COMPAMOUNTINHKD = _totalAmount;

                    _rtn.DataSet_InfoV2 = _DataSet_InfoV2;
                    _rtn.DataSet_CreditV2 = _DataSet_CreditV2;
                    _rtn.DataSet_WinLossDtl = _DataSet_WinLossDtl;
                    _rtn.DataSet_CreditPreset = _DataSet_CreditPreset;
                    _rtn.DataSet_MDLabel = _DataSet_MDLabel;
                    _rtn.DataSet_RelatedAccount = _DataSet_RelationAccount;
                    _rtn.DataSet_ContactCount = _DataSet_ContactCount;
                    _rtn.DataSet_ContactDtl = _DataSet_ContactDtl;
                    _rtn.LASTCHECKIN_DATA = _LASTCHECKIN_DATA;
                    _rtn.LASTCHECKIN_COMPDATA = _LASTCHECKIN_COMPDATA;

                    if (_rptMDWinLossRateLst != null && _rptMDWinLossRateLst.Count > 0) {
                        _rtn.LTD_WINLOSSRATE = _rptMDWinLossRateLst[0].wLastMonthWinLossRatio;
                    }

                    if (_rptMDLastCheckInRemarkLst != null && _rptMDLastCheckInRemarkLst.Count > 0) {
                        _rtn.LASTCHECKIN_REMARK = _rptMDLastCheckInRemarkLst[0].wRemark;
                    }

                    _rtn.wSuccess = true;
                    _rtn.wMsg = "";
                }

            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }
            return _rtn;
        }
        #endregion

        //1.40 11.1  MD Agent Data  (MD 客戶數據報表)
        #region 1.40 11.1  MD Agent Data  (MD 客戶數據報表)
        public List<GetAgentSummary_ForAgentDataRptResult> GetAgentDataRpt(string pAgentCodeIn) {
            List<GetAgentSummary_ForAgentDataRptResult> result = null;
            using (SUNDataContext dc = new SUNDataContext(__cs_api)) {
                result = dc.GetAgentSummary_ForAgentDataRpt("", "", "", "", pAgentCodeIn, "").ToList();
            }
            return result;
        }

        public List<GetCreditTran_ForAgentDataRptResult> GetCreditTran_ForAgentDataRpt(string pAgentCodeIn) {
            List<GetCreditTran_ForAgentDataRptResult> result = null;
            using (SUNDataContext dc = new SUNDataContext(__cs_api)) {
                result = dc.GetCreditTran_ForAgentDataRpt(pAgentCodeIn).ToList();
            }
            return result;
        }

        public List<GetAgentYearMonthResult> GetGetAgentYearMonth(string pAgentCodeIn) {
            List<GetAgentYearMonthResult> result = null;
            using (SUNDataContext dc = new SUNDataContext(__cs_api)) {
                result = dc.GetAgentYearMonth(pAgentCodeIn).ToList();
            }
            return result;
        }

        public List<GetRptAgentDataResult> GetRptAgentData(string pAgentCodeIn) {
            List<GetRptAgentDataResult> result = null;
            using (SUNDataContext dc = new SUNDataContext(__cs_api)) {
                result = dc.GetRptAgentData(pAgentCodeIn).ToList();
            }
            return result;
        }

        //1.40 11.1  MD Agent Data  (MD 客戶數據報表)
        [HttpPost]
        public AgentDataLst GetAgentMDData(string pData) {
            AgentDataLst _rtn = new AgentDataLst();
            List<DataSet_CreditHistory> _DataSet_CreditHistory = new List<DataSet_CreditHistory>();
            List<DataSet_AgentDetail> _DataSet_AgentDetail = new List<DataSet_AgentDetail>();
            List<DataSet_A_Detail> _DataSet_A_Detail = new List<DataSet_A_Detail>();
            List<DataSet_B_Detail> _DataSet_B_Detail = new List<DataSet_B_Detail>();
            List<DataSet_Y_Detail> _DataSet_Y_Detail = new List<DataSet_Y_Detail>();
            List<DataSet_F_Detail> _DataSet_F_Detail = new List<DataSet_F_Detail>();
            List<DataSet_FSite_Detail> _DataSet_FSite_Detail = new List<DataSet_FSite_Detail>();

            List<GetAgentByCodeInResult> _agentInfo_List = new List<GetAgentByCodeInResult>();
            bool _isValid = true;
            try {
                SUN_GetAgentMDDataRt _rp = JsonConvert.DeserializeObject<SUN_GetAgentMDDataRt>(pData);
                //Checking parameters
                if (_rp != null) {
                    if (String.IsNullOrEmpty(_rp.agent_codein)) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: agent_codein; ";
                        _isValid = false;
                    }
                    if (!string.IsNullOrEmpty(_rp.agent_codein)) {
                        using (SUNDataContext _dc = new SUNDataContext(__cs_api)) {
                            _agentInfo_List = _dc.GetAgentByCodeIn(_rp.agent_codein).ToList();
                        }
                        if (_agentInfo_List.Count == 0) {
                            _rtn.wSuccess = false;
                            _rtn.wMsg += "Agent Not Found;";
                            _isValid = false;
                        }
                    }
                }
                if (_isValid) {

                    GetAgentSummary_ForAgentDataRptResult _agentInfo;
                    List<GetCreditTran_ForAgentDataRptResult> _creditTrans;
                    List<GetAgentYearMonthResult> _yearMthLst;
                    List<GetRptAgentDataResult> _data;


                    // SP Tasks prepare
                    var Task1 = new Task<List<GetAgentSummary_ForAgentDataRptResult>>(() => GetAgentDataRpt(_rp.agent_codein));
                    var Task2 = new Task<List<GetCreditTran_ForAgentDataRptResult>>(() => GetCreditTran_ForAgentDataRpt(_rp.agent_codein));
                    var Task3 = new Task<List<GetAgentYearMonthResult>>(() => GetGetAgentYearMonth(_rp.agent_codein));
                    var Task4 = new Task<List<GetRptAgentDataResult>>(() => GetRptAgentData(_rp.agent_codein));

                    //SP Tasks start
                    Task1.Start();
                    Task2.Start();
                    Task3.Start();
                    Task4.Start();

                    //Running tasks with Async
                    Task.WaitAll(Task1, Task2, Task3, Task4);
                    //Receive Result
                    _agentInfo = Task1.Result.FirstOrDefault();
                    _creditTrans = Task2.Result;
                    _yearMthLst = Task3.Result;
                    _data = Task4.Result;

                    //_agentInfo = _dc.GetAgentSummary_ForAgentDataRpt("", "", "", "", _rp.agent_codein, "").FirstOrDefault();
                    //_creditTrans = _dc.GetCreditTran_ForAgentDataRpt(_rp.agent_codein).ToList();
                    //_yearMthLst = _dc.GetAgentYearMonth(_rp.agent_codein).ToList();
                    //_data = _dc.GetRptAgentData(_rp.agent_codein).ToList();


                    if (_agentInfo != null) {
                        string Share = (_agentInfo.wCapitalAmt > 0) ? Lang.global_txtAgentTypeShare : "";
                        string ShareInt = (_agentInfo.wMthInterestAmt > 0) ? Lang.global_txtAgentTypeShareInt : "";
                        string New = (System.DateTime.UtcNow.AddHours(8).Subtract(_agentInfo.wCreateDate).Days < 15) ? Lang.global_txtAgentTypeNew : "";
                        string HighDeposit = ((_agentInfo.wGrpTotAmt_Cash + _agentInfo.wMthInterestAmt) >= 10000000) ? Lang.global_txtAgentTypeHighDeposit : "";
                        string _sIdendity = String.Format("{0} {1} {2} {3} {4} {5} {6}", _agentInfo.wAccountTypeName, ShareInt, Share, New, HighDeposit, _agentInfo.wLevelType, _agentInfo.wMarketLevelType).Replace("  ", " "); //身份 / 級別                
                        decimal _sTTLOutstanding_CAPITAL = (decimal)_agentInfo.wTTLOutstanding_CAP + (decimal)_agentInfo.wTTLOutstanding_MTH + (decimal)_agentInfo.wTTLOutstanding_MASTER + (decimal)_agentInfo.wTTLOutstanding_CREDIT;
                        decimal _sTTLOutstanding_IO = (decimal)_agentInfo.wTTLOutstanding_IOU + (decimal)_agentInfo.wTTLOutstanding_CIO;
                        decimal _sTTLOutstanding_CAPITAL_OD = (decimal)_agentInfo.wTTLOutstanding_CAP_OD + (decimal)_agentInfo.wTTLOutstanding_MTH_OD + (decimal)_agentInfo.wTTLOutstanding_MASTER_OD + (decimal)_agentInfo.wTTLOutstanding_CREDIT_OD;
                        decimal _sTTLOutstanding_IO_OD = (decimal)_agentInfo.wTTLOutstanding_IOU_OD + (decimal)_agentInfo.wTTLOutstanding_CIO_OD;

                        _DataSet_AgentDetail.Add(new DataSet_AgentDetail() {
                            #region 客人基本資料   
                            wAgentCode_Display = _agentInfo.wAgentCode_Display,     //戶口號 
                            wCreateDate = _agentInfo.wCreateDate,                   //開戶日期
                            wAccountTypeInfo = _sIdendity,                          //身份 / 級別 
                            wLang1CName = _agentInfo.wLang1CName,
                            wIDTypeInfo = RollsMary.Share.Global.OptionLst.IDTypeOptionLst.Options.Where(m => m.Key == _agentInfo.wIDType).Select(s => s.Title).FirstOrDefault(),     //證件類型 
                            wTel = _agentInfo.wTel,                                 //電話
                            wCName = _agentInfo.wCName,                             //姓名  
                            wAgentType = _agentInfo.wAgentType,                     //類別
                            wProvince = _agentInfo.wProvince,                       //國籍 (省份/縣) 
                            wBirthDate = _agentInfo.wBirthDate,                     //出生日期 
                            wIDNo = _agentInfo.wIDNo,                               //證件號碼
                            #endregion

                            #region 信貸概況
                            wBAmount = (decimal)_agentInfo.wBAmount / __amtBase,                       //存卡(萬)港幣
                            wCreditCapitalPresetAmt = _agentInfo.wCreditCapitalPresetAmt / __amtBase,   //臨時額(萬)
                            wTTLOutstanding_M = (_sTTLOutstanding_CAPITAL + _sTTLOutstanding_IO + (decimal)_agentInfo.wTTLOutstanding_CH) / __amtBase,  //已簽M (萬)
                            wTTLOutstanding_F = (decimal)_agentInfo.wTTLOutstanding_F / __amtBase,      //已簽海外 (萬)
                            wTTLOutstanding_Y = (decimal)_agentInfo.wTTLOutstanding_Y / __amtBase,      //已簽營運 (萬)
                            wHoldChipAmt = _agentInfo.wHoldChipAmt / __amtBase,                         //凍結存款
                            wCapitalAmt = _agentInfo.wCapitalAmt / __amtBase,                           //股本(萬)
                            wTTLOutstanding_OverDue = (_sTTLOutstanding_CAPITAL_OD + _sTTLOutstanding_IO_OD + (decimal)_agentInfo.wTTLOutstanding_CH_OD) / __amtBase, //已簽M過期
                            wTTLOutstanding_F_OD = (decimal)_agentInfo.wTTLOutstanding_F_OD / __amtBase, //已簽海外過期
                            wTTLOutstanding_Y_OD = (decimal)_agentInfo.wTTLOutstanding_Y_OD / __amtBase, //已簽營運過期
                            wCreditCapital = ((decimal)_agentInfo.wCreditCapitalAmt - (decimal)_agentInfo.wCreditCapitalPresetAmt) / __amtBase, //批額(萬)
                            wTTLIOUPenalty = (decimal)_agentInfo.wTTLIOUPenalty / __amtBase,             //已簽MM息(萬)
                            wTTLIOUPenalty_F = (decimal)_agentInfo.wTTLIOUPenalty_F / __amtBase,         //已簽海M息(萬)
                            wTTLIOUPenalty_Y = (decimal)_agentInfo.wTTLIOUPenalty_Y / __amtBase,         //已簽營運M息(萬)
                            wURemark = _agentInfo.wURemark.Contains("CIOU") ? "公U" : "批額",            //公U/批額
                            wLastCapitalDateTime = _agentInfo.wLastCapitalDateTime,                     //最後月息時間
                            wMthInterestAmt = _agentInfo.wMthInterestAmt / __amtBase,                   //月息(萬)
                            wTTLFreezeAmt = (decimal)_agentInfo.wTTLFreezeAmt / __amtBase,              //凍M
                            wDayPassed = (decimal)_agentInfo.wDayPassed,                                //簽M最長過期天數
                            wDayPassed_F = (decimal)_agentInfo.wDayPassed_F,                            //已簽海最長過期天數
                            wDayPassed_Y = (decimal)_agentInfo.wDayPassed_Y,                            //已簽營運最長過期天數

                            wTTLOutstanding = (_sTTLOutstanding_CAPITAL + _sTTLOutstanding_IO + (decimal)_agentInfo.wTTLOutstanding_CH +
                                                  (decimal)_agentInfo.wTTLOutstanding_F + (decimal)_agentInfo.wTTLOutstanding_Y - (decimal)_agentInfo.wTTLFreezeAmt) / __amtBase,  //已簽總額(萬)
                            wTTLCredit_ExcludeTemp = (_agentInfo.wCapitalAmt + ((decimal)_agentInfo.wCreditCapitalAmt - _agentInfo.wCreditCapitalPresetAmt)
                                                                                                                                + _agentInfo.wMthInterestAmt) / __amtBase,         //總信貸額(萬) 不包括臨時額
                            wTTL_OverDue = ((_sTTLOutstanding_CAPITAL_OD + _sTTLOutstanding_IO_OD + (decimal)_agentInfo.wTTLOutstanding_CH_OD) +
                                                 (decimal)_agentInfo.wTTLOutstanding_F_OD + (decimal)_agentInfo.wTTLOutstanding_Y_OD - (decimal)_agentInfo.wTTLFreezeAmt) / __amtBase,      //總過期
                            wTTL_Penalty = ((decimal)_agentInfo.wTTLIOUPenalty + (decimal)_agentInfo.wTTLIOUPenalty_F + (decimal)_agentInfo.wTTLIOUPenalty_Y) / __amtBase       //總M息(萬)
                            #endregion


                        });
                    }
                    #region 批額歷史 

                    if (_creditTrans != null) {
                        foreach (GetCreditTran_ForAgentDataRptResult _rec in _creditTrans) {
                            var _content = "";
                            _content += _rec.wCapitalAmtDiff > 0 ? string.Format("加 {0} {1}, ", _rec.wCapitalAmtDiff / __amtBase, Lang.wCapitalAmt) : (_rec.wCapitalAmtDiff < 0 ? string.Format("減 {0} {1}, ", Math.Abs(_rec.wCapitalAmtDiff) / __amtBase, Lang.wCapitalAmt) : "");
                            _content += _rec.wCashLoanAmtDiff > 0 ? string.Format("加 {0} {1}, ", _rec.wCashLoanAmtDiff / __amtBase, Lang.txtCashLoanAmt) : (_rec.wCashLoanAmtDiff < 0 ? string.Format("減 {0} {1}, ", Math.Abs(_rec.wCashLoanAmtDiff) / __amtBase, Lang.txtCashLoanAmt) : "");
                            _content += _rec.wCreditAmtDiff > 0 ? string.Format("加 {0} {1}, ", _rec.wCreditAmtDiff / __amtBase, Lang.global_txtCreditAmt) : (_rec.wCreditAmtDiff < 0 ? string.Format("減 {0} {1}, ", Math.Abs(_rec.wCreditAmtDiff) / __amtBase, Lang.global_txtCreditAmt) : "");
                            _content += _rec.wCreditCapitalAmtDiff > 0 ? string.Format("加 {0} {1}, ", _rec.wCreditCapitalAmtDiff / __amtBase, Lang.wCreditCapitalAmt) : (_rec.wCreditCapitalAmtDiff < 0 ? string.Format("減 {0} {1}, ", Math.Abs(_rec.wCreditCapitalAmtDiff) / __amtBase, Lang.wCreditCapitalAmt) : "");
                            _content += _rec.wMasterCasinoCreditAmtDiff > 0 ? string.Format("加 {0} {1}, ", _rec.wMasterCasinoCreditAmtDiff / __amtBase, Lang.wMasterCasinoCreditAmt) : (_rec.wMasterCasinoCreditAmtDiff < 0 ? string.Format("減 {0} {1}, ", Math.Abs(_rec.wMasterCasinoCreditAmtDiff) / __amtBase, Lang.wMasterCasinoCreditAmt) : "");
                            _content += _rec.wMthInterestAmtDiff > 0 ? string.Format("加 {0} {1}, ", _rec.wMthInterestAmtDiff / __amtBase, Lang.wMthInterestAmt) : (_rec.wMthInterestAmtDiff < 0 ? string.Format("減 {0} {1}, ", Math.Abs(_rec.wMthInterestAmtDiff) / __amtBase, Lang.wMthInterestAmt) : "");
                            _content += !string.IsNullOrEmpty(_rec.wURemarkDiff) ? string.Format("轉為 {0}", _rec.wURemarkDiff) : "";

                            if (!string.IsNullOrEmpty(_content)) {
                                _content = string.Format("[{0}] ", _rec.wCurrency) + _content;

                                _DataSet_CreditHistory.Add(new DataSet_CreditHistory() {
                                    wDate = _rec.wCreateDate,
                                    wContent = _content
                                });

                            }
                        }
                    }
                    #endregion



                    var _rollingA = _data.Where(m => m.wShowType == "A").ToList();
                    var _rollingB = _data.Where(m => m.wShowType == "B").ToList();
                    var _rollingO = _data.Where(m => m.wShowType == "O").ToList();
                    var _foreignArea = _data.Where(m => m.wLocation != "macau").ToList();
                    var _foreignPoint = _data.Where(m => m.wShowType == "F").ToList();

                    // A數 ( 連下線 及澳門+海外廳數據 )
                    foreach (var _ym in _yearMthLst) {
                        var _rowData = _rollingA.FirstOrDefault(m => m.wYearMonth == _ym.wYearMonth);
                        if (_rowData != null) {
                            _DataSet_A_Detail.Add(new DataSet_A_Detail() {
                                wYearMth = _ym.wYearMonth,
                                wMaxCapital = _rowData.wMaxCapital / __amtBase,
                                wCheckInTimes = _rowData.wCheckInTimes,
                                wCashRollS = _rowData.wCashRollS / __amtBase,
                                wCashRollC = _rowData.wCashRollC / __amtBase,
                                wIOURoll = _rowData.wIOURoll / __amtBase,
                                wCIOURoll = _rowData.wCIOURoll / __amtBase,
                                wMIOURoll = _rowData.wMIOURoll / __amtBase,
                                wTotRollAmt = _rowData.wTotRollAmt / __amtBase,
                                wWinLossHKD = _rowData.wWinLossHKD / __amtBase,
                                wWinLossRatio = Math.Round((decimal)(_rowData.wTotRollAmt == 0 ? 0 : (_rowData.wWinLossHKD / _rowData.wTotRollAmt * -1)), 6),
                                wCashRollRatio = Math.Round((decimal)(_rowData.wTotRollAmt == 0 ? 0 : ((_rowData.wCashRollS + _rowData.wCashRollC + _rowData.wMIOURoll) / _rowData.wTotRollAmt)), 6),
                                wMIOURollRatio = Math.Round((decimal)(_rowData.wTotRollAmt == 0 ? 0 : ((_rowData.wIOURoll + _rowData.wCIOURoll) / _rowData.wTotRollAmt)), 6),
                                wRtnAmtHKD = _rowData.wRtnAmtHKD / __amtBase,
                                wOverdueCount = _rowData.wOverdueCount
                            });
                        }
                    }
                    // B 數 (連下線 及 澳門 + 海外廳數據 )
                    foreach (var _ym in _yearMthLst) {
                        var _rowData = _rollingB.FirstOrDefault(m => m.wYearMonth == _ym.wYearMonth);
                        if (_rowData != null && (_rowData.wMaxCapital > 0 || _rowData.wCheckInTimes > 0 || _rowData.wTotRollAmt > 0 || _rowData.wWinLossHKD > 0)) {
                            _DataSet_B_Detail.Add(new DataSet_B_Detail() {
                                wYearMth = _ym.wYearMonth,
                                wMaxCapital = _rowData.wMaxCapital / __amtBase,
                                wCheckInTimes = _rowData.wCheckInTimes,
                                wCashRollS = _rowData.wCashRollS / __amtBase,
                                wCashRollC = _rowData.wCashRollC / __amtBase,
                                wIOURoll = _rowData.wIOURoll / __amtBase,
                                wCIOURoll = _rowData.wCIOURoll / __amtBase,
                                wMIOURoll = _rowData.wMIOURoll / __amtBase,
                                wTotRollAmt = _rowData.wTotRollAmt / __amtBase,
                                wWinLossHKD = _rowData.wWinLossHKD / __amtBase,
                                wWinLossRatio = Math.Round((decimal)(_rowData.wTotRollAmt == 0 ? 0 : (_rowData.wWinLossHKD / _rowData.wTotRollAmt * -1)), 6),
                                wCashRollRatio = Math.Round((decimal)(_rowData.wTotRollAmt == 0 ? 0 : ((_rowData.wCashRollS + _rowData.wCashRollC + _rowData.wMIOURoll) / _rowData.wTotRollAmt)), 6),
                                wMIOURollRatio = Math.Round((decimal)(_rowData.wTotRollAmt == 0 ? 0 : ((_rowData.wIOURoll + _rowData.wCIOURoll) / _rowData.wTotRollAmt)), 6)
                            });
                        }
                    }
                    // 營   運 Title
                    foreach (var _ym in _yearMthLst) {
                        var _rowData = _rollingO.FirstOrDefault(m => m.wYearMonth == _ym.wYearMonth);
                        if (_rowData != null && (_rowData.wMaxCapital > 0 || _rowData.wCheckInTimes > 0 || _rowData.wTotRollAmt > 0 || _rowData.wWinLossHKD > 0)) {
                            _DataSet_Y_Detail.Add(new DataSet_Y_Detail() {
                                wYearMth = _ym.wYearMonth,
                                wMaxCapital = _rowData.wMaxCapital / __amtBase,
                                wCheckInTimes = _rowData.wCheckInTimes,
                                wCashRollS = _rowData.wCashRollS / __amtBase,
                                wIOURoll = _rowData.wIOURoll / __amtBase,
                                wTotRollAmt = _rowData.wTotRollAmt / __amtBase,
                                wWinLossHKD = _rowData.wWinLossHKD / __amtBase,
                                wWinLossRatio = Math.Round((decimal)(_rowData.wTotRollAmt == 0 ? 0 : (_rowData.wWinLossHKD / _rowData.wTotRollAmt * -1)), 6),
                                wCashRollRatio = Math.Round((decimal)(_rowData.wTotRollAmt == 0 ? 0 : ((_rowData.wCashRollS + _rowData.wCashRollC + _rowData.wMIOURoll) / _rowData.wTotRollAmt)), 6),
                                wMIOURollRatio = Math.Round((decimal)(_rowData.wTotRollAmt == 0 ? 0 : ((_rowData.wIOURoll + _rowData.wCIOURoll) / _rowData.wTotRollAmt)), 6)

                            });
                        }
                    }

                    // 海外廳 Title 
                    foreach (var _ym in _yearMthLst) {
                        var _rowData = _foreignArea.Where(m => m.wYearMonth == _ym.wYearMonth).ToList();
                        if (_rowData != null && _rowData.Count > 0 && (_rowData.Select(m => m.wMaxCapital).Sum() > 0 || _rowData.Select(m => m.wCheckInTimes).Sum() > 0 || _rowData.Select(m => m.wTotRollAmt).Sum() > 0 || _rowData.Select(m => m.wWinLossHKD).Sum() > 0)) {
                            _DataSet_F_Detail.Add(new DataSet_F_Detail() {
                                wYearMth = _ym.wYearMonth,
                                wMaxCapital = _rowData.Select(m => m.wMaxCapital).Sum() / __amtBase,
                                wCheckInTimes = _rowData.Select(m => m.wCheckInTimes).Sum(),
                                wCashRollS = _rowData.Select(m => m.wCashRollS).Sum() / __amtBase,
                                wCashRollC = _rowData.Select(m => m.wCashRollC).Sum() / __amtBase,
                                wIOURoll = _rowData.Select(m => m.wIOURoll).Sum() / __amtBase,
                                wCIOURoll = _rowData.Select(m => m.wCIOURoll).Sum() / __amtBase,
                                wMIOURoll = _rowData.Select(m => m.wMIOURoll).Sum() / __amtBase,
                                wTotRollAmt = _rowData.Select(m => m.wTotRollAmt).Sum() / __amtBase,
                                wWinLossHKD = _rowData.Select(m => m.wWinLossHKD).Sum() / __amtBase,
                                wWinLossRatio = Math.Round((decimal)(_rowData.Select(m => m.wTotRollAmt).Sum() == 0 ? 0 : (_rowData.Select(m => m.wWinLossHKD).Sum() / _rowData.Select(m => m.wTotRollAmt).Sum() * -1)), 6),
                                wCashRollRatio = Math.Round((decimal)(_rowData.Select(m => m.wTotRollAmt).Sum() == 0 ? 0 : ((_rowData.Select(m => m.wCashRollS).Sum() + _rowData.Select(m => m.wCashRollC).Sum() + _rowData.Select(m => m.wMIOURoll).Sum()) / _rowData.Select(m => m.wTotRollAmt).Sum())), 6),
                                wMIOURollRatio = Math.Round((decimal)(_rowData.Select(m => m.wTotRollAmt).Sum() == 0 ? 0 : ((_rowData.Select(m => m.wIOURoll).Sum() + _rowData.Select(m => m.wCIOURoll).Sum()) / _rowData.Select(m => m.wTotRollAmt).Sum())), 6)

                            });
                        }
                    }
                    // 海外點 Title
                    foreach (var _ym in _yearMthLst) {
                        var _rowData = _foreignPoint.FirstOrDefault(m => m.wYearMonth == _ym.wYearMonth);
                        if (_rowData != null && (_rowData.wMaxCapital > 0 || _rowData.wCheckInTimes > 0 || _rowData.wTotRollAmt > 0 || _rowData.wWinLossHKD > 0)) {
                            _DataSet_FSite_Detail.Add(new DataSet_FSite_Detail() {
                                wYearMth = _ym.wYearMonth,
                                wMaxCapital = _rowData.wMaxCapital / __amtBase,
                                wCheckInTimes = _rowData.wCheckInTimes,
                                wGameSite = _rowData.wGameSite,
                                wTotRollAmt = _rowData.wTotRollAmt / __amtBase,
                                wWinLossHKD = _rowData.wWinLossHKD / __amtBase,
                                wWinLossRatio = Math.Round((decimal)(_rowData.wTotRollAmt == 0 ? 0 : (_rowData.wWinLossHKD / _rowData.wTotRollAmt * -1)), 6)
                            });
                        }
                    }

                    _rtn.DataSet_AgentDetail = _DataSet_AgentDetail;
                    _rtn.DataSet_CreditHistory = _DataSet_CreditHistory;
                    _rtn.DataSet_A_Detail = _DataSet_A_Detail;
                    _rtn.DataSet_B_Detail = _DataSet_B_Detail;
                    _rtn.DataSet_Y_Detail = _DataSet_Y_Detail;
                    _rtn.DataSet_F_Detail = _DataSet_F_Detail;
                    _rtn.DataSet_FSite_Detail = _DataSet_FSite_Detail;
                    _rtn.wSuccess = true;
                    _rtn.wMsg = "";
                }

            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }
            return _rtn;
        }
        #endregion
        #region ActionVerify
        public JsonResult<ActionVerifyRtn> ActionVerify([FromBody] ActionVerifyRt pRt) {
            ActionVerifyRtn _rtn = new ActionVerifyRtn();
            bool _isValid = true;
            try {
                WriteApiLog(33, "ActionVerify", "", pRt.wGuid + "&" + pRt.wRequestRid + "&" + pRt.wResult, "O", "Rollex", String.Empty, 0, "C", DateTime.UtcNow.AddHours(8), "");

                //checking parameters
                if (pRt != null) {
                    if (String.IsNullOrWhiteSpace(pRt.wResult)) {
                        _rtn.code = "0";
                        _rtn.message += "Missing parameter: result; ";
                        _isValid = false;
                    }
                } else {
                    _rtn.code = "0";
                    _rtn.message += "Missing parameters; ";
                    _isValid = false;
                }

                if (_isValid) {
                    int? _eCode = 0;
                    string _eMsg = "";
                    string _status = "";
                    if (pRt.wResult == "1" || pRt.wResult == "0" || pRt.wResult == "8" || pRt.wResult == "9") {
                        _status = pRt.wResult == "1" ? "S" :
                                  pRt.wResult == "0" ? "F" :
                                  pRt.wResult == "8" ? "W" :
                                  pRt.wResult == "9" ? "T" : "F";
                        using (SUNDataContext _dc = new SUNDataContext(__cs)) {
                            _dc.SUN_SetActionVerify(pRt.wGuid, pRt.wRequestRid, _status, ref _eCode, ref _eMsg);
                        }
                    }
                    if (_eCode != 1) {
                        _rtn.code = "0";
                        _rtn.message += _eMsg;
                        _isValid = false;
                    }
                    _rtn.code = "1";
                    _rtn.message = "Success";
                }
            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }

            return Json(_rtn);
        }
        private void WriteApiLog(int pCompNo, string pApiName, string pQueryStr, string pPostData, string pTranType, string pSrc, string pResponse, Int64? pReferRID, string pStatus = "O", DateTime? pActionDt = null, string pType = "") {
            int? _errCode = 0;
            string _errMessage = "";
            using (SUNDataContext _dc = new SUNDataContext(__cs)) {
                _dc.WriteApiLog(pCompNo, pApiName, pQueryStr, pPostData, pTranType, pSrc, pResponse, 0, pReferRID, pStatus, pActionDt, pType, ref _errCode, ref _errMessage);
            }
        }
        #endregion

        #region GetRptMDWinLossInfoV3
        public NameValueCollection ValCollect {
            get {
                return __valCollect;
            }
            set {
                __valCollect = value;
            }
        }

        [HttpPost]
        public AgentWinLossLstV3 GetRptMDWinLossInfoV3(string pData) {
            AgentWinLossLstV3 _rtn = new AgentWinLossLstV3();

            bool _isValid = true;
            try {
                SUN_GetAgentMDWinLossRt _rt = JsonConvert.DeserializeObject<SUN_GetAgentMDWinLossRt>(pData);
                //Checking parameters
                if (_rt != null) {
                    if (String.IsNullOrEmpty(_rt.agent_codein)) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: agent_codein; ";
                        _isValid = false;
                    }
                    if (String.IsNullOrEmpty(_rt.showsublevel)) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: showsublevel; ";
                        _isValid = false;
                    }
                    if (!string.IsNullOrEmpty(_rt.agent_codein)) {
                        List<GetAgentByCodeInResult> _agentInfo = _dc_api.GetAgentByCodeIn(_rt.agent_codein).ToList();
                        if (_agentInfo.Count == 0) {
                            _rtn.wSuccess = false;
                            _rtn.wMsg += "Agent Not Found;";
                            _isValid = false;
                        }
                    }
                }

                if (_isValid) {
                    ValCollect["pAgentCodeIn"] = _rt.agent_codein;
                    ValCollect["pShowSubLevel"] = _rt.showsublevel;
                    _rtn.wImage = new Data.Infos.Report.OtherReport.ExRptMDWinLossV3(ValCollect, "JPG").ExportExcelReport();


                    _rtn.wSuccess = true;
                    _rtn.wMsg = "";
                }




            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }

            return _rtn;
        }
        #endregion

        #endregion

        [HttpPost]
        public RequestRtn SetSunAppTelSync([FromBody] SUN_SetSunAppTelSyncRt pRt) {
            RequestRtn _rtn = new RequestRtn();
            bool _isValid = true;
            try {
                if (String.IsNullOrEmpty(pRt.agent_codein)) {
                    _rtn.wSuccess = false;
                    _rtn.wMsg += "Missing parameter: agent_codein; ";
                    _isValid = false;
                }

                if (_isValid) {
                    string _pXMLTelStr = Transform.ToXML<SUN_SetSunAppTelSyncModel>(pRt.lst).InnerXml;
                    XElement pXML = null;
                    pXML = XElement.Parse(_pXMLTelStr);

                    List<SUN_SetSunAppTelSyncResult> _resultLst = _dc.SUN_SetSunAppTelSync(pRt.agent_codein, pXML, 0, null, ref __errNo, ref __errMsg).ToList();

                    _rtn.wSuccess = true;
                    _rtn.wMsg = "Success.";
                }
            } catch (Exception ex) {
                _rtn.wMsgNo = 999;
                _rtn.wSuccess = false;
                _rtn.wMsg = ex.Message;
            }
            return _rtn;
        }
    }
}
