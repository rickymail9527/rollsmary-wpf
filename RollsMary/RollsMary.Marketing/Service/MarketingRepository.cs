using RollsMary.Marketing.MarketingService;
using RollsMary.Share.Class;
using RollsMary.Share.Global;
using System;
using System.Linq;
using System.Threading.Tasks;

namespace RollsMary.Marketing.Service {
    public class MarketingRepository : IMarketingRepository {


        private MarketingServiceClient CreateClient() {
            CustomHttpBinding _certBaseBinding = new CustomHttpBinding(SysInfo.USE_HTTPS);
            MarketingServiceClient _client = new MarketingServiceClient(_certBaseBinding, ConnectionSet.MarketingEndpointAddress);
            Share.Utils.ConfigureCustomBinding<IMarketingService>(_client);
            return _client;
        }

        public async Task<GetAgent_MDMonthlyReportRp> GetAgent_MDMonthlyReportAsync(GetAgent_MDMonthlyReportRt pRt) {
            GetAgent_MDMonthlyReportRp _rtn = new GetAgent_MDMonthlyReportRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgent_MDMonthlyReportAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        //2021-05-27 kim
        public GetAgentByAgentCodeUCRp_MD GetAgentByAgentCodeUC_MD(GetAgentByAgentCodeUCRt_MD pGetAgentByAgentCodeUCRt_MD) {
            GetAgentByAgentCodeUCRp_MD _rtn = new GetAgentByAgentCodeUCRp_MD();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetAgentByAgentCodeUC_MD(pGetAgentByAgentCodeUCRt_MD);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }



        public async Task<GetTeam_MDMonthlyReportRp> GetTeam_MDMonthlyReportAsync(GetTeam_MDMonthlyReportRt pRt) {
            GetTeam_MDMonthlyReportRp _rtn = new GetTeam_MDMonthlyReportRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetTeam_MDMonthlyReportAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetTeamTarget_MDMonthlyReportRp> GetTeamTarget_MDMonthlyReportAsync(GetTeamTarget_MDMonthlyReportRt pRt) {
            GetTeamTarget_MDMonthlyReportRp _rtn = new GetTeamTarget_MDMonthlyReportRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetTeamTarget_MDMonthlyReportAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetTeamRolling_MDMonthlyReportRp> GetTeamRolling_MDMonthlyReportAsync(GetTeamRolling_MDMonthlyReportRt pRt) {
            GetTeamRolling_MDMonthlyReportRp _rtn = new GetTeamRolling_MDMonthlyReportRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetTeamRolling_MDMonthlyReportAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetMDWinLossInfoRp> GetMDWinLossInfoAsync(GetMDWinLossInfoRt pRt) {
            GetMDWinLossInfoRp _rtn = new GetMDWinLossInfoRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetMDWinLossInfoAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetMDWinLossMthDtlRp> GetMDWinLossMthDtlAsync(GetMDWinLossInfoRt pRt) {
            GetMDWinLossMthDtlRp _rtn = new GetMDWinLossMthDtlRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetMDWinLossMthDtlAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public async Task<GetMDAgentCredit_AgentCodeInRp> GetMDAgentCredit_AgentCodeInAsync(GetMDAgentCredit_AgentCodeInRt pRt) {
            GetMDAgentCredit_AgentCodeInRp _rtn = new GetMDAgentCredit_AgentCodeInRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetMDAgentCredit_AgentCodeInAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GenAccessTokenRp> GenAccessToken(string pParam) {
            GenAccessTokenRp _rtn = new GenAccessTokenRp();
            using (var _client = CreateClient()) {
                try {
                    GenAccessTokenRt _rt = new GenAccessTokenRt() { pParam = pParam, bUsrId = LoginInfo.wUserId, bIp = LoginInfo.wCurrentIp };
                    _rtn = await _client.GenAccessTokenAsync(_rt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetExcelExportRp> GetExcelExport(string pToken) {
            GetExcelExportRp _rtn = new GetExcelExportRp();
            try {
                using (var _client = CreateClient()) {
                    GetExcelExportRt _rt = new GetExcelExportRt();
                    _rt.wReportToken = pToken;
                    _rtn = await _client.ExcelExportAsync(_rt);
                }
            } catch (Exception ex) {
                throw ex;
            }
            return _rtn;
        }

        public async Task<GetAgentMDRp> GetAgentMDAsync(GetAgentMDRt pRt) {
            GetAgentMDRp _rtn = new GetAgentMDRp();
            try {
                using (var _client = CreateClient()) {
                    _rtn = await _client.GetAgentMDAsync(pRt);
                }

            } catch (Exception ex) {
                throw ex;
            }
            return _rtn;
        }

        public async Task<SetAgentMDRp> SetAgentMDAsync(SetAgentMDRt pRt) {
            SetAgentMDRp _rtn = new SetAgentMDRp();
            try {
                using (var _client = CreateClient()) {
                    _rtn = await _client.SetAgentMDAsync(pRt);
                }

            } catch (Exception ex) {
                throw ex;
            }
            return _rtn;
        }

        public async Task<SetAgentFollowInfoByDateRp> SetAgentFollowInfoByDate(SetAgentFollowInfoByDateRt pRt) {
            SetAgentFollowInfoByDateRp _rtn = new SetAgentFollowInfoByDateRp();
            try {
                using (var _client = CreateClient()) {
                    _rtn = await _client.SetAgentFollowInfoByDateAsync(pRt);
                }

            } catch (Exception ex) {
                throw ex;
            }
            return _rtn;
        }


        public async Task<GetAgentFollowByIsCommRp> GetAgentFollowByIsComm(GetAgentFollowByIsCommRt pRt) {
            GetAgentFollowByIsCommRp _rtn = new GetAgentFollowByIsCommRp();
            try {
                using (var _client = CreateClient()) {
                    _rtn = await _client.GetAgentFollowByIsCommAsync(pRt);
                }

            } catch (Exception ex) {
                throw ex;
            }
            return _rtn;
        }


        public async Task<GetTeamMemberList_ByDeptCodeRp> GetTeamMemberList_ByDeptCode(GetTeamMemberList_ByDeptCodeRt pRt) {
            GetTeamMemberList_ByDeptCodeRp _rtn = new GetTeamMemberList_ByDeptCodeRp();
            try {
                using (var _client = CreateClient()) {
                    _rtn = _client.GetTeamMemberList_ByDeptCode(pRt);
                }

            } catch (Exception ex) {
                throw ex;
            }
            return _rtn;
        }





        public async Task<GetTripListRp> GetTripList(GetTripListRt pRt) {
            GetTripListRp _rtn = new GetTripListRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetTripListAsync(pRt);

                } catch (Exception ex) {

                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetTrip_ByRowIDRp> GetTrip_ByRowID(GetByRowIdRt pRt) {
            GetTrip_ByRowIDRp _rtn = new GetTrip_ByRowIDRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetTrip_ByRowIDAsync(pRt);

                } catch (Exception ex) {

                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetTripDtlLst_ByTripRidRp> GetTripDtlLst_ByTripRid(GetTripDtlLst_ByTripRidRt pRt) {
            GetTripDtlLst_ByTripRidRp _rtn = new GetTripDtlLst_ByTripRidRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetTripDtlLst_ByTripRidAsync(pRt);

                } catch (Exception ex) {

                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<SetBaseRp> SetProcessTrip(SetProcessTripRt pRt) {
            SetBaseRp _rtn = new SetBaseRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetProcessTripAsync(pRt);

                } catch (Exception ex) {

                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<SetBaseRp> SetTripDtl(SetTripDtlRt pRt) {
            SetBaseRp _rtn = new SetBaseRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetTripDtlAsync(pRt);

                } catch (Exception ex) {

                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetTripDtlRp> GetTripDtl(GetTripDtlRt pRt) {
            GetTripDtlRp _rtn = new GetTripDtlRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetTripDtlAsync(pRt);

                } catch (Exception ex) {

                    throw ex;
                }
            }
            return _rtn;
        }
        public async Task<GetTeamList_MarketingRp> GetTeamList_MarketingAsync(GetTeamList_MarketingRt pRt) {
            GetTeamList_MarketingRp _rtn = new GetTeamList_MarketingRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetTeamList_MarketingAsync(pRt);

                } catch (Exception ex) {

                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetTeamMemberList_MarketingRp> GetTeamMemberList_MarketingAsync(GetTeamMemberList_MarketingRt pRt) {
            GetTeamMemberList_MarketingRp _rtn = new GetTeamMemberList_MarketingRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetTeamMemberList_MarketingAsync(pRt);

                } catch (Exception ex) {

                    throw ex;
                }
            }
            return _rtn;
        }

        public GetTeamList_MarketingRp GetTeamList_Marketing(GetTeamList_MarketingRt pRt) {
            GetTeamList_MarketingRp _rtn = new GetTeamList_MarketingRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetTeamList_Marketing(pRt);

                } catch (Exception ex) {

                    throw ex;
                }
            }
            return _rtn;
        }

        public GetTeamMemberList_MarketingRp GetTeamMemberList_Marketing(GetTeamMemberList_MarketingRt pRt) {
            GetTeamMemberList_MarketingRp _rtn = new GetTeamMemberList_MarketingRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetTeamMemberList_Marketing(pRt);

                } catch (Exception ex) {

                    throw ex;
                }
            }
            return _rtn;
        }


        public async Task<GetMDAgentFollowMovementRp> GetMDAgentFollowMovementAsync(GetMDAgentFollowMovementRt pRt) {
            GetMDAgentFollowMovementRp _rtn = new GetMDAgentFollowMovementRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetMDAgentFollowMovementAsync(pRt);

                } catch (Exception ex) {

                    throw ex;
                }
            }
            return _rtn;
        }
        public async Task<GetMDAgentFollowMovementDtlRp> GetMDAgentFollowMovementDtlAsync(GetMDAgentFollowMovementDtlRt pRt) {
            GetMDAgentFollowMovementDtlRp _rtn = new GetMDAgentFollowMovementDtlRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetMDAgentFollowMovementDtlAsync(pRt);

                } catch (Exception ex) {

                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetMDAgentFollowMovement_ByRowIDRp> GetMDAgentFollowMovement_ByRowIDAsync(GetMDAgentFollowMovement_ByRowIDRt pRt) {
            GetMDAgentFollowMovement_ByRowIDRp _rtn = new GetMDAgentFollowMovement_ByRowIDRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetMDAgentFollowMovement_ByRowIDAsync(pRt);

                } catch (Exception ex) {

                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<SetBaseRp> SetProcessMDAgentFollowMovement(SetProcessMDAgentFollowMovementRt pRt) {
            SetBaseRp _rtn = new SetBaseRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetProcessMDAgentFollowMovementAsync(pRt);

                } catch (Exception ex) {

                    throw ex;
                }
            }
            return _rtn;
        }
        public async Task<SetBaseRp> SetProcessMDAgentFollowMovementDtl(SetProcessMDAgentFollowMovementDtlRt pRt) {
            SetBaseRp _rtn = new SetBaseRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetProcessMDAgentFollowMovementDtlAsync(pRt);

                } catch (Exception ex) {

                    throw ex;
                }
            }
            return _rtn;
        }

        #region "MD 客戶數據分析"
        public async Task<GetMD_AgentDataAnalysisRp> GetMD_AgentDataAnalysis(GetMD_AgentDataAnalysisRt pRt) {
            GetMD_AgentDataAnalysisRp _rtn = new GetMD_AgentDataAnalysisRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetMD_AgentDataAnalysisAsync(pRt);

                } catch (Exception _ex) {

                    throw _ex;
                }
                return _rtn;
            }
        }

        public async Task<GetMD_AgentRollingAndWinLossRankRp> GetMD_AgentRollingAndWinLossRank(GetMD_AgentRollingAndWinLossRankRt pRt) {
            GetMD_AgentRollingAndWinLossRankRp _rtn = new GetMD_AgentRollingAndWinLossRankRp();
            using (var _client = CreateClient()) {
                try {

                    _rtn = await _client.GetMD_AgentRollingAndWinLossRankAsync(pRt);
                } catch (Exception _ex) {

                    throw _ex;
                }
                return _rtn;
            }
        }

        public async Task<GetCalendarInfoList_ByTripRidRp> GetCalendarInfoList_ByTripRid(GetCalendarInfoList_ByTripRidRt pRt) {
            GetCalendarInfoList_ByTripRidRp _rtn = new GetCalendarInfoList_ByTripRidRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCalendarInfoList_ByTripRidAsync(pRt);

                } catch (Exception ex) {

                    throw ex;
                }
            }
            return _rtn;
        }
        #endregion "MD 客戶數據分析"

        public async Task<GetActiveRptRp> GetActiveReport(string pToken) {
            GetActiveRptRp _rtn = new GetActiveRptRp();
            try {
                using (var _client = CreateClient()) {
                    GetExcelExportRt _rt = new GetExcelExportRt();
                    _rt.wReportToken = pToken;
                    _rt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.ActiveRptAsync(_rt);
                }
            } catch (Exception ex) {
                throw ex;
            }
            return _rtn;
        }

        public async Task<GetTeamListByUsrIdRp> GetTeamListByUsrId(GetTeamListByUsrIdRt pRt) {
            GetTeamListByUsrIdRp _rtn = new GetTeamListByUsrIdRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetTeamListByUsrIdAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetMD_AgentLocationDataAnalysisRp> GetMD_AgentLocationDataAnalysis(GetMD_AgentLocationDataAnalysisRt pRt) {
            GetMD_AgentLocationDataAnalysisRp _rtn = new GetMD_AgentLocationDataAnalysisRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetMD_AgentLocationDataAnalysisAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetMD_AgentLocationDataAnalysisDtlRp> GetMD_AgentLocationDataAnalysisDtl(GetMD_AgentLocationDataAnalysisDtlRt pRt) {
            GetMD_AgentLocationDataAnalysisDtlRp _rtn = new GetMD_AgentLocationDataAnalysisDtlRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetMD_AgentLocationDataAnalysisDtlAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }


        public async Task<GetMDAgentFollowMovementDtl_ImportRp> GetMDAgentFollowMovementDtl_ImportAsync(GetMDAgentFollowMovementDtl_ImportRt pRt) {
            GetMDAgentFollowMovementDtl_ImportRp _rtn = new GetMDAgentFollowMovementDtl_ImportRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetMDAgentFollowMovementDtl_ImportAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetMD_AgentSpecialIdentityDataAnalysisRp> GetMD_AgentSpecialIdentityDataAnalysisAsync() {
            GetMD_AgentSpecialIdentityDataAnalysisRp _rtn = new GetMD_AgentSpecialIdentityDataAnalysisRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetMD_AgentSpecialIdentityDataAnalysisAsync();
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetMD_AgentDataAnalysis_V2_Top_AchieveRp> GetMD_AgentDataAnalysis_V2_Top_AchieveAsync(GetMD_AgentDataAnalysis_V2Rt rt) {
            GetMD_AgentDataAnalysis_V2_Top_AchieveRp _rtn = new GetMD_AgentDataAnalysis_V2_Top_AchieveRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetMD_AgentDataAnalysis_V2_Top_AchieveAsync(rt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetMD_AgentDataAnalysis_V2_AchieveRp> GetMD_AgentDataAnalysis_V2_AchieveAsync(GetMD_AgentDataAnalysis_V2Rt rt) {
            GetMD_AgentDataAnalysis_V2_AchieveRp _rtn = new GetMD_AgentDataAnalysis_V2_AchieveRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetMD_AgentDataAnalysis_V2_AchieveAsync(rt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetMD_AgentDataAnalysis_V2_Top_PlaceInRp> GetMD_AgentDataAnalysis_V2_Top_PlaceInAsync(GetMD_AgentDataAnalysis_V2Rt rt) {
            GetMD_AgentDataAnalysis_V2_Top_PlaceInRp _rtn = new GetMD_AgentDataAnalysis_V2_Top_PlaceInRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetMD_AgentDataAnalysis_V2_Top_PlaceInAsync(rt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetMD_AgentDataAnalysis_V2_PlaceInRp> GetMD_AgentDataAnalysis_V2_PlaceInAsync(GetMD_AgentDataAnalysis_V2Rt rt) {
            GetMD_AgentDataAnalysis_V2_PlaceInRp _rtn = new GetMD_AgentDataAnalysis_V2_PlaceInRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetMD_AgentDataAnalysis_V2_PlaceInAsync(rt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetMD_AgentDataAnalysis_V2_Top_MarkerRp> GetMD_AgentDataAnalysis_V2_Top_MarkerAsync(GetMD_AgentDataAnalysis_V2Rt rt) {
            GetMD_AgentDataAnalysis_V2_Top_MarkerRp _rtn = new GetMD_AgentDataAnalysis_V2_Top_MarkerRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetMD_AgentDataAnalysis_V2_Top_MarkerAsync(rt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public async Task<GetMD_AgentDataAnalysis_V2_MarkerRp> GetMD_AgentDataAnalysis_V2_MarkerAsync(GetMD_AgentDataAnalysis_V2Rt rt) {
            GetMD_AgentDataAnalysis_V2_MarkerRp _rtn = new GetMD_AgentDataAnalysis_V2_MarkerRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetMD_AgentDataAnalysis_V2_MarkerAsync(rt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public async Task<GetMD_AgentDataAnalysis_V2_Top_AgentRp> GetMD_AgentDataAnalysis_V2_Top_AgentAsync(GetMD_AgentDataAnalysis_V2Rt rt) {
            GetMD_AgentDataAnalysis_V2_Top_AgentRp _rtn = new GetMD_AgentDataAnalysis_V2_Top_AgentRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetMD_AgentDataAnalysis_V2_Top_AgentAsync(rt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public async Task<GetMD_AgentDataAnalysis_V2_Top_UserInfoRp> GetMD_AgentDataAnalysis_V2_Top_UserInfoAsync(GetMD_AgentDataAnalysis_V2Rt rt) {
            GetMD_AgentDataAnalysis_V2_Top_UserInfoRp _rtn = new GetMD_AgentDataAnalysis_V2_Top_UserInfoRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetMD_AgentDataAnalysis_V2_Top_UserInfoAsync(rt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetMD_AgentDataAnalysis_V2_Top_ContactRp> GetMD_AgentDataAnalysis_V2_Top_ContactAsync(GetMD_AgentDataAnalysis_V2Rt rt) {
            GetMD_AgentDataAnalysis_V2_Top_ContactRp _rtn = new GetMD_AgentDataAnalysis_V2_Top_ContactRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetMD_AgentDataAnalysis_V2_Top_ContactAsync(rt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetMD_AgentDataAnalysis_V2_AccountStructureRp> GetMD_AgentDataAnalysis_V2_AccountStructureAsync(GetMD_AgentDataAnalysis_V2_AccountStructureRt rt) {
            GetMD_AgentDataAnalysis_V2_AccountStructureRp _rtn = new GetMD_AgentDataAnalysis_V2_AccountStructureRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetMD_AgentDataAnalysis_V2_AccountStructureAsync(rt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetMD_AgentDataAnalysis_V2_AgentChangeRp> GetMD_AgentDataAnalysis_V2_AgentChangeAsync(GetMD_AgentDataAnalysis_V2Rt rt) {
            GetMD_AgentDataAnalysis_V2_AgentChangeRp _rtn = new GetMD_AgentDataAnalysis_V2_AgentChangeRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetMD_AgentDataAnalysis_V2_AgentChangeAsync(rt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetMD_AgentDataAnalysis_V2_LocationRp> GetMD_AgentDataAnalysis_V2_LocationAsync(GetMD_AgentDataAnalysis_V2Rt rt) {
            GetMD_AgentDataAnalysis_V2_LocationRp _rtn = new GetMD_AgentDataAnalysis_V2_LocationRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetMD_AgentDataAnalysis_V2_LocationAsync(rt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetMD_AgentDataAnalysis_V2_ContactRp> GetMD_AgentDataAnalysis_V2_ContactAsync(GetMD_AgentDataAnalysis_V2Rt rt) {
            GetMD_AgentDataAnalysis_V2_ContactRp _rtn = new GetMD_AgentDataAnalysis_V2_ContactRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetMD_AgentDataAnalysis_V2_ContactAsync(rt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetMD_AgentDataAnalysis_V2_Top_KPIRp> GetMD_AgentDataAnalysis_V2_Top_KPIAsync(GetMD_AgentDataAnalysis_V2Rt rt) {
            GetMD_AgentDataAnalysis_V2_Top_KPIRp _rtn = new GetMD_AgentDataAnalysis_V2_Top_KPIRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetMD_AgentDataAnalysis_V2_Top_KPIAsync(rt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetMD_AgentDataAnalysis_V2_Top_KPI_V2Rp> GetMD_AgentDataAnalysis_V2_Top_KPI_V2Async(GetMD_AgentDataAnalysis_V2Rt rt) {
            GetMD_AgentDataAnalysis_V2_Top_KPI_V2Rp _rtn = new GetMD_AgentDataAnalysis_V2_Top_KPI_V2Rp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetMD_AgentDataAnalysis_V2_Top_KPI_V2Async(rt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetMD_AgentDataAnalysis_V2_NoOfDaysRp> GetMD_AgentDataAnalysis_V2_NoOfDaysAsync(GetMD_AgentDataAnalysis_V2Rt rt) {
            GetMD_AgentDataAnalysis_V2_NoOfDaysRp _rtn = new GetMD_AgentDataAnalysis_V2_NoOfDaysRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetMD_AgentDataAnalysis_V2_NoOfDaysAsync(rt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public async Task<GetMD_AgentDataAnalysis_V2_ProductRp> GetMD_AgentDataAnalysis_V2_ProductAsync(GetMD_AgentDataAnalysis_V2Rt rt) {
            GetMD_AgentDataAnalysis_V2_ProductRp _rtn = new GetMD_AgentDataAnalysis_V2_ProductRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetMD_AgentDataAnalysis_V2_ProductAsync(rt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetMD_AgentDataAnalysis_V2_CreditRp> GetMD_AgentDataAnalysis_V2_CreditAsync(GetMD_AgentDataAnalysis_V2Rt rt) {
            GetMD_AgentDataAnalysis_V2_CreditRp _rtn = new GetMD_AgentDataAnalysis_V2_CreditRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetMD_AgentDataAnalysis_V2_CreditAsync(rt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetMD_AgentDataAnalysis_V2_AppointmentRp> GetMD_AgentDataAnalysis_V2_AppointmentAsync(GetMD_AgentDataAnalysis_V2Rt rt) {
            GetMD_AgentDataAnalysis_V2_AppointmentRp _rtn = new GetMD_AgentDataAnalysis_V2_AppointmentRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetMD_AgentDataAnalysis_V2_AppointmentAsync(rt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetMDTeamList_MDD_V2Rp> GetMDTeamList_MDD_V2Async(GetMDTeamList_MDD_V2Rt rt) {
            GetMDTeamList_MDD_V2Rp _rtn = new GetMDTeamList_MDD_V2Rp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetMDTeamList_MDD_V2Async(rt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetMD_AgentDataAnalysis_V2_Manage_TeamGroupRp> GetMD_AgentDataAnalysis_V2_Manage_TeamGroupAsync(GetMD_AgentDataAnalysis_V2_Manage_TeamGroupRt rt) {
            GetMD_AgentDataAnalysis_V2_Manage_TeamGroupRp _rtn = new GetMD_AgentDataAnalysis_V2_Manage_TeamGroupRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetMD_AgentDataAnalysis_V2_Manage_TeamGroupAsync(rt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetMD_AgentDataAnalysis_V2_Manage_IOURtnRatioRp> GetMD_AgentDataAnalysis_V2_Manage_IOURtnRatioAsync(GetMD_AgentDataAnalysis_V2Rt rt) {
            GetMD_AgentDataAnalysis_V2_Manage_IOURtnRatioRp _rtn = new GetMD_AgentDataAnalysis_V2_Manage_IOURtnRatioRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetMD_AgentDataAnalysis_V2_Manage_IOURtnRatioAsync(rt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetMD_AgentDataAnalysis_V2_Manage_Top_UserInfoRp> GetMD_AgentDataAnalysis_V2_Manage_Top_UserInfoAsync(GetMD_AgentDataAnalysis_V2Rt rt) {
            GetMD_AgentDataAnalysis_V2_Manage_Top_UserInfoRp _rtn = new GetMD_AgentDataAnalysis_V2_Manage_Top_UserInfoRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetMD_AgentDataAnalysis_V2_Manage_Top_UserInfoAsync(rt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetMDTeamMemberList_MDD_V2Rp> GetMDTeamMemberList_MDD_V2Async(GetMD_AgentDataAnalysis_V2Rt rt) {
            GetMDTeamMemberList_MDD_V2Rp _rtn = new GetMDTeamMemberList_MDD_V2Rp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetMDTeamMemberList_MDD_V2Async(rt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetMD_AgentDataAnalysis_V2_Manage_MeetingRp> GetMD_AgentDataAnalysis_V2_Manage_MeetingAsync(GetMD_AgentDataAnalysis_V2Rt rt) {
            GetMD_AgentDataAnalysis_V2_Manage_MeetingRp _rtn = new GetMD_AgentDataAnalysis_V2_Manage_MeetingRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetMD_AgentDataAnalysis_V2_Manage_MeetingAsync(rt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetMD_AgentDataAnalysis_V2_Manage_DinnerRp> GetMD_AgentDataAnalysis_V2_Manage_DinnerAsync(GetMD_AgentDataAnalysis_V2Rt rt) {
            GetMD_AgentDataAnalysis_V2_Manage_DinnerRp _rtn = new GetMD_AgentDataAnalysis_V2_Manage_DinnerRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetMD_AgentDataAnalysis_V2_Manage_DinnerAsync(rt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetMD_AgentDataAnalysis_V2_TeamCompareRp> GetMD_AgentDataAnalysis_V2_TeamCompareAsync(GetMD_AgentDataAnalysis_V2Rt rt) {
            GetMD_AgentDataAnalysis_V2_TeamCompareRp _rtn = new GetMD_AgentDataAnalysis_V2_TeamCompareRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetMD_AgentDataAnalysis_V2_TeamCompareAsync(rt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetTeamMemberList_MDDRp> GetTeamMemberList_MDDAsync(GetMD_AgentDataAnalysis_V2Rt rt) {
            GetTeamMemberList_MDDRp _rtn = new GetTeamMemberList_MDDRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetTeamMemberList_MDDAsync(rt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetMD_AgentDataAnalysis_V2_Manage_Top_KPIRp> GetMD_AgentDataAnalysis_V2_Manage_Top_KPIAsync(GetMD_AgentDataAnalysis_V2Rt rt) {
            GetMD_AgentDataAnalysis_V2_Manage_Top_KPIRp _rtn = new GetMD_AgentDataAnalysis_V2_Manage_Top_KPIRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetMD_AgentDataAnalysis_V2_Manage_Top_KPIAsync(rt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetMD_AgentDataAnalysis_V2_Manage_AccountStructureRp> GetMD_AgentDataAnalysis_V2_Manage_AccountStructureAsync(GetMD_AgentDataAnalysis_V2Rt rt) {
            GetMD_AgentDataAnalysis_V2_Manage_AccountStructureRp _rtn = new GetMD_AgentDataAnalysis_V2_Manage_AccountStructureRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetMD_AgentDataAnalysis_V2_Manage_AccountStructureAsync(rt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetMD_AgentDataAnalysis_V2_Manage_AgentChangeRp> GetMD_AgentDataAnalysis_V2_Manage_AgentChangeAsync(GetMD_AgentDataAnalysis_V2Rt rt) {
            GetMD_AgentDataAnalysis_V2_Manage_AgentChangeRp _rtn = new GetMD_AgentDataAnalysis_V2_Manage_AgentChangeRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetMD_AgentDataAnalysis_V2_Manage_AgentChangeAsync(rt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetMDTeamContactRp> GetMDTeamContact(GetMDTeamContactRt pRt) {
            GetMDTeamContactRp _rp = new GetMDTeamContactRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.GetMDTeamContactAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rp;
        }

        public async Task<GetMDTeamContactByTeamRp> GetMDTeamContactByTeam(GetMDTeamContactByTeamRt pRt) {
            GetMDTeamContactByTeamRp _rp = new GetMDTeamContactByTeamRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.GetMDTeamContactByTeamAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rp;
        }

        public async Task<GetRoleTargetLst_ByHeaderRp> GetRoleTargetLst_ByHeaderAsync(GetRoleTargetRt pRt) {
            GetRoleTargetLst_ByHeaderRp _rp = new GetRoleTargetLst_ByHeaderRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.GetRoleTargetLst_ByHeaderAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rp;
        }

        public async Task<GetRoleTargetDtlRp> GetRoleTargetDtlAsync(GetRoleTargetRt pRt) {
            GetRoleTargetDtlRp _rp = new GetRoleTargetDtlRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.GetRoleTargetDtlAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rp;
        }

        public async Task<SetRoleTargetSetRp> SetRoleTargetSetAsync(SetRoleTargetSetRt pRt) {
            SetRoleTargetSetRp _rp = new SetRoleTargetSetRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.SetRoleTargetSetAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rp;
        }

        public async Task<GetCRMContactTranLstRp> GetCRMContactTranLstAsync(GetCRMContactTranLstRt pRt) {
            GetCRMContactTranLstRp _rp = new GetCRMContactTranLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.GetCRMContactTranLstAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rp;
        }

        public async Task<GetAgentLangRp> GetAgentLangAsync() {
            GetAgentLangRp _rtn = new GetAgentLangRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentLangAsync(new OnlyBaseRt() { bUsrId = LoginInfo.wUserId, bMainCompNo = LoginInfo.wCompMainNo });
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetAgentTypeIdentityLstRp> GetAgentTypeIdentityLstAsync(GetAgentTypeIdentityLstRt pRt) {
            GetAgentTypeIdentityLstRp _rtn = new GetAgentTypeIdentityLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentTypeIdentityLstAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetUsr_ByRowIDRp> GetUsr_ByRowId(long RowID) {
            GetUsr_ByRowIDRp _rtn = new GetUsr_ByRowIDRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetUsr_ByRowIdAsync(new GetByRowIdRt() { RowID = RowID, bMainCompNo = LoginInfo.wCompMainNo });
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }


        public async Task<GetAgent_ByKeyRp> GetAgent_ByKey(long? RowID, string agentCode = null) {
            GetAgent_ByKeyRp _rtn = new GetAgent_ByKeyRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgent_ByKeyAsync(new GetAgentByKeyRt() { RowID = RowID, AgentCodeIn = agentCode, bMainCompNo = LoginInfo.wCompMainNo });
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetEAgentMDLstRp> GetEAgentMDLstAsync(GetEAgentMDLstRt pRt) {
            GetEAgentMDLstRp _rp = new GetEAgentMDLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.GetEAgentMDLstAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rp;
        }

        public GetEAgentMDLstRp GetEAgentMDLst(GetEAgentMDLstRt pRt) {
            GetEAgentMDLstRp _rp = new GetEAgentMDLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = _client.GetEAgentMDLst(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rp;
        }

        public async Task<GetEAgentMDInfoRp> GetEAgentMDInfoAsync(GetEAgentMDInfoRt pRt) {
            GetEAgentMDInfoRp _rp = new GetEAgentMDInfoRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.GetEAgentMDInfoAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rp;
        }


        public async Task<GetEAgentMDCompInfoRp> GetEAgentMDCompInfoAsync(long RowID) {
            GetEAgentMDCompInfoRp _rp = new GetEAgentMDCompInfoRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.GetEAgentMDCompInfoAsync(new GetByRowIdRt() { RowID = RowID });
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rp;
        }

        public async Task<GetEAgentMDOtherInfoRp> GetEAgentMDOtherInfoAsync(long RowID) {
            GetEAgentMDOtherInfoRp _rp = new GetEAgentMDOtherInfoRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.GetEAgentMDOtherInfoAsync(new GetByRowIdRt() { RowID = RowID });
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rp;
        }

        public async Task<GetAgentMDTelRp> GetAgentMDTelAsync(GetAgentMDTelRt pRt) {
            GetAgentMDTelRp _rp = new GetAgentMDTelRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.GetAgentMDTelAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rp;
        }


        public async Task<SetProcessEAgentMDRp> SetProcessEAgentMDAsync(SetProcessEAgentMDRt pRt) {
            SetProcessEAgentMDRp _rtn = new SetProcessEAgentMDRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetProcessEAgentMDAsync(pRt);

                } catch (Exception ex) {

                    throw ex;
                }
            }
            return _rtn;
        }
        public async Task<GetEAgentLastRecordRp> GetEAgentLastRecordAsync(GetEAgentLastRecordRt pRt) {
            GetEAgentLastRecordRp _rp = new GetEAgentLastRecordRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.GetEAgentLastRecordAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rp;
        }

        public async Task<GetDocumentByRefRidRp> GetDocumentByRefRid(GetDocumentByRefRidRt pRt) {
            GetDocumentByRefRidRp _rtn = new GetDocumentByRefRidRp();

            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetDocumentByRefRidAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetDocumentByCategoryType_MarketingRp> GetDocumentByCategoryType_MarketingAsync(GetDocumentByCategoryType_MarketingRt pGetDocumentByCategoryTypeRt) {
            GetDocumentByCategoryType_MarketingRp _rtn = new GetDocumentByCategoryType_MarketingRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetDocumentByCategoryType_MarketingAsync(pGetDocumentByCategoryTypeRt);
                    //if (_rtn.wLst != null) {
                    //    byte[][] _wByteFileLst = new byte[_rtn.wLst.Count()][];
                    //    int i = 0;
                    //    foreach (GetDocumentByCategoryType_MarketingResult wResult in _rtn.wLst) {
                    //        Binary bin = wResult.wFileData;
                    //        _wByteFileLst[i] = bin.ToArray();
                    //        wResult.wFileDataByte = bin.ToArray();
                    //        i++;
                    //    }
                    //    _rtn.wByteFileLst = _wByteFileLst;
                    //}
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<SetDocument_MarketingRp> SetDocumentAsync(SetDocument_MarketingRt pSetDocumentRt) {
            SetDocument_MarketingRp _rtn = new SetDocument_MarketingRp();
            using (var _client = CreateClient()) {
                try {
                    string[] _fileExt = { "JPG", "JPEG", "PNG" };
                    if (pSetDocumentRt.pDocumentModel.Any()) {
                        if (pSetDocumentRt.pDocumentModel.FirstOrDefault().wDocExt != null) {
                            if (_fileExt.Contains(pSetDocumentRt.pDocumentModel.FirstOrDefault().wDocExt.ToUpper()))
                                pSetDocumentRt.pByteFile = Share.Utils.ResampleJPG(pSetDocumentRt.pByteFile);
                        }
                    }
                    _rtn = await _client.SetDocument_MarketingAsync(pSetDocumentRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetMD_AgentDataAnalysis_V2_Manage_ContactRp> GetMD_AgentDataAnalysis_V2_Manage_ContactAsync(GetMD_AgentDataAnalysis_V2Rt rt) {
            GetMD_AgentDataAnalysis_V2_Manage_ContactRp _rtn = new GetMD_AgentDataAnalysis_V2_Manage_ContactRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetMD_AgentDataAnalysis_V2_Manage_ContactAsync(rt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetEReturnMCommSetRp> GetEReturnMCommSetAsync(GetEReturnMCommSetRt rt) {
            GetEReturnMCommSetRp _rtn = new GetEReturnMCommSetRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetEReturnMCommSetAsync(rt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public SetEReturnMCommSetRp SetEReturnMCommSet(SetEReturnMCommSetRt rt) {
            SetEReturnMCommSetRp _rtn = new SetEReturnMCommSetRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetEReturnMCommSet(rt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetMD_AgentDataAnalysis_V2_Top_MarkerCommRp> GetMD_AgentDataAnalysis_V2_Top_MarkerCommAsync(GetMD_AgentDataAnalysis_V2Rt rt) {
            GetMD_AgentDataAnalysis_V2_Top_MarkerCommRp _rtn = new GetMD_AgentDataAnalysis_V2_Top_MarkerCommRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetMD_AgentDataAnalysis_V2_Top_MarkerCommAsync(rt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetMD_AgentDataAnalysis_V2_MarkerCommRp> GetMD_AgentDataAnalysis_V2_MarkerComm(GetMD_AgentDataAnalysis_V2_MarkerCommRt rt) {
            GetMD_AgentDataAnalysis_V2_MarkerCommRp _rtn = new GetMD_AgentDataAnalysis_V2_MarkerCommRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetMD_AgentDataAnalysis_V2_MarkerCommAsync(rt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<SetLinkEAgentMDRp> SetLinkEAgentMDAsync(SetLinkEAgentMDRt pRt) {
            SetLinkEAgentMDRp _rtn = new SetLinkEAgentMDRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetLinkEAgentMDAsync(pRt);

                } catch (Exception ex) {

                    throw ex;
                }
            }
            return _rtn;
        }
        public async Task<GetMD_AgentDataAnalysis_V2_MarkerComm_IOURTNRatioRp> GetMD_AgentDataAnalysis_V2_MarkerComm_IOURTNRatioAsync(GetMD_AgentDataAnalysis_V2Rt rt) {
            GetMD_AgentDataAnalysis_V2_MarkerComm_IOURTNRatioRp _rtn = new GetMD_AgentDataAnalysis_V2_MarkerComm_IOURTNRatioRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetMD_AgentDataAnalysis_V2_MarkerComm_IOURTNRatioAsync(rt);
                } catch (Exception ex) {
                    throw ex;

                }
            }
            return _rtn;
        }

        public async Task<GetMD_AgentDataAnalysis_V2_AppointDinnerRp> GetMD_AgentDataAnalysis_V2_AppointDinnerAsync(GetMD_AgentDataAnalysis_V2Rt rt) {
            GetMD_AgentDataAnalysis_V2_AppointDinnerRp _rtn = new GetMD_AgentDataAnalysis_V2_AppointDinnerRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetMD_AgentDataAnalysis_V2_AppointDinnerAsync(rt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetReturnMCommSetUsrRp> GetReturnMCommSetUsr(GetReturnMCommSetUsrRt rt) {
            GetReturnMCommSetUsrRp _rtn = new GetReturnMCommSetUsrRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetReturnMCommSetUsrAsync(rt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }


        public SetReturnMCommSetUsrRp SetEReturnMCommSetUsr(SetReturnMCommSetUsrRt rt) {
            SetReturnMCommSetUsrRp _rtn = new SetReturnMCommSetUsrRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetReturnMCommSetUsr(rt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetUsrFilterRp> GetUsrFilterAsync(GetUsrFilterRt rt) {
            GetUsrFilterRp _rtn = new GetUsrFilterRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetUsrFilterAsync(rt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetSpecifyDinnerRp> GetSpecifyDinnerAsync(GetSpecifyDinnerRt pRt) {
            GetSpecifyDinnerRp _rp = new GetSpecifyDinnerRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.GetSpecifyDinnerAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rp;
        }


        public SetSpecifyDinnerRp SetSpecifyDinner(SetSpecifyDinnerRt pRt) {
            SetSpecifyDinnerRp _rtn = new SetSpecifyDinnerRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetSpecifyDinner(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<GetKPIReturnMCommSetRp> GetKPIReturnMCommSetAsync(GetKPIReturnMCommSetRt pRt) {
            GetKPIReturnMCommSetRp _rp = new GetKPIReturnMCommSetRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.GetKPIReturnMCommSetAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rp;
        }




        public async Task<GetKPICommSetRp> GetKPICommSetAsync(GetKPICommSetRt pRt) {
            GetKPICommSetRp _rp = new GetKPICommSetRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.GetKPICommSetAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rp;
        }

        public SetKPICommSetRp SetKPICommSet(SetKPICommSetRt pRt) {
            SetKPICommSetRp _rtn = new SetKPICommSetRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetKPICommSet(pRt);

                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetKPIRoleCommSetRp> GetKPIRoleCommSetAsync(GetKPIRoleCommSetRt pRt) {
            GetKPIRoleCommSetRp _rp = new GetKPIRoleCommSetRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.GetKPIRoleCommSetAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rp;
        }


        public async Task<GetKPITeamTargetLstRp> GetKPITeamTargetLstAsync(GetKPITeamTargetLstRt pRt) {
            GetKPITeamTargetLstRp _rp = new GetKPITeamTargetLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.GetKPITeamTargetLstAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rp;
        }

        public async Task<GetKPITeamTargetDtlRp> GetKPITeamTargetDtlAsync(GetKPITeamTargetLstRt pRt) {
            GetKPITeamTargetDtlRp _rp = new GetKPITeamTargetDtlRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.GetKPITeamTargetDtlAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rp;
        }



        public async Task<SetKPITeamTargetRp> SetKPITeamTargetAsync(SetKPITeamTargetRt pRt) {
            SetKPITeamTargetRp _rp = new SetKPITeamTargetRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.SetKPITeamTargetAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rp;
        }

        public async Task<GetVIPAgentFollowMovementDtl_ImportRp> GetVIPAgentFollowMovementDtl_ImportAsync(GetVIPAgentFollowMovementDtl_ImportRt pRt) {
            GetVIPAgentFollowMovementDtl_ImportRp _rtn = new GetVIPAgentFollowMovementDtl_ImportRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetVIPAgentFollowMovementDtl_ImportAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public async Task<GetGiftLstRp> GetGiftLstAsync(GetGiftLstRt pRt) {
            GetGiftLstRp _rp = new GetGiftLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.GetGiftLstAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rp;
        }


        public async Task<GetMDAgentFollowMovementDtl_ImportV2Rp> GetMDAgentFollowMovementDtl_ImportV2Async(GetMDAgentFollowMovementDtl_ImportV2Rt pRt) {
            GetMDAgentFollowMovementDtl_ImportV2Rp _rtn = new GetMDAgentFollowMovementDtl_ImportV2Rp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetMDAgentFollowMovementDtl_ImportV2Async(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<SetBaseRp> SetProcessMDAgentFollowMovementDtlV2(SetProcessMDAgentFollowMovementDtlRt pRt) {
            SetBaseRp _rtn = new SetBaseRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetProcessMDAgentFollowMovementDtlV2Async(pRt);

                } catch (Exception ex) {

                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetEAgentMDCompInfoByRowIDRp> GetEAgentMDCompInfo_ByRowIDAsync(long RowID) {
            GetEAgentMDCompInfoByRowIDRp _rp = new GetEAgentMDCompInfoByRowIDRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.GetEAgentMDCompInfo_ByRowIDAsync(new GetByRowIdRt() { RowID = RowID });
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rp;
        }

        public async Task<GetMemAgentFollowMovementDtl_ImportRp> GetMemAgentFollowMovementDtl_ImportAsync(GetMemAgentFollowMovementDtl_ImportRt pRt) {
            GetMemAgentFollowMovementDtl_ImportRp _rtn = new GetMemAgentFollowMovementDtl_ImportRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetMemAgentFollowMovementDtl_ImportAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
    }
}
