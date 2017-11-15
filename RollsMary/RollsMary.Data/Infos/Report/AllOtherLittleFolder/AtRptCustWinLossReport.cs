using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Linq;
using RollsMary.Share;
using RollsMary.Share.Resources;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Data.ReportTemplate.ActiveReport;
using RollsMary.Share.Global.Constants;

namespace RollsMary.Data.Infos.Report {

    /// <summary>
    /// 查詢-->上/下數查詢
    /// ExportAtRptCustWinLoss
    /// </summary>
    public class AtRptCustWinLossReport : BaseActiveReport, IActiveReport {

        public AtRptCustWinLossReport(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportPDFReport() {
            var _info = new ReportInfo();
            if (__valCollect["pCompNo"] is string) int.TryParse(__valCollect["pCompNo"].ToString(), out pCompNo);
            if (__valCollect["bCageCodeIn"] is string) bCageCodeIn = __valCollect["bCageCodeIn"].ToString();
            if (__valCollect["pFAgentCode"] is string) pFAgentCode = __valCollect["pFAgentCode"].ToString();
            if (__valCollect["pTAgentCode"] is string) pTAgentCode = __valCollect["pTAgentCode"].ToString();
            //if (__valCollect["pFDate"] is string) DateTime.TryParse(__valCollect["pFDate"].ToString(), out pFDate);
            //if (__valCollect["pTDate"] is string) DateTime.TryParse(__valCollect["pTDate"].ToString(), out pTDate);
            //DateTime? _FromDate = ((__valCollect["pFDate"] is string) && DateTime.TryParse(__valCollect["pFDate"].ToString(), out pFDate)) ? (DateTime?)pFDate : null;
            //DateTime? _ToDate = ((__valCollect["pTDate"] is string) && DateTime.TryParse(__valCollect["pTDate"].ToString(), out pTDate)) ? (DateTime?)pTDate : null;
            if (__valCollect["pFDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pFDate"].ToString());// DateTime.TryParse(__valCollect["pFDate"].ToString(), out pFDate);
            if (__valCollect["pTDate"] is string) pTDate = Utils.StringToDateTime(__valCollect["pTDate"].ToString()); //DateTime.TryParse(__valCollect["pTDate"].ToString(), out pTDate);
            if (__valCollect["pAmt"] is string) Decimal.TryParse(__valCollect["pAmt"].ToString(), out pAmt);
            if (__valCollect["pSearchType"] is string) pSearchType = __valCollect["pSearchType"].ToString();
            if (__valCollect["pShift"] is string) pShift = __valCollect["pShift"].ToString();
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            if (__valCollect["pCompanies"] is string) pCompaniesStr = __valCollect["pCompanies"].ToString();
            List<GetRptAgWLByGreatThanAmtResult> _lstCustWin = _info.GetAgWLByGreatThanAmt(pCompNo, bCageCodeIn, pFAgentCode, pTAgentCode, pFDate, pTDate, pAmt, pSearchType, pShift, pLineGrp);

            foreach (GetRptAgWLByGreatThanAmtResult _r in _lstCustWin)
            {
                _r.rStatus = Convert.ToChar((_r.rStatus.ToString() == "C") ? Lang.txtOutSite : Lang.txtOnSite);
                if (!__isMacauTime && _lstCustWin.Count() > 0) {
                    if (_r.rStartTime != null) {
                        _r.rStartTime = ((DateTime)_r.rStartTime).AddHours(-8).AddHours(__timeZoneDiff);
                        ((DateTime)_r.rStartTime).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)_r.rStartTime)) ? 1 : 0);
                    }
                    if (_r.rEndTime != null) {
                        _r.rEndTime = ((DateTime)_r.rEndTime).AddHours(-8).AddHours(__timeZoneDiff);
                        ((DateTime)_r.rEndTime).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)_r.rEndTime)) ? 1 : 0);
                    }
                }
            }

            if (_lstCustWin.Count() > 0) {
                AtRptCustWinLoss _rptCustWinLoss = new AtRptCustWinLoss();
                _rptCustWinLoss.SetParam(_lstCustWin);
                _rptCustWinLoss.DataSource = _lstCustWin;
                _rptCustWinLoss.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCompanies", Value = pCompaniesStr, PromptUser = false });
                _rptCustWinLoss.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pShift", Value = pShift, PromptUser = false });
                _rptCustWinLoss.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pDate", Value = Lang.txtFr + " " + ((pFDate == null) ? Lang.txtPreliminary : pFDate.Value.ToString(ConstantString.STR_DATEMINUTE)) + " " + Lang.global_txtTo + " " + ((pTDate == null) ? Lang.txtLatest : pTDate.Value.ToString(ConstantString.STR_DATEMINUTE)), PromptUser = false });
                _rptCustWinLoss.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pLineGrp", Value = pLineGrp, PromptUser = false });
                _rptCustWinLoss.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCompGroupName", Value = __compGroupName, PromptUser = false });
                _rptCustWinLoss.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pPrtSiteCName", Value = __compMainShortName, PromptUser = false });
                _rptCustWinLoss.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pPrtDateTime", Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE), PromptUser = false });
                _rptCustWinLoss.Run(false);
                _rptCustWinLoss.Run(false);

                try {
                    return ExportPDF(_rptCustWinLoss.Document);
                }
                catch (Exception ex) {
                    AcsUtils.ActiveReportLogAndThrowException(ex.Message, ex);
                    //SysUtil.WriteEvtLog("error", "ActiveReport-CustWinLoss ExportPDF", ex);
                }
            }
            else {
                return PrintNotRecord();
            }
            return EmptyPDFDocument;
        }
    }
}