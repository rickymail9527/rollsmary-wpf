using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Linq;
using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;

namespace RollsMary.Data.Infos.Report {

    /// <summary>
    /// 實時回贈即出佣金報表 (rpt link)
    /// ExportAtRptCheckOutSettleInstant
    /// </summary>
    public class ExRptCheckOutSettleInstant : BaseExcelReport, IExcelReport {

        public ExRptCheckOutSettleInstant(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
            decimal? pAmtFm = null;
            decimal? pAmtTo = null;
            string pAgentCodeIn = "";
            string pCurrCode = string.Empty;
            string pDepositor = string.Empty;
            DateTime? pFDate = null;
            DateTime? pTDate = null;
            string pLocationName = "";
            decimal MinAmt = 0;
            decimal MaxAmt = 99999999999999;


            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pAgentID"] is string) pAgentCode = __valCollect["pAgentID"].ToString();
            if (__valCollect["pAgentCName"] is string) pAgentCName = __valCollect["pAgentCName"].ToString();
            if (__valCollect["pAgentCode"] is string) pAgentCode = __valCollect["pAgentCode"].ToString();
            if (__valCollect["pLocation"] is string) pLocation = __valCollect["pLocation"].ToString();
            if (__valCollect["pLocationName"] is string) pLocationName = __valCollect["pLocationName"].ToString();
            if (__valCollect["pLocationGrp"] is string) pLocationGrp = __valCollect["pLocationGrp"].ToString();
            if (__valCollect["pCompanies"] is string) pSelectedCompany = __valCollect["pCompanies"].ToString();
            if (__valCollect["pChipCode"] is string) pChipCode = __valCollect["pChipCode"].ToString();
            if (__valCollect["pCustCName"] is string) pDepositor = __valCollect["pCustCName"].ToString();
            if (__valCollect["pCurrCode"] is string) pCurrCode = __valCollect["pCurrCode"].ToString();
            if (__valCollect["pFDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pFDate"].ToString());
            if (__valCollect["pTDate"] is string) pTDate = Utils.StringToDateTime(__valCollect["pTDate"].ToString());
            //if (__valCollect["pAmtFm"] is string) decimal.TryParse(__valCollect["pAmtFm"].ToString(), out MinAmt);
            //if (__valCollect["pAmtTo"] is string) decimal.TryParse(__valCollect["pAmtTo"].ToString(), out MaxAmt);

            if (__valCollect["pAmtFm"] is string) if (!decimal.TryParse(__valCollect["pAmtFm"].ToString(), out MinAmt)) pAmtFm = 0;
            if (__valCollect["pAmtTo"] is string) if (!decimal.TryParse(__valCollect["pAmtTo"].ToString(), out MaxAmt)) pAmtTo = 9999999999999;


            string _templatePath = __currDirectory + "ExcelTemplate\\RptCheckOutSettleInstant.xlsx";
            ReportInfo _info = new ReportInfo();


            try {
                CellRange _cr;

                if (pAmtFm == null) {
                    pAmtFm = MinAmt;
                }


                if (pAmtTo == null) {
                    pAmtTo = MaxAmt;
                }

                //*wcf start
                List<GetRptCheckOutSettleInstantResult> _allLst = _info.GetCheckOutSettleInstant(pAmtFm, pAmtTo, pAgentCodeIn, pSelectedCompany, pCurrCode, pDepositor, pFDate, pTDate).ToList();

                Dictionary<string, List<GetRptCheckOutSettleInstantResult>> _dict = new Dictionary<string, List<GetRptCheckOutSettleInstantResult>>();

                pCompaniesStr = _info.GetRptFnCompaniesStr(String.Empty, String.Empty, pSelectedCompany, StatusType.ALL);


                //Sort By Currency
                string _curCode = "";
                foreach (var _rec in _allLst) {
                    _curCode = string.IsNullOrWhiteSpace(_rec.wCurrCode) ? "" : _rec.wCurrCode;
                    if (_dict.ContainsKey(_curCode)) {
                        _dict[_curCode].Add(_rec);
                    } else {
                        _dict.Add(_curCode, new List<GetRptCheckOutSettleInstantResult>() { _rec });
                    }
                }

                //__excel = ExcelFile.Load(_templatePath);
                __excel.LoadXlsx(_templatePath, XlsxOptions.None);
                ExcelWorksheet _tempWS = __excel.Worksheets[0];

                //實時回贈即出佣金報表
                _tempWS.Cells["A1"].Value = Lang.typeRCHECKOUTSETTLEINSTANTRPT_Report;
                _tempWS.Cells["A2"].Value = Lang.txtCompany + ":";
                _tempWS.Cells["A3"].Value = Lang.global_txtAgent + ":";
                _tempWS.Cells["A4"].Value = Lang.txtDateOption + ":";

                _tempWS.Cells["F2"].Value = Lang.wCurrCode + ":";
                //_tempWS.Cells["G2"].Value = (pCurrCode == string.Empty ? (Lang.global_txtAll) : pCurrCode);
                _tempWS.Cells["G2"].Value = pCurrCode;
                _tempWS.Cells["I2"].Value = Lang.global_txtDepositor + ":";
                _tempWS.Cells["J2"].Value = pDepositor;

                _tempWS.Cells["I3"].Value = Lang.txtMonetaryUnit + ":";
                _tempWS.Cells["J3"].Value = pAmtFm / 10000;
                _tempWS.Cells["L3"].Value = pAmtTo / 10000;
                _tempWS.Cells["K3"].Value = Lang.global_txt10k;
                _tempWS.Cells["M3"].Value = Lang.global_txt10k;


                _tempWS.Cells["L2"].Value = Lang.txtRptPrintLocation + ":";
                _tempWS.Cells["M2"].Value = __compMainName;

                _tempWS.Cells["K4"].Value = Lang.txtPrintDate + ":";


                _tempWS.Cells["B2"].Value = pCompaniesStr;

                _tempWS.Cells["L4"].Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);

                _tempWS.Cells["B4"].Value = (pFDate == null) ? "" : pFDate.Value.ToString(ConstantString.STR_DATE);
                _tempWS.Cells["D4"].Value = (pTDate == null) ? "" : pTDate.Value.ToString(ConstantString.STR_DATE);

                _tempWS.Cells["C4"].Value = Lang.txtTo;

                if (!String.IsNullOrEmpty(pAgentCName) && !String.IsNullOrEmpty(pAgentCode))
                    _tempWS.Cells["B3"].Value = (pAgentCode == "") ? Lang.global_txtAll : (pAgentCode + "(" + pAgentCName + ")");

                int _tempStartRow = 6;

                string _startRowStr = (_tempStartRow - 1).ToString();
                _tempWS.Cells["A" + _startRowStr].Value = Lang.wAccountId;
                _tempWS.Cells["B" + _startRowStr].Value = Lang.wCName;
                _tempWS.Cells["C" + _startRowStr].Value = Lang.txtATARefNo;
                _tempWS.Cells["D" + _startRowStr].Value = Lang.Capital;
                _tempWS.Cells["E" + _startRowStr].Value = Lang.txtWinLoss;
                _tempWS.Cells["F" + _startRowStr].Value = Lang.txtRollTypeCode;
                _tempWS.Cells["G" + _startRowStr].Value = Lang.wRolling;
                _tempWS.Cells["H" + _startRowStr].Value = Lang.wCommRate;
                _tempWS.Cells["I" + _startRowStr].Value = Lang.txtCommissionAmt;
                _tempWS.Cells["J" + _startRowStr].Value = Lang.global_txtRemark;
                _tempWS.Cells["K" + _startRowStr].Value = Lang.wPaidCompCName;
                _tempWS.Cells["L" + _startRowStr].Value = Lang.wPaidByCName;
                _tempWS.Cells["M" + _startRowStr].Value = Lang.wAuthoize; ;




                foreach (KeyValuePair<string, List<GetRptCheckOutSettleInstantResult>> _itemLst in _dict) {
                    ExcelWorksheet _ws = __excel.Worksheets.AddCopy(string.IsNullOrWhiteSpace(_itemLst.Key) ? "NIL" : _itemLst.Key, _tempWS);
                    _ws.Cells["G2"].Value = _itemLst.Key;
                    int _startRow = _tempStartRow;
                    List<GetRptCheckOutSettleInstantResult> _lst = _itemLst.Value;

                    string _rowId = _startRow.ToString();

                    string _RollTypeCodeStr;

                    //Add each Item
                    foreach (var item in _lst) {
                        _rowId = _startRow.ToString();
                        _ws.Cells["A" + _rowId].Value = item.wAgentCode_Old;
                        _ws.Cells["B" + _rowId].Value = item.wAgentCName;
                        _ws.Cells["C" + _rowId].Value = item.wATA_number;
                        _ws.Cells["D" + _rowId].Value = item.wRollingKey / 10000;
                        _ws.Cells["E" + _rowId].Value = item.wWinLoss / 10000;
                        _ws.Cells["F" + _rowId].Value = item.wRollTypeCode;

                        _RollTypeCodeStr = "";
                        if (item.wRollTypeCode == "C")
                            _RollTypeCodeStr = Lang.global_txtRollTypeCodeCash;
                        else if (item.wRollTypeCode == "I")
                            _RollTypeCodeStr = Lang.global_txtRollTypeCodeIOU;
                        else if (item.wRollTypeCode == "CI")
                            _RollTypeCodeStr = Lang.global_txtRollTypeCodeCIOU;
                        else if (item.wRollTypeCode == "S")
                            _RollTypeCodeStr = Lang.global_txtRollTypeCodeCaptital;
                        else if (item.wRollTypeCode == "MI")
                            _RollTypeCodeStr = Lang.global_txtRollTypeCodeMIO;

                        _ws.Cells["F" + _rowId].Value = _RollTypeCodeStr;
                        _ws.Cells["G" + _rowId].Value = item.wRolling / 10000;
                        _ws.Cells["H" + _rowId].Value = item.wCommRate;
                        _ws.Cells["I" + _rowId].Value = item.wComm / 10000;
                        _ws.Cells["J" + _rowId].Value = item.wRemark;
                        _ws.Cells["K" + _rowId].Value = item.wPaidCompCName;
                        _ws.Cells["L" + _rowId].Value = item.wPaidByCName;
                        _ws.Cells["M" + _rowId].Value = item.wAuthByCName;
                        _startRow++;

                        ////Set Border
                        //_cr = _tempWS.Cells.GetSubrange("A" + _rowId, "M" + _rowId);
                        //_cr.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thick);

                    }
                }

                if (_allLst.Count == 0) {
                    _tempWS.Cells["A" + _tempStartRow.ToString()].Value = Lang.txtMsgNoRecord;
                } else {
                    __excel.Worksheets[0].Delete();
                }
                return ExportExcelStream(__excel);
                // end wcf*/
            } catch (Exception ex) {
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }

            return __streamArr;
        }
    }
}
