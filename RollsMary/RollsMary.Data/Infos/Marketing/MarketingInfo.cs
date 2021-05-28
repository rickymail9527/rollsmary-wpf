using AcsFabric.Data.Helper;
using RollsMary.Data.DataContext.MarketingContext;
using RollsMary.Data.RequestModels;
using RollsMary.Data.RequestModels.Marketing;
using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Xml.Linq;

namespace RollsMary.Data.Infos.Marketing {
    public class MarketingInfo {
        private string connectionString = RollsMary.Data.Properties.Settings.Default.RollsMaryConnectionString;
        private string RptconnectionString = RollsMary.Data.Properties.Settings.Default.RollsMaryRptConnectionString;
        private string SUNERPRptconnectionString = RollsMary.Data.Properties.Settings.Default.SUNERPRptConnectionString;



        public List<GetAgent_MDMonthlyReportResult> GetAgent_MDMonthlyReport(GetAgent_MDMonthlyReportRt pRt, ref string pMsg) {
            List<GetAgent_MDMonthlyReportResult> _rtnList = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(RptconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    //XElement pXML = null;
                    //string _pXMLStr = Transform.ToXML<object>(pRt.pXMLOperate).InnerXml;
                    //pXML = XElement.Parse(_pXMLStr);
                    _rtnList = _dc.GetAgent_MDMonthlyReport(pRt.pYearMth, null).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgent_MDMonthlyReport", _ex);
                throw new Exception(_ex.Message);
            }
        }

        //2021-05-27 kim
        public GetAgentByAgentCode_UserControl_MDResult GetAgentByAgentCodeUC_MD(GetAgentByAgentCodeUCRt_MD pRt, ref string pMsg) {
            GetAgentByAgentCode_UserControl_MDResult _rtn = null;

            try {
                using (MarketingDataContext _dc = new MarketingDataContext(RptconnectionString)) {
                    _rtn = _dc.GetAgentByAgentCode_UserControl_MD(pRt.pLineGrp, pRt.pAgentCode, pRt.pAgentCodeIn, pRt.bMainCompNo,
                            pRt.pUserRid, pRt.pIncludeTerminate, pRt.pLocation).FirstOrDefault();
                }
                pMsg = "OK";
                return _rtn;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentByAgentCodeUC_MD", _ex);
                throw new Exception(_ex.Message);
            }
        }


        public List<GetTeam_MDMonthlyReportResult> GetTeam_MDMonthlyReport(GetTeam_MDMonthlyReportRt pRt, ref string pMsg) {
            List<GetTeam_MDMonthlyReportResult> _rtnList = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(RptconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetTeam_MDMonthlyReport(pRt.pYearMth).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetTeam_MDMonthlyReport", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetTeamTarget_MDMonthlyReportResult> GetTeamTarget_MDMonthlyReport(GetTeamTarget_MDMonthlyReportRt pRt, ref string pMsg) {
            List<GetTeamTarget_MDMonthlyReportResult> _rtnList = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(RptconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    //XElement pXML = null;
                    //string _pXMLStr = Transform.ToXML<object>(pRt.pXMLOperate).InnerXml;
                    //pXML = XElement.Parse(_pXMLStr);
                    _rtnList = _dc.GetTeamTarget_MDMonthlyReport(pRt.pYearMth, null).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetTeamTarget_MDMonthlyReport", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetTeamRolling_MDMonthlyReportResult> GetTeamRolling_MDMonthlyReport(GetTeamRolling_MDMonthlyReportRt pRt, ref string pMsg) {
            List<GetTeamRolling_MDMonthlyReportResult> _rtnList = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(RptconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    //XElement pXML = null;
                    //string _pXMLStr = Transform.ToXML<object>(pRt.pXMLOperate).InnerXml;
                    //pXML = XElement.Parse(_pXMLStr);
                    _rtnList = _dc.GetTeamRolling_MDMonthlyReport(pRt.pYearMth, null).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetTeamRolling_MDMonthlyReport", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetMDWinLossInfoResult> GetMDWinLossInfo(GetMDWinLossInfoRt pRt, ref string pMsg) {
            List<GetMDWinLossInfoResult> _rtnList = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(RptconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    _rtnList = _dc.GetMDWinLossInfo(pRt.pAgentCodeIn, pRt.pShowSubLevel).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetMDWinLossInfo", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetMDWinLossMthDtlResult> GetMDWinLossMthDtl(GetMDWinLossInfoRt pRt, ref string pMsg) {
            List<GetMDWinLossMthDtlResult> _rtnList = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(RptconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    _rtnList = _dc.GetMDWinLossMthDtl(pRt.pAgentCodeIn, pRt.pShowSubLevel).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetMDWinLossMthDtl", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetMDAgentCredit_AgentCodeInResult> GetMDAgentCredit_AgentCodeIn(GetMDAgentCredit_AgentCodeInRt pRt, ref string pMsg) {
            List<GetMDAgentCredit_AgentCodeInResult> _rtnList = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(RptconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    _rtnList = _dc.GetMDAgentCredit_AgentCodeIn(pRt.pAgentCodeIn, pRt.pLineGrp, pRt.bSort, pRt.bPageNum, pRt.bPageSize).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetMDAgentCredit_AgentCodeIn", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetAgentMDResult> GetAgentMD(GetAgentMDRt pRt, ref string pMsg) {
            List<GetAgentMDResult> _rtnList = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(RptconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    _rtnList = _dc.GetAgentMD(pRt.pAgentCodeIn, pRt.pStatus).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentMD", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SetAgentFollowInfoByDateResult> SetAgentFollowInfoByDate(SetAgentFollowInfoByDateRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetAgentFollowInfoByDateResult> _rtnList = new List<SetAgentFollowInfoByDateResult>();
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetAgentFollowByIsCommResult>(pRt.pData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);

                    _rtnList = _dc.SetAgentFollowInfoByDate(pXML, pRt.bMainCompNo, null, pRt.pUpdBy, ref pErrCode, ref pMsg).ToList();
                    if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                        pMsg = "OK";
                    }
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetAgentFollowInfo", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<SetAgentMDResult> SetAgentMD(SetAgentMDRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                List<SetAgentMDResult> _rtnList = new List<SetAgentMDResult>();
                using (MarketingDataContext _dc = new MarketingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetAgentMDResult>(pRt.pData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnList = _dc.SetAgentMD(pXML, pRt.bMainCompNo, ref pErrCode, ref pMsg).ToList();
                    if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                        pMsg = "OK";
                    }
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetGroupMarkerSet", _ex);
                throw new Exception(_ex.Message);
            }
        }


        #region "Trip行程管理"
        public List<GetTripListResult> GetTripList(GetTripListRt pRt, ref string pMsg) {
            List<GetTripListResult> _rtnList = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(RptconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetTripList(pRt.pAgentCodeIn, pRt.pTripTitle, pRt.pLocationGrp, pRt.pStatus, pRt.pFromDateTime, pRt.pToDateTime, pRt.pLineGrp, pRt.bPageNum, pRt.bPageSize).ToList();
                }
                pMsg = "OK";
                return _rtnList;

            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }

        }

        public List<GetTrip_ByRowIDResult> GetTrip_ByRowID(GetByRowIdRt pRt, ref string pMsg) {
            List<GetTrip_ByRowIDResult> _rtnList = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(RptconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetTrip_ByRowID(pRt.RowID).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }

        }

        public List<GetTripDtlLst_ByTripRidResult> GetTripDtlLst_ByTripRid(GetTripDtlLst_ByTripRidRt pRt, ref string pMsg) {
            List<GetTripDtlLst_ByTripRidResult> _rtnList = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(RptconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetTripDtlLst_ByTripRid(pRt.pTripRid).ToList();
                }
                pMsg = "OK";
                return _rtnList;

            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public void SetProcessTrip(SetProcessTripRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement _tripXML = null;
                    XElement _tripDtlXML = null;
                    string _tripXMLStr = Transform.ToXML<GetTrip_ByRowIDResult>(pRt.pTripData).InnerXml;
                    // string _tripXMLDtlStr = Transform.ToXML<GetTripDtlLst_ByTripRidResult>(pRt.pTripDtlListData).InnerXml;
                    _tripXML = XElement.Parse(_tripXMLStr);
                    _dc.SetProcessTrip(_tripXML, pRt.bMainCompNo, 0, pRt.bNonceToken, 'N', ref pErrCode, ref pMsg);
                }

            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public void SetTripDtl(SetTripDtlRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement _pXML = null;
                    string _pXMLStr = Transform.ToXML<GetTripDtlResult>(pRt.pTripDtlList).InnerXml;
                    _pXML = XElement.Parse(_pXMLStr);
                    _dc.SetTripDtl(_pXML, pRt.bMainCompNo, 0, pRt.bNonceToken, 'N', ref pErrCode, ref pMsg);
                }

            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetTripDtlResult> GetTripDtl(GetTripDtlRt pRt, ref string pMsg) {
            List<GetTripDtlResult> _rtnList = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(RptconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetTripDtl(pRt.pRowID).ToList();
                }
                pMsg = "OK";
                return _rtnList;

            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        #endregion "Trip行程管理"

        #region "MD客戶數據分析"
        /// <summary>
        /// MD客戶數據分析 取得Top 數據 &  Pie Chart、bar Chart 數據
        /// </summary>
        /// <param name="pRt"></param>
        /// <param name="pMsg"></param>
        /// <returns></returns>
        public List<GetMD_AgentDataAnalysisResult> GetMD_AgentDataAnalysis(GetMD_AgentDataAnalysisRt pRt, ref string pMsg) {
            List<GetMD_AgentDataAnalysisResult> _rtnList = new List<GetMD_AgentDataAnalysisResult>();
            try {
                using (MarketingDataContext _dc = new MarketingDataContext()) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetMD_AgentDataAnalysis(pRt.pUsrRid, pRt.pYearMth, pRt.pLineGrp, pRt.pTabType, pRt.pRole, pRt.pTeamRID).ToList();
                    pMsg = "OK";

                }
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetMD_AgentDataAnalysis", _ex);
                throw new Exception(_ex.Message);
            }
        }
        /// <summary>
        /// MD客戶數據分析 ->轉碼和輸贏數 Bar Chart Data
        /// </summary>
        /// <param name="pRt"></param>
        /// <param name="pMsg"></param>
        /// <returns></returns>
        public List<GetMD_AgentRollingAndWinLossRankResult> GetMD_AgentRollingAndWinLossRank(GetMD_AgentRollingAndWinLossRankRt pRt, ref string pMsg) {
            List<GetMD_AgentRollingAndWinLossRankResult> _rtnList = new List<GetMD_AgentRollingAndWinLossRankResult>();
            try {
                using (MarketingDataContext _dc = new MarketingDataContext()) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetMD_AgentRollingAndWinLossRank(pRt.pUsrRid, pRt.pYearMth, pRt.pLineGrp, pRt.pDataTye, pRt.pIsWin, pRt.pRole, pRt.pTeamRID, pRt.bPageNum, pRt.bPageSize).ToList();
                    pMsg = "OK";
                }
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetMD_AgentRollingAndWinLossRank", _ex);
                throw new Exception(_ex.Message);
            }
        }
        #endregion "MD客戶數據分析"

        public List<GetCalendarInfoList_ByTripRidResult> GetCalendarInfoList_ByTripRid(GetCalendarInfoList_ByTripRidRt pRt, ref string pMsg) {
            List<GetCalendarInfoList_ByTripRidResult> _rtnList = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(RptconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetCalendarInfoList_ByTripRid(pRt.pTripRid, pRt.pFromDate, pRt.pToDate).ToList();
                }
                pMsg = "OK";
                return _rtnList;

            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetTeamList_MarketingResult> GetTeamList_Marketing(GetTeamList_MarketingRt pRt, ref string pMsg) {
            List<GetTeamList_MarketingResult> _rtnList = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(RptconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    _rtnList = _dc.GetTeamList_Marketing(pRt.pTeamName, pRt.pDeptRID, pRt.pDeptCode, pRt.pLineGrp, pRt.pStatus).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetTeamList_Marketing", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetTeamMemberList_MarketingResult> GetTeamMemberList_Marketing(GetTeamMemberList_MarketingRt pRt, ref string pMsg) {
            List<GetTeamMemberList_MarketingResult> _rtnList = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(RptconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    _rtnList = _dc.GetTeamMemberList_Marketing(pRt.pTeamRid, pRt.pYearMth).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetTeamMemberList_Marketing", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<GetMDAgentFollowMovementResult> GetMDAgentFollowMovement(GetMDAgentFollowMovementRt pRt, ref string pMsg) {
            List<GetMDAgentFollowMovementResult> _rtnList = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(RptconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    _rtnList = _dc.GetMDAgentFollowMovement(pRt.pUsrRid, pRt.pLineGrp, pRt.pDeptCode, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetMDAgentFollowMovement", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetMDAgentFollowMovementDtlResult> GetMDAgentFollowMovementDtl(GetMDAgentFollowMovementDtlRt pRt, ref string pMsg) {
            List<GetMDAgentFollowMovementDtlResult> _rtnList = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(RptconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    _rtnList = _dc.GetMDAgentFollowMovementDtl(pRt.pAgentFollowTranRid, pRt.pUsrRid, pRt.pLineGrp, pRt.pIsOnlyAgentFollowMovementDtl).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetMDAgentFollowMovementDtl", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetMDAgentFollowMovement_ByRowIDResult> GetMDAgentFollowMovement_ByRowID(GetMDAgentFollowMovement_ByRowIDRt pRt, ref string pMsg) {
            List<GetMDAgentFollowMovement_ByRowIDResult> _rtnList = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(RptconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    _rtnList = _dc.GetMDAgentFollowMovement_ByRowID(pRt.pAgentFollowMovementRid, pRt.pUsrRid, pRt.pLineGrp).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetMDAgentFollowMovement_ByRowID", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public long SetProcessMDAgentFollowMovement(SetProcessMDAgentFollowMovementRt pRt, ref int? pErrCode, ref string pMsg) {
            long? _rtnRowID = 0;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement _pXML = null;
                    string _pXMLStr = Transform.ToXML<GetMDAgentFollowMovement_ByRowIDResult>(pRt.pLst).InnerXml;
                    _pXML = XElement.Parse(_pXMLStr);
                    _dc.SetProcessMDAgentFollowMovement(_pXML, pRt.bMainCompNo, 0, pRt.bNonceToken, 'Y', ref _rtnRowID, ref pErrCode, ref pMsg);
                }
                return _rtnRowID ?? 0;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public long SetProcessMDAgentFollowMovementDtl(SetProcessMDAgentFollowMovementDtlRt pRt, ref int? pErrCode, ref string pMsg) {
            long? _rtnRowID = 0;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement _pXML = null;
                    XElement _pMainXML = null;
                    string _pMainXMLStr = Transform.ToXML<GetMDAgentFollowMovement_ByRowIDResult>(pRt.pMainLst).InnerXml;
                    _pMainXML = XElement.Parse(_pMainXMLStr);

                    string _pXMLStr = Transform.ToXML<GetMDAgentFollowMovementDtlResult>(pRt.pLst).InnerXml;
                    _pXML = XElement.Parse(_pXMLStr);
                    _dc.SetProcessMDAgentFollowMovementDtl(_pMainXML, _pXML, pRt.bMainCompNo, 0, pRt.bNonceToken, 'Y', ref _rtnRowID, ref pErrCode, ref pMsg);
                }
                return _rtnRowID ?? 0;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetTeamListByUsrIdResult> GetTeamListByUsrId(GetTeamListByUsrIdRt pRt, ref string pMsg) {
            List<GetTeamListByUsrIdResult> _rtnLst = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(RptconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnLst = _dc.GetTeamListByUsrId(pRt.pUsrId).ToList();
                }
                pMsg = "OK";
                return _rtnLst;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetTeamListByUsrId", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetMD_AgentLocationDataAnalysisResult> GetMD_AgentLocationDataAnalysis(GetMD_AgentLocationDataAnalysisRt pRt, ref string pMsg) {
            List<GetMD_AgentLocationDataAnalysisResult> _rtnLst = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(RptconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnLst = _dc.GetMD_AgentLocationDataAnalysis(pRt.pGroupType, pRt.pYearMth).ToList();
                }
                pMsg = "OK";
                return _rtnLst;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetMD_AgentLocationDataAnalysis", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetMD_AgentLocationDataAnalysisDtlResult> GetMD_AgentLocationDataAnalysisDtl(GetMD_AgentLocationDataAnalysisDtlRt pRt, ref string pMsg) {
            List<GetMD_AgentLocationDataAnalysisDtlResult> _rtnLst = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(RptconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnLst = _dc.GetMD_AgentLocationDataAnalysisDtl(pRt.pYearMth).ToList();
                }
                pMsg = "OK";
                return _rtnLst;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetMD_AgentLocationDataAnalysisDtl", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetMDAgentFollowMovementDtl_ImportResult> GetMDAgentFollowMovementDtl_Import(GetMDAgentFollowMovementDtl_ImportRt pRt, ref int? pErrCode, ref string pMsg) {
            List<GetMDAgentFollowMovementDtl_ImportResult> _rtnLst = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(RptconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<Share.Models.AgentFollowImportModel>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);

                    _rtnLst = _dc.GetMDAgentFollowMovementDtl_Import(pXML, pRt.pUsrRid, pRt.pLineGrp, ref pErrCode, ref pMsg).ToList();
                }
                pMsg = "OK";
                return _rtnLst;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetMD_AgentLocationDataAnalysisDtl", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetMD_AgentSpecialIdentityDataAnalysisResult> GetMD_AgentSpecialIdentityDataAnalysis(ref string pMsg) {
            List<GetMD_AgentSpecialIdentityDataAnalysisResult> _rtnLst = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(RptconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtnLst = _dc.GetMD_AgentSpecialIdentityDataAnalysis().ToList();
                }
                pMsg = "OK";
                return _rtnLst;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetMD_AgentSpecialIdentityDataAnalysis", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetMD_AgentDataAnalysis_V2_Top_PlaceInResult> GetMD_AgentDataAnalysis_V2_Top_PlaceIn(GetMD_AgentDataAnalysis_V2Rt rt, ref string pMsg) {
            List<GetMD_AgentDataAnalysis_V2_Top_PlaceInResult> _rtnLst = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(RptconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtnLst = _dc.GetMD_AgentDataAnalysis_V2_Top_PlaceIn(rt.pUsrRid, rt.pYearMonth, rt.pLineGrp, rt.pRole, rt.pTeamRID).ToList();
                }
                pMsg = "OK";
                return _rtnLst;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetMD_AgentDataAnalysis_V2_Top_PlaceIn", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetMD_AgentDataAnalysis_V2_PlaceInResult> GetMD_AgentDataAnalysis_V2_PlaceIn(GetMD_AgentDataAnalysis_V2Rt rt, ref string pMsg) {
            List<GetMD_AgentDataAnalysis_V2_PlaceInResult> _rtnLst = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(RptconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtnLst = _dc.GetMD_AgentDataAnalysis_V2_PlaceIn(rt.pUsrRid, rt.pYearMonth, rt.pLineGrp, rt.pRole, rt.pTeamRID).ToList();
                }
                pMsg = "OK";
                return _rtnLst;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetMD_AgentDataAnalysis_V2_PlaceIn", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetMD_AgentDataAnalysis_V2_Top_AchieveResult> GetMD_AgentDataAnalysis_V2_Top_Achieve(GetMD_AgentDataAnalysis_V2Rt rt, ref string pMsg) {
            List<GetMD_AgentDataAnalysis_V2_Top_AchieveResult> _rtnLst = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(RptconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtnLst = _dc.GetMD_AgentDataAnalysis_V2_Top_Achieve(rt.pUsrRid, rt.pYearMonth, rt.pLineGrp, rt.pRole, rt.pTeamRID).ToList();
                }
                pMsg = "OK";
                return _rtnLst;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetMD_AgentDataAnalysis_V2_Top_Achieve", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetMD_AgentDataAnalysis_V2_AchieveResult> GetMD_AgentDataAnalysis_V2_Achieve(GetMD_AgentDataAnalysis_V2Rt rt, ref string pMsg) {
            List<GetMD_AgentDataAnalysis_V2_AchieveResult> _rtnLst = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(RptconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtnLst = _dc.GetMD_AgentDataAnalysis_V2_Achieve(rt.pUsrRid, rt.pYearMonth, rt.pLineGrp, rt.pRole, rt.pTeamRID).ToList();
                }
                pMsg = "OK";
                return _rtnLst;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetMD_AgentDataAnalysis_V2_Achieve", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetMD_AgentDataAnalysis_V2_MarkerResult> GetMD_AgentDataAnalysis_V2_Marker(GetMD_AgentDataAnalysis_V2Rt rt, ref string pMsg) {
            List<GetMD_AgentDataAnalysis_V2_MarkerResult> _rtnLst = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(RptconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtnLst = _dc.GetMD_AgentDataAnalysis_V2_Marker(rt.pUsrRid, rt.pYearMonth, rt.pLineGrp, rt.pRole, rt.pTeamRID).ToList();
                }
                pMsg = "OK";
                return _rtnLst;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetMD_AgentDataAnalysis_V2_Marker", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetMD_AgentDataAnalysis_V2_Top_MarkerResult> GetMD_AgentDataAnalysis_V2_Top_Marker(GetMD_AgentDataAnalysis_V2Rt rt, ref string pMsg) {
            List<GetMD_AgentDataAnalysis_V2_Top_MarkerResult> _rtnLst = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(RptconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtnLst = _dc.GetMD_AgentDataAnalysis_V2_Top_Marker(rt.pUsrRid, rt.pYearMonth, rt.pLineGrp, rt.pRole, rt.pTeamRID).ToList();
                }
                pMsg = "OK";
                return _rtnLst;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetMD_AgentDataAnalysis_V2_Top_Marker", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetMD_AgentDataAnalysis_V2_Top_AgentResult> GetMD_AgentDataAnalysis_V2_Top_Agent(GetMD_AgentDataAnalysis_V2Rt rt, ref string pMsg) {
            List<GetMD_AgentDataAnalysis_V2_Top_AgentResult> _rtnLst = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(RptconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtnLst = _dc.GetMD_AgentDataAnalysis_V2_Top_Agent(rt.pUsrRid, rt.pYearMonth, rt.pLineGrp, rt.pRole, rt.pTeamRID).ToList();
                }
                pMsg = "OK";
                return _rtnLst;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetMD_AgentDataAnalysis_V2_Top_Agent", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetMD_AgentDataAnalysis_V2_Top_ContactResult> GetMD_AgentDataAnalysis_V2_Top_Contact(GetMD_AgentDataAnalysis_V2Rt rt, ref string pMsg) {
            List<GetMD_AgentDataAnalysis_V2_Top_ContactResult> _rtnLst = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(RptconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtnLst = _dc.GetMD_AgentDataAnalysis_V2_Top_Contact(rt.pUsrRid, rt.pYearMonth, rt.pLineGrp, rt.pRole, rt.pTeamRID).ToList();
                }
                pMsg = "OK";
                return _rtnLst;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetMD_AgentDataAnalysis_V2_Top_Contact", _ex);
                throw new Exception(_ex.Message);
            }
        }


        public List<GetMD_AgentDataAnalysis_V2_ContactResult> GetMD_AgentDataAnalysis_V2_Contact(GetMD_AgentDataAnalysis_V2Rt rt, ref string pMsg) {
            List<GetMD_AgentDataAnalysis_V2_ContactResult> _rtnLst = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(RptconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtnLst = _dc.GetMD_AgentDataAnalysis_V2_Contact(rt.pUsrRid, rt.pYearMonth, rt.pLineGrp, rt.pRole, rt.pTeamRID).ToList();
                }
                pMsg = "OK";
                return _rtnLst;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetMD_AgentDataAnalysis_V2_Contact", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetMD_AgentDataAnalysis_V2_Top_UserInfoResult> GetMD_AgentDataAnalysis_V2_Top_UserInfo(GetMD_AgentDataAnalysis_V2Rt rt, ref string pMsg) {
            List<GetMD_AgentDataAnalysis_V2_Top_UserInfoResult> _rtnLst = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(RptconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtnLst = _dc.GetMD_AgentDataAnalysis_V2_Top_UserInfo(rt.pUsrRid, rt.pYearMonth, rt.pLineGrp, rt.pRole, rt.pTeamRID).ToList();
                }
                pMsg = "OK";
                return _rtnLst;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetMD_AgentDataAnalysis_V2_Top_UserInfo", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetMD_AgentDataAnalysis_V2_AccountStructureResult> GetMD_AgentDataAnalysis_V2_AccountStructure(GetMD_AgentDataAnalysis_V2_AccountStructureRt rt, ref string pMsg) {
            List<GetMD_AgentDataAnalysis_V2_AccountStructureResult> _rtnLst = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(RptconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    XElement pXML = rt.pRtnTableXML;
                    _rtnLst = _dc.GetMD_AgentDataAnalysis_V2_AccountStructure(rt.pUsrRid, rt.pYearMonth, rt.pLineGrp, rt.pRole, rt.pTeamRID, rt.pIsReturnTable, ref pXML).ToList();
                    rt.pRtnTableXML = pXML;
                }
                pMsg = "OK";
                return _rtnLst;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetMD_AgentDataAnalysis_V2_AccountStructure", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetMD_AgentDataAnalysis_V2_AgentChangeResult> GetMD_AgentDataAnalysis_V2_AgentChange(GetMD_AgentDataAnalysis_V2Rt rt, ref string pMsg) {
            List<GetMD_AgentDataAnalysis_V2_AgentChangeResult> _rtnLst = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(RptconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtnLst = _dc.GetMD_AgentDataAnalysis_V2_AgentChange(rt.pUsrRid, rt.pYearMonth, rt.pLineGrp, rt.pRole, rt.pTeamRID).ToList();
                }
                pMsg = "OK";
                return _rtnLst;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetMD_AgentDataAnalysis_V2_AgentChange", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetMD_AgentDataAnalysis_V2_LocationResult> GetMD_AgentDataAnalysis_V2_Location(GetMD_AgentDataAnalysis_V2Rt rt, ref string pMsg) {
            List<GetMD_AgentDataAnalysis_V2_LocationResult> _rtnLst = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(RptconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtnLst = _dc.GetMD_AgentDataAnalysis_V2_Location(rt.pUsrRid, rt.pYearMonth, rt.pLineGrp, rt.pRole, rt.pTeamRID).ToList();
                }
                pMsg = "OK";
                return _rtnLst;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetMD_AgentDataAnalysis_V2_Location", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetMD_AgentDataAnalysis_V2_Top_KPIResult> GetMD_AgentDataAnalysis_V2_Top_KPI(GetMD_AgentDataAnalysis_V2Rt rt, ref string pMsg) {
            List<GetMD_AgentDataAnalysis_V2_Top_KPIResult> _rtnLst = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(RptconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    XElement xml = null;
                    _rtnLst = _dc.GetMD_AgentDataAnalysis_V2_Top_KPI(rt.pUsrRid, rt.pYearMonth, rt.pLineGrp, rt.pRole, rt.pTeamRID, 'Y', ref xml).ToList();
                }
                pMsg = "OK";
                return _rtnLst;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetMD_AgentDataAnalysis_V2_Location", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetMD_AgentDataAnalysis_V2_Top_KPI_V2Result> GetMD_AgentDataAnalysis_V2_Top_KPI_V2(GetMD_AgentDataAnalysis_V2Rt rt, ref string pMsg) {
            List<GetMD_AgentDataAnalysis_V2_Top_KPI_V2Result> _rtnLst = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(RptconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    XElement xml = null;
                    _rtnLst = _dc.GetMD_AgentDataAnalysis_V2_Top_KPI_V2(rt.pUsrRid, rt.pYearMonth, rt.pLineGrp, rt.pRole, rt.pTeamRID, 'Y', ref xml).ToList();
                }
                pMsg = "OK";
                return _rtnLst;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetMD_AgentDataAnalysis_V2_Location", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetMD_AgentDataAnalysis_V2_NoOfDaysResult> GetMD_AgentDataAnalysis_V2_NoOfDays(GetMD_AgentDataAnalysis_V2Rt rt, ref string pMsg) {
            List<GetMD_AgentDataAnalysis_V2_NoOfDaysResult> _rtnLst = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(RptconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtnLst = _dc.GetMD_AgentDataAnalysis_V2_NoOfDays(rt.pUsrRid, rt.pYearMonth, rt.pLineGrp, rt.pRole, rt.pTeamRID).ToList();
                }
                pMsg = "OK";
                return _rtnLst;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetMD_AgentDataAnalysis_V2_NoOfDays", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetMD_AgentDataAnalysis_V2_ProductResult> GetMD_AgentDataAnalysis_V2_Product(GetMD_AgentDataAnalysis_V2Rt rt, ref string pMsg) {
            List<GetMD_AgentDataAnalysis_V2_ProductResult> _rtnLst = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(RptconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtnLst = _dc.GetMD_AgentDataAnalysis_V2_Product(rt.pUsrRid, rt.pYearMonth, rt.pLineGrp, rt.pRole, rt.pTeamRID).ToList();
                }
                pMsg = "OK";
                return _rtnLst;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetMD_AgentDataAnalysis_V2_Product", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetMD_AgentDataAnalysis_V2_CreditResult> GetMD_AgentDataAnalysis_V2_Credit(GetMD_AgentDataAnalysis_V2Rt rt, ref string pMsg) {
            List<GetMD_AgentDataAnalysis_V2_CreditResult> _rtnLst = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(RptconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtnLst = _dc.GetMD_AgentDataAnalysis_V2_Credit(rt.pUsrRid, rt.pYearMonth, rt.pLineGrp, rt.pRole, rt.pTeamRID).ToList();
                }
                pMsg = "OK";
                return _rtnLst;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetMD_AgentDataAnalysis_V2_Credit", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetMD_AgentDataAnalysis_V2_AppointmentResult> GetMD_AgentDataAnalysis_V2_Appointment(GetMD_AgentDataAnalysis_V2Rt rt, ref string pMsg) {
            List<GetMD_AgentDataAnalysis_V2_AppointmentResult> _rtnLst = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(RptconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtnLst = _dc.GetMD_AgentDataAnalysis_V2_Appointment(rt.pUsrRid, rt.pYearMonth, rt.pLineGrp, rt.pRole, rt.pTeamRID).ToList();
                }
                pMsg = "OK";
                return _rtnLst;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetMD_AgentDataAnalysis_V2_Appointment", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetMDTeamList_MDD_V2Result> GetMDTeamList_MDD_V2(GetMDTeamList_MDD_V2Rt rt, ref string pMsg) {
            List<GetMDTeamList_MDD_V2Result> _rtnLst = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(SUNERPRptconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtnLst = _dc.GetMDTeamList_MDD_V2(rt.pUsrRid, rt.pYearMonth, rt.pLineGrp, rt.pRole, rt.pPageNum, rt.pPageSize).ToList();
                }
                pMsg = "OK";
                return _rtnLst;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetMDTeamList_MDD_V2", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetMD_AgentDataAnalysis_V2_Manage_TeamGroupResult> GetMD_AgentDataAnalysis_V2_Manage_TeamGroup(GetMD_AgentDataAnalysis_V2_Manage_TeamGroupRt rt, ref string pMsg) {
            List<GetMD_AgentDataAnalysis_V2_Manage_TeamGroupResult> _rtnLst = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(RptconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtnLst = _dc.GetMD_AgentDataAnalysis_V2_Manage_TeamGroup(rt.pUsrRid, rt.pYearMonth, rt.pLineGrp, rt.pRole).ToList();
                }
                pMsg = "OK";
                return _rtnLst;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetMDTeamList_MDD_V2", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetMD_AgentDataAnalysis_V2_Manage_IOURtnRatioResult> GetMD_AgentDataAnalysis_V2_Manage_IOURtnRatio(GetMD_AgentDataAnalysis_V2Rt rt, ref string pMsg) {
            List<GetMD_AgentDataAnalysis_V2_Manage_IOURtnRatioResult> _rtnLst = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(RptconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtnLst = _dc.GetMD_AgentDataAnalysis_V2_Manage_IOURtnRatio(rt.pUsrRid, rt.pYearMonth, rt.pLineGrp, rt.pRole, rt.pTeamRID).ToList();
                }
                pMsg = "OK";
                return _rtnLst;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetMD_AgentDataAnalysis_V2_Manage_IOURtnRatio", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetMD_AgentDataAnalysis_V2_Manage_Top_UserInfoResult> GetMD_AgentDataAnalysis_V2_Manage_Top_UserInfo(GetMD_AgentDataAnalysis_V2Rt rt, ref string pMsg) {
            List<GetMD_AgentDataAnalysis_V2_Manage_Top_UserInfoResult> _rtnLst = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(RptconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtnLst = _dc.GetMD_AgentDataAnalysis_V2_Manage_Top_UserInfo(rt.pUsrRid, rt.pYearMonth, rt.pLineGrp, rt.pRole, rt.pTeamRID).ToList();
                }
                pMsg = "OK";
                return _rtnLst;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetMD_AgentDataAnalysis_V2_Manage_Top_UserInfo", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetMDTeamMemberList_MDD_V2Result> GetMDTeamMemberList_MDD_V2(GetMD_AgentDataAnalysis_V2Rt rt, ref string pMsg) {
            List<GetMDTeamMemberList_MDD_V2Result> _rtnLst = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(RptconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtnLst = _dc.GetMDTeamMemberList_MDD_V2(rt.pUsrRid, rt.pYearMonth, rt.pLineGrp, rt.pRole, rt.pTeamRID).ToList();
                }
                pMsg = "OK";
                return _rtnLst;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetMD_AgentDataAnalysis_V2_Manage_IOURtnRatio", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetMD_AgentDataAnalysis_V2_Manage_MeetingResult> GetMD_AgentDataAnalysis_V2_Manage_Meeting(GetMD_AgentDataAnalysis_V2Rt rt, ref string pMsg) {
            List<GetMD_AgentDataAnalysis_V2_Manage_MeetingResult> _rtnLst = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(RptconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtnLst = _dc.GetMD_AgentDataAnalysis_V2_Manage_Meeting(rt.pUsrRid, rt.pYearMonth, rt.pLineGrp, rt.pRole, rt.pTeamRID).ToList();
                }
                pMsg = "OK";
                return _rtnLst;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetMD_AgentDataAnalysis_V2_Manage_Meeting", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetMD_AgentDataAnalysis_V2_TeamCompareResult> GetMD_AgentDataAnalysis_V2_TeamCompare(GetMD_AgentDataAnalysis_V2Rt rt, ref string pMsg) {
            List<GetMD_AgentDataAnalysis_V2_TeamCompareResult> _rtnLst = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(RptconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtnLst = _dc.GetMD_AgentDataAnalysis_V2_TeamCompare(rt.pUsrRid, rt.pYearMonth).ToList();
                }
                pMsg = "OK";
                return _rtnLst;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetMD_AgentDataAnalysis_V2_TeamCompare", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetMD_AgentDataAnalysis_V2_Manage_DinnerResult> GetMD_AgentDataAnalysis_V2_Manage_Dinner(GetMD_AgentDataAnalysis_V2Rt rt, ref string pMsg) {
            List<GetMD_AgentDataAnalysis_V2_Manage_DinnerResult> _rtnLst = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(RptconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtnLst = _dc.GetMD_AgentDataAnalysis_V2_Manage_Dinner(rt.pUsrRid, rt.pYearMonth, rt.pLineGrp, rt.pRole, rt.pTeamRID).ToList();
                }
                pMsg = "OK";
                return _rtnLst;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetMD_AgentDataAnalysis_V2_Manage_Dinner", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetTeamMemberList_MDDResult> GetTeamMemberList_MDD(GetMD_AgentDataAnalysis_V2Rt rt, ref string pMsg) {
            List<GetTeamMemberList_MDDResult> _rtnLst = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(RptconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtnLst = _dc.GetTeamMemberList_MDD(rt.pUsrRid, rt.pYearMonth).ToList();
                }
                pMsg = "OK";
                return _rtnLst;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetTeamMemberList_MDD", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetMD_AgentDataAnalysis_V2_Manage_Top_KPIResult> GetMD_AgentDataAnalysis_V2_Manage_Top_KPI(GetMD_AgentDataAnalysis_V2Rt rt, ref string pMsg) {
            List<GetMD_AgentDataAnalysis_V2_Manage_Top_KPIResult> _rtnLst = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(RptconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtnLst = _dc.GetMD_AgentDataAnalysis_V2_Manage_Top_KPI(rt.pUsrRid, rt.pYearMonth, rt.pTeamRID).ToList();
                }
                pMsg = "OK";
                return _rtnLst;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetMD_AgentDataAnalysis_V2_Manage_Top_KPI", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetMD_AgentDataAnalysis_V2_Manage_AccountStructureResult> GetMD_AgentDataAnalysis_V2_Manage_AccountStructure(GetMD_AgentDataAnalysis_V2Rt rt, ref string pMsg) {
            List<GetMD_AgentDataAnalysis_V2_Manage_AccountStructureResult> _rtnLst = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(RptconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtnLst = _dc.GetMD_AgentDataAnalysis_V2_Manage_AccountStructure(rt.pUsrRid, rt.pYearMonth, rt.pLineGrp, rt.pRole, rt.pTeamRID).ToList();
                }
                pMsg = "OK";
                return _rtnLst;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetMD_AgentDataAnalysis_V2_Manage_AccountStructure", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetMD_AgentDataAnalysis_V2_Manage_AgentChangeResult> GetMD_AgentDataAnalysis_V2_Manage_AgentChange(GetMD_AgentDataAnalysis_V2Rt rt, ref string pMsg) {
            List<GetMD_AgentDataAnalysis_V2_Manage_AgentChangeResult> _rtnLst = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(RptconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtnLst = _dc.GetMD_AgentDataAnalysis_V2_Manage_AgentChange(rt.pUsrRid, rt.pYearMonth, rt.pLineGrp, rt.pRole).ToList();
                }
                pMsg = "OK";
                return _rtnLst;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetMD_AgentDataAnalysis_V2_Manage_AgentChange", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetMDTeamContactResult> GetMDTeamContact(GetMDTeamContactRt pRt, ref string pMsg) {
            List<GetMDTeamContactResult> _rtnLst = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(RptconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnLst = _dc.GetMDTeamContact(pRt.pUsrRid, pRt.pYearMth).ToList();
                }
                pMsg = "OK";
                return _rtnLst;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetMDTeamContact", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetMDTeamContactByTeamResult> GetMDTeamContactByTeam(GetMDTeamContactByTeamRt pRt, ref string pMsg) {
            List<GetMDTeamContactByTeamResult> _rtnLst = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(RptconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnLst = _dc.GetMDTeamContactByTeam(pRt.pTeamRid, pRt.pYearMth).ToList();
                }
                pMsg = "OK";
                return _rtnLst;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetMDTeamContactByTeam", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRoleTargetLst_ByHeaderResult> GetRoleTargetLst_ByHeader(GetRoleTargetRt pRt, ref string pMsg) {
            List<GetRoleTargetLst_ByHeaderResult> _rtnList = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(RptconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    _rtnList = _dc.GetRoleTargetLst_ByHeader(pRt.pDeptRid, pRt.pRole, pRt.pYearMth, pRt.pGroupID, pRt.bPageNum, pRt.bPageSize).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetRoleTargetLst_ByHeader", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRoleTargetDtlResult> GetRoleTargetDtl(GetRoleTargetRt pRt, ref string pMsg) {
            List<GetRoleTargetDtlResult> _rtnList = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(RptconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    _rtnList = _dc.GetRoleTargetDtl(pRt.pDeptRid, pRt.pRole, pRt.pYearMth, pRt.pGroupID).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetRoleTargetDtl", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SetRoleTargetSetResult> SetRoleTargetSet(SetRoleTargetSetRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetRoleTargetSetResult> _rtnLst = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement _pXML = null;
                    string _pXMLStr = Transform.ToXML<GetRoleTargetDtlResult>(pRt.pData).InnerXml;
                    _pXML = XElement.Parse(_pXMLStr);
                    _dc.SetRoleTargetSet(_pXML, pRt.bMainCompNo, ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnLst;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetRoleTargetSet", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCRMContactTranLstResult> GetCRMContactTranLst(GetCRMContactTranLstRt pRt, ref string pMsg) {
            List<GetCRMContactTranLstResult> _rtnLst = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnLst = _dc.GetCRMContactTranLst(pRt.pAgentCodeIn, pRt.pDeptCd, pRt.pCategoryCd, pRt.pContactStatus, pRt.pFromDateTime, pRt.pToDateTime, pRt.pLangCd, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
                return _rtnLst;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCRMContactTranLst", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<GetAgentLangResult> GetAgentLang(ref string pMsg) {
            List<GetAgentLangResult> _rtn = new List<GetAgentLangResult>();
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(RptconnectionString)) {
                    _rtn = _dc.GetAgentLang().ToList();
                }
                pMsg = "OK";
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }

            return _rtn;
        }

        public List<GetAgentTypeIdentityLstResult> GetAgentTypeIdentityLst(GetAgentTypeIdentityLstRt pRt, ref string pMsg) {
            List<GetAgentTypeIdentityLstResult> _rtnLst = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(RptconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement _pXML = null;
                    string _pXMLStr = Transform.ToXML<GetAgentTypeIdentityRtModel>(pRt.pData).InnerXml;
                    _pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.GetAgentTypeIdentityLst(_pXML).ToList();
                }
                if (_rtnLst != null && _rtnLst.Count > 0) {
                    pMsg = "OK";
                }
                return _rtnLst;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentTypeIdentityLst", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public GetUsr_ByRowIDResult GetUsr_ByRowId(RollsMary.Data.RequestModels.GetByRowIdRt pRt, ref string pMsg) {
            GetUsr_ByRowIDResult _rtn = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(RptconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetUsr_ByRowID(pRt.RowID).FirstOrDefault();
                }
                pMsg = "OK";
                return _rtn;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public GetAgent_ByKeyResult GetAgent_ByKey(GetAgentByKeyRt pRt, ref string pMsg) {
            GetAgent_ByKeyResult _rtn = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(RptconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetAgent_ByKey(String.IsNullOrWhiteSpace(pRt.AgentCodeIn) ? (pRt.RowID ?? -1).ToString() : pRt.AgentCodeIn).FirstOrDefault();
                }
                pMsg = "OK";
                return _rtn;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetEAgentMDLstResult> GetEAgentMDLst(GetEAgentMDLstRt pRt, ref string pMsg) {
            List<GetEAgentMDLstResult> _rtn = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(RptconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetEAgentMDLst(pRt.pRefNo, pRt.pAgentCodeIn, pRt.pAgentCName, pRt.pTeamRid, pRt.pUsrRid, pRt.pIDNo, pRt.pIsAgent).ToList();
                }
                pMsg = "OK";
                return _rtn;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetEAgentMDInfoResult> GetEAgentMDInfo(GetEAgentMDInfoRt pRt, ref string pMsg) {
            List<GetEAgentMDInfoResult> _rtn = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(RptconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetEAgentMDInfo(pRt.RowID, pRt.AgentCodeIn, pRt.IDNo, pRt.IsNew).ToList();
                }
                pMsg = "OK";
                return _rtn;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetEAgentMDCompInfoResult> GetEAgentMDCompInfo(RollsMary.Data.RequestModels.GetByRowIdRt pRt, ref string pMsg) {
            List<GetEAgentMDCompInfoResult> _rtn = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(RptconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetEAgentMDCompInfo(pRt.RowID).ToList();
                }
                pMsg = "OK";
                return _rtn;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetEAgentMDOtherInfoResult> GetEAgentMDOtherInfo(RollsMary.Data.RequestModels.GetByRowIdRt pRt, ref string pMsg) {
            List<GetEAgentMDOtherInfoResult> _rtn = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(RptconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetEAgentMDOtherInfo(pRt.RowID).ToList();
                }
                pMsg = "OK";
                return _rtn;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetAgentMDTelResult> GetAgentMDTel(GetAgentMDTelRt pRt, ref string pMsg) {
            List<GetAgentMDTelResult> _rtn = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(RptconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetAgentMDTel(pRt.RowID, pRt.pType).ToList();
                }
                pMsg = "OK";
                return _rtn;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentMDTel", _ex);
                throw new Exception(_ex.Message);
            }
        }


        public SetProcessEAgentMDResult SetProcessEAgentMD(SetProcessEAgentMDRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                SetProcessEAgentMDResult _rtnList = new SetProcessEAgentMDResult();
                using (MarketingDataContext _dc = new MarketingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pMDXML = null;
                    if (pRt.pMDData != null) {
                        string _pMDXMLStr = Transform.ToXML<eAgentMDModel>(pRt.pMDData).InnerXml;
                        pMDXML = XElement.Parse(_pMDXMLStr);
                    }

                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pMDInfoXML = null;
                    if (pRt.pMDInfoData != null) {
                        string _pMDInfoXMLStr = Transform.ToXML<GetEAgentMDInfoResult>(pRt.pMDInfoData).InnerXml;
                        pMDInfoXML = XElement.Parse(_pMDInfoXMLStr);
                    }
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pCompXML = null;
                    if (pRt.pCompData != null) {
                        string _pCompXMLStr = Transform.ToXML<GetEAgentMDCompInfoResult>(pRt.pCompData).InnerXml;
                        pCompXML = XElement.Parse(_pCompXMLStr);
                    }

                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pOtherXML = null;
                    if (pRt.pOtherData != null) {
                        string _pOtherXML = Transform.ToXML<GetEAgentMDOtherInfoResult>(pRt.pOtherData).InnerXml;
                        pOtherXML = XElement.Parse(_pOtherXML);
                    }

                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pTelXML = null;
                    if (pRt.pTelData != null) {
                        string _pTelXMLStr = Transform.ToXML<GetAgentMDTelResult>(pRt.pTelData).InnerXml;
                        pTelXML = XElement.Parse(_pTelXMLStr);
                    }



                    _rtnList = _dc.SetProcessEAgentMD(pMDXML, pMDInfoXML, pCompXML, pOtherXML, pTelXML, pRt.bActionType, pRt.pUpdBy, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg).FirstOrDefault();
                    if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                        pMsg = "OK";
                    }
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetGroupMarkerSet", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetEAgentLastRecordResult> GetEAgentLastRecord(GetEAgentLastRecordRt pRt, ref string pMsg) {
            List<GetEAgentLastRecordResult> _rtn = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(RptconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetEAgentLastRecord(pRt.AgentCodeIn, pRt.pIDNo).ToList();
                }
                pMsg = "OK";
                return _rtn;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetDocumentByRefRidResult> GetDocumentByRefRid(GetDocumentByRefRidRt pRt) {
            List<GetDocumentByRefRidResult> _rtnList = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(connectionString)) {
                    _rtnList = _dc.GetDocumentByRefRid(pRt.pRefRID, pRt.pCategory, "O").ToList();
                }
            } catch (System.Exception _ex) {
                AcsUtils.WriteEvtLog("GetDocumentByRefRid", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetDocumentByCategoryType_MarketingResult> GetDocumentByCategoryType_Marketing(GetDocumentByCategoryType_MarketingRt pRt, ref string pMsg) {
            List<GetDocumentByCategoryType_MarketingResult> _rtnList = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(RptconnectionString)) {
                    _rtnList = _dc.GetDocumentByCategoryType_Marketing(pRt.pRefRID, pRt.pCategory, pRt.pType, pRt.pSizeType, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                //AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SetDocumentResult> SetDocument(SetDocument_MarketingRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetDocumentResult> _rtnLst = null;
            var _guid = string.IsNullOrEmpty(pRt.pDocumentModel.Select(s => s.wGuid).FirstOrDefault()) ?
                Share.Global.Func.GenGuid("DOC") :
                pRt.pDocumentModel.Select(s => s.wGuid).FirstOrDefault();

            pRt.pDocumentModel.ForEach(m => m.wGuid = _guid);

            try {
                using (MarketingDataContext _dc = new MarketingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetDocumentResult>(pRt.pDocumentModel).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetDocument(pXML, pRt.bActionType, pRt.bMainCompNo, new System.Data.Linq.Binary(pRt.pByteFile), 'N', pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();


                    if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                        pMsg = "OK";
                    }
                }
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                //AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetMD_AgentDataAnalysis_V2_Manage_ContactResult> GetMD_AgentDataAnalysis_V2_Manage_Contact(GetMD_AgentDataAnalysis_V2Rt rt, ref string pMsg) {
            List<GetMD_AgentDataAnalysis_V2_Manage_ContactResult> _rtnLst = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(RptconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtnLst = _dc.GetMD_AgentDataAnalysis_V2_Manage_Contact(rt.pUsrRid, rt.pYearMonth, rt.pLineGrp, rt.pRole, rt.pTeamRID).ToList();
                }
                pMsg = "OK";
                return _rtnLst;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetMD_AgentDataAnalysis_V2_Manage_Contact", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetReturnMCommSetResult> GetEReturnMCommSet(GetEReturnMCommSetRt rt, ref string pMsg) {
            List<GetReturnMCommSetResult> _rtnLst = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(RptconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtnLst = _dc.GetReturnMCommSet(rt.pYearMth, rt.pRole).ToList();
                    foreach (GetReturnMCommSetResult data in _rtnLst) {
                        string data_year = data.wYearMth.Substring(0, 4);
                        string data_month = data.wYearMth.Substring(4, 2);

                        if (int.Parse(data_year) < DateTime.Now.Year) {
                            data.DeleteVisibility = System.Windows.Visibility.Collapsed;
                        } else if (int.Parse(data_year) == DateTime.Now.Year && int.Parse(data_month) <= DateTime.Now.Month) {
                            data.DeleteVisibility = System.Windows.Visibility.Collapsed;
                        } else
                            data.DeleteVisibility = System.Windows.Visibility.Visible;

                        data.YearMth_Year = data_year;
                        data.YearMth_Month = data_month;
                    }
                }
                pMsg = "OK";
                return _rtnLst;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetReturnMCommSet", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SetEReturnMCommSetResult> SetEReturnMCommSet(SetEReturnMCommSetRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetEReturnMCommSetResult> _rtnLst = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    //foreach (GetReturnMCommSetResult data in pRt.pData) {
                    //    data.wYearMth = data.YearMth_Year + data.YearMth_Month;
                    //}

                    string _pXMLStr = Transform.ToXML<GetReturnMCommSetResult>(pRt.pData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetEReturnMCommSet(pXML, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();

                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }

        }


        public List<GetMD_AgentDataAnalysis_V2_MarkerCommResult> GetMD_AgentDataAnalysis_V2_MarkerComm(GetMD_AgentDataAnalysis_V2_MarkerCommRt rt, ref string pMsg) {
            List<GetMD_AgentDataAnalysis_V2_MarkerCommResult> _rtnLst = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(RptconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtnLst = _dc.GetMD_AgentDataAnalysis_V2_MarkerComm(rt.pUsrRid, rt.pYearMth, rt.pLineGrp, rt.pRole, rt.pTeamRID).ToList();
                }
                pMsg = "OK";
                return _rtnLst;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetMD_AgentDataAnalysis_V2_MarkerComm", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetMD_AgentDataAnalysis_V2_Top_MarkerCommResult> GetMD_AgentDataAnalysis_V2_Top_MarkerComm(GetMD_AgentDataAnalysis_V2Rt rt, ref string pMsg) {
            List<GetMD_AgentDataAnalysis_V2_Top_MarkerCommResult> _rtnLst = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(RptconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtnLst = _dc.GetMD_AgentDataAnalysis_V2_Top_MarkerComm(rt.pUsrRid, rt.pYearMonth, rt.pLineGrp, rt.pRole, rt.pTeamRID).ToList();
                }
                pMsg = "OK";
                return _rtnLst;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetMD_AgentDataAnalysis_V2_Top_MarkerComm", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SetLinkEAgentMDResult> SetLinkEAgentMD(SetLinkEAgentMDRt pRt, ref int? pErrCode, ref string pMsg) {
            try {
                List<SetLinkEAgentMDResult> _rtnList = new List<SetLinkEAgentMDResult>();
                using (MarketingDataContext _dc = new MarketingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.SetLinkEAgentMD(pRt.AgentCodeIn, pRt.IDNo, pRt.bMainCompNo, pRt.TryRun, ref pErrCode, ref pMsg).ToList();
                    if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                        pMsg = "OK";
                    }
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetLinkEAgentMD", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetMD_AgentDataAnalysis_V2_MarkerComm_IOURTNRatioResult> GetMD_AgentDataAnalysis_V2_MarkerComm_IOURTNRatio(GetMD_AgentDataAnalysis_V2Rt rt, ref string pMsg) {
            List<GetMD_AgentDataAnalysis_V2_MarkerComm_IOURTNRatioResult> _rtnLst = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(RptconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtnLst = _dc.GetMD_AgentDataAnalysis_V2_MarkerComm_IOURTNRatio(rt.pUsrRid, rt.pYearMonth, rt.pLineGrp, rt.pRole, rt.pTeamRID).ToList();
                }
                pMsg = "OK";
                return _rtnLst;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetMD_AgentDataAnalysis_V2_MarkerComm_IOURTNRatio", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetMD_AgentDataAnalysis_V2_AppointDinnerResult> GetMD_AgentDataAnalysis_V2_AppointDinner(GetMD_AgentDataAnalysis_V2Rt rt, ref string pMsg) {
            List<GetMD_AgentDataAnalysis_V2_AppointDinnerResult> _rtnLst = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(RptconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtnLst = _dc.GetMD_AgentDataAnalysis_V2_AppointDinner(rt.pUsrRid, rt.pYearMonth, rt.pLineGrp, rt.pRole, rt.pTeamRID).ToList();
                }
                pMsg = "OK";
                return _rtnLst;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetMD_AgentDataAnalysis_V2_AppointDinner", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetReturnMCommSetUsrResult> GetReturnMCommSetUsr(GetReturnMCommSetUsrRt rt, ref string pMsg) {
            List<GetReturnMCommSetUsrResult> _rtnLst = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(RptconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtnLst = _dc.GetReturnMCommSetUsr(rt.pYearMth).ToList();
                }
                pMsg = "OK";
                return _rtnLst;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetReturnMCommSetUsr", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SetReturnMCommSetUsrResult> SetReturnMCommSetUsr(SetReturnMCommSetUsrRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetReturnMCommSetUsrResult> _rtnLst = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    //foreach (GetReturnMCommSetUsrResult data in pRt.pData) {
                    //    data.wYearMth = data.YearMth_Year + data.YearMth_Month;
                    //}

                    string _pXMLStr = Transform.ToXML<GetReturnMCommSetUsrResult>(pRt.pData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetReturnMCommSetUsr(pXML, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();

                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetReturnMCommSetUsr", _ex);
                throw new Exception(_ex.Message);
            }

        }

        public List<GetUsrFilterResult> GetUsrFilter(GetUsrFilterRt rt, ref string pMsg) {
            List<GetUsrFilterResult> _rtnLst = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(RptconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime();
                    _rtnLst = _dc.GetUsrFilter(rt.pName, rt.pTeamRid, rt.pDeptRID).ToList();
                }
                pMsg = "OK";
                return _rtnLst;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetUsrFilter", _ex);
                throw new Exception(_ex.Message);
            }
        }


        public List<GetSpecifyDinnerResult> GetSpecifyDinner(GetSpecifyDinnerRt pRt, ref string pMsg) {
            List<GetSpecifyDinnerResult> _rtnList = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetSpecifyDinner(pRt.pAgentCodeIn, null, null).ToList();
                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetSpecifyDinner", _ex);
                throw new Exception(_ex.Message);
            }
        }


        public List<SetSpecifyDinnerResult> SetSpecifyDinner(SetSpecifyDinnerRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetSpecifyDinnerResult> _rtnLst = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;

                    string _pXMLStr = Transform.ToXML<GetSpecifyDinnerResult>(pRt.pData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetSpecifyDinner(pXML, pRt.pData.FirstOrDefault().RecordState, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();

                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetSpecifyDinner", _ex);
                throw new Exception(_ex.Message);
            }

        }

        public List<GetKPIReturnMCommSetResult> GetKPIReturnMCommSet(GetKPIReturnMCommSetRt pRt, ref string pMsg) {
            List<GetKPIReturnMCommSetResult> _rtnList = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetKPIReturnMCommSet(pRt.pYearMth, pRt.pRole).ToList();
                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetKPIReturnMCommSet", _ex);
                throw new Exception(_ex.Message);
            }
        }


        public List<GetKPICommSetResult> GetKPICommSet(GetKPICommSetRt pRt, ref string pMsg) {
            List<GetKPICommSetResult> _rtnList = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetKPICommSet(pRt.pRowID, pRt.pYear, pRt.pMth, pRt.pDeptRID, pRt.pGroup, pRt.pAddRecord, pRt.pTeamLocation).ToList();

                    foreach (GetKPICommSetResult rtn in _rtnList) {
                        rtn.wEnableEdit = false;
                        if (int.Parse(rtn.wYear) < DateTime.Now.Year) {
                            rtn.wEnableEdit = false;
                        } else if (int.Parse(rtn.wYear) == DateTime.Now.Year && int.Parse(rtn.wMonth) < DateTime.Now.Month) {
                            rtn.wEnableEdit = false;
                        } else {
                            rtn.wEnableEdit = true;
                        }

                    }

                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetKPICommSet", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SetKPICommSetResult> SetKPICommSet(SetKPICommSetRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetKPICommSetResult> _rtnLst = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;

                    string _pXMLStr = Transform.ToXML<GetKPICommSetResult>(pRt.pData).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);

                    _rtnLst = _dc.SetKPICommSet(pXML, pRt.bMainCompNo, ref pErrCode, ref pMsg).ToList();
                }

                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetKPICommSet", _ex);
                throw new Exception(_ex.Message);
            }
        }


        public List<GetKPIRoleCommSetResult> GetKPIRoleCommSet(GetKPIRoleCommSetRt pRt, ref string pMsg) {
            List<GetKPIRoleCommSetResult> _rtnList = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetKPIRoleCommSet(pRt.pRowID, pRt.pYearMth, pRt.pRole, pRt.pGroupID, pRt.pTeamRid).ToList();

                    foreach (GetKPIRoleCommSetResult rtn in _rtnList) {
                        rtn.wEnableEdit = false;
                        if (int.Parse(rtn.YearMth_Year) < DateTime.Now.Year) {
                            rtn.DeleteVisibility = System.Windows.Visibility.Collapsed;
                        } else if (int.Parse(rtn.YearMth_Year) == DateTime.Now.Year && int.Parse(rtn.YearMth_Month) < DateTime.Now.Month) {
                            rtn.DeleteVisibility = System.Windows.Visibility.Collapsed;
                        } else {
                            rtn.DeleteVisibility = System.Windows.Visibility.Visible;
                            rtn.wEnableEdit = true;
                        }
                    }

                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetKPIRoleCommSet", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetKPITeamTargetLstResult> GetKPITeamTargetLst(GetKPITeamTargetLstRt pRt, ref string pMsg) {
            List<GetKPITeamTargetLstResult> _rtnList = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetKPITeamTargetLst(pRt.pYearMth, pRt.pDeptRID, pRt.bPageNum, pRt.bPageSize).ToList();
                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetKPITeamTargetLst", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetKPITeamTargetDtlResult> GetKPITeamTargetDtl(GetKPITeamTargetLstRt pRt, ref string pMsg) {
            List<GetKPITeamTargetDtlResult> _rtnList = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetKPITeamTargetDtl(pRt.pYearMth, pRt.pDeptRID).ToList();
                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetKPITeamTargetDtl", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SetKPITeamTargetResult> SetKPITeamTarget(SetKPITeamTargetRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetKPITeamTargetResult> _rtnLst = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement _pXML = null;
                    string _pXMLStr = Transform.ToXML<GetKPITeamTargetDtlResult>(pRt.pData).InnerXml;
                    _pXML = XElement.Parse(_pXMLStr);
                    _dc.SetKPITeamTarget(_pXML, pRt.bMainCompNo, ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnLst;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("SetKPITeamTarget", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetGiftLstResult> GetGiftLst(GetGiftLstRt pRt, ref string pMsg) {
            List<GetGiftLstResult> _rtnList = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetGiftLst(pRt.pAgentCodeIn, pRt.pDateFrom, pRt.pDateTo, pRt.pReqCounterRid, pRt.pType, pRt.pDeptCd, pRt.pReasonCd, pRt.pIsReceived, pRt.pStatus, pRt.pLangCd, pRt.pPageNum, pRt.pPageSize).ToList();
                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetGiftLst", _ex);
                throw new Exception(_ex.Message);
            }
        }



        public List<GetVIPAgentFollowMovementDtl_ImportResult> GetVIPAgentFollowMovementDtl_Import(GetVIPAgentFollowMovementDtl_ImportRt pRt, ref int? pErrCode, ref string pMsg) {
            List<GetVIPAgentFollowMovementDtl_ImportResult> _rtnLst = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(RptconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<Share.Models.VIPAgentFollowImportModel>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);

                    _rtnLst = _dc.GetVIPAgentFollowMovementDtl_Import(pXML, pRt.pUsrRid, pRt.pLineGrp, ref pErrCode, ref pMsg).ToList();
                }
                pMsg = "OK";
                return _rtnLst;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetMD_AgentLocationDataAnalysisDtl", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<GetAgentFollowByIsCommResult> GetAgentFollowByIsComm(GetAgentFollowByIsCommRt pRt, ref string pMsg) {
            List<GetAgentFollowByIsCommResult> _rtn = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(RptconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    //    pRt.pStatu.Contains(Convert.ToChar(0x0).ToString())
                    _rtn = _dc.GetAgentFollowByIsComm(pRt.pYearMth, pRt.pTeamRID, pRt.pStatus, pRt.pIsComm, pRt.pDeptCode).ToList();
                }
                pMsg = "OK";
                return _rtn;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<GetTeamMemberList_ByDeptCodeResult> GetTeamMemberList_ByDeptCode(GetTeamMemberList_ByDeptCodeRt pRt, ref string pMsg) {
            List<GetTeamMemberList_ByDeptCodeResult> _rtn = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(RptconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetTeamMemberList_ByDeptCode(pRt.pDeptCode, pRt.pTeamRid).ToList();
                }
                pMsg = "OK";
                return _rtn;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetMDAgentFollowMovementDtl_ImportV2Result> GetMDAgentFollowMovementDtl_ImportV2(GetMDAgentFollowMovementDtl_ImportV2Rt pRt, ref int? pErrCode, ref string pMsg) {
            List<GetMDAgentFollowMovementDtl_ImportV2Result> _rtnLst = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(RptconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<Share.Models.AgentFollowImportV2Model>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);

                    _rtnLst = _dc.GetMDAgentFollowMovementDtl_ImportV2(pXML, pRt.pUsrRid, pRt.pLineGrp, ref pErrCode, ref pMsg).ToList();
                }
                pMsg = "OK";
                return _rtnLst;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetMDAgentFollowMovementDtl_ImportV2", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public long SetProcessMDAgentFollowMovementDtlV2(SetProcessMDAgentFollowMovementDtlRt pRt, ref int? pErrCode, ref string pMsg) {
            long? _rtnRowID = 0;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement _pXML = null;
                    XElement _pMainXML = null;
                    string _pMainXMLStr = Transform.ToXML<GetMDAgentFollowMovement_ByRowIDResult>(pRt.pMainLst).InnerXml;
                    _pMainXML = XElement.Parse(_pMainXMLStr);

                    string _pXMLStr = Transform.ToXML<GetMDAgentFollowMovementDtlResult>(pRt.pLst).InnerXml;
                    _pXML = XElement.Parse(_pXMLStr);
                    _dc.SetProcessMDAgentFollowMovementDtlV2(_pMainXML, _pXML, pRt.bMainCompNo, 0, pRt.bNonceToken, 'Y', ref _rtnRowID, ref pErrCode, ref pMsg);
                }
                return _rtnRowID ?? 0;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public GetEAgentMDCompInfo_ByRowIDResult GetEAgentMDCompInfo_ByRowID(RollsMary.Data.RequestModels.GetByRowIdRt pRt, ref string pMsg) {
            GetEAgentMDCompInfo_ByRowIDResult _rtn = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(RptconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetEAgentMDCompInfo_ByRowID(pRt.RowID).ToList().FirstOrDefault();
                }
                pMsg = "OK";
                return _rtn;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetMemAgentFollowMovementDtl_ImportResult> GetMemAgentFollowMovementDtl_Import(GetMemAgentFollowMovementDtl_ImportRt pRt, ref int? pErrCode, ref string pMsg) {
            List<GetMemAgentFollowMovementDtl_ImportResult> _rtnLst = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(RptconnectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<Share.Models.MemAgentFollowImportModel>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);

                    _rtnLst = _dc.GetMemAgentFollowMovementDtl_Import(pXML, pRt.pUsrRid, pRt.pLineGrp, ref pErrCode, ref pMsg).ToList();
                }
                pMsg = "OK";
                return _rtnLst;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetMemAgentFollowMovementDtl_Import", _ex);
                throw new Exception(_ex.Message);
            }
        }
    }
}
