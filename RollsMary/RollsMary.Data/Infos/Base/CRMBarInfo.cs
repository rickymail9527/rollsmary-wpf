using RollsMary.Data.Api.RequestModels;
using RollsMary.Data.Api.ResponseModels;
using RollsMary.Data.DataContext.CRMBarContext;
using RollsMary.Data.RequestModels.CRMBar;
using RollsMary.Share;
using System;
using System.Collections.Generic;
using System.Linq;


namespace RollsMary.Data.Infos.Base {

    public partial class BaseInfo {

        public SUNCRM_GetAgentProfileResult GetAgentProfile(GetAgentCRMBarByKeyRt pRt, ref string pMsg) {
            SUNCRM_GetAgentProfileResult _rtn = null;

            try {
                using (CRMBarDataContext _dc = new CRMBarDataContext(connectionString_rpt)) {
                    _rtn = _dc.SUNCRM_GetAgentProfile(pRt.AgentCodeIn).FirstOrDefault();
                }
                return _rtn;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUNCRM_GetAgentProfile", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SUNCRM_GetAgentFollowResult> GetAgentFollow(GetAgentCRMBarByKeyRt pRt, ref string pMsg) {
            List<SUNCRM_GetAgentFollowResult> _rtn = null;

            try {
                using (CRMBarDataContext _dc = new CRMBarDataContext(connectionString_rpt)) {
                    _rtn = _dc.SUNCRM_GetAgentFollow(pRt.AgentCodeIn).ToList();
                }
                return _rtn;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUNCRM_GetAgentFollow", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SUNCRM_GetAgentFollow_LeaderResult> GetAgentFollow_Leader(GetAgentCRMBarByKeyRt pRt, ref string pMsg) {
            List<SUNCRM_GetAgentFollow_LeaderResult> _rtn = null;

            try {
                using (CRMBarDataContext _dc = new CRMBarDataContext(connectionString_rpt)) {
                    _rtn = _dc.SUNCRM_GetAgentFollow_Leader(pRt.AgentCodeIn).ToList();
                }
                return _rtn;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUNCRM_GetAgentFollow_LeaderResult", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SUNCRM_GetAgentType_tagsResult> GetAgentType_tags(GetAgentCRMBarByKeyRt pRt, ref string pMsg) {
            List<SUNCRM_GetAgentType_tagsResult> _rtn = null;

            try {
                using (CRMBarDataContext _dc = new CRMBarDataContext(connectionString_rpt)) {
                    _rtn = _dc.SUNCRM_GetAgentType_tags(pRt.AgentCodeIn, pRt.Type).ToList();
                }
                return _rtn;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentType_tags", _ex);
                throw new Exception(_ex.Message);
            }
        }


        public List<SUNCRM_GetAgentPerformanceResult> GetAgentPerformance(GetAgentCRMBarByKeyRt pRt, ref string pMsg) {
            List<SUNCRM_GetAgentPerformanceResult> _rtn = null;

            try {
                using (CRMBarDataContext _dc = new CRMBarDataContext(connectionString_rpt)) {
                    _rtn = _dc.SUNCRM_GetAgentPerformance(pRt.AgentCodeIn).ToList();
                }
                return _rtn;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUNCRM_GetAgentPerformance", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SUNCRM_GetAgentPerformance_RollingResult> GetAgentPerformance_Rolling(GetAgentCRMBarByKeyRt pRt, ref string pMsg) {
            List<SUNCRM_GetAgentPerformance_RollingResult> _rtn = null;

            try {
                using (CRMBarDataContext _dc = new CRMBarDataContext(connectionString_rpt)) {
                    _rtn = _dc.SUNCRM_GetAgentPerformance_Rolling(pRt.AgentCodeIn, pRt.AgentTypeAP).ToList();
                }
                return _rtn;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUNCRM_GetAgentPerformance_Rolling", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SUNCRM_GetAgentCreditResult> GetAgentCredit_SUNCRM(GetAgentCRMBarByKeyRt pRt, ref string pMsg) {
            List<SUNCRM_GetAgentCreditResult> _rtn = null;

            try {
                using (CRMBarDataContext _dc = new CRMBarDataContext(connectionString_rpt)) {
                    _rtn = _dc.SUNCRM_GetAgentCredit(pRt.AgentCodeIn).ToList();
                }
                return _rtn;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUNCRM_GetAgentCredit", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SUNCRM_GetAgentCredit_tagsResult> GetAgentCredit_tags(GetAgentCRMBarByKeyRt pRt, ref string pMsg) {
            List<SUNCRM_GetAgentCredit_tagsResult> _rtn = null;

            try {
                using (CRMBarDataContext _dc = new CRMBarDataContext(connectionString_rpt)) {
                    _rtn = _dc.SUNCRM_GetAgentCredit_tags(pRt.AgentCodeIn).ToList();
                }
                return _rtn;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUNCRM_GetAgentCredit_tags", _ex);
                throw new Exception(_ex.Message);
            }
        }


        public List<SUNCRM_GetAgentCheckInResult> GetAgentCheckIn(GetAgentCRMBarByKeyRt pRt, ref string pMsg) {
            List<SUNCRM_GetAgentCheckInResult> _rtn = null;

            try {
                using (CRMBarDataContext _dc = new CRMBarDataContext(connectionString_rpt)) {
                    _rtn = _dc.SUNCRM_GetAgentCheckIn(pRt.AgentCodeIn).ToList();
                }
                return _rtn;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUNCRM_GetAgentCheckIn", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SUNCRM_GetAgentCheckIn_tagsResult> GetAgentCheckIn_tags(GetAgentCRMBarByKeyRt pRt, ref string pMsg) {
            List<SUNCRM_GetAgentCheckIn_tagsResult> _rtn = null;

            try {
                using (CRMBarDataContext _dc = new CRMBarDataContext(connectionString_sunerp)) {
                    _rtn = _dc.SUNCRM_GetAgentCheckIn_tags(pRt.AgentCodeIn).ToList();
                }
                return _rtn;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUNCRM_GetAgentCheckIn_tags", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SUNCRM_GetAgentGamingProductsResult> GetAgentGamingProducts(GetAgentCRMBarByKeyRt pRt, ref string pMsg) {
            List<SUNCRM_GetAgentGamingProductsResult> _rtn = null;

            try {
                using (CRMBarDataContext _dc = new CRMBarDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = 600;
                    _rtn = _dc.SUNCRM_GetAgentGamingProducts(pRt.AgentCodeIn).ToList();
                }
                return _rtn;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUNCRM_GetAgentGamingProducts", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SUNCRM_GetAgentWinLossDtlResult> GetAgentWinLossDtl(GetAgentCRMBarByKeyRt pRt, ref string pMsg) {
            List<SUNCRM_GetAgentWinLossDtlResult> _rtn = null;

            try {
                using (CRMBarDataContext _dc = new CRMBarDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = 600;
                    _rtn = _dc.SUNCRM_GetAgentWinLossDtl(pRt.AgentCodeIn).ToList();
                }
                return _rtn;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUNCRM_GetAgentWinLossDtl", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SUNCRM_GetAgentExpensesResult> GetAgentExpenses(GetAgentCRMBarByKeyRt pRt, ref string pMsg) {
            List<SUNCRM_GetAgentExpensesResult> _rtn = null;

            try {
                using (CRMBarDataContext _dc = new CRMBarDataContext(connectionString_rpt)) {
                    _rtn = _dc.SUNCRM_GetAgentExpenses(pRt.AgentCodeIn).ToList();
                }
                return _rtn;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUNCRM_GetAgentExpenses", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SUNCRM_GetAgentLastActivityResult> GetAgentLastActivity(GetAgentCRMBarByKeyRt pRt, ref string pMsg) {
            List<SUNCRM_GetAgentLastActivityResult> _rtn = null;

            try {
                using (CRMBarDataContext _dc = new CRMBarDataContext(connectionString_sunerp)) {
                    _rtn = _dc.SUNCRM_GetAgentLastActivity(pRt.AgentCodeIn).ToList();
                }
                return _rtn;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUNCRM_GetAgentLastActivity", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SUNCRM_GetAgentCheckinActivitiesResult> GetAgentCheckinActivities(GetAgentCRMBarByKeyRt pRt, ref string pMsg) {
            List<SUNCRM_GetAgentCheckinActivitiesResult> _rtn = null;

            try {
                using (CRMBarDataContext _dc = new CRMBarDataContext(connectionString_sunerp)) {
                    _rtn = _dc.SUNCRM_GetAgentCheckinActivities(pRt.AgentCodeIn).ToList();
                }
                return _rtn;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUNCRM_GetAgentCheckinActivities", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SUNCRM_GetAgentCheckinActivitiesDtlResult> GetAgentCheckinActivitiesDtl(GetAgentCRMBarByKeyRt pRt, ref string pMsg) {
            List<SUNCRM_GetAgentCheckinActivitiesDtlResult> _rtn = null;

            try {
                using (CRMBarDataContext _dc = new CRMBarDataContext(connectionString_sunerp)) {
                    _rtn = _dc.SUNCRM_GetAgentCheckinActivitiesDtl(pRt.AgentCodeIn).ToList();
                }
                return _rtn;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUNCRM_GetAgentCheckinActivitiesDtl", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SUNCRM_GetAgentFavoriteVIPHotelResult> GetAgentFavoriteVIPHotel(GetAgentCRMBarByKeyRt pRt, ref string pMsg) {
            List<SUNCRM_GetAgentFavoriteVIPHotelResult> _rtn = null;

            try {
                using (CRMBarDataContext _dc = new CRMBarDataContext(connectionString_rpt)) {
                    _rtn = _dc.SUNCRM_GetAgentFavoriteVIPHotel(pRt.AgentCodeIn).ToList();
                }
                return _rtn;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUNCRM_GetAgentFavoriteVIPHotel", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SUNCRM_GetAgentTreeViewResult> GetAgentTreeView(GetAgentCRMBarByKeyRt pRt, ref string pMsg) {
            List<SUNCRM_GetAgentTreeViewResult> _rtn = null;

            try {
                using (CRMBarDataContext _dc = new CRMBarDataContext(connectionString_rpt)) {
                    _rtn = _dc.SUNCRM_GetAgentTreeView(pRt.AgentCodeIn).ToList();
                }
                return _rtn;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUNCRM_GetAgentTreeView", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SUNCRM_GetAgentScheduleResult> GetAgentSchedule(GetAgentCRMBarByKeyRt pRt, ref string pMsg) {
            List<SUNCRM_GetAgentScheduleResult> _rtn = null;

            try {
                using (CRMBarDataContext _dc = new CRMBarDataContext(connectionString_rpt)) {
                    _rtn = _dc.SUNCRM_GetAgentSchedule(pRt.AgentCodeIn).ToList();
                }
                return _rtn;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUNCRM_GetAgentSchedule", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SUNCRM_GetAgentMeetUpResult> GetAgentMeetUp(GetAgentCRMBarByKeyRt pRt, ref string pMsg) {
            List<SUNCRM_GetAgentMeetUpResult> _rtn = null;

            try {
                using (CRMBarDataContext _dc = new CRMBarDataContext(connectionString_rpt)) {
                    _rtn = _dc.SUNCRM_GetAgentMeetUp(pRt.AgentCodeIn).ToList();
                }
                return _rtn;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUNCRM_GetAgentMeetUp", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SUNCRM_GetAgentMeetUpDtlResult> GetAgentMeetUpDtl(GetAgentCRMBarByKeyRt pRt, ref string pMsg) {
            List<SUNCRM_GetAgentMeetUpDtlResult> _rtn = null;

            try {
                using (CRMBarDataContext _dc = new CRMBarDataContext(connectionString_rpt)) {
                    _rtn = _dc.SUNCRM_GetAgentMeetUpDtl(pRt.AgentCodeIn).ToList();
                }
                return _rtn;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUNCRM_GetAgentMeetUpDtl", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SUNCRM_GetAgentMeetUpV2Result> GetAgentMeetUpV2(GetAgentCRMBarByKeyRt pRt, ref string pMsg) {
            List<SUNCRM_GetAgentMeetUpV2Result> _rtn = null;

            try {
                using (CRMBarDataContext _dc = new CRMBarDataContext(connectionString_rpt)) {
                    _rtn = _dc.SUNCRM_GetAgentMeetUpV2(pRt.AgentCodeIn).ToList();
                }
                return _rtn;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUNCRM_GetAgentMeetUpV2", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SUNCRM_GetAgentCommentResult> GetAgentComment(GetAgentCRMBarByKeyRt pRt, ref string pMsg) {
            List<SUNCRM_GetAgentCommentResult> _rtn = null;

            try {
                using (CRMBarDataContext _dc = new CRMBarDataContext(connectionString_rpt)) {
                    _rtn = _dc.SUNCRM_GetAgentComment(pRt.AgentCodeIn, pRt.CommentType).ToList();
                }
                return _rtn;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUNCRM_GetAgentComment", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SUNCRM_GetAgentPreferenceAndInterestResult> GetAgentPreferenceAndInterest(GetAgentCRMBarByKeyRt pRt, ref string pMsg) {
            List<SUNCRM_GetAgentPreferenceAndInterestResult> _rtn = null;

            try {
                using (CRMBarDataContext _dc = new CRMBarDataContext(connectionString_rpt)) {
                    _rtn = _dc.SUNCRM_GetAgentPreferenceAndInterest(pRt.AgentCodeIn).ToList();
                }
                return _rtn;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentPreferenceAndInterest", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SUNCRM_GetAgentShoppingRecordResult> GetAgentShoppingRecord(GetAgentCRMBarByKeyRt pRt, ref string pMsg) {
            List<SUNCRM_GetAgentShoppingRecordResult> _rtn = null;

            try {
                using (CRMBarDataContext _dc = new CRMBarDataContext(connectionString_rpt)) {
                    _rtn = _dc.SUNCRM_GetAgentShoppingRecord(pRt.AgentCodeIn, pRt.ShowLang).ToList();
                }
                return _rtn;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentShoppingRecord", _ex);
                throw new Exception(_ex.Message);
            }
        }
        //2019-10-24 OP#34366 [新會籍] 查數易介面內新增禮遇清單 call api 
        public List<BenefitToList_Data> GetAgentBenefitToList(GetAgentCRMBarByKeyRt pRt, ref string pMsg) {
            List<BenefitToList_Data> _rtnResult = null;
            try {
                using (CRMBarDataContext _dc = new CRMBarDataContext(connectionString_rpt)) {

                    string _BenefitToList = _dc.GetSysTable().Where(w => w.wItemCode == "BENEFITTOLIST_URL").Select(s => s.wValue).FirstOrDefault();
                    BenefitToListRt _rt = new BenefitToListRt();
                    _rt.agent_code_in = pRt.AgentCodeIn;
                    try {
                        _rtnResult = Utils.CallApi<List<BenefitToList_Data>>(_BenefitToList, "/benefits/withAgentCodeIn", _rt, 5000, Utils.CallApiMethod.POST);
                    } catch (Exception _apiEx) {
                        pMsg = "Call Api operationMonitorTable Failed;" + ((_apiEx != null && !string.IsNullOrEmpty(_apiEx.Message)) ? _apiEx.Message : string.Empty);
                    }
                }
                return _rtnResult;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentBenefitToList", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SUNCRM_GetAgentScheduleByDateResult> SUNCRM_GetAgentScheduleByDate(SUNCRM_GetAgentScheduleByDateRt pRt, ref string pMsg) {
            List<SUNCRM_GetAgentScheduleByDateResult> _rtn = null;
            int? pErrCode = 0;
            string pErrMsg = "";
            try {
                using (CRMBarDataContext _dc = new CRMBarDataContext(connectionString_sunerpRpt)) {
                    _rtn = _dc.SUNCRM_GetAgentScheduleByDate(pRt.AgentCodeIn, pRt.pFmDate, pRt.pToDate, ref pErrCode, ref pErrMsg).ToList();
                }
                return _rtn;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUNCRM_GetAgentScheduleByDate", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SUNCRM_GetAgentActivityDateResult> SUNCRM_GetAgentActivityDate(SUNCRM_GetAgentActivityDateRt pRt, ref string pMsg) {
            List<SUNCRM_GetAgentActivityDateResult> _rtn = null;
            int? pErrCode = 0;
            string pErrMsg = "";
            try {
                using (CRMBarDataContext _dc = new CRMBarDataContext(connectionString_sunerp)) {
                    _rtn = _dc.SUNCRM_GetAgentActivityDate(pRt.AgentCodeIn, pRt.pDate, ref pErrCode, ref pErrMsg).ToList();
                }
                return _rtn;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUNCRM_GetAgentActivityDate", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SUNCRM_GetAgentPreferenceAndInterestV2_MasterResult> GetAgentPreferenceAndInterestV2_Master(ref string pMsg) {
            List<SUNCRM_GetAgentPreferenceAndInterestV2_MasterResult> _rtn = null;

            try {
                using (CRMBarDataContext _dc = new CRMBarDataContext(connectionString_rpt)) {
                    _rtn = _dc.SUNCRM_GetAgentPreferenceAndInterestV2_Master().ToList();
                }
                return _rtn;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentPreferenceAndInterestV2_Master", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SUNCRM_GetAgentPreferenceAndInterestV2_DetailsResult> GetAgentPreferenceAndInterestV2_Details(GetAgentCRMBarByKeyRt pRt, ref string pMsg) {
            List<SUNCRM_GetAgentPreferenceAndInterestV2_DetailsResult> _rtn = null;

            try {
                using (CRMBarDataContext _dc = new CRMBarDataContext(connectionString_rpt)) {
                    _rtn = _dc.SUNCRM_GetAgentPreferenceAndInterestV2_Details(pRt.AgentCodeIn).ToList();
                }
                return _rtn;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentPreferenceAndInterestV2_Details", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public void GetSuggestCompAmount(GetSuggestCompAmountRt pRt, ref string pMsg, out decimal? pCompAmount, out decimal? pThisMthCompAmount) {
            try {
                decimal? sCompAmount = null, sThisMthCompAmount = null;
                using (CRMBarDataContext _dc = new CRMBarDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = 18000;
                    _dc.GetSuggestCompAmount(pRt.AgentCodeIn, pRt.YearMth, ref sCompAmount, ref sThisMthCompAmount).FirstOrDefault();
                }
                pCompAmount = sCompAmount;
                pThisMthCompAmount = sThisMthCompAmount;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetSuggestCompAmount", _ex);
                throw new Exception(_ex.Message);
            }
        }
    }
}
