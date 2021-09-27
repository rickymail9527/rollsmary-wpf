using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Windows;
using System.Windows.Input;

namespace RollsMary.Base.ViewModel.UserControls {

    public class UcDateShiftViewModel : ViewModelBase, IShortItem {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcDateShiftViewModel>(TypeKey);
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.UCDATESHIFT;
            ModuleTitle = "Uc Date SHIFT";
            DateCommand = new RelayCommand(Date_Changed);
        }

        private List<Share.Models.Option> __ShiftItemSource = Share.Global.OptionLst.ShiftLst.Options;
        public List<Share.Models.Option> ShiftItemSource { get { return __ShiftItemSource; } set { Set(() => ShiftItemSource, ref __ShiftItemSource, value); } }

        private string _wDateShiftText = Lang.global_txtShiftNo;
        public string wDateShiftText { get { return _wDateShiftText; } set { Set(() => wDateShiftText, ref _wDateShiftText, value); } }


        private DateTime? _wDate;

        public DateTime? wDate {
            get { return _wDate; }
            set { Set(() => wDate, ref _wDate, value); }
        }

        private DateTime? _wToDate;

        public DateTime? wToDate {
            get { return _wToDate; }
            set { Set(() => wToDate, ref _wToDate, value); }
        }

        private string _wShift = "1";

        public string wShift {
            get { return _wShift; }
            set { Set(() => wShift, ref _wShift, value); }
        }

        private bool _isEnabled = true;
        public bool wIsEnabled {
            get { return _isEnabled; }
            set { Set(() => wIsEnabled, ref _isEnabled, value); }
        }

        private Visibility _isToDateVisibile = Visibility.Collapsed;
        public Visibility wIsToDateVisibile {
            get { return _isToDateVisibile; }
            set { Set(() => wIsToDateVisibile, ref _isToDateVisibile, value); }
        }

        public ICommand DateCommand { get; set; }

        public void Reset() {
            wDate = null;
            wToDate = null;
            wShift = "1";
        }

        public string ToString() {
            string _str = string.Empty;
            return _str;
        }

        private void Date_Changed() {
            if (_wToDate != null && _wDate != null) {
                if (_wToDate < _wDate) {
                    wToDate = wDate;
                }
            }
        }

        public ShortSearchPanelItemModel ToShortItem() {
            string _desc = string.Empty;
            if (wDate != null) {
                _desc = ((DateTime)wDate).ToString(ConstantString.STR_DATE);
            }
            if (wIsToDateVisibile == Visibility.Visible) {
                if (!string.IsNullOrEmpty(_desc)) {
                    _desc += " ";
                }
                _desc += ((DateTime)wToDate).ToString(ConstantString.STR_DATE); ;
            }
            if (!string.IsNullOrEmpty(wShift)) {
                var _shiftDesc = ShiftItemSource.Where(s => s.Key == wShift).Select(s => s.Title).FirstOrDefault();
                if (!string.IsNullOrEmpty(_shiftDesc)) {
                    _desc += " " + _shiftDesc;
                }

            }
            return new ShortSearchPanelItemModel() { ItemTitle = wDateShiftText, ItemValue = _desc };
        }
    }
}