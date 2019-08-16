using GemBox.Spreadsheet;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Linq;

namespace RollsMary.Data.Infos.Report {
    /// <summary>
    /// R#60323,OP#30418 報表 --> 營運系統 -->營運報表 
    ///  Export78RptOperateCompWLReport
    /// </summary>
    public class ExRptOperateReport : BaseExcelReport, IExcelReport {

        public ExRptOperateReport(NameValueCollection valCollect) {
            __valCollect = valCollect;
            InitParam();
        }

        public byte[] ExportExcelReport() {
            DateTime? pInFDate = null;
            DateTime? pInTDate = null;
            DateTime? pOutFDate = null;
            DateTime? pOutTDate = null;
            string pGameSite = string.Empty;
            string pGameSiteName = string.Empty;
            int _sBase = 10000;

            if (__valCollect["pGameSite"] is string) pGameSite = __valCollect["pGameSite"].ToString();
            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pAgentID"] is string) pAgentCode = __valCollect["pAgentID"].ToString();
            if (__valCollect["pInFDate"] is string) pInFDate = Utils.StringToDateTime(__valCollect["pInFDate"].ToString());
            if (__valCollect["pInTDate"] is string) pInTDate = Utils.StringToDateTime(__valCollect["pInTDate"].ToString());
            if (__valCollect["pOutFDate"] is string) pOutFDate = Utils.StringToDateTime(__valCollect["pOutFDate"].ToString());
            if (__valCollect["pOutTDate"] is string) pOutTDate = Utils.StringToDateTime(__valCollect["pOutTDate"].ToString());
            if (__valCollect["pRefNo"] is string) pRefNo = __valCollect["pRefNo"].ToString();

            string _templatePath = __currDirectory + "ExcelTemplate\\RptOperateTemp.xlsx";
            ReportInfo _info = new ReportInfo();

            try {
                if (string.IsNullOrEmpty(pGameSite)) {
                    pGameSiteName = Lang.global_txtSelectAll;
                } else {
                    pGameSiteName = _info.GetRptOperateGameSiteName(pGameSite);
                }

                WS_OPDB.GetRptOperateRt pRt = new WS_OPDB.GetRptOperateRt() {
                    pGameSite = pGameSite,
                    pAgentCodeIn = pAgentCodeIn,
                    pInFDate = pInFDate,
                    pInTDate = pInTDate,
                    pOutFDate = pOutFDate,
                    pOutTDate = pOutTDate,
                    pRefNo = pRefNo
                };
                List<WS_OPDB.GetRptOperateResult> _operateLst = _info.GetRptOperate(pRt);

                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _ws = __excel.Worksheets[0];

                _ws.Cells["B3"].Value = pGameSiteName;
                _ws.Cells["B4"].Value = pAgentCode;
                _ws.Cells["D3"].Value = Lang.txtFr + ((pInFDate == null) ? "" : pInFDate.Value.ToString(ConstantString.STR_DATE)) + Lang.global_txtTo + ((pInTDate == null) ? "" : pInTDate.Value.ToString(ConstantString.STR_DATE));
                _ws.Cells["D4"].Value = Lang.txtFr + ((pOutFDate == null) ? "" : pOutFDate.Value.ToString(ConstantString.STR_DATE)) + Lang.global_txtTo + ((pOutTDate == null) ? "" : pOutTDate.Value.ToString(ConstantString.STR_DATE));
                _ws.Cells["G3"].Value = pRefNo;
                _ws.Cells["I4"].Value = __compMainName;
                _ws.Cells["K4"].Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);
               

                int _startRow = 6;
                int _rowNum = _startRow;
                if (_operateLst != null && _operateLst.Count() > 0) {
                    char[] Cells = "EFIJ".ToCharArray();
                    foreach (WS_OPDB.GetRptOperateResult item in _operateLst) {
                        string _rowNumStr = _rowNum.ToString();

                        foreach (var charV in Cells) {
                            _ws.Cells[charV + _rowNumStr].Style.NumberFormat = "_(* #,##0.0###_);_(* (#,##0.0###);_(* -_);_(@_)";
                        }

                        _ws.Cells["A" + _rowNumStr].Value = item.wGameSiteName;
                        _ws.Cells["B" + _rowNumStr].Value = item.wAgentCode_Display;
                        _ws.Cells["C" + _rowNumStr].Value = item.wUpdByCName;
                        _ws.Cells["D" + _rowNumStr].Value = item.wCustCName;
                        if (Utils.StringToDecimal(item.wCapital) != 0) {
                            _ws.Cells["E" + _rowNumStr].Value = Utils.StringToDecimal(item.wCapital) / _sBase;
                        }

                        if (Utils.StringToDecimal(item.wTableCheckOutAmt) != 0) {
                            _ws.Cells["F" + _rowNumStr].Value = Utils.StringToDecimal(item.wTableCheckOutAmt) / _sBase;
                        }

                        _ws.Cells["G" + _rowNumStr].Value = (item.wStartDate == null) ? "" : ((DateTime)item.wStartDate).ToString(ConstantString.STR_DATE);
                        _ws.Cells["H" + _rowNumStr].Value = (item.wEndDate == null) ? "" : ((DateTime)item.wEndDate).ToString(ConstantString.STR_DATE);

                        if (Utils.StringToDecimal(item.wRolling) != 0) {
                            _ws.Cells["I" + _rowNumStr].Value = Utils.StringToDecimal(item.wRolling) / _sBase;
                        }

                        if (Utils.StringToDecimal(item.wWinLoss) != 0) {
                            _ws.Cells["J" + _rowNumStr].Value = Utils.StringToDecimal(item.wWinLoss) / _sBase;
                        }

                        _ws.Cells["K" + _rowNumStr].Value = item.wRefNo;


                        _rowNum++;
                    }
                } else {
                    _ws.Cells["A" + _startRow.ToString()].Value = Lang.txtMsgNoRecord;
                }

                return ExportExcelStream(__excel);
            } catch (Exception ex) {
                AcsUtils.WriteEvtLog(ex.Message, ex);
            }

            return __streamArr;
        }

    }
}
