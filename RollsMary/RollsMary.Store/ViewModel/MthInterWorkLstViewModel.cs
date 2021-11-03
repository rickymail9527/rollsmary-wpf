using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using RollsMary.Store.Service;
using RollsMary.Store.StoreService;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;

namespace RollsMary.Store.ViewModel {
    public class MthInterWorkLstViewModel : ViewModelBase {

        public override void Cleanup() {
            if (__UcPagerVM != null) {
                __UcPagerVM.PropertyChanged -= __UcPagerVM_PropertyChanged;
                __UcPagerVM.Cleanup();
            }
            if (_oMonthlyInterestWorkList != null) {
                foreach (var item in _oMonthlyInterestWorkList) {
                    item.PropertyChanged -= miw_PropertyChanged;
                }
            }

            if (_oMonthlyInterestWorkPartialPointList != null) {
                foreach (var item in _oMonthlyInterestWorkPartialPointList) {
                    item.PropertyChanged -= miwpp_PropertyChanged;
                }
            }

            if (__spvm != null) {
                __spvm.PropertyChanged -= _spvm_PropertyChanged;
                __spvm.UcList1VM.PropertyChanged -= UcList1VM_PropertyChanged;
                __spvm.Cleanup();
            }
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<MthInterWorkLstViewModel>(TypeKey);
        }

        private bool __isMonthlySendInterest = false;
        private StoreRepository __repository = new StoreRepository();
        private bool __batchProcess;


        public MthInterWorkLstViewModel() {
            //_repository = pRepository;
            ShowNameColumnCommand = new RelayCommand(OnShowNameColumnCommand);
        }

        #region public functions
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.MTHINTERWORKLST;
            ModuleTitle = Lang.txtMonthlyInterestWorkList;
            base.TitleName = Lang.txtMonthlyInterestWorkList;
            base.Set_ViewModel();
        }

        public override void Preload() {
            if (LoginInfo.wLineGrp != "") {
                InitSearchPanel(false);
            } else {
                InitSearchPanel(true);
            }

            __batchProcess = SysInfo.mSysTable.Where(m => m.wItemCode == "BATCH_PROCESS_MONTHLYINT" && m.wValue == "Y").Any();
            HideColumns = IsDeductBFExp ? "" : "21,22,23,24,25,26,31,32";
            base.Preload();
            //LoadData();
        }
        public override void Run_ResetCommand() {
            SearchPanelVM.Reset();
            base.Run_ResetCommand();
        }
        public override bool Before_SearchCommand() {
            if ((SearchPanelVM.UcDateVM.wDate == null && __isMonthlySendInterest) || ((String.IsNullOrWhiteSpace(SearchPanelVM.wText1) || SearchPanelVM.wText1.Length != 6) && !__isMonthlySendInterest)) {
                ShowMessage(DialogType.Caution, Lang.global_msgErrDayIssueMissing);
                return false;
            }
            //else if (SearchPanelVM.wText1 != null && Convert.ToInt32(SearchPanelVM.wText1) > Convert.ToInt32(LoginInfo.wInputDate.Value.AddMonths(-1).ToString("yyyyMM")) && !__isMonthlySendInterest) {
            //    ShowMessage(DialogType.Caution, Lang.global_msgErrDayIssueAfterMth);
            //    return false;
            //}

            SearchStr = __spvm.GetSearchStr();
            __PageAgentCodeIn = __spvm.UcAgentCodeVM.wAgentCodeIn;

            return base.Before_SearchCommand();
        }


        public override void Run_SearchCommand() {
            SearchStr_Org = __spvm.GetSearchStr();
            LoadData();
            base.Run_SearchCommand();
        }

        public override bool Before_SaveCommand() {
            if ((__isMonthlySendInterest && _oMonthlyInterestWorkList == null) || (!__isMonthlySendInterest && _oMonthlyInterestWorkPartialPointList == null)) {
                ShowMessage(DialogType.Caution, Lang.global_msgInfoNorecord);
                return false;
            }

            return base.Before_SaveCommand();
        }
        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();

        }

        public override void Run_SMSCommand() {
            SendMissingSMS();
            base.Run_SMSCommand();
        }

        //public override void Run_ListViewExportCommand(object pListView) {
        //    string _tag = Func.GetListViewTag(pListView);
        //    switch (_tag) {
        //        case "GetMonthlyInterestWorkPartialPointListResult":
        //            base.Base_ListViewExport<GetMonthlyInterestWorkPartialPointListResult>(pListView);
        //            break;
        //        case "GetMonthlyInterestWorkListResult":
        //            base.Base_ListViewExport<GetMonthlyInterestWorkListResult>(pListView);
        //            break;
        //    }


        //}


        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            if (pActionType == "SEARCH_SECRET" && pFunctionCd == ViewModelCode.MTHINTERWORKLST) {
                if (pParam.bType == "ShowNameColumn") {
                    VisNameColumn = true;
                    return;
                }
            }

            if ((__isMonthlySendInterest && _oMonthlyInterestWorkList == null) || (!__isMonthlySendInterest && _oMonthlyInterestWorkPartialPointList == null)) {
                ShowMessage(DialogType.Caution, Lang.global_msgInfoNorecord);
            } else {
                //SaveData();
                if (__isMonthlySendInterest == true)
                    CancelData(pParam.bData as GetMonthlyInterestWorkListResult);
                else
                    CancelPartialData(pParam.bData as GetMonthlyInterestWorkPartialPointListResult);
            }
        }

        #endregion

        #region getters and setters


        private SearchPanelViewModel __spvm;
        public SearchPanelViewModel SearchPanelVM { get { return __spvm; } set { Set(() => SearchPanelVM, ref __spvm, value); } }

        private string __SummaryTitle;
        public string SummaryTitle { get { return __SummaryTitle; } set { Set(() => SummaryTitle, ref __SummaryTitle, value); } }
        //Label
        private string __wTotalInterest;
        public string wTotalInterest { get { return __wTotalInterest; } set { Set(() => wTotalInterest, ref __wTotalInterest, value); } }

        private string __wTotalInterestCNY;
        public string wTotalInterestCNY { get { return __wTotalInterestCNY; } set { Set(() => wTotalInterestCNY, ref __wTotalInterestCNY, value); } }

        private string __wTotalMonthPenalty;
        public string wTotalMonthPenalty { get { return __wTotalMonthPenalty; } set { Set(() => wTotalMonthPenalty, ref __wTotalMonthPenalty, value); } }

        private string __wTotalChargeInterest;
        public string wTotalChargeInterest { get { return __wTotalChargeInterest; } set { Set(() => wTotalChargeInterest, ref __wTotalChargeInterest, value); } }

        private string __wTotalChargePenalty;
        public string wTotalChargePenalty { get { return __wTotalChargePenalty; } set { Set(() => wTotalChargePenalty, ref __wTotalChargePenalty, value); } }

        private string __wTotalRealInterest;
        public string wTotalRealInterest { get { return __wTotalRealInterest; } set { Set(() => wTotalRealInterest, ref __wTotalRealInterest, value); } }

        private string __wTotalRealInterestCNY;
        public string wTotalRealInterestCNY { get { return __wTotalRealInterestCNY; } set { Set(() => wTotalRealInterestCNY, ref __wTotalRealInterestCNY, value); } }

        private string __wTotalRealPoint;
        public string wTotalRealPoint { get { return __wTotalRealPoint; } set { Set(() => wTotalRealPoint, ref __wTotalRealPoint, value); } }

        private string __wTotalChargeBFExp;
        public string wTotalChargeBFExp { get { return __wTotalChargeBFExp; } set { Set(() => wTotalChargeBFExp, ref __wTotalChargeBFExp, value); } }

        private string __wTotalRealBFExp;
        public string wTotalRealBFExp { get { return __wTotalRealBFExp; } set { Set(() => wTotalRealBFExp, ref __wTotalRealBFExp, value); } }

        private string __wTotalChargeBFExpCard;
        public string wTotalChargeBFExpCard { get { return __wTotalChargeBFExpCard; } set { Set(() => wTotalChargeBFExpCard, ref __wTotalChargeBFExpCard, value); } }

        private string __wTotalRealBFExpCard;
        public string wTotalRealBFExpCard { get { return __wTotalRealBFExpCard; } set { Set(() => wTotalRealBFExpCard, ref __wTotalRealBFExpCard, value); } }

        private bool __IsSaveBusy;
        public bool IsSaveBusy {
            get { return __IsSaveBusy; }
            set {
                Set(() => IsSaveBusy, ref __IsSaveBusy, value);

                Set_CommandEnable(CommandLst.SaveCommand, !IsSaveBusy);
                Set_CommandEnable(CommandLst.SavePrintCommand, !IsSaveBusy);
            }
        }

        private string __HideColumns = "";

        public string HideColumns { get { return __HideColumns; } set { Set(() => HideColumns, ref __HideColumns, value); } }

        private Visibility __VisSpPoint = Visibility.Visible;
        public Visibility VisSpPoint { get { return __VisSpPoint; } set { Set(() => VisSpPoint, ref __VisSpPoint, value); } }

        //Visibility of ListView
        private Visibility __VisMonthlyIntPar;
        public Visibility VisMonthlyIntPar { get { return __VisMonthlyIntPar; } set { Set(() => VisMonthlyIntPar, ref __VisMonthlyIntPar, value); } }

        private Visibility __VisMonthlyInt = Visibility.Collapsed;
        public Visibility VisMonthlyInt { get { return __VisMonthlyInt; } set { Set(() => VisMonthlyInt, ref __VisMonthlyInt, value); } }

        public bool IsDeductBFExp { get { return SysInfo.mSysTable.Where(m => m.wItemCode == "IS_MONTHLYINTEREST_DEDUCTBFEXP" && m.wValue == "Y").Any() && !__isMonthlySendInterest; } }

        //UcPager
        private UcPagerViewModel __UcPagerVM;
        public UcPagerViewModel UcPagerVM {
            get {
                if (__UcPagerVM == null) {
                    __UcPagerVM = new UcPagerViewModel();
                    __UcPagerVM.PropertyChanged += __UcPagerVM_PropertyChanged;
                }
                return __UcPagerVM;
            }
        }



        private GetMonthlyInterestWorkListResult[] _oMonthlyInterestWorkList;
        private ObservableCollection<GetMonthlyInterestWorkListResult> _MonthlyInterestWorkList;
        public ObservableCollection<GetMonthlyInterestWorkListResult> MonthlyInterestWorkList { get { return _MonthlyInterestWorkList; } set { Set(() => MonthlyInterestWorkList, ref _MonthlyInterestWorkList, value); } }

        private GetMonthlyInterestWorkPartialPointListResult[] _oMonthlyInterestWorkPartialPointList;
        private ObservableCollection<GetMonthlyInterestWorkPartialPointListResult> _MonthlyInterestWorkPartialPointList;
        public ObservableCollection<GetMonthlyInterestWorkPartialPointListResult> MonthlyInterestWorkPartialPointList { get { return _MonthlyInterestWorkPartialPointList; } set { Set(() => MonthlyInterestWorkPartialPointList, ref _MonthlyInterestWorkPartialPointList, value); } }

        #endregion

        #region ICommands
        private ICommand __ReportCommand;
        public ICommand ReportCommand {
            get {
                if (__ReportCommand == null) {
                    __ReportCommand = new RelayCommand(OnReportCommand);
                }
                return __ReportCommand;
            }
        }

        //Run_ListViewExportCommand
        //private ICommand __ExportCommand;
        //public ICommand ExportCommand {
        //    get {
        //        if (__ExportCommand == null) {
        //            __ExportCommand = new RelayCommand<object>((value) => OnExportCommand(value));
        //        }
        //        return __ExportCommand;
        //    }
        //}

        private ICommand __CheckAllCommand;
        public ICommand CheckAllCommand {
            get {
                if (__CheckAllCommand == null) {
                    __CheckAllCommand = new RelayCommand(() => OnCheckAllCommand());
                }
                return __CheckAllCommand;
            }
        }

        private ICommand __UncheckAllCommand;
        public ICommand UncheckAllCommand {
            get {
                if (__UncheckAllCommand == null) {
                    __UncheckAllCommand = new RelayCommand(() => OnUncheckAllCommand());
                }
                return __UncheckAllCommand;
            }
        }

        private ICommand __InterestCancelCommand;
        public ICommand InterestCancelCommand {
            get {
                if (__InterestCancelCommand == null) {
                    __InterestCancelCommand = new RelayCommand<object>((record) => InterestCancel(record));
                }
                return __InterestCancelCommand;
            }
        }

        private ICommand __ComfirmLostFocus;
        public ICommand ComfirmLostFocus {
            get {
                if (__ComfirmLostFocus == null) {
                    __ComfirmLostFocus = new RelayCommand<object>((obj) => OnComfirm(obj));
                }
                return __ComfirmLostFocus;
            }
        }
        #endregion ICommands

        public RelayCommand ShowNameColumnCommand { get; private set; }

        private bool __VisNameColumn = false;

        public bool VisNameColumn {
            get { return __VisNameColumn; }
            set { Set(() => VisNameColumn, ref __VisNameColumn, value); }
        }

        
        #region private functions
        private void InitSearchPanel(bool flag) {
            SearchPanelViewModel __spvmObj = new SearchPanelViewModel(this.FunctionCd);
            __spvmObj.SearchPanelModel = new List<SearchPanelModel>();
            __spvmObj.SearchPanelModel.Add(new SearchPanelModel() { pControl = SearchControl.AgentCode, pSeq = 1, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, });

            __spvmObj.SearchPanelModel.Add(new SearchPanelModel() { pControl = SearchControl.Company, pSeq = 2, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pCompIsShowAllLocation = true, pCompIsShowDropDownComp = true, pCompIsShowCurrCode = false });
            __spvmObj.SearchPanelModel.Add(new SearchPanelModel() { pControl = SearchControl.Text1, pSeq = 3, pVisibility = flag, pParentPanel = ParentPanel.NormalPanel, pText_Text = Lang.wYearMth });
            __spvmObj.SearchPanelModel.Add(new SearchPanelModel() { pControl = SearchControl.Date, pSeq = 4, pVisibility = false, pParentPanel = ParentPanel.NormalPanel, pDateIsShowDate = true, pDate_DateText = Lang.wInterestDateTime });

            __spvmObj.SearchPanelModel.Add(new SearchPanelModel() { pControl = SearchControl.UcList1, pSeq = 5, pVisibility = flag, pParentPanel = ParentPanel.NormalPanel, pUcList_ItemList = RollsMary.Share.Global.OptionLst.MonthlyType.Options, pUcList_ItemListName = Lang.txtMonthlyType });

            __spvmObj.SearchPanelModel.Add(new SearchPanelModel() { pControl = SearchControl.UcList2, pSeq = 6, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pUcList_ItemList = RollsMary.Share.Global.OptionLst.MonthlyIntStatusLst.Options, pUcList_ItemListName = Lang.wStatus });
            __spvmObj.SearchPanelModel.Add(new SearchPanelModel() { pControl = SearchControl.CheckBox1, pSeq = 7, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pCheckBox_Content = Lang.wMOnlyShowTStatus });
            __spvmObj.SearchPanelModel.Add(new SearchPanelModel() { pControl = SearchControl.CheckBox2, pSeq = 8, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pCheckBox_Content = Lang.wRegenMonthlyInterest });

            __spvmObj.UcList1VM.SelectedValue = flag ? "Agent" : "Employee";

            __isMonthlySendInterest = !flag;

            __spvmObj.UcList1VM.PropertyChanged += UcList1VM_PropertyChanged;
            __spvmObj.PropertyChanged += _spvm_PropertyChanged;
            __spvmObj.wText1 = DateTime.UtcNow.AddHours(8).AddMonths(-1).ToString(ConstantString.STR_DATE_YEARMTH);
            __spvmObj.UcCompanyVM.wCageCodeIn = "";
            SearchPanelVM = __spvmObj;

        }
        void __UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                    if (SearchStr_Org != __spvm.GetSearchStr()) {
                        Run_Base_Command(CommandLst.SearchCommand);
                    } else {
                        LoadPagedData();
                    }
                    break;
            }
        }

        private void LoadPagedData() {
            if (__isMonthlySendInterest == true) {
                if (_oMonthlyInterestWorkList != null) {
                    MonthlyInterestWorkList = new ObservableCollection<GetMonthlyInterestWorkListResult>(
                        _oMonthlyInterestWorkList.Skip(UcPagerVM.PageSize * (UcPagerVM.PageNum - 1)).Take(UcPagerVM.PageSize));
                }
            } else {
                if (_oMonthlyInterestWorkPartialPointList != null) {
                    MonthlyInterestWorkPartialPointList = new ObservableCollection<GetMonthlyInterestWorkPartialPointListResult>(
                        _oMonthlyInterestWorkPartialPointList.Skip(UcPagerVM.PageSize * (UcPagerVM.PageNum - 1)).Take(UcPagerVM.PageSize));
                }
            }
        }

        private async void SaveData() {
            if (__isMonthlySendInterest) {
                foreach (GetMonthlyInterestWorkListResult _spqMonthlyInterest in _oMonthlyInterestWorkList) {
                    if (_spqMonthlyInterest.wTempStatus != _spqMonthlyInterest.wStatus) {
                        _spqMonthlyInterest.wStatus = _spqMonthlyInterest.wTempStatus;

                    }
                }
            } else {
                foreach (GetMonthlyInterestWorkPartialPointListResult _spqMonthlyInterest in _oMonthlyInterestWorkPartialPointList) {
                    if (_spqMonthlyInterest.wTempStatus != _spqMonthlyInterest.wStatus)
                        _spqMonthlyInterest.wStatus = _spqMonthlyInterest.wTempStatus;
                }
            }

            var __guid = DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME_TRAN_BATCHNO);
            var __changeset = new List<GetMonthlyInterestResult>();

            if (__isMonthlySendInterest == true) {
                List<GetMonthlyInterestWorkListResult> _lst = new List<GetMonthlyInterestWorkListResult>();
                _lst = _oMonthlyInterestWorkList.Where(q => q.RowID == -1).ToList();
                _lst.AddRange(_oMonthlyInterestWorkList.Where(x => x.wHasChanged));

                _lst = _lst.Distinct().ToList();
                foreach (GetMonthlyInterestWorkListResult _spqGetMonthlylst in _lst) {
                    GetMonthlyInterestResult _data = new GetMonthlyInterestResult();
                    _data.wCurrCode = _spqGetMonthlylst.wCurrCode;
                    _data.RowID = _spqGetMonthlylst.RowID.HasValue ? _spqGetMonthlylst.RowID.Value : long.MinValue;
                    _data.wAgentCodeIn = _spqGetMonthlylst.wAgentCodeIn;
                    _data.wCageCodeIn = LoginInfo.wCageCodeIn;
                    _data.wCapitalAmount = _spqGetMonthlylst.wCapitalAmount.HasValue ? _spqGetMonthlylst.wCapitalAmount.Value : 0;
                    _data.wCapitalTranRid = _spqGetMonthlylst.wCapitalTranRID.HasValue ? _spqGetMonthlylst.wCapitalTranRID.Value : 0;
                    _data.wChargePenalty = _spqGetMonthlylst.wChargePenalty.HasValue ? _spqGetMonthlylst.wChargePenalty.Value : 0;
                    _data.wCompNo = LoginInfo.wCompNo;
                    _data.wConfrimInterestAmount = _spqGetMonthlylst.wConfrimInterestAmount.HasValue ? _spqGetMonthlylst.wConfrimInterestAmount.Value : 0;
                    _data.wConfrimPenalty = _spqGetMonthlylst.wConfrimPenalty.HasValue ? _spqGetMonthlylst.wConfrimPenalty.Value : 0;
                    _data.wCrtBy = base.UpdateUserRid ?? 0;
                    _data.wCurDateTime = DateTime.UtcNow.AddHours(8);
                    _data.wInterestAmount = _spqGetMonthlylst.wInterestAmount.HasValue ? _spqGetMonthlylst.wInterestAmount.Value : 0;
                    _data.wOrgInterestAmount = _spqGetMonthlylst.wOrgInterestAmount.HasValue ? _spqGetMonthlylst.wOrgInterestAmount.Value : 0;
                    _data.wInterestDate = _spqGetMonthlylst.wInterestDate.HasValue ? _spqGetMonthlylst.wInterestDate.Value : DateTime.MinValue;
                    _data.wPeriodCodeIn = LoginInfo.wPeriodCodeIn;
                    _data.wRealInterestAmount = _spqGetMonthlylst.wRealInterestAmount.HasValue ? _spqGetMonthlylst.wRealInterestAmount.Value : 0;
                    _data.wRealPenalty = _spqGetMonthlylst.wRealPenalty.HasValue ? _spqGetMonthlylst.wRealPenalty.Value : 0;
                    _data.wRefNo = _spqGetMonthlylst.wRefNo;
                    _data.wRemark = _spqGetMonthlylst.wRemark;
                    _data.wShift = LoginInfo.wInputShift[0];
                    _data.wStatus = _spqGetMonthlylst.wStatus[0];
                    _data.wTtlPenalty = _spqGetMonthlylst.wTtlPenalty.HasValue ? _spqGetMonthlylst.wTtlPenalty.Value : 0;
                    _data.wUpdBy = base.UpdateUserRid ?? 0;
                    _data.wUpdDt = DateTime.UtcNow.AddHours(8);
                    _data.wDepositDateTime = _spqGetMonthlylst.wOrgDate.HasValue ? _spqGetMonthlylst.wOrgDate.Value : DateTime.MinValue;
                    _data.wCustomerRid = _spqGetMonthlylst.wCustomerRid;
                    _data.wAgentCName = _spqGetMonthlylst.wAgentCName;
                    _data.wAgentCode_Display = _spqGetMonthlylst.wAgentCode_Display;
                    _data.wRate = _spqGetMonthlylst.wRate;
                    _data.wPenaltyID = _spqGetMonthlylst.wPenaltyID;
                    _data.wTtlCapitalAmount = 0;
                    _data.wTtlRolling = 0;
                    _data.wYearMth = (_spqGetMonthlylst.wInterestDate ?? DateTime.MinValue).ToString("yyyyMM");
                    _data.wPoint = 0;
                    _data.wIsPartialPoint = 'N';
                    _data.wBFExpAmount = 0;
                    _data.wChargeBFExpAmount = 0;
                    _data.wRealBFExpAmount = 0;
                    _data.wConfrimBFExpAmount = 0;
                    _data.wBFExpCardAmount = 0;
                    _data.wChargeBFExpCardAmount = 0;
                    _data.wRealBFExpCardAmount = 0;
                    _data.wConfrimBFExpCardAmount = 0;
                    __changeset.Add(_data);
                }
            } else {
                List<GetMonthlyInterestWorkPartialPointListResult> _lst = new List<GetMonthlyInterestWorkPartialPointListResult>();
                _lst = _oMonthlyInterestWorkPartialPointList.Where(q => q.RowID == -1).ToList();
                _lst.AddRange(_oMonthlyInterestWorkPartialPointList.Where(x => x.wHasChanged));

                _lst = _lst.Distinct().ToList();

                foreach (GetMonthlyInterestWorkPartialPointListResult _spqGetMonthlylst in _lst) {
                    GetMonthlyInterestResult _data = new GetMonthlyInterestResult();
                    _data.wCurrCode = _spqGetMonthlylst.wCurrCode;
                    _data.RowID = _spqGetMonthlylst.RowID.HasValue ? _spqGetMonthlylst.RowID.Value : long.MinValue;
                    _data.wAgentCodeIn = _spqGetMonthlylst.wAgentCodeIn;
                    _data.wCageCodeIn = LoginInfo.wCageCodeIn;
                    _data.wCapitalAmount = _spqGetMonthlylst.wCapitalAmount.HasValue ? _spqGetMonthlylst.wCapitalAmount.Value : 0;
                    _data.wCapitalTranRid = _spqGetMonthlylst.wCapitalTranRID.HasValue ? _spqGetMonthlylst.wCapitalTranRID.Value : 0;
                    _data.wChargePenalty = _spqGetMonthlylst.wChargePenalty.HasValue ? _spqGetMonthlylst.wChargePenalty.Value : 0;
                    _data.wCompNo = LoginInfo.wCompNo;
                    _data.wConfrimInterestAmount = _spqGetMonthlylst.wConfrimInterestAmount.HasValue ? _spqGetMonthlylst.wConfrimInterestAmount.Value : 0;
                    _data.wConfrimPenalty = _spqGetMonthlylst.wConfrimPenalty.HasValue ? _spqGetMonthlylst.wConfrimPenalty.Value : 0;
                    _data.wCrtBy = base.UpdateUserRid ?? 0;
                    _data.wCurDateTime = DateTime.UtcNow.AddHours(8);
                    _data.wInterestAmount = _spqGetMonthlylst.wInterestAmount.HasValue ? _spqGetMonthlylst.wInterestAmount.Value : 0;
                    _data.wInterestDate = _spqGetMonthlylst.wInterestDate.HasValue ? _spqGetMonthlylst.wInterestDate.Value : DateTime.MinValue;
                    _data.wPeriodCodeIn = LoginInfo.wPeriodCodeIn;
                    _data.wRealInterestAmount = _spqGetMonthlylst.wRealInterestAmount.HasValue ? _spqGetMonthlylst.wRealInterestAmount.Value : 0;
                    _data.wRealPenalty = _spqGetMonthlylst.wRealPenalty.HasValue ? _spqGetMonthlylst.wRealPenalty.Value : 0;
                    _data.wRefNo = _spqGetMonthlylst.wRefNo;
                    _data.wRemark = _spqGetMonthlylst.wRemark;
                    _data.wShift = LoginInfo.wInputShift[0];
                    _data.wStatus = _spqGetMonthlylst.wStatus[0];
                    _data.wTtlPenalty = _spqGetMonthlylst.wTtlPenalty.HasValue ? _spqGetMonthlylst.wTtlPenalty.Value : 0;
                    _data.wUpdBy = base.UpdateUserRid ?? 0;
                    _data.wUpdDt = DateTime.UtcNow.AddHours(8);
                    _data.wDepositDateTime = _spqGetMonthlylst.wOrgDate.HasValue ? _spqGetMonthlylst.wOrgDate.Value : DateTime.MinValue;
                    _data.wCustomerRid = _spqGetMonthlylst.wCustomerRid;
                    _data.wAgentCName = _spqGetMonthlylst.wAgentCName;
                    _data.wAgentCode_Display = _spqGetMonthlylst.wAgentCode_Display;
                    _data.wRate = _spqGetMonthlylst.wRate;
                    _data.wPenaltyID = _spqGetMonthlylst.wPenaltyID;
                    _data.wTtlCapitalAmount = _spqGetMonthlylst.wTtlCapitalAmount;
                    _data.wTtlRolling = _spqGetMonthlylst.wTtlRolling;
                    _data.wYearMth = _spqGetMonthlylst.wYearMth;
                    _data.wPoint = _spqGetMonthlylst.wPoint;
                    _data.wOrgInterestAmount = _spqGetMonthlylst.wOrgInterestAmount ?? 0;
                    _data.wConfrimPoint = _spqGetMonthlylst.wConfrimPoint ?? 0;
                    _data.wOrgChargePenalty = _spqGetMonthlylst.wOrgChargePenalty ?? 0;
                    _data.wOrgPoint = _spqGetMonthlylst.wOrgPoint ?? 0;
                    _data.wGuid = _spqGetMonthlylst.wGuid;
                    _data.wIsPartialPoint = 'Y';
                    _data.wBFExpAmount = _spqGetMonthlylst.wBFExpAmount.HasValue ? _data.wBFExpAmount = (decimal)_spqGetMonthlylst.wBFExpAmount : 0;
                    _data.wChargeBFExpAmount = _spqGetMonthlylst.wChargeBFExpAmount.HasValue ? _data.wChargeBFExpAmount = (decimal)_spqGetMonthlylst.wChargeBFExpAmount : 0;
                    _data.wRealBFExpAmount = _spqGetMonthlylst.wRealBFExpAmount.HasValue ? _data.wRealBFExpAmount = (decimal)_spqGetMonthlylst.wRealBFExpAmount : 0;
                    _data.wConfrimBFExpAmount = _spqGetMonthlylst.wConfirmBFExpAmount.HasValue ? _data.wConfrimBFExpAmount = (decimal)_spqGetMonthlylst.wConfirmBFExpAmount : 0;
                    _data.wBFExpCardAmount = _spqGetMonthlylst.wBFExpCardAmount.HasValue ? _data.wBFExpCardAmount = (decimal)_spqGetMonthlylst.wBFExpCardAmount : 0;
                    _data.wChargeBFExpCardAmount = _spqGetMonthlylst.wChargeBFExpCardAmount.HasValue ? _data.wChargeBFExpCardAmount = (decimal)_spqGetMonthlylst.wChargeBFExpCardAmount : 0;
                    _data.wRealBFExpCardAmount = _spqGetMonthlylst.wRealBFExpCardAmount.HasValue ? _data.wRealBFExpCardAmount = (decimal)_spqGetMonthlylst.wRealBFExpCardAmount : 0;
                    _data.wConfrimBFExpCardAmount = _spqGetMonthlylst.wConfirmBFExpCardAmount.HasValue ? _data.wConfrimBFExpCardAmount = (decimal)_spqGetMonthlylst.wConfirmBFExpCardAmount : 0;
                    __changeset.Add(_data);
                }
            }

            var __hasError = false;
            IsSaveBusy = true;

            if (__batchProcess) {
                var _rt = new SetProcessMonthlyInterestRt() {
                    pCageCodeIn = LoginInfo.wCageCodeIn,
                    pCompNo = LoginInfo.wCompNo,
                    pInputDate = LoginInfo.wInputDate,
                    pInputShift = LoginInfo.wInputShift,
                    pPeriodCodeIn = LoginInfo.wPeriodCodeIn,
                    pCounter = LoginInfo.wCounter,
                    pLineGrp = LoginInfo.wLineGrp,
                    pIsMonthlySendInterest = __isMonthlySendInterest,
                    bActionType = 'U',
                    bMainCompNo = LoginInfo.wCompMainNo,
                    bMainCageCodeIn = LoginInfo.wCageMainCodeIn,
                    bMainCounter = LoginInfo.wCounterMain,
                    pData = __changeset.ToArray()
                };

                var _rtn = __repository.SetBatchMonthlyInterest(_rt);
                if (_rtn == "OK") {

                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn ?? string.Empty);
                    __hasError = true;
                }
            } else {
                foreach (var item in __changeset) {
                    var _rt = new SetProcessMonthlyInterestRt() {
                        pCageCodeIn = LoginInfo.wCageCodeIn,
                        pCompNo = LoginInfo.wCompNo,
                        pInputDate = LoginInfo.wInputDate,
                        pInputShift = LoginInfo.wInputShift,
                        pPeriodCodeIn = LoginInfo.wPeriodCodeIn,
                        pCounter = LoginInfo.wCounter,
                        pLineGrp = LoginInfo.wLineGrp,
                        pIsMonthlySendInterest = __isMonthlySendInterest,
                        bActionType = 'U',
                        bMainCompNo = LoginInfo.wCompMainNo,
                        bMainCageCodeIn = LoginInfo.wCageMainCodeIn,
                        bMainCounter = LoginInfo.wCounterMain,
                        pData = new GetMonthlyInterestResult[] { item }
                    };

                    var _rtn = await __repository.SetProcessMonthlyInterest(_rt);
                    if (_rtn.msg == "OK") {
                        foreach (SetProcessMonthlyInterestResult _rtnData in _rtn.wLst) {
                            switch (_rtnData.wTable) {
                                case "eChipTran":
                                    if (_rtnData.wInputRowID == 1) {
                                        SendSMS(_rtnData.RowID ?? 0);
                                    }
                                    break;
                            }
                        }
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn.msg + "\n" + _rtn.msgInfo ?? string.Empty);
                        __hasError = true;
                        //has error, stop the loop
                        break;
                    }
                }
            }


            IsSaveBusy = false;

            if (!__hasError) {
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
            }

            LoadData();

        }

        private void SendSMS(long wRowID) {
            List<Share.Models.SMS.SetSMSModel> smsModelList = new List<Share.Models.SMS.SetSMSModel>();
            Share.Models.SMS.SetSMSModel _smsModel = new Share.Models.SMS.SetSMSModel();
            _smsModel.SMSType = SMSTemplateType.SMS_MTH_INTER_WORK;
            _smsModel.MainCompNo = LoginInfo.wCompMainNo;
            _smsModel.ActionType = 'I';
            _smsModel.RowID = wRowID;
            _smsModel.pUpdBy = base.UpdateUserRid ?? 0;
            smsModelList.Add(_smsModel);
            BaseSetSMS(smsModelList, false);
        }

        private async void LoadData() {
            try {
                IsBusy = true;
                //Check status
                string _status = String.Empty;
                if (SearchPanelVM.wCheckBox1 == "Y")
                    _status = "T";
                else
                    _status = SearchPanelVM.UcList2VM.SelectedItem.Key;

                //reset checkbox
                //CheckBox _chkbox = GetChkBoxWithParent(dgMonthlyInterest, typeof(CheckBox), "chkCheckedAll");
                //if (_chkbox != null) {
                //    _chkbox.IsChecked = false;
                //}

                string _regenMonthlyInterest = "N";
                if (SearchPanelVM.wCheckBox2 == "Y") {
                    _regenMonthlyInterest = "Y";
                }

                if (_oMonthlyInterestWorkList != null) {
                    foreach (var miw in _oMonthlyInterestWorkList) {
                        miw.PropertyChanged -= miw_PropertyChanged;
                    }
                    _oMonthlyInterestWorkList = null;
                }
                if (_oMonthlyInterestWorkPartialPointList != null) {
                    foreach (var miwpp in _oMonthlyInterestWorkPartialPointList) {
                        miwpp.PropertyChanged -= miwpp_PropertyChanged;
                    }
                    _oMonthlyInterestWorkPartialPointList = null;
                }

                if (__isMonthlySendInterest == true) {

                    MonthlyInterestWorkPartialPointList = null;
                    DateTime _date = (SearchPanelVM.UcDateVM.wDate ?? DateTime.UtcNow.AddHours(8)).Date;

                    var _rt = new GetMonthlyInterestWorkListRt() {
                        pCompNo = SearchPanelVM.UcCompanyVM.wCompNo,
                        bCageCodeIn = SearchPanelVM.UcCompanyVM.wCageCodeIn,
                        pLocationGrp = SearchPanelVM.UcCompanyVM.SelectedLocation.wLocationGrp,
                        pDate = _date,
                        pStatus = _status,
                        pAction = _regenMonthlyInterest,
                        pLineGrp = LoginInfo.wLineGrp,
                        pAgentCodeIn = SearchPanelVM.UcAgentCodeVM.wAgentCodeIn,
                        bPageNum = 1,
                        bPageSize = int.MaxValue
                    };
                    var _rtn = await __repository.GetMonthlyInterestWorkList(_rt);
                    if (_rtn.msg == "OK") {
                        if (_rtn.wRecordCount > 0) {
                            _oMonthlyInterestWorkList = _rtn.wLst;
                            foreach (var miw in _oMonthlyInterestWorkList) {
                                miw.PropertyChanged += miw_PropertyChanged;
                            }
                            //MonthlyInterestWorkList = new ObservableCollection<GetMonthlyInterestWorkListResult>(_oMonthlyInterestWorkList.Skip(UcPagerVM.PageSize * (UcPagerVM.PageNum - 1)).Take(UcPagerVM.PageSize));                           
                            UcPagerVM.RecordCount = _rtn.wRecordCount ?? 0;
                            __UcPagerVM.PageNum = 1;
                            if (__spvm != null) {
                                __spvm.ShowShortSearchPanel();
                            }
                            CalculateSummary(_oMonthlyInterestWorkList);
                        } else {
                            ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                            UcPagerVM.RecordCount = 0;
                            if (MonthlyInterestWorkList != null)
                                MonthlyInterestWorkList.Clear();
                        }
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rtn.msg);
                    }
                } else {

                    if (Convert.ToInt32(SearchPanelVM.wText1) < 201502) {
                        ShowMessage(DialogType.Caution, Lang.global_msgCannotSeacrhLastMonthlyInterest);
                    } else {

                        MonthlyInterestWorkList = null;
                        var _rt = new GetMonthlyInterestWorkPartialPointListRt() {
                            pCompNo = SearchPanelVM.UcCompanyVM.wCompNo,
                            bCageCodeIn = SearchPanelVM.UcCompanyVM.wCageCodeIn,
                            pLocationGrp = SearchPanelVM.UcCompanyVM.SelectedLocation.wLocationGrp,
                            pYearMth = SearchPanelVM.wText1,
                            pStatus = _status,
                            pAction = _regenMonthlyInterest,
                            pLineGrp = LoginInfo.wLineGrp,
                            pAgentCodeIn = SearchPanelVM.UcAgentCodeVM.wAgentCodeIn,
                            bPageNum = 1,
                            bPageSize = int.MaxValue
                        };
                        var _rtn = await __repository.GetMonthlyInterestWorkPartialPointList(_rt);
                        if (_rtn.msg == "OK") {
                            if (_rtn.wRecordCount > 0) {
                                _oMonthlyInterestWorkPartialPointList = _rtn.wLst;
                                foreach (var miwpp in _oMonthlyInterestWorkPartialPointList) {
                                    miwpp.PropertyChanged += miwpp_PropertyChanged;
                                }
                                //MonthlyInterestWorkPartialPointList = new ObservableCollection<GetMonthlyInterestWorkPartialPointListResult>(_oMonthlyInterestWorkPartialPointList.Skip(UcPagerVM.PageSize * (UcPagerVM.PageNum - 1)).Take(UcPagerVM.PageSize));                                
                                UcPagerVM.RecordCount = _rtn.wRecordCount ?? 0;
                                __UcPagerVM.PageNum = 1;
                                CalculatePartialPointSummary(_oMonthlyInterestWorkPartialPointList);
                                if (__spvm != null) {
                                    __spvm.ShowShortSearchPanel();
                                }
                            } else {
                                ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                                UcPagerVM.RecordCount = 0;
                                if (MonthlyInterestWorkPartialPointList != null)
                                    MonthlyInterestWorkPartialPointList.Clear();
                            }
                        } else {
                            ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rtn.msg);
                        }
                    }
                }
            } finally {
                IsBusy = false;
            }
        }

        private void CalculateSummary(GetMonthlyInterestWorkListResult[] _resultSet) {

            List<GetMonthlyInterestWorkListResult> _grpquery = _resultSet.Where(p => !(p.wStatus ?? "").Equals("T"))
                        .GroupBy(p => new { p.wAgentCodeIn }).Select(g => g.First()).ToList();

            decimal _groupbyTotal = _grpquery.Sum(p => p.wTtlPenalty.HasValue ? p.wTtlPenalty.Value / Convert.ToDecimal(Utils.AmtBase()) : 0);
            SummaryTitle = SearchPanelVM.UcDateVM.wDate.Value.ToString(ConstantString.STR_DATE) + " " + Lang.wMSummaryTitle;
            wTotalInterest = _resultSet.Where(p => !(p.wStatus ?? "").Equals("T")).Sum(p => p.wInterestAmount.HasValue ? p.wInterestAmount.Value / Convert.ToDecimal(Utils.AmtBase()) : 0).ToString(ConstantString.STR_AMT_FORMAT);
            wTotalMonthPenalty = _groupbyTotal.ToString(ConstantString.STR_AMT_FORMAT);
            wTotalChargeInterest = _resultSet.Where(p => !(p.wStatus ?? "").Equals("T")).Sum(p => p.wChargePenalty.HasValue ? p.wChargePenalty.Value / Convert.ToDecimal(Utils.AmtBase()) : 0).ToString(ConstantString.STR_AMT_FORMAT);
            wTotalChargePenalty = (_groupbyTotal - _resultSet.Where(p => !(p.wStatus ?? "").Equals("T")).Sum(p => p.wChargePenalty.HasValue ? p.wChargePenalty.Value / Convert.ToDecimal(Utils.AmtBase()) : 0)).ToString(ConstantString.STR_AMT_FORMAT);
            wTotalRealInterest = _resultSet.Where(p => !(p.wStatus ?? "").Equals("T")).Sum(p => p.wRealInterestAmount.HasValue ? p.wRealInterestAmount.Value / Convert.ToDecimal(Utils.AmtBase()) : 0).ToString(ConstantString.STR_AMT_FORMAT);
            VisSpPoint = Visibility.Collapsed;
        }

        private void CalculatePartialPointSummary(GetMonthlyInterestWorkPartialPointListResult[] _resultSet) {

            List<GetMonthlyInterestWorkPartialPointListResult> _grpquery = _resultSet.Where(p => !(p.wStatus ?? "").Equals("T"))
                        .GroupBy(p => new { p.wAgentCodeIn }).Select(g => g.First()).ToList();

            decimal _groupbyTotal = _grpquery.Sum(p => p.wTtlPenalty.HasValue ? p.wTtlPenalty.Value / Convert.ToDecimal(Utils.AmtBase()) : 0);
            SummaryTitle = SearchPanelVM.wText1 + " " + Lang.wMSummaryTitle;
            wTotalInterest = _resultSet.Where(p => !(p.wStatus ?? "").Equals("T") && p.wCurrCode == "HKD").Sum(p => p.wInterestAmount.HasValue ? p.wInterestAmount.Value / Convert.ToDecimal(Utils.AmtBase()) : 0).ToString(ConstantString.STR_AMT_FORMAT);
            wTotalInterestCNY = _resultSet.Where(p => !p.wStatus.Equals("T") && p.wCurrCode == "CNY").Sum(p => p.wInterestAmount.HasValue ? p.wInterestAmount.Value / Convert.ToDecimal(Utils.AmtBase()) : 0).ToString("#,##0.####");
            wTotalMonthPenalty = _groupbyTotal.ToString(ConstantString.STR_AMT_FORMAT);
            wTotalChargeInterest = _resultSet.Where(p => !(p.wStatus ?? "").Equals("T")).Sum(p => p.wChargePenalty.HasValue ? p.wChargePenalty.Value / Convert.ToDecimal(Utils.AmtBase()) : 0).ToString(ConstantString.STR_AMT_FORMAT);
            wTotalChargePenalty = (_groupbyTotal - _resultSet.Where(p => !(p.wStatus ?? "").Equals("T")).Sum(p => p.wChargePenalty.HasValue ? p.wChargePenalty.Value / Convert.ToDecimal(Utils.AmtBase()) : 0)).ToString(ConstantString.STR_AMT_FORMAT);
            wTotalRealInterest = _resultSet.Where(p => !(p.wStatus ?? "").Equals("T") && p.wCurrCode == "HKD").Sum(p => p.wRealInterestAmount.HasValue ? p.wRealInterestAmount.Value / Convert.ToDecimal(Utils.AmtBase()) : 0).ToString(ConstantString.STR_AMT_FORMAT);
            wTotalRealInterestCNY = _resultSet.Where(p => !p.wStatus.Equals("T") && p.wCurrCode == "CNY").Sum(p => p.wRealInterestAmount.HasValue ? p.wRealInterestAmount.Value / Convert.ToDecimal(Utils.AmtBase()) : 0).ToString("#,##0.####");
            wTotalRealPoint = _resultSet.Where(p => !(p.wStatus ?? "").Equals("T")).Sum(p => p.wPoint.HasValue ? p.wPoint.Value / Convert.ToDecimal(Utils.AmtBase()) : 0).ToString(ConstantString.STR_AMT_FORMAT);
            wTotalChargeBFExp = _resultSet.Where(p => !(p.wStatus ?? "").Equals("T")).Sum(p => p.wChargeBFExpAmount.HasValue ? p.wChargeBFExpAmount.Value / Convert.ToDecimal(Utils.AmtBase()) : 0).ToString(ConstantString.STR_AMT_FORMAT);
            wTotalRealBFExp = _resultSet.Where(p => !(p.wStatus ?? "").Equals("T")).Sum(p => p.wRealBFExpAmount.HasValue ? p.wRealBFExpAmount.Value / Convert.ToDecimal(Utils.AmtBase()) : 0).ToString(ConstantString.STR_AMT_FORMAT);
            wTotalChargeBFExpCard = _resultSet.Where(p => !(p.wStatus ?? "").Equals("T")).Sum(p => p.wChargeBFExpCardAmount.HasValue ? p.wChargeBFExpCardAmount.Value / Convert.ToDecimal(Utils.AmtBase()) : 0).ToString(ConstantString.STR_AMT_FORMAT);
            wTotalRealBFExpCard = _resultSet.Where(p => !(p.wStatus ?? "").Equals("T")).Sum(p => p.wRealBFExpCardAmount.HasValue ? p.wRealBFExpCardAmount.Value / Convert.ToDecimal(Utils.AmtBase()) : 0).ToString(ConstantString.STR_AMT_FORMAT);
            VisSpPoint = Visibility.Visible;
        }

        void miw_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            var obj = sender as GetMonthlyInterestWorkListResult;
            if (e.PropertyName != "wHasChanged") {

                obj.wHasChanged = true;
            } else if (e.PropertyName == "wTConfrimPenalty") {
                if (obj.wTConfrimPenalty < 0) {
                    obj.wTConfrimPenalty = 0;
                } else if (obj.wTConfrimPenalty > obj.wChargePenalty) {
                    obj.wTConfrimPenalty = obj.wChargePenalty ?? 0;
                }
            } else if (e.PropertyName == "wTConfrimInterestAmount") {
                if (obj.wTConfrimInterestAmount < 0) {
                    obj.wTConfrimInterestAmount = 0;
                } else if (obj.wTConfrimInterestAmount > obj.wInterestAmount) {
                    obj.wTConfrimInterestAmount = obj.wInterestAmount ?? 0;
                }
            }
        }

        void miwpp_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            var obj = sender as GetMonthlyInterestWorkPartialPointListResult;
            if (e.PropertyName != "wHasChanged") {
                obj.wHasChanged = true;
            } else if (e.PropertyName == "wTConfrimPenalty") {
                if (obj.wTConfrimPenalty < 0) {
                    obj.wTConfrimPenalty = 0;
                } else if (obj.wTConfrimPenalty > obj.wChargePenalty) {
                    obj.wTConfrimPenalty = obj.wChargePenalty ?? 0;
                }
            } else if (e.PropertyName == "wTConfrimInterestAmount") {
                if (obj.wTConfrimInterestAmount < 0) {
                    obj.wTConfrimInterestAmount = 0;
                } else if (obj.wTConfrimInterestAmount > obj.wOrgInterestAmount) {
                    obj.wTConfrimInterestAmount = obj.wOrgInterestAmount ?? 0;
                }
            } else if (e.PropertyName == "wTConfrimPoint") {
                if (obj.wTConfrimPoint < 0) {
                    obj.wTConfrimPoint = 0;
                } else if (obj.wTConfrimPoint > obj.wOrgInterestAmount) {
                    obj.wTConfrimPoint = obj.wOrgInterestAmount ?? 0;
                }
            } else if (e.PropertyName == "wTConfirmBFExpAmount") {
                if (obj.wTConfirmBFExpAmount < 0) {
                    obj.wTConfirmBFExpAmount = 0;
                } else if (obj.wTConfirmBFExpAmount > obj.wChargeBFExpAmount) {
                    obj.wTConfirmBFExpAmount = obj.wChargeBFExpAmount ?? 0;
                }
            } else if (e.PropertyName == "wTConfirmBFExpCardAmount") {
                if (obj.wTConfirmBFExpCardAmount < 0) {
                    obj.wTConfirmBFExpCardAmount = 0;
                } else if (obj.wTConfirmBFExpCardAmount > obj.wChargeBFExpCardAmount) {
                    obj.wTConfirmBFExpCardAmount = obj.wChargeBFExpCardAmount ?? 0;
                }
            }
        }

        void _spvm_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wCheckBox1":
                    EnableUcList2();
                    break;
            }
        }

        void UcList1VM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (__spvm.UcList1VM.SelectedItem.Key == "Agent") {
                if (__spvm.NViswDate == Visibility.Visible) {

                    __spvm.SearchPanelModel[2].pVisibility = true;
                    __spvm.SearchPanelModel[3].pVisibility = false;
                }

                VisMonthlyIntPar = Visibility.Visible;
                VisMonthlyInt = Visibility.Collapsed;
                __isMonthlySendInterest = false;

                MonthlyInterestWorkList = null;

                HideColumns = IsDeductBFExp ? "" : "21,22,23,24,25,26,31,32";
            } else {
                if (__spvm.NViswText1 == Visibility.Visible) {

                    __spvm.SearchPanelModel[2].pVisibility = false;
                    __spvm.SearchPanelModel[3].pVisibility = true;
                }
                VisMonthlyIntPar = Visibility.Collapsed;
                VisMonthlyInt = Visibility.Visible;
                __isMonthlySendInterest = true;

                MonthlyInterestWorkPartialPointList = null;
            }

            __spvm.RefreshLayout();
        }
        private void EnableUcList2() {
            if (__spvm.wCheckBox1 == "Y")
                __spvm.UcList2VM.wIsEnabled = false;
            else
                __spvm.UcList2VM.wIsEnabled = true;
        }

        private void OnReportCommand() {
            CreatePage(
                "RollsMary.Report.dll",
                "RollsMary.Report.View.ReportSummaryView",
                "RRPTMTHINTERESTRPT",
                new ModelBase() { bFunctionCd = "RRPTMTHINTERESTRPT" }
                );
        }

        ////Run_ListViewExportCommand
        //private void OnExportCommand(object pData) {
        //    IsBusy = true;
        //    if (pData is ListView) {
        //        if (UcPagerVM.RecordCount > 0) {
        //            if (VisMonthlyIntPar == Visibility.Visible) {
        //                Share.Helper.Report.ExportToExcel.ExportFromListView<GetMonthlyInterestWorkPartialPointListResult>(pData as ListView, _oMonthlyInterestWorkPartialPointList);
        //            }
        //            else {
        //                Share.Helper.Report.ExportToExcel.ExportFromListView<GetMonthlyInterestWorkListResult>(pData as ListView, _oMonthlyInterestWorkList);
        //            }
        //        }
        //        else {
        //            ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
        //        }
        //    }
        //    IsBusy = false;
        //}

        private void OnCheckAllCommand() {
            if (__isMonthlySendInterest) {
                if (_oMonthlyInterestWorkList != null) {
                    foreach (var result in _oMonthlyInterestWorkList) {
                        if (result.wStatus.Equals("A")) {
                            result.wTempStatus = "P";
                        }
                    }
                }
            } else {
                if (_oMonthlyInterestWorkPartialPointList != null) {
                    foreach (var result in _oMonthlyInterestWorkPartialPointList) {
                        if (result.wStatus.Equals("A")) {
                            result.wTempStatus = "P";
                        }
                    }
                }
            }

            //LoadPagedData();
            __UcPagerVM.PageNum = 1;
        }

        private void OnUncheckAllCommand() {

            if (__isMonthlySendInterest) {
                if (_oMonthlyInterestWorkList != null) {
                    foreach (var result in _oMonthlyInterestWorkList) {
                        if (result.wTempStatus.Equals("P") && result.wStatus.Equals("A")) { //only not saved status S can be revert back to A
                            result.wTempStatus = "A";
                        }
                    }
                }

            } else {
                if (_oMonthlyInterestWorkPartialPointList != null) {
                    foreach (var result in _oMonthlyInterestWorkPartialPointList) {
                        if (result.wTempStatus.Equals("P") && result.wStatus.Equals("A")) { //only not saved status S can be revert back to A
                            result.wTempStatus = "A";
                        }
                    }
                }
            }

            //LoadPagedData();
            __UcPagerVM.PageNum = 1;
        }

        //Confirm_LostFocus
        private void OnComfirm(object obj) {
            TextBox tb = obj as TextBox;
            if (String.IsNullOrWhiteSpace(tb.Text)) return;
            GetMonthlyInterestWorkPartialPointListResult _monthlyInterestWork = (GetMonthlyInterestWorkPartialPointListResult)tb.DataContext;
            if (_monthlyInterestWork != null) {
                string _nuName = tb.Name;
                if (!IsDeductBFExp) {
                    if (_nuName == "nuInterest") {
                        if (Convert.ToDouble(((_monthlyInterestWork.wOrgInterestAmount ?? 0) - (_monthlyInterestWork.wConfrimPenalty ?? 0) - (_monthlyInterestWork.wConfrimPoint ?? 0)) / 10000) < Convert.ToDouble(tb.Text)) {
                            tb.Text = Convert.ToDouble(((_monthlyInterestWork.wOrgInterestAmount ?? 0) - (_monthlyInterestWork.wConfrimPenalty ?? 0) - (_monthlyInterestWork.wConfrimPoint ?? 0)) / 10000).ToString();
                        }

                    } else if (_nuName == "nuPoint") {
                        if (Convert.ToDouble(((_monthlyInterestWork.wOrgInterestAmount ?? 0) - (_monthlyInterestWork.wConfrimPenalty ?? 0) - (_monthlyInterestWork.wConfrimInterestAmount ?? 0))) < Convert.ToDouble(tb.Text)) {
                            tb.Text = Convert.ToDouble((_monthlyInterestWork.wOrgInterestAmount ?? 0) - (_monthlyInterestWork.wConfrimPenalty ?? 0) - (_monthlyInterestWork.wConfrimInterestAmount ?? 0)).ToString();
                        }
                    }

                } else {
                    if (_nuName == "nuBFExp") {
                        //前欠消費扣積分
                        double _wBFExpRemain = (Convert.ToDouble(tb.Text) * 10000);
                        double _wBFExpCardRemain = Convert.ToDouble(_monthlyInterestWork.wConfirmBFExpCardAmount);
                        //以8折計算欠前卡消費
                        double _wPoint = Convert.ToDouble(_monthlyInterestWork.wOrgPoint * (_monthlyInterestWork.wFxRate ?? 1)) * 0.8 - _wBFExpCardRemain;
                        if (_wPoint >= 0) { //當積分扣完欠前卡消費尚有餘額，以扣欠前卡消費
                            _wBFExpCardRemain = 0;
                            _wPoint = _wPoint / 0.8 - _wBFExpRemain;
                        } else {
                            _wBFExpCardRemain = Math.Abs(_wPoint);
                        }

                        _wBFExpRemain = _wBFExpCardRemain > 0 ? _wBFExpRemain : Math.Abs(_wPoint);
                        double _wInterestAmount = Convert.ToDouble((_monthlyInterestWork.wInterestAmount ?? 0) * (_monthlyInterestWork.wFxRate ?? 1)) - Convert.ToDouble((_monthlyInterestWork.wConfrimPenalty ?? 0) * (_monthlyInterestWork.wFxRate ?? 1));

                        if (_wBFExpCardRemain > 0) {
                            _wInterestAmount = _wInterestAmount - _wBFExpCardRemain;
                            _wInterestAmount = _wInterestAmount - _wBFExpRemain;
                        } else {
                            _wInterestAmount = _wInterestAmount - _wBFExpRemain;
                        }

                        if ((_wInterestAmount - Convert.ToDouble(_monthlyInterestWork.wConfrimInterestAmount * (_monthlyInterestWork.wFxRate ?? 1)) < 0)) {
                            _monthlyInterestWork.wConfirmBFExpAmount = 0;
                            tb.Text = "0";
                        }

                    } else if (_nuName == "nuBFExpCard") {
                        //前欠消費扣積分
                        double _wBFExpRemain = Convert.ToDouble(_monthlyInterestWork.wConfirmBFExpAmount);
                        double _wBFExpCardRemain = (Convert.ToDouble(tb.Text) * 10000);
                        //以8折計算欠前卡消費
                        double _wPoint = Convert.ToDouble(_monthlyInterestWork.wOrgPoint * (_monthlyInterestWork.wFxRate ?? 1)) * 0.8 - _wBFExpCardRemain;
                        if (_wPoint >= 0) { //當積分扣完欠前卡消費尚有餘額，以扣欠前卡消費
                            _wBFExpCardRemain = 0;
                            _wPoint = _wPoint / 0.8 - _wBFExpRemain;
                        } else {
                            _wBFExpCardRemain = Math.Abs(_wPoint);
                        }

                        _wBFExpRemain = _wBFExpCardRemain > 0 ? _wBFExpRemain : Math.Abs(_wPoint);
                        double _wInterestAmount = Convert.ToDouble((_monthlyInterestWork.wInterestAmount ?? 0) * (_monthlyInterestWork.wFxRate ?? 1)) - Convert.ToDouble((_monthlyInterestWork.wConfrimPenalty ?? 0) * (_monthlyInterestWork.wFxRate ?? 1));

                        if (_wBFExpCardRemain > 0) {
                            _wInterestAmount = _wInterestAmount - _wBFExpCardRemain;
                            _wInterestAmount = _wInterestAmount - _wBFExpRemain;
                        } else {
                            _wInterestAmount = _wInterestAmount - _wBFExpRemain;
                        }

                        if ((_wInterestAmount - Convert.ToDouble(_monthlyInterestWork.wConfrimInterestAmount * (_monthlyInterestWork.wFxRate ?? 1)) < 0)) {
                            _monthlyInterestWork.wConfirmBFExpCardAmount = 0;
                            tb.Text = "0";
                        }

                    } else if (_nuName == "nuPenalty") {
                        //前欠消費扣積分
                        double _wBFExpRemain = Convert.ToDouble(_monthlyInterestWork.wConfirmBFExpAmount);
                        double _wBFExpCardRemain = (Convert.ToDouble(tb.Text) * 10000);
                        //以8折計算欠前卡消費
                        double _wPoint = Convert.ToDouble(_monthlyInterestWork.wOrgPoint * (_monthlyInterestWork.wFxRate ?? 1)) * 0.8 - _wBFExpCardRemain;
                        if (_wPoint >= 0) { //當積分扣完欠前卡消費尚有餘額，以扣欠前卡消費
                            _wBFExpCardRemain = 0;
                            _wPoint = _wPoint / 0.8 - _wBFExpRemain;
                        } else {
                            _wBFExpCardRemain = Math.Abs(_wPoint);
                        }

                        _wBFExpRemain = _wBFExpCardRemain > 0 ? _wBFExpRemain : Math.Abs(_wPoint);
                        double _wInterestAmount = Convert.ToDouble((_monthlyInterestWork.wInterestAmount ?? 0) * (_monthlyInterestWork.wFxRate ?? 1)) - Convert.ToDouble((_monthlyInterestWork.wConfrimPenalty ?? 0) * (_monthlyInterestWork.wFxRate ?? 1));

                        if (_wBFExpCardRemain > 0) {
                            _wInterestAmount = _wInterestAmount - _wBFExpCardRemain;
                            _wInterestAmount = _wInterestAmount - _wBFExpRemain;
                        } else {
                            _wInterestAmount = _wInterestAmount - _wBFExpRemain;
                        }

                        if ((_wInterestAmount - Convert.ToDouble(_monthlyInterestWork.wConfrimInterestAmount * (_monthlyInterestWork.wFxRate ?? 1)) < 0)) {
                            _monthlyInterestWork.wConfrimPenalty = 0;
                            tb.Text = "0";
                        } else {
                            return;
                        }
                    } else if (_nuName == "nuInterest") {
                        //前欠消費扣積分
                        double _wBFExpRemain = Convert.ToDouble(_monthlyInterestWork.wConfirmBFExpAmount);
                        double _wBFExpCardRemain = Convert.ToDouble(_monthlyInterestWork.wConfirmBFExpCardAmount);
                        //以8折計算欠前卡消費
                        double _wPoint = Convert.ToDouble(_monthlyInterestWork.wOrgPoint * (_monthlyInterestWork.wFxRate ?? 1)) * 0.8 - _wBFExpCardRemain;
                        if (_wPoint >= 0) { //當積分扣完欠前卡消費尚有餘額，以扣欠前卡消費
                            _wBFExpCardRemain = 0;
                            _wPoint = _wPoint / 0.8 - _wBFExpRemain;
                        } else {
                            _wBFExpCardRemain = Math.Abs(_wPoint);
                        }

                        if (_wPoint < 0) {
                            _wBFExpCardRemain = _wBFExpRemain > 0 ? (Convert.ToDouble(_monthlyInterestWork.wConfirmBFExpCardAmount)) : Math.Abs(_wPoint);
                        }

                        double _MaxInterestAmount = Convert.ToDouble(_monthlyInterestWork.wInterestAmount * (_monthlyInterestWork.wFxRate ?? 1)) - Convert.ToDouble(_monthlyInterestWork.wConfrimPenalty * (_monthlyInterestWork.wFxRate ?? 1)) - _wBFExpRemain - _wBFExpCardRemain;

                        if (Convert.ToDouble(tb.Text) * 10000 > _MaxInterestAmount) {
                            tb.Text = (_MaxInterestAmount / 10000 / Convert.ToDouble(_monthlyInterestWork.wFxRate ?? 1)).ToString(ConstantString.STR_AMT_FORMAT);
                        }
                    } else if (_nuName == "nuPoint") {
                        //前欠消費扣積分
                        double _wMaxPoint = Convert.ToDouble(_monthlyInterestWork.wOrgPoint * (_monthlyInterestWork.wFxRate ?? 1)) * 0.8 - (Convert.ToDouble(_monthlyInterestWork.wConfirmBFExpCardAmount));

                        _wMaxPoint = _wMaxPoint / 0.8 - Convert.ToDouble(_monthlyInterestWork.wConfirmBFExpAmount);

                        _wMaxPoint = (_wMaxPoint < 0) ? 0 : _wMaxPoint;

                        if (Convert.ToDouble(tb.Text) * 10000 > _wMaxPoint) {
                            tb.Text = (_wMaxPoint / 10000).ToString(ConstantString.STR_AMT_FORMAT);
                        }
                    }
                }
            }
        }

        //btnVoid_Click
        private void InterestCancel(object record) {
            if (__isMonthlySendInterest) {
                GetMonthlyInterestWorkListResult result = record as GetMonthlyInterestWorkListResult;
                if (result != null) {
                    result.wTempStatus = "T";
                    result.wStatus = "T";
                    ////Indivdual Save for void record
                    //__updByActionCode = ucActionCode.BindingSubmitCode;
                    //AcsShared.PageParam.Action = AcsPageAction.Edit;
                    //AcsUtils.Busy(Lang.msgInfoPlsWait);
                    //AcsShared.CheckBeforeProcess(this, __updByActionCode, AcsShared.PageParam.Action);
                    //Run_SaveCommand();
                    Check_ActionCodeProcess("VOID_INTEREST", new ModelBase() { bData = result }, ViewModelCode.MTHINTERWORKLST);
                }
            } else {
                GetMonthlyInterestWorkPartialPointListResult result = record as GetMonthlyInterestWorkPartialPointListResult;
                if (result != null) {

                    //Clean up checked records
                    var _qChangedRec = _oMonthlyInterestWorkPartialPointList.Where(q => q.wHasChanged);
                    if (_qChangedRec.Any()) {
                        foreach (var _rec in _qChangedRec) {
                            _rec.wHasChanged = false;
                        }
                    }

                    result.wTempStatus = "T";
                    result.wStatus = "T";
                    //Indivdual Save for void record
                    //__updByActionCode = ucActionCode.BindingSubmitCode;
                    //AcsShared.PageParam.Action = AcsPageAction.Edit;
                    //AcsUtils.Busy(Lang.msgInfoPlsWait);
                    //AcsShared.CheckBeforeProcess(this, __updByActionCode, AcsShared.PageParam.Action);
                    //Run_SaveCommand();
                    Check_ActionCodeProcess("VOID_INTEREST", new ModelBase() { bData = result }, ViewModelCode.MTHINTERWORKLST);
                }
            }
        }

        private async void CancelData(GetMonthlyInterestWorkListResult cancelData) {
            GetMonthlyInterestResult _data = new GetMonthlyInterestResult();
            if (cancelData != null) {
                _data.wCurrCode = cancelData.wCurrCode;
                _data.RowID = cancelData.RowID.HasValue ? cancelData.RowID.Value : long.MinValue;
                _data.wAgentCodeIn = cancelData.wAgentCodeIn;
                _data.wCageCodeIn = LoginInfo.wCageCodeIn;
                _data.wCapitalAmount = cancelData.wCapitalAmount.HasValue ? cancelData.wCapitalAmount.Value : 0;
                _data.wCapitalTranRid = cancelData.wCapitalTranRID.HasValue ? cancelData.wCapitalTranRID.Value : 0;
                _data.wChargePenalty = cancelData.wChargePenalty.HasValue ? cancelData.wChargePenalty.Value : 0;
                _data.wCompNo = LoginInfo.wCompNo;
                _data.wConfrimInterestAmount = cancelData.wConfrimInterestAmount.HasValue ? cancelData.wConfrimInterestAmount.Value : 0;
                _data.wConfrimPenalty = cancelData.wConfrimPenalty.HasValue ? cancelData.wConfrimPenalty.Value : 0;
                _data.wCrtBy = base.UpdateUserRid ?? 0;
                _data.wCurDateTime = DateTime.UtcNow.AddHours(8);
                _data.wInterestAmount = cancelData.wInterestAmount.HasValue ? cancelData.wInterestAmount.Value : 0;
                _data.wInterestDate = cancelData.wInterestDate.HasValue ? cancelData.wInterestDate.Value : DateTime.MinValue;
                _data.wPeriodCodeIn = LoginInfo.wPeriodCodeIn;
                _data.wRealInterestAmount = cancelData.wRealInterestAmount.HasValue ? cancelData.wRealInterestAmount.Value : 0;
                _data.wRealPenalty = cancelData.wRealPenalty.HasValue ? cancelData.wRealPenalty.Value : 0;
                _data.wRefNo = cancelData.wRefNo;
                _data.wRemark = cancelData.wRemark;
                _data.wShift = LoginInfo.wInputShift[0];
                _data.wStatus = cancelData.wStatus[0];
                _data.wTtlPenalty = cancelData.wTtlPenalty.HasValue ? cancelData.wTtlPenalty.Value : 0;
                _data.wUpdBy = base.UpdateUserRid ?? 0;
                _data.wUpdDt = DateTime.UtcNow.AddHours(8);
                _data.wDepositDateTime = cancelData.wOrgDate.HasValue ? cancelData.wOrgDate.Value : DateTime.MinValue;
                _data.wCustomerRid = cancelData.wCustomerRid;
                _data.wAgentCName = cancelData.wAgentCName;
                _data.wAgentCode_Display = cancelData.wAgentCode_Display;
                _data.wRate = cancelData.wRate;
                _data.wPenaltyID = cancelData.wPenaltyID;
                _data.wTtlCapitalAmount = 0;
                _data.wTtlRolling = 0;
                _data.wYearMth = "";
                _data.wPoint = 0;
                _data.wIsPartialPoint = 'N';
                _data.wBFExpAmount = 0;
                _data.wChargeBFExpAmount = 0;
                _data.wRealBFExpAmount = 0;
                _data.wConfrimBFExpAmount = 0;
                _data.wBFExpCardAmount = 0;
                _data.wChargeBFExpCardAmount = 0;
                _data.wRealBFExpCardAmount = 0;
                _data.wConfrimBFExpCardAmount = 0;
            }

            var __hasError = false;
            IsSaveBusy = true;
            var _rt = new SetProcessMonthlyInterestRt() {
                pCageCodeIn = LoginInfo.wCageCodeIn,
                pCompNo = LoginInfo.wCompNo,
                pInputDate = LoginInfo.wInputDate,
                pInputShift = LoginInfo.wInputShift,
                pPeriodCodeIn = LoginInfo.wPeriodCodeIn,
                pCounter = LoginInfo.wCounter,
                pLineGrp = LoginInfo.wLineGrp,
                pIsMonthlySendInterest = __isMonthlySendInterest,
                bActionType = 'U',
                bMainCompNo = LoginInfo.wCompMainNo,
                bMainCageCodeIn = LoginInfo.wCageMainCodeIn,
                bMainCounter = LoginInfo.wCounterMain,
                pData = new GetMonthlyInterestResult[] { _data }
            };

            var _rtn = await __repository.SetProcessMonthlyInterest(_rt);
            if (_rtn.msg == "OK") {
                foreach (SetProcessMonthlyInterestResult _rtnData in _rtn.wLst) {
                    switch (_rtnData.wTable) {
                        case "eChipTran":
                            if (_rtnData.wInputRowID == 1) {
                                SendSMS(_rtnData.RowID ?? 0);
                            }
                            break;
                    }
                }
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn.msg + "\n" + _rtn.msgInfo ?? string.Empty);
                __hasError = true;
                //has error, stop the loop
            }
            IsSaveBusy = false;

            if (!__hasError) {
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                LoadData();
            }
        }

        private async void CancelPartialData(GetMonthlyInterestWorkPartialPointListResult cancelData) {
            GetMonthlyInterestResult _data = new GetMonthlyInterestResult();
            if (cancelData != null) {
                _data.wCurrCode = cancelData.wCurrCode;
                _data.RowID = cancelData.RowID.HasValue ? cancelData.RowID.Value : long.MinValue;
                _data.wAgentCodeIn = cancelData.wAgentCodeIn;
                _data.wCageCodeIn = LoginInfo.wCageCodeIn;
                _data.wCapitalAmount = cancelData.wCapitalAmount.HasValue ? cancelData.wCapitalAmount.Value : 0;
                _data.wCapitalTranRid = cancelData.wCapitalTranRID.HasValue ? cancelData.wCapitalTranRID.Value : 0;
                _data.wChargePenalty = cancelData.wChargePenalty.HasValue ? cancelData.wChargePenalty.Value : 0;
                _data.wCompNo = LoginInfo.wCompNo;
                _data.wConfrimInterestAmount = cancelData.wConfrimInterestAmount.HasValue ? cancelData.wConfrimInterestAmount.Value : 0;
                _data.wConfrimPenalty = cancelData.wConfrimPenalty.HasValue ? cancelData.wConfrimPenalty.Value : 0;
                _data.wCrtBy = base.UpdateUserRid ?? 0;
                _data.wCurDateTime = DateTime.UtcNow.AddHours(8);
                _data.wInterestAmount = cancelData.wInterestAmount.HasValue ? cancelData.wInterestAmount.Value : 0;
                _data.wInterestDate = cancelData.wInterestDate.HasValue ? cancelData.wInterestDate.Value : DateTime.MinValue;
                _data.wPeriodCodeIn = LoginInfo.wPeriodCodeIn;
                _data.wRealInterestAmount = cancelData.wRealInterestAmount.HasValue ? cancelData.wRealInterestAmount.Value : 0;
                _data.wRealPenalty = cancelData.wRealPenalty.HasValue ? cancelData.wRealPenalty.Value : 0;
                _data.wRefNo = cancelData.wRefNo;
                _data.wRemark = cancelData.wRemark;
                _data.wShift = LoginInfo.wInputShift[0];
                _data.wStatus = cancelData.wStatus[0];
                _data.wTtlPenalty = cancelData.wTtlPenalty.HasValue ? cancelData.wTtlPenalty.Value : 0;
                _data.wUpdBy = base.UpdateUserRid ?? 0;
                _data.wUpdDt = DateTime.UtcNow.AddHours(8);
                _data.wDepositDateTime = cancelData.wOrgDate.HasValue ? cancelData.wOrgDate.Value : DateTime.MinValue;
                _data.wCustomerRid = cancelData.wCustomerRid;
                _data.wAgentCName = cancelData.wAgentCName;
                _data.wAgentCode_Display = cancelData.wAgentCode_Display;
                _data.wRate = cancelData.wRate;
                _data.wPenaltyID = cancelData.wPenaltyID;
                _data.wTtlCapitalAmount = cancelData.wTtlCapitalAmount;
                _data.wTtlRolling = cancelData.wTtlRolling;
                _data.wYearMth = cancelData.wYearMth;
                _data.wPoint = cancelData.wPoint;
                _data.wOrgInterestAmount = cancelData.wOrgInterestAmount ?? 0;
                _data.wConfrimPoint = cancelData.wConfrimPoint ?? 0;
                _data.wOrgChargePenalty = cancelData.wOrgChargePenalty ?? 0;
                _data.wOrgPoint = cancelData.wOrgPoint ?? 0;
                _data.wGuid = cancelData.wGuid;
                _data.wIsPartialPoint = 'Y';
                _data.wBFExpAmount = cancelData.wBFExpAmount.HasValue ? _data.wBFExpAmount = (decimal)cancelData.wBFExpAmount : 0;
                _data.wChargeBFExpAmount = cancelData.wChargeBFExpAmount.HasValue ? _data.wChargeBFExpAmount = (decimal)cancelData.wChargeBFExpAmount : 0;
                _data.wRealBFExpAmount = cancelData.wRealBFExpAmount.HasValue ? _data.wRealBFExpAmount = (decimal)cancelData.wRealBFExpAmount : 0;
                _data.wConfrimBFExpAmount = cancelData.wConfirmBFExpAmount.HasValue ? _data.wConfrimBFExpAmount = (decimal)cancelData.wConfirmBFExpAmount : 0;
                _data.wBFExpCardAmount = cancelData.wBFExpCardAmount.HasValue ? _data.wBFExpCardAmount = (decimal)cancelData.wBFExpCardAmount : 0;
                _data.wChargeBFExpCardAmount = cancelData.wChargeBFExpCardAmount.HasValue ? _data.wChargeBFExpCardAmount = (decimal)cancelData.wChargeBFExpCardAmount : 0;
                _data.wRealBFExpCardAmount = cancelData.wRealBFExpCardAmount.HasValue ? _data.wRealBFExpCardAmount = (decimal)cancelData.wRealBFExpCardAmount : 0;
                _data.wConfrimBFExpCardAmount = cancelData.wConfirmBFExpCardAmount.HasValue ? _data.wConfrimBFExpCardAmount = (decimal)cancelData.wConfirmBFExpCardAmount : 0;
            }

            var __hasError = false;
            IsSaveBusy = true;
            var _rt = new SetProcessMonthlyInterestRt() {
                pCageCodeIn = LoginInfo.wCageCodeIn,
                pCompNo = LoginInfo.wCompNo,
                pInputDate = LoginInfo.wInputDate,
                pInputShift = LoginInfo.wInputShift,
                pPeriodCodeIn = LoginInfo.wPeriodCodeIn,
                pCounter = LoginInfo.wCounter,
                pLineGrp = LoginInfo.wLineGrp,
                pIsMonthlySendInterest = __isMonthlySendInterest,
                bActionType = 'U',
                bMainCompNo = LoginInfo.wCompMainNo,
                bMainCageCodeIn = LoginInfo.wCageMainCodeIn,
                bMainCounter = LoginInfo.wCounterMain,
                pData = new GetMonthlyInterestResult[] { _data }
            };

            var _rtn = await __repository.SetProcessMonthlyInterest(_rt);
            if (_rtn.msg == "OK") {
                foreach (SetProcessMonthlyInterestResult _rtnData in _rtn.wLst) {
                    switch (_rtnData.wTable) {
                        case "eChipTran":
                            if (_rtnData.wInputRowID == 1) {
                                SendSMS(_rtnData.RowID ?? 0);
                            }
                            break;
                    }
                }
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn.msg + "\n" + _rtn.msgInfo ?? string.Empty);
                __hasError = true;
                //has error, stop the loop
            }
            IsSaveBusy = false;

            if (!__hasError) {
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                LoadData();
            }
        }

        private async void SendMissingSMS() {
            SendMissingMthInterestSMS(SearchPanelVM.wText1, base.UpdateUserRid ?? 0);
        }


        private void OnShowNameColumnCommand() {

            if (!VisNameColumn) {

                SearchStr = "存取 - 月息派發管理 - 中文名字";
                Check_ActionCodeProcess("SEARCH_SECRET", new ModelBase { bFunctionCd = ViewModelCode.MTHINTERWORKLST, bType = "ShowNameColumn" }, ViewModelCode.MTHINTERWORKLST);

                SearchStr = "";

            }
        }




        #endregion
    }
}
