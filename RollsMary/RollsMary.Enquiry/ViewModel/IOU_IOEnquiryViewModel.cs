using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.ComponentModel;
using System.Linq;
using System.Windows.Controls;
using System.Windows.Input;
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Enquiry.EnquiryService;
using RollsMary.Enquiry.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;

namespace RollsMary.Enquiry.ViewModel {
    public class IOU_IOEnquiryViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (_UcPagerVM != null) {
                _UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                _UcPagerVM.Cleanup();
            }
            if (_spvm != null) {
                _spvm.Cleanup();
            }
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<IOU_IOEnquiryViewModel>(TypeKey);
        }

        #region private properties
        private IEnquiryRepository _repository;

        private AuthorizedModel __Authorized = null;

        private LastDataGridSortingModel __lastSorting = new LastDataGridSortingModel();
        private ListSortDirection? SortDirection { get; set; }

        #endregion

        #region Constructor
        public IOU_IOEnquiryViewModel(IEnquiryRepository pRepository) {
            _repository = pRepository;
            ShowCNameColumnCommand = new RelayCommand(OnShowCNameColumnCommand);
            ShowENameColumnCommand = new RelayCommand(OnShowENameColumnCommand);
        }
        #endregion

        #region getters and setters
        //Search Panel Binding
        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();
                    //地區，公司，日期，搜尋類型
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Company, pSeq = 1, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.AgentCode, pSeq = 2, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.DateTimePeriod, pSeq = 4, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcList1, pSeq = 5, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pUcList_ItemList = Share.Global.OptionLst.IOUTranTypeLst.Options_IOU_O, pUcList_ItemListName = Lang.txtSearchType });
                    _spvm.UcCompanyVM.IsShowAllLocation = _spvm.UcCompanyVM.IsShowComp = _spvm.UcCompanyVM.IsCurrCodeEnabled = false;
                    _spvm.UcCompanyVM.IsShowDropDownComp = _spvm.UcCompanyVM.IsShowCurrCode = _spvm.UcCompanyVM.IsShowLocation = true;
                    _spvm.UcCompanyVM.wLocationText = Lang.txtArea;
                    _spvm.UcAgentCodeVM.wAgentCodeText = Lang.global_txtAgent;
                    _spvm.UcAgentCodeVM.IsShowAgentRemark = false;
                    _spvm.UcList1VM.ShowType = UcListShowType.ComboBox;
                    _spvm.UcDateTimePeriodVM.Reset();
                    SetInitSearchPanel();
                }
                return _spvm;
            }
        }

        private UcPagerViewModel _UcPagerVM;
        public UcPagerViewModel UcPagerVM {
            get {
                if (_UcPagerVM == null) {
                    _UcPagerVM = new UcPagerViewModel();
                    _UcPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;
                }
                return _UcPagerVM;
            }
        }

        private ObservableCollection<GetIOEnquiryResult> _IOEnquiryResult;
        public ObservableCollection<GetIOEnquiryResult> IOEnquiryResult {
            get { return _IOEnquiryResult; }
            set { Set(() => IOEnquiryResult, ref _IOEnquiryResult, value); }
        }

        private ObservableCollection<GetIOEnquiryDtlResult> _IOEnquiryDtlResult;
        public ObservableCollection<GetIOEnquiryDtlResult> IOEnquiryDtlResult {
            get { return _IOEnquiryDtlResult; }
            set { Set(() => IOEnquiryDtlResult, ref _IOEnquiryDtlResult, value); }
        }

        public RelayCommand ShowENameColumnCommand { get; private set; }
        public RelayCommand ShowCNameColumnCommand { get; private set; }

        private bool __VisCNameColumn = false;

        public bool VisCNameColumn {
            get { return __VisCNameColumn; }
            set { Set(() => VisCNameColumn, ref __VisCNameColumn, value); }
        }


        private bool __VisENameColumn = false;

        public bool VisENameColumn {
            get { return __VisENameColumn; }
            set { Set(() => VisENameColumn, ref __VisENameColumn, value); }
        }

        #endregion

        #region ICommand
        //DataGrid Command
        private ICommand _SelectionChangedCommand;
        public ICommand SelectionChangedCommand {
            get {
                if (_SelectionChangedCommand == null) {
                    _SelectionChangedCommand = new RelayCommand<object>((param) => SelectionChangedData(param));
                }
                return _SelectionChangedCommand;
            }
        }

        private ICommand _DataGridSortingCommand;
        public ICommand DataGridSortingCommand {
            get {
                if (_DataGridSortingCommand == null) {
                    _DataGridSortingCommand = new RelayCommand<DataGridSortingEventArgs>((param) => OnDataGridSortingCommand(param));
                }
                return _DataGridSortingCommand;
            }
        }


        #endregion

        #region public function
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.IOU_IOENQUIRY;
            ModuleTitle = "IOU_IOEnquiry";
            TitleName = Lang.typeIOU_IOENQUIRY_Core;
            base.Set_ViewModel();
        }
        public override void Preload() {
            Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();
        }
        public override void Run_ResetCommand() {
            if (_spvm != null) {
                _spvm.Reset();
                SetInitSearchPanel();
            }
            Run_Base_Command(CommandLst.SearchCommand);
            base.Run_ResetCommand();
        }

        public override bool Before_SearchCommand() {
            SearchStr = _spvm.GetSearchStr();
            __PageAgentCodeIn = _spvm.UcAgentCodeVM.wAgentCodeIn;

            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            //LoadData();
            SearchStr_Org = _spvm.GetSearchStr();
            _UcPagerVM.PageNum = 1;
            base.Run_SearchCommand();
        }

        public override void Run_ListViewExportCommand(object pDataGridView) {
            base.Run_DataGridViewExportCommand(pDataGridView);
        }



        #endregion

        #region private function

        //private void Show_Detail(string DetailTitle) {
        //    switch (DetailTitle) {
        //        case ViewModelCode.IOU_IOENQUIRY:
        //            VisCNameColumn = !VisCNameColumn;
        //            break;
        //    }
        //}

        private void OnShowCNameColumnCommand() {

            if (!VisCNameColumn) {
                AuthorizedModel _Authorized = __Authorized;
                __Authorized = null;

                SearchStr = "借貸出入數查詢 - 中文名字";
                Check_ActionCodeProcess("SEARCH_SECRET", new ModelBase { bFunctionCd = ViewModelCode.IOU_IOENQUIRY, bType = "ShowCNameColumn" }, ViewModelCode.IOU_IOENQUIRY, _Authorized);

                SearchStr = "";


            } else if (VisCNameColumn) {

                if (__lastSorting.SortMemberPath is null || __lastSorting.SortMemberPath == "rEName" || __lastSorting.SortMemberPath == "rEName_DESC")
                    __lastSorting.SortMemberPath = "rCName";

                else if (__lastSorting.SortMemberPath == "rCName")
                    __lastSorting.SortMemberPath = "rCName_DESC";


                else if (__lastSorting.SortMemberPath == "rCName_DESC") {
                    __lastSorting.SortMemberPath = "rCName";
                }
                LoadData();

            }

        }

        private void OnShowENameColumnCommand() {

            if (!VisENameColumn) {
                AuthorizedModel _Authorized = __Authorized;
                __Authorized = null;

                SearchStr = "借貸出入數查詢 - 英文名字";
                Check_ActionCodeProcess("SEARCH_SECRET", new ModelBase { bFunctionCd = ViewModelCode.IOU_IOENQUIRY, bType = "ShowENameColumn" }, ViewModelCode.IOU_IOENQUIRY, _Authorized);

                SearchStr = "";


            } else if (VisENameColumn) {

                if (__lastSorting.SortMemberPath is null || __lastSorting.SortMemberPath == "rCName" || __lastSorting.SortMemberPath == "rCName_DESC")
                    __lastSorting.SortMemberPath = "rEName";

                else if (__lastSorting.SortMemberPath == "rEName")
                    __lastSorting.SortMemberPath = "rEName_DESC";


                else if (__lastSorting.SortMemberPath == "rEName_DESC") {
                    __lastSorting.SortMemberPath = "rEName";
                }
                LoadData();
            }

        }


        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            if (pActionType == "SEARCH_SECRET" && pFunctionCd == ViewModelCode.IOU_IOENQUIRY) {
                if (pParam.bType == "ShowCNameColumn") VisCNameColumn = true;
                else if (pParam.bType == "ShowENameColumn") VisENameColumn = true;
            }

        }

        private async void LoadData() {
            try {
                IsBusy = true;

                GetIOEnquiryRt _rt = new GetIOEnquiryRt() { };
                if (_spvm.UcCompanyVM != null) {
                    _rt.pCompNo = _spvm.UcCompanyVM.wCompNo;
                    _rt.pCageCodeIn = _spvm.UcCompanyVM.wCageCodeIn;
                    _rt.pLocation = _spvm.UcCompanyVM.wLocation;
                    _rt.pTranType = _spvm.UcList1VM.SelectedItem != null ? _spvm.UcList1VM.SelectedItem.Key : "";
                    _rt.pAgentCodeIn = _spvm.UcAgentCodeVM.wAgentCodeIn ?? "";
                    _rt.bSort = __lastSorting.SortingParam;
                    _rt.bPageNum = _UcPagerVM.PageNum;
                    _rt.bPageSize = _UcPagerVM.PageSize;
                    _rt.pFDate = _spvm.UcDateTimePeriodVM.wFmDate ?? DateTime.UtcNow.AddHours(8).Date.AddYears(-20);
                    _rt.pTDate = _spvm.UcDateTimePeriodVM.wToDate ?? DateTime.UtcNow.AddHours(8).Date.AddDays(1);
                    _rt.pLineGrp = LoginInfo.wLineGrp;
                }

                GetIOEnquiryRp _c = await _repository.GetIOEnquiry(_rt);
                if (_c.msg == "OK") {
                    if (_c.wRecordCount > 0) {
                        IOEnquiryResult = new ObservableCollection<GetIOEnquiryResult>(_c.wLst);
                        _UcPagerVM.RecordCount = IOEnquiryResult.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                        if (_spvm != null) {
                            _spvm.ShowShortSearchPanel();
                        }
                    } else {
                        _UcPagerVM.RecordCount = 0;
                        if (IOEnquiryResult != null) {
                            IOEnquiryResult.Clear();
                        }
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _c.msg);
                }
            } catch (Exception ex) {

                throw ex;
            } finally {
                IsBusy = false;
            }
        }
        void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                    if (SearchStr_Org != _spvm.GetSearchStr()) {
                        Run_Base_Command(CommandLst.SearchCommand);
                    } else {
                        LoadData();
                    }
                    break;
            }
        }

        private void SetInitSearchPanel() {
            _spvm.UcCompanyVM.wLocation = LoginInfo.wLocation;
            _spvm.UcCompanyVM.wCompNo = LoginInfo.wCompNo;
            //_spvm.UcDateTimePeriodVM.Reset();
            _spvm.UcDateTimePeriodVM.wFmDate = DateTime.UtcNow.AddHours(8).Date;
            _spvm.UcDateTimePeriodVM.wToDate = DateTime.UtcNow.AddHours(8).Date;
            _spvm.UcList1VM.SelectedItem = null;
        }

        private void SelectionChangedData(object pData) {
            if (pData is GetIOEnquiryResult) {
                LoadDtlData(pData as GetIOEnquiryResult);
            }
        }

        private async void LoadDtlData(GetIOEnquiryResult _SelectedItem) {
            if (_SelectedItem != null) {
                if (string.IsNullOrEmpty(_SelectedItem.rAgentCode) == false) {
                    GetIOEnquiryDtlRt _rt = new GetIOEnquiryDtlRt() { };
                    _rt.pCompNo = _spvm.UcCompanyVM.wCompNo;
                    _rt.pCageCodeIn = _spvm.UcCompanyVM.wCageCodeIn;
                    _rt.pTranType = _spvm.UcList1VM.SelectedItem != null ? _spvm.UcList1VM.SelectedItem.Key : "";
                    _rt.pAgentCodeIn = _SelectedItem.rAgentCodeIn;
                    _rt.pFDate = _spvm.UcDateTimePeriodVM.wFmDate ?? DateTime.UtcNow.AddHours(8).Date.AddYears(-20);
                    _rt.pTDate = _spvm.UcDateTimePeriodVM.wToDate ?? DateTime.UtcNow.AddHours(8).Date.AddDays(1);
                    _rt.pType = "";
                    //_rt.pType = "TOP10";//這個類型有數據，不過舊版本一直是設置為空，所以沒數據

                    GetIOEnquiryDtlRp _c = await _repository.GetIOEnquiryDtl(_rt);
                    if (_c.msg == "OK") {
                        if (_c.wRecordCount > 0) {
                            IOEnquiryDtlResult = new ObservableCollection<GetIOEnquiryDtlResult>(_c.wLst);
                        } else {
                            if (IOEnquiryDtlResult != null) {
                                IOEnquiryDtlResult.Clear();
                            }
                        }
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _c.msg);
                    }
                }
            }

        }

        private void OnDataGridSortingCommand(DataGridSortingEventArgs e) {
            e.Handled = true;

            if (e != null) {
                if (Func.OnDataGridSorting(e, __lastSorting, FunctionCd, "GetIOEnquiry")) {
                    if (SearchStr_Org != _spvm.GetSearchStr()) {
                        Run_Base_Command(CommandLst.SearchCommand);
                    } else {
                        LoadData();

                    }
                }

            }
        }

        #endregion
    }
}
