using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Drawing;
using System.Globalization;
using System.Linq;

namespace RollsMary.Data.Infos.Report {

    /// <summary>
    ///  業績報表 (rpt link)
    ///  
    /// </summary>
    public class ExRptBusinessRolling : BaseExcelReport, IExcelReport {

        public ExRptBusinessRolling(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
            //List<GetRptBusinessRollingHeaderResult> _headerList = new List<GetRptBusinessRollingHeaderResult>();
            List<GetRptBusinessRollingSumResult> _sumList = new List<GetRptBusinessRollingSumResult>();
            int pVIP = 0;
            int pGolden = 0;
            int pNormal = 0;
            int pHolder = 0;

            int pRollingOperate = 0;
            int pRollingForeign = 0;

            int pMthAddition = 0;
            string pMarketLevelType = "";
            string pRtnCur = "";
            string pAgentID = "";
            string pAccountType = "";
            string pWithHiddenPlay = "N";//OP#44929,保密玩

            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pLocationGrp"] is string) pLocationGrp = __valCollect["pLocationGrp"].ToString();
            if (__valCollect["pCurrCode"] is string) pCurrCode = __valCollect["pCurrCode"].ToString();
            if (__valCollect["pCompanies"] is string) pCompanies = __valCollect["pCompanies"].ToString();
            if (__valCollect["pCages"] is string) pCages = __valCollect["pCages"].ToString();
            if (__valCollect["pMthAddition"] is string) if (!Int32.TryParse(__valCollect["pMthAddition"].ToString(), out pMthAddition)) pMthAddition = 0;
            if (__valCollect["pYearMth"] is string) pYearMth = __valCollect["pYearMth"].ToString();

            if (__valCollect["pVIP"] is string) if (__valCollect["pVIP"].ToString().Equals(ConstantString.CHECKBOXVALUE_Y)) pVIP = 1;
            if (__valCollect["pGolden"] is string) if (__valCollect["pGolden"].ToString().Equals(ConstantString.CHECKBOXVALUE_Y)) pGolden = 1;
            if (__valCollect["pNormal"] is string) if (__valCollect["pNormal"].ToString().Equals(ConstantString.CHECKBOXVALUE_Y)) pNormal = 1;
            if (__valCollect["pHolder"] is string) if (__valCollect["pHolder"].ToString().Equals(ConstantString.CHECKBOXVALUE_Y)) pHolder = 1;

            //if (__valCollect["pRollingAPlay"] is string) if (__valCollect["pRollingAPlay"].ToString().Equals(ConstantString.CHECKBOXVALUE_Y)) pRollingAPlay = 1;
            //if (__valCollect["pRollingBPlay"] is string) if (__valCollect["pRollingBPlay"].ToString().Equals(ConstantString.CHECKBOXVALUE_Y)) pRollingBPlay = 1;
            if (__valCollect["pRollingOperate"] is string) if (__valCollect["pRollingOperate"].ToString().Equals(ConstantString.CHECKBOXVALUE_Y)) pRollingOperate = 1;
            if (__valCollect["pRollingForeign"] is string) if (__valCollect["pRollingForeign"].ToString().Equals(ConstantString.CHECKBOXVALUE_Y)) pRollingForeign = 1;

            if (__valCollect["pMarketLevelType"] is string) pMarketLevelType = __valCollect["pMarketLevelType"].ToString();
            if (__valCollect["pRtnCur"] is string) pRtnCur = __valCollect["pRtnCur"].ToString();

            ////
            if (__valCollect["pAgentID"] is string) pAgentID = __valCollect["pAgentID"].ToString();

            if (__valCollect["pAccountType"] is string) pAccountType = __valCollect["pAccountType"].ToString();
            if (__valCollect["pWithHiddenPlay"] is string) pWithHiddenPlay = __valCollect["pWithHiddenPlay"].ToString();

            var _accountTypeLst = pAccountType.Split(',').ToList();

            string _templatePath = __currDirectory + "ExcelTemplate\\RptBusinessRolling.xlsx";
            ReportInfo _info = new ReportInfo();

            //_headerList = _info.GetRptBusinessRollingHeader(pAgentCodeIn, pLocationGrp, pCurrCode, pCompanies,
            //                                                                                      pMthAddition, pYearMth, pVIP, pGolden, pNormal, pHolder,
            //                                                                                      pRollingOperate, pRollingForeign, pMarketLevelType).ToList();

            //if (_headerList.Count != 0) {
            _sumList = _info.GetRptBusinessRollingSum(pAgentCodeIn, pLocationGrp, pCurrCode, pCompanies, pCages,
                                                                                                pMthAddition, pYearMth, pVIP, pGolden, pNormal, pHolder,
                                                                                                pRollingOperate, pRollingForeign, pMarketLevelType, pRtnCur, pAccountType, pWithHiddenPlay).ToList();
            //}

            Dictionary<string, List<GetRptBusinessRollingSumResult>> _dict = new Dictionary<string, List<GetRptBusinessRollingSumResult>>();
            if (_sumList.Count() > 0) {
                string _curCode = "";
                foreach (GetRptBusinessRollingSumResult _rec in _sumList) {
                    _curCode = string.IsNullOrWhiteSpace(_rec.wCurrCode) ? "" : _rec.wCurrCode;
                    if (_dict.ContainsKey(_curCode)) {
                        _dict[_curCode].Add(_rec);
                    } else {
                        _dict.Add(_curCode, new List<GetRptBusinessRollingSumResult>() { _rec });
                    }
                }
            }

            try {
                string _companiesStr = _info.GetRptFnCompaniesStr(String.Empty, String.Empty, pCompanies, StatusType.ALL);
                if (_companiesStr != null) {
                    pCompaniesStr = _companiesStr;
                    // if (_info.GetMCompany().Where(q => q.wCompNo == pCompNo).Count() >= 0)
                    //pCompaniesStr = _info.GetMCompany().Where(q => q.wCompNo == q.wCompNo).First().wCName;
                }

                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _filterWS = __excel.Worksheets[0];
                ExcelWorksheet _tempWS = __excel.Worksheets[1];
                //業績報表

                int _tempStartRow = 5;
                DateTime _date;
                List<ShowTypeDataList> _showTypeList = new List<ShowTypeDataList> { new ShowTypeDataList { wShowType = "A", wShowTypeName = Lang.txtRollingAPlay, wColor = Color.FromArgb(255, 242, 219, 219)},
                                                                                    new ShowTypeDataList { wShowType = "B", wShowTypeName = Lang.txtRollingBPlay, wColor = Color.FromArgb(255, 229, 223, 236)}
                                                                                    };

                if (pRollingOperate == 1) { _showTypeList.Add(new ShowTypeDataList { wShowType = "Y", wShowTypeName = Lang.txtRollingOperate, wColor = Color.FromArgb(255, 218, 238, 243) }); }
                if (pRollingForeign == 1) { _showTypeList.Add(new ShowTypeDataList { wShowType = "F", wShowTypeName = Lang.txtRollingForeign, wColor = Color.FromArgb(255, 253, 233, 217) }); }

                List<RecTypeDataList> _recTypeList = new List<RecTypeDataList> { new RecTypeDataList { wRecType = "I", wRecTypeName =  Lang.txtRollingOwn},
                                                                                 new RecTypeDataList { wRecType = "D", wRecTypeName =  Lang.txtRollingOwnWithDownLine} };

                List<string> _yearMthList = new List<string>();
                int _yearMthCount = 0;
                while (_yearMthCount <= pMthAddition) {
                    DateTime.TryParseExact(pYearMth + "01", "yyyyMMdd", CultureInfo.InvariantCulture, DateTimeStyles.None, out _date);
                    string _yearMth = _date.AddMonths(_yearMthCount * -1).ToString(ConstantString.STR_DATE_YEARMTH);

                    _yearMthList.Add(_yearMth);
                    _yearMthCount++;
                }

                string _showTypeStr = "";
                string _accountTypeStr = "";
                foreach (var _showType in _showTypeList) {
                    _showTypeStr = _showTypeStr + ((string.IsNullOrEmpty(_showTypeStr)) ? _showType.wShowTypeName : "," + _showType.wShowTypeName);
                }
                if (__valCollect["pVIP"] is string) if (__valCollect["pVIP"].ToString().Equals(ConstantString.CHECKBOXVALUE_Y)) pVIP = 1;
                if (__valCollect["pGolden"] is string) if (__valCollect["pGolden"].ToString().Equals(ConstantString.CHECKBOXVALUE_Y)) pGolden = 1;
                if (__valCollect["pNormal"] is string) if (__valCollect["pNormal"].ToString().Equals(ConstantString.CHECKBOXVALUE_Y)) pNormal = 1;
                if (__valCollect["pHolder"] is string) if (__valCollect["pHolder"].ToString().Equals(ConstantString.CHECKBOXVALUE_Y)) pHolder = 1;

                _accountTypeStr = ((pVIP == 1) ? Lang.txtAgentAccountType4 + "," : "") +
                                  ((pGolden == 1) ? Lang.txtGoldenAcc + "," : "") +
                                  ((pNormal == 1) ? Lang.txtNormalAcc + "," : "") +
                                  ((pHolder == 1) ? Lang.global_txtAgentTypeShare + "," : "");

                foreach (var _code in _accountTypeLst) {
                    _accountTypeStr += (_accountTypeStr == "" ? "" : ",") + Share.Global.OptionLst.AgentAccountTypeLst.Options_All.Where(m => m.Key == _code).Select(s => s.Title).FirstOrDefault();
                }

                _filterWS.Cells["A1"].Value = __compGroupName + Lang.typeRBUSINESSRPT_Report;
                _filterWS.Cells["B2"].Value = _info.GetRptFnLocationGrpCName(pLocationGrp);
                _filterWS.Cells["B3"].Value = pCompaniesStr;
                _filterWS.Cells["B4"].Value = pYearMth;
                _filterWS.Cells["B5"].Value = pYearMth + " " + Lang.global_txtTo + " " + _yearMthList.LastOrDefault() ?? "";
                _filterWS.Cells["B6"].Value = _showTypeStr;
                _filterWS.Cells["B7"].Value = pAgentID;
                _filterWS.Cells["B8"].Value = _accountTypeStr;
                _filterWS.Cells["B9"].Value = pRtnCur;
                _filterWS.Cells["B10"].Value = DateTime.UtcNow.ToString(ConstantString.STR_DATETIME);

                //
                CellStyle _tmpStyle = new CellStyle();
                _tmpStyle.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                _tmpStyle.VerticalAlignment = VerticalAlignmentStyle.Center;
                _tmpStyle.WrapText = true;

                CellRange _mergedRange = _tempWS.Cells.GetSubrangeAbsolute(0, 0, 0, 5);
                _mergedRange.Merged = true;
                _mergedRange.Value = Lang.global_txtAgentIdentity;
                _mergedRange.Style = _tmpStyle;

                int _headerStartColumn = 7;
                int _headerEndColumn = _headerStartColumn + ((_yearMthCount == 1) ? _yearMthCount : (_yearMthCount * 2) - 1);
                int _RecTypeStartColumn = 7;
                int _RecTypeEndColumn = _RecTypeStartColumn + (_yearMthCount - 1);
                int _yearMthStartColumn = 7;

                foreach (var item in _showTypeList) {
                    // Add first row template
                    CellStyle _rollingStyle = new CellStyle();
                    _rollingStyle.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                    _rollingStyle.VerticalAlignment = VerticalAlignmentStyle.Center;
                    _rollingStyle.FillPattern.SetSolid(item.wColor);

                    CellRange _mergedRangeRolling = _tempWS.Cells.GetSubrangeAbsolute(0, _headerStartColumn, 0, _headerEndColumn);
                    _mergedRangeRolling.Merged = true;
                    _mergedRangeRolling.Value = item.wShowTypeName;
                    _mergedRangeRolling.Style = _rollingStyle;

                    // Add second row template
                    foreach (var recTypeItem in _recTypeList) {
                        CellStyle _recTypeStyle = new CellStyle();
                        _recTypeStyle.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                        _recTypeStyle.VerticalAlignment = VerticalAlignmentStyle.Center;

                        if (_yearMthCount == 1) {
                            _tempWS.Cells[1, _RecTypeStartColumn].Value = recTypeItem.wRecTypeName;
                            _tempWS.Cells[1, _RecTypeStartColumn].Style = _recTypeStyle;

                            _RecTypeStartColumn++;

                        } else {
                            CellRange _mergedRangeRecType = _tempWS.Cells.GetSubrangeAbsolute(1, _RecTypeStartColumn, 1, _RecTypeEndColumn);
                            _mergedRangeRecType.Merged = true;
                            _mergedRangeRecType.Value = recTypeItem.wRecTypeName;
                            _mergedRangeRecType.Style = _recTypeStyle;

                            _RecTypeStartColumn = _RecTypeEndColumn + 1;
                            _RecTypeEndColumn = _RecTypeStartColumn + _yearMthCount - 1;
                        }

                        // Add Year month row template
                        foreach (var yearMthItem in _yearMthList) {
                            _tempWS.Cells[2, _yearMthStartColumn].Value = yearMthItem;
                            _tempWS.Cells[2, _yearMthStartColumn].Style = _recTypeStyle;

                            _yearMthStartColumn++;
                        }
                    }

                    _headerStartColumn = _headerEndColumn + 1;
                    _headerEndColumn = _headerStartColumn + ((_yearMthCount == 1) ? _yearMthCount : (_yearMthCount * 2) - 1);


                }
                _headerStartColumn = _headerStartColumn + 1;
                //CellStyle _ratioStyle = new CellStyle();
                //_ratioStyle.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                //_ratioStyle.VerticalAlignment = VerticalAlignmentStyle.Center;

                //CellRange _countRatioRangeRecType = _tempWS.Cells.GetSubrangeAbsolute(2, _headerStartColumn - 1, 2, _headerStartColumn - 1);
                //_countRatioRangeRecType.Merged = true;
                //_countRatioRangeRecType.Value = Lang.wCountRatio;
                //_countRatioRangeRecType.Style = _ratioStyle;

                //CellRange _capitalRatioRangeRecType = _tempWS.Cells.GetSubrangeAbsolute(2, _headerStartColumn, 2, _headerStartColumn);
                //_capitalRatioRangeRecType.Merged = true;
                //_capitalRatioRangeRecType.Value = Lang.wCapitalRatio;
                //_capitalRatioRangeRecType.Style = _ratioStyle;

                List<RollingTypeData> _rollingTypeDataList = new List<RollingTypeData>();


                foreach (var showType in _showTypeList) {
                    foreach (var recType in _recTypeList) {
                        int _seq = 1;

                        foreach (var yearMth in _yearMthList) {
                            RollingTypeData _rollingTypeData = new RollingTypeData();

                            _rollingTypeData.wYearMth = yearMth;
                            _rollingTypeData.wRecType = recType.wRecType;
                            _rollingTypeData.wShowType = showType.wShowType;
                            _rollingTypeData.wSeq = _seq;

                            _rollingTypeDataList.Add(_rollingTypeData);
                            _seq++;
                        }
                    }
                }

                foreach (KeyValuePair<string, List<GetRptBusinessRollingSumResult>> _itemLst in _dict) {
                    ExcelWorksheet _ws = __excel.Worksheets.AddCopy(string.IsNullOrWhiteSpace(_itemLst.Key) ? "NIL" : _itemLst.Key, _tempWS);

                    int _startRow = 3;
                    string _agentCodeIn = "";
                    string _rowNumStr = "";

                    List<GetRptBusinessRollingSumResult> _tempRunningList = _sumList.Where(w => w.wCurrCode == _itemLst.Key).OrderBy(o => o.wAgentCode).ToList();
                    foreach (var item in _tempRunningList) {
                        int _startColumn = 7;

                        if (_agentCodeIn != item.wAgentCodeIn) {
                            _startRow++;
                            _rowNumStr = _startRow.ToString();
                            _agentCodeIn = item.wAgentCodeIn;

                            _ws.Cells["A" + _rowNumStr].Value = item.wAgentCode;
                            _ws.Cells["B" + _rowNumStr].Value = item.wAgentCode_Old;
                            _ws.Cells["C" + _rowNumStr].Value = item.wCName;
                            _ws.Cells["D" + _rowNumStr].Value = item.wAgentLevel;
                            _ws.Cells["E" + _rowNumStr].Value = item.wUpLvlAgentCode_Old;
                            _ws.Cells["F" + _rowNumStr].Value = item.wAccountTypeStr;
                            _ws.Cells["G" + _rowNumStr].Value = item.wAgentType.Equals("AGENT") ? Lang.wAgent : Lang.txtPlayer;

                        }
                        List<GetRptBusinessRollingSumResult> _tempRunningAgentList = _tempRunningList.Where(w => w.wAgentCodeIn == item.wAgentCodeIn).ToList();

                        foreach (RollingTypeData _typeData in _rollingTypeDataList) {
                            //GetRptBusinessRollingSumResult _data = _tempRunningAgentList.Where(w => w.wAgentCodeIn == item.wAgentCodeIn
                            //                                                                  && w.wCurrCode == item.wCurrCode
                            //                                                                  && w.wYearMth == _typeData.wYearMth
                            //                                                                  && w.wRecType == _typeData.wRecType
                            //                                                                  && w.wShowType == _typeData.wShowType).FirstOrDefault();

                            //_ws.Cells[_startRow - 1, _startColumn].Value = (_data == null) ? 0 : (pRtnCur == "Y") ? (GetThousand(_data.wRollingAmtHKD ?? 0)) : (GetThousand(_data.wRollingAmt ?? 0));

                            string _columnName = string.Format("{0}_Show{1}_Rec{2}_{3}", (pRtnCur == "Y") ? "wRollingAmtHKD" : "wRollingAmt", _typeData.wShowType, _typeData.wRecType, _typeData.wSeq);
                            _ws.Cells[_startRow - 1, _startColumn].Value = GetThousand((decimal)(item.GetType().GetProperty(_columnName).GetValue(item, null) ?? 0));
                            _startColumn++;
                        }
                    }

                }

                if (_sumList.Count == 0) {
                    _tempWS.Cells["A" + _tempStartRow.ToString()].Value = Lang.txtMsgNoRecord;
                } else {
                    __excel.Worksheets[1].Delete();
                }

                return ExportExcelStream(__excel);
            } catch (Exception ex) {
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }

            return __streamArr;
        }

        public class ShowTypeDataList {
            public string wShowType;
            public string wShowTypeName;
            public Color wColor;
        }

        public class RecTypeDataList {
            public string wRecType;
            public string wRecTypeName;
        }

        public class RollingTypeData {
            public string wYearMth;
            public string wRecType;
            public string wShowType;
            public int wSeq;
        }
    }
}
