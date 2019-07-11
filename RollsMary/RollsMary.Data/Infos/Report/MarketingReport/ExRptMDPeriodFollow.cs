using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Linq;

namespace RollsMary.Data.Infos.Report.OtherReport {
    class ExRptMDPeriodFollow : BaseExcelReport, IExcelReport {

        public ExRptMDPeriodFollow(NameValueCollection valCollect) {
            __valCollect = valCollect;
        }


        public byte[] ExportExcelReport() {
            long pTeamRID = 0;
            string pIsComm = "";
            pYearMth = __valCollect["pYearMth"].ToString();
            pTeamRID = Convert.ToInt64(__valCollect["pTeamRID"].ToString());
            pStatus = __valCollect["pStatus"].ToString();
            pIsComm = __valCollect["pIsComm"].ToString();
            pDeptCode = __valCollect["pDeptCode"].ToString();


            //string pYearMth, long pTeamRID, string pStatus, string pIsComm, string pDeptCode

            __reportName = Lang.typeMDPERIODFOLLOW_Core;
            string _templatePath = __currDirectory + "ExcelTemplate\\RptMDPeriodFollow.xlsx"; //  Server.MapPath("~/ExcelTemplate/RptWinLossReward.xlsx");


            try {
                if (string.IsNullOrEmpty(pYearMth))
                    pYearMth = null;
                ReportInfo _info = new ReportInfo();

                List<GetAgentFollowByIsCommResult> AgentFollowByIsCommData = _info.GetAgentFollowByIsComm(pYearMth, pTeamRID, pStatus, pIsComm, pDeptCode);

                __excel = ExcelFile.Load(_templatePath);

                ExcelWorksheet _ws = __excel.Worksheets[0];
                ////戶口資料表
                //_ws.Cells["A1"].Value = Lang.typeRAGENTTYPERPT_Report;
                //_ws.Cells["B2"].Value = (String.IsNullOrEmpty(pAgentID)) ? Lang.btnSelAll : (pAgentID + "(" + pAgentCName + ")");
                //_ws.Cells["B3"].Value = pYearMth;
                //_ws.Cells["I3"].Value = pNumOfMonth;
                _ws.Cells["B1"].Value = DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss");
                int _startRow = 3;

                if (AgentFollowByIsCommData.Count > 0) {
                    int _rowNum = _startRow;
                    string _rowNumStr = _rowNum.ToString();
                    foreach (var _i in AgentFollowByIsCommData) {
                        _ws.Cells["A" + _rowNumStr].Value = _i.wTeamName;
                        _ws.Cells["B" + _rowNumStr].Value = _i.wAgentCode_Display;
                        _ws.Cells["C" + _rowNumStr].Value = _i.wAgentName;
                        _ws.Cells["D" + _rowNumStr].Value = _i.wUsrName;
                        _ws.Cells["E" + _rowNumStr].Value = Share.Global.OptionLst.ActiveStatusLst.Options.Where(x => x.Key == _i.wStatus.ToString()).Select(x => x.Title).FirstOrDefault() ?? "";
                        _ws.Cells["F" + _rowNumStr].Value = _i.wIsComm;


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
