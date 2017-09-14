using AcsFabric.Data.Helper;
using RollsMary.Data.DataContext.MarketingContext;
using RollsMary.Data.RequestModels.Marketing;
//using RollsMary.Data.RequestModels.Marketing;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Xml.Linq;

namespace RollsMary.Data.Infos.Marketing {
    public class MarketingInfo {
        private string connectionString = RollsMary.Data.Properties.Settings.Default.RollsMaryConnectionString;

        public List<GetAgent_MDMonthlyReportResult> GetAgent_MDMonthlyReport(GetAgent_MDMonthlyReportRt pRt, ref string pMsg) {
            List<GetAgent_MDMonthlyReportResult> _rtnList = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(connectionString)) {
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

        public List<GetTeam_MDMonthlyReportResult> GetTeam_MDMonthlyReport(GetTeam_MDMonthlyReportRt pRt, ref string pMsg) {
            List<GetTeam_MDMonthlyReportResult> _rtnList = null;
            try {
                using (MarketingDataContext _dc = new MarketingDataContext(connectionString)) {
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
                using (MarketingDataContext _dc = new MarketingDataContext(connectionString)) {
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
                using (MarketingDataContext _dc = new MarketingDataContext(connectionString)) {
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
                using (MarketingDataContext _dc = new MarketingDataContext(connectionString)) {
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
                using (MarketingDataContext _dc = new MarketingDataContext(connectionString)) {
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
                using (MarketingDataContext _dc = new MarketingDataContext(connectionString)) {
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
                using (MarketingDataContext _dc = new MarketingDataContext(connectionString)) {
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
    }

}
