using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Drawing;
using System.Linq;
using System.Text.RegularExpressions;

namespace RollsMary.Data.Infos.Report
{
    public class ExRptPointTransferReport : BaseExcelReport, IExcelReport
    {
        public ExRptPointTransferReport(NameValueCollection valCollect)
        {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport()
        {

            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pAgentCName"] is string) pAgentCName = __valCollect["pAgentCName"].ToString();
            //2018-06-15 14:57 FIX 月息&即出積分調配報表 Bug  3.無論我選擇哪個週期，數據顯示一樣
            if (__valCollect["pYearMth"] is string) pYearMth = __valCollect["pYearMth"].ToString();
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            if (__valCollect["pLocationGrp"] is string) pLocationGrp = __valCollect["pLocationGrp"].ToString();

            string _Path = __currDirectory + "ExcelTemplate\\RptPointTransfer.xlsx";
            string _locationGrp = pLocationGrp;
            try
            {
                ReportInfo _info = new ReportInfo();
                List<GetRptPointTransferResult> _pointTransfer = _info.GetRptPointTransfer(pYearMth, pAgentCodeIn, pLineGrp, pLocationGrp);
                //List<GetRptPointTransferResult> _pointTransfer = _info.GetRptPointTransfer("201510", "", "", "");

                List<GetRptMonthlyIntDtlSumResult> _pointTransfer_GetRptMonthlyIntDtl = _info.GetRptMonthlyIntDtlSum(pYearMth, pAgentCodeIn, pLineGrp, pLocationGrp);
                //List <GetRptMonthlyIntDtlSumResult> _pointTransfer_GetRptMonthlyIntDtl = _info.GetRptMonthlyIntDtlSum("201802", "", "", "");

                foreach (GetRptMonthlyIntDtlSumResult _data in _pointTransfer_GetRptMonthlyIntDtl)
                {
                    GetRptPointTransferResult _PointTransferData = new GetRptPointTransferResult();
                    _PointTransferData.wRowNum = _data.wRowNum;
                    _PointTransferData.wIsTotal = _data.wIsTotal;
                    _PointTransferData.wType = _data.wType;
                    _PointTransferData.wAgentCodeIn = _data.wAgentCodeIn;
                    _PointTransferData.wAgentCName = _data.wAgentCName;
                    _PointTransferData.wAgentNo = _data.wAgentNo;

                    _PointTransferData.wRpt_ManilaToMacau_Point_HKD = _data.wRpt_ManilaToMacau_Point_HKD;
                    _PointTransferData.wRpt_ManilaToMacau_Point_PHP = _data.wRpt_ManilaToMacau_Point_PHP;
                    _PointTransferData.wRpt_ManilaToMacau_Point_TWD = _data.wRpt_ManilaToMacau_Point_TWD;
                    _PointTransferData.wRpt_ManilaToMacau_Point_CNY = _data.wRpt_ManilaToMacau_Point_CNY;
                    _PointTransferData.wRpt_ManilaToViet_Point_HKD = _data.wRpt_ManilaToViet_Point_HKD;
                    _PointTransferData.wRpt_ManilaToViet_Point_PHP = _data.wRpt_ManilaToViet_Point_PHP;
                    _PointTransferData.wRpt_ManilaToViet_Point_TWD = _data.wRpt_ManilaToViet_Point_TWD;
                    _PointTransferData.wRpt_ManilaToViet_Point_CNY = _data.wRpt_ManilaToViet_Point_CNY;
                    _PointTransferData.wRpt_ManilaToAustralia_Point_HKD = _data.wRpt_ManilaToAustralia_Point_HKD;
                    _PointTransferData.wRpt_ManilaToAustralia_Point_PHP = _data.wRpt_ManilaToAustralia_Point_PHP;
                    _PointTransferData.wRpt_ManilaToAustralia_Point_TWD = _data.wRpt_ManilaToAustralia_Point_TWD;
                    _PointTransferData.wRpt_ManilaToAustralia_Point_CNY = _data.wRpt_ManilaToAustralia_Point_CNY;
                    _PointTransferData.wRpt_ManilaToKorea_Point_HKD = _data.wRpt_ManilaToKorea_Point_HKD;
                    _PointTransferData.wRpt_ManilaToKorea_Point_PHP = _data.wRpt_ManilaToKorea_Point_PHP;
                    _PointTransferData.wRpt_ManilaToKorea_Point_TWD = _data.wRpt_ManilaToKorea_Point_TWD;
                    _PointTransferData.wRpt_ManilaToKorea_Point_CNY = _data.wRpt_ManilaToKorea_Point_CNY;

                    _PointTransferData.wRpt_ManilaToCambodia_Point_HKD = _data.wRpt_ManilaToCambodia_Point_HKD;
                    _PointTransferData.wRpt_ManilaToCambodia_Point_PHP = _data.wRpt_ManilaToCambodia_Point_PHP;
                    _PointTransferData.wRpt_ManilaToCambodia_Point_TWD = _data.wRpt_ManilaToCambodia_Point_TWD;
                    _PointTransferData.wRpt_ManilaToCambodia_Point_CNY = _data.wRpt_ManilaToCambodia_Point_CNY;

                    _PointTransferData.wRpt_MacauToManila_Point_HKD = _data.wRpt_MacauToManila_Point_HKD;
                    _PointTransferData.wRpt_MacauToManila_Point_CNY = _data.wRpt_MacauToManila_Point_CNY;
                    _PointTransferData.wRpt_MacauToVietnam_Point_HKD = _data.wRpt_MacauToVietnam_Point_HKD;
                    _PointTransferData.wRpt_MacauToVietnam_Point_CNY = _data.wRpt_MacauToVietnam_Point_CNY;
                    _PointTransferData.wRpt_MacauToAustralia_Point_HKD = _data.wRpt_MacauToAustralia_Point_HKD;
                    _PointTransferData.wRpt_MacauToAustralia_Point_CNY = _data.wRpt_MacauToAustralia_Point_CNY;
                    _PointTransferData.wRpt_MacauToKorea_Point_HKD = _data.wRpt_MacauToKorea_Point_HKD;
                    _PointTransferData.wRpt_MacauToKorea_Point_CNY = _data.wRpt_MacauToKorea_Point_CNY;
                    _PointTransferData.wRpt_MacauToCambodia_Point_HKD = _data.wRpt_MacauToCambodia_Point_HKD;
                    _PointTransferData.wRpt_MacauToCambodia_Point_CNY = _data.wRpt_MacauToCambodia_Point_CNY;
                    _PointTransferData.wRpt_VietnamToMacau_Point_HKD = _data.wRpt_VietnamToMacau_Point_HKD;
                    _PointTransferData.wRpt_VietnamToMacau_Point_CNY = _data.wRpt_VietnamToMacau_Point_CNY;
                    _PointTransferData.wRpt_VietnamToManila_Point_HKD = _data.wRpt_VietnamToManila_Point_HKD;
                    _PointTransferData.wRpt_VietnamToManila_Point_CNY = _data.wRpt_VietnamToManila_Point_CNY;
                    _PointTransferData.wRpt_VietnamToAustralia_Point_HKD = _data.wRpt_VietnamToAustralia_Point_HKD;
                    _PointTransferData.wRpt_VietnamToAustralia_Point_CNY = _data.wRpt_VietnamToAustralia_Point_CNY;
                    _PointTransferData.wRpt_VietnamToKorea_Point_HKD = _data.wRpt_VietnamToKorea_Point_HKD;
                    _PointTransferData.wRpt_VietnamToKorea_Point_CNY = _data.wRpt_VietnamToKorea_Point_CNY;
                    _PointTransferData.wRpt_VietnamToCambodia_Point_HKD = _data.wRpt_VietnamToCambodia_Point_HKD;
                    _PointTransferData.wRpt_VietnamToCambodia_Point_CNY = _data.wRpt_VietnamToCambodia_Point_CNY;
                    _PointTransferData.wRpt_AustraliaToMacau_Point_HKD = _data.wRpt_AustraliaToMacau_Point_HKD;
                    _PointTransferData.wRpt_AustraliaToMacau_Point_CNY = _data.wRpt_AustraliaToMacau_Point_CNY;
                    _PointTransferData.wRpt_AustraliaToMacau_Point_AUD = _data.wRpt_AustraliaToMacau_Point_AUD;
                    _PointTransferData.wRpt_AustraliaToManila_Point_HKD = _data.wRpt_AustraliaToManila_Point_HKD;
                    _PointTransferData.wRpt_AustraliaToManila_Point_CNY = _data.wRpt_AustraliaToManila_Point_CNY;
                    _PointTransferData.wRpt_AustraliaToManila_Point_AUD = _data.wRpt_AustraliaToManila_Point_AUD;
                    _PointTransferData.wRpt_AustraliaToVietnam_Point_HKD = _data.wRpt_AustraliaToVietnam_Point_HKD;
                    _PointTransferData.wRpt_AustraliaToVietnam_Point_CNY = _data.wRpt_AustraliaToVietnam_Point_CNY;
                    _PointTransferData.wRpt_AustraliaToVietnam_Point_AUD = _data.wRpt_AustraliaToVietnam_Point_AUD;
                    _PointTransferData.wRpt_AustraliaToKorea_Point_HKD = _data.wRpt_AustraliaToKorea_Point_HKD;
                    _PointTransferData.wRpt_AustraliaToKorea_Point_CNY = _data.wRpt_AustraliaToKorea_Point_CNY;
                    _PointTransferData.wRpt_AustraliaToKorea_Point_AUD = _data.wRpt_AustraliaToKorea_Point_AUD;
                    _PointTransferData.wRpt_AustraliaToCambodia_Point_HKD = _data.wRpt_AustraliaToCambodia_Point_HKD;
                    _PointTransferData.wRpt_AustraliaToCambodia_Point_CNY = _data.wRpt_AustraliaToCambodia_Point_CNY;
                    _PointTransferData.wRpt_AustraliaToCambodia_Point_AUD = _data.wRpt_AustraliaToCambodia_Point_AUD;
                    _PointTransferData.wRpt_CambodiaToMacau_Point_HKD = _data.wRpt_CambodiaToMacau_Point_HKD;
                    _PointTransferData.wRpt_CambodiaToMacau_Point_CNY = _data.wRpt_CambodiaToMacau_Point_CNY;
                    _PointTransferData.wRpt_CambodiaToMacau_Point_USD = _data.wRpt_CambodiaToMacau_Point_USD;
                    _PointTransferData.wRpt_CambodiaToManila_Point_HKD = _data.wRpt_CambodiaToManila_Point_HKD;
                    _PointTransferData.wRpt_CambodiaToManila_Point_CNY = _data.wRpt_CambodiaToManila_Point_CNY;
                    _PointTransferData.wRpt_CambodiaToManila_Point_USD = _data.wRpt_CambodiaToManila_Point_USD;
                    _PointTransferData.wRpt_CambodiaToVietnam_Point_HKD = _data.wRpt_CambodiaToVietnam_Point_HKD;
                    _PointTransferData.wRpt_CambodiaToVietnam_Point_CNY = _data.wRpt_CambodiaToVietnam_Point_CNY;
                    _PointTransferData.wRpt_CambodiaToVietnam_Point_USD = _data.wRpt_CambodiaToVietnam_Point_USD;
                    _PointTransferData.wRpt_CambodiaToKorea_Point_HKD = _data.wRpt_CambodiaToKorea_Point_HKD;
                    _PointTransferData.wRpt_CambodiaToKorea_Point_CNY = _data.wRpt_CambodiaToKorea_Point_CNY;
                    _PointTransferData.wRpt_CambodiaToKorea_Point_USD = _data.wRpt_CambodiaToKorea_Point_USD;
                    _PointTransferData.wRpt_CambodiaToAustralia_Point_HKD = _data.wRpt_CambodiaToAustralia_Point_HKD;
                    _PointTransferData.wRpt_CambodiaToAustralia_Point_CNY = _data.wRpt_CambodiaToAustralia_Point_CNY;
                    _PointTransferData.wRpt_CambodiaToAustralia_Point_USD = _data.wRpt_CambodiaToAustralia_Point_USD;

                    _pointTransfer.Add(_PointTransferData);
                }

                Dictionary<string, List<GetRptPointTransferResult>> _dicList = GetDicListByType(_pointTransfer);

                __excel.LoadXlsx(_Path, XlsxOptions.None);
                ExcelWorksheet _tempWs = __excel.Worksheets[0];
                //loop for add sheets
                _tempWs.Cells["A1"].Value = __compGroupName + Lang.typePOINTTRANSFERRPT_Report;
                _tempWs.Cells["B3"].Value = pYearMth;
                _tempWs.Cells["BM3"].Value = __compMainName;
                _tempWs.Cells["BM4"].Value = DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATEMINUTE);

                int _startRow = 7;

                //if (_pointTransfer != null && _pointTransfer.Where(r => r.wIsTotal == 0).Count() > 0)
                //{
                    foreach (KeyValuePair<string, List<GetRptPointTransferResult>> _itemLst in _dicList)
                    {
                        int _rowNum = _startRow;
                        string _currRow = _rowNum.ToString();
                        ExcelWorksheet _ws = __excel.Worksheets.AddCopy(_itemLst.Key, _tempWs);
                        _ws.Cells["A1"].Value = __compGroupName + _itemLst.Key + Lang.txtReport;
                        List<GetRptPointTransferResult> _lst = _itemLst.Value;
                        if (_lst != null && _lst.Where(r => r.wIsTotal == 0).Count() > 0)
                        {
                            foreach (GetRptPointTransferResult item in _lst.OrderBy(o => o.wIsTotal))
                            {
                                if (item.wIsTotal == 1)
                                {
                                    _rowNum++;
                                    _currRow = _rowNum.ToString();

                                    //string borderCells = "C,D,E,F,G,H,I,J,K,L,M,N,O,P,Q,R,S,T,U,V,W,X,Y,Z,AA,AB,AC,AD,AE,AF,AG,AH,AI,AJ,AK,AL,AM,AN,AO,AP";
                                    string borderCells = "C,D,E,F,G,H,I,J,K,L,M,N,O,P,Q,R,S,T,U,V,W,X,Y,Z,AA,AB,AC,AD,AE,AF,AG,AH,AI,AJ,AK,AL,AM,AN,AO,AP,AQ,AR,AS,AT,AU,AV,AW,AX,AY,AZ,BA,BB,BC,BD,BE,BF,BG,BH,BI,BJ,BK,BL,BM,BN,BO";
                                    foreach (string charV in Regex.Split(borderCells, ","))
                                    {
                                        _ws.Cells[charV + _currRow].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                                    }
                                    _ws.Cells["C" + (_rowNum - 1)].Style.Borders.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);

                                }

                                _ws.Cells["A" + _currRow].Value = item.wAgentNo;
                                _ws.Cells["B" + _currRow].Value = item.wIsTotal == 0 ? item.wAgentCName : Lang.txtTotal;
                                _ws.Cells["B" + _currRow].Style.Borders.SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Thin);

                                //馬尼拉匯出積分至澳門
                                _ws.Cells["C" + _currRow].Value = item.wRpt_ManilaToMacau_Point_HKD;
                                _ws.Cells["D" + _currRow].Value = item.wRpt_ManilaToMacau_Point_PHP;
                                _ws.Cells["E" + _currRow].Value = item.wRpt_ManilaToMacau_Point_TWD;
                                _ws.Cells["F" + _currRow].Value = item.wRpt_ManilaToMacau_Point_CNY;

                                //馬尼拉匯出積分至越南
                                _ws.Cells["G" + _currRow].Value = item.wRpt_ManilaToViet_Point_HKD;
                                _ws.Cells["H" + _currRow].Value = item.wRpt_ManilaToViet_Point_PHP;
                                _ws.Cells["I" + _currRow].Value = item.wRpt_ManilaToViet_Point_TWD;
                                _ws.Cells["J" + _currRow].Value = item.wRpt_ManilaToViet_Point_CNY;

                                //馬尼拉匯出積分至澳洲
                                _ws.Cells["K" + _currRow].Value = item.wRpt_ManilaToAustralia_Point_HKD;
                                _ws.Cells["L" + _currRow].Value = item.wRpt_ManilaToAustralia_Point_PHP;
                                _ws.Cells["M" + _currRow].Value = item.wRpt_ManilaToAustralia_Point_TWD;
                                _ws.Cells["N" + _currRow].Value = item.wRpt_ManilaToAustralia_Point_CNY;

                                //馬尼拉匯出積分至韓國
                                _ws.Cells["O" + _currRow].Value = item.wRpt_ManilaToKorea_Point_HKD;
                                _ws.Cells["P" + _currRow].Value = item.wRpt_ManilaToKorea_Point_PHP;
                                _ws.Cells["Q" + _currRow].Value = item.wRpt_ManilaToKorea_Point_TWD;
                                _ws.Cells["R" + _currRow].Value = item.wRpt_ManilaToKorea_Point_CNY;

                                //馬尼拉匯出積分至柬埔寨  //20180302
                                _ws.Cells["S" + _currRow].Value = item.wRpt_ManilaToCambodia_Point_HKD;
                                _ws.Cells["T" + _currRow].Value = item.wRpt_ManilaToCambodia_Point_PHP;
                                _ws.Cells["U" + _currRow].Value = item.wRpt_ManilaToCambodia_Point_TWD;
                                _ws.Cells["V" + _currRow].Value = item.wRpt_ManilaToCambodia_Point_CNY;

                                //澳門匯出積分至馬尼拉	
                                _ws.Cells["W" + _currRow].Value = item.wRpt_MacauToManila_Point_HKD;
                                _ws.Cells["X" + _currRow].Value = item.wRpt_MacauToManila_Point_CNY;

                                //澳門匯出積分至越南	
                                _ws.Cells["Y" + _currRow].Value = item.wRpt_MacauToVietnam_Point_HKD;
                                _ws.Cells["Z" + _currRow].Value = item.wRpt_MacauToVietnam_Point_CNY;

                                //澳門匯出積分至澳洲	
                                _ws.Cells["AA" + _currRow].Value = item.wRpt_MacauToAustralia_Point_HKD;
                                _ws.Cells["AB" + _currRow].Value = item.wRpt_MacauToAustralia_Point_CNY;

                                //澳門匯出積分至韓國	
                                _ws.Cells["AC" + _currRow].Value = item.wRpt_MacauToKorea_Point_HKD;
                                _ws.Cells["AD" + _currRow].Value = item.wRpt_MacauToKorea_Point_CNY;

                                //澳門匯出積分至柬埔寨 20180302
                                _ws.Cells["AE" + _currRow].Value = item.wRpt_MacauToCambodia_Point_HKD;
                                _ws.Cells["AF" + _currRow].Value = item.wRpt_MacauToCambodia_Point_CNY;

                                //越南匯出積分至澳門	
                                _ws.Cells["AG" + _currRow].Value = item.wRpt_VietnamToMacau_Point_HKD;
                                _ws.Cells["AH" + _currRow].Value = item.wRpt_VietnamToMacau_Point_CNY;

                                //越南匯出積分至馬尼拉	
                                _ws.Cells["AI" + _currRow].Value = item.wRpt_VietnamToManila_Point_HKD;
                                _ws.Cells["AJ" + _currRow].Value = item.wRpt_VietnamToManila_Point_CNY;

                                //越南匯出積分至澳洲	
                                _ws.Cells["AK" + _currRow].Value = item.wRpt_VietnamToAustralia_Point_HKD;
                                _ws.Cells["AL" + _currRow].Value = item.wRpt_VietnamToAustralia_Point_CNY;

                                //越南匯出積分至韓國	
                                _ws.Cells["AM" + _currRow].Value = item.wRpt_VietnamToKorea_Point_HKD;
                                _ws.Cells["AN" + _currRow].Value = item.wRpt_VietnamToKorea_Point_CNY;

                                //越南匯出積分至柬埔寨	20180302
                                _ws.Cells["AO" + _currRow].Value = item.wRpt_VietnamToCambodia_Point_HKD;
                                _ws.Cells["AP" + _currRow].Value = item.wRpt_VietnamToCambodia_Point_CNY;

                                //澳洲匯出積分至澳門	
                                _ws.Cells["AQ" + _currRow].Value = item.wRpt_AustraliaToMacau_Point_HKD;
                                _ws.Cells["AR" + _currRow].Value = item.wRpt_AustraliaToMacau_Point_CNY;
                                _ws.Cells["AS" + _currRow].Value = item.wRpt_AustraliaToMacau_Point_AUD;

                                //澳洲匯出積分至馬尼拉
                                _ws.Cells["AT" + _currRow].Value = item.wRpt_AustraliaToManila_Point_HKD;
                                _ws.Cells["AU" + _currRow].Value = item.wRpt_AustraliaToManila_Point_CNY;
                                _ws.Cells["AV" + _currRow].Value = item.wRpt_AustraliaToManila_Point_AUD;

                                //澳洲匯出積分至越南	
                                _ws.Cells["AW" + _currRow].Value = item.wRpt_AustraliaToVietnam_Point_HKD;
                                _ws.Cells["AX" + _currRow].Value = item.wRpt_AustraliaToVietnam_Point_CNY;
                                _ws.Cells["AY" + _currRow].Value = item.wRpt_AustraliaToVietnam_Point_AUD;

                                //澳洲匯出積分至韓國	
                                _ws.Cells["AZ" + _currRow].Value = item.wRpt_AustraliaToKorea_Point_HKD;
                                _ws.Cells["BA" + _currRow].Value = item.wRpt_AustraliaToKorea_Point_CNY;
                                _ws.Cells["BB" + _currRow].Value = item.wRpt_AustraliaToKorea_Point_AUD;

                                //澳洲匯出積分至柬埔寨 20180302
                                _ws.Cells["BC" + _currRow].Value = item.wRpt_AustraliaToCambodia_Point_HKD;
                                _ws.Cells["BD" + _currRow].Value = item.wRpt_AustraliaToCambodia_Point_CNY;
                                _ws.Cells["BE" + _currRow].Value = item.wRpt_AustraliaToCambodia_Point_AUD;

                                #region 柬埔寨匯出至.... 20180302
                                //柬埔寨匯出積分至澳門
                                _ws.Cells["BF" + _currRow].Value = item.wRpt_CambodiaToMacau_Point_HKD;
                                _ws.Cells["BG" + _currRow].Value = item.wRpt_CambodiaToMacau_Point_CNY;
                                _ws.Cells["BH" + _currRow].Value = item.wRpt_CambodiaToMacau_Point_USD;

                                //柬埔寨匯出積分至馬尼拉
                                _ws.Cells["BI" + _currRow].Value = item.wRpt_CambodiaToManila_Point_HKD;
                                _ws.Cells["BJ" + _currRow].Value = item.wRpt_CambodiaToManila_Point_CNY;
                                _ws.Cells["BK" + _currRow].Value = item.wRpt_CambodiaToManila_Point_USD;

                                //柬埔寨匯出積分至越南
                                _ws.Cells["BL" + _currRow].Value = item.wRpt_CambodiaToVietnam_Point_HKD;
                                _ws.Cells["BM" + _currRow].Value = item.wRpt_CambodiaToVietnam_Point_CNY;
                                _ws.Cells["BN" + _currRow].Value = item.wRpt_CambodiaToVietnam_Point_USD;

                                //柬埔寨匯出積分至澳洲
                                _ws.Cells["BO" + _currRow].Value = item.wRpt_CambodiaToAustralia_Point_HKD;
                                _ws.Cells["BP" + _currRow].Value = item.wRpt_CambodiaToAustralia_Point_CNY;
                                _ws.Cells["BQ" + _currRow].Value = item.wRpt_CambodiaToAustralia_Point_USD;
                                //柬埔寨匯出積分至韓國
                                _ws.Cells["BR" + _currRow].Value = item.wRpt_CambodiaToKorea_Point_HKD;
                                _ws.Cells["BS" + _currRow].Value = item.wRpt_CambodiaToKorea_Point_CNY;
                                _ws.Cells["BT" + _currRow].Value = item.wRpt_CambodiaToKorea_Point_USD;

                                #endregion

                                _rowNum++;
                                _currRow = _rowNum.ToString();
                            }
                        }
                        else
                        {
                            _ws.Cells["A" + _startRow.ToString()].Value = Lang.txtMsgNoRecord;
                        }
                    }
                    __excel.Worksheets[0].Delete();
                }
            //    else
            //    {
            //        _tempWs.Cells["A" + _startRow.ToString()].Value = Lang.txtMsgNoRecord;
            //    }

            //}
            catch (Exception ex)
            {
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }
            return ExportExcelStream(__excel);
        }



        private Dictionary<string, List<GetRptPointTransferResult>> GetDicListByType(List<GetRptPointTransferResult> list)
        {
            Dictionary<string, List<GetRptPointTransferResult>> _dict = new Dictionary<string, List<GetRptPointTransferResult>>();
            if (list != null || list.Count() > 0)
            {
                _dict.Add(Lang.txtInstantTransfer, list.Where(r => r.wType == "Q").OrderBy(o => o.wIsTotal).ToList());
                _dict.Add(Lang.txtMthInterestTrasnsfer, list.Where(r => r.wType == "M").OrderBy(o => o.wIsTotal).ToList());
            } else {
                _dict.Add(Lang.txtInstantTransfer, new List<GetRptPointTransferResult>());
                _dict.Add(Lang.txtMthInterestTrasnsfer, new List<GetRptPointTransferResult>());
            }
            return _dict;
        }

        //private Dictionary<string, List<GetRptMonthlyIntDtlSumResult>> GetDicListByType_GetRptMonthlyIntDtlSumResult(List<GetRptMonthlyIntDtlSumResult> list)
        //{
        //    Dictionary<string, List<GetRptMonthlyIntDtlSumResult>> _dict = new Dictionary<string, List<GetRptMonthlyIntDtlSumResult>>();
        //    if (list != null || list.Count() > 0)
        //    {
        //        _dict.Add(Lang.txtInstantTransfer, list.Where(r => r.wType == "Q").OrderBy(o => o.wIsTotal).ToList());
        //        _dict.Add(Lang.txtMthInterestTrasnsfer, list.Where(r => r.wType == "M").OrderBy(o => o.wIsTotal).ToList());
        //    }
        //    return _dict;

        //}


    }



}
