using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Enquiry.EnquiryService;
using RollsMary.Enquiry.Service;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;

namespace RollsMary.Enquiry.ViewModel {
    public class ApiAuthTranEnquiryViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (_UcPagerVM != null) {
                _UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                _UcPagerVM.Cleanup();
            }
            _spvm.Cleanup();
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<ApiAuthTranEnquiryViewModel>(TypeKey);
        }

        #region private properties
        private IEnquiryRepository _repository;
        #endregion private properties

        #region Constructor
        public ApiAuthTranEnquiryViewModel(IEnquiryRepository pRepository) {
            _repository = pRepository;
        }
        #endregion

        #region Get & Set
        private bool __isUnderBusy;
        public bool IsUnderBusy { get { return __isUnderBusy; } set { Set(() => IsUnderBusy, ref __isUnderBusy, value); } }

        private ObservableCollection<GetApiAuthTranResult> _ApiAuthTranResult;

        public ObservableCollection<GetApiAuthTranResult> ApiAuthTranResult {
            get { return _ApiAuthTranResult; }
            set { Set(() => ApiAuthTranResult, ref _ApiAuthTranResult, value); }
        }

        private GetApiAuthTranResult _SelectApiAuthTranResult;

        public GetApiAuthTranResult SelectApiAuthTranResult {
            get { return _SelectApiAuthTranResult; }
            set {
                Set(() => SelectApiAuthTranResult, ref _SelectApiAuthTranResult, value);
                _UcDtlPagerVM.PageNum = 1;
            }

        }

        private ObservableCollection<GetApiAuthTranDtlResult> _ApiAuthTranDtlResult;

        public ObservableCollection<GetApiAuthTranDtlResult> ApiAuthTranDtlResult {
            get { return _ApiAuthTranDtlResult; }
            set { Set(() => ApiAuthTranDtlResult, ref _ApiAuthTranDtlResult, value); }
        }

        private ObservableCollection<GetApiAuthTranDtlResult> _SelectApiAuthTranDtlResult;

        public ObservableCollection<GetApiAuthTranDtlResult> SelectApiAuthTranDtlResult {
            get { return _SelectApiAuthTranDtlResult; }
            set { Set(() => SelectApiAuthTranDtlResult, ref _SelectApiAuthTranDtlResult, value); }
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

        private UcPagerViewModel _UcDtlPagerVM;

        public UcPagerViewModel UcDtlPagerVM {
            get {
                if (_UcDtlPagerVM == null) {
                    _UcDtlPagerVM = new UcPagerViewModel();
                    _UcDtlPagerVM.PropertyChanged += _UcDtlPagerVM_PropertyChanged;
                }
                return _UcDtlPagerVM;
            }
        }

        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();

                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.AgentCode, pSeq = 1, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.DateTimePeriod, pSeq = 2, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pDatePeriod_txtDatePeriod = Lang.txtAppTranDate });
                    _spvm.UcDateTimePeriodVM.IsShowDateShift = _spvm.UcDateTimePeriodVM.IsShowTime = false;
                    _spvm.UcDateTimePeriodVM.wFmDate = _spvm.UcDateTimePeriodVM.wToDate = null;
                    _spvm.UcDateTimePeriodVM.txtDate = Lang.txtAppTranDate;

                    SetInitSearchPanel();


                }
                SetInitSearchPanel();
                return _spvm;
            }
        }
        #endregion
        private void SetInitSearchPanel() {
            //status有效
            //_spvm.UcList3VM.SelectedItem = Share.Global.OptionLst.AgentStatusLst.OptionsAll.Where(x => x.Key == "A").FirstOrDefault();
            //_spvm.UcList3VM.SelectedItem = _spvm.UcList3VM.ItemList.Where(x => x.Key == "A").FirstOrDefault();
        }
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.APIAUTHTRANENQUIRY;
            ModuleTitle = "APIAUTHTRANENQUIRY";

            this.TitleName = Lang.typeAPIAUTHTRANENQUIRY_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {

            if (ParamIn != null && ParamIn.bRt != null && (ParamIn.bRt as GetApiAuthTranRt) != null) {
                GetApiAuthTranRt _rt = (ParamIn.bRt as GetApiAuthTranRt);
                //SearchPanelVM.wText1 = _rt.pAgentCode;
                //_spvm.wText2 = _rt.pCName;
                Run_Base_Command(CommandLst.SearchCommand);
            }

            base.Preload();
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

        void _UcDtlPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                    //LoadDtlData();
                    if (SearchStr_Org != _spvm.GetSearchStr()) {
                        Run_Base_Command(CommandLst.SearchCommand);
                    } else {
                        SelectDtlData();
                    }
                    break;
            }
        }

        private async void LoadData() {
            try {
                IsBusy = true;
                if (ApiAuthTranResult != null) {
                    ApiAuthTranResult.Clear();
                }
                GetApiAuthTranRt _rt = new GetApiAuthTranRt();
                //  _rt.pAgentCode = (_spvm.UcAgentCodeVM != null && _spvm.UcAgentCodeVM.AgentData != null) ? _spvm.UcAgentCodeVM.AgentData.wAgentCode : string.Empty;
                _rt.pAgentCodeIn = (_spvm.UcAgentCodeVM != null && _spvm.UcAgentCodeVM.AgentData != null) ? _spvm.UcAgentCodeVM.AgentData.wAgentCodeIn : string.Empty;
                _rt.pFromDate = (_spvm.UcDateTimePeriodVM != null) ? _spvm.UcDateTimePeriodVM.wFmDate : null;
                _rt.pToDate = (_spvm.UcDateTimePeriodVM != null) ? _spvm.UcDateTimePeriodVM.wToDate : null;
                _rt.bPageNum = _UcPagerVM.PageNum;
                _rt.bPageSize = _UcPagerVM.PageSize;

                GetApiAuthTranRp _a = await _repository.GetApiAuthTranAsync(_rt);
                if (_a.msg == "OK") {
                    if (_a.wRecordCount > 0) {
                        ApiAuthTranResult = new ObservableCollection<GetApiAuthTranResult>(_a.wLst);
                        SelectApiAuthTranResult = ApiAuthTranResult.FirstOrDefault();
                        _UcPagerVM.RecordCount = ApiAuthTranResult.Count();

                        LoadDtlData();

                        if (_spvm != null) {
                            _spvm.ShowShortSearchPanel();
                        }
                    } else {
                        if (ApiAuthTranResult != null) {
                            ApiAuthTranResult.Clear();
                        }
                        if (SelectApiAuthTranResult != null) {
                            SelectApiAuthTranResult = null;
                        }
                        _UcPagerVM.RecordCount = 0;
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _a.msg);
                }
            } finally {
                IsBusy = false;
            }

        }

        private async void LoadDtlData() {
            if (SelectApiAuthTranResult != null) {
                try {
                    IsUnderBusy = true;

                    GetApiAuthTranRt _rt = new GetApiAuthTranRt();
                    _rt.pAgentCodeIn = (_spvm.UcAgentCodeVM != null && _spvm.UcAgentCodeVM.AgentData != null) ? _spvm.UcAgentCodeVM.AgentData.wAgentCodeIn : string.Empty;
                    _rt.pFromDate = (_spvm.UcDateTimePeriodVM != null) ? _spvm.UcDateTimePeriodVM.wFmDate : null;
                    _rt.pToDate = (_spvm.UcDateTimePeriodVM != null) ? _spvm.UcDateTimePeriodVM.wToDate : null;
                    _rt.bPageNum = _UcDtlPagerVM.PageNum;
                    _rt.bPageSize = _UcDtlPagerVM.PageSize;

                    GetApiAuthTranDtlRp _a = await _repository.GetApiAuthTranDtlAsync(_rt);
                    if (_a.msg == "OK") {
                        if (_a.wRecordCount > 0) {
                            ApiAuthTranDtlResult = new ObservableCollection<GetApiAuthTranDtlResult>(_a.wLst);
                            _UcDtlPagerVM.RecordCount = _a.wLst.Count();
                        } else {
                            if (ApiAuthTranDtlResult != null) {
                                ApiAuthTranDtlResult.Clear();
                            }
                            _UcDtlPagerVM.RecordCount = 0;

                        }
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _a.msg);
                    }
                } finally {
                    IsUnderBusy = false;
                }
            }
        }

        private void SelectDtlData() {
            if (ApiAuthTranDtlResult != null && SelectApiAuthTranResult != null) {
                SelectApiAuthTranDtlResult = new ObservableCollection<GetApiAuthTranDtlResult>(this.ApiAuthTranDtlResult.Where(x => x.wRefRowID.Equals(SelectApiAuthTranResult.RowID)));
            }
        }


    }
}
