using System;
using System.Collections.Specialized;
using System.Linq;
using GemBox.Spreadsheet;
using RollsMary.Share.Resources;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share.Global.Constants;

namespace RollsMary.Data.Infos.Report {

    /// <summary>
    /// 105.BPlayConfirmSheet
    ///  Export105RptBPlayConfirmSheet
    /// </summary>
    public class ExRptBPlayConfirmSheet : BaseExcelReport, IExcelReport {

        public ExRptBPlayConfirmSheet(NameValueCollection valCollect) {
            __valCollect = valCollect;
        }

        public byte[] ExportExcelReport() {
            string pPrintAll = "N";

            if (__valCollect["pRefNo"] is string) pRefNo = __valCollect["pRefNo"].ToString();
            if (__valCollect["pPrintAll"] is string) pPrintAll = __valCollect["pPrintAll"];

            string _templatePath = __currDirectory + "ExcelTemplate\\RptBPlayConfirmSheet.xlsx";// Server.MapPath("~/ExcelTemplate/RptBPlayConfirmSheet.xlsx");

            try {
                //wcf start
                var rpt = new ReportInfo();
                GetRptBPlayConfirmSheetResult item = new GetRptBPlayConfirmSheetResult();

                item = rpt.GetRptBPlayConfirmSheet(pRefNo).FirstOrDefault();

                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _ws = __excel.Worksheets[0];

                int _startRow = 2;

                if (item != null) {
                    int _sBase = 10000;

                    #region 開局部份

                    _ws.Cells["A1"].Value = item.wGameSiteCName + Lang.txtConfirmSheet + "(" + (item.wCapitalType == "C" ? Lang.wCashBal : "MARKER") + ")";

                    _ws.Cells["B3"].Value = item.wRefNo;

                    _ws.Cells["D3"].Value = Lang.txtPrintDate;
                    _ws.Cells["E3"].Value = DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATEMINUTE);
                    _ws.Cells["D14"].Value = Lang.txtPrintDate;

                    _ws.Cells["B4"].Value = item.wAgentCode;
                    _ws.Cells["E4"].Value = item.wCName;

                    _ws.Cells["B5"].Value = item.wCurDateTime.ToString(ConstantString.STR_DATE);
                    _ws.Cells["E5"].Value = item.wCurDateTime.ToString("HH:mm");

                    _ws.Cells["B6"].Value = item.wCapital == 0 ? "" : ((double)(item.wCapital / _sBase)).ToString(ConstantString.STR_AMT_FORMAT) + Lang.global_txtTenk;
                    _ws.Cells["D6"].Value = item.wCustType == 'Y' ? item.wGameSiteCName + Lang.txtBPlayCustomer : "";
                    _ws.Cells["F6"].Value = item.wCustType == 'Y' ? Lang.txtStatusYes : "";

                    _ws.Cells["B7"].Value = item.wOpenBalanceRemark;

                    _ws.Cells["A8"].Value = item.wCapLimit == 'Y' ? Lang.txtCapLimitY : Lang.txtCapLimitN;
                    _ws.Cells["F8"].Value = item.wCapLimit == 'Y' ? "" :
                        (item.wCapLimitAmt / _sBase).ToString(ConstantString.STR_AMT_FORMAT)
                        //(item.wCapital == 0 ? "" : ((double)(item.wCapital * item.wRatio / 100 * 3 / _sBase)).ToString(ConstantString.STR_AMT_FORMAT)))
                        + Lang.global_txtTenk;

                    _ws.Cells["B9"].Value = item.wGuarantor;
                    _ws.Cells["F9"].Value = item.wHoldAmt == 0 ? "" : ((double)(item.wHoldAmt / _sBase)).ToString(ConstantString.STR_AMT_FORMAT) + Lang.global_txtTenk;

                    _ws.Cells["B10"].Value = item.wRatio == 0 ? "" : ((double)item.wRatio).ToString(ConstantString.STR_AMT_FORMAT) + "%";
                    _ws.Cells["D10"].Value = "";
                    if (item.wCapitalType == "I") {
                        switch (item.wParticipant) {
                            case 0:
                                _ws.Cells["D10"].Value = "";
                                break;

                            case 1:
                                _ws.Cells["D10"].Value = DbLang.wComp + " - " + item.wCompStr;
                                break;

                            case 2:
                                _ws.Cells["D10"].Value = Lang.global_txtAgentTypeShare + " " + item.wParticipantStr;
                                break;

                            default:
                                _ws.Cells["D10"].Value = DbLang.wComp + " - " + item.wCompStr + " + " + Lang.global_txtAgentTypeShare + " " + item.wParticipantStr;
                                break;
                        }
                    }

                    _ws.Cells["B11"].Value = item.wCommRate == 0 ? 0 : item.wCommRate;

                    #endregion 開局部份

                    #region 結算部份

                    if (pPrintAll == "Y") {
                        _ws.Cells["E14"].Value = DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATEMINUTE);

                        _ws.Cells["B15"].Value = ((DateTime)item.wSettleDateTime).ToString(ConstantString.STR_DATE);
                        _ws.Cells["E15"].Value = ((DateTime)item.wSettleDateTime).ToString("HH:mm");

                        _ws.Cells["B16"].Value = ((decimal)item.wRolling / _sBase).ToString(ConstantString.STR_AMT_FORMAT) + Lang.global_txtTenk;
                        _ws.Cells["B17"].Value = ((decimal)item.wCapitalCommission / _sBase).ToString(ConstantString.STR_AMT_FORMAT) + Lang.global_txtTenk;
                        _ws.Cells["B18"].Value = ((decimal)item.wTableCheckOutAmt / _sBase).ToString(ConstantString.STR_AMT_FORMAT) + Lang.global_txtTenk;

                        if (item.wWinLoss + item.wTips >= 0) {
                            //客上數
                            _ws.Cells["B19"].Value = (Math.Abs((decimal)item.wWinLoss + item.wTips) / _sBase).ToString(ConstantString.STR_AMT_FORMAT) + Lang.global_txtTenk;
                            _ws.Cells["B20"].Value = (Math.Abs((decimal)item.wCapitalWinLoss) / _sBase).ToString(ConstantString.STR_AMT_FORMAT) + Lang.global_txtTenk;
                            _ws.Cells["B21"].Value = (Math.Abs((decimal)item.wCapitalRealWinLoss) / _sBase).ToString(ConstantString.STR_AMT_FORMAT) + Lang.global_txtTenk;
                        }
                        else {
                            //客下數
                            _ws.Cells["E19"].Value = (Math.Abs((decimal)item.wWinLoss + item.wTips) / _sBase).ToString(ConstantString.STR_AMT_FORMAT) + Lang.global_txtTenk;
                            _ws.Cells["E20"].Value = (Math.Abs((decimal)item.wCapitalWinLoss) / _sBase).ToString(ConstantString.STR_AMT_FORMAT) + Lang.global_txtTenk;
                            _ws.Cells["E21"].Value = (Math.Abs((decimal)item.wCapitalRealWinLoss) / _sBase).ToString(ConstantString.STR_AMT_FORMAT) + Lang.global_txtTenk;
                        }

                        _ws.Cells["B24"].Value = item.wTipsStr;
                        _ws.Cells["B28"].Value = item.wRemark;
                    }

                    #endregion 結算部份
                }
                else {
                    _ws.Cells["A" + _startRow.ToString()].Value = Lang.txtMsgNoRecord;
                }

                return ExportExcelStream(__excel);
                // end wcf*/
            }
            catch (Exception ex) {
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }

            return __streamArr;
        }
    }
}