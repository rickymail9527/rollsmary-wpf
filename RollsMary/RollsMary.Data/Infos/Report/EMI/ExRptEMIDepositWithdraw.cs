using System;
using System.Collections.Specialized;
using System.Drawing;
using System.Linq;
using GemBox.Spreadsheet;
using RollsMary.Share.Resources;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;

namespace RollsMary.Data.Infos.Report {

    /// <summary>
    /// 60. 上/下數 > 場面管理
    ///  Export60RptAgentWinLoss
    /// </summary>
    public class ExRptEMIDepositWithdraw : BaseExcelReport, IExcelReport {

        public ExRptEMIDepositWithdraw(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
            string pUsrId = "";
            string pUsrCName = "";


            if (__valCollect["pUsrId"] is string) pUsrId = __valCollect["pUsrId"].ToString();
            if(__valCollect["pUsrCName"] is string) pUsrCName = __valCollect["pUsrCName"].ToString();
            if(__valCollect["pFDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pFDate"].ToString());
            if(__valCollect["pTDate"] is string) pTDate = Utils.StringToDateTime(__valCollect["pTDate"].ToString());
            if(__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();

            string _Path = __currDirectory + "ExcelTemplate\\RptEMIDepositWithdraw.xlsx";
            string _locationGrp = pLocationGrp;
            try {
                ReportInfo _info = new ReportInfo();
                var _expList = _info.GetRptEMIDepositWithdraw(pUsrId, pUsrCName, pFDate, pTDate,pLineGrp);

                __excel.LoadXlsx(_Path, XlsxOptions.None);
                ExcelWorksheet _ws = __excel.Worksheets[0];
                //loop for add sheets
                //_ws.Cells["A1"].Value = __compGroupName + Lang.typeREXPTRANDTLRPT_Report;
                _ws.Cells["B3"].Value = Lang.txtFr + " " + pFDate + " " + Lang.txtTo + " " + pTDate;

                _ws.Cells["J2"].Value = __compMainName;
                _ws.Cells["J3"].Value = DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATEMINUTE);

                int _startRow = 5;
                if(_expList != null && _expList.Count() > 0) {
                    if (pUsrId != "" || pUsrCName != "") _ws.Cells["B2"].Value = _expList.First().wCName;

                    int _rowNum = _startRow;
                    string _currRow = _rowNum.ToString();
                    foreach(var item in _expList) {

                        _ws.Cells["A" + _currRow].Value = item.wUsrId;
                        _ws.Cells["B" + _currRow].Value = item.wCName;
                        _ws.Cells["C" + _currRow].Value = item.wSex;
                        _ws.Cells["D" + _currRow].Value = item.wSMSTel;
                        _ws.Cells["E" + _currRow].Value = item.wBTMCardNo;

                        switch(item.wTranType) {
                            case "CS":
                                _ws.Cells["F" + _currRow].Value = Lang.ChipTranTranTypeCS;

                                switch(item.wType) {
                                    case "ChipTran":
                                        _ws.Cells["F" + _currRow].Value += Lang.global_txtTran;
                                        break;
                                    case "CapitalTran":
                                        _ws.Cells["F" + _currRow].Value += Lang.global_txtCapitalTranM;
                                        break;
                                }
                                break;
                            case "CR":
                                _ws.Cells["F" + _currRow].Value = Lang.ChipTranTranTypeCR;

                                switch (item.wType) {
                                    case "ChipTran":
                                        _ws.Cells["F" + _currRow].Value += Lang.global_txtTran;
                                        break;
                                    case "CapitalTran":
                                        _ws.Cells["F" + _currRow].Value += Lang.global_txtCapitalTranM;
                                        break;
                                }
                                break;
                        }

                        _ws.Cells["G" + _currRow].Value = Convert.ToDateTime(item.wDate).ToString(ConstantString.STR_DATE);
                       
                        _ws.Cells["H" + _currRow].Value = item.wAmount / Utils.AmtBase();
                        _ws.Cells["H" + _currRow].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                        _ws.Cells["H" + _currRow].Style.NumberFormat = "#,##0.0###;-#,##0.0###";

                        _ws.Cells["I" + _currRow].Value = item.wCompCName;
                        _ws.Cells["J" + _currRow].Value = item.wRemark;

                        _rowNum++;
                        _currRow = _rowNum.ToString();
                    }

                } else {
                    _ws.Cells["A" + _startRow.ToString()].Value = Lang.txtMsgNoRecord;
                }
                 
            } catch(Exception ex) {
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }
            return ExportExcelStream(__excel);
        }
    }
}