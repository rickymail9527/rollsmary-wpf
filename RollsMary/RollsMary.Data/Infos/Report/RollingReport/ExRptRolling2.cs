using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Data;
using System.Linq;

namespace RollsMary.Data.Infos.Report.Rolling {

    /// <summary>
    /// 29. 轉碼細報表  (rpt link)
    /// not in use
    /// Export29AtRptRolling2
    /// </summary>
    public class ExRptRolling2 : BaseExcelReport, IExcelReport {

        public ExRptRolling2(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
            string pShowTour = "";
            string pChipType = "";
            string pAgentCodeIn_CompRelate = "";
            string pIncludeProgramRolling = "";
            string pWithHiddenPlay = "N";//OP#44927,保密玩

            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIns = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pCompanies"] is string) pSelectedCompany = __valCollect["pCompanies"].ToString();
            if (__valCollect["pFDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pFDate"].ToString());
            if (__valCollect["pTDate"] is string) pTDate = Utils.StringToDateTime(__valCollect["pTDate"].ToString());
            if (__valCollect["pYearMth"] is string) pYearMth = __valCollect["pYearMth"].ToString();
            if (__valCollect["pAmt"] is string) decimal.TryParse(__valCollect["pAmt"].ToString(), out pAmt);
            if (__valCollect["pIncludeOthLineGrp"] is string) pIncludeOthLineGrp = __valCollect["pIncludeOthLineGrp"].ToString();
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            if (__valCollect["pShowTour"] is string) pShowTour = __valCollect["pShowTour"].ToString();
            if (__valCollect["pChipType"] is string) pChipType = __valCollect["pChipType"].ToString();

            string _groupByCardCode = "N";
            if (__valCollect["pGroupByCardCode"] is string) _groupByCardCode = __valCollect["pGroupByCardCode"].ToString();
            if (__valCollect["pIncludeInactiveAccount"] is string) pIncludeInactiveAccount = __valCollect["pIncludeInactiveAccount"].ToString();
            if (__valCollect["pIncludeProgramRolling"] is string) pIncludeProgramRolling = __valCollect["pIncludeProgramRolling"].ToString();
            if (__valCollect["pWithHiddenPlay"] is string) pWithHiddenPlay = __valCollect["pWithHiddenPlay"].ToString();

            //
            /// <summary>
            /// 未實現
            /// </summary>
            //int[] _compNoAry3 = StringArrayToIntArray(pSelectedCompany.Split(','));         //check

            ReportInfo _info = new ReportInfo();
            try {
                string _companiesStr = _info.GetRptFnCompaniesStr(String.Empty, String.Empty, pCompNo, StatusType.ALL);
                if (_companiesStr != null) {
                    pCompaniesStr = _companiesStr;
                }
                //if (_info.GetMCompany().Where(q => _compNoAry3.Contains(q.wCompNo)).Any()) {
                //    pCompaniesStr = string.Join(",", _info.GetMCompany().Where(q => _compNoAry3.Contains(q.wCompNo)).Select(q => q.wCName).ToArray<string>());
                //}
            } catch (Exception) {
            }

            List<GetRptRollRatioEnqResult> _dataLst = new List<GetRptRollRatioEnqResult>();
            if (pFDate <= new DateTime(1900, 1, 1) && pTDate <= new DateTime(1900, 1, 1)) {
                _dataLst = _info.GetRptRollRatioEnq(pAgentCodeIns, pSelectedCompany, pCageCodeIn, null, null, pYearMth, pIncludeOthLineGrp, pLineGrp, _groupByCardCode, pShowTour, pChipType, pChipCode, pCurrCode, pPlayType, pCustType, pAmt, pAgentCodeIn_CompRelate, pIncludeInactiveAccount, pIncludeProgramRolling, pWithHiddenPlay).ToList();
            } else {
                _dataLst = _info.GetRptRollRatioEnq(pAgentCodeIns, pSelectedCompany, pCageCodeIn, pFDate, pTDate, pYearMth, pIncludeOthLineGrp, pLineGrp, _groupByCardCode, pShowTour, pChipType, pChipCode, pCurrCode, pPlayType, pCustType, pAmt, pAgentCodeIn_CompRelate, pIncludeInactiveAccount, pIncludeProgramRolling, pWithHiddenPlay).ToList();
            }
            string _Path = __currDirectory + "ExcelTemplate\\AtRptRolling2Temp.xlsx"; // Server.MapPath("~/ExcelTemplate/AtRptRolling2Temp.xlsx");
            try {
                __excel.LoadXlsx(_Path, XlsxOptions.None);
                ExcelWorksheet _sheet = __excel.Worksheets[0];
                // _sheet.Cells["B2"].Value = pLineGrp;
                //存碼細數表
                _sheet.Cells["B3"].Value = __compGroupName + Lang.typeCHIPSTORE2RPT_Report;
                _sheet.Cells["B3"].Value = pTDate;
                _sheet.Cells["B4"].Value = pCompaniesStr;
                _sheet.Cells["G2"].Value = __localDateTimeNow.ToString(ConstantString.STR_DATETIME);
                _sheet.Cells["G3"].Value = __compMainName;

                string pShowTourDesc = "";
                switch (pShowTour) {
                    case "":
                        pShowTourDesc = Lang.global_txtAll;
                        break;

                    case "N":
                        pShowTourDesc = Lang.txtNotAbroad;
                        break;

                    case "T":
                        pShowTourDesc = Lang.txtAbroad;
                        break;
                }

                //2019-07-19 SCM時不顯示類別
                if (__IsTelB) {
                    _sheet.Cells["A2"].Value = "";
                    _sheet.Cells["B2"].Value = "";
                } else {
                    _sheet.Cells["B2"].Value = pShowTourDesc;
                }


                int _startRow = 6;

                if (_dataLst.Count() > 0) {
                    CellStyle timeFormat = new CellStyle();
                    timeFormat.NumberFormat = ConstantString.STR_DATE;

                    int _startColumn = 0;

                    int _endRow = _startRow;
                    List<string> __AgentCodeList = _dataLst.OrderBy(x => x.wAgentCode).Select(x => x.wAgentCode).Distinct().ToList();
                    foreach (var agentCode in __AgentCodeList) {
                        _sheet.Cells[_startRow, _startColumn].Value = agentCode;
                        int _initRow = _startRow;
                        DataTable dt = new DataTable();
                        dt.Columns.Add("dateRatio", typeof(string));
                        dt.Columns.Add(DbLang.wCashAmt, typeof(decimal));
                        dt.Columns.Add("Lang.wCapitalAmt", typeof(decimal));
                        dt.Columns.Add(DbLang.wIOUAmt, typeof(decimal));
                        dt.Columns.Add("Lang.wCIOUAmt", typeof(decimal));
                        List<DateTime> _grpDate = _dataLst.Where(x => x.wAgentCode == agentCode).OrderBy(x => x.wDate).Select(x => x.wDate.Value).Distinct().ToList();
                        List<int> _subSumRowList = new List<int>();
                        foreach (var date in _grpDate) {
                            foreach (var item in _dataLst.Where(x => x.wAgentCode == agentCode && x.wDate == date)) {
                                if (dt.Rows.Count == 0) {
                                    CellRange cr = _sheet.Rows[_startRow].Cells;
                                    cr["B"].Value = item.wCName;
                                    cr["B"].Style.WrapText = true;
                                    cr["C"].Value = item.wDate;
                                    cr["D"].Value = DbLang.wCashAmt;
                                    cr["E"].Value = "Lang.wCapitalAmt";
                                    cr["F"].Value = DbLang.wIOUAmt;
                                    cr["G"].Value = "Lang.wCIOUAmt";
                                    cr["D"].Style.HorizontalAlignment =
                                     cr["E"].Style.HorizontalAlignment =
                                          cr["F"].Style.HorizontalAlignment =
                                              cr["G"].Style.HorizontalAlignment = HorizontalAlignmentStyle.Left;
                                }
                                dt.Rows.Add(item.wDateRatio.Value.ToString("HH:mm"), item.wCashRollC, item.wCashRollS, item.wIOURoll, item.wCIOURoll);
                            }
                            _sheet.InsertDataTable(dt, _startRow + 1, 2, false);
                            _endRow = _startRow + dt.Rows.Count + 1;
                            CellRange crr = _sheet.Rows[_endRow].Cells;
                            crr["C"].Value = Lang.txtOneDayTotal;
                            crr["C"].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                            crr["D"].Formula = String.Format("=SUM(D{0}:D{1})", _startRow + 2, _endRow);
                            crr["E"].Formula = String.Format("=SUM(E{0}:E{1})", _startRow + 2, _endRow);
                            crr["F"].Formula = String.Format("=SUM(F{0}:F{1})", _startRow + 2, _endRow);
                            crr["G"].Formula = String.Format("=SUM(G{0}:G{1})", _startRow + 2, _endRow);
                            //_sheet.Cells.GetSubrangeAbsolute(_startRow + 1, _startColumn + 1, _endRow - 1, _startColumn + 1).Style = timeFormat;

                            _subSumRowList.Add(_endRow);
                            _startRow = _endRow + 1;
                            dt.Clear();
                        }

                        CellRange crt = _sheet.Rows[_startRow].Cells;
                        crt["C"].Value = Lang.txtAgentTotal;
                        crt["C"].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                        for (int i = 68; i <= 71; i++) // D ~ G
                       {
                            crt[((char)i).ToString()].Formula = String.Format("=SUM({0})", String.Join(",", _subSumRowList.Select(x => String.Format("{0}{1}", ((char)i).ToString(), x + 1)).ToArray()));
                        }

                        _sheet.Cells.GetSubrangeAbsolute(_initRow, 0, _startRow, 0).Merged = true;
                        _sheet.Cells.GetSubrangeAbsolute(_initRow, 0, _startRow, 0).Style.VerticalAlignment = VerticalAlignmentStyle.Top;
                        _sheet.Cells.GetSubrangeAbsolute(_initRow, 1, _startRow, 1).Merged = true;
                        _sheet.Cells.GetSubrangeAbsolute(_initRow, 1, _startRow, 1).Style.VerticalAlignment = VerticalAlignmentStyle.Top;

                        _startRow += 1;
                    }
                } else {
                    _sheet.Cells["A" + _startRow.ToString()].Value = Lang.txtMsgNoRecord;
                }
                return ExportExcelStream(__excel);
            } catch (Exception ex) {
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }

            return __streamArr;
        }
    }
}
