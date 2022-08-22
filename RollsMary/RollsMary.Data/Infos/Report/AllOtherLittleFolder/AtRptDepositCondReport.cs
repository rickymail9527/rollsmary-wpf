using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Linq;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Data.ReportTemplate.ActiveReport;
using RollsMary.Share.Global.Constants;

namespace RollsMary.Data.Infos.Report {

    /// <summary>
    /// 存碼狀態查詢  --ok
    /// 查詢-->存碼狀況查詢-->tab存碼()小時內...-->列印
    /// </summary>
    public class AtRptDepositCondReport : BaseActiveReport, IActiveReport {

        public AtRptDepositCondReport(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportPDFReport() {
            var _info = new ReportInfo();
            if (__valCollect["pCompNo"] is string) int.TryParse(__valCollect["pCompNo"].ToString(), out pCompNo);
            if (__valCollect["bCageCodeIn"] is string) bCageCodeIn = __valCollect["bCageCodeIn"].ToString();
            if (__valCollect["pFAgentCode"] is string) pFAgentCode = __valCollect["pFAgentCode"].ToString();
            if (__valCollect["pTAgentCode"] is string) pTAgentCode = __valCollect["pTAgentCode"].ToString();
            if (__valCollect["pHour"] is string) int.TryParse(__valCollect["pHour"].ToString(), out pHour);
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            if (__valCollect["pCompanies"] is string) pCompaniesStr = __valCollect["pCompanies"].ToString();
            List<GetHaveStoreChipNotRollingByHourResult> _DepositCondLst = _info.GetHaveStoreChipNotRollingByHour(pCompNo, bCageCodeIn, pFAgentCode, pTAgentCode, pHour, pLineGrp).OrderBy(c => c.rCurDateTime).ToList();

            if (_DepositCondLst.Count() > 0) {
                AtRptDepositCond rptDep = new AtRptDepositCond();
                if (!__isMacauTime) {
                    foreach (GetHaveStoreChipNotRollingByHourResult _rec in _DepositCondLst) {
                        if (_rec.rCurDateTime != null) {
                            _rec.rCurDateTime = ((DateTime)_rec.rCurDateTime).AddHours(-8).AddHours(__timeZoneDiff);
                            ((DateTime)_rec.rCurDateTime).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)_rec.rCurDateTime)) ? 1 : 0);
                        }
                    }
                }
                rptDep.DataSource = _DepositCondLst;
                rptDep.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCompanies", Value = pCompaniesStr, PromptUser = false });
                rptDep.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pDate", Value = DateTime.UtcNow.AddHours(8).Date.ToString(ConstantString.STR_DATEMINUTE), PromptUser = false });
                rptDep.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pLineGrp", Value = pLineGrp, PromptUser = false });
                rptDep.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCompGroupName", Value = __compGroupName, PromptUser = false });
                rptDep.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pPrtSiteCName", Value = __compMainShortName, PromptUser = false });
                rptDep.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pPrtDateTime", Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE), PromptUser = false });
                rptDep.Run(false);

                return ExportPDF(rptDep.Document);
            }
            else {
                return PrintNotRecord();
            }
        }
    }
}