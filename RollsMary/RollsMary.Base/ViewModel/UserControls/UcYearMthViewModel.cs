using RollsMary.Base.BaseService;
using RollsMary.Base.Model;
using RollsMary.Base.Service;
using RollsMary.Share.Global;
using RollsMary.Share.OptionItem;
using RollsMary.Share.Resources;
using System;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;

namespace RollsMary.Base.ViewModel.UserControls {
    public class UcYearMthViewModel : ViewModelBase, IShortItem {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcYearMthViewModel>(TypeKey);
        }

        public delegate void SelectionChangedEventHandler(object sender, EventArgs e);
        public event SelectionChangedEventHandler YearSelectionChanged;
        public event SelectionChangedEventHandler MonthSelectionChanged;
        private int? __compNo, __showNoOfRecord;
        private string __periodCodeIn, __showType, __yearMth, __year, __month, __bindingPeriodCodeIn, __bindingYearMth;
        private string __fieldLabel;
        private bool __loadDDS, __needSelectAll;
        public int CompNo { set { __compNo = value; } }
        public string ShowType { set { __showType = value; } }
        public int ShowNoOfRecord { set { __showNoOfRecord = value; } }
        public bool NeedSelectAll { set { __needSelectAll = value; } }

        public delegate void LoadedDataHandler(object sender, EventArgs e);

        public event LoadedDataHandler LoadedData;
        public const string IsYearVisiblePropertyName = "Yes";
        public const string IsMonthVisiblPropertyName = "Yes";

        private BaseRepository _repository = new BaseRepository();

        public UcYearMthViewModel() {
            __loadDDS = false;
            __showNoOfRecord = 72;

            TbYear = Lang.txtYearMth;
            __compNo = LoginInfo.wCompNo;
            __showType = "G"; // Group 


            LoadData();
        }

        #region getter and setter
        public string Label {
            set {
                __fieldLabel = value;
                if (!string.IsNullOrEmpty(__fieldLabel)) {
                    TbYear = __fieldLabel;
                }
            }
        }

        public string IsYearVisible {
            get {
                return VisYear == Visibility.Visible ? "Yes" : "No";
            }
            set {
                if (value.ToLower() == "No")
                    VisYear = Visibility.Collapsed;
                else
                    VisYear = Visibility.Visible;
            }
        }
        public string IsMonthVisible {
            get {
                return VisVisMonth == Visibility.Visible ? "Yes" : "No";
            }
            set {
                if (value.ToLower() == "No")
                    VisVisMonth = Visibility.Collapsed;
                else
                    VisVisMonth = Visibility.Visible;
            }
        }

        private Visibility _VisYear;
        public Visibility VisYear {
            get { return _VisYear; }
            set {
                Set(() => VisYear, ref _VisYear, value);
            }
        }

        private Visibility _VisVisMonth;
        public Visibility VisVisMonth {
            get { return _VisVisMonth; }
            set {
                Set(() => VisVisMonth, ref _VisVisMonth, value);
            }
        }

        private string _Year;
        public string Year {
            get { return _Year; }
            set {
                Set(() => Year, ref _Year, value);
            }
        }

        private string _TbYear;
        public string TbYear {
            get { return _TbYear; }
            set {
                Set(() => TbYear, ref _TbYear, value);
            }
        }

        //public string YearMth {
        //    get {
        //        __yearMth = 
        //    }
        //}

        private ObservableCollection<GetSettlePeriodListResult> _YearLst;
        public ObservableCollection<GetSettlePeriodListResult> YearLst {
            get { return _YearLst; }
            set {
                Set(() => YearLst, ref _YearLst, value);
            }
        }

        private MonthLst _mthlst;
        public MonthLst MthLst {
            get { return _mthlst; }
            set {
                Set(() => MthLst, ref _mthlst, value);
            }
        }

        private GetSettlePeriodListResult _SelectYear;
        public GetSettlePeriodListResult SelectYear {
            get { return _SelectYear; }
            set {
                bool isChange = false;
                if (value == null && _SelectYear == null) {
                    isChange = false;
                } else if (value == null || _SelectYear == null) {
                    isChange = true;
                } else {
                    isChange = value.wYear == _SelectYear.wYear;
                }
                Set(() => SelectYear, ref _SelectYear, value);
                if (isChange && YearSelectionChanged != null) {
                    YearSelectionChanged(value, new EventArgs());
                }
            }
        }

        private GeneralStatus _SelectMonth;
        public GeneralStatus SelectMonth {
            get { return _SelectMonth; }
            set {
                bool isChange = false;
                if (value == null && _SelectMonth == null) {
                    isChange = false;
                } else if (value == null || _SelectMonth == null) {
                    isChange = true;
                } else {
                    isChange = value.Key == _SelectMonth.Key;
                }
                Set(() => SelectMonth, ref _SelectMonth, value);
                if (isChange && MonthSelectionChanged != null) {
                    MonthSelectionChanged(value, new EventArgs());
                }
            }
        }

        public string BindingPeriodCodeIn {
            get {
                __bindingPeriodCodeIn = GetComboValue();
                return __bindingPeriodCodeIn;
            }
            set {
                // "0" - select all
                if (!string.IsNullOrEmpty(value) && (value.Length >= 10 || value == "0")) {
                    value = (value == "0") ? new String('0', 12) : value;
                    __bindingPeriodCodeIn = value;
                    __year = value.Substring(3, 4);
                    __month = value.Substring(7, 2);
                    SearchPeriod();
                }
            }
        }

        public string YearMth {
            get {
                __yearMth = GetYearMth();
                return __yearMth;
            }
        }

        public string BindingYearMth {
            get {
                __bindingYearMth = GetYearMth();
                return __bindingYearMth;
            }
            set {
                // "0" - select all
                if (!string.IsNullOrEmpty(value) && (value.Length == 6 || value == "0")) {
                    value = (value == "0") ? new String('0', 6) : value;
                    __bindingYearMth = value;
                    __year = value.Substring(0, 4);
                    __month = value.Substring(4, 2);
                    SearchPeriod();
                }
            }
        }

        #endregion

        #region function

        private async void LoadData() {
            GetSettlePeriodListRt pRt = new GetSettlePeriodListRt() {
                pCompNo = __compNo ?? -1,
                pShowType = __showType
            };

            var rp = await _repository.GetSettlePeriodList(pRt);
            if (rp.wLst != null) { }
            YearLst = new ObservableCollection<GetSettlePeriodListResult>(rp.wLst.GroupBy(q => q.wYear).Select(g => g.FirstOrDefault()).Select(z => new GetSettlePeriodListResult() { wYear = z.wYear }));
            if (rp.wLst != null && __needSelectAll) {

                YearLst.Add(new GetSettlePeriodListResult() { wYear = Lang.txtSearchComboEmpty, wMonth = Lang.txtSearchComboEmpty });
            }
            string __year = SelectYear == null ? string.Empty : SelectYear.wYear;
            string _month = SelectMonth == null ? string.Empty : SelectMonth.Key;

            if (YearLst.Count > 0) {
                if (__year == "") {
                    SelectYear = YearLst.First();
                } else {
                    SelectYear = YearLst.FirstOrDefault(q => q.wYear == __year);
                }
            }

            MthLst = new MonthLst();
            if (_month != string.Empty) {
                SelectMonth = MthLst.FirstOrDefault(q => q.Key == _month);
            }

            __loadDDS = true;
            SearchPeriod();
        }

        private void SearchPeriod() {
            if (__loadDDS) {
                if (__bindingPeriodCodeIn != null) {
                    RollsMary.Share.Utils.GetPeriodCodeInYearMth(__bindingPeriodCodeIn, ref __year, ref __month);

                    SelectYear = YearLst.FirstOrDefault(q => q.wYear == __year);
                    SelectMonth = MthLst.FirstOrDefault(q => q.Key == __month);
                } else if (__bindingYearMth != __month) {
                    __year = __bindingYearMth.Substring(0, 4);
                    __month = __bindingYearMth.Substring(4, 2);
                    SelectYear = YearLst.FirstOrDefault(q => q.wYear == __year);
                    SelectMonth = MthLst.FirstOrDefault(q => q.Key == __month);
                } else {
                    if (SelectYear == null) {
                        SelectYear = YearLst.FirstOrDefault();
                    }
                    if (SelectMonth == null) {
                        SelectMonth = MthLst.FirstOrDefault();
                    }
                }
                if (LoadedData != null) LoadedData(this, new EventArgs());
            }
        }

        private string GetComboValue() {
            __periodCodeIn = LoginInfo.wPeriodCodeIn;
            if (SelectYear != null && SelectMonth != null) {
                __year = SelectYear.wYear;
                __month = SelectMonth.Key;
                if (__showType == "G") {
                    __periodCodeIn = __compNo.ToString() + "_" + __year + __month + "_00";
                } else {
                    __periodCodeIn = __year + __month + "_00";
                }
            }
            return __periodCodeIn;
        }

        private string GetYearMth() {
            __yearMth = "";
            if (__loadDDS == true) {
                if (SelectYear != null && SelectMonth != null) {
                    if (SelectYear.wYear != Lang.txtSearchComboEmpty) // select all
                    {
                        __year = SelectYear.wYear;
                        __month = SelectMonth.Key;
                        __yearMth = __year + __month;
                    }
                }
            } else {
                __yearMth = __year + __month;
            }
            return __yearMth;
        }

        public void Reset() {
            if (__loadDDS)
                SearchPeriod();
        }

        #endregion

        public string ToString() {
            string _str = string.Empty;
            return _str;
        }

        public ShortSearchPanelItemModel ToShortItem() {
            return new ShortSearchPanelItemModel() { ItemTitle = TbYear, ItemValue = "" };
        }
    }
}
