using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Drawing;
using System.Linq;
using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;

namespace RollsMary.Data.Infos.Report {

    /// <summary>
    /// 交易碼明細報表 (rpt link)
    /// </summary>
    public class ExRptChipTranDiscountChip : BaseExcelReport, IExcelReport {

        public ExRptChipTranDiscountChip(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {

            string pDepositor = "";
            string pLocationName = "";
            DateTime? pFDate = null;
            DateTime? pTDate = null;
            string pAgentCodeIn = "";
            string pAgentCName = "";
            bool pShowUsrId = true;


            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pCompNo"] is string) int.TryParse(__valCollect["pCompNo"].ToString(), out pCompNo);
            if (__valCollect["pCageCodeIn"] is string) pCageCodeIn = __valCollect["pCageCodeIn"].ToString();
            if (__valCollect["pAgentCNameSearch"] is string) pAgentCName = __valCollect["pAgentCNameSearch"].ToString();
            if (__valCollect["pFDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pFDate"].ToString());//DateTime.TryParse(__valCollect["pFDate"].ToString(), out pFDate);
            if (__valCollect["pTDate"] is string) pTDate = Utils.StringToDateTime(__valCollect["pTDate"].ToString());//DateTime.TryParse(__valCollect["pTDate"].ToString(), out pTDate);
            if (__valCollect["pDepositor"] is string) pDepositor = __valCollect["pDepositor"].ToString();
            if (__valCollect["pLocationName"] is string) pLocationName = __valCollect["pLocationName"].ToString();
            if (__valCollect["pIncludeInactiveAccount"] is string) pIncludeInactiveAccount = __valCollect["pIncludeInactiveAccount"].ToString();
            if (__valCollect["pShowUsrId"] is string) pShowUsrId = __valCollect["pShowUsrId"].ToString() == "Y" ? true : false;

            string _templatePath = __currDirectory + "ExcelTemplate\\RpteChipTranDiscountChip.xlsx";
            ReportInfo _info = new ReportInfo();

            try {

                if (pCompNo == 0)
                    pCompaniesStr = Lang.global_txtAll;
                else {
                    string _companiesStr = _info.GetRptFnCompaniesStr(String.Empty, String.Empty, pCompNo, StatusType.ALL);
                    if (_companiesStr != null) {
                        pCompaniesStr = _companiesStr;
                    }
                }
            
                
                //*wcf start
                List<GetRpteChipTranDiscountChipResult> _allLst = _info.GetRpteChipTranDiscountChip ( pAgentCodeIn, pAgentCName, pDepositor, pCompNo,  pCageCodeIn, pFDate, pTDate, pIncludeInactiveAccount).ToList();

                Dictionary<string, List<GetRpteChipTranDiscountChipResult>> _dict = new Dictionary<string, List<GetRpteChipTranDiscountChipResult>>();


                //Sort By Currency
                string _curCode = "";
                foreach (var _rec in _allLst) {
                    _curCode = string.IsNullOrWhiteSpace(_rec.wCurrCode) ? "" : _rec.wCurrCode;
                    if (_dict.ContainsKey(_curCode)) {
                        _dict[_curCode].Add(_rec);
                    } else {
                        _dict.Add(_curCode, new List<GetRpteChipTranDiscountChipResult>() { _rec });
                    }
                }

                //__excel = ExcelFile.Load(_templatePath);
                __excel.LoadXlsx(_templatePath, XlsxOptions.None);
                ExcelWorksheet _tempWS = __excel.Worksheets[0];


                string _searchAgentCode = "";
                if (!String.IsNullOrEmpty(pAgentCodeIn)) {
                    var agent = _info.GetRptAgentList(pAgentCodeIn, string.Empty).FirstOrDefault();
                    if (agent != null) {
                        _searchAgentCode = agent.wAgentCode;
                    }
                }

                //交易碼明細報表

                _tempWS.Cells["B2"].Value = pLocationName;

                _tempWS.Cells["B3"].Value = _searchAgentCode;
                    if (_tempWS.Cells["B3"].Value.ToString() == "") {
                    _tempWS.Cells["B3"].Value = pAgentCName;
                }
                    if (_tempWS.Cells["B3"].Value.ToString() == "") { 
                    _tempWS.Cells["B3"].Value = Lang.global_txtAll; }
                        
                        ;
                //_tempWS.Cells["E3"].Value = pAgentCName + ((pAgentCodeIn != "") ? ( _searchAgentCode) : "");
                _tempWS.Cells["G2"].Value = pDepositor;
                _tempWS.Cells["B4"].Value = (pFDate == null) ? "" : pFDate.Value.ToString(ConstantString.STR_DATEMINUTE) + " " + Lang.global_txtTo + " " + pTDate.Value.ToString(ConstantString.STR_DATEMINUTE);
                _tempWS.Cells["N4"].Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);
                _tempWS.Cells["N2"].Value = __compMainName;
  


                int _tempStartRow = 6;


                foreach (KeyValuePair<string, List<GetRpteChipTranDiscountChipResult>> _itemLst in _dict) {
                    ExcelWorksheet _ws = __excel.Worksheets.AddCopy(string.IsNullOrWhiteSpace(_itemLst.Key) ? "NIL" : _itemLst.Key, _tempWS);
                    _ws.Cells["E2"].Value = _itemLst.Key;
                    int _startRow = _tempStartRow;
                    List<GetRpteChipTranDiscountChipResult> _lst = _itemLst.Value;

                    string _rowId = _startRow.ToString();

                    string _TranType;
                    string _SourceType;
                    decimal _SumAmount = 0;
                  

                    string _totalRow = (_lst.Count + _startRow) .ToString();

                    //Add each Item
                    foreach (var item in _lst) {
                        _rowId = _startRow.ToString();
                        _ws.Cells["A" + _rowId].Value = item.wCurDateTime.ToString(ConstantString.STR_DATE); ;
                        _ws.Cells["B" + _rowId].Value = item.wComName;
                        _ws.Cells["C" + _rowId].Value = item.wAgentCode_Display;
                        _ws.Cells["D" + _rowId].Value = item.wAgentCName;
                        _ws.Cells["E" + _rowId].Value = item.wDepositor;
                        _TranType = "";
                            if (item.wTranType == "CR")
                                _TranType = Lang.txtSELL;  
                            else if (item.wTranType == "CS")
                                _TranType = Lang.txtBUY;   
                        _ws.Cells["F" + _rowId].Value = _TranType;

                        _SourceType = "";
                            if (item.wSourceType == "STORE_C")
                                _SourceType = Lang.txtCash; 
                            else if (item.wSourceType == "STORE_CC")
                                _SourceType = Lang.txtCashTypeCC;
                            else if (item.wSourceType == "STORE_CH")
                                _SourceType = Lang.txtCashierCheck;

                            else if (item.wSourceType == "WIN")
                                _SourceType = Lang.typeChip_Win;
                            else if (item.wSourceType == "WIN_R")
                                _SourceType = Lang.txtRemittanceTran;
                            else if (item.wSourceType == "WIN_C")
                                _SourceType = Lang.txtCommission;

                            else if (item.wSourceType == "STORE_C_N")
                                _SourceType = Lang.txtCash_New;
                            else if (item.wSourceType == "STORE_CC_N")
                                _SourceType = Lang.txtCashTypeCC_New;
                            else if (item.wSourceType == "STORE_CH_N")
                                _SourceType = Lang.txtCashierCheck_New;

                            else if (item.wSourceType == "WIN_N")
                                _SourceType = Lang.typeChip_Win_New;
                            else if (item.wSourceType == "WIN_R_N")
                                _SourceType = Lang.txtRemittanceTran_New;
                            else if (item.wSourceType == "WIN_C_N")
                                _SourceType = Lang.txtCommission_New;

                            else if (item.wSourceType == "CHIP_DIS")

                        _SourceType = Lang.txtDiscountChip;
                        _ws.Cells["G" + _rowId].Value = _SourceType;


                        if (item.wBuy != 0){            
                            _ws.Cells["H" + _rowId].Value = item.wBuy / 10000;// 買入
                        }

                        if (item.wSell != 0) {
                        _ws.Cells["I" + _rowId].Value = item.wSell / 1000; // 賣出
                        }
                        _ws.Cells["J" + _rowId].Value = item.wDiffAmount / 10000;
                        _ws.Cells["K" + _rowId].Value = item.wDiscountAmount / 10000; //交易碼
                        _ws.Cells["L" + _rowId].Value = item.wCurrCode;
                        _ws.Cells["M" + _rowId].Value = item.wRemark;
                        _ws.Cells["N" + _rowId].Value = item.wInteralRemark; //內部備註  
                        _ws.Cells["O" + _rowId].Value = item.wDate.ToString(ConstantString.STR_DATE); //入數日期  
                        _ws.Cells["P" + _rowId].Value = pShowUsrId ? item.wUsrId : item.wUserName; ; //經手人
                        _SumAmount += item.wDiscountAmount;
                        _startRow++;
                    }

                    CellRange _cr = _ws.Rows[_totalRow].Cells;
                    char[] _ALCharsAll = "GHIJK".ToCharArray();
                    foreach (char _c in _ALCharsAll) {
                        _cr[_c.ToString()].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                    }

                    _ws.Cells["G" + _totalRow].Value = Lang.txtSum + ":" ; //總和:
                    _ws.Cells["K" + _totalRow].Value = _SumAmount / 10000; //總和:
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
