using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Data.DataContext.StaticSysContext;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Linq;

namespace RollsMary.Data.Infos.Report.OtherReport {
    class ExRptAccQueFormDataSum : BaseExcelReport, IExcelReport {
        private string _agentCodeIn = string.Empty;

        public ExRptAccQueFormDataSum(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {

            int? pVersion = null;
            string pQ1Ans = "";
            string pQ2Ans = "";
            string pQ3Ans = "";
            string pQ4Ans = "";
            string pQ5Ans = "";

            if (__valCollect["pFDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pFDate"].ToString());
            if (__valCollect["pTDate"] is string) pTDate = Utils.StringToDateTime(__valCollect["pTDate"].ToString());
            if (__valCollect["pCompanies"] is string) pCompanies = __valCollect["pCompanies"].ToString();
            if (__valCollect["pVersion"] is string && __valCollect["pVersion"].ToString() != "") pVersion = Convert.ToInt16(__valCollect["pVersion"].ToString());
            if (__valCollect["pQ1Ans"] is string) pQ1Ans = __valCollect["pQ1Ans"].ToString();
            if (__valCollect["pQ2Ans"] is string) pQ2Ans = __valCollect["pQ2Ans"].ToString();
            if (__valCollect["pQ3Ans"] is string) pQ3Ans = __valCollect["pQ3Ans"].ToString();
            if (__valCollect["pQ4Ans"] is string) pQ4Ans = __valCollect["pQ4Ans"].ToString();
            if (__valCollect["pQ5Ans"] is string) pQ5Ans = __valCollect["pQ5Ans"].ToString();

            if (pFDate == null)
                pFDate = pTDate.Value.AddMonths(-1).AddDays(-1).AddSeconds(1);

            try {
                ReportInfo _info = new ReportInfo();

                string _companiesStr = _info.GetRptFnCompaniesStr(String.Empty, String.Empty, pCompanies, StatusType.ALL);

                GetRptAccQueFormDataSumResult _AccQueFormSum = _info.GetRptAccQueFormDataSum(pFDate, pTDate, pVersion, pCompanies, pQ1Ans, pQ2Ans, pQ3Ans, pQ4Ans, pQ5Ans).FirstOrDefault();

                string _templatePath = __currDirectory + "ExcelTemplate\\RptAccQueFormDataSum.xlsx"; //  Server.MapPath("~/ExcelTemplate/RptAccQueFormDataSum.xlsx");
                __excel = ExcelFile.Load(_templatePath);

                ExcelWorksheet _ws = __excel.Worksheets[0];
                //戶口資料表
                _ws.Cells["A1"].Value = Lang.typeRACCQUEFORMSUM_Report;
                _ws.Cells["B2"].Value = _companiesStr;
                _ws.Cells["B3"].Value = pFDate.Value.ToString(ConstantString.STR_DATE);
                _ws.Cells["E3"].Value = pTDate.Value.ToString(ConstantString.STR_DATE);

                int _startRow = 5;

                if (_AccQueFormSum != null) {
                    int _rowNum = _startRow;
                    string _rowNumStr = _rowNum.ToString();

                    switch (pVersion) {
                        case 1:
                            _rowNum = AddQASum(_ws, 1, "QUEST_V1_Q1", "ACCT_RECOMTYPE", _rowNum, pQ1Ans, _AccQueFormSum);
                            _rowNum = AddQASum(_ws, 2, "QUEST_V1_Q2", "ACCT_SATIS", _rowNum, pQ2Ans, _AccQueFormSum);
                            _rowNum = AddQASum(_ws, 3, "QUEST_V1_Q3", "ACCT_SATIS", _rowNum, pQ3Ans, _AccQueFormSum);
                            _rowNum = AddQASum(_ws, 4, "QUEST_V1_Q4", "ACCT_EXP", _rowNum, pQ4Ans, _AccQueFormSum);
                            _rowNum = AddQASum(_ws, 5, "QUEST_V1_Q5", "ACCT_SATIS", _rowNum, pQ5Ans, _AccQueFormSum);
                            break;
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

        private int AddQASum(ExcelWorksheet _ws, int pQuestionNo, string pQuestionTitle, string pAnswerType, int pCurrRowNo, string pAnswerFilter, GetRptAccQueFormDataSumResult pAnswer) {

            string _currRowStr = pCurrRowNo.ToString();

            ReportInfo _info = new ReportInfo();

            List<GetRptLookUpResult> QueAnsList = _info.GetRptLookUpList(string.Empty, pAnswerType, string.Empty, "").ToList();

            //Q1 Summary
            _ws.Cells["A" + _currRowStr].Value = string.Format("Q{0}", pQuestionNo);
            _ws.Cells["B" + _currRowStr].Value = _info.GetRptLookUpList(string.Empty, pQuestionTitle, string.Empty, "").ToList();
            pCurrRowNo++;
            _currRowStr = pCurrRowNo.ToString();

            foreach (GetRptLookUpResult _ans in QueAnsList) {
                if (pAnswerFilter.Contains(_ans.wCode) || string.IsNullOrEmpty(pAnswerFilter)) {
                    _ws.Cells["A" + _currRowStr].Value = _ans.wTitle;
                    switch (_ans.wCode) {
                        case "FRIEND":
                            _ws.Cells["B" + _currRowStr].Value = pAnswer.wQ1_Friend;
                            break;
                        case "DVERTISEMENT":
                            _ws.Cells["B" + _currRowStr].Value = pAnswer.wQ1_Dvertisement;
                            break;
                        case "TRAVELGUIDE":
                            _ws.Cells["B" + _currRowStr].Value = pAnswer.wQ1_TravelGuideline;
                            break;
                        case "OTHER":
                            _ws.Cells["B" + _currRowStr].Value = pAnswer.wQ1_Other;
                            break;

                    }

                    pCurrRowNo++;
                    _currRowStr = pCurrRowNo.ToString();
                }
            }

            return pCurrRowNo;
        }
    }
}
