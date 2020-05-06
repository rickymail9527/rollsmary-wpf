using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Linq;

namespace RollsMary.Data.Infos.Report {

    /// <summary>
    ///  55.查詢-->會員每月升跌表 ->列印
    ///  Export55RptAccTypeUpDn
    /// </summary>
    public class ExRptAccTypeUpDn : BaseExcelReport, IExcelReport {

        public ExRptAccTypeUpDn(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
            try {
                string _FAgentCodeIn = string.Empty;
                string _TAgentCodeIn = string.Empty;
                if (__valCollect["pFAgentCode"] is string) pFAgentCode = __valCollect["pFAgentCode"].ToString();
                if (__valCollect["pTAgentCode"] is string) pTAgentCode = __valCollect["pTAgentCode"].ToString();
                if (__valCollect["pFAgentCodeIn"] is string) _FAgentCodeIn = __valCollect["pFAgentCodeIn"].ToString();
                if (__valCollect["pTAgentCodeIn"] is string) _TAgentCodeIn = __valCollect["pTAgentCodeIn"].ToString();
                if (__valCollect["pFDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pFDate"].ToString());// DateTime.TryParse(__valCollect["pFDate"].ToString(), out pFDate);
                if (__valCollect["pTDate"] is string) pTDate = Utils.StringToDateTime(__valCollect["pTDate"].ToString()); //DateTime.TryParse(__valCollect["pTDate"].ToString(), out pTDate);
                if (__valCollect["pStatus"] is string) pStatus = __valCollect["pStatus"].ToString();
                if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
                if (__valCollect["pIncludeInactiveAccount"] is string) pIncludeInactiveAccount = __valCollect["pIncludeInactiveAccount"].ToString();
                if (!__isMacauTime) {
                    pFDate = ((DateTime)pFDate).AddHours(-8).AddHours(__timeZoneDiff);
                    ((DateTime)pFDate).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)pFDate)) ? 1 : 0);
                    pTDate = ((DateTime)pTDate).AddHours(-8).AddHours(__timeZoneDiff);
                    ((DateTime)pTDate).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)pTDate)) ? 1 : 0);
                }
                ReportInfo _info = new ReportInfo();
                if (string.IsNullOrEmpty(pFAgentCode) && !string.IsNullOrEmpty(_FAgentCodeIn)) {
                    GetRptAgentResult _mAgent = _info.GetAgentByCodeIn(_FAgentCodeIn).FirstOrDefault();
                    if (_mAgent != null) {
                        pFAgentCode = _mAgent.wAgentCode;
                    }
                }

                if (string.IsNullOrEmpty(pTAgentCode) && !string.IsNullOrEmpty(_TAgentCodeIn)) {
                    GetRptAgentResult _mAgent = _info.GetAgentByCodeIn(_TAgentCodeIn).FirstOrDefault();
                    if (_mAgent != null) {
                        pTAgentCode = _mAgent.wAgentCode;
                    }
                }


                List<GetMthAccTypeUpDnResult> _AccTypeUpDnLst = _info.GetMthAccTypeUpDn(pFAgentCode, pTAgentCode, pFDate, pTDate, pStatus, pLineGrp, pIncludeInactiveAccount).ToList();

                //foreach (var result in _AccTypeUpDnLst) {
                //    result.wStatus = __rm.GetString("AccTypeUpDn_" + result.wStatus);
                //}

                string _templatePath = __currDirectory + "ExcelTemplate\\RptAccTypeUpDn.xlsx"; //Server.MapPath("~/ExcelTemplate/RptAccTypeUpDn.xlsx");
                __excel = ExcelFile.Load(_templatePath);

                ExcelWorksheet _ws = __excel.Worksheets[0];

                //會員每月升跌
                _ws.Cells["A1"].Value = __compGroupName + Lang.txtRptAccTypeLst;
                _ws.Cells["B2"].Value = Lang.txtFr + " " + ((pFDate == null) ? Lang.txtPreliminary : pFDate.Value.ToString(ConstantString.STR_DATEMINUTE)) + " " + Lang.global_txtTo + " " + ((pTDate == null) ? Lang.txtLatest : pTDate.Value.ToString(ConstantString.STR_DATEMINUTE));
                _ws.Cells["B3"].Value = pFAgentCode + " - " + pTAgentCode;
                _ws.Cells["B4"].Value = (pStatus == "U") ? Lang.txtAccTypeUp : (pStatus == "E") ? Lang.AccTypeExtend : (pStatus == "D") ? Lang.txtAccTypeDn : (pStatus == "-") ? Lang.txtChangeLevel : Lang.global_txtAll;
                _ws.Cells["D3"].Value = Lang.txtPrintDate + ": ";//+ __localDateTimeNow.ToString("yyyy-MM-dd HH:mm ");
                _ws.Cells["E3"].Value = __localDateTimeNow.ToString("yyyy-MM-dd HH:mm ");
                _ws.Cells["D4"].Value = Lang.txtPrintLocation + ": ";//+ __compMainName;
                _ws.Cells["E4"].Value = __compMainName;
                int _startRow = 6;

                if (_AccTypeUpDnLst.Count() > 0) {
                    int _rowNum = _startRow;
                    string _rowNumStr = _rowNum.ToString();
                    foreach (var item in _AccTypeUpDnLst) {
                        _ws.Cells["A" + _rowNumStr].Value = (item.wUpdDt == null) ? "" : item.wUpdDt.Value.ToString(ConstantString.STR_DATEMINUTE);
                        _ws.Cells["B" + _rowNumStr].Value = item.wAgentCode_Display;
                        _ws.Cells["C" + _rowNumStr].Value = item.wAgentName;
                        _ws.Cells["D" + _rowNumStr].Value = (item.wStatus == 'U') ? Lang.txtAccTypeUpDn_U : (item.wStatus == 'E') ? Lang.AccTypeExtend : (item.wStatus == 'D') ? Lang.txtAccTypeUpDn_D : (item.wStatus == '-') ? Lang.txtChangeLevel : "";
                        _ws.Cells["E" + _rowNumStr].Value = item.wFmTypeDesc;
                        _ws.Cells["F" + _rowNumStr].Value = item.wToTypeDesc;
                        _ws.Cells["G" + _rowNumStr].Value = item.wUpdBy_name;
                        _ws.Cells["H" + _rowNumStr].Value = item.wRemark;
                        _ws.Cells["I" + _rowNumStr].Value = item.wCName;

                        _rowNum++;
                        _rowNumStr = _rowNum.ToString();
                    }
                } else {
                    _ws.Cells["A" + _startRow.ToString()].Value = Lang.txtMsgNoRecord;
                }
                return ExportExcelStream(__excel);
            } catch (Exception ex) {
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }

            return __streamArr;
        }
    }
}
