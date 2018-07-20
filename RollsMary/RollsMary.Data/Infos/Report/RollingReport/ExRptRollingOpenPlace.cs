using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share.Global.Constants;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;

namespace RollsMary.Data.Infos.Report.Rolling {
    /// <summary>
    /// 開戶地點轉碼報表
    /// </summary>
    public class ExRptRollingOpenPlace : BaseExcelReport, IExcelReport {

        public ExRptRollingOpenPlace(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {

            if (__valCollect["pCompanies"] is string) pCompanies = __valCollect["pCompanies"].ToString();
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            pLineGrp = "X";

            ReportInfo _info = new ReportInfo();
            try {

                List<GetRptRollingSummaryByCompNoResult> allList = _info.GetRptRollingSummaryByCompNo(pCompanies, pLineGrp);

                string _templatePath = __currDirectory + "ExcelTemplate\\AtRptRollingOpenPlace.xlsx";
                __excel.LoadXlsx(_templatePath, XlsxOptions.None);
                ExcelWorksheet _tempWS = __excel.Worksheets[0];

                string _companiesStr = _info.GetRptFnCompaniesStr(String.Empty, String.Empty, pCompanies, StatusType.ALL);
                if (_companiesStr != null) {
                    pCompaniesStr = _companiesStr;
                }


                _tempWS.Cells["B2"].Value = pCompaniesStr;
                _tempWS.Cells["H2"].Value = __compMainName;
                _tempWS.Cells["H3"].Value = __localDateTimeNow.ToString(ConstantString.STR_DATETIME);

                int _rowId = 4;
                foreach (var item in allList) {
                    _tempWS.Cells[_rowId, 0].Value = item.wCompName;
                    _tempWS.Cells[_rowId, 1].Value = item.wAgentCode_Display;
                    _tempWS.Cells[_rowId, 2].Value = item.wAgentCName;
                    _tempWS.Cells[_rowId, 3].Value = item.wCurrCode;
                    _tempWS.Cells[_rowId, 4].Value = item.wType;
                    _tempWS.Cells[_rowId, 5].Value = item.wRolling / 10000;
                    _tempWS.Cells[_rowId, 6].Value = item.wSettleRolling / 10000;
                    _tempWS.Cells[_rowId, 7].Value = item.wAfterSettleRolling / 10000;
                    _rowId++;
                }
                return ExportExcelStream(__excel);

            } catch (Exception ex) {
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }
            return __streamArr;
        }
    }
}
