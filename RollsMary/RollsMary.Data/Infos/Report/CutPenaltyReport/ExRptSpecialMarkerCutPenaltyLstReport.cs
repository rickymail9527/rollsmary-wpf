using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Drawing;
using System.Linq;

namespace RollsMary.Data.Infos.Report {
    /// <summary>
    /// (營運, 海外)截息現況列表
    /// Export15RptSpecialMarkerLstReport
    /// </summary>
    public class ExRptSpecialMarkerCutPenaltyLstReport : BaseExcelReport, IExcelReport {
        public string _pType = "";
        public ExRptSpecialMarkerCutPenaltyLstReport(NameValueCollection valCollect, string pType) {
            __valCollect = valCollect;
            _pType = pType;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
            string pShowSubLevel = "";
            string pShowOverDueOnly = "";
            string pLocationName = "";
            string pShowByCurrCode = "N";
            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pCompanies"] is string) pSelectedCompany = __valCollect["pCompanies"].ToString();
            if (__valCollect["pCages"] is string) pCages = __valCollect["pCages"].ToString();
            if (__valCollect["pShowSubLevel"] is string) pShowSubLevel = __valCollect["pShowSubLevel"].ToString();
            if (__valCollect["pRefNo"] is string) pRefNo = __valCollect["pRefNo"].ToString();
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            if (__valCollect["pShowOverDueOnly"] is string) pShowOverDueOnly = __valCollect["pShowOverDueOnly"].ToString();
            if (__valCollect["pSettleDate"] is string) DateTime.TryParse(__valCollect["pSettleDate"].ToString(), out pSettleDate);
            if (__valCollect["pShowLineGrp"] is string) pShowLineGrp = __valCollect["pShowLineGrp"].ToString();
            if (__valCollect["pIncludeOthLineGrp"] is string) pIncludeOthLineGrp = __valCollect["pIncludeOthLineGrp"].ToString();
            if (__valCollect["pLocation"] is string) pLocation = __valCollect["pLocation"].ToString();
            if (__valCollect["pLocationGrp"] is string) pLocationGrp = __valCollect["pLocationGrp"].ToString();
            if (__valCollect["pLocationName"] is string) pLocationName = __valCollect["pLocationName"].ToString();
            if (__valCollect["pLangCode"] is string) pLangCode = __valCollect["pLangCode"].ToString();
            if (__valCollect["pShowByCurrCode"] is string) pShowByCurrCode = __valCollect["pShowByCurrCode"].ToString();
            if (__valCollect["pIncludeNonSettle"] is string) pIncludeNonSettle = __valCollect["pIncludeNonSettle"].ToString();
            if (__valCollect["pIncludeInactiveAccount"] is string) pIncludeInactiveAccount = __valCollect["pIncludeInactiveAccount"].ToString();

            try {

                ReportInfo _info = new ReportInfo();
                List<GetRptSpecialMarkerCutPenaltyLstResult> _lst = _info.GetRptSpecialMarkerCutPenaltyLst(pAgentCodeIn, pSelectedCompany, pCages, pRefNo, pShowSubLevel, pLineGrp, pShowOverDueOnly,
                                                                      pSettleDate, pShowLineGrp, pIncludeOthLineGrp, _pType, pShowByCurrCode, pIncludeNonSettle, pIncludeInactiveAccount).Where(x => x.wOutstanding_10k != 0).ToList();
                if (!__isMacauTime && _lst.Count() > 0) {
                    foreach (GetRptSpecialMarkerCutPenaltyLstResult _rec in _lst) {
                        if (_rec.wLoanDateTime != null) {
                            _rec.wLoanDateTime = ((DateTime)_rec.wLoanDateTime).AddHours(-8).AddHours(__timeZoneDiff);
                            ((DateTime)_rec.wLoanDateTime).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)_rec.wLoanDateTime)) ? 1 : 0);
                        }
                        if (_rec.wCheckOutDateTime != null) {
                            _rec.wCheckOutDateTime = ((DateTime)_rec.wCheckOutDateTime).AddHours(-8).AddHours(__timeZoneDiff);
                            ((DateTime)_rec.wCheckOutDateTime).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)_rec.wCheckOutDateTime)) ? 1 : 0);
                        }
                        if (_rec.wPenaltyDate != null) {
                            _rec.wPenaltyDate = ((DateTime)_rec.wPenaltyDate).AddHours(-8).AddHours(__timeZoneDiff);
                            ((DateTime)_rec.wPenaltyDate).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)_rec.wPenaltyDate)) ? 1 : 0);
                        }
                    }
                }

                List<string> _sheetKeys = (from p in _lst
                                           select (string.IsNullOrWhiteSpace(p.wLocaionName) ? "" : p.wLocaionName) + "-" + (string.IsNullOrWhiteSpace(p.wCurrCode) ? "" : p.wCurrCode)).Distinct().ToList();

                string _templatePath = __currDirectory + "ExcelTemplate\\RptSpecialMarkerCutPenaltyLst.xlsx";
                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _tempWS = __excel.Worksheets[1];

                string _locationName = string.Empty;
                string _currCode = string.Empty;
                for (int i = 0; i < _sheetKeys.Count; i++) {
                    _locationName = _sheetKeys[i].Substring(0, _sheetKeys[i].IndexOf("-"));
                    _currCode = _sheetKeys[i].Substring(_sheetKeys[i].IndexOf("-") + 1);
                    ExcelWorksheet _ws = __excel.Worksheets.AddCopy(string.IsNullOrWhiteSpace(_sheetKeys[i]) ? "NIL" : _sheetKeys[i], _tempWS);
                    SetWorkSheet(_ws, _lst.Where(x => x.wLocaionName == _locationName && x.wCurrCode == _currCode).ToList(), _currCode, pLocationName, pShowOverDueOnly);
                }

                if (_lst.Count == 0) {
                    _tempWS.Cells["A6"].Value = Lang.txtMsgNoRecord;
                } else {
                    __excel.Worksheets[1].Delete();
                }

                #region 借貸截息現況總表
                List<GetRptMarkerCutPenalty_AA77770_ChipTranSumResult> _AA77770Lst = _info.GetRptMarkerCutPenalty_AA77770_ChipTranSum(_pType == "Y" ? "FY" : "FF", pLineGrp, pLocation, pLocationGrp);

                ExcelWorksheet _tempTotalWS = __excel.Worksheets[0];
                _tempTotalWS.Name = pSettleDate.ToString(ConstantString.STR_DATE) + " " + (_pType == "Y" ? Lang.txtOpSpecMarkerCutPenaltyTotalRpt : Lang.txtForSpecMarkerCutPenaltyTotalRpt);
                _tempTotalWS.Cells["A1"].Value = Lang.txtDate;//日期
                _tempTotalWS.Cells["B1"].Value = pSettleDate.ToString(ConstantString.STR_DATE_YEAR_MONTH_DAY);//日期
                _tempTotalWS.Cells["A2"].Value = _pType == "Y" ? Lang.txtOpSpecMarkerCutPenaltyTotalRpt : Lang.txtForSpecMarkerCutPenaltyTotalRpt;//Title
                int _totalStartRow = 4;
                string _totalStartRowStr = _totalStartRow.ToString();

                #region 代理線組
                _tempTotalWS.Cells.GetSubrangeAbsolute(_totalStartRow - 1, 0, _totalStartRow - 1, 15).Merged = true;//合併
                _tempTotalWS.Cells["A" + _totalStartRow.ToString()].Value = Lang.txtAgentLineGrp;//代理線組
                _tempTotalWS.Cells["A" + _totalStartRow.ToString()].Style.FillPattern.SetSolid(Color.FromArgb(204, 192, 218));//背景顏色

                _totalStartRow = _totalStartRow + 2;
                _totalStartRowStr = _totalStartRow.ToString();

                _tempTotalWS.Cells["A" + _totalStartRowStr].Value = Lang.txtLineGrp;//線組
                _tempTotalWS.Cells["B" + _totalStartRowStr].Value = Lang.txtOutstanding_Round;//尚欠金額(四捨5入)
                _tempTotalWS.Cells["C" + _totalStartRowStr].Value = Lang.txtReducePenaltyRate;//減息率(或舊數)
                _tempTotalWS.Cells["D" + _totalStartRowStr].Value = "Credit";//Credit
                _tempTotalWS.Cells["E" + _totalStartRowStr].Value = Lang.txtCashM;//現金M
                _tempTotalWS.Cells["F" + _totalStartRowStr].Value = Lang.txtDayOrMonthSettle;//日結/月結數
                _tempTotalWS.Cells["G" + _totalStartRowStr].Value = Lang.txtBelongTo_DirectCredit_DiffAmt_Round;//屬授信天期差金額(四捨5入)
                _tempTotalWS.Cells["H" + _totalStartRowStr].Value = Lang.txtHoldCommNoCollect;//HOLD佣不收
                _tempTotalWS.Cells["I" + _totalStartRowStr].Value = Lang.txtAA77770FreezeAmt;//AA77770凍結
                _tempTotalWS.Cells["J" + _totalStartRowStr].Value = Lang.txtRptFreezeAmt_Round;//凍結金額(四捨5入)
                _tempTotalWS.Cells["K" + _totalStartRowStr].Value = Lang.txtChipFreezeAmt;//存卡凍結
                _tempTotalWS.Cells["L" + _totalStartRowStr].Value = Lang.txtCompNoCollect;//公司不收
                _tempTotalWS.Cells["M" + _totalStartRowStr].Value = Lang.txtTotalCapital;//總本金
                _tempTotalWS.Cells["N" + _totalStartRowStr].Value = Lang.txtCurDayPenalty;//當日利息數
                _tempTotalWS.Cells["P" + _totalStartRowStr].Value = Lang.txtRemark;//備註

                //背景顏色
                _tempTotalWS.Cells["A" + _totalStartRow.ToString()].Style.FillPattern.SetSolid(Color.FromArgb(255, 255, 0));
                _tempTotalWS.Cells["B" + _totalStartRow.ToString()].Style.FillPattern.SetSolid(Color.FromArgb(230, 184, 183));
                _tempTotalWS.Cells["C" + _totalStartRow.ToString()].Style.FillPattern.SetSolid(Color.FromArgb(146, 208, 80));
                _tempTotalWS.Cells["D" + _totalStartRow.ToString()].Style.FillPattern.SetSolid(Color.FromArgb(146, 208, 80));
                _tempTotalWS.Cells["E" + _totalStartRow.ToString()].Style.FillPattern.SetSolid(Color.FromArgb(146, 208, 80));
                _tempTotalWS.Cells["F" + _totalStartRow.ToString()].Style.FillPattern.SetSolid(Color.FromArgb(146, 208, 80));
                _tempTotalWS.Cells["G" + _totalStartRow.ToString()].Style.FillPattern.SetSolid(Color.FromArgb(255, 192, 0));
                _tempTotalWS.Cells["H" + _totalStartRow.ToString()].Style.FillPattern.SetSolid(Color.FromArgb(146, 208, 80));
                _tempTotalWS.Cells["I" + _totalStartRow.ToString()].Style.FillPattern.SetSolid(Color.FromArgb(146, 208, 80));
                _tempTotalWS.Cells["J" + _totalStartRow.ToString()].Style.FillPattern.SetSolid(Color.FromArgb(216, 228, 188));
                _tempTotalWS.Cells["K" + _totalStartRow.ToString()].Style.FillPattern.SetSolid(Color.FromArgb(146, 208, 80));
                _tempTotalWS.Cells["L" + _totalStartRow.ToString()].Style.FillPattern.SetSolid(Color.FromArgb(146, 208, 80));
                _tempTotalWS.Cells["M" + _totalStartRow.ToString()].Style.FillPattern.SetSolid(Color.FromArgb(146, 208, 80));
                _tempTotalWS.Cells["N" + _totalStartRow.ToString()].Style.FillPattern.SetSolid(Color.FromArgb(146, 208, 80));
                _tempTotalWS.Cells["O" + _totalStartRow.ToString()].Style.FillPattern.SetSolid(Color.FromArgb(146, 208, 80));
                _tempTotalWS.Cells["P" + _totalStartRow.ToString()].Style.FillPattern.SetSolid(Color.FromArgb(146, 208, 80));

                _tempTotalWS.Cells.GetSubrangeAbsolute(_totalStartRow - 1, 0, _totalStartRow - 1, 15).Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);//加外邊框

                _totalStartRow++;
                _totalStartRowStr = _totalStartRow.ToString();

                List<string> _agent_ShareGrpLst = new List<string>();
                List<GetRptSpecialMarkerCutPenaltyLstResult> _agentLineGrp_Lst = _lst.Where(s => s.wLineGrpName == "代理線組").ToList();
                if (_agentLineGrp_Lst != null && _agentLineGrp_Lst.Count > 0) {
                    _agent_ShareGrpLst = _agentLineGrp_Lst.Select(s => s.wShareGrp).Distinct().ToList();
                    foreach (string _shareGrp in _agent_ShareGrpLst) {
                        _tempTotalWS.Cells["A" + _totalStartRowStr].Value = _shareGrp;//線組
                        _tempTotalWS.Cells["B" + _totalStartRowStr].Value = Math.Round(_agentLineGrp_Lst.Where(s => s.wShareGrp == _shareGrp).Sum(p => p.wOutstandingHKD_10k ?? 0), 1);//尚欠金額(四捨5入
                        _tempTotalWS.Cells["G" + _totalStartRowStr].Value = Math.Round(_agentLineGrp_Lst.Where(s => s.wShareGrp == _shareGrp).Sum(p => p.wBelongTo_DirectCredit_DiffAmtHKD_10k ?? 0), 1); ;//屬授信天期差金額(四捨5入)
                        _tempTotalWS.Cells["H" + _totalStartRowStr].Value = Math.Round(_agentLineGrp_Lst.Where(s => s.wShareGrp == _shareGrp && s.wRollSource == "HOLD_COMM").Sum(p => p.wFreezeAmtOutstandingHKD_10k ?? 0), 1);//HOLD佣不收
                        _tempTotalWS.Cells["I" + _totalStartRowStr].Value = Math.Round(_AA77770Lst.Where(s => s.wLineGrpName == "代理線組" && s.wShareGrp == _shareGrp).Select(p => p.wTranAmtHKD ?? 0).FirstOrDefault(), 1);//AA77770凍結
                        _tempTotalWS.Cells["J" + _totalStartRowStr].Value = Math.Round(_agentLineGrp_Lst.Where(s => s.wShareGrp == _shareGrp).Sum(p => p.wFreezeAmtHKD_10k ?? 0), 1);//凍結金額(四捨5入)

                        _tempTotalWS.Cells["M" + _totalStartRowStr].Formula = String.Format("=B{0}-SUM(C{0}:L{0})", _totalStartRowStr);//總本金
                        _tempTotalWS.Cells["N" + _totalStartRowStr].Formula = String.Format("=M{0}*10", _totalStartRowStr);//當日利息數

                        _tempTotalWS.Cells.GetSubrangeAbsolute(_totalStartRow - 1, 0, _totalStartRow - 1, 15).Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);//加外邊框

                        _totalStartRow++;
                        _totalStartRowStr = _totalStartRow.ToString();
                    }

                    _tempTotalWS.Cells["O" + (_totalStartRow - _agent_ShareGrpLst.Count).ToString()].Formula = String.Format("=SUM(N{0}:N{1})", _totalStartRow - _agent_ShareGrpLst.Count, _totalStartRow - 1);//總數
                    _tempTotalWS.Cells.GetSubrangeAbsolute(_totalStartRow - 1 - _agent_ShareGrpLst.Count, 14, _totalStartRow - 2, 14).Merged = true;//合併
                }

                char[] _ALChars = "BCDEFGHIJKLMN".ToCharArray();
                int _agentTotalSumStartRow = _totalStartRow - _agent_ShareGrpLst.Count;
                int _agentTotalSumEndRow = _totalStartRow - 1;
                string _agentTotalStartRowStr = _totalStartRowStr;
                _tempTotalWS.Cells["A" + _totalStartRowStr].Value = Lang.txtCompanyTotalAmt;//公司總數
                foreach (var _char in _ALChars) {
                    if (_agent_ShareGrpLst.Count > 0) {
                        _tempTotalWS.Cells[_char.ToString() + _totalStartRowStr].Formula = String.Format("=SUM({0}{1}:{0}{2})", _char, _agentTotalSumStartRow, _agentTotalSumEndRow);
                    } else {
                        _tempTotalWS.Cells[_char.ToString() + _totalStartRowStr].Value = 0;
                    }
                    _tempTotalWS.Cells[_char.ToString() + _totalStartRowStr].Style.NumberFormat = ConstantString.STR_AMT_FORMAT_Zero;
                }
                if (_agent_ShareGrpLst.Count > 0) {
                    _tempTotalWS.Cells["O" + _totalStartRowStr].Formula = String.Format("=SUM(O{0})", _agentTotalSumStartRow);
                } else {
                    _tempTotalWS.Cells["O" + _totalStartRowStr].Value = 0;
                }
                _tempTotalWS.Cells["O" + _totalStartRowStr].Style.NumberFormat = ConstantString.STR_AMT_FORMAT_Zero;

                _tempTotalWS.Cells.GetSubrangeAbsolute(_totalStartRow - 1, 0, _totalStartRow - 1, 15).Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);//加外邊框
                _tempTotalWS.Cells.GetSubrangeAbsolute(_totalStartRow - 1, 0, _totalStartRow - 1, 15).Style.FillPattern.SetSolid(Color.FromArgb(146, 208, 80));//背景顏色
                #endregion

                _totalStartRow = _totalStartRow + 2;
                _totalStartRowStr = _totalStartRow.ToString();

                #region 股東線組
                _tempTotalWS.Cells.GetSubrangeAbsolute(_totalStartRow - 1, 0, _totalStartRow - 1, 15).Merged = true;//合併
                _tempTotalWS.Cells["A" + _totalStartRow.ToString()].Value = Lang.txtShareLineGrp;//股東線組
                _tempTotalWS.Cells["A" + _totalStartRow.ToString()].Style.FillPattern.SetSolid(Color.FromArgb(204, 192, 218));//背景顏色

                _totalStartRow = _totalStartRow + 2;
                _totalStartRowStr = _totalStartRow.ToString();

                _tempTotalWS.Cells["A" + _totalStartRowStr].Value = Lang.txtLineGrp;//線組
                _tempTotalWS.Cells["B" + _totalStartRowStr].Value = Lang.txtOutstanding_Round;//尚欠金額(四捨5入)
                _tempTotalWS.Cells["C" + _totalStartRowStr].Value = Lang.txtReducePenaltyRate;//減息率(或舊數)
                _tempTotalWS.Cells["D" + _totalStartRowStr].Value = "Credit";//Credit
                _tempTotalWS.Cells["E" + _totalStartRowStr].Value = Lang.txtCashM;//現金M
                _tempTotalWS.Cells["F" + _totalStartRowStr].Value = Lang.txtDayOrMonthSettle;//日結/月結數
                _tempTotalWS.Cells["G" + _totalStartRowStr].Value = Lang.txtBelongTo_DirectCredit_DiffAmt_Round;//屬授信天期差金額(四捨5入)
                _tempTotalWS.Cells["H" + _totalStartRowStr].Value = Lang.txtHoldCommNoCollect;//HOLD佣不收
                _tempTotalWS.Cells["I" + _totalStartRowStr].Value = Lang.txtAA77770FreezeAmt;//AA77770凍結
                _tempTotalWS.Cells["J" + _totalStartRowStr].Value = Lang.txtRptFreezeAmt_Round;//凍結金額(四捨5入)
                _tempTotalWS.Cells["K" + _totalStartRowStr].Value = Lang.txtChipFreezeAmt;//存卡凍結
                _tempTotalWS.Cells["L" + _totalStartRowStr].Value = Lang.txtCompNoCollect;//公司不收
                _tempTotalWS.Cells["M" + _totalStartRowStr].Value = Lang.txtTotalCapital;//總本金
                _tempTotalWS.Cells["N" + _totalStartRowStr].Value = Lang.txtCurDayPenalty;//當日利息數
                _tempTotalWS.Cells["P" + _totalStartRowStr].Value = Lang.txtRemark;//備註

                //背景顏色
                _tempTotalWS.Cells["A" + _totalStartRow.ToString()].Style.FillPattern.SetSolid(Color.FromArgb(255, 255, 0));
                _tempTotalWS.Cells["B" + _totalStartRow.ToString()].Style.FillPattern.SetSolid(Color.FromArgb(230, 184, 183));
                _tempTotalWS.Cells["C" + _totalStartRow.ToString()].Style.FillPattern.SetSolid(Color.FromArgb(146, 208, 80));
                _tempTotalWS.Cells["D" + _totalStartRow.ToString()].Style.FillPattern.SetSolid(Color.FromArgb(146, 208, 80));
                _tempTotalWS.Cells["E" + _totalStartRow.ToString()].Style.FillPattern.SetSolid(Color.FromArgb(146, 208, 80));
                _tempTotalWS.Cells["F" + _totalStartRow.ToString()].Style.FillPattern.SetSolid(Color.FromArgb(146, 208, 80));
                _tempTotalWS.Cells["G" + _totalStartRow.ToString()].Style.FillPattern.SetSolid(Color.FromArgb(255, 192, 0));
                _tempTotalWS.Cells["H" + _totalStartRow.ToString()].Style.FillPattern.SetSolid(Color.FromArgb(146, 208, 80));
                _tempTotalWS.Cells["I" + _totalStartRow.ToString()].Style.FillPattern.SetSolid(Color.FromArgb(146, 208, 80));
                _tempTotalWS.Cells["J" + _totalStartRow.ToString()].Style.FillPattern.SetSolid(Color.FromArgb(216, 228, 188));
                _tempTotalWS.Cells["K" + _totalStartRow.ToString()].Style.FillPattern.SetSolid(Color.FromArgb(146, 208, 80));
                _tempTotalWS.Cells["L" + _totalStartRow.ToString()].Style.FillPattern.SetSolid(Color.FromArgb(146, 208, 80));
                _tempTotalWS.Cells["M" + _totalStartRow.ToString()].Style.FillPattern.SetSolid(Color.FromArgb(146, 208, 80));
                _tempTotalWS.Cells["N" + _totalStartRow.ToString()].Style.FillPattern.SetSolid(Color.FromArgb(146, 208, 80));
                _tempTotalWS.Cells["O" + _totalStartRow.ToString()].Style.FillPattern.SetSolid(Color.FromArgb(146, 208, 80));
                _tempTotalWS.Cells["P" + _totalStartRow.ToString()].Style.FillPattern.SetSolid(Color.FromArgb(146, 208, 80));

                _tempTotalWS.Cells.GetSubrangeAbsolute(_totalStartRow - 1, 0, _totalStartRow - 1, 15).Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);//加外邊框

                _totalStartRow++;
                _totalStartRowStr = _totalStartRow.ToString();

                List<string> _share_ShareGrpLst = new List<string>();
                List<GetRptSpecialMarkerCutPenaltyLstResult> _shareLineGrp_Lst = _lst.Where(s => s.wLineGrpName == "股東線組").ToList();
                if (_shareLineGrp_Lst != null && _shareLineGrp_Lst.Count > 0) {
                    _share_ShareGrpLst = _shareLineGrp_Lst.Select(s => s.wShareGrp).Distinct().ToList();
                    foreach (string _shareGrp in _share_ShareGrpLst) {
                        _tempTotalWS.Cells["A" + _totalStartRowStr].Value = _shareGrp;//線組
                        _tempTotalWS.Cells["B" + _totalStartRowStr].Value = Math.Round(_shareLineGrp_Lst.Where(s => s.wShareGrp == _shareGrp).Sum(p => p.wOutstandingHKD_10k ?? 0), 1);//尚欠金額(四捨5入
                        _tempTotalWS.Cells["G" + _totalStartRowStr].Value = Math.Round(_shareLineGrp_Lst.Where(s => s.wShareGrp == _shareGrp).Sum(p => p.wBelongTo_DirectCredit_DiffAmtHKD_10k ?? 0), 1); ;//屬授信天期差金額(四捨5入)
                        _tempTotalWS.Cells["H" + _totalStartRowStr].Value = Math.Round(_shareLineGrp_Lst.Where(s => s.wShareGrp == _shareGrp && s.wRollSource == "HOLD_COMM").Sum(p => p.wFreezeAmtOutstandingHKD_10k ?? 0), 1);//HOLD佣不收
                        _tempTotalWS.Cells["I" + _totalStartRowStr].Value = Math.Round(_AA77770Lst.Where(s => s.wLineGrpName == "股東線組" && s.wShareGrp == _shareGrp).Select(p => p.wTranAmtHKD ?? 0).FirstOrDefault(), 1);//AA77770凍結
                        _tempTotalWS.Cells["J" + _totalStartRowStr].Value = Math.Round(_shareLineGrp_Lst.Where(s => s.wShareGrp == _shareGrp).Sum(p => p.wFreezeAmtHKD_10k ?? 0), 1);//凍結金額(四捨5入)

                        _tempTotalWS.Cells["M" + _totalStartRowStr].Formula = String.Format("=B{0}-SUM(C{0}:L{0})", _totalStartRowStr);//總本金
                        _tempTotalWS.Cells["N" + _totalStartRowStr].Formula = String.Format("=M{0}*10", _totalStartRowStr);//當日利息數

                        _tempTotalWS.Cells.GetSubrangeAbsolute(_totalStartRow - 1, 0, _totalStartRow - 1, 15).Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);//加外邊框

                        _totalStartRow++;
                        _totalStartRowStr = _totalStartRow.ToString();
                    }

                    _tempTotalWS.Cells["O" + (_totalStartRow - _share_ShareGrpLst.Count).ToString()].Formula = String.Format("=SUM(N{0}:N{1})", _totalStartRow - _share_ShareGrpLst.Count, _totalStartRow - 1);//總數
                    _tempTotalWS.Cells.GetSubrangeAbsolute(_totalStartRow - 1 - _share_ShareGrpLst.Count, 14, _totalStartRow - 2, 14).Merged = true;//合併
                }

                int _shareTotalSumStartRow = _totalStartRow - _share_ShareGrpLst.Count;
                int _shareTotalSumEndRow = _totalStartRow - 1;
                string _shareTotalStartRowStr = _totalStartRowStr;

                _tempTotalWS.Cells["A" + _totalStartRowStr].Value = Lang.txtCompanyTotalAmt;//公司總數
                foreach (var _char in _ALChars) {
                    if (_share_ShareGrpLst.Count > 0) {
                        _tempTotalWS.Cells[_char.ToString() + _totalStartRowStr].Formula = String.Format("=SUM({0}{1}:{0}{2})", _char, _shareTotalSumStartRow, _shareTotalSumEndRow);
                    } else {
                        _tempTotalWS.Cells[_char.ToString() + _totalStartRowStr].Value = 0;
                    }
                    _tempTotalWS.Cells[_char.ToString() + _totalStartRowStr].Style.NumberFormat = ConstantString.STR_AMT_FORMAT_Zero;
                }
                if (_share_ShareGrpLst.Count > 0) {
                    _tempTotalWS.Cells["O" + _totalStartRowStr].Formula = String.Format("=SUM(O{0})", _shareTotalSumStartRow);
                } else {
                    _tempTotalWS.Cells["O" + _totalStartRowStr].Value = 0;
                }
                _tempTotalWS.Cells["O" + _totalStartRowStr].Style.NumberFormat = ConstantString.STR_AMT_FORMAT_Zero;

                _tempTotalWS.Cells.GetSubrangeAbsolute(_totalStartRow - 1, 0, _totalStartRow - 1, 15).Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);//加外邊框
                _tempTotalWS.Cells.GetSubrangeAbsolute(_totalStartRow - 1, 0, _totalStartRow - 1, 15).Style.FillPattern.SetSolid(Color.FromArgb(146, 208, 80));//背景顏色
                #endregion


                _totalStartRow = _totalStartRow + 3;
                _totalStartRowStr = _totalStartRow.ToString();

                #region 綜合(代理+股東)
                _tempTotalWS.Cells["A" + _totalStartRowStr].Value = Lang.txtSumAgentAndShareAmt;//綜合(代理+股東)
                _ALChars = "BCDEFGHIJKLMNO".ToCharArray();
                foreach (var _char in _ALChars) {
                    _tempTotalWS.Cells[_char.ToString() + _totalStartRowStr].Formula = String.Format("=SUM({0}{1},{0}{2})", _char, _agentTotalStartRowStr, _shareTotalStartRowStr);
                    _tempTotalWS.Cells[_char.ToString() + _totalStartRowStr].Style.NumberFormat = ConstantString.STR_AMT_FORMAT_Zero;
                }

                _tempTotalWS.Cells.GetSubrangeAbsolute(_totalStartRow - 1, 0, _totalStartRow - 1, 15).Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);//加外邊框
                _tempTotalWS.Cells.GetSubrangeAbsolute(_totalStartRow - 1, 0, _totalStartRow - 1, 15).Style.FillPattern.SetSolid(Color.FromArgb(217, 217, 217));//背景顏色
                #endregion

                #endregion

                return ExportExcelStream(__excel);
            } catch (Exception ex) {
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }

            return __streamArr;
        }


        private ExcelWorksheet SetWorkSheet(ExcelWorksheet pWS, List<GetRptSpecialMarkerCutPenaltyLstResult> pLst, string pCurrCode, string pLocationName, string pShowOverDueOnly) {
            List<string> agentCodes = (from p in pLst
                                       select p.wAgentCode).Distinct().ToList();

            if (_pType == "Y") {
                pWS.Cells["A1"].Value = __compGroupName + Lang.txtOpSpecMarkerCutPenaltyTotalRpt;
                pWS.Cells["B5"].Value = Lang.txtSPIOURefNo;
            }

            if (_pType == "F")
                pWS.Cells["A1"].Value = __compGroupName + Lang.txtForSpecMarkerCutPenaltyTotalRpt;

            pWS.Cells["E2"].Value = pCurrCode;
            pWS.Cells["B2"].Value = pLocationName;
            pWS.Cells["B3"].Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);
            pWS.Cells["B4"].Value = (pShowOverDueOnly == "Y") ? Lang.global_optMarker_M : Lang.txtAll;
            pWS.Cells["E4"].Value = __compMainName;
            int startRow = 6;

            //HeaderCellFormat(pWS);


            if (pLst.Count() > 0) {
                foreach (var agentCode in agentCodes) {
                    DateTime startTime = __localDateTimeNow;
                    var items = pLst.Where(q => q.wAgentCode == agentCode).OrderByDescending(p => p.wCurDateTime);

                    foreach (var item in items) {
                        string _rowId = startRow.ToString();
                        pWS.Cells["A" + _rowId].Value = item.wCageCName;
                        pWS.Cells["B" + _rowId].Value = item.wLineGrpName;
                        pWS.Cells["C" + _rowId].Value = item.wShareGrp;
                        if (_pType == "Y") {
                            pWS.Cells["D" + _rowId].Value = item.wOperateRefNo;
                        }
                        pWS.Cells["E" + _rowId].Value = item.wAgentCode_Display;
                        pWS.Cells["F" + _rowId].Value = item.wAgentCName;
                        pWS.Cells["G" + _rowId].Value = item.wBorrower;
                        pWS.Cells["H" + _rowId].Value = item.wLoanDateTime.Value.ToString("yy-MM-dd");
                        pWS.Cells["I" + _rowId].Value = item.wCheckOutDateTime.HasValue ? item.wCheckOutDateTime.Value.ToString("yy-MM-dd") : "";
                        pWS.Cells["J" + _rowId].Value = item.wPenaltyDate.HasValue ? item.wPenaltyDate.Value.ToString("yy-MM-dd") : "";
                        pWS.Cells["K" + _rowId].Value = item.wRefNo;
                        pWS.Cells["L" + _rowId].Value = item.wPenaltyRate;
                        pWS.Cells["M" + _rowId].Value = item.wOutstanding_10k;
                        pWS.Cells["N" + _rowId].Value = item.wOutstanding_10k_Round;
                        pWS.Cells["O" + _rowId].Value = item.wOutstanding_Penalty;
                        pWS.Cells["P" + _rowId].Value = item.wFreezeAmt_10k;
                        pWS.Cells["Q" + _rowId].Value = item.wFreezeAmt_10k_Round;
                        pWS.Cells["R" + _rowId].Value = item.wFreezeAmt_Penalty;
                        pWS.Cells["S" + _rowId].Value = item.wFreezeAmtOutstanding_10k;
                        pWS.Cells["T" + _rowId].Value = item.wFreezeAmtOutstanding_10k_Round;
                        pWS.Cells["U" + _rowId].Value = item.wFreezeAmtOutstanding_Penalty;
                        if (item.wType == "F") {
                            pWS.Cells["V" + _rowId].Value = item.wSiteCName ?? "";
                        } else {
                            pWS.Cells["V" + _rowId].Value = item.wBetLocation;
                        }
                        pWS.Cells["W" + _rowId].Value = item.wLvlAgent;
                        pWS.Cells["X" + _rowId].Value = item.wDirectCredit_AgentCode_Display;
                        pWS.Cells["Y" + _rowId].Value = item.wDirectCredit_AgentCName;
                        pWS.Cells["Z" + _rowId].Value = item.wDirectCredit_CreditDay;
                        pWS.Cells["AA" + _rowId].Value = item.wDiffCreditDay is null || item.wDiffCreditDay < 0 ? "NA" : item.wDiffCreditDay.ToString();
                        pWS.Cells["AB" + _rowId].Value = item.wTranTypeDesc;
                        pWS.Cells["AC" + _rowId].Value = item.wRollSource;
                        pWS.Cells["AD" + _rowId].Value = item.wRemark;
                        pWS.Cells["AE" + _rowId].Value = item.wPassDays;
                        pWS.Cells["AF" + _rowId].Value = item.wCreditDay;
                        pWS.Cells["AG" + _rowId].Value = item.wOverDueDays;
                        pWS.Cells["AH" + _rowId].Value = item.wBelongTo_DirectCredit_CreditDay is null ? "NA" : item.wBelongTo_DirectCredit_CreditDay.ToString();
                        pWS.Cells["AI" + _rowId].Value = item.wBelongTo_DirectCredit_DiffAmt_10k_Round;
                        pWS.Cells["AJ" + _rowId].Value = item.wBelongTo_DirectCredit_DiffPenalty;
                        pWS.Cells.GetSubrangeRelative(startRow - 1, 0, 36, 1).SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                        for (int i = 0; i < 36; i++) {
                            ExcelCell _cell = pWS.Cells[startRow - 1, i];
                            _cell.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);
                        }

                        DetailCellFormat(pWS, startRow - 1);
                        startRow++;
                    }

                    // Total of each agent
                    TotalCellFormat(pWS, startRow - 1);
                    var _agent_Outstanding_10k_Total = items.Sum(p => p.wOutstanding_10k);
                    var _agent_FreezeAmt_10k_Total = items.Sum(p => p.wFreezeAmt_10k);
                    var _agent_FreezeAmtOutstanding_10k_Total = items.Sum(p => p.wFreezeAmtOutstanding_10k);

                    pWS.Cells["K" + startRow.ToString()].Value = Lang.txtSubTotal;
                    pWS.Cells["M" + startRow.ToString()].Value = ((int)_agent_Outstanding_10k_Total).ToString() + Lang.txt10K;
                    pWS.Cells["N" + startRow.ToString()].Value = ((int)_agent_FreezeAmt_10k_Total).ToString() + Lang.txt10K;
                    pWS.Cells["O" + startRow.ToString()].Value = ((int)_agent_FreezeAmtOutstanding_10k_Total).ToString() + Lang.txt10K;
                    startRow++;

                }
                var Total = pLst.Sum(p => p.wOutstanding_10k);
                string paddingStr = "***";
                pWS.Cells["A" + startRow.ToString()].Value = paddingStr;
                pWS.Cells["B" + startRow.ToString()].Value = paddingStr;
                pWS.Cells["C" + startRow.ToString()].Value = paddingStr;
                pWS.Cells["D" + startRow.ToString()].Value = paddingStr;
                pWS.Cells["E" + startRow.ToString()].Value = paddingStr;
                pWS.Cells["F" + startRow.ToString()].Value = paddingStr;
                pWS.Cells["G" + startRow.ToString()].Value = paddingStr;
                pWS.Cells["H" + startRow.ToString()].Value = paddingStr;
                pWS.Cells["I" + startRow.ToString()].Value = paddingStr;
                pWS.Cells["J" + startRow.ToString()].Value = paddingStr;
                pWS.Cells["K" + startRow.ToString()].Value = Lang.txtTotal;
                pWS.Cells["M" + startRow.ToString()].Value = Lang.txtAltogether + ((int)Total).ToString() + Lang.global_txtTenk;

                TotalCellFormat(pWS, startRow - 1);

                //Hide column for non-F report
                if (_pType != "F")
                    pWS.Cells["V4"].Value = Lang.txtSite;
            } else {
                pWS.Cells["A" + startRow.ToString()].Value = Lang.txtMsgNoRecord;
            }

            return pWS;

        }

        private void HeaderCellFormat(ExcelWorksheet pWS) {

            #region Style
            //title Style
            CellStyle _style1 = new CellStyle {
                VerticalAlignment = VerticalAlignmentStyle.Top,
                HorizontalAlignment = HorizontalAlignmentStyle.Center
            };
            _style1.Font = new ExcelFont {
                Name = "新細明體",
                Size = 320
            };

            //value Style
            CellStyle _style2 = new CellStyle {
                VerticalAlignment = VerticalAlignmentStyle.Top,
                HorizontalAlignment = HorizontalAlignmentStyle.Right
            };
            _style2.Font = new ExcelFont {
                Name = "宋体",
                Size = 180
            };

            //Style 3
            CellStyle _style3 = new CellStyle {
                VerticalAlignment = VerticalAlignmentStyle.Top,
                HorizontalAlignment = HorizontalAlignmentStyle.Center
            };
            _style3.Font = new ExcelFont {
                Name = "宋体",
                Size = 180
            };
            //Column Style
            CellStyle _style4 = new CellStyle {
                VerticalAlignment = VerticalAlignmentStyle.Bottom,
                HorizontalAlignment = HorizontalAlignmentStyle.Center
            };
            _style4.Font = new ExcelFont {
                Name = "新細明體",
                Size = 180
            };
            _style4.FillPattern.SetSolid(Color.LightGray);
            _style4.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);

            #endregion

            //pWS.Cells["A2"].Value = Lang.txtArea + ":";
            //pWS.Cells["A3"].Value = Lang.wDate + ":";
            //pWS.Cells["A4"].Value = Lang.wType + ":";
            //pWS.Cells["D2"].Value = Lang.wCurrCode + ":";
            //pWS.Cells["D4"].Value = Lang.txtRptPrintLocation + ":";
            ////Column Name
            //pWS.Cells["A5"].Value = Lang.txtRptPrintLocation;
            //pWS.Cells["B5"].Value = Lang.txtLineGrp;
            //pWS.Cells["C5"].Value = Lang.txtLineGrp;
            //pWS.Cells["C5"].Value = Lang.txtAgentNum;
            //pWS.Cells["D5"].Value = Lang.txtAgentCName;
            //pWS.Cells["E5"].Value = Lang.global_txtBorrower;
            //pWS.Cells["F5"].Value = Lang.txtIOUTime;
            //pWS.Cells["G5"].Value = Lang.txtSettlementTime;
            //pWS.Cells["H5"].Value = Lang.wVoucherNo;
            //pWS.Cells["I5"].Value = Lang.txtOutstandingAmt;
            //pWS.Cells["J5"].Value = Lang.wCountry;
            //pWS.Cells["K5"].Value = Lang.global_txtUpperAgent;
            //pWS.Cells["L5"].Value = Lang.global_txtTypeCode;
            //pWS.Cells["M5"].Value = Lang.wRemark;
            //pWS.Cells["N5"].Value = Lang.txtRollingPeriod_DAY;
            //pWS.Cells["O5"].Value = Lang.wExpirePeriod;
            //pWS.Cells["P5"].Value = Lang.global_txtTtlExpireOutstanding;

            pWS.Cells.GetSubrangeAbsolute(0, 0, 0, 35).Merged = true;
            pWS.Cells["A1"].Style = _style1;
            pWS.Cells.GetSubrangeAbsolute(1, 0, 3, 8).Style = _style2;
            pWS.Cells["J4"].Style = _style3;
            pWS.Cells.GetSubrangeAbsolute(4, 0, 4, 35).Style = _style4;

            pWS.Columns[1].AutoFit(1, pWS.Rows[2], pWS.Rows[2]);
        }

        private void DetailCellFormat(ExcelWorksheet pWS, int pRowNum) {
            #region Style

            CellStyle _style1 = new CellStyle {
                VerticalAlignment = VerticalAlignmentStyle.Bottom,
                HorizontalAlignment = HorizontalAlignmentStyle.Center
            };
            _style1.Font = new ExcelFont {
                Name = "新細明體",
                Size = 180
            };
            _style1.WrapText = true;
            _style1.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);

            //Remark style
            CellStyle _style2 = new CellStyle {
                VerticalAlignment = VerticalAlignmentStyle.Bottom,
                HorizontalAlignment = HorizontalAlignmentStyle.Center
            };
            _style2.Font = new ExcelFont {
                Name = "新細明體",
                Size = 180
            };
            _style2.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);


            pWS.Cells.GetSubrangeAbsolute(pRowNum, 0, pRowNum, 28).Style = _style1;
            pWS.Cells[pRowNum, 29].Style = _style2;
            pWS.Cells.GetSubrangeAbsolute(pRowNum, 30, pRowNum, 35).Style = _style1;
            #endregion
        }

        private void TotalCellFormat(ExcelWorksheet pWS, int pRowNum) {
            //Column Style
            CellStyle _style4 = new CellStyle {
                VerticalAlignment = VerticalAlignmentStyle.Bottom,
                HorizontalAlignment = HorizontalAlignmentStyle.Center
            };
            _style4.Font = new ExcelFont {
                Name = "宋体",
                Size = 180
            };
            _style4.FillPattern.SetSolid(Color.LightGray);
            _style4.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);

            pWS.Cells.GetSubrangeAbsolute(pRowNum, 0, pRowNum, 35).Style = _style4;
        }
    }
}
