using GemBox.Spreadsheet;
using Newtonsoft.Json;
using RollsMary.Data.DataContext.SUNERP.ReportContext;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Linq;
using System.Text.RegularExpressions;

namespace RollsMary.Data.Infos.Report {
    public class ExRptGiftSummary : BaseExcelReport, IExcelReport {

        public ExRptGiftSummary(NameValueCollection valCollect) {
            __valCollect = valCollect;
        }

        public class Giftlst {
            public long GiftTicketRID { get; set; }
            public string GiftTicketName { get; set; }
            public string IssueRule { get; set; }
            public string CategoryCode { get; set; }
            public int Col { get; set; }
        }

        public byte[] ExportExcelReport() {
            string pGiftTicketLstJSON = "";
            string _templatePath = __currDirectory + "ExcelTemplate\\ExRptGiftSummary.xlsx"; //  Server.MapPath("~/ExcelTemplate/AtRptCustWinLossTemp2.xlsx");
            ReportInfo _info = new ReportInfo();
            try {
                //wcf start
                var rpt = new ReportInfo();

                List<GetRptGiftSummaryResult> _allLst = rpt.GetRptGiftSummary(ref pGiftTicketLstJSON);

                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _ws = __excel.Worksheets[0];
                ///Insert GiftLst
                int __StartGiftCol = 7;
                int __StartGiftRow = 2;
                bool _IsAddMonthlyCol = false;
                bool _IsAddYearlyCol = false;

                var _GiftLst = JsonConvert.DeserializeObject<List<Giftlst>>(pGiftTicketLstJSON);

                _ws.Cells[GenExcelCol(__StartGiftCol) + (__StartGiftRow - 1).ToString()].Value = "一次性禮遇";

                foreach (var item in _GiftLst) {

                    _ws.Cells[GenExcelCol(__StartGiftCol) + __StartGiftRow.ToString()].Value = item.GiftTicketName;
                    _ws.Cells[GenExcelCol(__StartGiftCol + 1) + __StartGiftRow.ToString()].Value = "禮遇次數";
                    _ws.Cells[GenExcelCol(__StartGiftCol + 2) + __StartGiftRow.ToString()].Value = "已用禮遇次數";
                    _ws.Cells[GenExcelCol(__StartGiftCol + 3) + __StartGiftRow.ToString()].Value = "尚餘禮遇次數";

                    if (item.IssueRule == "MONTHLY" && _IsAddMonthlyCol == false) {
                        _ws.Cells[GenExcelCol(__StartGiftCol) + (__StartGiftRow - 1).ToString()].Value = "每月一次禮遇";
                        _IsAddMonthlyCol = true;
                    }
                    if (item.IssueRule == "YEARLY" && _IsAddYearlyCol == false) {
                        _ws.Cells[GenExcelCol(__StartGiftCol) + (__StartGiftRow - 1).ToString()].Value = "每年一次禮遇";
                        _IsAddYearlyCol = true;
                    }
                    item.Col = __StartGiftCol;
                    __StartGiftCol = __StartGiftCol + 4;
                }
                _ws.Cells[GenExcelCol(__StartGiftCol) + __StartGiftRow.ToString()].Value = "負責助理";
                //Insert Data
                int _startRowNum = 3;
                int _startColNum = 0;
                bool _GoNextRow = false;
                string _LastAgentCodeIn = "";
                List<long> _ticketRIDLst = new List<long>();
                if (_allLst.Count > 0) {
                    foreach (var item in _allLst) {
                        // Settle
                        if (item.AgentCodeIn != _LastAgentCodeIn) {
                            if (_GoNextRow == true) {
                                _startRowNum++;
                                _ticketRIDLst.Clear();
                            }
                            _ws.Cells[GenExcelCol(_startColNum) + (_startRowNum).ToString()].Value = item.AgentCode;
                            _ws.Cells[GenExcelCol(_startColNum + 1) + (_startRowNum).ToString()].Value = item.GiftStatus;
                            _ws.Cells[GenExcelCol(_startColNum + 2) + (_startRowNum).ToString()].Value = item.ServiceStatus;
                            _ws.Cells[GenExcelCol(_startColNum + 3) + (_startRowNum).ToString()].Value = item.CurrentAccountTypeUpdDt;
                            _ws.Cells[GenExcelCol(_startColNum + 4) + (_startRowNum).ToString()].Value = AccountTypeMap(item.CurrentAccountType);
                            _ws.Cells[GenExcelCol(_startColNum + 5) + (_startRowNum).ToString()].Value = AccountTypeMap(item.LastAccountType);
                            _ws.Cells[GenExcelCol(_startColNum + 6) + (_startRowNum).ToString()].Value = item.LastAccountTypeUpdDt;
                            _LastAgentCodeIn = item.AgentCodeIn;
                            if (_GoNextRow == false) {
                                _GoNextRow = true;
                            }
                        }
                        foreach (var gift in _GiftLst) {
                            _ws.Cells[GenExcelCol(gift.Col) + _startRowNum.ToString()].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                            _ws.Cells[GenExcelCol(gift.Col + 1) + _startRowNum.ToString()].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                            _ws.Cells[GenExcelCol(gift.Col + 2) + _startRowNum.ToString()].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                            _ws.Cells[GenExcelCol(gift.Col + 3) + _startRowNum.ToString()].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                            if (gift.GiftTicketRID == item.GiftTicketRID) {
                                _ws.Cells[GenExcelCol(gift.Col) + _startRowNum.ToString()].Value = "Y";
                                _ws.Cells[GenExcelCol(gift.Col + 1) + _startRowNum.ToString()].Value = item.Qty;
                                _ws.Cells[GenExcelCol(gift.Col + 2) + _startRowNum.ToString()].Value = item.UsedQty;
                                _ws.Cells[GenExcelCol(gift.Col + 3) + _startRowNum.ToString()].Value = item.RemainingQty;
                                _ticketRIDLst.Add((long)item.GiftTicketRID);
                            } else {
                                if (_ticketRIDLst.Contains(gift.GiftTicketRID)) {
                                    continue;
                                }
                                _ws.Cells[GenExcelCol(gift.Col) + _startRowNum.ToString()].Value = "N";
                                _ws.Cells[GenExcelCol(gift.Col + 1) + _startRowNum.ToString()].Value = 0;
                                _ws.Cells[GenExcelCol(gift.Col + 2) + _startRowNum.ToString()].Value = 0;
                                _ws.Cells[GenExcelCol(gift.Col + 3) + _startRowNum.ToString()].Value = 0;
                            }
                        }
                    }
                } else {
                    _ws.Cells["A" + _startRowNum.ToString()].Value = Lang.txtMsgNoRecord;
                }

                return ExportExcelStream(__excel);
                // end wcf*/
            } catch (Exception ex) {
                //  Response.Write(ex.Message);
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }

            return __streamArr;
        }

        private string GetLogType(string item) {
            if (string.IsNullOrEmpty(item)) {
                return "";
            }

            string rtnStr = string.Empty;
            List<string> strs = Regex.Split(item, ",").ToList();
            foreach (var value in strs) {
                if (!string.IsNullOrEmpty(value)) {
                    rtnStr = rtnStr + (string)new Share.Helper.Converters.OptionConverter().Convert(value, null, Share.Global.OptionLst.CustWinLossLogTypeOptLst.Options, null) + ", ";
                }

            }

            return rtnStr;
        }

        private bool IsLogTypeExists(string operationType, string item) {
            bool rtn = false;
            int _logTyp = 0;

            if (string.IsNullOrEmpty(operationType) || !int.TryParse(item, out _logTyp)) {
                return false;
            }

            List<string> strs = Regex.Split(operationType, ",").ToList();
            List<int> LogTypeList = strs.Where(r => int.TryParse(r, out _logTyp)).Select(s => Convert.ToInt32(s)).ToList();
            rtn = LogTypeList.Contains(Convert.ToInt32(item));

            return rtn;
        }

        private string GenExcelCol(int num) {
            string str = "";
            char achar;
            int mod;
            while (true) {
                mod = (num % 26) + 65;
                num = (int)(num / 26);
                achar = (char)mod;
                str = achar + str;
                if (num > 0) num--;
                else if (num == 0)
                    break;
            }
            return str;
        }
        private string AccountTypeMap(String TypeCode) {
            string TypeName = "";
            switch (TypeCode) {
                case "N01":
                    TypeName = Lang.global_txtAgentAccountType_N01;
                    break;
                case "G01":
                    TypeName = Lang.global_txtAgentAccountType_G01;
                    break;
                case "G02":
                    TypeName = Lang.global_txtAgentAccountType_G02;
                    break;
                case "G03":
                    TypeName = Lang.global_txtAgentAccountType_G03;
                    break;
                case "G04":
                    TypeName = Lang.global_txtAgentAccountType_G04;
                    break;
                case "G05":
                    TypeName = Lang.global_txtAgentAccountType_G05;
                    break;
                case "G06":
                    TypeName = Lang.global_txtAgentAccountType_G06;
                    break;
                case "A01":
                    TypeName = Lang.global_txtAgentAccountType_A01;
                    break;
                case "A02":
                    TypeName = Lang.global_txtAgentAccountType_A02;
                    break;
                case "A03":
                    TypeName = Lang.global_txtAgentAccountType_A03;
                    break;
                case "A04":
                    TypeName = Lang.global_txtAgentAccountType_A04;
                    break;
                case "S01":
                    TypeName = Lang.global_txtAgentAccountType_S01;
                    break;
                case "S02":
                    TypeName = Lang.global_txtAgentAccountType_S02;
                    break;
                default:
                    TypeName = "";
                    break;
            }


            return TypeName;

        }
    }

}
