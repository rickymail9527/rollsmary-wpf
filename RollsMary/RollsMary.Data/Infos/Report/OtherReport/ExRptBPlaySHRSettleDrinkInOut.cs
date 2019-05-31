using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Drawing;
using System.Linq;

namespace RollsMary.Data.Infos.Report {
    public class ExRptBPlaySHRSettleDrinkInOut : BaseExcelReport, IExcelReport {
        public ExRptBPlaySHRSettleDrinkInOut(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
            string pYearMth = "";
            string pAgentCodeIn = "";
            string pLocationGrp = "";
            string pIsTryMonthEnd = "";


            if (__valCollect["pYearMth"] is string) pYearMth = __valCollect["pYearMth"].ToString();
            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pLocationGrp"] is string) pLocationGrp = __valCollect["pLocationGrp"].ToString();
            if (__valCollect["pIsTryMonthEnd"] is string) pIsTryMonthEnd = __valCollect["pIsTryMonthEnd"].ToString();
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            if (__valCollect["pIncludeInactiveAccount"] is string) pIncludeInactiveAccount = __valCollect["pIncludeInactiveAccount"].ToString();

            string _templatePath = __currDirectory + "ExcelTemplate\\RptBPlaySHRSettleDrinkInOut.xlsx";

            ReportInfo _info = new ReportInfo();
            try {
                __excel = ExcelFile.Load(_templatePath);
                //ExcelWorksheet _ws = __excel.Worksheets[0];

                List<GetRptBPlaySHRSettleDrinkInOutResult> _list = _info.GetRptBPlaySHRSettleDrinkInOutResult(pYearMth, pAgentCodeIn, pLocationGrp, pIsTryMonthEnd, pLineGrp, pIncludeInactiveAccount);

                if (_list.Count > 0) {
                    int __LocationCount = _list.Select(x => x.wLocation).Distinct().Count();
                    var __LocationList = _list.Select(x => x.wLocation).Distinct().ToList();

                    for (int SheetCount = 0; SheetCount < __LocationCount; SheetCount++) {
                        ExcelWorksheet _ws = __excel.Worksheets[SheetCount];
                        _ws.Name = Utils.GetLangByKey("txt" + __LocationList[SheetCount]);
                        string title = pIsTryMonthEnd == "Y" ? "(" + Lang.txtUseTryRun + ")" : "";
                        _ws.Columns["A"].Cells[0].Value = Lang.typeRBPLAYDRINKINOUTRPT_REPORT + title;
                        _ws.Columns["A"].Cells[1].Value = Lang.wYearMth + ": " + pYearMth.ToString().Substring(0, 4) + "/" + pYearMth.ToString().Substring(4, 2);

                        _ws.Columns["A"].Cells[2].Value = Lang.typeAGENT_Core;
                        _ws.Columns["B"].Cells[2].Value = Lang.wName;
                        _ws.Columns["C"].Cells[2].Value = Lang.wCurrCodeName;
                        _ws.Columns["D"].Cells[2].Value = Lang.txtMthBDrink;
                        _ws.Columns["E"].Cells[2].Value = Lang.txtBDrink;
                        _ws.Columns["F"].Cells[2].Value = Lang.txtMthEndBDrink;
                        _ws.Columns["G"].Cells[2].Value = Lang.txtCardPayAmt;
                        FormatInfoStyle(_ws);

                        List<GetRptBPlaySHRSettleDrinkInOutResult> _curList = _list.Where(x => x.wLocation.Equals(__LocationList[SheetCount])).ToList();
                        int _currRow = 4;

                        for (int i = 0; i < _curList.Count(); i++) {
                            _ws.Cells["A" + _currRow].Value = _curList[i].wAgentCode_Display;
                            _ws.Cells["B" + _currRow].Value = _curList[i].wCName;
                            _ws.Cells["C" + _currRow].Value = _curList[i].wCurrCName;//Utils.GetLangByKey("type_CounterChipCode_" + _curList[i].wCurrCode);
                            _ws.Cells["D" + _currRow].Value = FormatAmt(_curList[i].wBPlayPoint.ToString());
                            _ws.Cells["E" + _currRow].Value = FormatAmt(_curList[i].wBPlayPoint_Instant.ToString());
                            _ws.Cells["F" + _currRow].Value = FormatAmt(_curList[i].wBPlayPoint_MthEnd.ToString());
                            _ws.Cells["G" + _currRow].Value = FormatAmt(_curList[i].wBPlayPoint_Remain.ToString());
                            FormatRowStyle(_ws, _currRow);
                            _currRow++;
                        }

                        for (int i = 0; i < 7; i++) {
                            _ws.Columns[i].AutoFit(1, _ws.Rows[0], _ws.Rows[_ws.Rows.Count - 1]);

                        }

                        if (__LocationCount > 1 && SheetCount != __LocationCount - 1) {
                            __excel.Worksheets.Add("sheet");

                        }
                    }

                } else {
                    return __streamArr;
                }


                return ExportExcelStream(__excel);

            } catch (Exception ex) {
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);//  Response.Write(ex.Message);
            }
            return __streamArr;
        }

        public string FormatAmt(string pValue) {
            decimal _value = Convert.ToDecimal(pValue);
            //return (_value/10000).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
            return (_value / 10000).ToString(ConstantString.STR_AMT_FORMAT_TWO);
        }

        public void FormatInfoStyle(ExcelWorksheet ws) {
            CellStyle _style = new CellStyle {
                VerticalAlignment = VerticalAlignmentStyle.Center,
                HorizontalAlignment = HorizontalAlignmentStyle.Center,
                Font = new ExcelFont {
                    Size = 400,
                    Name = "新細明體",
                    Weight = ExcelFont.BoldWeight
                }
            };

            CellStyle _style2 = new CellStyle {
                VerticalAlignment = VerticalAlignmentStyle.Center,
                HorizontalAlignment = HorizontalAlignmentStyle.Left,
                Font = new ExcelFont {
                    Size = 240,
                    Name = "新細明體",
                    Weight = ExcelFont.BoldWeight
                }
            };


            CellStyle _style3 = new CellStyle {
                VerticalAlignment = VerticalAlignmentStyle.Center,
                HorizontalAlignment = HorizontalAlignmentStyle.Center,
                Font = new ExcelFont {
                    Size = 220,
                    Name = "新細明體",
                    Weight = ExcelFont.BoldWeight
                }

            };
            _style3.FillPattern.SetSolid(Color.FromArgb(191, 191, 191));

            ws.Cells.GetSubrangeAbsolute(0, 0, 0, 6).Merged = true;
            ws.Cells.GetSubrangeAbsolute(1, 0, 1, 0).Merged = true;

            ws.Columns["A"].Cells[0].Style = _style;
            ws.Columns["A"].Cells[1].Style = _style2;
            ws.Cells.GetSubrangeAbsolute(2, 0, 2, 6).Style = _style3;

            //ws.Cells.GetSubrangeAbsolute(currRow - 1, 0, currRow - 1, 6).Style = _style;

        }


        public void FormatRowStyle(ExcelWorksheet ws, int currRow) {
            CellStyle _style = new CellStyle {
                VerticalAlignment = VerticalAlignmentStyle.Center,
                Font = new ExcelFont {
                    Size = 200,
                    Name = "宋体"
                }
            };

            ws.Cells.GetSubrangeAbsolute(currRow - 1, 0, currRow - 1, 6).Style = _style;



        }
    }
}
