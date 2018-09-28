using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Resources;
using System;
using System.Linq;
using System.Text.RegularExpressions;
using System.Windows;
using System.Windows.Input;

namespace RollsMary.Base.ViewModel.UserControls {

    public class UcDateTimePeriodViewModel : ViewModelBase, IShortItem {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcDateTimePeriodViewModel>(TypeKey);
        }

        #region "Setting"

        public UcDateTimePeriodViewModel() {
            if (HasAllCompShift && CompShiftLst.OptionsAll.Count > 1 && _IsShowDateShift) {
                if (wDateShift != CompShiftLst.OptionsAll[1].Key)
                    wDateShift = CompShiftLst.OptionsAll[1].Key;
            }
        }

        private bool _IsShowDateShift = true;
        public bool IsShowDateShift { get { return _IsShowDateShift; } set { Set(() => IsShowDateShift, ref _IsShowDateShift, value); RaisePropertyChanged("VisShowDateShift"); } }

        private bool _IsShowTime = true;
        public bool IsShowTime {
            get { return _IsShowTime; }
            set {
                Set(() => IsShowTime, ref _IsShowTime, value);
                RaisePropertyChanged("VisShowTime");
                if (!IsShowTime) {
                    wFmTime = wToTime = null;
                }
            }
        }

        private bool _IsShowDate = true;
        public bool IsShowDate { get { return _IsShowDate; } set { Set(() => IsShowDate, ref _IsShowDate, value); RaisePropertyChanged("VisShowDate"); } }

        private string __timeFormat = "Custom";
        public string TimeFormat {
            get { return __timeFormat; }
            set {
                Set(() => TimeFormat, ref __timeFormat, value);
            }
        }

        private bool __isShowSecond = true;
        public bool IsShowSecond {
            get { return __isShowSecond; }
            set {
                Set(() => IsShowSecond, ref __isShowSecond, value);
                //TimeFormat = value ? "LongTime" : "ShortTime";
                TimeFormatString = value ? "HH:mm:ss" : "HH:mm";
            }
        }

        private string __timeFormatString = "HH:mm";
        public string TimeFormatString {
            get { return __timeFormatString; }
            set {
                Set(() => TimeFormatString, ref __timeFormatString, value);
            }
        }

        private bool _hasAllCompShit = false;
        public bool HasAllCompShift {
            get { return _hasAllCompShit; }
            set {
                Set(() => HasAllCompShift, ref _hasAllCompShit, value);
            }
        }

        #endregion "Setting"
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.UCDATETIMEPERIOD;
            ModuleTitle = "Uc DateTimePeriod";

            if (Share.Global.SysInfo.CompShift.Any()) {
                wDateShift = Share.Global.SysInfo.CompShift.OrderByDescending(o => o.wDateShift).FirstOrDefault().wDateShift;

            }
        }

        private string _txtDate = Lang.global_txtDatePeriod;
        public string txtDate { get { return _txtDate; } set { Set(() => txtDate, ref _txtDate, value); } }

        private string _txtRemark = string.Empty;
        public string txtRemark { get { return _txtRemark; } set { Set(() => txtRemark, ref _txtRemark, value); } }


        public Visibility VisShowDateShift { get { return IsShowDateShift && !HasAllCompShift ? Visibility.Visible : Visibility.Collapsed; } }
        public Visibility VisShowDateShiftAll { get { return IsShowDateShift && HasAllCompShift ? Visibility.Visible : Visibility.Collapsed; } }

        public Visibility VisShowTime { get { return IsShowTime ? Visibility.Visible : Visibility.Collapsed; } }
        public Visibility VisShowDate {
            get { return IsShowDate ? Visibility.Visible : Visibility.Collapsed; }
        }

        private Visibility _VisTxtDate = Visibility.Visible;
        public Visibility VisTxtDate { get { return _VisTxtDate; } set { Set(() => VisTxtDate, ref _VisTxtDate, value); } }


        //public List<Option> CompShiftResult {
        //    get {
        //        return HasAllCompShift ? CompShiftLst.OptionsAll : CompShiftLst.Options;
        //    }
        //}

        public string ToString() {
            string _str = string.Empty;
            return _str;
        }

        private string _wDateShift;
        public string wDateShift {
            get { return _wDateShift; }
            set {
                Set(() => wDateShift, ref _wDateShift, value);
                if (Share.Global.SysInfo.CompShift.Where(q => q.wDateShift == wDateShift).Any()) {
                    Share.Models.CompShiftModel ds = Share.Global.SysInfo.CompShift.Where(q => q.wDateShift == wDateShift).FirstOrDefault();
                    wFmTime = wToTime = null;
                    wFmDate = wToDate = null;
                    wToDate = ds.wEndDateTime < DateTime.Today.AddYears(-1000) ? DateTime.Now.AddHours(1).Date : ds.wEndDateTime.Date;
                    wFmDate = ds.wStartDateTime.Date;
                    wToTime = ds.wEndDateTime < DateTime.Today.AddYears(-1000) ? DateTime.Now.AddHours(1) : ds.wEndDateTime;
                    wFmTime = ds.wStartDateTime;
                } else {
                    wFmDate = wToDate = null;
                    wFmTime = wToTime = null;
                    RaisePropertyChanged("wFmTime");
                    RaisePropertyChanged("wToTime");
                }
            }
        }

        public DateTime? wFmDateTime;
        public DateTime? wToDateTime;

        public DateTime? wFmDate {
            get { return wFmDateTime; }
            set {
                if (value == null) {
                    Set(() => wFmDate, ref wFmDateTime, value);
                    RaisePropertyChanged("wFmDate");
                    return;
                }

                //if (((DateTime)value).Date + (wFmDateTime == null ? ((DateTime)value).TimeOfDay : ((DateTime)wFmDateTime).TimeOfDay) <= wToDateTime || wToDateTime == null) {
                //    Set(() => wFmDate, ref wFmDateTime, ((DateTime)value).Date + (wFmDateTime == null ? ((DateTime)value).TimeOfDay : ((DateTime)wFmDateTime).TimeOfDay));
                //} else {
                //    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgCheckFmDate, ((DateTime)wToDateTime).ToString(IsShowTime ? ConstantString.STR_DATETIME : ConstantString.STR_DATE)));
                //}
                Set(() => wFmDate, ref wFmDateTime, ((DateTime)value).Date + (wFmDateTime == null ? ((DateTime)value).TimeOfDay : ((DateTime)wFmDateTime).TimeOfDay));
                if (((DateTime)value).Date + (wFmDateTime == null ? ((DateTime)value).TimeOfDay : ((DateTime)wFmDateTime).TimeOfDay) > wToDateTime && wToDateTime != null) {
                    wToDate = null;
                    wToTime = null;
                    wToDateTime = null;
                }
            }
        }

        public DateTime? wToDate {
            get { return wToDateTime; }
            set {
                if (value == null) {
                    Set(() => wToDate, ref wToDateTime, value);
                    RaisePropertyChanged("wToDate");
                    return;
                }

                if (((DateTime)value).Date + (wToDateTime == null ? ((DateTime)value).TimeOfDay : ((DateTime)wToDateTime).TimeOfDay) >= wFmDateTime || wFmDateTime == null) {
                    Set(() => wToDate, ref wToDateTime, ((DateTime)value).Date + (wToDateTime == null ? ((DateTime)value).TimeOfDay : ((DateTime)wToDateTime).TimeOfDay));
                } else {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgCheckToDate, ((DateTime)wFmDateTime).ToString(IsShowTime ? ConstantString.STR_DATETIME : ConstantString.STR_DATE)));
                }

                if (VisShowTime != Visibility.Visible && wToDateTime != null && wToTime != null) {
                    wToTime = wToDateTime.Value.AddHours(23 + (wToDateTime.Value.Hour * -1))
                                               .AddMinutes(59 + (wToDateTime.Value.Minute * -1))
                                               .AddSeconds(59 + (wToDateTime.Value.Second * -1));
                }
            }
        }

        public DateTime? wFmTime {
            get { return wFmDateTime; }
            set {
                if (value == null) {
                    Set(() => wFmTime, ref wFmDateTime, value);
                    return;
                }

                if (wFmDateTime == null) {
                    if (wToDateTime == null) {
                        wFmDate = DateTime.Today;
                    } else {
                        wFmDate = wToDateTime;
                    }
                }

                //if (((DateTime)wFmDateTime).Date + ((DateTime)value).TimeOfDay <= wToDateTime || wToDateTime == null) {
                //    Set(() => wFmTime, ref wFmDateTime, ((DateTime)wFmDateTime).Date + ((DateTime)value).TimeOfDay);
                //} else {
                //    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgCheckFmDate, ((DateTime)wToDateTime).ToString(IsShowTime ? ConstantString.STR_DATETIME : ConstantString.STR_DATE)));
                //}

                Set(() => wFmTime, ref wFmDateTime, ((DateTime)wFmDateTime).Date + ((DateTime)value).TimeOfDay);
                if (((DateTime)wFmDateTime).Date + ((DateTime)value).TimeOfDay > wToDateTime && wToDateTime != null) {
                    wToDate = null;
                    wToTime = null;
                    wToDateTime = null;
                }
            }
        }

        private bool __showToDate = true;
        public bool ShowToDate {
            get { return __showToDate; }
            set { Set(() => ShowToDate, ref __showToDate, value); }
        }

        public DateTime? wToTime {
            get { return wToDateTime; }
            set {
                if (value == null) {
                    Set(() => wToTime, ref wToDateTime, value);
                    return;
                }

                bool _nullCheck = false;

                if (wToDateTime == null) {
                    if (wFmDateTime == null) {
                        wToDate = DateTime.Today;
                    } else {
                        wToDate = wFmDateTime;
                    }
                    _nullCheck = true;
                }

                if (((DateTime)wToDateTime).Date + ((DateTime)value).TimeOfDay >= wFmDateTime || wFmDateTime == null) {
                    Set(() => wToTime, ref wToDateTime, ((DateTime)wToDateTime).Date + ((DateTime)value).TimeOfDay);
                } else {
                    if (_nullCheck) {
                        wToDate = null;
                    }
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgCheckToDate, ((DateTime)wFmDateTime).ToString(IsShowTime ? ConstantString.STR_DATETIME : ConstantString.STR_DATE)));
                }
            }
        }

        private bool _isEnabled = true;
        public bool wIsEnabled {
            get { return _isEnabled; }
            set { Set(() => wIsEnabled, ref _isEnabled, value); }
        }

        public void Reset() {
            wDateShift = "";
            wFmDate = wToDate = null;
            wFmTime = wToTime = null;
            RaisePropertyChanged("wFmTime");
            RaisePropertyChanged("wToTime");
        }

        public ShortSearchPanelItemModel ToShortItem() {
            string _desc = string.Empty;
            string _descFrom = string.Empty;
            string _descTo = string.Empty;
            if (wFmDate != null) {
                _descFrom = ((DateTime)wFmDate).ToString(ConstantString.STR_DATE);

            }
            if (VisShowTime == Visibility.Visible && wFmTime != null) {
                _descFrom = string.Format("{0} {1}", _descFrom, ((DateTime)wFmTime).ToString(ConstantString.STR_DATE_HOURMIN));
            }

            if (wToDate != null) {
                _descTo = ((DateTime)wToDate).ToString(ConstantString.STR_DATE);
            }
            if (VisShowTime == Visibility.Visible && wToTime != null) {
                _descTo = string.Format("{0} {1}", _descTo, ((DateTime)wToTime).ToString(ConstantString.STR_DATE_HOURMIN));
            }

            if (!string.IsNullOrEmpty(_descFrom) || !string.IsNullOrEmpty(_descTo)) {
                _desc = string.Format("{0} {1} {2}", _descFrom, Lang.global_txtTo, _descTo);
            }

            return new ShortSearchPanelItemModel() { ItemTitle = txtDate, ItemValue = _desc };
        }

        private string _wFmTimeText;
        public string wFmTimeText {
            get {
                return _wFmTimeText;
            }
            set {
                Set(() => wFmTimeText, ref _wFmTimeText, value);
                //if (string.IsNullOrEmpty(wChangeText) && wChangeText.Length == 3 && wChangeText.LastIndexOf(":") == 2) {
                //    DateTimePart = Xceed.Wpf.Toolkit.DateTimePart.Minute;
                //}
            }
        }

        private string _wToTimeText;
        public string wToTimeText {
            get {
                return _wToTimeText;
            }
            set {
                Set(() => wToTimeText, ref _wToTimeText, value);

            }
        }

        private string _FmTimeTextDown;
        public string FmTimeTextDown {
            get {
                return _FmTimeTextDown;
            }
            set {
                Set(() => FmTimeTextDown, ref _FmTimeTextDown, value);
            }
        }

        private string _ToTimeTextDown;
        public string ToTimeTextDown {
            get {
                return _ToTimeTextDown;
            }
            set {
                Set(() => ToTimeTextDown, ref _ToTimeTextDown, value);
            }
        }

        private Xceed.Wpf.Toolkit.DateTimePart _FmDateTimePart;
        public Xceed.Wpf.Toolkit.DateTimePart FmDateTimePart {
            get {
                return _FmDateTimePart;
            }
            set {
                Set(() => FmDateTimePart, ref _FmDateTimePart, value);
            }
        }

        private Xceed.Wpf.Toolkit.DateTimePart _ToDateTimePart;
        public Xceed.Wpf.Toolkit.DateTimePart ToDateTimePart {
            get {
                return _ToDateTimePart;
            }
            set {
                Set(() => ToDateTimePart, ref _ToDateTimePart, value);
            }
        }

        private ICommand _LostKeyFocusFmCommand;
        public ICommand LostKeyFocusFmCommand {
            get {
                if (_LostKeyFocusFmCommand == null) {
                    _LostKeyFocusFmCommand = new RelayCommand<string>((param) => OnLostKeyFocusFmData(param));
                }
                return _LostKeyFocusFmCommand;
            }
        }

        private ICommand _LostKeyFocusToCommand;
        public ICommand LostKeyFocusToCommand {
            get {
                if (_LostKeyFocusToCommand == null) {
                    _LostKeyFocusToCommand = new RelayCommand<string>((param) => OnLostKeyFocusToData(param));
                }
                return _LostKeyFocusToCommand;
            }
        }

        private ICommand _KeyDownFmCommand;
        public ICommand KeyDownFmCommand {
            get {
                if (_KeyDownFmCommand == null) {
                    _KeyDownFmCommand = new RelayCommand<string>((param) => OnKeyDownFmData(param));
                }
                return _KeyDownFmCommand;
            }
        }

        private ICommand _KeyUpFmCommand;
        public ICommand KeyUpFmCommand {
            get {
                if (_KeyUpFmCommand == null) {
                    _KeyUpFmCommand = new RelayCommand<object>((param) => OnKeyUpFmData(param));
                }
                return _KeyUpFmCommand;
            }
        }

        private ICommand _KeyDownToCommand;
        public ICommand KeyDownToCommand {
            get {
                if (_KeyDownToCommand == null) {
                    _KeyDownToCommand = new RelayCommand<string>((param) => OnKeyDownToData(param));
                }
                return _KeyDownToCommand;
            }
        }

        private ICommand _KeyUpToCommand;
        public ICommand KeyUpToCommand {
            get {
                if (_KeyUpToCommand == null) {
                    _KeyUpToCommand = new RelayCommand<object>((param) => OnKeyUpToData(param));
                }
                return _KeyUpToCommand;
            }
        }

        private void OnLostKeyFocusFmData(string wTimeText) {
            wFmTimeText = FormatTime(wTimeText);
            RaisePropertyChanged("wFmTimeText");
        }

        private void OnLostKeyFocusToData(string wTimeText) {
            wToTimeText = FormatTime(wTimeText);
            RaisePropertyChanged("wToTimeText");
        }

        private void OnKeyDownFmData(string wTimeText) {
            FmTimeTextDown = wTimeText;
        }

        private void OnKeyUpFmData(object timerPicker) {
            if (timerPicker is Xceed.Wpf.Toolkit.TimePicker) {
                Xceed.Wpf.Toolkit.TimePicker _timePicker = timerPicker as Xceed.Wpf.Toolkit.TimePicker;
                if (IsMatchFormat(FmTimeTextDown, _timePicker.Text, _timePicker.CurrentDateTimePart)) {
                    _timePicker.CurrentDateTimePart = Xceed.Wpf.Toolkit.DateTimePart.Minute;
                }
            }

            //if (IsMatchFormat(FmTimeTextDown, wTimeText, FmDateTimePart)) {
            //    FmDateTimePart = Xceed.Wpf.Toolkit.DateTimePart.Minute;
            //}
        }

        private void OnKeyDownToData(string wTimeText) {
            ToTimeTextDown = wTimeText;
        }

        private void OnKeyUpToData(object timerPicker) {
            if (timerPicker is Xceed.Wpf.Toolkit.TimePicker) {
                Xceed.Wpf.Toolkit.TimePicker _timePicker = timerPicker as Xceed.Wpf.Toolkit.TimePicker;
                if (IsMatchFormat(ToTimeTextDown, _timePicker.Text, _timePicker.CurrentDateTimePart)) {
                    _timePicker.CurrentDateTimePart = Xceed.Wpf.Toolkit.DateTimePart.Minute;
                }
            }

            //if (IsMatchFormat(ToTimeTextDown, _timePicker.Text, ToDateTimePart)) {
            //ToDateTimePart = Xceed.Wpf.Toolkit.DateTimePart.Minute;
            //}
        }

        private bool IsMatchFormat(string strDown, string strUp, Xceed.Wpf.Toolkit.DateTimePart dateTimePart) {
            if (!string.IsNullOrEmpty(strDown) &&
                    Regex.IsMatch(strDown, @"^[\d]{2}$") &&
                    Convert.ToInt32(strDown) < 24 &&
                    dateTimePart != Xceed.Wpf.Toolkit.DateTimePart.Other &&
                    Regex.IsMatch(strUp, @"^[\d]{2}:[\d]{2}:[\d]{2}||[\d]{2}:[\d]{2}$")) {
                return true;
            } else {
                return false;
            }
        }

        private string FormatTime(string wTimeText) {
            string wFormatTime = string.Empty;
            if (wTimeText != null) {
                if (Regex.IsMatch(wTimeText, @"^[\d]{2}:[\d]{2}:[\d]{2}$")) {//為了減少執行下面代碼的次數,滿足情況的直接返回
                    return wTimeText;
                }

                if (Regex.IsMatch(wTimeText, @"^[\d]{1,4}:[\d]{1,4}$")) {
                    string wFirstPart = wTimeText.Substring(0, wTimeText.IndexOf(":"));
                    string wSecondPart = wTimeText.Substring(wTimeText.IndexOf(":") + 1);
                    if (wFirstPart.Length % 2 != 0) {
                        wFormatTime = wFirstPart.Insert(0, "0");//奇數補0
                    } else {
                        wFormatTime = wFirstPart;
                    }

                    if (wSecondPart.Length % 2 != 0) {
                        wFormatTime += wSecondPart.Insert(0, "0");//奇數補0
                    } else {
                        wFormatTime += wSecondPart;
                    }
                } else if (Regex.IsMatch(wTimeText, @"^[\d]{3,6}$")) {
                    if (wTimeText.Length % 2 != 0) {
                        wFormatTime = wTimeText.Insert(0, "0");//hh:mm 516-->05:16
                    } else {
                        wFormatTime = wTimeText;
                    }
                } else {
                    wFormatTime = wTimeText;
                }

                if (wFormatTime.Length == 4) {//hh:mm
                    wFormatTime = wFormatTime.Insert(2, ":");
                } else if (wFormatTime.Length == 6) {//hh:mm:ss
                    wFormatTime = wFormatTime.Insert(2, ":").Insert(5, ":");
                } else {
                    wFormatTime = wTimeText;//都不是的直接返回原來的
                }
            }
            return wFormatTime;
        }
    }
}