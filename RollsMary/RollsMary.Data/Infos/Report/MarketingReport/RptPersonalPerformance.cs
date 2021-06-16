using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Linq;

namespace RollsMary.Data.Infos.Report.OtherReport {
    class RptPersonalPerformance : BaseExcelReport, IExcelReport {

        public RptPersonalPerformance(NameValueCollection valCollect) {
            __valCollect = valCollect;
        }


        public byte[] ExportExcelReport() {
            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pAgentID"] is string) pAgentCode = __valCollect["pAgentID"].ToString();
            if (__valCollect["pAgentCName"] is string) pAgentCName = __valCollect["pAgentCName"].ToString();


            __reportName = Lang.typePERSONALPERFORMRPT_Report;
            string _templatePath = __currDirectory + "ExcelTemplate\\RptPersonalPerformance.xlsx"; //  Server.MapPath("~/ExcelTemplate/RptWinLossReward.xlsx");


            try {
                ReportInfo _info = new ReportInfo();

                List<GetPersonalPerformanceResult> PersonalPerformanceData = _info.GetPersonalPerformance(pAgentCodeIn);

                __excel = ExcelFile.Load(_templatePath);

                ExcelWorksheet _ws = __excel.Worksheets[0];
                ////戶口資料表
                //_ws.Cells["A1"].Value = Lang.typeRAGENTTYPERPT_Report;
                //_ws.Cells["B2"].Value = (String.IsNullOrEmpty(pAgentID)) ? Lang.btnSelAll : (pAgentID + "(" + pAgentCName + ")");
                //_ws.Cells["B3"].Value = pYearMth;
                //_ws.Cells["I3"].Value = pNumOfMonth;

                //_ws.Cells["B1"].Value = DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss");
                int _startRow = 4;

                if (PersonalPerformanceData.Count > 0) {
                    int _rowNum = _startRow;
                    string _rowNumStr = _rowNum.ToString();
                    foreach (var _i in PersonalPerformanceData) {
                        _ws.Cells["A" + _rowNumStr].Value = _i.AgentCode_Display;
                        _ws.Cells["B" + _rowNumStr].Value = _i.AgentCName;
                        _ws.Cells["C" + _rowNumStr].Value = _i.AccountTypeTitle;
                        _ws.Cells["D" + _rowNumStr].Style.NumberFormat = "_(* #,##0.00###_);_(* (#,##0.0###);_(* -_);_(@_)";
                        _ws.Cells["D" + _rowNumStr].Value = _i.TargetRollAmt / 10000;
                        _ws.Cells["E" + _rowNumStr].Style.NumberFormat = "_(* #,##0.00###_);_(* (#,##0.0###);_(* -_);_(@_)";
                        _ws.Cells["E" + _rowNumStr].Value = _i.ThisRollAmt / 10000;
                        _ws.Cells["F" + _rowNumStr].Value = _i.IsMeetTarget;
                        _ws.Cells["G" + _rowNumStr].Value = _i.MeetTargetDate;
                        _ws.Cells["H" + _rowNumStr].Value = _i.MeetTargetNum;

                        _rowNum++;
                        _rowNumStr = _rowNum.ToString();
                    }

                    ////AutoFit
                    //int _columnCount = _ws.CalculateMaxUsedColumns();
                    //for (int i = 0; i < _columnCount; i++)
                    //    _ws.Columns[i].AutoFit(1, _ws.Rows[1], _ws.Rows[_ws.Rows.Count - 1]);
                } else {
                    _ws.Cells["A" + _startRow.ToString()].Value = Lang.txtMsgNoRecord;
                }

                return ExportExcelStream(__excel);
            } catch (Exception ex) {
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }
            return __streamArr;
        }
    }
}
