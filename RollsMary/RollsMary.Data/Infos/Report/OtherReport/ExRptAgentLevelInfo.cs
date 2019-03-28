using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Linq;

namespace RollsMary.Data.Infos.Report
{

    /// <summary>
    /// 63. 戶口身份級別報表
    /// Export63RptAgentInfo
    /// </summary>
    public class ExRptAgentLevelInfo : BaseExcelReport, IExcelReport
    {
        public ExRptAgentLevelInfo(NameValueCollection valCollect)
        {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport()
        {
            string ckBoxStatus = String.Empty;
            string pStoreNegative = String.Empty;

            if (__valCollect["pFDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pFDate"].ToString());
            if (__valCollect["pTDate"] is string) pTDate = Utils.StringToDateTime(__valCollect["pTDate"].ToString());
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pIncludeAll"] is string) ckBoxStatus = __valCollect["pIncludeAll"].ToString();
            if (__valCollect["pCompNo"] is string) int.TryParse(__valCollect["pCompNo"].ToString(), out pCompNo);
            if (__valCollect["pIncludeInactiveAccount"] is string) pIncludeInactiveAccount = __valCollect["pIncludeInactiveAccount"].ToString();

            if (pFDate == null || pTDate == null)
                return __streamArr; ;

            try {
                ReportInfo _info = new ReportInfo();
                // List<spqGetAgentInfoResult> _agentLst = _info.GetAgentInfo(pFDate, pTDate, pLineGrp);
                List<GetRptAgentLevelInfoResult> _agentLevelInfoLst = _info.GetRptAgentLevelInfo(pFDate, pTDate, pLineGrp, pAgentCodeIn, ckBoxStatus, pCompNo, pIncludeInactiveAccount);

                string _templatePath = __currDirectory + "ExcelTemplate\\RptAgentLevelInfo.xlsx"; //  Server.MapPath("~/ExcelTemplate/RptAgentInfo.xlsx");
                __excel = ExcelFile.Load(_templatePath);

                ExcelWorksheet _ws = __excel.Worksheets[0];
                //戶口資料表
                _ws.Cells["A1"].Value = __compGroupName + Lang.typeRAGENTLEVELINFORPT_Report;
                _ws.Cells["A2"].Value += Lang.txtFr + " " + ((pFDate == null) ? Lang.txtPreliminary : pFDate.Value.ToString(ConstantString.STR_DATE)) + " " + Lang.global_txtTo + " " + ((pTDate == null) ? Lang.txtLatest : pTDate.Value.ToString(ConstantString.STR_DATE));
                _ws.Cells["A3"].Value += " " + __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);
                _ws.Cells["K3"].Value = __compMainName;
                _ws.Cells["K2"].Value = pCompNo == 0 ? Lang.CompanyGroup : _agentLevelInfoLst.Select(a => a.wCompanyCName).FirstOrDefault();

                int _startRow = 5;

                if (_agentLevelInfoLst.Count() > 0) {
                    int _rowNum = _startRow;
                    string _rowNumStr = _rowNum.ToString();
                    foreach (var _i in _agentLevelInfoLst) {
                        // _ws.Cells["A" + _rowNumStr].Value = item.wDate.ToString(ConstantString.STR_DATE);
                        _ws.Cells["A" + _rowNumStr].Value = _i.wCreateDate.GetValueOrDefault().ToString(ConstantString.STR_DATE);
                        _ws.Cells["B" + _rowNumStr].Value = _i.wCompanyCName;
                        _ws.Cells["C" + _rowNumStr].Value = _i.wAgentCodeIn;
                        _ws.Cells["D" + _rowNumStr].Value = _i.wAgentCode_Display;
                        _ws.Cells["E" + _rowNumStr].Value = _i.wCName;
                        _ws.Cells["F" + _rowNumStr].Value = _i.wProvince;
                        _ws.Cells["G" + _rowNumStr].Value = _i.wAccountTypeTitle;
                        _ws.Cells["H" + _rowNumStr].Value = _i.wIsShare;
                        _ws.Cells["I" + _rowNumStr].Value = _i.wIsShareInt;
                        _ws.Cells["J" + _rowNumStr].Value = _i.wIsDirectCreditAcc;
                        _ws.Cells["K" + _rowNumStr].Value = _i.wIsRoveAmt;
                        _ws.Cells["L" + _rowNumStr].Value = _i.wMarketLevelTypeTitle;
                        _ws.Cells["M" + _rowNumStr].Value = _i.wAgentType;

                        //_ws.Cells["F" + _rowNumStr].Value = _i.wMthInterestAmt / Utils.AmtBase();
                        //_ws.Cells["F" + _rowNumStr].Style.NumberFormat = "#,##0.0###;-#,##0.0###";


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
