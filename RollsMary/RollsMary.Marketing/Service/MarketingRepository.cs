using RollsMary.Marketing.MarketingService;
using RollsMary.Share.Global;
using System;
using System.ServiceModel;
using System.Threading.Tasks;

namespace RollsMary.Marketing.Service {
    public class MarketingRepository : IMarketingRepository {

        private MarketingServiceClient CreateClient() {
            WSHttpBinding _certBaseBinding = ConnectionSet.CertBaseBinding;
            _certBaseBinding.Security.Message.ClientCredentialType = MessageCredentialType.Certificate;
            _certBaseBinding.Security.Message.EstablishSecurityContext = false;
            MarketingServiceClient _client = new MarketingServiceClient(_certBaseBinding, ConnectionSet.MarketingEndpointAddress);
            Acs.Gz.ServiceModel.Proxy<MarketingService.IMarketingService>.Configure(_client);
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
    }
}
