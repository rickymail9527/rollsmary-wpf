using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Linq;
using GemBox.Spreadsheet;
using RollsMary.Share.Resources;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using System.Drawing;

namespace RollsMary.Data.Infos.Report {

    /// <summary>
    /// 客戶數據表
    /// RAGENTDATARPT
    /// </summary>
    public class ExRptAgentData : BaseExcelReport, IExcelReport {

        private decimal __amtBase = 10000;

        public ExRptAgentData(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {

            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();

            if (string.IsNullOrEmpty(pAgentCodeIn))
                return __streamArr; ;

            try {
                ReportInfo _info = new ReportInfo();
                // List<spqGetAgentInfoResult> _agentInfo = _info.GetAgentInfo(pFDate, pTDate, pLineGrp);
                List<GetAgentYearMonthResult> _yearMthLst = _info.GetAgentYearMonth(pAgentCodeIn);
                GetAgentSummary_ForAgentDataRptResult _agentInfo = _info.GetAgentSummary_ForAgentDataRpt(pAgentCodeIn).FirstOrDefault();
                List<GetCreditTran_ForAgentDataRptResult> _creditTrans = _info.GetCreditTran_ForAgentDataRpt(pAgentCodeIn).ToList();
                List<GetRptAgentDataResult> _data = _info.GetRptAgentData(pAgentCodeIn);


                string Share = (_agentInfo.wCapitalAmt > 0) ? Lang.global_txtAgentTypeShare : "";
                string ShareInt = (_agentInfo.wMthInterestAmt > 0) ? Lang.global_txtAgentTypeShareInt : "";
                string New = (System.DateTime.UtcNow.AddHours(8).Subtract(_agentInfo.wCreateDate).Days < 15) ? Lang.global_txtAgentTypeNew : "";
                string HighDeposit = ((_agentInfo.wGrpTotAmt_Cash + _agentInfo.wMthInterestAmt) >= 10000000) ? Lang.global_txtAgentTypeHighDeposit : "";

                string _templatePath = __currDirectory + "ExcelTemplate\\RptAgentData.xlsx"; //  Server.MapPath("~/ExcelTemplate/RptAgentInfo.xlsx");
                __excel = ExcelFile.Load(_templatePath);

                ExcelWorksheet _ws = __excel.Worksheets[0];

                #region 客人基本資料                
                _ws.Cells["D3"].Value = _agentInfo.wAgentCode_Display; //戶口號                
                _ws.Cells["D4"].Value = _agentInfo.wCreateDate.ToString(ConstantString.STR_DATE);//開戶日期
                _ws.Cells["D5"].Value = String.Format("{0} {1} {2} {3} {4} {5} {6}", _agentInfo.wAccountTypeName, ShareInt, Share, New, HighDeposit, _agentInfo.wLevelType, _agentInfo.wMarketLevelType).Replace("  ", " "); //身份 / 級別                
                _ws.Cells["D6"].Value = _agentInfo.wLang1CName; //主語言                
                //_ws.Cells["D7"].Value = RollsMary.Share.Global.OptionLst.IDTypeOptionLst.Options.Where(m => m.Key == _agentInfo.wIDType).Select(s => s.Title).FirstOrDefault(); //證件類型                              
                //_ws.Cells["D8"].Value = _agentInfo.wTel; //電話  
                _ws.Cells["H3"].Value = _agentInfo.wCName; //姓名                
                _ws.Cells["H4"].Value = _agentInfo.wAgentType; //類別                
                _ws.Cells["H5"].Value = _agentInfo.wProvince; //國籍 (省份/縣)  
                _ws.Cells["H6"].Value = RollsMary.Share.Global.OptionLst.IDTypeOptionLst.Options.Where(m => m.Key == _agentInfo.wIDType).Select(s => s.Title).FirstOrDefault(); //證件類型                              
                //_ws.Cells["H6"].Value = _agentInfo.wBirthDate == null ? "" : ((DateTime)_agentInfo.wBirthDate).ToString(ConstantString.STR_DATE); //出生日期                
                //_ws.Cells["H7"].Value = _agentInfo.wIDNo; //證件號碼
                #endregion

                #region 信貸概況
                _ws.Cells["E10"].Value = _agentInfo.wBAmount / __amtBase; //存卡(萬)港幣
                _ws.Cells["E11"].Value = _agentInfo.wCreditCapitalPresetAmt / __amtBase; //臨時額(萬)
                _ws.Cells["E15"].Value = (_agentInfo.wTTLOutstanding_CAPITAL + _agentInfo.wTTLOutstanding_IO + _agentInfo.wTTLOutstanding_CH) / __amtBase; //已簽M (萬)
                _ws.Cells["E16"].Value = _agentInfo.wTTLOutstanding_F / __amtBase; //已簽海外 (萬)
                _ws.Cells["E17"].Value = _agentInfo.wTTLOutstanding_Y / __amtBase; //已簽營運 (萬)
                _ws.Cells["H10"].Value = _agentInfo.wHoldChipAmt / __amtBase; //凍結存款
                _ws.Cells["H11"].Value = _agentInfo.wCapitalAmt / __amtBase; //股本(萬)
                _ws.Cells["H15"].Value = (_agentInfo.wTTLOutstanding_CAPITAL_OD + _agentInfo.wTTLOutstanding_IO_OD + _agentInfo.wTTLOutstanding_CH_OD) / __amtBase; //已簽M過期
                _ws.Cells["H16"].Value = _agentInfo.wTTLOutstanding_F_OD / __amtBase; //已簽海外過期
                _ws.Cells["H17"].Value = _agentInfo.wTTLOutstanding_Y_OD / __amtBase; //已簽營運過期
                _ws.Cells["J11"].Value = (_agentInfo.wCreditCapitalAmt - _agentInfo.wCreditCapitalPresetAmt) / __amtBase; //批額(萬)
                _ws.Cells["J15"].Value = _agentInfo.wTTLIOUPenalty / __amtBase; //已簽MM息(萬)
                _ws.Cells["J16"].Value = _agentInfo.wTTLIOUPenalty_F / __amtBase; //已簽海M息(萬)
                _ws.Cells["J17"].Value = _agentInfo.wTTLIOUPenalty_Y / __amtBase; //已簽營運M息(萬)
                _ws.Cells["K11"].Value = _agentInfo.wURemark.Contains("CIOU") ? "公U" : "批額"; //公U/批額
                _ws.Cells["K12"].Value = _agentInfo.wLastCapitalDateTime; //最後月息時間
                _ws.Cells["M11"].Value = _agentInfo.wMthInterestAmt / __amtBase; //月息(萬)
                _ws.Cells["M14"].Value = _agentInfo.wTTLFreezeAmt / __amtBase; //凍M
                _ws.Cells["M15"].Value = _agentInfo.wDayPassed; //簽M最長過期天數
                _ws.Cells["M16"].Value = _agentInfo.wDayPassed_F; //已簽海最長過期天數
                _ws.Cells["M17"].Value = _agentInfo.wDayPassed_Y; //已簽營運最長過期天數

                _ws.Cells["E14"].Value = (decimal)_ws.Cells["E15"].Value + (decimal)_ws.Cells["E16"].Value + (decimal)_ws.Cells["E17"].Value - (decimal)_ws.Cells["M14"].Value; //已簽總額(萬)
                _ws.Cells["E12"].Value = (decimal)_ws.Cells["H11"].Value + (decimal)_ws.Cells["J11"].Value + (decimal)_ws.Cells["M11"].Value; //總信貸額(萬) 不包括臨時額
                _ws.Cells["H14"].Value = (decimal)_ws.Cells["H15"].Value + (decimal)_ws.Cells["H16"].Value + (decimal)_ws.Cells["H17"].Value - (decimal)_ws.Cells["M14"].Value; //總過期
                _ws.Cells["J14"].Value = (decimal)_ws.Cells["J15"].Value + (decimal)_ws.Cells["J16"].Value + (decimal)_ws.Cells["J17"].Value; //總M息(萬)

                #endregion

                int _startRow = 11;

                #region 批額歷史 
                foreach (var _rec in _creditTrans) {
                    var _content = "";

                    _content += _rec.wCapitalAmtDiff > 0 ? string.Format("加 {0} {1}, ", _rec.wCapitalAmtDiff / __amtBase, Lang.wCapitalAmt) : (_rec.wCapitalAmtDiff < 0 ? string.Format("減 {0} {1}, ", Math.Abs(_rec.wCapitalAmtDiff) / __amtBase, Lang.wCapitalAmt) : "");
                    _content += _rec.wCashLoanAmtDiff > 0 ? string.Format("加 {0} {1}, ", _rec.wCashLoanAmtDiff / __amtBase, Lang.txtCashLoanAmt) : (_rec.wCashLoanAmtDiff < 0 ? string.Format("減 {0} {1}, ", Math.Abs(_rec.wCashLoanAmtDiff) / __amtBase, Lang.txtCashLoanAmt) : "");
                    _content += _rec.wCreditAmtDiff > 0 ? string.Format("加 {0} {1}, ", _rec.wCreditAmtDiff / __amtBase, Lang.global_txtCreditAmt) : (_rec.wCreditAmtDiff < 0 ? string.Format("減 {0} {1}, ", Math.Abs(_rec.wCreditAmtDiff) / __amtBase, Lang.global_txtCreditAmt) : "");
                    _content += _rec.wCreditCapitalAmtDiff > 0 ? string.Format("加 {0} {1}, ", _rec.wCreditCapitalAmtDiff / __amtBase, Lang.wCreditCapitalAmt) : (_rec.wCreditCapitalAmtDiff < 0 ? string.Format("減 {0} {1}, ", Math.Abs(_rec.wCreditCapitalAmtDiff) / __amtBase, Lang.wCreditCapitalAmt) : "");
                    _content += _rec.wMasterCasinoCreditAmtDiff > 0 ? string.Format("加 {0} {1}, ", _rec.wMasterCasinoCreditAmtDiff / __amtBase, Lang.wMasterCasinoCreditAmt) : (_rec.wMasterCasinoCreditAmtDiff < 0 ? string.Format("減 {0} {1}, ", Math.Abs(_rec.wMasterCasinoCreditAmtDiff) / __amtBase, Lang.wMasterCasinoCreditAmt) : "");
                    _content += _rec.wMthInterestAmtDiff > 0 ? string.Format("加 {0} {1}, ", _rec.wMthInterestAmtDiff / __amtBase, Lang.wMthInterestAmt) : (_rec.wMthInterestAmtDiff < 0 ? string.Format("減 {0} {1}, ", Math.Abs(_rec.wMthInterestAmtDiff) / __amtBase, Lang.wMthInterestAmt) : "");
                    _content += !string.IsNullOrEmpty(_rec.wURemarkDiff) ? string.Format("轉為 {0}", _rec.wURemarkDiff) : "";

                    if (!string.IsNullOrEmpty(_content)) {
                        _content = string.Format("[{0}] ", _rec.wCurrency) + _content;

                        _ws.Cells["N" + _startRow].Value = _rec.wCreateDate;
                        _ws.Cells["N" + _startRow].Style = _ws.Cells["N11"].Style;
                        _ws.Cells.GetSubrange("O" + _startRow, "P" + _startRow).Value = _content;
                        _ws.Cells.GetSubrange("O" + _startRow, "P" + _startRow).Merged = true;
                        _ws.Cells.GetSubrange("O" + _startRow, "P" + _startRow).Style = _ws.Cells.GetSubrange("O11", "P11").Style;

                        _startRow++;
                    }
                }

                if ((_startRow - 1) > 17) {
                    _ws.Cells.GetSubrange("B18", "M" + (_startRow - 1)).Merged = true;
                    _ws.Cells.GetSubrange("B18", "M" + (_startRow - 1)).Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Medium);
                    _ws.Cells.GetSubrange("B18", "M" + (_startRow - 1)).Style.FillPattern.SetPattern(FillPatternStyle.Solid, Color.White, Color.White);
                }

                if ((_startRow - 1) <= 17) {
                    _startRow = 18;
                }

                #endregion

                var _DateStyle = _ws.Cells["R21"].Style;
                _DateStyle.NumberFormat = "0";
                var _NorStyle = _ws.Cells["S21"].Style;
                var _NumStyle = _ws.Cells["U21"].Style;
                var _PerStyle = _ws.Cells["AB21"].Style;
                var _NegStyle = _ws.Cells["AA21"].Style;
                var _RightStyle = _ws.Cells["AF21"].Style;

                var _rollingA = _data.Where(m => m.wShowType == "A").ToList();
                var _rollingB = _data.Where(m => m.wShowType == "B").ToList();
                var _rollingO = _data.Where(m => m.wShowType == "O").ToList();
                var _foreignArea = _data.Where(m => m.wLocation != "macau").ToList();
                var _foreignPoint = _data.Where(m => m.wShowType == "F").ToList();

                int _rowNum = _startRow;
                string _rowNumStr = _rowNum.ToString();

                // A數 ( 連下線 及澳門+海外廳數據 )

                // Handle title and header
                _ws.Cells.GetSubrange("R18", "AF20").CopyTo(_startRow - 1, 1);        

                _rowNum = _rowNum + 3;
                _rowNumStr = _rowNum.ToString();

                var _rollingAStartRow = _rowNum;

                foreach (var _ym in _yearMthLst) {
                    _ws.Cells["B" + _rowNumStr].Value = _ym.wYearMonth;

                    var _rowData = _rollingA.Where(m => m.wYearMonth == _ym.wYearMonth).ToList();
                    if (_rowData != null && _rowData.Count > 0 && (_rowData.Select(m => m.wMaxCapital).Sum() > 0 || _rowData.Select(m => m.wCheckInTimes).Sum() > 0 || _rowData.Select(m => m.wTotRollAmt).Sum() > 0 || _rowData.Select(m => m.wWinLossHKD).Sum() > 0 || _rowData.Select(m => m.wOverdueCount).Sum() > 0)) {
                        _ws.Cells["C" + _rowNumStr].Value = _rowData.Select(m => m.wMaxCapital).Sum() / __amtBase;
                        _ws.Cells["D" + _rowNumStr].Value = _rowData.Select(m => m.wCheckInTimes).Sum();
                        _ws.Cells["E" + _rowNumStr].Value = _rowData.Select(m => m.wCashRollC).Sum() / __amtBase;
                        _ws.Cells["F" + _rowNumStr].Value = _rowData.Select(m => m.wCashRollS).Sum() / __amtBase;
                        _ws.Cells["G" + _rowNumStr].Value = _rowData.Select(m => m.wIOURoll).Sum() / __amtBase;
                        _ws.Cells["H" + _rowNumStr].Value = _rowData.Select(m => m.wCIOURoll).Sum() / __amtBase;
                        _ws.Cells["I" + _rowNumStr].Value = _rowData.Select(m => m.wMIOURoll).Sum() / __amtBase;
                        _ws.Cells["J" + _rowNumStr].Value = _rowData.Select(m => m.wTotRollAmt).Sum() / __amtBase;
                        _ws.Cells["K" + _rowNumStr].Value = _rowData.Select(m => m.wWinLossHKD).Sum() / __amtBase;
                        _ws.Cells["L" + _rowNumStr].Value = _rowData.Select(m => m.wTotRollAmt).Sum() == 0 ? 0 : (_rowData.Select(m => m.wWinLossHKD).Sum() / _rowData.Select(m => m.wTotRollAmt).Sum() * -1);
                        _ws.Cells["M" + _rowNumStr].Value = _rowData.Select(m => m.wTotRollAmt).Sum() == 0 ? 0 : ((_rowData.Select(m => m.wCashRollS).Sum() + _rowData.Select(m => m.wCashRollC).Sum() + _rowData.Select(m => m.wMIOURoll).Sum()) / _rowData.Select(m => m.wTotRollAmt).Sum());
                        _ws.Cells["N" + _rowNumStr].Value = _rowData.Select(m => m.wTotRollAmt).Sum() == 0 ? 0 : ((_rowData.Select(m => m.wIOURoll).Sum() + _rowData.Select(m => m.wCIOURoll).Sum()) / _rowData.Select(m => m.wTotRollAmt).Sum());
                        _ws.Cells["O" + _rowNumStr].Value = _rowData.Select(m => m.wRtnAmtHKD).Sum() / __amtBase;
                        _ws.Cells["P" + _rowNumStr].Value = _rowData.Select(m => m.wOverdueCount).Sum();                        
                    } else {
                        _ws.Cells["C" + _rowNumStr].Value = "-";
                        _ws.Cells["D" + _rowNumStr].Value = "-";
                        _ws.Cells["E" + _rowNumStr].Value = "-";
                        _ws.Cells["F" + _rowNumStr].Value = "-";
                        _ws.Cells["G" + _rowNumStr].Value = "-";
                        _ws.Cells["H" + _rowNumStr].Value = "-";
                        _ws.Cells["I" + _rowNumStr].Value = "-";
                        _ws.Cells["J" + _rowNumStr].Value = "-";
                        _ws.Cells["K" + _rowNumStr].Value = "-";
                        _ws.Cells["L" + _rowNumStr].Value = "-";
                        _ws.Cells["M" + _rowNumStr].Value = "-";
                        _ws.Cells["N" + _rowNumStr].Value = "-";
                        _ws.Cells["O" + _rowNumStr].Value = "-";
                        _ws.Cells["P" + _rowNumStr].Value = "-";
                    }

                    _rowNum++;
                    _rowNumStr = _rowNum.ToString();
                }

                _ws.Cells.GetSubrange("B" + _rollingAStartRow, "D" + (_rowNum - 1)).Style = _NorStyle;
                _ws.Cells.GetSubrange("B" + _rollingAStartRow, "B" + (_rowNum - 1)).Style = _DateStyle;
                _ws.Cells.GetSubrange("E" + _rollingAStartRow, "K" + (_rowNum - 1)).Style = _NumStyle;
                _ws.Cells.GetSubrange("O" + _rollingAStartRow, "P" + (_rowNum - 1)).Style = _NumStyle;
                _ws.Cells.GetSubrange("L" + _rollingAStartRow, "N" + (_rowNum - 1)).Style = _PerStyle;
                _ws.Cells.GetSubrange("K" + _rollingAStartRow, "K" + (_rowNum - 1)).Style = _NegStyle;
                _ws.Cells.GetSubrange("P" + _rollingAStartRow, "P" + (_rowNum - 1)).Style = _RightStyle;
                ////_ws.Cells.GetSubrange("B" + _startRow, "P" + (_rowNum - 1)).Style.NumberFormat = "#,##0.0###;-#,##0.0###";

                // Rolling B Title

                _ws.Cells.GetSubrange("R47", "AF48").CopyTo(_rowNum - 1, 1);

                _rowNum = _rowNum + 2;
                _rowNumStr = _rowNum.ToString();

                var _rollingBStartRow = _rowNum;

                foreach (var _ym in _yearMthLst) {
                    _ws.Cells["B" + _rowNumStr].Value = _ym.wYearMonth;

                    var _rowData = _rollingB.Where(m => m.wYearMonth == _ym.wYearMonth).ToList();
                    if (_rowData != null && _rowData.Count > 0 && (_rowData.Select(m => m.wMaxCapital).Sum() > 0 || _rowData.Select(m => m.wCheckInTimes).Sum() > 0 || _rowData.Select(m => m.wTotRollAmt).Sum() > 0 || _rowData.Select(m => m.wWinLossHKD).Sum() > 0)) {
                        _ws.Cells["C" + _rowNumStr].Value = _rowData.Select(m => m.wMaxCapital).Sum() / __amtBase;
                        _ws.Cells["D" + _rowNumStr].Value = _rowData.Select(m => m.wCheckInTimes).Sum();
                        _ws.Cells["E" + _rowNumStr].Value = _rowData.Select(m => m.wCashRollC).Sum() / __amtBase;
                        _ws.Cells["F" + _rowNumStr].Value = _rowData.Select(m => m.wCashRollS).Sum() / __amtBase;
                        _ws.Cells["G" + _rowNumStr].Value = _rowData.Select(m => m.wIOURoll).Sum() / __amtBase;
                        _ws.Cells["H" + _rowNumStr].Value = _rowData.Select(m => m.wCIOURoll).Sum() / __amtBase;
                        _ws.Cells["I" + _rowNumStr].Value = _rowData.Select(m => m.wMIOURoll).Sum() / __amtBase;
                        _ws.Cells["J" + _rowNumStr].Value = _rowData.Select(m => m.wTotRollAmt).Sum() / __amtBase;
                        _ws.Cells["K" + _rowNumStr].Value = _rowData.Select(m => m.wWinLossHKD).Sum() / __amtBase;
                        _ws.Cells["L" + _rowNumStr].Value = _rowData.Select(m => m.wTotRollAmt).Sum() == 0 ? 0 : (_rowData.Select(m => m.wWinLossHKD).Sum() / _rowData.Select(m => m.wTotRollAmt).Sum() * -1);
                        _ws.Cells["M" + _rowNumStr].Value = _rowData.Select(m => m.wTotRollAmt).Sum() == 0 ? 0 : ((_rowData.Select(m => m.wCashRollS).Sum() + _rowData.Select(m => m.wCashRollC).Sum() + _rowData.Select(m => m.wMIOURoll).Sum()) / _rowData.Select(m => m.wTotRollAmt).Sum());
                        _ws.Cells["N" + _rowNumStr].Value = _rowData.Select(m => m.wTotRollAmt).Sum() == 0 ? 0 : ((_rowData.Select(m => m.wIOURoll).Sum() + _rowData.Select(m => m.wCIOURoll).Sum()) / _rowData.Select(m => m.wTotRollAmt).Sum());
                        //_ws.Cells["O" + _rowNumStr].Value = "";
                        //_ws.Cells["P" + _rowNumStr].Value = "";                        
                    } else {
                        _ws.Cells["C" + _rowNumStr].Value = "-";
                        _ws.Cells["D" + _rowNumStr].Value = "-";
                        _ws.Cells["E" + _rowNumStr].Value = "-";
                        _ws.Cells["F" + _rowNumStr].Value = "-";
                        _ws.Cells["G" + _rowNumStr].Value = "-";
                        _ws.Cells["H" + _rowNumStr].Value = "-";
                        _ws.Cells["I" + _rowNumStr].Value = "-";
                        _ws.Cells["J" + _rowNumStr].Value = "-";
                        _ws.Cells["K" + _rowNumStr].Value = "-";
                        _ws.Cells["L" + _rowNumStr].Value = "-";
                        _ws.Cells["M" + _rowNumStr].Value = "-";
                        _ws.Cells["N" + _rowNumStr].Value = "-";
                        //_ws.Cells["O" + _rowNumStr].Value = "";
                        //_ws.Cells["P" + _rowNumStr].Value = "";
                    }

                    _ws.Cells["O" + _rowNumStr].Style.FillPattern.SetPattern(FillPatternStyle.Solid, Color.LightGray, Color.LightGray);
                    _ws.Cells["P" + _rowNumStr].Style.FillPattern.SetPattern(FillPatternStyle.Solid, Color.LightGray, Color.LightGray);
                    _ws.Cells["P" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Medium);

                    _rowNum++;
                    _rowNumStr = _rowNum.ToString();
                }

                _ws.Cells.GetSubrange("B" + _rollingBStartRow, "D" + (_rowNum - 1)).Style = _NorStyle;
                _ws.Cells.GetSubrange("B" + _rollingBStartRow, "B" + (_rowNum - 1)).Style = _DateStyle;
                _ws.Cells.GetSubrange("E" + _rollingBStartRow, "K" + (_rowNum - 1)).Style = _NumStyle;
                //_ws.Cells.GetSubrange("O" + _startRow, "P" + (_rowNum - 1)).Style = _NumStyle;
                _ws.Cells.GetSubrange("L" + _rollingBStartRow, "N" + (_rowNum - 1)).Style = _PerStyle;
                _ws.Cells.GetSubrange("K" + _rollingBStartRow, "K" + (_rowNum - 1)).Style = _NegStyle;

                // 營   運 Title

                _ws.Cells.GetSubrange("R75", "AF76").CopyTo(_rowNum - 1, 1);

                _rowNum = _rowNum + 2;
                _rowNumStr = _rowNum.ToString();

                var _rollingOStartRow = _rowNum;

                foreach (var _ym in _yearMthLst) {
                    _ws.Cells["B" + _rowNumStr].Value = _ym.wYearMonth;

                    var _rowData = _rollingO.Where(m => m.wYearMonth == _ym.wYearMonth).ToList();
                    if (_rowData != null && _rowData.Count > 0 && (_rowData.Select(m => m.wMaxCapital).Sum() > 0 || _rowData.Select(m => m.wCheckInTimes).Sum() > 0 || _rowData.Select(m => m.wTotRollAmt).Sum() > 0 || _rowData.Select(m => m.wWinLossHKD).Sum() > 0)) {
                        _ws.Cells["C" + _rowNumStr].Value = _rowData.Select(m => m.wMaxCapital).Sum() / __amtBase;
                        _ws.Cells["D" + _rowNumStr].Value = _rowData.Select(m => m.wCheckInTimes).Sum();
                        _ws.Cells["E" + _rowNumStr].Value = _rowData.Select(m => m.wCashRollS).Sum() / __amtBase;
                        _ws.Cells["F" + _rowNumStr].Value = _rowData.Select(m => m.wIOURoll).Sum() / __amtBase;
                        _ws.Cells["G" + _rowNumStr].Value = _rowData.Select(m => m.wTotRollAmt).Sum() / __amtBase;
                        _ws.Cells["H" + _rowNumStr].Value = _rowData.Select(m => m.wWinLossHKD).Sum() / __amtBase;
                        _ws.Cells["I" + _rowNumStr].Value = _rowData.Select(m => m.wTotRollAmt).Sum() == 0 ? 0 : (_rowData.Select(m => m.wWinLossHKD).Sum() / _rowData.Select(m => m.wTotRollAmt).Sum() * -1);
                        _ws.Cells["J" + _rowNumStr].Value = _rowData.Select(m => m.wTotRollAmt).Sum() == 0 ? 0 : ((_rowData.Select(m => m.wCashRollS).Sum() + _rowData.Select(m => m.wCashRollC).Sum() + _rowData.Select(m => m.wMIOURoll).Sum()) / _rowData.Select(m => m.wTotRollAmt).Sum());
                        _ws.Cells["K" + _rowNumStr].Value = _rowData.Select(m => m.wTotRollAmt).Sum() == 0 ? 0 : ((_rowData.Select(m => m.wIOURoll).Sum() + _rowData.Select(m => m.wCIOURoll).Sum()) / _rowData.Select(m => m.wTotRollAmt).Sum());
                        //_ws.Cells["L" + _rowNumStr].Value = _rowData.wTotRollAmt == 0 ? 0 : (_rowData.wWinLossHKD / _rowData.wTotRollAmt * -1);
                        //_ws.Cells["M" + _rowNumStr].Value = _rowData.wTotRollAmt == 0 ? 0 : ((_rowData.wCashRollS + _rowData.wCashRollC + _rowData.wMIOURoll) / _rowData.wTotRollAmt);
                        //_ws.Cells["N" + _rowNumStr].Value = _rowData.wTotRollAmt == 0 ? 0 : ((_rowData.wIOURoll + _rowData.wCIOURoll) / _rowData.wTotRollAmt);
                        //_ws.Cells["O" + _rowNumStr].Value = "";
                        //_ws.Cells["P" + _rowNumStr].Value = "";                        
                    } else {
                        _ws.Cells["C" + _rowNumStr].Value = "-";
                        _ws.Cells["D" + _rowNumStr].Value = "-";
                        _ws.Cells["E" + _rowNumStr].Value = "-";
                        _ws.Cells["F" + _rowNumStr].Value = "-";
                        _ws.Cells["G" + _rowNumStr].Value = "-";
                        _ws.Cells["H" + _rowNumStr].Value = "-";
                        _ws.Cells["I" + _rowNumStr].Value = "-";
                        _ws.Cells["J" + _rowNumStr].Value = "-";
                        _ws.Cells["K" + _rowNumStr].Value = "-";
                        //_ws.Cells["L" + _rowNumStr].Value = "-";
                        //_ws.Cells["M" + _rowNumStr].Value = "-";
                        //_ws.Cells["N" + _rowNumStr].Value = "-";
                        //_ws.Cells["O" + _rowNumStr].Value = "";
                        //_ws.Cells["P" + _rowNumStr].Value = "";
                    }

                    _ws.Cells["L" + _rowNumStr].Style.FillPattern.SetPattern(FillPatternStyle.Solid, Color.LightGray, Color.LightGray);
                    _ws.Cells["M" + _rowNumStr].Style.FillPattern.SetPattern(FillPatternStyle.Solid, Color.LightGray, Color.LightGray);
                    _ws.Cells["N" + _rowNumStr].Style.FillPattern.SetPattern(FillPatternStyle.Solid, Color.LightGray, Color.LightGray);
                    _ws.Cells["O" + _rowNumStr].Style.FillPattern.SetPattern(FillPatternStyle.Solid, Color.LightGray, Color.LightGray);
                    _ws.Cells["P" + _rowNumStr].Style.FillPattern.SetPattern(FillPatternStyle.Solid, Color.LightGray, Color.LightGray);
                    _ws.Cells["P" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Medium);

                    _rowNum++;
                    _rowNumStr = _rowNum.ToString();
                }

                _ws.Cells.GetSubrange("B" + _rollingOStartRow, "D" + (_rowNum - 1)).Style = _NorStyle;
                _ws.Cells.GetSubrange("B" + _rollingOStartRow, "B" + (_rowNum - 1)).Style = _DateStyle;
                _ws.Cells.GetSubrange("E" + _rollingOStartRow, "H" + (_rowNum - 1)).Style = _NumStyle;
                //_ws.Cells.GetSubrange("O" + _startRow, "P" + (_rowNum - 1)).Style = _NumStyle;
                _ws.Cells.GetSubrange("I" + _rollingOStartRow, "K" + (_rowNum - 1)).Style = _PerStyle;
                _ws.Cells.GetSubrange("H" + _rollingOStartRow, "H" + (_rowNum - 1)).Style = _NegStyle;

                // 海外廳 Title     

                _ws.Cells.GetSubrange("R103", "AF104").CopyTo(_rowNum - 1, 1);

                _rowNum = _rowNum + 2;
                _rowNumStr = _rowNum.ToString();

                var _rollingFAStartRow = _rowNum;

                foreach (var _ym in _yearMthLst) {
                    _ws.Cells["B" + _rowNumStr].Value = _ym.wYearMonth;

                    var _rowData = _foreignArea.Where(m => m.wYearMonth == _ym.wYearMonth).ToList();
                    if (_rowData != null && _rowData.Count > 0 && (_rowData.Select(m => m.wMaxCapital).Sum() > 0 || _rowData.Select(m => m.wCheckInTimes).Sum() > 0 || _rowData.Select(m => m.wTotRollAmt).Sum() > 0 || _rowData.Select(m => m.wWinLossHKD).Sum() > 0)) {
                        _ws.Cells["C" + _rowNumStr].Value = _rowData.Select(m => m.wMaxCapital).Sum() / __amtBase;
                        _ws.Cells["D" + _rowNumStr].Value = _rowData.Select(m => m.wCheckInTimes).Sum();
                        _ws.Cells["E" + _rowNumStr].Value = _rowData.Select(m => m.wCashRollC).Sum() / __amtBase;
                        _ws.Cells["F" + _rowNumStr].Value = _rowData.Select(m => m.wCashRollS).Sum() / __amtBase;
                        _ws.Cells["G" + _rowNumStr].Value = _rowData.Select(m => m.wIOURoll).Sum() / __amtBase;
                        _ws.Cells["H" + _rowNumStr].Value = _rowData.Select(m => m.wCIOURoll).Sum() / __amtBase;
                        _ws.Cells["I" + _rowNumStr].Value = _rowData.Select(m => m.wMIOURoll).Sum() / __amtBase;
                        _ws.Cells["J" + _rowNumStr].Value = _rowData.Select(m => m.wTotRollAmt).Sum() / __amtBase;
                        _ws.Cells["K" + _rowNumStr].Value = _rowData.Select(m => m.wWinLossHKD).Sum() / __amtBase;
                        _ws.Cells["L" + _rowNumStr].Value = _rowData.Select(m => m.wTotRollAmt).Sum() == 0 ? 0 : (_rowData.Select(m => m.wWinLossHKD).Sum() / _rowData.Select(m => m.wTotRollAmt).Sum() * -1);
                        _ws.Cells["M" + _rowNumStr].Value = _rowData.Select(m => m.wTotRollAmt).Sum() == 0 ? 0 : ((_rowData.Select(m => m.wCashRollS).Sum() + _rowData.Select(m => m.wCashRollC).Sum() + _rowData.Select(m => m.wMIOURoll).Sum()) / _rowData.Select(m => m.wTotRollAmt).Sum());
                        _ws.Cells["N" + _rowNumStr].Value = _rowData.Select(m => m.wTotRollAmt).Sum() == 0 ? 0 : ((_rowData.Select(m => m.wIOURoll).Sum() + _rowData.Select(m => m.wCIOURoll).Sum()) / _rowData.Select(m => m.wTotRollAmt).Sum());
                        //_ws.Cells["O" + _rowNumStr].Value = "";
                        //_ws.Cells["P" + _rowNumStr].Value = "";                        
                    } else {
                        _ws.Cells["C" + _rowNumStr].Value = "-";
                        _ws.Cells["D" + _rowNumStr].Value = "-";
                        _ws.Cells["E" + _rowNumStr].Value = "-";
                        _ws.Cells["F" + _rowNumStr].Value = "-";
                        _ws.Cells["G" + _rowNumStr].Value = "-";
                        _ws.Cells["H" + _rowNumStr].Value = "-";
                        _ws.Cells["I" + _rowNumStr].Value = "-";
                        _ws.Cells["J" + _rowNumStr].Value = "-";
                        _ws.Cells["K" + _rowNumStr].Value = "-";
                        _ws.Cells["L" + _rowNumStr].Value = "-";
                        _ws.Cells["M" + _rowNumStr].Value = "-";
                        _ws.Cells["N" + _rowNumStr].Value = "-";
                        //_ws.Cells["O" + _rowNumStr].Value = "";
                        //_ws.Cells["P" + _rowNumStr].Value = "";
                    }

                    _ws.Cells["O" + _rowNumStr].Style.FillPattern.SetPattern(FillPatternStyle.Solid, Color.LightGray, Color.LightGray);
                    _ws.Cells["P" + _rowNumStr].Style.FillPattern.SetPattern(FillPatternStyle.Solid, Color.LightGray, Color.LightGray);
                    _ws.Cells["P" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Medium);

                    _rowNum++;
                    _rowNumStr = _rowNum.ToString();
                }

                _ws.Cells.GetSubrange("B" + _rollingFAStartRow, "D" + (_rowNum - 1)).Style = _NorStyle;
                _ws.Cells.GetSubrange("B" + _rollingFAStartRow, "B" + (_rowNum - 1)).Style = _DateStyle;
                _ws.Cells.GetSubrange("E" + _rollingFAStartRow, "K" + (_rowNum - 1)).Style = _NumStyle;
                //_ws.Cells.GetSubrange("O" + _startRow, "P" + (_rowNum - 1)).Style = _NumStyle;
                _ws.Cells.GetSubrange("L" + _rollingFAStartRow, "N" + (_rowNum - 1)).Style = _PerStyle;
                _ws.Cells.GetSubrange("K" + _rollingFAStartRow, "K" + (_rowNum - 1)).Style = _NegStyle;

                // 海外點 Title

                _ws.Cells.GetSubrange("R131", "AF132").CopyTo(_rowNum - 1, 1);

                _rowNum = _rowNum + 2;
                _rowNumStr = _rowNum.ToString();

                var _rollingFPStartRow = _rowNum;

                foreach (var _ym in _yearMthLst) {
                    _ws.Cells["B" + _rowNumStr].Value = _ym.wYearMonth;

                    var _rowData = _foreignPoint.Where(m => m.wYearMonth == _ym.wYearMonth).ToList();
                    if (_rowData != null && _rowData.Count > 0 && (_rowData.Select(m => m.wMaxCapital).Sum() > 0 || _rowData.Select(m => m.wCheckInTimes).Sum() > 0 || _rowData.Select(m => m.wTotRollAmt).Sum() > 0 || _rowData.Select(m => m.wWinLossHKD).Sum() > 0)) {
                        _ws.Cells["C" + _rowNumStr].Value = _rowData.Select(m => m.wMaxCapital).Sum() / __amtBase;
                        _ws.Cells["D" + _rowNumStr].Value = _rowData.Select(m => m.wCheckInTimes).Sum();
                        _ws.Cells["E" + _rowNumStr].Value = _rowData.Select(m => m.wGameSite).FirstOrDefault();
                        _ws.Cells["F" + _rowNumStr].Value = _rowData.Select(m => m.wTotRollAmt).Sum() / __amtBase;
                        _ws.Cells["G" + _rowNumStr].Value = _rowData.Select(m => m.wWinLossHKD).Sum() / __amtBase;
                        _ws.Cells["H" + _rowNumStr].Value = _rowData.Select(m => m.wTotRollAmt).Sum() == 0 ? 0 : (_rowData.Select(m => m.wWinLossHKD).Sum() / _rowData.Select(m => m.wTotRollAmt).Sum() * -1);
                        //_ws.Cells["I" + _rowNumStr].Value = _rowData.wTotRollAmt == 0 ? 0 : (_rowData.wWinLossHKD / _rowData.wTotRollAmt * -1);
                        //_ws.Cells["J" + _rowNumStr].Value = _rowData.wTotRollAmt == 0 ? 0 : ((_rowData.wCashRollS + _rowData.wCashRollC + _rowData.wMIOURoll) / _rowData.wTotRollAmt);
                        //_ws.Cells["K" + _rowNumStr].Value = _rowData.wTotRollAmt == 0 ? 0 : ((_rowData.wIOURoll + _rowData.wCIOURoll) / _rowData.wTotRollAmt);
                        //_ws.Cells["L" + _rowNumStr].Value = _rowData.wTotRollAmt == 0 ? 0 : (_rowData.wWinLossHKD / _rowData.wTotRollAmt * -1);
                        //_ws.Cells["M" + _rowNumStr].Value = _rowData.wTotRollAmt == 0 ? 0 : ((_rowData.wCashRollS + _rowData.wCashRollC + _rowData.wMIOURoll) / _rowData.wTotRollAmt);
                        //_ws.Cells["N" + _rowNumStr].Value = _rowData.wTotRollAmt == 0 ? 0 : ((_rowData.wIOURoll + _rowData.wCIOURoll) / _rowData.wTotRollAmt);
                        //_ws.Cells["O" + _rowNumStr].Value = "";
                        //_ws.Cells["P" + _rowNumStr].Value = "";                        
                    } else {
                        _ws.Cells["C" + _rowNumStr].Value = "-";
                        _ws.Cells["D" + _rowNumStr].Value = "-";
                        _ws.Cells["E" + _rowNumStr].Value = "-";
                        _ws.Cells["F" + _rowNumStr].Value = "-";
                        _ws.Cells["G" + _rowNumStr].Value = "-";
                        _ws.Cells["H" + _rowNumStr].Value = "-";
                        //_ws.Cells["I" + _rowNumStr].Value = "-";
                        //_ws.Cells["J" + _rowNumStr].Value = "-";
                        //_ws.Cells["K" + _rowNumStr].Value = "-";
                        //_ws.Cells["L" + _rowNumStr].Value = "-";
                        //_ws.Cells["M" + _rowNumStr].Value = "-";
                        //_ws.Cells["N" + _rowNumStr].Value = "-";
                        //_ws.Cells["O" + _rowNumStr].Value = "";
                        //_ws.Cells["P" + _rowNumStr].Value = "";
                    }

                    _ws.Cells["I" + _rowNumStr].Style.FillPattern.SetPattern(FillPatternStyle.Solid, Color.LightGray, Color.LightGray);
                    _ws.Cells["J" + _rowNumStr].Style.FillPattern.SetPattern(FillPatternStyle.Solid, Color.LightGray, Color.LightGray);
                    _ws.Cells["K" + _rowNumStr].Style.FillPattern.SetPattern(FillPatternStyle.Solid, Color.LightGray, Color.LightGray);
                    _ws.Cells["L" + _rowNumStr].Style.FillPattern.SetPattern(FillPatternStyle.Solid, Color.LightGray, Color.LightGray);
                    _ws.Cells["M" + _rowNumStr].Style.FillPattern.SetPattern(FillPatternStyle.Solid, Color.LightGray, Color.LightGray);
                    _ws.Cells["N" + _rowNumStr].Style.FillPattern.SetPattern(FillPatternStyle.Solid, Color.LightGray, Color.LightGray);
                    _ws.Cells["O" + _rowNumStr].Style.FillPattern.SetPattern(FillPatternStyle.Solid, Color.LightGray, Color.LightGray);
                    _ws.Cells["P" + _rowNumStr].Style.FillPattern.SetPattern(FillPatternStyle.Solid, Color.LightGray, Color.LightGray);
                    _ws.Cells["P" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Medium);

                    _rowNum++;
                    _rowNumStr = _rowNum.ToString();
                }

                _ws.Cells.GetSubrange("B" + _rollingFPStartRow, "E" + (_rowNum - 1)).Style = _NorStyle;
                _ws.Cells.GetSubrange("B" + _rollingFPStartRow, "B" + (_rowNum - 1)).Style = _DateStyle;
                _ws.Cells.GetSubrange("F" + _rollingFPStartRow, "G" + (_rowNum - 1)).Style = _NumStyle;
                //_ws.Cells.GetSubrange("O" + _startRow, "P" + (_rowNum - 1)).Style = _NumStyle;
                _ws.Cells.GetSubrange("H" + _rollingFPStartRow, "H" + (_rowNum - 1)).Style = _PerStyle;
                _ws.Cells.GetSubrange("G" + _rollingFPStartRow, "G" + (_rowNum - 1)).Style = _NegStyle;

                _ws.Cells.GetSubrange("R1", "AF130").Merged = false;
                var maxCols = _ws.CalculateMaxUsedColumns();

                while (maxCols > 17) {
                    _ws.Columns[maxCols - 1].Delete();
                    maxCols = _ws.CalculateMaxUsedColumns();
                }

                return ExportExcelStream(__excel);
            } catch (Exception ex) {
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }
            return __streamArr;
        }
    }
}