using System.Collections.Generic;
using System.Collections.Specialized;
using System.Linq;
using RollsMary.Share.Resources;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Data.ReportTemplate.ActiveReport;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;

namespace RollsMary.Data.Infos.Report {

    public class AtRptAccTypeUpDnReport : BaseActiveReport, IActiveReport {

        public AtRptAccTypeUpDnReport(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportPDFReport() {
            if (__valCollect["pFAgentCode"] is string) pFAgentCode = __valCollect["pFAgentCode"].ToString();
            if (__valCollect["pTAgentCode"] is string) pTAgentCode = __valCollect["pTAgentCode"].ToString();
            //if (__valCollect["pFDate"] is string) DateTime.TryParse(__valCollect["pFDate"].ToString(), out pFmDate);
            //if (__valCollect["pTDate"] is string) DateTime.TryParse(__valCollect["pTDate"].ToString(), out pToDate);
            if (__valCollect["pFDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pFDate"].ToString());// DateTime.TryParse(__valCollect["pFDate"].ToString(), out pFDate);
            if (__valCollect["pTDate"] is string) pTDate = Utils.StringToDateTime(__valCollect["pTDate"].ToString()); //DateTime.TryParse(__valCollect["pTDate"].ToString(), out pTDate);
            if (__valCollect["pStatus"] is string) pStatus = __valCollect["pStatus"].ToString();
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();

            ReportInfo _info = new ReportInfo();
            List<GetMthAccTypeUpDnResult> _AccTypeUpDnLst = _info.GetMthAccTypeUpDn(pFAgentCode, pTAgentCode, pFDate, pTDate, pStatus, pLineGrp).ToList();
            //Need to convert database key value to human readable words
            foreach (var result in _AccTypeUpDnLst) {
                string key = __rm.GetString("AccTypeUpDn_" + result.wStatus);
                result.wStatus = (Utils.GetLangByKey(key)??"").FirstOrDefault();
            }
            if (_AccTypeUpDnLst.Count() > 0) {
                AtRptAccTypeUpDn rptAcc = new AtRptAccTypeUpDn();

                rptAcc.DataSource = _AccTypeUpDnLst;
                rptAcc.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pFmDate", Value = ((pFDate == null) ? Lang.txtPreliminary : pFDate.Value.ToString(ConstantString.STR_DATEMINUTE)), PromptUser = false });
                rptAcc.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pToDate", Value = ((pTDate == null) ? Lang.txtLatest : pTDate.Value.ToString(ConstantString.STR_DATEMINUTE)), PromptUser = false });

                rptAcc.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pStatus", Value = pStatus, PromptUser = false });
                rptAcc.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pFAgentCode", Value = pFAgentCode, PromptUser = false });
                rptAcc.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pTAgentCode", Value = pTAgentCode, PromptUser = false });
                rptAcc.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCompGroupName", Value = __compGroupName, PromptUser = false });
                rptAcc.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pPrtSiteCName", Value = __compMainShortName, PromptUser = false });
                rptAcc.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pPrtDateTime", Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE), PromptUser = false });
                rptAcc.Run(false);
                return ExportPDF(rptAcc.Document);
            }
            else {
                return PrintNotRecord();
            }
        }
    }
}