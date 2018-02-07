using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using RollsMary.Data.ReportTemplate.ActiveReport;
using RollsMary.Share.Global.Constants;

namespace RollsMary.Data.Infos.Report {

    /// <summary>
    /// 轉碼卡 , Testing Only
    /// ExportRollingCardPrintOut
    /// </summary>
    public class AtRollingCardPrintOutReport : BaseActiveReport, IActiveReport {

        public AtRollingCardPrintOutReport(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportPDFReport() {
            try {
                RptRollingPrintCard rpt = new RptRollingPrintCard();
                //rpt.PageSettings.PaperWidth = 8.27;
                //var query = _wcf.GetERollTranDtl().Take(20).OrderBy(q => q.wRollDateTime).ToList();
                var _info = new ReportInfo();
                var query = _info.Get20ERollTranDtl_report();
                List<RollingPrintCardData> _lst = new List<RollingPrintCardData>();
                rpt.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pVIPName", Value = "周焯華", PromptUser = false });
                rpt.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pPageNum", Value = "12345", PromptUser = false });

                foreach (var item in query) {
                    RollingPrintCardData record = new RollingPrintCardData();
                    if (!__isMacauTime) {
                        if (item.wRollDateTime != null) {
                            item.wRollDateTime = ((DateTime)item.wRollDateTime).AddHours(-8).AddHours(__timeZoneDiff);
                            ((DateTime)item.wRollDateTime).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)item.wRollDateTime)) ? 1 : 0);
                        }
                    }

                    record.wDate = item.wRollDateTime.ToString("ddMMMyyyy");
                    record.wTime = item.wRollDateTime.ToString("HH:mm");
                    //record.wRolling = item.wRolling.HasValue ? item.wRolling.Value.ToString(ConstantString.STR_AMT_FORMAT) : "";
                    //record.wDailyBal = item.wDailyBal.HasValue ? item.wDailyBal.Value.ToString(ConstantString.STR_AMT_FORMAT) : "";
                    //record.wMthBal = item.wMthBal.HasValue ? item.wMthBal.Value.ToString(ConstantString.STR_AMT_FORMAT) : "";
                    record.wRolling = item.wRolling.ToString(ConstantString.STR_AMT_FORMAT);
                    record.wDailyBal = item.wDailyBal.ToString(ConstantString.STR_AMT_FORMAT);
                    record.wMthBal = item.wMthBal.ToString(ConstantString.STR_AMT_FORMAT);

                    record.wRemark = item.wRemark.ToString();
                    _lst.Add(record);
                }
                //rptHotel.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCompNo", Value = pCompNo.ToString(), PromptUser = false });

                rpt.DataSource = _lst;
                rpt.Run(false);
                return ExportPDF(rpt.Document);
            }
            catch (Exception ex) {
                //Response.Write(ex.Message);
                AcsUtils.ActiveReportLogAndThrowException(ex.Message, ex);
                return EmptyPDFDocument;
            }
        }

        private class RollingPrintCardData {

            public string wDate { get; set; }

            public string wTime { get; set; }

            public string wRolling { get; set; }

            public string wDailyBal { get; set; }

            public string wMthBal { get; set; }

            public string wRemark { get; set; }
        }
    }
}