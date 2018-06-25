using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Net;
using GemBox.Spreadsheet;
using Newtonsoft.Json;
using RollsMary.Share;
using RollsMary.Share.Resources;
using RollsMary.Data.Extension;
using RollsMary.Share.Global.Constants;
using RollsMary.Data.DataContext.ReportContext;

namespace RollsMary.Data.Infos.Report {

    /// <summary>
    /// MD戶口歷史跟進人
    /// RAGENTFOLLOWHISTORYRPT
    /// </summary>
    public class ExRptAgentFollowHistory : BaseExcelReport, IExcelReport {

        public ExRptAgentFollowHistory(NameValueCollection valCollect) {
            __valCollect = valCollect;
        }

        public byte[] ExportExcelReport() {
            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
           // if (__valCollect["pAgentID"] is string) pagentid = __valCollect["pAgentID"].ToString();
            if (__valCollect["pAgentCName"] is string) pAgentCName = __valCollect["pAgentCName"].ToString();
            if (__valCollect["pYearMth"] is string) pYearMth = __valCollect["pYearMth"].ToString();

            string _templatePath = __currDirectory + "ExcelTemplate\\RptAgentFollowHistory.xlsx"; //  Server.MapPath("~/ExcelTemplate/RptWinLossReward.xlsx");


            try {
                if (string.IsNullOrEmpty(pYearMth))
                    pYearMth = null;

                ReportInfo _info = new ReportInfo();
              //  List<GetRptAgentFollowHistoryResult> AgentFollowHistoryData = _info.GetRptAgentFollowHistory("1000010180", "");
                List<GetRptAgentFollowHistoryResult> AgentFollowHistoryData = _info.GetRptAgentFollowHistory(pAgentCodeIn, pYearMth);

                __excel = ExcelFile.Load(_templatePath);

                ExcelWorksheet _ws = __excel.Worksheets[0];
                ////戶口資料表
                //_ws.Cells["A1"].Value = Lang.typeRAGENTTYPERPT_Report;
                //_ws.Cells["B2"].Value = (String.IsNullOrEmpty(pAgentID)) ? Lang.btnSelAll : (pAgentID + "(" + pAgentCName + ")");
                //_ws.Cells["B3"].Value = pYearMth;
                //_ws.Cells["I3"].Value = pNumOfMonth;

                int _startRow = 2;

                if (AgentFollowHistoryData.Count > 0) {
                    int _rowNum = _startRow;
                    string _rowNumStr = _rowNum.ToString();
                    foreach (var _i in AgentFollowHistoryData) {
                        // _ws.Cells["A" + _rowNumStr].Value = item.wDate.ToString(ConstantString.STR_DATE);
                        _ws.Cells["A" + _rowNumStr].Value = _i.wAgentID;
                        _ws.Cells["B" + _rowNumStr].Value = _i.wAgentCode;
                        _ws.Cells["C" + _rowNumStr].Value = _i.wAgentName;
                        _ws.Cells["D" + _rowNumStr].Value = _i.wType;
                        _ws.Cells["E" + _rowNumStr].Value = _i.wStar;
                        _ws.Cells["F" + _rowNumStr].Value = _i.wYearMth;
                        _ws.Cells["G" + _rowNumStr].Value = _i.wAgentTeamName;
                        _ws.Cells["H" + _rowNumStr].Value = _i.wAgentFollowUsrId;
                        _ws.Cells["I" + _rowNumStr].Value = _i.wAgentFollowCName;
                        _ws.Cells["J" + _rowNumStr].Value = _i.wAgentFollowUpdDt;
                        _ws.Cells["K" + _rowNumStr].Value = _i.wAgentFollowCurDt;

                        _rowNum++;
                        _rowNumStr = _rowNum.ToString();
                    }

                    ////AutoFit
                    //int _columnCount = _ws.CalculateMaxUsedColumns();
                    //for (int i = 0; i < _columnCount; i++)
                    //    _ws.Columns[i].AutoFit(1, _ws.Rows[1], _ws.Rows[_ws.Rows.Count - 1]);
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