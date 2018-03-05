using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Linq;

using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Data.ReportTemplate.ActiveReport;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;

namespace RollsMary.Data.Infos.Report {

    /// <summary>
    ///借貸細數表  --ok
    ///查詢-->IOU狀況查詢->細數表
    /// </summary>
    public class AtRptIOU1Report : BaseActiveReport, IActiveReport {

        public AtRptIOU1Report(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportPDFReport() {
            if (__valCollect["pCompNo"] is string) int.TryParse(__valCollect["pCompNo"].ToString(), out pCompNo);
            if (__valCollect["bCageCodeIn"] is string) bCageCodeIn = __valCollect["bCageCodeIn"].ToString();
            if (__valCollect["pFAgentCode"] is string) pFAgentCode = __valCollect["pFAgentCode"].ToString();
            if (__valCollect["pTAgentCode"] is string) pTAgentCode = __valCollect["pTAgentCode"].ToString();
            if (__valCollect["pFDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pFDate"].ToString());//DateTime.TryParse(__valCollect["pFDate"].ToString(), out pFDate);
            if (__valCollect["pTDate"] is string) pTDate = Utils.StringToDateTime(__valCollect["pTDate"].ToString());//DateTime.TryParse(__valCollect["pTDate"].ToString(), out pTDate);
            if (__valCollect["pType"] is string) pType = __valCollect["pType"].ToString();
            if (__valCollect["pSearchType"] is string) pSearchType = __valCollect["pSearchType"].ToString();
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            if (__valCollect["pCompanies"] is string) pCompaniesStr = __valCollect["pCompanies"].ToString();

            AtRptIOU1 rpIOUt = new AtRptIOU1();
            ReportInfo _info = new ReportInfo();
            List<GetRptIOUTranResult> _IOUTranDataLst = _info.GetRptIOUTran(pType, pCompNo, pCompanies, pFAgentCode, pTAgentCode, pFDate, pTDate, pSearchType, pLineGrp).OrderBy(c => c.rAgentCode).ToList();

            if (_IOUTranDataLst.Count() > 0) {
                rpIOUt.SetParam(_IOUTranDataLst);
                rpIOUt.DataSource = _IOUTranDataLst.GroupBy(x => x.rAgentCode).Select(x => new { rAgentCode = x.Key }).ToList();

                rpIOUt.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pDate", Value = DateTime.UtcNow.AddHours(8).Date.ToString(ConstantString.STR_DATE), PromptUser = false });
                rpIOUt.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCompanies", Value = pCompaniesStr, PromptUser = false });
                rpIOUt.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pLineGrp", Value = pLineGrp, PromptUser = false });
                rpIOUt.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCompGroupName", Value = __compGroupName, PromptUser = false });
                rpIOUt.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pPrtSiteCName", Value = __compMainShortName, PromptUser = false });
                rpIOUt.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pPrtDateTime", Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE), PromptUser = false });
                rpIOUt.Run(false);

                return ExportPDF(rpIOUt.Document);
            }
            else {
                return PrintNotRecord();
            }
        }
    }
}