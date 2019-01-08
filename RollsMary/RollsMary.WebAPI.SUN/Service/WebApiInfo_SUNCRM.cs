using AcsFabric.Data.Helper;
using RollsMary.WebAPI.SUN.DataContext.SUNCRMDataContext;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Xml.Linq;


namespace RollsMary.WebAPI.SUN.Service
{
    public partial class WebApiInfo
    {
        public List<SUNCRM_GetUsrResult> SUNCRM_GetUsr(string wActionCode, ref string pMsg)
        {
            List<SUNCRM_GetUsrResult> _rtnList = new List<SUNCRM_GetUsrResult>();
            try
            {
                using (SUNCRMDataContext _dc = new SUNCRMDataContext(connectionString_api))
                {
                    _dc.CommandTimeout = 180;

                    pMsg = "";
                    _rtnList = _dc.SUNCRM_GetUsr(wActionCode).ToList();
                    pMsg = "OK";

                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUNCRM_GetUsr", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<SUNCRM_GetAgentCodeInResult> SUNCRM_GetAgentCodeIn(string pAgentCode, string pUsrId, ref string pMsg)
        {
            List<SUNCRM_GetAgentCodeInResult> _rtnList = new List<SUNCRM_GetAgentCodeInResult>();
            try
            {
                using (SUNCRMDataContext _dc = new SUNCRMDataContext(connectionString_api))
                {
                    _dc.CommandTimeout = 180;

                    pMsg = "";
                    _rtnList = _dc.SUNCRM_GetAgentCodeIn(pAgentCode, pUsrId,"Y").ToList();
                    pMsg = "OK";

                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUNCRM_GetAgentCodeIn", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<SUNCRM_GetAgentProfileResult> SUNCRM_GetAgentProfile(string pAgentCodeIn, ref string pMsg)
        {
            List<SUNCRM_GetAgentProfileResult> _rtnList = new List<SUNCRM_GetAgentProfileResult>();
            try
            {
                using (SUNCRMDataContext _dc = new SUNCRMDataContext(connectionString_api))
                {
                    _dc.CommandTimeout = 180;

                    pMsg = "";
                    _rtnList = _dc.SUNCRM_GetAgentProfile(pAgentCodeIn).ToList();
                    pMsg = "OK";

                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUNCRM_GetAgentCodeIn", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<SUNCRM_GetAgentFollowResult> SUNCRM_GetAgentFollow(string pAgentCodeIn, ref string pMsg)
        {
            List<SUNCRM_GetAgentFollowResult> _rtnList = new List<SUNCRM_GetAgentFollowResult>();
            try
            {
                using (SUNCRMDataContext _dc = new SUNCRMDataContext(connectionString_api))
                {
                    _dc.CommandTimeout = 180;

                    pMsg = "";
                    _rtnList = _dc.SUNCRM_GetAgentFollow(pAgentCodeIn).ToList();
                    pMsg = "OK";

                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUNCRM_GetAgentFollow", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<SUNCRM_GetAgentImageResult> SUNCRM_GetAgentImage(string pAgentCodeIn, ref string pMsg)
        {
            List<SUNCRM_GetAgentImageResult> _rtnList = new List<SUNCRM_GetAgentImageResult>();
            try
            {
                using (SUNCRMDataContext _dc = new SUNCRMDataContext(connectionString_api))
                {
                    _dc.CommandTimeout = 180;

                    pMsg = "";
                    _rtnList = _dc.SUNCRM_GetAgentImage(pAgentCodeIn).ToList();
                    pMsg = "OK";

                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUNCRM_GetAgentImage", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<SUNCRM_GetAgentPerformanceResult> SUNCRM_GetAgentPerformance(string pAgentCodeIn, ref string pMsg)
        {
            List<SUNCRM_GetAgentPerformanceResult> _rtnList = new List<SUNCRM_GetAgentPerformanceResult>();
            try
            {
                using (SUNCRMDataContext _dc = new SUNCRMDataContext(connectionString_api))
                {
                    _dc.CommandTimeout = 180;

                    pMsg = "";
                    _rtnList = _dc.SUNCRM_GetAgentPerformance(pAgentCodeIn).ToList();
                    pMsg = "OK";

                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUNCRM_GetAgentPerformance", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<SUNCRM_GetAgentPerformance_RollingResult> SUNCRM_GetAgentPerformance_Rolling(string pAgentCodeIn, string pAgentTypeAP, ref string pMsg)
        {
            List<SUNCRM_GetAgentPerformance_RollingResult> _rtnList = new List<SUNCRM_GetAgentPerformance_RollingResult>();
            try
            {
                using (SUNCRMDataContext _dc = new SUNCRMDataContext(connectionString_api))
                {
                    _dc.CommandTimeout = 180;

                    pMsg = "";
                    _rtnList = _dc.SUNCRM_GetAgentPerformance_Rolling(pAgentCodeIn, pAgentTypeAP).ToList();
                    pMsg = "OK";

                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUNCRM_GetAgentPerformance_Rolling", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<SUNCRM_GetAgentCreditResult> SUNCRM_GetAgentCredit(string pAgentCodeIn, ref string pMsg)
        {
            List<SUNCRM_GetAgentCreditResult> _rtnList = new List<SUNCRM_GetAgentCreditResult>();
            try
            {
                using (SUNCRMDataContext _dc = new SUNCRMDataContext(connectionString_api))
                {
                    _dc.CommandTimeout = 180;

                    pMsg = "";
                    _rtnList = _dc.SUNCRM_GetAgentCredit(pAgentCodeIn).ToList();
                    pMsg = "OK";

                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUNCRM_GetAgentCredit", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<SUNCRM_GetAgentCredit_tagsResult> SUNCRM_GetAgentCredit_tags(string pAgentCodeIn, ref string pMsg)
        {
            List<SUNCRM_GetAgentCredit_tagsResult> _rtnList = new List<SUNCRM_GetAgentCredit_tagsResult>();
            try
            {
                using (SUNCRMDataContext _dc = new SUNCRMDataContext(connectionString_api))
                {
                    _dc.CommandTimeout = 180;

                    pMsg = "";
                    _rtnList = _dc.SUNCRM_GetAgentCredit_tags(pAgentCodeIn).ToList();
                    pMsg = "OK";

                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUNCRM_GetAgentCredit_tags", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<SUNCRM_GetAgentCheckInResult> SUNCRM_GetAgentCheckIn(string pAgentCodeIn, ref string pMsg)
        {
            List<SUNCRM_GetAgentCheckInResult> _rtnList = new List<SUNCRM_GetAgentCheckInResult>();
            try
            {
                using (SUNCRMDataContext _dc = new SUNCRMDataContext(connectionString_api))
                {
                    _dc.CommandTimeout = 180;

                    pMsg = "";
                    _rtnList = _dc.SUNCRM_GetAgentCheckIn(pAgentCodeIn).ToList();
                    pMsg = "OK";

                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUNCRM_GetAgentCheckIn", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<SUNCRM_GetAgentCheckIn_tagsResult> SUNCRM_GetAgentCheckIn_tags(string pAgentCodeIn, ref string pMsg)
        {
            List<SUNCRM_GetAgentCheckIn_tagsResult> _rtnList = new List<SUNCRM_GetAgentCheckIn_tagsResult>();
            try
            {
                using (SUNCRMDataContext _dc = new SUNCRMDataContext(connectionString_api))
                {
                    _dc.CommandTimeout = 180;

                    pMsg = "";
                    _rtnList = _dc.SUNCRM_GetAgentCheckIn_tags(pAgentCodeIn).ToList();
                    pMsg = "OK";

                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUNCRM_GetAgentCheckIn_tags", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<SUNCRM_GetAgentGamingProductsResult> SUNCRM_GetAgentGamingProducts(string pAgentCodeIn, ref string pMsg)
        {
            List<SUNCRM_GetAgentGamingProductsResult> _rtnList = new List<SUNCRM_GetAgentGamingProductsResult>();
            try
            {
                using (SUNCRMDataContext _dc = new SUNCRMDataContext(connectionString_api))
                {
                    _dc.CommandTimeout = 180;

                    pMsg = "";
                    _rtnList = _dc.SUNCRM_GetAgentGamingProducts(pAgentCodeIn).ToList();
                    pMsg = "OK";

                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUNCRM_GetAgentGamingProducts", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<SUNCRM_GetAgentRollingDtlResult> SUNCRM_GetAgentRollingDtl(string pAgentCodeIn, ref string pMsg)
        {
            List<SUNCRM_GetAgentRollingDtlResult> _rtnList = new List<SUNCRM_GetAgentRollingDtlResult>();
            try
            {
                using (SUNCRMDataContext _dc = new SUNCRMDataContext(connectionString_api))
                {
                    _dc.CommandTimeout = 180;

                    pMsg = "";
                    _rtnList = _dc.SUNCRM_GetAgentRollingDtl(pAgentCodeIn).ToList();
                    pMsg = "OK";

                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUNCRM_GetAgentRollingDtl", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<SUNCRM_GetAgentWinLossDtlResult> SUNCRM_GetAgentWinLossDtl(string pAgentCodeIn, ref string pMsg)
        {
            List<SUNCRM_GetAgentWinLossDtlResult> _rtnList = new List<SUNCRM_GetAgentWinLossDtlResult>();
            try
            {
                using (SUNCRMDataContext _dc = new SUNCRMDataContext(connectionString_api))
                {
                    _dc.CommandTimeout = 180;

                    pMsg = "";
                    _rtnList = _dc.SUNCRM_GetAgentWinLossDtl(pAgentCodeIn).ToList();
                    pMsg = "OK";

                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUNCRM_GetAgentWinLossDtl", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<SUNCRM_GetAgentType_tagsResult> SUNCRM_GetAgentType_tags(string pAgentCodeIn, ref string pMsg)
        {
            List<SUNCRM_GetAgentType_tagsResult> _rtnList = new List<SUNCRM_GetAgentType_tagsResult>();
            try
            {
                using (SUNCRMDataContext _dc = new SUNCRMDataContext(connectionString_api))
                {
                    _dc.CommandTimeout = 180;

                    pMsg = "";
                    _rtnList = _dc.SUNCRM_GetAgentType_tags(pAgentCodeIn).ToList();
                    pMsg = "OK";

                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUNCRM_GetAgentType_tags", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<SUNCRM_GetAgentExpensesResult> SUNCRM_GetAgentExpenses(string pAgentCodeIn, ref string pMsg)
        {
            List<SUNCRM_GetAgentExpensesResult> _rtnList = new List<SUNCRM_GetAgentExpensesResult>();
            try
            {
                using (SUNCRMDataContext _dc = new SUNCRMDataContext(connectionString_api))
                {
                    _dc.CommandTimeout = 180;

                    pMsg = "";
                    _rtnList = _dc.SUNCRM_GetAgentExpenses(pAgentCodeIn).ToList();
                    pMsg = "OK";

                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUNCRM_GetAgentExpenses", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<SUNCRM_GetAgentLastActivityResult> SUNCRM_GetAgentLastActivity(string pAgentCodeIn, ref string pMsg)
        {
            List<SUNCRM_GetAgentLastActivityResult> _rtnList = new List<SUNCRM_GetAgentLastActivityResult>();
            try
            {
                using (SUNCRMDataContext _dc = new SUNCRMDataContext(connectionString_api))
                {
                    _dc.CommandTimeout = 180;

                    pMsg = "";
                    _rtnList = _dc.SUNCRM_GetAgentLastActivity(pAgentCodeIn).ToList();
                    pMsg = "OK";

                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUNCRM_GetAgentLastActivity", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<SUNCRM_GetAgentCheckinActivitiesResult> SUNCRM_GetAgentCheckinActivities(string pAgentCodeIn, ref string pMsg)
        {
            List<SUNCRM_GetAgentCheckinActivitiesResult> _rtnList = new List<SUNCRM_GetAgentCheckinActivitiesResult>();
            try
            {
                using (SUNCRMDataContext _dc = new SUNCRMDataContext(connectionString_api))
                {
                    _dc.CommandTimeout = 180;

                    pMsg = "";
                    _rtnList = _dc.SUNCRM_GetAgentCheckinActivities(pAgentCodeIn).ToList();
                    pMsg = "OK";

                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUNCRM_GetAgentCheckinActivities", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<SUNCRM_GetAgentCheckinActivitiesDtlResult> SUNCRM_GetAgentCheckinActivitiesDtl(string pAgentCodeIn, ref string pMsg)
        {
            List<SUNCRM_GetAgentCheckinActivitiesDtlResult> _rtnList = new List<SUNCRM_GetAgentCheckinActivitiesDtlResult>();
            try
            {
                using (SUNCRMDataContext _dc = new SUNCRMDataContext(connectionString_api))
                {
                    _dc.CommandTimeout = 180;

                    pMsg = "";
                    _rtnList = _dc.SUNCRM_GetAgentCheckinActivitiesDtl(pAgentCodeIn).ToList();
                    pMsg = "OK";

                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUNCRM_GetAgentCheckinActivitiesDtl", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<SUNCRM_GetAgentFavoriteVIPHotelResult> SUNCRM_GetAgentFavoriteVIPHotel(string pAgentCodeIn, ref string pMsg)
        {
            List<SUNCRM_GetAgentFavoriteVIPHotelResult> _rtnList = new List<SUNCRM_GetAgentFavoriteVIPHotelResult>();
            try
            {
                using (SUNCRMDataContext _dc = new SUNCRMDataContext(connectionString_api))
                {
                    _dc.CommandTimeout = 180;

                    pMsg = "";
                    _rtnList = _dc.SUNCRM_GetAgentFavoriteVIPHotel(pAgentCodeIn).ToList();
                    pMsg = "OK";

                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUNCRM_GetAgentFavoriteVIPHotel", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<SUNCRM_GetAgentTreeViewResult> SUNCRM_GetAgentTreeView(string pAgentCodeIn, ref string pMsg)
        {
            List<SUNCRM_GetAgentTreeViewResult> _rtnList = new List<SUNCRM_GetAgentTreeViewResult>();
            try
            {
                using (SUNCRMDataContext _dc = new SUNCRMDataContext(connectionString_api))
                {
                    _dc.CommandTimeout = 180;

                    pMsg = "";
                    _rtnList = _dc.SUNCRM_GetAgentTreeView(pAgentCodeIn).ToList();
                    pMsg = "OK";

                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUNCRM_GetAgentTreeView", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<SUNCRM_GetAgentPreferenceAndInterestResult> SUNCRM_GetAgentPreferenceAndInterest(string pAgentCodeIn, ref string pMsg)
        {
            List<SUNCRM_GetAgentPreferenceAndInterestResult> _rtnList = new List<SUNCRM_GetAgentPreferenceAndInterestResult>();
            try
            {
                using (SUNCRMDataContext _dc = new SUNCRMDataContext(connectionString_api))
                {
                    _dc.CommandTimeout = 180;

                    pMsg = "";
                    _rtnList = _dc.SUNCRM_GetAgentPreferenceAndInterest(pAgentCodeIn).ToList();
                    pMsg = "OK";

                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUNCRM_GetAgentPreferenceAndInterest", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<SUNCRM_GetAgentScheduleResult> SUNCRM_GetAgentSchedule(string pAgentCodeIn, ref string pMsg)
        {
            List<SUNCRM_GetAgentScheduleResult> _rtnList = new List<SUNCRM_GetAgentScheduleResult>();
            try
            {
                using (SUNCRMDataContext _dc = new SUNCRMDataContext(connectionString_api))
                {
                    _dc.CommandTimeout = 180;

                    pMsg = "";
                    _rtnList = _dc.SUNCRM_GetAgentSchedule(pAgentCodeIn).ToList();
                    pMsg = "OK";

                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUNCRM_GetAgentSchedule", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<SUNCRM_GetAgentCommentResult> SUNCRM_GetAgentComment(string pAgentCodeIn, string pType, ref string pMsg)
        {
            List<SUNCRM_GetAgentCommentResult> _rtnList = new List<SUNCRM_GetAgentCommentResult>();
            try
            {
                using (SUNCRMDataContext _dc = new SUNCRMDataContext(connectionString_api))
                {
                    _dc.CommandTimeout = 180;

                    pMsg = "";
                    _rtnList = _dc.SUNCRM_GetAgentComment(pAgentCodeIn, pType).ToList();
                    pMsg = "OK";

                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUNCRM_GetAgentComment", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<SUNCRM_GetAgentMeetUpResult> SUNCRM_GetAgentMeetUp(string pAgentCodeIn, ref string pMsg)
        {
            List<SUNCRM_GetAgentMeetUpResult> _rtnList = new List<SUNCRM_GetAgentMeetUpResult>();
            try
            {
                using (SUNCRMDataContext _dc = new SUNCRMDataContext(connectionString_api))
                {
                    _dc.CommandTimeout = 180;

                    pMsg = "";
                    _rtnList = _dc.SUNCRM_GetAgentMeetUp(pAgentCodeIn).ToList();
                    pMsg = "OK";

                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUNCRM_GetAgentMeetUp", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<SUNCRM_GetAgentMeetUpDtlResult> SUNCRM_GetAgentMeetUpDtl(string pAgentCodeIn, ref string pMsg)
        {
            List<SUNCRM_GetAgentMeetUpDtlResult> _rtnList = new List<SUNCRM_GetAgentMeetUpDtlResult>();
            try
            {
                using (SUNCRMDataContext _dc = new SUNCRMDataContext(connectionString_api))
                {
                    _dc.CommandTimeout = 180;

                    pMsg = "";
                    _rtnList = _dc.SUNCRM_GetAgentMeetUpDtl(pAgentCodeIn).ToList();
                    pMsg = "OK";

                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUNCRM_GetAgentMeetUpDtl", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        /// <summary>
        /// Please replace SUNCRM_GetAgentMeetUp later
        /// </summary>
        /// <param name="pAgentCodeIn"></param>
        /// <param name="pMsg"></param>
        /// <returns></returns>
        public List<SUNCRM_GetAgentMeetUpV2Result> SUNCRM_GetAgentMeetUpV2(string pAgentCodeIn, ref string pMsg)
        {
            List<SUNCRM_GetAgentMeetUpV2Result> _rtnList = new List<SUNCRM_GetAgentMeetUpV2Result>();
            try
            {
                using (SUNCRMDataContext _dc = new SUNCRMDataContext(connectionString_api))
                {
                    _dc.CommandTimeout = 180;

                    pMsg = "";
                    _rtnList = _dc.SUNCRM_GetAgentMeetUpV2(pAgentCodeIn).ToList();
                    pMsg = "OK";

                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUNCRM_GetAgentMeetUpV2", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<SUNCRM_GetCRMContactResult> SUNCRM_GetCRMContact(string pAgentCodeIn, ref string pMsg)
        {
            List<SUNCRM_GetCRMContactResult> _rtnList = new List<SUNCRM_GetCRMContactResult>();
            try
            {
                using (SUNCRMDataContext _dc = new SUNCRMDataContext(connectionString_api))
                {
                    _dc.CommandTimeout = 180;

                    pMsg = "";
                    _rtnList = _dc.SUNCRM_GetCRMContact(pAgentCodeIn).ToList();
                    pMsg = "OK";

                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUNCRM_GetCRMContact", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }


        public List<SUNCRM_GetAgentShoppingRecordResult> SUNCRM_GetAgentShoppingRecord(string pAgentCodeIn, ref string pMsg)
        {
            List<SUNCRM_GetAgentShoppingRecordResult> _rtnList = new List<SUNCRM_GetAgentShoppingRecordResult>();
            try
            {
                using (SUNCRMDataContext _dc = new SUNCRMDataContext(connectionString_api))
                {
                    _dc.CommandTimeout = 180;

                    pMsg = "";
                    _rtnList = _dc.SUNCRM_GetAgentShoppingRecord(pAgentCodeIn, "zh-TW").ToList();
                    pMsg = "OK";

                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUNCRM_GetAgentShoppingRecord", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<SetUserEnquiryLogResult> SetUserEnquiryLog(List<Share.Models.UserEnquiryLogModel> pLst, char? pActionType, int? pMainCompNo, string pNonceToken, ref int? pErrCode, ref string pMsg)
        {
            List<SetUserEnquiryLogResult> _rtnLst = null;
            try
            {
                using (SUNCRMDataContext _dc = new SUNCRMDataContext(connectionString))
                {
                    _dc.CommandTimeout = 180;
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<Share.Models.UserEnquiryLogModel>(pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetUserEnquiryLog(pXML, pActionType, pMainCompNo, pNonceToken, ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode))
                {
                    pMsg = "OK";
                }
                return _rtnLst;
            }
            catch (System.Exception _ex)
            {
                pMsg = _ex.Message;
                //AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SUNCRM_GetAgentPreferenceAndInterestV2_MasterResult> SUNCRM_GetAgentPreferenceAndInterestV2_Master(ref string pMsg)
        {
            List<SUNCRM_GetAgentPreferenceAndInterestV2_MasterResult> _rtnList = new List<SUNCRM_GetAgentPreferenceAndInterestV2_MasterResult>();
            try
            {
                using (SUNCRMDataContext _dc = new SUNCRMDataContext(connectionString_api))
                {
                    _dc.CommandTimeout = 180;

                    pMsg = "";
                    _rtnList = _dc.SUNCRM_GetAgentPreferenceAndInterestV2_Master().ToList();
                    pMsg = "OK";
                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUNCRM_GetAgentPreferenceAndInterestV2_Master", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<SUNCRM_GetAgentPreferenceAndInterestV2_DetailsResult> SUNCRM_GetAgentPreferenceAndInterestV2_Details(string pAgentCodeIn, ref string pMsg)
        {
            List<SUNCRM_GetAgentPreferenceAndInterestV2_DetailsResult> _rtnList = new List<SUNCRM_GetAgentPreferenceAndInterestV2_DetailsResult>();
            try
            {
                using (SUNCRMDataContext _dc = new SUNCRMDataContext(connectionString_api))
                {
                    _dc.CommandTimeout = 180;

                    pMsg = "";
                    _rtnList = _dc.SUNCRM_GetAgentPreferenceAndInterestV2_Details(pAgentCodeIn).ToList();
                    pMsg = "OK";
                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUNCRM_GetAgentPreferenceAndInterestV2_Details", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<SUNCRM_GetAgentScheduleByDateResult> SUNCRM_GetAgentScheduleByDate(string pAgentCodeIn, DateTime pFmDate, DateTime pToDate, ref int? pErrCode, ref string pMsg)
        {
            List<SUNCRM_GetAgentScheduleByDateResult> _rtnList = new List<SUNCRM_GetAgentScheduleByDateResult>();
            try
            {
                using (SUNCRMDataContext _dc = new SUNCRMDataContext(connectionString_api))
                {
                    _dc.CommandTimeout = 180;

                    _rtnList = _dc.SUNCRM_GetAgentScheduleByDate(pAgentCodeIn, pFmDate, pToDate, ref pErrCode, ref pMsg).ToList();

                    if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode))
                    {
                        pMsg = "OK";
                    }
                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUNCRM_GetAgentScheduleByDate", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<SUNCRM_GetAgentActivityDateResult> SUNCRM_GetAgentActivityDate(string pAgentCodeIn, DateTime pDate, ref int? pErrCode, ref string pMsg)
        {
            List<SUNCRM_GetAgentActivityDateResult> _rtnList = new List<SUNCRM_GetAgentActivityDateResult>();
            try
            {
                using (SUNCRMDataContext _dc = new SUNCRMDataContext(connectionString_api))
                {
                    _dc.CommandTimeout = 180;

                    _rtnList = _dc.SUNCRM_GetAgentActivityDate(pAgentCodeIn, pDate, ref pErrCode, ref pMsg).ToList();

                    if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode))
                    {
                    }
                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUNCRM_GetAgentActivityDate", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public SUNCRM_GetIsAgentFollowResult SUNCRM_GetIsAgentFollow(string pADAccount, string pAgentCodeIn, ref string pMsg)
        {
            SUNCRM_GetIsAgentFollowResult _rtn = new SUNCRM_GetIsAgentFollowResult();
            try
            {
                using (SUNCRMDataContext _dc = new SUNCRMDataContext(connectionString_api))
                {
                    _dc.CommandTimeout = 180;
                    _rtn = _dc.SUNCRM_GetIsAgentFollow(pADAccount, pAgentCodeIn).FirstOrDefault();
                }
                pMsg = "OK";
                return _rtn;
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUNCRM_GetIsAgentFollow", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<SUNCRM_GetAgentCreditHistoryResult> SUNCRM_GetAgentCreditHistory(string pAgentCodeIn, ref string pMsg)
        {
            List<SUNCRM_GetAgentCreditHistoryResult> _rtnList = new List<SUNCRM_GetAgentCreditHistoryResult>();
            try
            {
                using (SUNCRMDataContext _dc = new SUNCRMDataContext(connectionString_api))
                {
                    _dc.CommandTimeout = 180;

                    pMsg = "";
                    _rtnList = _dc.SUNCRM_GetAgentCreditHistory(pAgentCodeIn).ToList();
                    pMsg = "OK";

                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUNCRM_GetAgentCreditHistory", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<SUNCRM_GetAgentCreditHistoryPresetResult> SUNCRM_GetAgentCreditHistoryPreset(string pAgentCodeIn, ref string pMsg)
        {
            List<SUNCRM_GetAgentCreditHistoryPresetResult> _rtnList = new List<SUNCRM_GetAgentCreditHistoryPresetResult>();
            try
            {
                using (SUNCRMDataContext _dc = new SUNCRMDataContext(connectionString_api))
                {
                    _dc.CommandTimeout = 180;

                    pMsg = "";
                    _rtnList = _dc.SUNCRM_GetAgentCreditHistoryPreset(pAgentCodeIn).ToList();
                    pMsg = "OK";

                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUNCRM_GetAgentCreditHistoryPreset", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<SUNCRM_GetAgentListForSMSResult> SUNCRM_GetAgentListForSMS(string pAgentCode, string pUsrId, string pIsAllowWildcardSearch, ref string pMsg)
        {
            List<SUNCRM_GetAgentListForSMSResult> _rtnList = new List<SUNCRM_GetAgentListForSMSResult>();
            try
            {
                using (SUNCRMDataContext _dc = new SUNCRMDataContext(connectionString_api))
                {
                    _dc.CommandTimeout = 180;

                    pMsg = "";
                    _rtnList = _dc.SUNCRM_GetAgentListForSMS(pAgentCode, pUsrId, pIsAllowWildcardSearch).ToList();
                    pMsg = "OK";

                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUNCRM_GetAgentListForSMS", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<SUNCRM_GetAgentListForSMS_FollowResult> SUNCRM_GetAgentListForSMS_Follow(string pAgentCode, string pUsrId, string pIsAllowWildcardSearch, ref string pMsg)
        {
            List<SUNCRM_GetAgentListForSMS_FollowResult> _rtnList = new List<SUNCRM_GetAgentListForSMS_FollowResult>();
            try
            {
                using (SUNCRMDataContext _dc = new SUNCRMDataContext(connectionString_api))
                {
                    _dc.CommandTimeout = 180;

                    pMsg = "";
                    _rtnList = _dc.SUNCRM_GetAgentListForSMS_Follow(pAgentCode, pUsrId, pIsAllowWildcardSearch).ToList();
                    pMsg = "OK";

                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUNCRM_GetAgentListForSMS_Follow", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<SUNCRM_GetAgentListForSMS_LabelResult> SUNCRM_GetAgentListForSMS_Label(string pAgentCode, string pUsrId, string pIsAllowWildcardSearch, ref string pMsg)
        {
            List<SUNCRM_GetAgentListForSMS_LabelResult> _rtnList = new List<SUNCRM_GetAgentListForSMS_LabelResult>();
            try
            {
                using (SUNCRMDataContext _dc = new SUNCRMDataContext(connectionString_api))
                {
                    _dc.CommandTimeout = 180;

                    pMsg = "";
                    _rtnList = _dc.SUNCRM_GetAgentListForSMS_Label(pAgentCode, pUsrId, pIsAllowWildcardSearch).ToList();
                    pMsg = "OK";

                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUNCRM_GetAgentListForSMS_Label", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<SUNCRM_GetAgentListForSMS_CreditResult> SUNCRM_GetAgentListForSMS_Credit(string pType, string pSearchKeyword, string pUsrId, string pIsAllowWildcardSearch, ref string pMsg)
        {
            List<SUNCRM_GetAgentListForSMS_CreditResult> _rtnList = new List<SUNCRM_GetAgentListForSMS_CreditResult>();
            try
            {
                using (SUNCRMDataContext _dc = new SUNCRMDataContext(connectionString_api))
                {
                    _dc.CommandTimeout = 180;
                    pMsg = "";
                    _rtnList = _dc.SUNCRM_GetAgentListForSMS_Credit(pType, pSearchKeyword, pUsrId, pIsAllowWildcardSearch).ToList();
                    pMsg = "OK";
                }

            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUNCRM_GetAgentListForSMS_Credit", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public SUNCRM_GetAgentCreditV2Result SUNCRM_GetAgentCreditV2(string pAgentCodeIn, ref string pMsg)
        {
            SUNCRM_GetAgentCreditV2Result _rtn = new SUNCRM_GetAgentCreditV2Result();
            try
            {
                using (SUNCRMDataContext _dc = new SUNCRMDataContext(connectionString_api))
                {
                    _dc.CommandTimeout = 180;

                    pMsg = "";
                    _rtn = _dc.SUNCRM_GetAgentCreditV2(pAgentCodeIn).FirstOrDefault();
                    pMsg = "OK";

                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUNCRM_GetAgentCreditV2", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<SUNCRM_GetAgentCreditV2MthDtlResult> SUNCRM_GetAgentCreditV2MthDtl(string pAgentCodeIn, ref string pMsg)
        {
            List<SUNCRM_GetAgentCreditV2MthDtlResult> _rtn = new List<SUNCRM_GetAgentCreditV2MthDtlResult>();
            try
            {
                using (SUNCRMDataContext _dc = new SUNCRMDataContext(connectionString_api))
                {
                    _dc.CommandTimeout = 180;

                    pMsg = "";
                    _rtn = _dc.SUNCRM_GetAgentCreditV2MthDtl(pAgentCodeIn).ToList();
                    pMsg = "OK";

                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUNCRM_GetAgentCreditV2MthDtl", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<SUNCRM_GetAgentPerformanceV2Result> SUNCRM_GetAgentPerformanceV2(string pAgentCodeIn, ref string pMsg)
        {
            List<SUNCRM_GetAgentPerformanceV2Result> _rtnList = new List<SUNCRM_GetAgentPerformanceV2Result>();
            try
            {
                using (SUNCRMDataContext _dc = new SUNCRMDataContext(connectionString_api))
                {
                    _dc.CommandTimeout = 180;
                    pMsg = "";
                    _rtnList = _dc.SUNCRM_GetAgentPerformanceV2(pAgentCodeIn).ToList();
                    pMsg = "OK";

                }

            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUNCRM_GetAgentPerformanceV2", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }
        public List<SUNCRM_GetAgentSavingHistoryResult> SUNCRM_GetAgentSavingHistory(string pAgentCodeIn, int? pTop, ref string pMsg)
        {
            List<SUNCRM_GetAgentSavingHistoryResult> _rtnList = new List<SUNCRM_GetAgentSavingHistoryResult>();
            try
            {
                using (SUNCRMDataContext _dc = new SUNCRMDataContext(connectionString_api))
                {
                    _dc.CommandTimeout = 180;
                    pMsg = "";
                    _rtnList = _dc.SUNCRM_GetAgentSavingHistory(pAgentCodeIn, pTop).ToList();
                    pMsg = "OK";
                }
            }
            catch (Exception _ex)
            {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SUNCRM_GetAgentSavingHistory", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }




    }
}