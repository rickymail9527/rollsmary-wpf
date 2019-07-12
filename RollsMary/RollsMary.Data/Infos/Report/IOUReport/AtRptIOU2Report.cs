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
    ///借貸總數表
    ///查詢-->IOU狀況查詢->總數表
    /// </summary>
    public class AtRptIOU2Report : BaseActiveReport, IActiveReport {

        public AtRptIOU2Report(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportPDFReport() {
            if (__valCollect["pCompNo"] is string) int.TryParse(__valCollect["pCompNo"].ToString(), out pCompNo);
            if (__valCollect["bCageCodeIn"] is string) bCageCodeIn = __valCollect["bCageCodeIn"].ToString();
            if (__valCollect["pFAgentCode"] is string) pFAgentCode = __valCollect["pFAgentCode"].ToString();
            if (__valCollect["pTAgentCode"] is string) pTAgentCode = __valCollect["pTAgentCode"].ToString();
            if (__valCollect["pFDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pFDate"].ToString()); //DateTime.TryParse(__valCollect["pFDate"].ToString(), out pFDate);
            if (__valCollect["pTDate"] is string) pTDate = Utils.StringToDateTime(__valCollect["pTDate"].ToString()); //DateTime.TryParse(__valCollect["pTDate"].ToString(), out pTDate);
            if (__valCollect["pType"] is string) pType = __valCollect["pType"].ToString();
            if (__valCollect["pSearchType"] is string) pSearchType = __valCollect["pSearchType"].ToString();
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            if (__valCollect["pCompanies"] is string) pCompaniesStr = __valCollect["pCompanies"].ToString();

            AtRptIOU2 rptIOU2 = new AtRptIOU2();
            ReportInfo _info = new ReportInfo();
            List<GetRptIOUTranResult> _iou2DataLst = _info.GetRptIOUTran("SUM", pCompNo, pCompaniesStr, pFAgentCode, pTAgentCode, pFDate, pTDate, pSearchType, pLineGrp).OrderBy(c => c.rAgentCode).ToList();
            List<GetRptIOUTranResult> _iou2FilterLst = _iou2DataLst.Where(q => q.rType == "H").ToList();

            if (_iou2FilterLst.Count() > 0) {
                foreach (var item in _iou2FilterLst) {
                    item.rAmount = item.rAmount / 10000;
                }
                rptIOU2.DataSource = _iou2FilterLst;

                rptIOU2.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCompanies", Value = pCompaniesStr, PromptUser = false });
                rptIOU2.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pDate", Value = DateTime.UtcNow.AddHours(8).Date.ToString(ConstantString.STR_DATEMINUTE), PromptUser = false });
                rptIOU2.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pLineGrp", Value = pLineGrp, PromptUser = false });
                rptIOU2.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCompGroupName", Value = __compGroupName, PromptUser = false });
                rptIOU2.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pPrtSiteCName", Value = __compMainShortName, PromptUser = false });
                rptIOU2.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pPrtDateTime", Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE), PromptUser = false });
                rptIOU2.Run(false);

                return ExportPDF(rptIOU2.Document);
            }
            else {
                return PrintNotRecord();
            }
        }
    }
}