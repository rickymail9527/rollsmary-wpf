using GalaSoft.MvvmLight.Command;
using GalaSoft.MvvmLight.Messaging;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Rolling.RollingService;
using RollsMary.Rolling.Service;
using RollsMary.Rolling.View;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;
using System.Windows.Input;

namespace RollsMary.Rolling.ViewModel {
    public class RollingViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<RollingViewModel>(TypeKey);
        }

        private RollingRepository _repository = new RollingRepository();
        private GetActionRemoteRollingResult __presetData;
        private long __telbRowID;
        private string __tranNo;
        private string __periodCodeIn;
        private string __year;
        private string __month;
        private DateTime? __date;
        private char __shift;
        private string __currCode;
        private string __chipCode;
        private string __playType;
        private string __settleCurrCode;
        private decimal __telbOrgRolling = 0;
        private string __BPlayRefNo = "";
        private decimal? __wCashAmt = null;
        private decimal? __wIOUAmt = null;
        private string __wIOURefNo = null;
        private string __Guid = "";

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.ROLLINGDTL;
            //ModuleTitle = "Rolling";
            SetDtlTitleName(Lang.txtRollingView);
            this.TitleName = Lang.txtRoll;
            base.Set_ViewModel();

            Messenger.Default.Register<PopupReturnMessage>(this, (msg) => {
                if (msg.pResultModel != null && msg.pResultModel.bData != null && RollTranDtl != null) {
                    RollTranDtl.wRefNoForeign = msg.pResultModel.bData as string;
                }
            });
        }


        public override void Preload() {

            __chipCode = LoginInfo.wCurrCode;
            __currCode = LoginInfo.wCurrCode;
            __playType = SysInfo.IsAllSelectRollModeComp() ? "LIVE" : null;
            RollComboLst = RollComboLst.Where(q => q.wShowType == "" && (q.wPlayType == "" || q.wPlayType == "LIVE")).ToList();
            if (ParamIn.bActionType == ActionType.INSERT) {
                if (ParamIn is Model.RollingModel) {

                    //Flow
                    __shift = LoginInfo.wInputShift[0];
                    __tranNo = "-1";
                    SysDateEnabled = true;

                    __currCode = ((Model.RollingModel)ParamIn).wCurrCode;
                    __chipCode = ((Model.RollingModel)ParamIn).wChipCode;
                    __playType = ((Model.RollingModel)ParamIn).wPlayType;
                    __BPlayRefNo = ((Model.RollingModel)ParamIn).wBPlayRefNo;

                    if (((Model.RollingModel)ParamIn).wCapitalType == "C") {
                        __wCashAmt = ((Model.RollingModel)ParamIn).wAmount;
                    } else {
                        __wIOUAmt = ((Model.RollingModel)ParamIn).wAmount;
                        __wIOURefNo = ((Model.RollingModel)ParamIn).wIOURefNo;
                    }

                    UcAgentCodeVM.wAgentCodeIn = ParamIn.bAgentCodeIn;
                    IsEnableRollCombo = true;
                    IsEnableSettleCurrCode = true;
                    LoadData();
                } else if (ParamIn.bData is GetRollTranDtlForUpdateResult) {
                    IsEnableSettleCurrCode = false;
                    var __obj = ParamIn.bData as GetRollTranDtlForUpdateResult;
                    //if ((__obj.wTelbSessionID ?? "") != "" && ((__obj.wTelbSessionID ?? "") != "1" && (__obj.wTelbSessionID ?? "") != "-1")) {
                    __telbRowID = -99;
                    //}
                    __tranNo = __obj.wTranNo;
                    __periodCodeIn = __obj.wPeriodCodeIn ?? LoginInfo.wPeriodCodeIn;
                    __year = __obj.wYear;
                    __month = __obj.wMonth;
                    __date = __obj.wDate;
                    __shift = __obj.wShift;
                    __currCode = __obj.wCurrCode;
                    __chipCode = __obj.wChipCode;
                    __playType = __obj.wPlayType;
                    __settleCurrCode = __obj.wSettleCurrCode;

                    UcAgentCodeVM.wAgentCode = __obj.wAgentCode;
                    UcAgentCodeVM.wCardCode = __obj.wCardCode;
                    UcAgentCodeVM.wAgentCodeIn = "";
                    UcAgentCodeVM.GetAgentInfo();
                    //UcAgentCodeVM.GetAgentCommand.Execute(null);//will LoadData();
                    UcAgentCodeVM.wIsEnabled = false;
                    IsEnableRollCombo = false;
                    CanReset = false;
                } else if (ParamIn.bData == null) {
                    //Back Date Rolling
                    __tranNo = "-1";
                    SysDateEnabled = true;
                    __shift = '3';
                    wSetType = true;
                    IsEnableRollCombo = true;
                    IsEnableSettleCurrCode = true;
                    LoadData();
                }
            }

            LoadCurrencyAndChip();


            PanelPlayTypeVisibility = SysInfo.IsAllSelectRollModeComp() ? Visibility.Visible : Visibility.Collapsed;
            string _enableSettleCurrCode = SysInfo.mSysTable.Where(x => x.wItemCode == "IS_NOT_ENABLE_RATE_TYPE_LOCATION" && x.wType == "SYS").Select(s => s.wValue).FirstOrDefault() ?? "N";
            string[] _enableSettleCurrCodeList = string.IsNullOrEmpty(_enableSettleCurrCode) ? new string[] { } : _enableSettleCurrCode.Split(',');
            VisSettleCurrCode = !_enableSettleCurrCodeList.Any(x => x == LoginInfo.wLocation.ToString()) ? Visibility.Visible : Visibility.Collapsed;
            //PanelRollChipOptVisibility = SysInfo.IsManilaComp() ? Visibility.Visible : Visibility.Collapsed;
            //ChipCodeEnabled = SysInfo.IsManilaComp() ? false : true;
            //CurrCodeEnabled = SysInfo.IsManilaComp() ? false : true;
            ChipCodeEnabled = false;
            CurrCodeEnabled = false;

            if (LoginInfo.wCompNo == 35) {
                CustTypeVisibility = Visibility.Visible;
            } else {
                CustTypeVisibility = Visibility.Collapsed;
            }

            if (ParamIn.bData is GetActionRemoteRollingResult) {
                var _rtd = ParamIn.bData as GetActionRemoteRollingResult;
                UcAgentCodeVM.wAgentCode = _rtd.wAgentCode;
                UcAgentCodeVM.GetAgentCommand.Execute(null);
                ImportData(_rtd);
            }

            base.Preload();

        }

        public override void Run_CloseCommand() {
            base.Run_CloseCommand();
        }
        public override void Run_SaveCommand() {
            SaveData();
        }
        public override bool Before_SaveCommand() {
            // Set all the data before insert
            RollTranDtl.wAgentCodeIn = UcAgentCodeVM.wAgentCodeIn;
            RollTranDtl.wCName = UcAgentCodeVM.wAgentCName;

            RollTranDtl.wRefNoOperate = (RollTranDtl.wRefNoOperate ?? "").Replace(" ", "").ToUpper();
            RollTranDtl.wRefNoForeign = (RollTranDtl.wRefNoForeign ?? "").Replace(" ", "").ToUpper();
            RollTranDtl.wRefNoBPlay = (RollTranDtl.wRefNoBPlay ?? "").Replace(" ", "").ToUpper();
            RollTranDtl.wIsMthInterestRoll = RollTranDtl.wCashAmt > 0 ? RollTranDtl.wIsMthInterestRoll : 'N';
            RollTranDtl.wIsLocalCapital = RollTranDtl.wCashAmt > 0 ? RollTranDtl.wIsLocalCapital : 'N';
            RollTranDtl.wCustType = RollTranDtl.wCashAmt > 0 ? RollTranDtl.wCustType : 'N';
            RollTranDtl.wRolling = RollTranDtl.wSetType == "KEY" ? RollTranDtl.wCapitalAmt ?? 0 + RollTranDtl.wCashAmt ?? 0 + RollTranDtl.wIOUAmt ?? 0 + RollTranDtl.wCIOUAmt ?? 0 + RollTranDtl.wMIOAmt ?? 0 : RollTranDtl.wRolling;
            RollTranDtl.wSetType = wSetType ? "KEY" : "NORM";
            RollTranDtl.wRollSource = wRollSource ?? "";
            RollTranDtl.wSettleCurrCode = VisSettleCurrCode == Visibility.Visible ? RollTranDtl.wSettleCurrCode : RollTranDtl.wCurrCode;

            //RollTranDtl.wCurrCode = ((UcAgentCodeVM.wCardCode??"").ToUpper().Contains("R")) ? "CNY" :
            //                           (LoginInfo.wIsOverseaLocation == "Y") ? RollTranDtl.wCurrCode : LoginInfo.wCurrCode;
            if (!string.IsNullOrEmpty(__tranNo)) {
                RollTranDtl.wTranNo = __tranNo;
                RollTranDtl.wPeriodCodeIn = __periodCodeIn ?? LoginInfo.wPeriodCodeIn;
                RollTranDtl.wYear = __year;
                RollTranDtl.wMonth = __month;
                //RollTranDtl.wDate = dpSystemDate.SelectedDate;
                RollTranDtl.wShift = __shift;
                if (RollTranDtl.wRemark != null && !RollTranDtl.wRemark.Contains(Lang.txtAdjust)) {
                    RollTranDtl.wRemark = RollTranDtl.wRemark + "[" + Lang.txtAdjust + "]";
                }
            }

            if (SelectedIOUTranForRollingRef != null) {
                RollTranDtl.wAgentStaffName = SelectedIOUTranForRollingRef.wBorrower;
            }

            if ((RollTranDtl.wCapitalAmt != 0 || RollTranDtl.wIOUAmt != 0 || RollTranDtl.wCIOUAmt != 0 || RollTranDtl.wMIOAmt != 0 || (RollTranDtl.wCashAmt != 0 && RollTranDtl.wIsMthInterestRoll == 'Y'))
                    && SelectedIOUTranForRollingRef == null) {
                //ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _rtn);
                if (MessageBox.Show(Lang.global_msgMissingIOURefNo, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel) == MessageBoxResult.Cancel) {
                    return false;
                }
            }
            if (UcAgentCodeVM.AgentData == null) {
                ShowMessage(DialogType.Error, Lang.global_msgInfoAgentNotFound);
                return false;
            } else if ((RollTranDtl.wSetType == "NORM" && RollTranDtl.wRolling == 0) || (RollTranDtl.wSetType == "KEY" && ((RollTranDtl.wCapitalAmt ?? 0) == 0 && (RollTranDtl.wCashAmt ?? 0) == 0 && (RollTranDtl.wCIOUAmt ?? 0) == 0 && (RollTranDtl.wIOUAmt ?? 0) == 0 && (RollTranDtl.wMIOAmt ?? 0) == 0))) {
                ShowMessage(DialogType.Error, Lang.global_msgErrCannotBeZero);
                return false;
            } else if (RollTranDtl.wDate == null) {
                ShowMessage(DialogType.Error, Lang.global_msgInfoInputMissing);
                return false;
            } else if (RollTranDtl.wCurrCode == null || RollTranDtl.wChipCode == null) {
                ShowMessage(DialogType.Error, Lang.global_msgInfoInputMissing + " (" + Lang.global_txtCurrCode + ", " + Lang.wChipCode + ")");
                return false;
            } else if (PanelPlayTypeVisibility == Visibility.Visible && RollTranDtl.wPlayType == null) {
                ShowMessage(DialogType.Error, Lang.global_msgInfoInputMissing + " (" + Lang.txtBettingMethod + ")");
                return false;
            }
              // BackDay Insert
              else if (__tranNo == "-1" && RollTranDtl.wDate >= LoginInfo.wInputDate) {
                ShowMessage(DialogType.Error, Lang.global_msgErrBackDayRollingShouldNotBeToday);
                return false;
            } else if (RollTranDtl.wSetType == "KEY" && __telbRowID == -99) {
                ShowMessage(DialogType.Error, Lang.txtTelbRecordCannotAddCapital);
                return false;
            } else if (__telbRowID != -99 && __telbRowID != -1 && __telbOrgRolling != 0 && ((((RollTranDtl.wCapitalAmt ?? 0) + (RollTranDtl.wCashAmt ?? 0) + (RollTranDtl.wCIOUAmt ?? 0) + (RollTranDtl.wIOUAmt ?? 0) + (RollTranDtl.wMIOAmt ?? 0)) > 0 && __telbOrgRolling < 0) || (((RollTranDtl.wCapitalAmt ?? 0) + (RollTranDtl.wCashAmt ?? 0) + (RollTranDtl.wCIOUAmt ?? 0) + (RollTranDtl.wIOUAmt ?? 0) + (RollTranDtl.wMIOAmt ?? 0)) < 0 && __telbOrgRolling > 0))) {
                ShowMessage(DialogType.Error, Lang.global_msgTelbPositiveNegativeNotCorrect);
                return false;
            }

            return base.Before_SaveCommand();
        }

        //public override void Run_ListViewExportCommand(object pListView) {
        //    base.Base_ListViewExport<GetAgentInfoForRollingResult>(pListView);
        //}

        private UcAgentViewModel __UcAgentCodeVM;
        public UcAgentViewModel UcAgentCodeVM {
            get {
                //Load when using control
                if (__UcAgentCodeVM == null) {
                    __UcAgentCodeVM = new UcAgentViewModel(this.FunctionCd);
                    __UcAgentCodeVM.IsShowAgentRemark = false;
                    __UcAgentCodeVM.isUseCardCode = true;
                    __UcAgentCodeVM.PropertyChanged += __UcAgentCodeVM_PropertyChanged;
                }
                return __UcAgentCodeVM;
            }
        }

        private UcAgentRollingInfoViewModel _UcAgentRollingInfoVM;

        public UcAgentRollingInfoViewModel UcAgentRollingInfoVM {
            get {
                if (_UcAgentRollingInfoVM == null) {
                    _UcAgentRollingInfoVM = new UcAgentRollingInfoViewModel();
                }
                _UcAgentRollingInfoVM.PropertyChanged += _UcAgentRollingInfoVM_PropertyChanged;
                return _UcAgentRollingInfoVM;
            }
        }

        void _UcAgentRollingInfoVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wRollTranRolling":
                    if (RollTranDtl != null) {
                        string _setType;
                        if (_UcAgentRollingInfoVM.wRollTranRolling == 0 || (__tranNo ?? "") == "-1") {
                            _setType = "KEY";
                            wSetType = true;

                            if (_UcAgentRollingInfoVM.wRollTranRolling == 0) {
                                RefNoEnabled = true;
                            } else {
                                RefNoEnabled = false;
                            }
                        } else {
                            _setType = "NORM";
                            RefNoEnabled = true;
                            wSetType = false;
                        }

                        ChangeSetType(_setType);
                        LoadCounterRollingRollTran();
                    }
                    break;
            }
        }

        private ObservableCollection<GetAgentInfoForRollingResult> __AgentInfoForRolling;
        public ObservableCollection<GetAgentInfoForRollingResult> AgentInfoForRolling {
            get { return __AgentInfoForRolling; }
            set { Set(() => AgentInfoForRolling, ref __AgentInfoForRolling, value); }
        }

        private GetRollTranDtl_ByRowIDResult __RollTranDtl;
        public GetRollTranDtl_ByRowIDResult RollTranDtl {
            get { return __RollTranDtl; }
            set { Set(() => RollTranDtl, ref __RollTranDtl, value); }
        }

        private ObservableCollection<GetIOUTranForRollingRefResult> __IOUTranForRollingRefList;
        public ObservableCollection<GetIOUTranForRollingRefResult> IOUTranForRollingRefList {
            get { return __IOUTranForRollingRefList; }
            set { Set(() => IOUTranForRollingRefList, ref __IOUTranForRollingRefList, value); }
        }

        private GetIOUTranForRollingRefResult __SelectedIOUTranForRollingRef;
        public GetIOUTranForRollingRefResult SelectedIOUTranForRollingRef {
            get { return __SelectedIOUTranForRollingRef; }
            set {
                Set(() => SelectedIOUTranForRollingRef, ref __SelectedIOUTranForRollingRef, value);
                if (SelectedIOUTranForRollingRef != null) {
                    if ((IsEnableSettleCurrCode && !SettleCurrCodeList.Any(x => x.wCurrCode == SelectedIOUTranForRollingRef.wSourceCurrCode) && VisSettleCurrCode == Visibility.Visible) ||
                        (!IsEnableSettleCurrCode && RollTranDtl.wSettleCurrCode != SelectedIOUTranForRollingRef.wSourceCurrCode) && VisSettleCurrCode == Visibility.Visible) {
                        SelectedIOUTranForRollingRef.wIsSelected = false;
                        SelectedIOUTranForRollingRef = null;
                        ShowMessage(DialogType.Caution, Lang.txtSettleCurrCodeNotMatch);
                    } else {
                        wRollSource = SelectedIOUTranForRollingRef.wRollSource;
                        if (VisSettleCurrCode == Visibility.Visible && IsEnableSettleCurrCode) {
                            RollTranDtl.wSettleCurrCode = SelectedIOUTranForRollingRef.wSourceCurrCode;
                        }
                    }
                } else {
                    wRollSource = "";
                    if (VisSettleCurrCode == Visibility.Visible && IsEnableSettleCurrCode) {
                        RollTranDtl.wSettleCurrCode = "";
                    }
                }
            }
        }

        private List<CurrencyModel> __CurrencyLst;
        public List<CurrencyModel> CurrencyLst {
            get {
                return __CurrencyLst;
            }
            set { Set(() => CurrencyLst, ref __CurrencyLst, value); }
        }

        private List<ChipModel> __ChipLst;
        public List<ChipModel> ChipLst {
            get {
                return __ChipLst;
            }
            set { Set(() => ChipLst, ref __ChipLst, value); }
        }

        private List<RollComboModel> _RollComboLst = SysInfo.RollCombo.Where(q => q.wCompNo == LoginInfo.wCompNo).ToList();
        public List<RollComboModel> RollComboLst {
            get {
                return _RollComboLst;
            }
            set {
                Set(() => RollComboLst, ref _RollComboLst, value);
            }
        }

        private List<CurrencyModel> _SettleCurrCodeList;
        public List<CurrencyModel> SettleCurrCodeList {
            get {
                return _SettleCurrCodeList;
            }

            set {
                Set(() => SettleCurrCodeList, ref _SettleCurrCodeList, value);
            }
        }

        private ObservableCollection<RollSourceModel> _IOUSourceOptList = new ObservableCollection<RollSourceModel>(RollSource.Options_RollSource_All);
        public ObservableCollection<RollSourceModel> IOUSourceOptList {
            get { return _IOUSourceOptList; }
            set { Set(() => IOUSourceOptList, ref _IOUSourceOptList, value); }
        }

        private string _wRollSource = "";
        public string wRollSource {
            get { return _wRollSource; }
            set {
                Set(() => wRollSource, ref _wRollSource, value);

                RollTranDtl.wCapitalAmt = null;
                RollTranDtl.wCashAmt = null;
                RollTranDtl.wIOUAmt = null;
                RollTranDtl.wCIOUAmt = null;
                RollTranDtl.wMIOAmt = null;

                switch (value) {
                    case "CAPITAL":
                    case "CAPITAL_M":
                    case "CREDIT":
                    case "HOLD_COMM":
                    case "TIMELY":
                        RollTranDtl.wCapitalAmt = SelectedIOUTranForRollingRef.wAmount;
                        break;
                    case "HOLD_STORE":
                    case "MTHINT":
                    case "MTHINT_M":
                        RollTranDtl.wCashAmt = SelectedIOUTranForRollingRef.wAmount;
                        break;
                    case "IOU":
                        RollTranDtl.wIOUAmt = SelectedIOUTranForRollingRef.wAmount;
                        break;
                    case "CIO":
                        RollTranDtl.wCIOUAmt = SelectedIOUTranForRollingRef.wAmount;
                        break;
                    default:
                        break;
                }

            }
        }

        //spKey
        private Visibility __PanelKeyVisibility = Visibility.Collapsed;
        public Visibility PanelKeyVisibility { get { return __PanelKeyVisibility; } set { Set(() => PanelKeyVisibility, ref __PanelKeyVisibility, value); } }
        //spNorm
        private Visibility __PanelNormVisibility = Visibility.Visible;
        public Visibility PanelNormVisibility { get { return __PanelNormVisibility; } set { Set(() => PanelNormVisibility, ref __PanelNormVisibility, value); } }
        //dpSystemDate
        private bool __SysDateEnabled = false;
        public bool SysDateEnabled { get { return __SysDateEnabled; } set { Set(() => SysDateEnabled, ref __SysDateEnabled, value); } }
        //spAgentStaffName
        //private Visibility __AgentStaffNameVisibility = Visibility.Visible;
        //public Visibility AgentStaffNameVisibility { get { return __AgentStaffNameVisibility; } set { Set(() => AgentStaffNameVisibility, ref __AgentStaffNameVisibility, value); } }
        //btnSetType
        //private bool __SetTypeEnabled = true;
        //public bool SetTypeEnabled { get { return __SetTypeEnabled; } set { Set(() => SetTypeEnabled, ref __SetTypeEnabled, value); } }
        //tbOperateRefNo,tbForeignRefNo,tbBPlayRefNo,btnLookupForeign
        private bool __RefNoEnabled = true;
        public bool RefNoEnabled { get { return __RefNoEnabled; } set { Set(() => RefNoEnabled, ref __RefNoEnabled, value); } }
        //cbCurrCode
        protected bool __CurrCodeEnabled;
        public bool CurrCodeEnabled { get { return __CurrCodeEnabled; } set { Set(() => CurrCodeEnabled, ref __CurrCodeEnabled, value); } }
        //cbCurrCode
        protected bool __ChipCodeEnabled;
        public bool ChipCodeEnabled { get { return __ChipCodeEnabled; } set { Set(() => ChipCodeEnabled, ref __ChipCodeEnabled, value); } }
        private bool _IsEnableRollCombo = true;

        public bool IsEnableRollCombo {
            get { return _IsEnableRollCombo; }
            set {
                Set(() => IsEnableRollCombo, ref _IsEnableRollCombo, value);
            }
        }

        public bool _IsEnableSettleCurrCode = true;
        public bool IsEnableSettleCurrCode {
            get { return _IsEnableSettleCurrCode; }
            set {
                Set(() => IsEnableSettleCurrCode, ref _IsEnableSettleCurrCode, value);
            }
        }
        //spPlayType
        private Visibility __PanelPlayTypeVisibility = Visibility.Visible;
        public Visibility PanelPlayTypeVisibility { get { return __PanelPlayTypeVisibility; } set { Set(() => PanelPlayTypeVisibility, ref __PanelPlayTypeVisibility, value); } }
        //spRollChipOpt
        //private Visibility __PanelRollChipOptVisibility = Visibility.Visible;
        //public Visibility PanelRollChipOptVisibility { get { return __PanelRollChipOptVisibility; } set { Set(() => PanelRollChipOptVisibility, ref __PanelRollChipOptVisibility, value); } }
        //chkCustType
        private Visibility __CustTypeVisibility = Visibility.Visible;
        public Visibility CustTypeVisibility { get { return __CustTypeVisibility; } set { Set(() => CustTypeVisibility, ref __CustTypeVisibility, value); } }

        private Visibility _VisSettleCurrCode = Visibility.Collapsed;
        public Visibility VisSettleCurrCode {
            get { return _VisSettleCurrCode; }
            set { Set(() => VisSettleCurrCode, ref _VisSettleCurrCode, value); }
        }

        protected bool __CanReset = true;
        public bool CanReset { get { return __CanReset; } set { Set(() => CanReset, ref __CanReset, value); } }

        private string _wRollCombo;
        public string wRollCombo {
            get {
                return _wRollCombo;
            }
            set {
                Set(() => wRollCombo, ref _wRollCombo, value);
            }
        }

        private bool __wSetType = false;
        public bool wSetType {
            get {
                return __wSetType;
            }
            set {
                if (value != __wSetType) {
                    Set(() => wSetType, ref __wSetType, value);
                    ChangeSetType(value ? "KEY" : "NORM");
                }
            }
        }

        private string __HideColumns = "30";

        public string HideColumns { get { return __HideColumns; } set { Set(() => HideColumns, ref __HideColumns, value); } }

        #region ICommand
        private ICommand __ChangeSetTypeCommand;
        public ICommand ChangeSetTypeCommand {
            get {
                if (__ChangeSetTypeCommand == null) {
                    __ChangeSetTypeCommand = new RelayCommand<string>((param) => ChangeSetType(param));
                }
                return __ChangeSetTypeCommand;
            }
        }

        private ICommand __IOURefNoSelectionChangedCommand;
        public ICommand IOURefNoSelectionChangedCommand {
            get {
                if (__IOURefNoSelectionChangedCommand == null) {
                    __IOURefNoSelectionChangedCommand = new RelayCommand<GetIOUTranForRollingRefResult>((param) => IOURefNoSelectionChanged(param));
                }
                return __IOURefNoSelectionChangedCommand;
            }
        }

        private RelayCommand<string> __CashAmtLostFocusCommand;
        public RelayCommand<string> CashAmtLostFocusCommand {
            get {
                if (__CashAmtLostFocusCommand == null) {
                    __CashAmtLostFocusCommand = new RelayCommand<string>((param) => CashAmtLostFocus(param));
                }
                return __CashAmtLostFocusCommand;
            }
        }

        private ICommand __ResetFormCommand;
        public ICommand ResetFormCommand {
            get {
                if (__ResetFormCommand == null) {
                    __ResetFormCommand = new RelayCommand(() => ResetForm());
                }
                return __ResetFormCommand;
            }
        }
        private ICommand __ClearIOURefNoCommand;
        public ICommand ClearIOURefNoCommand {
            get {
                if (__ClearIOURefNoCommand == null) {
                    __ClearIOURefNoCommand = new RelayCommand(() => ClearIOURefNo());
                }
                return __ClearIOURefNoCommand;
            }
        }

        private ICommand __PopupForeignItemCommand;
        public ICommand PopupForeignItemCommand {
            get {
                if (__PopupForeignItemCommand == null) {
                    __PopupForeignItemCommand = new RelayCommand(() => PopupForeignItem());
                }
                return __PopupForeignItemCommand;
            }
        }

        //RollChipOpt_SelectionChangedCommand
        private ICommand __RollChipOpt_SelectionChangedCommand;
        public ICommand RollChipOpt_SelectionChangedCommand {
            get {
                if (__RollChipOpt_SelectionChangedCommand == null) {
                    __RollChipOpt_SelectionChangedCommand = new RelayCommand<string>((param) => RollChipOpt_SelectionChanged(param));
                }
                return __RollChipOpt_SelectionChangedCommand;
            }
        }

        private ICommand __PlayTypeOpt_SelectionChangedCommand;
        public ICommand PlayTypeOpt_SelectionChangedCommand {
            get {
                if (__PlayTypeOpt_SelectionChangedCommand == null) {
                    __PlayTypeOpt_SelectionChangedCommand = new RelayCommand<string>((param) => PlayTypeOpt_SelectionChanged(param));
                }
                return __PlayTypeOpt_SelectionChangedCommand;
            }
        }
        #endregion

        #region Function
        private void RollChipOpt_SelectionChanged(string value) {
            if (RollTranDtl != null && value != null) {
                var values = value.Split('|');
                RollTranDtl.wChipCode = values[0];
                RollTranDtl.wCurrCode = values[1];

                string[] wSettleCurrCodeList = SysInfo.RollCombo.Where(r => r.wRollCombo == wRollCombo).FirstOrDefault().wSettleCurrCode.Split(',');
                SettleCurrCodeList = SysInfo.CurrencyList.Where(x => wSettleCurrCodeList.Contains(x.wCurrCode)).ToList();
                if (IsEnableSettleCurrCode) {
                    RollTranDtl.wSettleCurrCode = RollTranDtl.wCurrCode;
                }

                RaisePropertyChanged("SettleCurrCodeList");
                if (UcAgentCodeVM.AgentData != null) {
                    IOUTranForRollingRefData(LoginInfo.wCompNo, UcAgentCodeVM.wAgentCodeIn, string.IsNullOrEmpty(UcAgentCodeVM.wCardCode) ? string.Empty : UcAgentCodeVM.wCardCode, RollTranDtl.wCurrCode);
                }
            }
        }

        private void PlayTypeOpt_SelectionChanged(string value) {
            if (RollTranDtl != null && value != null) {
                RollComboLst = SysInfo.RollCombo.Where(q => q.wCompNo == LoginInfo.wCompNo && q.wPlayType == value && q.wShowType == (string.IsNullOrEmpty(RollTranDtl.wRefNoBPlay) ? "" : "B")).ToList();
                wRollCombo = RollComboLst.FirstOrDefault().wRollCombo;
            }
        }

        private void PopupForeignItem() {
            if (UcAgentCodeVM.AgentData != null) {

                CreatePopup(typeof(ForeignItemView), "FOREIGNITEMVIEW", new ModelBase() { bData = UcAgentCodeVM.wAgentCodeIn }, true);

            }
        }
        private void __UcAgentCodeVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "AgentData" && UcAgentCodeVM.AgentData != null) {
                __Guid = GenGuid("RLV");

                if (RollTranDtl != null) {
                    Clear();
                }
                if (UcAgentCodeVM.AgentData.wType != "AGENT") {
                    ShowMessage(DialogType.Information, Lang.txtInfoOnlyAgent);
                    UcAgentCodeVM.Reset();
                } else {
                    _UcAgentRollingInfoVM.wCardCode = __UcAgentCodeVM.wCardCode;
                    _UcAgentRollingInfoVM.wAgentCodeIn = __UcAgentCodeVM.wAgentCodeIn;
                    LoadData();

                    IOUTranForRollingRefData(LoginInfo.wCompNo, UcAgentCodeVM.AgentData.wAgentCodeIn, string.IsNullOrEmpty(__UcAgentCodeVM.wCardCode) ? string.Empty : UcAgentCodeVM.wCardCode, RollTranDtl.wCurrCode);
                    //if (ucAgent.CardCode.ToUpper().Contains("R")) {
                    //    cbCurrCode.SelectedValue = "CNY";
                    //}
                }
            }
        }
        private void ClearIOURefNo() {
            if (SelectedIOUTranForRollingRef != null) {
                SelectedIOUTranForRollingRef.wIsSelected = false;
                SelectedIOUTranForRollingRef = null;
                RollTranDtl.wIsMthInterestRoll = 'N';
            }
        }
        private void ResetForm() {
            UcAgentCodeVM.Reset();
            Clear();
        }
        private void Clear() {
            if (__presetData != null)
                return;
            if (AgentInfoForRolling != null && AgentInfoForRolling.Count > 0) {
                AgentInfoForRolling.Clear();
            }
            if (IOUTranForRollingRefList != null && IOUTranForRollingRefList.Count > 0) {
                IOUTranForRollingRefList.Clear();
            }

            if (RollTranDtl != null) {
                wSetType = RollTranDtl.wTranNo == "0";
            }

            RollTranDtl.wCashAmt = RollTranDtl.wCapitalAmt = RollTranDtl.wIOUAmt = RollTranDtl.wCIOUAmt = 0;
            RollTranDtl.wIsMthInterestRoll = RollTranDtl.wIsLocalCapital = RollTranDtl.wCustType = 'N';
            RollTranDtl.wAgentStaffName = "";
            RollTranDtl.wRemark = "";
            RollTranDtl.wRefNoOperate = "";
            RollTranDtl.wRefNoForeign = "";
            RollTranDtl.wRefNoBPlay = "";
            RollTranDtl.wCurrCode = LoginInfo.wCurrCode;
        }
        private void CashAmtLostFocus(string cash) {
            double amount = 0;
            if (!String.IsNullOrWhiteSpace(cash)) {
                amount = Convert.ToDouble(cash);
            }

            if (amount != 0 && SelectedIOUTranForRollingRef != null) {
                RollTranDtl.wIsMthInterestRoll = 'Y';
            } else if (amount == 0 && RollTranDtl.wIsMthInterestRoll == 'Y') {
                RollTranDtl.wIsMthInterestRoll = 'N';
            }
        }
        private void IOURefNoSelectionChanged(GetIOUTranForRollingRefResult obj) {
            if (obj != null) {
                if (!SettleCurrCodeList.Any(x => x.wCurrCode == obj.wSourceCurrCode) && VisSettleCurrCode == Visibility.Visible) {
                    ClearIOURefNo();
                    ShowMessage(DialogType.Caution, Lang.txtSettleCurrCodeNotMatch);
                    RaisePropertyChanged("IOURecordSelected");
                } else {
                    RollTranDtl.wAgentStaffName = obj.wBorrower;
                    string _iouTypeRemark = string.Empty;
                    if (obj.wTranType == "SO")
                        _iouTypeRemark = "M";
                    else if (obj.wTranType == "IO")
                        _iouTypeRemark = "U";
                    else if (obj.wTranType == "CIO")
                        _iouTypeRemark = Lang.global_txtRollTypeCodeCIOU;
                    RollTranDtl.wRemark = _iouTypeRemark + "#" + obj.wRefNo;
                    if (RollTranDtl.wCashAmt != 0) {
                        RollTranDtl.wIsMthInterestRoll = 'Y';
                    }
                }
            }
        }

        private async void IOUTranForRollingRefData(int pCompNo, string pAgentCodeIn, string pCardCode, string pCurrCode) {

            GetIOUTranForRollingRefRt _rt = new GetIOUTranForRollingRefRt();
            _rt.pCompNo = pCompNo;
            _rt.pAgentCodeIn = pAgentCodeIn;
            _rt.pCardCode = pCardCode;
            _rt.pCurrCode = pCurrCode;
            var _rp = await _repository.GetIOUTranForRollingRef(_rt);
            if (_rp.msg == "OK" && _rp.wRecordCount > 0) {
                IOUTranForRollingRefList = new ObservableCollection<GetIOUTranForRollingRefResult>(_rp.wLst);
            } else {
                IOUTranForRollingRefList = null;
            }

        }

        private void ChangeSetType(string param) {
            if (param == "KEY") {
                if (UcAgentCodeVM.AgentData != null) {
                    IOUTranForRollingRefData(LoginInfo.wCompNo, UcAgentCodeVM.wAgentCodeIn, string.IsNullOrEmpty(UcAgentCodeVM.wCardCode) ? string.Empty : UcAgentCodeVM.wCardCode, RollTranDtl.wCurrCode);
                }
                PanelKeyVisibility = Visibility.Visible;
                PanelNormVisibility = Visibility.Collapsed;

                if (RollTranDtl != null) {
                    RollTranDtl.wRolling = 0;
                }
            } else {
                PanelNormVisibility = Visibility.Visible;
                PanelKeyVisibility = Visibility.Collapsed;

                if (RollTranDtl != null) {
                    RollTranDtl.wCashAmt = RollTranDtl.wCapitalAmt = RollTranDtl.wIOUAmt = RollTranDtl.wCIOUAmt = 0;
                    RollTranDtl.wIsMthInterestRoll = RollTranDtl.wIsLocalCapital = 'N';
                }
            }

            if (RollTranDtl != null) {
                RollTranDtl.wSetType = param;
            }
        }
        private async void LoadData() {
            HideColumns = LoginInfo.wLineGrp == "" ? "1,2" : "3,4";

            RollTranDtl = new GetRollTranDtl_ByRowIDResult() {
                wAgentCodeIn = UcAgentCodeVM.wAgentCodeIn,
                wCName = UcAgentCodeVM.wAgentCName,
                wCageCodeIn = LoginInfo.wCageCodeIn,
                wCageCName = LoginInfo.wCompCName,
                wCompNo = LoginInfo.wCompNo,
                wCardCode = UcAgentCodeVM.wCardCode,
                //wCashType = (chkIsCash.IsChecked ?? false) ? "Y" : "N",
                wCashType = RollTranDtl == null ? "N" : (RollTranDtl.wCashType ?? "N"),
                wDate = RollTranDtl == null ? LoginInfo.wInputDate : RollTranDtl.wDate,
                wShift = __shift,
                wPeriodCodeIn = LoginInfo.wPeriodCodeIn,
                wCounter = LoginInfo.wCounter,
                wCurrCode = __currCode,
                wChipCode = __chipCode,
                wPlayType = __playType,
                wCustType = 'N',
                wRolling = 0,
                wCashAmt = __wCashAmt,
                wIOUAmt = __wIOUAmt,
                ////wTelbSessionID = _telbSessionID,
                wSetType = wSetType ? "KEY" : "NORM",
                wIOURefNo = __wIOURefNo,
                wIsMthInterestRoll = 'N',
                wIsLocalCapital = 'N',
                wRemark = "",
                wTranNo = "0",
                wPrtPage = 0,
                wPrtRow = 0,
                wSeqNo = 1,
                wDailyBal = 0,
                wMthBal = 0,
                wRollDateTime = DateTime.UtcNow.AddHours(8),
                wRefNoOperate = "",
                wRefNoForeign = "",
                wRefNoBPlay = __BPlayRefNo,
                wSettleInstantTranNo = "",
                wUpdBy = LoginInfo.wUserRid,
                wUpdDt = DateTime.UtcNow.AddHours(8),
                wAuthBy = 0,
                wSettleCurrCode = __settleCurrCode
            };

            ImportData(__presetData);
            PlayTypeOpt_SelectionChanged(RollTranDtl.wPlayType);
            wRollCombo = RollTranDtl.wChipCode + "|" + RollTranDtl.wCurrCode;
            RollChipOpt_SelectionChanged(wRollCombo);
        }

        private async void SaveData() {
            RollTranDtl.wAuthBy = base.UpdateAuthRid ?? 0;
            RollTranDtl.wUpdBy = base.UpdateUserRid ?? 0;
            RollTranDtl.wGuid = __Guid;

            IsBusy = true;
            try {
                //2018-09-04 OP#20576,會計開戶條件，開戶條件不達標，不可以轉碼
                if (SysInfo.GetLoginInfoSysParam("IS_ENABLE_SPECIALCREATEACCT", "") == "Y") {
                    GetAgentIsCreateQualifiedRp _rp = await _repository.GetAgentIsCreateQualifiedAsync(new GetAgentIsCreateQualifiedRt {
                        pAgentCodeIn = RollTranDtl.wAgentCodeIn,
                        pCheckType = "ROLLING",
                        pCashChipXML = null

                    });

                    if (_rp.msg == "OK") {
                        if (_rp.wResult != null && _rp.wResult.wIsQualified == "N" && _rp.wResult.wIsShowRemindMessage == "Y") {
                            ShowMessage(DialogType.Error, Lang.global_msgAgentCreateUnqualifiedCannotRolling);
                            return;
                        }
                    } else {
                        ShowMessage(DialogType.Error, _rp.msg);
                        return;
                    }
                }

                string _rtn = await _repository.SetRollingTranDtl(new List<GetRollTranDtl_ByRowIDResult>() { RollTranDtl }, ParamIn.bActionType == ActionType.INSERT ? 'I' : 'U');
                if (_rtn == "OK") {
                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);

                    //sendMessage
                    if (LoginInfo.wIsCounter) {
                        Func.SendMoniterMessage(new DualMonDataModel {
                            wAgentCode = RollTranDtl.wAgentCode + RollTranDtl.wCardCode,
                            wAgentCName = RollTranDtl.wCName,
                            wType = "ROLLING",
                            wCurDateTime = RollTranDtl.wRollDateTime,
                            wAmount = RollTranDtl.wRolling,
                            wTotalAmount = RollTranDtl.wRollTranRolling
                        });

                        PostIPad3Bo(IPAD3BOType.Post_Rolling, new Ipad3Bo_PostAgentRollingActionModel() {
                            pdevice = LoginInfo.wDevice,
                            ptoken = "",
                            wAccountType = UcAgentCodeVM.wAccountType,
                            wAgentCodeIn = RollTranDtl.wAgentCodeIn,
                            wAgentCode = RollTranDtl.wAgentCode + RollTranDtl.wCardCode,
                            wCName = RollTranDtl.wCName,
                            wLanguage = UcAgentCodeVM.AgentData.wLang1,
                            pAgentType_AP = "A",
                            wCurrCode = RollTranDtl.wCurrCode,
                            wRolling = RollTranDtl.wRolling,
                            wTtlRolling = RollTranDtl.wRollTranRolling ?? 0

                        });
                    }

                    base.Run_CloseCommand();

                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _rtn);
                    ResetForm();
                }
            } finally {
                IsBusy = false;
            }
        }

        private void LoadCurrencyAndChip() {
            string _currCodeAvailable = LoginInfo.wCurrCodeAvailable;
            string _chipCodeAvailable = LoginInfo.wChipCodeAvailable;
            if (LoginInfo.wCompLocationGrp == "mac01") {
                _currCodeAvailable += ",HKD";
                _currCodeAvailable += ",CNY";
            } else {
                _currCodeAvailable += ",CNY";       // oversea, if R card, then 'RMB'
                if (LoginInfo.wIsMultCurrCode != "Y") {
                    CurrCodeEnabled = false;
                }
            }
            string[] _includeCurrCode = _currCodeAvailable.Split(",".ToCharArray(), StringSplitOptions.RemoveEmptyEntries);
            string[] _includeChipCode = _chipCodeAvailable.Split(",".ToCharArray(), StringSplitOptions.RemoveEmptyEntries);
            CurrencyLst = SysInfo.CurrencyList.OrderBy(p => p.wCurrCode).Where(q => _includeCurrCode.Contains(q.wCurrCode)).ToList();
            ChipLst = SysInfo.ChipList.OrderBy(p => p.wCName).Where(q => _includeChipCode.Contains(q.wChipCode) && q.wCageCodeIn == LoginInfo.wCageCodeIn).ToList();

        }

        private async void LoadCounterRollingRollTran() {
            GetCounterRollingRollTranRt _rt2 = new GetCounterRollingRollTranRt() {
                pCompNo = LoginInfo.wCompNo,
                pLineGrp = LoginInfo.wLineGrp,
                pTranNo = __tranNo
            };
            GetCounterRollingRollTranRp _a2 = await _repository.GetCounterRollingRollTran(_rt2);
            if (_a2.msg == "OK") {
                if (_a2.wRecordCount > 0) {
                    if (!SysDateEnabled) {
                        RollTranDtl.wRefNoOperate = _a2.wLst.Where(q => q.wAgentCodeIn.Contains(UcAgentCodeVM.wAgentCodeIn) && q.wCardCode == UcAgentCodeVM.wCardCode)
                                                  .Select(q => q.wOperateRefNo)
                                                  .FirstOrDefault() ?? "";
                        RollTranDtl.wRefNoForeign = _a2.wLst.Where(q => q.wAgentCodeIn.Contains(UcAgentCodeVM.wAgentCodeIn) && q.wCardCode == UcAgentCodeVM.wCardCode)
                                                         .Select(q => q.wForeignRefNo)
                                                         .FirstOrDefault() ?? "";
                        RollTranDtl.wRefNoBPlay = _a2.wLst.Where(q => q.wAgentCodeIn.Contains(UcAgentCodeVM.wAgentCodeIn) && q.wCardCode == UcAgentCodeVM.wCardCode)
                                                         .Select(q => q.wBPlayRefNo)
                                                         .FirstOrDefault() ?? "";
                    }
                }
            } else {
                ShowMessage(DialogType.Information, _a2.msg);
            }
        }

        private void ImportData(GetActionRemoteRollingResult pData) {
            if (pData == null) {
                return;
            }
            __presetData = pData;

            if (RollTranDtl == null) {
                RollTranDtl = new GetRollTranDtl_ByRowIDResult();
            }
            UcAgentCodeVM.wCardCode = pData.wCardCode;
            RollTranDtl.wRolling = (pData.wRolling ?? 0);
            RollTranDtl.wCashAmt = (pData.wCashAmt ?? 0);
            RollTranDtl.wCapitalAmt = (pData.wCapitalAmt ?? 0);
            RollTranDtl.wCIOUAmt = (pData.wCIOUAmt ?? 0);
            //SetTypeEnabled = pData.wSetType == "KEY";
            PanelKeyVisibility = pData.wSetType == "KEY" ? Visibility.Visible : Visibility.Collapsed;
            PanelNormVisibility = pData.wSetType != "KEY" ? Visibility.Visible : Visibility.Collapsed;
            RollTranDtl.wSetType = pData.wSetType;
            RollTranDtl.wRemark = pData.wRemark;
        }
        #endregion
    }
}
