using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.SUNERP.ReportContext;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Linq;

namespace RollsMary.Data.Infos.Report {
    class ExRptAgentProfileLog : BaseExcelReport, IExcelReport {
        public ExRptAgentProfileLog(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }
        public byte[] ExportExcelReport() {

            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pAgentCName"] is string) pAgentCName = __valCollect["pAgentCName"].ToString();
            if (__valCollect["pAgentCodeIns"] is string) pAgentCodeIns = __valCollect["pAgentCodeIns"].ToString();
            if (__valCollect["pFDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pFDate"].ToString());
            if (__valCollect["pTDate"] is string) pTDate = Utils.StringToDateTime(__valCollect["pTDate"].ToString());
            if (__valCollect["pLogGroup"] is string) pLogGroup = __valCollect["pLogGroup"].ToString();

            string _Path = __currDirectory + "ExcelTemplate\\RptAgentProfileLog.xlsx";
            try {
                ReportInfo _info = new ReportInfo();
                List<GetRptAgentProfileLogResult> _AgentPLogList = _info.GetRptAgentProfileLog(pAgentCodeIn, pFDate, pTDate, pLogGroup);
                __excel = ExcelFile.Load(_Path);

                ExcelWorksheet _ws = __excel.Worksheets[0];
                //loop for add sheets
                _ws.Cells["A1"].Value = __compGroupName + Lang.typeRAGENT_AGENTPROFILELOG_RPT_Report;
                _ws.Cells["B2"].Value = pAgentCodeIns + " " + pAgentCName;
                _ws.Cells["B3"].Value = Lang.txtFr + " " + pFDate + " " + Lang.txtTo + " " + pTDate;

                _ws.Cells["K2"].Value = __compMainName;
                _ws.Cells["K3"].Value = DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATEMINUTE);

                int _startRow = 5;
                if (_AgentPLogList != null && _AgentPLogList.Count() > 0) {
                    int _rowNum = _startRow;
                    string _rowNumStr = _rowNum.ToString();
                    foreach (GetRptAgentProfileLogResult item in _AgentPLogList) {
                        _ws.Cells["A" + _rowNumStr].Value = item.RowID;
                        _ws.Cells["B" + _rowNumStr].Value = item.AgentName;
                        _ws.Cells["C" + _rowNumStr].Value = item.LogGroup;
                        _ws.Cells["D" + _rowNumStr].Value = item.LogType;
                        _ws.Cells["E" + _rowNumStr].Value = item.DownAgentName;
                        _ws.Cells["F" + _rowNumStr].Value = item.UpdDT;
                        _ws.Cells["G" + _rowNumStr].Value = item.RecOldDesc;
                        _ws.Cells["H" + _rowNumStr].Value = item.RecNewDesc;
                        _ws.Cells["I" + _rowNumStr].Value = item.UpdPlatform;
                        _ws.Cells["J" + _rowNumStr].Value = item.Operator;

                        _rowNum++;
                        _rowNumStr = _rowNum.ToString();

                    }
                    //AutoFit
                    int _columnCount = _ws.CalculateMaxUsedColumns();
                    for (int i = 0; i < _columnCount; i++)
                        _ws.Columns[i].AutoFit(1, _ws.Rows[1], _ws.Rows[_ws.Rows.Count - 1]);
                } else {
                    _ws.Cells["A" + _startRow.ToString()].Value = Lang.txtMsgNoRecord;
                }

            } catch (Exception ex) {
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }
            return ExportExcelStream(__excel);
        }
    }
}

