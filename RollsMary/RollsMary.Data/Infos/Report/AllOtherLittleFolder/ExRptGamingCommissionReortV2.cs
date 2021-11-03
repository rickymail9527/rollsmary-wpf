using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Data.DataContext.StaticSysContext;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Linq;

namespace RollsMary.Data.Infos.Report {

    /// <summary>
    ///11及J12博彩合作人佣金月結報告V2
    /// </summary>
    public class ExRptGamingCommissionReortV2 : BaseExcelReport, IExcelReport {

        public ExRptGamingCommissionReortV2(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
            string pDatePeroid = "";
            string pOnlyGreaterThanMaxComm = "N";
            

            if (__valCollect["pYearMth"] is string) pDatePeroid = __valCollect["pYearMth"].ToString();
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            if (__valCollect["pCompNo"] is string) int.TryParse(__valCollect["pCompNo"].ToString(), out pCompNo);
            if (__valCollect["pYearMth"] is string) DateTime.TryParse(__valCollect["pYearMth"].ToString(), out pSettleDate);
            if (__valCollect["pIncludeInactiveAccount"] is string) pIncludeInactiveAccount = __valCollect["pIncludeInactiveAccount"].ToString();
            if (__valCollect["pOnlyGreaterThanMaxComm"] is string) pOnlyGreaterThanMaxComm = __valCollect["pOnlyGreaterThanMaxComm"].ToString();

            //*wcf start
            var rpt = new ReportInfo();
            if (pCompNo == 0)
                pCompaniesStr = Lang.typeCompAll;
            //else if (__wcf.GetMCompany().Where(q => q.wCompNo == pCompNo).Any())
            //    pCompaniesStr = string.Join(",", __wcf.GetMCompany().Where(q => q.wCompNo == pCompNo).Select(q => q.wCName).ToArray<string>());
            else {
                pCompaniesStr = rpt.GetRptFnCompaniesStr(String.Empty, String.Empty, pCompNo, StatusType.ALL);
            }

            try {
                List<GetRptLookUpResult> _Header = new List<GetRptLookUpResult>();
                //if (__wcf.GetMLookUp().Where(q => q.wType == "LineGrpJ11Name").Any())
                //    _Header = __wcf.GetMLookUp().Where(q => q.wType == "LineGrpJ11Name" && q.wUserLineGrp == pLineGrp).ToList();
                var lookup = rpt.GetRptLookUpList(pLineGrp, "LineGrpJ11Name", "", "");
                if (lookup != null) {
                    _Header = lookup;
                }
                String _HeaderName = _Header.FirstOrDefault().wDescr;
                List<GetRptJ11J12V2Result> _spqGetRptCommissionResult = rpt.GetRptJ11J12V2(pDatePeroid, pCompNo, pLineGrp, pIncludeInactiveAccount, pOnlyGreaterThanMaxComm);

                //var counts = _spqGetRptCommissionResult.GroupBy(x => x.wDnAgentCodeIn)
                //.Select(g => g.Count());
                //counts = counts.OrderByDescending;

                string _templatePath = __currDirectory + "ExcelTemplate\\RptGamingCommissionV2.xlsx";
                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _ws = __excel.Worksheets[0];
                int _headRowSource = 1;
                int _headRowTaget = 10;
                string _numberFormat = "#,##0.00;-#,##0.00";

                //int _headNum = 5;
                //int _HeadRowNum = 4;
                int _defRowNum = 9;
                int _defColNum = 1;
                int _RowNum = _defRowNum;
                int _ColNum = _defColNum;
                int _formatColNum = _defRowNum;
                GetRptJ11J12V2Result _preRowData = null;

                _ws.Name = pCompaniesStr + "-J12";
                _ws.Cells["F7"].Value = pCompaniesStr;
                _ws.Cells["C7"].Value = GetMonthName(pDatePeroid.Substring(4, 2)) + " " + pDatePeroid.Substring(0, 4);
                _ws.Cells["C5"].Value = _HeaderName;
                _ws.Cells["H7"].Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);
                _ws.Cells["J7"].Value = __compMainName;
                //_ws.Cells["G2"].Value = Lang.txtDisplay + "未歸還";
                ////+ "及" + ((pIOUType == "Y") ? Lang.txtDisplay : "不" + Lang.txtDisplay) + "歸還資料";
                //_ws.Cells["B3"].Value = pSettleDate.ToString("dd-MM-yyyy");
                //_ws.Cells["B4"].Value = (pAgentID == "") ? Lang.global_txtAll : (pAgentID + "(" +pAgentCName + ")");
                //_ws.Cells["E4"].Value = "層： " + pAgentSubLevelCName;
                //_ws.Cells["I4"].Value = "組別： " + pShowLineGrp;
                //_ws.Cells["J4"].Value = (pIncludeOthLineGrp == "Y") ? "(" + Lang.txtIncludePartner + ")" : "";

                if (_spqGetRptCommissionResult.Count() > 0) {
                    var counts = from a in _spqGetRptCommissionResult
                                     //where a.wDataType == "A"
                                 group a by new { a.wDnAgentCodeIn, a.wDataType, a.wBPlayRefNo } into g
                                 let Count = g.Count()
                                 orderby Count descending
                                 select new { UserId = g.Key, Counts = Count };
                    var countRecord = counts.FirstOrDefault();

                    //初始化列數
                    for (int i = 1; i <= Convert.ToInt32(countRecord.Counts) - 1; i++) {
                        _ws.Cells[8, _headRowTaget].Style = _ws.Cells[8, 1].Style;
                        _ws.Cells[8, _headRowTaget].Value = Lang.txtUpperAgent + i;
                        //_ws.Columns[_headRowTaget].Width = (int)(200);//AutoFit();
                        _headRowTaget++;
                        _ws.Cells[8, _headRowTaget].Style = _ws.Cells[8, 2].Style;
                        _ws.Cells[8, _headRowTaget].Value = Lang.txtUpperAgent + Lang.wName;
                        //_ws.Columns[_headRowTaget].Width = (int)(13);//AutoFit();
                        _headRowTaget++;
                        _ws.Cells[8, _headRowTaget].Style = _ws.Cells[8, 3].Style;
                        _ws.Cells[8, _headRowTaget].Value = _ws.Cells[8, 3].Value;
                        //_ws.Columns[_headRowTaget].Width = (int)(13);//AutoFit();
                        _headRowTaget++;
                        _ws.Cells[8, _headRowTaget].Style = _ws.Cells[8, 4].Style;
                        _ws.Cells[8, _headRowTaget].Value = _ws.Cells[8, 4].Value;
                        //_ws.Columns[_headRowTaget].Width = (int)(13);//AutoFit();
                        _headRowTaget++;
                        _ws.Cells[8, _headRowTaget].Style = _ws.Cells[8, 5].Style;
                        _ws.Cells[8, _headRowTaget].Value = _ws.Cells[8, 5].Value;
                        //_ws.Columns[_headRowTaget].Width = (int)(13);//AutoFit();
                        _headRowTaget++;
                        _ws.Cells[8, _headRowTaget].Style = _ws.Cells[8, 7].Style;
                        _ws.Cells[8, _headRowTaget].Value = _ws.Cells[8, 7].Value;
                        //_ws.Columns[_headRowTaget].Width = (int)(13);//AutoFit();
                        _headRowTaget++;
                        _ws.Cells[8, _headRowTaget].Style = _ws.Cells[8, 8].Style;
                        _ws.Cells[8, _headRowTaget].Value = _ws.Cells[8, 8].Value;
                        //_ws.Columns[_headRowTaget].Width = (int)(13);//AutoFit();
                        _headRowTaget++;
                        _ws.Cells[8, _headRowTaget].Style = _ws.Cells[8, 9].Style;
                        _ws.Cells[8, _headRowTaget].Value = _ws.Cells[8, 9].Value;
                        //_ws.Columns[_headRowTaget].Width = (int)(15);//AutoFit();
                        _headRowTaget++;
                    }
                    _ws.Cells[8, _headRowTaget].Style = _ws.Cells[8, 1].Style;
                    _ws.Cells[8, _headRowTaget].Value = _ws.Cells["L1"].Value;
                    _ws.Cells[5, _headRowTaget].Style = _ws.Cells["K6"].Style;
                    //_ws.Cells[5, _headRowTaget].Value = _ws.Cells["K6"].Value + pCompaniesStr;
                    _ws.Cells["L1"].Value = "";
                    //_ws.Cells["K6"].Value = "";

                    //填數據到EXCEL
                    var _isFirstRow = true;
                    foreach (var _i in _spqGetRptCommissionResult) {
                        if (_preRowData == null || _preRowData.wDnAgentCodeIn != _i.wDnAgentCodeIn || _preRowData.wDataType != _i.wDataType || 
                            ((_preRowData.wCommRate != _i.wCommRate && _i.wDataType != "B") || (_preRowData.wBPlayRefNo != _i.wBPlayRefNo && _i.wDataType == "B"))
                            )
                        {
                            //初始化下一行數據的style
                            _formatColNum = _defColNum;
                            if (!_isFirstRow) {
                                _RowNum++;
                            } else {
                                _isFirstRow = false;
                            }
                            for (int i = 1; i <= Convert.ToInt32(countRecord.Counts); i++) {
                                _ws.Cells[_RowNum, _formatColNum].Style = _ws.Cells[9, 1].Style;
                                _formatColNum++;
                                _ws.Cells[_RowNum, _formatColNum].Style = _ws.Cells[9, 2].Style;
                                _formatColNum++;
                                _ws.Cells[_RowNum, _formatColNum].Style = _ws.Cells[9, 3].Style;
                                _formatColNum++;
                                _ws.Cells[_RowNum, _formatColNum].Style = _ws.Cells[9, 4].Style;
                                _formatColNum++;
                                _ws.Cells[_RowNum, _formatColNum].Style = _ws.Cells[9, 5].Style;
                                _formatColNum++;
                                if (i == 1) {
                                    _ws.Cells[_RowNum, _formatColNum].Style = _ws.Cells[9, 6].Style;
                                    _formatColNum++;
                                }
                                _ws.Cells[_RowNum, _formatColNum].Style = _ws.Cells[9, 7].Style;
                                _formatColNum++;
                                _ws.Cells[_RowNum, _formatColNum].Style = _ws.Cells[9, 8].Style;
                                _formatColNum++;
                                _ws.Cells[_RowNum, _formatColNum].Style = _ws.Cells[9, 9].Style;
                                _formatColNum++;
                            }
                            _ws.Cells[_RowNum, _formatColNum].Style = _ws.Cells[9, 3].Style;
                            _ColNum = _defColNum;
                        }
                        _ws.Cells[_RowNum, 0].Style = _ws.Cells[9, 0].Style;
                        _ws.Cells[_RowNum, 0].Value = _RowNum - 8;
                        _ws.Cells[_RowNum, _ColNum].Value = _i.wAgentCode;
                        _ColNum++;
                        _ws.Cells[_RowNum, _ColNum].Value = _i.wCName;
                        _ColNum++;
                        _ws.Cells[_RowNum, _ColNum].Value = _i.wTotalRoll;
                        _ws.Cells[_RowNum, _ColNum].Style.NumberFormat = _numberFormat;
                        _ColNum++;
                        _ws.Cells[_RowNum, _ColNum].Value = _i.wDataType == "A" ? null : _i.wWinLoss;
                        _ws.Cells[_RowNum, _ColNum].Style.NumberFormat = _numberFormat;
                        _ColNum++;

                        //_ws.Cells[_RowNum, _ColNum].Formula = String.Format("=(" + GetExcelColumnName(_ColNum + 4) + "{0}/" + GetExcelColumnName(_ColNum) + "{1})", _RowNum + 1, _RowNum + 1);
                        if (_ColNum < 10) {
                            if (_i.wDataType == "A") {
                                if (_i.wTotalRoll != 0) {
                                    _ws.Cells[_RowNum, _ColNum].Value = (_i.wTotalComm + _i.wTotalDrink) / _i.wTotalRoll;
                                } else {
                                    _ws.Cells[_RowNum, _ColNum].Value = 0;
                                }
                            }
                            _ColNum++;
                            if (_i.wDataType == "B") {
                                _ws.Cells[_RowNum, _ColNum].Value = _i.wCommRate;
                            }
                            _ColNum++;
                        } else {
                            if (_i.wDataType == "A") {
                                if (_i.wTotalRoll != 0) {
                                    _ws.Cells[_RowNum, _ColNum].Value = (_i.wTotalComm + _i.wTotalDrink) / _i.wTotalRoll;
                                } else {
                                    _ws.Cells[_RowNum, _ColNum].Value = 0;
                                }
                            } else {
                                _ws.Cells[_RowNum, _ColNum].Value = _i.wCommRate;
                            }
                            _ColNum++;
                        }

                        _ws.Cells[_RowNum, _ColNum].Value = _i.wTotalComm;
                        _ws.Cells[_RowNum, _ColNum].Style.NumberFormat = _numberFormat;
                        _ColNum++;
                        _ws.Cells[_RowNum, _ColNum].Value = _i.wTotalDrink;
                        _ws.Cells[_RowNum, _ColNum].Style.NumberFormat = _numberFormat;
                        _ColNum++;
                        _ws.Cells[_RowNum, _ColNum].Formula = String.Format("=(" + GetExcelColumnName(_ColNum) + "{0} + " + GetExcelColumnName(_ColNum - 1) + "{1})", _RowNum + 1, _RowNum + 1);
                        _ws.Cells[_RowNum, _ColNum].Style.NumberFormat = _numberFormat;
                        _ColNum++;

                        _preRowData = _i;
                    }

                    //_formatColNum = _defColNum;
                    //for (int i = 1; i <= Convert.ToInt32(countRecord.Counts); i++) {
                    //    _ws.Cells[_RowNum, _formatColNum].Style = _ws.Cells[9, 1].Style;
                    //    _formatColNum++;
                    //    _ws.Cells[_RowNum, _formatColNum].Style = _ws.Cells[9, 2].Style;
                    //    _formatColNum++;
                    //    _ws.Cells[_RowNum, _formatColNum].Style = _ws.Cells[9, 3].Style;
                    //    _formatColNum++;
                    //    if (i == 1) {
                    //        _ws.Cells[_RowNum, _formatColNum].Style = _ws.Cells[9, 4].Style;
                    //        _formatColNum++;
                    //        _ws.Cells[_RowNum, _formatColNum].Style = _ws.Cells[9, 5].Style;
                    //        _formatColNum++;
                    //        _ws.Cells[_RowNum, _formatColNum].Style = _ws.Cells[9, 6].Style;
                    //        _formatColNum++;
                    //        _ws.Cells[_RowNum, _formatColNum].Style = _ws.Cells[9, 7].Style;
                    //        _formatColNum++;
                    //        _ws.Cells[_RowNum, _formatColNum].Style = _ws.Cells[9, 8].Style;
                    //        _formatColNum++;
                    //        _ws.Cells[_RowNum, _formatColNum].Style = _ws.Cells[9, 9].Style;
                    //        _formatColNum++;

                    //    } else {
                    //        _ws.Cells[_RowNum, _formatColNum].Style = _ws.Cells[9, 5].Style;
                    //        _formatColNum++;
                    //        _ws.Cells[_RowNum, _formatColNum].Style = _ws.Cells[9, 7].Style;
                    //        _formatColNum++;
                    //        _ws.Cells[_RowNum, _formatColNum].Style = _ws.Cells[9, 8].Style;
                    //        _formatColNum++;
                    //        _ws.Cells[_RowNum, _formatColNum].Style = _ws.Cells[9, 9].Style;
                    //        _formatColNum++;

                    //    }
                    //}
                    //_ws.Cells[_RowNum, _formatColNum].Style = _ws.Cells[9, 3].Style;

                    //設置總計行
                    _RowNum++;
                    for (int j = 1; j < 3; j++) {
                        _formatColNum = _defColNum;
                        for (int i = 1; i <= Convert.ToInt32(countRecord.Counts); i++) {
                            _ws.Cells[_RowNum, _formatColNum - 1].Style = _ws.Cells[9, 0].Style;
                            _ws.Cells[_RowNum, _formatColNum - 1].Style.Font.Weight = ExcelFont.BoldWeight;

                            _ws.Cells[_RowNum, _formatColNum].Style = _ws.Cells[9, 1].Style;
                            _ws.Cells[_RowNum, _formatColNum].Style.Font.Weight = ExcelFont.BoldWeight;
                            _formatColNum++;
                            _ws.Cells[_RowNum, _formatColNum].Style = _ws.Cells[9, 2].Style;
                            _ws.Cells[_RowNum, _formatColNum].Style.Font.Weight = ExcelFont.BoldWeight;
                            _formatColNum++;
                            _ws.Cells[_RowNum, _formatColNum].Style = _ws.Cells[9, 3].Style;
                            _ws.Cells[_RowNum, _formatColNum].Style.Font.Weight = ExcelFont.BoldWeight;
                            _formatColNum++;
                            _ws.Cells[_RowNum, _formatColNum].Style = _ws.Cells[9, 4].Style;
                            _ws.Cells[_RowNum, _formatColNum].Style.Font.Weight = ExcelFont.BoldWeight;
                            _formatColNum++;
                            _ws.Cells[_RowNum, _formatColNum].Style = _ws.Cells[9, 5].Style;
                            _ws.Cells[_RowNum, _formatColNum].Style.Font.Weight = ExcelFont.BoldWeight;
                            _formatColNum++;
                            if (i == 1) {
                                _ws.Cells[_RowNum, _formatColNum].Style = _ws.Cells[9, 6].Style;
                                _ws.Cells[_RowNum, _formatColNum].Style.Font.Weight = ExcelFont.BoldWeight;
                                _formatColNum++;
                            }
                            _ws.Cells[_RowNum, _formatColNum].Style = _ws.Cells[9, 7].Style;
                            _ws.Cells[_RowNum, _formatColNum].Style.Font.Weight = ExcelFont.BoldWeight;
                            _formatColNum++;
                            _ws.Cells[_RowNum, _formatColNum].Style = _ws.Cells[9, 8].Style;
                            _ws.Cells[_RowNum, _formatColNum].Style.Font.Weight = ExcelFont.BoldWeight;
                            _formatColNum++;
                            _ws.Cells[_RowNum, _formatColNum].Style = _ws.Cells[9, 9].Style;
                            _ws.Cells[_RowNum, _formatColNum].Style.Font.Weight = ExcelFont.BoldWeight;
                            _formatColNum++;
                        }
                        _ws.Cells[_RowNum, _formatColNum].Style = _ws.Cells[9, 3].Style;
                        _ws.Cells[_RowNum, _formatColNum].Style.Font.Weight = ExcelFont.BoldWeight;

                        _RowNum++;
                    }
                    _RowNum = _RowNum - 1;
                    _formatColNum = 0;
                    _ws.Cells[_RowNum, _formatColNum].Value = "Total";
                    for (int i = 1; i <= Convert.ToInt32(countRecord.Counts); i++) {
                        if (i == 1) {
                            _ws.Cells[_RowNum, (_formatColNum * 8) + 3].Formula = String.Format("=SUM(" + GetExcelColumnName((_formatColNum * 8) + 4) + "{0} : " + GetExcelColumnName((_formatColNum * 8) + 4) + "{1})", _defRowNum + 1, _RowNum - 1);
                            _ws.Cells[_RowNum, (_formatColNum * 8) + 3].Style.NumberFormat = _numberFormat;
                        } else {
                            _ws.Cells[_RowNum, (_formatColNum * 8) + 5].Formula = String.Format("=SUM(" + GetExcelColumnName((_formatColNum * 8) + 6) + "{0} : " + GetExcelColumnName((_formatColNum * 8) + 4) + "{1})", _defRowNum + 1, _RowNum - 1);
                            _ws.Cells[_RowNum, (_formatColNum * 8) + 5].Style.NumberFormat = _numberFormat;
                        }
                        _ws.Cells[_RowNum, (_formatColNum * 8) + 4].Formula = String.Format("=SUM(" + GetExcelColumnName((_formatColNum * 8) + 5) + "{0} : " + GetExcelColumnName((_formatColNum * 8) + 5) + "{1})", _defRowNum + 1, _RowNum - 1);
                        _ws.Cells[_RowNum, (_formatColNum * 8) + 7].Formula = String.Format("=SUM(" + GetExcelColumnName((_formatColNum * 8) + 8) + "{0} : " + GetExcelColumnName((_formatColNum * 8) + 8) + "{1})", _defRowNum + 1, _RowNum - 1);
                        _ws.Cells[_RowNum, (_formatColNum * 8) + 8].Formula = String.Format("=SUM(" + GetExcelColumnName((_formatColNum * 8) + 9) + "{0} : " + GetExcelColumnName((_formatColNum * 8) + 9) + "{1})", _defRowNum + 1, _RowNum - 1);
                        _ws.Cells[_RowNum, (_formatColNum * 8) + 9].Formula = String.Format("=SUM(" + GetExcelColumnName((_formatColNum * 8) + 10) + "{0} : " + GetExcelColumnName((_formatColNum * 8) + 10) + "{1})", _defRowNum + 1, _RowNum - 1);

                        _ws.Cells[_RowNum, (_formatColNum * 8) + 4].Style.NumberFormat = _numberFormat;
                        _ws.Cells[_RowNum, (_formatColNum * 8) + 7].Style.NumberFormat = _numberFormat;
                        _ws.Cells[_RowNum, (_formatColNum * 8) + 8].Style.NumberFormat = _numberFormat;
                        _ws.Cells[_RowNum, (_formatColNum * 8) + 9].Style.NumberFormat = _numberFormat;

                        _formatColNum++;
                    }

                    int columnCount = _ws.CalculateMaxUsedColumns();
                    for (int i = 1; i < columnCount; i++)
                        _ws.Columns[i].Width = (int)(4000);//AutoFit();

                    _ws.Columns[1].Width = (int)(6000);//AutoFit();
                } else {
                    _ws.Cells["A7"].Value = Lang.txtMsgNoRecord;
                }

                return ExportExcelStream(__excel);
            } catch (Exception ex) {
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }
            //end wcf*/
            return __streamArr;
        }
    }
}
