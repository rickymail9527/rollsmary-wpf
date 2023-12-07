using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Linq;

namespace RollsMary.Data.Infos.Report {
    /// <summary>
    /// 102.OperateExternal
    ///  Export102RptOperateExternal
    /// </summary>

    public class ExRptOperateExternalV2 : BaseExcelReport, IExcelReport {

        public ExRptOperateExternalV2(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
            if (__valCollect["pFDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pFDate"].ToString()) ?? __localDateTimeNow;
            if (__valCollect["pTDate"] is string) pTDate = Utils.StringToDateTime(__valCollect["pTDate"].ToString()) ?? __localDateTimeNow;
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            if (!__isMacauTime) {
                pFDate = ((DateTime)pFDate).AddHours(-8).AddHours(__timeZoneDiff);
                ((DateTime)pFDate).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)pFDate)) ? 1 : 0);
                pTDate = ((DateTime)pTDate).AddHours(-8).AddHours(__timeZoneDiff);
                ((DateTime)pTDate).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)pTDate)) ? 1 : 0);
            }
            var rpt = new ReportInfo();
            try {
                //*wcf start
                //the same day

                List<GetRptOperateExternal_V2Result> _expList = rpt.GetRptOperateExternalV2List(pFDate, pTDate.Value, pLineGrp);
                List<GetRptOperateExternal_V2Result> _grplst = _expList.GroupBy(p => new { p.wCurrCode }).OrderBy(p => p.Key.wCurrCode).Select(p => p.First()).ToList();
                string _templatePath = __currDirectory + "ExcelTemplate\\RptOperateExternalV2Report.xlsx";// Server.MapPath("~/ExcelTemplate/RptOperateExternalReport.xlsx");
                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _tempWS = __excel.Worksheets[0];
                _tempWS.Name = string.Format("{0}{1}{2}{3}{4}", pTDate.Value.Month, Lang.wMonth, pTDate.Value.Day, Lang.wDay, _tempWS.Name);
                _tempWS.Cells["A1"].Value = string.Format("【{0}{1}{2}{3}{4}{5}】", pFDate.Value.Year, Lang.wYear, pFDate.Value.Month, Lang.wMonth, pFDate.Value.Day, Lang.wDay);
                foreach (var _currCode in _grplst) {

                    ExcelWorksheet _ws = __excel.Worksheets.AddCopy(string.IsNullOrWhiteSpace(_currCode.wCurrCode) ? "NIL" : _currCode.wCurrCode, _tempWS);
                    List<GetRptOperateExternal_V2Result> _grpCurrLst = _expList.Where(w => w.wCurrCode == _currCode.wCurrCode).ToList();

                    if (_grpCurrLst.Count > 0) {


                        int _startRow = 2;
                        int _currentRow = _startRow;


                        foreach (var item in _grpCurrLst) {
                            CellRange cr = _ws.Rows[_currentRow++].Cells;
                            cr["A"].Value = item.RowID; //編號
                            cr["B"].Value = item.wCompCName; //場館
                            cr["C"].Value = item.wAgentCode_Display; //戶口號碼
                            cr["D"].Value = item.wAgentCName; //姓名
                            cr["E"].Value = item.wAcctType; //戶口類型
                            cr["F"].Value = item.wAgentCName; //授權人
                            cr["G"].Value = item.wCustName; //客人名
                            cr["H"].Value = item.wCheckInDT; //入場時間
                            cr["I"].Value = item.wCheckOutDT; //離場時間
                            cr["J"].Value = item.wCapitalRemark;  //入場本金
                            cr["K"].Value = item.wCustWinLoss;  //上下數
                            cr["L"].Value = item.wRolling;  //轉碼
                            cr["M"].Value = item.wUpLvlAgentCode_Display;  //上線戶口
                            cr["N"].Value = item.wFollowStaff;  //跟進同事
                            cr["O"].Value = item.wFollowGrp;  //跟進組別(經理)
                        }
                    }
                }

                if (_expList.Count == 0) {
                    int _tempStartRow = 4;
                    _tempWS.Cells["A" + _tempStartRow.ToString()].Value = Lang.txtMsgNoRecord;
                } else {
                    __excel.Worksheets[0].Delete();
                }

                return ExportExcelStream(__excel);
            } catch (Exception ex) {
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }
            return __streamArr;
        }
    }
}