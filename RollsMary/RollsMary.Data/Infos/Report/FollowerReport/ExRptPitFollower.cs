using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.SUNERP.ReportContext;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Linq;
using System.Text.RegularExpressions;

namespace RollsMary.Data.Infos.Report {

    /// <summary>
    ///  枱號跟單人報表
    ///  Export44RptIOUPenaltySettle
    /// </summary>
    public class ExRptPitFollower : BaseExcelReport, IExcelReport {

        public ExRptPitFollower(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {

            string pLocation = "";
            string pLocationName = "";
            string pUsrId = "";
            string pUsrCName = "";
            bool pShowUsrId = true;
            char _pStatus = ' ';

            if (__valCollect["pCompanies"] is string) int.TryParse(__valCollect["pCompanies"].ToString(), out pCompNo);
            if (__valCollect["pFDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pFDate"].ToString());
            if (__valCollect["pTDate"] is string) pTDate = Utils.StringToDateTime(__valCollect["pTDate"].ToString());
            if (__valCollect["pLocation"] is string) pLocation = __valCollect["pLocation"].ToString();
            if (__valCollect["pLocationName"] is string) pLocationName = __valCollect["pLocationName"].ToString();
            if (__valCollect["pLocationGrp"] is string) pLocationGrp = __valCollect["pLocationGrp"].ToString();
            if (__valCollect["pCageCodeIn"] is string) pCageCodeIn = __valCollect["pCageCodeIn"].ToString();


            string _templatePath = __currDirectory + "ExcelTemplate\\RptPitFollower.xlsx"; //Server.MapPath("~/ExcelTemplate/RptIOUPenaltySettle.xlsx");

            try {
                //wcf start
                var rpt = new ReportInfo();
                List<GetRptPitFollowerResult> _allLst = rpt.GetRptPitFollower(pCompNo, pCageCodeIn, pFDate, pTDate);
                if (!__isMacauTime) {
                    pFDate = ((DateTime)pFDate).AddHours(-8).AddHours(__timeZoneDiff);
                    ((DateTime)pFDate).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)pFDate)) ? 1 : 0);
                    pTDate = ((DateTime)pTDate).AddHours(-8).AddHours(__timeZoneDiff);
                    ((DateTime)pTDate).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)pTDate)) ? 1 : 0);
                }
                //}

                if (pCompNo == 0)
                    pCompaniesStr = Lang.typeCompAll;
                //else if (__wcf.GetMCompany().Where(q => (q.wCompNo == pCompNo) && q.wStatus == "A" && (pLocation == "" || q.wLocation == pLocation)).Any())
                //    pCompaniesStr = string.Join(",", __wcf.GetMCompany().Where(q => (q.wCompNo == pCompNo) && (pLocation == "" || q.wLocation == pLocation)).Select(q => q.wCName).ToArray<string>());
                else {
                    pCompaniesStr = rpt.GetRptFnCompaniesStr(pLocation, String.Empty, pCompNo);
                }

                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _ws = __excel.Worksheets[0];
                //凍M歸還報表
                _ws.Cells["B2"].Value = pLocationName;
                //_tempWS.Cells["F2"].Value = __wcf.GetCurrCode(pLocation);
                _ws.Cells["E2"].Value = pCompaniesStr;
                //_ws.Cells["B4"].Value = (pAgentCode != "") ? pAgentCode : Lang.global_txtAll;
                _ws.Cells["K2"].Value = (pFDate == null && pTDate == null) ? Lang.global_txtAll : pFDate.Value.ToString(ConstantString.STR_DATEMINUTE) + " " + Lang.global_txtTo + " " + (pTDate == null ? string.Empty : pTDate.Value.ToString(ConstantString.STR_DATEMINUTE));
                _ws.Cells["T2"].Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);
                _ws.Cells["T3"].Value = __compMainName;

                int _StartRowNum = 7;
                //long? _penaltyRID = null;

                int _startRowNum = _StartRowNum;

                List<int> _subSumRowList = new List<int>();

                if (_allLst.Count > 0) {
                    //string _tmpOperateRefNo = "";
                    //long _tmpOperateRowID = 0;


                    foreach (var item in _allLst) {
                        // Settle
                        _ws.Cells["A" + _startRowNum].Value = item.OperationTypeDisplay;
                        _ws.Cells["B" + _startRowNum].Value = item.AgentCodeDisplay;
                        _ws.Cells["C" + _startRowNum].Value = item.AgentCName;
                        _ws.Cells["D" + _startRowNum].Value = item.AuthName;
                        _ws.Cells["E" + _startRowNum].Value = item.IsNextShiftCheckIn;
                        _ws.Cells["F" + _startRowNum].Value = (item.PitStaus == "A" ? Lang.txtOnSite : (item.PitStaus == "T" ? Lang.txtOutSite : ""));
                        _ws.Cells["G" + _startRowNum].Value = (item.RollTranStatus == 'O' ? Lang.txtOnSite : (item.RollTranStatus == 'C' ? Lang.txtOutSite : ""));
                        _ws.Cells["H" + _startRowNum].Value = item.TableCName;
                        _ws.Cells["I" + _startRowNum].Value = item.CustName;
                        _ws.Cells["J" + _startRowNum].Value = item.CustRemark;
                        _ws.Cells["K" + _startRowNum].Value = (item.StartDT == null) ? "" : item.StartDT.Value.ToString(ConstantString.STR_DATEMINUTE);
                        _ws.Cells["L" + _startRowNum].Value = new Share.Helper.Converters.OptionConverter().Convert(item.PlayType, null, Share.Global.OptionLst.PlayTypeLst.Options, null);
                        _ws.Cells["M" + _startRowNum].Value = item.CurrCode;
                        _ws.Cells["N" + _startRowNum].Value = item.CapitalRemark;
                        _ws.Cells["O" + _startRowNum].Value = item.LastTableAmt;
                        _ws.Cells["P" + _startRowNum].Value = (item.EndDT == null) ? "" : item.EndDT.Value.ToString(ConstantString.STR_DATEMINUTE);
                        _ws.Cells["Q" + _startRowNum].Value = item.LeaveRemark;
                        _ws.Cells["R" + _startRowNum].Value = item.RollingAmt;
                        //_ws.Cells["S" + _startRowNum].Value = item.MemberCodeID;
                        _ws.Cells["S" + _startRowNum].Value = item.AgentTranType;
                        _ws.Cells["T" + _startRowNum].Value = item.WinLoss;
                        _ws.Cells["U" + _startRowNum].Value = item.SMSRemark;
                        _ws.Cells["V" + _startRowNum].Value = item.Remark;
                        _ws.Cells["W" + _startRowNum].Value = item.RefNoBPlay;
                        _ws.Cells["X" + _startRowNum].Value = item.RefNoOperate;
                        _ws.Cells["Y" + _startRowNum].Value = item.TableUpAmt;
                        _ws.Cells["Z" + _startRowNum].Value = item.CustomerPreference;
                        _ws.Cells["AA" + _startRowNum].Value = item.SunFacePhoto;
                        _ws.Cells["AB" + _startRowNum].Value = item.IsEnableContact;
                        _ws.Cells["AC" + _startRowNum].Value = item.UdByCName;

                        //_ws.Cells["AD" + _startRowNum].Value = (item.PitDate == null) ? "" : item.PitDate.Value.ToString(ConstantString.STR_DATE);
                        //_ws.Cells["AE" + _startRowNum].Value = item.Contact;
                        //_ws.Cells["AF" + _startRowNum].Value = item.CustomerRemark;
                        //_ws.Cells["AG" + _startRowNum].Value = item.MemberClubCode;
                        //_ws.Cells["AH" + _startRowNum].Value = item.ID;
                        //_ws.Cells["AI" + _startRowNum].Value = item.Nationality;
                        //_ws.Cells["AJ" + _startRowNum].Value = item.AdmissionID;
                        //_ws.Cells["AK" + _startRowNum].Value = item.IsNextShiftCheckOut;
                        //_ws.Cells["AL" + _startRowNum].Value =  item.WinLossOld;
                        //_ws.Cells["AM" + _startRowNum].Value =  item.TableAmtOld;
                        //_ws.Cells["AN" + _startRowNum].Value = item.OperateTypeDisplay;




                        _startRowNum++;


                    }


                } else {
                    _ws.Cells["A" + _startRowNum.ToString()].Value = Lang.txtMsgNoRecord;
                }

                return ExportExcelStream(__excel);
                // end wcf*/
            } catch (Exception ex) {
                //  Response.Write(ex.Message);
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }

            return __streamArr;
        }

        private string GetLogType(string item) {
            if (string.IsNullOrEmpty(item)) {
                return "";
            }

            string rtnStr = string.Empty;
            List<string> strs = Regex.Split(item, ",").ToList();
            foreach (var value in strs) {
                if (!string.IsNullOrEmpty(value)) {
                    rtnStr = rtnStr + (string)new Share.Helper.Converters.OptionConverter().Convert(value, null, Share.Global.OptionLst.CustWinLossLogTypeOptLst.Options, null) + ", ";
                }

            }

            return rtnStr;
        }

        private bool IsLogTypeExists(string operationType, string item) {
            bool rtn = false;
            int _logTyp = 0;

            if (string.IsNullOrEmpty(operationType) || !int.TryParse(item, out _logTyp)) {
                return false;
            }

            List<string> strs = Regex.Split(operationType, ",").ToList();
            List<int> LogTypeList = strs.Where(r => int.TryParse(r, out _logTyp)).Select(s => Convert.ToInt32(s)).ToList();
            rtn = LogTypeList.Contains(Convert.ToInt32(item));

            return rtn;
        }

    }
}