using RollsMary.Report.ReportService;
using System.Threading.Tasks;

namespace RollsMary.Report.Service {
    public interface IReportRepository {
        Task<GenAccessTokenRp> GenAccessToken(string pParam);

        Task<GetExcelExportRp> GetExcelExport(string pToken, string pFunctionCd);
        Task<GetActiveRptRp> GetActiveReport(string pToken);

        Task<GetParamListRp> GetParamList(string pFunctionCd);

        Task<GetReportListRp> GetReportList();

        Task<GetReportGrpListRp> GetReportGrpList();

        Task<GetReportAccountingOptLstRp> GetReportAccountingOptLst();

        Task<OPDB_GetReportOperateCompOptLst_REPORTRp> OPDB_GetReportOperateCompOptLst_REPORT();

        Task<GetTeamMemberList_MarketingRp> GetTeamMemberList_MarketingAsync(GetTeamMemberList_MarketingRt pRt);

        Task<GetTeamListByUsrIdRp> GetTeamListByUsrId(GetTeamListByUsrIdRt pRt);
        Task<GetRptGiftTicketLstRp> GetRptGiftTicketLst();
    }
}
