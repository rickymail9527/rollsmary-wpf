using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;

namespace RollsMary.Data.Infos.Report {
    public class ExRptAgentAccTypeGUpDownLevel : BaseExcelReport, IExcelReport {
        public ExRptAgentAccTypeGUpDownLevel(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }
        public byte[] ExportExcelReport() {
            string pYearMth = "";
            if (__valCollect["pYearMth"] is string) pYearMth = __valCollect["pYearMth"].ToString();

            string _templatePath = __currDirectory + "ExcelTemplate\\RptAgentAccTypeGUpDownLevel.xlsx";

            __excel = ExcelFile.Load(_templatePath);
            ReportInfo _info = new ReportInfo();

            try {
                List<GetRptAgentAccTypeGUpDownLevelResult> _Data = new List<GetRptAgentAccTypeGUpDownLevelResult>();
                _Data = _info.GetRptAgentAccTypeGUpDownLevel(pYearMth);

                int _excelSheet = 0;

                ExcelWorksheet _ws = __excel.Worksheets[_excelSheet];
                _excelSheet++;

                int _rowNum = 2;
                string _rowNumStr = _rowNum.ToString();
                if (_Data.Count > 0) {
                    foreach (GetRptAgentAccTypeGUpDownLevelResult item in _Data) {
                        _ws.Cells["A" + _rowNumStr].Value = item.wAgentID;            //戶口ID
                        _ws.Cells["B" + _rowNumStr].Value = item.wAgentCodeOld;       //戶口編號
                        _ws.Cells["C" + _rowNumStr].Value = item.wAgentName;          //戶口名稱
                        _ws.Cells["D" + _rowNumStr].Value = item.LastWorkingDay;      //最後開工日
                        _ws.Cells["E" + _rowNumStr].Value = item.wFollowedByTeamName; //跟進組別
                        _ws.Cells["F" + _rowNumStr].Value = item.wFollowedByUsrCName; //跟進助理
                        _rowNum++;
                        _rowNumStr = _rowNum.ToString();
                    }
                } else {
                    _ws.Cells["A" + _rowNumStr.ToString()].Value = Lang.global_msgNoRecord;
                }
                return ExportExcelStream(__excel);

            } catch (Exception ex) {
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }
            return __streamArr;

        }

        private string FormatAmount(decimal? pValue) {
            if (pValue != null && pValue != 0) {
                return (pValue.Value / 10000).ToString(ConstantString.STR_AMT_FORMAT_SHORT);
            }
            return "0";
        }
    }
}
