using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Drawing;
using System.Linq;

namespace RollsMary.Data.Infos.Report {
    public class ExRptSharedItem : BaseExcelReport, IExcelReport {
        public ExRptSharedItem(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {

            //int _tenThousand = 10000;

            if (__valCollect["pYearMth"] is string) pYearMth = __valCollect["pYearMth"].ToString();
            if (__valCollect["pLocationGrp"] is string) pLocationGrp = __valCollect["pLocationGrp"].ToString();
            string _locationGrpCName = "";

            string _templatePath = __currDirectory + "ExcelTemplate\\RptAccountingSharedItem.xlsx";


            try {


                ReportInfo _info = new ReportInfo();

                if (string.IsNullOrEmpty(pLocationGrp)) {
                    _locationGrpCName = Lang.global_txtAll;
                }
                else {
                    _locationGrpCName = _info.GetRptFnLocationGrpCName(pLocationGrp);
                }

                List<GetRptAccountingSharedItemResult> Lst = new List<GetRptAccountingSharedItemResult>();

                Lst = _info.GetRptAccountingSharedItem(pYearMth, pLocationGrp);
                //Lst.Where(x => x.wType == 3).ToList().foreach (x => XlsLoadOptions) {

                //}



                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _ws = __excel.Worksheets[0];



                //Set report info 
                _ws.Cells["A1"].Value = Lang.typeRACCOUNTINGSHAREDITEM_Report;
                _ws.Cells["B2"].Value += pYearMth;
                _ws.Cells["B3"].Value += _locationGrpCName;
                _ws.Cells["J2"].Value += __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);
                _ws.Cells["J3"].Value = __compMainName;

                //Set start row
                int _startRow = 7;

                //Init data 
                var _uo = Lst.Where(x => x.wType == 1 && x.wItemCd == "UO").Select(x => x.wAmt.Value).FirstOrDefault();
                ///var _uo = Lst.Where(x => x.wType == 1 && x.wItemCd == "UO").Select(x => x.wAmt.Value).FirstOrDefault() ?? 0M;
                var _starMoonTravel = Lst.Where(x => x.wType == 1 && x.wItemCd == "STARMOONTRAVEL").Select(x => x.wAmt.Value).FirstOrDefault();
                var _energyTravel = Lst.Where(x => x.wType == 1 && x.wItemCd == "ENERGYTRAVEL").Select(x => x.wAmt.Value).FirstOrDefault();
                var _newMacTravel = Lst.Where(x => x.wType == 1 && x.wItemCd == "NEWMACTRAVEL").Select(x => x.wAmt.Value).FirstOrDefault();
                var _citsTravel = Lst.Where(x => x.wType == 1 && x.wItemCd == "CITSTRAVEL").Select(x => x.wAmt.Value).FirstOrDefault();
                var _houMeiTravel = Lst.Where(x => x.wType == 1 && x.wItemCd == "HOUMEITRAVEL").Select(x => x.wAmt.Value).FirstOrDefault();
                var _eglTravel = Lst.Where(x => x.wType == 1 && x.wItemCd == "EGLTRAVEL").Select(x => x.wAmt.Value).FirstOrDefault();
                var _consumerBag = Lst.Where(x => x.wType == 1 && x.wItemCd == "CONSUMERBAG").Select(x => x.wAmt.Value).FirstOrDefault();
                var _expiredM = Lst.Where(x => x.wType == 1 && x.wItemCd == "EXPIREDM").Select(x => x.wAmt.Value).FirstOrDefault();
                var _group_Business_Dev_Wage = Lst.Where(x => x.wType == 1 && x.wItemCd == "GROUP_BUSINESS_DEV_WAGE").Select(x => x.wAmt.Value).FirstOrDefault();
                var _travelProfit = Lst.Where(x => x.wType == 1 && x.wItemCd == "TRAVELPROFIT").Select(x => x.wAmt.Value).FirstOrDefault();
                var _commAdj = Lst.Where(x => x.wType == 1 && x.wItemCd == "COMMADJ").Select(x => x.wAmt.Value).FirstOrDefault();
                var _expCard = Lst.Where(x => x.wType == 1 && x.wItemCd == "EXPCARD").Select(x => x.wAmt.Value).FirstOrDefault();
                var _bfRoomExp = Lst.Where(x => x.wType == 1 && x.wItemCd == "BFROOMEXP").Select(x => x.wAmt.Value).FirstOrDefault();

                decimal _cage_Expdiscount = Lst.Where(x => x.wType == 2 && x.wItemCd == "CAGE_EXPDISCOUNT").Select(x => x.wAmt.Value).FirstOrDefault();
                decimal _rollingPlayValue = Lst.Where(x => x.wType == 3).Sum(x => x.wAmt.Value);


                if (Lst != null && !Lst.Count.Equals(0)) {
                    List<GetRptAccountingSharedItemResult> _dataLst = Lst.Where(x => x.wType.Value == 3).OrderBy(x => x.wSeqNo).ToList();

                    _ws.Cells["S" + 5].Value = _cage_Expdiscount;

                    _ws.Cells["A" + 6].Value = _uo;
                    _ws.Cells["B" + 6].Value = _starMoonTravel;
                    _ws.Cells["C" + 6].Value = _energyTravel;
                    _ws.Cells["D" + 6].Value = _newMacTravel;
                    _ws.Cells["E" + 6].Value = _citsTravel;
                    _ws.Cells["F" + 6].Value = _houMeiTravel;
                    _ws.Cells["G" + 6].Value = _eglTravel;
                    _ws.Cells["H" + 6].Value = _consumerBag;
                    _ws.Cells["I" + 6].Value = _expiredM;
                    _ws.Cells["J" + 6].Value = _group_Business_Dev_Wage;
                    _ws.Cells["K" + 6].Value = _travelProfit;
                    _ws.Cells["L" + 6].Value = _commAdj;
                    _ws.Cells["M" + 6].Value = _expCard;
                    _ws.Cells["N" + 6].Value = _bfRoomExp;

                    foreach (GetRptAccountingSharedItemResult rowVal in _dataLst) {
                        var percentage = rowVal.wAmt / _rollingPlayValue;

                        _ws.Cells["A" + _startRow].Value = _uo * percentage;
                        _ws.Cells["B" + _startRow].Value = _starMoonTravel * percentage;
                        _ws.Cells["C" + _startRow].Value = _energyTravel * percentage;
                        _ws.Cells["D" + _startRow].Value = _newMacTravel * percentage;
                        _ws.Cells["E" + _startRow].Value = _citsTravel * percentage;
                        _ws.Cells["F" + _startRow].Value = _houMeiTravel * percentage;
                        _ws.Cells["G" + _startRow].Value = _eglTravel * percentage;
                        _ws.Cells["H" + _startRow].Value = _consumerBag * percentage;
                        _ws.Cells["I" + _startRow].Value = _expiredM * percentage;
                        _ws.Cells["J" + _startRow].Value = _group_Business_Dev_Wage * percentage;
                        _ws.Cells["K" + _startRow].Value = _travelProfit * percentage;
                        _ws.Cells["L" + _startRow].Value = _commAdj * percentage;
                        _ws.Cells["M" + _startRow].Value = _expCard * percentage;
                        _ws.Cells["N" + _startRow].Value = _bfRoomExp * percentage;
                        _ws.Cells["O" + _startRow].Value = _info.GetCompany(Int32.Parse(rowVal.wItemCd)).wCName;
                        _ws.Cells["P" + _startRow].Value = percentage;
                        // Method GetThousand(Value) not value/1000 is value/10000
                        //_ws.Cells["Q" + _startRow].Value = GetThousand(rowVal.wAmt.Value);
                        _ws.Cells["Q" + _startRow].Value = rowVal.wAmt.Value / 10000;

                        _ws.Cells["S" + _startRow].Value = _cage_Expdiscount * percentage;
                        _startRow++;
                        _startRow++;
                    }
                    // Method GetThousand(Value) not value/1000 is value/10000
                    //_ws.Cells["R" + _startRow].Value = GetThousand(rctValue);
                    _ws.Cells["R" + _startRow].Value = _rollingPlayValue / 10000;
                    _ws.Cells["R" + _startRow].Style.FillPattern.SetPattern(FillPatternStyle.Solid, Color.FromArgb(255, 255, 153), Color.FromArgb(255, 255, 153));
                    _ws.Cells["S" + _startRow].Value = "此數用作計分配各館之總R數";



                }
                else {
                    _ws.Cells["A" + 5].Value = Lang.txtMsgNoRecord;
                }

                return ExportExcelStream(__excel);
            }
            catch (Exception ex) {
                //Response.Write(ex.Message);
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }

            return __streamArr;
        }
    }
}
