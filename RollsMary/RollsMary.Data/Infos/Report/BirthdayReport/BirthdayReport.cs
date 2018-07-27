using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.VIPContext;
using RollsMary.Share.Global.Constants;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Linq;

namespace RollsMary.Data.Infos.Report.BirthdayReport {
    public class BirthdayReport : BaseExcelReport, IExcelReport {
        public BirthdayReport(NameValueCollection valCollect) {
            __valCollect = valCollect;
        }
        private string __calendarType;
        private string __birthday;
        private string __month;
        private string __day;
        public byte[] ExportExcelReport() {
            var _info = new VIP.VIPInfo();
            string _templatePath = __currDirectory + "ExcelTemplate\\BirthdayRpt.xlsx";

            try {
                var _msg = string.Empty;

                var _filterLst = new Dictionary<string, string> {
                 { "pYear", __valCollect["pYear"].ToString() },
                 { "pMonth", __valCollect["pMonth"].ToString() }
                };
                var _rt = new RequestModels.VIP.GetRptBirthdayRt {
                    pXMLFilter = $"<Filter {string.Join(" ", _filterLst.Select(item => $"{item.Key}=\"{item.Value}\""))}/>",
                    bIp = Share.Global.LoginInfo.wCurrentIp,
                    pContactWay = null
                };

                List<GetRptBirthdayResult> _lst = new List<GetRptBirthdayResult>();
                _lst = _info.GetRptBirthday(_rt, ref _msg);

                if (_lst == null || _lst?.Count == 0) {
                    return new byte[0];
                }
                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _ws = __excel.Worksheets[0];

                int _rowNum = 3;
                string _rowNumStr = _rowNum.ToString();

                _ws.Cells["B1"].Value = String.Format("{0}月份客戶生日名單", __valCollect["pMonth"].ToString());
                _ws.Cells["U2"].Value = String.Format("欠M(截止至\r\n{0})", DateTime.Now.ToShortDateString());
                //fill content
                foreach (var item in _lst) {

                    SetExcelData(item);

                    //戶口
                    _ws.Cells["A" + _rowNumStr].Value = item.wAgent;
                    //澳門組別
                    _ws.Cells["B" + _rowNumStr].Value = item.wFollowDeptName;
                    //澳門組員
                    _ws.Cells["C" + _rowNumStr].Value = item.wFollowUsrName;
                    //戶口號碼
                    _ws.Cells["D" + _rowNumStr].Value = item.wAgentCode_Display;
                    //層數
                    _ws.Cells["E" + _rowNumStr].Value = item.wAgentLevel;
                    //新戶口編號
                    _ws.Cells["F" + _rowNumStr].Value = item.wAgentCode;
                    //原戶口編號
                    _ws.Cells["G" + _rowNumStr].Value = item.wAgentCode_Old;
                    //戶口姓名
                    _ws.Cells["H" + _rowNumStr].Value = item.wAgentName;
                    //客戶姓名
                    _ws.Cells["I" + _rowNumStr].Value = item.wPersonName;
                    //戶口身份
                    _ws.Cells["J" + _rowNumStr].Value = item.wAgentIdentityName;
                    //客戶身份
                    _ws.Cells["K" + _rowNumStr].Value = item.wPersonIdentityName;
                    //生日
                    _ws.Cells["L" + _rowNumStr].Value = __birthday; //生日：要根據新舊歷來顯示年月日
                    //年
                    _ws.Cells["M" + _rowNumStr].Value = item.wYear;
                    //月
                    _ws.Cells["N" + _rowNumStr].Value = __month; //月：要根據新舊歷來顯示
                    //日
                    _ws.Cells["O" + _rowNumStr].Value = __day;//日：要根據新舊歷來顯示
                    //年齡
                    _ws.Cells["P" + _rowNumStr].Value = DateTime.Now.Year - (item.wYear) + 1; //年齡：系統算出
                    //3個月平均轉碼
                    _ws.Cells["Q" + _rowNumStr].Value = item.wRollingAvgAmt;
                    //BUDGET
                    _ws.Cells["R" + _rowNumStr].Value = item.wBudgetAmt;
                    //生日消費
                    _ws.Cells["S" + _rowNumStr].Value = item.wCostAmt;
                    //比率
                    _ws.Cells["T" + _rowNumStr].Value = item.wRate;
                    //欠M
                    _ws.Cells["U" + _rowNumStr].Value = item.wCreditAmt;
                    //拒絕接觸
                    _ws.Cells["V" + _rowNumStr].Value = item.wIsRefusedContact;
                    //是否送禮
                    _ws.Cells["W" + _rowNumStr].Value = item.wTitle;
                    //新曆(Solar)/舊曆(Lunar)
                    _ws.Cells["X" + _rowNumStr].Value = __calendarType; //要顯示中文 新曆(Solar)/舊曆(Lunar)

                    _rowNum++;
                    _rowNumStr = _rowNum.ToString();

                    __calendarType = string.Empty;
                    __birthday = string.Empty;
                    __month = string.Empty;
                    __day = string.Empty;
                }

                return ExportExcelStream(__excel);

            } catch (Exception ex) {
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }
            return __streamArr;
        }
        private void SetExcelData(GetRptBirthdayResult item) {

            if (item.wCalendarType == "Solar") {
                __calendarType = Share.Resources.Lang.txtSolarCalendarType;
                __birthday = new DateTime(item.wYear, item.wMonth, item.wDay).ToString(ConstantString.STR_DATE);
                __month = item.wMonth.ToString();
                __day = item.wDay.ToString();
            } else if (item.wCalendarType == "Lunar") {
                __calendarType = Share.Resources.Lang.txtLunarCalendarType;
                var _solarDt = Share.CRM.Utils.ChineseCalendar.GetSolarDate(item.wYear, item.wMonth, item.wDay, item.wIsLeapMonth == 'Y');
                if (_solarDt != null)
                    __birthday = Share.CRM.Utils.ChineseCalendar.GetLunarYearMonthDay(_solarDt.Value);
                __month = (__birthday.Substring(__birthday.IndexOf("年") + 1, (__birthday.IndexOf("月") - __birthday.IndexOf("年") - 1)));
                __day = (__birthday.Substring(__birthday.IndexOf("月") + 1));
            }

        }

    }
}
