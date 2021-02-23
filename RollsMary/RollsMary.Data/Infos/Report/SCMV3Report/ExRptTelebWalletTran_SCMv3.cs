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
    public class ExRptTelebWalletTran_SCMv3 : BaseExcelReport, IExcelReport {

        public ExRptTelebWalletTran_SCMv3(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
            int pTelbTranVer = 0;
            //pAgentCodeIn = __valCollect["pAgentCodeIn"];
            //pAgentCode = __valCollect["pAgentCode"];
            //if (__valCollect["pFDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pFDate"].ToString());
            //if (__valCollect["pTDate"] is string) pTDate = Utils.StringToDateTime(__valCollect["pTDate"].ToString());
            //if (__valCollect["pCurrCode"] is string) pCurrCode = __valCollect["pCurrCode"].ToString();
            //if (__valCollect["pCompNo"] is string) int.TryParse(__valCollect["pCompNo"].ToString(), out pCompNo);
            //if (__valCollect["pTelbTranVer"] is string) int.TryParse(__valCollect["pTelbTranVer"], out pTelbTranVer);
            //string sTelbTranVerName = Lang.txtAll;
            //if (pTelbTranVer == 1) {
            //    sTelbTranVerName = Lang.txtTelbTranVer_v1;
            //} else if (pTelbTranVer == 2) {
            //    sTelbTranVerName = Lang.txtTelbTranVer_v2;
            //}

            //try {

            //    string _templatePath = __currDirectory + "ExcelTemplate\\RptTelebWalletTran_SCMv3Temp.xlsx";

            //    ReportInfo rptInfo = new ReportInfo();

            //    List<GetRptTelebeWalletTranResult> _lst = rptInfo.GetRptTelebeWalletTran(pAgentCodeIn, pCurrCode, pFDate, pTDate, __compLineGrp, pTelbTranVer);
            //    char[] _ALChars = "".ToCharArray();
            //    __excel = ExcelFile.Load(_templatePath);
            //    ExcelWorksheet _tempWS = __excel.Worksheets[0];
            //    ExcelWorksheet _tempWS2 = __excel.Worksheets[1];
            //    _tempWS.Cells["A1"].Value = __compGroupName + Lang.typeTELEBWALLETTRAN_SCMV3_RPT_REPORT;
            //    _tempWS.Cells["B2"].Value = string.IsNullOrEmpty(pCurrCode) ? Lang.txtAll : pCurrCode;
            //    _tempWS.Cells["B3"].Value = string.IsNullOrEmpty(pAgentCodeIn) ? Lang.txtAll : pAgentCode;
            //    _tempWS.Cells["E2"].Value = sTelbTranVerName;
            //    //_ws.Cells["B4"].Value = ((pFDate == null) ? Lang.txtPreliminary : pFDate.Value.ToString(ConstantString.STR_DATEMINUTE)) + " " + Lang.txtTo + " " + ((pTDate == null) ? Lang.txtLatest : pTDate.Value.ToString(ConstantString.STR_DATEMINUTE));
            //    _tempWS.Cells["P2"].Value = __compMainName;
            //    _tempWS.Cells["P3"].Value = Lang.global_txtTenk;
            //    _tempWS.Cells["P4"].Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);

            //    string _date = "";
            //    if (pFDate != null) _date = Lang.txtFr + " " + pFDate.Value.ToString(ConstantString.STR_DATEMINUTE);
            //    if (pTDate != null) _date = _date + " " + Lang.txtTo + " " + pTDate.Value.ToString(ConstantString.STR_DATEMINUTE);
            //    _tempWS.Cells["B4"].Value = _date;
            //    Dictionary<string, List<GetRptTelebeWalletTranResult>> _rtnLst = GetRptDicitionaryByCurrCodeType(_lst);
            //    if (_lst.Count > 0) {

            //        foreach (KeyValuePair<string, List<GetRptTelebeWalletTranResult>> _itemLst in _rtnLst) {
            //            int _StartRow = 6;
            //            ExcelWorksheet _ws = __excel.Worksheets.AddCopy(string.IsNullOrWhiteSpace(_itemLst.Key) ? "NIL" : _itemLst.Key, _tempWS);
            //            List<GetRptTelebeWalletTranResult> _datalst = _itemLst.Value;
            //            _ALChars = "IMNOP".ToCharArray();
            //            foreach (GetRptTelebeWalletTranResult item in _datalst) {
            //                _ws.Cells["A" + _StartRow].Value = item.CrtTimestamp.Value.ToString(ConstantString.STR_DATETIME);
            //                _ws.Cells["B" + _StartRow].Value = item.PitDate.Value.ToString(ConstantString.STR_DATE);
            //                _ws.Cells["C" + _StartRow].Value = item.wAgentCode_Display;
            //                _ws.Cells["D" + _StartRow].Value = item.wAgentCName;
            //                _ws.Cells["E" + _StartRow].Value = RollsMary.Share.Global.OptionLst.TelbAgentWalletActionTypeLst.Options.Where(r => r.Key == item.ActionType).Select(s => s.Title).FirstOrDefault();//GetTranTypeStr(item.wActionType);
            //                _ws.Cells["F" + _StartRow].Value = Share.Global.OptionLst.TelbAgentWalletTranTypeLst.Options.Where(r => r.Key == item.TranType).Select(s => s.Title).FirstOrDefault();// item.wTranType == "CS" ? Lang.typeChipTran_CS : Lang.type_CASHR;
            //                _ws.Cells["G" + _StartRow].Value = item.CurrCode;
            //                _ws.Cells["H" + _StartRow].Value = item.Ratio;
            //                _ws.Cells["I" + _StartRow].Value = ((item.Amount ?? 0) / (decimal)10000.0);

            //                _ws.Cells["J" + _StartRow].Value = item.AdmissionID;
            //                _ws.Cells["K" + _StartRow].Value = item.TelbTranVerName;
            //                _ws.Cells["L" + _StartRow].Value = item.wTelbCustomerID;

            //                _ws.Cells["M" + _StartRow].Value = ((item.wCapitalAmt ?? 0) / (decimal)10000.0);
            //                _ws.Cells["N" + _StartRow].Value = ((item.wWithdrawalAmt ?? 0) / (decimal)10000.0);
            //                _ws.Cells["O" + _StartRow].Value = ((item.wWinLoss ?? 0) / (decimal)10000.0);
            //                _ws.Cells["P" + _StartRow].Value = ((item.PlayExitAmt ?? 0) / (decimal)10000.0);
            //                _ws.Cells["Q" + _StartRow].Value = item.Remark;
            //                _ws.Cells["R" + _StartRow].Value = item.wUpdByCName;

            //                //_ws.Cells["G" + _StartRow].Style.NumberFormat = "#,##0.##";
            //                _ws.Cells["J" + _StartRow].Style.NumberFormat = "###0";
            //                foreach (char _c in _ALChars) {
            //                    _ws.Cells[_c + _StartRow].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
            //                    _ws.Cells[_c + _StartRow].Style.NumberFormat = "#,##0;-#,##0";
            //                }

            //                _StartRow++;
            //            }


            //        }
            //        __excel.Worksheets[0].Delete();
            //    } else {
            //        _tempWS.Cells["A6"].Value = Lang.global_msgNoRecord;
            //    }


            //    //2019-04-09 add結餘點sheet
            //    decimal? _pRatio = null;
            //    //string _pRatioStr = string.Empty;
            //    //if (__valCollect["pRatio"] is string) _pRatioStr = __valCollect["pRatio"].ToString();
            //    //if (!string.IsNullOrEmpty(_pRatioStr)) {
            //    //    _pRatio = decimal.Parse(_pRatioStr);
            //    //}
            //    //ReportInfo _rptInfo = new ReportInfo();

            //    List<DataContext.SUNERP.ReportContext.GetRptTelebetWalletRemainAmountResult> _lstRa = rptInfo.GetRptTelebetWalletRemainAmountSCMv3(pAgentCodeIn, pCurrCode, _pRatio, __compLineGrp);
            //    ExcelWorksheet _wsRa = __excel.Worksheets.AddCopy(Lang.txtRemainAmount, _tempWS2);
            //    _wsRa.Cells["A1"].Value = Lang.typeRTELEBWALLETTRAN_REMAINAMOUNT_SCMV3_RPT_REPORT;
            //    _wsRa.Cells["B2"].Value = string.IsNullOrEmpty(pAgentCodeIn) ? Lang.txtAll : pAgentCode;
            //    _wsRa.Cells["B3"].Value = string.IsNullOrEmpty(pCurrCode) ? Lang.txtAll : pCurrCode;
            //    _wsRa.Cells["B4"].Value = (_pRatio == null || _pRatio == -1) ? Lang.txtAll : _pRatio.ToString();
            //    _wsRa.Cells["F3"].Value = __compMainName;
            //    _wsRa.Cells["F4"].Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);
            //    if (_lstRa != null && _lstRa.Count > 0) {
            //        int _StartRow = 7;
            //        foreach (DataContext.SUNERP.ReportContext.GetRptTelebetWalletRemainAmountResult _item in _lstRa) {
            //            _wsRa.Cells["A" + _StartRow].Value = _item.AgentCode_Display;
            //            _wsRa.Cells["B" + _StartRow].Value = _item.AgentCName;
            //            _wsRa.Cells["C" + _StartRow].Value = _item.CurrCode;
            //            _wsRa.Cells["D" + _StartRow].Value = _item.Ratio.ToString(ConstantString.STR_PERCENT_FORMAT_SHORT);
            //            _wsRa.Cells["E" + _StartRow].Value = _item.RemainAmount.ToString(ConstantString.STR_AMT_FORMAT);
            //            _wsRa.Cells["E" + _StartRow].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
            //            _StartRow++;
            //        }
            //    } else {
            //        _wsRa.Cells["B8"].Value = Lang.global_msgNoRecord;
            //    }
            //    __excel.Worksheets.Remove(_lst.Count == 0 ? 1 : 0);

            //    return ExportExcelStream(__excel);
            //} catch (Exception ex) {
            //    AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            //}

            return __streamArr;
        }


        private Dictionary<string, List<GetRptTelebeWalletTranResult>> GetRptDicitionaryByCurrCodeType(List<GetRptTelebeWalletTranResult> dataLst) {
            Dictionary<string, List<GetRptTelebeWalletTranResult>> _dict = new Dictionary<string, List<GetRptTelebeWalletTranResult>>();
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
