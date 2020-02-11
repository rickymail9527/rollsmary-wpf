using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Linq;

namespace RollsMary.Data.Infos.Report {

    /// <summary>
    /// 63. 戶口資料表
    /// Export63RptAgentInfo
    /// </summary>
    public class ExRptAgentInfo : BaseExcelReport, IExcelReport {

        public ExRptAgentInfo(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
            string ckBoxStatus = String.Empty;
            string pStoreNegative = String.Empty;

            if (__valCollect["pFDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pFDate"].ToString());
            if (__valCollect["pTDate"] is string) pTDate = Utils.StringToDateTime(__valCollect["pTDate"].ToString());
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pIncludeAll"] is string) ckBoxStatus = __valCollect["pIncludeAll"].ToString();
            if (__valCollect["pStoreNegative"] is string) pStoreNegative = __valCollect["pStoreNegative"].ToString();
            if (__valCollect["pIncludeInactiveAccount"] is string) pIncludeInactiveAccount = __valCollect["pIncludeInactiveAccount"].ToString();


            if (pFDate == null || pTDate == null)
                return __streamArr; ;

            try {
                ReportInfo _info = new ReportInfo();
                // List<spqGetAgentInfoResult> _agentLst = _info.GetAgentInfo(pFDate, pTDate, pLineGrp);
                List<GetRptAgentInfoResult> _agentLst = _info.GetAgentInfo(pFDate, pTDate, pLineGrp, pAgentCodeIn, ckBoxStatus, pStoreNegative, pIncludeInactiveAccount);

                string _templatePath = __currDirectory + "ExcelTemplate\\RptAgentInfo.xlsx"; //  Server.MapPath("~/ExcelTemplate/RptAgentInfo.xlsx");
                __excel = ExcelFile.Load(_templatePath);

                ExcelWorksheet _ws = __excel.Worksheets[0];
                //戶口資料表
                _ws.Cells["A1"].Value = __compGroupName + Lang.typeRAGENTINFORPT_Report;
                _ws.Cells["A2"].Value += Lang.txtFr + " " + ((pFDate == null) ? Lang.txtPreliminary : pFDate.Value.ToString(ConstantString.STR_DATE)) + " " + Lang.global_txtTo + " " + ((pTDate == null) ? Lang.txtLatest : pTDate.Value.ToString(ConstantString.STR_DATE));
                _ws.Cells["A3"].Value += " " + __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);
                _ws.Cells["I3"].Value = __compMainName;

                int _startRow = 5;

                if (_agentLst.Count() > 0) {
                    int _rowNum = _startRow;
                    string _rowNumStr = _rowNum.ToString();
                    foreach (var _i in _agentLst) {
                        // _ws.Cells["A" + _rowNumStr].Value = item.wDate.ToString(ConstantString.STR_DATE);
                        _ws.Cells["A" + _rowNumStr].Value = _i.wShareCode;
                        _ws.Cells["B" + _rowNumStr].Value = _i.wShareName;
                        _ws.Cells["C" + _rowNumStr].Value = _i.wAgentCode_Display;
                        _ws.Cells["D" + _rowNumStr].Value = _i.wCName;
                        //_ws.Cells["E" + _rowNumStr].Value = _i.wTel;
                        //_ws.Cells["F" + _rowNumStr].Value = _i.wIDNo;
                        //_ws.Cells["G" + _rowNumStr].Value = _i.companyName;
                        _ws.Cells["G" + _rowNumStr].Value = _i.wCageCName;
                        _ws.Cells["H" + _rowNumStr].Value = _i.wLvlAgentCode_Display + " " + _i.wLvlCName;
                        _ws.Cells["I" + _rowNumStr].Value = _i.CreateDate;
                        _ws.Cells["J" + _rowNumStr].Value = _i.ShareJoinDate;
                        _ws.Cells["K" + _rowNumStr].Value = _i.wchineseName;
                        _ws.Cells["L" + _rowNumStr].Value = _i.wEName;
                        _ws.Cells["M" + _rowNumStr].Value = _i.wNickName;
                        _ws.Cells["N" + _rowNumStr].Value = _i.wSex;
                        _ws.Cells["O" + _rowNumStr].Value = _i.countryName;
                        _ws.Cells["P" + _rowNumStr].Value = _i.wLang1;
                        _ws.Cells["Q" + _rowNumStr].Value = _i.wAccountType;
                        _ws.Cells["R" + _rowNumStr].Value = _i.wProvince;
                        _ws.Cells["S" + _rowNumStr].Value = _i.AgStatus;
                        _ws.Cells["T" + _rowNumStr].Value = _i.BirthDate;
                        //_ws.Cells["U" + _rowNumStr].Value = _i.wAddress;
                        //_ws.Cells["V" + _rowNumStr].Value = _i.wTelSMS;
                        //_ws.Cells["W" + _rowNumStr].Value = _i.wTelSMS_IOU;
                        //_ws.Cells["X" + _rowNumStr].Value = _i.wTelSMS_Roll;
                        //_ws.Cells["Y" + _rowNumStr].Value = _i.wTelSMS_Exp;
                        _ws.Cells["Z" + _rowNumStr].Style.NumberFormat = "#,##0.0###;-#,##0.0###";
                        if (_i.wStoreNegative.ToString() == "Y")
                            _ws.Cells["Z" + _rowNumStr].Value = _i.wStoreNegativeAmt / Utils.AmtBase();
                        else if (_i.wStoreNegative.ToString() == "N")
                            _ws.Cells["Z" + _rowNumStr].Value = null;
                        _ws.Cells["AA" + _rowNumStr].Value = _i.wGroupRemark;
                        _ws.Cells["AB" + _rowNumStr].Value = _i.wIsDirectCreditAcc;

                        _ws.Cells["AC" + _rowNumStr].Value = _i.wAgentLevel;
                        _ws.Cells["AD" + _rowNumStr].Style.NumberFormat = "#,##0.0###;-#,##0.0###";
                        _ws.Cells["AD" + _rowNumStr].Value = _i.wCreditAmt / Utils.AmtBase();
                        _ws.Cells["AE" + _rowNumStr].Style.NumberFormat = "#,##0.0###;-#,##0.0###";
                        _ws.Cells["AE" + _rowNumStr].Value = _i.wInAmt / Utils.AmtBase();
                        _ws.Cells["AF" + _rowNumStr].Value = _i.wAgentType;

                        _rowNum++;
                        _rowNumStr = _rowNum.ToString();
                    }
                    //Remove column if show non-negative is selected, also center the title
                    if (pStoreNegative == "N") {
                        _ws.Columns["Z"].Delete();
                        CellRange _cr = _ws.Cells.GetSubrange("A1", "Z1");
                        _cr.Merged = true;
                        _cr.Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                    }

                    //AutoFit
                    int _columnCount = _ws.CalculateMaxUsedColumns();
                    for (int i = 0; i < _columnCount; i++)
                        _ws.Columns[i].AutoFit(1, _ws.Rows[1], _ws.Rows[_ws.Rows.Count - 1]);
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
