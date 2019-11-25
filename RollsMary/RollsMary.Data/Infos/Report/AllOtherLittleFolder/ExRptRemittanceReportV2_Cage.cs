using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.CoreContext;
using RollsMary.Data.Helpers;
using RollsMary.Data.RequestModels.Others;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models.SUNERP_EX;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Drawing;
using System.Linq;

namespace RollsMary.Data.Infos.Report {

    /// <summary>
    /// 103.匯款報表
    /// Export103RptRemittance
    /// </summary>
    public class ExRptRemittanceReportV2_Cage : BaseExcelReport, IExcelReport {

        public ExRptRemittanceReportV2_Cage(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
            if (__valCollect["pCageCodeIn"] is string) pCageCodeIn = __valCollect["pCageCodeIn"].ToString();
            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pFDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pFDate"].ToString());
            if (__valCollect["pTDate"] is string) pTDate = Utils.StringToDateTime(__valCollect["pTDate"].ToString());
            if (__valCollect["pType"] is string) pType = __valCollect["pType"].ToString();
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            if (__valCollect["pIncludeInactiveAccount"] is string) pIncludeInactiveAccount = __valCollect["pIncludeInactiveAccount"].ToString();
            string _templatePath = __currDirectory + "ExcelTemplate\\RptRemittanceV2_Cage.xlsx";// Server.MapPath("~/ExcelTemplate/RptRemittance.xlsx");

            try {
                ReportInfo rpt = new ReportInfo();
                SUNERP_EXUtils utilInfo = new SUNERP_EXUtils();
                Core.CoreInfo coreInfo = new Core.CoreInfo();

                int? errCode = 0;
                string errMsg = "";
                string _msg = "";
                List<GetLookUpResult> _storeLst = coreInfo.GetLookUp(ref _msg);

                GetRptRemittanceTranCageRt pRt = new GetRptRemittanceTranCageRt {
                    CageCodeIn = pCageCodeIn,
                    AgentCodeIn = pAgentCodeIn,
                    FmDT = pFDate,
                    ToDT = pTDate,
                    RecStatus = pType,
                    LineGrp = pLineGrp,
                    IncludeInactiveAccount = pIncludeInactiveAccount
                };

                List<GetRptRemittanceTranCageModel> _lst = utilInfo.SUNERP_EX_GetRptRemittanceTranCage(pRt, ref errCode, ref errMsg);
                if (!__isMacauTime && _lst.Count() > 0) {
                    foreach (var _rec in _lst) {
                        if (_rec.CrtTimestamp != null) {
                            _rec.CrtTimestamp = ((DateTime)_rec.CrtTimestamp).AddHours(-8).AddHours(__timeZoneDiff);
                            ((DateTime)_rec.CrtTimestamp).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)_rec.CrtTimestamp)) ? 1 : 0);
                        }
                    }
                }
                if (pCageCodeIn == "")
                    pCages = Lang.typeCompAll;
                else {
                    string _pCageStr = rpt.GetRptFnCagesStr(String.Empty, String.Empty, pCageCodeIn, StatusType.ALL);
                    if (_pCageStr != null) {
                        pCages = _pCageStr;
                    }
                }

                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _ws = __excel.Worksheets[0];
                //匯款報表
                _ws.Cells["A1"].Value = __compGroupName + Lang.typeRREMITTANCERPT_Report;
                _ws.Cells["C3"].Value = pCages;
                _ws.Cells["B2"].Value = Lang.txtFr + " " + ((pFDate == null) ? Lang.txtPreliminary : pFDate.Value.ToString(ConstantString.STR_DATE)) + " " + Lang.global_txtTo + " " + ((pTDate == null) ? Lang.txtLatest : pTDate.Value.ToString(ConstantString.STR_DATE));
                _ws.Cells["M3"].Value = Lang.txtPrintDate + ": " + __localDateTimeNow.ToString("yyyy-MM-dd HH:mm ");
                _ws.Cells["M2"].Value = Lang.txtPrintLocation + ": " + __compMainName;
                int _startRow = 5;
                if (_lst.Count() > 0) {
                    double _sBase = 10000;
                    int _rowNum = _startRow;
                    string _rowNumStr = _rowNum.ToString();

                    foreach (var item in _lst) {
                        _ws.Cells["A" + _rowNumStr].Value = Share.Global.OptionLst.RemittanceTransTypeLst.OptionsAll_Rpt.Where(q => q.Key == item.TranTypeRecStatus).Select(s => s.Title).FirstOrDefault();
                        _ws.Cells["B" + _rowNumStr].Value = item.CageCName;
                        _ws.Cells["C" + _rowNumStr].Value = item.RefNo;
                        _ws.Cells["D" + _rowNumStr].Value = item.CrtTimestamp.ToString(ConstantString.STR_DATETIME);
                        _ws.Cells["E" + _rowNumStr].Value = item.AgentCode_Display;
                        _ws.Cells["F" + _rowNumStr].Value = item.CName;
                        _ws.Cells["G" + _rowNumStr].Value = _storeLst.Where(x => (x.wCode == item.Store) && (x.wType == "REMIT_STORE")).First().wTitle; ;
                        _ws.Cells["H" + _rowNumStr].Value = item.ToCurrCode;
                        //_ws.Cells["I" + _rowNumStr].Value = (item.Amt / _sBase).ToString().Replace(',', '.');

                        _ws.Cells["I" + _rowNumStr].Value = item.TranTypeRecStatus == "CR3" ? "(" + (item.Amt == 0 ? 0 : (item.Amt / _sBase)).ToString().Replace(',', '.') + ")" : ((item.Amt == 0) ? 0 : (item.Amt / _sBase)).ToString().Replace(',', '.');
                        _ws.Cells["I" + _rowNumStr].Style.Font.Color = (item.TranTypeRecStatus == "CR3" ? Color.Red : Color.Black);


                        _ws.Cells["J" + _rowNumStr].Value = item.UpdByCName;
                        _ws.Cells["K" + _rowNumStr].Value = item.AuthByCName;
                        _ws.Cells["L" + _rowNumStr].Value = item.ExchangeUpdByCName;
                        _ws.Cells["M" + _rowNumStr].Value = item.ExchangeAuthByCName;



                        foreach (var charV in "ABCDEFGHIJKLM") {
                            _ws.Cells[charV + _rowNumStr].Style.VerticalAlignment = VerticalAlignmentStyle.Bottom;
                            _ws.Cells[charV + _rowNumStr].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                        }
               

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
