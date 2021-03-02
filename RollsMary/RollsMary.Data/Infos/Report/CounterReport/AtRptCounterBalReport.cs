using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Linq;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Data.ReportTemplate.ActiveReport;
using RollsMary.Share.Global.Constants;

namespace RollsMary.Data.Infos.Report {

    /// <summary>
    /// 轉碼-->櫃數表-->開啟更數資料-->列印
    /// ExportAtRptCounterBal
    /// </summary>
    public class AtRptCounterBalReport : BaseActiveReport, IActiveReport {

        public AtRptCounterBalReport(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportPDFReport() {
            if (__valCollect["pCompNo"] is string) int.TryParse(__valCollect["pCompNo"].ToString(), out pCompNo);
            if (__valCollect["bCageCodeIn"] is string) bCageCodeIn = __valCollect["bCageCodeIn"].ToString();
            if (__valCollect["pCompanies"] is string) pCompanies = __valCollect["pCompanies"].ToString();
            if (__valCollect["pShift"] is string) pShift = __valCollect["pShift"].ToString();
            if (__valCollect["pDate"] is string) DateTime.TryParse(__valCollect["pDate"].ToString(), out pDate);
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();

            string _groupByCardCode = "N";
            if (__valCollect["pGroupByCardCode"] is string) _groupByCardCode = __valCollect["pGroupByCardCode"].ToString();

            AtRptCounterBal rpt_cb = new AtRptCounterBal();
            var _info = new ReportInfo();
            List<GetCounterBalResult> _BalDataLst = _info.GetCounterBal("GET", pCompNo, bCageCodeIn, pDate.ToString(ConstantString.STR_DATE), pShift, "", "", 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, pLineGrp).OrderBy(x => x.rLineGrp).ToList();
            //List<spqGetCounterRollInfoResult> _RollDataLst = _wcf.GetCounterRollInfo(pCompNo, bCageCodeIn, pDate, pShift, pLineGrp, _groupByCardCode).Distinct(new RollInfoComparer()).OrderBy(x => x.rAgentCode).ToList();
            List<GetCounterRollInfoResult> _RollDataLst = _info.GetCounterRollInfo(pCompNo, bCageCodeIn, pDate, pShift, pLineGrp, _groupByCardCode).OrderBy(x => x.rAgentCode).ToList();

            //if (_RollDataLst.Count() > 0)
            //{
            /*
             if (!__isMacauTime) {
                 foreach (spqCounterBalResult _r in _BalDataLst) {
                     if (_r.wCurDateTime != null) {
                         _r.wCurDateTime = ((DateTime)_r.wCurDateTime).AddHours(-8).AddHours(__timeZoneDiff);
                         ((DateTime)_r.wCurDateTime).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)_r.wCurDateTime)) ? 1 : 0);
                     }
                 }
             }
             */

            rpt_cb.SetParam(_BalDataLst);

            if (!__isMacauTime) {
                if (_RollDataLst.Count() > 0) {
                    foreach (GetCounterRollInfoResult _rec in _RollDataLst) {
                        if (_rec.rLastRollTime != null) {
                            _rec.rLastRollTime = ((DateTime)_rec.rLastRollTime).AddHours(-8).AddHours(__timeZoneDiff);
                            ((DateTime)_rec.rLastRollTime).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)_rec.rLastRollTime)) ? 1 : 0);
                        }
                    }
                }
            }
            rpt_cb.DataSource = _RollDataLst;
            rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pDate", Value = pDate.ToString(ConstantString.STR_DATE), PromptUser = false });
            rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCompanies", Value = pCompanies, PromptUser = false });
            rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pLineGrp", Value = pLineGrp, PromptUser = false });
            rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pShift", Value = pShift, PromptUser = false });
            rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCompGroupName", Value = __compGroupName, PromptUser = false });
            rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pPrtSiteCName", Value = __compMainShortName, PromptUser = false });
            rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pPrtDateTime", Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE), PromptUser = false });

            rpt_cb.Run(false);

            return ExportPDF(rpt_cb.Document);
            //}
            //else
            //{
            //    PrintNotRecord();
            //}
        }
    }
}