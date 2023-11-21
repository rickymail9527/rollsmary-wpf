using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Data.DataContext.StaticSysContext;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Drawing;
using System.Linq;

namespace RollsMary.Data.Infos.Report.OtherReport {
    class ExRptAccQueFormDataSum : BaseExcelReport, IExcelReport {
        private string _agentCodeIn = string.Empty;

        private CellStyle _selectedStyle = new CellStyle();

        private CellStyle _non_selectedStyle = new CellStyle();

        private CellStyle _answerStyle = new CellStyle();

        public ExRptAccQueFormDataSum(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
            _non_selectedStyle.WrapText = false;
            _non_selectedStyle.Font = new ExcelFont {
                Name = "新細明體",
                Size = 220,
            };

            _selectedStyle.WrapText = false;
            _selectedStyle.FillPattern.SetPattern(FillPatternStyle.Solid, Color.Yellow, Color.Empty);
            _selectedStyle.Font = new ExcelFont {
                Name = "新細明體",
                Size = 220,
            };

            _answerStyle.HorizontalAlignment = HorizontalAlignmentStyle.Left;
            _answerStyle.Font = new ExcelFont {
                Name = "新細明體",
                Size = 220,
            };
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

                string _printCompStr = _info.GetRptFnCompaniesStr(String.Empty, String.Empty, __compMainNo, StatusType.ALL);

                string _templatePath = __currDirectory + "ExcelTemplate\\RptAccQueFormDataSum.xlsx"; //  Server.MapPath("~/ExcelTemplate/RptAccQueFormDataSum.xlsx");
                __excel = ExcelFile.Load(_templatePath);

                ExcelWorksheet _ws = __excel.Worksheets[0];
                //戶口資料表
                _ws.Cells["A1"].Value = Lang.typeRACCQUEFORMSUM_Report;
                _ws.Cells["B5"].Value = _companiesStr;
                _ws.Cells["B2"].Value = pVersion;
                _ws.Cells["B3"].Value = pFDate.Value.ToString(ConstantString.STR_DATE);
                _ws.Cells["D3"].Value = pTDate.Value.ToString(ConstantString.STR_DATE);
                _ws.Cells["B4"].Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);
                _ws.Cells["D4"].Value = _printCompStr;

                int _startRow = 7;
                List<GetRptAccQueFormDataSumResult> _AccQueFormSum = _info.GetRptAccQueFormDataSum(pFDate, pTDate, pVersion, pCompanies, pQ1Ans, pQ2Ans, pQ3Ans, pQ4Ans, pQ5Ans).ToList();

                if (_AccQueFormSum.Count > 0 && _AccQueFormSum != null) {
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
                        case 2:
                            _rowNum = AddQASum(_ws, 1, "QUEST_V2_Q1", "ACCT_RECOMTYPE", _rowNum, pQ1Ans, _AccQueFormSum);
                            _rowNum = AddQASum(_ws, 2, "QUEST_V2_Q2", "ACCT_SERVICE", _rowNum, pQ2Ans, _AccQueFormSum);
                            _rowNum = AddQASum(_ws, 3, "QUEST_V2_Q3", "ACCT_SATIS2", _rowNum, pQ3Ans, _AccQueFormSum);
                            _rowNum = AddQASum(_ws, 4, "QUEST_V2_Q4", "ACCT_IMPRESSION", _rowNum, pQ4Ans, _AccQueFormSum);
                            _rowNum = AddQASum(_ws, 5, "QUEST_V2_Q5", "ACCT_COMMENT", _rowNum, pQ5Ans, _AccQueFormSum);
                            break;
                    }

                    for (int i = 7; i < _rowNum; i++) {
                        _ws.Cells.GetSubrangeAbsolute(i - 1, 1, i - 1, 3).Merged = true;
                    }

                    _ws.Cells.GetSubrangeAbsolute(_rowNum - 1, 0, _rowNum - 1, 3).SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                } else {
                    _ws.Cells["A" + _startRow.ToString()].Value = Lang.txtMsgNoRecord;
                }

                return ExportExcelStream(__excel);
            } catch (Exception ex) {
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }
            return __streamArr;
        }

        private int AddQASum(ExcelWorksheet _ws, int pQuestionNo, string pQuestionTitle, string pAnswerType, int pCurrRowNo, string pAnswerFilter, List<GetRptAccQueFormDataSumResult> pAnswer) {

            string _currRowStr = pCurrRowNo.ToString();

            ReportInfo _info = new ReportInfo();

            List<GetRptLookUpResult> QueAnsList = _info.GetRptLookUpList(string.Empty, pAnswerType, string.Empty, "").ToList();
            List<String> QueAnsFilter = string.IsNullOrEmpty(pAnswerFilter) ? new List<string>() : pAnswerFilter.Split(',').ToList();
            List<GetRptAccQueFormDataSumResult> _ansCount = pAnswer.Where(a => a.wQuestionNo == pQuestionNo).ToList();

            //Q1 Summary
            if (pQuestionTitle.Contains("QUEST_V1")) {
                _ws.Cells["A" + _currRowStr].Value = string.Format("Q{0}", pQuestionNo);
                List<GetRptLookUpResult> _qNameList = _info.GetRptLookUpList(string.Empty, "ACCT_QUEST", string.Empty, "").ToList();
                _ws.Cells["B" + _currRowStr].Value = _qNameList.Where(m => m.wCode == pQuestionTitle).Single().wDescr;
                pCurrRowNo++;
                _currRowStr = pCurrRowNo.ToString();

                foreach (GetRptLookUpResult _ans in QueAnsList.OrderBy(qal => qal.wSeqNo)) {
                    _ws.Cells["A" + _currRowStr].Value = _ans.wTitle;
                    _ws.Cells["B" + _currRowStr].Value = _ansCount.Where(a => _ans.wCode == a.wAnswerType).FirstOrDefault().wCount;

                    //Highlight Selected Answer
                    _ws.Cells["A" + _currRowStr].Style = QueAnsFilter.Count() > 0 && QueAnsFilter.Where(f => f == _ans.wCode).Any() ? _selectedStyle : _non_selectedStyle;
                    _ws.Cells["B" + _currRowStr].Style = _answerStyle;

                    pCurrRowNo++;
                    _currRowStr = pCurrRowNo.ToString();
                }
            } else if (pQuestionTitle.Contains("QUEST_V2")) {
                _ws.Cells["A" + _currRowStr].Value = string.Format("Q{0}", pQuestionNo);
                List<GetRptLookUpResult> _qNameList = _info.GetRptLookUpList(string.Empty, "ACCT_QUEST", string.Empty, "").ToList();
                _ws.Cells["B" + _currRowStr].Value = _qNameList.Where(m => m.wCode == pQuestionTitle).Single().wDescr;
                pCurrRowNo++;
                _currRowStr = pCurrRowNo.ToString();

                foreach (GetRptLookUpResult _ans in QueAnsList.OrderBy(qal => qal.wSeqNo)) {
                    _ws.Cells["A" + _currRowStr].Value = _ans.wTitle;
                    _ws.Cells["B" + _currRowStr].Value = _ansCount.Where(a => _ans.wCode == a.wAnswerType).FirstOrDefault().wCount;

                    //Highlight Selected Answer
                    _ws.Cells["A" + _currRowStr].Style = QueAnsFilter.Count() > 0 && QueAnsFilter.Where(f => f == _ans.wCode).Any() ? _selectedStyle : _non_selectedStyle;
                    _ws.Cells["B" + _currRowStr].Style = _answerStyle;

                    pCurrRowNo++;
                    _currRowStr = pCurrRowNo.ToString();
                }
            }

            pCurrRowNo++;
            return pCurrRowNo;
        }
    }
}
