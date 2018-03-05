using RollsMary.Report.ReportService;
using RollsMary.Share.Global;
using System;
using System.ServiceModel;
using System.Threading.Tasks;

namespace RollsMary.Report.Service {
    public class ReportRepository : IReportRepository {
        private ReportServiceClient CreateClient() {
            WSHttpBinding _certBaseBinding = ConnectionSet.CertBaseBinding;
            _certBaseBinding.Security.Message.ClientCredentialType = MessageCredentialType.Certificate;
            _certBaseBinding.Security.Message.EstablishSecurityContext = false;
            ReportServiceClient _client = new ReportServiceClient(_certBaseBinding, ConnectionSet.ReportEndpointAddress);
            Acs.Gz.ServiceModel.Proxy<ReportService.IReportService>.Configure(_client);
            return _client;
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

        public async Task<GetActiveRptRp> GetActiveReport(string pToken) {
            GetActiveRptRp _rtn = new GetActiveRptRp();
            try {
                using (var _client = CreateClient()) {
                    GetExcelExportRt _rt = new GetExcelExportRt();
                    _rt.wReportToken = pToken;
                    _rtn = await _client.ActiveRptAsync(_rt);
                }
            } catch (Exception ex) {
                throw ex;
            }
            return _rtn;
        }

        public async Task<GetParamListRp> GetParamList(string pFunctionCd) {
            GetParamListRp _rtn = new GetParamListRp();
            using (var _client = CreateClient()) {
                try {
                    GetParamListRt _rt = new GetParamListRt() { pFunctionCd = pFunctionCd, bUsrId = LoginInfo.wUserId, bIp = LoginInfo.wCurrentIp };
                    _rtn = await _client.GetParamListAsync(_rt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetReportListRp> GetReportList() {
            GetReportListRp _rtn = new GetReportListRp();
            using (var _client = CreateClient()) {
                try {
                    GetReportListRt _rt = new GetReportListRt() { bUsrId = LoginInfo.wUserId, bIp = LoginInfo.wCurrentIp };
                    _rtn = await _client.GetReportListAsync(_rt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetReportGrpListRp> GetReportGrpList() {
            GetReportGrpListRp _rtn = new GetReportGrpListRp();
            using (var _client = CreateClient()) {
                try {
                    GetReportListRt _rt = new GetReportListRt() { bUsrId = LoginInfo.wUserId, bIp = LoginInfo.wCurrentIp };
                    _rtn = await _client.GetReportGrpListAsync(_rt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetReportAccountingOptLstRp> GetReportAccountingOptLst() {
            GetReportAccountingOptLstRp _rtn = new GetReportAccountingOptLstRp();
            using (var _client = CreateClient()) {
                try {
                    OnlyBaseRt _rt = new OnlyBaseRt() { bUsrId = LoginInfo.wUserId, bIp = LoginInfo.wCurrentIp };
                    _rtn = await _client.GetReportAccountingOptLstAsync(_rt);
                } catch (Exception ex) {
                    throw;
                }
            }
            return _rtn;
        }

        public async Task<OPDB_GetReportOperateCompOptLst_REPORTRp> OPDB_GetReportOperateCompOptLst_REPORT() {
            OPDB_GetReportOperateCompOptLst_REPORTRp _rtn = new OPDB_GetReportOperateCompOptLst_REPORTRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.OPDB_GetReportOperateCompOptLst_REPORTAsync();
                } catch (Exception ex) {
                    throw;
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
    }
}