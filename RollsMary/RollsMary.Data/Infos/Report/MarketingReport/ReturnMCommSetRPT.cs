using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share.Global.Constants;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Drawing;

/// <summary>
/// 回M佣金報表
/// RETURNMCOMMSETRPT
/// </summary>
namespace RollsMary.Data.Infos.Report {
    public class ReturnMCommSetRPT : BaseExcelReport, IExcelReport {
        const int _startRowNum = 2;

        public ReturnMCommSetRPT(NameValueCollection valCollect) {
            __valCollect = valCollect;
            InitParam();
        }

        public byte[] ExportExcelReport() {
            string pYearMth = "";
            string pLineGrp = "";
            string pTeamRole = "";

            if (__valCollect["pYearMth"] is string) pYearMth = __valCollect["pYearMth"].ToString();
            if (__valCollect["pTeamRole"] is string) pTeamRole = __valCollect["pTeamRole"].ToString();


            string _templatePath = __currDirectory + "ExcelTemplate\\ReturnMCommSetRPT.xlsx"; // Server.MapPath("~/ExcelTemplate/RptIOUPenaltyPreview.xlsx");
            __excel = ExcelFile.Load(_templatePath);
            ReportInfo _info = new ReportInfo();

            try {
                List<GetRptReturnMCommResult> _Data = new List<GetRptReturnMCommResult>();
                _Data = _info.GetRptReturnMComm(pYearMth, pLineGrp, pTeamRole);

               // _Data = _info.GetRptReturnMComm("201510", "", "");


                int _excelSheet = 0;

                ExcelWorksheet _ws = __excel.Worksheets[_excelSheet];
                _excelSheet++;

                ////set header
                //string _mainCompanyStr = _info.GetRptFnCompaniesStrByCompNoByLang(String.Empty, String.Empty, __compMainNo, pLangCode);

                int _rowNum = _startRowNum;
                string _rowNumStr = _rowNum.ToString();

                //fill content
                foreach (GetRptReturnMCommResult item in _Data) {

                    _ws.Cells["A" + _rowNumStr].Value = item.wTeamName; //組別
                    _ws.Cells["B" + _rowNumStr].Value = item.wRole; //職位
                    _ws.Cells["C" + _rowNumStr].Value = item.wUsrCName; //MD員工
                    _ws.Cells["D" + _rowNumStr].Value = item.wCompCName; //廳名
                    _ws.Cells["E" + _rowNumStr].Value = item.wAgentCode_Display; //戶口
                    _ws.Cells["F" + _rowNumStr].Value = item.wAgentCName; //戶口名稱
                    _ws.Cells["G" + _rowNumStr].Value = item.wCustCName; //貸款人
                    _ws.Cells["H" + _rowNumStr].Value = item.wRefNo; //單編號
                    _ws.Cells["I" + _rowNumStr].Value = item.wCheckOutDateTime; //貸款日期
                    _ws.Cells["J" + _rowNumStr].Value = item.wYearMth; //貸款週期
                    _ws.Cells["K" + _rowNumStr].Value = item.wIOUType; //類型
                    _ws.Cells["L" + _rowNumStr].Value = item.wRollSource; //借貸來源
                    _ws.Cells["M" + _rowNumStr].Value = item.wIOUAmt; //貸款金額(萬)
                    _ws.Cells["N" + _rowNumStr].Value = item.wOutstandingAmt; //貸款餘額(萬)
                    _ws.Cells["O" + _rowNumStr].Value = item.wRtnAmt; //本月還款金額(萬)
                    _ws.Cells["P" + _rowNumStr].Value = item.wRtnComm; //回M佣金
                    //set border
                    _ws.Cells["A" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                    _ws.Cells["B" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                    _ws.Cells["C" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                    _ws.Cells["D" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                    _ws.Cells["E" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                    _ws.Cells["F" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                    _ws.Cells["G" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                    _ws.Cells["H" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                    _ws.Cells["I" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                    _ws.Cells["J" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                    _ws.Cells["K" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                    _ws.Cells["L" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                    _ws.Cells["M" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                    _ws.Cells["N" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                    _ws.Cells["O" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                    _ws.Cells["P" + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);

                    _rowNum++;
                    _rowNumStr = _rowNum.ToString();
                }

                _ws.Cells.GetSubrangeAbsolute((_rowNum + 2), 0, (_rowNum + 2), 8).Merged = true;
                _ws.Cells["A" + (_rowNum + 3).ToString()].Value = "*假設2018-03 每1萬有2蚊佣金; 2018-04每1萬有1蚊佣金";
                _ws.Cells["A" + (_rowNum + 3)].Style.Font.Color = System.Drawing.Color.Red;
                

                return ExportExcelStream(__excel);

            } catch (Exception ex) {
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }

            return __streamArr;

        }

        private string FormatAmount(decimal? pValue) {
            if (pValue != null && pValue != 0) {
                return (pValue.Value / 10000).ToString(ConstantString.STR_AMT_FORMAT_SHORT);
            }
            return "0";
        }
    }
}
