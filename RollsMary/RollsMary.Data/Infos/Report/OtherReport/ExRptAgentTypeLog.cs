using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Linq;

namespace RollsMary.Data.Infos.Report {
    public class ExRptAgentTypeLog : BaseExcelReport, IExcelReport {
        public ExRptAgentTypeLog(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {

            string pAgentID = "";

            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pFDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pFDate"].ToString());
            if (__valCollect["pTDate"] is string) pTDate = Utils.StringToDateTime(__valCollect["pTDate"].ToString());
            if (__valCollect["pAgentID"] is string) pAgentID = __valCollect["pAgentID"].ToString();
            if (__valCollect["pAgentCName"] is string) pAgentCName = __valCollect["pAgentCName"].ToString();
            if (__valCollect["pIncludeInactiveAccount"] is string) pIncludeInactiveAccount = __valCollect["pIncludeInactiveAccount"].ToString();

            if (pFDate == null)
                pFDate = pTDate.Value.AddMonths(-1).AddDays(-1).AddSeconds(1);

            try {
                ReportInfo _info = new ReportInfo();
                List<GetRptAgentTypeLogResult> _agentLevelInfoLst = _info.GetRptAgentTypeLog(pAgentCodeIn, pFDate, pTDate, pIncludeInactiveAccount);

                string _templatePath = __currDirectory + "ExcelTemplate\\RptAgentTypeLog.xlsx"; //  Server.MapPath("~/ExcelTemplate/RptAgentTypeLog.xlsx");
                __excel = ExcelFile.Load(_templatePath);

                ExcelWorksheet _ws = __excel.Worksheets[0];
                //戶口資料表
                _ws.Cells["A1"].Value = __compGroupName + Lang.typeRAGENTTYPELOGRPT_Report;
                _ws.Cells["B2"].Value = (String.IsNullOrEmpty(pAgentID)) ? Lang.btnSelAll : (pAgentID + "(" + pAgentCName + ")");
                _ws.Cells["B3"].Value = pFDate.Value.ToString(ConstantString.STR_DATE);
                _ws.Cells["E3"].Value = pTDate.Value.ToString(ConstantString.STR_DATE);

                int _startRow = 5;

                if (_agentLevelInfoLst.Count() > 0) {
                    int _rowNum = _startRow;
                    string _rowNumStr = _rowNum.ToString();
                    foreach (var _i in _agentLevelInfoLst) {
                        // _ws.Cells["A" + _rowNumStr].Value = item.wDate.ToString(ConstantString.STR_DATE);
                        _ws.Cells["A" + _rowNumStr].Value = _i.wUpdDt.Value.ToString(ConstantString.STR_DATETIME);
                        _ws.Cells["B" + _rowNumStr].Value = _i.wAgentCode_Display;
                        _ws.Cells["C" + _rowNumStr].Value = _i.wAgentCName;
                        _ws.Cells["D" + _rowNumStr].Value = _i.wLogDesc;
                        _ws.Cells["E" + _rowNumStr].Value = _i.wUsrId;
                        _ws.Cells["F" + _rowNumStr].Value = _i.wUsrCName;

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
