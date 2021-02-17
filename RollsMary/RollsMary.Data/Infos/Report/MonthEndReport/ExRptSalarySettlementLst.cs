using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Drawing;
using System.Linq;

namespace RollsMary.Data.Infos.Report {

    /// <summary>
    /// 2.出糧總報表
    /// Export2AtRptSalarySettlementLst
    /// </summary>
    public class ExRptSalarySettlementLst : BaseExcelReport, IExcelReport {

        public ExRptSalarySettlementLst(NameValueCollection valCollect) {
            __valCollect = valCollect;
            InitParam();
        }

        public byte[] ExportExcelReport() {
            string pTryRunMode = "";
            decimal pGlobalPointFxRate = 1;
            decimal pFxRate_ForeignToHKD = 1;
            //
            if (__valCollect["pCompNo"] is string) int.TryParse(__valCollect["pCompNo"].ToString(), out pCompNo);
            if (__valCollect["pYearMth"] is string) pYearMth = __valCollect["pYearMth"].ToString();
            if (__valCollect["pAgentCodeIns"] is string) pAgentCodeIns = __valCollect["pAgentCodeIns"].ToString();
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            if (__valCollect["pUpdBy"] is string) pUpdBy = __valCollect["pUpdBy"].ToString();
            if (__valCollect["pRecSave"] is string) pRecSave = __valCollect["pRecSave"].ToString();
            if (__valCollect["pTryRunMode"] is string) pTryRunMode = __valCollect["pTryRunMode"].ToString();
            if (__valCollect["pLocationGrp"] is string) pLocationGrp = __valCollect["pLocationGrp"].ToString();
            if (__valCollect["pGlobalPointFxRate"] is string) if (!Decimal.TryParse(__valCollect["pGlobalPointFxRate"].ToString(), out pGlobalPointFxRate)) pGlobalPointFxRate = 1;
            if (__valCollect["pFxRate_ForeignToHKD"] is string) if (!Decimal.TryParse(__valCollect["pFxRate_ForeignToHKD"].ToString(), out pFxRate_ForeignToHKD)) pFxRate_ForeignToHKD = 1;

            Int64 _pUpdBy = 0;

            Int64.TryParse(pUpdBy, out _pUpdBy);
            //*wcf start
            //pCompNo = 10;
            //pYearMth = "201206";
            //pAgentCodeIns = "1000000158";
            ReportInfo _info = new ReportInfo();
            spqGetMthEndInfo_SHRResult _item = new spqGetMthEndInfo_SHRResult();
            //List<mCompany> _compLst = __wcf.GetMCompany().Where(q => q.wCompNo != 30 && q.wCompNo != 35).OrderBy(q => q.wCompNo).ToList();
            // mCompany _comp = _compLst.Where(q => q.wCompNo == pCompNo).FirstOrDefault();
            //mUsr _usr = _wcf.GetMUsrByRowID(Convert.ToInt64(pUpdBy)).FirstOrDefault();

            //AtRptSalarySummary rptSalarySummary = new AtRptSalarySummary();

            //_wcf.Add_ErrorLog(pCompNo, pCompNo, "GetMthEndInfo", "pYearMth:" + pYearMth + " ,pAgentCodeIn: ,pLineGrp:" + pLineGrp +
            //                  " ,pTranType:H ,pIsSummary:Y" + " ,pCreateRec:" + pRecSave);
            //List<spqGetMthEndInfo_SHRResult> _monthEndLst = new List<spqGetMthEndInfo_SHRResult>();

            List<SetMthEndInfoResult> _monthEndLst = new List<SetMthEndInfoResult>();
            List<SetMthEndInfoResult> _monthEndLstAll = new List<SetMthEndInfoResult>();
            List<GetMthEndInfo_ReportResult> _mthEndInfoLst = new List<GetMthEndInfo_ReportResult>();
            List<GetMthEndInfo_ReportResult> _mthEndInfoLstAll = new List<GetMthEndInfo_ReportResult>();
            //var _agent = __wcf.GetMAgentByCodeIn(pAgentCodeIns);
            var _agent = _info.GetRptAgentList(pAgentCodeIns, "");
            string _Path = "";

            //Use new template
            if (string.Compare(pYearMth, "201604") >= 0) {
                _Path = __currDirectory + "ExcelTemplate\\AtRptSalarysettlementlstTempV2.xlsx";

                __excel.LoadXlsx(_Path, XlsxOptions.None);
                ExcelWorksheet _sheet = __excel.Worksheets[0];

                string _locationGrp = "";
                int _CurWorksheets = 0;
                _locationGrp = pLocationGrp;
                List<GetCountryForReportResult> _locGrpLst = _info.GetCountryForReport(_locationGrp);
                // Skip location 卡卡灣
                var _CurLocGrplst = (from q in _locGrpLst
                                     where (q.wLocationGrp != "philip01" && (q.wLocationGrp == _locationGrp || _locationGrp == "" || _locationGrp.ToUpper() == "ALL"))
                                     select new {
                                         q.wLocationGrp,
                                         q.wTitle
                                     }).ToList();

                //loop for add sheets
                foreach (var _Curr in _CurLocGrplst) {
                    _sheet = __excel.Worksheets[0];
                    if (_CurWorksheets > 0) {
                        _sheet = __excel.Worksheets.AddCopy(string.IsNullOrWhiteSpace(_Curr.wTitle) ? "NIL" : _Curr.wTitle, _sheet);
                    } else {
                        _sheet.Name = string.IsNullOrWhiteSpace(_Curr.wTitle) ? "NIL" : _Curr.wTitle;
                    }
                    _CurWorksheets++;
                }

                _mthEndInfoLstAll = _info.GetMthEndInfo_Report(pYearMth, pAgentCodeIns, pLineGrp, pTryRunMode, pLocationGrp);

                // Reset Sheet number
                _CurWorksheets = 0;
                foreach (var _Curr in _CurLocGrplst) {
                    _locationGrp = _Curr.wLocationGrp;

                    _mthEndInfoLst = _mthEndInfoLstAll.Where(q => q.wLocationGrp == _locationGrp).OrderBy(q => q.wAgentCode).ToList();


                    try {
                        _sheet = __excel.Worksheets[_CurWorksheets];
                        int _sBase = 10000;
                        _sheet.Cells["A1"].Value = String.Format("{0}" + Lang.typeCompAll + "{1}" + Lang.wYear + "{2}" + Lang.txtSalaryTitleEnd, __compGroupName, pYearMth.Substring(0, 4), pYearMth.Substring(4, 2));
                        if (pTryRunMode == "1") {
                            _sheet.Cells["A1"].Value = _sheet.Cells["A1"].Value + " (" + Lang.txtForPreview + ")";
                        }

                        _sheet.Cells["W2"].Value = Lang.txtPrintDate + ": " + __localDateTimeNow.ToString("yyyy-MM-dd HH:mm ");
                        _sheet.Cells["U2"].Value = Lang.txtPrintLocation + ": " + __compMainName;

                        CellStyle __commStyle = new CellStyle();
                        __commStyle.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                        __commStyle.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                        CellStyle __bottomBorder = new CellStyle();
                        __bottomBorder.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                        __bottomBorder.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                        int _startRow = 4;
                        int _endRow = _startRow;
                        //
                        if (_mthEndInfoLst.Count > 0) {

                            List<GetSettleTranDtlSumResult> _dataCommLst = _info.GetSettleTranDtlSum(pYearMth, "", "", _locationGrp, pLineGrp, (pTryRunMode == "1" ? "Y" : ""), "H_Paid").ToList();

                            int currCommCount = _dataCommLst.GroupBy(p => new { p.wCurrCode }).Count();

                            List<GetSettleTranDtlSumByTypeResult> _dtlSumLst = _info.GetSettleTranDtlSumByType(pYearMth, "", pAgentCodeIns, _locationGrp, pLineGrp, (pTryRunMode == "1" ? "Y" : "")).ToList();

                            int currImpPointCount = _dtlSumLst.Where(q => q.wPoint > 0 && q.wTranType == "H_ImpPoint").GroupBy(p => new { p.wCurrCode, p.wRelateLocationGrp }).Count();
                            int currExpPointCount = _dtlSumLst.Where(q => q.wPoint > 0 && q.wTranType == "H_ExpPoint").GroupBy(p => new { p.wCurrCode, p.wRelateLocationGrp }).Count();
                            int currImpCommCount = _dtlSumLst.Where(q => q.wComm > 0 && q.wTranType == "H_ImpComm").GroupBy(p => new { p.wCurrCode, p.wRelateLocationGrp }).Count();
                            int currExpCommCount = _dtlSumLst.Where(q => q.wComm > 0 && q.wTranType == "H_ExpComm").GroupBy(p => new { p.wCurrCode, p.wRelateLocationGrp }).Count();

                            List<GetRptSalary_SettleTranIOUSpecialCommResult> _dtlSpecialCommLst = _info.GetRptSalary_SettleTranIOUSpecialComm(pYearMth, pAgentCodeIns, pLineGrp, _locationGrp, (pTryRunMode == "1" ? "Y" : "")).ToList();
                            int currHoldSpecialCommCount = _dtlSpecialCommLst.Where(q => q.wSpecialComm > 0 && q.wRecType == "HOLD_COMM").GroupBy(p => new { p.wCurrCode }).Count();
                            int currBfSpecialCommCount = _dtlSpecialCommLst.Where(q => q.wSpecialComm > 0 && q.wRecType == "BF_COMM").GroupBy(p => new { p.wCurrCode }).Count();
                            int currExpireSpecialCommCount = _dtlSpecialCommLst.Where(q => q.wSpecialComm > 0 && q.wRecType == "EXPIRE_COMM").GroupBy(p => new { p.wCurrCode }).Count();
                            int currBfExpireSpecialCommCount = _dtlSpecialCommLst.Where(q => q.wSpecialComm > 0 && q.wRecType == "BF_EXPIRE_COMM").GroupBy(p => new { p.wCurrCode }).Count();

                            //_sheet.Columns[40].InsertCopy(currCommCount, _sheet.Columns[40]);
                            int _reCord = 42;
                            for (int i = 0; i < currCommCount; i++) {
                                _sheet.Cells[3, _reCord].Value = _sheet.Cells["AO4"].Value;
                                _reCord += 1;
                            }
                            int _iStartCol = 42;
                            int _iCol = 41;
                            foreach (var _data in _dataCommLst.GroupBy(p => new { p.wCurrCode }).Select(a => a.First())) {
                                _sheet.Cells[3, _iCol + 1].Value = Lang.txtCutoffTotal + "(" + _data.wCurrCode + ")";
                                _sheet.Columns[_iCol + 1].AutoFit();
                                _sheet.Columns[_iCol + 1].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                                _iCol++;
                            }

                            // 保留佣金差額
                            foreach (var _data in _dtlSpecialCommLst.Where(q => q.wSpecialComm > 0 && q.wRecType == "HOLD_COMM").GroupBy(p => new { p.wCurrCode }).Select(a => a.First())) {
                                _sheet.Cells[3, _iCol + 1].Value = Lang.txtHoldSpecialComm + "(" + _data.wCurrCode + ")";
                                _sheet.Columns[_iCol + 1].AutoFit();
                                _sheet.Columns[_iCol + 1].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                                _iCol++;
                            }

                            // 前佣金差額
                            foreach (var _data in _dtlSpecialCommLst.Where(q => q.wSpecialComm > 0 && q.wRecType == "BF_COMM").GroupBy(p => new { p.wCurrCode }).Select(a => a.First())) {
                                _sheet.Cells[3, _iCol + 1].Value = Lang.txtBfSpecialComm + "(" + _data.wCurrCode + ")";
                                _sheet.Columns[_iCol + 1].AutoFit();
                                _sheet.Columns[_iCol + 1].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                                _iCol++;
                            }

                            // 過期佣金差額
                            foreach (var _data in _dtlSpecialCommLst.Where(q => q.wSpecialComm > 0 && q.wRecType == "EXPIRE_COMM").GroupBy(p => new { p.wCurrCode }).Select(a => a.First())) {
                                _sheet.Cells[3, _iCol + 1].Value = Lang.txtExpireSpecialComm + "(" + _data.wCurrCode + ")";
                                _sheet.Columns[_iCol + 1].AutoFit();
                                _sheet.Columns[_iCol + 1].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                                _iCol++;
                            }

                            // 前過期佣金差額
                            foreach (var _data in _dtlSpecialCommLst.Where(q => q.wSpecialComm > 0 && q.wRecType == "BF_EXPIRE_COMM").GroupBy(p => new { p.wCurrCode }).Select(a => a.First())) {
                                _sheet.Cells[3, _iCol + 1].Value = Lang.txtBfExpireSpecialComm + "(" + _data.wCurrCode + ")";
                                _sheet.Columns[_iCol + 1].AutoFit();
                                _sheet.Columns[_iCol + 1].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                                _iCol++;
                            }

                            // Create Import Point Title
                            foreach (var _data in _dtlSumLst.Where(q => q.wPoint > 0 && q.wTranType == "H_ImpPoint").GroupBy(p => new { p.wCurrCode, p.wRelateLocationGrp }).Select(a => a.First())) {
                                _sheet.Cells[3, _iCol + 1].Value = Lang.btnImport + "(" + _data.wCurrCode + ")" + Lang.txtPoint + Lang.txtFr + "(" + _data.wRelateLocation + ")";
                                _iCol++;
                            }

                            // Create Export Point Title
                            foreach (var _data in _dtlSumLst.Where(q => q.wPoint > 0 && q.wTranType == "H_ExpPoint").GroupBy(p => new { p.wCurrCode, p.wRelateLocationGrp }).Select(a => a.First())) {
                                _sheet.Cells[3, _iCol + 1].Value = Lang.btnExport + "(" + _data.wCurrCode + ")" + Lang.txtPoint + Lang.global_txtTo + "(" + _data.wRelateLocation + ")";
                                _iCol++;
                            }

                            // Create Import Comm Title
                            foreach (var _data in _dtlSumLst.Where(q => q.wComm > 0 && q.wTranType == "H_ImpComm").GroupBy(p => new { p.wCurrCode, p.wRelateLocationGrp }).Select(a => a.First())) {
                                _sheet.Cells[3, _iCol + 1].Value = Lang.btnImport + "(" + _data.wCurrCode + ")" + Lang.txtCommission + Lang.txtFr + "(" + _data.wRelateLocation + ")";
                                _iCol++;
                            }

                            // Create Export Comm Title
                            foreach (var _data in _dtlSumLst.Where(q => q.wComm > 0 && q.wTranType == "H_ExpComm").GroupBy(p => new { p.wCurrCode, p.wRelateLocationGrp }).Select(a => a.First())) {
                                _sheet.Cells[3, _iCol + 1].Value = Lang.btnExport + "(" + _data.wCurrCode + ")" + Lang.txtCommission + Lang.global_txtTo + "(" + _data.wRelateLocation + ")";
                                _iCol++;
                            }

                            _iCol = _iStartCol;

                            foreach (var _rec in _mthEndInfoLst) {
                                CellRange cr = _sheet.Rows[_endRow++].Cells;
                                cr["A"].Value = _rec.wAgentCode_Display;
                                cr["B"].Value = _rec.wAgentCName;
                                cr["C"].Value = _rec.wC_Roll / _sBase;
                                cr["D"].Value = _rec.wC_Comm;
                                cr["E"].Value = _rec.wMI_Roll / _sBase;
                                cr["F"].Value = _rec.wMI_Comm;
                                cr["G"].Value = _rec.wS_Roll / _sBase;
                                cr["H"].Value = _rec.wS_Comm;
                                cr["I"].Value = _rec.wI_Roll / _sBase;
                                cr["J"].Value = _rec.wI_Comm;
                                cr["K"].Value = _rec.wCI_Roll / _sBase;
                                cr["L"].Value = _rec.wCI_Comm;
                                //總佣金
                                cr["M"].Value = _rec.wC_Comm + _rec.wMI_Comm + _rec.wS_Comm + _rec.wI_Comm + _rec.wCI_Comm;
                                //禮遇金
                                cr["N"].Value = _rec.wRewards_Comm;
                                cr["O"].Value = _rec.wCurPointAmt_Share;
                                cr["P"].Value = _rec.wCurPointAmt_NonShare;
                                cr["Q"].Value = _rec.wBonusPointAmt;
                                cr["R"].Value = _rec.wMthIntPointAmt;
                                cr["S"].Value = _rec.wCurTotDrink;
                                cr["T"].Value = _rec.wLineGrp + "線";
                                cr["U"].Value = _rec.wBFPointAmt_Share;
                                cr["V"].Value = _rec.wBFPointAmt_NonShare;
                                cr["W"].Value = _rec.wBFDrink;
                                cr["X"].Value = _rec.wUsedPointAmt_Share;
                                cr["Y"].Value = _rec.wUsedPointAmt_NonShare;
                                cr["Z"].Value = _rec.wUsedBonusPointAmt;

                                cr["AA"].Value = _rec.wUsedMthIntPointAmt;
                                cr["AB"].Value = _rec.wCurTotExp;
                                cr["AC"].Value = _rec.wCurTotExp_Card;
                                cr["AD"].Value = _rec.wDrinkRemain;
                                cr["AE"].Value = _rec.wExpRemain;
                                cr["AF"].Value = _rec.wBFExp;
                                cr["AG"].Value = _rec.wBFExpDeduct;
                                cr["AH"].Value = _rec.wDrinkToCash;
                                cr["AI"].Value = _rec.wDrinkToCashPoint;
                                cr["AJ"].Value = _rec.wDrinkToCashComm;
                                cr["AK"].Value = _rec.wDrinkToCashRate;
                                cr["AL"].Value = _rec.wAdditionalFeeOrg;
                                cr["AM"].Value = _rec.wAdditionalFeeDeduct;
                                cr["AN"].Value = _rec.wBFPenalty;
                                cr["AO"].Value = _rec.wPenaltyDeduct;
                                cr["AP"].Value = _rec.wCurTotDrinkRemain_Share;
                                cr["AQ"].Value = _rec.wCurTotDrinkRemain_NonShare;

                                if (_locationGrp == "mac01") {
                                    _sheet.Columns["AR"].Hidden = true;
                                }
                                cr["AR"].Value = (_rec.wCommissionCutoffHKD == null) ? "" : "Y";

                                for (int i = 0; i <= currCommCount - 1; i++) {
                                    foreach (var _data in _dataCommLst.GroupBy(p => new { p.wCurrCode }).Select(a => a.First())) {
                                        if (_sheet.Cells[3, i + _iStartCol].Value.ToString() == Lang.txtCutoffTotal + "(" + _data.wCurrCode + ")") {
                                            _sheet.Cells[_endRow - 1, i + _iStartCol].Value = _dataCommLst.Where(q => q.wAgentCodeIn == _rec.wAgentCodeIn && q.wLocationGrp == _rec.wLocationGrp
                                                                                                                    && q.wCurrCode == _data.wCurrCode).Sum(q => q.wComm);
                                        }
                                    }
                                }

                                _iCol = _iStartCol + currCommCount;

                                for (int i = 0; i <= currHoldSpecialCommCount - 1; i++) {
                                    foreach (var _data in _dtlSpecialCommLst.Where(q => q.wSpecialComm > 0 && q.wRecType == "HOLD_COMM").GroupBy(p => new { p.wCurrCode }).Select(a => a.First())) {
                                        if (_sheet.Cells[3, i + _iCol].Value.ToString() == Lang.txtHoldSpecialComm + "(" + _data.wCurrCode + ")") {
                                            _sheet.Cells[_endRow - 1, i + _iCol].Value = _dtlSpecialCommLst.Where(q => q.wAgentCodeIn == _rec.wAgentCodeIn && q.wLocationGrp == _rec.wLocationGrp && q.wRecType == "HOLD_COMM" && q.wCurrCode == _data.wCurrCode).Sum(q => q.wSpecialComm ?? 0);
                                        }
                                    }
                                }

                                _iCol += currHoldSpecialCommCount;

                                for (int i = 0; i <= currBfSpecialCommCount - 1; i++) {
                                    foreach (var _data in _dtlSpecialCommLst.Where(q => q.wSpecialComm > 0 && q.wRecType == "BF_COMM").GroupBy(p => new { p.wCurrCode }).Select(a => a.First())) {
                                        if (_sheet.Cells[3, i + _iCol].Value.ToString() == Lang.txtBfSpecialComm + "(" + _data.wCurrCode + ")") {
                                            _sheet.Cells[_endRow - 1, i + _iCol].Value = _dtlSpecialCommLst.Where(q => q.wAgentCodeIn == _rec.wAgentCodeIn && q.wLocationGrp == _rec.wLocationGrp && q.wRecType == "BF_COMM" && q.wCurrCode == _data.wCurrCode).Sum(q => q.wSpecialComm ?? 0);
                                        }
                                    }
                                }

                                _iCol += currBfSpecialCommCount;

                                for (int i = 0; i <= currExpireSpecialCommCount - 1; i++) {
                                    foreach (var _data in _dtlSpecialCommLst.Where(q => q.wSpecialComm > 0 && q.wRecType == "EXPIRE_COMM").GroupBy(p => new { p.wCurrCode }).Select(a => a.First())) {
                                        if (_sheet.Cells[3, i + _iCol].Value.ToString() == Lang.txtExpireSpecialComm + "(" + _data.wCurrCode + ")") {
                                            _sheet.Cells[_endRow - 1, i + _iCol].Value = _dtlSpecialCommLst.Where(q => q.wAgentCodeIn == _rec.wAgentCodeIn && q.wLocationGrp == _rec.wLocationGrp && q.wRecType == "EXPIRE_COMM" && q.wCurrCode == _data.wCurrCode).Sum(q => q.wSpecialComm ?? 0);
                                        }
                                    }
                                }

                                _iCol += currExpireSpecialCommCount;
                                for (int i = 0; i <= currBfExpireSpecialCommCount - 1; i++) {
                                    foreach (var _data in _dtlSpecialCommLst.Where(q => q.wSpecialComm > 0 && q.wRecType == "BF_EXPIRE_COMM").GroupBy(p => new { p.wCurrCode }).Select(a => a.First())) {
                                        if (_sheet.Cells[3, i + _iCol].Value.ToString() == Lang.txtBfExpireSpecialComm + "(" + _data.wCurrCode + ")") {
                                            _sheet.Cells[_endRow - 1, i + _iCol].Value = _dtlSpecialCommLst.Where(q => q.wAgentCodeIn == _rec.wAgentCodeIn && q.wLocationGrp == _rec.wLocationGrp && q.wRecType == "BF_EXPIRE_COMM" && q.wCurrCode == _data.wCurrCode).Sum(q => q.wSpecialComm ?? 0);
                                        }
                                    }
                                }

                                _iCol += currBfExpireSpecialCommCount;
                                for (int i = 0; i <= currImpPointCount - 1; i++) {
                                    foreach (var _data in _dtlSumLst.Where(q => q.wPoint > 0 && q.wTranType == "H_ImpPoint").GroupBy(p => new { p.wCurrCode, p.wRelateLocationGrp }).Select(a => a.First())) {
                                        if (_sheet.Cells[3, i + _iCol].Value.ToString() == Lang.btnImport + "(" + _data.wCurrCode + ")" + Lang.txtPoint + Lang.txtFr + "(" + _data.wRelateLocation + ")") {
                                            _sheet.Cells[_endRow - 1, i + _iCol].Value = _dtlSumLst.Where(q => q.wAgentCodeIn == _rec.wAgentCodeIn && q.wLocationGrp == _rec.wLocationGrp && q.wRelateLocationGrp == _data.wRelateLocationGrp && q.wTranType == "H_ImpPoint" && q.wCurrCode == _data.wCurrCode).Sum(q => q.wPoint);
                                        }
                                    }
                                }

                                _iCol += currImpPointCount;
                                for (int i = 0; i <= currExpPointCount - 1; i++) {
                                    foreach (var _data in _dtlSumLst.Where(q => q.wPoint > 0 && q.wTranType == "H_ExpPoint").GroupBy(p => new { p.wCurrCode, p.wRelateLocationGrp }).Select(a => a.First())) {
                                        if (_sheet.Cells[3, i + _iCol].Value.ToString() == Lang.btnExport + "(" + _data.wCurrCode + ")" + Lang.txtPoint + Lang.global_txtTo + "(" + _data.wRelateLocation + ")") {
                                            _sheet.Cells[_endRow - 1, i + _iCol].Value = _dtlSumLst.Where(q => q.wAgentCodeIn == _rec.wAgentCodeIn && q.wLocationGrp == _rec.wLocationGrp && q.wRelateLocationGrp == _data.wRelateLocationGrp && q.wTranType == "H_ExpPoint" && q.wCurrCode == _data.wCurrCode).Sum(q => q.wPoint);
                                        }
                                    }
                                }

                                _iCol += currExpPointCount;
                                for (int i = 0; i <= currImpCommCount - 1; i++) {
                                    foreach (var _data in _dtlSumLst.Where(q => q.wComm > 0 && q.wTranType == "H_ImpComm").GroupBy(p => new { p.wCurrCode, p.wRelateLocationGrp }).Select(a => a.First())) {
                                        if (_sheet.Cells[3, i + _iCol].Value.ToString() == Lang.btnImport + "(" + _data.wCurrCode + ")" + Lang.txtCommission + Lang.txtFr + "(" + _data.wRelateLocation + ")") {
                                            _sheet.Cells[_endRow - 1, i + _iCol].Value = _dtlSumLst.Where(q => q.wAgentCodeIn == _rec.wAgentCodeIn && q.wLocationGrp == _rec.wLocationGrp && q.wRelateLocationGrp == _data.wRelateLocationGrp && q.wTranType == "H_ImpComm" && q.wCurrCode == _data.wCurrCode).Sum(q => q.wComm);
                                        }
                                    }
                                }

                                _iCol += currImpCommCount;
                                for (int i = 0; i <= currExpCommCount - 1; i++) {
                                    foreach (var _data in _dtlSumLst.Where(q => q.wComm > 0 && q.wTranType == "H_ExpComm").GroupBy(p => new { p.wCurrCode, p.wRelateLocationGrp }).Select(a => a.First())) {
                                        if (_sheet.Cells[3, i + _iCol].Value.ToString() == Lang.btnExport + "(" + _data.wCurrCode + ")" + Lang.txtCommission + Lang.global_txtTo + "(" + _data.wRelateLocation + ")") {
                                            _sheet.Cells[_endRow - 1, i + _iCol].Value = _dtlSumLst.Where(q => q.wAgentCodeIn == _rec.wAgentCodeIn && q.wLocationGrp == _rec.wLocationGrp && q.wRelateLocationGrp == _data.wRelateLocationGrp && q.wTranType == "H_ExpComm" && q.wCurrCode == _data.wCurrCode).Sum(q => q.wComm);
                                        }
                                    }
                                }

                            }
                        } else {
                            _sheet.Cells["A" + _startRow.ToString()].Value = Lang.txtMsgNoRecord;
                        }
                    } catch (Exception ex) {
                        AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
                    }
                    _CurWorksheets++;
                }

            } else {
                //Old template
                _Path = __currDirectory + "ExcelTemplate\\AtRptSalarysettlementlstTemp.xlsx";// Server.MapPath("~/ExcelTemplate/AtRptSalarysettlementlstTemp.xlsx");

                __excel.LoadXlsx(_Path, XlsxOptions.None);
                ExcelWorksheet _sheet = __excel.Worksheets[0];

                string _locationGrp = "";
                int _CurWorksheets = 0;
                _locationGrp = pLocationGrp;
                List<GetCountryForReportResult> _locGrpLst = _info.GetCountryForReport(_locationGrp);
                // Skip location 卡卡灣
                var _CurLocGrplst = (from q in _locGrpLst
                                     where (q.wLocationGrp != "philip01" && (q.wLocationGrp == _locationGrp || _locationGrp == "" || _locationGrp.ToUpper() == "ALL"))
                                     select new {
                                         q.wLocationGrp,
                                         q.wTitle
                                     }).ToList();

                //loop for add sheets
                foreach (var _Curr in _CurLocGrplst) {
                    _sheet = __excel.Worksheets[0];
                    if (_CurWorksheets > 0) {
                        _sheet = __excel.Worksheets.AddCopy(string.IsNullOrWhiteSpace(_Curr.wTitle) ? "NIL" : _Curr.wTitle, _sheet);
                    } else {
                        _sheet.Name = string.IsNullOrWhiteSpace(_Curr.wTitle) ? "NIL" : _Curr.wTitle;
                    }
                    _CurWorksheets++;
                }

                //SHR mode
                if (pAgentCodeIns != "" && pRecSave == "N" && _agent.FirstOrDefault().wAgentLevel == 1) {
                    //List<spqGetMthEndInfoResult> _monthEndSHRLst = new List<spqGetMthEndInfoResult>();
                    try {
                        var list = _info.GetMthEndInfo_SHR(pCompNo, pYearMth, pAgentCodeIns, pLineGrp, "H", "Y", pRecSave, pLocationGrp, pTryRunMode, _pUpdBy).OrderBy(q => q.wAgentCode).ToList();
                        _monthEndLstAll = CovertTo_spqGetMthEndInfo_SHRResult(list);
                    } catch (Exception ex) {
                        AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
                    }
                    //CopyClassProperties(_monthEndSHRLst, _monthEndLst);
                    //_monthEndLst = AcsUtils.CloneObject(_monthEndSHRLst);
                } else {
                    try {
                        _monthEndLstAll = _info.GetMthEndInfo(pCompNo, pYearMth, pAgentCodeIns, pLineGrp, "H", "Y", pRecSave, pTryRunMode, pLocationGrp, pGlobalPointFxRate, pFxRate_ForeignToHKD, _pUpdBy, "")
                                                 .OrderBy(q => q.wAgentCode).ToList();
                    } catch (Exception ex) {
                        AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
                        //SysUtil.WriteEvtLog("error", "ExcelExport-rSalarySettlementLst GetMthEndInfo", ex);
                    }
                }
                // Reset Sheet number
                _CurWorksheets = 0;
                foreach (var _Curr in _CurLocGrplst) {
                    _locationGrp = _Curr.wLocationGrp;
                    //SHR mode
                    if (pAgentCodeIns != "" && pRecSave == "N" && _agent.FirstOrDefault().wAgentLevel == 1) {
                        _monthEndLst = _monthEndLstAll.Where(q => q.wCompNo != 30 && q.wCompNo != 35 && q.wLocationGrp == _locationGrp).OrderBy(q => q.wAgentCode).ToList();
                    } else {
                        _monthEndLst = _monthEndLstAll.Where(q => q.wLocationGrp == _locationGrp).OrderBy(q => q.wAgentCode).ToList();
                    }

                    //List<spqGetMthEndInfoResult> _monthEndLst = new List<spqGetMthEndInfoResult>();
                    //foreach (mCompany _c in _compLst)
                    //{
                    //    List<spqGetMthEndInfoResult> _tmp = _wcf.GetMthEndInfoHeader(_c.wCompNo, pYearMth, "", pLineGrp).ToList();
                    //    _monthEndLst.AddRange(_tmp);
                    //}
                    try {
                        _sheet = __excel.Worksheets[_CurWorksheets];
                        int _sBase = 10000;
                        _sheet.Cells["A1"].Value = String.Format("{0}" + Lang.typeCompAll + "{1}" + Lang.wYear + "{2}" + Lang.txtSalaryTitleEnd, __compGroupName, pYearMth.Substring(0, 4), pYearMth.Substring(4, 2));
                        if (pTryRunMode == "1") {
                            _sheet.Cells["A1"].Value = _sheet.Cells["A1"].Value + " (" + Lang.txtForPreview + ")";
                        }
                        ////_sheet.Cells["B2"].Value = _monthEndLst.FirstOrDefault().wAgentCode;
                        //_sheet.Cells["V2"].Value += DateTime.Now.ToString(ConstantString.STR_DATEMINUTE);
                        _sheet.Cells["W2"].Value = Lang.txtPrintDate + ": " + __localDateTimeNow.ToString("yyyy-MM-dd HH:mm ");
                        _sheet.Cells["U2"].Value = Lang.txtPrintLocation + ": " + __compMainName;

                        CellStyle __commStyle = new CellStyle();
                        __commStyle.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                        __commStyle.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);
                        CellStyle __bottomBorder = new CellStyle();
                        __bottomBorder.Borders.SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Thin);
                        __bottomBorder.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                        int _startRow = 4;
                        int _endRow = _startRow;
                        //
                        if (_monthEndLst.Count > 0) {

                            // List<GetSettleTranDtlSumResult> _dataPointLst = _info.GetSettleTranDtlSum(pYearMth, "", "", _locationGrp, pLineGrp, (pTryRunMode == "1" ? "Y" : ""), "H_ImpPoint").ToList();

                            List<GetSettleTranDtlSumResult> _dataCommLst = _info.GetSettleTranDtlSum(pYearMth, "", "", _locationGrp, pLineGrp, (pTryRunMode == "1" ? "Y" : ""), "H_Paid").ToList();

                            int currCommCount = _dataCommLst.GroupBy(p => new { p.wCurrCode }).Count();
                            //  int currPointCount = _dataPointLst.GroupBy(p => new { p.wCurrCode }).Count();
                            List<GetSettleTranDtlSumByTypeResult> _dtlSumLst = _info.GetSettleTranDtlSumByType(pYearMth, "", pAgentCodeIns, _locationGrp, pLineGrp, (pTryRunMode == "1" ? "Y" : "")).ToList();


                            int currImpPointCount = _dtlSumLst.Where(q => q.wPoint > 0 && q.wTranType == "H_ImpPoint").GroupBy(p => new { p.wCurrCode, p.wRelateLocationGrp }).Count();
                            int currExpPointCount = _dtlSumLst.Where(q => q.wPoint > 0 && q.wTranType == "H_ExpPoint").GroupBy(p => new { p.wCurrCode, p.wRelateLocationGrp }).Count();
                            int currImpCommCount = _dtlSumLst.Where(q => q.wComm > 0 && q.wTranType == "H_ImpComm").GroupBy(p => new { p.wCurrCode, p.wRelateLocationGrp }).Count();
                            int currExpCommCount = _dtlSumLst.Where(q => q.wComm > 0 && q.wTranType == "H_ExpComm").GroupBy(p => new { p.wCurrCode, p.wRelateLocationGrp }).Count();

                            //_ws.Rows[_row - 1].InsertCopy(1, _subTotalEr);
                            // _sheet.Columns[25].InsertCopy(currCommCount, _sheet.Columns[25]);
                            int _reCord = 26;
                            for (int i = 0; i < currCommCount; i++) {
                                _sheet.Cells[3, _reCord].Value = _sheet.Cells["Z4"].Value;
                                _reCord += 1;
                            }
                            int _iStartCol = 26;
                            int _iCol = 25;
                            foreach (var _data in _dataCommLst.GroupBy(p => new { p.wCurrCode }).Select(a => a.First())) {
                                _sheet.Cells[3, _iCol + 1].Value = Lang.txtCutoffTotal + "(" + _data.wCurrCode + ")";
                                _iCol++;
                            }

                            // Create Import Point Title
                            foreach (var _data in _dtlSumLst.Where(q => q.wPoint > 0 && q.wTranType == "H_ImpPoint").GroupBy(p => new { p.wCurrCode, p.wRelateLocationGrp }).Select(a => a.First())) {
                                _sheet.Cells[3, _iCol + 1].Value = Lang.btnImport + "(" + _data.wCurrCode + ")" + Lang.txtPoint + Lang.txtFr + "(" + _data.wRelateLocation + ")";
                                _iCol++;
                            }

                            // Create Export Point Title
                            foreach (var _data in _dtlSumLst.Where(q => q.wPoint > 0 && q.wTranType == "H_ExpPoint").GroupBy(p => new { p.wCurrCode, p.wRelateLocationGrp }).Select(a => a.First())) {
                                _sheet.Cells[3, _iCol + 1].Value = Lang.btnExport + "(" + _data.wCurrCode + ")" + Lang.txtPoint + Lang.global_txtTo + "(" + _data.wRelateLocation + ")";
                                _iCol++;
                            }

                            // Create Import Comm Title
                            foreach (var _data in _dtlSumLst.Where(q => q.wComm > 0 && q.wTranType == "H_ImpComm").GroupBy(p => new { p.wCurrCode, p.wRelateLocationGrp }).Select(a => a.First())) {
                                _sheet.Cells[3, _iCol + 1].Value = Lang.btnImport + "(" + _data.wCurrCode + ")" + Lang.txtCommission + Lang.txtFr + "(" + _data.wRelateLocation + ")";
                                _iCol++;
                            }

                            // Create Export Comm Title
                            foreach (var _data in _dtlSumLst.Where(q => q.wComm > 0 && q.wTranType == "H_ExpComm").GroupBy(p => new { p.wCurrCode, p.wRelateLocationGrp }).Select(a => a.First())) {
                                _sheet.Cells[3, _iCol + 1].Value = Lang.btnExport + "(" + _data.wCurrCode + ")" + Lang.txtCommission + Lang.global_txtTo + "(" + _data.wRelateLocation + ")";
                                _iCol++;
                            }

                            _iCol = _iStartCol;

                            foreach (var _rec in _monthEndLst) {
                                CellRange cr = _sheet.Rows[_endRow++].Cells;
                                cr["A"].Value = _rec.wAgentCode_Display;
                                //cr["A"].Value = _rec.wAgentCode;
                                cr["B"].Value = _rec.wAgentCName;
                                //b wC_Roll
                                cr["C"].Value = _rec.wC_Roll / _sBase;
                                //c wC_Comm
                                cr["D"].Value = _rec.wC_Comm;
                                //b wMI_Roll
                                cr["E"].Value = _rec.wMI_Roll / _sBase;
                                //c wMI_Comm
                                cr["F"].Value = _rec.wMI_Comm;
                                //d  wS_Roll
                                cr["G"].Value = _rec.wS_Roll / _sBase;
                                //e wS_Comm
                                cr["H"].Value = _rec.wS_Comm;
                                //f wI_Roll
                                cr["I"].Value = _rec.wI_Roll / _sBase;
                                //g wI_Comm 
                                cr["J"].Value = _rec.wI_Comm;
                                //h  wCI_Roll 公司U轉碼

                                cr["K"].Value = _rec.wCI_Roll / _sBase;
                                //i   wCI_Comm
                                cr["L"].Value = _rec.wCI_Comm;
                                //j wCurTotDrink
                                cr["M"].Value = _rec.wCurTotDrink;
                                //k  wBFDrink
                                cr["N"].Value = _rec.wBFDrink;
                                //l wCurTotExp
                                cr["O"].Value = _rec.wCurTotExp;
                                //M wCurTotExp_Card
                                cr["P"].Value = _rec.wCurTotExp_Card;
                                //N wDrinkRemain
                                cr["Q"].Value = _rec.wDrinkRemain;
                                //O   wExpRemain  超額消費
                                cr["R"].Value = _rec.wExpRemain;

                                //o  wBFExp
                                cr["S"].Value = _rec.wBFExp;
                                //p  wBFExpDeduct
                                cr["T"].Value = _rec.wBFExpDeduct;
                                //q  wDrinkToCash
                                cr["U"].Value = _rec.wDrinkToCash;
                                //r  wBFPenalty
                                cr["V"].Value = _rec.wBFPenalty;
                                //s wPenaltyDeduct
                                cr["W"].Value = _rec.wPenaltyDeduct;
                                //t  wCommissionCutoff
                                cr["X"].Value = _rec.wCurTotDrinkRemain_Share;
                                cr["Y"].Value = _rec.wCurTotDrinkRemain_NonShare;
                                // Show column 澳門結算
                                if (_locationGrp == "mac01") {
                                    _sheet.Columns["Z"].Hidden = true;
                                }
                                cr["Z"].Value = (_rec.wCommissionCutoffHKD == null) ? "" : "Y";

                                for (int i = 0; i <= currCommCount - 1; i++) {
                                    foreach (var _data in _dataCommLst.GroupBy(p => new { p.wCurrCode }).Select(a => a.First())) {
                                        if (_sheet.Cells[3, i + _iStartCol].Value.ToString() == Lang.txtCutoffTotal + "(" + _data.wCurrCode + ")") {
                                            _sheet.Cells[_endRow - 1, i + _iStartCol].Value = _dataCommLst.Where(q => q.wAgentCodeIn == _rec.wAgentCodeIn && q.wLocationGrp == _rec.wLocationGrp
                                                                                                                    && q.wCurrCode == _data.wCurrCode).Sum(q => q.wComm);
                                        }
                                    }
                                }

                                _iCol = _iStartCol + currCommCount;
                                for (int i = 0; i <= currImpPointCount - 1; i++) {
                                    foreach (var _data in _dtlSumLst.Where(q => q.wPoint > 0 && q.wTranType == "H_ImpPoint").GroupBy(p => new { p.wCurrCode, p.wRelateLocationGrp }).Select(a => a.First())) {
                                        if (_sheet.Cells[3, i + _iCol].Value.ToString() == Lang.btnImport + "(" + _data.wCurrCode + ")" + Lang.txtPoint + Lang.txtFr + "(" + _data.wRelateLocation + ")") {
                                            _sheet.Cells[_endRow - 1, i + _iCol].Value = _dtlSumLst.Where(q => q.wAgentCodeIn == _rec.wAgentCodeIn && q.wLocationGrp == _rec.wLocationGrp && q.wRelateLocationGrp == _data.wRelateLocationGrp && q.wTranType == "H_ImpPoint" && q.wCurrCode == _data.wCurrCode).Sum(q => q.wPoint);
                                        }
                                    }
                                }

                                _iCol += currImpPointCount;
                                for (int i = 0; i <= currExpPointCount - 1; i++) {
                                    foreach (var _data in _dtlSumLst.Where(q => q.wPoint > 0 && q.wTranType == "H_ExpPoint").GroupBy(p => new { p.wCurrCode, p.wRelateLocationGrp }).Select(a => a.First())) {
                                        if (_sheet.Cells[3, i + _iCol].Value.ToString() == Lang.btnExport + "(" + _data.wCurrCode + ")" + Lang.txtPoint + Lang.global_txtTo + "(" + _data.wRelateLocation + ")") {
                                            _sheet.Cells[_endRow - 1, i + _iCol].Value = _dtlSumLst.Where(q => q.wAgentCodeIn == _rec.wAgentCodeIn && q.wLocationGrp == _rec.wLocationGrp && q.wRelateLocationGrp == _data.wRelateLocationGrp && q.wTranType == "H_ExpPoint" && q.wCurrCode == _data.wCurrCode).Sum(q => q.wPoint);
                                        }
                                    }
                                }

                                _iCol += currExpPointCount;
                                for (int i = 0; i <= currImpCommCount - 1; i++) {
                                    foreach (var _data in _dtlSumLst.Where(q => q.wComm > 0 && q.wTranType == "H_ImpComm").GroupBy(p => new { p.wCurrCode, p.wRelateLocationGrp }).Select(a => a.First())) {
                                        if (_sheet.Cells[3, i + _iCol].Value.ToString() == Lang.btnImport + "(" + _data.wCurrCode + ")" + Lang.txtCommission + Lang.txtFr + "(" + _data.wRelateLocation + ")") {
                                            _sheet.Cells[_endRow - 1, i + _iCol].Value = _dtlSumLst.Where(q => q.wAgentCodeIn == _rec.wAgentCodeIn && q.wLocationGrp == _rec.wLocationGrp && q.wRelateLocationGrp == _data.wRelateLocationGrp && q.wTranType == "H_ImpComm" && q.wCurrCode == _data.wCurrCode).Sum(q => q.wComm);
                                        }
                                    }
                                }

                                _iCol += currImpCommCount;
                                for (int i = 0; i <= currExpCommCount - 1; i++) {
                                    foreach (var _data in _dtlSumLst.Where(q => q.wComm > 0 && q.wTranType == "H_ExpComm").GroupBy(p => new { p.wCurrCode, p.wRelateLocationGrp }).Select(a => a.First())) {
                                        if (_sheet.Cells[3, i + _iCol].Value.ToString() == Lang.btnExport + "(" + _data.wCurrCode + ")" + Lang.txtCommission + Lang.global_txtTo + "(" + _data.wRelateLocation + ")") {
                                            _sheet.Cells[_endRow - 1, i + _iCol].Value = _dtlSumLst.Where(q => q.wAgentCodeIn == _rec.wAgentCodeIn && q.wLocationGrp == _rec.wLocationGrp && q.wRelateLocationGrp == _data.wRelateLocationGrp && q.wTranType == "H_ExpComm" && q.wCurrCode == _data.wCurrCode).Sum(q => q.wComm);
                                        }
                                    }
                                }

                            }
                        } else {
                            _sheet.Cells["A" + _startRow.ToString()].Value = Lang.txtMsgNoRecord;
                        }
                    } catch (Exception ex) {
                        AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
                    }
                    _CurWorksheets++;
                }
            }
            return ExportExcelStream(__excel);
        }

        public List<SetMthEndInfoResult> CovertTo_spqGetMthEndInfo_SHRResult(List<spqGetMthEndInfo_SHRResult> list) {
            if (list == null) return null;
            var q = from e in list
                    select new SetMthEndInfoResult() {
                        wAgentCode_Display = e.wAgentCode_Display,
                        wAgentCName = e.wAgentCName,
                        wC_Roll = e.wC_Roll,
                        wC_Comm = e.wC_Comm,
                        wS_Roll = e.wS_Roll,
                        wS_Comm = e.wS_Comm,
                        wI_Roll = e.wI_Roll,
                        wI_Comm = e.wI_Comm,
                        wCI_Roll = e.wCI_Roll,
                        wCI_Comm = e.wCI_Comm,
                        wMI_Roll = e.wMI_Roll,
                        wMI_Comm = e.wMI_Comm,
                        wCurTotDrink = e.wCurTotDrink,
                        wBFDrink = e.wBFDrink,
                        wCurTotExp = e.wCurTotExp,
                        wCurTotExp_Card = e.wCurTotExp_Card,
                        wDrinkRemain = e.wDrinkRemain,
                        wExpRemain = e.wExpRemain,
                        wBFExp = e.wBFExp,
                        wBFExpDeduct = e.wBFExpDeduct,
                        wDrinkToCash = e.wDrinkToCash,
                        wBFPenalty = e.wBFPenalty,
                        wPenaltyDeduct = e.wPenaltyDeduct,
                        wCurTotDrinkRemain_Share = e.wCurTotDrinkRemain_Share ?? 0,
                        wCurTotDrinkRemain_NonShare = e.wCurTotDrinkRemain_NonShare ?? 0,
                        wCommissionCutoff = e.wCommissionCutoff,
                        wCommissionCutoffHKD = e.wCommissionCutoffHKD,
                        wGlobalPointUse_InForeignCurr = e.wGlobalPointUse_InForeignCurr,
                        wGlobalPointUse_InHKD = e.wGlobalPointUse_InHKD
                    };
            return q.ToList();
        }
    }
}