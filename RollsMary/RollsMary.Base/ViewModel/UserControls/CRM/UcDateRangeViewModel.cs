using System;
using System.Windows;
using RollsMary.Share.Global.Constants;

namespace RollsMary.Base.ViewModel.UserControls.CRM {
    public class UcDateRangeViewModel : ViewModelBase {
        public UcDateRangeViewModel() {
            //initialize from and to date
            wFmDate = DateTime.UtcNow.AddHours(8).AddMonths(-1);
            wToDate = DateTime.UtcNow.AddHours(8);
        }

        #region Command 


        #endregion Command


        #region settings



        private bool _isShowTimePeriod = false;
        public bool IsShowTimePeriod {
            get { return _isShowTimePeriod; }
            set {
                Set(() => IsShowTimePeriod, ref _isShowTimePeriod, value);
                RaisePropertyChanged("VisTimePeriod");
            }
        }

        private bool _isShowDateRange = false;
        public bool IsShowDateRange {
            get { return _isShowDateRange; }
            set {
                Set(() => IsShowDateRange, ref _isShowDateRange, value);
                RaisePropertyChanged("VisDateRange");
            }
        }


        private bool _isTimePeriodEnabled = true;
        public bool wIsTimePeriodEnabled {
            get { return _isTimePeriodEnabled; }
            set { Set(() => wIsTimePeriodEnabled, ref _isTimePeriodEnabled, value); }
        }

        private bool _isDateRangeEnabled = true;
        public bool wIsDateRangeEnabled {
            get { return _isDateRangeEnabled; }
            set { Set(() => wIsDateRangeEnabled, ref _isDateRangeEnabled, value); }
        }

        public Visibility VisTimePeriod { get { return _isShowTimePeriod ? Visibility.Visible : Visibility.Collapsed; } }
        public Visibility VisDateRange { get { return IsShowDateRange ? Visibility.Visible : Visibility.Collapsed; } }


        #endregion settings

        #region Getters and setters

        private DateTime? _wFmDate;
        public DateTime? wFmDate {
            get {
                return _wFmDate;
            }
            set {
                Set(() => wFmDate, ref _wFmDate, value);
            }
        }

        private DateTime? _wToDate;
        public DateTime? wToDate {
            get {

                return _wToDate;

            }
            set {
                Set(() => wToDate, ref _wToDate, value);
            }
        }

        private string __selectdTimePeriodType;
        public string SelectdTimePeriodType { get { return __selectdTimePeriodType; } set { Set(() => SelectdTimePeriodType, ref __selectdTimePeriodType, value); UpdateDate(SelectdTimePeriodType); } }

        #endregion Getters and ssetters

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.UCDATERANGE;
            ModuleTitle = "Uc Date Range";
        }

        public string ToString() {
            string _str = string.Empty;
            return _str;
        }

        public void UpdateDate(string timePeriodTpe) {
            if (timePeriodTpe == "YEAR") {
                wFmDate = DateTime.UtcNow.AddHours(8).AddYears(-1);
                wToDate = DateTime.UtcNow.AddHours(8);
            } else if (timePeriodTpe == "MONTH") {
                wFmDate = DateTime.UtcNow.AddHours(8).AddMonths(-1);
                wToDate = DateTime.UtcNow.AddHours(8);
            } else if (timePeriodTpe == "WEEK") {
                wFmDate = DateTime.UtcNow.AddHours(8).AddDays(-7);
                wToDate = DateTime.UtcNow.AddHours(8);
            }
        }
    }
}
