using RollsMary.Report.CRMReportService;
using System.Threading.Tasks;

namespace RollsMary.Report.Service {
    public interface ICRMReportRepository {
        GetTravelAgencyLstRp GetTravelAgencyLst();
        GetRouteLstRp GetRouteLst(GetRouteLstRt pRt);
        Task<GetCRMReportLstRp> GetReportList();
        Task<GetFilterParamLstRp> GetFilterParamLst(string pFunctionCd);
        Task<GetAccessTokenRp> GetAccessToken(string pParam);
        Task<GetExcelReportRp> GetExcelReport(string pToken);
        GetServiceCounter_ReportRp GetServiceCounter(GetServiceCounterRt pRt);
        GetEventLstRp GetEventLst(GetEventLstRt pRt);
        GetHotelLst_ReportRp GetHotelLst(GetHotelLst_ReportRt pRt);
        GetCompanyLstRp GetCompanyLst(GetCompanyLstRt pRt);
    }
}
