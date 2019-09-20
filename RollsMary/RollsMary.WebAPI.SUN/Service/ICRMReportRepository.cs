using RollsMary.WebAPI.SUN.CRMReportService;

namespace RollsMary.WebAPI.SUN.Service {
    public interface ICRMReportRepository {
        GetAccessTokenRp GetAccessToken(GetAccessTokenRt pRt);

        GetExcelReportRp GetExcelReport(GetExcelReportRt pRt);
    }
}
