using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Drawing;
using System.Linq;
using GemBox.Spreadsheet;
using RollsMary.Share.Resources;
using RollsMary.Data.DataContext.ReportAccountContext;
using Newtonsoft.Json;
using RollsMary.Share.Global.Constants;

namespace RollsMary.Data.Infos.Report {

    /// <summary>
    /// 36. 票單查詢
    ///  Export36RptVouDtlLst
    /// </summary>
    public class ExRptVouDtlLst : BaseExcelReport, IExcelReport {

        public ExRptVouDtlLst(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();   
        }

        public byte[] ExportExcelReport() {
            try {
                string _accCode = "";
                string pRoleCd = "";
                int _vouId = -1;

                if (__valCollect["pAccCode"] is string) _accCode = __valCollect["pAccCode"].ToString();
                if (__valCollect["pCompNo"] is string) if (!Int32.TryParse(__valCollect["pCompNo"].ToString(), out pCompNo)) pCompNo = -1;
                if (__valCollect["pDeptCode"] is string) pDeptCode = __valCollect["pDeptCode"].ToString();
                if (__valCollect["pVouId"] is string) if (!Int32.TryParse(__valCollect["pVouId"].ToString(), out _vouId)) _vouId = -1;
                if (__valCollect["pYearMth"] is string) pYearMth = __valCollect["pYearMth"].ToString();
                if (__valCollect["pLocationGrp"] is string) pLocationGrp = __valCollect["pLocationGrp"].ToString();
                if (__valCollect["pRoleCd"] is string) pRoleCd = __valCollect["pRoleCd"].ToString();
                if (__valCollect["pRoleProgType"] is string) pType = __valCollect["pRoleProgType"].ToString();

                //*wcf start
                ReportInfo _info = new ReportInfo();
                ReportAccountInfo _infoAccount = new ReportAccountInfo();
                __showReturn = pShowReturn;
                List<GetRptVouDtlResult> _vdList = new List<GetRptVouDtlResult>();
                List<GetRptVouDtlResult> _tmpVdList = _infoAccount.GetRptVouDtl(_accCode, pCompNo, pDeptCode, pYearMth, pLocationGrp, _vouId, 1, int.MaxValue).ToList();
                //List<vwVouDtl> _vdList = __wcfAccounting.GetVwVouDtl().Where(w => (_accCode == "" || w.wAcctCode == _accCode)
                //                                                                    && (pCompNo == -1 || w.wCompNo == pCompNo)
                //                                                                    && (pDeptCode == "Empty" || w.wDeptCode == pDeptCode)
                //                                                                    && (_vouId == -1 || w.wVouId == _vouId)
                //                                                                    && (pYearMth == "" || w.wVouYearMth == pYearMth)
                //                                                                    && (pLocationGrp == "" || w.wLocationGrp == pLocationGrp)).ToList();


                List<GetRptRoleProgDtlListResult> _rpdLst = _infoAccount.GetRptRoleProgDtlList(pRoleCd, "ACCOUNTING", pType);
                List<GetRptGlDeptResult> _deptLst = new List<GetRptGlDeptResult>();
                List<GetRptGlDeptResult> _allDeptLst = _infoAccount.GetRptGlDept("").ToList();
                bool _hasAllPermission = true;
                foreach (object _o in _rpdLst) {
                    if (_o is GetRptRoleProgDtlListResult) {
                        GetRptRoleProgDtlListResult _rpd = _o as GetRptRoleProgDtlListResult;
                        if (!string.IsNullOrEmpty(_rpd.wValue)) {
                            _deptLst.Add(JsonConvert.DeserializeObject<GetRptGlDeptResult>(_rpd.wValue));
                        }
                    }
                }
                //GET 有權限的deptCode vs all deptCode, if missing then != _hasAllPermission, will not show 無deptCode的rec
                foreach (GetRptGlDeptResult _d in _allDeptLst) {
                    if (!_deptLst.Where(w => w.wDeptCode == _d.wDeptCode).Any())
                        _hasAllPermission = false;
                }

                foreach (GetRptVouDtlResult _v in _tmpVdList) {
                    if (_deptLst.Where(w => w.wDeptCode == _v.wDeptCode || (pDeptCode == "Empty" && _v.wDeptCode == "")).Any()) {
                        _vdList.Add(_v);
                    }
                }

                string _templateSettlePath = __currDirectory + "ExcelTemplate\\RptVouDtlLst.xlsx"; //Server.MapPath("~/ExcelTemplate/RptVouDtlLst.xlsx");
                __excel.LoadXlsx(_templateSettlePath, XlsxOptions.None);
                ExcelWorksheet _ws = __excel.Worksheets[0];

                if (pCompNo > 0) {
                    string _companiesStr = _info.GetRptFnCompaniesStr(String.Empty, String.Empty, pCompNo, StatusType.ALL);
                    if (_companiesStr != null) {
                        pCompaniesStr = _companiesStr;
                        //if (__wcf.GetMCompany().Where(q => q.wCompNo == pCompNo).Any())
                        //    pCompaniesStr = __wcf.GetMCompany().Where(q => q.wCompNo == pCompNo).FirstOrDefault().wCName;
                    }
                }
                string _deptName = "";
                if (pDeptCode != "Empty" || pDeptCode != "") {
                    if (_infoAccount.GetRptGlDept(pDeptCode).Where(q => q.wDeptCode == pDeptCode).Any())
                        _deptName = _infoAccount.GetRptGlDept(pDeptCode).Where(q => q.wDeptCode == pDeptCode).FirstOrDefault().wDeptName;
                    //if (__wcfAccounting.GetGlDept().Where(q => q.wDeptCode == pDeptCode).Any())
                    //    _deptName = __wcfAccounting.GetGlDept().Where(q => q.wDeptCode == pDeptCode).FirstOrDefault().wDeptName;
                }

                //票單查詢報表
                _ws.Cells["A1"].Value = __compGroupName + Lang.txtRptVouDtlLst + ((pYearMth != "") ? ("(" + pYearMth + ")") : "");
                _ws.Cells["B2"].Value = pCompaniesStr;
                _ws.Cells["B3"].Value = _deptName;
                _ws.Cells["K2"].Value = Lang.txtPrintDate + ": " + __localDateTimeNow.ToString("yyyy-MM-dd HH:mm ");
                _ws.Cells["K3"].Value = Lang.txtPrintLocation + ": " + __compMainName;
                int _startRow = 5;

                if (_vdList.Count() > 0) {
                    int _rowNum = _startRow;
                    string _rowNumStr = _rowNum.ToString();

                    foreach (var item in _vdList) {
                        _ws.Cells["A" + _rowNumStr].Value = item.wVouId;
                        _ws.Cells["B" + _rowNumStr].Value = item.wCompName;
                        _ws.Cells["C" + _rowNumStr].Value = item.wDeptName;
                        _ws.Cells["D" + _rowNumStr].Value = item.wRefNo;
                        _ws.Cells["E" + _rowNumStr].Value = item.wAcctName;
                        _ws.Cells["F" + _rowNumStr].Value = item.wCurrCode;
                        _ws.Cells["G" + _rowNumStr].Value = item.wCurrRate;
                        _ws.Cells["G" + _rowNumStr].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                        _ws.Cells["G" + _rowNumStr].Style.NumberFormat = "#,###.00;-#,###.00";
                        _ws.Cells["H" + _rowNumStr].Value = item.wDebitAmt;
                    
                        _ws.Cells["H" + _rowNumStr].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                        _ws.Cells["H" + _rowNumStr].Style.NumberFormat = "#,###.0;-#,###.0";
                        _ws.Cells["I" + _rowNumStr].Value = item.wCreditAmt;                      
                        _ws.Cells["I" + _rowNumStr].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                        _ws.Cells["I" + _rowNumStr].Style.NumberFormat = "#,###.0;-#,###.0";
                        _ws.Cells["J" + _rowNumStr].Value = item.wEventCode;
                        _ws.Cells["K" + _rowNumStr].Value = item.wVouDesc;
                        _ws.Cells["L" + _rowNumStr].Value = (item.wUpdDt == null) ? "" : ((DateTime)item.wUpdDt).ToString(ConstantString.STR_DATE);

                        char[] _ALChars = "ABCDEFGHIJKL".ToCharArray();
                        foreach (char _c in _ALChars) {
                            _ws.Cells[_c + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                        }

                        _rowNum++;
                        _rowNumStr = _rowNum.ToString();
                    }

                    int _endRow = _startRow + _vdList.Count();
                    if (_endRow > 0) {
                        _ws.Cells["H" + (_endRow).ToString()].Formula = String.Format("=SUM(H{0}:H{1})", _startRow, _endRow - 1);
                        _ws.Cells["H" + (_endRow).ToString()].Style.NumberFormat = "#,###.0;-#,###.0";

                        _ws.Cells["I" + (_endRow).ToString()].Formula = String.Format("=SUM(I{0}:I{1})", _startRow, _endRow - 1);
                        _ws.Cells["I" + (_endRow).ToString()].Style.NumberFormat = "#,###.0;-#,###.0";
                    }
                } else {
                    _ws.Cells["A" + _startRow.ToString()].Value = Lang.txtMsgNoRecord;
                }
                return ExportExcelStream(__excel);

                // end wcf*/
                return __streamArr;
            } catch (Exception _ex) {
                throw _ex;
            }
        }
    }
}