using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Foreign.ForeignService;
using RollsMary.Foreign.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst.Foreign;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.ComponentModel;
using System.Linq;
using System.Windows;
using System.Windows.Input;

namespace RollsMary.Foreign.ViewModel {
    public class ForeignTranDtlV2ViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (UcAgentVM != null) {
                __UcAgentVM.PropertyChanged -= UcAgentVM_PropertyChanged;
                UcAgentVM.Cleanup();
            }

            if (ForeignTranDtlData != null) {
                ForeignTranDtlData.PropertyChanged -= ForeignTranDtlData_PropertyChanged;
            }
            if (ForeignTranRatioData != null) {
                ((INotifyPropertyChanged)ForeignTranRatioData).PropertyChanged -= ForeignDtlViewModel_PropertyChanged;
            }
            if (ForeignTranDtlCashInOutData != null) {
                ((INotifyPropertyChanged)ForeignTranDtlCashInOutData).PropertyChanged -= ForeignTranDtlCashInOutViewModel_PropertyChanged;
            }
            if (ForeignTranDtlExpInOutData != null) {
                ((INotifyPropertyChanged)ForeignTranDtlExpInOutData).PropertyChanged -= ForeignTranDtlExpInOutViewModel_PropertyChanged;
            }
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<ForeignTranDtlV2ViewModel>(TypeKey);
        }

        private IForeignRepository __repository;
        private bool _isAdminMode = false;
        private string _adminActionCode = "123";

        public ForeignTranDtlV2ViewModel(IForeignRepository pRepository) { __repository = pRepository; }

        public override void Set_ViewModel() {

            FunctionCd = ViewModelCode.FOREIGNTRANDTLV2;
            ModuleTitle = Lang.typeFOREIGNTRANDTL_Core;
            TitleName = Lang.typeFOREIGNTRANDTL_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {

            if (PageActionType == ActionType.NONE) {
                PageActionType = ActionType.INSERT;
            }

            LoadGameSite();
            Load_Data();
            Load_Ratio_Data();
            Load_Roll_Data();
            Load_InOut_Data();
            Load_SeqLst();

            base.Preload();
        }
        #region UC

        private UcAgentViewModel __UcAgentVM;
        public UcAgentViewModel UcAgentVM {
            get {
                if (__UcAgentVM == null) {
                    __UcAgentVM = new UcAgentViewModel() { VisAgentCodeText = System.Windows.Visibility.Collapsed };
                    __UcAgentVM.IsShowAgentRemark = false;
                    __UcAgentVM.PropertyChanged += UcAgentVM_PropertyChanged;
                }
                return __UcAgentVM;
            }
        }

        private UcCustomerViewModel __ucCustomerVM;
        public UcCustomerViewModel UcCustomerVM {
            get {
                if (__ucCustomerVM == null) {
                    __ucCustomerVM = new UcCustomerViewModel() { ShowUpload = false, IsPopImage = false };
                }
                return __ucCustomerVM;
            }
        }

        #endregion

        #region Command

        public override void Run_SaveCommand() {
            Save_Data();
            base.Run_SaveCommand();
        }

        public override void Run_PrintCommand() {
            base.Run_PrintCommand();
            if (ForeignTranDtlData == null) {
                ShowMessage(DialogType.Information, Lang.global_msgErrHasNoDataToPrint);
                return;
            }
        }

        private ICommand __ShowSecondCurrCommand;
        public ICommand ShowSecondCurrCommand {
            get {
                if (__ShowSecondCurrCommand == null) {
                    __ShowSecondCurrCommand = new RelayCommand(Show_SecondCurr);
                }
                return __ShowSecondCurrCommand;
            }
        }

        private ICommand __AddRatioCommand;
        public ICommand AddRatioCommand {
            get {
                if (__AddRatioCommand == null) {
                    __AddRatioCommand = new RelayCommand(Add_Ratio);
                }
                return __AddRatioCommand;
            }
        }

        private ICommand __AddRollCommand;
        public ICommand AddRollCommand {
            get {
                if (__AddRollCommand == null) {
                    __AddRollCommand = new RelayCommand(Add_Roll);
                }
                return __AddRollCommand;
            }
        }

        private ICommand __AddCashTipsCommand;
        public ICommand AddCashTipsCommand {
            get {
                if (__AddCashTipsCommand == null) {
                    __AddCashTipsCommand = new RelayCommand(Add_CashTips);
                }
                return __AddCashTipsCommand;
            }
        }

        private ICommand __AddExpTipsCommand;
        public ICommand AddExpTipsCommand {
            get {
                if (__AddExpTipsCommand == null) {
                    __AddExpTipsCommand = new RelayCommand(Add_ExpTips);
                }
                return __AddExpTipsCommand;
            }
        }

        private ICommand __DelCashTipsCommand;
        public ICommand DelCashTipsCommand {
            get {
                if (__DelCashTipsCommand == null) {
                    __DelCashTipsCommand = new RelayCommand<object>((param) => Del_CashTips(param as GetForeignTranDtlInOutResult));
                }
                return __DelCashTipsCommand;
            }
        }

        private ICommand __DelExpTipsCommand;
        public ICommand DelExpTipsCommand {
            get {
                if (__DelExpTipsCommand == null) {
                    __DelExpTipsCommand = new RelayCommand<object>((param) => Del_ExpTips(param as GetForeignTranDtlInOutResult));
                }
                return __DelExpTipsCommand;
            }
        }

        private ICommand __SettleCommand;
        public ICommand SettleCommand {
            get {
                if (__SettleCommand == null) {
                    __SettleCommand = new RelayCommand(() => Call_Settle());
                }
                return __SettleCommand;
            }
        }

        private ICommand __ForeignTranDtl_SelectionChangedCommand;
        public ICommand ForeignTranDtl_SelectionChangedCommand {
            get {
                if (__ForeignTranDtl_SelectionChangedCommand == null) {
                    __ForeignTranDtl_SelectionChangedCommand = new RelayCommand<GetForeignTranDtlV2Result>((param) => ForeignTranDtl_SelectionChanged(param));
                }
                return __ForeignTranDtl_SelectionChangedCommand;
            }
        }

        private ICommand _adminActionCommand;
        public ICommand AdminActionCommand {
            get {
                if (_adminActionCommand == null)
                    _adminActionCommand = new RelayCommand(CheckAdminAction);
                return _adminActionCommand;
            }
        }

        private ICommand __ImportRollingCommand;
        public ICommand ImportRollingCommand {
            get {
                if (__ImportRollingCommand == null) {
                    __ImportRollingCommand = new RelayCommand(Import_Rolling);
                }
                return __ImportRollingCommand;
            }
        }

        private ICommand __DelCommand;
        public ICommand DelCommand {
            get {
                if (__DelCommand == null) {
                    __DelCommand = new RelayCommand<object>((param) => Del_Data((GetForeignTranDtlRollResult)param));
                }
                return __DelCommand;
            }
        }
        #endregion

        #region Data Binding
        private GetForeignTranDtl_ByRowIDResult __ForeignTranDtlData;
        public GetForeignTranDtl_ByRowIDResult ForeignTranDtlData {
            get { return __ForeignTranDtlData; }
            set {
                Set(() => ForeignTranDtlData, ref __ForeignTranDtlData, value);

                if (ForeignTranDtlData != null) {
                    ForeignTranDtlData.PropertyChanged -= ForeignTranDtlData_PropertyChanged;
                    ForeignTranDtlData.PropertyChanged += ForeignTranDtlData_PropertyChanged;
                    // Foreign Status 
                    // 1 設定中, 2 要求開場, 
                    // 3 要求修改, 4 要求取消, 5 要求加彩, 6 要求離場
                    // 9 已取消, 10 已離場, 11 己結算
                    if (PageActionType == ActionType.INSERT) {
                        TourSelectVis = Visibility.Visible;
                    }

                    switch (value.wStatusForeign) {
                        case "1":
                            StatusForeignSource = Share.Global.OptionLst.Foreign.ForeignStatusLst.Options_Notconfirm;

                            if (PageActionType == ActionType.CONTINUE) {
                                StatusForeignSource = Share.Global.OptionLst.Foreign.ForeignStatusLst.Options_Continue;
                                IsEnabled = ForeignStatusType.CONTINUE_NEW;
                            } else {
                                IsEnabled = ForeignStatusType.NEW_SINGLE;
                            }
                            break;
                        case "2":
                        case "5":
                            StatusForeignSource = Share.Global.OptionLst.Foreign.ForeignStatusLst.Options_NotApp;
                            if (PageActionType == ActionType.CONTINUE) {
                                IsEnabled = ForeignStatusType.CONTINUE_EDIT;
                            } else {
                                IsEnabled = ForeignStatusType.EDIT;
                            }

                            // 加彩                        
                            RaisePropertyChanged("VisAddCapital");
                            break;
                        case "9":
                            StatusForeignSource = Share.Global.OptionLst.Foreign.ForeignStatusLst.Options;
                            IsEnabled = ForeignStatusType.CANCEL;
                            break;
                        case "10":
                            StatusForeignSource = Share.Global.OptionLst.Foreign.ForeignStatusLst.Options;
                            IsEnabled = ForeignStatusType.EXIT;
                            break;
                        case "11":
                            StatusForeignSource = Share.Global.OptionLst.Foreign.ForeignStatusLst.Options;
                            IsEnabled = ForeignStatusType.SETTLE;
                            VisSettle = Visibility.Visible;
                            Load_Settle_Data();
                            break;
                    }

                    LoadCustData();
                }
            }
        }

        // Binding to Whole Form IsEnabled
        private string _statusForeign;

        public string StatusForeign {
            get { return _statusForeign; }
            set {
                Set(() => StatusForeign, ref _statusForeign, value);

                RaisePropertyChanged("VisAddCapital");
            }
        }

        private ForeignStatusType __IsEnabled = ForeignStatusType.NEW_SINGLE;
        public ForeignStatusType IsEnabled { get { return __IsEnabled; } set { Set(() => IsEnabled, ref __IsEnabled, value); } }

        private bool __VisSecondCurr = false;
        public bool VisSecondCurr { get { return __VisSecondCurr; } set { Set(() => VisSecondCurr, ref __VisSecondCurr, value); } }

        public bool VisAddCapital { get { return ForeignTranDtlData == null ? false : StatusForeign == "5" ? true : false; } }

        private List<Share.Models.Option> __StatusForeignSource;
        public List<Share.Models.Option> StatusForeignSource { get { return __StatusForeignSource; } set { Set(() => StatusForeignSource, ref __StatusForeignSource, value); } }

        private string _foreignTourSelect = "2";
        private string prevStatusForeign = "";
        public string ForeignTourSelect { get { return _foreignTourSelect; } set { Set(() => ForeignTourSelect, ref _foreignTourSelect, value); } }


        private Visibility _tourSelectVis = Visibility.Collapsed;

        public Visibility TourSelectVis { get { return _tourSelectVis; } set { Set(() => TourSelectVis, ref _tourSelectVis, value); } }
        #region Summary

        private DataList<GetForeignTranDtlV2Result> __ForeignTranDtlDataLst;
        public DataList<GetForeignTranDtlV2Result> ForeignTranDtlDataLst { get { return __ForeignTranDtlDataLst; } set { Set(() => ForeignTranDtlDataLst, ref __ForeignTranDtlDataLst, value); } }

        private ObservableCollection<GetForeignTranDtl_ByRefNoResult> __ForeignTranDtlDataSeqLst;
        public ObservableCollection<GetForeignTranDtl_ByRefNoResult> ForeignTranDtlDataSeqLst { get { return __ForeignTranDtlDataSeqLst; } set { Set(() => ForeignTranDtlDataSeqLst, ref __ForeignTranDtlDataSeqLst, value); } }

        private ObservableCollection<GetForeignGameSiteListResult> _GameSiteLst;
        public ObservableCollection<GetForeignGameSiteListResult> GameSiteLst { get { return _GameSiteLst; } set { Set(() => GameSiteLst, ref _GameSiteLst, value); } }

        private DataList<GetForeignTranDtlRollResult> __ForeignTranDtlRollData;
        public DataList<GetForeignTranDtlRollResult> ForeignTranDtlRollData {
            get { return __ForeignTranDtlRollData; }
            set {
                Set(() => ForeignTranDtlRollData, ref __ForeignTranDtlRollData, value);

                ((INotifyPropertyChanged)ForeignTranDtlRollData).PropertyChanged -= ForeignTranDtlRollViewModel_PropertyChanged;
                ((INotifyPropertyChanged)ForeignTranDtlRollData).PropertyChanged += ForeignTranDtlRollViewModel_PropertyChanged;
            }
        }

        private string _adminAction;

        public string AdminAction {
            get { return _adminAction; }
            set {
                Set(() => AdminAction, ref _adminAction, value);
            }
        }
        #endregion

        #region Ratio

        private DataList<GetForeignTranAgentResult> __ForeignTranRatioData = new DataList<GetForeignTranAgentResult>();
        public DataList<GetForeignTranAgentResult> ForeignTranRatioData {
            get { return __ForeignTranRatioData; }
            set {
                Set(() => ForeignTranRatioData, ref __ForeignTranRatioData, value);

                ((INotifyPropertyChanged)ForeignTranRatioData).PropertyChanged -= ForeignDtlViewModel_PropertyChanged;
                ((INotifyPropertyChanged)ForeignTranRatioData).PropertyChanged += ForeignDtlViewModel_PropertyChanged;
            }
        }

        public decimal wTtlRatio {
            get {
                if (ForeignTranRatioData != null) {
                    decimal _rtnRatio = 0;
                    foreach (GetForeignTranAgentResult item in ForeignTranRatioData) {
                        _rtnRatio = _rtnRatio + item.wRatio;
                    }
                    return _rtnRatio;
                }

                //Cal_Commission();

                return 0;
            }
        }

        public DateTime? wInDateTime;
        public DateTime? wOutDateTime;

        public DateTime? wInTime {
            get { return wInDateTime; }
            set {
                if (value == null) {
                    Set(() => wInTime, ref wInDateTime, value);
                    return;
                }

                if (wInDateTime == null) {
                    if (wOutDateTime == null) {
                        ForeignTranDtlData.wInDateTime = DateTime.Today;
                    } else {
                        ForeignTranDtlData.wInDateTime = wOutDateTime;
                    }
                }

                Set(() => wInTime, ref wInDateTime, ((DateTime)ForeignTranDtlData.wInDateTime).Date + ((DateTime)value).TimeOfDay);
                if (((DateTime)ForeignTranDtlData.wInDateTime).Date + ((DateTime)value).TimeOfDay > wOutDateTime && ForeignTranDtlData.wOutDateTime != null) {
                    ForeignTranDtlData.wInDateTime = null;
                    ForeignTranDtlData.wOutDateTime = null;
                    wOutDateTime = null;
                }
            }
        }

        public DateTime? wOutTime {
            get { return wOutDateTime; }
            set {
                if (value == null) {
                    Set(() => wOutTime, ref wOutDateTime, value);
                    return;
                }

                bool _nullCheck = false;

                if (wOutDateTime == null) {
                    if (wInDateTime == null) {
                        ForeignTranDtlData.wOutDateTime = DateTime.Today;
                    } else {
                        ForeignTranDtlData.wOutDateTime = wInDateTime;
                    }
                    _nullCheck = true;
                }

                if (((DateTime)ForeignTranDtlData.wOutDateTime).Date + ((DateTime)value).TimeOfDay >= wInDateTime || wInDateTime == null) {
                    Set(() => wOutTime, ref wOutDateTime, ((DateTime)ForeignTranDtlData.wOutDateTime).Date + ((DateTime)value).TimeOfDay);
                } else {
                    if (_nullCheck) {
                        ForeignTranDtlData.wOutDateTime = null;
                    }
                }
            }
        }
        #endregion

        #region Tips

        private DataList<GetForeignTranDtlInOutResult> __ForeignTranDtlInOutData;
        public DataList<GetForeignTranDtlInOutResult> ForeignTranDtlInOutData {
            get { return __ForeignTranDtlInOutData; }
            set {
                Set(() => ForeignTranDtlInOutData, ref __ForeignTranDtlInOutData, value);
            }
        }

        private DataList<GetForeignTranDtlInOutResult> __ForeignTranDtlInCashOutData;
        public DataList<GetForeignTranDtlInOutResult> ForeignTranDtlCashInOutData {
            get { return __ForeignTranDtlInCashOutData; }
            set {
                Set(() => ForeignTranDtlCashInOutData, ref __ForeignTranDtlInCashOutData, value);

                ((INotifyPropertyChanged)ForeignTranDtlCashInOutData).PropertyChanged -= ForeignTranDtlCashInOutViewModel_PropertyChanged;
                ((INotifyPropertyChanged)ForeignTranDtlCashInOutData).PropertyChanged += ForeignTranDtlCashInOutViewModel_PropertyChanged;
            }
        }

        private DataList<GetForeignTranDtlInOutResult> __ForeignTranDtlExpInOutData;
        public DataList<GetForeignTranDtlInOutResult> ForeignTranDtlExpInOutData {
            get { return __ForeignTranDtlExpInOutData; }
            set {
                Set(() => ForeignTranDtlExpInOutData, ref __ForeignTranDtlExpInOutData, value);

                ((INotifyPropertyChanged)ForeignTranDtlExpInOutData).PropertyChanged -= ForeignTranDtlExpInOutViewModel_PropertyChanged;
                ((INotifyPropertyChanged)ForeignTranDtlExpInOutData).PropertyChanged += ForeignTranDtlExpInOutViewModel_PropertyChanged;
            }
        }

        decimal _wTtlCashTips = 0;
        public decimal wTtlCashTips {
            get {
                if (ForeignTranDtlCashInOutData != null) {
                    decimal _rtnTips = 0;
                    foreach (GetForeignTranDtlInOutResult item in ForeignTranDtlCashInOutData) {
                        _rtnTips = _rtnTips + item.wAmount;
                    }
                    return _rtnTips;
                }
                return 0;
            }

            set {
                Set(() => wTtlCashTips, ref _wTtlCashTips, value);
            }
        }

        decimal _wTtlExpTips = 0;
        public decimal wTtlExpTips {
            get {
                if (ForeignTranDtlExpInOutData != null) {
                    decimal _rtnTips = 0;
                    foreach (GetForeignTranDtlInOutResult item in ForeignTranDtlExpInOutData) {
                        _rtnTips = _rtnTips + item.wAmount;
                    }
                    return _rtnTips;
                }
                return 0;
            }

            set {
                Set(() => wTtlExpTips, ref _wTtlExpTips, value);
            }
        }


        #endregion

        #region Settle

        private ObservableCollection<Model.ForeignSettleModel> __ForeignSettleData;
        public ObservableCollection<Model.ForeignSettleModel> ForeignSettleData { get { return __ForeignSettleData; } set { Set(() => ForeignSettleData, ref __ForeignSettleData, value); } }

        private string __txtSettleTitle = Lang.txtSettle;
        public string txtSettleTitle { get { return __txtSettleTitle; } set { Set(() => txtSettleTitle, ref __txtSettleTitle, value); } }

        private Visibility __VisSettle = Visibility.Collapsed;
        public Visibility VisSettle { get { return __VisSettle; } set { Set(() => VisSettle, ref __VisSettle, value); } }

        private decimal __wAgentComm;

        public decimal wAgentComm { get { return __wAgentComm; } set { Set(() => wAgentComm, ref __wAgentComm, value); } }

        private decimal __wAgentSalary;
        public decimal wAgentSalary { get { return __wAgentSalary; } set { Set(() => wAgentSalary, ref __wAgentSalary, value); } }

        #endregion

        #endregion

        #region Event

        private void UcAgentVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {

            if (e.PropertyName == "wAgentCodeIn") {
                if (PageActionType == ActionType.INSERT) {

                    List<GetForeignTranAgentResult> _tmpRemoveLst = ForeignTranRatioData.Where(q => !string.IsNullOrEmpty(q.wAgentCodeIn)).ToList();
                    foreach (GetForeignTranAgentResult item in _tmpRemoveLst) {
                        ForeignTranRatioData.Remove(item);
                    }
                    if (!string.IsNullOrEmpty(UcAgentVM.wAgentCodeIn)) {
                        ForeignTranRatioData.Add(new GetForeignTranAgentResult() {
                            RowID = 0,
                            wForeignTranRID = 0,
                            wAgentCodeIn = UcAgentVM.wAgentCodeIn,
                            wAgentCode = UcAgentVM.wAgentCode,
                            wParticipantType = "",
                            wParticipantName = "",
                            wRatio = 0,
                            wCommRate = 0,
                            wCName = UcAgentVM.wAgentCName,
                            wAgentCode_Display = UcAgentVM.wAgentCode_DisPlay
                        });


                        UcCustomerVM.wAgentCodeIn = UcAgentVM.wAgentCodeIn;
                    } else {
                        UcCustomerVM.wAgentCodeIn = null;
                    }
                }
            }
        }

        private void UcCompanyVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {

            switch (e.PropertyName) {
                case "wCompNo":
                    if (PageActionType == ActionType.INSERT) {
                        //Cal_Commission();
                    }
                    break;
            }


        }

        private string __prevForeignTourNo = "";
        private void ForeignTranDtlData_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wForeignTourNo":
                    if (__prevForeignTourNo != ForeignTranDtlData.wForeignTourNo && !string.IsNullOrEmpty(ForeignTranDtlData.wForeignTourNo)) {
                        LoadForeignTourInformation();
                        __prevForeignTourNo = ForeignTranDtlData.wForeignTourNo;
                    }
                    break;
                case "wDrinkRate":
                    if (ForeignTranDtlData.wDrinkRate >= 0) {
                        ForeignTranDtlData.wCompDrinkRate = ForeignTranDtlData.wDrinkRate;
                        ForeignTranDtlData.wPoint = ForeignTranDtlData.wRolling * ForeignTranDtlData.wDrinkRate;
                    }
                    break;
                case "wDiscountRebateRate":
                    if (ForeignTranDtlData.wDiscountRebateRate >= 0) {
                        ForeignTranDtlData.wCompDiscountRebateRate = ForeignTranDtlData.wDiscountRebateRate;
                    }
                    break;

                case "wRolling":
                    if (ForeignTranDtlData.wRolling >= 0) {
                        ForeignTranDtlData.wPoint = ForeignTranDtlData.wRolling * ForeignTranDtlData.wDrinkRate;
                    }
                    break;
                case "wCustCurrCode":
                    ForeignTranDtlData.wSettleCurrCode = ForeignTranDtlData.wCustCurrCode;
                    break;

                case "wCapitalFxRate":
                case "wCapitalFxRateDiv":
                case "wCustFxRate":
                case "wCustFxRateDiv":
                case "wDateFxRate":
                case "wDateFxRateDiv":
                    Cal_Amount();
                    break;
            }
        }

        private void ForeignDtlViewModel_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "Count":
                case "wRatio":
                    RaisePropertyChanged("wTtlRatio");
                    break;
            }
        }

        private void ForeignTranDtlRollViewModel_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wCapitalType":
                    CheckCapitalType();
                    break;
            }

            switch (e.PropertyName) {
                case "Count": // Del or add
                case "wCapitalType":
                case "wCapital":
                    Cal_Amount();
                    break;
            }
        }

        private void ForeignTranDtlCashInOutViewModel_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "Count":
                case "wAmount":
                    RaisePropertyChanged("wTtlCashTips");
                    break;
            }
        }

        private void ForeignTranDtlExpInOutViewModel_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "Count":
                case "wAmount":
                    RaisePropertyChanged("wTtlExpTips");
                    break;
            }
        }
        #endregion

        #region Function

        private async void Load_Data() {
            IsBusy = true;
            try {
                switch (PageActionType) {
                    case ActionType.EDIT:
                    case ActionType.CONTINUE:
                        GetForeignTranDtl_ByRowIDRp _u = await __repository.GetForeignTranDtl_ByRowID(ParamIn.bRowID);

                        if (_u.wRecordCount > 0) {
                            GetForeignTranDtl_ByRowIDResult _tmpResult = new GetForeignTranDtl_ByRowIDResult();

                            _tmpResult = _u.wLst.FirstOrDefault();

                            //Set Value if Continue
                            if (PageActionType == ActionType.CONTINUE) {
                                _tmpResult.RowID = 0;
                                _tmpResult.wSeqNo = _tmpResult.wSeqNo + 1;
                                _tmpResult.wStatusForeign = "1";
                                _tmpResult.wStatusSMS = '0';
                                _tmpResult.wRolling = 0;
                                _tmpResult.wWinLoss = 0;
                                _tmpResult.wCapitalTmpStr = "";
                            }

                            //Set ActionType to Continue if wSeqNo > 1
                            if (_tmpResult.wSeqNo > 1) {
                                PageActionType = ActionType.CONTINUE;
                            }

                            ForeignTranDtlData = _tmpResult;

                            UcAgentVM.wAgentCodeIn = ForeignTranDtlData.wAgentCodeIn;
                            UcCustomerVM.wAgentCodeIn = ForeignTranDtlData.wAgentCodeIn;
                            UcCustomerVM.wCustomerRID = ForeignTranDtlData.wCustomerRID;

                            if (ForeignTranDtlData.wCapitalCurrCode != ForeignTranDtlData.wCustCurrCode ||
                                ForeignTranDtlData.wCapitalFxRate != 1 || ForeignTranDtlData.wCapitalFxRateDiv != 1 ||
                                ForeignTranDtlData.wCapitalToCompFxRate != 1 || ForeignTranDtlData.wCapitalToCompFxRateDiv != 1 ||
                                ForeignTranDtlData.wDateFxRate != 1 || ForeignTranDtlData.wDateFxRateDiv != 1) {
                                VisSecondCurr = true;
                            }

                            LoadForeignTranData();
                        } else {
                            New_Data();
                        }
                        break;
                    default:
                        New_Data();
                        break;
                }


            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void LoadCustData() {
            StatusForeign = ForeignTranDtlData.wStatusForeign;

            wInTime = ForeignTranDtlData.wInDateTime;
            wOutTime = ForeignTranDtlData.wOutDateTime;
        }

        private async void LoadGameSite() {
            GetForeignGameSiteListRp _rp = await __repository.GetForeignGameSiteList();
            if (_rp.msg == "OK" && _rp.wRecordCount > 0) {
                GameSiteLst = new ObservableCollection<GetForeignGameSiteListResult>(_rp.wLst);
            } else {
                if (GameSiteLst != null)
                    GameSiteLst.Clear();
            }
        }

        private async void LoadForeignTranData() {
            GetForeignTranDtlRt _rt = new GetForeignTranDtlRt() {
                pRefNo = "",
                pStatus = "",
                pForeignTourNo = ForeignTranDtlData.wForeignTourNo,
                pIsShowAll = 'N',
                pLineGrp = LoginInfo.wLineGrp,
                bPageNum = 1,
                bPageSize = 9999
            };

            GetForeignTranDtlV2Rp _rp = await __repository.GetForeignTranDtlV2Async(_rt);
            if (_rp.msg == "OK" && _rp.wRecordCount > 0) {
                ForeignTranDtlDataLst = new DataList<GetForeignTranDtlV2Result>(_rp.wLst);
            }
        }

        private void New_Data() {
            ForeignTranDtlData = new GetForeignTranDtl_ByRowIDResult() {
                wSeqNo = 1,
                wCompNo = LoginInfo.wCompNo,
                wCageCodeIn = LoginInfo.wCageCodeIn,
                wCurDateTime = DateTime.UtcNow.AddHours(8),
                wDate = LoginInfo.wInputDate ?? DateTime.UtcNow.AddHours(8),
                wShift = (LoginInfo.wInputShift ?? "").FirstOrDefault(),
                wPeriodCodeIn = LoginInfo.wPeriodCodeIn,
                wCustomerRID = 0,
                wGameSite = LoginInfo.wCompNo.ToString(),
                wGameSiteTax = 0,
                wRollTranNo = "0",
                wCommType = "1",
                wCustCurrCode = LoginInfo.wCurrCode,
                wCapitalCurrCode = LoginInfo.wCurrCode,
                wCustFxRate = 1,
                wCapitalFxRate = 1,
                wCustFxRateDiv = 1,
                wCapitalFxRateDiv = 1,
                wDateFxRate = 1,
                wDateFxRateDiv = 1,
                wCurrCode = LoginInfo.wCurrCode,//"HKD" // AcsShared.LoginInfo.wCurrCode,
                wSettleCurrCode = LoginInfo.wCurrCode,//"HKD" //AcsShared.LoginInfo.wCurrCode,
                wAmount = 0,
                wStatusForeign = "1",
                wStatusPlace = '1',
                wStatusSMS = '0',
                wRemark = "",
                wSendAgentSMS = 'N',
                wCapital = 0,
                wCapitalTypeTemp = "",
                wCapitalTemp = 0,
                wCapitalTempSMS = 0,
                wTableName = "",
                wCustToCompFxRate = 1,
                wCustToCompFxRateDiv = 1,
                wCapitalToCompFxRate = 1,
                wCapitalToCompFxRateDiv = 1,
                wCompCommRate = 0,
                wCompDrinkRate = 0,
                wCompDiscountRebateRate = 0,
                wIsAdminMode = "N",
                wOnTableCapitalAmt = 0,
                wForeignType = "FT",
                wForeignTourNo = "",
                wDrinkRate = 0,
                wAddCustType = "Y",
                wCapitalType = "",
                wInDateTime = DateTime.UtcNow.AddHours(8),
                wOutDateTime = null,
                wQuickRepayDay = 0,
                wQuickRepayCommRebateRate = 0,
                wForeignCashRollQuickRepayRebateRate = 0,
                wCapitalTmpStr = ""
            };
        }

        private async void Load_Ratio_Data() {
            GetForeignTranAgentRp _u = await __repository.GetForeignTranAgentAsync(new GetForeignRt() { pForeignTranRID = ((Model.ForeignModel)ParamIn).pForeignTranRID });
            if (_u.wRecordCount > 0) {
                ForeignTranRatioData = new DataList<GetForeignTranAgentResult>(_u.wLst);

                RaisePropertyChanged("wTtlRatio");
            } else {
                ForeignTranRatioData = new DataList<GetForeignTranAgentResult>();

                if (PageActionType == ActionType.INSERT) {

                    ForeignTranRatioData.Add(new GetForeignTranAgentResult() {
                        RowID = 0,
                        wForeignTranRID = 0,
                        wAgentCodeIn = "",
                        wAgentCode = "",
                        wParticipantType = "COMP",
                        wParticipantName = "海外賭場",
                        wRatio = 0,
                        wCommRate = 0,
                        wCName = "海外賭場",
                        wAgentCode_Display = ""
                    });

                    ForeignTranRatioData.Add(new GetForeignTranAgentResult() {
                        RowID = 0,
                        wForeignTranRID = 0,
                        wAgentCodeIn = "",
                        wAgentCode = "",
                        wParticipantType = "COMP",
                        wParticipantName = "公司",
                        wRatio = 0,
                        wCommRate = 0,
                        wCName = "公司",
                        wAgentCode_Display = ""
                    });
                }
            }
        }

        private async void Load_Roll_Data() {
            GetForeignTranDtlRollRp _u = await __repository.GetForeignTranDtlRollAsync(new GetForeignTranDtlRollRt() { pForeignTranDtlRID = ((Model.ForeignModel)ParamIn).bRowID });

            if (_u.wRecordCount > 0) {
                List<GetForeignTranDtlRollResult> _tmpRollList = _u.wLst.ToList();

                //Set Value if Continue
                if (PageActionType == ActionType.CONTINUE && ForeignTranDtlData.RowID == 0) {
                    foreach (GetForeignTranDtlRollResult _tmp in _tmpRollList) {
                        _tmp.RowID = 0;
                        _tmp.RecordState = "I";
                    }
                }

                ForeignTranDtlRollData = new DataList<GetForeignTranDtlRollResult>(_tmpRollList);
            } else {
                ForeignTranDtlRollData = new DataList<GetForeignTranDtlRollResult>();

                if (PageActionType == ActionType.INSERT) {
                    ForeignTranDtlRollData.Add(new GetForeignTranDtlRollResult() {
                        RowID = 0,
                        wForeignTranDtlRID = 0,
                        wCapitalType = "C",
                        wCapital = 0,
                        wRolling = 0,
                        wCommRate = 0
                    });
                }
            }
        }

        private async void Load_Settle_Data() {

            GetForeignTranSettleV2Rp _u = await __repository.GetForeignTranSettleV2Async(new GetForeignRt() { pForeignTourNo = ForeignTranDtlData.wForeignTourNo });
            if (_u.wRecordCount > 0) {
                txtSettleTitle = String.Format("{0}({1})", Lang.txtSettle, Lang.txtHKD);//, new Share.Helper.Converters.OptionConverter().Convert(_u.wLst.FirstOrDefault().wCustCurrCode, null, Share.Global.OptionLst.CurrCodeLst.Options, null));


                String _AgentCode = _u.wLst.Where(q => q.wType == "CUST").FirstOrDefault().wAgentCode;

                var _SettleQuery = from item in _u.wLst
                                   where item.wType == "COMP" && item.wRatio > 0 && item.wForeignTranRID == ForeignTranDtlData.wForeignTranRID
                                   group item by new { item.wForeignAgentCode_Display, item.wRatio } into x
                                   select new Model.ForeignSettleModel {

                                       wForeignAgentCode_Display = x.Key.wForeignAgentCode_Display
                                                  ,
                                       wRatio = x.Key.wRatio ?? 0
                                                  ,
                                       wSettleCommissionIn = x.Sum(q => q.wAgentCode == _AgentCode ? q.wSettleCommission : 0) ?? 0
                                                  ,
                                       wSettleCommission = x.Sum(q => q.wAgentCode == _AgentCode ? 0 : q.wSettleCommission) ?? 0
                                                  ,
                                       wSettleRealWinLoss = x.Sum(q => q.wSettleRealWinLoss) ?? 0

                                   };

                ForeignSettleData = new ObservableCollection<Model.ForeignSettleModel>(_SettleQuery);
            } else {
                ForeignSettleData = new ObservableCollection<Model.ForeignSettleModel>();
            }
        }

        private async void Load_InOut_Data() {

            GetForeignTranDtlInOutRp _u = await __repository.GetForeignTranDtlInOutAsync(new GetForeignRt() { pForeignTourNo = ((Model.ForeignModel)ParamIn).pTourNo, pRefNo = ((Model.ForeignModel)ParamIn).bRefNo });
            if (_u.wRecordCount > 0) {
                ForeignTranDtlInOutData = new DataList<GetForeignTranDtlInOutResult>(_u.wLst);
                ForeignTranDtlCashInOutData = new DataList<GetForeignTranDtlInOutResult>(_u.wLst.Where(q => new string[] { "CASH", "TIPS", "CASHI", "REDEN", "PCASH", "EXPRE" }.Contains(q.wInOutType)).ToList());
                ForeignTranDtlExpInOutData = new DataList<GetForeignTranDtlInOutResult>(_u.wLst.Where(q => new string[] { "EXP" }.Contains(q.wInOutType)).ToList());

                wTtlCashTips = ForeignTranDtlCashInOutData.Select(q => q.wAmount).Sum();
                wTtlExpTips = ForeignTranDtlExpInOutData.Select(q => q.wAmount).Sum();
            } else {
                ForeignTranDtlInOutData = new DataList<GetForeignTranDtlInOutResult>();
                ForeignTranDtlCashInOutData = new DataList<GetForeignTranDtlInOutResult>();
                ForeignTranDtlExpInOutData = new DataList<GetForeignTranDtlInOutResult>();
            }
        }

        private async void Load_SeqLst() {
            GetForeignTranDtl_ByRefNoRp _u = await __repository.GetForeignTranDtl_ByRefNoAsync(new GetForeignTranDtlRt() { pRefNo = ((Model.ForeignModel)ParamIn).bRefNo });
            if (_u.wRecordCount > 0) {
                ForeignTranDtlDataSeqLst = new ObservableCollection<GetForeignTranDtl_ByRefNoResult>(_u.wLst);
            } else {
                ForeignTranDtlDataSeqLst = new ObservableCollection<GetForeignTranDtl_ByRefNoResult>();
            }
        }

        private void Show_SecondCurr() {
            VisSecondCurr = !VisSecondCurr;
        }

        private void Add_Ratio() {
            if (UcAgentVM.wAgentCodeIn != null) {
                CreatePopup(typeof(View.Popup.ForeignRatioView), "Foreign_AddRatioView", new ModelBase() { bAgentCodeIn = UcAgentVM.wAgentCodeIn, bData = ForeignTranRatioData.Where(q => !string.IsNullOrEmpty(q.wAgentCodeIn)).ToList() }, false);
            }
        }

        private void Add_Roll() {
            if (ForeignTranDtlRollData.Count < ForeignCapitalTypeV2Lst.Options.Count) {
                ForeignTranDtlRollData.Add(new GetForeignTranDtlRollResult() {
                    RowID = 0,
                    wForeignTranDtlRID = ForeignTranDtlData.RowID,
                    wCapitalType = "",
                    wCapital = 0,
                    wRolling = 0,
                    wCommRate = 0
                });
            }
        }

        private void Add_CashTips() {
            ForeignTranDtlCashInOutData.Add(new GetForeignTranDtlInOutResult() {
                RowID = 0,
                wForeignTranDtlRID = ForeignTranDtlData.RowID,
                wForeignTourNo = ForeignTranDtlData.wForeignTourNo,
                wCustomerRID = ForeignTranDtlData.wCustomerRID,
                wCustCName = UcCustomerVM.wCustCName,
                wCustExtID = ForeignTranDtlData.wCustExtID,
                wCustExtName = ForeignTranDtlData.wCustExtName,
                wInOutType = "CASH",
                wAmount = 0,
                wCustFxRate = 0,
                wCustFxRateDiv = 0,
                wCustToCompFxRate = 0,
                wCustToCompFxRateDiv = 0,
                wCustToForeignSiteFxRate = 0,
                wCustToForeignSiteFxRateDiv = 0,
                wRemark = "",
                wCurDateTime = DateTime.UtcNow.AddHours(8)
            });
        }

        private void Add_ExpTips() {
            ForeignTranDtlExpInOutData.Add(new GetForeignTranDtlInOutResult() {
                RowID = 0,
                wForeignTranDtlRID = ForeignTranDtlData.RowID,
                wForeignTourNo = ForeignTranDtlData.wForeignTourNo,
                wCustomerRID = ForeignTranDtlData.wCustomerRID,
                wCustExtID = ForeignTranDtlData.wCustExtID,
                wCustExtName = ForeignTranDtlData.wCustExtName,
                wInOutType = "EXP",
                wAmount = 0,
                wCustFxRate = 0,
                wCustFxRateDiv = 0,
                wCustToCompFxRate = 0,
                wCustToCompFxRateDiv = 0,
                wCustToForeignSiteFxRate = 0,
                wCustToForeignSiteFxRateDiv = 0,
                wRemark = "",
                wCurDateTime = DateTime.UtcNow.AddHours(8)
            });
        }

        private void Del_CashTips(GetForeignTranDtlInOutResult pItem) {
            ForeignTranDtlCashInOutData.Remove(pItem);
        }

        private void Del_ExpTips(GetForeignTranDtlInOutResult pItem) {
            ForeignTranDtlExpInOutData.Remove(pItem);
        }

        private void Del_Data(GetForeignTranDtlRollResult pItem) {
            ForeignTranDtlRollData.Remove(pItem);
        }

        public override bool Before_SaveCommand() {
            decimal _capital = ForeignTranDtlRollData.Sum(x => x.wCapital);

            if (!CheckCapitalType())
                return false;

            if (string.IsNullOrEmpty(ForeignTranDtlData.wForeignTourNo) || string.IsNullOrEmpty(ForeignTranDtlData.wOpenBalanceRemark)) {
                ShowMessage(DialogType.Caution, Lang.msgInfoInputMissing + ": " + Lang.txtForeignTourNo + "," + Lang.txtOpenBalanceRemark);
                return false;
            } else if (ForeignTourSelect == "1" && (string.IsNullOrEmpty(ForeignTranDtlData.wPlayType) || string.IsNullOrEmpty(ForeignTranDtlData.wCapitalCurrCode) || ForeignTranDtlData.wCapitalFxRate == 0)) {
                ShowMessage(DialogType.Caution, Lang.msgInfoInputMissing + ": " + Lang.txtBettingMethod + "," + Lang.txtCapitalCurrCode + "," + Lang.wCurrRateProduct);
                return false;
            } else if (ForeignTourSelect == "2" && (string.IsNullOrEmpty(ForeignTranDtlData.wPlayType) || (ForeignTranDtlData.wAmount == 0 && _capital == 0) ||
                      string.IsNullOrEmpty(ForeignTranDtlData.wCapitalCurrCode) || ForeignTranDtlData.wCapitalFxRate == 0 || (ForeignTranDtlData.wAmount != 0 && _capital == 0))) {
                ShowMessage(DialogType.Caution, Lang.msgInfoInputMissing + ":" + Lang.txtBettingMethod + "," + Lang.wCapital + "," + Lang.txtCapitalCurrCode + "," + Lang.wCurrRateProduct);
                return false;
            } else if (ForeignTranDtlData.wGameSite == null) {
                ShowMessage(DialogType.Caution, Lang.msgInfoMissingSite);
                return false;
            } else if (string.IsNullOrEmpty(ForeignTranDtlData.wFollowStaff)) {
                ShowMessage(DialogType.Caution, Lang.msgInfoInputMissing + ": " + Lang.wFollowStaff);
                return false;
            } else if (string.IsNullOrEmpty(ForeignTranDtlData.wFollowStaffTel)) {
                ShowMessage(DialogType.Caution, Lang.msgInfoInputMissing + ": " + Lang.wFollowStaffTel);
                return false;
            } else if (ForeignTranDtlData.wCapitalThisGame <= 0) {
                ShowMessage(DialogType.Caution, Lang.msgInfoInputMissing + ": " + Lang.wCapitalThisGame);
                return false;
            } else if (ForeignTourSelect == "2" && string.IsNullOrEmpty(UcCustomerVM.wCustCName)) {
                ShowMessage(DialogType.Caution, Lang.msgInfoInputMissing + ": " + Lang.wCustName);
                return false;
            } else if (StatusForeign == "5" && ForeignTranDtlRollData.Where(x => x.wCapitalType == ForeignTranDtlData.wCapitalTypeTemp).Count() == 0) {
                ShowMessage(DialogType.Caution, Lang.msgAddCapitalTypeError);
                return false;
            }

            return base.Before_SaveCommand();
        }

        private async void Save_Data() {

            ForeignTranDtlData.wIsAdminMode = _isAdminMode ? "Y" : "N";
            _isAdminMode = false;

            ForeignTranDtlData.wAgentCodeIn = UcAgentVM.wAgentCodeIn;
            ForeignTranDtlData.wUpdBy = UpdateUserRid ?? 0;
            ForeignTranDtlData.wAuthBy = UpdateAuthRid ?? 0;
            ForeignTranDtlData.wAddCustType = ForeignTourSelect == "1" ? "Y" : "N";
            ForeignTranDtlData.wIsTourFinish = ForeignTranDtlData.wIsTourFinish != 'Y' ? 'N' : 'Y';

            ForeignTranDtlData.wCustomerRID = UcCustomerVM.wCustomerRID;
            ForeignTranDtlData.wCustCName = UcCustomerVM.wCustCName;
            ForeignTranDtlData.wGameSiteCode = ForeignTranDtlData.wGameSite;
            prevStatusForeign = ForeignTranDtlData.wStatusForeign;
            ForeignTranDtlData.wStatusForeign = StatusForeign;

            ForeignTranDtlData.wInDateTime = wInTime;
            ForeignTranDtlData.wOutDateTime = wOutTime;

            List<GetForeignTranDtlInOutResult> _inOutLst = new List<GetForeignTranDtlInOutResult>();
            _inOutLst.AddRange(ForeignTranDtlExpInOutData.GetChange().ToArray());
            _inOutLst.AddRange(ForeignTranDtlCashInOutData.GetChange().ToArray());

            List<GetForeignTranDtlRollResult> _rollList = new List<GetForeignTranDtlRollResult>();
            _rollList.AddRange(ForeignTranDtlRollData.GetChange().ToArray());

            SetForeignV2Rp _u = await __repository.SetForeignV2(new SetForeignV2Rt() {
                bMainCompNo = LoginInfo.wCompMainNo,

                pForeignTranDtl_Lst = new List<GetForeignTranDtl_ByRowIDResult>() { ForeignTranDtlData }.ToArray(),
                pForeignTranDtlRoll_Lst = _rollList.ToArray(),
                pForeignTranAgent_Lst = ForeignTranRatioData.GetChange().ToArray(),
                pForeignTranDtlInOut_Lst = _inOutLst.ToArray()
            });
            if (_u.ErrCode == 0) {
                SendSMS(_u.wLst.ToList());

                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                Run_CloseCommand(PopupResultType.Success);

            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + _u.msg);
            }
        }

        private void SendSMS(List<SetForeignV2Result> pResult) {
            // Foreign Status 
            // 1 設定中, 2 要求開場, 
            // 3 要求修改, 4 要求取消, 5 要求加彩, 6 要求離場
            // 9 已取消, 10 已離場, 11 己結算

            string _smsType = "";

            switch (StatusForeign) {
                case "2":
                    if (StatusForeign != prevStatusForeign) {
                        if (PageActionType == ActionType.CONTINUE) {
                            _smsType = SMSTemplateType.SMS_FOREIGN_OPENCONT;
                        } else {
                            _smsType = SMSTemplateType.SMS_FOREIGN_OPEN;
                        }
                    } else {
                        return;
                    }
                    break;

                case "5":
                    _smsType = SMSTemplateType.SMS_FOREIGN_ADDCAPITAL;
                    break;

                case "6":
                    if (PageActionType == ActionType.CONTINUE) {
                        _smsType = SMSTemplateType.SMS_FOREIGN_CLOSECONT;
                    } else {
                        _smsType = SMSTemplateType.SMS_FOREIGN_CLOSE;
                    }
                    break;
            }

            if (!string.IsNullOrEmpty(_smsType)) {
                List<Share.Models.SMS.SetSMSModel> smsModelList = new List<Share.Models.SMS.SetSMSModel>();

                foreach (SetForeignV2Result _tmp in pResult) {
                    Share.Models.SMS.SetSMSModel _smsModel = new Share.Models.SMS.SetSMSModel();
                    _smsModel.wAgentCodeIn = UcAgentVM.wAgentCodeIn;
                    _smsModel.SMSType = _smsType;
                    _smsModel.MainCompNo = LoginInfo.wCompMainNo;
                    _smsModel.ActionType = 'I';
                    _smsModel.RowID = _tmp.RowID ?? 0;
                    _smsModel.pUpdBy = base.UpdateUserRid ?? 0;
                    smsModelList.Add(_smsModel);
                }
                BaseSetSMS(smsModelList);
            }
        }

        private void Call_Settle() {

            CreatePopup(typeof(View.Popup.ForeignSettleV2View), "", new ModelBase() {
                bRt = new SetForeignSettleV2Rt() {
                    bMainCompNo = LoginInfo.wCompMainNo,
                    pRefNo = ForeignTranDtlData.wForeignTourNo,
                    pRowID = ForeignTranDtlData.wForeignTranRID,
                    pIsDelete = "N",
                    pUpdBy = UpdateUserRid ?? 0,
                    pIsAdminMode = _isAdminMode
                }
            }, false);
        }

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            if (pRtnType == PopupResultType.Success) {
                switch (pFunctionCd) {

                    case ViewModelCode.FOREIGNRATIO:
                        //Ratio
                        foreach (var item in (List<GetForeignTranAgentResult>)pRtn.bData) {
                            if (!ForeignTranRatioData.Where(q => q.wAgentCodeIn == item.wAgentCodeIn).Any()) {
                                ForeignTranRatioData.Add(item);
                            }
                        }

                        List<GetForeignTranAgentResult> _tmpRemoveLst = ForeignTranRatioData.Where(q => !string.IsNullOrEmpty(q.wAgentCodeIn)).ToList();
                        foreach (var item in _tmpRemoveLst) {
                            if (!((List<GetForeignTranAgentResult>)pRtn.bData).Where(q => q.wAgentCodeIn == item.wAgentCodeIn).Any()) {
                                ForeignTranRatioData.Remove(item);
                            }
                        }

                        break;

                    case ViewModelCode.FOREIGNSETTLEV2:
                        Run_CloseCommand(PopupResultType.Success);
                        break;
                }
            }

            base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);
        }

        private async void ForeignTranDtl_SelectionChanged(GetForeignTranDtlV2Result obj) {
            if (obj != null) {
                long _pRowID = obj.RowID;

                GetForeignTranDtl_ByRowIDRp _u = await __repository.GetForeignTranDtl_ByRowID(_pRowID);

                if (_u.wRecordCount > 0) {
                    //DataList<GetForeignTranDtlV2Result> _newTranDtl = new DataList<GetForeignTranDtlV2Result>(_u.wLst.OrderBy(o => o.wSeqNo));
                    ForeignTranDtlData = _u.wLst.FirstOrDefault();
                    //GetForeignTranDtlV2Result _tmpResult = new GetForeignTranDtlV2Result();

                    //_tmpResult = Share.Utils.CastWithPropertyNames<GetForeignTranDtlV2Result>(ForeignTranDtlDataLst.Where(q => q.RowID == _pRowID).FirstOrDefault());

                    //Set ActionType to Continue if wSeqNo > 1
                    if (ForeignTranDtlData.wSeqNo > 1) {
                        PageActionType = ActionType.CONTINUE;
                    } else {
                        PageActionType = ActionType.EDIT;
                    }

                    //ForeignTranDtlData = _tmpResult;

                    UcAgentVM.wAgentCodeIn = ForeignTranDtlData.wAgentCodeIn;
                    UcCustomerVM.wAgentCodeIn = ForeignTranDtlData.wAgentCodeIn;
                    UcCustomerVM.wCustomerRID = ForeignTranDtlData.wCustomerRID;

                    LoadCustData();
                }
            }
        }


        private async void LoadForeignTourInformation() {
            if (string.IsNullOrEmpty(ForeignTranDtlData.wForeignTourNo))
                return;

            GetForeignTourByTourNoRp _u = await __repository.GetForeignTourByTourNoAsync(new GetForeignRt() { pForeignTourNo = ForeignTranDtlData.wForeignTourNo });
            if (_u.wRecordCount > 0) {
                GetForeignTourByTourNoResult _result = _u.wLst.FirstOrDefault();
                ForeignTranDtlData.wPlayType = "LIVE";
                ForeignTranDtlData.wGameSite = _result.wGameSite;
                ForeignTranDtlData.wAgentCodeIn = _result.wAgentCodeIn;
                ForeignTranDtlData.wForeignTourNo = _result.wForeignTourNo;

                UcAgentVM.wAgentCodeIn = ForeignTranDtlData.wAgentCodeIn;

                List<GetForeignTranAgentResult> _tmpRemoveLst = ForeignTranRatioData.Where(q => !string.IsNullOrEmpty(q.wAgentCodeIn)).ToList();
                foreach (GetForeignTranAgentResult item in _tmpRemoveLst) {
                    ForeignTranRatioData.Remove(item);
                }
                if (!string.IsNullOrEmpty(UcAgentVM.wAgentCodeIn)) {
                    ForeignTranRatioData.Add(new GetForeignTranAgentResult() {
                        RowID = 0,
                        wForeignTranRID = 0,
                        wAgentCodeIn = UcAgentVM.wAgentCodeIn,
                        wAgentCode = UcAgentVM.wAgentCode,
                        wParticipantType = "",
                        wParticipantName = "",
                        wRatio = 0,
                        wCommRate = 0,
                        wCName = UcAgentVM.wAgentCName,
                        wAgentCode_Display = UcAgentVM.wAgentCode_DisPlay
                    });


                    UcCustomerVM.wAgentCodeIn = UcAgentVM.wAgentCodeIn;
                } else {
                    UcCustomerVM.wAgentCodeIn = null;
                }


                if (_result.wForeignTranExist == "N") {
                    if (MessageBox.Show(Lang.msgAskConfirmAddWholeTourOpening, Lang.msgAskConfirm, MessageBoxButton.OKCancel) == MessageBoxResult.OK) {
                        ForeignTourSelect = "1";
                        StatusForeign = "2";
                        IsEnabled = ForeignStatusType.NEW_All;
                    } else {
                        ForeignTourSelect = "2";
                        StatusForeign = "1";
                        IsEnabled = ForeignStatusType.NEW_SINGLE;
                    }

                }
            }
        }

        private void Cal_Amount() {
            decimal _cashAmount = ForeignTranDtlRollData.Where(s => s.wCapitalType == "C").Sum(x => x.wCapital) *
                (ForeignTranDtlData.wDateFxRate == 0 ? 1 : ForeignTranDtlData.wDateFxRate) *
                (ForeignTranDtlData.wCustFxRate == 0 ? 1 : ForeignTranDtlData.wCustFxRate) /
                (ForeignTranDtlData.wDateFxRateDiv == 0 ? 1 : ForeignTranDtlData.wDateFxRateDiv) /
                (ForeignTranDtlData.wCustFxRateDiv == 0 ? 1 : ForeignTranDtlData.wCustFxRateDiv) ?? 0;


            decimal _capitalAmount = ForeignTranDtlRollData.Where(s => s.wCapitalType != "C").Sum(x => x.wCapital) *
                (ForeignTranDtlData.wCapitalFxRate == 0 ? 1 : ForeignTranDtlData.wCapitalFxRate) *
                (ForeignTranDtlData.wCustFxRate == 0 ? 1 : ForeignTranDtlData.wCustFxRate) /
                (ForeignTranDtlData.wCapitalFxRateDiv == 0 ? 1 : ForeignTranDtlData.wCapitalFxRateDiv) /
                (ForeignTranDtlData.wCustFxRateDiv == 0 ? 1 : ForeignTranDtlData.wCustFxRateDiv) ?? 0;

            ForeignTranDtlData.wAmount = _cashAmount + _capitalAmount;

            ForeignTranDtlData.wCapitalToCompFxRate = ForeignTranDtlData.wCapitalFxRate;
            ForeignTranDtlData.wCustToCompFxRate = ForeignTranDtlData.wCustFxRate;
            ForeignTranDtlData.wCapitalToCompFxRateDiv = ForeignTranDtlData.wCapitalFxRateDiv;
            ForeignTranDtlData.wCustToCompFxRateDiv = ForeignTranDtlData.wCustFxRateDiv;

        }

        private bool CheckCapitalType() {
            var _capitalType = from c in ForeignTranDtlRollData
                               group c by c.wCapitalType into ft
                               select new {
                                   wCapitalType = ft.First().wCapitalType,
                                   wCapCount = ft.Count()
                               };

            if (_capitalType.Where(x => x.wCapCount > 1).Count() >= 1) {
                ShowMessage(DialogType.Caution, Lang.msgDuplicateCapitalType);
                return false;
            }

            return true;
        }

        private void CheckAdminAction() {
            RaisePropertyChanged("AdminAction");
            if (AdminAction == "#" + _adminActionCode + "#") {
                _isAdminMode = true;
                AdminAction = string.Empty;
                ShowMessage(DialogType.Information, "ADMIN MODE");

                IsEnabled = ForeignStatusType.ADMINMODE;
                Set_CommandEnable(CommandLst.SaveCommand, true);


                StatusForeignSource = Share.Global.OptionLst.Foreign.ForeignStatusLst.Options;
                StatusForeign = ForeignTranDtlData.wStatusForeign;
            }
        }

        private async void Import_Rolling() {
            GetForeignSiteCommDrinkRt _foreignRt = new GetForeignSiteCommDrinkRt();
            _foreignRt.pGameSiteCode = ForeignTranDtlData.wGameSiteCode;
            _foreignRt.pCapitalAmt = ForeignTranDtlData.wCapital;
            _foreignRt.pRolling = 0;
            _foreignRt.pWinLoss = ForeignTranDtlData.wWinLoss;
            _foreignRt.pCreditDay = 1;
            _foreignRt.pType = "";
            _foreignRt.pForeignTranRefNo = ForeignTranDtlData.wRefNo;

            GetForeignSiteCommDrinkRp _u = await __repository.GetForeignSiteCommDrinkAsync(_foreignRt);
            if (_u.wRecordCount > 0) {
                ForeignTranDtlData.wWinLoss = _u.wLst.FirstOrDefault().wCustWinLoss ?? 0;
            }
        }
        #endregion




    }

    public enum ForeignV2StatusType {
        NEW_SINGLE,         // 新單
        NEW_All,            // 新單
        EDIT,               // 修改
        CANCEL,             // 取消        
        EXIT,               // 離場
        SETTLE,             // 結算

        CONTINUE_NEW,       // 續場修改
        CONTINUE_EDIT,       // 續場修改

        ADMINMODE
    }

    public sealed class IsEnabledV2Converter : System.Windows.Data.IValueConverter {

        public object Convert(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {

            #region New List - Single 新單

            string[] _New_List = new string[]{
                "wForeignTourNo"
                ,"wGunterID"
                ,"wPlayType"
                ,"wGunterLogin"
                ,"wGunterPassword"
                ,"wAgentCodeIn"
                ,"wTableName"
                ,"wCustCName"
                ,"wGameSite"
                ,"wOnTableCapitalAmt"
                ,"wOpenBalanceRemark"
                ,"wGambleTableDownAmt"
                ,"wGambleTableUpAmt"

                //本金
                ,"BtnRoll_Add"
                ,"Btn_DelCapital"
                ,"wCapitalType"
                ,"wCapital"
                ,"wRolling"
                ,"wCommRate"

                //第二貨幣
                ,"btnShowCapitalFxRate"

                //本金貨幣
                ,"wCapitalCurrCode"
                ,"wCapitalFxRate"
                ,"wCapitalFxRateDiv"
                ,"wDateFxRate"
                ,"wDateFxRateDiv"

                //客人貨幣
                ,"wCustFxRate"
                ,"wCustFxRateDiv"
                ,"wCustCurrCode"

                
                //備註
                ,"wStatusForeign"
                ,"wRemark"
                ,"wFollowStaff"
                ,"wFollowStaffTel"
                ,"wCurrentCapital"
                ,"wInDateTime"
                ,"wInTime"
                ,"wOutDateTime"
                ,"wOutTime"
                                

                //佔成
                ,"BtnRatio_Add"
                ,"wRatio"
                ,"wCreditDay"
                ,"wCreditExpireDate"
                ,"wQuickRepayDay"
                ,"wQuickRepayExpireDate"
                ,"wAirTicketRebate"
                ,"wDiscountRebateRate"
                ,"wDiscountRebateRate"
                ,"wFCashRollQuickRepayRebateRate"
                ,"wDrinkRate"
                ,"wCompCommRate"
                //,"wCompDrinkRate"
                ,"wCompDiscountRebateRate"


                //水錢
                //,"BtnInOutCash_Add"
                //,"InOutCash_Del"
                //,"InOutCash_Type"
                //,"InOutCash_wAmount"
                //,"InOutCash_wCustFxRate"
                //,"InOutCash_wCustFxRateDiv"
                //,"InOutCash_wCustToForeignSiteFxRate"
                //,"InOutCash_wCustToForeignSiteFxRateDiv"
                //,"InOutCash_wRemark"


                //消費
                //,"BtnInOutExp_Add"
                //,"InOutExp_Del"
                //,"InOutExp_Type"
                //,"InOutExp_wAmount"
                //,"InOutExp_wCustFxRate"
                //,"InOutExp_wCustFxRateDiv"
                //,"InOutExp_wRemark"
                

                //離枱
                //,"wWinLoss"
                //,"wPoint"
                //,"btnImportRolling"

                //結算
                //,"btnSettle"
            };

            #endregion

            #region New List - All customer 新單

            string[] _NewAll_List = new string[] {
                "wForeignTourNo"
                //,"wGunterID"
                ,"wPlayType"
                //,"wGunterLogin"
                //,"wGunterPassword"
                ,"wAgentCodeIn"
                ,"wTableName"
                //,"wCustCName"
                //,"wGameSite"
                //,"wCapital"
                //,"wOnTableCapitalAmt"
                ,"wOpenBalanceRemark"
                //,"wGambleTableDownAmt"
                //,"wGambleTableUpAmt"

                //本金
                //,"BtnRoll_Add"
                //,"Btn_DelCapital"
                //,"wCapitalType"
                //,"wCapital"
                //,"wRolling"
                //,"wCommRate"

                //第二貨幣
                ,"btnShowCapitalFxRate"

                //本金貨幣
                ,"wCapitalCurrCode"
                ,"wCapitalFxRate"
                ,"wCapitalFxRateDiv"
                ,"wDateFxRate"
                ,"wDateFxRateDiv"

                //客人貨幣
                ,"wCustFxRate"
                ,"wCustFxRateDiv"
                ,"wCustCurrCode"
               
                
                //備註
                //,"wStatusForeign"
                ,"wRemark"
                ,"wFollowStaff"
                ,"wFollowStaffTel"
                ,"wCurrentCapital"
                ,"wInDateTime"
                ,"wInTime"
                ,"wOutDateTime"
                ,"wOutTime"
                                

                //佔成
                ,"BtnRatio_Add"
                ,"wRatio"
                ,"wCreditDay"
                ,"wCreditExpireDate"
                ,"wQuickRepayDay"
                ,"wQuickRepayExpireDate"
                ,"wAirTicketRebate"
                ,"wDiscountRebateRate"
                ,"wDiscountRebateRate"
                ,"wFCashRollQuickRepayRebateRate"
                ,"wDrinkRate"
                ,"wCompCommRate"
                //,"wCompDrinkRate"
                ,"wCompDiscountRebateRate"


                //水錢
                //,"BtnInOutCash_Add"
                //,"InOutCash_Del"
                //,"InOutCash_Type"
                //,"InOutCash_wAmount"
                //,"InOutCash_wCustFxRate"
                //,"InOutCash_wCustFxRateDiv"
                //,"InOutCash_wCustToForeignSiteFxRate"
                //,"InOutCash_wCustToForeignSiteFxRateDiv"
                //,"InOutCash_wRemark"


                //消費
                //,"BtnInOutExp_Add"
                //,"InOutExp_Del"
                //,"InOutExp_Type"
                //,"InOutExp_wAmount"
                //,"InOutExp_wCustFxRate"
                //,"InOutExp_wCustFxRateDiv"
                //,"InOutExp_wRemark"
                

                //離枱
                //,"wWinLoss"
                //,"wPoint"
                //,"btnImportRolling"

                //結算
                //,"btnSettle"
            };

            #endregion

            #region EDIT List 修改

            string[] _Edit_List = new string[]{
                //"wForeignTourNo"
                //,"wGunterID"
                //,"wPlayType"
                //,"wGunterLogin"
                //,"wGunterPassword"
                //,"wAgentCodeIn"                
                "wTableName"
                //,"wCustCName"
                //,"wGameSite"
                ,"wOnTableCapitalAmt"
                ,"wOpenBalanceRemark"
                ,"wGambleTableDownAmt"
                ,"wGambleTableUpAmt"

                //本金
                ,"BtnRoll_Add"
                ,"Btn_DelCapital"
                ,"wCapitalType"
                ,"wCapital"
                ,"wRolling"
                ,"wCommRate"

                //第二貨幣
                ,"btnShowCapitalFxRate"

                //本金貨幣
                ,"wCapitalCurrCode"
                ,"wCapitalFxRate"
                ,"wCapitalFxRateDiv"
                ,"wDateFxRate"
                ,"wDateFxRateDiv"

                //客人貨幣
                ,"wCustFxRate"
                ,"wCustFxRateDiv"
                ,"wCustCurrCode"

                //結算貨幣
                //,"wAmount"
                
                //備註
                ,"wStatusForeign"
                ,"wRemark"
                ,"wFollowStaff"
                ,"wFollowStaffTel"
                ,"wCurrentCapital"
                ,"wInDateTime"
                ,"wInTime"
                ,"wOutDateTime"
                ,"wOutTime"
                                

                //佔成
                ,"BtnRatio_Add"
                ,"wRatio"
                ,"wCreditDay"
                ,"wCreditExpireDate"
                ,"wQuickRepayDay"
                ,"wQuickRepayExpireDate"
                ,"wAirTicketRebate"
                ,"wDiscountRebateRate"
                ,"wDiscountRebateRate"
                ,"wFCashRollQuickRepayRebateRate"
                ,"wDrinkRate"
                ,"wCompCommRate"
                //,"wCompDrinkRate"
                ,"wCompDiscountRebateRate"
                

                //水錢
                ,"BtnInOutCash_Add"
                ,"InOutCash_Del"
                ,"InOutCash_Type"
                ,"InOutCash_wAmount"
                ,"InOutCash_wCustFxRate"
                ,"InOutCash_wCustFxRateDiv"
                ,"InOutCash_wCustToForeignSiteFxRate"
                ,"InOutCash_wCustToForeignSiteFxRateDiv"
                ,"InOutCash_wRemark"


                //消費
                ,"BtnInOutExp_Add"
                ,"InOutExp_Del"
                ,"InOutExp_Type"
                ,"InOutExp_wAmount"
                ,"InOutExp_wCustFxRate"
                ,"InOutExp_wCustFxRateDiv"
                ,"InOutExp_wRemark"
                

                //離枱
                ,"wWinLoss"
                //,"wPoint"
                ,"btnImportRolling"

                //結算
                //,"btnSettle"
            };

            #endregion

            #region Cancel List 取消

            string[] _Cancel_List = new string[] { };

            #endregion

            #region Exit List 離場

            string[] _Exit_List = new string[]{
                //本金
                //"BtnRoll_Add"
                //,"Btn_DelCapital"
                //,"wCapitalType"
                //,"wCapital"
                "wRolling"
                ,"wCommRate"

                //佔成
                //"BtnRatio_Add"
                //,"wRatio"
                ,"wCreditDay"
                ,"wCreditExpireDate"
                ,"wQuickRepayDay"
                ,"wQuickRepayExpireDate"
                ,"wAirTicketRebate"
                ,"wDiscountRebateRate"
                ,"wDiscountRebateRate"
                ,"wFCashRollQuickRepayRebateRate"
                ,"wDrinkRate"
                ,"wCompCommRate"
                //,"wCompDrinkRate"
                ,"wCompDiscountRebateRate"

                //備註
                //,"wStatusForeign"
                ,"wRemark"
                ,"wFollowStaff"
                ,"wFollowStaffTel"
                //,"wCurrentCapital"
                //,"wInDateTime"
                //,"wInTime"
                //,"wOutDateTime"
                //,"wOutTime"
                

                //水錢
                ,"BtnInOutCash_Add"
                ,"InOutCash_Del"
                ,"InOutCash_Type"
                ,"InOutCash_wAmount"
                ,"InOutCash_wCustFxRate"
                ,"InOutCash_wCustFxRateDiv"
                ,"InOutCash_wCustToForeignSiteFxRate"
                ,"InOutCash_wCustToForeignSiteFxRateDiv"
                ,"InOutCash_wRemark"


                //消費
                ,"BtnInOutExp_Add"
                ,"InOutExp_Del"
                ,"InOutExp_Type"
                ,"InOutExp_wAmount"
                ,"InOutExp_wCustFxRate"
                ,"InOutExp_wCustFxRateDiv"
                ,"InOutExp_wRemark"
                

                //離枱
                //,"wWinLoss"
                //,"wPoint"
                //,"btnImportRolling"

                //結算
                ,"btnSettle"
            };

            #endregion

            #region Settle List 結算

            string[] _Settle_List = new string[] {
                //備註
                "wRemark"
                ,"wFollowStaff"
                ,"wInDateTime"
                ,"wOutDateTime"
                ,"wInTime"
                ,"wOutTime"

                //,"wPoint"
            };

            #endregion

            // Continue

            #region Continue New List 新單

            string[] _CONTINUE_New_List = new string[]{
                //"wForeignTourNo"
                //,"wGunterID"
                //,"wPlayType"
                //,"wGunterLogin"
                //,"wGunterPassword"
                //,"wAgentCodeIn"
                "wTableName"
                //,"wCustCName"
                //,"wGameSite"
                ,"wOnTableCapitalAmt"
                ,"wOpenBalanceRemark"
                ,"wGambleTableDownAmt"
                ,"wGambleTableUpAmt"

                //本金
                //,"BtnRoll_Add"
                //,"Btn_DelCapital"
                //,"wCapitalType"
                //,"wCapital"
                //,"wRolling"
                //,"wCommRate"

                //第二貨幣
                //,"btnShowCapitalFxRate"

                //本金貨幣
                //,"wCapitalCurrCode"
                //,"wCapitalFxRate"
                //,"wCapitalFxRateDiv"
                //,"wDateFxRate"
                //,"wDateFxRateDiv"

                //客人貨幣
                //,"wCustCurrCode"
                //,"wCustFxRate"
                //,"wCustFxRateDiv"

                //結算貨幣
                //,"wAmount"
                
                //備註
                ,"wStatusForeign"
                ,"wRemark"
                ,"wFollowStaff"
                ,"wFollowStaffTel"
                ,"wCurrentCapital"
                ,"wInDateTime"
                ,"wInTime"
                ,"wOutDateTime"
                ,"wOutTime"
                                

                //佔成
                //,"BtnRatio_Add"
                //,"wRatio"
                //,"wCreditDay"
                //,"wCreditExpireDate"
                //,"wQuickRepayDay"
                //,"wQuickRepayExpireDate"
                //,"wAirTicketRebate"
                //,"wDiscountRebateRate"
                //,"wDiscountRebateRate"
                //,"wFCashRollQuickRepayRebateRate"
                //,"wDrinkRate"
                //,"wCompCommRate"
                //,"wCompDrinkRate"
                //,"wCompDiscountRebateRate"

                //水錢
                ,"InOutCash_Del"
                ,"InOutCash_wAmount"
                ,"InOutCash_wCustFxRate"
                ,"InOutCash_wCustFxRateDiv"
                ,"InOutCash_wCustToForeignSiteFxRate"
                ,"InOutCash_wCustToForeignSiteFxRateDiv"
                ,"InOutCash_wRemark"
                ,"BtnInOutCash_Add"


                //消費
                ,"InOutExp_Del"
                ,"InOutExp_wAmount"
                ,"InOutExp_wCustFxRate"
                ,"InOutExp_wCustFxRateDiv"
                ,"InOutExp_wCustToForeignSiteFxRate"
                ,"InOutExp_wCustToForeignSiteFxRateDiv"
                ,"InOutExp_wRemark"
                ,"BtnInOutExp_Add"

                //離枱
                ,"wWinLoss"
                //,"wPoint"
                ,"btnImportRolling"

                //結算
                //,"btnSettle"
            };

            #endregion

            #region Continue Edit List 續場 - 修改

            string[] _CONTINUE_Edit_List = new string[]{
                //"wForeignTourNo"
                //,"wGunterID"
                //,"wPlayType"
                //,"wGunterLogin"
                //,"wGunterPassword"
                //,"wAgentCodeIn"
                "wTableName"
                //,"wCustCName"
                //,"wGameSite"
                //,"wOnTableCapitalAmt"
                ,"wOpenBalanceRemark"
                ,"wGambleTableDownAmt"
                ,"wGambleTableUpAmt"
                
                //本金
                //,"BtnRoll_Add"
                //,"Btn_DelCapital"
                //,"wCapitalType"
                //,"wCapital"
                ,"wRolling"
                //,"wCommRate"

                //第二貨幣
                //,"btnShowCapitalFxRate"

                //本金貨幣
                //,"wCapitalCurrCode"
                //,"wCapitalFxRate"
                //,"wCapitalFxRateDiv"
                //,"wDateFxRate"
                //,"wDateFxRateDiv"

                //客人貨幣
                //,"wCustCurrCode"
                //,"wCustFxRate"
                //,"wCustFxRateDiv"

                
                //備註
                ,"wStatusForeign"
                ,"wRemark"
                ,"wFollowStaff"
                ,"wFollowStaffTel"
                ,"wCurrentCapital"
                ,"wInDateTime"
                ,"wInTime"
                ,"wOutDateTime"
                ,"wOutTime"

                //佔成
                //,"wRatio"
                //,"wCommRate"
                //,"wDrinkRate"
                //,"wDiscountRebateRate"
                //,"wCreditDay"
                //,"wAirTicketRebate"
                //,"wCompCommRate"
                //,"wCompDrinkRate"
                //,"wCompDiscountRebateRate"
                //,"BtnRatio_Add"

                //水錢
                ,"BtnInOutCash_Add"
                ,"InOutCash_Del"
                ,"InOutCash_Type"
                ,"InOutCash_wAmount"
                ,"InOutCash_wCustFxRate"
                ,"InOutCash_wCustFxRateDiv"
                ,"InOutCash_wCustToForeignSiteFxRate"
                ,"InOutCash_wCustToForeignSiteFxRateDiv"
                ,"InOutCash_wRemark"

                //消費
                ,"BtnInOutExp_Add"
                ,"InOutExp_Del"
                ,"InOutExp_Type"
                ,"InOutExp_wAmount"
                ,"InOutExp_wCustFxRate"
                ,"InOutExp_wCustFxRateDiv"
                ,"InOutExp_wRemark"

                //離枱
                ,"wWinLoss"
                //,"wPoint"
                ,"btnImportRolling",

                //結算
                //"btnSettle"
            };

            #endregion

            // Sperial for "Admin mode"
            #region Admin Mode

            string[] _Admin_Mode_List = new string[]{
                "wForeignTourNo"
                ,"wGunterID"
                ,"wPlayType"
                ,"wGunterLogin"
                ,"wGunterPassword"
                //,"wAgentCodeIn"
                ,"wTableName"
                ,"wCustCName"
                //,"wGameSite"
                ,"wOnTableCapitalAmt"
                ,"wOpenBalanceRemark"
                ,"wGambleTableDownAmt"
                ,"wGambleTableUpAmt"
                
                //本金
                ,"BtnRoll_Add"
                ,"Btn_DelCapital"
                ,"wCapitalType"
                ,"wCapital"
                ,"wRolling"
                ,"wCommRate"                

                //第二貨幣
                ,"btnShowCapitalFxRate"

                //本金貨幣
                ,"wCapitalCurrCode"
                ,"wCapitalFxRate"
                ,"wCapitalFxRateDiv"
                ,"wDateFxRate"
                ,"wDateFxRateDiv"

                ////客人貨幣
                ,"wCustFxRate"
                ,"wCustFxRateDiv"
                ,"wCustCurrCode"
                                
                
                //備註
                ,"wStatusForeign"
                ,"wRemark"
                ,"wFollowStaff"
                ,"wFollowStaffTel"
                ,"wCurrentCapital"
                ,"wInDateTime"
                ,"wInTime"
                ,"wOutDateTime"
                ,"wOutTime"
                                

                //佔成
                ,"BtnRatio_Add"
                ,"wRatio"
                ,"wCreditDay"
                ,"wCreditExpireDate"
                ,"wQuickRepayDay"
                ,"wQuickRepayExpireDate"
                ,"wAirTicketRebate"
                ,"wDiscountRebateRate"
                ,"wDiscountRebateRate"
                ,"wFCashRollQuickRepayRebateRate"
                ,"wDrinkRate"
                ,"wCompCommRate"
                //,"wCompDrinkRate"
                ,"wCompDiscountRebateRate"
                
                
                //水錢
                ,"BtnInOutCash_Add"
                ,"InOutCash_Del"
                ,"InOutCash_Type"
                ,"InOutCash_wAmount"
                ,"InOutCash_wCustFxRate"
                ,"InOutCash_wCustFxRateDiv"
                ,"InOutCash_wCustToForeignSiteFxRate"
                ,"InOutCash_wCustToForeignSiteFxRateDiv"
                ,"InOutCash_wRemark"


                //消費
                ,"BtnInOutExp_Add"
                ,"InOutExp_Del"
                ,"InOutExp_Type"
                ,"InOutExp_wAmount"
                ,"InOutExp_wCustFxRate"
                ,"InOutExp_wCustFxRateDiv"
                ,"InOutExp_wRemark"

                //離枱
                ,"wWinLoss"
                //,"wPoint"
                ,"btnImportRolling",

                //結算
                "btnSettle"
            };

            #endregion

            switch ((ForeignStatusType)value) {
                case ForeignStatusType.NEW_SINGLE:
                    if (_New_List.Contains((string)parameter)) {
                        return true;
                    }
                    break;
                case ForeignStatusType.NEW_All:
                    if (_NewAll_List.Contains((string)parameter)) {
                        return true;
                    }
                    break;
                case ForeignStatusType.EDIT:
                    if (_Edit_List.Contains((string)parameter)) {
                        return true;
                    }
                    break;
                case ForeignStatusType.CANCEL:
                    if (_Cancel_List.Contains((string)parameter)) {
                        return true;
                    }
                    break;
                case ForeignStatusType.EXIT:
                    if (_Exit_List.Contains((string)parameter)) {
                        return true;
                    }
                    break;
                case ForeignStatusType.SETTLE:
                    if (_Settle_List.Contains((string)parameter)) {
                        return true;
                    }
                    break;
                case ForeignStatusType.CONTINUE_NEW:
                    if (_CONTINUE_New_List.Contains((string)parameter)) {
                        return true;
                    }
                    break;
                case ForeignStatusType.CONTINUE_EDIT:
                    if (_CONTINUE_Edit_List.Contains((string)parameter)) {
                        return true;
                    }
                    break;
                case ForeignStatusType.ADMINMODE:
                    if (_Admin_Mode_List.Contains((string)parameter)) {
                        return true;
                    }
                    break;
                default:
                    return false;
            }

            return false;

        }

        public object ConvertBack(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {
            if ((bool)value == true)
                return "Y";
            else
                return 'N';
        }
    }

}