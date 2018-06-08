using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Data.ReportTemplate.ActiveReport;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Linq;
using System.Threading.Tasks;

namespace RollsMary.Data.Infos.Report {

    /// <summary>
    /// 轉碼-->櫃數表-->開啟更數資料-->列印
    /// ExportAtRptCounterBalV2
    /// </summary>
    public class AtRptCounterBalV2Report : BaseActiveReport, IActiveReport {

        public AtRptCounterBalV2Report(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportPDFReport() {
            string pShowType = string.Empty;
            string pCurrCodeStr = string.Empty;
            string pCounterChipCode = string.Empty;

            string _rptName = "";

            bool pIsOffline = false;

            if (__valCollect["pCompNo"] is string) int.TryParse(__valCollect["pCompNo"].ToString(), out pCompNo);
            if (__valCollect["bCageCodeIn"] is string) bCageCodeIn = __valCollect["bCageCodeIn"].ToString();
            if (__valCollect["pCompanies"] is string) pCompanies = __valCollect["pCompanies"].ToString();
            if (__valCollect["pShift"] is string) pShift = __valCollect["pShift"].ToString();
            if (__valCollect["pDate"] is string) DateTime.TryParse(__valCollect["pDate"].ToString(), out pDate);
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            if (__valCollect["pShowType"] is string) pShowType = __valCollect["pShowType"].ToString();
            if (__valCollect["pCurrCodeStr"] is string) pCurrCodeStr = __valCollect["pCurrCodeStr"].ToString();
            if (__valCollect["pCounterChipCode"] is string) pCounterChipCode = __valCollect["pCounterChipCode"].ToString();

            string _groupByCardCode = "N";
            if (__valCollect["pGroupByCardCode"] is string) _groupByCardCode = __valCollect["pGroupByCardCode"].ToString();

            if (__valCollect["pIsOffline"] is string) bool.TryParse(__valCollect["pIsOffline"], out pIsOffline);

            AtRptCounterBalV2 rpt_cb = new AtRptCounterBalV2();
            var _info = new ReportInfo();
            List<Task> _taskLst = new List<Task>();

            //Start SetCounterBalV3

            var _BalDataLst = _info.SetCounterBalV3("GET", pCompNo, bCageCodeIn, pDate.ToString(ConstantString.STR_DATE), pShift, "", "", 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, pLineGrp, pCounterChipCode, pShowType, pIsOffline: pIsOffline).OrderBy(x => x.rLineGrp).ToList();

            //End SetCounterBalV3

            //List<spqGetCounterRollInfoResult> _RollDataLst = _wcf.GetCounterRollInfo(pCompNo, bCageCodeIn, pDate, pShift, pLineGrp, _groupByCardCode).Distinct(new RollInfoComparer()).OrderBy(x => x.rAgentCode).ToList();

            //Start GetRollingSum

            List<GetCounterRollInfoV2Result> _RollDataLst = _info.GetCounterRollInfoV2(pCompNo, bCageCodeIn, pDate, pShift, pLineGrp, _groupByCardCode, pCounterChipCode, pShowType, pIsOffline: pIsOffline).OrderBy(x => x.rAgentCode).ToList();

            //End GetRollingSum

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

            rpt_cb.SetParam(_BalDataLst, pShowType);

            if (!__isMacauTime) {
                if (_RollDataLst.Count() > 0) {
                    foreach (GetCounterRollInfoV2Result _rec in _RollDataLst) {
                        if (_rec.rLastRollTime != null) {
                            _rec.rLastRollTime = ((DateTime)_rec.rLastRollTime).AddHours(-8).AddHours(__timeZoneDiff);
                            ((DateTime)_rec.rLastRollTime).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)_rec.rLastRollTime)) ? 1 : 0);
                        }
                    }
                }
            }
            _rptName = __compGroupName;
            if (pShowType == "B")
                _rptName = _rptName + Lang.txtBNumber;

            rpt_cb.DataSource = _RollDataLst;
            rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pDate", Value = pDate.ToString(ConstantString.STR_DATE), PromptUser = false });
            rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCompanies", Value = pCompanies + " " + pCurrCodeStr, PromptUser = false });
            rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pLineGrp", Value = pLineGrp, PromptUser = false });
            rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pShift", Value = pShift, PromptUser = false });
            rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCompGroupName", Value = _rptName, PromptUser = false });
            rpt_cb.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pPrtSiteCName", Value = pCompanies, PromptUser = false });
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