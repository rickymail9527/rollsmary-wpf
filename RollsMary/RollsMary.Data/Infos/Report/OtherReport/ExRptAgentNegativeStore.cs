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
    public class ExRptAgentNegativeStore : BaseExcelReport, IExcelReport {

        public ExRptAgentNegativeStore(NameValueCollection valCollection) {
            __valCollect = valCollection;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
            string ckBoxStatus = String.Empty;
            string pStoreNegative = String.Empty;

            if (__valCollect["pFDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pFDate"].ToString());
            if (__valCollect["pTDate"] is string) pTDate = Utils.StringToDateTime(__valCollect["pTDate"].ToString());
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pIncludeAll"] is string) ckBoxStatus = __valCollect["pIncludeAll"].ToString();
            if (__valCollect["pIncludeInactiveAccount"] is string) pIncludeInactiveAccount = __valCollect["pIncludeInactiveAccount"].ToString();

            if (!String.IsNullOrWhiteSpace(pYearMth)) {
                pYear = pYearMth.Substring(0, 4);
                pMonth = pYearMth.Substring(4, 2);
            }
            if (pFDate == null || pTDate == null)
                return __streamArr; ;

            try {
                ReportInfo _info = new ReportInfo();
                List<GetRptAgentNegativeStoreResult> _list = _info.GetRptAgentNegativeStore(pFDate, pTDate, pLineGrp, pAgentCodeIn, ckBoxStatus, pIncludeInactiveAccount);
                string __templatePath = __currDirectory + "ExcelTemplate\\RptAgentNegativeStore.xlsx";
                __excel = ExcelFile.Load(__templatePath);

                ExcelWorksheet _ws = __excel.Worksheets[0];

                //戶口資料表
                _ws.Cells["A1"].Value = __compGroupName + Lang.typeRAGENTNAGSTORERPT_Report;
                _ws.Cells["A2"].Value += Lang.txtFr + " " + ((pFDate == null) ? Lang.txtPreliminary : pFDate.Value.ToString(ConstantString.STR_DATE)) + " " + Lang.global_txtTo + " " + ((pTDate == null) ? Lang.txtLatest : pTDate.Value.ToString(ConstantString.STR_DATE));
                _ws.Cells["A3"].Value += " " + __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);
                _ws.Cells["I3"].Value = __compMainName;

                int _startRow = 5;

                if (_list.Count() > 0) {
                    int _rowNum = _startRow;
                    string _rowNumStr = _rowNum.ToString();
                    foreach (var _i in _list) {
                        // _ws.Cells["A" + _rowNumStr].Value = item.wDate.ToString(ConstantString.STR_DATE); 
                        _ws.Cells["A" + _rowNumStr].Value = _i.wAgentCode_Display;
                        _ws.Cells["B" + _rowNumStr].Value = _i.wCName;
                        _ws.Cells["C" + _rowNumStr].Value = _i.wStoreNegativeAmt;
                        _ws.Cells["C" + _rowNumStr].Style.NumberFormat = "#,##0.0###;-#,##0.0###";

                        //_ws.Cells["F" + _rowNumStr].Value = _i.wMthInterestAmt / Utils.AmtBase();
                        //_ws.Cells["F" + _rowNumStr].Style.NumberFormat = "#,##0.0###;-#,##0.0###";


                        _rowNum++;
                        _rowNumStr = _rowNum.ToString();
                    }

                    for (int i = 0; i < 3; i++) {
                        ExcelColumn column = _ws.Columns[i];
                        column.AutoFit(1, _ws.Rows[1], _ws.Rows[_ws.Rows.Count - 1]);
                    }
                    //AutoFit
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
