using GalaSoft.MvvmLight.Command;
using RollsMary.CreditControl.Model;
using RollsMary.CreditControl.View;
using RollsMary.Share.Resources;
using System;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;
using System.Windows.Input;


namespace RollsMary.CreditControl.ViewModel.UserControls {
    public class FilterCategoryViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<FilterCategoryViewModel>(TypeKey);
        }

        public delegate void FilterItemChangeHandler(object sender, EventArgs e);
        public event FilterItemChangeHandler FilterItemChange;

        public int AllDataCount = 0;
        public int AllDataCurr = 0;
        private int _LoadRecordCount = 20;

        //Data Binding
        private ObservableCollection<FilterCategoryModel> _FilterCategoryListFull = new ObservableCollection<FilterCategoryModel>();
        public ObservableCollection<FilterCategoryModel> FilterCategoryListFull {
            get { return _FilterCategoryListFull; }
            set {
                Set(() => FilterCategoryListFull, ref _FilterCategoryListFull, value);
                AllDataCount = value.Count();
                AllDataCurr = 0;
                FilterCategoryList = new ObservableCollection<FilterCategoryModel>();
                AddAllFilterData(_LoadRecordCount);
            }
        }

        private ObservableCollection<FilterCategoryModel> _FilterCategoryList = new ObservableCollection<FilterCategoryModel>();
        public ObservableCollection<FilterCategoryModel> FilterCategoryList {
            get { return _FilterCategoryList; }
            set { Set(() => FilterCategoryList, ref _FilterCategoryList, value); }
        }

        private FilterCategoryModel _FilterItem;
        public FilterCategoryModel FilterItem {
            get { return _FilterItem; }
            set {
                Set(() => FilterItem, ref _FilterItem, value);
                FilterItemChange(FilterItem, new EventArgs());
            }
        }

        private Char _SubsidiaryMode;
        public Char SubsidiaryMode {
            get { return _SubsidiaryMode; }
            set {
                Set(() => SubsidiaryMode, ref _SubsidiaryMode, value);
            }
        }

        private ICommand _LoadRecord;
        public ICommand LoadRecord {
            get {
                if (_LoadRecord == null) {
                    _LoadRecord = new RelayCommand(() => AddAllFilterData(AllDataCurr + _LoadRecordCount));
                }
                return _LoadRecord;
            }
        }

        private RelayCommand<object> _PopPageCommand;
        public RelayCommand<object> PopPageCommand {
            get {
                if (_PopPageCommand == null) {
                    _PopPageCommand = new RelayCommand<object>((param) => Pop_Page(param));
                }
                return _PopPageCommand;
            }
        }

        private Visibility _VisStatus = Visibility.Visible;
        public Visibility VisStatus { get { return _VisStatus; } set { Set(() => VisStatus, ref _VisStatus, value); } }

        private void AddAllFilterData(int pRecordCount) {
            if (pRecordCount != AllDataCount + _LoadRecordCount) {
                if (pRecordCount > AllDataCount)
                    pRecordCount = AllDataCount;

                foreach (FilterCategoryModel item in _FilterCategoryListFull.Skip(AllDataCurr).Take(_LoadRecordCount).ToList()) {
                    FilterCategoryList.Add(item);
                }
                AllDataCurr = pRecordCount;
                RaiseProperty();
            }
        }

        private void RaiseProperty() {
            this.RaisePropertyChanged("FilterCategoryList");
        }

        private void Pop_Page(object pValue) {
            string _pPage = (pValue as object[])[0].ToString();
            string _pAgentCodeIn = (pValue as object[])[1].ToString();

            switch (_pPage) {
                case "AgentSummary":
                    CreatePopup_AgentSummary(_pAgentCodeIn);
                    break;
                case "IOUOutstanding_ALL":
                    CreatePopup(typeof(CCAgentIOUOsView), "", new AgentCreditControlModel() { bAgentCodeIn = _pAgentCodeIn, pIncludeSubsidiary = IsTotal ? 'Y' : 'N', pOverdueOnly = 'N', pPenaltyOnly = 'N', pBadDebtOnly = IsBadDebtOnly }, true);
                    break;
                case "IOUOutstanding_Overdue":
                    CreatePopup(typeof(CCAgentIOUOsView), "", new AgentCreditControlModel() { bAgentCodeIn = _pAgentCodeIn, pIncludeSubsidiary = IsTotal ? 'Y' : 'N', pOverdueOnly = 'Y', pPenaltyOnly = 'N', pBadDebtOnly = IsBadDebtOnly }, true);
                    break;
                case "IOUOutstanding_Penalty":
                    CreatePopup(typeof(CCAgentIOUOsView), "", new AgentCreditControlModel() { bAgentCodeIn = _pAgentCodeIn, pIncludeSubsidiary = IsTotal ? 'Y' : 'N', pPenaltyOnly = 'Y' }, true);
                    break;
                case "Credit":
                    CreatePopup(typeof(CCAgentCreditView), "", new AgentCreditControlModel() { bAgentCodeIn = _pAgentCodeIn, wStatus = 'O' }, true);
                    break;
                case "IOUOutstanding_TtlStore":
                    CreatePopup(typeof(CCAgentStoreView), "", new AgentCreditControlModel() { bAgentCodeIn = _pAgentCodeIn, pIncludeSubsidiary = IsTotal ? 'Y' : 'N' }, true);
                    break;
                case "IsFreezed":
                    CreatePopup(typeof(CCAgentFreezeView), "", new AgentCreditControlModel() { bAgentCodeIn = _pAgentCodeIn, pIsFreezed = 'Y' }, true);
                    break;
            }
        }

        private bool __IsTotal = false;
        public bool IsTotal {
            get { return __IsTotal; }
            set {
                Set(() => IsTotal, ref __IsTotal, value);

                this.RaisePropertyChanged("Title1");
                this.RaisePropertyChanged("Title2");
                this.RaisePropertyChanged("Title3");
                this.RaisePropertyChanged("Title4");
                this.RaisePropertyChanged("Title5");
                this.RaisePropertyChanged("Title6");
            }
        }

        private char __IsBadDebtOnly = 'N';
        public char IsBadDebtOnly {
            get { return __IsBadDebtOnly; }
            set {
                Set(() => IsBadDebtOnly, ref __IsBadDebtOnly, value);
            }
        }

        public string Title1 { get { return IsTotal ? Lang.wTotalCreditDebit : Lang.global_txtSpecialIOULoan; } }
        public string Title2 { get { return IsTotal ? Lang.txtTtl + Lang.wCashChip_ToNew : Lang.wCashChip_ToNew; } }
        public string Title3 { get { return IsTotal ? Lang.txtTtl + Lang.wOverdueAmt : Lang.wOverdueAmt; } }
        public string Title4 { get { return IsTotal ? Lang.txtTtl + Lang.txtCredit : Lang.txtCredit; } }
        public string Title5 { get { return IsTotal ? Lang.txtTtl + Lang.wAlmostDue : Lang.wAlmostDue; } }
        public string Title6 { get { return IsTotal ? Lang.txtTtl + Lang.wPenalty : Lang.wPenalty; } }

    }



}