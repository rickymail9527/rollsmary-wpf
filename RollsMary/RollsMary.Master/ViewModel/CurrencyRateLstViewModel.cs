using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Master.MasterService;
using RollsMary.Master.Service;
using RollsMary.Master.View;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Controls;

namespace RollsMary.Master.ViewModel {
    public class CurrencyRateLstViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__ucPagerVM != null) {
                __ucPagerVM.PropertyChanged -= __ucPagerVM_PropertyChanged;
                __ucPagerVM.Cleanup();
            }
            __ucPagerVM = null;

            __searchPanelVM.Cleanup();
            __searchPanelVM = null;

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<CurrencyRateLstViewModel>(TypeKey);
        }

        #region private properties
        private IMasterRepository __repository;
        #endregion private properties

        #region requests
        #endregion requests

        //Constructor
        public CurrencyRateLstViewModel(IMasterRepository pRepository) {
            __repository = pRepository;
        }

        #region commands
        private RelayCommand<object> __editGrid;
        public RelayCommand<object> editGrid {
            get {
                if (__editGrid == null) {
                    __editGrid = new RelayCommand<object>((pRecord) => EditData(pRecord));
                }
                return __editGrid;
            }
        }

        private RelayCommand<object> __exportCommand;
        public RelayCommand<object> ExportCommand {
            get {
                if (__exportCommand == null) {
                    __exportCommand = new RelayCommand<object>((pListView) => OnExportCommand(pListView));
                }
                return __exportCommand;
            }
        }

        private RelayCommand<object> __exportAllCommand;
        public RelayCommand<object> ExportAllCommand {
            get {
                if (__exportAllCommand == null) {
                    __exportAllCommand = new RelayCommand<object>((pListView) => OnExportAllCommand(pListView));
                }
                return __exportAllCommand;
            }
        }
        #endregion commands

        #region getters and setters
        private SearchPanelViewModel __searchPanelVM;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (__searchPanelVM == null) {
                    __searchPanelVM = new SearchPanelViewModel(this.FunctionCd);
                    __searchPanelVM.SearchPanelModel = new List<Base.Model.SearchPanelModel>();

                    //_spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.AgentCodeIn, pSeq = 1, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    //_spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Location, pSeq = 2, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    //_spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Date, pSeq = 3, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    //_spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.DateTimePeriod, pSeq = 4, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    __searchPanelVM.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.CurrCode, pSeq = 1, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    __searchPanelVM.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcList1, pSeq = 2, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pUcList_ItemList = Share.Global.OptionLst.DateOrYearMthOptLst.Options, pUcList_ItemListName = null });
                    __searchPanelVM.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Date, pSeq = 3, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });

                    __searchPanelVM.UcList1VM.PropertyChanged += UcList1VM_PropertyChanged;
                    SetInitSearchPanel();
                    Set_CommandEnable(CommandLst.ResetCommand, true);
                }
                return __searchPanelVM;
            }
            private set {
                __searchPanelVM = value;
            }
        }

        private UcPagerViewModel __ucPagerVM;
        public UcPagerViewModel UcPagerVM {
            get {
                if (__ucPagerVM == null) {
                    __ucPagerVM = new UcPagerViewModel();
                    __ucPagerVM.PropertyChanged += __ucPagerVM_PropertyChanged;
                }
                return __ucPagerVM;
            }
        }

        private ObservableCollection<GetCurrencyRateResult> __currencyRateDataList;
        public ObservableCollection<GetCurrencyRateResult> CurrencyRateDataList {
            get {
                return __currencyRateDataList;
            }
            set {
                Set(() => CurrencyRateDataList, ref __currencyRateDataList, value);
            }
        }

        //public string wDisplayDate {
        //    get {
        //        if (SearchPanelVM.UcList1VM.SelectedItem.Key == "Date") {
        //            return "Y";
        //        } else {
        //            return "N";
        //        }
        //    }
        //}
        //public string wDisplayYearMth {
        //    get {
        //        if (SearchPanelVM.UcList1VM.SelectedItem.Key == "YearMth") {
        //            return "Y";
        //        } else {
        //            return "N";
        //        }
        //    }
        //}

        private string __HideColumns = "30";

        public string HideColumns { get { return __HideColumns; } set { Set(() => HideColumns, ref __HideColumns, value); } }
        #endregion

        #region public functions
        public override void Set_ViewModel() {
            FunctionCd = Share.Global.Constants.ViewModelCode.CURRENCY_RATE_LST;
            TitleName = Lang.typeCURRENCY_RATE_LST_Core;
            //@@ModuleTitle = this.TitleName;
            base.Set_ViewModel();
        }

        //public override void Set_InitObject(object pInitObject, object pPassbackObject, ActionType pActionType = ActionType.NONE) {
        //    if (pPassbackObject is SearchPanelViewModel)
        //        SearchPanelVM = pPassbackObject as SearchPanelViewModel;
        //    base.Set_InitObject(pInitObject, pPassbackObject, pActionType);

        //    LoadData();
        //}

        public override void Preload() {

            Run_Base_Command(CommandLst.SearchCommand);

            base.Preload();
        }

        public override void Run_ResetCommand() {
            SearchPanelVM.Reset();
            SetInitSearchPanel();

            Run_Base_Command(CommandLst.SearchCommand);

            base.Run_ResetCommand();
        }

        public override bool Before_SearchCommand() {
            SearchStr = __searchPanelVM.GetSearchStr();
            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            SearchStr_Org = __searchPanelVM.GetSearchStr();
            //LoadData();
            __ucPagerVM.PageNum = 1;
            base.Run_SearchCommand();
        }

        public override void Run_AddCommand() {
            ActionType _at = ActionType.INSERT;
            Check_ActionCodeProcess(_at.ToString(), new ModelBase() { bData = new GetCurrencyRateResult(), bActionType = _at });

            // base.Run_AddCommand();
        }


        //public override void Run_ListViewExportCommand(object pListView) {
        //    base.Base_ListViewExport<GetCurrencyRateResult>(pListView);
        //}

        #endregion public functions

        #region private functions
        private async void LoadData() {
            IsBusy = true;
            try {
                //RaisePropertyChanged("wDisplayDate");
                //RaisePropertyChanged("wDisplayYearMth");
                HideColumns = SearchPanelVM.UcList1VM.SelectedItem.Key == "Date" ? "4" : "3";

                GetCurrencyRateRp _u;
                if (SearchPanelVM.UcList1VM.SelectedItem.Key == "Date") {
                    _u = await __repository.GetCurrencyRate(SearchPanelVM.wCurrCode, SearchPanelVM.wToCurrCode, SearchPanelVM.UcDateVM.wDate, "", "DATE", "Y", UcPagerVM.PageSize, UcPagerVM.PageNum, UcPagerVM.SortParam);
                } else {
                    _u = await __repository.GetCurrencyRate(SearchPanelVM.wCurrCode, SearchPanelVM.wToCurrCode, null, SearchPanelVM.UcDateVM.wYearMth, "MONTH", "Y", UcPagerVM.PageSize, UcPagerVM.PageNum, UcPagerVM.SortParam);
                }
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        CurrencyRateDataList = new ObservableCollection<GetCurrencyRateResult>(_u.wLst);
                        UcPagerVM.RecordCount = CurrencyRateDataList.Select(s => s.wCnt).FirstOrDefault() ?? 0;
                        if (__searchPanelVM != null) {
                            __searchPanelVM.ShowShortSearchPanel();
                        }
                    } else {
                        __ucPagerVM.RecordCount = 0;
                        if (CurrencyRateDataList != null)
                            CurrencyRateDataList.Clear();

                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } finally {
                IsBusy = false;
            }
        }

        private async void ExportAll(ListView pListView) {
            IsBusy = true;
            try {
                GetCurrencyRateRp _u;
                if (SearchPanelVM.UcList1VM.SelectedItem.Key == "Date") {
                    _u = await __repository.GetCurrencyRate(SearchPanelVM.wCurrCode, SearchPanelVM.wToCurrCode, SearchPanelVM.UcDateVM.wDate, "", "DATE", "Y", 99999, 1, string.Empty);
                } else {
                    _u = await __repository.GetCurrencyRate(SearchPanelVM.wCurrCode, SearchPanelVM.wToCurrCode, null, SearchPanelVM.UcDateVM.wYearMth, "MONTH", "Y", 99999, 1, string.Empty);
                }
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        Share.Helper.Report.ExportToExcel.ExportFromListView<GetCurrencyRateResult>(pListView as ListView, _u.wLst);
                    } else {
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } finally {
                IsBusy = false;
            }
        }

        private void EditData(object pRecord) {
            ActionType _at = ActionType.EDIT;
            Check_ActionCodeProcess(_at.ToString(), new ModelBase() { bData = pRecord, bActionType = _at });
        }

        private void OnExportCommand(object pListView) {
            if (pListView is ListView) {
                //Share.Helper.Report.ExportToExcel.Export<GetCurrencyRateResult>((pListView as ListView).ItemsSource.Cast<GetCurrencyRateResult>().ToList());
                Share.Helper.Report.ExportToExcel.ExportFromListView<GetCurrencyRateResult>(pListView as ListView);
            }
        }

        private void OnExportAllCommand(object pListView) {
            if (pListView is ListView) {
                ExportAll(pListView as ListView);
            }
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {

            CreatePage(typeof(CurrencyRateDtlView).Module.Name, typeof(CurrencyRateDtlView).FullName, ViewModelCode.CURRENCY_RATE_LST, pParam, pParam.bActionType);

        }

        void __ucPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    if (SearchStr_Org != __searchPanelVM.GetSearchStr()) {
                        Run_Base_Command(CommandLst.SearchCommand);
                    } else {
                        LoadData();
                    }
                    break;
            }
        }

        void UcList1VM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (SearchPanelVM.UcList1VM.SelectedItem.Key == "Date") {
                SearchPanelVM.UcDateVM.IsShowDate = true;
                SearchPanelVM.UcDateVM.IsShowYearMth = false;
            } else {
                SearchPanelVM.UcDateVM.IsShowYearMth = true;
                SearchPanelVM.UcDateVM.IsShowDate = false;
            }
        }

        private void SetInitSearchPanel() {
            __searchPanelVM.UcDateVM.wDate = null;
            __searchPanelVM.UcDateVM.wYearMth = LoginInfo.wYearMth;
            __searchPanelVM.UcList1VM.SelectedItem = __searchPanelVM.UcList1VM.ItemList.Where(x => x.Key == "Date").FirstOrDefault();
            SearchPanelVM.UcDateVM.IsShowDate = true;
            SearchPanelVM.UcDateVM.IsShowYearMth = false;
        }
        #endregion private functions
    }
}