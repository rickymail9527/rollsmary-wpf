using System.Collections.Specialized;

namespace RollsMary.Data.Infos.Report {

    /// <summary>
    /// Expense Tran Report
    /// </summary>
    public class AtRptExpenseTranReport : BaseActiveReport, IActiveReport {

        public AtRptExpenseTranReport(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportPDFReport() {
        //    string pAgentCode = "";
        //    string pVoucherNo = "";
        //    string pRoomNo = "";
        //    string pExpSite = "";

        //    if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
        //    if (__valCollect["pCompNo"] is string) if (!Int32.TryParse(__valCollect["pCompNo"].ToString(), out pCompNo)) pCompNo = -1;
        //    if (__valCollect["bCageCodeIn"] is string) bCageCodeIn = __valCollect["bCageCodeIn"].ToString();
        //    if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
        //    if (__valCollect["pYearMth"] is string) pYearMth = __valCollect["pYearMth"].ToString();
        //    if (__valCollect["pExpCode"] is string) pExpCode = __valCollect["pExpCode"].ToString();
        //    if (__valCollect["pPrtGrp"] is string) pPrtGrp = __valCollect["pPrtGrp"].ToString();
        //    if (__valCollect["pFDate"] is string) pFDate = AcsUtils.StringToDateTime(__valCollect["pFDate"].ToString());//DateTime.TryParse(__valCollect["pFDate"].ToString(), out pFDate);
        //    if (__valCollect["pTDate"] is string) pTDate = AcsUtils.StringToDateTime(__valCollect["pTDate"].ToString());//DateTime.TryParse(__valCollect["pTDate"].ToString(), out pTDate);
        //    if (__valCollect["pVoucherNo"] is string) pVoucherNo = __valCollect["pVoucherNo"].ToString();
        //    if (__valCollect["pRoomNo"] is string) pRoomNo = __valCollect["pRoomNo"].ToString();
        //    if (__valCollect["pExpSite"] is string) pExpSite = __valCollect["pExpSite"].ToString();
        //    if (__valCollect["pKioskType"] is string) pKioskType = __valCollect["pKioskType"].ToString();
        //    if (__valCollect["pLocationGrp"] is string) pLocationGrp = __valCollect["pLocationGrp"].ToString();

        //    __showReturn = pShowReturn;
        //    ReportInfo _info = new ReportInfo();
        //    IEnumerable<GetVwExpTranByFilterResult> _recList = _info.GetVwExpTranByFilter(pLineGrp, pCompNo, bCageCodeIn, pAgentCodeIn,
        //                                        pExpCode, pPrtGrp, pYearMth, pFDate, pTDate, pVoucherNo, pRoomNo, "", pExpSite, pLocationGrp, "")
        //                                        .OrderBy(o => o.wAgentCode).ThenByDescending(od => od.wDate).ThenByDescending(od => od.wCurDateTime);

        //    try {
        //        string _companiesStr = _info.GetRptFnCompaniesStr(pCompNo);
        //        if (_companiesStr != null) {
        //            pCompaniesStr = _companiesStr;
        //        }
        //        /* if (_wcf.GetMCompany().Where(q => q.wCompNo == pCompNo).Count() >= 0)
        //             pCompaniesStr = _wcf.GetMCompany().Where(q => q.wCompNo == q.wCompNo).First().wCName;
        //         */
        //    }
        //    catch (Exception ex) {
        //        //SysUtil.WriteEvtLog("error", "ActiveReport-rExpenseTranReport pCompaniesStr", ex);
        //       AcsUtils.WriteEvtLog(ex.Message, ex);
        //        return EmptyPDFDocument;
        //    }

        //    List<GetVwExpTranByFilterResult> _ExpTranlst = _recList.ToList();

        //    if (_recList.Count() > 0) {
        //        AtRptExpenseTran rptExpenseTran = new AtRptExpenseTran();
        //        rptExpenseTran.DataSource = _ExpTranlst;
        //        try {
        //            rptExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCompanies", Value = pCompaniesStr, PromptUser = false });
        //            rptExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCompGroupName", Value = __compGroupName, PromptUser = false });
        //            rptExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pPrtSiteCName", Value = __compMainShortName, PromptUser = false });
        //            rptExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pPrtDateTime", Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE), PromptUser = false });
        //        }
        //        catch (Exception ex) {
        //            // SysUtil.WriteEvtLog("error", "ActiveReport-rExpenseTranReport add Param", ex);
        //           AcsUtils.WriteEvtLog(ex.Message, ex);
        //            return EmptyPDFDocument;
        //        }

        //        rptExpenseTran.Run(false);

        //        try {
        //            return ExportPDF(rptExpenseTran.Document);
        //        }
        //        catch (Exception ex) {
        //            // SysUtil.WriteEvtLog("error", "ActiveReport-rMarkerReport ExportPDF", ex);
        //           AcsUtils.WriteEvtLog(ex.Message, ex);
        //            return EmptyPDFDocument;
        //        }
        //    }
        //    else {
                return PrintNotRecord();
        //    }
        }
    }
}