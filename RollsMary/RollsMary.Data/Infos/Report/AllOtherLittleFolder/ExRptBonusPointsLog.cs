using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Linq;
using GemBox.Spreadsheet;
using RollsMary.Share.Resources;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share.Global.Constants;

namespace RollsMary.Data.Infos.Report {

    /// <summary>
    /// 104.BonusPointsLog
    ///  Export104RptBonusPointsLog
    /// </summary>
    public class ExRptBonusPointsLog : BaseExcelReport, IExcelReport {

        public ExRptBonusPointsLog(NameValueCollection valCollect) {
            __valCollect = valCollect;
        }

        public byte[] ExportExcelReport() {
            string pApproveStatus = "";

            if (__valCollect["pYearMth"] is string) pYearMth = __valCollect["pYearMth"].ToString();
            if (__valCollect["pApproveStatus"] is string) pApproveStatus = __valCollect["pApproveStatus"].ToString();

            string _templatePath = __currDirectory + "ExcelTemplate\\RptBonusPointsLog.xlsx"; //Server.MapPath("~/ExcelTemplate/RptBonusPointsLog.xlsx");

            try {
                // wcf start
                var rpt = new ReportInfo();
                List<GetRptBonusPointsLogResult> _lst = new List<GetRptBonusPointsLogResult>();

                _lst = rpt.GetRptvwBonusPointsLogList(pYearMth, pApproveStatus).ToList();

                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _ws = __excel.Worksheets[0];

                int _startRow = 2;

                if (_lst.Count() > 0) {
                    int _sBase = 10000;
                    int _rowNum = _startRow;
                    string _rowNumStr = _rowNum.ToString();

                    foreach (var item in _lst) {
                        _ws.Cells["A" + _rowNumStr].Value = item.wStatus == 'N' ? Lang.txtBonusPointStatusN : item.wStatus == 'C' ? Lang.global_btnEnter : Lang.txtBonusPointStatusR;
                        _ws.Cells["B" + _rowNumStr].Value = item.wStatusA == "N" ? Lang.txtBonusPointStatusN : Lang.txtBonusPointStatusA;
                        _ws.Cells["C" + _rowNumStr].Value = item.wAgentCode;
                        _ws.Cells["D" + _rowNumStr].Value = item.wAgentCode_Old;
                        _ws.Cells["E" + _rowNumStr].Value = item.wCName;
                        _ws.Cells["F" + _rowNumStr].Value = item.wAccountTypeTitle;
                        _ws.Cells["G" + _rowNumStr].Value = (item.wLineRolling == 0) ? 0 : item.wLineRolling / _sBase;
                        _ws.Cells["H" + _rowNumStr].Value = (item.wRolling == 0) ? 0 : item.wRolling / _sBase;
                        _ws.Cells["I" + _rowNumStr].Value = (item.wPoints == 0) ? 0 : item.wPoints / _sBase;
                        _ws.Cells["J" + _rowNumStr].Value = (item.wReceive == 0) ? 0 : item.wReceive / _sBase;
                        _ws.Cells["K" + _rowNumStr].Value = (item.wRealReceive == 0) ? 0 : item.wRealReceive / _sBase;
                        _ws.Cells["L" + _rowNumStr].Value = (item.wSubReceive == 0) ? 0 : item.wSubReceive / _sBase;
                        _ws.Cells["M" + _rowNumStr].Value = item.wExpireDate == null ? "" : item.wExpireDate.Value.ToString(ConstantString.STR_DATEMINUTE);
                        _ws.Cells["N" + _rowNumStr].Value = item.wRemark;
                        _ws.Cells["O" + _rowNumStr].Value = item.wUpdByCName;
                        _ws.Cells["P" + _rowNumStr].Value = item.wAppByCName;
                        _ws.Cells["Q" + _rowNumStr].Value = item.wUpdDt == null ? "" : item.wUpdDt.Value.ToString(ConstantString.STR_DATEMINUTE);

                        _rowNum++;
                        _rowNumStr = _rowNum.ToString();
                    }
                }
                else {
                    _ws.Cells["A" + _startRow.ToString()].Value = Lang.txtMsgNoRecord;
                }

                return ExportExcelStream(__excel);

                // *     end wcf*/
            }
            catch (Exception ex) {
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }
            return __streamArr;
        }
    }
}