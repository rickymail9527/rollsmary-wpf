using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Linq;

namespace RollsMary.Data.Infos.Report.OtherReport {
    public class ExRptAgentType : BaseExcelReport, IExcelReport {
        public ExRptAgentType(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {

            string pAgentID = "";
            string pNumOfMonth_Str = "";
            int pNumOfMonth = 1;

            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pYearMth"] is string) pYearMth = __valCollect["pYearMth"].ToString();
            if (__valCollect["pAgentID"] is string) pAgentID = __valCollect["pAgentID"].ToString();
            if (__valCollect["pAgentCName"] is string) pAgentCName = __valCollect["pAgentCName"].ToString();
            if (__valCollect["pNumOfMonth"] is string) pNumOfMonth_Str = __valCollect["pNumOfMonth"].ToString();

            if (!string.IsNullOrEmpty(pNumOfMonth_Str)) {
                pNumOfMonth = int.Parse(pNumOfMonth_Str);
            }

            try {
                ReportInfo _info = new ReportInfo();
                List<GetRptAgentTypeResult> _agentLevelInfoLst = _info.GetRptAgentType(pAgentCodeIn, pYearMth.Substring(0, 4), pYearMth.Substring(pYearMth.Length - 2), pNumOfMonth);

                string _templatePath = __currDirectory + "ExcelTemplate\\RptAgentType.xlsx"; //  Server.MapPath("~/ExcelTemplate/RptAgentType.xlsx");
                __excel = ExcelFile.Load(_templatePath);

                ExcelWorksheet _ws = __excel.Worksheets[0];
                //戶口資料表
                _ws.Cells["A1"].Value = Lang.typeRAGENTTYPERPT_Report;
                _ws.Cells["B2"].Value = (String.IsNullOrEmpty(pAgentID)) ? Lang.btnSelAll : (pAgentID + "(" + pAgentCName + ")");
                _ws.Cells["B3"].Value = pYearMth;
                _ws.Cells["J3"].Value = pNumOfMonth;

                int _startRow = 5;

                if (_agentLevelInfoLst.Count() > 0) {
                    int _rowNum = _startRow;
                    string _rowNumStr = _rowNum.ToString();
                    foreach (var _i in _agentLevelInfoLst) {
                        // _ws.Cells["A" + _rowNumStr].Value = item.wDate.ToString(ConstantString.STR_DATE);
                        _ws.Cells["A" + _rowNumStr].Value = _i.wAgentCode_Display;
                        _ws.Cells["B" + _rowNumStr].Value = _i.wAgentCName;
                        _ws.Cells["C" + _rowNumStr].Value = _i.wAuto_AgentType.Equals("AGENT") ? Lang.wAgent : Lang.txtPlayer;
                        _ws.Cells["D" + _rowNumStr].Value = _i.wAgentType.Equals("AGENT") ? Lang.wAgent : Lang.txtPlayer;

                        string wPSAgentType = " - ";
                        if (_i.wPSAgentType == "AGENT")
                            wPSAgentType = Lang.wAgent;
                        else if (_i.wPSAgentType == "GAMBLERS")
                            wPSAgentType = Lang.txtPlayer;
                        _ws.Cells["E" + _rowNumStr].Value = wPSAgentType; //PS身份判定

                        _ws.Cells["F" + _rowNumStr].Value = _i.wPlace_AgentCount;
                        _ws.Cells["G" + _rowNumStr].Value = _i.wPlace_GamblersCount;
                        _ws.Cells["H" + _rowNumStr].Value = _i.wPlace_Capital;
                        _ws.Cells["I" + _rowNumStr].Value = _i.wGamblersCapital;
                        _ws.Cells["J" + _rowNumStr].Value = _i.wIsManualSetAgentType.Equals("Y") ? Lang.global_txtYes : Lang.global_txtNo;
                        _ws.Cells["K" + _rowNumStr].Value = _i.wHaveDownLine.Equals("Y") ? Lang.global_txtYes : Lang.global_txtNo; ;
                        _ws.Cells["L" + _rowNumStr].Value = _i.wMarketLevelType.Equals("STAR") ? Lang.wMarketLevelType : "";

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
