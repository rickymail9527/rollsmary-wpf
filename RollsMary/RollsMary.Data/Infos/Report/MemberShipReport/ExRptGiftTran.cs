using GemBox.Spreadsheet;
using Newtonsoft.Json;
using RollsMary.Data.DataContext.SUNERP.ReportContext;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Linq;
using System.Text.RegularExpressions;

namespace RollsMary.Data.Infos.Report {
    public class ExRptGiftTran : BaseExcelReport, IExcelReport {

        public ExRptGiftTran(NameValueCollection valCollect) {
            __valCollect = valCollect;
        }

        public class Json {
            public string AgentCodeIn { get; set; }
            public string IssuedFrom { get; set; }
            public string IssuedTo { get; set; }
            public long? GiftTicketRID { get; set; }
        }

        public byte[] ExportExcelReport() {
            long? pGiftTicketRID = null;

            if (__valCollect["pAgentCodeIn"] == "") __valCollect["pAgentCodeIn"] = null;
            if (__valCollect["pIssueFDate"] == "") __valCollect["pIssueFDate"] = null;
            if (__valCollect["pIssueTDate"] == "") __valCollect["pIssueTDate"] = null;
            if (!string.IsNullOrEmpty(__valCollect["pGiftTicketRID"])) {
                pGiftTicketRID = long.Parse(__valCollect["pGiftTicketRID"]);
            }

            string _templatePath = __currDirectory + "ExcelTemplate\\ExRptGiftTran.xlsx"; //  Server.MapPath("~/ExcelTemplate/AtRptCustWinLossTemp2.xlsx");
            ReportInfo _info = new ReportInfo();
            try {
                //wcf start
                Json jsondata = new Json {
                    AgentCodeIn = __valCollect["pAgentCodeIn"],
                    IssuedFrom = __valCollect["pIssueFDate"],
                    IssuedTo = __valCollect["pIssueTDate"],
                    GiftTicketRID = pGiftTicketRID,
                };

                string json = JsonConvert.SerializeObject(jsondata);

                var rpt = new ReportInfo();

                List<GetRptGiftTranResult> _allLst = rpt.GetRptGiftTran(json);

                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _ws = __excel.Worksheets[0];
                int _StartRowNum = 2;


                int _startRowNum = _StartRowNum;

                if (_allLst.Count > 0) {
                    foreach (var item in _allLst) {
                        switch (item.GiftStatus) {
                            case "ISSUED":
                                item.GiftStatus = Lang.ISSUED;
                                break;
                            case "REDEEMED":
                                item.GiftStatus = Lang.REDEEMED;
                                break;
                            case "CANCELLED":
                                item.GiftStatus = Lang.CANCELLED;
                                break;
                            case "CANCEL_REDEEMED":
                                item.GiftStatus = Lang.CANCEL_REDEEMED;
                                break;
                            case "DELETED":
                                item.GiftStatus = Lang.DELETED;
                                break;
                            case "EXPIRED":
                                item.GiftStatus = Lang.EXPIRED;
                                break;
                            default:
                                item.GiftStatus = "";
                                break;
                        }
                        // Settle
                        _ws.Cells["A" + _startRowNum].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                        _ws.Cells["A" + _startRowNum].Value = (item.IsSfAppUser == false) ? "N" : "Y";
                        _ws.Cells["B" + _startRowNum].Value = item.AgentCodeOld + "\n" + item.AgentSex + "," + item.AgentCodeDisplay;
                        _ws.Cells["C" + _startRowNum].Value = item.AcquiredSourceDesc;
                        _ws.Cells["D" + _startRowNum].Value = item.IssuedAccountType;
                        _ws.Cells["E" + _startRowNum].Value = item.GiftTicketName + ":" + item.GiftTranNo;
                        _ws.Cells["F" + _startRowNum].Value = (item.CrtTimestamp == null) ? "" : item.CrtTimestamp.ToString(ConstantString.STR_DATE);
                        _ws.Cells["G" + _startRowNum].Value = "兌換時間 : " + item.RedeemedDT + "\n" + "跟進時間 : " + item.FollowedDT;
                        _ws.Cells["H" + _startRowNum].Value = item.CancelledDT;
                        _ws.Cells["I" + _startRowNum].Value = item.GiftStatus;
                        _ws.Cells["J" + _startRowNum].Value = item.CompletedByCName;
                        _ws.Cells["K" + _startRowNum].Value = item.FollowedByCName;
                        _ws.Cells["L" + _startRowNum].Value = item.RedeemedRemark;
                        _ws.Cells["M" + _startRowNum].Value = item.CancelledRemark;
                        _ws.Cells["N" + _startRowNum].Value = item.DeletedRemark;
                        _ws.Cells["O" + _startRowNum].Value = item.FollowedRemark;
                        _startRowNum++;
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
    }

}
