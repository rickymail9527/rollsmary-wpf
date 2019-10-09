using RollsMary.Share.Class;
using RollsMary.Share.Global;
using RollsMary.WebAPI.SUN.CRMReportService;
using System;
using System.Configuration;
using System.ServiceModel;

namespace RollsMary.WebAPI.SUN.Service.CRMReport {
    public class CRMReportRepository : ICRMReportRepository {
        private static readonly EndpointAddress CRM_ReportEndpointAddress = new EndpointAddress(ConfigurationManager.AppSettings["CRM_EndPointAddress"] + "ReportService.svc");

        private ReportServiceClient CreateClient() {
            CustomHttpBinding _certBaseBinding = new CustomHttpBinding(SysInfo.USE_HTTPS);
            ReportServiceClient _client = new ReportServiceClient(_certBaseBinding, CRM_ReportEndpointAddress);
            Share.Utils.ConfigureCustomBinding<IReportService>(_client);
            return _client;
        }

        private TResult Invoke<TResult>(Func<ReportServiceClient, TResult> pMethod) {
            try {
                using (var _client = CreateClient()) {
                    return pMethod.Invoke(_client);
                }
            } catch (Exception e) {
                // 把異常拋出到上一層，不能直接吃掉
                throw e;
            }
        }

        public GetAccessTokenRp GetAccessToken(GetAccessTokenRt pRt) {
            return this.Invoke(client => client.GetAccessToken(pRt));
        }

        public GetExcelReportRp GetExcelReport(GetExcelReportRt pRt) {
            return this.Invoke(client => client.GetExcelReport(pRt));
        }
    }
}