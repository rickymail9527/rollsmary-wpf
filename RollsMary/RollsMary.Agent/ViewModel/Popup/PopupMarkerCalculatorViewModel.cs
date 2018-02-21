using RollsMary.Agent.Model;
using RollsMary.Agent.Service;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;
using System.Windows.Controls;

namespace RollsMary.Agent.ViewModel.Popup {

    public class PopupMarkerCalculatorViewModel : ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            if (__UcAgentVM != null) {
                __UcAgentVM.PropertyChanged -= _UcAgentVM_PropertyChanged;
                __UcAgentVM.Cleanup();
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

        #region Getter && Setter
        private string __HeaderText = Lang.typeMarkerDtlV2_Core;
        public string HeaderText { get { return __HeaderText; } set { Set(() => HeaderText, ref __HeaderText, value); } }

        private UcAgentViewModel __UcAgentVM;

        public UcAgentViewModel UcAgentVM {
            get {
                if (__UcAgentVM == null) {
                    __UcAgentVM = new UcAgentViewModel(this.FunctionCd) { VisAgentCodeText = Visibility.Collapsed };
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

        public bool IsRateTypeEnable { get { return IsEnabled && (!new string[] { "macau", "philippines", "manila" }.Contains(LoginInfo.wLocation)); } }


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
            if (IsEnabled) {
                switch (e.PropertyName) {
                    case "wCurrCode":
                        Cal_wHoldStoreRate();

                        if (AmountTrigger) {
                            AmountTrigger = false;
                            UcAmountVM_Hold.wAmount = UcAmountVM.wAmount * wHoldStoreRate;
                            AmountTrigger = true;
                        }

                        // LoadIOUCreditSummary();
                        //Cal_RollSource();

                        break;

                    case "wAmount":
                        Cal_wHoldStoreRate();

                        if (AmountTrigger) {
                            AmountTrigger = false;
                            UcAmountVM_Hold.wAmount = UcAmountVM.wAmount * wHoldStoreRate;
                            AmountTrigger = true;
                        }

                        // Cal_RollSource();
                        break;

                    default:
                        break;
                }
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
                        HeaderText = Lang.typeMarkerDtlV2_Core;
                        FunctionCd = ViewModelCode.MARKERDTLV2;
                        wIOUType = "IOU";
                        break;

                    case MarkerType.Y:
                        HeaderText = string.Format("{0} - {1}", Lang.typeMarkerDtlV2_Core, Lang.global_optCashType_O);
                        FunctionCd = ViewModelCode.MARKERDTLV2_Y;
                        wIOUType = "Y";
                        break;

                    case MarkerType.F:
                        HeaderText = string.Format("{0} - {1}", Lang.typeMarkerDtlV2_Core, Lang.global_optCashType_F);
                        FunctionCd = ViewModelCode.MARKERDTLV2_F;
                        wIOUType = "F";
                        break;

                    case MarkerType.CH:
                        HeaderText = string.Format("{0} - {1}", Lang.typeMarkerDtlV2_Core, Lang.global_optCashType_CH);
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




        private string __SourceHideColumns = "";

        public string SourceHideColumns {
            get { return __SourceHideColumns; }
            set { Set(() => SourceHideColumns, ref __SourceHideColumns, value); }
        }

        private bool __IsReturnRecord = false;

        public bool IsReturnRecord {
            get { return __IsReturnRecord; }
            set {
                Set(() => IsReturnRecord, ref __IsReturnRecord, value);

                if (value) {
                    SourceHideColumns = "6";
                } else {
                    SourceHideColumns = "5";
                }

                UcAmountVM.wTxtAmount = txtAmount;
                RaisePropertyChanged("txtDate");
                RaisePropertyChanged("txtBorrower");
                RaisePropertyChanged("txtAmount");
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
            Base.BaseService.GetAgentSummaryCredit_UpLvl_V3Rp _rp = await GetAgentSummaryCredit_UpLvl_V3Async(new Base.BaseService.GetAgentSummaryCredit_UpLvl_Dtl_V3Rt() { pAgentCodeIn = pAgentCodeIn, pIsUpAgent = 'Y', pCreditType = 'A', pCurrCode = "HKD" });

            if (_rp.msg == "OK") {
                MarkerCreditTabItem = new ObservableCollection<TabItem>();
                foreach (var item in _rp.wLst) {
                    MarkerCreditTabItem.Add(new TabItem() { Header = item.wAgentCode_Display, Content = item });
                }

                if (MarkerCreditTabItem.Count > 0) {
                    MarkerCreditTabSelectedItem = MarkerCreditTabItem.FirstOrDefault();
                }

                //AgentSummaryCredit = new ObservableCollection<GetAgentSummaryCredit_UpLvl_V3Result>(_rp.wLst.Where(q => q.wAgentLevel >= 2));

                //======================================================================

            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
            }
        }


        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {


            base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);
        }
    }
}