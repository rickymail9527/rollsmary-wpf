using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Drawing;
using System.Linq;
using GemBox.Spreadsheet;
using RollsMary.Share.Resources;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share.Global.Constants;

namespace RollsMary.Data.Infos.Report {
    /// <summary>
    /// 87.ExportRptMthEndAdjustReportForAccount();
    ///  Export87RptMthEndAdjustReportForAccount_Simple
    /// </summary>

    public class ExRptMthEndAdjustReportForAccount : BaseExcelReport, IExcelReport {

        public ExRptMthEndAdjustReportForAccount(NameValueCollection valCollect) {
            __valCollect = valCollect;
            InitParam();
        }

        public byte[] ExportExcelReport() {
            string pParams = "";
            string pRateCheckList = "";
            string pIsTryRun = "N";
            if (__valCollect["pYearMth"] is string) pYearMth = __valCollect["pYearMth"].ToString();
            if (__valCollect["pParams"] is string) pParams = __valCollect["pParams"].ToString();
            if (__valCollect["pRateCheckList"] is string) pRateCheckList = __valCollect["pRateCheckList"].ToString();
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            if (__valCollect["pLocationGrp"] is string) pLocationGrp = __valCollect["pLocationGrp"].ToString();
            if (__valCollect["pIsTryRun"] is string) pIsTryRun = __valCollect["pIsTryRun"].ToString();

            try {
                ReportInfo _info = new ReportInfo();
                // -----------------------------------------------------------------------------------------------------------
                string _templateSettlePath = __currDirectory + "ExcelTemplate\\RptMthEndAdjustForAccount_Simple.xlsx";//Server.MapPath("~/ExcelTemplate/RptMthEndAdjustForAccount_Simple.xlsx");
                __excel.LoadXlsx(_templateSettlePath, XlsxOptions.None);

                ExcelWorksheet _sheet0;
                ExcelWorksheet _sheet1;
                string _locationGrp = "";
                int _CurWorksheets = 0;
                _locationGrp = pLocationGrp;
                string _sheet0Name = __excel.Worksheets[0].Name;
                string _sheet1Name = __excel.Worksheets[1].Name;
                List<GetCountryForReportResult> _locGrpLst = _info.GetCountryForReport(_locationGrp);
                // Skip location 卡卡灣
                var _CurLocGrplst = (from q in _locGrpLst
                                     where (q.wLocationGrp == _locationGrp || _locationGrp == "")
                                     select new {
                                         q.wLocationGrp,
                                         q.wTitle
                                     }).ToList();

                //loop for add sheets
                foreach (var _Curr in _CurLocGrplst) {
                    _sheet0 = __excel.Worksheets[0];
                    _sheet1 = __excel.Worksheets[1];
                    if (_CurWorksheets > 0) {
                        _sheet0 = __excel.Worksheets.AddCopy(_Curr.wTitle + "(" + _sheet0Name + ")", _sheet0);
                        _sheet1 = __excel.Worksheets.AddCopy(_Curr.wTitle + "(" + _sheet1Name + ")", _sheet1);
                    } else {
                        _sheet0.Name = _Curr.wTitle + "(" + _sheet0Name + ")";
                        _sheet1.Name = _Curr.wTitle + "(" + _sheet1Name + ")";
                    }
                    _CurWorksheets++;
                }
                // Reset Sheet number
                _CurWorksheets = 0;
                foreach (var _Curr in _CurLocGrplst) {
                    int _startRow = 7;
                    string[] _rateLst;
                    _locationGrp = _Curr.wLocationGrp;
                    _rateLst = pRateCheckList.Split(';').ToArray();
                    List<Data.DataContext.StaticSysContext.GetCompanyResult> _CurLocComplst = _info.GetRptCompanyList(0, _locationGrp, "A");
                    string _companyLst = "";
                    foreach (var _compRow in _CurLocComplst) {
                        _companyLst += _compRow.wShortName + "|";
                    }
                    string _rateCheckList = "";
                    foreach (var _rateRow in _rateLst) {
                        if (_companyLst.Contains(_rateRow.Split('|')[0]))
                            _rateCheckList += _rateRow.ToString() + ";";
                    }
                    if (_rateCheckList.Length > 0)
                        _rateCheckList = _rateCheckList.Substring(0, _rateCheckList.Length - 1);

                    // -----------------------------------------------------------------------------------------------------------
                    // 各館佣金差額表+差額明細表
                    //ExcelWorksheet _ws0 = __excel.Worksheets[0];
                    //ExcelWorksheet _ws1 = __excel.Worksheets[1];
                    ExcelWorksheet _ws0 = __excel.Worksheets[_CurWorksheets];
                    ExcelWorksheet _ws1 = __excel.Worksheets[_CurWorksheets + 1];
                    string _location = "";
                    char[] _ALChars = "".ToCharArray();
                    //_location = __wcf.GetVwCountry().Where(q => q.wLocationGrp == pLocationGrp).FirstOrDefault().wTitle ?? "";
                    _location = _info.GetCountryForReport(_locationGrp).FirstOrDefault().wTitle ?? "";
                    if (pParams.Contains("4")) {
                        List<spqCheckMthEndCommBalResult> _lstForChkMthEndCommBal = new List<spqCheckMthEndCommBalResult>();
                        _lstForChkMthEndCommBal = _info.GetCheckMthEndCommBal(pYearMth, _rateCheckList, pLineGrp, _locationGrp, pIsTryRun).ToList();
                        int _rowNum = _startRow;
                        string _rowNumStr = _rowNum.ToString();

                        if (_lstForChkMthEndCommBal.Where(w => w.wReportType == "rCompCommDiffSummary").Count() > 0) {
                            _ALChars = "FGHIJKLMNOPQRSTUV".ToCharArray();
                            _ws0.Cells["B3"].Value = pYearMth + (pIsTryRun == "Y" ? "(" + Lang.txtDisplayTryRun + ")" : "");
                            _ws0.Cells["B4"].Value = _location;//__compMainName;
                            _ws0.Cells["K3"].Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);
                            _ws0.Cells["I3"].Value = __compMainName;//_location;
                            _ws0.Cells["A5"].Value = _rateCheckList;
                            foreach (var _row in _lstForChkMthEndCommBal.Where(w => w.wReportType == "rCompCommDiffSummary").OrderBy(q => q.wRid)) {
                                _ws0.Cells["A" + _rowNumStr].Value = _row.wCS_CompNo;
                                _ws0.Cells["B" + _rowNumStr].Value = _row.WCS_CName;
                                _ws0.Cells["C" + _rowNumStr].Value = (_row.wShowType == "" ? "A" : _row.wShowType) + (_row.wCustType == 'Y' ? "," + Lang.txtNonDoubleIdentity : "");
                                _ws0.Cells["D" + _rowNumStr].Value = _row.wChipCode + "," + _row.wPlayTypeName;
                                _ws0.Cells["E" + _rowNumStr].Value = _row.wCurr;
                                _ws0.Cells["F" + _rowNumStr].Value = _row.wCommSettleCurrCode;
                                _ws0.Cells["G" + _rowNumStr].Value = _row.wCS_TotRoll;
                                _ws0.Cells["H" + _rowNumStr].Value = _row.wCS_TotComm;
                                _ws0.Cells["I" + _rowNumStr].Value = _row.wCS_CommExDiff;

                                //_ws0.Cells["I" + _rowNumStr].Value = _row.wCS_TotSpecCommDiff;//OP#23116, 優化月結前調整報表分拆特批佣資料
                                _ws0.Cells["J" + _rowNumStr].Value = _row.wCS_TotHoldSpecCommDiff;
                                _ws0.Cells["K" + _rowNumStr].Value = _row.wCS_TotExpireSpecCommDiff;
                                _ws0.Cells["L" + _rowNumStr].Value = _row.wCS_DiffRateComm;
                                _ws0.Cells["M" + _rowNumStr].Value = _row.wCS_TotDefComm;
                                _ws0.Cells["N" + _rowNumStr].Value = _row.wCS_CommDiff;

                                // Drink
                                _ws0.Cells["O" + _rowNumStr].Value = _row.wCS_TotDrink;
                                _ws0.Cells["P" + _rowNumStr].Value = _row.wCS_DrinkDiff;
                                _ws0.Cells["Q" + _rowNumStr].Value = _row.wCS_TotDefDrink;
                                _ws0.Cells["R" + _rowNumStr].Value = _row.wCS_DiffRateDrink;

                                // Rewards
                                _ws0.Cells["S" + _rowNumStr].Value = _row.wCS_TotRewards;
                                _ws0.Cells["T" + _rowNumStr].Value = _row.wCS_RewardsDiff;
                                _ws0.Cells["U" + _rowNumStr].Value = _row.wCS_TotDefRewards;
                                _ws0.Cells["V" + _rowNumStr].Value = _row.wCS_DiffRateRewards;

                                //--------------------------------
                                foreach (char _c in _ALChars) {
                                    _ws0.Cells[_c + _rowNumStr].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                                    _ws0.Cells[_c + _rowNumStr].Style.NumberFormat = "#,##0;-#,##0";
                                }
                                //--------------------------------
                                _rowNum++;
                                _rowNumStr = _rowNum.ToString();
                            }
                            if (!_info.IsManilaLocationGrp(_locationGrp)) {
                                _ws0.Columns["D"].Hidden = true;
                            }
                            // Sum Total Amount
                            CellRange crr = _ws0.Rows[_rowNum - 1].Cells;
                            crr["A"].Value = Lang.txtSum + ":";
                            foreach (char _c in _ALChars) {
                                crr[_c.ToString()].Formula = String.Format("=SUM(" + _c + "{0}:" + _c + "{1})", _startRow, _rowNum - 1);
                                crr[_c.ToString()].Style.NumberFormat = "#,##0;-#,##0";
                                crr[_c.ToString()].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                            }
                        } else {
                            _ws0.Cells["A" + _startRow.ToString()].Value = Lang.txtMsgNoRecord;
                            _ws0.Cells["B3"].Value = pYearMth + (pIsTryRun == "Y" ? "(" + Lang.txtDisplayTryRun + ")" : "");
                            _ws0.Cells["B4"].Value = _location;
                            _ws0.Cells["M3"].Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);
                            _ws0.Cells["K3"].Value = __compMainName;
                        }

                        if (_lstForChkMthEndCommBal.Where(w => w.wReportType == "rRate_DiffList" || w.wReportType == "rComm_DiffList").Count() > 0) {
                            _rowNum = _startRow;
                            _rowNumStr = _rowNum.ToString();
                            _ALChars = "HIJKLMNOP".ToCharArray();
                            _ws1.Cells["B3"].Value = pYearMth + (pIsTryRun == "Y" ? "(" + Lang.txtDisplayTryRun + ")" : "");
                            _ws1.Cells["K3"].Value = __compMainName;
                            _ws1.Cells["M3"].Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);
                            _ws1.Cells["B4"].Value = _location;
                            _ws1.Cells["A5"].Value = _rateCheckList;

                            //*************************************************************************************************************
                            // rRate_DiffList
                            _ws1.Cells["A" + _rowNumStr].Value = Lang.txtDiffRateComm;
                            _ws1.Cells["A" + _rowNumStr].Style.FillPattern.SetSolid(Color.LightGreen);
                            _ws1.Cells["B" + _rowNumStr].Style.FillPattern.SetSolid(Color.LightGreen);
                            _rowNum++;
                            _rowNumStr = _rowNum.ToString();
                            foreach (var _row in _lstForChkMthEndCommBal.Where(w => w.wReportType == "rRate_DiffList").OrderBy(q => q.wRid)) {
                                _ws1.Cells["A" + _rowNumStr].Value = _row.wCName;
                                _ws1.Cells["B" + _rowNumStr].Value = _row.wAgentCode_Old;
                                _ws1.Cells["C" + _rowNumStr].Value = _row.wAgentCode;
                                _ws1.Cells["D" + _rowNumStr].Value = _row.wRollTypeDesc;
                                _ws1.Cells["E" + _rowNumStr].Value = (_row.wShowType == "" ? "A" : _row.wShowType) + (_row.wCustType == 'Y' ? "," + Lang.txtNonDoubleIdentity : "");
                                _ws1.Cells["F" + _rowNumStr].Value = _row.wChipCode + "," + _row.wPlayTypeName;
                                _ws1.Cells["G" + _rowNumStr].Value = _row.wCurr;
                                _ws1.Cells["H" + _rowNumStr].Value = _row.wCommSettleCurrCode;
                                _ws1.Cells["I" + _rowNumStr].Value = _row.wRolling;
                                _ws1.Cells["J" + _rowNumStr].Value = _row.wCommRate;
                                _ws1.Cells["K" + _rowNumStr].Value = _row.wDefCommRate;
                                _ws1.Cells["L" + _rowNumStr].Value = _row.wComm;
                                _ws1.Cells["M" + _rowNumStr].Value = _row.wDefComm;
                                //_ws1.Cells["M" + _rowNumStr].Value = _row.wSpecCommDiff;//OP#23116, 優化月結前調整報表分拆特批佣資料
                                _ws1.Cells["N" + _rowNumStr].Value = _row.wHoldSpecCommDiff;
                                _ws1.Cells["O" + _rowNumStr].Value = _row.wExpireSpecCommDiff;
                                _ws1.Cells["P" + _rowNumStr].Value = _row.wCommDiff;

                                // Drink
                                _ws1.Cells["Q" + _rowNumStr].Value = _row.wDrinkRate;
                                _ws1.Cells["R" + _rowNumStr].Value = _row.wDefDrinkRate;
                                _ws1.Cells["S" + _rowNumStr].Value = _row.wDrink;
                                _ws1.Cells["T" + _rowNumStr].Value = _row.wDefDrink;
                                _ws1.Cells["U" + _rowNumStr].Value = _row.wDrinkDiff;

                                // Rewards
                                _ws1.Cells["V" + _rowNumStr].Value = _row.wRewardsRate;
                                _ws1.Cells["W" + _rowNumStr].Value = _row.wDefRewardsRate;
                                _ws1.Cells["X" + _rowNumStr].Value = _row.wRewards;
                                _ws1.Cells["Y" + _rowNumStr].Value = _row.wDefRewards;
                                _ws1.Cells["Z" + _rowNumStr].Value = _row.wRewardsDiff;
                                //--------------------------------
                                foreach (char _c in _ALChars) {
                                    _ws1.Cells[_c + _rowNumStr].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                                    _ws1.Cells[_c + _rowNumStr].Style.NumberFormat = "#,##0;-#,##0";
                                }
                                //--------------------------------
                                _rowNum++;
                                _rowNumStr = _rowNum.ToString();
                            }

                            // Sum Total Amount
                            CellRange crr = _ws1.Rows[_rowNum - 1].Cells;
                            crr["A"].Value = Lang.txtSum + ":";
                            foreach (char _c in "P".ToCharArray()) {
                                crr[_c.ToString()].Formula = String.Format("=SUM(" + _c + "{0}:" + _c + "{1})", _startRow, _rowNum - 1);
                                crr[_c.ToString()].Style.NumberFormat = "#,##0;-#,##0";
                                crr[_c.ToString()].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                            }
                            foreach (char _c in "U".ToCharArray()) {
                                crr[_c.ToString()].Formula = String.Format("=SUM(" + _c + "{0}:" + _c + "{1})", _startRow, _rowNum - 1);
                                crr[_c.ToString()].Style.NumberFormat = "#,##0;-#,##0";
                                crr[_c.ToString()].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                            }
                            foreach (char _c in "Z".ToCharArray()) {
                                crr[_c.ToString()].Formula = String.Format("=SUM(" + _c + "{0}:" + _c + "{1})", _startRow, _rowNum - 1);
                                crr[_c.ToString()].Style.NumberFormat = "#,##0;-#,##0";
                                crr[_c.ToString()].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                            }

                            //*************************************************************************************************************
                            // rComm_DiffList
                            _rowNum += 2;
                            int _startRow_p2 = _rowNum;
                            _rowNumStr = _rowNum.ToString();
                            _ws1.Cells["A" + _rowNumStr].Value = Lang.txtCommDiff;
                            _ws1.Cells["A" + _rowNumStr].Style.FillPattern.SetSolid(Color.LightGreen);
                            _ws1.Cells["B" + _rowNumStr].Style.FillPattern.SetSolid(Color.LightGreen);
                            _rowNum++;
                            _rowNumStr = _rowNum.ToString();
                            foreach (var _row in _lstForChkMthEndCommBal.Where(w => w.wReportType == "rComm_DiffList").OrderBy(q => q.wRid)) {

                                _ws1.Cells["A" + _rowNumStr].Value = _row.wCName;
                                _ws1.Cells["B" + _rowNumStr].Value = _row.wAgentCode_Old;
                                _ws1.Cells["C" + _rowNumStr].Value = _row.wAgentCode;
                                _ws1.Cells["D" + _rowNumStr].Value = _row.wRollTypeDesc;
                                _ws1.Cells["E" + _rowNumStr].Value = (_row.wShowType == "" ? "A" : _row.wShowType) + (_row.wCustType == 'Y' ? "," + Lang.txtNonDoubleIdentity : "");
                                _ws1.Cells["F" + _rowNumStr].Value = _row.wChipCode + "," + _row.wPlayTypeName;
                                _ws1.Cells["G" + _rowNumStr].Value = _row.wCurr;
                                _ws1.Cells["H" + _rowNumStr].Value = _row.wCommSettleCurrCode;
                                _ws1.Cells["I" + _rowNumStr].Value = _row.wRolling;
                                _ws1.Cells["J" + _rowNumStr].Value = _row.wCommRate;
                                _ws1.Cells["K" + _rowNumStr].Value = _row.wDefCommRate;
                                _ws1.Cells["L" + _rowNumStr].Value = _row.wComm;
                                _ws1.Cells["M" + _rowNumStr].Value = _row.wDefComm;
                                //_ws1.Cells["M" + _rowNumStr].Value = _row.wSpecCommDiff;
                                _ws1.Cells["N" + _rowNumStr].Value = _row.wHoldSpecCommDiff;
                                _ws1.Cells["O" + _rowNumStr].Value = _row.wExpireSpecCommDiff;
                                _ws1.Cells["P" + _rowNumStr].Value = _row.wCommDiff;

                                // Drink
                                _ws1.Cells["Q" + _rowNumStr].Value = _row.wDrinkRate;
                                _ws1.Cells["R" + _rowNumStr].Value = _row.wDefDrinkRate;
                                _ws1.Cells["S" + _rowNumStr].Value = _row.wDrink;
                                _ws1.Cells["T" + _rowNumStr].Value = _row.wDefDrink;
                                _ws1.Cells["U" + _rowNumStr].Value = _row.wDrinkDiff;

                                // Rewards
                                _ws1.Cells["V" + _rowNumStr].Value = _row.wRewardsRate;
                                _ws1.Cells["W" + _rowNumStr].Value = _row.wDefRewardsRate;
                                _ws1.Cells["X" + _rowNumStr].Value = _row.wRewards;
                                _ws1.Cells["Y" + _rowNumStr].Value = _row.wDefRewards;
                                _ws1.Cells["Z" + _rowNumStr].Value = _row.wRewardsDiff;
                                //--------------------------------
                                foreach (char _c in _ALChars) {
                                    _ws1.Cells[_c + _rowNumStr].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                                    _ws1.Cells[_c + _rowNumStr].Style.NumberFormat = "#,##0;-#,##0";
                                }
                                //--------------------------------
                                _rowNum++;
                                _rowNumStr = _rowNum.ToString();
                            }

                            // Sum Total Amount
                            CellRange crr_p2 = _ws1.Rows[_rowNum - 1].Cells;
                            crr_p2["A"].Value = Lang.txtSum + ":";
                            foreach (char _c in "P".ToCharArray()) {
                                crr_p2[_c.ToString()].Formula = String.Format("=SUM(" + _c + "{0}:" + _c + "{1})", _startRow_p2, _rowNum - 1);
                                crr_p2[_c.ToString()].Style.NumberFormat = "#,##0;-#,##0";
                                crr_p2[_c.ToString()].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                            }
                            foreach (char _c in "U".ToCharArray()) {
                                crr_p2[_c.ToString()].Formula = String.Format("=SUM(" + _c + "{0}:" + _c + "{1})", _startRow_p2, _rowNum - 1);
                                crr_p2[_c.ToString()].Style.NumberFormat = "#,##0;-#,##0";
                                crr_p2[_c.ToString()].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                            }
                            foreach (char _c in "Z".ToCharArray()) {
                                crr_p2[_c.ToString()].Formula = String.Format("=SUM(" + _c + "{0}:" + _c + "{1})", _startRow_p2, _rowNum - 1);
                                crr_p2[_c.ToString()].Style.NumberFormat = "#,##0;-#,##0";
                                crr_p2[_c.ToString()].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                            }
                            if (!_info.IsManilaLocationGrp(_locationGrp)) {
                                _ws1.Columns["F"].Hidden = true;
                            }
                        } else {
                            _ws1.Cells["A" + _startRow.ToString()].Value = Lang.txtMsgNoRecord;
                            _ws1.Cells["B3"].Value = pYearMth + (pIsTryRun == "Y" ? "(" + Lang.txtDisplayTryRun + ")" : "");
                            _ws1.Cells["B4"].Value = _location;
                            _ws1.Cells["M3"].Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);
                            _ws1.Cells["K3"].Value = __compMainName;
                        }
                    }
                    _CurWorksheets += 2;
                }
                // -----------------------------------------------------------------------------------------------------------
                return ExportExcelStream(__excel);
            } catch (Exception ex) {
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }

            return __streamArr;
        }
    }
}