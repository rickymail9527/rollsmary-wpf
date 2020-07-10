using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Drawing;
using System.Linq;

namespace RollsMary.Data.Infos.Report.Store {

    /// <summary>
    /// 21. 存卡報表
    /// ExRptRollingCenterListReport
    /// </summary>
    public class ExRptRollingCenterListReport : BaseExcelReport, IExcelReport {

        public ExRptRollingCenterListReport(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
            string pRefNo = string.Empty;
            char? pStatus = null;
            char? pShowOutStanding = null;
            string pRefTranNo = string.Empty;
            string pSort = string.Empty;

            if (__valCollect["pLocation"] is string) pLocation = __valCollect["pLocation"].ToString();
            if (__valCollect["pCompNo"] is string) int.TryParse(__valCollect["pCompNo"].ToString(), out pCompNo);
            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pStartDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pStartDate"].ToString());
            if (__valCollect["pEndDate"] is string) pTDate = Utils.StringToDateTime(__valCollect["pEndDate"].ToString());
            if (__valCollect["pRefNo"] is string) pRefNo = __valCollect["pRefNo"].ToString();
            if (__valCollect["pStatus"] is string) pStatus = __valCollect["pStatus"].ToCharArray()[0];
            if (__valCollect["pShowOutStanding"] is string) pShowOutStanding = __valCollect["pShowOutStanding"].ToCharArray()[0];
            if (__valCollect["pCurrCode"] is string) pCurrCode = __valCollect["pCurrCode"].ToString();
            if (__valCollect["pRefTranNo"] is string) pRefTranNo = __valCollect["pRefTranNo"].ToString();
            if (__valCollect["pSort"] is string) pSort = __valCollect["pSort"].ToString();

            string _templatePath = __currDirectory + "ExcelTemplate\\RptRollingCenterListTemp.xlsx";
            var _info = new ReportInfo();
            try {
                string _langType = "rRollingCenterListReport";

                List<GetRptLangResult> _langLst = _info.GetRptLang(pLangCode, _langType);
                langDict = new Dictionary<string, string>();
                //AddLangDict
                AddLangDict("txtPrintDate", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtPrintDate", Lang.txtPrintDate));

                AddLangDict("txtTitle", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtTitle", Lang.typeROLLCENTERLST_Core, _langType));
                AddLangDict("txtNoRecord", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtNoRecord", Lang.txtMsgNoRecord));
                AddLangDict("txtAccountId", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAccountId", Lang.wAccountId));
                AddLangDict("txtCName", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCName", Lang.wCName));
                AddLangDict("txtRefNo", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtRefNo", Lang.txtQueryOrderNo));
                AddLangDict("txtCompName", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCompName", Lang.txtCompany));
                AddLangDict("txtCapital", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCapital", Lang.wCapital));
                AddLangDict("txtType", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtType", Lang.txtCapitalType));
                AddLangDict("txtRolling_10K", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtRolling_10K", Lang.wRolling_10K));
                AddLangDict("txtCurrName", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCurrName", Lang.global_txtCurrCode));
                AddLangDict("txtSettleCurrName", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtSettleCurrName", Lang.txtSettleCurrCode));
                AddLangDict("txtStatus", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtStatus", Lang.wStatus));
                AddLangDict("txtInDateTime", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtInDateTime", Lang.wInDateTime));
                AddLangDict("txtLastModifiedDateTime", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtLastModifiedDateTime", Lang.txtLastModifiedDateTime));

                AddLangDict("txtNoRecord", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtNoRecord", Lang.txtMsgNoRecord));

                AddLangDict("txtAgentCardCodeDisplay", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAgentCardCodeDisplay", Lang.global_txtAgentCardCodeDisplay));
                AddLangDict("txtUpdByLastCName", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtUpdByLastCName", Lang.wUpdByLastCName));

                List<GetRollingCenterLstResult> _lstMain = _info.GetRollingCenterLst(pAgentCodeIn, pLocation, pCompNo, pFDate, pTDate, pRefNo, pStatus, pShowOutStanding, Int32.MaxValue, 1, pCurrCode, pRefTranNo, pSort);
                Dictionary<string, List<GetRollingCenterDetailsLstResult>> _mapRollingCardSub = _info.GetRollingCenterDetailsLst(_lstMain.Select(r => new RollingCentreGuidModel() { wGuid = r.wBatchGuid }).ToList());

                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _ws = __excel.Worksheets[0];

                _ws.Cells["A1"].Value = langDict["txtTitle"];
                _ws.Cells["A2"].Value = langDict["txtPrintDate"];
                _ws.Cells["B2"].Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);

                _ws.Cells["A3"].Value = langDict["txtAccountId"];
                _ws.Cells["B3"].Value = langDict["txtCName"];
                _ws.Cells["C3"].Value = langDict["txtRefNo"];
                _ws.Cells["D3"].Value = langDict["txtCompName"];
                _ws.Cells["E3"].Value = langDict["txtCapital"];
                _ws.Cells["F3"].Value = langDict["txtType"];
                _ws.Cells["G3"].Value = langDict["txtRolling_10K"];
                _ws.Cells["H3"].Value = langDict["txtCurrName"];
                _ws.Cells["I3"].Value = langDict["txtSettleCurrName"];
                _ws.Cells["J3"].Value = langDict["txtStatus"];
                _ws.Cells["K3"].Value = langDict["txtInDateTime"];
                _ws.Cells["L3"].Value = langDict["txtLastModifiedDateTime"];

                if (!_lstMain.Any()) {
                    _ws.Cells["A4"].Value = langDict["txtNoRecord"];
                } else {
                    var compList = _info.GetRptCompanyList(null);
                    var currList = _info.GetCurrencyList(string.Empty);
                    var statusList = RollStatusOptLst.Options_Roll_ATA_Hdr;
                    int row = 3;
                    decimal denominator = (decimal)10000.0;
                    string zeroAmtValue = 0.ToString(ConstantString.STR_AMT_FORMAT);
                    List<GetRollingCenterDetailsLstResult> rollingCardSubList;
                    foreach (var item in _lstMain) {
                        row++;
                        _ws.Cells[$"A{row}"].Value = item.wAgentCode_Display;
                        _ws.Cells[$"B{row}"].Value = item.wCName;
                        _ws.Cells[$"C{row}"].Value = item.wRefNo;
                        _ws.Cells[$"D{row}"].Value = item.wCompNo == null ? null : compList.Where(r => r.wCompNo == item.wCompNo.Value).Select(r => r.wCName).FirstOrDefault();
                        _ws.Cells[$"E{row}"].Value = item.wRollingKey == null || item.wRollingKey == 0 ? zeroAmtValue : (item.wRollingKey.Value / denominator).ToString(ConstantString.STR_AMT_FORMAT);
                        _ws.Cells[$"F{row}"].Value = item.wType;
                        _ws.Cells[$"G{row}"].Value = item.wRolling == null || item.wRolling == 0 ? zeroAmtValue : (item.wRolling.Value / denominator).ToString(ConstantString.STR_AMT_FORMAT);
                        _ws.Cells[$"H{row}"].Value = item.wCurrCode == null ? null : currList.Where(r => r.wCurrCode.Equals(item.wCurrCode.ToString())).Select(r => r.wCName).FirstOrDefault();
                        _ws.Cells[$"I{row}"].Value = item.wSettleCurrCode == null ? null : currList.Where(r => r.wCurrCode.Equals(item.wSettleCurrCode.ToString())).Select(r => r.wCName).FirstOrDefault();
                        _ws.Cells[$"J{row}"].Value = item.wStatus == null ? null : statusList.Where(r => r.Key.Equals(item.wStatus.ToString())).Select(r => r.Title).FirstOrDefault();
                        _ws.Cells[$"K{row}"].Value = item.wInTime;
                        _ws.Cells[$"L{row}"].Value = item.wUpdDt?.ToString(ConstantString.STR_DATEMINUTE);

                        row++;
                        _ws.Cells[$"B{row}"].Value = langDict["txtAgentCardCodeDisplay"];
                        _ws.Cells[$"C{row}"].Value = langDict["txtCapital"];
                        _ws.Cells[$"D{row}"].Value = langDict["txtRolling_10K"];
                        _ws.Cells[$"E{row}"].Value = langDict["txtStatus"];
                        _ws.Cells[$"F{row}"].Value = langDict["txtInDateTime"];
                        _ws.Cells[$"G{row}"].Value = langDict["txtLastModifiedDateTime"];
                        _ws.Cells[$"H{row}"].Value = langDict["txtUpdByLastCName"];
                        _ws.Cells[$"B{row}"].Style.Font.Weight = ExcelFont.BoldWeight;
                        _ws.Cells[$"C{row}"].Style.Font.Weight = ExcelFont.BoldWeight;
                        _ws.Cells[$"D{row}"].Style.Font.Weight = ExcelFont.BoldWeight;
                        _ws.Cells[$"E{row}"].Style.Font.Weight = ExcelFont.BoldWeight;
                        _ws.Cells[$"F{row}"].Style.Font.Weight = ExcelFont.BoldWeight;
                        _ws.Cells[$"G{row}"].Style.Font.Weight = ExcelFont.BoldWeight;
                        _ws.Cells[$"H{row}"].Style.Font.Weight = ExcelFont.BoldWeight;
                        _ws.Cells[$"B{row}"].Style.Font.Name = "細明體";
                        _ws.Cells[$"C{row}"].Style.Font.Name = "細明體";
                        _ws.Cells[$"D{row}"].Style.Font.Name = "細明體";
                        _ws.Cells[$"E{row}"].Style.Font.Name = "細明體";
                        _ws.Cells[$"F{row}"].Style.Font.Name = "細明體";
                        _ws.Cells[$"G{row}"].Style.Font.Name = "細明體";
                        _ws.Cells[$"H{row}"].Style.Font.Name = "細明體";
                        _ws.Cells[$"B{row}"].Style.FillPattern.SetPattern(FillPatternStyle.Solid, Color.LightGray, Color.Empty);
                        _ws.Cells[$"C{row}"].Style.FillPattern.SetPattern(FillPatternStyle.Solid, Color.LightGray, Color.Empty);
                        _ws.Cells[$"D{row}"].Style.FillPattern.SetPattern(FillPatternStyle.Solid, Color.LightGray, Color.Empty);
                        _ws.Cells[$"E{row}"].Style.FillPattern.SetPattern(FillPatternStyle.Solid, Color.LightGray, Color.Empty);
                        _ws.Cells[$"F{row}"].Style.FillPattern.SetPattern(FillPatternStyle.Solid, Color.LightGray, Color.Empty);
                        _ws.Cells[$"G{row}"].Style.FillPattern.SetPattern(FillPatternStyle.Solid, Color.LightGray, Color.Empty);
                        _ws.Cells[$"H{row}"].Style.FillPattern.SetPattern(FillPatternStyle.Solid, Color.LightGray, Color.Empty);
                        _ws.Cells[$"B{row}"].Style.Borders.SetBorders(MultipleBorders.Top, SpreadsheetColor.FromName(ColorName.Accent1), LineStyle.Thin);
                        _ws.Cells[$"B{row}"].Style.Borders.SetBorders(MultipleBorders.Bottom, SpreadsheetColor.FromName(ColorName.Accent1), LineStyle.Thin);
                        _ws.Cells[$"C{row}"].Style.Borders.SetBorders(MultipleBorders.Top, SpreadsheetColor.FromName(ColorName.Accent1), LineStyle.Thin);
                        _ws.Cells[$"C{row}"].Style.Borders.SetBorders(MultipleBorders.Bottom, SpreadsheetColor.FromName(ColorName.Accent1), LineStyle.Thin);
                        _ws.Cells[$"D{row}"].Style.Borders.SetBorders(MultipleBorders.Top, SpreadsheetColor.FromName(ColorName.Accent1), LineStyle.Thin);
                        _ws.Cells[$"D{row}"].Style.Borders.SetBorders(MultipleBorders.Bottom, SpreadsheetColor.FromName(ColorName.Accent1), LineStyle.Thin);
                        _ws.Cells[$"E{row}"].Style.Borders.SetBorders(MultipleBorders.Top, SpreadsheetColor.FromName(ColorName.Accent1), LineStyle.Thin);
                        _ws.Cells[$"E{row}"].Style.Borders.SetBorders(MultipleBorders.Bottom, SpreadsheetColor.FromName(ColorName.Accent1), LineStyle.Thin);
                        _ws.Cells[$"F{row}"].Style.Borders.SetBorders(MultipleBorders.Top, SpreadsheetColor.FromName(ColorName.Accent1), LineStyle.Thin);
                        _ws.Cells[$"F{row}"].Style.Borders.SetBorders(MultipleBorders.Bottom, SpreadsheetColor.FromName(ColorName.Accent1), LineStyle.Thin);
                        _ws.Cells[$"G{row}"].Style.Borders.SetBorders(MultipleBorders.Top, SpreadsheetColor.FromName(ColorName.Accent1), LineStyle.Thin);
                        _ws.Cells[$"G{row}"].Style.Borders.SetBorders(MultipleBorders.Bottom, SpreadsheetColor.FromName(ColorName.Accent1), LineStyle.Thin);
                        _ws.Cells[$"H{row}"].Style.Borders.SetBorders(MultipleBorders.Top, SpreadsheetColor.FromName(ColorName.Accent1), LineStyle.Thin);
                        _ws.Cells[$"H{row}"].Style.Borders.SetBorders(MultipleBorders.Bottom, SpreadsheetColor.FromName(ColorName.Accent1), LineStyle.Thin);
                        if (_mapRollingCardSub.TryGetValue(item.wBatchGuid, out rollingCardSubList)) {
                            foreach (var itemCardSub in rollingCardSubList) {
                                row++;
                                _ws.Cells[$"B{row}"].Value = itemCardSub.wExchangeCardCode;
                                _ws.Cells[$"C{row}"].Value = itemCardSub.wRollingKey == null || itemCardSub.wRollingKey == 0 ? zeroAmtValue : (itemCardSub.wRollingKey.Value / denominator).ToString(ConstantString.STR_AMT_FORMAT);
                                _ws.Cells[$"D{row}"].Value = itemCardSub.wRolling == null || itemCardSub.wRolling == 0 ? zeroAmtValue : (itemCardSub.wRolling.Value / denominator).ToString(ConstantString.STR_AMT_FORMAT);
                                _ws.Cells[$"E{row}"].Value = itemCardSub.wStatus == null ? null : statusList.Where(r => r.Key.Equals(itemCardSub.wStatus.ToString())).Select(r => r.Title).FirstOrDefault();
                                _ws.Cells[$"F{row}"].Value = itemCardSub.wInDateTime;
                                _ws.Cells[$"G{row}"].Value = itemCardSub.wUpdDt;
                                _ws.Cells[$"H{row}"].Value = itemCardSub.wUpdBy;
                            }
                        }
                    }
                }
                return ExportExcelStream(__excel);
            } catch (Exception ex) {
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }

            return __streamArr;
        }
    }
}
