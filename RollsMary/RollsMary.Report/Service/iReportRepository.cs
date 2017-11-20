using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

using RollsMary.Report.ReportService;
using RollsMary.Share.Global;

namespace RollsMary.Report.Service {
    public interface IReportRepository {
        Task<GenAccessTokenRp> GenAccessToken(string pParam);

        Task<GetExcelExportRp> GetExcelExport(string pToken);
        Task<GetActiveRptRp> GetActiveReport(string pToken);

        Task<GetParamListRp> GetParamList(string pFunctionCd);

        Task<GetReportListRp> GetReportList();

        Task<GetReportGrpListRp> GetReportGrpList();

        Task<GetReportAccountingOptLstRp> GetReportAccountingOptLst();

        Task<OPDB_GetReportOperateCompOptLst_REPORTRp> OPDB_GetReportOperateCompOptLst_REPORT();
    }
}
