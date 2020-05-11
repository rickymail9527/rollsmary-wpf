using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Data.ReportTemplate.ActiveReport;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Specialized;
using System.Data;
using System.Linq;

namespace RollsMary.Data.Infos.Report {

    /// <summary>
    /// 股東個人交貨月報表
    /// ExportAtRptOperateCapitalTranMonthly
    /// </summary>
    public class AtRptOperateCapitalTranMonthlyReport : BaseActiveReport, IActiveReport {

        public AtRptOperateCapitalTranMonthlyReport(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportPDFReport() {
            bool _isDirectOutput = false;
            int pIntroduceMode = 1;
            long pOperateCompRID = 0;
            if (__valCollect["pYearMth"] is string) pYearMth = __valCollect["pYearMth"].ToString();
            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pDirectOutput"] is string) _isDirectOutput = __valCollect["pDirectOutput"].ToString() == "Y";
            if (__valCollect["pFDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pFDate"].ToString());
            if (__valCollect["pTDate"] is string) pTDate = Utils.StringToDateTime(__valCollect["pTDate"].ToString());
            if (__valCollect["pIntroduceMode"] is string) int.TryParse(__valCollect["pIntroduceMode"].ToString(), out pIntroduceMode);
            if (__valCollect["pOperateCompRID"] is string) long.TryParse(__valCollect["pOperateCompRID"].ToString(), out pOperateCompRID);
            ReportInfo _info = new ReportInfo();
            try {
                string _msg = string.Empty;
                if (pFDate == null && pTDate == null) {

                    OP_GetSettlePeriodByYearMthResult _result = _info.OP_GetSettlePeriodByYearMth(pYearMth, ref _msg).FirstOrDefault();
                    if (_msg == "OK" && _result != null) {
                        pFDate = _result.wStartDate;
                        pTDate = _result.wEndDate;
                    }
                }

                AtRptOperateAgentCapitalTran rptOperateAgentCapitalTran = new AtRptOperateAgentCapitalTran();
                DataTable _OperateCapitalTranTable = new DataTable();
                _OperateCapitalTranTable = _info.GetRptOperateCapitalByMonthlyTable(pAgentCodeIn, pYearMth, pFDate, pTDate, "N", pIntroduceMode, pOperateCompRID).Select("wRptType='D'").CopyToDataTable();
                if (_OperateCapitalTranTable != null && _OperateCapitalTranTable.Rows.Count > 0) {
                    foreach (DataRow item in _OperateCapitalTranTable.Rows) {

                        if (Utils.StringToDecimal(item["wShare"]) != 0) {
                            item["wShare"] = Utils.StringToDecimal(item["wShare"]) / 10000;
                        }
                        if (Utils.StringToDecimal(item["wCapital"]) != 0) {
                            item["wCapital"] = Utils.StringToDecimal(item["wCapital"]) / 10000;
                        }
                        if (Utils.StringToDecimal(item["wRolling"]) != 0) {
                            item["wRolling"] = Utils.StringToDecimal(item["wRolling"]) / 10000;
                        }
                        if (Utils.StringToDecimal(item["wWinLoss"]) != 0) {
                            item["wWinLoss"] = Utils.StringToDecimal(item["wWinLoss"]) / 10000;
                        }
                        if (Utils.StringToDecimal(item["wRealWinLossHKD"]) != 0) {
                            item["wRealWinLossHKD"] = Utils.StringToDecimal(item["wRealWinLossHKD"]) / 10000;
                        }
                        if (Utils.StringToDecimal(item["wRollingRate"]) != 0) {
                            item["wRollingRate"] = Utils.StringToDecimal(item["wRollingRate"]) / 10000;
                        }
                        item["wIntroducerCName"] = String.Format(" {0} ({1})", item["wIntroducerCode_Display"], item["wIntroducerCName"]);
                        /*
                        if (!__isMacauTime) {
                            if (item["wEndDate != null) {
                                item["wEndDate"] = ((DateTime)item["wEndDate"]  ).AddHours(-8).AddHours(__timeZoneDiff);
                                ((DateTime)item["wEndDate"]  ).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)item["wEndDate"]  )) ? 1 : 0);
                            }
                        }
                        */
                    }

                    //rptOperateAgentCapitalTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pYearMth", Value = string.IsNullOrEmpty(pYearMth)?"": pYearMth.Substring(0, 4) + Lang.wYear + pYearMth.Substring(4, 2) + Lang.wMonth, PromptUser = false });
                    //由於匯出Excel的時候週期用pFDate 和 pTDate組成，這裡也先改成這個
                    rptOperateAgentCapitalTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pYearMth", Value = (Convert.ToDateTime(pFDate)).ToString("yyyy/MM/dd") + Lang.txtTo + (Convert.ToDateTime(pTDate)).ToString("yyyy/MM/dd"), PromptUser = false });
                    rptOperateAgentCapitalTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCompGroupName", Value = __compGroupName, PromptUser = false });
                    rptOperateAgentCapitalTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pPrtSiteCName", Value = __compMainShortName, PromptUser = false });
                    rptOperateAgentCapitalTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pPrtDateTime", Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE), PromptUser = false });
                    rptOperateAgentCapitalTran.DataSource = _OperateCapitalTranTable;
                    rptOperateAgentCapitalTran.Run(false);
                    return ExportPDF(rptOperateAgentCapitalTran.Document);
                } else {
                    PrintNotRecord();
                    return EmptyPDFDocument;
                }
            } catch (Exception ex) {
                //Response.Write(ex.Message);
                AcsUtils.WriteEvtLog(ex.Message, ex);
                return EmptyPDFDocument;
            }
            //return EmptyPDFDocument;
        }
    }
}