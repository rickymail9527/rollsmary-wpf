using CRM.Report.ReportService;
using System.Threading.Tasks;

namespace CRM.Report.Service {
    public interface IReportRepository {
        //Task<GenAccessTokenRp> GenAccessToken(string pParam);


        //Task<GetActiveRptRp> GetActiveReport(string pToken);

        Task<GetCRMReportLstRp> GetReportList();
        Task<GetFilterParamLstRp> GetFilterParamLst(string pFunctionCd);
        Task<GetAccessTokenRp> GetAccessToken(string pParam);
        Task<GetExcelReportRp> GetExcelReport(string pToken);
    }
}
