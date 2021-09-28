using RollsMary.Report.CRMReportService;
using RollsMary.Share.Class;
using RollsMary.Share.Global;
using System;
using System.Threading.Tasks;

namespace RollsMary.Report.Service {
    public class CRMReportRepository : ICRMReportRepository {
        private ReportServiceClient CreateClient() {
            //WSHttpBinding baseBinding = ConnectionSet.CertBaseBinding;
            //baseBinding.Security.Message.ClientCredentialType = MessageCredentialType.Certificate;
            //baseBinding.Security.Message.EstablishSecurityContext = false;
            //ReportServiceClient client = new ReportServiceClient(baseBinding, ConnectionSet.CRM_ReportEndpointAddress);
            //Acs.Gz.ServiceModel.Proxy<IReportService>.Configure(client);
            //return client;

            CustomHttpBinding _certBaseBinding = new CustomHttpBinding(SysInfo.USE_HTTPS);
            ReportServiceClient _client = new ReportServiceClient(_certBaseBinding, ConnectionSet.CRM_ReportEndpointAddress);
            Share.Utils.ConfigureCustomBinding<IReportService>(_client);
            return _client;
        }

        public GetTravelAgencyList_ReportRp GetTravelAgencyList() {
            var response = new GetTravelAgencyList_ReportRp();
            using (var client = CreateClient()) {
                var request = new GetTravelAgencyList_ReportRt() { pStatus = 'A', bLangCd = LoginInfo.wUsrSysLang };
                response = client.GetTravelAgencyList(request);
            }

            return response;
        }

        public GetExpenseType_ReportRp GetExpenseType(GetExpenseType_ReportRt pRt) {
            var response = new GetExpenseType_ReportRp();
            using (var client = CreateClient()) {
                response = client.GetExpenseType(pRt);
            }

            return response;
        }

        public GetHotel_ReportRp GetHotel(GetHotel_ReportRt pRt) {
            var response = new GetHotel_ReportRp();
            using (var client = CreateClient()) {
                response = client.GetHotel(pRt);
            }

            return response;
        }

        public GetRoute_ReportRp GetRoute(GetRoute_ReportRt pRt) {
            var response = new GetRoute_ReportRp();
            using (var client = CreateClient()) {
                response = client.GetRoute(pRt);
            }

            return response;
        }

        public async Task<GetCRMReportLstRp> GetReportList() {
            var response = new GetCRMReportLstRp();
            try {
                using (var client = CreateClient()) {
                    var request = new GetCRMReportLstRt() { bUsrId = LoginInfo.wUserId, bIp = LoginInfo.wCurrentIp };
                    response = await client.GetCRMReportLstAsync(request);
                }
            } catch (Exception e) {
                throw e;
            }

            return response;
        }

        public async Task<GetFilterParamLstRp> GetFilterParamLst(string pFunctionCd) {
            var response = new GetFilterParamLstRp();
            try {
                using (var client = CreateClient()) {
                    var request = new GetFilterParamLstRt() { pFunctionCd = pFunctionCd, bUsrId = LoginInfo.wUserId, bIp = LoginInfo.wCurrentIp };
                    response = await client.GetFilterParamLstAsync(request);
                }
            } catch (Exception e) {
                throw e;
            }

            return response;
        }

        public async Task<GetAccessTokenRp> GetAccessToken(string pParam) {
            var response = new GetAccessTokenRp();
            try {
                using (var client = CreateClient()) {
                    var request = new GetAccessTokenRt() { pParam = pParam, bUsrId = LoginInfo.wUserId, bIp = LoginInfo.wCurrentIp };
                    response = await client.GetAccessTokenAsync(request);
                }
            } catch (Exception e) {
                throw e;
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

        public GetServiceCounter_ReportRp GetServiceCounter(GetServiceCounterRt pRt) {
            var response = new GetServiceCounter_ReportRp();
            using (var client = CreateClient()) {
                response = client.GetServiceCounter(pRt);
            }

            return response;
        }

        public GetEventLstRp GetEventLst(GetEventLstRt pRt) {
            using (var client = CreateClient()) {
                return client.GetEventLst(pRt);
            }
        }

        public GetCompanyLstRp GetCompanyLst(GetCompanyLstRt pRt) {
            using (var client = CreateClient()) {
                return client.GetCompanyLst(pRt);
            }
        }
    }
}