using RollsMary.Report.CRMReportService;
using System.Threading.Tasks;

namespace RollsMary.Report.Service {
    public interface ICRMReportRepository {
        GetTravelAgencyList_ReportRp GetTravelAgencyList();
        GetRoute_ReportRp GetRoute(GetRoute_ReportRt pRt);
        Task<GetCRMReportLstRp> GetReportList();
        Task<GetFilterParamLstRp> GetFilterParamLst(string pFunctionCd);
        Task<GetAccessTokenRp> GetAccessToken(string pParam);
        Task<GetExcelReportRp> GetExcelReport(string pToken);
        GetServiceCounter_ReportRp GetServiceCounter(GetServiceCounterRt pRt);
        GetEventLstRp GetEventLst(GetEventLstRt pRt);
        GetHotel_ReportRp GetHotel(GetHotel_ReportRt pRt);
        GetCompanyLstRp GetCompanyLst(GetCompanyLstRt pRt);
    }
}
