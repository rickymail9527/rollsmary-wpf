using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Linq;
//using System.Windows;
//using System.Runtime.InteropServices;
//using Microsoft.Office.Interop.Excel;

namespace RollsMary.Data.Infos.Report {
    public class ExRptTelebWalletTran_SCM : BaseExcelReport, IExcelReport {

        public ExRptTelebWalletTran_SCM(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {

            pAgentCodeIn = __valCollect["pAgentCodeIn"];
            pAgentCode = __valCollect["pAgentCode"];
            if (__valCollect["pFDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pFDate"].ToString());
            if (__valCollect["pTDate"] is string) pTDate = Utils.StringToDateTime(__valCollect["pTDate"].ToString());
            if (__valCollect["pCurrCode"] is string) pCurrCode = __valCollect["pCurrCode"].ToString();
            if (__valCollect["pCompNo"] is string) int.TryParse(__valCollect["pCompNo"].ToString(), out pCompNo);

            try {

                string _templatePath = __currDirectory + "ExcelTemplate\\RptTelebWalletTran_SCMTemp.xlsx";

                ReportInfo rptInfo = new ReportInfo();

                List<GetRptTelebetAgentWalletTranResult> _lst = rptInfo.GetRptTelebetAgentWalletTran(pAgentCodeIn, pCurrCode, pFDate, pTDate, __compLineGrp);

                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _tempWS = __excel.Worksheets[0];
                _tempWS.Cells["A1"].Value = __compGroupName + Lang.typeTELEBWALLETTRAN_SCMRPT_Report;
                _tempWS.Cells["B2"].Value = string.IsNullOrEmpty(pCurrCode) ? Lang.txtAll : pCurrCode;
                _tempWS.Cells["B3"].Value = string.IsNullOrEmpty(pAgentCodeIn) ? Lang.txtAll : pAgentCode;
                //_ws.Cells["B4"].Value = ((pFDate == null) ? Lang.txtPreliminary : pFDate.Value.ToString(ConstantString.STR_DATEMINUTE)) + " " + Lang.txtTo + " " + ((pTDate == null) ? Lang.txtLatest : pTDate.Value.ToString(ConstantString.STR_DATEMINUTE));
                _tempWS.Cells["N2"].Value = __compMainName;
                _tempWS.Cells["N3"].Value = Lang.global_txtTenk;
                _tempWS.Cells["N4"].Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);

                string _date = "";
                if (pFDate != null) _date = Lang.txtFr + " " + pFDate.Value.ToString(ConstantString.STR_DATEMINUTE);
                if (pTDate != null) _date = _date + " " + Lang.txtTo + " " + pTDate.Value.ToString(ConstantString.STR_DATEMINUTE);
                _tempWS.Cells["B4"].Value = _date;
                Dictionary<string, List<GetRptTelebetAgentWalletTranResult>> _rtnLst = GetRptDicitionaryByCurrCodeType(_lst);
                if (_lst.Count > 0) {

                    foreach (KeyValuePair<string, List<GetRptTelebetAgentWalletTranResult>> _itemLst in _rtnLst) {
                        int _StartRow = 6;
                        ExcelWorksheet _ws = __excel.Worksheets.AddCopy(_itemLst.Key, _tempWS);
                        List<GetRptTelebetAgentWalletTranResult> _datalst = _itemLst.Value;
                        foreach (GetRptTelebetAgentWalletTranResult item in _datalst) {
                            _ws.Cells["A" + _StartRow].Value = item.wCurDateTime.ToString(ConstantString.STR_DATEMINUTE);
                            _ws.Cells["B" + _StartRow].Value = item.wAgentCode_Display;
                            _ws.Cells["C" + _StartRow].Value = item.wAgentCName;
                            _ws.Cells["D" + _StartRow].Value = GetTranTypeStr(item.wActionType);
                            _ws.Cells["E" + _StartRow].Value = item.wTranType == "CS" ? Lang.typeChipTran_CS : Lang.type_CASHR;
                            _ws.Cells["F" + _StartRow].Value = item.wCurrCode;
                            _ws.Cells["G" + _StartRow].Value = item.wRatio.ToString(ConstantString.STR_PERCENT_FORMAT_SHORT);
                            _ws.Cells["H" + _StartRow].Value = ((item.wAmount ?? 0) / (decimal)10000.0).ToString("0.######");
                            _ws.Cells["H" + _StartRow].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;

                            _ws.Cells["I" + _StartRow].Value = item.wSessionID;
                            _ws.Cells["J" + _StartRow].Value = item.wTelbCustomerID;

                            _ws.Cells["K" + _StartRow].Value = item.wCapitalAmt == null ? string.Empty : ((item.wCapitalAmt ?? 0) / (decimal)10000.0).ToString("0.######");
                            _ws.Cells["K" + _StartRow].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                            _ws.Cells["L" + _StartRow].Value = item.wWithdrawalAmt == null ? string.Empty : ((item.wWithdrawalAmt ?? 0) / (decimal)10000.0).ToString("0.######");
                            _ws.Cells["L" + _StartRow].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                            _ws.Cells["M" + _StartRow].Value = item.wWinLoss == null ? string.Empty : ((item.wWinLoss ?? 0) / (decimal)10000.0).ToString("0.######");
                            _ws.Cells["M" + _StartRow].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;

                            _ws.Cells["N" + _StartRow].Value = item.wPlayExitAmt == null ? string.Empty : ((item.wPlayExitAmt ?? 0) / (decimal)10000.0).ToString("0.######");
                            _ws.Cells["N" + _StartRow].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                            _ws.Cells["O" + _StartRow].Value = item.wRemark;
                            _ws.Cells["P" + _StartRow].Value = item.wUpdByCName;

                            _StartRow++;
                        }
                    }
                    __excel.Worksheets[0].Delete();
                } else {
                    _tempWS.Cells["A6"].Value = Lang.global_msgNoRecord;
                }
                return ExportExcelStream(__excel);
            } catch (Exception ex) {
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }

            return __streamArr;
        }

        private string GetTranTypeStr(string tranType) {
            string rtnStr = string.Empty;
            switch (tranType) {
                case "CASH_IN":
                    rtnStr = Lang.TranType_CASH_IN;
                    break;
                case "ASSIGN_POINT":
                    rtnStr = Lang.TranType_ASSIGN_POINT;
                    break;
                case "PLAY_EXIT_SETTLE":
                    rtnStr = Lang.TranType_PLAY_EXIT_SETTLE;
                    break;
                case "FUND_OUT_SETTLE":
                    rtnStr = Lang.TranType_FUND_OUT_SETTLE;
                    break;
                case "CASH_OUT":
                    rtnStr = Lang.TranType_CASH_OUT;
                    break;
            }
            return rtnStr;

        }


        private Dictionary<string, List<GetRptTelebetAgentWalletTranResult>> GetRptDicitionaryByCurrCodeType(List<GetRptTelebetAgentWalletTranResult> dataLst) {
            Dictionary<string, List<GetRptTelebetAgentWalletTranResult>> _dict = new Dictionary<string, List<GetRptTelebetAgentWalletTranResult>>();
            List<string> _currCodeLis = dataLst.Where(r => !string.IsNullOrEmpty(r.wCurrCode)).GroupBy(g => g.wCurrCode).Select(s => s.Key).ToList();
            foreach (GetRptTelebetAgentWalletTranResult _rec in dataLst) {
                GetRptDictionaryByKey(_dict, _rec, _rec.wCurrCode, _currCodeLis);
            }
            return _dict;

        }


        private void GetRptDictionaryByKey(Dictionary<string, List<GetRptTelebetAgentWalletTranResult>> dict, GetRptTelebetAgentWalletTranResult rec, string key, List<string> currCodeLis = null) {

            if (!string.IsNullOrEmpty(key)) {
                if (dict.ContainsKey(key)) {
                    dict[key].Add(rec);
                } else {
                    dict.Add(key, new List<GetRptTelebetAgentWalletTranResult>() { rec });
                }
            } else {
                foreach (var item in currCodeLis) {
                    if (dict.ContainsKey(item)) {
                        dict[item].Add(rec);
                    } else {
                        dict.Add(item, new List<GetRptTelebetAgentWalletTranResult>() { rec });
                    }
                }

            }


        }


    }



}
