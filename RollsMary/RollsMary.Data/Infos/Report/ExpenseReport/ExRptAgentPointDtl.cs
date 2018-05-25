using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Linq;

namespace RollsMary.Data.Infos.Report.ExpenseReport {
    public class ExRptAgentPointDtl : BaseExcelReport, IExcelReport {
        public ExRptAgentPointDtl(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {

            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pYearMth"] is string) pYearMth = __valCollect["pYearMth"].ToString();


            string _Path = __currDirectory + "ExcelTemplate\\RptAgentPointDtl.xlsx";
            try {
                ReportInfo _info = new ReportInfo();

                __excel.LoadXlsx(_Path, XlsxOptions.None);
                ExcelWorksheet _ws = __excel.Worksheets[0];

                _ws.Cells["A2"].Value = Lang.txtYearMth + ": " + pYearMth;

                int _startRow = 7;

                List<GetAgentPointExpResult> _lst = _info.GetAgentPointExp(pAgentCodeIn, pYearMth, LoginInfo.wLineGrp).ToList();
                if (_lst.Count() > 0) {

                    foreach (var item in _lst.Select(x => x.wAgentCodeIn).Distinct()) {
                        List<GetAgentPointExpResult> _rtn = _lst.Where(x => x.wAgentCodeIn == item.ToString()).ToList();
                        decimal _macNonSharePointHKD = _rtn.Where(x => x.wLocationGrp == "mac01" && x.wCurrCode == "HKD"
                                                          && (x.wType == "BF_TELB_POINT" || x.wType == "CUR_TELB_POINT" || x.wType == "BF_POINT"
                                                              || x.wType == "CURRENT_POINT" || x.wType == "BONUS_POINT" || x.wType == "FREE_POINT"
                                                          )).Select(x => x.wAmount_NonShare).Sum() ?? 0;
                        decimal _macNonSharePointCNY = _rtn.Where(x => x.wLocationGrp == "mac01" && x.wCurrCode == "CNY"
                                                          && (x.wType == "BF_TELB_POINT" || x.wType == "CUR_TELB_POINT" || x.wType == "BF_POINT"
                                                          || x.wType == "CURRENT_POINT" || x.wType == "BONUS_POINT" || x.wType == "FREE_POINT"
                                                          )).Select(x => x.wAmount_NonShare).Sum() ?? 0;
                        decimal _macSharePointHKD = _rtn.Where(x => x.wLocationGrp == "mac01" && x.wCurrCode == "HKD"
                                                          && (x.wType == "BF_TELB_POINT" || x.wType == "CUR_TELB_POINT" || x.wType == "BF_POINT"
                                                          || x.wType == "CURRENT_POINT" || x.wType == "BONUS_POINT" || x.wType == "FREE_POINT"
                                                          )).Select(x => x.wAmount_Share).Sum() ?? 0;
                        decimal _macSharePointCNY = _rtn.Where(x => x.wLocationGrp == "mac01" && x.wCurrCode == "CNY"
                                                          && (x.wType == "BF_TELB_POINT" || x.wType == "CUR_TELB_POINT" || x.wType == "BF_POINT"
                                                          || x.wType == "CURRENT_POINT" || x.wType == "BONUS_POINT" || x.wType == "FREE_POINT"
                                                          )).Select(x => x.wAmount_Share).Sum() ?? 0;
                        decimal _macShareMthPointHKD = _rtn.Where(x => x.wLocationGrp == "mac01" && x.wCurrCode == "HKD"
                                                          && x.wType == "MTHINT_POINT").Select(x => x.wAmount_Share).Sum() ?? 0;
                        decimal _macShareMthPointCNY = _rtn.Where(x => x.wLocationGrp == "mac01" && x.wCurrCode == "CNY"
                                                          && x.wType == "MTHINT_POINT").Select(x => x.wAmount_Share).Sum() ?? 0;
                        decimal _phpSharePointHKD = _rtn.Where(x => x.wLocationGrp.Contains("philip") && x.wCurrCode == "HKD"
                                                         && (x.wType == "BF_TELB_POINT" || x.wType == "CUR_TELB_POINT" || x.wType == "BF_POINT"
                                                         || x.wType == "CURRENT_POINT" || x.wType == "BONUS_POINT" || x.wType == "FREE_POINT"
                                                         )).Select(x => x.wAmount_Share).Sum() ?? 0;
                        decimal _phpSharePointCNY = _rtn.Where(x => x.wLocationGrp.Contains("philip") && x.wCurrCode == "CNY"
                                                          && (x.wType == "BF_TELB_POINT" || x.wType == "CUR_TELB_POINT" || x.wType == "BF_POINT"
                                                          || x.wType == "CURRENT_POINT" || x.wType == "BONUS_POINT" || x.wType == "FREE_POINT"
                                                          )).Select(x => x.wAmount_Share).Sum() ?? 0;
                        //OP#16443  馬尼拉 通用
                        decimal _phpSharePointPHP = _rtn.Where(x => x.wLocationGrp.Contains("philip") && x.wCurrCode == "PHP"
                                                       && (x.wType == "BF_TELB_POINT" || x.wType == "CUR_TELB_POINT" || x.wType == "BF_POINT"
                                                       || x.wType == "CURRENT_POINT" || x.wType == "BONUS_POINT" || x.wType == "FREE_POINT"
                                                       )).Select(x => x.wAmount_Share).Sum() ?? 0;
                        //OP#16443 馬尼拉 通用
                        decimal _phpSharePointNTD = _rtn.Where(x => x.wLocationGrp.Contains("philip") && x.wCurrCode == "NTD"
                               && (x.wType == "BF_TELB_POINT" || x.wType == "CUR_TELB_POINT" || x.wType == "BF_POINT"
                               || x.wType == "CURRENT_POINT" || x.wType == "BONUS_POINT" || x.wType == "FREE_POINT"
                               )).Select(x => x.wAmount_Share).Sum() ?? 0;

                        //OP#16443  馬尼拉 電投
                        decimal _phpTelbPointHKD = _rtn.Where(x => x.wLocationGrp.Contains("philip") && x.wCurrCode == "HKD"
                               && (x.wType == "BF_TELB_POINT" || x.wType == "CUR_TELB_POINT")).Select(x => x.wAmount_Share).Sum() ?? 0;

                        //OP#16443  馬尼拉 電投
                        decimal _phpTelbPointCNY = _rtn.Where(x => x.wLocationGrp.Contains("philip") && x.wCurrCode == "CNY"
       && (x.wType == "BF_TELB_POINT" || x.wType == "CUR_TELB_POINT")).Select(x => x.wAmount_Share).Sum() ?? 0;

                        //OP#16443  馬尼拉 電投
                        decimal _phpTelbPointPHP = _rtn.Where(x => x.wLocationGrp.Contains("philip") && x.wCurrCode == "PHP"
    && (x.wType == "BF_TELB_POINT" || x.wType == "CUR_TELB_POINT")).Select(x => x.wAmount_Share).Sum() ?? 0;

                        //OP#16443  馬尼拉 電投
                        decimal _phpTelbPointNTD = _rtn.Where(x => x.wLocationGrp.Contains("philip") && x.wCurrCode == "NTD"
    && (x.wType == "BF_TELB_POINT" || x.wType == "CUR_TELB_POINT")).Select(x => x.wAmount_Share).Sum() ?? 0;


                        decimal _austNonSharePointHKD = _rtn.Where(x => x.wLocationGrp == "aust01" && x.wCurrCode == "HKD"
                                                          && (x.wType == "BF_TELB_POINT" || x.wType == "CUR_TELB_POINT" || x.wType == "BF_POINT"
                                                          || x.wType == "CURRENT_POINT" || x.wType == "BONUS_POINT" || x.wType == "FREE_POINT"
                                                          )).Select(x => x.wAmount_NonShare).Sum() ?? 0;
                        decimal _austNonSharePointCNY = _rtn.Where(x => x.wLocationGrp == "aust01" && x.wCurrCode == "CNY"
                                                          && (x.wType == "BF_TELB_POINT" || x.wType == "CUR_TELB_POINT" || x.wType == "BF_POINT"
                                                          || x.wType == "CURRENT_POINT" || x.wType == "BONUS_POINT" || x.wType == "FREE_POINT"
                                                         )).Select(x => x.wAmount_NonShare).Sum() ?? 0;

                        //OP#16443 越南 HKD
                        decimal _vietNonSharePointHKD = _rtn.Where(x => x.wLocationGrp == "viet01" && x.wCurrCode == "HKD"
                                                          && (x.wType == "BF_TELB_POINT" || x.wType == "CUR_TELB_POINT" || x.wType == "BF_POINT"
                                                          || x.wType == "CURRENT_POINT" || x.wType == "BONUS_POINT" || x.wType == "FREE_POINT"
                                                          )).Select(x => x.wAmount_NonShare).Sum() ?? 0;


                        //OP#16443 越南CNY
                        decimal _vietNonSharePointCNY = _rtn.Where(x => x.wLocationGrp == "viet01" && x.wCurrCode == "CNY"
                                                          && (x.wType == "BF_TELB_POINT" || x.wType == "CUR_TELB_POINT" || x.wType == "BF_POINT"
                                                          || x.wType == "CURRENT_POINT" || x.wType == "BONUS_POINT" || x.wType == "FREE_POINT"
                                                          )).Select(x => x.wAmount_NonShare).Sum() ?? 0;



                        //OP#16443 柬埔寨USD
                        decimal _cambNonSharePointCNY = _rtn.Where(x => x.wLocationGrp == "camb01" && x.wCurrCode == "USD"
                                                          && (x.wType == "BF_TELB_POINT" || x.wType == "CUR_TELB_POINT" || x.wType == "BF_POINT"
                                                          || x.wType == "CURRENT_POINT" || x.wType == "BONUS_POINT" || x.wType == "FREE_POINT"
                                                          )).Select(x => x.wAmount_NonShare).Sum() ?? 0;

                        _ws.Cells["A" + _startRow].Value = _rtn.FirstOrDefault().wAgentCode_Display;
                        _ws.Cells["D" + _startRow].Value = _rtn.FirstOrDefault().wCName;
                        _ws.Cells["E" + _startRow].Value = _macNonSharePointHKD.ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
                        _ws.Cells["F" + _startRow].Value = _macNonSharePointCNY.ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT); ;
                        _ws.Cells["G" + _startRow].Value = _macSharePointHKD.ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT); ;
                        _ws.Cells["H" + _startRow].Value = _macSharePointCNY.ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT); ;
                        _ws.Cells["I" + _startRow].Value = _macShareMthPointHKD.ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT); ;
                        _ws.Cells["J" + _startRow].Value = _macShareMthPointCNY.ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT); ;
                        _ws.Cells["K" + _startRow].Value = _phpSharePointHKD.ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT); ;
                        _ws.Cells["L" + _startRow].Value = _phpSharePointCNY.ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT); ;
                        //OP#16443 馬尼拉 
                        _ws.Cells["M" + _startRow].Value = _phpSharePointPHP.ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
                        _ws.Cells["N" + _startRow].Value = _phpSharePointNTD.ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
                        _ws.Cells["O" + _startRow].Value = _phpTelbPointHKD.ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
                        _ws.Cells["P" + _startRow].Value = _phpTelbPointCNY.ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
                        _ws.Cells["Q" + _startRow].Value = _phpTelbPointPHP.ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
                        _ws.Cells["R" + _startRow].Value = _phpTelbPointNTD.ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);


                        _ws.Cells["S" + _startRow].Value = _austNonSharePointHKD.ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT); ;
                        _ws.Cells["T" + _startRow].Value = _austNonSharePointCNY.ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT); ;

                        //OP#16443 越南 
                        _ws.Cells["U" + _startRow].Value = _vietNonSharePointHKD.ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
                        _ws.Cells["V" + _startRow].Value = _vietNonSharePointCNY.ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
                        //OP#16443 柬埔寨U
                        _ws.Cells["W" + _startRow].Value = _cambNonSharePointCNY.ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);



                        FormatCell(_ws, _startRow - 1);
                        _startRow++;

                    }
                }

            } catch (Exception ex) {
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }

            return ExportExcelStream(__excel);
        }


        private void FormatCell(ExcelWorksheet ws, int currRow) {
            CellStyle _style1 = new CellStyle {
                VerticalAlignment = VerticalAlignmentStyle.Center,
                HorizontalAlignment = HorizontalAlignmentStyle.Center
            };
            _style1.Font = new ExcelFont {
                Name = "微軟正黑體",
                Size = 220
            };
            for (int i = 0; i < 23; i++) {

                ws.Rows[currRow].Cells[i].Style = _style1;
                ws.Rows[currRow].Cells[i].SetBorders(MultipleBorders.Outside, System.Drawing.Color.Black, LineStyle.Thin);


            }
            ws.Columns[3].AutoFit(1, ws.Rows[currRow], ws.Rows[currRow]);
            ws.Cells.GetSubrangeAbsolute(currRow, 0, currRow, 2).Merged = true;

        }
    }
}
