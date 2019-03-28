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
    ///  工作記錄報表 (rpt link)
    ///  
    /// </summary>
    public class ExRptRealTimeWorkRecord : BaseExcelReport, IExcelReport {

        public ExRptRealTimeWorkRecord(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {

            if (__valCollect["pFromDate"] is string) pFDate = Utils.StringToDateTime(Convert.ToDateTime(__valCollect["pFromDate"]).ToString(ConstantString.STR_DATE));
            if (__valCollect["pToDate"] is string) pTDate = Utils.StringToDateTime(Convert.ToDateTime(__valCollect["pToDate"]).ToString(ConstantString.STR_DATE));
            if (__valCollect["pUsrRid"] is string) int.TryParse(__valCollect["pUsrRid"].ToString(), out pUsrRid);
            if (__valCollect["pTeamRid"] is string) pTeamRid = Convert.ToInt64(__valCollect["pTeamRid"].ToString());
            if (__valCollect["pLocation"] is string) pLocation = __valCollect["pLocation"].ToString();
            if (__valCollect["pCompNo"] is string) int.TryParse(__valCollect["pCompNo"].ToString(), out pCompNo);


            string _templatePath = __currDirectory + "ExcelTemplate\\RptRealTimeWorkRecord.xlsx";
            ReportInfo _info = new ReportInfo();
            try {
                //*wcf start
                List<GetRptVIPRealTimeWorkRecordListResult> _lst = new List<GetRptVIPRealTimeWorkRecordListResult>();


                _lst = _info.GetRptVIPRealTimeWorkRecordList(pFDate.GetValueOrDefault(), pTDate.GetValueOrDefault(), pUsrRid, pTeamRid, pLocation, pCompNo).ToList<GetRptVIPRealTimeWorkRecordListResult>();

                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _ws = __excel.Worksheets[0];

                // _ws.Cells["A1"].Value = __compGroupName + Lang.typeRVIPINOUTTIMERPT_Report;
                pYearMth = pFDate.GetValueOrDefault().ToString("yyyy-MM-dd") + " - " + pTDate.GetValueOrDefault().ToString("yyyy-MM-dd");
                _ws.Cells["C2"].Value = pYearMth;
                _ws.Cells["F2"].Value = __compMainName;
                _ws.Cells["I2"].Value = DateTime.Now.ToString("yyyy-MM-dd HH:mm");

                int _startRow = 5;

                if (_lst.Count() > 0) {
                    int _rowNum = _startRow;
                    string _rowNumStr = _rowNum.ToString();

                    int _i = 0;
                    foreach (var item in _lst) {
                        _i++;

                        _ws.Cells["A" + _rowNumStr].Value = string.IsNullOrEmpty(item.wVIPRealTimeWorkRid.ToString()) ? " - " : item.wVIPRealTimeWorkRid.ToString();
                        _ws.Cells["B" + _rowNumStr].Value = string.IsNullOrEmpty(item.wRecordDatetime.ToString("yyyy-MM-dd")) ? " - " : item.wRecordDatetime.ToString("yyyy-MM-dd");
                        _ws.Cells["C" + _rowNumStr].Value = string.IsNullOrEmpty(item.wUpdUsrEmpNo) ? " - " : item.wUpdUsrEmpNo;
                        _ws.Cells["D" + _rowNumStr].Value = string.IsNullOrEmpty(item.wUpdUsrCName) ? " - " : item.wUpdUsrCName;
                        _ws.Cells["E" + _rowNumStr].Value = string.IsNullOrEmpty(item.wTeamName) ? " - " : item.wTeamName;
                        _ws.Cells["F" + _rowNumStr].Value = string.IsNullOrEmpty(item.wRecordDatetime.ToString("HH:mm")) ? " - " : item.wRecordDatetime.ToString("HH:mm");
                        _ws.Cells["G" + _rowNumStr].Value = string.IsNullOrEmpty(item.wWorkTypeDisplay) ? " - " : item.wWorkTypeDisplay;

                        if (item.wAgentList.Contains('|')) {
                            List<string> agentLst = item.wAgentList.Split('|').ToList<string>();
                            _ws.Cells["H" + _rowNumStr].Value = string.IsNullOrEmpty(agentLst[0]) ? " - " : agentLst[0];
                            _ws.Cells["I" + _rowNumStr].Value = string.IsNullOrEmpty(agentLst[1]) ? " - " : agentLst[1];
                        } else {
                            _ws.Cells["H" + _rowNumStr].Value = " - ";
                            _ws.Cells["I" + _rowNumStr].Value = " - ";
                        }
                        _ws.Cells["J" + _rowNumStr].Value = string.IsNullOrEmpty(item.wLocationTypeCName) ? " - " : item.wLocationTypeCName;
                        _ws.Cells["K" + _rowNumStr].Value = string.IsNullOrEmpty(item.wLocationName) ? " - " : item.wLocationName;
                        _ws.Cells["L" + _rowNumStr].Value = string.IsNullOrEmpty(item.wToLocationTypeCName) ? " - " : item.wToLocationTypeCName;
                        _ws.Cells["M" + _rowNumStr].Value = string.IsNullOrEmpty(item.wToLocationName) ? " - " : item.wToLocationName;
                        _ws.Cells["N" + _rowNumStr].Value = string.IsNullOrEmpty(item.wNonAgentJobLocatDisplay) ? " - " : item.wNonAgentJobLocatDisplay;
                        _ws.Cells["O" + _rowNumStr].Value = string.IsNullOrEmpty(item.wNonAgentJobLocationTypeCName) ? " - " : item.wNonAgentJobLocationTypeCName;
                        _ws.Cells["P" + _rowNumStr].Value = string.IsNullOrEmpty(item.wNonAgentJobTypeDisplay) ? " - " : item.wNonAgentJobTypeDisplay;
                        _ws.Cells["Q" + _rowNumStr].Value = string.IsNullOrEmpty(item.wCompCName) ? " - " : item.wCompCName;
                        _ws.Cells["R" + _rowNumStr].Value = string.IsNullOrEmpty(item.wRemark) ? " - " : item.wRemark;
                        _ws.Cells["S" + _rowNumStr].Value = string.IsNullOrEmpty(item.wUserLst) ? " - " : item.wUserLst;


                        _rowNum++;
                        _rowNumStr = _rowNum.ToString();
                    }
                } else {
                    _ws.Cells["A" + _startRow.ToString()].Value = Lang.txtMsgNoRecord;
                }

                return ExportExcelStream(__excel);
            } catch (Exception ex) {
                // Response.Write(ex.Message);
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }

            return __streamArr;
        }
    }
}
