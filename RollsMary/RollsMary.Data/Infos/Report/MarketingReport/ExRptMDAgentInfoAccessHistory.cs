using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Linq;
using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;

namespace RollsMary.Data.Infos.Report {

    /// <summary>
    /// 客戶背景資料報告查詢報表(記錄查詢過的員工)
    /// MDAGENTINFOACCESSHISTORY
    /// </summary>
    public class ExRptMDAgentInfoEnquiryHistory : BaseExcelReport, IExcelReport {

        public ExRptMDAgentInfoEnquiryHistory(NameValueCollection valCollect) {
            __valCollect = valCollect;
        }

        public byte[] ExportExcelReport() {

            string pAgentCName = string.Empty;
            string pRefNo = string.Empty;


            if (__valCollect["pFDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pFDate"].ToString());
            if (__valCollect["pTDate"] is string) pTDate = Utils.StringToDateTime(__valCollect["pTDate"].ToString());
            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pAgentCNameSearch"] is string) pAgentCName = __valCollect["pAgentCNameSearch"].ToString();
            if (__valCollect["pRefNo"] is string) pRefNo = __valCollect["pRefNo"].ToString();

            string _templatePath = __currDirectory + "ExcelTemplate\\RptMDAgentInfoEnquiryHistory.xlsx"; //  Server.MapPath("~/ExcelTemplate/RptWinLossReward.xlsx");


            try {
                if (string.IsNullOrEmpty(pYearMth))
                    pYearMth = null;

                ReportInfo _info = new ReportInfo();


                string isMask = _info.GetSysTable_ByItemCode("MDREPORT_MASK_AGENTNAME").Select(a => a.wValue).FirstOrDefault();
                //string isMask = StaticSysInfo.mSysTable.Where(a => a.wItemCode == "MDREPORT_MASK_AGENTNAME").Select(a => a.wValue).FirstOrDefault();


                //  List<GetRptAgentFollowHistoryResult> AgentFollowHistoryData = _info.GetRptAgentFollowHistory("1000010180", "");
                List<GetRptMDAgentInfoEnquiryHistoryResult> AgentFollowHistoryData = _info.GetRptMDAgentInfoEnquiryHistory(pFDate, pTDate, pAgentCodeIn, pAgentCName, pRefNo);

                __excel = ExcelFile.Load(_templatePath);

                ExcelWorksheet _ws = __excel.Worksheets[0];
                ////戶口資料表

                _ws.Cells["B2"].Value = pFDate.GetValueOrDefault().ToString(ConstantString.STR_DATE);
                _ws.Cells["D2"].Value = pTDate.GetValueOrDefault().ToString(ConstantString.STR_DATE);
                _ws.Cells["L2"].Value = DateTime.Now.ToString(ConstantString.STR_DATE);

                int _startRow = 5;

                if (AgentFollowHistoryData.Count > 0) {
                    int _rowNum = _startRow;
                    string _rowNumStr = _rowNum.ToString();
                    foreach (var _i in AgentFollowHistoryData) {
                        _ws.Cells["A" + _rowNumStr].Value = _i.wRefNo;
                        _ws.Cells["C" + _rowNumStr].Value = isMask == "Y" ? "***" : _i.wCName;
                        _ws.Cells["D" + _rowNumStr].Value = _i.wAgentCode_Display;
                        //_ws.Cells["" + _rowNumStr].Value = _i.wIDNo;
                        //_ws.Cells["" + _rowNumStr].Value = _i.wBirthDate;
                        _ws.Cells["E" + _rowNumStr].Value = _i.wSex;
                        _ws.Cells["F" + _rowNumStr].Value = _i.wNationalityCName;

                        _ws.Cells["G" + _rowNumStr].Value = _i.wEnquiryUsrCName;
                        _ws.Cells["H" + _rowNumStr].Value = _i.wEnquiryUsrId;
                        _ws.Cells["I" + _rowNumStr].Value = _i.wEnquiryUsrTeamName;

                        _ws.Cells["J" + _rowNumStr].Value = _i.wDateTime;
                        _ws.Cells["K" + _rowNumStr].Value = _i.wFollowByCName;
                        _ws.Cells["L" + _rowNumStr].Value = _i.wFollowByTeamName;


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