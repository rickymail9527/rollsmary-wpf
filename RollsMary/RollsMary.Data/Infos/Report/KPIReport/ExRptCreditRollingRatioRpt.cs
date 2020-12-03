using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Linq;
using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share.Resources;

namespace RollsMary.Data.Infos.Report.OtherReport {
    public class ExRptCreditRollingRatioRpt : BaseExcelReport, IExcelReport {

        /*
         * KPIMDCREDITROLLINGRATIORPT
         * MD 批額轉碼倍數報表
         */

        public ExRptCreditRollingRatioRpt(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {

            string pIncludeProgramRolling = "";

            //  long pUsrRid = 0;
            // if (__valCollect["pUsrId"] is string) long.TryParse(__valCollect["pUsrId"].ToString(), out pUsrRid);
            if (__valCollect["pYearMth"] is string) pYearMth = __valCollect["pYearMth"].ToString();
            if (__valCollect["pIncludeProgramRolling"] is string) pIncludeProgramRolling = __valCollect["pIncludeProgramRolling"].ToString();

            try {
                ReportInfo _info = new ReportInfo();
                List<GetRptMDKPICreditRollingRatioResult> _DataSet = _info.GetRptMDKPICreditRollingRatio(pYearMth, pIncludeProgramRolling);

                string isMask = _info.GetSysTable_ByItemCode("MDREPORT_MASK_AGENTNAME").Select(a => a.wValue).FirstOrDefault();
                //string isMask = StaticSysInfo.mSysTable.Where(a => a.wItemCode == "MDREPORT_MASK_AGENTNAME").Select(a => a.wValue).FirstOrDefault();



                string _templatePath = __currDirectory + "ExcelTemplate\\RptCreditRollingRatio.xlsx";
                __excel = ExcelFile.Load(_templatePath);

                ExcelWorksheet _ws = __excel.Worksheets[0];
                //戶口資料表
                //_ws.Cells["A1"].Value = Lang.typeRAGENTTYPERPT_Report;
                //_ws.Cells["B2"].Value = (String.IsNullOrEmpty(pAgentID)) ? Lang.btnSelAll : (pAgentID + "(" + pAgentCName + ")");
                //_ws.Cells["B3"].Value = pYearMth;
                //_ws.Cells["J3"].Value = pNumOfMonth;

                int _startRow = 2;

                if (_DataSet.Count() > 0) {
                    int _rowNum = _startRow;
                    string _rowNumStr = _rowNum.ToString();
                    foreach (var _i in _DataSet) {
                        _ws.Cells["A" + _rowNumStr].Value = _i.wTeamName;
                        _ws.Cells["B" + _rowNumStr].Value = _i.wUsrName;
                        _ws.Cells["C" + _rowNumStr].Value = _i.wAgentCode_Display;
                        _ws.Cells["D" + _rowNumStr].Value = isMask == "Y" ? "***" : _i.wAgentCName;
                        _ws.Cells["E" + _rowNumStr].Value = _i.wRollingHKD;
                        _ws.Cells["F" + _rowNumStr].Value = _i.wTtlCredit;
                        _ws.Cells["G" + _rowNumStr].Value = _i.wCreditRollingRatio;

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
