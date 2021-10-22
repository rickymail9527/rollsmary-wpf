using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Settlement.Model;
using RollsMary.Settlement.Service;
using RollsMary.Settlement.SettlementService;
using RollsMary.Settlement.View;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.OptionItem;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.ComponentModel;
using System.Linq;
using System.Windows;
using System.Windows.Input;

namespace RollsMary.Settlement.ViewModel {
    public class DrinkBFLstViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (_BFDrinkUcPagerVM != null) {
                _BFDrinkUcPagerVM.PropertyChanged -= _BFDrinkUcPagerVM_PropertyChanged;
                _BFDrinkUcPagerVM.Cleanup();
            }
            if (_ExpTranRtnUcPagerVM != null) {
                _ExpTranRtnUcPagerVM.PropertyChanged -= _ExpTranRtnUcPagerVM_PropertyChanged;
                _ExpTranRtnUcPagerVM.Cleanup();
            }
            _spvm.Cleanup();
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<DrinkBFLstViewModel>(TypeKey);
        }

        #region private properties
        private ISettlementRepository _repository;
        #endregion

        #region Constructor
        public DrinkBFLstViewModel(ISettlementRepository repository) {
            _repository = repository;
            ShowNameColumnCommand = new RelayCommand(OnShowNameColumnCommand);
            ShowRtnNameColumnCommand = new RelayCommand(OnShowRtnNameColumnCommand);

        }
        #endregion

        #region Command
        private ICommand _editGrid;
        public ICommand editGrid {
            get {
                if (_editGrid == null) {
                    _editGrid = new RelayCommand<object>((param) => LoadEditData(param));
                }
                return _editGrid;
            }
        }

        private ICommand _LoadBFTranRtnCommand;
        public ICommand LoadBFTranRtnCommand {
            get {
                if (_LoadBFTranRtnCommand == null) {
                    _LoadBFTranRtnCommand = new RelayCommand<object>((param) => LoadRtnDtlData(param));
                }
                return _LoadBFTranRtnCommand;
            }
        }

        private ICommand _AddNewBFDrinkCommand;
        public ICommand AddNewBFDrinkCommand {
            get {
                if (_AddNewBFDrinkCommand == null) {
                    _AddNewBFDrinkCommand = new RelayCommand(() => AddNewBFDrinkData());
                }
                return _AddNewBFDrinkCommand;
            }
        }

        private ICommand _AddNewBFDrinkRtnCommand;
        public ICommand AddNewBFDrinkRtnCommand {
            get {
                if (_AddNewBFDrinkRtnCommand == null) {
                    _AddNewBFDrinkRtnCommand = new RelayCommand(() => AddNewBFDrinkRtnData());
                }
                return _AddNewBFDrinkRtnCommand;
            }
        }

        private ICommand _ReturnCurrentCommand;
        public ICommand ReturnCurrentCommand {
            get {
                if (_ReturnCurrentCommand == null) {
                    _ReturnCurrentCommand = new RelayCommand<object>((param) => LoadEditRtnData(param));
                }
                return _ReturnCurrentCommand;
            }
        }



        private ICommand _editReturn;
        public ICommand editReturn {
            get {
                if (_editReturn == null) {
                    _editReturn = new RelayCommand<object>((param) => LoadEditReturn(param));
                }
                return _editReturn;
            }
        }

        public RelayCommand ShowNameColumnCommand { get; private set; }

        private bool __VisNameColumn = false;

        public bool VisNameColumn {
            get { return __VisNameColumn; }
            set { Set(() => VisNameColumn, ref __VisNameColumn, value); }
        }

        public RelayCommand ShowRtnNameColumnCommand { get; private set; }

        private bool __VisRtnNameColumn = false;

        public bool VisRtnNameColumn {
            get { return __VisRtnNameColumn; }
            set { Set(() => VisRtnNameColumn, ref __VisRtnNameColumn, value); }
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
                    //地區，公司，戶口，輸入期，顯示
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Company, pSeq = 1, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.AgentCode, pSeq = 2, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Date, pSeq = 3, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pDateIsShowYearMth = true, pDateIsShowDate = false });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Date2, pSeq = 4, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pDateIsShowYearMth = true, pDateIsShowDate = false, });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.CheckBox1, pSeq = 5, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pCheckBox_Content = Lang.txtShowCurrentMth });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcList1, pSeq = 6, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pUcList_ItemList = Share.Global.OptionLst.DrinkBFShowOptLst.Options, pUcList_ItemListName = Lang.txtDisplay });

                    //_spvm.UcCompanyVM.IsShowAllLocation = _spvm.UcCompanyVM.IsShowCage = _spvm.UcCompanyVM.IsShowCurrCode = false;
                    //_spvm.UcCompanyVM.IsShowLocation = true;
                    //_spvm.UcCompanyVM.IsShowDropDownComp = true;

                    SetInitSearchPanel();
                }
                return _spvm;
            }
        }

        private UcPagerViewModel _BFDrinkUcPagerVM;
        public UcPagerViewModel BFDrinkUcPagerVM {
            get {
                if (_BFDrinkUcPagerVM == null) {
                    _BFDrinkUcPagerVM = new UcPagerViewModel();
                    _BFDrinkUcPagerVM.PropertyChanged += _BFDrinkUcPagerVM_PropertyChanged;
                }
                return _BFDrinkUcPagerVM;
            }
        }
        private UcPagerViewModel _ExpTranRtnUcPagerVM;
        public UcPagerViewModel ExpTranRtnUcPagerVM {
            get {
                if (_ExpTranRtnUcPagerVM == null) {
                    _ExpTranRtnUcPagerVM = new UcPagerViewModel();
                    _ExpTranRtnUcPagerVM.PropertyChanged += _ExpTranRtnUcPagerVM_PropertyChanged;
                }
                return _ExpTranRtnUcPagerVM;
            }
        }

        private Visibility _IsSearchPanelVisible = Visibility.Visible;
        public Visibility IsSearchPanelVisible { get { return _IsSearchPanelVisible; } set { Set(() => IsSearchPanelVisible, ref _IsSearchPanelVisible, value); } }

        private ObservableCollection<GetBFTranResult> _BFTranResult;
        public ObservableCollection<GetBFTranResult> BFTranResult { get { return _BFTranResult; } set { Set(() => BFTranResult, ref _BFTranResult, value); } }

        private ObservableCollection<GetBFTranResult> _BFTranRtnResult;
        public ObservableCollection<GetBFTranResult> BFTranRtnResult { get { return _BFTranRtnResult; } set { Set(() => BFTranRtnResult, ref _BFTranRtnResult, value); } }

        private ObservableCollection<GetBFTranRtn_ByBFRIDResult> _BFTranRtnDtlResult;
        public ObservableCollection<GetBFTranRtn_ByBFRIDResult> BFTranRtnDtlResult { get { return _BFTranRtnDtlResult; } set { Set(() => BFTranRtnDtlResult, ref _BFTranRtnDtlResult, value); } }

        private GetBFTran_ByRowIDResult _BFTranDtlResult;
        public GetBFTran_ByRowIDResult BFTranDtlResult {
            get { return _BFTranDtlResult; }
            set {
                Set(() => BFTranDtlResult, ref _BFTranDtlResult, value);

                if (BFTranDtlResult != null) {
                    BFTranDtlResult.PropertyChanged -= BFTranDtlData_PropertyChanged;
                    BFTranDtlResult.PropertyChanged += BFTranDtlData_PropertyChanged;
                }
            }
        }

        private Visibility _IsFormVisable;
        public Visibility IsFormVisable {
            get { return _IsFormVisable; }
            set {
                Set(() => IsFormVisable, ref _IsFormVisable, value);
                if (_IsFormVisable == Visibility.Collapsed)
                    Set_CommandEnable(CommandLst.DelCommand, false);
            }
        }

        //private Visibility _IsRtnFormVisable;
        //public Visibility IsRtnFormVisable { get { return IsRtn ? Visibility.Visible : Visibility.Collapsed; } }

        private Visibility _IsRtnFormVisable;
        public Visibility IsRtnFormVisable { get { return _IsRtnFormVisable; } set { Set(() => IsRtnFormVisable, ref _IsRtnFormVisable, value); } }

        //private Visibility _IsNotRtnFormVisable;
        public Visibility IsNotRtnFormVisable { get { return IsRtn ? Visibility.Collapsed : Visibility.Visible; } }

        public List<CurrencyModel> CurrencyList {
            get {
                return SysInfo.CurrencyList;
            }
        }

        private bool _IsNew;
        public bool IsNew { get { return _IsNew; } set { Set(() => IsNew, ref _IsNew, value); RaisePropertyChanged("EditVisable"); Set_CommandEnable(CommandLst.DelCommand, !_IsNew); } }

        private bool _IsRtn;
        public bool IsRtn { get { return _IsRtn; } set { Set(() => IsRtn, ref _IsRtn, value); RaisePropertyChanged("IsRtnFormVisable"); RaisePropertyChanged("IsNotRtnFormVisable"); RaisePropertyChanged("EditVisable"); } }

        public Visibility EditVisable {
            get {
                return IsNew ? Visibility.Collapsed : (IsRtn ? Visibility.Collapsed : Visibility.Visible);
            }
        }

        private Visibility _IsVisExpireYearMth = Visibility.Visible;
        public Visibility IsVisExpireYearMth { get { return _IsVisExpireYearMth; } set { Set(() => IsVisExpireYearMth, ref _IsVisExpireYearMth, value); } }

        private Visibility _IsVisExpOutStanding = Visibility.Collapsed;
        public Visibility IsVisExpOutStanding { get { return _IsVisExpOutStanding; } set { Set(() => IsVisExpOutStanding, ref _IsVisExpOutStanding, value); } }

        //private RollsMary.Base.ViewModel.UserControls.UcCompanyViewModel _UcCompanyVM;
        //public RollsMary.Base.ViewModel.UserControls.UcCompanyViewModel UcCompanyVM {
        //    get {
        //        //Load when using control
        //        if (_UcCompanyVM == null) {
        //            _UcCompanyVM = new RollsMary.Base.ViewModel.UserControls.UcCompanyViewModel();
        //            _UcCompanyVM.IsShowDropDownComp = true;
        //            _UcCompanyVM.IsShowLocation = _UcCompanyVM.IsShowCurrCode = false;
        //            _UcCompanyVM.IsCurrCodeEnabled = false;
        //        }
        //        return _UcCompanyVM;
        //    }
        //}

        private RollsMary.Base.ViewModel.UserControls.UcAgentViewModel _UcAgentCodeVM;
        public RollsMary.Base.ViewModel.UserControls.UcAgentViewModel UcAgentCodeVM {
            get {
                //Load when using control
                if (_UcAgentCodeVM == null) {
                    _UcAgentCodeVM = new RollsMary.Base.ViewModel.UserControls.UcAgentViewModel(this.FunctionCd);
                    _UcAgentCodeVM.PropertyChanged += _UcAgentCodeVM_PropertyChanged;
                }
                return _UcAgentCodeVM;
            }
        }



        private RollsMary.Base.ViewModel.UserControls.UcDateViewModel _UcDateVM;
        public RollsMary.Base.ViewModel.UserControls.UcDateViewModel UcDateVM {
            get {
                //Load when using control
                if (_UcDateVM == null) {
                    _UcDateVM = new RollsMary.Base.ViewModel.UserControls.UcDateViewModel();
                    //_UcDateVM.IsShowDate = Get_Record(SearchControl.Date).pDateIsShowDate;
                    _UcDateVM.PropertyChanged += _UcDateVM_PropertyChanged;
                    _UcDateVM.IsShowYearMth = true;
                    _UcDateVM.wYearMthText = Lang.txtInputPeriod;
                    //_UcDateVM.IsShowYear = Get_Record(SearchControl.Date).pDateIsShowYear;
                }
                return _UcDateVM;
            }
        }

        private RollsMary.Base.ViewModel.UserControls.UcAmountViewModel _UcAmountVM;
        public RollsMary.Base.ViewModel.UserControls.UcAmountViewModel UcAmountVM {
            get {
                //Load when using control
                if (_UcAmountVM == null) {
                    _UcAmountVM = new RollsMary.Base.ViewModel.UserControls.UcAmountViewModel();
                    _UcAmountVM.IsTenk = false;
                    _UcAmountVM.IsEnabledwCurrCode = true;
                    _UcAmountVM.wTxtAmount = Lang.txtBFDrinkRtnAmt;
                    _UcAmountVM.wTxtAmountHKD = Lang.txtBFDrinkHKDRtnAmt;
                    _UcAmountVM.wTxtFxRate = Lang.wCurrRate;
                    _UcAmountVM.wCurrCode = LoginInfo.wCurrCode;
                    _UcAmountVM.IsReadOnlywFxRate = true;
                    _UcAmountVM.BorderColor = new System.Windows.Media.SolidColorBrush(System.Windows.Media.Colors.Brown);
                }
                return _UcAmountVM;
            }
        }

        private GetBFTranRt _InquiryModel = new GetBFTranRt();
        public GetBFTranRt InquiryModel { get { return _InquiryModel; } set { Set(() => InquiryModel, ref _InquiryModel, value); } }

        private bool __IsRtnBusy;
        public bool IsRtnBusy { get { return __IsRtnBusy; } set { Set(() => IsRtnBusy, ref __IsRtnBusy, value); } }

        private bool __IsRtnDtlBusy;
        public bool IsRtnDtlBusy { get { return __IsRtnDtlBusy; } set { Set(() => IsRtnDtlBusy, ref __IsRtnDtlBusy, value); } }

        private string __TxtTotBFVal = "0";
        public string TxtTotBFVal { get { return __TxtTotBFVal; } set { Set(() => TxtTotBFVal, ref __TxtTotBFVal, value); } }

        private string __TxtTotBFRtnVal = "0";
        public string TxtTotBFRtnVal { get { return __TxtTotBFRtnVal; } set { Set(() => TxtTotBFRtnVal, ref __TxtTotBFRtnVal, value); } }

        private string __TxtTotBFRemainVal = "0";
        public string TxtTotBFRemainVal { get { return __TxtTotBFRemainVal; } set { Set(() => TxtTotBFRemainVal, ref __TxtTotBFRemainVal, value); } }

        private string __TxtExpOutStanding = "";
        public string TxtExpOutStanding { get { return __TxtExpOutStanding; } set { Set(() => TxtExpOutStanding, ref __TxtExpOutStanding, value); } }

        private string _YearMth;//這個是用來判斷輸入新增積分扣減的執行期

        public Visibility IsVisCurrRateRemark {
            get {
                return UcAmountVM.wCurrCode != "HKD" ? Visibility.Visible : Visibility.Collapsed;
            }
        }
        #endregion

        #region public function
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.DRINKBFLST;
            //@@ModuleTitle = Lang.typeDRINKBFLST_Core;
            TitleName = Lang.typeDRINKBFLST_Core;
            base.Set_ViewModel();
        }
        public override void Preload() {
            Set_CommandEnable(CommandLst.DelCommand, false);
            IsFormVisable = Visibility.Collapsed;
            Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();
        }

        public override void Run_ResetCommand() {
            if (_spvm != null) {
                _spvm.Reset();
                SetInitSearchPanel();
            }
            if (IsSearchPanelVisible == Visibility.Collapsed) {
                IsSearchPanelVisible = Visibility.Visible;
            }
            IsFormVisable = Visibility.Collapsed;
            BFTranDtlResult = null;
            Run_Base_Command(CommandLst.SearchCommand);
            base.Run_ResetCommand();
        }

        public override bool Before_SearchCommand() {
            SearchStr = _spvm.GetSearchStr();
            __PageAgentCodeIn = _spvm.UcAgentCodeVM.wAgentCodeIn;

            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            SearchStr_Org = _spvm.GetSearchStr();
            //LoadData();
            _BFDrinkUcPagerVM.PageNum = 1;
            //LoadRtnData();
            _ExpTranRtnUcPagerVM.PageNum = 1;
            base.Run_SearchCommand();
        }
        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }
        public override void Run_DelCommand() {
            DeleteData();
            base.Run_DelCommand();
        }
        public override bool Before_DelCommand() {
            if (!IsNew && IsFormVisable == Visibility.Visible) {
                PreSet();

                if (BFTranDtlResult.wTotSetAmt != 0) {
                    ShowMessage(DialogType.Caution, Lang.global_msgInfoSettleExisted + ", " + Lang.global_msgInfoNotAllowToDel);
                    return false;
                }

                //if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel) != MessageBoxResult.OK) {
                //    return false;
                //}
            } else {
                ShowMessage(DialogType.Caution, Lang.global_msgInfoPlsEdit);
                return false;
            }
            return base.Before_DelCommand();
        }
        public override bool Before_SaveCommand() {
            if (BFTranDtlResult == null) {
                ShowMessage(DialogType.Caution, Lang.global_msgPlsEditInfo);
                return false;
            }
            if ((string.IsNullOrEmpty(BFTranDtlResult.wExpirePeriod) || BFTranDtlResult.wExpirePeriod.Length < 6) && !IsRtn) {
                ShowMessage(DialogType.Information, Lang.msgInvalidData + ":" + Lang.wExpirePeriod);
                return false;
            }
            PreSet();

            if (BFTranDtlResult.wDate == null || String.IsNullOrWhiteSpace(BFTranDtlResult.wAgentCodeIn)) {
                ShowMessage(DialogType.Caution, Lang.global_msgInfoInputMissing);
                return false;
            } else if ((IsRtn && BFTranDtlResult.wOutAmt == 0) || (!IsRtn && BFTranDtlResult.wInAmt == 0)) {
                ShowMessage(DialogType.Caution, Lang.global_msgErrCannotBeZero);
                return false;
            } else if (IsRtn == true && BFTranDtlResult.wOutAmt > BFTranDtlResult.wOutstandAmt) {
                ShowMessage(DialogType.Caution, Lang.global_msgErrRtnGreaterOutstanding);
                return false;
            } else if (string.IsNullOrEmpty(BFTranDtlResult.wCurrCode)) {
                ShowMessage(DialogType.Caution, Lang.global_msgInfoNotCurrCode);
                return false;
            }
            if (IsRtn && !string.IsNullOrEmpty(BFTranDtlResult.wPeriodCodeIn_Process) && BFTranDtlResult.wPeriodCodeIn_Process.Length >= 12 &&//這裡是用來判斷歸還時 輸入期不能小於執行期
              string.Compare(UcDateVM.wYearMth, RollsMary.Share.Utils.GetPeriodCodeInYearMth(BFTranDtlResult.wPeriodCodeIn_Process)) < 0) {
                ShowMessage(DialogType.Caution, Lang.global_msgYearMthNoLargerPeriodCodeIn_Process);
                return false;
            }
            if (IsRtn && !string.IsNullOrEmpty(_YearMth) && string.Compare(UcDateVM.wYearMth, _YearMth) < 0) {//這裡是用來判斷新增積分扣減時 輸入期不能小於執行期
                ShowMessage(DialogType.Caution, Lang.global_msgYearMthNoLargerPeriodCodeIn_Process);
                return false;
            }

            return base.Before_SaveCommand();
        }

        public override void Run_AddCommand() {
            ModelBase _param = new EditBFDrinkMessage() { RowId = -1, bActionType = ActionType.INSERT };
            CreatePage(typeof(DrinkBFDtlView).Module.Name, typeof(DrinkBFDtlView).FullName, "DRINKBFDTL", _param, _param.bActionType);
            //AddNewBFDrinkData();
            base.Run_AddCommand();
        }

        public override void Run_CloseCommand() {
            if (IsSearchPanelVisible == Visibility.Collapsed) {
                IsSearchPanelVisible = Visibility.Visible;
            }
            IsFormVisable = Visibility.Collapsed;
            BFTranDtlResult = null;
            LoadData();
            LoadRtnData();
            base.Run_CloseCommand();
        }



        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            LoadData();
            LoadRtnData();
            BFTranRtnDtlResult = null;
        }
        //public override void Run_ListViewExportCommand(object pListView) {
        //    string _tag = Func.GetListViewTag(pListView);
        //    switch (_tag) {
        //        case "GetBFTranResult":
        //            base.Base_ListViewExport<GetBFTranResult>(pListView);
        //            break;
        //        case "GetBFTranRtn_ByBFRIDResult":
        //            base.Base_ListViewExport<GetBFTranRtn_ByBFRIDResult>(pListView);
        //            break;
        //    }
        //}

        #endregion

        #region private function
        private async void LoadData() {
            //if (!pLoadDataOnly) {
            //    IsSearchPanelVisible = Visibility.Visible;
            //}
            try {
                IsBusy = true;
                InquiryModel.pCompLocation = _spvm.UcCompanyVM.wLocation != null ? _spvm.UcCompanyVM.wLocation : LoginInfo.wLocation;
                InquiryModel.pCompLocationGrp = _spvm.UcCompanyVM.SelectedLocation != null ? _spvm.UcCompanyVM.SelectedLocation.wLocationGrp : LoginInfo.wCompLocationGrp;
                InquiryModel.pCurrCode = _spvm.UcCompanyVM.wCurrCode;
                InquiryModel.pCompNo = _spvm.UcCompanyVM.wCompNo;
                InquiryModel.pCageCodeIn = _spvm.UcCompanyVM.wCageCodeIn == null ? string.Empty : _spvm.UcCompanyVM.wCageCodeIn;
                InquiryModel.pItemGrp = BFTran.DRINK.ToString();
                InquiryModel.pActionType = "";
                InquiryModel.pAgentCodeIn = _spvm.UcAgentCodeVM.wAgentCodeIn ?? "";
                InquiryModel.pShowType = SearchPanelVM.UcList1VM.SelectedItem.Key;//A,S,O(所有，已歸還，尚欠費)
                InquiryModel.pYearMth = _spvm.UcDateVM.wYearMth;
                if (SearchPanelVM.UcList1VM.SelectedItem.Key == "O") {
                    InquiryModel.pExpirePeriod = _spvm.UcDate2VM.wYearMth;
                } else {
                    InquiryModel.pExpirePeriod = "";
                }

                InquiryModel.pIsShowCurrentMth = _spvm.wCheckBox1 == "Y";
                InquiryModel.pYearMth_Process = _spvm.UcDate2VM.wYearMth;
                InquiryModel.bUsrId = LoginInfo.wUserId;
                InquiryModel.bPageNum = _BFDrinkUcPagerVM.PageNum;
                InquiryModel.bPageSize = _BFDrinkUcPagerVM.PageSize;
                InquiryModel.pLineGrp = LoginInfo.wLineGrp;//这个跟欠前消费一样，不过欠前消费不是在这里赋值

                //InquiryModel.bPageSize = 100;
                //InquiryModel
                GetBFTranRp _u = await _repository.GetBFTran(InquiryModel);

                if (_u.wRecordCount > 0) {
                    BFTranResult = new ObservableCollection<GetBFTranResult>(_u.mLst);
                    TxtTotBFVal = Convert.ToDecimal(BFTranResult.Sum(q => q.wInAmt)).ToString(ConstantString.STR_AMT_FORMAT_TWO);
                    TxtTotBFRtnVal = Convert.ToDecimal(BFTranResult.Sum(q => q.wOutAmt)).ToString(ConstantString.STR_AMT_FORMAT_TWO);
                    TxtTotBFRemainVal = Convert.ToDecimal(BFTranResult.Sum(q => q.wOutstandAmt)).ToString(ConstantString.STR_AMT_FORMAT_TWO);
                    _BFDrinkUcPagerVM.RecordCount = BFTranResult.FirstOrDefault().wRecordCount ?? 0;
                    if (_spvm != null) {
                        _spvm.ShowShortSearchPanel();
                    }
                } else {
                    _BFDrinkUcPagerVM.RecordCount = 0;
                    if (BFTranResult != null)
                        BFTranResult.Clear();

                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            } finally {
                IsBusy = false;
            }
        }

        private async void LoadRtnData() {
            try {
                IsRtnBusy = true;
                //third grid
                GetBFTranRp _u3 = await _repository.GetBFTran(new GetBFTranRt() {
                    pCompLocation = _spvm.UcCompanyVM.wLocation != null ? _spvm.UcCompanyVM.wLocation : LoginInfo.wLocation,
                    pCompLocationGrp = _spvm.UcCompanyVM.SelectedLocation != null ? _spvm.UcCompanyVM.SelectedLocation.wLocationGrp : LoginInfo.wCompLocationGrp,
                    pCurrCode = _spvm.UcCompanyVM.wCurrCode,
                    pCompNo = _spvm.UcCompanyVM.wCompNo,
                    pCageCodeIn = _spvm.UcCompanyVM.wCageCodeIn,
                    pItemGrp = BFTran.DRINK.ToString(),
                    pActionType = "ADJ",
                    pAgentCodeIn = _spvm.UcAgentCodeVM.wAgentCodeIn ?? "",
                    pShowType = "A",
                    //pIsShowCurrentMth = true,
                    pYearMth = _spvm.UcDateVM.wYearMth,
                    pLineGrp = "",
                    bUsrId = LoginInfo.wUserId,
                    bPageNum = _ExpTranRtnUcPagerVM.PageNum,
                    bPageSize = _ExpTranRtnUcPagerVM.PageSize,
                });
                if (_u3.wRecordCount > 0) {
                    BFTranRtnResult = new ObservableCollection<GetBFTranResult>(_u3.mLst);
                    _ExpTranRtnUcPagerVM.RecordCount = BFTranRtnResult.FirstOrDefault().wRecordCount ?? 0;
                } else {
                    _ExpTranRtnUcPagerVM.RecordCount = 0;
                    if (BFTranRtnResult != null)
                        BFTranRtnResult.Clear();

                    //ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            } finally {
                IsRtnBusy = false;
            }
        }

        private async void LoadRtnDtlData(object pRecord) {
            if (pRecord != null) {
                IsRtnDtlBusy = true;
                GetBFTranRtn_ByBFRIDRp _u = await _repository.GetBFTranRtn_ByBFRID(((GetBFTranResult)pRecord).RowID);
                BFTranRtnDtlResult = new ObservableCollection<GetBFTranRtn_ByBFRIDResult>(_u.mLst);
                IsRtnDtlBusy = false;
            }
        }

        private async void DeleteData() {
            string _rtn = await _repository.SetBFTran(new List<GetBFTran_ByRowIDResult>() { BFTranDtlResult }, 'D');
            if (_rtn == "OK") {
                ShowMessage(DialogType.Information, Lang.global_msgDelSuccess);
                //if (IsRtn) {//單純用IsRtn來判斷是不行的，比如Rtn Edit的時候IsRtn=false
                //    LoadRtnData();
                //}
                //else {
                //    LoadData();
                //}
                LoadData();
                LoadRtnData();
                if (BFTranRtnDtlResult != null)
                    BFTranRtnDtlResult.Clear();
                IsNew = false;
                IsRtn = false;
                IsFormVisable = Visibility.Collapsed;
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn);
            }
        }

        private async void SaveData() {
            BFTranDtlResult.wPeriodCodeIn = String.Format("{0}_{1}_00", LoginInfo.wCompNo, UcDateVM.wYearMth);
            string _rtn = await _repository.SetBFTran(new List<GetBFTran_ByRowIDResult>() { BFTranDtlResult }, IsRtn && !IsNew ? 'R' : (IsNew ? 'I' : 'U'));
            if (_rtn == "OK") {
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                //IsNew = false;
                //IsRtn = false;
                //BFTranDtlResult = null;
                LoadData();
                LoadRtnData();
                if (IsRtn) {
                    AddNewBFDrinkRtnData();
                } else {
                    AddNewBFDrinkData();
                }
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn);
            }
        }

        private void LoadNewData() {
            UcAgentCodeVM.wIsEnabled = true;
            //UcCompanyVM.wLocation = LoginInfo.wLocation;
            //UcCompanyVM.SelectedLocation = UcCompanyVM.LocationResult.Where(q => q.wLocation == LoginInfo.wLocation).FirstOrDefault();
            //UcCompanyVM.wCompNo = LoginInfo.wCompNo;
            //UcCompanyVM.SelectedCompany = UcCompanyVM.CompanyResult.Where(q => q.wCompNo == LoginInfo.wCompNo).FirstOrDefault();
            //UcCompanyVM.wIsEnabled = true;
            UcAgentCodeVM.wAgentCode = "";
            UcAgentCodeVM.AgentData = null;
            UcAgentCodeVM.wAgentCName = "";
            UcAgentCodeVM.GetAgentCommand.Execute(null);
            UcAmountVM.wAmount = 1;
            if (!String.IsNullOrWhiteSpace(LoginInfo.wPeriodCodeIn)) {
                var array = LoginInfo.wPeriodCodeIn.Split('_');
                UcDateVM.wYearMth = array[1];
            } else {
                UcDateVM.wYear = DateTime.Now.Year.ToString();
                UcDateVM.wMonth = DateTime.Now.Month.ToString().PadLeft(2, '0');
            }
            UcDateVM.wIsEnabled = true;

            BFTranDtlResult = new GetBFTran_ByRowIDResult() {
                wCompNo = LoginInfo.wCompNo,
                wCageCodeIn = LoginInfo.wCageCodeIn,
                wShift = LoginInfo.wInputShift[0],
                wDate = LoginInfo.wInputDate,
                wCurDateTime = DateTime.UtcNow.AddHours(8),
                wPeriodCodeIn = String.Format("{0}_{1}_00", LoginInfo.wCompNo, UcDateVM.wYearMth),
                wAgentCodeIn = "",
                wFrAgentCodeIn = "",
                wCurrCode = LoginInfo.wCurrCode,
                wInAmt = (IsRtn == true) ? 0 : 1,
                wOutAmt = (IsRtn == true) ? 1 : 0,
                wExpirePeriod = (IsRtn == true) ? "" : LoginInfo.wYearMth,
                wSettleTranNo = "",
                wTotSetAmt = 0,
                wLastSettleDate = null,
                wRemark = "",
                wBFRID = null,
                wPointType = "NORMAL"

            };
        }

        private async void LoadEditData(object pRecord) {
            GetBFTran_ByRowIDRp _u = await _repository.GetBFTran_ByRowId(((GetBFTranResult)pRecord).RowID);
            BFTranDtlResult = _u.wResult;

            ModelBase _param = new EditBFDrinkMessage() { RowId = -1, bActionType = ActionType.EDIT, pDataType = "P", pData = _u.wResult };
            CreatePage(typeof(DrinkBFDtlView).Module.Name, typeof(DrinkBFDtlView).FullName, "DRINKBFDTL", _param, _param.bActionType);
        }

        private async void LoadEditReturn(object pRecord) {
            GetBFTran_ByRowIDRp _u = await _repository.GetBFTran_ByRowId(((GetBFTranResult)pRecord).RowID);
            BFTranDtlResult = _u.wResult;

            ModelBase _param = new EditBFDrinkMessage() { RowId = -1, bActionType = ActionType.EDIT, pDataType = "R", pData = _u.wResult };
            CreatePage(typeof(DrinkBFDtlView).Module.Name, typeof(DrinkBFDtlView).FullName, "DRINKBFDTL", _param, _param.bActionType);

        }

        //還款
        private async void LoadEditRtnData(object pRecord) {
            GetBFTran_ByRowIDRp _u = await _repository.GetBFTran_ByRowId(((GetBFTranResult)pRecord).RowID);
            _u.wResult.wRemark = "";
            _u.wResult.wExpirePeriod = "";
            _u.wResult.wTotSetAmt = 0;
            _u.wResult.wTotSetAmtHKD = 0;
            BFTranDtlResult = _u.wResult;

            ModelBase _param = new EditBFDrinkMessage() { RowId = -1, bActionType = ActionType.EDIT, pDataType = "OPR", pData = _u.wResult };
            CreatePage(typeof(DrinkBFDtlView).Module.Name, typeof(DrinkBFDtlView).FullName, "DRINKBFDTL", _param, _param.bActionType);
        }

        /*
        private async void LoadEditData(object pRecord) {
            //UcAmountVM.IsEnabledwCurrCode = false;
            //UcAmountVM.VisFxRate = Visibility.Visible;
            //UcAmountVM.VisAmountHKD = Visibility.Visible;
            //UcAmountVM.wTxtAmount = Lang.txtBFDrinkRtnAmt;
            //UcAmountVM.wTxtAmountHKD = Lang.txtBFDrinkHKDRtnAmt;
            IsVisExpOutStanding = Visibility.Collapsed;
            IsRtnFormVisable = Visibility.Collapsed;
            IsSearchPanelVisible = Visibility.Collapsed;
            IsVisExpireYearMth = Visibility.Visible;
            UcAgentCodeVM.wIsEnabled = false;
            //IsBusy = true;
            ////Check_ActionCodeProcess("EDIT", new ExpTranOtherMessage() { RowId = ((GetBFTranResult)pRecord).RowID, ActionType = ActionType.EDIT });
            GetBFTran_ByRowIDRp _u = await _repository.GetBFTran_ByRowId(((GetBFTranResult)pRecord).RowID);
            BFTranDtlResult = _u.wResult;
            UcAmountVM.wCurrCode = BFTranDtlResult.wCurrCode;
            //UcCompanyVM.wLocation = BFTranDtlResult.wCompLocation;
            //UcCompanyVM.SelectedLocation = UcCompanyVM.LocationResult.Where(q => q.wLocation == BFTranDtlResult.wCompLocation).FirstOrDefault();
            //UcCompanyVM.wCompNo = BFTranDtlResult.wCompNo;
            //UcCompanyVM.SelectedCompany = UcCompanyVM.CompanyResult.Where(q => q.wCompNo == BFTranDtlResult.wCompNo).FirstOrDefault();
            //UcCompanyVM.wIsEnabled = false;
            UcAgentCodeVM.Reset();
            UcAgentCodeVM.wAgentCode = BFTranDtlResult.wAgentCode;
            UcAgentCodeVM.GetAgentCommand.Execute(null);
            UcDateVM.wYear = (BFTranDtlResult.wYearMth ?? "      ").Substring(0, 4);
            UcDateVM.wMonth = (BFTranDtlResult.wYearMth ?? "      ").Substring(4, 2);
            UcDateVM.wIsEnabled = false;
            IsFormVisable = Visibility.Visible;
            IsNew = false;
            IsRtn = false;
            UcAmountVM.wAmount = BFTranDtlResult.wInAmt ?? 0;
            UcAmountVM.wAmountHKD = BFTranDtlResult.wInAmtHKD ?? 0;
            UcAmountVM.wTxtAmount = Lang.wBFDrinkAmount;
            UcAmountVM.wTxtAmountHKD = Lang.wBFDrinkAmountHKD;
            //IsBusy = false;
        }
        //還款
        private async void LoadEditRtnData(object pRecord) {
            IsVisExpOutStanding = Visibility.Collapsed;
            IsRtnFormVisable = Visibility.Visible;
            IsSearchPanelVisible = Visibility.Collapsed;
            IsVisExpireYearMth = Visibility.Collapsed;
            UcAgentCodeVM.wIsEnabled = false;
            UcAmountVM.wAmount = 0;

            //UcAmountVM.IsEnabledwCurrCode = false;
            //UcAmountVM.VisFxRate = Visibility.Collapsed;
            //UcAmountVM.VisAmountHKD = Visibility.Collapsed;
            //UcAmountVM.wTxtAmount = Lang.txtReturnAmount;
            UcDateVM.wIsEnabled = true;

            ////Check_ActionCodeProcess("EDIT", new ExpTranOtherMessage() { RowId = ((GetBFTranResult)pRecord).RowID, ActionType = ActionType.EDIT });
            GetBFTran_ByRowIDRp _u = await _repository.GetBFTran_ByRowId(((GetBFTranResult)pRecord).RowID);
            _u.wResult.wRemark = "";
            _u.wResult.wExpirePeriod = "";
            _u.wResult.wTotSetAmt = 0;
            _u.wResult.wTotSetAmtHKD = 0;
            BFTranDtlResult = _u.wResult;
            //UcCompanyVM.wLocation = BFTranDtlResult.wCompLocation;
            //UcCompanyVM.SelectedLocation = UcCompanyVM.LocationResult.Where(q => q.wLocation == BFTranDtlResult.wCompLocation).FirstOrDefault();
            //UcCompanyVM.wCompNo = BFTranDtlResult.wCompNo;
            //UcCompanyVM.SelectedCompany = UcCompanyVM.CompanyResult.Where(q => q.wCompNo == BFTranDtlResult.wCompNo).FirstOrDefault();
            //UcCompanyVM.wIsEnabled = false;
            UcAgentCodeVM.Reset();
            UcAgentCodeVM.wAgentCodeIn = BFTranDtlResult.wAgentCodeIn;
            UcAgentCodeVM.GetAgentCommand.Execute(null);
            UcDateVM.wYear = (BFTranDtlResult.wYearMth ?? "      ").Substring(0, 4);
            UcDateVM.wMonth = (BFTranDtlResult.wYearMth ?? "      ").Substring(4, 2);
            UcAmountVM.wCurrCode = BFTranDtlResult.wCurrCode;
            IsFormVisable = Visibility.Visible;
            IsNew = false;//舊代碼用： InvokeOperation ioUpdateBfTranSingle = __wcf.ioUpdateBfTranSingle(_data, AcsShared.LoginInfo.wCompNo, AcsShared.LoginInfo.wCageCodeIn);
            IsRtn = true;
            UcAmountVM.wAmount = BFTranDtlResult.wOutstandAmt ?? 0;
            UcAmountVM.wAmountHKD = BFTranDtlResult.wOutstandAmtHKD ?? 0;
            UcAmountVM.wTxtAmount = Lang.txtBFDrinkRtnAmt;
            UcAmountVM.wTxtAmountHKD = Lang.txtBFDrinkHKDRtnAmt;
        }

        //third grid edit
        private async void LoadEditReturn(object pRecord) {
            IsVisExpOutStanding = Visibility.Visible;
            IsRtnFormVisable = Visibility.Collapsed;
            IsSearchPanelVisible = Visibility.Collapsed;
            IsVisExpireYearMth = Visibility.Collapsed;
            UcAgentCodeVM.wIsEnabled = true;


            //UcAmountVM.IsEnabledwCurrCode = true;
            //UcAmountVM.VisFxRate = Visibility.Collapsed;
            //UcAmountVM.VisAmountHKD = Visibility.Collapsed;
            //UcAmountVM.wTxtAmount = Lang.txtReturnAmount;
            UcDateVM.wIsEnabled = false;

            ////Check_ActionCodeProcess("EDIT", new ExpTranOtherMessage() { RowId = ((GetBFTranResult)pRecord).RowID, ActionType = ActionType.EDIT });
            GetBFTran_ByRowIDRp _u = await _repository.GetBFTran_ByRowId(((GetBFTranResult)pRecord).RowID);
            BFTranDtlResult = _u.wResult;
            //UcCompanyVM.wLocation = BFTranDtlResult.wCompLocation;
            //UcCompanyVM.SelectedLocation = UcCompanyVM.LocationResult.Where(q => q.wLocation == BFTranDtlResult.wCompLocation).FirstOrDefault();
            //UcCompanyVM.wCompNo = BFTranDtlResult.wCompNo;
            //UcCompanyVM.SelectedCompany = UcCompanyVM.CompanyResult.Where(q => q.wCompNo == BFTranDtlResult.wCompNo).FirstOrDefault();
            //UcCompanyVM.wIsEnabled = false;
            UcAgentCodeVM.Reset();
            UcAgentCodeVM.wAgentCodeIn = BFTranDtlResult.wAgentCodeIn;
            UcAgentCodeVM.GetAgentCommand.Execute(null);
            UcDateVM.wYear = (BFTranDtlResult.wYearMth ?? "      ").Substring(0, 4);
            UcDateVM.wMonth = (BFTranDtlResult.wYearMth ?? "      ").Substring(4, 2);
            UcAmountVM.wCurrCode = BFTranDtlResult.wCurrCode;
            UcAmountVM.wAmount = BFTranDtlResult.wOutAmt ?? 0;
            UcAmountVM.wAmountHKD = BFTranDtlResult.wInAmtHKD ?? 0;
            IsFormVisable = Visibility.Visible;
            IsNew = false;
            IsRtn = false;
            

            //UcAmountVM.wAmount = BFTranDtlResult.wInAmt ?? 0;
            //UcAmountVM.wAmountHKD = BFTranDtlResult.wInAmtHKD ?? 0;
            UcAmountVM.wTxtAmount = Lang.txtBFDrinkRtnAmt;
            UcAmountVM.wTxtAmountHKD = Lang.txtBFDrinkHKDRtnAmt;
            if (UcAmountVM.wAmount == 0)//舊版是給UcAmountVM設置最小值，這裡直接賦值為1
                UcAmountVM.wAmount = 1;
            if (UcAmountVM.wAmountHKD == 0)//舊版是給UcAmountVM設置最小值，這裡直接賦值為1
                UcAmountVM.wAmountHKD = 1;
           
            UcAmountVM.wAmountHKD = UcAmountVM.wAmount * UcAmountVM.wFxRate;
            TxtExpOutStanding = Lang.wBFDrinkAmount + " : " + (BFTranDtlResult.wBF_Amt ?? 0).ToString(ConstantString.STR_AMT_FORMAT_TWO) + " , " +
                                        Lang.wDrinkOutstanding + " : " + ((BFTranDtlResult.wOutAmt ?? 0) + (BFTranDtlResult.wBF_OutstandAmt ?? 0)).ToString(ConstantString.STR_AMT_FORMAT_TWO);
        }
		*/
        private void AddNewBFDrinkData() {
            IsRtnFormVisable = Visibility.Collapsed;
            UcAmountVM.wTxtAmount = Lang.wBFDrinkAmount;
            UcAmountVM.wTxtAmountHKD = Lang.wBFDrinkAmountHKD;
            IsSearchPanelVisible = Visibility.Collapsed;
            IsFormVisable = Visibility.Visible;
            IsNew = true;
            IsRtn = false;
            IsVisExpireYearMth = Visibility.Visible;
            IsVisExpOutStanding = Visibility.Collapsed;

            LoadNewData();
        }
        private void AddNewBFDrinkRtnData() {
            IsRtnFormVisable = Visibility.Collapsed;
            UcAmountVM.wTxtAmount = Lang.txtBFDrinkRtnAmt;
            UcAmountVM.wTxtAmountHKD = Lang.txtBFDrinkHKDRtnAmt;
            IsSearchPanelVisible = Visibility.Collapsed;
            IsFormVisable = Visibility.Visible;
            IsNew = true;
            IsRtn = true;
            IsVisExpireYearMth = Visibility.Collapsed;
            IsVisExpOutStanding = Visibility.Collapsed;
            LoadNewData();
        }
        //AgentInfoLite已经改成Template
        //private void AgentInfoLiteData(object pRecord) {
        //    if (pRecord is GetBFTranResult)
        //        Check_ActionCodeProcess("EDIT", new EditSettleItemMessage() { bData = (GetBFTranResult)pRecord, bActionType = ActionType.EDIT });
        //}

        //public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
        //    // Core View
        //    CreatePageDrinkBFLst(pParam);
        //}

        //private void CreatePageDrinkBFLst(ModelBase pParam) {
        //    GetBFTranResult _data = pParam.bData as GetBFTranResult;

        //    CreatePopup_AgentSummary(_data.wAgentCodeIn);

        //}


        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            if (pActionType == "SEARCH_SECRET" && pFunctionCd == ViewModelCode.DRINKBFLST) {
                if (pParam.bType == "ShowNameColumn") {
                    VisNameColumn = true;
                    return;
                }

                if (pParam.bType == "ShowRtnNameColumn") {
                    VisRtnNameColumn = true;
                    return;
                }

            }
        }

        private void PreSet() {
            if (IsNew) {
                BFTranDtlResult.wCompNo = _spvm.UcCompanyVM.wCompNo;
                BFTranDtlResult.wCageCodeIn = _spvm.UcCompanyVM.wCageCodeIn;
                BFTranDtlResult.wAgentCode = UcAgentCodeVM.wAgentCode;
                BFTranDtlResult.wAgentCodeIn = UcAgentCodeVM.wAgentCodeIn;
                BFTranDtlResult.wAgentCName = UcAgentCodeVM.wAgentCName;
                BFTranDtlResult.wYearMth = UcDateVM.wYearMth;
                BFTranDtlResult.wItemGrp = BFTran.DRINK.ToString();
                BFTranDtlResult.wSettleTranNo = "";
                BFTranDtlResult.wTotSetAmt = 0;
                BFTranDtlResult.wTotSetAmtHKD = 0;
                BFTranDtlResult.wLastSettleDate = null;
                BFTranDtlResult.wStatus = 'O';
                BFTranDtlResult.wBFRID = (BFTranDtlResult.wBFRID == -1) ? null : BFTranDtlResult.wBFRID;
            } else {
                BFTranDtlResult.wCompNo = LoginInfo.wCompNo;
                BFTranDtlResult.wCageCodeIn = LoginInfo.wCageCodeIn;
                BFTranDtlResult.wShift = LoginInfo.wInputShift[0];
                BFTranDtlResult.wDate = LoginInfo.wInputDate;
                BFTranDtlResult.wPeriodCodeIn = String.Format("{0}_{1}_00", LoginInfo.wCompNo, UcDateVM.wYearMth);
                //编辑的时候wExpirePeriod的值会被修改了，所以这里先注释掉
                //BFTranDtlResult.wExpirePeriod = String.Empty;
                //BFTranDtlResult.wSettleTranNo = String.Empty;
            }

            if (IsRtn) {
                //BFTranDtlResult.wFxRate = (decimal)nuOutAmt.numFxRate.Value;
                BFTranDtlResult.wInAmt = 0;
                BFTranDtlResult.wInAmtHKD = 0;
                BFTranDtlResult.wOutAmt = UcAmountVM.wAmount;
                BFTranDtlResult.wOutAmtHKD = UcAmountVM.wAmountHKD;
            } else {
                //BFTranDtlResult.wFxRate = (decimal)nuInAmt.numFxRate.Value;
                BFTranDtlResult.wOutAmt = 0;
                BFTranDtlResult.wOutAmtHKD = 0;
                BFTranDtlResult.wInAmt = UcAmountVM.wAmount;
                BFTranDtlResult.wInAmtHKD = UcAmountVM.wAmountHKD;
            }
            BFTranDtlResult.wCurrCode = UcAmountVM.wCurrCode;
            BFTranDtlResult.wFxRate = UcAmountVM.wFxRate;

            BFTranDtlResult.wInAmtHKD = BFTranDtlResult.wInAmtHKD ?? 0;
            BFTranDtlResult.wOutAmtHKD = BFTranDtlResult.wOutAmtHKD ?? 0;
            BFTranDtlResult.wTotSetAmtHKD = BFTranDtlResult.wTotSetAmt * UcAmountVM.wFxRate;
            BFTranDtlResult.wActionType = (IsRtn == true) ? "ADJ" : "";
            BFTranDtlResult.wUpdBy = base.UpdateUserRid ?? 0;
        }

        void _UcAgentCodeVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (BFTranDtlResult != null && UcAgentCodeVM.AgentData != null) {
                switch (e.PropertyName) {
                    case "wAgentCodeIn":
                        GetBFTranOutStanding(_spvm.UcCompanyVM.wCompNo, _spvm.UcCompanyVM.wCageCodeIn, UcDateVM.wYearMth, UcAgentCodeVM.wAgentCodeIn, BFTran.DRINK.ToString(), "", BFTranDtlResult.wPointType);
                        break;
                    default:
                        break;
                }
            }
        }

        void _UcDateVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (BFTranDtlResult != null && UcAgentCodeVM.AgentData != null) {
                switch (e.PropertyName) {
                    case "wYear":
                    case "wMonth":
                        GetBFTranOutStanding(_spvm.UcCompanyVM.wCompNo, _spvm.UcCompanyVM.wCageCodeIn, UcDateVM.wYearMth, UcAgentCodeVM.wAgentCodeIn, BFTran.DRINK.ToString(), "", BFTranDtlResult.wPointType);
                        break;
                    default:
                        break;
                }
            }
        }

        private void BFTranDtlData_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            if (BFTranDtlResult != null && UcAgentCodeVM.AgentData != null) {
                switch (e.PropertyName) {
                    case "wPointType":
                        GetBFTranOutStanding(_spvm.UcCompanyVM.wCompNo, _spvm.UcCompanyVM.wCageCodeIn, UcDateVM.wYearMth, UcAgentCodeVM.wAgentCodeIn, BFTran.DRINK.ToString(), "", BFTranDtlResult.wPointType);
                        break;
                }
            }
        }

        void _BFDrinkUcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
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

        void _ExpTranRtnUcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                    if (SearchStr_Org != _spvm.GetSearchStr()) {
                        Run_Base_Command(CommandLst.SearchCommand);
                    } else {
                        LoadRtnData();
                    }
                    break;
            }
        }

        private async void GetBFTranOutStanding(int pCompNo, string pCageCodeIn, string pYearMth, string pAgentCodeIn, string pItemGrp, string pCurrCode, string pPointType) {
            if (!IsNew) {
                //if (BFTranDtlResult != null) {
                //    BFTranDtlResult.wOutstandAmt = _u.wResult.wOutstandAmt;
                //    BFTranDtlResult.wOutstandAmtHKD = _u.wResult.wOutstandAmtHKD;
                //}
            } else {
                GetBFTranOutStandingRp _u = await _repository.GetBFTranOutStanding(pCompNo, pCageCodeIn, pYearMth, pAgentCodeIn, pItemGrp, pCurrCode, pPointType);
                //_u.bPageNum = _UcPagerVM.PageNum;
                //_u.bPageSize = _UcPagerVM.PageSize;
                if (_u.wResult != null) {
                    if (BFTranDtlResult != null) {
                        BFTranDtlResult.wOutstandAmt = _u.wResult.wOutstandAmt;
                        BFTranDtlResult.wOutstandAmtHKD = _u.wResult.wOutstandAmtHKD;
                        if (IsRtn) {
                            IsRtnFormVisable = Visibility.Visible;
                            _YearMth = pYearMth;//這里是用來判斷輸入期小於執行期的（這裡的GetBFTranOutStanding是根據pYearMth拿到的）
                        }
                    }
                    //_UcPagerVM.RecordCount = BFTranResult.FirstOrDefault().wCnt ?? 0;

                }
            }
        }

        private void SetInitSearchPanel() {
            // 地區, 公司, 貨幣
            _spvm.UcCompanyVM.VisCurrCode = Visibility.Visible;
            _spvm.UcCompanyVM.IsShowAllCompany = true;
            _spvm.UcCompanyVM.IsShowDropDownComp = true;
            _spvm.UcCompanyVM.IsShowCurrCode = true;
            _spvm.UcCompanyVM.IsShowAllCurrency = true;
            _spvm.UcCompanyVM.SelectedCompany = Share.Global.SysInfo.UcCompany.Where(q => q.wLocation == _spvm.UcCompanyVM.wLocation && q.wCompNo == LoginInfo.wCompNo).FirstOrDefault();
            _spvm.UcCompanyVM.wCompNo = LoginInfo.wCompNo;

            // 代理
            _spvm.UcAgentCodeVM.wAgentCodeText = Lang.global_txtAgent;

            // 輸入期
            _spvm.UcDateVM.wYearMthText = Lang.txtInputPeriod;
            _spvm.UcDateVM.HasAllYearMthLst = true;
            //if (!string.IsNullOrEmpty(LoginInfo.wPeriodCodeIn) && (LoginInfo.wPeriodCodeIn.Length >= 10 || LoginInfo.wPeriodCodeIn == "0")) {
            //  string value = (LoginInfo.wPeriodCodeIn == "0") ? new String('0', 12) : LoginInfo.wPeriodCodeIn;
            //  _spvm.UcDateVM.wYearMth = value.Substring(3, 4) + value.Substring(7, 2);
            //}
            // 限期
            _spvm.UcDate2VM.wYearMthText = Lang.wExpirePeriod;
            _spvm.UcDate2VM.HasAllYearMthLst = true;
            //if (!string.IsNullOrEmpty(LoginInfo.wPeriodCodeIn) && (LoginInfo.wPeriodCodeIn.Length >= 10 || LoginInfo.wPeriodCodeIn == "0")) {
            //	string value = (LoginInfo.wPeriodCodeIn == "0") ? new String('0', 12) : LoginInfo.wPeriodCodeIn;
            //	_spvm.UcDate2VM.wYearMth = value.Substring(3, 4) + value.Substring(7, 2);
            //}

            // Result list
            SearchPanelVM.UcList1VM.SelectedItem = SearchPanelVM.UcList1VM.ItemList.Last();
        }

        private void OnShowNameColumnCommand() {

            if (!VisNameColumn) {

                SearchStr = "月結 - 積分累數管理 - 中文姓名";
                Check_ActionCodeProcess("SEARCH_SECRET", new ModelBase { bFunctionCd = ViewModelCode.DRINKBFLST, bType = "ShowNameColumn" }, ViewModelCode.DRINKBFLST);

                SearchStr = "";

            }
        }

        private void OnShowRtnNameColumnCommand() {

            if (!VisRtnNameColumn) {

                SearchStr = "月結 - 積分累數管理 - 積分累數扣減 - 中文姓名";
                Check_ActionCodeProcess("SEARCH_SECRET", new ModelBase { bFunctionCd = ViewModelCode.DRINKBFLST, bType = "ShowRtnNameColumn" }, ViewModelCode.DRINKBFLST);

                SearchStr = "";

            }
        }

        

        #endregion

    }
}
