using GemBox.Spreadsheet;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Specialized;
using System.Resources;

namespace RollsMary.Data.Infos.Report.MarketingReport {
    public class ExRptMDManageKpi : BaseExcelReport, IExcelReport {

        public ExRptMDManageKpi(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {

            //long? pUsrRid = Convert.ToInt64(__valCollect["pUsrRid"].ToString());
            if (__valCollect["pYearMth"] is string) pYearMth = __valCollect["pYearMth"].ToString();
            //if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            //string pRole = __valCollect["pRole"].ToString();
            //long? pTeamRID = Convert.ToInt64(__valCollect["pTeamRID"].ToString());

            if (pFDate == null || pTDate == null)
                return __streamArr; ;

            try {
                ReportInfo _info = new ReportInfo();
                var _TargetLst = _info.GetMDManageKpi_ByTarget(pYearMth);
                var _SummaryLst = _info.GetMDManageKpi(pYearMth);
                var _DetailLst = _info.GetMDManageKpi_ByTeam(pYearMth);

                string _templatePath = __currDirectory + "ExcelTemplate\\RptManageKpi.xlsx";
                __excel = ExcelFile.Load(_templatePath);

                ExcelWorksheet _wsAgent = __excel.Worksheets[0];
                ExcelWorksheet _wsPlayer = __excel.Worksheets[1];
                ExcelWorksheet _wsSum = __excel.Worksheets[2];
                ExcelWorksheet _wsDetail = __excel.Worksheets[3];

                int _rowNumAgent = 5;
                int _rowNumPlayer = 5;
                int _rowNumSum = 5;
                int _rowNumDetail = 5;
                _wsAgent.Cells["B2"].Value = pYearMth;
                _wsPlayer.Cells["B2"].Value = pYearMth;
                _wsSum.Cells["B2"].Value = pYearMth;
                _wsDetail.Cells["B2"].Value = pYearMth;

                foreach (var item in _TargetLst) {
                    if (item.wGroupID == "AGENT") {
                        _wsAgent.Cells["A" + _rowNumAgent].Value = item.wRole;
                        _wsAgent.Cells["B" + _rowNumAgent].Value = FormatAmount(item.wOperateRolling);
                        _wsAgent.Cells["C" + _rowNumAgent].Value = FormatAmount(item.wCNYRolling);
                        _wsAgent.Cells["D" + _rowNumAgent].Value = FormatAmount(item.wOverseaRolling);
                        _wsAgent.Cells["E" + _rowNumAgent].Value = FormatAmount(item.wForeignRolling);
                        _wsAgent.Cells["F" + _rowNumAgent].Value = FormatAmount(item.wGroupTTLRolling);
                        _wsAgent.Cells["G" + _rowNumAgent].Value = FormatAmount(item.wCashRolling);
                        _wsAgent.Cells["H" + _rowNumAgent].Value = FormatRatio(item.wRetention);
                        _wsAgent.Cells["I" + _rowNumAgent].Value = FormatRatio(item.wMarkerReturn);
                        _wsAgent.Cells["J" + _rowNumAgent].Value = FormatRatio(item.wCreditRolling);
                        _wsAgent.Cells["K" + _rowNumAgent].Value = FormatRatio(item.wBookingAgent);

                        _rowNumAgent++;
                    }

                    if (item.wGroupID == "PLAYER") {
                        _wsPlayer.Cells["A" + _rowNumPlayer].Value = item.wRole;
                        _wsPlayer.Cells["B" + _rowNumPlayer].Value = FormatAmount(item.wOperateRolling);
                        _wsPlayer.Cells["C" + _rowNumPlayer].Value = FormatAmount(item.wCNYRolling);
                        _wsPlayer.Cells["D" + _rowNumPlayer].Value = FormatAmount(item.wOverseaRolling);
                        _wsPlayer.Cells["E" + _rowNumPlayer].Value = FormatAmount(item.wForeignRolling);
                        _wsPlayer.Cells["F" + _rowNumPlayer].Value = FormatAmount(item.wGroupTTLRolling);
                        _wsPlayer.Cells["G" + _rowNumPlayer].Value = FormatAmount(item.wCashRolling);
                        _wsPlayer.Cells["H" + _rowNumPlayer].Value = FormatRatio(item.wRetention);
                        _wsPlayer.Cells["I" + _rowNumPlayer].Value = FormatRatio(item.wMarkerReturn);
                        _wsPlayer.Cells["J" + _rowNumPlayer].Value = FormatRatio(item.wCreditRolling);
                        _wsPlayer.Cells["K" + _rowNumPlayer].Value = FormatRatio(item.wBookingAgent);

                        _rowNumPlayer++;
                    }
                }

                foreach (var item in _SummaryLst) {
                    _wsSum.Cells["A" + _rowNumSum].Value = item.wRole;
                    _wsSum.Cells["B" + _rowNumSum].Value = item.wUsrName;
                    _wsSum.Cells["C" + _rowNumSum].Value = item.wTeamNames;
                    _wsSum.Cells["D" + _rowNumSum].Value = new ResourceManager(typeof(Lang)).GetString("txtTeam" + item.wGroupID);
                    _wsSum.Cells["E" + _rowNumSum].Value = item.wNumOfCommission;
                    _wsSum.Cells["F" + _rowNumSum].Value = FormatRatio(item.wKPI_Total);
                    _wsSum.Cells["G" + _rowNumSum].Value = FormatRatio(item.wKPI_RollingOperate);
                    _wsSum.Cells["H" + _rowNumSum].Value = FormatAmount(item.wRollingOperate);
                    _wsSum.Cells["I" + _rowNumSum].Value = FormatRatio(item.wKPI_RollingCNY);
                    _wsSum.Cells["J" + _rowNumSum].Value = FormatAmount(item.wRollingCNY);
                    _wsSum.Cells["K" + _rowNumSum].Value = FormatRatio(item.wKPI_RollingHKD_OS);
                    _wsSum.Cells["L" + _rowNumSum].Value = FormatAmount(item.wRollingHKD_OS);
                    _wsSum.Cells["M" + _rowNumSum].Value = FormatRatio(item.wKPI_RollingForeign);
                    _wsSum.Cells["N" + _rowNumSum].Value = FormatAmount(item.wRollingForeign);
                    _wsSum.Cells["O" + _rowNumSum].Value = FormatRatio(item.wKPI_RollingHKD);
                    _wsSum.Cells["P" + _rowNumSum].Value = FormatAmount(item.wRollingHKD);
                    _wsSum.Cells["Q" + _rowNumSum].Value = FormatRatio(item.wKPI_RollingCash);
                    _wsSum.Cells["R" + _rowNumSum].Value = FormatAmount(item.wRollingCash);
                    _wsSum.Cells["S" + _rowNumSum].Value = FormatRatio(item.wKPI_RtnRatio);
                    _wsSum.Cells["T" + _rowNumSum].Value = FormatRatio(item.wRtnRatio);
                    _wsSum.Cells["U" + _rowNumSum].Value = FormatRatio(item.wKPI_IOURtnRatio);
                    _wsSum.Cells["V" + _rowNumSum].Value = FormatRatio(item.wIOURtnRatio);
                    _wsSum.Cells["W" + _rowNumSum].Value = FormatRatio(item.wKPI_RollingRatio);
                    _wsSum.Cells["X" + _rowNumSum].Value = FormatRatio(item.wRollingRatio);
                    _wsSum.Cells["Y" + _rowNumSum].Value = FormatRatio(item.wKPI_BookingRatio);
                    _wsSum.Cells["Z" + _rowNumSum].Value = FormatRatio(item.wBookingRatio);
                    _wsSum.Cells["AA" + _rowNumSum].Value = FormatAmount(item.wRtnRollingIOU);

                    _wsSum.Cells["AB" + _rowNumSum].Value = FormatRatio(item.wAgentLossRatio * 100);
                    _wsSum.Cells["AC" + _rowNumSum].Value = FormatRatio(item.wKPIAgentLossRatio);
                    _wsSum.Cells["AD" + _rowNumSum].Value = FormatRatio(item.wDinnerMeetingInCompleteRatio * 100);
                    _wsSum.Cells["AE" + _rowNumSum].Value = FormatRatio(item.wKPIDinnerMeetingInCompleteRatio);
                    _wsSum.Cells["AF" + _rowNumSum].Value = FormatRatio(item.wCreditUsageRatio * 100);
                    _wsSum.Cells["AG" + _rowNumSum].Value = FormatRatio(item.wKPICreditUsageRatio);
                    _wsSum.Cells["AH" + _rowNumSum].Value = FormatRatio(item.wNonFollowBookingRatio * 100);
                    _wsSum.Cells["AI" + _rowNumSum].Value = FormatRatio(item.wKPINonFollowBookingRatio);
                    _wsSum.Cells["AJ" + _rowNumSum].Value = FormatRatio(item.wActiveAgentInfoCompleteRatio * 100);
                    _wsSum.Cells["AK" + _rowNumSum].Value = FormatRatio(item.wKPIActiveAgentInfoCompleteRatio);
                    _rowNumSum++;
                }

                foreach (var item in _DetailLst) {
                    _wsDetail.Cells["A" + _rowNumDetail].Value = item.wRole;
                    _wsDetail.Cells["B" + _rowNumDetail].Value = item.wUsrName;
                    _wsDetail.Cells["C" + _rowNumDetail].Value = item.wTeamName;
                    _wsDetail.Cells["D" + _rowNumDetail].Value = new ResourceManager(typeof(Lang)).GetString("txtTeam" + item.wGroupID);
                    _wsDetail.Cells["E" + _rowNumDetail].Value = FormatAmount(item.wRollingOperate);
                    _wsDetail.Cells["F" + _rowNumDetail].Value = FormatAmount(item.wRollingCNY);
                    _wsDetail.Cells["G" + _rowNumDetail].Value = FormatAmount(item.wRollingHKD_OS);
                    _wsDetail.Cells["H" + _rowNumDetail].Value = FormatAmount(item.wRollingForeign);
                    _wsDetail.Cells["I" + _rowNumDetail].Value = FormatAmount(item.wRollingHKD);
                    _wsDetail.Cells["J" + _rowNumDetail].Value = FormatAmount(item.wRollingCash);
                    _wsDetail.Cells["K" + _rowNumDetail].Value = FormatRatio(item.wRtnRatio);
                    _wsDetail.Cells["L" + _rowNumDetail].Value = FormatRatio(item.wIOURtnRatio);
                    _wsDetail.Cells["M" + _rowNumDetail].Value = FormatRatio(item.wRollingRatio);
                    _wsDetail.Cells["N" + _rowNumDetail].Value = FormatRatio(item.wBookingRatio);
                    _wsDetail.Cells["O" + _rowNumDetail].Value = FormatAmount(item.wRtnRollingIOU);
                    _rowNumDetail++;
                }

                return ExportExcelStream(__excel);

            } catch (Exception ex) {

                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);

            }

            return __streamArr;
        }

        private string FormatAmount(decimal? pValue) {
            if (pValue != null && pValue != 0) {
                return (pValue.Value / 100000000).ToString(ConstantString.STR_AMT_FORMAT_SHORT);
            }
            return "0";
        }

        private string FormatRatio(decimal? pValue) {
            if (pValue != null && pValue != 0) {
                return (pValue.Value).ToString(ConstantString.STR_AMT_FORMAT_SHORT);
            }
            return "0";
        }
    }
}
