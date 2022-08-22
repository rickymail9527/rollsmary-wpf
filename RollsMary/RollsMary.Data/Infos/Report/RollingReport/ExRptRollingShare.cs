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

namespace RollsMary.Data.Infos.Report.Rolling {

    /// <summary>
    /// 33.AgentFirstCheckInInfo
    /// Export33AgentFirstCheckInInfo
    /// </summary>
    public class ExRptRollingShare : BaseExcelReport, IExcelReport {

        public ExRptRollingShare(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
            ReportInfo _info = new ReportInfo();
            ///2018年1月1日開始合併澳門及馬尼拉股,統一變為集團股東
            ///ON OFF FLAG ,  IS_ENABLE_COMPGROUP_ROLLINGSHARE="Y"時,用CompGroup
            if (_info.GetIsEnableCompGroupRollingShare()) {
                return CompGroupRollingShare_ExportExcelReport();
            } else {
                return MacauManilaRollingShare_ExportExcelReport();
            }
        }
        /// <summary>
        /// 2018年1月1日開始合併澳門及馬尼拉股,統一變為集團股東
        /// </summary>
        /// <returns></returns>
        public byte[] CompGroupRollingShare_ExportExcelReport() {
            int _sBase = 10000;
            string pIncludeProgramRolling = "N";
            string pWithHiddenPlay = "N";//OP#44929,保密玩

            if (__valCollect["pDate"] is string) pTDate = Utils.StringToDateTime(__valCollect["pDate"].ToString());
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            if (__valCollect["pIncludeInactiveAccount"] is string) pIncludeInactiveAccount = __valCollect["pIncludeInactiveAccount"].ToString();
            if (__valCollect["pIncludeProgramRolling"] is string) pIncludeProgramRolling = __valCollect["pIncludeProgramRolling"].ToString();
            if (__valCollect["pWithHiddenPlay"] is string) pWithHiddenPlay = __valCollect["pWithHiddenPlay"].ToString();

            string _templatePath = __currDirectory + "ExcelTemplate\\AtRptRollingShare_CompGroupTemp.xlsx";
            ReportInfo _info = new ReportInfo();
            try {
                List<GetRptRollingShareResult> _lst = new List<GetRptRollingShareResult>();

                _lst = _info.GetRptRollingShare(pTDate, pLineGrp, pIncludeInactiveAccount, pIncludeProgramRolling, pWithHiddenPlay).ToList<GetRptRollingShareResult>();

                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _ws = __excel.Worksheets[0];
                _ws.PrintOptions.Portrait = false;
                //戶口開場資料查詢

                _ws.Cells["A1"].Value = pTDate.Value.ToString(ConstantString.STR_DATE) + Lang.rRollingDesc;
                _ws.Cells["P2"].Value = __compMainName;
                _ws.Cells["R2"].Value = DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATEMINUTE);

                int _startRow = 7;
                int _currRow = _startRow;


                if (_lst.Count() > 0) {

                    /*OP#14914
                     集團股東
                    1.合併澳門及馬尼拉股,統一變為集團股東
                        (1) "澳門股東"由原來的港幣 1,000萬為一股,變為500萬一股(即原本一股, 變為兩股)
                        (2)"馬尼拉股東"由原來的人民幣 500萬為一股轉為一股港幣500萬
                        (3)sms查詢要加多一個類型: 集團股東 SMS_SHAREROLLING_COMPANYGROUP
                        (4) 修改spa.DailyRollingSMS
                        (5) 修改[spq].[GetRptRollingShare]
                    */

                    foreach (GetRptRollingShareResult item in _lst.Where(q => q.wLineGrp == "" && (q.wShareType == "MIX" || q.wShareType == "MACAU" || q.wShareType == "MANLIA")).OrderBy(q => q.wShareGrp)) { //.OrderBy(q => q.wDate)
                        //2017-12-25 股東轉碼 報表 COLUMN A 度個雙重身份可以唔出...因為得返集團股東
                        //if (item.wShareType == "MIX") {
                        //    _ws.Cells["A" + _currRow].Value = "*";
                        //}

                        _ws.Cells["A" + _currRow].Value = item.wShareGrp;
                        _ws.Cells["B" + _currRow].Value = item.wAgentNo;
                        _ws.Cells["C" + _currRow].Value = item.wAgentCName;

                        _ws.Cells["D" + _currRow].Value = (double)(item.wGroupDailyRolling ?? 0) / _sBase;
                        _ws.Cells["D" + _currRow].Style.NumberFormat = "#,##0;-#,##0";
                        _ws.Cells["E" + _currRow].Value = (double)(item.wGroupMthRolling ?? 0) / _sBase;
                        _ws.Cells["E" + _currRow].Style.NumberFormat = "#,##0;-#,##0";

                        _ws.Cells["F" + _currRow].Value = item.wGroupMthMultiple;

                        if (Convert.ToDouble(item.wGroupMthMultiple) == 0) {
                            _ws.Cells["F" + _currRow].Style.FillPattern.SetSolid(ColorTranslator.FromHtml("#F2DCDB"));
                        } else if (Convert.ToDouble(item.wGroupMthMultiple) < 6) {
                            _ws.Cells["F" + _currRow].Style.Font.Color = Color.Red;
                        }
                        _ws.Cells["G" + _currRow].Value = (double)(item.wGroupMthRollingMthInt ?? 0) / _sBase;
                        _ws.Cells["G" + _currRow].Style.NumberFormat = "#,##0;-#,##0";

                        //2019-05-27,OP#29590,優化股東轉碼報表
                        _ws.Cells["H" + _currRow].Value = (double)(item.wGroupMthRollingMthInt_Self ?? 0) / _sBase;
                        _ws.Cells["H" + _currRow].Style.NumberFormat = "#,##0;-#,##0";
                        _ws.Cells["I" + _currRow].Value = (double)(item.wGroupMthRollingMthInt_DnLv ?? 0) / _sBase;
                        _ws.Cells["I" + _currRow].Style.NumberFormat = "#,##0;-#,##0";
                        /*
                        2019-09-25_09:32:42 OP#33830 新月息報表修改
                          wGroupMthRollingPHPMthInt_Self NUMERIC(22,4) DEFAULT 0,
                        wGroupMthRollingPHPMthInt_DnLv NUMERIC(22,4) DEFAULT 0,
                        wGroupPHPMthInt NUMERIC(22,4) DEFAULT 0,
                        wGroupPHPMthInt_DnLv NUMERIC(22,4) DEFAULT 0,
                        */
                        //J &  K 換爲 J本戶新月息達標轉碼數(萬) K下線新月息達標轉碼數(萬)

                        //_ws.Cells["J" + _currRow].Value = (double)(item.wGroupMthRollingPHPMthInt_Self ?? 0) / _sBase;
                        //_ws.Cells["J" + _currRow].Style.NumberFormat = "#,##0;-#,##0";
                        //_ws.Cells["K" + _currRow].Value = (double)(item.wGroupMthRollingPHPMthInt_DnLv ?? 0) / _sBase; //--M
                        //_ws.Cells["K" + _currRow].Style.NumberFormat = "#,##0;-#,##0";


                        _ws.Cells["J" + _currRow].Value = (double)(item.wGroupMthInt ?? 0) / _sBase;//L-->J
                        _ws.Cells["J" + _currRow].Style.NumberFormat = "#,##0;-#,##0";
                        _ws.Cells["K" + _currRow].Value = (double)(item.wGroupMthInt_DnLv ?? 0) / _sBase; //M--K
                        _ws.Cells["K" + _currRow].Style.NumberFormat = "#,##0;-#,##0";

                        //N &  O
                        //_ws.Cells["N" + _currRow].Value = (double)(item.wGroupPHPMthInt ?? 0) / _sBase;
                        //_ws.Cells["N" + _currRow].Style.NumberFormat = "#,##0;-#,##0";
                        //_ws.Cells["O" + _currRow].Value = (double)(item.wGroupPHPMthInt_DnLv ?? 0) / _sBase; //--M
                        //_ws.Cells["O" + _currRow].Style.NumberFormat = "#,##0;-#,##0";

                        _ws.Cells["L" + _currRow].Value = (double)(item.wGroupShare ?? 0) / _sBase;//P-->L
                        _ws.Cells["L" + _currRow].Style.NumberFormat = "#,##0;-#,##0";
                        _ws.Cells["M" + _currRow].Value = item.wGroupLstMthMultiple;
                        if (Convert.ToDouble(item.wGroupLstMthMultiple) == 0) {
                            _ws.Cells["M" + _currRow].Style.FillPattern.SetSolid(ColorTranslator.FromHtml("#F2DCDB"));
                        } else if (Convert.ToDouble(item.wGroupLstMthMultiple) < 6) {
                            _ws.Cells["M" + _currRow].Style.Font.Color = Color.Red;
                        }
                        _ws.Cells["N" + _currRow].Value = item.wGroupLstMthRanking ?? 0;
                        //if ((item.wManilaLstMthRanking ?? 0) > 100) {
                        //    _ws.Cells["J" + _currRow].Style.Font.Color = Color.Red;
                        //}
                        _ws.Cells["O" + _currRow].Value = item.wGroupLstTwoMthMultiple;
                        if (Convert.ToDouble(item.wGroupLstTwoMthMultiple) == 0) {
                            _ws.Cells["O" + _currRow].Style.FillPattern.SetSolid(ColorTranslator.FromHtml("#F2DCDB"));
                        } else if (Convert.ToDouble(item.wGroupLstTwoMthMultiple) < 6) {
                            _ws.Cells["O" + _currRow].Style.Font.Color = Color.Red;
                        }

                        _ws.Cells["P" + _currRow].Value = item.wGroupLstTwoMthRanking ?? 0;

                        ////OP#15915  股東轉碼報表加入欄位 20180307
                        _ws.Cells["Q" + _currRow].Value = item.wOrgDividendsRate;
                        _ws.Cells["Q" + _currRow].Style.NumberFormat = "##0.00%";

                        _ws.Cells["R" + _currRow].Value = item.wDividendsRate;
                        _ws.Cells["R" + _currRow].Style.NumberFormat = "##0.00%";

                        _ws.Cells["S" + _currRow].Value = item.wExtraBonusRate;
                        _ws.Cells["S" + _currRow].Style.NumberFormat = "##0.00%";


                        _ws.Cells["T" + _currRow].Value = item.wRealDividendsRate;
                        _ws.Cells["T" + _currRow].Style.NumberFormat = "##0.00%";

                        _ws.Cells["U" + _currRow].Value = item.wGroupLstYearMthMultiple;
                        //if ((item.wManilaLstTwoMthRanking ?? 0) > 100) {
                        //    _ws.Cells["L" + _currRow].Style.Font.Color = Color.Red;
                        //}

                        _currRow++;
                    }

                    _currRow++;
                    _ws.Cells["C" + _currRow].Value = Lang.txtSum;
                    _ws.Cells["C" + _currRow].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                    _ws.Cells["C" + _currRow].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                    _ws.Cells["C" + _currRow].Style.FillPattern.SetSolid(Color.LightGray);

                    _ws.Cells["D" + _currRow].Value = (double)(_lst.Where(q => q.wLineGrp == "" && (q.wShareType == "MIX" || q.wShareType == "MACAU" || q.wShareType == "MANLIA")).Sum(q => q.wGroupDailyRolling) ?? 0) / _sBase;
                    _ws.Cells["D" + _currRow].Style.NumberFormat = "#,##0;-#,##0";
                    _ws.Cells["D" + _currRow].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                    _ws.Cells["D" + _currRow].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                    _ws.Cells["D" + _currRow].Style.FillPattern.SetSolid(Color.LightGray);

                    _ws.Cells["E" + _currRow].Value = (double)(_lst.Where(q => q.wLineGrp == "" && (q.wShareType == "MIX" || q.wShareType == "MACAU" || q.wShareType == "MANLIA")).Sum(q => q.wGroupMthRolling) ?? 0) / _sBase;
                    _ws.Cells["E" + _currRow].Style.NumberFormat = "#,##0;-#,##0";
                    _ws.Cells["E" + _currRow].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                    _ws.Cells["E" + _currRow].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                    _ws.Cells["E" + _currRow].Style.FillPattern.SetSolid(Color.LightGray);


                    _ws.Cells["F" + _currRow].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                    _ws.Cells["F" + _currRow].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                    _ws.Cells["F" + _currRow].Style.FillPattern.SetSolid(Color.LightGray);

                    _ws.Cells["G" + _currRow].Value = (double)(_lst.Where(q => q.wLineGrp == "" && (q.wShareType == "MIX" || q.wShareType == "MACAU" || q.wShareType == "MANLIA")).Sum(q => q.wGroupMthRollingMthInt) ?? 0) / _sBase;
                    _ws.Cells["G" + _currRow].Style.NumberFormat = "#,##0;-#,##0";
                    _ws.Cells["G" + _currRow].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                    _ws.Cells["G" + _currRow].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                    _ws.Cells["G" + _currRow].Style.FillPattern.SetSolid(Color.LightGray);


                    _ws.Cells["H" + _currRow].Value = (double)(_lst.Where(q => q.wLineGrp == "" && (q.wShareType == "MIX" || q.wShareType == "MACAU" || q.wShareType == "MANLIA")).Sum(q => q.wGroupMthRollingMthInt_Self) ?? 0) / _sBase;
                    _ws.Cells["H" + _currRow].Style.NumberFormat = "#,##0;-#,##0";
                    _ws.Cells["H" + _currRow].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                    _ws.Cells["H" + _currRow].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                    _ws.Cells["H" + _currRow].Style.FillPattern.SetSolid(Color.LightGray);

                    _ws.Cells["I" + _currRow].Value = (double)(_lst.Where(q => q.wLineGrp == "" && (q.wShareType == "MIX" || q.wShareType == "MACAU" || q.wShareType == "MANLIA")).Sum(q => q.wGroupMthRollingMthInt_DnLv) ?? 0) / _sBase;
                    _ws.Cells["I" + _currRow].Style.NumberFormat = "#,##0;-#,##0";
                    _ws.Cells["I" + _currRow].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                    _ws.Cells["I" + _currRow].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                    _ws.Cells["I" + _currRow].Style.FillPattern.SetSolid(Color.LightGray);
                    //J &  K 換爲 J本戶新月息達標轉碼數(萬) K下線新月息達標轉碼數(萬)
                    //_ws.Cells["J" + _currRow].Value = (double)(_lst.Where(q => q.wLineGrp == "" && (q.wShareType == "MIX" || q.wShareType == "MACAU" || q.wShareType == "MANLIA")).Sum(q => q.wGroupMthRollingPHPMthInt_Self) ?? 0) / _sBase;
                    //_ws.Cells["J" + _currRow].Style.NumberFormat = "#,##0;-#,##0";
                    //_ws.Cells["J" + _currRow].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                    //_ws.Cells["J" + _currRow].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                    //_ws.Cells["J" + _currRow].Style.FillPattern.SetSolid(Color.LightGray);

                    //_ws.Cells["K" + _currRow].Value = (double)(_lst.Where(q => q.wLineGrp == "" && (q.wShareType == "MIX" || q.wShareType == "MACAU" || q.wShareType == "MANLIA")).Sum(q => q.wGroupMthRollingPHPMthInt_DnLv) ?? 0) / _sBase;
                    //_ws.Cells["K" + _currRow].Style.NumberFormat = "#,##0;-#,##0";
                    //_ws.Cells["K" + _currRow].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                    //_ws.Cells["K" + _currRow].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                    //_ws.Cells["K" + _currRow].Style.FillPattern.SetSolid(Color.LightGray);


                    //L-->J
                    _ws.Cells["J" + _currRow].Value = (double)(_lst.Where(q => q.wLineGrp == "" && (q.wShareType == "MIX" || q.wShareType == "MACAU" || q.wShareType == "MANLIA")).Sum(q => q.wGroupMthInt) ?? 0) / _sBase;
                    _ws.Cells["J" + _currRow].Style.NumberFormat = "#,##0;-#,##0";
                    _ws.Cells["J" + _currRow].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                    _ws.Cells["J" + _currRow].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                    _ws.Cells["J" + _currRow].Style.FillPattern.SetSolid(Color.LightGray);

                    //M--K
                    _ws.Cells["K" + _currRow].Value = (double)(_lst.Where(q => q.wLineGrp == "" && (q.wShareType == "MIX" || q.wShareType == "MACAU" || q.wShareType == "MANLIA")).Sum(q => q.wGroupMthInt_DnLv) ?? 0) / _sBase;
                    _ws.Cells["K" + _currRow].Style.NumberFormat = "#,##0;-#,##0";
                    _ws.Cells["K" + _currRow].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                    _ws.Cells["K" + _currRow].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                    _ws.Cells["K" + _currRow].Style.FillPattern.SetSolid(Color.LightGray);

                    ////N &  O
                    //_ws.Cells["N" + _currRow].Value = (double)(_lst.Where(q => q.wLineGrp == "" && (q.wShareType == "MIX" || q.wShareType == "MACAU" || q.wShareType == "MANLIA")).Sum(q => q.wGroupPHPMthInt) ?? 0) / _sBase;
                    //_ws.Cells["N" + _currRow].Style.NumberFormat = "#,##0;-#,##0";
                    //_ws.Cells["N" + _currRow].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                    //_ws.Cells["N" + _currRow].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                    //_ws.Cells["N" + _currRow].Style.FillPattern.SetSolid(Color.LightGray);


                    //_ws.Cells["O" + _currRow].Value = (double)(_lst.Where(q => q.wLineGrp == "" && (q.wShareType == "MIX" || q.wShareType == "MACAU" || q.wShareType == "MANLIA")).Sum(q => q.wGroupPHPMthInt_DnLv) ?? 0) / _sBase;
                    //_ws.Cells["O" + _currRow].Style.NumberFormat = "#,##0;-#,##0";
                    //_ws.Cells["O" + _currRow].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                    //_ws.Cells["O" + _currRow].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                    //_ws.Cells["O" + _currRow].Style.FillPattern.SetSolid(Color.LightGray);

                    //P-->L
                    _ws.Cells["L" + _currRow].Value = (double)(_lst.Where(q => q.wLineGrp == "" && (q.wShareType == "MIX" || q.wShareType == "MACAU" || q.wShareType == "MANLIA")).Sum(q => q.wGroupShare) ?? 0) / _sBase;
                    _ws.Cells["L" + _currRow].Style.NumberFormat = "#,##0;-#,##0";
                    _ws.Cells["L" + _currRow].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                    _ws.Cells["L" + _currRow].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                    _ws.Cells["L" + _currRow].Style.FillPattern.SetSolid(Color.LightGray);


                    //外線
                    _currRow = _currRow + 2;
                    _ws.Cells["A" + _currRow].Value = Lang.txtOtherLineGrp;
                    _ws.Cells["A" + _currRow].Style.Font.Weight = ExcelFont.BoldWeight;
                    _currRow++;
                    _ws.Cells["A" + _currRow].Value = _ws.Cells["A" + 6].Value;
                    _ws.Cells["B" + _currRow].Value = _ws.Cells["D" + 6].Value;
                    _ws.Cells["C" + _currRow].Value = _ws.Cells["E" + 6].Value;

                    _currRow++;

                    foreach (GetRptRollingShareResult item in _lst.Where(q => q.wLineGrp != "" && q.wShareType == "OTHER").OrderBy(q => q.wShareGrp)) { //.OrderBy(q => q.wDate)

                        _ws.Cells["A" + _currRow].Value = item.wShareGrp;

                        _ws.Cells["B" + _currRow].Value = (double)(item.wMacauDailyRolling ?? 0) / _sBase;
                        _ws.Cells["B" + _currRow].Style.NumberFormat = "#,##0;-#,##0";
                        _ws.Cells["C" + _currRow].Value = (double)(item.wMacauMthRolling ?? 0) / _sBase;
                        _ws.Cells["C" + _currRow].Style.NumberFormat = "#,##0;-#,##0";

                        _currRow++;
                    }

                    _currRow++;
                    _ws.Cells["A" + _currRow].Value = Lang.txtSum;
                    _ws.Cells["A" + _currRow].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                    _ws.Cells["A" + _currRow].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                    _ws.Cells["A" + _currRow].Style.FillPattern.SetSolid(Color.LightGray);

                    _ws.Cells["B" + _currRow].Value = (double)(_lst.Where(q => q.wLineGrp != "" && q.wShareType == "OTHER").Sum(q => q.wMacauDailyRolling) ?? 0) / _sBase;
                    _ws.Cells["B" + _currRow].Style.NumberFormat = "#,##0;-#,##0";
                    _ws.Cells["B" + _currRow].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                    _ws.Cells["B" + _currRow].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                    _ws.Cells["B" + _currRow].Style.FillPattern.SetSolid(Color.LightGray);

                    _ws.Cells["C" + _currRow].Value = (double)(_lst.Where(q => q.wLineGrp != "" && q.wShareType == "OTHER").Sum(q => q.wMacauMthRolling) ?? 0) / _sBase;
                    _ws.Cells["C" + _currRow].Style.NumberFormat = "#,##0;-#,##0";
                    _ws.Cells["C" + _currRow].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                    _ws.Cells["C" + _currRow].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                    _ws.Cells["C" + _currRow].Style.FillPattern.SetSolid(Color.LightGray);


                    //雜線
                    _currRow = _currRow + 2;
                    _ws.Cells["A" + _currRow].Value = Lang.txtOtherMixLineGrp;
                    _ws.Cells["A" + _currRow].Style.Font.Weight = ExcelFont.BoldWeight;
                    _currRow++;
                    _ws.Cells["A" + _currRow].Value = _ws.Cells["A" + 6].Value;
                    _ws.Cells["B" + _currRow].Value = _ws.Cells["D" + 6].Value;
                    _ws.Cells["C" + _currRow].Value = _ws.Cells["E" + 6].Value;

                    _currRow++;

                    foreach (GetRptRollingShareResult item in _lst.Where(q => q.wLineGrp != "" && q.wShareType == "OTHERMIX").OrderBy(q => q.wShareGrp)) { //.OrderBy(q => q.wDate)

                        _ws.Cells["A" + _currRow].Value = item.wShareGrp;

                        _ws.Cells["B" + _currRow].Value = (double)(item.wMacauDailyRolling ?? 0) / _sBase;
                        _ws.Cells["B" + _currRow].Style.NumberFormat = "#,##0;-#,##0";
                        _ws.Cells["C" + _currRow].Value = (double)(item.wMacauMthRolling ?? 0) / _sBase;
                        _ws.Cells["C" + _currRow].Style.NumberFormat = "#,##0;-#,##0";

                        _currRow++;
                    }

                    _currRow++;
                    _ws.Cells["A" + _currRow].Value = Lang.txtSum;
                    _ws.Cells["A" + _currRow].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                    _ws.Cells["A" + _currRow].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                    _ws.Cells["A" + _currRow].Style.FillPattern.SetSolid(Color.LightGray);

                    _ws.Cells["B" + _currRow].Value = (double)(_lst.Where(q => q.wLineGrp != "" && q.wShareType == "OTHERMIX").Sum(q => q.wMacauDailyRolling) ?? 0) / _sBase;
                    _ws.Cells["B" + _currRow].Style.NumberFormat = "#,##0;-#,##0";
                    _ws.Cells["B" + _currRow].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                    _ws.Cells["B" + _currRow].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                    _ws.Cells["B" + _currRow].Style.FillPattern.SetSolid(Color.LightGray);

                    _ws.Cells["C" + _currRow].Value = (double)(_lst.Where(q => q.wLineGrp != "" && q.wShareType == "OTHERMIX").Sum(q => q.wMacauMthRolling) ?? 0) / _sBase;
                    _ws.Cells["C" + _currRow].Style.NumberFormat = "#,##0;-#,##0";
                    _ws.Cells["C" + _currRow].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                    _ws.Cells["C" + _currRow].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                    _ws.Cells["C" + _currRow].Style.FillPattern.SetSolid(Color.LightGray);


                } else {
                    _ws.Cells["A" + _startRow.ToString()].Value = Lang.txtMsgNoRecord;
                }

                return ExportExcelStream(__excel);
            } catch (Exception ex) {
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }

            return __streamArr;
        }



        /// <summary>
        /// 2018年1月1日開始合併澳門及馬尼拉股,統一變為集團股東,  以下是未修改前的版本,
        /// </summary>
        /// <returns></returns>
        public byte[] MacauManilaRollingShare_ExportExcelReport() {
            int _sBase = 10000;

            if (__valCollect["pDate"] is string) pTDate = Utils.StringToDateTime(__valCollect["pDate"].ToString());
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();

            string _templatePath = __currDirectory + "ExcelTemplate\\AtRptRollingShareTemp.xlsx";
            ReportInfo _info = new ReportInfo();
            try {
                List<GetRptRollingShareResult> _lst = new List<GetRptRollingShareResult>();

                _lst = _info.GetRptRollingShare(pTDate, pLineGrp).ToList<GetRptRollingShareResult>();

                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _ws = __excel.Worksheets[0];
                _ws.PrintOptions.Portrait = false;
                //戶口開場資料查詢

                _ws.Cells["A1"].Value = pTDate.Value.ToString(ConstantString.STR_DATE) + Lang.rRollingDesc;
                _ws.Cells["L2"].Value = __compMainName;
                _ws.Cells["N2"].Value = DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATEMINUTE);

                int _startRow = 7;
                int _currRow = _startRow;


                if (_lst.Count() > 0) {
                    //澳門股東
                    foreach (GetRptRollingShareResult item in _lst.Where(q => q.wLineGrp == "" && (q.wShareType == "MIX" || q.wShareType == "MACAU")).OrderBy(q => q.wShareGrp)) { //.OrderBy(q => q.wDate)
                        if (item.wShareType == "MIX") {
                            _ws.Cells["A" + _currRow].Value = "*";
                        }
                        _ws.Cells["B" + _currRow].Value = item.wShareGrp;
                        _ws.Cells["C" + _currRow].Value = item.wAgentNo;
                        _ws.Cells["D" + _currRow].Value = item.wAgentCName;

                        _ws.Cells["E" + _currRow].Value = (double)(item.wMacauDailyRolling ?? 0) / _sBase;
                        _ws.Cells["E" + _currRow].Style.NumberFormat = "#,##0;-#,##0";
                        _ws.Cells["F" + _currRow].Value = (double)(item.wMacauMthRolling ?? 0) / _sBase;
                        _ws.Cells["F" + _currRow].Style.NumberFormat = "#,##0;-#,##0";
                        _ws.Cells["G" + _currRow].Value = (double)(item.wImportMthRolling ?? 0) / _sBase;
                        _ws.Cells["G" + _currRow].Style.NumberFormat = "#,##0;-#,##0";

                        _ws.Cells["H" + _currRow].Value = ((double)(item.wImportMthRolling ?? 0) + (double)(item.wMacauMthRolling ?? 0)) / _sBase;
                        _ws.Cells["H" + _currRow].Style.NumberFormat = "#,##0;-#,##0";

                        _ws.Cells["I" + _currRow].Value = item.wMacauMthMultiple;
                        if (Convert.ToDouble(item.wMacauMthMultiple) == 0) {
                            _ws.Cells["I" + _currRow].Style.FillPattern.SetSolid(ColorTranslator.FromHtml("#F2DCDB"));
                        } else if (Convert.ToDouble(item.wMacauMthMultiple) < 10) {
                            _ws.Cells["I" + _currRow].Style.Font.Color = Color.Red;
                        }

                        _ws.Cells["J" + _currRow].Value = (double)(item.wMacauShare ?? 0) / _sBase;
                        _ws.Cells["J" + _currRow].Style.NumberFormat = "#,##0;-#,##0";
                        _ws.Cells["K" + _currRow].Value = item.wMacauLstMthMultiple;
                        if (Convert.ToDouble(item.wMacauLstMthMultiple) == 0) {
                            _ws.Cells["K" + _currRow].Style.FillPattern.SetSolid(ColorTranslator.FromHtml("#F2DCDB"));
                        } else if (Convert.ToDouble(item.wMacauLstMthMultiple) < 10) {
                            _ws.Cells["K" + _currRow].Style.Font.Color = Color.Red;
                        }
                        _ws.Cells["L" + _currRow].Value = item.wMacauLstMthRanking ?? 0;
                        //if ((item.wMacauLstMthRanking ?? 0) > 100) {
                        //    _ws.Cells["L" + _currRow].Style.Font.Color = Color.Red;
                        //}
                        _ws.Cells["M" + _currRow].Value = item.wMacauLstTwoMthMultiple;

                        if (Convert.ToDouble(item.wMacauLstTwoMthMultiple) == 0) {
                            _ws.Cells["M" + _currRow].Style.FillPattern.SetSolid(ColorTranslator.FromHtml("#F2DCDB"));
                        } else if (Convert.ToDouble(item.wMacauLstTwoMthMultiple) < 10) {
                            _ws.Cells["M" + _currRow].Style.Font.Color = Color.Red;
                        }

                        _ws.Cells["N" + _currRow].Value = item.wMacauLstTwoMthRanking ?? 0;

                        ////OP#15915  股東轉碼報表加入欄位 20180307
                        _ws.Cells["O" + _currRow].Value = item.wOrgDividendsRate;
                        _ws.Cells["O" + _currRow].Style.NumberFormat = "##0.00%";

                        _ws.Cells["P" + _currRow].Value = item.wDividendsRate;
                        _ws.Cells["P" + _currRow].Style.NumberFormat = "##0.00%";

                        _ws.Cells["Q" + _currRow].Value = item.wExtraBonusRate;
                        _ws.Cells["Q" + _currRow].Style.NumberFormat = "##0.00%";

                        _ws.Cells["R" + _currRow].Value = item.wRealDividendsRate;
                        _ws.Cells["R" + _currRow].Style.NumberFormat = "##0.00%";

                        _ws.Cells["S" + _currRow].Value = item.wMacauLstYearMthMultiple;
                        //if ((item.wMacauLstTwoMthRanking ?? 0) > 100) {
                        //    _ws.Cells["N" + _currRow].Style.Font.Color = Color.Red;
                        //}

                        _currRow++;
                    }

                    _currRow++;
                    _ws.Cells["D" + _currRow].Value = Lang.txtSum;
                    _ws.Cells["D" + _currRow].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                    _ws.Cells["D" + _currRow].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                    _ws.Cells["D" + _currRow].Style.FillPattern.SetSolid(Color.LightGray);

                    _ws.Cells["E" + _currRow].Value = (double)(_lst.Where(q => q.wLineGrp == "" && (q.wShareType == "MIX" || q.wShareType == "MACAU")).Sum(q => q.wMacauDailyRolling) ?? 0) / _sBase;
                    _ws.Cells["E" + _currRow].Style.NumberFormat = "#,##0;-#,##0";
                    _ws.Cells["E" + _currRow].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                    _ws.Cells["E" + _currRow].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                    _ws.Cells["E" + _currRow].Style.FillPattern.SetSolid(Color.LightGray);

                    _ws.Cells["F" + _currRow].Value = (double)(_lst.Where(q => q.wLineGrp == "" && (q.wShareType == "MIX" || q.wShareType == "MACAU")).Sum(q => q.wMacauMthRolling) ?? 0) / _sBase;
                    _ws.Cells["F" + _currRow].Style.NumberFormat = "#,##0;-#,##0";
                    _ws.Cells["F" + _currRow].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                    _ws.Cells["F" + _currRow].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                    _ws.Cells["F" + _currRow].Style.FillPattern.SetSolid(Color.LightGray);

                    _ws.Cells["G" + _currRow].Value = (double)(_lst.Where(q => q.wLineGrp == "" && (q.wShareType == "MIX" || q.wShareType == "MACAU")).Sum(q => q.wImportMthRolling) ?? 0) / _sBase;
                    _ws.Cells["G" + _currRow].Style.NumberFormat = "#,##0;-#,##0";
                    _ws.Cells["G" + _currRow].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                    _ws.Cells["G" + _currRow].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                    _ws.Cells["G" + _currRow].Style.FillPattern.SetSolid(Color.LightGray);

                    _ws.Cells["H" + _currRow].Value = ((double)(_lst.Where(q => q.wLineGrp == "" && (q.wShareType == "MIX" || q.wShareType == "MACAU")).Sum(q => q.wImportMthRolling) ?? 0) + (double)(_lst.Where(q => q.wLineGrp == "" && (q.wShareType == "MIX" || q.wShareType == "MACAU")).Sum(q => q.wMacauMthRolling) ?? 0)) / _sBase;
                    _ws.Cells["H" + _currRow].Style.NumberFormat = "#,##0;-#,##0";
                    _ws.Cells["H" + _currRow].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                    _ws.Cells["H" + _currRow].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                    _ws.Cells["H" + _currRow].Style.FillPattern.SetSolid(Color.LightGray);

                    _ws.Cells["I" + _currRow].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                    _ws.Cells["I" + _currRow].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                    _ws.Cells["I" + _currRow].Style.FillPattern.SetSolid(Color.LightGray);

                    _ws.Cells["J" + _currRow].Value = (double)(_lst.Where(q => q.wLineGrp == "" && (q.wShareType == "MIX" || q.wShareType == "MACAU")).Sum(q => q.wMacauShare) ?? 0) / _sBase;
                    _ws.Cells["J" + _currRow].Style.NumberFormat = "#,##0;-#,##0";
                    _ws.Cells["J" + _currRow].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                    _ws.Cells["J" + _currRow].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                    _ws.Cells["J" + _currRow].Style.FillPattern.SetSolid(Color.LightGray);
                    _currRow = _currRow + 2;


                    //馬尼拉股東
                    _ws.Cells["A" + _currRow].Value = Lang.txtManila + Lang.global_txtShare;
                    _ws.Cells["A" + _currRow].Style.Font.Weight = ExcelFont.BoldWeight;
                    _currRow++;
                    _ws.Cells["A" + _currRow].Value = _ws.Cells["A" + 6].Value;
                    _ws.Cells["B" + _currRow].Value = _ws.Cells["B" + 6].Value;
                    _ws.Cells["C" + _currRow].Value = _ws.Cells["C" + 6].Value;
                    _ws.Cells["D" + _currRow].Value = _ws.Cells["D" + 6].Value;
                    _ws.Cells["E" + _currRow].Value = _ws.Cells["E" + 6].Value;
                    _ws.Cells["F" + _currRow].Value = _ws.Cells["F" + 6].Value;
                    _ws.Cells["G" + _currRow].Value = _ws.Cells["I" + 6].Value;
                    _ws.Cells["H" + _currRow].Value = _ws.Cells["J" + 6].Value;
                    _ws.Cells["I" + _currRow].Value = _ws.Cells["K" + 6].Value;
                    _ws.Cells["J" + _currRow].Value = _ws.Cells["L" + 6].Value;
                    _ws.Cells["K" + _currRow].Value = _ws.Cells["M" + 6].Value;
                    _ws.Cells["L" + _currRow].Value = _ws.Cells["N" + 6].Value;
                    _ws.Cells["M" + _currRow].Value = _ws.Cells["O" + 6].Value;

                    _currRow++;

                    foreach (GetRptRollingShareResult item in _lst.Where(q => q.wLineGrp == "" && (q.wShareType == "MIX" || q.wShareType == "MANLIA")).OrderBy(q => q.wShareGrp)) { //.OrderBy(q => q.wDate)
                        if (item.wShareType == "MIX") {
                            _ws.Cells["A" + _currRow].Value = "*";
                        }
                        _ws.Cells["B" + _currRow].Value = item.wShareGrp;
                        _ws.Cells["C" + _currRow].Value = item.wAgentNo;
                        _ws.Cells["D" + _currRow].Value = item.wAgentCName;

                        _ws.Cells["E" + _currRow].Value = (double)(item.wManilaDailyRolling ?? 0) / _sBase;
                        _ws.Cells["E" + _currRow].Style.NumberFormat = "#,##0;-#,##0";
                        _ws.Cells["F" + _currRow].Value = (double)(item.wManilaMthRolling ?? 0) / _sBase;
                        _ws.Cells["F" + _currRow].Style.NumberFormat = "#,##0;-#,##0";

                        _ws.Cells["G" + _currRow].Value = item.wManilaMthMultiple;

                        if (Convert.ToDouble(item.wManilaMthMultiple) == 0) {
                            _ws.Cells["G" + _currRow].Style.FillPattern.SetSolid(ColorTranslator.FromHtml("#F2DCDB"));
                        } else if (Convert.ToDouble(item.wManilaMthMultiple) < 6) {
                            _ws.Cells["G" + _currRow].Style.Font.Color = Color.Red;
                        }
                        _ws.Cells["H" + _currRow].Value = (double)(item.wManilaShare ?? 0) / _sBase;
                        _ws.Cells["H" + _currRow].Style.NumberFormat = "#,##0;-#,##0";
                        _ws.Cells["I" + _currRow].Value = item.wManilaLstMthMultiple;
                        if (Convert.ToDouble(item.wManilaLstMthMultiple) == 0) {
                            _ws.Cells["I" + _currRow].Style.FillPattern.SetSolid(ColorTranslator.FromHtml("#F2DCDB"));
                        } else if (Convert.ToDouble(item.wManilaLstMthMultiple) < 6) {
                            _ws.Cells["I" + _currRow].Style.Font.Color = Color.Red;
                        }
                        _ws.Cells["J" + _currRow].Value = item.wManilaLstMthRanking ?? 0;
                        //if ((item.wManilaLstMthRanking ?? 0) > 100) {
                        //    _ws.Cells["J" + _currRow].Style.Font.Color = Color.Red;
                        //}
                        _ws.Cells["K" + _currRow].Value = item.wManilaLstTwoMthMultiple;
                        if (Convert.ToDouble(item.wManilaLstTwoMthMultiple) == 0) {
                            _ws.Cells["K" + _currRow].Style.FillPattern.SetSolid(ColorTranslator.FromHtml("#F2DCDB"));
                        } else if (Convert.ToDouble(item.wManilaLstTwoMthMultiple) < 6) {
                            _ws.Cells["K" + _currRow].Style.Font.Color = Color.Red;
                        }

                        _ws.Cells["L" + _currRow].Value = item.wManilaLstTwoMthRanking ?? 0;
                        _ws.Cells["M" + _currRow].Value = item.wManilaLstYearMthMultiple;
                        //if ((item.wManilaLstTwoMthRanking ?? 0) > 100) {
                        //    _ws.Cells["L" + _currRow].Style.Font.Color = Color.Red;
                        //}

                        _currRow++;
                    }

                    _currRow++;
                    _ws.Cells["D" + _currRow].Value = Lang.txtSum;
                    _ws.Cells["D" + _currRow].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                    _ws.Cells["D" + _currRow].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                    _ws.Cells["D" + _currRow].Style.FillPattern.SetSolid(Color.LightGray);

                    _ws.Cells["E" + _currRow].Value = (double)(_lst.Where(q => q.wLineGrp == "" && (q.wShareType == "MIX" || q.wShareType == "MANLIA")).Sum(q => q.wManilaDailyRolling) ?? 0) / _sBase;
                    _ws.Cells["E" + _currRow].Style.NumberFormat = "#,##0;-#,##0";
                    _ws.Cells["E" + _currRow].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                    _ws.Cells["E" + _currRow].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                    _ws.Cells["E" + _currRow].Style.FillPattern.SetSolid(Color.LightGray);

                    _ws.Cells["F" + _currRow].Value = (double)(_lst.Where(q => q.wLineGrp == "" && (q.wShareType == "MIX" || q.wShareType == "MANLIA")).Sum(q => q.wManilaMthRolling) ?? 0) / _sBase;
                    _ws.Cells["F" + _currRow].Style.NumberFormat = "#,##0;-#,##0";
                    _ws.Cells["F" + _currRow].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                    _ws.Cells["F" + _currRow].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                    _ws.Cells["F" + _currRow].Style.FillPattern.SetSolid(Color.LightGray);


                    _ws.Cells["G" + _currRow].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                    _ws.Cells["G" + _currRow].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                    _ws.Cells["G" + _currRow].Style.FillPattern.SetSolid(Color.LightGray);

                    _ws.Cells["H" + _currRow].Value = (double)(_lst.Where(q => q.wLineGrp == "" && (q.wShareType == "MIX" || q.wShareType == "MANLIA")).Sum(q => q.wManilaShare) ?? 0) / _sBase;
                    _ws.Cells["H" + _currRow].Style.NumberFormat = "#,##0;-#,##0";
                    _ws.Cells["H" + _currRow].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                    _ws.Cells["H" + _currRow].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                    _ws.Cells["H" + _currRow].Style.FillPattern.SetSolid(Color.LightGray);


                    //外線
                    _currRow = _currRow + 2;
                    _ws.Cells["A" + _currRow].Value = Lang.txtOtherLineGrp;
                    _ws.Cells["A" + _currRow].Style.Font.Weight = ExcelFont.BoldWeight;
                    _currRow++;
                    _ws.Cells["A" + _currRow].Value = _ws.Cells["B" + 6].Value;
                    _ws.Cells["B" + _currRow].Value = _ws.Cells["E" + 6].Value;
                    _ws.Cells["C" + _currRow].Value = _ws.Cells["F" + 6].Value;

                    _currRow++;

                    foreach (GetRptRollingShareResult item in _lst.Where(q => q.wLineGrp != "" && q.wShareType == "OTHER").OrderBy(q => q.wShareGrp)) { //.OrderBy(q => q.wDate)

                        _ws.Cells["A" + _currRow].Value = item.wShareGrp;

                        _ws.Cells["B" + _currRow].Value = (double)(item.wMacauDailyRolling ?? 0) / _sBase;
                        _ws.Cells["B" + _currRow].Style.NumberFormat = "#,##0;-#,##0";
                        _ws.Cells["C" + _currRow].Value = (double)(item.wMacauMthRolling ?? 0) / _sBase;
                        _ws.Cells["C" + _currRow].Style.NumberFormat = "#,##0;-#,##0";

                        _currRow++;
                    }

                    _currRow++;
                    _ws.Cells["A" + _currRow].Value = Lang.txtSum;
                    _ws.Cells["A" + _currRow].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                    _ws.Cells["A" + _currRow].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                    _ws.Cells["A" + _currRow].Style.FillPattern.SetSolid(Color.LightGray);

                    _ws.Cells["B" + _currRow].Value = (double)(_lst.Where(q => q.wLineGrp != "" && q.wShareType == "OTHER").Sum(q => q.wMacauDailyRolling) ?? 0) / _sBase;
                    _ws.Cells["B" + _currRow].Style.NumberFormat = "#,##0;-#,##0";
                    _ws.Cells["B" + _currRow].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                    _ws.Cells["B" + _currRow].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                    _ws.Cells["B" + _currRow].Style.FillPattern.SetSolid(Color.LightGray);

                    _ws.Cells["C" + _currRow].Value = (double)(_lst.Where(q => q.wLineGrp != "" && q.wShareType == "OTHER").Sum(q => q.wMacauMthRolling) ?? 0) / _sBase;
                    _ws.Cells["C" + _currRow].Style.NumberFormat = "#,##0;-#,##0";
                    _ws.Cells["C" + _currRow].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                    _ws.Cells["C" + _currRow].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                    _ws.Cells["C" + _currRow].Style.FillPattern.SetSolid(Color.LightGray);


                    //雜線
                    _currRow = _currRow + 2;
                    _ws.Cells["A" + _currRow].Value = Lang.txtOtherMixLineGrp;
                    _ws.Cells["A" + _currRow].Style.Font.Weight = ExcelFont.BoldWeight;
                    _currRow++;
                    _ws.Cells["A" + _currRow].Value = _ws.Cells["B" + 6].Value;
                    _ws.Cells["B" + _currRow].Value = _ws.Cells["E" + 6].Value;
                    _ws.Cells["C" + _currRow].Value = _ws.Cells["F" + 6].Value;

                    _currRow++;

                    foreach (GetRptRollingShareResult item in _lst.Where(q => q.wLineGrp != "" && q.wShareType == "OTHERMIX").OrderBy(q => q.wShareGrp)) { //.OrderBy(q => q.wDate)

                        _ws.Cells["A" + _currRow].Value = item.wShareGrp;

                        _ws.Cells["B" + _currRow].Value = (double)(item.wMacauDailyRolling ?? 0) / _sBase;
                        _ws.Cells["B" + _currRow].Style.NumberFormat = "#,##0;-#,##0";
                        _ws.Cells["C" + _currRow].Value = (double)(item.wMacauMthRolling ?? 0) / _sBase;
                        _ws.Cells["C" + _currRow].Style.NumberFormat = "#,##0;-#,##0";

                        _currRow++;
                    }

                    _currRow++;
                    _ws.Cells["A" + _currRow].Value = Lang.txtSum;
                    _ws.Cells["A" + _currRow].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                    _ws.Cells["A" + _currRow].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                    _ws.Cells["A" + _currRow].Style.FillPattern.SetSolid(Color.LightGray);

                    _ws.Cells["B" + _currRow].Value = (double)(_lst.Where(q => q.wLineGrp != "" && q.wShareType == "OTHERMIX").Sum(q => q.wMacauDailyRolling) ?? 0) / _sBase;
                    _ws.Cells["B" + _currRow].Style.NumberFormat = "#,##0;-#,##0";
                    _ws.Cells["B" + _currRow].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                    _ws.Cells["B" + _currRow].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                    _ws.Cells["B" + _currRow].Style.FillPattern.SetSolid(Color.LightGray);

                    _ws.Cells["C" + _currRow].Value = (double)(_lst.Where(q => q.wLineGrp != "" && q.wShareType == "OTHERMIX").Sum(q => q.wMacauMthRolling) ?? 0) / _sBase;
                    _ws.Cells["C" + _currRow].Style.NumberFormat = "#,##0;-#,##0";
                    _ws.Cells["C" + _currRow].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                    _ws.Cells["C" + _currRow].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                    _ws.Cells["C" + _currRow].Style.FillPattern.SetSolid(Color.LightGray);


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
