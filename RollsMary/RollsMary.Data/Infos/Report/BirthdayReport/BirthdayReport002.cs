using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.VIPContext;
using RollsMary.Share.Global.Constants;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Linq;


namespace RollsMary.Data.Infos.Report.BirthdayReport {
    public class BirthdayReport002 : BaseExcelReport, IExcelReport {
        public BirthdayReport002(NameValueCollection valCollect) {
            __valCollect = valCollect;
        }

        private string __birthday;
        private string __month;
        private string __day;
        private static string[] months = { "一", "二", "三", "四", "五", "六", "七", "八", "九", "十", "十一", "十二" };
        public byte[] ExportExcelReport() {
            var _info = new VIP.VIPInfo();
            string _templatePath = __currDirectory + "ExcelTemplate\\BirthdayRpt002.xlsx";

            try {
                var _msg = string.Empty;

                var _filterLst = new Dictionary<string, string> {
                 { "pYear", __valCollect["pYear"].ToString() },
                 { "pMonth", __valCollect["pMonth"].ToString() }
                };
                var _rt = new RequestModels.VIP.GetRptBirthdayRt {
                    pXMLFilter = $"<Filter {string.Join(" ", _filterLst.Select(item => $"{item.Key}=\"{item.Value}\""))}/>",
                    bIp = Share.Global.LoginInfo.wCurrentIp,
                    pContactWay = "002"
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

                _ws.Cells["A1"].Value = String.Format("{0}月份VIP禮品卡名單", __valCollect["pMonth"].ToString());
                _ws.Cells["S2"].Value = String.Format("欠M\r\n(截止至{0})", DateTime.Now.ToShortDateString());
                _ws.Cells["N2"].Value = String.Format("{0}月(萬)", GetChineseMonth(Convert.ToInt32(__valCollect["pMonth"]) - 2));//前一個月
                _ws.Cells["O2"].Value = String.Format("{0}月(萬)", GetChineseMonth(Convert.ToInt32(__valCollect["pMonth"]) - 3));//前兩個月
                _ws.Cells["P2"].Value = String.Format("{0}月(萬)", GetChineseMonth(Convert.ToInt32(__valCollect["pMonth"]) - 4));//前三個月

                //fill content
                foreach (var item in _lst) {

                    SetExcelData(item);

                    //澳門組別
                    _ws.Cells["A" + _rowNumStr].Value = item.wFollowDeptName;
                    //澳門組員
                    _ws.Cells["B" + _rowNumStr].Value = item.wFollowUsrName;
                    //玩家/代理
                    _ws.Cells["C" + _rowNumStr].Value = item.wAgentIdentityName.Length > item.wAgentIdentityName.IndexOf('/') + 1 ? item.wAgentIdentityName.Substring(0, item.wAgentIdentityName.IndexOf('/')) : item.wAgentIdentityName;
                    //新戶口編號
                    _ws.Cells["D" + _rowNumStr].Value = item.wAgentCode;
                    //原戶口編號
                    _ws.Cells["E" + _rowNumStr].Value = item.wAgentCode_Old;
                    //客戶姓名
                    _ws.Cells["F" + _rowNumStr].Value = item.wPersonName;
                    //年
                    _ws.Cells["G" + _rowNumStr].Value = item.wYear;
                    //月
                    _ws.Cells["H" + _rowNumStr].Value = __month; //月：要根據新舊歷來顯示
                    //日
                    _ws.Cells["I" + _rowNumStr].Value = __day;//日：要根據新舊歷來顯示
                    //年齡
                    _ws.Cells["J" + _rowNumStr].Value = DateTime.Now.Year - (item.wYear) + 1; //年齡：系統算出
                    //戶口身份
                    _ws.Cells["K" + _rowNumStr].Value = item.wAgentIdentityName.Length > item.wAgentIdentityName.IndexOf('/') + 1 ? item.wAgentIdentityName.Substring(item.wAgentIdentityName.IndexOf('/') + 1) : item.wAgentIdentityName;
                    //客戶身份
                    _ws.Cells["L" + _rowNumStr].Value = item.wPersonIdentityName;
                    //本月轉碼
                    _ws.Cells["M" + _rowNumStr].Value = item.wCurMonthRolling;
                    //前一個月轉碼
                    _ws.Cells["N" + _rowNumStr].Value = item.wPastOneMonthRolling;
                    //前兩個月轉碼
                    _ws.Cells["O" + _rowNumStr].Value = item.wPastTwoMonthRolling;
                    //前三個月轉碼
                    _ws.Cells["P" + _rowNumStr].Value = item.wPastThreeMonthRolling;
                    //3個月平均轉碼
                    _ws.Cells["Q" + _rowNumStr].Value = item.wRollingAvgAmt;
                    //禮品卡
                    _ws.Cells["R" + _rowNumStr].Value = item.wCostAmt;
                    //欠M
                    _ws.Cells["S" + _rowNumStr].Value = item.wCreditAmt;
                    //拒絕接觸
                    _ws.Cells["T" + _rowNumStr].Value = item.wIsRefusedContact;


                    _rowNum++;
                    _rowNumStr = _rowNum.ToString();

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
                __birthday = new DateTime(item.wYear, item.wMonth, item.wDay).ToString(ConstantString.STR_DATE);
                __month = item.wMonth.ToString();
                __day = item.wDay.ToString();
            } else if (item.wCalendarType == "Lunar") {
                var _solarDt = Share.CRM.Utils.ChineseCalendar.GetSolarDate(item.wYear, item.wMonth, item.wDay, item.wIsLeapMonth == 'Y');
                if (_solarDt != null)
                    __birthday = Share.CRM.Utils.ChineseCalendar.GetLunarYearMonthDay(_solarDt.Value);
                __month = (__birthday.Substring(__birthday.IndexOf("年") + 1, (__birthday.IndexOf("月") - __birthday.IndexOf("年") - 1)));
                __day = (__birthday.Substring(__birthday.IndexOf("月") + 1));
            }

        }
        private static string GetChineseMonth(int month) {
            return month >= 1 && month <= 12 ? months[month - 1] : string.Empty;
        }
    }
}
