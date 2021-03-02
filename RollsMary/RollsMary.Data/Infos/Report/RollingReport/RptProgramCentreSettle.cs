using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.SUNERP.ReportContext;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Linq;

namespace RollsMary.Data.Infos.Report.Rolling {
    class RptProgramCentreSettle : BaseExcelReport, IExcelReport {

        public RptProgramCentreSettle(NameValueCollection valCollect) {
            __valCollect = valCollect;
        }


        public byte[] ExportExcelReport() {
            DateTime? pSettleFDate = null;
            DateTime? pSettleTDate = null;

            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pAgentID"] is string) pAgentCode = __valCollect["pAgentID"].ToString();
            if (__valCollect["pSettleFDate"] is string) pSettleFDate = Utils.StringToDateTime(__valCollect["pSettleFDate"].ToString());
            if (__valCollect["pSettleTDate"] is string) pSettleTDate = Utils.StringToDateTime(__valCollect["pSettleTDate"].ToString());
            if (__valCollect["pRefNo"] is string) pRefNo = __valCollect["pRefNo"].ToString();
            //if (__valCollect["pAgentCName"] is string) pAgentCName = __valCollect["pAgentCName"].ToString();


            __reportName = Lang.typePROGRAMCENTRESETTLERPT_Report;
            string _templatePath = __currDirectory + "ExcelTemplate\\RptProgramCentreSettle.xlsx"; //  Server.MapPath("~/ExcelTemplate/RptWinLossReward.xlsx");


            try {
                ReportInfo _info = new ReportInfo();

                List<GetRptProgramCentreSettleResult> ProgramCentreSettleData = _info.GetRptProgramCentreSettle(pRefNo, pFDate, pTDate, pSettleFDate, pSettleTDate, pAgentCodeIn);

                __excel = ExcelFile.Load(_templatePath);

                ExcelWorksheet _ws = __excel.Worksheets[0];
                ////戶口資料表
                //_ws.Cells["A1"].Value = Lang.typeRAGENTTYPERPT_Report;
                //_ws.Cells["B2"].Value = (String.IsNullOrEmpty(pAgentID)) ? Lang.btnSelAll : (pAgentID + "(" + pAgentCName + ")");
                //_ws.Cells["B3"].Value = pYearMth;
                //_ws.Cells["I3"].Value = pNumOfMonth;

                //_ws.Cells["B1"].Value = DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss");
                int _startRow = 4;

                if (ProgramCentreSettleData.Count > 0) {
                    int _rowNum = _startRow;
                    string _rowNumStr = _rowNum.ToString();
                    foreach (var _i in ProgramCentreSettleData) {
                        _ws.Cells["A" + _rowNumStr].Value = _i.RefNo;
                        _ws.Cells["B" + _rowNumStr].Value = _i.StartDate;
                        _ws.Cells["C" + _rowNumStr].Value = _i.SettleDate;
                        _ws.Cells["D" + _rowNumStr].Value = _i.AgentCode;
                        _ws.Cells["E" + _rowNumStr].Style.NumberFormat = "_(* #,##0.00###_);_(* (#,##0.0###);_(* -_);_(@_)";
                        _ws.Cells["E" + _rowNumStr].Value = _i.RollingAmt / 10000;
                        _ws.Cells["F" + _rowNumStr].Style.NumberFormat = "_(* #,##0.00###_);_(* (#,##0.0###);_(* -_);_(@_)";
                        _ws.Cells["F" + _rowNumStr].Value = _i.CommRate;
                        _ws.Cells["G" + _rowNumStr].Style.NumberFormat = "_(* #,##0.00###_);_(* (#,##0.0###);_(* -_);_(@_)";
                        _ws.Cells["G" + _rowNumStr].Value = _i.CommAmtHKD;
                        _ws.Cells["H" + _rowNumStr].Style.NumberFormat = "_(* #,##0.00###_);_(* (#,##0.0###);_(* -_);_(@_)";
                        _ws.Cells["H" + _rowNumStr].Value = _i.RewardsAmtHKD;
                        _ws.Cells["I" + _rowNumStr].Style.NumberFormat = "_(* #,##0.00###_);_(* (#,##0.0###);_(* -_);_(@_)";
                        _ws.Cells["I" + _rowNumStr].Value = _i.ExpAmtHKD / 10000;
                        _ws.Cells["J" + _rowNumStr].Style.NumberFormat = "_(* #,##0.00###_);_(* (#,##0.0###);_(* -_);_(@_)";
                        _ws.Cells["J" + _rowNumStr].Value = _i.ExpFreeAmtHKD;
                        _ws.Cells["K" + _rowNumStr].Style.NumberFormat = "_(* #,##0.00###_);_(* (#,##0.0###);_(* -_);_(@_)";
                        _ws.Cells["K" + _rowNumStr].Value = _i.NetRewardsAmtHKD / 10000;

                        _ws.Cells["M" + _rowNumStr].Value = _i.ReferrerCode;
                        _ws.Cells["N" + _rowNumStr].Style.NumberFormat = "_(* #,##0.00###_);_(* (#,##0.0###);_(* -_);_(@_)";
                        _ws.Cells["N" + _rowNumStr].Value = _i.ReferrerCommRate;
                        _ws.Cells["O" + _rowNumStr].Style.NumberFormat = "_(* #,##0.00###_);_(* (#,##0.0###);_(* -_);_(@_)";
                        _ws.Cells["O" + _rowNumStr].Value = _i.ReferrerCommAmtHKD;
                        _rowNum++;
                        _rowNumStr = _rowNum.ToString();
                    }

                    ////AutoFit
                    //int _columnCount = _ws.CalculateMaxUsedColumns();
                    //for (int i = 0; i < _columnCount; i++)
                    //    _ws.Columns[i].AutoFit(1, _ws.Rows[1], _ws.Rows[_ws.Rows.Count - 1]);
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
