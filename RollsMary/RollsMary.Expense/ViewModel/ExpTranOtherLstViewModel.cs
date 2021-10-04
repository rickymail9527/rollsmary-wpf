using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Expense.ExpenseService;
using RollsMary.Expense.Model;
using RollsMary.Expense.Service;
using RollsMary.Expense.View;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.OptionItem;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;
using System.Windows.Input;

namespace RollsMary.Expense.ViewModel {
    /// <summary>
    /// 消費->欠前消費管理  
    /// </summary>
    public class ExpTranOtherLstViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (_UcPagerVM != null) {
                _UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                _UcPagerVM.Cleanup();
            }
            if (_UcPagerVM1 != null) {
                _UcPagerVM1.PropertyChanged -= _UcPagerVM1_PropertyChanged;
                _UcPagerVM1.Cleanup();
            }
            if (_UcDateVM != null) {
                _UcDateVM.PropertyChanged -= _UcDateVM_PropertyChanged;
                _UcDateVM.Cleanup();
            }
            if (_UcAgentCodeVM != null) {
                _UcAgentCodeVM.PropertyChanged -= _UcAgentCodeVM_PropertyChanged;
                _UcAgentCodeVM.Cleanup();
            }

            _spvm.Cleanup();
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<ExpTranOtherLstViewModel>(TypeKey);
        }

        private ExpenseRepository _repository = new ExpenseRepository();
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.EXPTRANOTHERLST;
            ModuleTitle = Lang.typeEXPTRANOTHERLST_Core;

            TitleName = Lang.typeEXPTRANOTHERLST_Core;

            base.Set_ViewModel();
        }

        public ExpTranOtherLstViewModel(IExpenseRepository pRepository) {
            //_repository = pRepository;
            ShowNameColumnCommand = new RelayCommand(OnShowNameColumnCommand);
            ShowRtnNameColumnCommand = new RelayCommand(OnShowRtnNameColumnCommand);
        }




        //Search Panel Binding
        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();

                    var source = new List<Option>();
                    source.Add(new Option() { IsSelected = false, Title = Lang.global_txtAll, Key = "A" });
                    source.Add(new Option() { IsSelected = false, Title = Lang.txtShowSettle, Key = "S" });
                    source.Add(new Option() { IsSelected = true, Title = Lang.wExpOutstanding, Key = "O" });

                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Company, pSeq = 1, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.AgentCode, pSeq = 2, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Date, pSeq = 3, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pDateIsShowYearMth = true, pDateIsShowDate = false, pDate_YearMthText = Lang.txtLessThanProcessPeriod });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.CheckBox1, pSeq = 4, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pCheckBox_Content = Lang.txtShowCurrentMth });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcList1, pSeq = 5, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pUcList_ItemList = source, pUcList_ItemListName = Lang.txtDisplay });
                    //_spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.MemberCardNo, pSeq = 3, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    //_spvm.wCheckBox1 = "Y";
                    _spvm.PropertyChanged += _spvm_PropertyChanged;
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

        private UcPagerViewModel _UcPagerVM1;

        public UcPagerViewModel UcPagerVM1 {
            get {
                if (_UcPagerVM1 == null) {
                    _UcPagerVM1 = new UcPagerViewModel();
                    _UcPagerVM1.PropertyChanged += _UcPagerVM1_PropertyChanged;
                }
                return _UcPagerVM1;
            }
        }

        private ObservableCollection<GetBFTranResult> _BFTranResult;
        public ObservableCollection<GetBFTranResult> BFTranResult { get { return _BFTranResult; } set { Set(() => BFTranResult, ref _BFTranResult, value); } }

        private ObservableCollection<GetBFTranRtn_ByBFRIDResult> _BFTranRtnDtlResult;
        public ObservableCollection<GetBFTranRtn_ByBFRIDResult> BFTranRtnDtlResult { get { return _BFTranRtnDtlResult; } set { Set(() => BFTranRtnDtlResult, ref _BFTranRtnDtlResult, value); } }

        private ObservableCollection<GetBFTranResult> _BFTranRtnResult;
        public ObservableCollection<GetBFTranResult> BFTranRtnResult { get { return _BFTranRtnResult; } set { Set(() => BFTranRtnResult, ref _BFTranRtnResult, value); } }

        private GetBFTranRt _InquiryModel = new GetBFTranRt();
        public GetBFTranRt InquiryModel { get { return _InquiryModel; } set { Set(() => InquiryModel, ref _InquiryModel, value); } }

        private GetBFTran_ByRowIDResult _BFTranDtlResult;
        public GetBFTran_ByRowIDResult BFTranDtlResult { get { return _BFTranDtlResult; } set { Set(() => BFTranDtlResult, ref _BFTranDtlResult, value); } }

        private Visibility _IsFormVisable;
        public Visibility IsFormVisable { get { return _IsFormVisable; } set { Set(() => IsFormVisable, ref _IsFormVisable, value); } }

        private Visibility _IsRtnFormVisable;
        public Visibility IsRtnFormVisable { get { return IsRtn ? Visibility.Visible : Visibility.Collapsed; } }

        private Visibility _IsNotRtnFormVisable;
        public Visibility IsNotRtnFormVisable { get { return IsRtn ? Visibility.Collapsed : Visibility.Visible; } }

        private Visibility _IsSearchPanelVisible = Visibility.Visible;
        public Visibility IsSearchPanelVisible { get { return _IsSearchPanelVisible; } set { Set(() => IsSearchPanelVisible, ref _IsSearchPanelVisible, value); } }

        public List<CurrencyModel> CurrencyList {
            get {
                return SysInfo.CurrencyList;
            }
        }

        private bool _IsNew;
        public bool IsNew { get { return _IsNew; } set { Set(() => IsNew, ref _IsNew, value); RaisePropertyChanged("EditVisable"); Set_CommandEnable(CommandLst.DelCommand, !_IsNew); } }

        private bool _IsRtn;
        public bool IsRtn { get { return _IsRtn; } set { Set(() => IsRtn, ref _IsRtn, value); RaisePropertyChanged("IsRtnFormVisable"); RaisePropertyChanged("IsNotRtnFormVisable"); } }

        //private bool _IsSingleRtn;
        //public bool IsSingleRtn { get { return !IsNew && IsRtn; } }

        public Visibility EditVisable {
            get {
                return IsNew ? Visibility.Collapsed : Visibility.Visible;
            }
        }

        private RollsMary.Base.ViewModel.UserControls.UcCompanyViewModel _UcCompanyVM;
        public RollsMary.Base.ViewModel.UserControls.UcCompanyViewModel UcCompanyVM {
            get {
                //Load when using control
                if (_UcCompanyVM == null) {
                    _UcCompanyVM = new RollsMary.Base.ViewModel.UserControls.UcCompanyViewModel();
                    _UcCompanyVM.IsShowCurrCode = _UcCompanyVM.IsShowDropDownComp = _UcCompanyVM.IsShowCurrCode = true;
                    _UcCompanyVM.IsCurrCodeEnabled = false;
                }
                return _UcCompanyVM;
            }
        }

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
                    _UcDateVM.IsShowYearMth = true;
                    _UcDateVM.PropertyChanged += _UcDateVM_PropertyChanged;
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
                    _UcAmountVM.wTxtAmount = Lang.txtBFAmt;
                    _UcAmountVM.wTxtAmountHKD = Lang.txtBFAmtHKD;
                    _UcAmountVM.wTxtFxRate = Lang.wCurrRate;
                    _UcAmountVM.wCurrCode = LoginInfo.wCurrCode;
                    _UcAmountVM.PropertyChanged += _UcAmountVM_PropertyChanged;
                    _UcAmountVM.BorderColor = new System.Windows.Media.SolidColorBrush(System.Windows.Media.Colors.Brown);
                }
                return _UcAmountVM;
            }
        }


        //Command Function
        public override void Preload() {
            IsFormVisable = Visibility.Collapsed;
            Set_CommandEnable(CommandLst.DelCommand, false);

            Run_Base_Command(CommandLst.SearchCommand);
        }


        public override void Run_AddCommand() {
            AddNewBFExp();
            base.Run_AddCommand();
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
            _UcPagerVM1.PageNum = 1;
            //LoadRtnData();
            _UcPagerVM.PageNum = 1;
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

        public override bool Before_SaveCommand() {
            if (BFTranDtlResult == null) {
                ShowMessage(DialogType.Caution, Lang.global_msgPlsEditInfo);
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

            return base.Before_SaveCommand();
        }

        public override bool Before_DelCommand() {
            PreSet();

            if (BFTranDtlResult.wTotSetAmt != 0) {
                ShowMessage(DialogType.Caution, Lang.global_msgInfoSettleExisted + ", " + Lang.global_msgInfoNotAllowToDel);
                return false;
            }

            //if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel) != MessageBoxResult.OK) {
            //    return false;
            //}

            return base.Before_DelCommand();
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

        //Grid Command
        private ICommand _AddNewBFExpCommand;
        public ICommand AddNewBFExpCommand {
            get {
                if (_AddNewBFExpCommand == null) {
                    _AddNewBFExpCommand = new RelayCommand(() => AddNewBFExp());
                }
                return _AddNewBFExpCommand;
            }
        }

        private ICommand _AddNewBFExpRtnCommand;
        public ICommand AddNewBFExpRtnCommand {
            get {
                if (_AddNewBFExpRtnCommand == null) {
                    _AddNewBFExpRtnCommand = new RelayCommand(() => AddNewBFExpRtn());
                }
                return _AddNewBFExpRtnCommand;
            }
        }

        private ICommand _editGrid;
        public ICommand editGrid {
            get {
                if (_editGrid == null) {
                    _editGrid = new RelayCommand<object>((param) => LoadEditData(param));
                }
                return _editGrid;
            }
        }
        private ICommand _editRtnGrid;
        public ICommand editRtnGrid {
            get {
                if (_editRtnGrid == null) {
                    _editRtnGrid = new RelayCommand<object>((param) => LoadEditRtnData(param));
                }
                return _editRtnGrid;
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

        private ICommand _LoadBFTranRtnCommand;
        public ICommand LoadBFTranRtnCommand {
            get {
                if (_LoadBFTranRtnCommand == null) {
                    _LoadBFTranRtnCommand = new RelayCommand<object>((param) => LoadRtnDtlData(param));
                }
                return _LoadBFTranRtnCommand;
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

        private bool __isRtnBusy;
        public bool IsRtnBusy { get { return __isRtnBusy; } set { Set(() => IsRtnBusy, ref __isRtnBusy, value); } }

        private bool __isRtnDtlBusy;
        public bool IsRtnDtlBusy { get { return __isRtnDtlBusy; } set { Set(() => IsRtnDtlBusy, ref __isRtnDtlBusy, value); } }



        #region Function

        void _UcAmountVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (IsRtn && UcAgentCodeVM.AgentData != null) {
                switch (e.PropertyName) {
                    case "wCurrCode":
                        GetBFTranOutStanding(UcCompanyVM.wCompNo, UcCompanyVM.wCageCodeIn, UcDateVM.wYearMth, UcAgentCodeVM.wAgentCodeIn, BFTran.BFEXP.ToString(), UcAmountVM.wCurrCode);
                        break;
                    default:
                        break;
                }
            }
        }

        private void PreSet() {
            if (IsNew) {
                BFTranDtlResult.wCompNo = UcCompanyVM.wCompNo;
                BFTranDtlResult.wCageCodeIn = UcCompanyVM.wCageCodeIn;
                BFTranDtlResult.wAgentCode = UcAgentCodeVM.wAgentCode;
                BFTranDtlResult.wAgentCodeIn = UcAgentCodeVM.wAgentCodeIn;
                BFTranDtlResult.wAgentCName = UcAgentCodeVM.wAgentCName;
                BFTranDtlResult.wYearMth = UcDateVM.wYearMth;
                BFTranDtlResult.wItemGrp = BFTran.BFEXP.ToString();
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
                BFTranDtlResult.wExpirePeriod = String.Empty;
                BFTranDtlResult.wSettleTranNo = String.Empty;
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

            BFTranDtlResult.wTotSetAmtHKD = BFTranDtlResult.wTotSetAmt * UcAmountVM.wFxRate;
            BFTranDtlResult.wActionType = (IsRtn == true) ? "ADJ" : "";
            BFTranDtlResult.wUpdBy = base.UpdateUserRid ?? 0;
        }

        void _UcAgentCodeVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (BFTranDtlResult != null && UcAgentCodeVM.AgentData != null) {
                switch (e.PropertyName) {
                    case "wAgentCodeIn":
                        GetBFTranOutStanding(UcCompanyVM.wCompNo, UcCompanyVM.wCageCodeIn, UcDateVM.wYearMth, UcAgentCodeVM.wAgentCodeIn, BFTran.BFEXP.ToString(), UcAmountVM.wCurrCode);
                        break;
                    default:
                        break;
                }
            }
        }
        void _UcDateVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (IsRtn && IsNew && BFTranDtlResult != null && UcAgentCodeVM.AgentData != null) {
                switch (e.PropertyName) {
                    case "wYear":
                    case "wMonth":
                        GetBFTranOutStanding(UcCompanyVM.wCompNo, UcCompanyVM.wCageCodeIn, UcDateVM.wYearMth, UcAgentCodeVM.wAgentCodeIn, BFTran.BFEXP.ToString(), UcAmountVM.wCurrCode);
                        break;
                    default:
                        break;
                }
            }
        }

        private void AddNewBFExp() {
            ModelBase _param = new ExpTranOtherMessage() { RowId = -1, bActionType = ActionType.INSERT };
            CreatePage(typeof(ExpTranOtherDtlView).Module.Name, typeof(ExpTranOtherDtlView).FullName, "EXPTRANOTHERDTL", _param, _param.bActionType);

            //CreatePopup(typeof(ExpTranOtherDtlView), "",
            //    new ModelBase() {
            //        bRowID = -1,
            //        bActionType = ActionType.INSERT,
            //        bRefNo = ""
            //    }, true,
            //    ActionType.INSERT);
        }
        private void AddNewBFExpRtn() {
            /*
            UcAmountVM.wAmount = 0;
            UcAmountVM.IsEnabledwCurrCode = true;
            UcAmountVM.VisFxRate = Visibility.Collapsed;
            UcAmountVM.VisAmountHKD = Visibility.Collapsed;
            UcAmountVM.wTxtAmount = Lang.txtReturnAmount;
            UcAmountVM.wCurrCode = "HKD";
            IsSearchPanelVisible = Visibility.Collapsed;
            IsFormVisable = Visibility.Visible;
            IsNew = true;
            IsRtn = true;
            LoadNewData();
             */
            IsRtn = true;
            CreatePopup(typeof(ExpTranOtherDtlView), "",
              new ModelBase() {
                  bRowID = -1,
                  bActionType = ActionType.INSERT,
                  bRefNo = "Rtn"
              }, true,
              ActionType.INSERT);
        }

        private async void GetBFTranOutStanding(int pCompNo, string pCageCodeIn, string pYearMth, string pAgentCodeIn, string pItemGrp, string pCurrCode) {
            if (!IsNew) {
                //if (BFTranDtlResult != null) {
                //    BFTranDtlResult.wOutstandAmt = _u.wResult.wOutstandAmt;
                //    BFTranDtlResult.wOutstandAmtHKD = _u.wResult.wOutstandAmtHKD;
                //}
            } else {
                GetBFTranOutStandingRp _u = await _repository.GetBFTranOutStanding(pCompNo, pCageCodeIn, pYearMth, pAgentCodeIn, pItemGrp, pCurrCode);
                //_u.bPageNum = _UcPagerVM.PageNum;
                //_u.bPageSize = _UcPagerVM.PageSize;
                if (_u.wResult != null) {
                    if (BFTranDtlResult != null) {
                        BFTranDtlResult.wOutstandAmt = _u.wResult.wOutstandAmt;
                        BFTranDtlResult.wOutstandAmtHKD = _u.wResult.wOutstandAmtHKD;
                    }
                    //_UcPagerVM.RecordCount = BFTranResult.FirstOrDefault().wCnt ?? 0;
                }
            }

            //else {
            //    _UcPagerVM.RecordCount = 0;
            //    if (BFTranResult != null)
            //        BFTranResult.Clear();

            //    ////ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
            //}
        }

        private void LoadNewData() {
            UcAgentCodeVM.wIsEnabled = true;
            UcCompanyVM.wLocation = LoginInfo.wLocation;
            UcCompanyVM.SelectedLocation = UcCompanyVM.LocationResult.Where(q => q.wLocation == LoginInfo.wLocation).FirstOrDefault();
            UcCompanyVM.wCompNo = LoginInfo.wCompNo;
            UcCompanyVM.SelectedCompany = UcCompanyVM.CompanyResult.Where(q => q.wCompNo == LoginInfo.wCompNo).FirstOrDefault();
            UcCompanyVM.wIsEnabled = true;
            UcAgentCodeVM.wAgentCode = "";
            UcAgentCodeVM.AgentData = null;
            UcAgentCodeVM.wAgentCName = "";
            UcAgentCodeVM.GetAgentCommand.Execute(null);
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
                wExpirePeriod = "",
                wSettleTranNo = "",
                wTotSetAmt = 0,
                wLastSettleDate = null,
                wRemark = "",
                wBFRID = null
            };
        }


        private async void LoadEditData(object pRecord) {
            if (pRecord != null) {
                GetBFTran_ByRowIDRp _u = await _repository.GetBFTran_ByRowId(((GetBFTranResult)pRecord).RowID);
                BFTranDtlResult = _u.wResult;

                ModelBase _param = new ExpTranOtherMessage() { RowId = -1, bActionType = ActionType.EDIT, pDataType = "E", pData = BFTranDtlResult };
                CreatePage(typeof(ExpTranOtherDtlView).Module.Name, typeof(ExpTranOtherDtlView).FullName, "EXPTRANOTHERDTL", _param, _param.bActionType);

                //IsRtn = false;
                //GetBFTranResult _data = pRecord as GetBFTranResult;
                //CreatePopup(typeof(ExpTranOtherDtlView), typeof(ExpTranOtherDtlView).Name,
                //    new ModelBase() {
                //        bRowID = _data.RowID,
                //        bRefNo = "",
                //        bActionType = ActionType.EDIT
                //    }, true,
                //    ActionType.EDIT, true);
            }
            /*
            UcAmountVM.IsEnabledwCurrCode = false;
            UcAmountVM.VisFxRate = Visibility.Visible;
            UcAmountVM.VisAmountHKD = Visibility.Visible;
            UcAmountVM.wTxtAmount = Lang.txtBFAmt;
            UcAmountVM.wTxtAmountHKD = Lang.txtBFAmtHKD;

            UcAgentCodeVM.wIsEnabled = false;
            //IsBusy = true;
            ////Check_ActionCodeProcess("EDIT", new ExpTranOtherMessage() { RowId = ((GetBFTranResult)pRecord).RowID, ActionType = ActionType.EDIT });
            GetBFTran_ByRowIDRp _u = await _repository.GetBFTran_ByRowId(((GetBFTranResult)pRecord).RowID);
            BFTranDtlResult = _u.wResult;
            UcAmountVM.wCurrCode = BFTranDtlResult.wCurrCode;
            UcCompanyVM.wLocation = BFTranDtlResult.wCompLocation;
            UcCompanyVM.SelectedLocation = UcCompanyVM.LocationResult.Where(q => q.wLocation == BFTranDtlResult.wCompLocation).FirstOrDefault();
            UcCompanyVM.wCompNo = BFTranDtlResult.wCompNo;
            UcCompanyVM.SelectedCompany = UcCompanyVM.CompanyResult.Where(q => q.wCompNo == BFTranDtlResult.wCompNo).FirstOrDefault();
            UcCompanyVM.wIsEnabled = false;
            UcAgentCodeVM.Reset();
            UcAgentCodeVM.wAgentCode = BFTranDtlResult.wAgentCode;
            UcAgentCodeVM.GetAgentCommand.Execute(null);
            UcDateVM.wYear = (BFTranDtlResult.wYearMth ?? "      ").Substring(0, 4);
            UcDateVM.wMonth = (BFTranDtlResult.wYearMth ?? "      ").Substring(4, 2);
            UcDateVM.wIsEnabled = false;
            IsFormVisable = Visibility.Visible;
            IsNew = false;
            IsRtn = false;
            UcAmountVM.wAmount = BFTranDtlResult.wInAmt??0;
            UcAmountVM.wAmountHKD = BFTranDtlResult.wInAmtHKD??0;
            */
            //IsBusy = false;
        }

        //還款
        private async void LoadEditRtnData(object pRecord) {
            if (pRecord != null) {
                GetBFTran_ByRowIDRp _u = await _repository.GetBFTran_ByRowId(((GetBFTranResult)pRecord).RowID);
                _u.wResult.wRemark = "";
                _u.wResult.wExpirePeriod = "";
                _u.wResult.wTotSetAmt = 0;
                _u.wResult.wTotSetAmtHKD = 0;
                BFTranDtlResult = _u.wResult;

                ModelBase _param = new ExpTranOtherMessage() { RowId = -1, bActionType = ActionType.EDIT, pDataType = "OER", pData = _u.wResult };
                CreatePage(typeof(ExpTranOtherDtlView).Module.Name, typeof(ExpTranOtherDtlView).FullName, "EXPTRANOTHERDTL", _param, _param.bActionType);

                //IsRtn = true;

                //GetBFTranResult _data = pRecord as GetBFTranResult;
                ////當登錄公司和記錄公司不一樣的時候不能還款
                //if (LoginInfo.wCompNo != _data.wCompNo) {
                //    ShowMessage(DialogType.Information, Lang.global_msgInfoCannotEditOtherCompanyData);
                //    return;
                //}

                //CreatePopup(typeof(ExpTranOtherDtlView), typeof(ExpTranOtherDtlView).Name,
                //new ModelBase() {
                //    bRowID = _data.RowID,
                //    bRefNo = "Rtn",
                //    bActionType = ActionType.EDIT
                //}, true,
                //ActionType.EDIT, true);
            }
            /*
              IsSearchPanelVisible = Visibility.Collapsed;
              UcAgentCodeVM.wIsEnabled = false;
              UcAmountVM.wAmount = 0;

              UcAmountVM.IsEnabledwCurrCode = false;
              UcAmountVM.VisFxRate = Visibility.Collapsed;
              UcAmountVM.VisAmountHKD = Visibility.Collapsed;
              UcAmountVM.wTxtAmount = Lang.txtReturnAmount;
              UcDateVM.wIsEnabled = true;

              ////Check_ActionCodeProcess("EDIT", new ExpTranOtherMessage() { RowId = ((GetBFTranResult)pRecord).RowID, ActionType = ActionType.EDIT });
              GetBFTran_ByRowIDRp _u = await _repository.GetBFTran_ByRowId(((GetBFTranResult)pRecord).RowID);
              BFTranDtlResult = _u.wResult;
              UcCompanyVM.wLocation = BFTranDtlResult.wCompLocation;
              UcCompanyVM.SelectedLocation = UcCompanyVM.LocationResult.Where(q => q.wLocation == BFTranDtlResult.wCompLocation).FirstOrDefault();
              UcCompanyVM.wCompNo = BFTranDtlResult.wCompNo;
              UcCompanyVM.SelectedCompany = UcCompanyVM.CompanyResult.Where(q => q.wCompNo == BFTranDtlResult.wCompNo).FirstOrDefault();
              UcCompanyVM.wIsEnabled = false;
              UcAgentCodeVM.Reset();
              UcAgentCodeVM.wAgentCodeIn = BFTranDtlResult.wAgentCodeIn;
              UcAgentCodeVM.GetAgentCommand.Execute(null);
              UcDateVM.wYear = (BFTranDtlResult.wYearMth ?? "      ").Substring(0, 4);
              UcDateVM.wMonth = (BFTranDtlResult.wYearMth ?? "      ").Substring(4, 2);
              UcAmountVM.wCurrCode = BFTranDtlResult.wCurrCode;
              IsFormVisable = Visibility.Visible;
              IsNew = false;//舊代碼用： InvokeOperation ioUpdateBfTranSingle = __wcf.ioUpdateBfTranSingle(_data, AcsShared.LoginInfo.wCompNo, AcsShared.LoginInfo.wCageCodeIn);
              IsRtn = true;
             */

        }
        //third grid edit
        private async void LoadEditReturn(object pRecord) {
            if (pRecord != null) {
                GetBFTran_ByRowIDRp _u = await _repository.GetBFTran_ByRowId(((GetBFTranResult)pRecord).RowID);
                BFTranDtlResult = _u.wResult;

                ModelBase _param = new ExpTranOtherMessage() { RowId = -1, bActionType = ActionType.EDIT, pDataType = "R", pData = BFTranDtlResult };
                CreatePage(typeof(ExpTranOtherDtlView).Module.Name, typeof(ExpTranOtherDtlView).FullName, "EXPTRANOTHERDTL", _param, _param.bActionType);

                //IsRtn = true;
                //GetBFTranResult _data = pRecord as GetBFTranResult;
                //CreatePopup(typeof(ExpTranOtherDtlView), typeof(ExpTranOtherDtlView).Name,
                //    new ModelBase() {
                //        bRowID = _data.RowID,
                //        bRefNo = "Rtn",
                //        bData = "Update",
                //        bActionType = ActionType.EDIT
                //    }, true,
                //    ActionType.EDIT, true);
            }
            /*
            IsSearchPanelVisible = Visibility.Collapsed;
            UcAgentCodeVM.wIsEnabled = true;


            UcAmountVM.IsEnabledwCurrCode = true;
            UcAmountVM.VisFxRate = Visibility.Collapsed;
            UcAmountVM.VisAmountHKD = Visibility.Collapsed;
            UcAmountVM.wTxtAmount = Lang.txtReturnAmount;
            UcDateVM.wIsEnabled = false;

            ////Check_ActionCodeProcess("EDIT", new ExpTranOtherMessage() { RowId = ((GetBFTranResult)pRecord).RowID, ActionType = ActionType.EDIT });
            GetBFTran_ByRowIDRp _u = await _repository.GetBFTran_ByRowId(((GetBFTranResult)pRecord).RowID);
            BFTranDtlResult = _u.wResult;
            UcCompanyVM.wLocation = BFTranDtlResult.wCompLocation;
            UcCompanyVM.SelectedLocation = UcCompanyVM.LocationResult.Where(q => q.wLocation == BFTranDtlResult.wCompLocation).FirstOrDefault();
            UcCompanyVM.wCompNo = BFTranDtlResult.wCompNo;
            UcCompanyVM.SelectedCompany = UcCompanyVM.CompanyResult.Where(q => q.wCompNo == BFTranDtlResult.wCompNo).FirstOrDefault();
            UcCompanyVM.wIsEnabled = false;
            UcAgentCodeVM.Reset();
            UcAgentCodeVM.wAgentCodeIn = BFTranDtlResult.wAgentCodeIn;
            UcAgentCodeVM.GetAgentCommand.Execute(null);
            UcDateVM.wYear = (BFTranDtlResult.wYearMth ?? "      ").Substring(0, 4);
            UcDateVM.wMonth = (BFTranDtlResult.wYearMth ?? "      ").Substring(4, 2);
            UcAmountVM.wCurrCode = BFTranDtlResult.wCurrCode;
            UcAmountVM.wAmount = BFTranDtlResult.wOutAmt ?? 0;
            IsFormVisable = Visibility.Visible;
            IsNew = false;
            IsRtn = true;
             */
        }

        private async void LoadRtnDtlData(object pRecord) {
            if (pRecord != null) {
                IsRtnDtlBusy = true;
                try {
                    GetBFTranRtn_ByBFRIDRp _u = await _repository.GetBFTranRtn_ByBFRID(((GetBFTranResult)pRecord).RowID);
                    BFTranRtnDtlResult = new ObservableCollection<GetBFTranRtn_ByBFRIDResult>(_u.mLst);
                } finally {
                    IsRtnDtlBusy = false;
                }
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
                    pItemGrp = BFTran.BFEXP.ToString(),
                    pActionType = "ADJ",
                    pAgentCodeIn = _spvm.UcAgentCodeVM.wAgentCodeIn ?? "",
                    pShowType = "A",
                    //pIsShowCurrentMth = true,
                    pYearMth = _spvm.UcDateVM.wYearMth,
                    pLineGrp = "",
                    bUsrId = LoginInfo.wUserId,
                    bPageNum = UcPagerVM.PageNum,
                    bPageSize = UcPagerVM.PageSize
                });
                if (_u3.wRecordCount > 0) {
                    BFTranRtnResult = new ObservableCollection<GetBFTranResult>(_u3.mLst);
                    _UcPagerVM.RecordCount = BFTranRtnResult.FirstOrDefault().wRecordCount ?? 0;
                } else {
                    _UcPagerVM.RecordCount = 0;
                    if (BFTranRtnResult != null)
                        BFTranRtnResult.Clear();

                    //ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            } finally {
                IsRtnBusy = false;
            }
        }

        private async void LoadData() {
            try {
                IsBusy = true;
                InquiryModel.pCompLocation = _spvm.UcCompanyVM.wLocation != null ? _spvm.UcCompanyVM.wLocation : LoginInfo.wLocation;
                InquiryModel.pCompLocationGrp = _spvm.UcCompanyVM.SelectedLocation != null ? _spvm.UcCompanyVM.SelectedLocation.wLocationGrp : LoginInfo.wCompLocationGrp;
                InquiryModel.pCurrCode = _spvm.UcCompanyVM.wCurrCode;
                InquiryModel.pCompNo = _spvm.UcCompanyVM.wCompNo;
                InquiryModel.pCageCodeIn = _spvm.UcCompanyVM.wCageCodeIn ?? "";
                InquiryModel.pItemGrp = BFTran.BFEXP.ToString();
                InquiryModel.pActionType = "";
                InquiryModel.pAgentCodeIn = _spvm.UcAgentCodeVM.wAgentCodeIn ?? "";
                InquiryModel.pShowType = SearchPanelVM.UcList1VM.SelectedItem.Key;//A,S,O(所有，已歸還，尚欠費)
                InquiryModel.pIsShowCurrentMth = _spvm.wCheckBox1 == "Y";
                InquiryModel.pYearMth_Process = _spvm.UcDateVM.wYearMth;
                InquiryModel.bUsrId = LoginInfo.wUserId;
                InquiryModel.bPageNum = _UcPagerVM1.PageNum;
                InquiryModel.bPageSize = _UcPagerVM1.PageSize;

                //InquiryModel.bPageSize = 100;
                //InquiryModel
                GetBFTranRp _u = await _repository.GetBFTran(InquiryModel);

                if (_u.wRecordCount > 0) {
                    BFTranResult = new ObservableCollection<GetBFTranResult>(_u.mLst);
                    _UcPagerVM1.RecordCount = BFTranResult.FirstOrDefault().wRecordCount ?? 0;
                    if (_spvm != null) {
                        _spvm.ShowShortSearchPanel();
                    }
                } else {
                    _UcPagerVM1.RecordCount = 0;
                    if (BFTranResult != null)
                        BFTranResult.Clear();

                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            } finally {
                IsBusy = false;
            }

        }
        private async void DeleteData() {
            string _rtn = await _repository.SetBFTran(new List<GetBFTran_ByRowIDResult>() { BFTranDtlResult }, 'D');
            if (_rtn == "OK") {
                ShowMessage(DialogType.Information, Lang.global_msgDelSuccess);
                IsNew = false;
                IsRtn = false;
                IsFormVisable = Visibility.Collapsed;
                //LoadData();
                Run_ResetCommand();
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn);
            }
        }
        private async void SaveData() {

            //else {
            //    __updByActionCode = ucActionCode.BindingSubmitCode;
            //    AcsShared.CheckBeforeProcess(this, __updByActionCode, AcsShared.PageParam.Action);
            //}

            string _rtn = await _repository.SetBFTran(new List<GetBFTran_ByRowIDResult>() { BFTranDtlResult }, IsRtn && !IsNew ? 'R' : (IsNew ? 'I' : 'U'));
            if (_rtn == "OK") {
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                //IsNew = false;
                //IsRtn = false;
                //IsFormVisable = Visibility.Collapsed;//现在保存之后不需要隐藏
                //BFTranDtlResult = null;
                //Run_ResetCommand();
                LoadData();
                LoadRtnData();
                if (IsRtn) {
                    AddNewBFExpRtn();
                } else {
                    AddNewBFExp();
                }
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn);
            }
        }


        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            //// Core View
            //Messenger.Default.Send<FunctionMessage>(new FunctionMessage() {
            //    pLibraryName = typeof(ExpTranCardDtl).Module.Name,
            //    pNamespace = typeof(ExpTranCardDtl).FullName,
            //    pMenuFunctionCd = "EXPTRANCARDDTL",
            //    pParentTypeKey = TypeKey,
            //    pParam = pParam
            //});

            if (pActionType == "SEARCH_SECRET" && pFunctionCd == ViewModelCode.EXPTRANOTHERLST) {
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

        void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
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

        void _UcPagerVM1_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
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

        void _spvm_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "wCheckBox1") {
                if (_spvm.wCheckBox1 == "N") {
                    _spvm.UcDateVM.wYearMthText = Lang.txtLessThanProcessPeriod;
                } else {
                    _spvm.UcDateVM.wYearMthText = Lang.txtProcessPeriod;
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

            // 期
            if (!string.IsNullOrEmpty(LoginInfo.wPeriodCodeIn) && (LoginInfo.wPeriodCodeIn.Length >= 10 || LoginInfo.wPeriodCodeIn == "0")) {
                string value = (LoginInfo.wPeriodCodeIn == "0") ? new String('0', 12) : LoginInfo.wPeriodCodeIn;
                _spvm.UcDateVM.wYearMth = value.Substring(3, 4) + value.Substring(7, 2);
            }

            // 類型
            SearchPanelVM.UcList1VM.SelectedItem = SearchPanelVM.UcList1VM.ItemList.Last();
        }
        private void OnShowNameColumnCommand() {

            if (!VisNameColumn) {

                SearchStr = "消費 - 欠前消費管理 - 欠前消費 - 中文名字";
                Check_ActionCodeProcess("SEARCH_SECRET", new ModelBase { bFunctionCd = ViewModelCode.EXPTRANOTHERLST, bType = "ShowNameColumn" }, ViewModelCode.EXPTRANOTHERLST);

                SearchStr = "";

            }
        }
        private void OnShowRtnNameColumnCommand() {

            if (!VisRtnNameColumn) {

                SearchStr = "消費 - 欠前消費管理 - 欠費歸還 - 中文名字";
                Check_ActionCodeProcess("SEARCH_SECRET", new ModelBase { bFunctionCd = ViewModelCode.EXPTRANOTHERLST, bType = "ShowRtnNameColumn" }, ViewModelCode.EXPTRANOTHERLST);

                SearchStr = "";

            }
        }





        #endregion

    }
}
