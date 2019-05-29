using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;

namespace RollsMary.Data.Infos.Report {
    class ExRptAgentRemarkHis : BaseExcelReport, IExcelReport {

        public ExRptAgentRemarkHis(NameValueCollection valCollect) {
            __valCollect = valCollect;
        }


        public byte[] ExportExcelReport() {
            int pImportance = 0;
            int pPageNum = 0;
            int pPageSize = 0;
            int pForCompNo = 0;
            string pCrtDept = string.Empty;
            string pCrtByCName = string.Empty;
            string pUpdByCName = string.Empty;
            string pForFunc = string.Empty;
            string pAgentStatus = string.Empty;
            string pKeyWords = string.Empty;
            string pSort = string.Empty;
            DateTime? pExpireDatetime = new DateTime(1900, 1, 1);
            DateTime? pFUpdDt = new DateTime(1900, 1, 1);
            DateTime? pTUpdDt = new DateTime(1900, 1, 1);

            pLineGrp = __valCollect["pLineGrp"].ToString();
            pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            pLocation = __valCollect["pLocation"].ToString();
            pForCompNo = !string.IsNullOrEmpty(__valCollect["pForCompNo"].ToString()) ? Convert.ToInt32(__valCollect["pForCompNo"].ToString()) : 0;
            pCrtDept = __valCollect["pCrtDept"].ToString();
            pCompNo = !string.IsNullOrEmpty(__valCollect["pCompNo"].ToString()) ? Convert.ToInt32(__valCollect["pCompNo"].ToString()) : 0;
            pImportance = !string.IsNullOrEmpty(__valCollect["pImportance"].ToString()) ? Convert.ToInt32(__valCollect["pImportance"].ToString()) : 0;
            pExpireDatetime = string.IsNullOrEmpty(__valCollect["pExpireDatetime"]) ? null : Utils.StringToDateTime(Convert.ToDateTime(__valCollect["pExpireDatetime"]).ToString(ConstantString.STR_DATE));
            pFUpdDt = string.IsNullOrEmpty(__valCollect["pFUpdDt"]) ? null : Utils.StringToDateTime(Convert.ToDateTime(__valCollect["pFUpdDt"]).ToString(ConstantString.STR_DATE));
            pTUpdDt = string.IsNullOrEmpty(__valCollect["pTUpdDt"]) ? null : Utils.StringToDateTime(Convert.ToDateTime(__valCollect["pTUpdDt"]).ToString(ConstantString.STR_DATETIME));
            pCrtByCName = __valCollect["pCrtByCName"].ToString();
            pUpdByCName = __valCollect["pUpdByCName"].ToString();
            pForFunc = __valCollect["pForFunc"].ToString();
            pStatus = __valCollect["pStatus"].ToString();
            pAgentStatus = __valCollect["pAgentStatus"].ToString();
            pKeyWords = __valCollect["pKeyWords"].ToString();
            pSort = __valCollect["pSort"].ToString();
            pPageNum = Convert.ToInt32(__valCollect["pPageNum"].ToString());
            pPageSize = Convert.ToInt32(__valCollect["pPageSize"].ToString());

            __reportName = Lang.typeAGENTREMARKHISLST_Core;
            string _templatePath = __currDirectory + "ExcelTemplate\\RptAgentRemarkHisLst.xlsx"; //  Server.MapPath("~/ExcelTemplate/RptWinLossReward.xlsx");


            try {
                ReportInfo _info = new ReportInfo();
                List<GetAgentRemarkHisResult> AgentRemarkHisLstData = _info.GetAgentRemarkHis(pLineGrp, pAgentCodeIn, pLocation, pForCompNo, pCrtDept, pCompNo, pImportance, pExpireDatetime, pFUpdDt, pTUpdDt, pCrtByCName, pUpdByCName, pForFunc, pStatus, pAgentStatus, pKeyWords, pSort, pPageNum, pPageSize);

                __excel = ExcelFile.Load(_templatePath);

                ExcelWorksheet _ws = __excel.Worksheets[0];

                _ws.Cells["B1"].Value = DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss");
                int _startRow = 3;

                if (AgentRemarkHisLstData.Count > 0) {
                    int _rowNum = _startRow;
                    string _rowNumStr = _rowNum.ToString();
                    foreach (var _i in AgentRemarkHisLstData) {
                        _ws.Cells["A" + _rowNumStr].Value = _i.wAgentCode;
                        _ws.Cells["B" + _rowNumStr].Value = _i.wLocationStr;
                        _ws.Cells["C" + _rowNumStr].Value = _i.wForCompCNameForDG;
                        _ws.Cells["D" + _rowNumStr].Value = _i.wImportance;
                        _ws.Cells["E" + _rowNumStr].Value = _i.wRemark;
                        _ws.Cells["F" + _rowNumStr].Value = _i.wExpireDatetime == null ? "" : ((DateTime)_i.wExpireDatetime).ToString("yyyy-MM-dd HH:mm");
                        _ws.Cells["G" + _rowNumStr].Value = _i.wCurDateTime == null ? "" : ((DateTime)_i.wCurDateTime).ToString("yyyy-MM-dd HH:mm");
                        _ws.Cells["H" + _rowNumStr].Value = _i.wCrtByCName;
                        _ws.Cells["I" + _rowNumStr].Value = _i.wUpdDt == null ? "" : ((DateTime)_i.wUpdDt).ToString("yyyy-MM-dd HH:mm");
                        _ws.Cells["J" + _rowNumStr].Value = _i.wUpdByCName;
                        _ws.Cells["K" + _rowNumStr].Value = _i.wFunctionStr;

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
