using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Drawing;
using System.Linq;
using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;

namespace RollsMary.Data.Infos.Report.OtherReport {
    public class ExRptMDContactNotes : BaseExcelReport, IExcelReport {
        public ExRptMDContactNotes(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {

            try {
                if (__valCollect["pCompanies"] is string) pCompanies = __valCollect["pCompanies"].ToString();
                if (__valCollect["pCages"] is string) pCages = __valCollect["pCages"].ToString();
                if (__valCollect["pFDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pFDate"].ToString());
                if (__valCollect["pTDate"] is string) pTDate = Utils.StringToDateTime(__valCollect["pTDate"].ToString());
                if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();

                var _info = new ReportInfo();
                List<GetRptMDContactNotesResult> _mdContactNotesReportLst = _info.GetRptMDContactNotes(pCompanies, pCages, pFDate, pTDate, pLineGrp);

                string _templatePath = __currDirectory + "ExcelTemplate\\RptMDContactNotes.xlsx";
                string isMask = _info.GetSysTable_ByItemCode("MDREPORT_MASK_AGENTNAME").Select(a => a.wValue).FirstOrDefault();
                //string isMask = StaticSysInfo.mSysTable.Where(a => a.wItemCode == "MDREPORT_MASK_AGENTNAME").Select(a => a.wValue).FirstOrDefault();

                __excel = ExcelFile.Load(_templatePath);

                ExcelWorksheet _tempWS = __excel.Worksheets[0];

                // MD戶口接觸報表
                _tempWS.Cells["A1"].Value = Lang.txtMDContactNotesRecord;
                _tempWS.Cells["D1"].Value = Lang.txtPrintDate;
                _tempWS.Cells["E1"].Value = __localDateTimeNow.ToString("yyyy/MM/dd HH:mm");

                Color _normalColor = Color.FromArgb(128, 128, 128);
                int _tempStartRow = 3;

                if (_mdContactNotesReportLst.Count > 0) {
                    int _rowNum = _tempStartRow;
                    string _rowNumStr = _rowNum.ToString();
                    foreach (var item in _mdContactNotesReportLst) {
                        _tempWS.Cells["A" + _rowNumStr].Value = item.wSeqNo;
                        _tempWS.Cells["B" + _rowNumStr].Value = item.wAgentCodeIn;
                        _tempWS.Cells["C" + _rowNumStr].Value = item.wAgentCode;
                        _tempWS.Cells["D" + _rowNumStr].Value = item.wAgentCode_Old;
                        _tempWS.Cells["E" + _rowNumStr].Value = isMask == "Y" ? "***" : item.wAgentCName;
                        _tempWS.Cells["F" + _rowNumStr].Value = isMask == "Y" ? "***" : item.wNickName;
                        _tempWS.Cells["G" + _rowNumStr].Value = item.wAgentTypeTitle;
                        _tempWS.Cells["H" + _rowNumStr].Value = item.wAccountTypeName;
                        _tempWS.Cells["I" + _rowNumStr].Value = item.wInDateTime == null ? null : ((DateTime)item.wInDateTime).ToString(ConstantString.STR_DATE_YEAR_MONTH_DAY + " " + ConstantString.STR_DATE_HOURMIN);

                        //OP#17936 [ MD戶口接觸綜合記錄 ] 報表中增加戶口的 離場日期/時間 及 時長(分鐘) 欄  20180410  [GZ-LittleTask]
                        _tempWS.Cells["J" + _rowNumStr].Value = item.wOutDateTime == null ? null : ((DateTime)item.wOutDateTime).ToString(ConstantString.STR_DATE_YEAR_MONTH_DAY + " " + ConstantString.STR_DATE_HOURMIN);
                        _tempWS.Cells["K" + _rowNumStr].Value = item.wDuration;
                        _tempWS.Cells["L" + _rowNumStr].Value = item.wCapitalAmount;
                        _tempWS.Cells["M" + _rowNumStr].Value = item.wCompCName;
                        _tempWS.Cells["N" + _rowNumStr].Value = item.wLocationGrpName;
                        _tempWS.Cells["O" + _rowNumStr].Value = item.wHasOnSiteContactBy;
                        _tempWS.Cells["P" + _rowNumStr].Value = item.wOnSiteContactDt;
                        _tempWS.Cells["Q" + _rowNumStr].Value = item.wOnSiteContactInputType;
                        _tempWS.Cells["R" + _rowNumStr].Value = item.wOnSiteRemark;
                        _tempWS.Cells["S" + _rowNumStr].Value = item.wHasFollowBy;
                        _tempWS.Cells["T" + _rowNumStr].Value = item.wFollowDt;
                        _tempWS.Cells["U" + _rowNumStr].Value = item.wFollowInputType;
                        _tempWS.Cells["V" + _rowNumStr].Value = item.wContactRemark;
                        _tempWS.Cells["W" + _rowNumStr].Value = item.wOnSiteContactByCName;
                        _tempWS.Cells["X" + _rowNumStr].Value = item.wMDTranFollowTitle;
                        _tempWS.Cells["Y" + _rowNumStr].Value = item.wFollowByTeamName;
                        _tempWS.Cells["Z" + _rowNumStr].Value = item.wFollowByCName;
                        _tempWS.Cells["AA" + _rowNumStr].Value = item.wIsValidGPS;
                        _tempWS.Cells["AB" + _rowNumStr].Value = item.wAbsentRemark;

                        //Set Font Color
                        _tempWS.Cells["A" + _rowNumStr].Style.Font.Color = _normalColor;
                        _tempWS.Cells["B" + _rowNumStr].Style.Font.Color = _normalColor;
                        _tempWS.Cells["C" + _rowNumStr].Style.Font.Color = _normalColor;
                        _tempWS.Cells["D" + _rowNumStr].Style.Font.Color = _normalColor;
                        _tempWS.Cells["E" + _rowNumStr].Style.Font.Color = _normalColor;
                        _tempWS.Cells["F" + _rowNumStr].Style.Font.Color = _normalColor;
                        _tempWS.Cells["G" + _rowNumStr].Style.Font.Color = _normalColor;
                        _tempWS.Cells["H" + _rowNumStr].Style.Font.Color = _normalColor;
                        _tempWS.Cells["I" + _rowNumStr].Style.Font.Color = _normalColor;
                        _tempWS.Cells["J" + _rowNumStr].Style.Font.Color = _normalColor;
                        _tempWS.Cells["K" + _rowNumStr].Style.Font.Color = _normalColor;
                        _tempWS.Cells["L" + _rowNumStr].Style.Font.Color = _normalColor;
                        _tempWS.Cells["M" + _rowNumStr].Style.Font.Color = _normalColor;
                        _tempWS.Cells["N" + _rowNumStr].Style.Font.Color = _normalColor;

                        if (item.wHasOnSiteContactBy == "YES") {
                            _tempWS.Cells["O" + _rowNumStr].Style.Font.Color = Color.FromArgb(0, 112, 192);
                        } else {
                            _tempWS.Cells["O" + _rowNumStr].Style.Font.Color = _normalColor;
                        }

                        if (item.wHasFollowBy == "YES") {
                            _tempWS.Cells["P" + _rowNumStr].Style.Font.Color = Color.FromArgb(0, 112, 192);
                        } else {
                            _tempWS.Cells["P" + _rowNumStr].Style.Font.Color = _normalColor;
                        }

                        _tempWS.Cells["Q" + _rowNumStr].Style.Font.Color = _normalColor;
                        _tempWS.Cells["R" + _rowNumStr].Style.Font.Color = _normalColor;
                        _tempWS.Cells["S" + _rowNumStr].Style.Font.Color = _normalColor;
                        _tempWS.Cells["T" + _rowNumStr].Style.Font.Color = _normalColor;
                        _tempWS.Cells["U" + _rowNumStr].Style.Font.Color = _normalColor;
                        _tempWS.Cells["V" + _rowNumStr].Style.Font.Color = _normalColor;
                        _tempWS.Cells["W" + _rowNumStr].Style.Font.Color = _normalColor;
                        _tempWS.Cells["X" + _rowNumStr].Style.Font.Color = _normalColor;
                        _tempWS.Cells["Y" + _rowNumStr].Style.Font.Color = _normalColor;
                        _tempWS.Cells["Z" + _rowNumStr].Style.Font.Color = _normalColor;
                        _tempWS.Cells["AA" + _rowNumStr].Style.Font.Color = _normalColor;
                        _tempWS.Cells["AB" + _rowNumStr].Style.Font.Color = _normalColor;

                        _rowNum++;
                        _rowNumStr = _rowNum.ToString();
                    }

                    _tempWS.Columns["S"].AutoFit();
                } else {
                    _tempWS.Cells["A" + _tempStartRow.ToString()].Value = Lang.global_msgNoRecord;
                }

                return ExportExcelStream(__excel);
            } catch (Exception ex) {
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }
            return __streamArr;
        }
    }
}
