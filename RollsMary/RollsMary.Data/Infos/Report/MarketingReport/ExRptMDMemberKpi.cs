using GemBox.Spreadsheet;
using System;
using System.Collections.Specialized;
using System.Linq;

namespace RollsMary.Data.Infos.Report.MarketingReport {
    public class ExRptMDMemberKpi : BaseExcelReport, IExcelReport {

        public ExRptMDMemberKpi(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {

            //long? pUsrRid = Convert.ToInt64(__valCollect["pUsrRid"].ToString());
            if (__valCollect["pYearMth"] is string) pYearMth = __valCollect["pYearMth"].ToString();
            //if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            //string pRole = __valCollect["pRole"].ToString();
            //long? pTeamRID = Convert.ToInt64(__valCollect["pTeamRID"].ToString());

            if (pFDate == null || pTDate == null)
                return __streamArr; ;

            try {
                ReportInfo _info = new ReportInfo();
                //var _memKpiLst = _info.GetRptMDKPI(pUsrRid, pYearMth, pLineGrp, pRole, pTeamRID);
                var _memKpiLst = _info.GetRptMDKPI(0, pYearMth, "", "", 0);

                string _templatePath = __currDirectory + "ExcelTemplate\\ExRptMemberKpi.xlsx"; //  Server.MapPath("~/ExcelTemplate/RptAgentInfo.xlsx");
                __excel = ExcelFile.Load(_templatePath);

                ExcelWorksheet _ws = __excel.Worksheets[0];

                int _rowNum = 2;

                foreach (var item in _memKpiLst.OrderBy(x => x.wTeamName)) {
                    _ws.Cells["A" + _rowNum].Value = item.wTeamName;//小組
                    _ws.Cells["B" + _rowNum].Value = item.wUsrName;//組員
                    _ws.Cells["C" + _rowNum].Value = item.wKPI_FINAL_TOTAL;//結算總分

                    _ws.Cells["D" + _rowNum].Value = item.wKPI_BOUNS;//BONUS(+/-)總分
                    _ws.Cells["E" + _rowNum].Value = item.wKPI_NEW_MARKER_AGENT;//新批額分
                    _ws.Cells["F" + _rowNum].Value = item.wNEW_MARKER_AGENT_CNT;//新批額人數

                    _ws.Cells["G" + _rowNum].Value = item.wKPI_ROLLIG_RATIO;//轉碼倍數分
                    _ws.Cells["H" + _rowNum].Value = item.wROLLIG_RATIO;//轉碼倍數
                    _ws.Cells["I" + _rowNum].Value = item.wKPI_MARKER_RTN_RATIO;//收帳率分數
                    _ws.Cells["J" + _rowNum].Value = item.wMARKER_RTN_RATIO;//收帳率

                    _ws.Cells["K" + _rowNum].Value = item.wKPI_TOTAL;//工作總分
                    _ws.Cells["L" + _rowNum].Value = item.wKPI_ONDUTY;//比例分數
                    _ws.Cells["M" + _rowNum].Value = item.wKPI_INPLACE;//入場天數分數
                    _ws.Cells["N" + _rowNum].Value = item.wKPI_BOOKING_AGENT_RATIO;//預約分數
                    _ws.Cells["O" + _rowNum].Value = item.wKPI_AREA;//地區分數
                    _ws.Cells["P" + _rowNum].Value = item.wKPI_PRODUCT;//產品分數

                    _ws.Cells["Q" + _rowNum].Value = item.wTotalAgent;//總戶口數
                    _ws.Cells["R" + _rowNum].Value = item.wActiveAgent;//有開工戶口數
                    _ws.Cells["S" + _rowNum].Value = item.wActiveNoBookingAgent;//開工未有效預約數
                    _ws.Cells["T" + _rowNum].Value = item.wCreditNoContactAgent;//批額未接觸戶口數
                    _ws.Cells["U" + _rowNum].Value = item.wStarNoContactAgent;//星級未接觸戶口數

                    _ws.Cells["V" + _rowNum].Value = item.wAgentLossRatio * 100;
                    _ws.Cells["W" + _rowNum].Value = item.wKPIAgentLossRatio;
                    _ws.Cells["X" + _rowNum].Value = item.wDinnerMeetingInCompleteRatio * 100;
                    _ws.Cells["Y" + _rowNum].Value = item.wKPIDinnerMeetingInCompleteRatio;
                    _ws.Cells["Z" + _rowNum].Value = item.wCreditUsageRatio * 100;
                    _ws.Cells["AA" + _rowNum].Value = item.wKPICreditUsageRatio;
                    _ws.Cells["AB" + _rowNum].Value = item.wNonFollowBookingRatio * 100;
                    _ws.Cells["AC" + _rowNum].Value = item.wKPINonFollowBookingRatio;
                    _ws.Cells["AD" + _rowNum].Value = item.wActiveAgentInfoCompleteRatio * 100;
                    _ws.Cells["AE" + _rowNum].Value = item.wKPIActiveAgentInfoCompleteRatio;
                    _rowNum++;
                }

                return ExportExcelStream(__excel);

            } catch (Exception ex) {

                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);

            }

            return __streamArr;
        }
    }
}
