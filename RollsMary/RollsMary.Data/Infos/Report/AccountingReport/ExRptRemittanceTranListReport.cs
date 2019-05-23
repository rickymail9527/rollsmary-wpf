using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Drawing;
using System.Linq;

namespace RollsMary.Data.Infos.Report {
    /// <summary>
    /// 太陽城匯款報表
    /// </summary>
    public class ExRptRemittanceTranListReport : BaseExcelReport, IExcelReport {

        public ExRptRemittanceTranListReport(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pLangCode"] is string) pLangCode = __valCollect["pLangCode"].ToString();

            string _templatePath = __currDirectory + "ExcelTemplate\\RptRemittanceTranList.xlsx";

            try {

                ReportInfo _info = new ReportInfo();
                List<GetRptRemittanceTranListResult> _lst = _info.GetRptRemittanceTranList(pAgentCodeIn);

                __excel.LoadXlsx(_templatePath, XlsxOptions.None);
                ExcelWorksheet _tempWS = __excel.Worksheets[0];

                int _startRow = 5;
                int _currRow = _startRow;

                _tempWS.Cells["B2"].Value = __compMainName;
                _tempWS.Cells["D2"].Value = __compMainName;
                _tempWS.Cells["B3"].Value = __localDateTimeNow.ToString(ConstantString.STR_DATE);
                _tempWS.Cells["D3"].Value = __localDateTimeNow.ToString("HH:mm:ss");

                if (_lst != null && !_lst.Count.Equals(0)) {
                    foreach (GetRptRemittanceTranListResult item in _lst) {
                        _tempWS.Cells["A" + _currRow].Value = RemittanceTransTypeLst.Options.Where(q => q.Key == item.wTranType).Select(q => q.Title).FirstOrDefault();
                        _tempWS.Cells["B" + _currRow].Value = item.wCurDateTime;
                        _tempWS.Cells["C" + _currRow].Value = item.wLabel1Title;
                        _tempWS.Cells["C" + _currRow].Style.Font.Color = item.wLabel1TextColor != "" ? ColorTranslator.FromHtml(item.wLabel1TextColor) : Color.Black;
                        _tempWS.Cells["C" + _currRow].Style.FillPattern.SetSolid(item.wLabel1ColorA != "" ? ColorTranslator.FromHtml(item.wLabel1ColorA) : Color.White);
                        _tempWS.Cells["D" + _currRow].Value = item.wLabel2Title;
                        _tempWS.Cells["D" + _currRow].Style.Font.Color = item.wLabel2TextColor != "" ? ColorTranslator.FromHtml(item.wLabel2TextColor) : Color.Black;
                        _tempWS.Cells["D" + _currRow].Style.FillPattern.SetSolid(item.wLabel2ColorA != "" ? ColorTranslator.FromHtml(item.wLabel2ColorA) : Color.White);
                        _tempWS.Cells["E" + _currRow].Value = item.wLabel3Title;
                        _tempWS.Cells["E" + _currRow].Style.Font.Color = item.wLabel3TextColor != "" ? ColorTranslator.FromHtml(item.wLabel3TextColor) : Color.Black;
                        _tempWS.Cells["E" + _currRow].Style.FillPattern.SetSolid(item.wLabel3ColorA != "" ? ColorTranslator.FromHtml(item.wLabel3ColorA) : Color.White);
                        _tempWS.Cells["F" + _currRow].Value = item.wAgentCode_Display;
                        _tempWS.Cells["G" + _currRow].Value = item.wAgentCName;
                        _tempWS.Cells["H" + _currRow].Value = item.wStoreTitle;
                        _tempWS.Cells["I" + _currRow].Value = item.wLocationTitle;
                        _tempWS.Cells["J" + _currRow].Value = item.wFromCurrCName;
                        _tempWS.Cells["K" + _currRow].Value = item.wAmount / 10000;
                        _tempWS.Cells["L" + _currRow].Value = item.wFromFxRate;
                        _tempWS.Cells["M" + _currRow].Value = item.wFromFxRateDiv;
                        _tempWS.Cells["N" + _currRow].Value = item.wToCurrCName;
                        _tempWS.Cells["O" + _currRow].Value = item.wHandlingAmt / 10000;
                        _tempWS.Cells["P" + _currRow].Value = item.wTrasferredAmt / 10000;
                        _tempWS.Cells["Q" + _currRow].Value = item.wRemark;

                        _currRow++;
                    }

                    // AutoFit columns after writing all spreadsheet's data.
                    int columnCount = _tempWS.CalculateMaxUsedColumns();
                    for (int columnIndex = 0; columnIndex < columnCount; ++columnIndex)
                        _tempWS.Columns[columnIndex].AutoFit();
                }


                return ExportExcelStream(__excel);
            } catch (Exception ex) {
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }

            return __streamArr;
        }
    }
}
