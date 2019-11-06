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

                List<GetAgentPointExp_V2Result> _lst = _info.GetAgentPointExp_V2(pYearMth, pAgentCodeIn, LoginInfo.wLineGrp).ToList();
                if (_lst.Count() > 0) {

                    foreach (var item in _lst.Select(x => x.wAgentCodeIn).Distinct()) {
                        List<GetAgentPointExp_V2Result> _rtn = _lst.Where(x => x.wAgentCodeIn == item.ToString()).ToList();

                        //2019-08-29,OP#32217:[新會籍] 新增報表內的內容
                        //澳門
                        decimal _macWynnNonSharePointHKD = _rtn.Where(x => x.wLocationGrp == "mac01" && x.wCurrCode == "HKD"
                                                          && x.wType == "CURRENT_POINT").Select(x => x.wAmount_NonShare).Sum() ?? 0;
                        decimal _macWynnNonSharePointCNY = _rtn.Where(x => x.wLocationGrp == "mac01" && x.wCurrCode == "CNY"
                                                          && x.wType == "CURRENT_POINT").Select(x => x.wAmount_NonShare).Sum() ?? 0;
                        decimal _macWynnSharePointHKD = _rtn.Where(x => x.wLocationGrp == "mac01" && x.wCurrCode == "HKD"
                                                          && x.wType == "CURRENT_POINT").Select(x => x.wAmount_WynnShare).Sum() ?? 0;
                        decimal _macWynnSharePointCNY = _rtn.Where(x => x.wLocationGrp == "mac01" && x.wCurrCode == "CNY"
                                                          && x.wType == "CURRENT_POINT").Select(x => x.wAmount_WynnShare).Sum() ?? 0;
                        decimal _macRollingSharePointHKD = _rtn.Where(x => x.wLocationGrp == "mac01" && x.wCurrCode == "HKD"
                                                          && x.wType == "CURRENT_POINT").Select(x => x.wAmount_Share).Sum() ?? 0;
                        decimal _macRollingSharePointCNY = _rtn.Where(x => x.wLocationGrp == "mac01" && x.wCurrCode == "CNY"
                                                          && x.wType == "CURRENT_POINT").Select(x => x.wAmount_Share).Sum() ?? 0;
                        //菲律賓
                        decimal _phpSharePointPHP = _rtn.Where(x => (x.wLocationGrp == "philip01" || x.wLocationGrp == "philip02") && x.wCurrCode == "PHP"
                                                          && x.wType == "CURRENT_POINT").Select(x => x.wAmount_Share).Sum() ?? 0;
                        decimal _phpSharePointHKD = _rtn.Where(x => (x.wLocationGrp == "philip01" || x.wLocationGrp == "philip02") && x.wCurrCode == "HKD"
                                                          && x.wType == "CURRENT_POINT").Select(x => x.wAmount_Share).Sum() ?? 0;
                        decimal _phpSharePointCNY = _rtn.Where(x => (x.wLocationGrp == "philip01" || x.wLocationGrp == "philip02") && x.wCurrCode == "CNY"
                                                          && x.wType == "CURRENT_POINT").Select(x => x.wAmount_Share).Sum() ?? 0;
                        decimal _phpSharePointTWD = _rtn.Where(x => (x.wLocationGrp == "philip01" || x.wLocationGrp == "philip02") && x.wCurrCode == "TWD"
                                                          && x.wType == "CURRENT_POINT").Select(x => x.wAmount_Share).Sum() ?? 0;
                        decimal _phpTelbPointPHP = _rtn.Where(x => (x.wLocationGrp == "philip01" || x.wLocationGrp == "philip02") && x.wCurrCode == "PHP"
                                                           && x.wType == "CUR_TELB_POINT").Select(x => x.wAmount_Share).Sum() ?? 0;
                        decimal _phpTelbPointHKD = _rtn.Where(x => (x.wLocationGrp == "philip01" || x.wLocationGrp == "philip02") && x.wCurrCode == "PHP"
                                                           && x.wType == "CUR_TELB_POINT").Select(x => x.wAmount_Share).Sum() ?? 0;
                        decimal _phpTelbPointCNY = _rtn.Where(x => (x.wLocationGrp == "philip01" || x.wLocationGrp == "philip02") && x.wCurrCode == "PHP"
                                                           && x.wType == "CUR_TELB_POINT").Select(x => x.wAmount_Share).Sum() ?? 0;
                        decimal _phpTelbPointTWD = _rtn.Where(x => (x.wLocationGrp == "philip01" || x.wLocationGrp == "philip02") && x.wCurrCode == "PHP"
                                                           && x.wType == "CUR_TELB_POINT").Select(x => x.wAmount_Share).Sum() ?? 0;
                        //澳洲
                        decimal _austSharePointAUD = _rtn.Where(x => x.wLocationGrp == "aust01" && x.wCurrCode == "AUD"
                                                           && x.wType == "CURRENT_POINT").Select(x => x.wAmount_Share).Sum() ?? 0;
                        decimal _austSharePointHKD = _rtn.Where(x => x.wLocationGrp == "aust01" && x.wCurrCode == "HKD"
                                                           && x.wType == "CURRENT_POINT").Select(x => x.wAmount_Share).Sum() ?? 0;
                        decimal _austSharePointCNY = _rtn.Where(x => x.wLocationGrp == "aust01" && x.wCurrCode == "CNY"
                                                           && x.wType == "CURRENT_POINT").Select(x => x.wAmount_Share).Sum() ?? 0;
                        //韓國
                        decimal _korSharePointKRW = _rtn.Where(x => x.wLocationGrp == "kor01" && x.wCurrCode == "KRW"
                                                           && x.wType == "CURRENT_POINT").Select(x => x.wAmount_Share).Sum() ?? 0;
                        decimal _korSharePointCNY = _rtn.Where(x => x.wLocationGrp == "kor01" && x.wCurrCode == "CNY"
                                                           && x.wType == "CURRENT_POINT").Select(x => x.wAmount_Share).Sum() ?? 0;
                        //越南
                        decimal _vietSharePointHKD = _rtn.Where(x => x.wLocationGrp == "viet01" && x.wCurrCode == "HKD"
                                                           && x.wType == "CURRENT_POINT").Select(x => x.wAmount_Share).Sum() ?? 0;
                        decimal _vietSharePointCNY = _rtn.Where(x => x.wLocationGrp == "viet01" && x.wCurrCode == "CNY"
                                                           && x.wType == "CURRENT_POINT").Select(x => x.wAmount_Share).Sum() ?? 0;

                        //柬埔寨
                        decimal _cambSharePointUSD = _rtn.Where(x => x.wLocationGrp == "camb01" && x.wCurrCode == "USD"
                                                           && x.wType == "CURRENT_POINT").Select(x => x.wAmount_Share).Sum() ?? 0;
                        decimal _cambSharePointHKD = _rtn.Where(x => x.wLocationGrp == "camb01" && x.wCurrCode == "HKD"
                                                           && x.wType == "CURRENT_POINT").Select(x => x.wAmount_Share).Sum() ?? 0;
                        decimal _cambSharePointCNY = _rtn.Where(x => x.wLocationGrp == "camb01" && x.wCurrCode == "CNY"
                                                           && x.wType == "CURRENT_POINT").Select(x => x.wAmount_Share).Sum() ?? 0;

                        _ws.Cells["A" + _startRow].Value = _rtn.FirstOrDefault().wAgentCode_Display;
                        _ws.Cells["D" + _startRow].Value = _rtn.FirstOrDefault().wCName;
                        //澳門
                        _ws.Cells["E" + _startRow].Value = _macWynnNonSharePointHKD.ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
                        _ws.Cells["F" + _startRow].Value = _macWynnNonSharePointCNY.ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
                        _ws.Cells["G" + _startRow].Value = _macWynnSharePointHKD.ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
                        _ws.Cells["H" + _startRow].Value = _macWynnSharePointCNY.ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
                        _ws.Cells["I" + _startRow].Value = _macRollingSharePointHKD.ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
                        _ws.Cells["J" + _startRow].Value = _macRollingSharePointCNY.ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
                        //菲律賓
                        _ws.Cells["K" + _startRow].Value = _phpSharePointHKD.ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
                        _ws.Cells["L" + _startRow].Value = _phpSharePointCNY.ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
                        _ws.Cells["M" + _startRow].Value = _phpSharePointPHP.ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
                        _ws.Cells["N" + _startRow].Value = _phpSharePointTWD.ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
                        _ws.Cells["O" + _startRow].Value = _phpTelbPointHKD.ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
                        _ws.Cells["P" + _startRow].Value = _phpTelbPointCNY.ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
                        _ws.Cells["Q" + _startRow].Value = _phpTelbPointPHP.ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
                        _ws.Cells["R" + _startRow].Value = _phpTelbPointTWD.ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
                        //澳洲
                        _ws.Cells["S" + _startRow].Value = _austSharePointAUD.ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
                        _ws.Cells["T" + _startRow].Value = _austSharePointHKD.ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
                        _ws.Cells["U" + _startRow].Value = _austSharePointCNY.ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
                        //韓國 
                        _ws.Cells["V" + _startRow].Value = _korSharePointKRW.ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
                        _ws.Cells["W" + _startRow].Value = _korSharePointCNY.ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
                        //越南 
                        _ws.Cells["X" + _startRow].Value = _vietSharePointHKD.ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
                        _ws.Cells["Y" + _startRow].Value = _vietSharePointCNY.ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
                        //柬埔寨
                        _ws.Cells["Z" + _startRow].Value = _cambSharePointUSD.ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
                        _ws.Cells["AA" + _startRow].Value = _cambSharePointHKD.ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
                        _ws.Cells["AB" + _startRow].Value = _cambSharePointCNY.ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);

                        //old code
                        //這份報表只需要顯示 RollsMary的 本月電投積分（CUR_TELB_POINT） + 本月積分（CURRENT_POINT）
                        //decimal _macNonSharePointHKD = _rtn.Where(x => x.wLocationGrp == "mac01" && x.wCurrCode == "HKD"
                        //                                  && (x.wType == "CUR_TELB_POINT" || x.wType == "CURRENT_POINT"
                        //                                  )).Select(x => x.wAmount_NonShare).Sum() ?? 0;
                        //decimal _macNonSharePointCNY = _rtn.Where(x => x.wLocationGrp == "mac01" && x.wCurrCode == "CNY"
                        //                                  && (x.wType == "CUR_TELB_POINT" || x.wType == "CURRENT_POINT"
                        //                                  )).Select(x => x.wAmount_NonShare).Sum() ?? 0;
                        //decimal _macSharePointHKD = _rtn.Where(x => x.wLocationGrp == "mac01" && x.wCurrCode == "HKD"
                        //                                  && (x.wType == "CUR_TELB_POINT" || x.wType == "CURRENT_POINT"
                        //                                  )).Select(x => x.wAmount_Share).Sum() ?? 0;
                        //decimal _macSharePointCNY = _rtn.Where(x => x.wLocationGrp == "mac01" && x.wCurrCode == "CNY"
                        //                                  && (x.wType == "CUR_TELB_POINT" || x.wType == "CURRENT_POINT"
                        //                                  )).Select(x => x.wAmount_Share).Sum() ?? 0;
                        //decimal _macShareMthPointHKD = _rtn.Where(x => x.wLocationGrp == "mac01" && x.wCurrCode == "HKD"
                        //                                  && x.wType == "MTHINT_POINT").Select(x => x.wAmount_Share).Sum() ?? 0;
                        //decimal _macShareMthPointCNY = _rtn.Where(x => x.wLocationGrp == "mac01" && x.wCurrCode == "CNY"
                        //                                  && x.wType == "MTHINT_POINT").Select(x => x.wAmount_Share).Sum() ?? 0;
                        //decimal _phpSharePointHKD = _rtn.Where(x => x.wLocationGrp.Contains("philip") && x.wCurrCode == "HKD"
                        //                                  && (x.wType == "CUR_TELB_POINT" || x.wType == "CURRENT_POINT"
                        //                                  )).Select(x => x.wAmount_Share).Sum() ?? 0;
                        //decimal _phpSharePointCNY = _rtn.Where(x => x.wLocationGrp.Contains("philip") && x.wCurrCode == "CNY"
                        //                                  && (x.wType == "CUR_TELB_POINT" || x.wType == "CURRENT_POINT"
                        //                                  )).Select(x => x.wAmount_Share).Sum() ?? 0;
                        ////OP#16443  馬尼拉 通用
                        //decimal _phpSharePointPHP = _rtn.Where(x => x.wLocationGrp.Contains("philip") && x.wCurrCode == "PHP"
                        //                                  && (x.wType == "CUR_TELB_POINT" || x.wType == "CURRENT_POINT"
                        //                                  )).Select(x => x.wAmount_Share).Sum() ?? 0;
                        ////OP#16443 馬尼拉 通用
                        //decimal _phpSharePointNTD = _rtn.Where(x => x.wLocationGrp.Contains("philip") && x.wCurrCode == "NTD"
                        //        && (x.wType == "CUR_TELB_POINT" || x.wType == "CURRENT_POINT"
                        //       )).Select(x => x.wAmount_Share).Sum() ?? 0;

                        ////OP#16443  馬尼拉 電投
                        //decimal _phpTelbPointHKD = _rtn.Where(x => x.wLocationGrp.Contains("philip") && x.wCurrCode == "HKD"
                        //        && (x.wType == "CUR_TELB_POINT")).Select(x => x.wAmount_Share).Sum() ?? 0;

                        ////OP#16443  馬尼拉 電投
                        //decimal _phpTelbPointCNY = _rtn.Where(x => x.wLocationGrp.Contains("philip") && x.wCurrCode == "CNY"
                        //        && (x.wType == "CUR_TELB_POINT")).Select(x => x.wAmount_Share).Sum() ?? 0;

                        ////OP#16443  馬尼拉 電投
                        //decimal _phpTelbPointPHP = _rtn.Where(x => x.wLocationGrp.Contains("philip") && x.wCurrCode == "PHP"
                        //        && (x.wType == "CUR_TELB_POINT")).Select(x => x.wAmount_Share).Sum() ?? 0;

                        ////OP#16443  馬尼拉 電投
                        //decimal _phpTelbPointNTD = _rtn.Where(x => x.wLocationGrp.Contains("philip") && x.wCurrCode == "NTD"
                        //        && (x.wType == "CUR_TELB_POINT")).Select(x => x.wAmount_Share).Sum() ?? 0;


                        //decimal _austNonSharePointHKD = _rtn.Where(x => x.wLocationGrp == "aust01" && x.wCurrCode == "HKD"
                        //                                  && (x.wType == "CUR_TELB_POINT" || x.wType == "CURRENT_POINT"
                        //                                  )).Select(x => x.wAmount_NonShare).Sum() ?? 0;
                        //decimal _austNonSharePointCNY = _rtn.Where(x => x.wLocationGrp == "aust01" && x.wCurrCode == "CNY"
                        //                                  && (x.wType == "CUR_TELB_POINT" || x.wType == "CURRENT_POINT"
                        //                                  )).Select(x => x.wAmount_NonShare).Sum() ?? 0;

                        ////OP#16443 越南 HKD
                        //decimal _vietNonSharePointHKD = _rtn.Where(x => x.wLocationGrp == "viet01" && x.wCurrCode == "HKD"
                        //                                  && (x.wType == "CUR_TELB_POINT" || x.wType == "CURRENT_POINT"
                        //                                  )).Select(x => x.wAmount_NonShare).Sum() ?? 0;


                        ////OP#16443 越南CNY
                        //decimal _vietNonSharePointCNY = _rtn.Where(x => x.wLocationGrp == "viet01" && x.wCurrCode == "CNY"
                        //                                  && (x.wType == "CUR_TELB_POINT" || x.wType == "CURRENT_POINT"
                        //                                  )).Select(x => x.wAmount_NonShare).Sum() ?? 0;



                        ////OP#16443 柬埔寨USD
                        //decimal _cambNonSharePointCNY = _rtn.Where(x => x.wLocationGrp == "camb01" && x.wCurrCode == "USD"
                        //                                  && (x.wType == "CUR_TELB_POINT" || x.wType == "CURRENT_POINT"
                        //                                  )).Select(x => x.wAmount_NonShare).Sum() ?? 0;

                        //_ws.Cells["A" + _startRow].Value = _rtn.FirstOrDefault().wAgentCode_Display;
                        //_ws.Cells["D" + _startRow].Value = _rtn.FirstOrDefault().wCName;
                        //_ws.Cells["E" + _startRow].Value = _macNonSharePointHKD.ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
                        //_ws.Cells["F" + _startRow].Value = _macNonSharePointCNY.ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT); ;
                        //_ws.Cells["G" + _startRow].Value = _macSharePointHKD.ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT); ;
                        //_ws.Cells["H" + _startRow].Value = _macSharePointCNY.ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT); ;
                        //_ws.Cells["I" + _startRow].Value = _macShareMthPointHKD.ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT); ;
                        //_ws.Cells["J" + _startRow].Value = _macShareMthPointCNY.ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT); ;
                        //_ws.Cells["K" + _startRow].Value = _phpSharePointHKD.ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT); ;
                        //_ws.Cells["L" + _startRow].Value = _phpSharePointCNY.ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT); ;
                        ////OP#16443 馬尼拉 
                        //_ws.Cells["M" + _startRow].Value = _phpSharePointPHP.ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
                        //_ws.Cells["N" + _startRow].Value = _phpSharePointNTD.ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
                        //_ws.Cells["O" + _startRow].Value = _phpTelbPointHKD.ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
                        //_ws.Cells["P" + _startRow].Value = _phpTelbPointCNY.ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
                        //_ws.Cells["Q" + _startRow].Value = _phpTelbPointPHP.ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
                        //_ws.Cells["R" + _startRow].Value = _phpTelbPointNTD.ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);


                        //_ws.Cells["S" + _startRow].Value = _austNonSharePointHKD.ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT); ;
                        //_ws.Cells["T" + _startRow].Value = _austNonSharePointCNY.ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT); ;

                        ////OP#16443 越南 
                        //_ws.Cells["U" + _startRow].Value = _vietNonSharePointHKD.ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
                        //_ws.Cells["V" + _startRow].Value = _vietNonSharePointCNY.ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
                        ////OP#16443 柬埔寨U
                        //_ws.Cells["W" + _startRow].Value = _cambNonSharePointCNY.ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);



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
            for (int i = 0; i < 28; i++) {

                ws.Rows[currRow].Cells[i].Style = _style1;
                ws.Rows[currRow].Cells[i].SetBorders(MultipleBorders.Outside, System.Drawing.Color.Black, LineStyle.Thin);


            }
            ws.Columns[3].AutoFit(1, ws.Rows[currRow], ws.Rows[currRow]);
            ws.Cells.GetSubrangeAbsolute(currRow, 0, currRow, 2).Merged = true;

        }
    }
}
