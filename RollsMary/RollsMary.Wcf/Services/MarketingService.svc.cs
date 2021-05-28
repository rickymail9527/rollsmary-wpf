using Newtonsoft.Json;
using RollsMary.Data;
using RollsMary.Data.Infos.Marketing;
using RollsMary.Data.RequestModels;
using RollsMary.Data.RequestModels.Marketing;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Wcf.Interfaces;
using RollsMary.Wcf.ResponseModels;
using RollsMary.Wcf.ResponseModels.Marketing;
using System;
using System.Linq;
using System.ServiceModel;

namespace RollsMary.Wcf.Services {

    // NOTE: You can use the "Rename" command on the "Refactor" menu to change the class name "MarketingService" in code, svc and config file together.
    // NOTE: In order to launch WCF Test Client for testing this service, please select MarketingService.svc or MarketingService.svc.cs at the Solution Explorer and start debugging.
    [ServiceBehavior(AddressFilterMode = AddressFilterMode.Any)]
    public class MarketingService : IMarketingService {

        public string GetTest() {
            return "OK";
        }


        public GetAgent_MDMonthlyReportRp GetAgent_MDMonthlyReport(GetAgent_MDMonthlyReportRt pRt) {
            GetAgent_MDMonthlyReportRp _rp = new GetAgent_MDMonthlyReportRp();
            string _msg = String.Empty;

            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetAgent_MDMonthlyReport(pRt, ref _msg);
                _rp.msg = _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        //2021-05-27 kim
        public GetAgentByAgentCodeUCRp_MD GetAgentByAgentCodeUC_MD(GetAgentByAgentCodeUCRt_MD pRt) {
            GetAgentByAgentCodeUCRp_MD _rp = new GetAgentByAgentCodeUCRp_MD();

            string _msg = String.Empty;

            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.mAgentData = _info.GetAgentByAgentCodeUC_MD(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.mAgentData = null;
            }

            return _rp;
        }
        public GetTeam_MDMonthlyReportRp GetTeam_MDMonthlyReport(GetTeam_MDMonthlyReportRt pRt) {
            GetTeam_MDMonthlyReportRp _rp = new GetTeam_MDMonthlyReportRp();
            string _msg = String.Empty;

            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetTeam_MDMonthlyReport(pRt, ref _msg);
                _rp.msg = _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetTeamTarget_MDMonthlyReportRp GetTeamTarget_MDMonthlyReport(GetTeamTarget_MDMonthlyReportRt pRt) {
            GetTeamTarget_MDMonthlyReportRp _rp = new GetTeamTarget_MDMonthlyReportRp();
            string _msg = String.Empty;

            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetTeamTarget_MDMonthlyReport(pRt, ref _msg);
                _rp.msg = _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetTeamRolling_MDMonthlyReportRp GetTeamRolling_MDMonthlyReport(GetTeamRolling_MDMonthlyReportRt pRt) {
            GetTeamRolling_MDMonthlyReportRp _rp = new GetTeamRolling_MDMonthlyReportRp();
            string _msg = String.Empty;

            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetTeamRolling_MDMonthlyReport(pRt, ref _msg);
                _rp.msg = _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetMDWinLossInfoRp GetMDWinLossInfo(GetMDWinLossInfoRt pRt) {
            GetMDWinLossInfoRp _rp = new GetMDWinLossInfoRp();
            string _msg = String.Empty;

            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetMDWinLossInfo(pRt, ref _msg);
                _rp.msg = _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetMDWinLossMthDtlRp GetMDWinLossMthDtl(GetMDWinLossInfoRt pRt) {
            GetMDWinLossMthDtlRp _rp = new GetMDWinLossMthDtlRp();
            string _msg = String.Empty;

            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetMDWinLossMthDtl(pRt, ref _msg);
                _rp.msg = _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetMDAgentCredit_AgentCodeInRp GetMDAgentCredit_AgentCodeIn(GetMDAgentCredit_AgentCodeInRt pRt) {
            GetMDAgentCredit_AgentCodeInRp _rp = new GetMDAgentCredit_AgentCodeInRp();
            string _msg = String.Empty;

            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetMDAgentCredit_AgentCodeIn(pRt, ref _msg);
                _rp.msg = _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public ResponseModels.GenAccessTokenRp GenAccessToken(RollsMary.Data.RequestModels.GenAccessTokenRt rt) {
            ResponseModels.GenAccessTokenRp _rp = new ResponseModels.GenAccessTokenRp();
            try {
                if (string.IsNullOrEmpty(rt.pParam)) {
                    throw new RequestException(ResultMsg.err_PARAMETER_ERROR.ToString());
                }
                RollsMary.Data.Infos.UtilInfo _info = new RollsMary.Data.Infos.UtilInfo();
                string _msg = string.Empty;
                _rp.bToken = _info.GenAccessToken(rt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

                return _rp;
            } catch (Exception _ex) {
                string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "OthersService_GenAccessToken", _ex, _exParam);
                _rp.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
            }
            return _rp;
        }

        public ResponseModels.Report.GetExcelExportRp ExcelExport(RollsMary.Data.RequestModels.GetExcelExportRt rt) {
            ResponseModels.Report.GetExcelExportRp _rp = new ResponseModels.Report.GetExcelExportRp();
            try {
                RollsMary.Data.Infos.ReportInfo _ri = new RollsMary.Data.Infos.ReportInfo();
                _rp.pData = _ri.GetExcelReport(rt.wReportToken);
                _rp.msg = "OK";
            } catch (RequestException _re) {
                string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
                if (string.IsNullOrWhiteSpace(_re.errorLog))
                    _exParam += ",@ip=" + _re.errorLog;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "StoreService_ExcelExport", _re, _exParam);
                _rp.msg = _re.Message;
            } catch (Exception _ex) {
                string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "StoreService_ExcelExport", _ex, _exParam);
                _rp.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
                _rp.msgInfo = AcsUtils.GetExceptionMsg(_ex);
            }
            return _rp;
        }

        public GetAgentMDRp GetAgentMD(GetAgentMDRt pRt) {
            GetAgentMDRp _rp = new GetAgentMDRp();
            string _msg = String.Empty;

            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetAgentMD(pRt, ref _msg);
                _rp.msg = _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public SetAgentMDRp SetAgentMD(SetAgentMDRt pRt) {
            SetAgentMDRp _rtn = new SetAgentMDRp();
            int? _ErrCode = 0;
            string _msg = string.Empty;
            try {
                MarketingInfo _info = new MarketingInfo();

                _rtn.wResult = _info.SetAgentMD(pRt, ref _ErrCode, ref _msg).FirstOrDefault();
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rtn.ErrCode = _ErrCode;

            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rtn;
        }


        public GetTripListRp GetTripList(GetTripListRt pRt) {
            GetTripListRp _rp = new GetTripListRp();
            string _msg = string.Empty;
            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetTripList(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetTrip_ByRowIDRp GetTrip_ByRowID(GetByRowIdRt pRt) {
            GetTrip_ByRowIDRp _rp = new GetTrip_ByRowIDRp();
            string _msg = string.Empty;
            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetTrip_ByRowID(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetTripDtlLst_ByTripRidRp GetTripDtlLst_ByTripRid(GetTripDtlLst_ByTripRidRt pRt) {
            GetTripDtlLst_ByTripRidRp _rp = new GetTripDtlLst_ByTripRidRp();
            string _msg = string.Empty;
            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetTripDtlLst_ByTripRid(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public SetBaseRp SetProcessTrip(SetProcessTripRt pRt) {
            SetBaseRp _rp = new SetBaseRp();
            string _msg = string.Empty;
            int? _errCode = null;
            try {
                MarketingInfo _info = new MarketingInfo();
                _info.SetProcessTrip(pRt, ref _errCode, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.ErrCode = _errCode;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }

        public SetBaseRp SetTripDtl(SetTripDtlRt pRt) {
            SetBaseRp _rp = new SetBaseRp();
            string _msg = string.Empty;
            int? _errCode = null;
            try {
                MarketingInfo _info = new MarketingInfo();
                _info.SetTripDtl(pRt, ref _errCode, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.ErrCode = _errCode;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }

        public GetTripDtlRp GetTripDtl(GetTripDtlRt pRt) {
            GetTripDtlRp _rp = new GetTripDtlRp();
            string _msg = string.Empty;
            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetTripDtl(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }


        #region "MD 客戶數據分析"
        public GetMD_AgentDataAnalysisRp GetMD_AgentDataAnalysis(GetMD_AgentDataAnalysisRt pRt) {
            GetMD_AgentDataAnalysisRp _rp = new GetMD_AgentDataAnalysisRp();
            string _msg = string.Empty;
            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetMD_AgentDataAnalysis(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetMD_AgentRollingAndWinLossRankRp GetMD_AgentRollingAndWinLossRank(GetMD_AgentRollingAndWinLossRankRt pRt) {
            GetMD_AgentRollingAndWinLossRankRp _rp = new GetMD_AgentRollingAndWinLossRankRp();
            string _msg = string.Empty;
            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetMD_AgentRollingAndWinLossRank(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        #endregion "MD 客戶數據分析"

        public GetCalendarInfoList_ByTripRidRp GetCalendarInfoList_ByTripRid(GetCalendarInfoList_ByTripRidRt pRt) {
            GetCalendarInfoList_ByTripRidRp _rp = new GetCalendarInfoList_ByTripRidRp();
            string _msg = string.Empty;
            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetCalendarInfoList_ByTripRid(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public RollsMary.Wcf.ResponseModels.Report.GetActiveRptRp ActiveRpt(RollsMary.Data.RequestModels.GetExcelExportRt rt) {
            RollsMary.Wcf.ResponseModels.Report.GetActiveRptRp _rp = new RollsMary.Wcf.ResponseModels.Report.GetActiveRptRp();
            try {
                RollsMary.Data.Infos.ReportInfo _ri = new RollsMary.Data.Infos.ReportInfo();
                _rp.pData = _ri.GetActiveReport(rt.wReportToken);
                _rp.msg = "OK";
            } catch (RequestException _re) {
                string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
                if (string.IsNullOrWhiteSpace(_re.errorLog))
                    _exParam += ",@ip=" + _re.errorLog;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "MarkeringService_ActiveRpt", _re, _exParam);
                _rp.msg = _re.Message;
            } catch (Exception _ex) {
                string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "MarkeringService_ActiveRpt", _ex, _exParam);
                _rp.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
                _rp.msgInfo = AcsUtils.GetExceptionMsg(_ex);
            }
            return _rp;
        }



        public GetTeamList_MarketingRp GetTeamList_Marketing(GetTeamList_MarketingRt pRt) {
            GetTeamList_MarketingRp _rp = new GetTeamList_MarketingRp();
            string _msg = string.Empty;
            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetTeamList_Marketing(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }
        public GetTeamMemberList_MarketingRp GetTeamMemberList_Marketing(GetTeamMemberList_MarketingRt pRt) {
            GetTeamMemberList_MarketingRp _rp = new GetTeamMemberList_MarketingRp();
            string _msg = string.Empty;
            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetTeamMemberList_Marketing(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }


        public GetMDAgentFollowMovementRp GetMDAgentFollowMovement(GetMDAgentFollowMovementRt pRt) {
            GetMDAgentFollowMovementRp _rp = new GetMDAgentFollowMovementRp();
            string _msg = string.Empty;
            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetMDAgentFollowMovement(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetMDAgentFollowMovementDtlRp GetMDAgentFollowMovementDtl(GetMDAgentFollowMovementDtlRt pRt) {
            GetMDAgentFollowMovementDtlRp _rp = new GetMDAgentFollowMovementDtlRp();
            string _msg = string.Empty;
            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetMDAgentFollowMovementDtl(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetMDAgentFollowMovement_ByRowIDRp GetMDAgentFollowMovement_ByRowID(GetMDAgentFollowMovement_ByRowIDRt pRt) {
            GetMDAgentFollowMovement_ByRowIDRp _rp = new GetMDAgentFollowMovement_ByRowIDRp();
            string _msg = string.Empty;
            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetMDAgentFollowMovement_ByRowID(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }
        public SetBaseRp SetProcessMDAgentFollowMovement(SetProcessMDAgentFollowMovementRt pRt) {
            SetBaseRp _rp = new SetBaseRp();
            string _msg = string.Empty;
            int? _errCode = null;
            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.ReturnRowID = _info.SetProcessMDAgentFollowMovement(pRt, ref _errCode, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.ErrCode = _errCode;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }
        public SetBaseRp SetProcessMDAgentFollowMovementDtl(SetProcessMDAgentFollowMovementDtlRt pRt) {
            SetBaseRp _rp = new SetBaseRp();
            string _msg = string.Empty;
            int? _errCode = null;
            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.ReturnRowID = _info.SetProcessMDAgentFollowMovementDtl(pRt, ref _errCode, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.ErrCode = _errCode;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }

        public GetTeamListByUsrIdRp GetTeamListByUsrId(GetTeamListByUsrIdRt pRt) {
            GetTeamListByUsrIdRp _rp = new GetTeamListByUsrIdRp();
            string _msg = string.Empty;
            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetTeamListByUsrId(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetMD_AgentLocationDataAnalysisRp GetMD_AgentLocationDataAnalysis(GetMD_AgentLocationDataAnalysisRt pRt) {
            GetMD_AgentLocationDataAnalysisRp _rp = new GetMD_AgentLocationDataAnalysisRp();
            string _msg = string.Empty;
            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetMD_AgentLocationDataAnalysis(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetMD_AgentLocationDataAnalysisDtlRp GetMD_AgentLocationDataAnalysisDtl(GetMD_AgentLocationDataAnalysisDtlRt pRt) {
            GetMD_AgentLocationDataAnalysisDtlRp _rp = new GetMD_AgentLocationDataAnalysisDtlRp();
            string _msg = string.Empty;
            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetMD_AgentLocationDataAnalysisDtl(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }


        public GetMDAgentFollowMovementDtl_ImportRp GetMDAgentFollowMovementDtl_Import(GetMDAgentFollowMovementDtl_ImportRt pRt) {
            GetMDAgentFollowMovementDtl_ImportRp _rp = new GetMDAgentFollowMovementDtl_ImportRp();
            string _msg = string.Empty;
            int? _msgCode = 0;
            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetMDAgentFollowMovementDtl_Import(pRt, ref _msgCode, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetMD_AgentSpecialIdentityDataAnalysisRp GetMD_AgentSpecialIdentityDataAnalysis() {
            GetMD_AgentSpecialIdentityDataAnalysisRp _rp = new GetMD_AgentSpecialIdentityDataAnalysisRp();
            string _msg = string.Empty;
            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetMD_AgentSpecialIdentityDataAnalysis(ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetMD_AgentDataAnalysis_V2_PlaceInRp GetMD_AgentDataAnalysis_V2_PlaceIn(GetMD_AgentDataAnalysis_V2Rt rt) {
            GetMD_AgentDataAnalysis_V2_PlaceInRp _rp = new GetMD_AgentDataAnalysis_V2_PlaceInRp();
            string _msg = string.Empty;
            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetMD_AgentDataAnalysis_V2_PlaceIn(rt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetMD_AgentDataAnalysis_V2_Top_PlaceInRp GetMD_AgentDataAnalysis_V2_Top_PlaceIn(GetMD_AgentDataAnalysis_V2Rt rt) {
            GetMD_AgentDataAnalysis_V2_Top_PlaceInRp _rp = new GetMD_AgentDataAnalysis_V2_Top_PlaceInRp();
            string _msg = string.Empty;
            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetMD_AgentDataAnalysis_V2_Top_PlaceIn(rt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetMD_AgentDataAnalysis_V2_AchieveRp GetMD_AgentDataAnalysis_V2_Achieve(GetMD_AgentDataAnalysis_V2Rt rt) {
            GetMD_AgentDataAnalysis_V2_AchieveRp _rp = new GetMD_AgentDataAnalysis_V2_AchieveRp();
            string _msg = string.Empty;
            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetMD_AgentDataAnalysis_V2_Achieve(rt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetMD_AgentDataAnalysis_V2_Top_AchieveRp GetMD_AgentDataAnalysis_V2_Top_Achieve(GetMD_AgentDataAnalysis_V2Rt rt) {
            GetMD_AgentDataAnalysis_V2_Top_AchieveRp _rp = new GetMD_AgentDataAnalysis_V2_Top_AchieveRp();
            string _msg = string.Empty;
            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetMD_AgentDataAnalysis_V2_Top_Achieve(rt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetMD_AgentDataAnalysis_V2_Top_MarkerRp GetMD_AgentDataAnalysis_V2_Top_Marker(GetMD_AgentDataAnalysis_V2Rt rt) {
            GetMD_AgentDataAnalysis_V2_Top_MarkerRp _rp = new GetMD_AgentDataAnalysis_V2_Top_MarkerRp();
            string _msg = string.Empty;
            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetMD_AgentDataAnalysis_V2_Top_Marker(rt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetMD_AgentDataAnalysis_V2_MarkerRp GetMD_AgentDataAnalysis_V2_Marker(GetMD_AgentDataAnalysis_V2Rt rt) {
            GetMD_AgentDataAnalysis_V2_MarkerRp _rp = new GetMD_AgentDataAnalysis_V2_MarkerRp();
            string _msg = string.Empty;
            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetMD_AgentDataAnalysis_V2_Marker(rt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetMD_AgentDataAnalysis_V2_Top_AgentRp GetMD_AgentDataAnalysis_V2_Top_Agent(GetMD_AgentDataAnalysis_V2Rt rt) {
            GetMD_AgentDataAnalysis_V2_Top_AgentRp _rp = new GetMD_AgentDataAnalysis_V2_Top_AgentRp();
            string _msg = string.Empty;
            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetMD_AgentDataAnalysis_V2_Top_Agent(rt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetMD_AgentDataAnalysis_V2_Top_UserInfoRp GetMD_AgentDataAnalysis_V2_Top_UserInfo(GetMD_AgentDataAnalysis_V2Rt rt) {
            GetMD_AgentDataAnalysis_V2_Top_UserInfoRp _rp = new GetMD_AgentDataAnalysis_V2_Top_UserInfoRp();
            string _msg = string.Empty;
            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetMD_AgentDataAnalysis_V2_Top_UserInfo(rt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetMD_AgentDataAnalysis_V2_ContactRp GetMD_AgentDataAnalysis_V2_Contact(GetMD_AgentDataAnalysis_V2Rt rt) {
            GetMD_AgentDataAnalysis_V2_ContactRp _rp = new GetMD_AgentDataAnalysis_V2_ContactRp();
            string _msg = string.Empty;
            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetMD_AgentDataAnalysis_V2_Contact(rt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetMD_AgentDataAnalysis_V2_Top_ContactRp GetMD_AgentDataAnalysis_V2_Top_Contact(GetMD_AgentDataAnalysis_V2Rt rt) {
            GetMD_AgentDataAnalysis_V2_Top_ContactRp _rp = new GetMD_AgentDataAnalysis_V2_Top_ContactRp();
            string _msg = string.Empty;
            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetMD_AgentDataAnalysis_V2_Top_Contact(rt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetMD_AgentDataAnalysis_V2_AccountStructureRp GetMD_AgentDataAnalysis_V2_AccountStructure(GetMD_AgentDataAnalysis_V2_AccountStructureRt rt) {
            GetMD_AgentDataAnalysis_V2_AccountStructureRp _rp = new GetMD_AgentDataAnalysis_V2_AccountStructureRp();
            string _msg = string.Empty;
            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetMD_AgentDataAnalysis_V2_AccountStructure(rt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetMD_AgentDataAnalysis_V2_AgentChangeRp GetMD_AgentDataAnalysis_V2_AgentChange(GetMD_AgentDataAnalysis_V2Rt rt) {
            GetMD_AgentDataAnalysis_V2_AgentChangeRp _rp = new GetMD_AgentDataAnalysis_V2_AgentChangeRp();
            string _msg = string.Empty;
            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetMD_AgentDataAnalysis_V2_AgentChange(rt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetMD_AgentDataAnalysis_V2_LocationRp GetMD_AgentDataAnalysis_V2_Location(GetMD_AgentDataAnalysis_V2Rt rt) {
            GetMD_AgentDataAnalysis_V2_LocationRp _rp = new GetMD_AgentDataAnalysis_V2_LocationRp();
            string _msg = string.Empty;
            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetMD_AgentDataAnalysis_V2_Location(rt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetMD_AgentDataAnalysis_V2_Top_KPIRp GetMD_AgentDataAnalysis_V2_Top_KPI(GetMD_AgentDataAnalysis_V2Rt rt) {
            GetMD_AgentDataAnalysis_V2_Top_KPIRp _rp = new GetMD_AgentDataAnalysis_V2_Top_KPIRp();
            string _msg = string.Empty;
            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetMD_AgentDataAnalysis_V2_Top_KPI(rt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }
        public GetMD_AgentDataAnalysis_V2_Top_KPI_V2Rp GetMD_AgentDataAnalysis_V2_Top_KPI_V2(GetMD_AgentDataAnalysis_V2Rt rt) {
            GetMD_AgentDataAnalysis_V2_Top_KPI_V2Rp _rp = new GetMD_AgentDataAnalysis_V2_Top_KPI_V2Rp();
            string _msg = string.Empty;
            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetMD_AgentDataAnalysis_V2_Top_KPI_V2(rt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetMD_AgentDataAnalysis_V2_NoOfDaysRp GetMD_AgentDataAnalysis_V2_NoOfDays(GetMD_AgentDataAnalysis_V2Rt rt) {
            GetMD_AgentDataAnalysis_V2_NoOfDaysRp _rp = new GetMD_AgentDataAnalysis_V2_NoOfDaysRp();
            string _msg = string.Empty;
            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetMD_AgentDataAnalysis_V2_NoOfDays(rt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }
        public GetMD_AgentDataAnalysis_V2_ProductRp GetMD_AgentDataAnalysis_V2_Product(GetMD_AgentDataAnalysis_V2Rt rt) {
            GetMD_AgentDataAnalysis_V2_ProductRp _rp = new GetMD_AgentDataAnalysis_V2_ProductRp();
            string _msg = string.Empty;
            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetMD_AgentDataAnalysis_V2_Product(rt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }
        public GetMD_AgentDataAnalysis_V2_CreditRp GetMD_AgentDataAnalysis_V2_Credit(GetMD_AgentDataAnalysis_V2Rt rt) {
            GetMD_AgentDataAnalysis_V2_CreditRp _rp = new GetMD_AgentDataAnalysis_V2_CreditRp();
            string _msg = string.Empty;
            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetMD_AgentDataAnalysis_V2_Credit(rt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetMD_AgentDataAnalysis_V2_AppointmentRp GetMD_AgentDataAnalysis_V2_Appointment(GetMD_AgentDataAnalysis_V2Rt rt) {
            GetMD_AgentDataAnalysis_V2_AppointmentRp _rp = new GetMD_AgentDataAnalysis_V2_AppointmentRp();
            string _msg = string.Empty;
            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetMD_AgentDataAnalysis_V2_Appointment(rt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetMDTeamList_MDD_V2Rp GetMDTeamList_MDD_V2(GetMDTeamList_MDD_V2Rt rt) {
            GetMDTeamList_MDD_V2Rp _rp = new GetMDTeamList_MDD_V2Rp();
            string _msg = string.Empty;
            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetMDTeamList_MDD_V2(rt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetMD_AgentDataAnalysis_V2_Manage_TeamGroupRp GetMD_AgentDataAnalysis_V2_Manage_TeamGroup(GetMD_AgentDataAnalysis_V2_Manage_TeamGroupRt rt) {
            GetMD_AgentDataAnalysis_V2_Manage_TeamGroupRp _rp = new GetMD_AgentDataAnalysis_V2_Manage_TeamGroupRp();
            string _msg = string.Empty;
            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetMD_AgentDataAnalysis_V2_Manage_TeamGroup(rt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetMD_AgentDataAnalysis_V2_Manage_IOURtnRatioRp GetMD_AgentDataAnalysis_V2_Manage_IOURtnRatio(GetMD_AgentDataAnalysis_V2Rt rt) {
            GetMD_AgentDataAnalysis_V2_Manage_IOURtnRatioRp _rp = new GetMD_AgentDataAnalysis_V2_Manage_IOURtnRatioRp();
            string _msg = string.Empty;
            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetMD_AgentDataAnalysis_V2_Manage_IOURtnRatio(rt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetMD_AgentDataAnalysis_V2_Manage_Top_UserInfoRp GetMD_AgentDataAnalysis_V2_Manage_Top_UserInfo(GetMD_AgentDataAnalysis_V2Rt rt) {
            GetMD_AgentDataAnalysis_V2_Manage_Top_UserInfoRp _rp = new GetMD_AgentDataAnalysis_V2_Manage_Top_UserInfoRp();
            string _msg = string.Empty;
            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetMD_AgentDataAnalysis_V2_Manage_Top_UserInfo(rt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetMDTeamMemberList_MDD_V2Rp GetMDTeamMemberList_MDD_V2(GetMD_AgentDataAnalysis_V2Rt rt) {
            GetMDTeamMemberList_MDD_V2Rp _rp = new GetMDTeamMemberList_MDD_V2Rp();
            string _msg = string.Empty;
            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetMDTeamMemberList_MDD_V2(rt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetMD_AgentDataAnalysis_V2_Manage_MeetingRp GetMD_AgentDataAnalysis_V2_Manage_Meeting(GetMD_AgentDataAnalysis_V2Rt rt) {
            GetMD_AgentDataAnalysis_V2_Manage_MeetingRp _rp = new GetMD_AgentDataAnalysis_V2_Manage_MeetingRp();
            string _msg = string.Empty;
            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetMD_AgentDataAnalysis_V2_Manage_Meeting(rt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }


        public GetMD_AgentDataAnalysis_V2_TeamCompareRp GetMD_AgentDataAnalysis_V2_TeamCompare(GetMD_AgentDataAnalysis_V2Rt rt) {
            GetMD_AgentDataAnalysis_V2_TeamCompareRp _rp = new GetMD_AgentDataAnalysis_V2_TeamCompareRp();
            string _msg = string.Empty;
            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetMD_AgentDataAnalysis_V2_TeamCompare(rt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetMD_AgentDataAnalysis_V2_Manage_DinnerRp GetMD_AgentDataAnalysis_V2_Manage_Dinner(GetMD_AgentDataAnalysis_V2Rt rt) {
            GetMD_AgentDataAnalysis_V2_Manage_DinnerRp _rp = new GetMD_AgentDataAnalysis_V2_Manage_DinnerRp();
            string _msg = string.Empty;
            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetMD_AgentDataAnalysis_V2_Manage_Dinner(rt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetTeamMemberList_MDDRp GetTeamMemberList_MDD(GetMD_AgentDataAnalysis_V2Rt rt) {
            GetTeamMemberList_MDDRp _rp = new GetTeamMemberList_MDDRp();
            string _msg = string.Empty;
            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetTeamMemberList_MDD(rt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetMD_AgentDataAnalysis_V2_Manage_Top_KPIRp GetMD_AgentDataAnalysis_V2_Manage_Top_KPI(GetMD_AgentDataAnalysis_V2Rt rt) {
            GetMD_AgentDataAnalysis_V2_Manage_Top_KPIRp _rp = new GetMD_AgentDataAnalysis_V2_Manage_Top_KPIRp();
            string _msg = string.Empty;
            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetMD_AgentDataAnalysis_V2_Manage_Top_KPI(rt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetMD_AgentDataAnalysis_V2_Manage_AccountStructureRp GetMD_AgentDataAnalysis_V2_Manage_AccountStructure(GetMD_AgentDataAnalysis_V2Rt rt) {
            GetMD_AgentDataAnalysis_V2_Manage_AccountStructureRp _rp = new GetMD_AgentDataAnalysis_V2_Manage_AccountStructureRp();
            string _msg = string.Empty;
            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetMD_AgentDataAnalysis_V2_Manage_AccountStructure(rt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetMD_AgentDataAnalysis_V2_Manage_AgentChangeRp GetMD_AgentDataAnalysis_V2_Manage_AgentChange(GetMD_AgentDataAnalysis_V2Rt rt) {
            GetMD_AgentDataAnalysis_V2_Manage_AgentChangeRp _rp = new GetMD_AgentDataAnalysis_V2_Manage_AgentChangeRp();
            string _msg = string.Empty;
            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetMD_AgentDataAnalysis_V2_Manage_AgentChange(rt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetMDTeamContactRp GetMDTeamContact(GetMDTeamContactRt pRt) {
            GetMDTeamContactRp _rp = new GetMDTeamContactRp();
            string _msg = string.Empty;
            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetMDTeamContact(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetMDTeamContactByTeamRp GetMDTeamContactByTeam(GetMDTeamContactByTeamRt pRt) {
            GetMDTeamContactByTeamRp _rp = new GetMDTeamContactByTeamRp();
            string _msg = string.Empty;
            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetMDTeamContactByTeam(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetRoleTargetLst_ByHeaderRp GetRoleTargetLst_ByHeader(GetRoleTargetRt pRt) {
            GetRoleTargetLst_ByHeaderRp _rp = new GetRoleTargetLst_ByHeaderRp();
            string _msg = string.Empty;
            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetRoleTargetLst_ByHeader(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetRoleTargetDtlRp GetRoleTargetDtl(GetRoleTargetRt pRt) {
            GetRoleTargetDtlRp _rp = new GetRoleTargetDtlRp();
            string _msg = string.Empty;
            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetRoleTargetDtl(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public SetRoleTargetSetRp SetRoleTargetSet(SetRoleTargetSetRt pRt) {
            SetRoleTargetSetRp _rp = new SetRoleTargetSetRp();
            string _msg = string.Empty;
            int? _errCode = 0;
            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wResult = _info.SetRoleTargetSet(pRt, ref _errCode, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.ErrCode = _errCode;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.ErrCode = _errCode;
                _rp.wResult = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetCRMContactTranLstRp GetCRMContactTranLst(GetCRMContactTranLstRt pRt) {
            GetCRMContactTranLstRp _rp = new GetCRMContactTranLstRp();
            string _msg = string.Empty;
            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetCRMContactTranLst(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetAgentLangRp GetAgentLang(RollsMary.Data.RequestModels.OnlyBaseRt pRt) {
            GetAgentLangRp _rp = new GetAgentLangRp();
            string _msg = string.Empty;
            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetAgentLang(ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetAgentTypeIdentityLstRp GetAgentTypeIdentityLst(GetAgentTypeIdentityLstRt pRt) {
            GetAgentTypeIdentityLstRp _rp = new GetAgentTypeIdentityLstRp();
            string _msg = string.Empty;
            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetAgentTypeIdentityLst(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetUsr_ByRowIDRp GetUsr_ByRowId(RollsMary.Data.RequestModels.GetByRowIdRt pRt) {
            GetUsr_ByRowIDRp _rp = new GetUsr_ByRowIDRp();
            string _msg = string.Empty;
            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetUsr_ByRowId(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetAgent_ByKeyRp GetAgent_ByKey(GetAgentByKeyRt pRt) {
            GetAgent_ByKeyRp _rp = new GetAgent_ByKeyRp();
            string _msg = string.Empty;
            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wResult = _info.GetAgent_ByKey(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wResult = null;
            }
            return _rp;
        }

        public GetEAgentMDLstRp GetEAgentMDLst(GetEAgentMDLstRt pRt) {
            GetEAgentMDLstRp _rp = new GetEAgentMDLstRp();
            string _msg = string.Empty;
            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetEAgentMDLst(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetEAgentMDInfoRp GetEAgentMDInfo(GetEAgentMDInfoRt pRt) {
            GetEAgentMDInfoRp _rp = new GetEAgentMDInfoRp();
            string _msg = string.Empty;
            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetEAgentMDInfo(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetEAgentMDCompInfoRp GetEAgentMDCompInfo(RollsMary.Data.RequestModels.GetByRowIdRt pRt) {
            GetEAgentMDCompInfoRp _rp = new GetEAgentMDCompInfoRp();
            string _msg = string.Empty;
            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetEAgentMDCompInfo(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetEAgentMDOtherInfoRp GetEAgentMDOtherInfo(RollsMary.Data.RequestModels.GetByRowIdRt pRt) {
            GetEAgentMDOtherInfoRp _rp = new GetEAgentMDOtherInfoRp();
            string _msg = string.Empty;
            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetEAgentMDOtherInfo(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetAgentMDTelRp GetAgentMDTel(GetAgentMDTelRt pRt) {
            GetAgentMDTelRp _rp = new GetAgentMDTelRp();
            string _msg = string.Empty;
            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetAgentMDTel(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }
        public SetProcessEAgentMDRp SetProcessEAgentMD(SetProcessEAgentMDRt pRt) {
            SetProcessEAgentMDRp _rtn = new SetProcessEAgentMDRp();
            int? _ErrCode = 0;
            string _msg = string.Empty;
            try {
                MarketingInfo _info = new MarketingInfo();

                _rtn.wResult = _info.SetProcessEAgentMD(pRt, ref _ErrCode, ref _msg);
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rtn.ErrCode = _ErrCode;

            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rtn;
        }

        public GetEAgentLastRecordRp GetEAgentLastRecord(GetEAgentLastRecordRt pRt) {
            GetEAgentLastRecordRp _rp = new GetEAgentLastRecordRp();
            string _msg = string.Empty;
            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetEAgentLastRecord(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetDocumentByRefRidRp GetDocumentByRefRid(GetDocumentByRefRidRt pRt) {
            GetDocumentByRefRidRp _rp = new GetDocumentByRefRidRp();
            string _msg = String.Empty;

            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetDocumentByRefRid(pRt);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetDocumentByCategoryType_MarketingRp GetDocumentByCategoryType_Marketing(GetDocumentByCategoryType_MarketingRt pRt) {
            GetDocumentByCategoryType_MarketingRp _rp = new GetDocumentByCategoryType_MarketingRp();
            string _msg = String.Empty;

            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetDocumentByCategoryType_Marketing(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wByteFileLst = new System.Collections.Generic.List<byte[]>();
                byte[] byteArray = null;
                //if (_rp.wLst.Count > 0) {
                //foreach (GetDocumentByCategoryTypeResult wResult in _rp.wLst) {
                //    Binary bin = wResult.wFileData;
                //    _rp.wByteFileLst.Add(bin.ToArray());
                //}
                //}
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public SetDocument_MarketingRp SetDocument_Marketing(SetDocument_MarketingRt pRt) {
            SetDocument_MarketingRp _rp = new SetDocument_MarketingRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.SetDocument(pRt, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.ErrCode = _ErrCode;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetMD_AgentDataAnalysis_V2_Manage_ContactRp GetMD_AgentDataAnalysis_V2_Manage_Contact(GetMD_AgentDataAnalysis_V2Rt rt) {
            GetMD_AgentDataAnalysis_V2_Manage_ContactRp _rp = new GetMD_AgentDataAnalysis_V2_Manage_ContactRp();
            string _msg = string.Empty;
            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetMD_AgentDataAnalysis_V2_Manage_Contact(rt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetEReturnMCommSetRp GetEReturnMCommSet(GetEReturnMCommSetRt rt) {
            GetEReturnMCommSetRp _rp = new GetEReturnMCommSetRp();
            string _msg = string.Empty;
            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetEReturnMCommSet(rt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public SetEReturnMCommSetRp SetEReturnMCommSet(SetEReturnMCommSetRt rt) {
            SetEReturnMCommSetRp _rp = new SetEReturnMCommSetRp();
            string _msg = string.Empty;
            int? _pErrCode = 0;

            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.SetEReturnMCommSet(rt, ref _pErrCode, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetMD_AgentDataAnalysis_V2_Top_MarkerCommRp GetMD_AgentDataAnalysis_V2_Top_MarkerComm(GetMD_AgentDataAnalysis_V2Rt rt) {
            GetMD_AgentDataAnalysis_V2_Top_MarkerCommRp _rp = new GetMD_AgentDataAnalysis_V2_Top_MarkerCommRp();
            string _msg = string.Empty;
            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetMD_AgentDataAnalysis_V2_Top_MarkerComm(rt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetMD_AgentDataAnalysis_V2_MarkerCommRp GetMD_AgentDataAnalysis_V2_MarkerComm(GetMD_AgentDataAnalysis_V2_MarkerCommRt rt) {
            GetMD_AgentDataAnalysis_V2_MarkerCommRp _rp = new GetMD_AgentDataAnalysis_V2_MarkerCommRp();
            string _msg = string.Empty;
            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetMD_AgentDataAnalysis_V2_MarkerComm(rt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }
        public SetLinkEAgentMDRp SetLinkEAgentMD(SetLinkEAgentMDRt pRt) {
            SetLinkEAgentMDRp _rtn = new SetLinkEAgentMDRp();
            int? _ErrCode = 0;
            string _msg = string.Empty;
            try {
                MarketingInfo _info = new MarketingInfo();

                _rtn.wResult = _info.SetLinkEAgentMD(pRt, ref _ErrCode, ref _msg);
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rtn.ErrCode = _ErrCode;

            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rtn;
        }

        public GetMD_AgentDataAnalysis_V2_MarkerComm_IOURTNRatioRp GetMD_AgentDataAnalysis_V2_MarkerComm_IOURTNRatio(GetMD_AgentDataAnalysis_V2Rt rt) {
            GetMD_AgentDataAnalysis_V2_MarkerComm_IOURTNRatioRp _rp = new GetMD_AgentDataAnalysis_V2_MarkerComm_IOURTNRatioRp();
            string _msg = string.Empty;
            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetMD_AgentDataAnalysis_V2_MarkerComm_IOURTNRatio(rt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetMD_AgentDataAnalysis_V2_AppointDinnerRp GetMD_AgentDataAnalysis_V2_AppointDinner(GetMD_AgentDataAnalysis_V2Rt rt) {
            GetMD_AgentDataAnalysis_V2_AppointDinnerRp _rp = new GetMD_AgentDataAnalysis_V2_AppointDinnerRp();
            string _msg = string.Empty;
            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetMD_AgentDataAnalysis_V2_AppointDinner(rt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetReturnMCommSetUsrRp GetReturnMCommSetUsr(GetReturnMCommSetUsrRt rt) {
            GetReturnMCommSetUsrRp _rp = new GetReturnMCommSetUsrRp();
            string _msg = string.Empty;
            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetReturnMCommSetUsr(rt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }


        public SetReturnMCommSetUsrRp SetReturnMCommSetUsr(SetReturnMCommSetUsrRt rt) {
            SetReturnMCommSetUsrRp _rp = new SetReturnMCommSetUsrRp();
            string _msg = string.Empty;
            int? _pErrCode = 0;

            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.SetReturnMCommSetUsr(rt, ref _pErrCode, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetUsrFilterRp GetUsrFilter(GetUsrFilterRt rt) {
            GetUsrFilterRp _rp = new GetUsrFilterRp();
            string _msg = string.Empty;
            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetUsrFilter(rt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }


        public GetSpecifyDinnerRp GetSpecifyDinner(GetSpecifyDinnerRt pRt) {
            GetSpecifyDinnerRp _rp = new GetSpecifyDinnerRp();

            string _msg = String.Empty;

            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetSpecifyDinner(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Select(d => d.wRecordCount).FirstOrDefault();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }


        public SetSpecifyDinnerRp SetSpecifyDinner(SetSpecifyDinnerRt pRt) {
            SetSpecifyDinnerRp _rp = new SetSpecifyDinnerRp();
            string _msg = string.Empty;
            int? _errCode = 0;

            try {
                MarketingInfo _info = new MarketingInfo();
                _info.SetSpecifyDinner(pRt, ref _errCode, ref _msg);
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rp;
        }
        public GetAgentFollowByIsCommRp GetAgentFollowByIsComm(GetAgentFollowByIsCommRt pRt) {
            GetAgentFollowByIsCommRp _rp = new GetAgentFollowByIsCommRp();
            string _msg = String.Empty;

            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetAgentFollowByIsComm(pRt, ref _msg);
                _rp.msg = _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;

        }
        public GetTeamMemberList_ByDeptCodeRp GetTeamMemberList_ByDeptCode(GetTeamMemberList_ByDeptCodeRt pRt) {
            GetTeamMemberList_ByDeptCodeRp _rp = new GetTeamMemberList_ByDeptCodeRp();
            string _msg = String.Empty;

            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetTeamMemberList_ByDeptCode(pRt, ref _msg);
                _rp.msg = _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;

        }
        public GetKPIReturnMCommSetRp GetKPIReturnMCommSet(GetKPIReturnMCommSetRt pRt) {
            GetKPIReturnMCommSetRp _rp = new GetKPIReturnMCommSetRp();

            string _msg = String.Empty;

            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetKPIReturnMCommSet(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }


        public GetKPICommSetRp GetKPICommSet(GetKPICommSetRt pRt) {
            GetKPICommSetRp _rp = new GetKPICommSetRp();

            string _msg = String.Empty;

            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetKPICommSet(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public SetKPICommSetRp SetKPICommSet(SetKPICommSetRt pRt) {
            SetKPICommSetRp _rp = new SetKPICommSetRp();
            string _msg = string.Empty;
            int? _errCode = 0;

            try {
                MarketingInfo _info = new MarketingInfo();
                _info.SetKPICommSet(pRt, ref _errCode, ref _msg);
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetKPIRoleCommSetRp GetKPIRoleCommSet(GetKPIRoleCommSetRt pRt) {
            GetKPIRoleCommSetRp _rp = new GetKPIRoleCommSetRp();

            string _msg = String.Empty;

            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetKPIRoleCommSet(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }



        public GetKPITeamTargetLstRp GetKPITeamTargetLst(GetKPITeamTargetLstRt pRt) {
            GetKPITeamTargetLstRp _rp = new GetKPITeamTargetLstRp();

            string _msg = String.Empty;

            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetKPITeamTargetLst(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetKPITeamTargetDtlRp GetKPITeamTargetDtl(GetKPITeamTargetLstRt pRt) {
            GetKPITeamTargetDtlRp _rp = new GetKPITeamTargetDtlRp();

            string _msg = String.Empty;

            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetKPITeamTargetDtl(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }



        public SetKPITeamTargetRp SetKPITeamTarget(SetKPITeamTargetRt pRt) {
            SetKPITeamTargetRp _rp = new SetKPITeamTargetRp();
            string _msg = string.Empty;
            int? _errCode = 0;
            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wResult = _info.SetKPITeamTarget(pRt, ref _errCode, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.ErrCode = _errCode;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.ErrCode = _errCode;
                _rp.wResult = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetVIPAgentFollowMovementDtl_ImportRp GetVIPAgentFollowMovementDtl_Import(GetVIPAgentFollowMovementDtl_ImportRt pRt) {
            GetVIPAgentFollowMovementDtl_ImportRp _rp = new GetVIPAgentFollowMovementDtl_ImportRp();
            string _msg = string.Empty;
            int? _msgCode = 0;
            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetVIPAgentFollowMovementDtl_Import(pRt, ref _msgCode, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetGiftLstRp GetGiftLst(GetGiftLstRt pRt) {
            GetGiftLstRp _rp = new GetGiftLstRp();
            string _msg = String.Empty;
            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetGiftLst(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }


        public SetAgentFollowInfoByDateRp SetAgentFollowInfoByDate(SetAgentFollowInfoByDateRt pRt) {
            SetAgentFollowInfoByDateRp _rtn = new SetAgentFollowInfoByDateRp();

            int? _ErrCode = 0;
            string _msg = String.Empty;
            try {
                MarketingInfo _info = new MarketingInfo();
                _rtn.wResult = _info.SetAgentFollowInfoByDate(pRt, ref _ErrCode, ref _msg);
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rtn.wResult = null;
            }
            return _rtn;
        }

        public GetMDAgentFollowMovementDtl_ImportV2Rp GetMDAgentFollowMovementDtl_ImportV2(GetMDAgentFollowMovementDtl_ImportV2Rt pRt) {
            GetMDAgentFollowMovementDtl_ImportV2Rp _rp = new GetMDAgentFollowMovementDtl_ImportV2Rp();
            string _msg = string.Empty;
            int? _msgCode = 0;
            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetMDAgentFollowMovementDtl_ImportV2(pRt, ref _msgCode, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public SetBaseRp SetProcessMDAgentFollowMovementDtlV2(SetProcessMDAgentFollowMovementDtlRt pRt) {
            SetBaseRp _rp = new SetBaseRp();
            string _msg = string.Empty;
            int? _errCode = null;
            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.ReturnRowID = _info.SetProcessMDAgentFollowMovementDtlV2(pRt, ref _errCode, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.ErrCode = _errCode;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }

        public GetEAgentMDCompInfoByRowIDRp GetEAgentMDCompInfo_ByRowID(RollsMary.Data.RequestModels.GetByRowIdRt pRt) {
            GetEAgentMDCompInfoByRowIDRp _rp = new GetEAgentMDCompInfoByRowIDRp();
            string _msg = string.Empty;
            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wResult = _info.GetEAgentMDCompInfo_ByRowID(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wResult = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetMemAgentFollowMovementDtl_ImportRp GetMemAgentFollowMovementDtl_Import(GetMemAgentFollowMovementDtl_ImportRt pRt) {
            GetMemAgentFollowMovementDtl_ImportRp _rp = new GetMemAgentFollowMovementDtl_ImportRp();
            string _msg = string.Empty;
            int? _msgCode = 0;
            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetMemAgentFollowMovementDtl_Import(pRt, ref _msgCode, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }
    }
}
