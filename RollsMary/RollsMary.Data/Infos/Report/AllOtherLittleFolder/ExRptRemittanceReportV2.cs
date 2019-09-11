using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.CoreContext;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Data.Helpers;
using RollsMary.Data.RequestModels.Others;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Models.SUNERP_EX;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Drawing;
using System.Linq;
using System.Windows;

namespace RollsMary.Data.Infos.Report {

    /// <summary>
    /// 103.匯款報表
    /// Export103RptRemittance
    /// </summary>
    public class ExRptRemittanceReportV2 : BaseExcelReport, IExcelReport {

        public ExRptRemittanceReportV2(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
            if (__valCollect["pCompNo"] is string) int.TryParse(__valCollect["pCompNo"].ToString(), out pCompNo);
            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pFDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pFDate"].ToString());
            if (__valCollect["pTDate"] is string) pTDate = Utils.StringToDateTime(__valCollect["pTDate"].ToString());
            if (__valCollect["pType"] is string) pType = __valCollect["pType"].ToString();
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            if (__valCollect["pIncludeInactiveAccount"] is string) pIncludeInactiveAccount = __valCollect["pIncludeInactiveAccount"].ToString();
            string _templatePath = __currDirectory + "ExcelTemplate\\RptRemittanceV2.xlsx";// Server.MapPath("~/ExcelTemplate/RptRemittance.xlsx");

            try {
                ReportInfo rpt = new ReportInfo();
                SUNERP_EXUtils utilInfo = new SUNERP_EXUtils();
                Core.CoreInfo coreInfo = new Core.CoreInfo();
                
                int? errCode = 0;
                string errMsg = "";
                string _msg = "";
                List<GetLookUpResult> _storeLst = coreInfo.GetLookUp(ref _msg);
                
                GetRptRemittanceTranRt pRt = new GetRptRemittanceTranRt {
                    CageCodeIn = "",
                    AgentCodeIn = pAgentCodeIn,
                    FmDT = pFDate,
                    ToDT = pTDate,
                    TranType = pType,
                    LineGrp = pLineGrp,
                    RecStatus = 0,
                    IncludeInactiveAccount = pIncludeInactiveAccount
                };
                
                List<GetRptRemittanceTranModel> _lst = utilInfo.SUNERP_EX_GetRptRemittanceTran(pRt, ref errCode, ref errMsg);
                if (!__isMacauTime && _lst.Count() > 0) {
                    foreach (var _rec in _lst) {
                        if (_rec.CrtTimestamp != null) {
                            _rec.CrtTimestamp = ((DateTime)_rec.CrtTimestamp).AddHours(-8).AddHours(__timeZoneDiff);
                            ((DateTime)_rec.CrtTimestamp).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)_rec.CrtTimestamp)) ? 1 : 0);
                        }
                    }
                }
                if (pCompNo == 0)
                    pCompaniesStr = Lang.typeCompAll;
                else {
                    string _pCompaniesStr = rpt.GetRptFnCompaniesStr(String.Empty, String.Empty, pCompNo, StatusType.ALL);
                    if (_pCompaniesStr != null) {
                        pCompaniesStr = _pCompaniesStr;
                    }
                }
                
                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _ws = __excel.Worksheets[0];
                //匯款報表
                _ws.Cells["A1"].Value = __compGroupName + Lang.typeRREMITTANCERPT_Report;
                _ws.Cells["C3"].Value = pCompaniesStr;
                _ws.Cells["B2"].Value = Lang.txtFr + " " + ((pFDate == null) ? Lang.txtPreliminary : pFDate.Value.ToString(ConstantString.STR_DATE)) + " " + Lang.global_txtTo + " " + ((pTDate == null) ? Lang.txtLatest : pTDate.Value.ToString(ConstantString.STR_DATE));
                _ws.Cells["S3"].Value = Lang.txtPrintDate + ": " + __localDateTimeNow.ToString("yyyy-MM-dd HH:mm ");
                _ws.Cells["S2"].Value = Lang.txtPrintLocation + ": " + __compMainName;
                int _startRow = 5;
                if (_lst.Count() > 0) {
                    double _sBase = 10000;
                    int _rowNum = _startRow;
                    string _rowNumStr = _rowNum.ToString();
                    string currentRefNo = "";
                    string currentType = "";
                    DateTime currentDate = new DateTime();
                    foreach (var item in _lst) {
                        _ws.Cells["V" + _rowNumStr].Value = item.Mc;
                        _ws.Cells["V" + _rowNumStr].Style.VerticalAlignment = VerticalAlignmentStyle.Bottom;
                        _ws.Cells["V" + _rowNumStr].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                        //_ws.Cells["W" + _rowNumStr].Value = ((item.McAmt == 0) ? 0 : item.McAmt / _sBase * (item.TranType == "CS" ? 1 : -1)).ToString().Replace(',', '.');
                        _ws.Cells["W" + _rowNumStr].Value = (item.McAmt / _sBase).ToString().Replace(',', '.');
                        _ws.Cells["W" + _rowNumStr].Style.VerticalAlignment = VerticalAlignmentStyle.Bottom;
                        _ws.Cells["W" + _rowNumStr].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                        _ws.Cells["X" + _rowNumStr].Value = item.McType;
                        _ws.Cells["X" + _rowNumStr].Style.VerticalAlignment = VerticalAlignmentStyle.Bottom;
                        _ws.Cells["X" + _rowNumStr].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                        _ws.Cells["Y" + _rowNumStr].Value = item.Bank;
                        _ws.Cells["Y" + _rowNumStr].Style.VerticalAlignment = VerticalAlignmentStyle.Bottom;
                        _ws.Cells["Y" + _rowNumStr].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                        _ws.Cells["Z" + _rowNumStr].Value = item.Branch;
                        _ws.Cells["Z" + _rowNumStr].Style.VerticalAlignment = VerticalAlignmentStyle.Bottom;
                        _ws.Cells["Z" + _rowNumStr].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                        _ws.Cells["AA" + _rowNumStr].Value = item.CardNo;
                        _ws.Cells["AA" + _rowNumStr].Style.VerticalAlignment = VerticalAlignmentStyle.Bottom;
                        _ws.Cells["AA" + _rowNumStr].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                        _ws.Cells["AB" + _rowNumStr].Value = item.CardName;
                        _ws.Cells["AB" + _rowNumStr].Style.VerticalAlignment = VerticalAlignmentStyle.Bottom;
                        _ws.Cells["AB" + _rowNumStr].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                        _ws.Cells["AC" + _rowNumStr].Value = item.AgentCode_Display;
                        _ws.Cells["AC" + _rowNumStr].Style.VerticalAlignment = VerticalAlignmentStyle.Bottom;
                        _ws.Cells["AC" + _rowNumStr].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                        _ws.Cells["AD" + _rowNumStr].Value = item.McCName;
                        _ws.Cells["AD" + _rowNumStr].Style.VerticalAlignment = VerticalAlignmentStyle.Bottom;
                        _ws.Cells["AD" + _rowNumStr].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                        
                        if (item.RefNo != currentRefNo || item.TranType != currentType || currentDate != item.CrtTimestamp) {
                            _ws.Cells["A" + _rowNumStr].Value = item.TranType == "CS" ? DbLang.wRemittanceDeposit : DbLang.wRemittanceWithdraw;
                            _ws.Cells["A" + _rowNumStr].Style.VerticalAlignment = VerticalAlignmentStyle.Bottom;
                            _ws.Cells["A" + _rowNumStr].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                            _ws.Cells["B" + _rowNumStr].Value = Share.Global.OptionLst.Remittance.RecStatusOptLst.Options_all.Where(q => q.Key == item.RecStatus).Select(s => s.Title).FirstOrDefault();
                            _ws.Cells["B" + _rowNumStr].Style.VerticalAlignment = VerticalAlignmentStyle.Bottom;
                            _ws.Cells["B" + _rowNumStr].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                            _ws.Cells["C" + _rowNumStr].Value = item.RefNo;
                            _ws.Cells["C" + _rowNumStr].Style.VerticalAlignment = VerticalAlignmentStyle.Bottom;
                            _ws.Cells["C" + _rowNumStr].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                            _ws.Cells["D" + _rowNumStr].Value = item.CageCName;
                            _ws.Cells["D" + _rowNumStr].Style.VerticalAlignment = VerticalAlignmentStyle.Bottom;
                            _ws.Cells["D" + _rowNumStr].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                            _ws.Cells["E" + _rowNumStr].Value = item.RemittanceDate.ToString(ConstantString.STR_DATE);
                            _ws.Cells["E" + _rowNumStr].Style.VerticalAlignment = VerticalAlignmentStyle.Bottom;
                            _ws.Cells["E" + _rowNumStr].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                            _ws.Cells["F" + _rowNumStr].Value = item.CrtTimestamp.ToString(ConstantString.STR_DATEMINUTE);
                            _ws.Cells["F" + _rowNumStr].Style.VerticalAlignment = VerticalAlignmentStyle.Bottom;
                            _ws.Cells["F" + _rowNumStr].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                            _ws.Cells["G" + _rowNumStr].Value = item.AgentCode_Display;
                            _ws.Cells["G" + _rowNumStr].Style.VerticalAlignment = VerticalAlignmentStyle.Bottom;
                            _ws.Cells["G" + _rowNumStr].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                            _ws.Cells["H" + _rowNumStr].Value = item.CName;
                            _ws.Cells["H" + _rowNumStr].Style.VerticalAlignment = VerticalAlignmentStyle.Bottom;
                            _ws.Cells["H" + _rowNumStr].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                            if (_storeLst.Where(x => (x.wCode == item.Store) && (x.wType == "REMIT_STORE")).Count() > 0)
                                _ws.Cells["I" + _rowNumStr].Value = _storeLst.Where(x => (x.wCode == item.Store) && (x.wType == "REMIT_STORE")).First().wTitle;
                            else
                                _ws.Cells["I" + _rowNumStr].Value = "Internal Card not exists";
                                _ws.Cells["I" + _rowNumStr].Style.VerticalAlignment = VerticalAlignmentStyle.Bottom;
                                _ws.Cells["I" + _rowNumStr].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                                _ws.Cells["J" + _rowNumStr].Value = item.FromCurrCode;
                                _ws.Cells["J" + _rowNumStr].Style.VerticalAlignment = VerticalAlignmentStyle.Bottom;
                                _ws.Cells["J" + _rowNumStr].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                                _ws.Cells["K" + _rowNumStr].Value = item.TranType != "CS" ? "(" + (item.Amt == 0 ? 0 : (item.Amt / _sBase)).ToString().Replace(',', '.') + ")" : ((item.Amt == 0) ? 0 : (item.Amt / _sBase)).ToString().Replace(',', '.');
                                _ws.Cells["K" + _rowNumStr].Style.VerticalAlignment = VerticalAlignmentStyle.Bottom;
                                _ws.Cells["K" + _rowNumStr].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                                _ws.Cells["K" + _rowNumStr].Style.Font.Color = (item.TranType != "CS" ? Color.Red : Color.Black);
                                _ws.Cells["L" + _rowNumStr].Value = (item.FxRate == 0) ? 0 : item.FxRate;
                                _ws.Cells["L" + _rowNumStr].Style.VerticalAlignment = VerticalAlignmentStyle.Bottom;
                                _ws.Cells["L" + _rowNumStr].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                                _ws.Cells["M" + _rowNumStr].Value = (item.FxRateDiv == 0) ? 0 : item.FxRateDiv;
                                _ws.Cells["M" + _rowNumStr].Style.VerticalAlignment = VerticalAlignmentStyle.Bottom;
                                _ws.Cells["M" + _rowNumStr].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                                _ws.Cells["N" + _rowNumStr].Value = item.ToCurrCode;
                                _ws.Cells["N" + _rowNumStr].Style.VerticalAlignment = VerticalAlignmentStyle.Bottom;
                                _ws.Cells["N" + _rowNumStr].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                                _ws.Cells["O" + _rowNumStr].Value = ((item.HandlingAmt == 0) ? 0 : (item.HandlingAmt / _sBase)).ToString().Replace(',', '.');
                                _ws.Cells["O" + _rowNumStr].Style.VerticalAlignment = VerticalAlignmentStyle.Bottom;
                                _ws.Cells["O" + _rowNumStr].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                                _ws.Cells["P" + _rowNumStr].Value = (item.TranType != "CS" ? "(" + ((item.TransferredAmt == 0) ? 0 : item.TransferredAmt / _sBase) + ")" : ((item.TransferredAmt == 0) ? 0 : (item.TransferredAmt / _sBase)).ToString()).ToString().Replace(',', '.');
                                _ws.Cells["P" + _rowNumStr].Style.VerticalAlignment = VerticalAlignmentStyle.Bottom;
                                _ws.Cells["P" + _rowNumStr].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                                _ws.Cells["P" + _rowNumStr].Style.Font.Color = (item.TranType != "CS" ? Color.Red : Color.Black);
                                _ws.Cells["Q" + _rowNumStr].Value = (item.RefundedAmt == 0) ? "" : "(" + item.RefundedAmt.ToString() + ")";
                                _ws.Cells["Q" + _rowNumStr].Style.VerticalAlignment = VerticalAlignmentStyle.Bottom;
                                _ws.Cells["Q" + _rowNumStr].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                                _ws.Cells["Q" + _rowNumStr].Style.Font.Color = Color.Red;
                                _ws.Cells["R" + _rowNumStr].Value = (item.TranType != "CS" ? "(" + (item.TransferredAmt - item.RefundedAmt == 0 ? "0" : ((item.TransferredAmt - item.RefundedAmt) / _sBase).ToString()) + ")" : (((item.TransferredAmt - item.RefundedAmt) == 0) ? 0 : ((item.TransferredAmt - item.RefundedAmt) / _sBase)).ToString()).ToString().Replace(',', '.');
                                _ws.Cells["R" + _rowNumStr].Style.VerticalAlignment = VerticalAlignmentStyle.Bottom;
                                _ws.Cells["R" + _rowNumStr].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                                _ws.Cells["R" + _rowNumStr].Style.Font.Color = (item.TranType != "CS" ? Color.Red : Color.Black);
                                _ws.Cells["S" + _rowNumStr].Value = item.Remark;
                                _ws.Cells["S" + _rowNumStr].Style.WrapText = true;
                                _ws.Cells["S" + _rowNumStr].Style.VerticalAlignment = VerticalAlignmentStyle.Bottom;
                                _ws.Cells["S" + _rowNumStr].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                                _ws.Cells["T" + _rowNumStr].Value = item.UpdByCName;
                                _ws.Cells["T" + _rowNumStr].Style.VerticalAlignment = VerticalAlignmentStyle.Bottom;
                                _ws.Cells["T" + _rowNumStr].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                                _ws.Cells["U" + _rowNumStr].Value = item.AuthByCName;
                                _ws.Cells["U" + _rowNumStr].Style.VerticalAlignment = VerticalAlignmentStyle.Bottom;
                                _ws.Cells["U" + _rowNumStr].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                                _ws.Rows[_rowNumStr].Style.Borders.SetBorders(MultipleBorders.Top, SpreadsheetColor.FromName(ColorName.Black), LineStyle.Thin);
                        }
                        currentRefNo = item.RefNo;
                        currentType = item.TranType;
                        currentDate = item.CrtTimestamp;
                        _rowNum++;
                        _rowNumStr = _rowNum.ToString();
                    }
                    _ws.Columns[18].AutoFit(1, _ws.Rows[1], _ws.Rows[_ws.Rows.Count - 1]);
                } else {
                    _ws.Cells["A" + _startRow.ToString()].Value = Lang.txtMsgNoRecord;
                }
                return ExportExcelStream(__excel);
                //end wcf*/
            } catch (Exception ex) {
                //  Response.Write(ex.Message);
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }

            return __streamArr;
        }
    }
}
