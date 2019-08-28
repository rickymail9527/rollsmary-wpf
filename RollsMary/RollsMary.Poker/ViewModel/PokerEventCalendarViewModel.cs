using RollsMary.Base.ViewModel;
using RollsMary.Poker.Model;
using RollsMary.Poker.PokerService;
using RollsMary.Poker.Service;
using RollsMary.Share.CRM.Controls;
using RollsMary.Share.Global.Constants;
using System;
using System.Collections.ObjectModel;
using System.ComponentModel;
using System.Linq;
using System.Windows;
using System.Windows.Controls;

namespace RollsMary.Poker.ViewModel {
    public class PokerEventCalendarViewModel : MvvmObserver {
        private BackgroundWorker __bgWorker;
        private IPokerRepository __repository;

        private string __calendarType;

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

        // 日曆行程安排
        // Calendar_ItemsChanged事件中修改，ReadOnly
        private ReadOnlyObservableCollection<CalendarItem> __calendarDateLst;
        public ReadOnlyObservableCollection<CalendarItem> CalendarDateLst {
            get { return __calendarDateLst; }
        }

        public PokerEventCalendarViewModel() {
            this.__repository = new PokerRepository();
        }

        public override void Set_ViewModel() {
            this.FunctionCd = "POKEREVENT";

            base.Set_ViewModel();
        }

        // Popup PokerEventDtlView
        public void ShowBirthdayDaily(DateTime PokerDate, Type TargetType, Grid Parent, long PokerTranRID) {
            Parent.Children.Add(Activator.CreateInstance(TargetType, PokerDate, this.__calendarType, PokerTranRID) as FrameworkElement);
        }

        // Loaded Event會觸發一次ItemsChanged
        public void Calendar_ItemsChanged(ReadOnlyObservableCollection<CalendarItem> newCalendarDateLst) {
            if (newCalendarDateLst == null) return;

            this.__calendarDateLst = newCalendarDateLst;

            // 獲取每個月的1號，計算日曆年、月
            var _firstDayOfMonth = this.CalendarDateLst.OrderBy(item => item.Date).First(item => item.Date.Day == 1);
            this.Year = _firstDayOfMonth.Date.Year;
            this.Month = _firstDayOfMonth.Date.Month;



            foreach (var item in this.CalendarDateLst) {
                item.Schedule = new PokerEventCalendarModel {
                    TotalPlayer_1 = 0,
                    TotalPlayer_2 = 0,
                    TotalPlayer_3 = 0,
                    PlayerRecStage_1 = "",
                    PlayerRecStage_2 = "",
                    PlayerRecStage_3 = "",
                    TotalPokerTran = 0,
                    VisLabel_1 = Visibility.Collapsed,
                    VisLabel_2 = Visibility.Collapsed,
                    VisLabel_3 = Visibility.Collapsed,
                    VisLabel_4 = Visibility.Collapsed,
                    LabelColor_1 = "",
                    LabelColor_2 = "",
                    LabelColor_3 = ""
                };
            }
            this.LoadData();
        }

        #region Load Data
        public void LoadData() {

            this.IsBusy = true;

            if (this.CalendarDateLst?.Count > 0) {
                DateTime _startDate = this.CalendarDateLst.Min(item => item.Date).Date;
                DateTime _endDate = this.CalendarDateLst.Max(item => item.Date).Date;

                GetPokerTranLstRt _rt = new GetPokerTranLstRt() {
                    pAgentCodeIn = "",
                    pTranAgentRecStatus = "",
                    pCompNo = 0,
                    pFromDate = _startDate,
                    pToDate = _endDate,
                    pCurrCode = "",
                    pRecStage = "",
                    pTableCodeIn = ""
                };


                GetPokerTranLstRp _rtn = __repository.GetPokerTranLst(_rt);
                //LoadPokerTranLstCallback(_rtn);
            }

            this.IsBusy = false;
        }



        private void LoadPokerTranLstCallback(GetPokerTranLstRp _rp) {
            if (_rp?.msg == "OK") {
                var _lst = _rp.wLst ?? new GetPokerTranLstResult[0];

                foreach (var item in this.CalendarDateLst) {
                    //item.Schedule = new PokerEventCalendarModel {

                    //    TotalPlayer_1 = 0,
                    //    TotalPlayer_2 = 0,
                    //    TotalPlayer_3 = 0,
                    //    PlayerRecStage_1 = "",
                    //    PlayerRecStage_2 = "",
                    //    PlayerRecStage_3 = "",
                    //    TotalPokerTran = _rp.wLst.Where(q=>q.PokerDate==item.Date),
                    //    VisLabel_1 = Visibility.Collapsed,
                    //    VisLabel_2 = Visibility.Collapsed,
                    //    VisLabel_3 = Visibility.Collapsed,
                    //    VisLabel_4 = Visibility.Collapsed,
                    //    LabelColor_1 = "",
                    //    LabelColor_2 = "",
                    //    LabelColor_3 = ""







                    //    GiftTitle_001 = _giftTitle_001,
                    //    GiftColor_001 = _giftColor_001,
                    //    GiftTitle_002 = _giftTitle_002,
                    //    GiftColor_002 = _giftColor_002,
                    //    GiftTitle_003 = _giftTitle_003,
                    //    GiftColor_003 = _giftColor_003,
                    //    TotalCount_001 = _lst.Where(x => x.wBirthday == item.Date && x.wGiftType == "001").Sum(x => x.wGiftCount),
                    //    TotalCount_002 = _lst.Where(x => x.wBirthday == item.Date && x.wGiftType == "002").Sum(x => x.wGiftCount),
                    //    TotalCount_003 = _lst.Where(x => x.wBirthday == item.Date && x.wGiftType == "003").Sum(x => x.wGiftCount),
                    //    ApprovedCount_002 = _lst.Where(x => x.wBirthday == item.Date && x.wGiftType == "002" && x.wApprovedStatus == "Y").Sum(x => x.wGiftCount),
                    //    ApprovedCount_003 = _lst.Where(x => x.wBirthday == item.Date && x.wGiftType == "003" && x.wApprovedStatus == "Y").Sum(x => x.wGiftCount),
                    //    UnSendCount_002 = _lst.Where(x => x.wBirthday == item.Date && x.wGiftType == "002" && x.wApprovedStatus == "Y" && x.wGiftStatus == "N").Sum(x => x.wGiftCount),
                    //    UnSendCount_003 = _lst.Where(x => x.wBirthday == item.Date && x.wGiftType == "003" && x.wApprovedStatus == "Y" && x.wGiftStatus == "N").Sum(x => x.wGiftCount)
                    //};















                    //item.Schedule = new CalendarModel {
                    //    GiftTitle_001 = _giftTitle_001,
                    //    GiftColor_001 = _giftColor_001,
                    //    GiftTitle_002 = _giftTitle_002,
                    //    GiftColor_002 = _giftColor_002,
                    //    GiftTitle_003 = _giftTitle_003,
                    //    GiftColor_003 = _giftColor_003,
                    //    TotalCount_001 = _lst.Where(x => x.wBirthday == item.Date && x.wGiftType == "001").Sum(x => x.wGiftCount),
                    //    TotalCount_002 = _lst.Where(x => x.wBirthday == item.Date && x.wGiftType == "002").Sum(x => x.wGiftCount),
                    //    TotalCount_003 = _lst.Where(x => x.wBirthday == item.Date && x.wGiftType == "003").Sum(x => x.wGiftCount),
                    //    ApprovedCount_002 = _lst.Where(x => x.wBirthday == item.Date && x.wGiftType == "002" && x.wApprovedStatus == "Y").Sum(x => x.wGiftCount),
                    //    ApprovedCount_003 = _lst.Where(x => x.wBirthday == item.Date && x.wGiftType == "003" && x.wApprovedStatus == "Y").Sum(x => x.wGiftCount),
                    //    UnSendCount_002 = _lst.Where(x => x.wBirthday == item.Date && x.wGiftType == "002" && x.wApprovedStatus == "Y" && x.wGiftStatus == "N").Sum(x => x.wGiftCount),
                    //    UnSendCount_003 = _lst.Where(x => x.wBirthday == item.Date && x.wGiftType == "003" && x.wApprovedStatus == "Y" && x.wGiftStatus == "N").Sum(x => x.wGiftCount)
                    //};


                    //List<PokerTranItem> __PokerTranLstByDate = new List<PokerTranItem>();
                    //foreach (GetPokerTranLstResult GetPokerTranItem in _rp.wLst) {
                    //    __PokerTranLstByDate.Add(new PokerTranItem {
                    //        BigBind = GetPokerTranItem.BigBlind,
                    //        SmallBind = GetPokerTranItem.SmallBlind,
                    //        PokerTranRID = GetPokerTranItem.PokerTranRID,
                    //        CompCName = GetPokerTranItem.CompCName

                    //    });
                    //}
                    //item.Schedule = new PokerEventCalendarModel {
                    //    PokerTranLst = __PokerTranLstByDate
                    //};
                }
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
