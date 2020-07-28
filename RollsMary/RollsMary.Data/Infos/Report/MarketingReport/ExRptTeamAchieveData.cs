using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Linq;
using GemBox.Spreadsheet;
using GemBox.Spreadsheet.Tables;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;

namespace RollsMary.Data.Infos.Report.MarketingReport {
    public class ExRptTeamAchieveData : BaseExcelReport, IExcelReport {
        /*
        * MDTEAMACHIEVEDATARPT
        * MD 組別管理業績數據報表
        */

        public ExRptTeamAchieveData(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        private string pUpdateUserRid = "";

        private const decimal TenK = 10000;

        public byte[] ExportExcelReport() {

            //  long pUsrRid = 0;
            // if (__valCollect["pUsrId"] is string) long.TryParse(__valCollect["pUsrId"].ToString(), out pUsrRid);
            if (__valCollect["pYearMth"] is string) pYearMth = __valCollect["pYearMth"].ToString();
            if (__valCollect["pUpdateUserRid"] is string) pUpdateUserRid = __valCollect["pUpdateUserRid"].ToString();

            try {
                ReportInfo _info = new ReportInfo();
                List<GetMDAgentList_MDD_V2Result> _DataSet = _info.GetMDAgentList_MDD_V2(pUpdateUserRid, null, null, pYearMth, "", "LEADER", 0, ' ', 1, 99999999);

                string isMask = StaticSysInfo.mSysTable.Where(a => a.wItemCode == "MDREPORT_MASK_AGENTNAME").Select(a => a.wValue).FirstOrDefault();

                string _templatePath = __currDirectory + "ExcelTemplate\\RptTeamAchieveData.xlsx";
                __excel = ExcelFile.Load(_templatePath);

                ExcelWorksheet _ws = __excel.Worksheets[0];
                _ws.Name = DateTime.UtcNow.AddHours(8).ToString("yyyyMMdd");

                int _startRow = 2;
                int _rowNum = _startRow;
                string _rowNumStr = _rowNum.ToString();

                if (_DataSet.Count() > 0) {

                    foreach (var _i in _DataSet) {
                        _ws.Cells["A" + _rowNumStr].Value = _i.wAgentCode_Display;
                        _ws.Cells["B" + _rowNumStr].Value = _i.wAgentCode_Old;
                        _ws.Cells["C" + _rowNumStr].Value = isMask == "Y" ? "***" : _i.wCName;
                        _ws.Cells["D" + _rowNumStr].Value = isMask == "Y" ? "***" : _i.wNickName;
                        _ws.Cells["E" + _rowNumStr].Value = _i.wAgentLevel;
                        _ws.Cells["F" + _rowNumStr].Value = isMask == "Y" ? "***" : _i.wMDBossCName;
                        _ws.Cells["G" + _rowNumStr].Value = isMask == "Y" ? "***" : _i.wMDBossNickName;
                        _ws.Cells["H" + _rowNumStr].Value = _i.wAgentType;
                        _ws.Cells["I" + _rowNumStr].Value = _i.wReasonStr;
                        _ws.Cells["I" + _rowNumStr].Style.WrapText = false;
                        _ws.Cells["J" + _rowNumStr].Value = _i.wReason;
                        _ws.Cells["K" + _rowNumStr].Value = _i.wContactDate == null ? "" : _i.wContactDate.Value.ToString(ConstantString.STR_DATE);
                        _ws.Cells["L" + _rowNumStr].Value = _i.wSex;
                        _ws.Cells["M" + _rowNumStr].Value = _i.wLang1;
                        _ws.Cells["N" + _rowNumStr].Value = _i.wPlace;
                        //_ws.Cells["N" + _rowNumStr].Value = _i.wBirthDate == null ? "" : _i.wBirthDate.Value.ToString(ConstantString.STR_DATE);
                        _ws.Cells["O" + _rowNumStr].Value = _i.wAge;
                        _ws.Cells["P" + _rowNumStr].Value = _i.wCreateDate == null ? "" : _i.wCreateDate.Value.ToString(ConstantString.STR_DATE);
                        _ws.Cells["Q" + _rowNumStr].Value = _i.wCreditDate == null ? "" : _i.wCreditDate.Value.ToString(ConstantString.STR_DATE);
                        _ws.Cells["R" + _rowNumStr].Value = _i.wCreditAmt / TenK;
                        _ws.Cells["S" + _rowNumStr].Value = _i.wCapitalAmt / TenK;
                        _ws.Cells["T" + _rowNumStr].Value = _i.wForeignCapitalAmt / TenK;
                        _ws.Cells["U" + _rowNumStr].Value = _i.wMthInterestAmt / TenK;
                        _ws.Cells["V" + _rowNumStr].Value = _i.wMasterCasinoCreditAmt / TenK;
                        _ws.Cells["W" + _rowNumStr].Value = _i.wCurrTtlRolling / TenK;
                        _ws.Cells["X" + _rowNumStr].Value = _i.wTtlRolling_last / TenK;
                        _ws.Cells["Y" + _rowNumStr].Value = _i.wTtlRolling_last2 / TenK;
                        _ws.Cells["Z" + _rowNumStr].Value = _i.wTtlRolling_last3 / TenK;
                        _ws.Cells["AA" + _rowNumStr].Value = _i.wTtlRolling_last4 / TenK;
                        _ws.Cells["AB" + _rowNumStr].Value = _i.wTtlRolling_last5 / TenK;
                        _ws.Cells["AC" + _rowNumStr].Value = _i.wTtlRolling_last6 / TenK;
                        _ws.Cells["AD" + _rowNumStr].Value = _i.wCurrTtlRolling_C / TenK;
                        _ws.Cells["AE" + _rowNumStr].Value = _i.wCurrTtlRolling_M / TenK;
                        _ws.Cells["AF" + _rowNumStr].Value = _i.wCurrTtlRolling_CNY / TenK;
                        _ws.Cells["AG" + _rowNumStr].Value = _i.wCurrTtlRollingTel / TenK;
                        _ws.Cells["AH" + _rowNumStr].Value = _i.wCurrForeign / TenK;
                        _ws.Cells["AI" + _rowNumStr].Value = _i.wRolling_OP / TenK;
                        _ws.Cells["AJ" + _rowNumStr].Value = _i.wCurrTtlRollingProgram / TenK;
                        _ws.Cells["AK" + _rowNumStr].Value = _i.wCurrTtlWinLoss / TenK;
                        _ws.Cells["AL" + _rowNumStr].Value = _i.wCurrTtlWinLossProgram / TenK;
                        _ws.Cells["AM" + _rowNumStr].Value = _i.wTtlWinLoss_last / TenK;
                        _ws.Cells["AN" + _rowNumStr].Value = _i.wTtlWinLoss_last2 / TenK;
                        _ws.Cells["AO" + _rowNumStr].Value = _i.wTtlWinLoss_last3 / TenK;
                        _ws.Cells["AP" + _rowNumStr].Value = _i.wTtlWinLoss_last4 / TenK;
                        _ws.Cells["AQ" + _rowNumStr].Value = _i.wTtlWinLoss_last5 / TenK;
                        _ws.Cells["AR" + _rowNumStr].Value = _i.wTtlWinLoss_last6 / TenK;
                        _ws.Cells["AS" + _rowNumStr].Value = _i.wTTLOutstanding / TenK;
                        _ws.Cells["AT" + _rowNumStr].Value = _i.wTTLOutstanding_M / TenK;
                        _ws.Cells["AU" + _rowNumStr].Value = _i.wTTLOutstanding_F / TenK;
                        _ws.Cells["AV" + _rowNumStr].Value = _i.wTTLOutstanding_Y / TenK;
                        _ws.Cells["AW" + _rowNumStr].Value = _i.wTTLOutstanding_last / TenK;
                        _ws.Cells["AX" + _rowNumStr].Value = _i.wTTLOutstanding_M_last / TenK;
                        _ws.Cells["AY" + _rowNumStr].Value = _i.wTTLOutstanding_F_last / TenK;
                        _ws.Cells["AZ" + _rowNumStr].Value = _i.wTTLOutstanding_Y_last / TenK;
                        _ws.Cells["BA" + _rowNumStr].Value = _i.wTTLOutstanding_last2 / TenK;
                        _ws.Cells["BB" + _rowNumStr].Value = _i.wTTLOutstanding_M_last2 / TenK;
                        _ws.Cells["BC" + _rowNumStr].Value = _i.wTTLOutstanding_F_last2 / TenK;
                        _ws.Cells["BD" + _rowNumStr].Value = _i.wTTLOutstanding_Y_last2 / TenK;
                        _ws.Cells["BE" + _rowNumStr].Value = _i.wTTLOutstanding_last3 / TenK;
                        _ws.Cells["BF" + _rowNumStr].Value = _i.wTTLOutstanding_M_last3 / TenK;
                        _ws.Cells["BG" + _rowNumStr].Value = _i.wTTLOutstanding_F_last3 / TenK;
                        _ws.Cells["BH" + _rowNumStr].Value = _i.wTTLOutstanding_Y_last3 / TenK;
                        _ws.Cells["BI" + _rowNumStr].Value = _i.wTTLOutstanding_last4 / TenK;
                        _ws.Cells["BJ" + _rowNumStr].Value = _i.wTTLOutstanding_M_last4 / TenK;
                        _ws.Cells["BK" + _rowNumStr].Value = _i.wTTLOutstanding_F_last4 / TenK;
                        _ws.Cells["BL" + _rowNumStr].Value = _i.wTTLOutstanding_Y_last4 / TenK;
                        _ws.Cells["BM" + _rowNumStr].Value = _i.wTTLOutstanding_last5 / TenK;
                        _ws.Cells["BN" + _rowNumStr].Value = _i.wTTLOutstanding_M_last5 / TenK;
                        _ws.Cells["BO" + _rowNumStr].Value = _i.wTTLOutstanding_F_last5 / TenK;
                        _ws.Cells["BP" + _rowNumStr].Value = _i.wTTLOutstanding_Y_last5 / TenK;
                        _ws.Cells["BQ" + _rowNumStr].Value = _i.wTTLOutstanding_last6 / TenK;
                        _ws.Cells["BR" + _rowNumStr].Value = _i.wTTLOutstanding_M_last6 / TenK;
                        _ws.Cells["BS" + _rowNumStr].Value = _i.wTTLOutstanding_F_last6 / TenK;
                        _ws.Cells["BT" + _rowNumStr].Value = _i.wTTLOutstanding_Y_last6 / TenK;
                        _ws.Cells["BU" + _rowNumStr].Value = _i.wTTLOutstanding_OD / TenK;
                        _ws.Cells["BV" + _rowNumStr].Value = _i.wTTLOutstanding_M_OD / TenK;
                        _ws.Cells["BW" + _rowNumStr].Value = _i.wTTLOutstanding_F_OD / TenK;
                        _ws.Cells["BX" + _rowNumStr].Value = _i.wTTLOutstanding_Y_OD / TenK;
                        _ws.Cells["BY" + _rowNumStr].Value = _i.wTTLOutstanding_OD_last / TenK;
                        _ws.Cells["BZ" + _rowNumStr].Value = _i.wTTLOutstanding_M_OD_last / TenK;
                        _ws.Cells["CA" + _rowNumStr].Value = _i.wTTLOutstanding_F_OD_last / TenK;
                        _ws.Cells["CB" + _rowNumStr].Value = _i.wTTLOutstanding_Y_OD_last / TenK;
                        _ws.Cells["CC" + _rowNumStr].Value = _i.wTTLOutstanding_OD_last2 / TenK;
                        _ws.Cells["CD" + _rowNumStr].Value = _i.wTTLOutstanding_M_OD_last2 / TenK;
                        _ws.Cells["CE" + _rowNumStr].Value = _i.wTTLOutstanding_F_OD_last2 / TenK;
                        _ws.Cells["CF" + _rowNumStr].Value = _i.wTTLOutstanding_Y_OD_last2 / TenK;
                        _ws.Cells["CG" + _rowNumStr].Value = _i.wTTLOutstanding_OD_last3 / TenK;
                        _ws.Cells["CH" + _rowNumStr].Value = _i.wTTLOutstanding_M_OD_last3 / TenK;
                        _ws.Cells["CI" + _rowNumStr].Value = _i.wTTLOutstanding_F_OD_last3 / TenK;
                        _ws.Cells["CJ" + _rowNumStr].Value = _i.wTTLOutstanding_Y_OD_last3 / TenK;
                        _ws.Cells["CK" + _rowNumStr].Value = _i.wTTLOutstanding_OD_last4 / TenK;
                        _ws.Cells["CL" + _rowNumStr].Value = _i.wTTLOutstanding_M_OD_last4 / TenK;
                        _ws.Cells["CM" + _rowNumStr].Value = _i.wTTLOutstanding_F_OD_last4 / TenK;
                        _ws.Cells["CN" + _rowNumStr].Value = _i.wTTLOutstanding_Y_OD_last4 / TenK;
                        _ws.Cells["CO" + _rowNumStr].Value = _i.wTTLOutstanding_OD_last5 / TenK;
                        _ws.Cells["CP" + _rowNumStr].Value = _i.wTTLOutstanding_M_OD_last5 / TenK;
                        _ws.Cells["CQ" + _rowNumStr].Value = _i.wTTLOutstanding_F_OD_last5 / TenK;
                        _ws.Cells["CR" + _rowNumStr].Value = _i.wTTLOutstanding_Y_OD_last5 / TenK;
                        _ws.Cells["CS" + _rowNumStr].Value = _i.wTTLOutstanding_OD_last6 / TenK;
                        _ws.Cells["CT" + _rowNumStr].Value = _i.wTTLOutstanding_M_OD_last6 / TenK;
                        _ws.Cells["CU" + _rowNumStr].Value = _i.wTTLOutstanding_F_OD_last6 / TenK;
                        _ws.Cells["CV" + _rowNumStr].Value = _i.wTTLOutstanding_Y_OD_last6 / TenK;
                        _ws.Cells["CW" + _rowNumStr].Value = _i.wTTLFreezeAmt / TenK;
                        _ws.Cells["CX" + _rowNumStr].Value = _i.wTTLFreezeAmt_last / TenK;
                        _ws.Cells["CY" + _rowNumStr].Value = _i.wTTLFreezeAmt_last2 / TenK;
                        _ws.Cells["CZ" + _rowNumStr].Value = _i.wTTLFreezeAmt_last3 / TenK;
                        _ws.Cells["DA" + _rowNumStr].Value = _i.wTTLFreezeAmt_last4 / TenK;
                        _ws.Cells["DB" + _rowNumStr].Value = _i.wTTLFreezeAmt_last5 / TenK;
                        _ws.Cells["DC" + _rowNumStr].Value = _i.wTTLFreezeAmt_last6 / TenK;
                        _ws.Cells["DD" + _rowNumStr].Value = _i.wIOUPenalty / TenK;
                        _ws.Cells["DE" + _rowNumStr].Value = _i.wMDAdjust;
                        _ws.Cells["DF" + _rowNumStr].Value = _i.wInOutPeriod;
                        _ws.Cells["DG" + _rowNumStr].Value = _i.wStopM;
                        _ws.Cells["DH" + _rowNumStr].Value = _i.wIsBossSpecial;
                        _ws.Cells["DI" + _rowNumStr].Value = _i.wFollowedByTeamName;
                        _ws.Cells["DJ" + _rowNumStr].Value = _i.wFollowedByUsrCName;
                        _ws.Cells["DK" + _rowNumStr].Value = _i.wFollowedDateTime == null ? "" : _i.wFollowedDateTime.Value.ToString(ConstantString.STR_DATETIME);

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

                Table tbl1 = _ws.Tables.Add("Table1", _ws.GetUsedCellRange(true), true);
                tbl1.BuiltInStyle = BuiltInTableStyleName.TableStyleLight9;
                tbl1.StyleOptions = TableStyleOptions.BandedRows;
                tbl1.HasTotalsRow = false;

                return ExportExcelStream(__excel);
            } catch (Exception ex) {
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }
            return __streamArr;
        }
    }
}
