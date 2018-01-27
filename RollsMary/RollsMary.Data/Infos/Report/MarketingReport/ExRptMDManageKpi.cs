using GemBox.Spreadsheet;
using System;
using System.Collections.Specialized;

namespace RollsMary.Data.Infos.Report.MarketingReport {
    public class ExRptMDManageKpi : BaseExcelReport, IExcelReport {

        public ExRptMDManageKpi(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {

            long? pUsrRid = Convert.ToInt64(__valCollect["pUsrRid"].ToString());
            if (__valCollect["pYearMth"] is string) pYearMth = __valCollect["pYearMth"].ToString();
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            string pRole = __valCollect["pRole"].ToString();
            long? pTeamRID = Convert.ToInt64(__valCollect["pTeamRID"].ToString());

            if (pFDate == null || pTDate == null)
                return __streamArr; ;

            try {
                ReportInfo _info = new ReportInfo();
                var _TargetLst = _info.GetMDMemberKpi(pUsrRid, pYearMth, pLineGrp, pRole, pTeamRID);
                var _SummaryLst = _info.GetMDMemberKpi(pUsrRid, pYearMth, pLineGrp, pRole, pTeamRID);
                var _DetailLst = _info.GetMDMemberKpi(pUsrRid, pYearMth, pLineGrp, pRole, pTeamRID);

                string _templatePath = __currDirectory + "ExcelTemplate\\RptManageKpi.xlsx";
                __excel = ExcelFile.Load(_templatePath);

                ExcelWorksheet _ws = __excel.Worksheets[0];
                ExcelWorksheet _wsSum = __excel.Worksheets[1];
                ExcelWorksheet _wsDetail = __excel.Worksheets[2];

                int _rowNum = 2;

                foreach (var item in _TargetLst) {
                    _ws.Cells["A" + _rowNum].Value = item.wUsrName;
                    _ws.Cells["B" + _rowNum].Value = item.wTeamName;
                    _ws.Cells["C" + _rowNum].Value = item.wKPI_FINAL_TOTAL;
                    _ws.Cells["D" + _rowNum].Value = item.wKPI_AREA;
                    _ws.Cells["E" + _rowNum].Value = item.wKPI_PRODUCT;
                    _ws.Cells["F" + _rowNum].Value = item.wKPI_ONDUTY;
                    _ws.Cells["G" + _rowNum].Value = item.wKPI_INPLACE;
                    _ws.Cells["H" + _rowNum].Value = item.wKPI_BOOKING_AGENT_RATIO;
                    _ws.Cells["I" + _rowNum].Value = item.wKPI_TOTAL;
                    _ws.Cells["J" + _rowNum].Value = item.wKPI_NEW_MARKER_AGENT;
                    _ws.Cells["K" + _rowNum].Value = item.wNEW_MARKER_AGENT_CNT;
                    _ws.Cells["L" + _rowNum].Value = item.wKPI_ROLLIG_RATIO;
                    _ws.Cells["M" + _rowNum].Value = item.wROLLIG_RATIO;
                    _ws.Cells["N" + _rowNum].Value = item.wKPI_MARKER_RTN_RATIO;
                    _ws.Cells["O" + _rowNum].Value = item.wMARKER_RTN_RATIO;
                    _ws.Cells["P" + _rowNum].Value = item.wKPI_BOUNS;
                    _ws.Cells["Q" + _rowNum].Value = item.wTotalAgent;
                    _ws.Cells["R" + _rowNum].Value = item.wActiveAgent;
                    _ws.Cells["S" + _rowNum].Value = item.wActiveNoBookingAgent;
                    _ws.Cells["T" + _rowNum].Value = item.wCreditNoContactAgent;
                    _ws.Cells["U" + _rowNum].Value = item.wStarNoContactAgent;
                }

                foreach (var item in _SummaryLst) {
                    _wsSum.Cells["A" + _rowNum].Value = item.wUsrName;
                    _wsSum.Cells["B" + _rowNum].Value = item.wTeamName;
                    _wsSum.Cells["C" + _rowNum].Value = item.wKPI_FINAL_TOTAL;
                    _wsSum.Cells["D" + _rowNum].Value = item.wKPI_AREA;
                    _wsSum.Cells["E" + _rowNum].Value = item.wKPI_PRODUCT;
                    _wsSum.Cells["F" + _rowNum].Value = item.wKPI_ONDUTY;
                    _wsSum.Cells["G" + _rowNum].Value = item.wKPI_INPLACE;
                    _wsSum.Cells["H" + _rowNum].Value = item.wKPI_BOOKING_AGENT_RATIO;
                    _wsSum.Cells["I" + _rowNum].Value = item.wKPI_TOTAL;
                    _wsSum.Cells["J" + _rowNum].Value = item.wKPI_NEW_MARKER_AGENT;
                    _wsSum.Cells["K" + _rowNum].Value = item.wNEW_MARKER_AGENT_CNT;
                    _wsSum.Cells["L" + _rowNum].Value = item.wKPI_ROLLIG_RATIO;
                    _wsSum.Cells["M" + _rowNum].Value = item.wROLLIG_RATIO;
                    _wsSum.Cells["N" + _rowNum].Value = item.wKPI_MARKER_RTN_RATIO;
                    _wsSum.Cells["O" + _rowNum].Value = item.wMARKER_RTN_RATIO;
                    _wsSum.Cells["P" + _rowNum].Value = item.wKPI_BOUNS;
                    _wsSum.Cells["Q" + _rowNum].Value = item.wTotalAgent;
                    _wsSum.Cells["R" + _rowNum].Value = item.wActiveAgent;
                    _wsSum.Cells["S" + _rowNum].Value = item.wActiveNoBookingAgent;
                    _wsSum.Cells["T" + _rowNum].Value = item.wCreditNoContactAgent;
                    _wsSum.Cells["U" + _rowNum].Value = item.wStarNoContactAgent;
                }

                foreach (var item in _DetailLst) {
                    _wsDetail.Cells["A" + _rowNum].Value = item.wUsrName;
                    _wsDetail.Cells["B" + _rowNum].Value = item.wTeamName;
                    _wsDetail.Cells["C" + _rowNum].Value = item.wKPI_FINAL_TOTAL;
                    _wsDetail.Cells["D" + _rowNum].Value = item.wKPI_AREA;
                    _wsDetail.Cells["E" + _rowNum].Value = item.wKPI_PRODUCT;
                    _wsDetail.Cells["F" + _rowNum].Value = item.wKPI_ONDUTY;
                    _wsDetail.Cells["G" + _rowNum].Value = item.wKPI_INPLACE;
                    _wsDetail.Cells["H" + _rowNum].Value = item.wKPI_BOOKING_AGENT_RATIO;
                    _wsDetail.Cells["I" + _rowNum].Value = item.wKPI_TOTAL;
                    _wsDetail.Cells["J" + _rowNum].Value = item.wKPI_NEW_MARKER_AGENT;
                    _wsDetail.Cells["K" + _rowNum].Value = item.wNEW_MARKER_AGENT_CNT;
                    _wsDetail.Cells["L" + _rowNum].Value = item.wKPI_ROLLIG_RATIO;
                    _wsDetail.Cells["M" + _rowNum].Value = item.wROLLIG_RATIO;
                    _wsDetail.Cells["N" + _rowNum].Value = item.wKPI_MARKER_RTN_RATIO;
                    _wsDetail.Cells["O" + _rowNum].Value = item.wMARKER_RTN_RATIO;
                    _wsDetail.Cells["P" + _rowNum].Value = item.wKPI_BOUNS;
                    _wsDetail.Cells["Q" + _rowNum].Value = item.wTotalAgent;
                    _wsDetail.Cells["R" + _rowNum].Value = item.wActiveAgent;
                    _wsDetail.Cells["S" + _rowNum].Value = item.wActiveNoBookingAgent;
                    _wsDetail.Cells["T" + _rowNum].Value = item.wCreditNoContactAgent;
                    _wsDetail.Cells["U" + _rowNum].Value = item.wStarNoContactAgent;
                }

                return ExportExcelStream(__excel);

            } catch (Exception ex) {

                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);

            }

            return __streamArr;
        }
    }
}
