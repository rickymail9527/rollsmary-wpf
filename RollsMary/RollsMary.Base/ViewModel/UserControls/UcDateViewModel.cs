using RollsMary.Base.Model;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Windows;

namespace RollsMary.Base.ViewModel.UserControls {

    public class UcDateViewModel : ViewModelBase, IShortItemList {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcDateViewModel>(TypeKey);
        }

        #region Setting

        private bool _isShowYear = false;
        public bool IsShowYear {
            get { return _isShowYear; }
            set {
                Set(() => IsShowYear, ref _isShowYear, value);
                RaisePropertyChanged("VisYear");
            }
        }

        private bool _isShowYearMth = false;
        public bool IsShowYearMth {
            get { return _isShowYearMth; }
            set {
                Set(() => IsShowYearMth, ref _isShowYearMth, value);
                RaisePropertyChanged("VisYearMth");
            }
        }

        private bool _isShowDate = false;
        public bool IsShowDate {
            get { return _isShowDate; }
            set {
                Set(() => IsShowDate, ref _isShowDate, value);
                RaisePropertyChanged("VisDate");
            }
        }

        private bool _IsShowTime = false;
        public bool IsShowTime {
            get { return _IsShowTime; }
            set {
                Set(() => IsShowTime, ref _IsShowTime, value);
                RaisePropertyChanged("VisShowTime");
                if (!IsShowTime) {
                    wTime = null;
                }
            }
        }

        private bool _canShowDefaultTime = false;
        /// <summary>
        /// Set this true to set default time to 08:00 AM when date selected.
        /// </summary>
        public bool CanShowDefaultTime {
            get { return _canShowDefaultTime; }
            set {
                Set(() => CanShowDefaultTime, ref _canShowDefaultTime, value);
                RaisePropertyChanged("CanShowDefaultTime");
            }
        }

        public Visibility VisShowTime { get { return IsShowTime ? Visibility.Visible : Visibility.Collapsed; } }

        private bool _isShowDateText = true;
        public bool IsShowDateText {
            get { return _isShowDateText; }
            set {
                Set(() => IsShowDateText, ref _isShowDateText, value);
                RaisePropertyChanged("VisDateText");
            }
        }

        private bool _isShowYearText = true;
        public bool IsShowYearText {
            get { return _isShowYearText; }
            set {
                Set(() => IsShowYearText, ref _isShowYearText, value);
                RaisePropertyChanged("VisYearText");
            }
        }

        private bool _isShowYearMthText = true;
        public bool IsShowYearMthText {
            get { return _isShowYearMthText; }
            set {
                Set(() => IsShowYearMthText, ref _isShowYearMthText, value);
                RaisePropertyChanged("VisYearMthText");
            }
        }


        private bool _hasAllYearMthLst = false;
        public bool HasAllYearMthLst {
            get { return _hasAllYearMthLst; }
            set {
                Set(() => HasAllYearMthLst, ref _hasAllYearMthLst, value);
                if (HasAllYearMthLst) {
                    wMonth = String.Empty;
                    wYear = String.Empty;
                }
            }
        }

        private bool _isEnable = true;
        public bool IsEnable {
            get { return _isEnable; }
            set {
                Set(() => IsEnable, ref _isEnable, value);
                RaisePropertyChanged("IsEnable");
            }
        }
        #endregion Setting

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.UCDATE;
            ModuleTitle = "Uc Date";
        }

        #region "getters and setters"
        public List<Option> YearLstResult {
            get {
                return HasAllYearMthLst ? YearLst.OptionsAll : YearLst.Options;
            }
        }

        public List<Option> MonthLstResult {
            get {
                return HasAllYearMthLst ? MonthLst.OptionsAll : MonthLst.Options;
            }
        }

        private int _wDateTextMinWidth = 100;
        public int wDateTextMinWidth { get { return _wDateTextMinWidth; } set { Set(() => wDateTextMinWidth, ref _wDateTextMinWidth, value); } }

        private string _wYearText = Lang.wYear;
        public string wYearText { get { return _wYearText; } set { Set(() => wYearText, ref _wYearText, value); } }

        private string _wYearMthText = Lang.wYearMth;
        public string wYearMthText { get { return _wYearMthText; } set { Set(() => wYearMthText, ref _wYearMthText, value); } }

        private string _wDateText = Lang.wDate;
        public string wDateText { get { return _wDateText; } set { Set(() => wDateText, ref _wDateText, value); } }

        private string _wDateTextChanges = Lang.wDate;
        public string wDateTextChanges { get { return _wDateTextChanges; } set { Set(() => wDateTextChanges, ref _wDateTextChanges, value); } }

        private DateTime? _wDisplayStartDate;
        public DateTime? wDisplayStartDate { get { return _wDisplayStartDate; } set { Set(() => wDisplayStartDate, ref _wDisplayStartDate, value); } }

        public Visibility VisYear {
            get {
                return IsShowYear ? Visibility.Visible : Visibility.Collapsed;
            }
        }

        public Visibility VisYearMth {
            get {
                return IsShowYearMth ? Visibility.Visible : Visibility.Collapsed;
            }
        }

        public Visibility VisDate {
            get {
                return IsShowDate ? Visibility.Visible : Visibility.Collapsed;
            }
        }

        public Visibility VisDateText {
            get {
                return IsShowDateText ? Visibility.Visible : Visibility.Collapsed;
            }
        }

        public Visibility VisYearText {
            get {
                return IsShowYearText ? Visibility.Visible : Visibility.Collapsed;
            }
        }


        public Visibility VisYearMthText {
            get {
                return IsShowYearMthText ? Visibility.Visible : Visibility.Collapsed;
            }
        }


        public string wYearMth {
            get { return string.Format("{0}{1}", wYear, wMonth); }
            set {
                wYear = value.Substring(0, 4);
                wMonth = value.Substring(4, 2);
            }
        }

        private string _wYear = DateTime.UtcNow.AddHours(8).Year.ToString();
        public string wYear {
            get { return _wYear; }
            set { Set(() => wYear, ref _wYear, value); }
        }

        private string _wMonth = DateTime.UtcNow.AddHours(8).Month.ToString().PadLeft(2, '0');
        public string wMonth {
            get { return _wMonth; }
            set { Set(() => wMonth, ref _wMonth, value); }
        }

        private DateTime? _wDate;
        public DateTime? wDate {
            get { return _wDate; }
            set {
                Set(() => wDate, ref _wDate, value);
                // If default value requested then show it if flag is true and it does not have any value.
                // The default time must be 8.00.
                if (CanShowDefaultTime && wTime == null && wDate.HasValue) {
                    wTime = new DateTime(wDate.Value.Year, wDate.Value.Month, wDate.Value.Day, 8, 00, 0);
                }
            }
        }

        private DateTime? _wTime;
        public DateTime? wTime {
            get { return _wTime; }
            set { Set(() => wTime, ref _wTime, value); }
        }

        public DateTime? wDateTime {
            get {
                if (wDate == null || wTime == null) {
                    return null;
                } else {
                    return new DateTime(wDate.Value.Year, wDate.Value.Month, wDate.Value.Day, wTime.Value.Hour, wTime.Value.Minute, 0);
                }
            }
        }

        private bool _isEnabled = true;
        public bool wIsEnabled {
            get { return _isEnabled; }
            set { Set(() => wIsEnabled, ref _isEnabled, value); }
        }

        private DateTime _DatePickerDisplayDateStart = DateTime.MinValue;
        public DateTime DatePickerDisplayDateStart {
            get { return _DatePickerDisplayDateStart; }
            set { Set(() => DatePickerDisplayDateStart, ref _DatePickerDisplayDateStart, value); }
        }

        #endregion "getters and setters"

        public void Reset() {
            wDate = null;
        }

        public string ToString() {
            string _str = string.Empty;
            return _str;
        }

        public List<ShortSearchPanelItemModel> ToShortItem() {
            List<ShortSearchPanelItemModel> _itemList = new List<ShortSearchPanelItemModel>();
            string _descFrom = string.Empty;
            if (VisYear == Visibility.Visible) {
                _itemList.Add(new ShortSearchPanelItemModel() { ItemTitle = wYearText, ItemValue = Func.GetOptionTitleByKey(wYear, YearLst.Options) });

            }
            if (VisYearMth == Visibility.Visible) {
                string _desc = string.Format("{0} {1}", wYear, wMonth);
                _itemList.Add(new ShortSearchPanelItemModel() { ItemTitle = wYearMthText, ItemValue = _desc });

            }
            if (VisDate == Visibility.Visible) {
                if (wDate != null) {
                    _itemList.Add(new ShortSearchPanelItemModel() { ItemTitle = wDateText, ItemValue = ((DateTime)wDate).ToString(ConstantString.STR_DATETIME) });

                }
            }
            if (VisShowTime == Visibility.Visible && wTime != null) {
                _descFrom = string.Format("{0} {1}", _descFrom, ((DateTime)wTime).ToString(ConstantString.STR_DATE_HOURMIN));
            }
            return _itemList;
        }
    }
}