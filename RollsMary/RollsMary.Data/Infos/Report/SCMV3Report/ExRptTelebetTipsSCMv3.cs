using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.SUNERP.ReportContext;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Linq;

namespace RollsMary.Data.Infos.Report {
    public class ExRptTelebetTipsSCMv3 : BaseExcelReport, IExcelReport {

        public ExRptTelebetTipsSCMv3(NameValueCollection valCollect) {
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

            //try {

            //    string _templatePath = __currDirectory + "ExcelTemplate\\RptTelebetTipsSCMv3.xlsx";

            //    ReportInfo rptInfo = new ReportInfo();

            //    List<GetRptTelebetTipsResult> _lst = rptInfo.GetRptTelebetTips(pAgentCodeIn, pCurrCode, pFDate, pTDate, __compLineGrp);
            //    char[] _ALChars = "".ToCharArray();
            //    __excel = ExcelFile.Load(_templatePath);
            //    ExcelWorksheet _tempWS = __excel.Worksheets[0];
            //    _tempWS.Cells["A1"].Value = __compGroupName + Lang.typeRTELEBETTIPSSCMV3RPT_REPORT;
            //    _tempWS.Cells["B2"].Value = string.IsNullOrEmpty(pCurrCode) ? Lang.txtAll : pCurrCode;
            //    _tempWS.Cells["B3"].Value = string.IsNullOrEmpty(pAgentCodeIn) ? Lang.txtAll : pAgentCode;
            //    _tempWS.Cells["K4"].Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);

            //    string _date = "";
            //    if (pFDate != null) _date = Lang.txtFr + " " + pFDate.Value.ToString(ConstantString.STR_DATEMINUTE);
            //    if (pTDate != null) _date = _date + " " + Lang.txtTo + " " + pTDate.Value.ToString(ConstantString.STR_DATEMINUTE);
            //    _tempWS.Cells["B4"].Value = _date;
            //    Dictionary<string, List<GetRptTelebetTipsResult>> _rtnLst = GetRptDicitionaryByCurrCodeType(_lst);
            //    if (_lst.Count > 0) {

            //        foreach (KeyValuePair<string, List<GetRptTelebetTipsResult>> _itemLst in _rtnLst) {
            //            int _StartRow = 6;
            //            ExcelWorksheet _ws = __excel.Worksheets.AddCopy(string.IsNullOrWhiteSpace(_itemLst.Key) ? "NIL" : _itemLst.Key, _tempWS);
            //            List<GetRptTelebetTipsResult> _datalst = _itemLst.Value;
            //            _ALChars = "K".ToCharArray();
            //            foreach (GetRptTelebetTipsResult item in _datalst) {
            //                _ws.Cells["A" + _StartRow].Value = item.TranDateTime.ToString(ConstantString.STR_DATETIME);
            //                _ws.Cells["B" + _StartRow].Value = item.PitDate.ToString(ConstantString.STR_DATE);
            //                _ws.Cells["C" + _StartRow].Value = item.CageCName;
            //                _ws.Cells["D" + _StartRow].Value = item.AgentCode_Display;
            //                _ws.Cells["E" + _StartRow].Value = item.AgentCName;
            //                _ws.Cells["F" + _StartRow].Value = item.CurrCode;
            //                _ws.Cells["G" + _StartRow].Value = item.Ratio;
            //                _ws.Cells["H" + _StartRow].Value = item.AdmissionID;
            //                _ws.Cells["I" + _StartRow].Value = item.TelbTranVerType;
            //                _ws.Cells["J" + _StartRow].Value = item.TelbCustomerID;
            //                _ws.Cells["K" + _StartRow].Value = ((item.Tips ?? 0) / (decimal)10000.0);
            //                _ws.Cells["L" + _StartRow].Value = item.UpdByCName;
            //                _ws.Cells["H" + _StartRow].Style.NumberFormat = "###0";
            //                foreach (char _c in _ALChars) {
            //                    _ws.Cells[_c + _StartRow].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
            //                    _ws.Cells[_c + _StartRow].Style.NumberFormat = "#,##0;-#,##0";
            //                }

            //                _StartRow++;
            //            }
            //        }
            //        __excel.Worksheets.Remove(0);
            //    } else {
            //        _tempWS.Cells["A6"].Value = Lang.global_msgNoRecord;
            //    }

            //    return ExportExcelStream(__excel);
            //} catch (Exception ex) {
            //    AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            //}

            return __streamArr;
        }


        private Dictionary<string, List<GetRptTelebetTipsResult>> GetRptDicitionaryByCurrCodeType(List<GetRptTelebetTipsResult> dataLst) {
            Dictionary<string, List<GetRptTelebetTipsResult>> _dict = new Dictionary<string, List<GetRptTelebetTipsResult>>();
            List<string> _currCodeLis = dataLst.Where(r => !string.IsNullOrEmpty(r.CurrCode)).GroupBy(g => g.CurrCode).Select(s => s.Key).ToList();

            foreach (var currCode in _currCodeLis) {
                if (_dict.ContainsKey(currCode)) {
                    _dict[currCode].AddRange(dataLst.Where(r => r.CurrCode == currCode).ToList());
                } else {
                    _dict.Add(currCode, dataLst.Where(r => r.CurrCode == currCode).ToList());
                }
            }
            return _dict;

        }

    }



}
