using RollsMary.Base.ViewModel;
using RollsMary.Share.CRM.Controls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.VIP.Helper;
using RollsMary.VIP.Model;
using RollsMary.VIP.Service;
using RollsMary.VIP.VIPService;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.ComponentModel;
using System.Linq;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Controls;

namespace RollsMary.VIP.ViewModel.Birthday {
    public class CalendarViewModel : MvvmObserver {
        private BackgroundWorker __bgWorker;
        private IVIPRepository __repository;

        private string __calendarType;
        // 生日禮物類別（禮物類別與代表顏色）
        private ReadOnlyCollection<Option> GiftTypeLst { get; set; }

        // 日曆顯示的年
        private int __year;
        public int Year {
            get { return __year; }
            set { this.SetValue(ref __year, value); }
        }

        // 日曆顯示的月
        private int __month;
        public int Month {
            get { return __month; }
            set { this.SetValue(ref __month, value); }
        }

        // 日曆揀中的日期
        private DateTime __selectedDate;
        public DateTime SelectedDate {
            get { return __selectedDate; }
            set { this.SetValue(ref __selectedDate, value); }
        }

        // 當月生日總人數
        private int __totalCount;
        public int TotalCount {
            get { return __totalCount; }
            set { this.SetValue(ref __totalCount, value); }
        }

        // 需送出生日禮物數量（已批核）
        private int __approvedCount;
        public int ApprovedCount {
            get { return __approvedCount; }
            set { this.SetValue(ref __approvedCount, value); }
        }

        // 未批核生日禮物數量
        private int __unApprovedCount;
        public int UnApprovedCount {
            get { return __unApprovedCount; }
            set { this.SetValue(ref __unApprovedCount, value); }
        }

        //未送出生日禮物數量
        private int __unSendCount;
        public int UnSendCount {
            get { return __unSendCount; }
            set { this.SetValue(ref __unSendCount, value); }
        }

        // 當月總預算
        private decimal __totalBudgetAmt;
        public decimal TotalBudgetAmt {
            get { return __totalBudgetAmt; }
            set { this.SetValue(ref __totalBudgetAmt, value); }
        }

        // 已批核預算數量
        private decimal __approvedBudgetAmt;
        public decimal ApprovedBudgetAmt {
            get { return __approvedBudgetAmt; }
            set { this.SetValue(ref __approvedBudgetAmt, value); }
        }

        // 退回餘額
        private decimal __balanceBudgetAmt;
        public decimal BalanceBudgetAmt {
            get { return __balanceBudgetAmt; }
            set { this.SetValue(ref __balanceBudgetAmt, value); }
        }

        // 地區
        public ReadOnlyCollection<Option> RegionLst { get; }

        private Option __selectedRegion;
        public Option SelectedRegion {
            get { return __selectedRegion; }
            set {
                if (this.SetValue(ref __selectedRegion, value))
                    this.LoadData();
            }
        }

        // 日曆行程安排
        // Calendar_ItemsChanged事件中修改，ReadOnly
        private ReadOnlyObservableCollection<CalendarItem> __calendarDateLst;
        public ReadOnlyObservableCollection<CalendarItem> CalendarDateLst {
            get { return __calendarDateLst; }
        }

        public CalendarViewModel() {
            this.__repository = new VIPRepository();
            this.GiftTypeLst = OptionLst.LoadGiftType(false);
            this.RegionLst = OptionLst.LoadBirthdayRegion(true);
            this.SelectedRegion = this.RegionLst.First();
        }

        public override void Set_ViewModel() {
            this.FunctionCd = "VIPBIRTHDAY";

            base.Set_ViewModel();
        }

        // Popup BirthdayDailyLstView
        public void ShowBirthdayDaily(DateTime Birthday, string ApprovedStatus, string GiftStatus, Type TargetType, Grid Parent) {
            Parent.Children.Add(Activator.CreateInstance(TargetType, Birthday, this.__calendarType, this.SelectedRegion?.Key, ApprovedStatus, GiftStatus) as FrameworkElement);
        }

        // Loaded Event會觸發一次ItemsChanged
        public void Calendar_ItemsChanged(ReadOnlyObservableCollection<CalendarItem> newCalendarDateLst) {
            if (newCalendarDateLst == null) return;

            this.__calendarDateLst = newCalendarDateLst;

            // 獲取每個月的1號，計算日曆年、月
            var _firstDayOfMonth = this.CalendarDateLst.OrderBy(item => item.Date).First(item => item.Date.Day == 1);
            this.Year = _firstDayOfMonth.Date.Year;
            this.Month = _firstDayOfMonth.Date.Month;

            // 禮物類別與代表顏色(Popup Label Title)
            var _giftTitle_001 = this.GiftTypeLst.FirstOrDefault(x => x.Key == "001")?.Title;
            var _giftColor_001 = this.GiftTypeLst.FirstOrDefault(x => x.Key == "001")?.Color;
            var _giftTitle_002 = this.GiftTypeLst.FirstOrDefault(x => x.Key == "002")?.Title;
            var _giftColor_002 = this.GiftTypeLst.FirstOrDefault(x => x.Key == "002")?.Color;
            var _giftTitle_003 = this.GiftTypeLst.FirstOrDefault(x => x.Key == "003")?.Title;
            var _giftColor_003 = this.GiftTypeLst.FirstOrDefault(x => x.Key == "003")?.Color;

            foreach (var item in this.CalendarDateLst) {
                item.Schedule = new CalendarModel {
                    GiftTitle_001 = _giftTitle_001,
                    GiftColor_001 = _giftColor_001,
                    GiftTitle_002 = _giftTitle_002,
                    GiftColor_002 = _giftColor_002,
                    GiftTitle_003 = _giftTitle_003,
                    GiftColor_003 = _giftColor_003,
                    TotalCount_001 = 0,
                    TotalCount_002 = 0,
                    TotalCount_003 = 0,
                    ApprovedCount_002 = 0,
                    ApprovedCount_003 = 0,
                    UnSendCount_002 = 0,
                    UnSendCount_003 = 0
                };
            }

            this.LoadData();
        }

        #region Load Data
        public void LoadData() {
            if (this.CalendarDateLst?.Count > 0) {
                DateTime _startDate = this.CalendarDateLst.Min(item => item.Date).Date;
                DateTime _endDate = this.CalendarDateLst.Max(item => item.Date).Date;

                GetBirthdayDailySummaryRp _dailyRp = null;
                GetBirthdayMonthSummaryRp _monthRp = null;

                this.IsBusy = true;

                this.__bgWorker?.CancelAsync();
                this.__bgWorker = BgWorker.DoWork(
                    () => Parallel.Invoke(
                            () => _dailyRp = this.LoadBirthdayDailySummary(_startDate, _endDate),
                            () => _monthRp = this.LoadBirthdayMonthSummary(this.Year, this.Month)
                        ),
                    () => {
                        this.LoadBirthdayDailySummaryCallback(_dailyRp);
                        this.LoadBirthdayMonthSummaryCallback(_monthRp);

                        this.IsBusy = false;
                    },
                    (e) => {
                        this.IsBusy = false;

                        ShowMessage(DialogType.Error, e.Message);
                    }
                );
            }
        }

        // 每日統計
        private GetBirthdayDailySummaryRp LoadBirthdayDailySummary(DateTime pStartDate, DateTime pEndDate) {
            var _filterLst = new Dictionary<string, string> {
                { "pCalendarType", this.__calendarType?.Trim()},
                { "pStartDate", pStartDate.ToString("yyyy-MM-dd") },
                { "pEndDate", pEndDate.ToString("yyyy-MM-dd")},
                { "pRegion", this.SelectedRegion?.Key},
                { "pDeptFollow", string.Join(",", LoginInfo.RoleFunctionList.Where(item => item.wFunctionCd == this.FunctionCd && item.wStatus == 'A' && (item.wActionType == "MDFOLLOW" || item.wActionType == "VIPFOLLOW")).Select(item => item.wActionType.Replace("FOLLOW", "")))}
            };

            var _rt = new GetBirthdayDailySummaryRt {
                pXMLFilter = $"<Filter {string.Join(" ", _filterLst.Select(item => $"{item.Key}=\"{item.Value}\""))}/>",
                bIp = LoginInfo.wCurrentIp
            };

            return __repository.GetBirthdayDailySummary(_rt);
        }

        private void LoadBirthdayDailySummaryCallback(GetBirthdayDailySummaryRp _rp) {
            if (_rp?.msg == "OK") {
                var _lst = _rp.wLst ?? new GetBirthdayDailySummaryResult[0];

                var _giftTitle_001 = this.GiftTypeLst.FirstOrDefault(x => x.Key == "001")?.Title;
                var _giftColor_001 = this.GiftTypeLst.FirstOrDefault(x => x.Key == "001")?.Color;
                var _giftTitle_002 = this.GiftTypeLst.FirstOrDefault(x => x.Key == "002")?.Title;
                var _giftColor_002 = this.GiftTypeLst.FirstOrDefault(x => x.Key == "002")?.Color;
                var _giftTitle_003 = this.GiftTypeLst.FirstOrDefault(x => x.Key == "003")?.Title;
                var _giftColor_003 = this.GiftTypeLst.FirstOrDefault(x => x.Key == "003")?.Color;

                foreach (var item in this.CalendarDateLst) {
                    item.Schedule = new CalendarModel {
                        GiftTitle_001 = _giftTitle_001,
                        GiftColor_001 = _giftColor_001,
                        GiftTitle_002 = _giftTitle_002,
                        GiftColor_002 = _giftColor_002,
                        GiftTitle_003 = _giftTitle_003,
                        GiftColor_003 = _giftColor_003,
                        TotalCount_001 = _lst.Where(x => x.wBirthday == item.Date && x.wGiftType == "001").Sum(x => x.wGiftCount),
                        TotalCount_002 = _lst.Where(x => x.wBirthday == item.Date && x.wGiftType == "002").Sum(x => x.wGiftCount),
                        TotalCount_003 = _lst.Where(x => x.wBirthday == item.Date && x.wGiftType == "003").Sum(x => x.wGiftCount),
                        ApprovedCount_002 = _lst.Where(x => x.wBirthday == item.Date && x.wGiftType == "002" && x.wApprovedStatus == "Y").Sum(x => x.wGiftCount),
                        ApprovedCount_003 = _lst.Where(x => x.wBirthday == item.Date && x.wGiftType == "003" && x.wApprovedStatus == "Y").Sum(x => x.wGiftCount),
                        UnSendCount_002 = _lst.Where(x => x.wBirthday == item.Date && x.wGiftType == "002" && x.wApprovedStatus == "Y" && x.wGiftStatus == "N").Sum(x => x.wGiftCount),
                        UnSendCount_003 = _lst.Where(x => x.wBirthday == item.Date && x.wGiftType == "003" && x.wApprovedStatus == "Y" && x.wGiftStatus == "N").Sum(x => x.wGiftCount)
                    };
                }
            } else {
                if (_rp != null)
                    ShowMessage(DialogType.Error, _rp.msg);
            }
        }

        // 每月統計
        private GetBirthdayMonthSummaryRp LoadBirthdayMonthSummary(int pYear, int pMonth) {
            var _filterLst = new Dictionary<string, string> {
                { "pCalendarType", this.__calendarType?.Trim()},
                { "pYear", pYear.ToString() },
                { "pMonth", pMonth.ToString() },
                { "pRegion", this.SelectedRegion?.Key},
                { "pDeptFollow", string.Join(",", LoginInfo.RoleFunctionList.Where(item => item.wFunctionCd == this.FunctionCd && item.wStatus == 'A' && (item.wActionType == "MDFOLLOW" || item.wActionType == "VIPFOLLOW")).Select(item => item.wActionType.Replace("FOLLOW", "")))}
            };

            var _rt = new GetBirthdayMonthSummaryRt {
                pXMLFilter = $"<Filter {string.Join(" ", _filterLst.Select(item => $"{item.Key}=\"{item.Value}\""))}/>",
                bIp = LoginInfo.wCurrentIp
            };

            return __repository.GetBirthdayMonthSummary(_rt);
        }

        private void LoadBirthdayMonthSummaryCallback(GetBirthdayMonthSummaryRp _rp) {
            if (_rp?.msg == "OK") {
                this.TotalCount = _rp.wTotalCount;
                this.ApprovedCount = _rp.wApprovedCount;
                this.UnApprovedCount = _rp.wUnApprovedCount;
                this.UnSendCount = _rp.wUnSendCount;
                this.TotalBudgetAmt = _rp.wTotalBudgetAmt / 10000;
                this.ApprovedBudgetAmt = _rp.wApprovedBudgetAmt / 10000;
                this.BalanceBudgetAmt = _rp.wBalanceBudgetAmt / 10000;
            } else {
                if (_rp != null)
                    ShowMessage(DialogType.Error, _rp.msg);
            }
        }
        #endregion

        public void SetCalendarType(string pCalendarType) {
            pCalendarType = string.IsNullOrWhiteSpace(pCalendarType) ? null : pCalendarType.Trim();

            if (this.__calendarType != pCalendarType) {
                this.__calendarType = pCalendarType;

                this.LoadData();
            }
        }
    }
}
