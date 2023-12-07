using GalaSoft.MvvmLight.Command;
using RollsMary.Agent.AgentService;
using RollsMary.Agent.Model;
using RollsMary.Agent.Service;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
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
using System.Windows.Controls;
using System.Windows.Input;

namespace RollsMary.Agent.ViewModel.Popup {

    public class PopupMarkerCalculatorViewModel : ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            if (__UcAgentVM != null) {
                __UcAgentVM.PropertyChanged -= _UcAgentVM_PropertyChanged;
                __UcAgentVM.Cleanup();
            }
            if (__UcMarkerCallingListVM != null) {
                __UcMarkerCallingListVM.Cleanup();
            }


            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupMarkerCalculatorViewModel>(TypeKey);
        }

        private AgentRepository __repository = new AgentRepository();
        private bool __isOnlyUpdatePhoto = false;

        //private List<GetAgentAuthByCodeInResult> __AuthLst = new List<GetAgentAuthByCodeInResult>();

        private string __wYear = string.Empty;
        private string __wMonth = string.Empty;

        private bool __CheckTtlField = true;
        private bool __AmountTrigger = true; //for hold amount VS Marker amount
        private bool AmountTrigger { get { return !__SkipAmountTrigger && __AmountTrigger; } set { Set(() => AmountTrigger, ref __AmountTrigger, value); } }
        private bool __SkipAmountTrigger = false; //for Flow call and skip AmountTrigger
        private bool __LoadDataTrigger = true;

        public PopupMarkerCalculatorViewModel() {
        }

        #region Command

        private ICommand __ChangeToMarkerPageCommand;
        public ICommand ChangeToMarkerPageCommand {
            get {
                if (__ChangeToMarkerPageCommand == null) {
                    __ChangeToMarkerPageCommand = new RelayCommand(() => CreatePageMarkerDtl());
                }
                return __ChangeToMarkerPageCommand;
            }
        }

        private ICommand __UnlockCommand;
        public ICommand UnlockCommand {
            get {
                if (__UnlockCommand == null) {
                    __UnlockCommand = new RelayCommand(() => OnUnlockCommand());
                }
                return __UnlockCommand;
            }
        }


        #endregion

        #region Getter && Setter

        private decimal wFxRate_Default {
            get {
                if (!SysInfo.CurrencyList.Where(q => q.wCurrCode == wCurrCode & q.wToCurrCode == "HKD").Any()) {
                    return 0;
                }

                //if (IsMonthRate) {
                //    return SysInfo.CurrencyList.Where(q => q.wCurrCode == wCurrCode & q.wToCurrCode == "HKD").Select(s => s.wFxRate_Mth).FirstOrDefault() ?? 0;
                //}

                return SysInfo.CurrencyList.Where(q => q.wCurrCode == wCurrCode & q.wToCurrCode == "HKD").Select(s => s.wFxRate).FirstOrDefault() ?? 0;

            }
        }

        private decimal _wFxRate = 0;
        public decimal wFxRate {
            get { return _wFxRate == 0 ? wFxRate_Default : _wFxRate; }
            set {
                Set(() => wFxRate, ref _wFxRate, value);
                RaisePropertyChanged("wAmountHKD");
                RaisePropertyChanged("wAmountHKD_Win");
            }
        }

        public decimal wSourceFxRate_Default {
            get {
                if (!SysInfo.CurrencyList_All.Where(q => q.wCurrCode == wCurrCode && q.wToCurrCode == wSourceCurrCode).Any()) {
                    return 0;
                }

                //if (IsMonthRate) {
                //    return SysInfo.CurrencyList_All.Where(q => q.wCurrCode == wCurrCode && q.wToCurrCode == wSourceCurrCode).Select(s => s.wFxRate_Mth).FirstOrDefault() ?? 0;
                //}

                return SysInfo.CurrencyList_All.Where(q => q.wCurrCode == wCurrCode && q.wToCurrCode == wSourceCurrCode).Select(s => s.wFxRate).FirstOrDefault() ?? 0;
            }
        }

        private decimal _wSourceFxRate = 0;
        public decimal wSourceFxRate {
            get { return _wSourceFxRate == 0 ? wSourceFxRate_Default : _wSourceFxRate; }
            set {
                Set(() => wSourceFxRate, ref _wSourceFxRate, value);

                if (!_lockamt) {
                    _lockamt = true;

                    wSourceAmount = wAmount * wSourceFxRate;

                    _lockamt = false;
                }

                RaisePropertyChanged("wAmountHKD");
                RaisePropertyChanged("wAmount");
                RaisePropertyChanged("wSourceAmount");
                RaisePropertyChanged("wSourceFxRate");
            }
        }

        private bool _lockamt = false;

        private decimal _wAmount;
        public decimal wAmount {
            get { return _wAmount; }
            set {
                Set(() => wAmount, ref _wAmount, value);

                if (!_lockamt) {
                    _lockamt = true;

                    wSourceAmount = wAmount * wSourceFxRate;

                    _lockamt = false;
                }
                
                RaisePropertyChanged("wAmountHKD");
                RaisePropertyChanged("wSourceAmount");
                RaisePropertyChanged("wSourceFxRate");
            }
        }

        public decimal wAmountHKD { get { return wAmount * wFxRate; } set { } }

        private decimal _wSourceAmount;
        public decimal wSourceAmount {
            get { return _wSourceAmount; }
            set {
                Set(() => wSourceAmount, ref _wSourceAmount, value);

                if (!_lockamt) {
                    _lockamt = true;

                    wAmount = wSourceAmount / wSourceFxRate;

                    _lockamt = false;
                }

                RaisePropertyChanged("wAmountHKD");
                RaisePropertyChanged("wAmount");
                RaisePropertyChanged("wSourceFxRate");
            }
        }


        public string wRateText {
            get {
                return "由 " + (CurrCodeResult.Where(x => x.wCurrCode == wCurrCode).Select(x => x.wCName).FirstOrDefault() ?? "  ")
                       + " 兌換成 " +
                       (SourceCurrCodeResult.Where(x => x.wToCurrCode == wSourceCurrCode).Select(x => x.wToCName).FirstOrDefault() ?? "  ")
                       + " 匯率(乘)";
            }
            set { }
        }

        private string _wCurrCode = "HKD";
        public string wCurrCode {
            get { return _wCurrCode; }
            set {
                Set(() => wCurrCode, ref _wCurrCode, value);
                // if (IsEnabledwCurrCode) {
                wFxRate = 0;
                //}

                RaisePropertyChanged("VisFxRate");
                RaisePropertyChanged("VisAmountHKD");
                RaisePropertyChanged("VisAmountHKD_Win");
                RaisePropertyChanged("wFxRate");
                RaisePropertyChanged("VisSource");
                RaisePropertyChanged("SourceCurrCodeResult");
                RaisePropertyChanged("wSourceAmount");
                RaisePropertyChanged("wSourceFxRate");
                RaisePropertyChanged("wRateText");
            }
        }

        private string _wSourceCurrCode = "HKD";
        public string wSourceCurrCode {
            get { return _wSourceCurrCode; }
            set {
                Set(() => wSourceCurrCode, ref _wSourceCurrCode, value);
                RaisePropertyChanged("wSourceAmount");
                RaisePropertyChanged("wSourceFxRate");
                RaisePropertyChanged("wRateText");
            }
        }

        public string wCurrCodeCName { get { return SysInfo.CurrencyList.Where(q => q.wCurrCode == wCurrCode).Select(s => s.wCName).FirstOrDefault(); } }

        private string _wTxtCurrCode = Lang.global_txtCurrCode;
        public string wTxtCurrCode { get { return _wTxtCurrCode; } set { Set(() => wTxtCurrCode, ref _wTxtCurrCode, value); } }

        private string _wTxtSourceCurrCode = Lang.wTxtSourceCurrCode;
        public string wTxtSourceCurrCode {
            get { return _wTxtSourceCurrCode; }
            set { Set(() => wTxtSourceCurrCode, ref _wTxtSourceCurrCode, value); }
        }

        private string _wTxtFxRate = Lang.txtHKDFxRate;
        public string wTxtFxRate { get { return _wTxtFxRate; } set { Set(() => wTxtFxRate, ref _wTxtFxRate, value); } }

        private string _wTxtAmount = Lang.global_txtAmount;
        public string wTxtAmount { get { return _wTxtAmount; } set { Set(() => wTxtAmount, ref _wTxtAmount, value); } }

        private string _wTxtAmountHKD = Lang.global_txtAmountHKD;
        public string wTxtAmountHKD { get { return _wTxtAmountHKD; } set { Set(() => wTxtAmountHKD, ref _wTxtAmountHKD, value); } }

        private bool __IsCalled = false;
        public bool IsCalled { get { return __IsCalled; } set { Set(() => IsCalled, ref __IsCalled, value); } }

        private bool __IsEnable = true;
        public bool IsEnable { get { return __IsEnable; } set { Set(() => IsEnable, ref __IsEnable, value); } }


        public List<CurrencyModel> CurrCodeResult {
            get {
                List<CurrencyModel> _rtn;

                int _wCompNo = LoginInfo.wCompNo;
                _rtn = SysInfo.CurrencyList.Where(q => q.wCurrCodeAvailable == 'Y' & SysInfo.UcCompany.Where(c => c.wCompNo == _wCompNo).FirstOrDefault().wCurrCodeAvailable.Contains(q.wCurrCode)).ToList();
                if (!_rtn.Where(q => wCurrCode.Contains(q.wCurrCode)).Any() && !string.IsNullOrEmpty(wCurrCode)) {
                    if (_rtn.Any()) {
                        wCurrCode = _rtn.FirstOrDefault().wCurrCode;
                    }
                }


                return _rtn;
            }
        }

        public List<CurrencyModel> SourceCurrCodeResult {
            get {
                List<CurrencyModel> _rtn;
                _rtn = SysInfo.CurrencyList_All.Where(q => q.wCurrCode == wCurrCode).ToList();

                return _rtn;
            }
        }



        private UcAgentViewModel __UcAgentVM;

        public UcAgentViewModel UcAgentVM {
            get {
                if (__UcAgentVM == null) {
                    __UcAgentVM = new UcAgentViewModel(this.FunctionCd) { VisAgentCodeText = Visibility.Collapsed, wIsEnabled = false };
                    __UcAgentVM.PropertyChanged += _UcAgentVM_PropertyChanged;
                }
                return __UcAgentVM;
            }
        }

        private void _UcAgentVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "AgentData") {
                if (__UcAgentVM.AgentData != null) {
                    // Update Total
                    __CheckTtlField = true;
                    // wTtlHoldChip = 0;
                    // wTtlStoreChip = 0;
                    // wTtlAvaStoreChip = 0;

                    //UcCompAllStatusVM.wCompNo = 0;
                    // UcCompAllStatusVM.wCageCodeIn = "";
                    // UcCompAllStatusVM.wLocation = "";
                    // UcCompAllStatusVM.SelectedLocation.wLocation = "";

                    //UcCustomerVM.wAgentCodeIn = __UcAgentVM.AgentData.wAgentCodeIn;

                    string _newLineGrp = (__UcAgentVM.AgentData != null) ? __UcAgentVM.AgentData.wLineGrp : "";
                    //sunCityline = ((LoginInfo.wExtLineGrp ?? "").Contains('|' + _newLineGrp + '|') ? "N" : "Y") ?? "N";
                    //isIOURefNo_AutoGen = (SysInfo.GetLoginInfoCtrlParam("IS_AUTOGEN_IOU_REFNO" + ((LoginInfo.wExtLineGrp ?? "").Contains('|' + LoginInfo.wLineGrp + '|') ? '_' + LoginInfo.wLineGrp : "")) ?? "N") == "Y";

                    LoadAgentCreditSummary(__UcAgentVM.AgentData.wAgentCodeIn);
                    //LoadAgentChipSummary_AmountByCurrCode();
                    //LoadIOUConctractNo(__UcAgentVM.AgentData.wAgentCodeIn, PageMarkerType == MarkerType.CH ? "CASHIOU" : "IOU");

                    if (IsPageActionNew) {
                        //  UcAgentVM_Rolling.wAgentCodeIn = __UcAgentVM.AgentData.wAgentCodeIn;
                        //wCreditAgentCodeIn = __UcAgentVM.AgentData.wAgentCodeIn;
                        //wCreditAgentCode_Display = __UcAgentVM.AgentData.wAgentCode_Display;

                        //LoadIOUCreditSummary();
                        //LoadAuth();
                    }

                } else {
                    //     AgentSummaryCredit = null;
                    //AgentChipSummary_AmountByCurrCodeResult = null;
                    //MarkerCreditTabItem = null;

                    //wTtlStoreChip =
                    //wTtlHoldChip =
                    //wTtlAvaStoreChip = 0;

                    UcAmountVM.wAmount = 0;
                    UcAmountVM_Hold.wAmount = 0;

                    //Create_IOUSplitLst();
                }
            }
        }

        private decimal __wHoldStoreRate = 0;
        public decimal wHoldStoreRate { get { return __wHoldStoreRate; } set { Set(() => wHoldStoreRate, ref __wHoldStoreRate, value); } }

        private char __wRateType = 'D';

        public char wRateType {
            get { return __wRateType; }
            set {
                Set(() => wRateType, ref __wRateType, value);
                UcAmountVM.IsMonthRate = (value == 'M');
                //UcAmountVM_Hold.IsMonthRate = (value == 'M');

                Cal_wHoldStoreRate();
                UcAmountVM_Hold.wAmount = UcAmountVM.wAmount * wHoldStoreRate;
            }
        }

        public bool IsRateTypeEnable {
            get {
                return !SysInfo.mSysTable.Where(x => x.wItemCode == "IS_NOT_ENABLE_RATE_TYPE_LOCATION" && x.wType == "SYS").Select(s => s.wValue).FirstOrDefault().Contains(LoginInfo.wLocation);
            }
        }


        private UcAmountViewModel __UcAmountVM;

        public UcAmountViewModel UcAmountVM {
            get {
                if (__UcAmountVM == null) {
                    __UcAmountVM = new UcAmountViewModel() {
                        IsMonthRate = false,
                        wTxtAmount = Lang.txtIOU10k,
                        wCurrCode = ""
                    };
                    UcAmountVM.PropertyChanged += _UcAmountVM_PropertyChanged;
                }
                return __UcAmountVM;
            }
        }

        private void _UcAmountVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {

            switch (e.PropertyName) {
                case "wCurrCode":
                    Cal_wHoldStoreRate();

                    if (AmountTrigger) {
                        AmountTrigger = false;
                        UcAmountVM_Hold.wAmount = UcAmountVM.wAmount * wHoldStoreRate;
                        AmountTrigger = true;
                    }

                    // LoadIOUCreditSummary();
                    Cal_RollSource();

                    break;

                case "wAmount":
                    Cal_wHoldStoreRate();

                    if (AmountTrigger) {
                        AmountTrigger = false;
                        UcAmountVM_Hold.wAmount = UcAmountVM.wAmount * wHoldStoreRate;
                        AmountTrigger = true;
                    }

                    Cal_RollSource();
                    break;

                default:
                    break;
            }

        }

        private UcAmountViewModel __UcAmountVM_Hold;

        public UcAmountViewModel UcAmountVM_Hold {
            get {
                if (__UcAmountVM_Hold == null) {
                    __UcAmountVM_Hold = new UcAmountViewModel() {
                        IsShowAllCurrAva = true
                        ,
                        wTxtAmount = string.Concat(Lang.txtHoldAmount, "(", Lang.global_txtTenk, ")")
                    };
                    UcAmountVM_Hold.PropertyChanged += UcAmountVM_Hold_PropertyChanged;
                }
                return __UcAmountVM_Hold;
            }
        }

        private void UcAmountVM_Hold_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (IsEnabled) {
                switch (e.PropertyName) {
                    case "wCurrCode":
                    case "wAmount":
                        Cal_wHoldStoreRate();

                        if (AmountTrigger) {
                            AmountTrigger = false;
                            UcAmountVM.wAmount = UcAmountVM_Hold.wAmount / wHoldStoreRate;
                            AmountTrigger = true;
                        }

                        break;
                }
            }
        }

        private ObservableCollection<IOUSplitModel> __IOUSplitLst = null;

        public ObservableCollection<IOUSplitModel> IOUSplitLst {
            get { return __IOUSplitLst; }
            set { Set(() => IOUSplitLst, ref __IOUSplitLst, value); }
        }

        private UcMarkerCallingListViewModel __UcMarkerCallingListVM;

        public UcMarkerCallingListViewModel UcMarkerCallingListVM {
            get {
                if (__UcMarkerCallingListVM == null) {
                    __UcMarkerCallingListVM = new UcMarkerCallingListViewModel();
                    __UcMarkerCallingListVM.PropertyChanged += __UcMarkerCallingListVM_PropertyChanged;
                }
                return __UcMarkerCallingListVM;
            }
            set { Set(() => UcMarkerCallingListVM, ref __UcMarkerCallingListVM, value); }
        }


        public bool IsPageActionNew { get { return PageActionType == ActionType.INSERT; } }

        private string __wIOUType = "IOU";
        public string wIOUType { get { return __wIOUType; } set { Set(() => wIOUType, ref __wIOUType, value); } }

        private MarkerType __PageMarkerType = MarkerType.IOU;

        public MarkerType PageMarkerType {
            get { return __PageMarkerType; }
            set {
                Set(() => PageMarkerType, ref __PageMarkerType, value);

                //Change FunctionCd
                switch (value) {
                    case MarkerType.IOU:
                        //HeaderText = Lang.typeMarkerDtlV2_Core;
                        FunctionCd = ViewModelCode.MARKERDTLV2;
                        wIOUType = "IOU";
                        break;

                    case MarkerType.Y:
                        // HeaderText = string.Format("{0} - {1}", Lang.typeMarkerDtlV2_Core, Lang.global_optCashType_O);
                        FunctionCd = ViewModelCode.MARKERDTLV2_Y;
                        wIOUType = "Y";
                        break;

                    case MarkerType.F:
                        // HeaderText = string.Format("{0} - {1}", Lang.typeMarkerDtlV2_Core, Lang.global_optCashType_F);
                        FunctionCd = ViewModelCode.MARKERDTLV2_F;
                        wIOUType = "F";
                        break;

                    case MarkerType.CH:
                        //  HeaderText = string.Format("{0} - {1}", Lang.typeMarkerDtlV2_Core, Lang.global_optCashType_CH);
                        FunctionCd = ViewModelCode.MARKERDTLV2_CH;
                        wIOUType = "CH";
                        break;
                }
                RaisePropertyChanged("Vis_wBPlayRefNo");
                RaisePropertyChanged("Vis_wOperateRefNo");
                RaisePropertyChanged("Vis_wForeignTourNo");
                RaisePropertyChanged("Vis_wRefNo");

                RaisePropertyChanged("Vis_IOU");
                RaisePropertyChanged("Vis_SPIOU");
                RaisePropertyChanged("Vis_AgentRolling");
            }
        }


        public string txtAmount { get { return IsReturnRecord ? Lang.txtIOUReturn_10K : Lang.wPendingAmount; } }

        //private ObservableCollection<GetSpecialIOUTranByCage_ReturnResult> __SPIOUTranReturnLstResult;

        //public ObservableCollection<GetSpecialIOUTranByCage_ReturnResult> SPIOUTranReturnLstResult {
        //    get { return __SPIOUTranReturnLstResult; }
        //    set { Set(() => SPIOUTranReturnLstResult, ref __SPIOUTranReturnLstResult, value); }
        //}

        //private ObservableCollection<GetAgentSummaryCredit_UpLvl_V3Result> __AgentSummaryCredit;

        //public ObservableCollection<GetAgentSummaryCredit_UpLvl_V3Result> AgentSummaryCredit {
        //    get { return __AgentSummaryCredit; }
        //    set {
        //        Set(() => AgentSummaryCredit, ref __AgentSummaryCredit, value);

        //        if (value != null && IsPageActionNew) {
        //            List<Option> _rtn = new List<Option>();

        //            foreach (var item in AgentSummaryCredit.Where(q => q.wAgentLevel >= 3)) {
        //                _rtn.Add(new Option() { Key = item.wAgentCodeIn, Title = item.wAgentCode_Display });
        //            }

        //            AgentLst = _rtn;
        //        }

        //        Cal_RollSource();
        //    }
        //}

        private ObservableCollection<TabItem> __MarkerCreditTabItem;

        public ObservableCollection<TabItem> MarkerCreditTabItem {
            get { return __MarkerCreditTabItem; }
            set { Set(() => MarkerCreditTabItem, ref __MarkerCreditTabItem, value); }
        }

        private TabItem __MarkerCreditTabSelectedItem;

        public TabItem MarkerCreditTabSelectedItem {
            get { return __MarkerCreditTabSelectedItem; }
            set { Set(() => MarkerCreditTabSelectedItem, ref __MarkerCreditTabSelectedItem, value); }
        }


        private bool __IsReturnRecord = false;

        public bool IsReturnRecord {
            get { return __IsReturnRecord; }
            set {
                Set(() => IsReturnRecord, ref __IsReturnRecord, value);

                //if (value) {
                //    SourceHideColumns = "6";
                //} else {
                //    SourceHideColumns = "5";
                //}

                UcAmountVM.wTxtAmount = txtAmount;
                RaisePropertyChanged("txtDate");
                RaisePropertyChanged("txtBorrower");
                RaisePropertyChanged("txtAmount");
            }
        }

        //public GetIOUTran_ByRowIDResult IOUTranResult {
        //    get { return __IOUTranResult; }
        //    set { Set(() => IOUTranResult, ref __IOUTranResult, value); }
        //}

        //private GetSpecialIOUTran_ByRowIdResult __SPIOUTranResult;

        //public GetSpecialIOUTran_ByRowIdResult SPIOUTranResult {
        //    get { return __SPIOUTranResult; }
        //    set { Set(() => SPIOUTranResult, ref __SPIOUTranResult, value); }
        //}

        private ObservableCollection<GetAgentSummaryCredit_UpLvl_V3Result> __AgentSummaryCredit;

        public ObservableCollection<GetAgentSummaryCredit_UpLvl_V3Result> AgentSummaryCredit {
            get { return __AgentSummaryCredit; }
            set {
                Set(() => AgentSummaryCredit, ref __AgentSummaryCredit, value);

                if (value != null) {
                    List<Option> _rtn = new List<Option>();

                    foreach (var item in AgentSummaryCredit.Where(q => q.wAgentLevel >= 3)) {
                        _rtn.Add(new Option() { Key = item.wAgentCodeIn, Title = item.wAgentCode_Display });
                    }

                    AgentLst = _rtn;
                }

                Cal_RollSource();
            }
        }

        private List<Option> __AgentLst;

        public List<Option> AgentLst {
            get {
                return __AgentLst;
            }
            set { Set(() => AgentLst, ref __AgentLst, value); }
        }

        private ObservableCollection<GetIOUContractNoResult> __IOUConTractNoResult = new ObservableCollection<GetIOUContractNoResult>();

        public ObservableCollection<GetIOUContractNoResult> IOUConTractNoResult {
            get { return __IOUConTractNoResult; }
            set {
                Set(() => IOUConTractNoResult, ref __IOUConTractNoResult, value);
            }
        }

        private ObservableCollection<RollSourceModel> _IOUSourceOptList = new ObservableCollection<RollSourceModel>(RollSource.Options_RollSource);

        public ObservableCollection<RollSourceModel> IOUSourceOptList {
            get { return _IOUSourceOptList; }
            set { Set(() => IOUSourceOptList, ref _IOUSourceOptList, value); }
        }

        private string __MarkerActionType = "IOU";

        public string MarkerActionType {
            get { return __MarkerActionType; }
            set {
                Set(() => MarkerActionType, ref __MarkerActionType, value);

                switch (value) {
                    case "IOU":
                        IOUSourceOptList = new ObservableCollection<RollSourceModel>(RollSource.Options_RollSource);
                        break;

                    case "HOLD_STORE":
                        IOUSourceOptList = new ObservableCollection<RollSourceModel>(RollSource.Options_RollSource_Hold_Store);
                        break;

                    case "HOLD_COMM":
                        IOUSourceOptList = new ObservableCollection<RollSourceModel>(RollSource.Options_RollSource_Hold_Comm);
                        break;

                    case "TIMELY":
                        IOUSourceOptList = new ObservableCollection<RollSourceModel>(RollSource.Options_RollSource_Timely);
                        break;

                    case "HOLD_MAXIOU":
                        IOUSourceOptList = new ObservableCollection<RollSourceModel>(RollSource.Options_RollSource);
                        break;
                }

                //UcAgentVM.Reset();
                //UcAgentVM_Rolling.Reset();

                //wTTLMaxIOUHoldAmt = 0;
                UcAmountVM.wAmount = 0;
                UcAmountVM_Hold.wAmount = 0;

                Cal_RollSource();
                RaisePropertyChanged("Vis_HoldStoreAmt");
                RaisePropertyChanged("Vis_MaxIOUHoldAmt");
                RaisePropertyChanged("Vis_TTLMaxIOUHoldAmt");
            }
        }






        #endregion

        #region IsEnabled

        public bool IsEnabled {
            get {
                bool _NoRtn = true;
                //if (SPIOUTranReturnLstResult != null) {
                //    if (SPIOUTranReturnLstResult.Count() > 0) {
                //        _NoRtn = false;
                //    }
                //}

                return IsPageActionNew ||
                    (new MarkerType[] { MarkerType.F, MarkerType.Y }.Contains(PageMarkerType)
                   // && UcDateVM_CheckOut.wDate == null
                   // && !IsReturnRecord
                   // && _NoRtn
                   );
            }
        }
        #endregion


        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.POPUPAGENTCONTACTLIST;
            ModuleTitle = Lang.txtDetail;
            TitleName = Lang.txtDetail;

            base.Set_ViewModel();
        }

        public override void Preload() {
            if (ParamIn != null) {
                //LoadContactLst();
                UcAgentVM.wAgentCodeIn = ((ModelBase)ParamIn).bAgentCodeIn;

                //LoginInfo.wIOUCallingList_AgentCodeIn = ((ModelBase)ParamIn).bAgentCodeIn;
                //LoginInfo.wIOUCallingList_RowID = 116;
                //IsEnable = false;

                //LoginInfo.wIOUCallingList_RowID = 137;

                if (((ModelBase)ParamIn).bAgentCodeIn == LoginInfo.wIOUCallingList_AgentCodeIn && LoginInfo.wIOUCallingList_RowID != 0) {
                    this.UcMarkerCallingListVM.LoadCallingList();
                }
            }




            base.Preload();
        }




        private void Cal_wHoldStoreRate() {
            if (__SkipAmountTrigger) {
                if (UcAmountVM.wAmount > 0 && UcAmountVM_Hold.wAmount > 0) {
                    wHoldStoreRate = 1 / UcAmountVM.wAmount / UcAmountVM_Hold.wAmount;
                } else {
                    wHoldStoreRate = 0;
                }
            } else {
                if (SysInfo.CurrencyList_All.Where(q => q.wCurrCode == UcAmountVM_Hold.wCurrCode && q.wToCurrCode == UcAmountVM.wCurrCode).Count() > 0) {
                    if (wRateType == 'D') {
                        wHoldStoreRate = SysInfo.CurrencyList_All.Where(q => q.wCurrCode == UcAmountVM_Hold.wCurrCode && q.wToCurrCode == UcAmountVM.wCurrCode).FirstOrDefault().wFxRate ?? 1;
                    } else {
                        wHoldStoreRate = SysInfo.CurrencyList_All.Where(q => q.wCurrCode == UcAmountVM_Hold.wCurrCode && q.wToCurrCode == UcAmountVM.wCurrCode).FirstOrDefault().wFxRate_Mth ?? 1;
                    }

                    wHoldStoreRate = 1 / wHoldStoreRate;
                } else {
                    wHoldStoreRate = 1;
                }
            }

        }


        private async void LoadAgentCreditSummary(string pAgentCodeIn) {

            IsBusy = true;
            try {

                GetAgentSummaryCredit_UpLvl_V3Rp _rp = await __repository.GetAgentSummaryCredit_UpLvl_V3Async(new GetAgentSummaryCredit_UpLvl_Dtl_V3Rt() { pAgentCodeIn = pAgentCodeIn, pIsUpAgent = 'Y', pCreditType = 'A', pCurrCode = "HKD" });


                if (_rp.msg == "OK") {
                    MarkerCreditTabItem = new ObservableCollection<TabItem>();
                    foreach (var item in _rp.wLst) {
                        MarkerCreditTabItem.Add(new TabItem() { Header = item.wAgentCode_Display, Content = item });
                    }

                    if (MarkerCreditTabItem.Count > 0) {
                        MarkerCreditTabSelectedItem = MarkerCreditTabItem.FirstOrDefault();
                    }

                    AgentSummaryCredit = new ObservableCollection<GetAgentSummaryCredit_UpLvl_V3Result>(_rp.wLst.Where(q => q.wAgentLevel >= 2));

                    //======================================================================

                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }
            } catch (Exception ex) {

                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + ex.Message);

            } finally {
                IsBusy = false;
            }

        }


        private void Cal_RollSource() {
            /*

            Marker 自動計算借貸來源 計法

            以唱M 數(五大類)基數
            計算出個人五類借貸後

            以 股本 > 月息 > 娛樂場額 > 批額 > IOU > 公U 次序
            作為借貸來源
            1.如該額不足, 則自動拆多單, 以其他批額作借貸來源
            2.如個人所有額不足則以上線為借貸來源

            檢查公U 有否過期
            冇:
            以 股本 > 月息 > 娛樂場額 > 批額 > IOU > 公U 次序
            **批額 > IOU > 公U 只有直接授信可以簽

            有:
            特例1 修正版

            --------------------------------------------------------
            特例1 修正版 : AGENT 如公U有過期, 雖重新計以唱M 大數順序再扣 (股本 > 月息), 餘額可出M, 不足額全數為 公U
            特別case2: 營運, 海外, 個人借貸固定為IOU

            */

            // if (IsEnabled) {
            //Create_IOUSplitLst();

            if (!string.IsNullOrEmpty(UcAgentVM.wAgentCodeIn) && UcAmountVM.wAmount > 0 && AgentSummaryCredit != null) {
                int _startAgentLv = 0;
                string _wContractNo = "";
                //decimal _TtlIOUAmountHKD = Math.Floor(UcAmountVM.wAmountHKD / 10000) * 10000; //總數
                decimal _TtlIOUAmountHKD = UcAmountVM.wAmountHKD; //總數
                decimal _TtlIOUAmount = UcAmountVM.wAmount;
                decimal _tmpTTLIOUAmountHKD = 0; //已扣數
                decimal _tmpIOUAmountHKD = 0;
                decimal _OutStandingAmountHKD = 0; //餘數
                decimal _Bal = 0;
                decimal _wRealAmount = 0; //實借金額
                decimal _finalAmount = 0; //尾數
                string _wCreditAgentCodeIn = UcAgentVM.wAgentCodeIn;
                string _wCreditAgentCode_Display = UcAgentVM.AgentData.wAgentCode_Display;
                string _wCreditAgentCName = UcAgentVM.wAgentCName;
                string _wRollSource = "";
                bool _wIsDirectCreditAcc = false;
                bool _Over = false;

                IOUSplitLst = new ObservableCollection<IOUSplitModel>();
                GetAgentSummaryCredit_UpLvl_V3Result _AgentSummaryCredit = AgentSummaryCredit.Where(q => q.wAgentCodeIn == UcAgentVM.wAgentCodeIn).FirstOrDefault();
                _startAgentLv = _AgentSummaryCredit.wAgentLevel ?? 0;
                //wCreditAgentCodeIn = UcAgentVM.wAgentCodeIn;
                //wCreditAgentCode_Display = UcAgentVM.AgentData.wAgentCode_Display;

                if (PageMarkerType == MarkerType.IOU) {

                    #region IOU

                    if (MarkerActionType == "HOLD_STORE") {
                        _wRollSource = "HOLD_STORE";
                    } else if (MarkerActionType == "HOLD_COMM") {
                        _wRollSource = "HOLD_COMM";
                    } else if (MarkerActionType == "TIMELY") {
                        _wRollSource = "TIMELY";
                    } else {
                        for (int i = _startAgentLv; i > 2; i--) {
                            _AgentSummaryCredit = AgentSummaryCredit.Where(q => q.wAgentLevel == i).FirstOrDefault();
                            _wIsDirectCreditAcc = _AgentSummaryCredit.wIsDirectCreditAcc == 'Y';
                            _wCreditAgentCodeIn = _AgentSummaryCredit.wAgentCodeIn;
                            _wCreditAgentCode_Display = _AgentSummaryCredit.wAgentCode_Display;
                            _OutStandingAmountHKD = _TtlIOUAmountHKD - _tmpTTLIOUAmountHKD;
                            _wContractNo = "";

                            #region 股本

                            _Bal = 0;
                            _Bal = _AgentSummaryCredit.wRealOutstanding_CAP_Bal;

                            if (_AgentSummaryCredit.wIOUOverDue) {
                                _Bal = 0;
                                _Bal = _AgentSummaryCredit.wCapitalAmt - _AgentSummaryCredit.wRealOutstanding_Sum;
                            }
                            //else if(_Bal > 0 && _AgentSummaryCredit.wRealOutstanding_MTHINT_Bal < 0){
                            //    //如果月息負數,要先扣
                            //    _Bal = _Bal + _AgentSummaryCredit.wRealOutstanding_MTHINT_Bal;
                            //}

                            _wRealAmount = 0;
                            if (_OutStandingAmountHKD > 0 && _Bal > 0) {
                                _wRollSource = _startAgentLv != i ? "CAPITAL_M" : "CAPITAL";

                                _tmpIOUAmountHKD = _Bal >= _OutStandingAmountHKD ? _OutStandingAmountHKD : _Bal;

                                Cal_RealAmount(_TtlIOUAmount, _TtlIOUAmountHKD, _Bal, _tmpIOUAmountHKD, _tmpTTLIOUAmountHKD, out _wRealAmount, out _tmpTTLIOUAmountHKD, out _OutStandingAmountHKD);

                                if (IOUConTractNoResult.Where(q => q.wLvlAgentCodeIn == _wCreditAgentCodeIn).Count() > 0) {
                                    _wContractNo = IOUConTractNoResult.Where(q => q.wLvlAgentCodeIn == _wCreditAgentCodeIn).FirstOrDefault().wAgentIOUContractNo;
                                }

                                if (_wRealAmount > 0) {
                                    IOUSplitLst.Add(new IOUSplitModel() {
                                        wAgentCodeIn = _wCreditAgentCodeIn,
                                        wAgentCode_Display = _wCreditAgentCode_Display,
                                        wAgentCName = _wCreditAgentCName,
                                        wDisplayAmount = _wRealAmount,
                                        wAmount = _wRealAmount,
                                        wPendingAmount = _wRealAmount,
                                        wRollSource = _wRollSource,
                                        wContractNo = _wContractNo
                                    });
                                }
                            }

                            #endregion 股本

                            #region 月息

                            _Bal = 0;
                            _Bal = _AgentSummaryCredit.wRealOutstanding_MTHINT_Bal;

                            if (_AgentSummaryCredit.wIOUOverDue) {
                                _Bal = 0;
                                _Bal = (_AgentSummaryCredit.wCapitalAmt - _AgentSummaryCredit.wRealOutstanding_Sum);
                                _Bal = _Bal > 0 ? 0 : _Bal;
                                _Bal = _AgentSummaryCredit.wMthInterestAmt + _Bal;
                            }
                            //else if (_Bal > 0 && _AgentSummaryCredit.wRealOutstanding_CAP_Bal < 0) {
                            //    //如果股本負數,要先扣
                            //    _Bal = _Bal + _AgentSummaryCredit.wRealOutstanding_CAP_Bal;
                            //}

                            _wRealAmount = 0;

                            if (_OutStandingAmountHKD > 0 && _Bal > 0) {
                                _wRollSource = _startAgentLv != i ? "MTHINT_M" : "MTHINT";

                                _tmpIOUAmountHKD = _Bal >= _OutStandingAmountHKD ? _OutStandingAmountHKD : _Bal;
                                Cal_RealAmount(_TtlIOUAmount, _TtlIOUAmountHKD, _Bal, _tmpIOUAmountHKD, _tmpTTLIOUAmountHKD, out _wRealAmount, out _tmpTTLIOUAmountHKD, out _OutStandingAmountHKD);

                                if (IOUConTractNoResult.Where(q => q.wLvlAgentCodeIn == _wCreditAgentCodeIn).Count() > 0) {
                                    _wContractNo = IOUConTractNoResult.Where(q => q.wLvlAgentCodeIn == _wCreditAgentCodeIn).FirstOrDefault().wAgentIOUContractNo;
                                }

                                if (_wRealAmount > 0) {
                                    IOUSplitLst.Add(new IOUSplitModel() {
                                        wAgentCodeIn = _wCreditAgentCodeIn,
                                        wAgentCode_Display = _wCreditAgentCode_Display,
                                        wAgentCName = _wCreditAgentCName,
                                        wDisplayAmount = _wRealAmount,
                                        wAmount = _wRealAmount,
                                        wPendingAmount = _wRealAmount,
                                        wRollSource = _wRollSource,
                                        wContractNo = _wContractNo
                                    });
                                }
                            }

                            #endregion 月息

                            //直接授信---------------------------------------------------------------------------------------------------------------------------------------

                            #region 娛樂場額

                            _Bal = 0;
                            _Bal = _AgentSummaryCredit.wRealOutstanding_MASTER;

                            if (_AgentSummaryCredit.wIOUOverDue) {
                                _Bal = 0;
                            }

                            _wRealAmount = 0;

                            if (_OutStandingAmountHKD > 0 && _Bal > 0) {
                                _wRollSource = "MASTER";

                                _tmpIOUAmountHKD = _Bal >= _OutStandingAmountHKD ? _OutStandingAmountHKD : _Bal;
                                Cal_RealAmount(_TtlIOUAmount, _TtlIOUAmountHKD, _Bal, _tmpIOUAmountHKD, _tmpTTLIOUAmountHKD, out _wRealAmount, out _tmpTTLIOUAmountHKD, out _OutStandingAmountHKD);

                                if (IOUConTractNoResult.Where(q => q.wLvlAgentCodeIn == _wCreditAgentCodeIn).Count() > 0) {
                                    _wContractNo = IOUConTractNoResult.Where(q => q.wLvlAgentCodeIn == _wCreditAgentCodeIn).FirstOrDefault().wAgentIOUContractNo;
                                }

                                if (_wRealAmount > 0) {
                                    IOUSplitLst.Add(new IOUSplitModel() {
                                        wAgentCodeIn = _wCreditAgentCodeIn,
                                        wAgentCode_Display = _wCreditAgentCode_Display,
                                        wAgentCName = _wCreditAgentCName,
                                        wDisplayAmount = _wRealAmount,
                                        wAmount = _wRealAmount,
                                        wPendingAmount = _wRealAmount,
                                        wRollSource = _wRollSource,
                                        wContractNo = _wContractNo
                                    });
                                }
                            }

                            #endregion 娛樂場額

                            #region 批額

                            _Bal = 0;
                            _Bal = _AgentSummaryCredit.wRealOutstanding_CREDIT_Bal;
                            _wRealAmount = 0;

                            if (_AgentSummaryCredit.wIOUOverDue) {
                                _Bal = 0;
                            }

                            if (_OutStandingAmountHKD > 0
                                && _Bal > 0 && _wIsDirectCreditAcc) {
                                _wRollSource = "CREDIT";

                                //如果批額..轉為借上線-----> 直接授信
                                //搵直接授信/ 如果無就第三層
                                GetAgentSummaryCredit_UpLvl_V3Result _tmpAgentSummaryCredit = null;

                                if (AgentSummaryCredit.Where(q => q.wIsDirectCreditAcc == 'Y' && q.wAgentLevel <= _AgentSummaryCredit.wAgentLevel).Count() > 0) {
                                    _tmpAgentSummaryCredit = AgentSummaryCredit.Where(q => q.wIsDirectCreditAcc == 'Y' && q.wAgentLevel <= _AgentSummaryCredit.wAgentLevel).OrderByDescending(o => o.wAgentLevel).FirstOrDefault();
                                } else {
                                    _tmpAgentSummaryCredit = AgentSummaryCredit.Where(q => q.wAgentLevel == 3).FirstOrDefault();
                                }

                                ////如果批額已經用過..(即下線已用) 需要先扣除, 而BAL 不能 大過 直接授信批額
                                ////批額不能大過上線 總可借批額
                                //decimal _MaxCreditBal = _tmpAgentSummaryCredit.wRealOutstanding_CREDIT_Bal;
                                //if (IOUSplitLst.Where(q => q.wAgentCodeIn == _tmpAgentSummaryCredit.wAgentCodeIn && q.wRollSource == _wRollSource).Count() > 0) {
                                //    _MaxCreditBal = _MaxCreditBal - IOUSplitLst.Where(q => q.wAgentCodeIn == _tmpAgentSummaryCredit.wAgentCodeIn && q.wRollSource == _wRollSource).FirstOrDefault().wAmount;
                                //}

                                //if (_Bal > _MaxCreditBal) {
                                //    _Bal = _MaxCreditBal;
                                //}

                                if (_Bal > 0) {
                                    _tmpIOUAmountHKD = _Bal >= _OutStandingAmountHKD ? _OutStandingAmountHKD : _Bal;
                                    Cal_RealAmount(_TtlIOUAmount, _TtlIOUAmountHKD, _Bal, _tmpIOUAmountHKD, _tmpTTLIOUAmountHKD, out _wRealAmount, out _tmpTTLIOUAmountHKD, out _OutStandingAmountHKD);

                                    if (IOUConTractNoResult.Where(qq => qq.wLvlAgentCodeIn == _tmpAgentSummaryCredit.wAgentCodeIn).Count() > 0) {
                                        _wContractNo = IOUConTractNoResult.Where(qq => qq.wLvlAgentCodeIn == _tmpAgentSummaryCredit.wAgentCodeIn).FirstOrDefault().wAgentIOUContractNo;
                                    }

                                    if (_wRealAmount > 0) {
                                        if (IOUSplitLst.Where(q => q.wAgentCodeIn == _tmpAgentSummaryCredit.wAgentCodeIn && q.wRollSource == _wRollSource).Count() > 0) {
                                            IOUSplitModel _tmpIOUSplitLst = IOUSplitLst.Where(q => q.wAgentCodeIn == _tmpAgentSummaryCredit.wAgentCodeIn && q.wRollSource == _wRollSource).FirstOrDefault();
                                            _tmpIOUSplitLst.wAmount = _tmpIOUSplitLst.wAmount + _wRealAmount;
                                            _tmpIOUSplitLst.wPendingAmount = _tmpIOUSplitLst.wPendingAmount + _wRealAmount;
                                        } else {
                                            IOUSplitLst.Add(new IOUSplitModel() {
                                                wAgentCodeIn = _tmpAgentSummaryCredit.wAgentCodeIn,
                                                wAgentCode_Display = _tmpAgentSummaryCredit.wAgentCode_Display,
                                                wAgentCName = _tmpAgentSummaryCredit.wCName,
                                                wDisplayAmount = _wRealAmount,
                                                wAmount = _wRealAmount,
                                                wPendingAmount = _wRealAmount,
                                                wRollSource = _wRollSource,
                                                wContractNo = _wContractNo
                                            });
                                        }
                                    }
                                }
                            }

                            #endregion 批額

                            #region IOU

                            _Bal = 0;
                            _Bal = _AgentSummaryCredit.wRealOutstanding_IO_Bal;
                            _wRealAmount = 0;

                            if (_AgentSummaryCredit.wIOUOverDue) {
                                _Bal = 0;
                            }

                            if (_OutStandingAmountHKD > 0
                                && _Bal > 0
                                && (i == 3 || _wIsDirectCreditAcc)) {
                                //可以用批額ge條件係一定要係 直接授信 / 第三層 中左其中一個就係真批額 (其他有批額的要睇上線簽緊咩去顯示)
                                if (_AgentSummaryCredit.wURemark == "CIOU") {
                                    _wRollSource = "CIO";
                                } else {
                                    _wRollSource = "IOU";
                                }

                                _tmpIOUAmountHKD = _Bal >= _OutStandingAmountHKD ? _OutStandingAmountHKD : _Bal;
                                Cal_RealAmount(_TtlIOUAmount, _TtlIOUAmountHKD, _Bal, _tmpIOUAmountHKD, _tmpTTLIOUAmountHKD, out _wRealAmount, out _tmpTTLIOUAmountHKD, out _OutStandingAmountHKD);

                                if (IOUConTractNoResult.Where(q => q.wLvlAgentCodeIn == _wCreditAgentCodeIn).Count() > 0) {
                                    _wContractNo = IOUConTractNoResult.Where(q => q.wLvlAgentCodeIn == _wCreditAgentCodeIn).FirstOrDefault().wAgentIOUContractNo;
                                }
                                if (_wRealAmount > 0) {
                                    IOUSplitLst.Add(new IOUSplitModel() {
                                        wAgentCodeIn = _wCreditAgentCodeIn,
                                        wAgentCode_Display = _wCreditAgentCode_Display,
                                        wDisplayAmount = _wRealAmount,
                                        wAmount = _wRealAmount,
                                        wPendingAmount = _wRealAmount,
                                        wRollSource = _wRollSource,
                                        wContractNo = _wContractNo
                                    });
                                }
                                _wRollSource = "";
                            }

                            #endregion IOU

                            //只去到直接授信
                            if (_OutStandingAmountHKD == 0 || _wIsDirectCreditAcc) {
                                i = 0;
                            }
                        }
                    }

                    //------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

                    //凍卡出M | 凍佣出M | 凍柴出M | 及時M
                    if (new string[] { "HOLD_STORE", "HOLD_COMM", "CIO", "TIMELY" }.Contains(_wRollSource)) {
                        if (IOUConTractNoResult.Where(q => q.wLvlAgentCodeIn == _wCreditAgentCodeIn).Count() > 0) {
                            _wContractNo = IOUConTractNoResult.Where(q => q.wLvlAgentCodeIn == _wCreditAgentCodeIn).FirstOrDefault().wAgentIOUContractNo;
                        }

                        IOUSplitLst.Add(new IOUSplitModel() {
                            wAgentCodeIn = _wCreditAgentCodeIn,
                            wAgentCode_Display = _wCreditAgentCode_Display,
                            wAgentCName = _wCreditAgentCName,
                            wDisplayAmount = _TtlIOUAmount,
                            wAmount = _TtlIOUAmount,
                            wPendingAmount = _TtlIOUAmount,
                            wRollSource = _wRollSource,
                            wContractNo = _wContractNo
                        });
                    }

                    //最後一層 如果乜都冇出公U
                    if (_OutStandingAmountHKD > 0) {
                        _Over = true;
                        _AgentSummaryCredit = AgentSummaryCredit.Where(q => q.wAgentLevel == 3 || q.wIsDirectCreditAcc == 'Y').OrderByDescending(o => o.wAgentLevel).FirstOrDefault();
                        _wCreditAgentCodeIn = _AgentSummaryCredit.wAgentCodeIn;
                        _wCreditAgentCode_Display = _AgentSummaryCredit.wAgentCode_Display;
                        _wCreditAgentCName = _AgentSummaryCredit.wCName;
                        _wRollSource = "CIO";

                        if (IOUConTractNoResult.Where(q => q.wLvlAgentCodeIn == _wCreditAgentCodeIn).Count() > 0) {
                            _wContractNo = IOUConTractNoResult.Where(q => q.wLvlAgentCodeIn == _wCreditAgentCodeIn).FirstOrDefault().wAgentIOUContractNo;
                        }

                        _finalAmount = _TtlIOUAmount - IOUSplitLst.Sum(s => s.wAmount);

                        if (IOUSplitLst.Where(q => q.wAgentCodeIn == _wCreditAgentCodeIn && q.wRollSource == _wRollSource).Count() > 0) {
                            IOUSplitModel _tmpIOUSplitLst = IOUSplitLst.Where(q => q.wAgentCodeIn == _wCreditAgentCodeIn && q.wRollSource == _wRollSource).FirstOrDefault();

                            _tmpIOUSplitLst.wAmount = _tmpIOUSplitLst.wAmount + _finalAmount;
                            _tmpIOUSplitLst.wPendingAmount = _tmpIOUSplitLst.wPendingAmount + _finalAmount;
                            _tmpIOUSplitLst.wDisplayAmount = _tmpIOUSplitLst.wDisplayAmount + _finalAmount;

                            //_tmpIOUSplitLst.wAmount = _tmpIOUSplitLst.wAmount + Math.Floor(_TtlIOUAmount * (_OutStandingAmountHKD / _TtlIOUAmountHKD));
                            //_tmpIOUSplitLst.wPendingAmount = _tmpIOUSplitLst.wPendingAmount + Math.Floor(_TtlIOUAmount * (_OutStandingAmountHKD / _TtlIOUAmountHKD));
                            //_tmpIOUSplitLst.wDisplayAmount = _tmpIOUSplitLst.wDisplayAmount + Math.Floor(_TtlIOUAmount * (_OutStandingAmountHKD / _TtlIOUAmountHKD));
                        } else {
                            IOUSplitLst.Add(new IOUSplitModel() {
                                wAgentCodeIn = _wCreditAgentCodeIn,
                                wAgentCode_Display = _wCreditAgentCode_Display,
                                wAgentCName = _wCreditAgentCName,
                                wDisplayAmount = _finalAmount,
                                wAmount = _finalAmount,
                                wPendingAmount = _finalAmount,
                                //wDisplayAmount = Math.Floor(_TtlIOUAmount * (_OutStandingAmountHKD / _TtlIOUAmountHKD)),
                                //wAmount = Math.Floor(_TtlIOUAmount * (_OutStandingAmountHKD / _TtlIOUAmountHKD)),
                                //wPendingAmount = Math.Floor(_TtlIOUAmount * (_OutStandingAmountHKD / _TtlIOUAmountHKD)),
                                wRollSource = _wRollSource,
                                wContractNo = _wContractNo
                            });
                        }
                    }

                    #endregion IOU
                } else if (new MarkerType[] { MarkerType.CH, MarkerType.Y, MarkerType.F }.Contains(PageMarkerType)) {

                    #region CH

                    if (IOUConTractNoResult.Where(q => q.wLvlAgentCodeIn == UcAgentVM.wAgentCodeIn).Count() > 0) {
                        _wContractNo = IOUConTractNoResult.Where(q => q.wLvlAgentCodeIn == UcAgentVM.wAgentCodeIn).FirstOrDefault().wAgentIOUContractNo;
                    }

                    IOUSplitLst.Add(new IOUSplitModel() {
                        wAgentCodeIn = UcAgentVM.wAgentCodeIn,
                        wAgentCode_Display = UcAgentVM.AgentData.wAgentCode_Display,
                        wAgentCName = UcAgentVM.AgentData.wCName,
                        wDisplayAmount = UcAmountVM.wAmount,
                        wAmount = UcAmountVM.wAmount,
                        wPendingAmount = UcAmountVM.wAmount,
                        wRollSource = "IOU",
                        wContractNo = _wContractNo
                    });

                    #endregion CH
                } else if (1 == 2) /* 2016-0815 改為全部出自己IOU */{

                    #region 海外 | 營運

                    for (int i = _startAgentLv; i > 2; i--) {
                        _AgentSummaryCredit = AgentSummaryCredit.Where(q => q.wAgentLevel == i).FirstOrDefault();
                        _wCreditAgentCodeIn = _AgentSummaryCredit.wAgentCodeIn;
                        _wCreditAgentCode_Display = _AgentSummaryCredit.wAgentCode_Display;
                        _OutStandingAmountHKD = _TtlIOUAmountHKD - _tmpTTLIOUAmountHKD;
                        _wContractNo = "";

                        decimal _FY_Bal = PageMarkerType == MarkerType.Y ? _AgentSummaryCredit.wRealOutstanding_Y_Bal : _AgentSummaryCredit.wRealOutstanding_F_Bal;

                        //如果股本細過 0 即為爆數, 咁只會用海外額
                        if (_AgentSummaryCredit.wRealOutstanding_CAP_Bal
                            + _AgentSummaryCredit.wRealOutstanding_MASTER_Bal
                            + _AgentSummaryCredit.wRealOutstanding_MTHINT_Bal
                            + _AgentSummaryCredit.wRealOutstanding_CREDIT_Bal
                            < 0) {
                            _Bal = _FY_Bal;
                        } else {
                            //其他額只加正數, 因為負數會比之後額扣掉
                            _Bal = _AgentSummaryCredit.wRealOutstanding_CAP_Bal +
                                (_AgentSummaryCredit.wRealOutstanding_MASTER_Bal > 0 ? _AgentSummaryCredit.wRealOutstanding_MASTER_Bal : 0) +
                                (_AgentSummaryCredit.wRealOutstanding_MTHINT_Bal > 0 ? _AgentSummaryCredit.wRealOutstanding_MTHINT_Bal : 0) +
                                (_AgentSummaryCredit.wRealOutstanding_CREDIT_Bal > 0 ? _AgentSummaryCredit.wRealOutstanding_CREDIT_Bal : 0) +
                                (_AgentSummaryCredit.wRealOutstanding_IO_Bal > 0 && (_AgentSummaryCredit.wURemark == "CIOU" || _AgentSummaryCredit.wIsDirectCreditAcc == 'Y') ? _AgentSummaryCredit.wRealOutstanding_IO_Bal : 0) +
                                _FY_Bal;
                        }

                        if (_OutStandingAmountHKD > 0 && _Bal > 0) {
                            _tmpIOUAmountHKD = _Bal >= _OutStandingAmountHKD ? _OutStandingAmountHKD : _Bal;
                            Cal_RealAmount(_TtlIOUAmount, _TtlIOUAmountHKD, _Bal, _tmpIOUAmountHKD, _tmpTTLIOUAmountHKD, out _wRealAmount, out _tmpTTLIOUAmountHKD, out _OutStandingAmountHKD);

                            if (IOUConTractNoResult.Where(q => q.wLvlAgentCodeIn == _wCreditAgentCodeIn).Count() > 0) {
                                _wContractNo = IOUConTractNoResult.Where(q => q.wLvlAgentCodeIn == _wCreditAgentCodeIn).FirstOrDefault().wAgentIOUContractNo;
                            }
                            if (_wRealAmount > 0) {
                                IOUSplitLst.Add(new IOUSplitModel() {
                                    wAgentCodeIn = _wCreditAgentCodeIn,
                                    wAgentCode_Display = _wCreditAgentCode_Display,
                                    wAgentCName = _wCreditAgentCName,
                                    wDisplayAmount = _wRealAmount,
                                    wAmount = _wRealAmount,
                                    wPendingAmount = _wRealAmount,
                                    wRollSource = "IOU",
                                    wContractNo = _wContractNo
                                });
                            }
                        }
                    }

                    //最後一層 如果乜都冇出第三層IOU
                    if (_OutStandingAmountHKD > 0) {
                        _Over = true;
                        _AgentSummaryCredit = AgentSummaryCredit.Where(q => q.wAgentLevel == 3).FirstOrDefault();
                        _wCreditAgentCodeIn = _AgentSummaryCredit.wAgentCodeIn;
                        _wCreditAgentCode_Display = _AgentSummaryCredit.wAgentCode_Display;

                        _wRollSource = "CIO";

                        if (IOUConTractNoResult.Where(q => q.wLvlAgentCodeIn == _wCreditAgentCodeIn).Count() > 0) {
                            _wContractNo = IOUConTractNoResult.Where(q => q.wLvlAgentCodeIn == _wCreditAgentCodeIn).FirstOrDefault().wAgentIOUContractNo;
                        }

                        _finalAmount = _TtlIOUAmount - IOUSplitLst.Sum(s => s.wAmount);

                        IOUSplitLst.Add(new IOUSplitModel() {
                            wAgentCodeIn = _wCreditAgentCodeIn,
                            wAgentCode_Display = _wCreditAgentCode_Display,
                            wAgentCName = _wCreditAgentCName,
                            wDisplayAmount = _finalAmount,
                            wAmount = _finalAmount,
                            wPendingAmount = _finalAmount,

                            //wDisplayAmount = Math.Floor(_TtlIOUAmount * (_OutStandingAmountHKD / _TtlIOUAmountHKD)),
                            //wAmount = Math.Floor(_TtlIOUAmount * (_OutStandingAmountHKD / _TtlIOUAmountHKD)),
                            //wPendingAmount = Math.Floor(_TtlIOUAmount * (_OutStandingAmountHKD / _TtlIOUAmountHKD)),
                            wRollSource = _wRollSource,
                            wContractNo = _wContractNo
                        });
                    }

                    #endregion 海外 | 營運
                }

                //foreach (var item in IOUSplitLst) {
                //    item.wTranType = RollSource.Options_RollSource_All.Where(q => q.Key == item.wRollSource).FirstOrDefault().wTranType;
                //    item.wMaxIOUHoldAmt = wTTLMaxIOUHoldAmt * item.wPendingAmount / UcAmountVM.wAmount;
                //}

                if (_Over) {
                    ShowDialogMessage(Lang.msgOverCredit, DialogType.Warning);
                }


                if (!IsCalled && LoginInfo.wIOUCallingList_RowID == 0) {
                    UcMarkerCallingListVM.CallingList = new ObservableCollection<Base.Model.IOUCallingListModel>();
                    ObservableCollection<Base.Model.IOUCallingListModel> _CallingList = new ObservableCollection<Base.Model.IOUCallingListModel>();
                    if (LoginInfo.wIOUCallingList_RowID == 0) {

                        foreach (var item in IOUSplitLst.Where(x => !string.IsNullOrEmpty(x.wAgentCodeIn) && x.wAgentCodeIn != LoginInfo.wIOUCallingList_AgentCodeIn)) {
                            if (!_CallingList.Where(x => x.wAgentCodeIn == item.wAgentCodeIn).Any()) {
                                _CallingList.Add(new Base.Model.IOUCallingListModel() {
                                    RowID = 0,
                                    wAgentCodeIn = item.wAgentCodeIn,
                                    wAgentCode_Display = item.wAgentCode_Display,
                                    wAgentCName = item.wAgentCName,
                                    wKey = "",
                                    wStatus = "",
                                    IsCalled = false,
                                    wCurrCode = UcAmountVM.wCurrCode,
                                    wAmount = UcAmountVM.wAmount,
                                    wType = "AGENT",
                                    wGuid = ""

                                });
                            }
                        }
                    }

                    //1. 市場部線的第三層/直接授信 -->出碼時爆額/過期數大於股本加月息減凍結 / M大數(已簽額+營運未結算)大於股本加月息減凍結有過期 需打市場部, +853 6300 9911
                    //2. 非市場部線的第三層/直接授信 -->出碼時爆額/過期數大於股本加月息減凍結 / M大數(已簽額+營運未結算)大於股本加月息減凍結有過期 需打給信貸部. 熱線1: 62539191 / 熱線1: WINNIE : 62777555
                    bool _CallMD = false;
                    bool _CallCredit = false;

                    foreach (var item in IOUSplitLst) {
                        _AgentSummaryCredit = AgentSummaryCredit.Where(q => q.wAgentCodeIn == item.wAgentCodeIn).FirstOrDefault();

                        if (_AgentSummaryCredit.wIsDirectCreditAcc == 'Y') {
                            if (_Over || (_AgentSummaryCredit.wRealOutstanding_OD_Sum > _AgentSummaryCredit.wCapitalAmt + _AgentSummaryCredit.wMthInterestAmt + _AgentSummaryCredit.wFreezeAmt)
                                || ((_AgentSummaryCredit.wRealOutstanding_Sum + _AgentSummaryCredit.wOutstanding_F_NSettle > _AgentSummaryCredit.wCapitalAmt + _AgentSummaryCredit.wMthInterestAmt + _AgentSummaryCredit.wFreezeAmt)
                                && _AgentSummaryCredit.wRealOutstanding_OD_Sum > 0)) {
                                _CallMD = LoginInfo.wIsMDAgent == "Y";
                                _CallCredit = LoginInfo.wIsMDAgent == "N";
                            }
                        }
                    }

                    //2400-0800 如果要CALL 信貸部轉為CALL 市場
                    TimeSpan start = new TimeSpan(00, 0, 0);
                    TimeSpan end = new TimeSpan(08, 0, 0);
                    TimeSpan now = DateTime.UtcNow.AddHours(8).TimeOfDay;
                    if (_CallCredit && start <= now && now <= end) {
                        _CallCredit = false;
                        _CallMD = true;
                    }

                    if (_CallMD) {

                        var _TelList = SysInfo.mSysTable.Where(x => x.wItemCode == "MAKER_IVR_MD_TEL" && x.wType == "SYS").Select(s => s.wValue);


                        string[] _TelStr = _TelList.FirstOrDefault().Split(':');

                        _CallingList.Add(new Base.Model.IOUCallingListModel() {
                            RowID = 0,
                            wAgentCodeIn = "DEVELOP",
                            wAgentCode_Display = "",
                            wAgentCName = _TelStr[0],
                            wKey = "",
                            wStatus = "",
                            IsCalled = false,
                            wCurrCode = UcAmountVM.wCurrCode,
                            wAmount = UcAmountVM.wAmount,
                            wType = "DEPT",
                            wDeptCode = "DEVELOP",
                            wGuid = ""

                        });

                    }

                    if (_CallCredit) {

                        var _TelList = SysInfo.mSysTable.Where(x => x.wItemCode == "MAKER_IVR_CREDIT_TEL" && x.wType == "SYS").Select(s => s.wValue);


                        string[] _TelStr = _TelList.FirstOrDefault().Split(':');

                        _CallingList.Add(new Base.Model.IOUCallingListModel() {
                            RowID = 0,
                            wAgentCodeIn = "CREDIT",
                            wAgentCode_Display = "",
                            wAgentCName = _TelStr[0],
                            wKey = "",
                            wStatus = "",
                            IsCalled = false,
                            wCurrCode = UcAmountVM.wCurrCode,
                            wAmount = UcAmountVM.wAmount,
                            wType = "DEPT",
                            wDeptCode = "CREDIT",
                            wGuid = ""

                        });

                    }




                    UcMarkerCallingListVM.CallingList = _CallingList;
                }
            }
            // Cal_IOUSource();
            /// UpdateCreditDay("");
            //}
        }




        private void Cal_RealAmount(decimal pTtlIOUAmount, decimal pTtlIOUAmountHKD, decimal pBal, decimal ptmpIOUAmountHKD, decimal ptmpTTLIOUAmountHKD, out decimal oRealAmount, out decimal otmpTTLIOUAmountHKD, out decimal oOutStandingAmountHKD) {
            oRealAmount = pTtlIOUAmount * (ptmpIOUAmountHKD / pTtlIOUAmountHKD);
            oRealAmount = Math.Round(oRealAmount);
            //oRealAmount = Math.Floor(oRealAmount / 10000) * 10000;

            // 如果有餘額需要+1萬
            if (ptmpTTLIOUAmountHKD + (pTtlIOUAmountHKD * ((oRealAmount + 10000) / pTtlIOUAmount)) <= pTtlIOUAmountHKD
                && (pTtlIOUAmountHKD * ((oRealAmount + 10000) / pTtlIOUAmount)) <= pBal) {
                oRealAmount = oRealAmount + 10000;
            }

            //如果 剩餘扣數額 > 0 需 CUT 致萬位
            if (pTtlIOUAmountHKD - (ptmpTTLIOUAmountHKD + (pTtlIOUAmountHKD * (oRealAmount / pTtlIOUAmount))) > 0) {
                oRealAmount = Math.Floor(oRealAmount / 10000) * 10000;
            }

            ptmpIOUAmountHKD = pTtlIOUAmountHKD * (oRealAmount / pTtlIOUAmount);

            otmpTTLIOUAmountHKD = ptmpTTLIOUAmountHKD + ptmpIOUAmountHKD;
            oOutStandingAmountHKD = pTtlIOUAmountHKD - otmpTTLIOUAmountHKD;
        }

        private void CreatePageMarkerDtl() {



            //CreatePage("RollsMary.Marker.dll", "RollsMary.Marker.View.MarkerDtlV2View", "MARKERIVR",
            //    new ModelBase() {
            //        bAgentCodeIn = this.UcAgentVM.wAgentCodeIn, bData = this.UcMarkerCallingListVM.CallingList,
            //        bFunctionCd = "MARKERIVR", bActionType = ActionType.INSERT, bPageActionType = ActionType.INSERT,
            //        bMsg = UcAmountVM.wCurrCode.ToString() + ";" + UcAmountVM.wAmount.ToString()
            //    },
            //    ActionType.INSERT);
            //PopupClose(true);

            CreatePopup("RollsMary.Marker.dll", "RollsMary.Marker.View.MarkerDtlV2View", "",
                new ModelBase() {
                    bAgentCodeIn = this.UcAgentVM.wAgentCodeIn, bData = this.UcMarkerCallingListVM.CallingList,
                    bFunctionCd = "MARKERIVR", bActionType = ActionType.INSERT, bPageActionType = ActionType.INSERT,
                    bMsg = UcAmountVM.wCurrCode.ToString() + ";" + UcAmountVM.wAmount.ToString()
                }, true, ActionType.INSERT, true, false

                );
        }

        private void __UcMarkerCallingListVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {

            if (e.PropertyName == "IsCalled") {
                this.IsCalled = this.UcMarkerCallingListVM.IsCalled;
                IsEnable = !IsCalled;
            } else if (e.PropertyName == "Currcode")
                this.UcAmountVM.wCurrCode = this.UcMarkerCallingListVM.Currcode;
            else if (e.PropertyName == "Amount")
                this.UcAmountVM.wAmount = this.UcMarkerCallingListVM.Amount;




        }

        private void OnUnlockCommand() {

            LoginInfo.wIOUCallingList_AgentCodeIn = "";
            LoginInfo.wIOUCallingList_RowID = 0;
            IsCalled = false;
            UcAmountVM.wCurrCode = "";
            UcAmountVM.wAmount = 0;
            UcMarkerCallingListVM.CallingList = new ObservableCollection<Base.Model.IOUCallingListModel>();
            IsEnable = true;

        }


        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {


            base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);
        }


    }



}