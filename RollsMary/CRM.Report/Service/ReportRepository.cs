using CRM.Report.ReportService;
using RollsMary.Share.Global;
using System;
using System.ServiceModel;
using System.Threading.Tasks;

namespace CRM.Report.Service {
    public class ReportRepository : IReportRepository {
        private ReportServiceClient CreateClient() {
            WSHttpBinding baseBinding = ConnectionSet.CertBaseBinding;
            baseBinding.Security.Message.ClientCredentialType = MessageCredentialType.Certificate;
            baseBinding.Security.Message.EstablishSecurityContext = false;
            ReportServiceClient client = new ReportServiceClient(baseBinding, ConnectionSet.CRM_ReportEndpointAddress);
            Acs.Gz.ServiceModel.Proxy<IReportService>.Configure(client);
            return client;
        }

        public async Task<GetCRMReportLstRp> GetReportList() {
            var response = new GetCRMReportLstRp();
            using (var client = CreateClient()) {
                try {
                    var request = new GetCRMReportLstRt() { bUsrId = LoginInfo.wUserId, bIp = LoginInfo.wCurrentIp };
                    response = await client.GetCRMReportLstAsync(request);
                } catch (Exception e) {
                    throw e;
                }
            }
            return response;
        }


        public async Task<GetFilterParamLstRp> GetFilterParamLst(string pFunctionCd) {
            var response = new GetFilterParamLstRp();
            using (var client = CreateClient()) {
                try {
                    var request = new GetFilterParamLstRt() { pFunctionCd = pFunctionCd, bUsrId = LoginInfo.wUserId, bIp = LoginInfo.wCurrentIp };
                    response = await client.GetFilterParamLstAsync(request);
                } catch (Exception e) {
                    throw e;
                }
            }
            return response;
        }

        public async Task<GetAccessTokenRp> GetAccessToken(string pParam) {
            var response = new GetAccessTokenRp();
            using (var client = CreateClient()) {
                try {
                    var request = new GetAccessTokenRt() { pParam = pParam, bUsrId = LoginInfo.wUserId, bIp = LoginInfo.wCurrentIp };
                    response = await client.GetAccessTokenAsync(request);
                } catch (Exception e) {
                    throw e;
                }
            }
            return response;
        }

        public async Task<GetExcelReportRp> GetExcelReport(string pToken) {
            var response = new GetExcelReportRp();
            try {
                using (var client = CreateClient()) {
                    var request = new GetExcelReportRt { wReportToken = pToken };
                    response = await client.GetExcelReportAsync(request);
                }
            } catch (Exception ex) {
                throw ex;
            }
            return response;
        }

        //public async Task<GetActiveRptRp> GetActiveReport(string pToken) {
        //    GetActiveRptRp _rtn = new GetActiveRptRp();
        //    try {
        //        using (var _client = CreateClient()) {
        //            GetExcelExportRt _rt = new GetExcelExportRt();
        //            _rt.wReportToken = pToken;
        //            _rtn = await _client.ActiveRptAsync(_rt);
        //        }
        //    } catch (Exception ex) {
        //        throw ex;
        //    }
        //    return _rtn;
        //}

    }
}