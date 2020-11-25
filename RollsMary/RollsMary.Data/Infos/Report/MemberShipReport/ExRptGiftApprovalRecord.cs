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
    public class ExRptGiftApprovalRecord : BaseExcelReport, IExcelReport {

        public ExRptGiftApprovalRecord(NameValueCollection valCollect) {
            __valCollect = valCollect;
        }

        public class FilterJson {
            public string AgentCodeIn { get; set; }
            public string[] AgentIdentityTypes { get; set; }
            public string[] CategoryCodes { get; set; }
            public string FmDate { get; set; }
            public string ToDate { get; set; }
        }

        public byte[] ExportExcelReport() {
            string[] _AgentIdentityType = null;
            string[] _CategoryCode = null;

            if (__valCollect["pAgentIdentityType"] != "") {
                _AgentIdentityType = __valCollect["pAgentIdentityType"].Split(',');
            }
            if (__valCollect["pCategoryCode"] != "") {
                _CategoryCode = __valCollect["pCategoryCode"].Split(',');
            }
            if (__valCollect["pFDate"] == "") __valCollect["pFDate"] = null;
            if (__valCollect["pTDate"] == "") __valCollect["pTDate"] = null;

            if (_AgentIdentityType != null && _AgentIdentityType[0] == "NORMAL") {
                _AgentIdentityType[0] = "";
            }

            string _templatePath = __currDirectory + "ExcelTemplate\\ExRptGiftApprovalRecord.xlsx"; //  Server.MapPath("~/ExcelTemplate/AtRptCustWinLossTemp2.xlsx");
            ReportInfo _info = new ReportInfo();
            try {
                //wcf start
                FilterJson jsondata = new FilterJson {
                    AgentCodeIn = __valCollect["pAgentCodeIn"],
                    AgentIdentityTypes = _AgentIdentityType,
                    CategoryCodes = _CategoryCode,
                    FmDate = __valCollect["pFDate"],
                    ToDate = __valCollect["pTDate"],
                };
                string json = JsonConvert.SerializeObject(jsondata);

                var rpt = new ReportInfo();

                List<GetRptGiftApprovalRecordsResult> _allLst = rpt.GetRptGiftApprovalRecords(json);

                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _ws = __excel.Worksheets[0];
                int _startRowNum = 2;

                if (_allLst.Count > 0) {
                    foreach (var item in _allLst) {
                        // Settle
                        _ws.Cells["A" + _startRowNum].Value = item.AgentCode;
                        _ws.Cells["B" + _startRowNum].Value = item.IssueDT;
                        _ws.Cells["C" + _startRowNum].Value = item.CategoryType;
                        _ws.Cells["D" + _startRowNum].Value = item.ApprovalAction;
                        _ws.Cells["E" + _startRowNum].Value = item.ApprovedBy;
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
