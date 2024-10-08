using GalaSoft.MvvmLight.Command;
using GalaSoft.MvvmLight.Messaging;
using RollsMary.Base.BaseService;
using RollsMary.Base.Model;
using RollsMary.Base.View.Popup;
using RollsMary.Base.ViewModel.Popup;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Marker.MarkerService;
using RollsMary.Marker.Model;
using RollsMary.Marker.Service;
using RollsMary.Marker.View;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Helper.Converters;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.ComponentModel;
using System.Linq;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Data;
using System.Windows.Input;

namespace RollsMary.Marker.ViewModel {
    /*
     SP未加wcf list:
    spq.GetAgentAuthByCodeIn
    spq.GetIOUBonusStatus
    spq.GetIOUCreditSummary
    spq.GetCapitalTranFreezeDtl_Amount_ByRefNoIOUType
    spq.GetAgentIOUContractNoList
    spq.GetAgentSummary_UpLvInfo
    spq.GetIOUTran_Count_WithSameRefNo
     */

    //
    public class MarkerDtlV2ViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            if (__UcCompanyVM != null) {
                __UcCompanyVM.PropertyChanged -= __UcCompanyVM_PropertyChanged;
                __UcCompanyVM.Cleanup();
            }
            if (__UcAgentVM != null) {
                __UcAgentVM.PropertyChanged -= _UcAgentVM_PropertyChanged;
                __UcAgentVM.Cleanup();
            }
            if (__UcAgentVM_Rolling != null) {
                __UcAgentVM_Rolling.Cleanup();
            }
            if (__ucCustomerVM != null) {
                __ucCustomerVM.PropertyChanged -= __ucCustomerVM_PropertyChanged;
                __ucCustomerVM.Cleanup();
            }
            if (__UcAmountVM != null) {
                __UcAmountVM.PropertyChanged -= _UcAmountVM_PropertyChanged;
                __UcAmountVM.Cleanup();
            }
            if (__UcAmountVM_Hold != null) {
                __UcAmountVM_Hold.Cleanup();
            }
            if (__UcDateVM != null) {
                __UcDateVM.Cleanup();
            }
            if (__UcDateVM_CheckOut != null) {
                __UcDateVM_CheckOut.Cleanup();
            }
            if (__UcDateVM_Cage != null) {
                __UcDateVM_Cage.Cleanup();
            }
            if (_ucPhotoVM != null) {
                _ucPhotoVM.Cleanup();
            }
            if (_UcCompAllStatusVM != null) {
                _UcCompAllStatusVM.PropertyChanged -= _UcCompAllStatusVM_PropertyChanged;
                _UcCompAllStatusVM.Cleanup();
            }

            if (__UcMarkerCallingListVM != null) {
                __UcMarkerCallingListVM.Cleanup();
            }


            _bwForCheckBlackList.Dispose();
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<MarkerDtlV2ViewModel>(TypeKey);
        }


        #region "private properties"

        private IMarkerRepository __repository;

        ///// <summary>
        ///// 如果保存Marker正常，但保存圖片失敗，並且Marker沒有返回RowID，則下次Save時僅更新Photo
        ///// </summary>
        private bool __isOnlyUpdatePhoto = false;

        private List<GetAgentAuthByCodeInResult> __AuthLst = new List<GetAgentAuthByCodeInResult>();

        private string __wYear = string.Empty;
        private string __wMonth = string.Empty;

        private bool __CheckTtlField = true;
        private bool __AmountTrigger = true; //for hold amount VS Marker amount
        private bool AmountTrigger { get { return !__SkipAmountTrigger && __AmountTrigger; } set { Set(() => AmountTrigger, ref __AmountTrigger, value); } }
        private bool __SkipAmountTrigger = false; //for Flow call and skip AmountTrigger
        private bool __LoadDataTrigger = true;

        private long __IVRActionVerifyRequestDtlRid; //OP#19745 加GUID 到LOG (eIVRActionVerifyRequestDtl.wTranGuid)
        private bool __isFromIVRAction = false;
        private BackgroundWorker _bwForCheckBlackList = new BackgroundWorker();
        private string _CheckedCustomer = "";//當前已check黑名單客戶

        //用於記錄Hit中的黑名單
        private List<BlackListMatchModel> __blackListMatchList = new List<BlackListMatchModel>();
        #endregion "private properties"

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.MARKERDTLV2;
            base.Set_ViewModel();
        }

        public MarkerDtlV2ViewModel(IMarkerRepository pRepository) {
            __repository = pRepository;

            AutoGenCommand = new RelayCommand(Cal_RollSource);
            AddIOUSplitCommand = new RelayCommand(Add_IOUSplit);
            DelIOUSplitCommand = new RelayCommand<object>((param) => Del_IOUSplit((IOUSplitModel)param));
            EditCreditDayRateCommand = new RelayCommand(OnEditCreditDayRateCommand);
            ReturnCommand = new RelayCommand(OnReturnCommand);
            AgentCreditPopupCommand = new RelayCommand<AgentCreditModel>(OnAgentCreditPopupCommand);
            DeleteReturnCommand = new RelayCommand<object>((param) => Del_Return(param));
        }

        #region Command

        public RelayCommand AutoGenCommand { get; set; }
        public ICommand AddIOUSplitCommand { get; set; }
        public ICommand DelIOUSplitCommand { get; set; }

        private ICommand __OnPopupCapital_FreezeSourceCommand;
        public ICommand OnPopupCapital_FreezeSourceCommand {
            get {
                if (__OnPopupCapital_FreezeSourceCommand == null) {
                    __OnPopupCapital_FreezeSourceCommand = new RelayCommand(() => OnPopCapital_FreezeSource());
                }
                return __OnPopupCapital_FreezeSourceCommand;
            }
        }

        public RelayCommand EditCreditDayRateCommand { get; set; }
        public RelayCommand ReturnCommand { get; set; }
        public RelayCommand<AgentCreditModel> AgentCreditPopupCommand { get; set; }

        public RelayCommand<Object> DeleteReturnCommand { get; set; }

        private ICommand _PopPageCommand;

        public ICommand PopPageCommand {
            get {
                if (_PopPageCommand == null) {
                    _PopPageCommand = new RelayCommand<object>((param) => Pop_Page(param));
                }
                return _PopPageCommand;
            }
        }

        private RelayCommand __centroidPersonCheckCommand;

        public RelayCommand CentroidPersonCheckCommand {
            get {
                if (__centroidPersonCheckCommand == null)
                    __centroidPersonCheckCommand = new RelayCommand(OnCentroidPersonCheckCommand);
                return __centroidPersonCheckCommand;
            }
        }

        #endregion Command

        #region Binding
        private long __wRequestRID;
        public long wRequestRID { get { return __wRequestRID; } set { Set(() => wRequestRID, ref __wRequestRID, value); } }

        private string __wMTBBatchGuid;
        public string wMTBBatchGuid { get { return __wMTBBatchGuid; } set { Set(() => wMTBBatchGuid, ref __wMTBBatchGuid, value); } }

        private decimal __wMTBRatio;
        public decimal wMTBRatio { get { return __wMTBRatio; } set { Set(() => wMTBRatio, ref __wMTBRatio, value); } }

        private string __wPropsChipAgentCodeIn;
        public string wPropsChipAgentCodeIn { get { return __wPropsChipAgentCodeIn; } set { Set(() => wPropsChipAgentCodeIn, ref __wPropsChipAgentCodeIn, value); } }

        private string __wRollingBatchGuid;
        public string wRollingBatchGuid { get { return __wRollingBatchGuid; } set { Set(() => wRollingBatchGuid, ref __wRollingBatchGuid, value); } }

        private string __wRollingCentreRefNo;
        public string wRollingCentreRefNo { get { return __wRollingCentreRefNo; } set { Set(() => wRollingCentreRefNo, ref __wRollingCentreRefNo, value); } }

        private string __wRollingCentrePlayType;
        public string wRollingCentrePlayType { get { return __wRollingCentrePlayType; } set { Set(() => wRollingCentrePlayType, ref __wRollingCentrePlayType, value); } }

        private string __wRollingAgentCodeIn;
        public string wRollingAgentCodeIn { get { return __wRollingAgentCodeIn; } set { Set(() => wRollingAgentCodeIn, ref __wRollingAgentCodeIn, value); } }

        private TransferRollingModel __RollingDtl;
        public TransferRollingModel RollingDtl { get { return __RollingDtl; } set { Set(() => RollingDtl, ref __RollingDtl, value); } }


        private string __HeaderText = Lang.typeMarkerDtlV2_Core;
        public string HeaderText { get { return __HeaderText; } set { Set(() => HeaderText, ref __HeaderText, value); } }

        private string __sunCityline = "Y";

        public string sunCityline {
            get { return __sunCityline; }
            set {
                Set(() => sunCityline, ref __sunCityline, value);
                RaisePropertyChanged("Vis_IOUContractNotxt");
                RaisePropertyChanged("Vis_IOUContractNo");
                RaisePropertyChanged("Vis_IOUCashContractNo");
            }
        }

        private bool __isIOURefNo_AutoGen = true;
        public bool isIOURefNo_AutoGen { get { return __isIOURefNo_AutoGen; } set { Set(() => isIOURefNo_AutoGen, ref __isIOURefNo_AutoGen, value); RaisePropertyChanged("ReadOnly_RefNo"); } }
        public string isEnableCashContractNo { get { return SysInfo.GetLoginInfoSysParam("IS_ENABLE_CASHCONTRACTNO"); } }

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
                //OP#38950 綜合借貸 顯示個人借貸利息到期日
                RaisePropertyChanged("Vis_PenaltyCHExpiryDate");
            }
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

                    case "HOLD_MAXIOU":
                        IOUSourceOptList = new ObservableCollection<RollSourceModel>(RollSource.Options_RollSource);
                        break;

                    case "POKER":
                        IOUSourceOptList = new ObservableCollection<RollSourceModel>(RollSource.Options_RollSource_Poker);
                        break;

                    case "POKERPROS":
                        IOUSourceOptList = new ObservableCollection<RollSourceModel>(RollSource.Options_RollSource_Poker);
                        break;
                    case "TIMELY":
                        IOUSourceOptList = new ObservableCollection<RollSourceModel>(RollSource.Options_RollSource_Timely);
                        break;
                }

                //UcAgentVM.Reset();
                //UcAgentVM_Rolling.Reset();

                wTTLMaxIOUHoldAmt = 0;
                UcAmountVM.wAmount = 0;
                UcAmountVM_Hold.wAmount = 0;

                Cal_RollSource();
                RaisePropertyChanged("Vis_HoldStoreAmt");
                RaisePropertyChanged("Vis_MaxIOUHoldAmt");
                RaisePropertyChanged("Vis_TTLMaxIOUHoldAmt");
                RaisePropertyChanged("Vis_HoldYearMth");
                RaisePropertyChanged("Vis_APPRefNo");

            }
        }

        private string __IsVisCentroid;

        public string isVisCentroid { get { return SysInfo.GetLoginInfoSysParam("IS_VIS_CENTROID", ""); } }

        private GetIOUTran_ByRowIDResult __IOUTranResult;

        public GetIOUTran_ByRowIDResult IOUTranResult {
            get { return __IOUTranResult; }
            set { Set(() => IOUTranResult, ref __IOUTranResult, value); }
        }

        private GetSpecialIOUTran_ByRowIdResult __SPIOUTranResult;

        public GetSpecialIOUTran_ByRowIdResult SPIOUTranResult {
            get { return __SPIOUTranResult; }
            set { Set(() => SPIOUTranResult, ref __SPIOUTranResult, value); }
        }

        private ObservableCollection<GetAgentSummaryCredit_UpLvl_V3Result> __AgentSummaryCredit;

        public ObservableCollection<GetAgentSummaryCredit_UpLvl_V3Result> AgentSummaryCredit {
            get { return __AgentSummaryCredit; }
            set {
                Set(() => AgentSummaryCredit, ref __AgentSummaryCredit, value);

                if (value != null && IsPageActionNew) {
                    List<Option> _rtn = new List<Option>();

                    foreach (var item in AgentSummaryCredit.Where(q => q.wAgentLevel >= 3)) {
                        _rtn.Add(new Option() { Key = item.wAgentCodeIn, Title = item.wAgentCode_Display });
                    }

                    AgentLst = _rtn;
                }

                Cal_RollSource();
            }
        }

        private ObservableCollection<AgentCreditModel> __AgentCreditLstResult;

        public ObservableCollection<AgentCreditModel> AgentCreditLstResult {
            get { return __AgentCreditLstResult; }
            set {
                Set(() => AgentCreditLstResult, ref __AgentCreditLstResult, value);
            }
        }

        private ObservableCollection<GetAgentChipSummary_AmountByCurrCodeResult> __AgentChipSummary_AmountByCurrCodeResult;

        public ObservableCollection<GetAgentChipSummary_AmountByCurrCodeResult> AgentChipSummary_AmountByCurrCodeResult {
            get { return __AgentChipSummary_AmountByCurrCodeResult; }
            set { Set(() => AgentChipSummary_AmountByCurrCodeResult, ref __AgentChipSummary_AmountByCurrCodeResult, value); }
        }

        private ObservableCollection<GetIOUTran_Return_MarkerDtlResult> __IOUTranReturnLstResult;

        public ObservableCollection<GetIOUTran_Return_MarkerDtlResult> IOUTranReturnLstResult {
            get { return __IOUTranReturnLstResult; }
            set { Set(() => IOUTranReturnLstResult, ref __IOUTranReturnLstResult, value); }
        }

        private ObservableCollection<GetSpecialIOUTranByCage_ReturnResult> __SPIOUTranReturnLstResult;

        public ObservableCollection<GetSpecialIOUTranByCage_ReturnResult> SPIOUTranReturnLstResult {
            get { return __SPIOUTranReturnLstResult; }
            set { Set(() => SPIOUTranReturnLstResult, ref __SPIOUTranReturnLstResult, value); }
        }

        private ObservableCollection<GetAgentIOUContractNoListResult> __AgentConTractNoLstResult;

        public ObservableCollection<GetAgentIOUContractNoListResult> AgentConTractNoLstResult {
            get { return __AgentConTractNoLstResult; }
            set {
                Set(() => AgentConTractNoLstResult, ref __AgentConTractNoLstResult, value);

                //var _qContract = AgentConTractNoLstResult.Where(q => q.wAgentIOUContractNo == IOUTranResult.wIOUContractNo);
                //if (_qContract.Any()) {
                //    SelectedAgentIOUContractNoItem = _qContract.FirstOrDefault();
                //}
            }
        }

        private GetAgentIOUContractNoListResult __SelectedAgentIOUContractNoItem;

        public GetAgentIOUContractNoListResult SelectedAgentIOUContractNoItem {
            get { return __SelectedAgentIOUContractNoItem; }
            set {
                Set(() => SelectedAgentIOUContractNoItem, ref __SelectedAgentIOUContractNoItem, value);
                //if (value != null) {
                //    IOUTranResult.wIOUContractNo = value.wAgentIOUContractNo;
                //    IOUTranResult.wIOUContractNoAgentCodeIn = value.wLvlAgentCodeIn;
                //}
            }
        }

        private string __SelectedAgentIOUContractNo;

        public string SelectedAgentIOUContractNo {
            get { return __SelectedAgentIOUContractNo; }
            set {
                Set(() => SelectedAgentIOUContractNo, ref __SelectedAgentIOUContractNo, value);
                if (AgentConTractNoLstResult.Where(q => q.wAgentIOUContractNo == SelectedAgentIOUContractNo).Any()) {
                    SelectedAgentIOUContractNoItem = AgentConTractNoLstResult.Where(q => q.wAgentIOUContractNo == SelectedAgentIOUContractNo).FirstOrDefault();
                }
            }
        }

        private ObservableCollection<GetIOUContractNoResult> __IOUConTractNoResult = new ObservableCollection<GetIOUContractNoResult>();

        public ObservableCollection<GetIOUContractNoResult> IOUConTractNoResult {
            get { return __IOUConTractNoResult; }
            set {
                Set(() => IOUConTractNoResult, ref __IOUConTractNoResult, value);
            }
        }

        public List<Option> ForeignGameSiteList { get { return Func.Get_ValueSource("F_GAMESITE", false); } }

        private UcCompanyViewModel __UcCompanyVM;

        public UcCompanyViewModel UcCompanyVM {
            get {
                //Load when using control
                if (__UcCompanyVM == null) {
                    __UcCompanyVM = new UcCompanyViewModel() {
                        IsShowAllCompany = false,
                        IsShowLocation = false,
                        IsShowCurrCode = false,
                        IsShowComp = false,
                        IsShowAllLocation = false,
                        IsShowDropDownComp = true,
                        VisCompText = Visibility.Collapsed
                    };
                    __UcCompanyVM.wCurrCode = LoginInfo.wCurrCode;
                    __UcCompanyVM.PropertyChanged += __UcCompanyVM_PropertyChanged;
                }
                return __UcCompanyVM;
            }
        }

        private void __UcCompanyVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "wCageCodeIn") {
                if (UcCompanyVM.wCageCodeIn != LoginInfo.wCageCodeIn) {
                    Set_CommandEnable(CommandLst.SaveCommand, false);
                    Set_CommandEnable(CommandLst.SavePrintCommand, false);
                    Set_CommandEnable(CommandLst.DelCommand, false);
                    Set_CommandEnable(CommandLst.SMSCommand, false);
                    Set_CommandEnable(CommandLst.PrintCommand, false);
                }
            }
        }

        private string __wSite;
        public string wSite { get { return __wSite; } set { Set(() => wSite, ref __wSite, value); } }

        private string __wBetLocation;
        public string wBetLocation { get { return __wBetLocation; } set { Set(() => wBetLocation, ref __wBetLocation, value); } }

        private UcCompanyViewModel _UcCompAllStatusVM;

        public UcCompanyViewModel UcCompAllStatusVM {
            get {
                if (_UcCompAllStatusVM == null) {
                    _UcCompAllStatusVM = new UcCompanyViewModel();
                    _UcCompAllStatusVM.IsShowCurrCode = false;
                    _UcCompAllStatusVM.IsShowComp = false;
                    _UcCompAllStatusVM.wLocationText = Lang.txtArea;
                    _UcCompAllStatusVM.PropertyChanged += _UcCompAllStatusVM_PropertyChanged;
                }
                return _UcCompAllStatusVM;
            }
        }

        private void _UcCompAllStatusVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "SelectedCompany":
                case "SelectedLocation":
                    LoadAgentChipSummary_AmountByCurrCode();
                    break;
            }
        }

        private UcAgentViewModel __UcAgentVM;

        public UcAgentViewModel UcAgentVM {
            get {
                if (__UcAgentVM == null) {
                    // __UcAgentVM = new UcAgentViewModel(this.FunctionCd) { VisAgentCodeText = Visibility.Collapsed, IncludeTerminate = "I"};
                    
                    __UcAgentVM = new UcAgentViewModel(this.FunctionCd) { VisAgentCodeText = Visibility.Collapsed, IncludeTerminate = "I"};
                    __UcAgentVM.PropertyChanged += _UcAgentVM_PropertyChanged;
                }
               

                return __UcAgentVM;
            }
        }

        private void _UcAgentVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "AgentData") {
                /*OP#476 追蹤用 */
                //if (__UcAgentVM == null)
                //{
                    
                //    LogFatal(
                //           "\r\n" +
                //           string.Concat("\r\n DateTime : ", DateTime.UtcNow.AddHours(8)) +
                //           string.Concat("\r\n session : ", LoginInfo.wLoginGuid, " ", LoginInfo.wUserId) +
                //           string.Concat("\r\n Process : ", "MarkerDtlViewModel _UcAgentVM_PropertyChanged() __UcAgentVM is Null") +
                //           "\r\n"
                //      );
                //}

                              

                if (__UcAgentVM.AgentData != null) {
                    //Update Total
                    __CheckTtlField = true;
                    wTtlHoldChip = 0;
                    wTtlStoreChip = 0;
                    wTtlAvaStoreChip = 0;

                    //UcCompAllStatusVM.wCompNo = 0;
                    UcCompAllStatusVM.wCageCodeIn = "";
                    UcCompAllStatusVM.wLocation = "";
                    UcCompAllStatusVM.SelectedLocation.wLocation = "";

                    UcCustomerVM.wAgentCodeIn = __UcAgentVM.AgentData.wAgentCodeIn;

                    string _newLineGrp = (__UcAgentVM.AgentData != null) ? __UcAgentVM.AgentData.wLineGrp : "";
                    sunCityline = ((LoginInfo.wExtLineGrp ?? "").Contains('|' + _newLineGrp + '|') ? "N" : "Y") ?? "N";
                    isIOURefNo_AutoGen = (SysInfo.GetLoginInfoCtrlParam("IS_AUTOGEN_IOU_REFNO" + ((LoginInfo.wExtLineGrp ?? "").Contains('|' + LoginInfo.wLineGrp + '|') ? '_' + LoginInfo.wLineGrp : "")) ?? "N") == "Y";

                    LoadAgentCreditSummary(__UcAgentVM.AgentData.wAgentCodeIn);
                    LoadAgentChipSummary_AmountByCurrCode();
                    LoadIOUConctractNo(__UcAgentVM.AgentData.wAgentCodeIn, PageMarkerType == MarkerType.CH ? "CASHIOU" : "IOU");

                    if (IsPageActionNew) {
                        UcAgentVM_Rolling.wAgentCodeIn = __UcAgentVM.AgentData.wAgentCodeIn;
                        wCreditAgentCodeIn = __UcAgentVM.AgentData.wAgentCodeIn;
                        wCreditAgentCode_Display = __UcAgentVM.AgentData.wAgentCode_Display;

                        if (Vis_APPRefNo) {
                            GetInstantRebateApplication_ByAgentCodeIn(UcAgentVM.wAgentCodeIn, UcAmountVM.wCurrCode, "QUICK_IOU");
                        }

                        LoadIOUCreditSummary();
                        LoadAuth();
                    }
                } else {
                    AgentSummaryCredit = null;
                    AgentChipSummary_AmountByCurrCodeResult = null;
                    MarkerCreditTabItem = null;

                    wTtlStoreChip =
                    wTtlHoldChip =
                    wTtlAvaStoreChip = 0;

                    UcAmountVM.wAmount = 0;
                    UcAmountVM_Hold.wAmount = 0;

                    Create_IOUSplitLst();

                    /*OP#476 追蹤用 */
                    //LogFatal(
                    //    "\r\n" +
                    //    string.Concat("\r\n DateTime : ", DateTime.UtcNow.AddHours(8)) +
                    //    string.Concat("\r\n session : ", LoginInfo.wLoginGuid, " ", LoginInfo.wUserId) +
                    //    string.Concat("\r\n Process : ", "MarkerDtlViewModel _UcAgentVM_PropertyChanged() __UcAgentVM.AgentData  is Null") +
                    //    "\r\n"
                    //);
                }

                //2019-07-09 R#60046，OP#30229 股東下線設定 附屬功能 --> 出M提示
                LoadAgentOverdueMarkerSummaryByAgentCodeIn(__UcAgentVM.AgentData == null ? null : __UcAgentVM.AgentData.wAgentCodeIn);
                //2019-09-11 填寫戶口當戶口為黑名單時需要彈出提示並顯示
                if (UcAgentVM.wIsEnabled) {
                    var checklist = new BlackListCheckModel[] { new BlackListCheckModel { LogType = "AGENT", AgentCodeIn = __UcAgentVM.AgentData.wAgentCodeIn } };
                    //if (checklist == null)
                    //{
                        /*OP#476 追蹤用*/
                        //LogFatal(
                        //    "\r\n" +
                        //    string.Concat("\r\n DateTime : ", DateTime.UtcNow.AddHours(8)) +
                        //    string.Concat("\r\n session : ", LoginInfo.wLoginGuid, " ", LoginInfo.wUserId) +
                        //    string.Concat("\r\n Process : ", "MarkerDtlV2ViewModel 取黑名單") +
                        //    "\r\n"
                        //);
                    //}

                    LoadBlackListInfoByMatchKey(UcCompanyVM.wCompNo, checklist, true);
                }
            }
        }

        private UcAgentViewModel __UcAgentVM_Rolling;

        public UcAgentViewModel UcAgentVM_Rolling {
            get {
                if (__UcAgentVM_Rolling == null) {
                    __UcAgentVM_Rolling = new UcAgentViewModel(this.FunctionCd) { VisAgentCodeText = Visibility.Collapsed, IsShowAgentRemark = false };
                }
                return __UcAgentVM_Rolling;
            }
        }

        private string __wCreditAgentCodeIn;

        public string wCreditAgentCodeIn {
            get { return __wCreditAgentCodeIn; }
            set {
                Set(() => wCreditAgentCodeIn, ref __wCreditAgentCodeIn, value);
                //if (PageMarkerType != MarkerType.CH) {
                //    LoadAgentIOUConctractNo(value, "IOU", 0, "");
                //}
            }
        }

        private string __wCreditAgentCode_Display;
        public string wCreditAgentCode_Display { get { return __wCreditAgentCode_Display; } set { Set(() => wCreditAgentCode_Display, ref __wCreditAgentCode_Display, value); } }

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
                    case "wSourceCurrCode":
                    case "wCurrCode":
                        UcAmountVM_Hold.MonthRateHoldCurrCode = UcAmountVM.wCurrCode;
                        Cal_wHoldStoreRate();


                        if (AmountTrigger) {
                            AmountTrigger = false;
                            UcAmountVM_Hold.wAmount = UcAmountVM.wAmount * wHoldStoreRate;
                            AmountTrigger = true;
                        }

                        if (Vis_APPRefNo) {
                            GetInstantRebateApplication_ByAgentCodeIn(UcAgentVM.wAgentCodeIn, UcAmountVM.wCurrCode, "QUICK_IOU");
                        }


                        LoadIOUCreditSummary();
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

        private string __wBPlayRefNo;

        public string wBPlayRefNo {
            get { return __wBPlayRefNo; }
            set {
                if (value == null) {
                    value = string.Empty;
                }
                Set(() => wBPlayRefNo, ref __wBPlayRefNo, value.ToUpper());
            }
        }

        private string __wOperateRefNo;

        public string wOperateRefNo {
            get { return __wOperateRefNo; }
            set {
                if (value == null) {
                    value = string.Empty;
                }
                Set(() => wOperateRefNo, ref __wOperateRefNo, value.ToUpper());
                Load_OperateRefNo(wOperateRefNo);
            }
        }

        private string __wForeignTourNo;

        public string wForeignTourNo {
            get { return __wForeignTourNo; }
            set {
                if (value == null) {
                    value = string.Empty;
                } else if (UcAgentVM.wAgentCodeIn == null || wSite == null) {
                    string _msg = "";
                    _msg = string.Concat(Lang.global_msgInfoInputMissing, " ", Lang.wAgent, "/", Lang.txtSite);
                    ShowMessage(DialogType.Caution, _msg);

                    value = string.Empty;
                } else if (UcAgentVM.wAgentCodeIn != "" && wSite != "") {
                    chkInvalidForeignTourNo(value);
                } else {
                    value = string.Empty;
                }

                Set(() => wForeignTourNo, ref __wForeignTourNo, value.ToUpper());
            }
        }

        private UcDateViewModel __UcDateVM;

        public UcDateViewModel UcDateVM {
            get {
                if (__UcDateVM == null) {
                    __UcDateVM = new UcDateViewModel() { IsShowDate = true };
                    __UcDateVM.wDate = LoginInfo.wInputDate;
                    __UcDateVM.IsShowDateText = false;
                }
                return __UcDateVM;
            }
        }

        private UcDateViewModel __UcDateVM_Cage;

        public UcDateViewModel UcDateVM_Cage {
            get {
                if (__UcDateVM_Cage == null) {
                    __UcDateVM_Cage = new UcDateViewModel() { IsShowDate = true };
                    __UcDateVM_Cage.wDate = LoginInfo.wInputDate;
                    __UcDateVM_Cage.IsShowDateText = false;
                }
                return __UcDateVM_Cage;
            }
        }

        private UcDateViewModel __UcDateVM_CheckOut;

        public UcDateViewModel UcDateVM_CheckOut {
            get {
                if (__UcDateVM_CheckOut == null) {
                    __UcDateVM_CheckOut = new UcDateViewModel() { IsShowDate = true };
                    //__UcDateVM_CheckOut.wDate = System.DateTime.UtcNow.AddHours(8);
                    __UcDateVM_CheckOut.IsShowDateText = false;
                }
                return __UcDateVM_CheckOut;
            }
        }

        private UcPhotoViewModel _ucPhotoVM;

        public UcPhotoViewModel UcPhotoVM {
            get {
                if (_ucPhotoVM == null) {
                    _ucPhotoVM = new UcPhotoViewModel("", FileCategory.CUSTOMER.ToString(), "mCustomer", 0, FileType.ID.ToString(), false);
                    _ucPhotoVM.borderThickness = 0;
                    _ucPhotoVM.ucPhotoHeight = "120";
                    _ucPhotoVM.ucPhotoWidth = "120";
                    _ucPhotoVM.IsShowDefaultPhoto = true;
                    _ucPhotoVM.wRefRID = null;
                }

                return _ucPhotoVM;
            }
        }

        private UcCustomerViewModel __ucCustomerVM;

        public UcCustomerViewModel UcCustomerVM {
            get {
                if (__ucCustomerVM == null) {
                    __ucCustomerVM = new UcCustomerViewModel() { ShowUpload = false, IsPopImage = false, IsDisplayImageRight = false };
                    __ucCustomerVM.PropertyChanged += __ucCustomerVM_PropertyChanged;
                }
                return __ucCustomerVM;
            }
        }

        private void __ucCustomerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "CustomerData":
                    if (UcCustomerVM.CustomerData != null) {
                        wIDNo = UcCustomerVM.CustomerData.wIDNo;
                    }
                    break;
                case "wRefRID":
                    UcPhotoVM.wRefRID = UcCustomerVM.wRefRID;
                    //  wIDNo = UcCustomerVM.wIDNo;
                    break;

                case "IsFocusText":
                case "IsPopupList":
                    if (!UcCustomerVM.IsFocusText && !string.IsNullOrWhiteSpace(UcCustomerVM.wCustCName) && !UcCustomerVM.IsPopupList && UcAgentVM.wIsEnabled) {
                        if (!_bwForCheckBlackList.IsBusy) {
                            _bwForCheckBlackList.RunWorkerAsync();
                        }
                    }
                    break;
            }
        }

        private void Bw_DoWork(object sender, DoWorkEventArgs e) {
            System.Threading.Thread.Sleep(500);
            if (!UcCustomerVM.IsFocusText && !string.IsNullOrWhiteSpace(UcCustomerVM.wCustCName) && !UcCustomerVM.IsPopupList && UcAgentVM.wIsEnabled) {
                //2019-09-11 填寫借款人當存款人為黑名單時需要彈出提示並顯示
                var checklist = new BlackListCheckModel[] { new BlackListCheckModel { LogType = "CUST", CustFromDB = "RollsMary", CustomerRID = UcCustomerVM.wCustomerRID, CustName = UcCustomerVM.wCustCName, CustIDNo = UcCustomerVM.wIDNo } };
                LoadBlackListInfoByMatchKey(UcCompanyVM.wCompNo, checklist, true);
                _CheckedCustomer = UcCustomerVM.wCustCName;
            }
        }

        private string __wLabelDate;
        public string wLabelDate { get { return __wLabelDate ?? Share.Utils.DateTimeToString(UcDateVM.wDate); } set { Set(() => wLabelDate, ref __wLabelDate, value); } }

        private string __wIDNo;
        public string wIDNo { get { return __wIDNo; } set { Set(() => wIDNo, ref __wIDNo, value); } }

        private string __wRefNo;
        public string wRefNo { get { return __wRefNo; } set { Set(() => wRefNo, ref __wRefNo, value); } }

        private char __wRateType = 'D';

        public char wRateType {
            get { return __wRateType; }
            set {
                Set(() => wRateType, ref __wRateType, value);
                UcAmountVM.IsMonthRate = (value == 'M');
                UcAmountVM_Hold.IsMonthRateHold = (value == 'M');

                Cal_wHoldStoreRate();
                UcAmountVM_Hold.wAmount = UcAmountVM.wAmount * wHoldStoreRate;
            }
        }

        private decimal __wPendingAmount;
        public decimal wPendingAmount { get { return __wPendingAmount; } set { Set(() => wPendingAmount, ref __wPendingAmount, value); } }

        private decimal __wTTLPendingAmount;
        public decimal wTTLPendingAmount { get { return __wTTLPendingAmount; } set { Set(() => wTTLPendingAmount, ref __wTTLPendingAmount, value); RaisePropertyChanged("IsEnableBtnReturn"); } }

        //private int __wCreditDay = 20;
        //public int wCreditDay { get { return __wCreditDay; } set { Set(() => wCreditDay, ref __wCreditDay, value); } }

        //private decimal __wPenaltyRate = 1;
        //public decimal wPenaltyRate { get { return __wPenaltyRate; } set { Set(() => wPenaltyRate, ref __wPenaltyRate, value); } }

        private string __wRemark;
        public string wRemark { get { return __wRemark; } set { Set(() => wRemark, ref __wRemark, value); } }

        //private string __wIOUContractNo;
        //public string wIOUContractNo { get { return __wIOUContractNo; } set { Set(() => wIOUContractNo, ref __wIOUContractNo, value); } }

        private ObservableCollection<RollSourceModel> _IOUSourceOptList = new ObservableCollection<RollSourceModel>(RollSource.Options_RollSource);

        public ObservableCollection<RollSourceModel> IOUSourceOptList {
            get { return _IOUSourceOptList; }
            set { Set(() => IOUSourceOptList, ref _IOUSourceOptList, value); }
        }

        //private IOUSourceModel __SelectIOUSourceItem = IOUSource.Options_RollSource.Where(q => q.Key == "IOU").FirstOrDefault();
        //public IOUSourceModel SelectIOUSourceItem {
        //    get { return __SelectIOUSourceItem; }
        //    set {
        //        Set(() => SelectIOUSourceItem, ref __SelectIOUSourceItem, value);
        //        if (__SelectIOUSourceItem != null) {
        //            SelectTranTypeItem = IOUTranTypeLst.Options_All.Where(q => q.Key == value.wTranType).FirstOrDefault();

        //            LoadIOUCreditSummary();
        //        }
        //    }
        //}

        private ObservableCollection<Option> _TranTypeOptList = new ObservableCollection<Option>(IOUTranTypeLst.Options_All);

        public ObservableCollection<Option> TranTypeOptList {
            get { return _TranTypeOptList; }
            set { Set(() => TranTypeOptList, ref _TranTypeOptList, value); }
        }

        private Option __SelectTranTypeItem = IOUTranTypeLst.Options_All.Where(q => q.Key == "IO").FirstOrDefault();

        public Option SelectTranTypeItem {
            get { return __SelectTranTypeItem; }
            set {
                Set(() => SelectTranTypeItem, ref __SelectTranTypeItem, value);
                if (__SelectTranTypeItem != null) {
                    //IOUTranResult.wTranType = __SelectTranTypeItem.Key;
                    //OnTranType_SelectionChangedCommmand();
                }
            }
        }

        private string __wIOUType = "IOU";
        public string wIOUType { get { return __wIOUType; } set { Set(() => wIOUType, ref __wIOUType, value); } }

        //private string __wConditionType = "NORMAL";
        //public string wConditionType {
        //    get { return __wConditionType; }
        //    set {
        //        Set(() => wConditionType, ref __wConditionType, value);
        //        LoadIOUCreditSummary();
        //    }
        //}

        //private string __wBadDebt = "N";
        //public string wBadDebt { get { return __wBadDebt; } set { Set(() => wBadDebt, ref __wBadDebt, value); } }


        private long __wTelebetTranDtlRowID = 0;
        public long wTelebetTranDtlRowID { get { return __wTelebetTranDtlRowID; } set { Set(() => wTelebetTranDtlRowID, ref __wTelebetTranDtlRowID, value); } }

        private string __wTelbSessionID;
        public string wTelbSessionID { get { return __wTelbSessionID; } set { Set(() => wTelbSessionID, ref __wTelbSessionID, value); } }

        private long __wTelebetRid;
        public long wTelebetRid { get { return __wTelebetRid; } set { Set(() => wTelebetRid, ref __wTelebetRid, value); } }

        private long __wTelebetWalletRowID;
        public long wTelebetWalletRowID { get { return __wTelebetWalletRowID; } set { Set(() => wTelebetWalletRowID, ref __wTelebetWalletRowID, value); } }

        private long __wTelebetSessionID;
        public long wTelebetSessionID { get { return __wTelebetSessionID; } set { Set(() => wTelebetSessionID, ref __wTelebetSessionID, value); } }

        private string __wCashIOUContractNo = "";
        public string wCashIOUContractNo { get { return __wCashIOUContractNo; } set { Set(() => wCashIOUContractNo, ref __wCashIOUContractNo, value); } }

        private int __ReturnLstRecordCount = 0;

        public int ReturnLstRecordCount {
            get { return __ReturnLstRecordCount; }
            set { Set(() => ReturnLstRecordCount, ref __ReturnLstRecordCount, value); }
        }

        private decimal __wHoldStoreRate = 0;
        public decimal wHoldStoreRate { get { return __wHoldStoreRate; } set { Set(() => wHoldStoreRate, ref __wHoldStoreRate, value); } }

        private decimal __wMaxIOUHoldAmt = 0;

        public decimal wMaxIOUHoldAmt {
            get { return __wMaxIOUHoldAmt; }
            set {
                Set(() => wMaxIOUHoldAmt, ref __wMaxIOUHoldAmt, value);
            }
        }

        private decimal __wTTLMaxIOUHoldAmt = 0;

        public decimal wTTLMaxIOUHoldAmt {
            get { return __wTTLMaxIOUHoldAmt; }
            set {
                Set(() => wTTLMaxIOUHoldAmt, ref __wTTLMaxIOUHoldAmt, value);
                if (IOUSplitLst != null && IsPageActionNew) {
                    foreach (var item in IOUSplitLst) {
                        item.wMaxIOUHoldAmt = wTTLMaxIOUHoldAmt * item.wPendingAmount / UcAmountVM.wAmount;
                    }

                    foreach (var item in IOUSplitLst_IOUSource) {
                        item.wMaxIOUHoldAmt = wTTLMaxIOUHoldAmt * item.wPendingAmount / UcAmountVM.wAmount;
                    }

                    foreach (var item in IOUSplitLst_SubIOUSource) {
                        item.wMaxIOUHoldAmt = wTTLMaxIOUHoldAmt * item.wPendingAmount / UcAmountVM.wAmount;
                    }
                }
            }
        }

        private decimal __wTotIOURateDiffAmount = 0;
        public decimal wTotIOURateDiffAmount {
            get { return __wTotIOURateDiffAmount; }
            set {
                Set(() => wTotIOURateDiffAmount, ref __wTotIOURateDiffAmount, value);
            }
        }

        private string __wHoldAgentCode = "";
        public string wHoldAgentCode { get { return __wHoldAgentCode; } set { Set(() => wHoldAgentCode, ref __wHoldAgentCode, value); } }

        private string __wHoldAgentCName = "";
        public string wHoldAgentCName { get { return __wHoldAgentCName; } set { Set(() => wHoldAgentCName, ref __wHoldAgentCName, value); } }

        private string __TxtIOUFreezeOrReturn = Lang.txtIOUMonthlyFreeze;

        //月結M凍結文字
        public string TxtIOUFreezeOrReturn {
            get { return __TxtIOUFreezeOrReturn; }
            set { Set(() => TxtIOUFreezeOrReturn, ref __TxtIOUFreezeOrReturn, value); }
        }

        private decimal __wRemainFreezeAmount = 0;
        public decimal wRemainFreezeAmount { get { return __wRemainFreezeAmount; } set { Set(() => wRemainFreezeAmount, ref __wRemainFreezeAmount, value); RaisePropertyChanged("Vis_FreezeIOUAmount"); } }

        private decimal __wTtlStoreChip = 0;
        public decimal wTtlStoreChip { get { return __wTtlStoreChip; } set { Set(() => wTtlStoreChip, ref __wTtlStoreChip, value); } }

        private decimal __wTtlHoldChip = 0;
        public decimal wTtlHoldChip { get { return __wTtlHoldChip; } set { Set(() => wTtlHoldChip, ref __wTtlHoldChip, value); } }

        private decimal __wTtlAvaStoreChip = 0;
        public decimal wTtlAvaStoreChip { get { return __wTtlAvaStoreChip; } set { Set(() => wTtlAvaStoreChip, ref __wTtlAvaStoreChip, value); } }

        private string __wHoldYearMth = "";
        public string wHoldYearMth { get { return __wHoldYearMth; } set { Set(() => wHoldYearMth, ref __wHoldYearMth, value); } }

        private Option __wHoldYearMthItem = new Option() { };
        public Option wHoldYearMthItem { get { return __wHoldYearMthItem; } set { Set(() => wHoldYearMthItem, ref __wHoldYearMthItem, value); } }

        private List<Option> __wHoldYearMthopt;
        public List<Option> wHoldYearMthopt { get { return __wHoldYearMthopt; } set { Set(() => wHoldYearMthopt, ref __wHoldYearMthopt, value); } }

        private char __wIsHiddenPlay = 'N';
        public char wIsHiddenPlay { get { return __wIsHiddenPlay; } set { Set(() => wIsHiddenPlay, ref __wIsHiddenPlay, value); } }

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

        private ObservableCollection<IOUSplitModel> __OrgIOUSplitLst = new ObservableCollection<IOUSplitModel>();

        public ObservableCollection<IOUSplitModel> OrgIOUSplitLst {
            get { return __OrgIOUSplitLst; }
            set { Set(() => OrgIOUSplitLst, ref __OrgIOUSplitLst, value); }
        }

        private ObservableCollection<IOUSplitModel> __IOUSplitLst = null;

        public ObservableCollection<IOUSplitModel> IOUSplitLst {
            get { return __IOUSplitLst; }
            set { Set(() => IOUSplitLst, ref __IOUSplitLst, value); }
        }

        private ObservableCollection<IOUSplitModel> __IOUSplitLst_IOUSource = null;

        public ObservableCollection<IOUSplitModel> IOUSplitLst_IOUSource {
            get { return __IOUSplitLst_IOUSource; }
            set { Set(() => IOUSplitLst_IOUSource, ref __IOUSplitLst_IOUSource, value); }
        }

        private ObservableCollection<IOUSplitModel> __IOUSplitLst_SubIOUSource = null;

        public ObservableCollection<IOUSplitModel> IOUSplitLst_SubIOUSource {
            get { return __IOUSplitLst_SubIOUSource; }
            set { Set(() => IOUSplitLst_SubIOUSource, ref __IOUSplitLst_SubIOUSource, value); }
        }

        private ObservableCollection<GetInstantRebateApplication_ByAgentCodeInResult> _InstantRebateApplicationLst;
        public ObservableCollection<GetInstantRebateApplication_ByAgentCodeInResult> InstantRebateApplicationLst {
            get {
                return _InstantRebateApplicationLst;
            }

            set {
                Set(() => InstantRebateApplicationLst, ref _InstantRebateApplicationLst, value);
            }
        }


        private GetInstantRebateApplication_ByAgentCodeInResult __InstantRebateApplication;
        public GetInstantRebateApplication_ByAgentCodeInResult InstantRebateApplication {
            get { return __InstantRebateApplication; }
            set {
                Set(() => InstantRebateApplication, ref __InstantRebateApplication, value);

                if (InstantRebateApplication != null) {
                    switch (InstantRebateApplication.MainType) {
                        case "QUICK_IOU":
                            UcAmountVM.wAmount = InstantRebateApplication.AppliedAmt;
                            break;
                        default:
                            break;
                    }
                }

            }
        }

        private void IOUSplitLst_CollectionChanged(object sender, System.Collections.Specialized.NotifyCollectionChangedEventArgs e) {
            if (e.Action == System.Collections.Specialized.NotifyCollectionChangedAction.Remove) {
                foreach (IOUSplitModel item in e.OldItems) {
                    //Removed items
                    item.PropertyChanged -= IOUSplitLst_PropertyChanged;
                }
            } else if (e.Action == System.Collections.Specialized.NotifyCollectionChangedAction.Add) {
                foreach (IOUSplitModel item in e.NewItems) {
                    //Added items
                    item.PropertyChanged += IOUSplitLst_PropertyChanged;
                }
            }
        }

        private void IOUSplitLst_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            IOUSplitModel _data = (IOUSplitModel)sender;

            switch (e.PropertyName) {
                case "wConditionType":
                    UpdateCreditDay("wConditionType");
                    break;

                case "wRollSource":
                    if (_data.wRollSource != null) {
                        _data.wTranType = RollSource.Options_RollSource_All.Where(q => q.Key == _data.wRollSource).FirstOrDefault().wTranType;
                        LoadIOUCreditSummary();
                    }
                    break;

                case "wAgentCodeIn":
                    if (_data.wAgentCodeIn != null && IOUConTractNoResult != null) {
                        // 2023-06-09 Osborn fix : 找不到資料回應 null 
                        var result = IOUConTractNoResult.Where(q => q.wLvlAgentCodeIn == _data.wAgentCodeIn).FirstOrDefault();
                        if (result != null) {
                            _data.wContractNo=result.wAgentIOUContractNo;
                        }
                    }
                    break;

                case "wDisplayAmount":
                    _data.wPendingAmount = _data.wDisplayAmount;
                    _data.wAmount = _data.wPendingAmount;

                    if (MarkerActionType == "HOLD_MAXIOU" && wTTLMaxIOUHoldAmt > 0) {
                        _data.wMaxIOUHoldAmt = wTTLMaxIOUHoldAmt * _data.wPendingAmount / UcAmountVM.wAmount;
                    } else {
                        _data.wMaxIOUHoldAmt = 0;
                    }
                    break;
            }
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

        private string __SourceHideColumns = "";

        public string SourceHideColumns {
            get { return __SourceHideColumns; }
            set { Set(() => SourceHideColumns, ref __SourceHideColumns, value); }
        }

        private GetIOUCreditSummaryResult __IOUCreditSummary;

        public GetIOUCreditSummaryResult IOUCreditSummary {
            get { return __IOUCreditSummary; }
            set { Set(() => IOUCreditSummary, ref __IOUCreditSummary, value); }
        }

        private GetIOUCreditSummaryV2Result __IOUCreditSummaryV2;

        public GetIOUCreditSummaryV2Result IOUCreditSummaryV2 {
            get { return __IOUCreditSummaryV2; }
            set { Set(() => IOUCreditSummaryV2, ref __IOUCreditSummaryV2, value); }
        }

        private List<Option> __AgentLst;

        public List<Option> AgentLst {
            get {
                return __AgentLst;
            }
            set { Set(() => AgentLst, ref __AgentLst, value); }
        }

        private UcMarkerCallingListViewModel __UcMarkerCallingListVM;

        public UcMarkerCallingListViewModel UcMarkerCallingListVM {
            get {
                if (__UcMarkerCallingListVM == null) { __UcMarkerCallingListVM = new UcMarkerCallingListViewModel(); }
                return __UcMarkerCallingListVM;
            }
            set { Set(() => UcMarkerCallingListVM, ref __UcMarkerCallingListVM, value); }
        }

        private decimal __wMaxPenaltyAmount = 0;

        public decimal wMaxPenaltyAmount {
            get { return __wMaxPenaltyAmount; }
            set {
                Set(() => wMaxPenaltyAmount, ref __wMaxPenaltyAmount, value);
                RaisePropertyChanged("IsVisIOUPenalty");
                RaisePropertyChanged("wMaxPenaltyAmountHKD");
            }
        }

        public decimal wMaxPenaltyAmountHKD {
            get {
                if (string.IsNullOrEmpty(UcAmountVM.wCurrCode)) {
                    return 0;
                } else {

                    if (UcAmountVM.IsMonthRate == true) {
                        return wMaxPenaltyAmount * (UcAmountVM.wSourceFxRate * (1 / SysInfo.CurrencyList_All.Where(q => q.wToCurrCode == UcAmountVM.wSourceCurrCode && q.wCurrCode == "HKD").FirstOrDefault().wFxRate ?? 1));
                    } else {
                        return wMaxPenaltyAmount * (1 / SysInfo.CurrencyList_All.Where(q => q.wToCurrCode == UcAmountVM.wCurrCode && q.wCurrCode == "HKD").FirstOrDefault().wFxRate ?? 1);
                    }


                }
            }
            set { }
        }

        // //OP#38950 綜合借貸 顯示個人借貸利息到期日
        private DateTime? __wTTLPenalty_CH_ExpiryDate;
        public DateTime? wTTLPenalty_CH_ExpiryDate {
            get {
                return __wTTLPenalty_CH_ExpiryDate;
            }
            set {
                Set(() => wTTLPenalty_CH_ExpiryDate, ref __wTTLPenalty_CH_ExpiryDate, value);
            }
        }

        private bool __IsReturnIOUNotify = false;

        public bool IsReturnIOUNotify {
            get {
                return __IsReturnIOUNotify;
            }
            set {
                Set(() => IsReturnIOUNotify, ref __IsReturnIOUNotify, value);
            }
        }

        #endregion Binding

        #region Checking

        public bool IsPageActionNew { get { return PageActionType == ActionType.INSERT; } }

        #endregion Checking

        #region Visibility

        public bool Vis_wBPlayRefNo { get { return PageMarkerType == MarkerType.IOU; } }
        public bool Vis_wOperateRefNo { get { return PageMarkerType == MarkerType.Y; } }
        public bool Vis_wForeignTourNo { get { return PageMarkerType == MarkerType.F; } }
        public bool Vis_wRefNo { get { return PageMarkerType != MarkerType.CH; } }
        public bool Vis_AgentRolling { get { return PageMarkerType == MarkerType.IOU; } }

        public bool Vis_IOU { get { return PageMarkerType == MarkerType.IOU || PageMarkerType == MarkerType.CH; } }
        public bool Vis_SPIOU { get { return PageMarkerType == MarkerType.Y || PageMarkerType == MarkerType.F; } }

        public bool Vis_HoldStoreAmt { get { return MarkerActionType == "HOLD_STORE"; } }
        public bool Vis_MaxIOUHoldAmt { get { return MarkerActionType == "HOLD_MAXIOU" && !IsPageActionNew; } }
        public bool Vis_TTLMaxIOUHoldAmt { get { return MarkerActionType == "HOLD_MAXIOU"; } }

        public bool Vis_IOUContractNotxt { get { return Vis_IOUContractNo || Vis_IOUCashContractNo; } }
        public bool Vis_IOUContractNo { get { return PageMarkerType == MarkerType.IOU && sunCityline == "Y"; } }
        public bool Vis_IOUCashContractNo { get { return PageMarkerType == MarkerType.CH && isEnableCashContractNo == "Y" && sunCityline == "Y"; } }

        public bool Vis_ReturnRecord { get { return !IsPageActionNew; } }

        public bool IsVisIOUPenalty { get { return wMaxPenaltyAmount > 0; } }

        //OP#38950 綜合借貸 顯示個人借貸利息到期日
        public bool Vis_PenaltyCHExpiryDate { get { return PageMarkerType == MarkerType.CH; } }

        public bool Vis_Freeze {
            get {
                if (IOUTranResult == null && SPIOUTranResult == null) {
                    return false;
                } else if (IOUTranResult != null) {
                    if (IOUTranResult.wHasIOUBonus != 'N') {
                        return true;
                    } else {
                        return false;
                    }
                } else if (SPIOUTranResult != null) {
                    if (SPIOUTranResult.wHasIOUBonus != 'N') {
                        return true;
                    } else {
                        return false;
                    }
                } else {
                    return false;
                }
            }
        }

        public bool Vis_FreezeIOUAmount { get { return wRemainFreezeAmount > 0; } }

        public bool Vis_BtnReturn {
            get {
                if (IOUTranResult == null && SPIOUTranResult == null) {
                    return false;
                } else if (IOUTranResult != null) {
                    if (new string[] { "SO", "IO", "CIO" }.Contains(IOUTranResult.wTranType)) {
                        return true;
                    } else {
                        return false;
                    }
                } else if (SPIOUTranResult != null) {
                    if (new string[] { "SO", "IO", "CIO", "TSO", "CWO" }.Contains(SPIOUTranResult.wTranType)) {
                        return true;
                    } else {
                        return false;
                    }
                } else {
                    return false;
                }
            }
        }

        public bool Vis_MarkerBorrower { get { return PageMarkerType == MarkerType.CH; } }

        public bool Vis_Centroid { get { return isVisCentroid == "Y"; } }

        public bool Vis_IOUSource { get { return SysInfo.GetLoginInfoSysParam("IS_ENABLE_MARKERV2_IOUSOURCE", "") == "Y"; } }

        public bool Vis_MarkerActionType {
            get {
                if (string.IsNullOrEmpty(MarkerActionType)) {
                    return true;
                } else
                    if (MarkerActionType == "POKER" || MarkerActionType == "POKERPROS") {
                    return false;
                } else {
                    return true;
                }

            }
        }

        public bool Vis_PokerActionTypeLst {
            get {
                if (string.IsNullOrEmpty(MarkerActionType))
                    return false;
                else
                    return MarkerActionType == "POKER";
            }
        }

        public bool Vis_PokerProsActionTypeLst {
            get {
                if (string.IsNullOrEmpty(MarkerActionType))
                    return false;
                else
                    return MarkerActionType == "POKERPROS";
            }
        }

        public bool Vis_HoldYearMth { get { return MarkerActionType == "HOLD_COMM"; } }

        public bool Vis_Timely_Application { get { return MarkerActionType == "TIMELY"; } }

        public bool Vis_APPRefNo {
            get {
                return MarkerActionType == "TIMELY" && IsPageActionNew;
            }
        }
        #endregion Visibility

        #region ReadOnly

        public bool ReadOnly_RefNo { get { return isIOURefNo_AutoGen; } }

        #endregion ReadOnly

        #region IsEnabled

        public bool IsEnabled {
            get {
                bool _NoRtn = true;
                if (SPIOUTranReturnLstResult != null) {
                    if (SPIOUTranReturnLstResult.Count() > 0) {
                        _NoRtn = false;
                    }
                }

                return IsPageActionNew ||
                    (new MarkerType[] { MarkerType.F, MarkerType.Y }.Contains(PageMarkerType)
                    && UcDateVM_CheckOut.wDate == null
                    && !IsReturnRecord
                    && _NoRtn);
            }
        }

        public bool IsEnabled_IOUSource_M { get { return false; } }

        public bool IsEnabled_Auto { get { return IsPageActionNew && SysInfo.GetLoginInfoSysParam("IS_ENABLE_MARKERV2_AUTO", "") == "Y" && PageMarkerType == MarkerType.IOU && ParamIn.bFunctionCd != "POKERCENTREDTL"; } }

        public bool IsEnabled_IOUSource { get { return IsEnabled && PageMarkerType == MarkerType.IOU; } }

        //public bool IsRateTypeEnable { get { return IsEnabled && (!new string[] { "macau", "philippines", "manila" }.Contains(LoginInfo.wLocation)); } }
        public bool IsRateTypeEnable {
            get {
                if (IsLockRateType) {
                    return false;
                }

                bool IsContain = SysInfo.mSysTable.Where(x => x.wItemCode == "IS_NOT_ENABLE_RATE_TYPE_LOCATION" && x.wType == "SYS").Select(s => s.wValue).FirstOrDefault().Contains(LoginInfo.wLocation);

                return IsEnabled && !IsContain;
            }
        }

        private bool IsLockRateType = false;


        private bool __IsEnableCreditDayRate = false;
        public bool IsEnableCreditDayRate { get { return __IsEnableCreditDayRate; } set { Set(() => IsEnableCreditDayRate, ref __IsEnableCreditDayRate, value); } }

        public bool IsEnableBtnReturn { get { return wTTLPendingAmount > 0 && UcCompanyVM.wCageCodeIn == LoginInfo.wCageCodeIn; } }

        public bool IsEnabled_UcDate { get { return (PageMarkerType == MarkerType.Y || PageMarkerType == MarkerType.F) && IsPageActionNew; } }

        public Visibility IsShow_UcDate { get { return (PageMarkerType == MarkerType.Y || PageMarkerType == MarkerType.F) && IsPageActionNew ? Visibility.Visible : Visibility.Collapsed; } }

        public Visibility IsShow_LabelDate { get { return (PageMarkerType == MarkerType.Y || PageMarkerType == MarkerType.F) && IsPageActionNew ? Visibility.Collapsed : Visibility.Visible; } }

        #endregion IsEnabled

        #region Txt

        public string txtDate { get { return IsReturnRecord ? Lang.txtReturnDate : Lang.txtIOUDate; } }
        public string txtBorrower { get { return IsReturnRecord ? Lang.wSettleMan : Lang.global_txtBorrower; } }
        public string txtAmount { get { return IsReturnRecord ? Lang.txtIOUReturn_10K : Lang.wPendingAmount; } }


        private string __wExtendSysRemark = "";
        //電投, 好E投要加上系統備註 Format: [入場編號:3123456]
        public string wExtendSysRemark { get { return __wExtendSysRemark; } set { Set(() => wExtendSysRemark, ref __wExtendSysRemark, value); } }
        #endregion Txt

        #region public functions

        public override void Preload() {
            _bwForCheckBlackList.DoWork += Bw_DoWork;
            GenTransferGuid();
            /*OP#476 追蹤用 */
            //if (ParamIn == null)
            //{                
            //    LogFatal(
            //        "\r\n" +
            //        string.Concat("\r\n DateTime : ", DateTime.UtcNow.AddHours(8)) +
            //        string.Concat("\r\n session : ", LoginInfo.wLoginGuid, " ", LoginInfo.wUserId) +
            //        string.Concat("\r\n Process : ", "MarkerDtlV2ViewModel Preload() ParamIn IS NULL") +
            //        "\r\n"
            //    );
            //}

            if (ParamIn is MarkerModel) {
                PageMarkerType = ((MarkerModel)ParamIn).wMarkerType;
            } else if (ParamIn is IVRActionVerifyRequestModel || ParamIn is FinancialCentreModel) {
                PageMarkerType = MarkerType.IOU;
                wRequestRID = ((FinancialCentreModel)ParamIn).RequestRID;
                wIsHiddenPlay = ((FinancialCentreModel)ParamIn).wIsHiddenPlay;
            } else {
                switch (ParamIn.bFunctionCd) {
                    case "MARKERDTLV2":
                    case "MARKERIVR":
                    case "POKERCENTREDTL":
                        PageMarkerType = MarkerType.IOU;
                        break;

                    case "MARKERDTLV2_C":
                        PageMarkerType = MarkerType.CH;
                        break;

                    case "MARKERDTLV2_Y":
                        PageMarkerType = MarkerType.Y;
                        break;

                    case "MARKERDTLV2_F":
                        PageMarkerType = MarkerType.F;
                        break;
                }
            }
            PageActionType = ParamIn.bActionType;
            RaisePropertyChanged("IsPageActionNew");

            Set_CommandEnable();

            RaisePropertyChanged("IsEnabled_UcDate");
            RaisePropertyChanged("IsEnabled");
            RaisePropertyChanged("IsEnabled_Auto");
            RaisePropertyChanged("IsRateTypeEnable");
            RaisePropertyChanged("Vis_ReturnRecord");
            RaisePropertyChanged("Vis_MarkerBorrower");
            RaisePropertyChanged("Vis_Centroid");

            if (!IsPageActionNew) {
                UcAgentVM.wIsEnabled = false;
                UcAgentVM_Rolling.wIsEnabled = false;
            }

            //if (ParamIn.bFunctionCd == "MARKERIVR" && !string.IsNullOrEmpty(ParamIn.bAgentCodeIn)) {

            //    //this.UcMarkerCallingListVM.CallingList = (ObservableCollection<IOUCallingListModel>)ParamIn.bData;
            //    UcAgentVM.wAgentCodeIn = ParamIn.bAgentCodeIn;
            //}

            if (ParamIn.bFunctionCd == "MARKERDTLV2") {
                this.TitleName = Lang.typeMarkerDtlV2_Core;
            } else if (ParamIn.bFunctionCd == "MARKERDTLV2_Y") {
                this.TitleName = Lang.typeMarkerDtlV2_Y_Core;
            } else if (ParamIn.bFunctionCd == "MARKERDTLV2_F") {
                this.TitleName = Lang.typeMarkerDtlV2_F_Core;
            } else if (ParamIn.bFunctionCd == "MARKERDTLV2_CH") {
                this.TitleName = Lang.typeMarkerDtlV2_CH_Core;
            }



            InitYearMth();
            InitHoldYearMth();

            LoadData();

            base.Preload();
        }

        public override bool Before_SavePrintCommand() {
            if (!Before_Save()) return false;
            return base.Before_SavePrintCommand();
        }

        public override bool Before_SaveCommand() {
            if (!Before_Save()) return false;
            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }

        public override void Run_SavePrintCommand() {
            SaveData(true);
            base.Run_SavePrintCommand();
        }

        public override void Run_CloseCommand(PopupResultType pResult) {
            base.Run_CloseCommand(pResult);
            CallFlow();
        }

        public override void Run_PrintCommand() {
            if (IOUTranResult != null) {
                if (IOUTranResult.RowID > 0) {
                    Print(IOUTranResult.RowID);
                }
            }
            if (SPIOUTranResult != null) {
                if (SPIOUTranResult.RowID > 0) {
                    Print(SPIOUTranResult.RowID);
                }
            }

            base.Run_PrintCommand();
        }

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            if (pRtnType == PopupResultType.Success) {
                if (pFunctionCd == ViewModelCode.MARKERRETURNDTL || pFunctionCd == ViewModelCode.MARKERRETURNDTL_C || pFunctionCd == ViewModelCode.SPECIALMARKERRETURN_F || pFunctionCd == ViewModelCode.SPECIALMARKERRETURN_Y) {
                    Run_CloseCommand(PopupResultType.Success);
                }
            }

            base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);
        }

        public async void OnPopCapital_FreezeSource() {
            CreatePopCapital_FreezeSource(IOUTranResult.RowID, IOUTranResult.wRefNo);
        }

        #endregion public functions

        #region private functions

        private void Gen_ExtendSysRemark() {
            //電投要加上系統備註 Format: [入場編號:3123456]
            string _extendSysRemark = string.Empty;

            if (ParamIn is MarkerModel) {
                string _flowCd = ((MarkerModel)ParamIn).bFlowCd;
                if (_flowCd == "SCMv3_APlay" || _flowCd == "SCMv3_BPlay") {
                    _extendSysRemark = string.Concat(" [", Lang.txtSession, ":", ((MarkerModel)ParamIn).wRollingCentreRefNo, "]");
                }
            }
            wExtendSysRemark = _extendSysRemark;


        }

        private async void LoadData() {
            try {

                /*OP#476 追蹤用*/
                //LogFatal(
                //    "\r\n" +
                //    string.Concat("\r\n DateTime : ", DateTime.UtcNow.AddHours(8)) +
                //    string.Concat("\r\n session : ", LoginInfo.wLoginGuid, " ", LoginInfo.wUserId) +
                //    string.Concat("\r\n Process : ", "MarkerDtlV2ViewModel LoadData() Start") +
                //    "\r\n"
                //);

                SourceHideColumns = "5";

                long _RowID = -1;
                string _pRefNo = null;

                if (ParamIn != null) {
                    _RowID = ParamIn.bRowID;
                    _pRefNo = ParamIn.bRefNo;
                }
                else
                {
                    /*OP#476 追蹤用 移除時將else這段移除掉*/
                    //LogFatal(
                    //    "\r\n" +
                    //    string.Concat("\r\n DateTime : ", DateTime.UtcNow.AddHours(8)) +
                    //    string.Concat("\r\n session : ", LoginInfo.wLoginGuid, " ", LoginInfo.wUserId) +
                    //    string.Concat("\r\n Process : ", "MarkerDtlV2ViewModel LoadData() ParamIn IS NULL") +                        
                    //    "\r\n"
                    //);
                }

                if (PageMarkerType == MarkerType.CH || PageMarkerType == MarkerType.IOU) {
                    GetIOUTran_ByRowIDRp _rp = await __repository.GetIOUTran_ByRowID(new GetIOUTran_ByRowIDRt() { pRowID = _RowID, pRefNo = _pRefNo });
                    if (_rp.msg == "OK") {
                        IOUTranResult = _rp.wLst;
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                    }
                } else {
                    GetSpecialIOUTran_ByRowIdRp _rp = await __repository.GetSpecialIOUTran_ByRowId(new GetSpecialIOUTran_ByRowIdRt() { pRowId = _RowID, pRefNo = _pRefNo });
                    if (_rp.msg == "OK") {
                        SPIOUTranResult = _rp.wLst;
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                    }
                }

                if (ParamIn.bAgentCodeIn != null) {
                    UcAgentVM.wAgentCodeIn = ParamIn.bAgentCodeIn;
                    // 2024-05-02 Osborn fix, OP#476
                    //UcAgentVM.GetAgentInfo();
                    //UcAgentVM.wAgentCodeIn = ParamIn.bAgentCodeIn;
                    //UcAgentVM.wIsEnabled = false;
                }
                else
                {
                    /*OP#476 追蹤用 移除時將else這段移除掉*/
                    //LogFatal(
                    //    "\r\n" +
                    //    string.Concat("\r\n DateTime : ", DateTime.UtcNow.AddHours(8)) +
                    //    string.Concat("\r\n session : ", LoginInfo.wLoginGuid, " ", LoginInfo.wUserId) +
                    //    string.Concat("\r\n Process : ", "MarkerDtlV2ViewModel LoadData() ParamIn.bAgentCodeIn IS NULL") +
                    //    "\r\n"
                    //);
                }

                if (ParamIn.bData is SUNAppQRCodeDtlModel) {
                    UcAmountVM.wCurrCode = ((SUNAppQRCodeDtlModel)ParamIn.bData).currencyCode;
                    UcAmountVM.wAmount = (((SUNAppQRCodeDtlModel)ParamIn.bData).amount ?? 0) * 10000;
                }

                __isFromIVRAction = false;
                if (ParamIn.bFunctionCd == "MARKERIVR") {
                    string[] _amt = ParamIn.bMsg.Split(';');
                    UcAmountVM.wCurrCode = _amt[0];
                    UcAmountVM.wAmount = Convert.ToDecimal(_amt[1]);
                } else if (ParamIn is IVRActionVerifyRequestModel) {
                    __isFromIVRAction = true;
                    if (!string.IsNullOrEmpty(((IVRActionVerifyRequestModel)ParamIn).wSourceCurrCode)) {
                        wRateType = 'M';
                        MarkerActionType = "HOLD_STORE";
                        __SkipAmountTrigger = true;
                        UcAmountVM_Hold.wCurrCode = ((IVRActionVerifyRequestModel)ParamIn).wSourceCurrCode;
                        UcAmountVM_Hold.wAmount = ((IVRActionVerifyRequestModel)ParamIn).wSourceAmount;
                    }
                    __SkipAmountTrigger = true;
                    UcAmountVM.wCurrCode = ((IVRActionVerifyRequestModel)ParamIn).wCurrCode;
                    UcAmountVM.wAmount = ((IVRActionVerifyRequestModel)ParamIn).wAmount;
                    //OP#19745 加GUID 到LOG (eIVRActionVerifyRequestDtl.wTranGuid)
                    __IVRActionVerifyRequestDtlRid = ((IVRActionVerifyRequestModel)ParamIn).wIVRActionVerifyRequestDtlRid;
                } else if (ParamIn is FinancialCentreModel) {
                    //一條龍 Flow
                    MarkerActionType = ((FinancialCentreModel)ParamIn).MarkerActionType;
                    wRollingBatchGuid = ((FinancialCentreModel)ParamIn).wRollingBatchGuid;

                    wRollingCentreRefNo = ((FinancialCentreModel)ParamIn).wRollingCentreRefNo;
                    wRollingCentrePlayType = ((FinancialCentreModel)ParamIn).wRollingCentrePlayType;

                    wRollingAgentCodeIn = ((FinancialCentreModel)ParamIn).wRollingAgentCodeIn;
                    RollingDtl = ((FinancialCentreModel)ParamIn).RollingDtl;
                    wRateType = ((FinancialCentreModel)ParamIn).wRateType;

                    UcAmountVM.wSourceCurrCode = ((FinancialCentreModel)ParamIn).wSettleCurrCode;
                    UcAmountVM.wCurrCode = ((FinancialCentreModel)ParamIn).wCurrCode;
                    UcAmountVM.wAmount = ((FinancialCentreModel)ParamIn).wAmount;

                    IsLockRateType = true;
                    UcAmountVM.IsReadOnlywFxRate = true;
                    UcAmountVM.IsEnabledwCurrCode = false;

                    UcCustomerVM.wCustomerRID = ((FinancialCentreModel)ParamIn).wCustomerRID;
                    UcCustomerVM.wCustCName = ((FinancialCentreModel)ParamIn).wCustName;
                    wIDNo = ((FinancialCentreModel)ParamIn).wIDNo;


                    if (wRateType == 'M') {

                        UcAmountVM.wSourceFxRate = ((FinancialCentreModel)ParamIn).RollingDtl.wMthRate;
                        RaisePropertyChanged("IsRateTypeEnable");
                    }

                    //POKER
                    if (ParamIn.bFunctionCd == ViewModelCode.POKERCENTREDTL || ParamIn.bFunctionCd == ViewModelCode.POKERAGENTROLLLST) {
                        if (ParamIn.bType == "POKERPROS") {
                            MarkerActionType = "POKERPROS";
                        } else {
                            MarkerActionType = "POKER";
                        }
                        RaisePropertyChanged("Vis_MarkerActionType");
                        RaisePropertyChanged("Vis_PokerActionTypeLst");
                        RaisePropertyChanged("Vis_PokerProsActionTypeLst");
                        string[] _amt = ParamIn.bMsg.Split(';');
                        UcAmountVM.wCurrCode = _amt[0];
                        UcAmountVM.wAmount = Convert.ToDecimal(_amt[1]);
                        UcCustomerVM.wCustCName = _amt[2];
                        wRemark = ParamIn.bRefNo;
                        //IOUTranResult.wRollSource = "POKER";
                    }

                }

                if ((IOUTranResult == null && SPIOUTranResult == null) || IsPageActionNew) {
                    if (!IsPageActionNew) {
                        PageActionType = ActionType.INSERT;
                    }
                    //2019-04-09 電投或好E投加入系統備註, Format: [入場編號:3123456]
                    Gen_ExtendSysRemark();
                    if (ParamIn is MarkerModel) {
                        if (IsFlow) {
                            //Input from Flow, Set default value
                            switch (((MarkerModel)ParamIn).bFlowCd) {
                                case "BPlay":
                                case "SCMv3_BPlay":
                                    wTelebetTranDtlRowID = ((MarkerModel)ParamIn).wTelebetTranDtlRowID;
                                    wBPlayRefNo = ((MarkerModel)ParamIn).wBPlayRefNo;                                    
                                    wRateType = Convert.ToChar(((MarkerModel)ParamIn).wRateType);
                                    wRollingCentrePlayType = "B";
                                    if (((MarkerModel)ParamIn).bFlowCd == "SCMv3_BPlay") {
                                        wRollingCentrePlayType = "BE";//2019-03-28  電投用ShowType:A/B數/M 團 =  E / BE / BG
                                    }

                                    if (((MarkerModel)ParamIn).wHoldAmt > 0) {
                                        if (!string.IsNullOrEmpty(((MarkerModel)ParamIn).wRollSource)) {
                                            MarkerActionType = ((MarkerModel)ParamIn).wRollSource;

                                            if (((MarkerModel)ParamIn).wRollSource == "HOLD_STORE") {
                                                __SkipAmountTrigger = true;
                                                UcAmountVM_Hold.wCurrCode = ((MarkerModel)ParamIn).wCurrCode;
                                                UcAmountVM_Hold.wAmount = ((MarkerModel)ParamIn).wHoldAmt;
                                            } else {
                                                wTTLMaxIOUHoldAmt = ((MarkerModel)ParamIn).wHoldAmt;
                                            }
                                        }
                                    }

                                    if (wRateType == 'M') {
                                        UcAmountVM.wSourceCurrCode = ((MarkerModel)ParamIn).wSourceCurrCode;
                                        //OP#18294 直接跳入HOLD卡出M畫面
                                        if (((MarkerModel)ParamIn).wCapitalType == "C") {
                                            MarkerActionType = "HOLD_STORE";
                                            UcAmountVM_Hold.wCurrCode = ((MarkerModel)ParamIn).wSourceCurrCode;
                                        }
                                    }

                                    break;

                                case "Telebet":
                                    wTelbSessionID = ((MarkerModel)ParamIn).wSessionIDStr + "_" + ((MarkerModel)ParamIn).wTelebetRowID;
                                    wTelebetRid = ((MarkerModel)ParamIn).wTelebetRowID;
                                    wTelebetSessionID = ((MarkerModel)ParamIn).wSessionID;
                                    break;

                                case "TelebetB":
                                    wBPlayRefNo = ((MarkerModel)ParamIn).wBPlayRefNo;
                                    wTelbSessionID = ((MarkerModel)ParamIn).wSessionID + "_" + ((MarkerModel)ParamIn).wTelebetRowID;
                                    wTelebetRid = ((MarkerModel)ParamIn).wTelebetRowID;
                                    wTelebetSessionID = ((MarkerModel)ParamIn).wSessionID;

                                    if (((MarkerModel)ParamIn).wHoldAmt > 0) {
                                        if (!string.IsNullOrEmpty(((MarkerModel)ParamIn).wRollSource)) {
                                            MarkerActionType = ((MarkerModel)ParamIn).wRollSource;

                                            if (((MarkerModel)ParamIn).wRollSource == "HOLD_STORE") {
                                                __SkipAmountTrigger = true;
                                                UcAmountVM_Hold.wCurrCode = ((MarkerModel)ParamIn).wCurrCode;
                                                UcAmountVM_Hold.wAmount = ((MarkerModel)ParamIn).wHoldAmt;
                                            } else {
                                                wTTLMaxIOUHoldAmt = ((MarkerModel)ParamIn).wHoldAmt;
                                            }
                                        }
                                    }

                                    break;
                                case "Telebet_V2":
                                case "TelebetB_V2":
                                case "EasyBet":
                                    wBPlayRefNo = ((MarkerModel)ParamIn).wBPlayRefNo;
                                    wTelebetTranDtlRowID = ((MarkerModel)ParamIn).wTelebetTranDtlRowID;

                                    if (((MarkerModel)ParamIn).wHoldAmt > 0) {
                                        if (!string.IsNullOrEmpty(((MarkerModel)ParamIn).wRollSource)) {
                                            MarkerActionType = ((MarkerModel)ParamIn).wRollSource;

                                            if (((MarkerModel)ParamIn).wRollSource == "HOLD_STORE") {
                                                __SkipAmountTrigger = true;
                                                UcAmountVM_Hold.wCurrCode = ((MarkerModel)ParamIn).wCurrCode;
                                                UcAmountVM_Hold.wAmount = ((MarkerModel)ParamIn).wHoldAmt;
                                            } else {
                                                wTTLMaxIOUHoldAmt = ((MarkerModel)ParamIn).wHoldAmt;
                                            }
                                        }
                                    }
                                    break;

                                case "MTBWalletCashIn":// MTB Version
                                case "MTBEasyBetRequest":// MTB Version
                                case "EasyBetWallet_V3"://2018-11-14 R#52752  SCM V3 
                                case "SCMv3_EasyBet":
                                case "EasyBetWallet":
                                    wBPlayRefNo = ((MarkerModel)ParamIn).wBPlayRefNo;
                                    wTelebetWalletRowID = ((MarkerModel)ParamIn).wTelebetWalletRowID;

                                    if (((MarkerModel)ParamIn).wHoldAmt > 0) {
                                        if (!string.IsNullOrEmpty(((MarkerModel)ParamIn).wRollSource)) {
                                            MarkerActionType = ((MarkerModel)ParamIn).wRollSource;

                                            if (((MarkerModel)ParamIn).wRollSource == "HOLD_STORE") {
                                                __SkipAmountTrigger = true;
                                                UcAmountVM_Hold.wCurrCode = ((MarkerModel)ParamIn).wCurrCode;
                                                UcAmountVM_Hold.wAmount = ((MarkerModel)ParamIn).wHoldAmt;
                                            } else {
                                                wTTLMaxIOUHoldAmt = ((MarkerModel)ParamIn).wHoldAmt;
                                            }
                                        }
                                    }
                                    // MTB Version
                                    if (((MarkerModel)ParamIn).bFlowCd == "MTBWalletCashIn" || ((MarkerModel)ParamIn).bFlowCd == "MTBEasyBetRequest") {
                                        wMTBBatchGuid = ((MarkerModel)ParamIn).wMTBBatchGuid;
                                        wMTBRatio = ((MarkerModel)ParamIn).wMTBRatio;
                                        wPropsChipAgentCodeIn = ((MarkerModel)ParamIn).wPropsChipAgentCodeIn;
                                        GenTransferGuid("EBC");
                                    }
                                    break;
                                case "SCMv3_APlay":
                                    wTelebetTranDtlRowID = ((MarkerModel)ParamIn).wTelebetTranDtlRowID;
                                    wRollingCentrePlayType = "E";//2019-03-28  電投用ShowType:A/B數/M 團 =  E / BE / BG

                                    break;
                            }

                            UcAmountVM.wAmount = ((MarkerModel)ParamIn).wAmount;
                            UcAmountVM.wCurrCode = ((MarkerModel)ParamIn).wCurrCode;

                            UcCustomerVM.wCustomerRID = ((MarkerModel)ParamIn).wCustomerRID;

                            if (!string.IsNullOrEmpty(((MarkerModel)ParamIn).wRollingBatchGuid)) {
                                wRollingBatchGuid = ((MarkerModel)ParamIn).wRollingBatchGuid;

                                wRollingCentreRefNo = ((MarkerModel)ParamIn).wRollingCentreRefNo;
                            }

                            Cal_wHoldStoreRate();

                            if ((((MarkerModel)ParamIn).bFlowCd == "Telebet_V2" || ((MarkerModel)ParamIn).bFlowCd == "EasyBet") && ((MarkerModel)ParamIn).wHoldAmt > 0) {
                                UcAmountVM.wCurrCode = ((MarkerModel)ParamIn).wCurrCode;
                                UcAmountVM.wAmount = ((MarkerModel)ParamIn).wHoldAmt;
                            }
                        }
                    }
                }//end new record
                else { // edit
                       //2016-04-14 帳房要求不能修改金額 OP#1202
                    if (PageMarkerType == MarkerType.IOU) {
                        UcAmountVM.IsReadOnlywFxRate = UcAmountVM.IsReadOnlywAmount = true;
                    }
                    __LoadDataTrigger = false;

                    if (IOUTranResult != null) {
                        //IOUTranResult

                        if (IOUTranResult.wTranType.LastOrDefault() == 'R') {
                            IsReturnRecord = true;
                        }

                        if (IOUTranResult.wRollSource == "HOLD_COMM") {
                            MarkerActionType = "HOLD_COMM";
                        } else if (IOUTranResult.wRollSource == "TIMELY") {
                            MarkerActionType = "TIMELY";
                        } else if (IOUTranResult.wRollSource == "HOLD_STORE") {
                            MarkerActionType = "HOLD_STORE";
                        } else if (IOUTranResult.wMaxIOUHoldAmt > 0) {
                            MarkerActionType = "HOLD_MAXIOU";
                        } else if (IOUTranResult.wRollSource == "POKER") {
                            MarkerActionType = "POKER";
                            RaisePropertyChanged("Vis_MarkerActionType");
                            RaisePropertyChanged("Vis_PokerActionTypeLst");
                        } else {
                            MarkerActionType = "IOU";
                        }

                        UcAgentVM.wAgentCodeIn = IOUTranResult.wAgentCodeIn;
                        UcAgentVM_Rolling.wAgentCodeIn = IOUTranResult.wAgentCodeInRoll;

                        wBPlayRefNo = IOUTranResult.wBPlayRefNo;

                        //UcCompanyVM.wCompNo = IOUTranResult.wCompNo;
                        UcCompanyVM.wCageCodeIn = IOUTranResult.wCageCodeIn;

                        UcDateVM.wDate = IOUTranResult.wCurDateTime;
                        UcDateVM_Cage.wDate = IOUTranResult.wDate;
                        UcCustomerVM.wCustomerRID = IOUTranResult.wCustomerRowID;

                        wIDNo = IOUTranResult.wIDNo;
                        wRefNo = IOUTranResult.wRefNo;
                        wRateType = IOUTranResult.wRateType;

                        //UcAmountVM.wCompNo = IOUTranResult.wCompNo;
                        UcAmountVM.wCageCodeIn = IOUTranResult.wCageCodeIn;
                        UcAmountVM.wCurrCode = IOUTranResult.wCurrCode;
                        UcAmountVM.wSourceCurrCode = IOUTranResult.wSourceCurrCode;
                        UcAmountVM.wSourceFxRate = IOUTranResult.wSourceFxRate ?? 0;
                        UcAmountVM.wFxRate = IOUTranResult.wFxRate ?? 1;
                        UcAmountVM.wAmount = IOUTranResult.wAmount ?? 0;

                        wRemark = IOUTranResult.wRemark;
                        wIOUType = IOUTranResult.wIOUType;

                        wHoldStoreRate = IOUTranResult.wHoldStoreRate;
                        wCreditAgentCodeIn = IOUTranResult.wCreditAgentCodeIn;

                        wTotIOURateDiffAmount = IOUTranResult.wTotIOURateDiffAmount ?? 0;
                        if (IOUTranResult.wHoldStoreRate > 0) {
                            if (wRateType == 'M') {
                                UcAmountVM_Hold.MonthRateHoldCurrCode = UcAmountVM.wCurrCode;
                                UcAmountVM_Hold.IsMonthRateHold = true;
                            }
                            UcAmountVM_Hold.wAmount = IOUTranResult.wHoldStoreAmount ?? 0;
                            UcAmountVM_Hold.wCurrCode = IOUTranResult.wHoldStoreCurrCode;
                        }

                        if (IOUTranResult.wHasIOUBonus == 'Y') {
                            __TxtIOUFreezeOrReturn = Lang.txtIOUReturn;
                        }
                        wRemainFreezeAmount = IOUTranResult.wRemainFreezeAmount ?? 0;


                        if (wHoldYearMthopt.Where(q => q.Key == IOUTranResult.wHoldYearMth).Count() == 0) {
                            wHoldYearMthopt.Add(new Option() { Key = IOUTranResult.wHoldYearMth, Title = IOUTranResult.wHoldYearMth });
                        }
                        wHoldYearMthItem = wHoldYearMthopt.Where(q => q.Key == IOUTranResult.wHoldYearMth).FirstOrDefault();
                        //wHoldYearMth = IOUTranResult.wHoldYearMth;

                        LoadIOUTran_ByGuid(IOUTranResult.wGuid);
                    } else {
                        //SPIOUTranResult

                        if (SPIOUTranResult.wTranType.LastOrDefault() == 'R') {
                            IsReturnRecord = true;
                        }

                        if (SPIOUTranResult.wRollSource == "HOLD_COMM") {
                            MarkerActionType = "HOLD_COMM";
                        } else if (SPIOUTranResult.wRollSource == "TIMELY") {
                            MarkerActionType = "TIMELY";
                        } else if (SPIOUTranResult.wHoldStoreRate > 0) {
                            MarkerActionType = "HOLD_STORE";

                            UcAmountVM_Hold.wAmount = SPIOUTranResult.wHoldStoreAmount ?? 0;
                            UcAmountVM_Hold.wCurrCode = SPIOUTranResult.wHoldStoreCurrCode;
                        } else if (SPIOUTranResult.wMaxIOUHoldAmt > 0) {
                            MarkerActionType = "HOLD_MAXIOU";
                        } else {
                            MarkerActionType = "IOU";
                        }

                        UcAgentVM.wAgentCodeIn = SPIOUTranResult.wAgentCodeIn;
                        wSite = SPIOUTranResult.wSite;

                        wForeignTourNo = SPIOUTranResult.wForeignTourNo;
                        wOperateRefNo = SPIOUTranResult.wOperateRefNo;

                        //UcCompanyVM.wCompNo = SPIOUTranResult.wCompNo;
                        UcAmountVM.wCageCodeIn = SPIOUTranResult.wCageCodeIn;
                        wBetLocation = SPIOUTranResult.wBetLocation;

                        UcDateVM.wDate = IsReturnRecord ? SPIOUTranResult.wCurDateTime : SPIOUTranResult.wLoanDateTime;
                        UcDateVM_Cage.wDate = SPIOUTranResult.wDate;
                        UcDateVM_CheckOut.wDate = SPIOUTranResult.wCheckOutDateTime;

                        UcCustomerVM.wCustomerRID = SPIOUTranResult.wCustomerRowID;

                        wIDNo = SPIOUTranResult.wIDNo;
                        wRefNo = SPIOUTranResult.wRefNo;
                        wRateType = SPIOUTranResult.wRateType;

                        //UcAmountVM.wCompNo = SPIOUTranResult.wCompNo;
                        UcAmountVM.wCageCodeIn = SPIOUTranResult.wCageCodeIn;
                        UcAmountVM.wCurrCode = SPIOUTranResult.wCurrCode;
                        UcAmountVM.wFxRate = SPIOUTranResult.wFxRate ?? 1;
                        UcAmountVM.wAmount = SPIOUTranResult.wAmount ?? 0;

                        wRemark = SPIOUTranResult.wRemark;

                        wIOUType = SPIOUTranResult.wType;

                        wHoldStoreRate = SPIOUTranResult.wHoldStoreRate;
                        wCreditAgentCodeIn = SPIOUTranResult.wCreditAgentCodeIn;
                        //wTotIOURateDiffAmount = SPIOUTranResult.wTotIOURateDiffAmount ?? 0;
                        if (SPIOUTranResult.wHasIOUBonus == 'Y') {
                            __TxtIOUFreezeOrReturn = Lang.txtIOUReturn;
                        }
                        wRemainFreezeAmount = SPIOUTranResult.wRemainFreezeAmount ?? 0;

                        LoadIOUTran_ByGuid(SPIOUTranResult.wGuid);
                    }

                    wLabelDate = Share.Utils.DateTimeToString(UcDateVM.wDate);

                    __LoadDataTrigger = true;

                    RaisePropertyChanged("IsPageActionNew");
                    RaisePropertyChanged("IsEnabled");
                    RaisePropertyChanged("Vis_Freeze");
                    RaisePropertyChanged("Vis_FreezeIOUAmount");
                    RaisePropertyChanged("Vis_BtnReturn");

                    if (IsReturnRecord) {
                        IOUSourceOptList = new ObservableCollection<RollSourceModel>(RollSource.Options_RollSource_All);
                    }
                }//end edit record

                /***LoadData***/
                //還款記錄
                LoadIOUReturnRecords();

                //2020-04-15，OP#37040,查看紀錄時HIT中黑名單時需要彈出提示 
                if (_RowID > 0) {
                    //2024-05-06 Osborn fix, trace OP#476
                    var checklist = new BlackListCheckModel[] { new BlackListCheckModel { LogType = "AGENT", AgentCodeIn = UcAgentVM.wAgentCodeIn }, new BlackListCheckModel { LogType = "CUST", CustFromDB = "RollsMary", CustomerRID = IOUTranResult == null ? SPIOUTranResult.wCustomerRowID : IOUTranResult.wCustomerRowID } };
                    LoadBlackListInfoByMatchKey(UcCompanyVM.wCompNo, checklist, false);
                }

            } catch (Exception ex) {
                throw;
            }
        }

        private bool Before_Save() {
            if (ParamIn is MarkerModel) {
                if (((MarkerModel)ParamIn).bFlowCd != null) {
                    if (((MarkerModel)ParamIn).bFlowCd == "Telebet" || ((MarkerModel)ParamIn).bFlowCd == "TelebetB"
                    || ((MarkerModel)ParamIn).bFlowCd == "Telebet_V2" || ((MarkerModel)ParamIn).bFlowCd == "TelebetB_V2"
                    || ((MarkerModel)ParamIn).bFlowCd == "EasyBet") {
                        if (UcAmountVM.wCurrCode != ((MarkerModel)ParamIn).wCurrCode) {
                            ShowMessage(DialogType.Caution, Lang.global_msgInputCurrCodeError);
                            return false;
                        }
                    }
                }
            }

            //OP#28265,2019-05-17,SCMv3出碼兩種來源，check金額相符
            if (ParamIn.bFlowCd == "SCMv3_APlay" && ParamIn.bType == "CHIPB_MARKER") {
                if (UcAmountVM.wCurrCode != ((MarkerModel)ParamIn).wCurrCode || UcAmountVM.wAmount != ((MarkerModel)ParamIn).wAmount) {
                    ShowMessage(DialogType.Warning, Lang.msgInputCurrCodeAmtError);
                    return false;
                }
            }

            if (ParamIn.bFlowCd == "MTBWalletCashIn") {
                if (UcAmountVM.wCurrCode != ((MarkerModel)ParamIn).wCurrCode || UcAmountVM.wAmount != ((MarkerModel)ParamIn).wAmount) {
                    ShowMessage(DialogType.Warning, Lang.msgInputCurrCodeAmtError);
                    return false;
                }
            }

            if (!Validation()) return false;

            if (_CheckedCustomer != UcCustomerVM.wCustCName && ParamIn.bActionType == ActionType.INSERT) {
                //2019-09-17 如果沒有check過，這裡check一次
                var checklist = new BlackListCheckModel[] { new BlackListCheckModel { LogType = "CUST", CustFromDB = "RollsMary", CustomerRID = UcCustomerVM.wCustomerRID, CustName = UcCustomerVM.wCustCName, CustIDNo = UcCustomerVM.wIDNo } };
                LoadBlackListInfoByMatchKey(UcCompanyVM.wCompNo, checklist, true);
                _CheckedCustomer = UcCustomerVM.wCustCName;
            }

            if (IsReturnIOUNotify) {
                return MessageBox.Show(Lang.msgAskConfirmTelInformUpLvl, "", MessageBoxButton.OKCancel) == MessageBoxResult.OK;
            }

            //* 14. ONETIME_ROLLING - 金額必需一樣
            if (InstantRebateApplication != null) {
                if (Math.Round(UcAmountVM.wAmount) != InstantRebateApplication.AppliedAmt) {
                    ShowMessage(DialogType.Caution, string.Concat(Lang.global_msgInputAmountError, "-", Lang.txRollingApplicationAmt));
                    return false;
                }

            }

            return true;
        }

        private bool Validation() {
            if (UcCompanyVM.wCageCodeIn != LoginInfo.wCageCodeIn) {
                ShowMessage(DialogType.Caution, Lang.global_msgInfoCannotEditOtherCompanyData);
                return false;
            }

            if (IOUSplitLst == null) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgErrFieldCannotBeZero, Lang.wRollSource));
                return false;
            }

            return DoValidation(new Dictionary<string, bool>() {
                        {string.Format(Lang.global_msgInfoFieldInputMissing,UcAgentVM.wAgentCodeText), UcAgentVM.wAgentCodeIn==null},
                        {string.Format(Lang.global_msgInfoFieldInputMissing,Lang.wBorrower),UcCustomerVM==null||string.IsNullOrEmpty(UcCustomerVM.wCustCName)},
                        {string.Format(Lang.global_msgErrFieldCannotBeZero,UcAmountVM.wTxtAmount),(UcAmountVM.wAmount==0) },
                        {string.Format(Lang.global_msgErrFieldCannotBeZero,UcAmountVM_Hold.wTxtAmount),UcAmountVM_Hold.wAmount==0 && MarkerActionType == "HOLD_STORE" },
                        {string.Format(Lang.global_msgErrFieldCannotBeZero,Lang.wMaxIOUHoldAmt),wTTLMaxIOUHoldAmt==0 && MarkerActionType == "HOLD_MAXIOU" },
                        {string.Format(Lang.global_msgInfoFieldSelectMissing,Lang.wIOUType) ,string.IsNullOrEmpty(wIOUType)},
                        {string.Format(Lang.global_msgInfoFieldSelectMissing,Lang.wTranType) ,SelectTranTypeItem == null},
                        {string.Format(Lang.global_msgInfoFieldSelectMissing,Lang.wCurrCode) ,string.IsNullOrEmpty(UcAmountVM.wCurrCode)},
                        {string.Format(Lang.global_msgInfoFieldInputMissing,Lang.wCreditDay),IOUSplitLst.Where(q => q.wCreditDay < 0).Count() > 0},
                        {string.Format(Lang.global_msgInfoFieldInputMissing,Lang.wPenaltyRate),IOUSplitLst.Where(q => q.wPenaltyRate < 0).Count() > 0},
                        {string.Format(Lang.global_msgErrFieldCannotBeZero,Lang.wRollSource), (IOUSplitLst.Count() == 0) },
                        {string.Format(Lang.global_msgInfoFieldInputMissing,Lang.wRollSource), (IOUSplitLst.Where(q => string.IsNullOrEmpty(q.wRollSource)).Count() > 0) },
                        {Lang.global_msgInputAmountError,IOUSplitLst.Sum(s => s.wPendingAmount) != UcAmountVM.wAmount && IsEnabled },
                        {Lang.msgDuplicate_IOUSource,IOUSplitLst.GroupBy(g => new {g.wAgentCodeIn , g.wRollSource }).Count() != IOUSplitLst.Count() },
                        {Lang.msgMarkerMorethenAvaChip,MarkerActionType == "HOLD_STORE" && UcAmountVM_Hold.wAmountHKD > wTtlAvaStoreChip },
                        {string.Format(Lang.global_msgInfoFieldInputMissing,Lang.wHoldYearMth), Vis_HoldYearMth && string.IsNullOrEmpty(wHoldYearMth) },
                    });
        }

        private async void Print(long wRowID) {
            await BaseSinglePrint(wRowID, (PageMarkerType == MarkerType.IOU || PageMarkerType == MarkerType.CH) ? TransferType.IOU.ToString() : TransferType.SPIOU.ToString());
        }

        private void SaveData(bool isPrint = false) {
            TransferCentreModel pTCM = new Base.Model.TransferCentreModel();
            pTCM.pGUID = TransferGuid;

            TransferModel pTM = new TransferModel();
            pTM.wCustomerRid = UcCustomerVM.wCustomerRID;
            pTM.wDepositor = UcCustomerVM.wCustCName;
            pTM.wIDNo = wIDNo;
            pTM.wFuncCd = FunctionCd;
            pTM.TransferDtl = new System.Collections.Generic.List<TransferModelDtl>();
            pTM.wRollingBatchGuid = wRollingBatchGuid;
            pTM.wRollingCentreRefNo = wRollingCentreRefNo;
            pTM.wRollingCentrePlayType = wRollingCentrePlayType;
            pTM.wRollingAgentCodeIn = wRollingAgentCodeIn;
            pTM.RollingDtl = RollingDtl;
            pTM.wRequestRID = wRequestRID;
            pTM.wIsHiddenPlay = wIsHiddenPlay;
            // MTB Version
            pTM.wMTBBatchGuid = wMTBBatchGuid;
            pTM.wMTBRatio = wMTBRatio;

            //是否中了黑名單
            pTM.wIsBlackListTran = CheckIsBlackListTran(UcAgentVM.wAgentCodeIn, UcCustomerVM.wCustomerRID, UcCustomerVM.wCustCName);

            //及時M
            if (InstantRebateApplication != null && Vis_APPRefNo) {
                pTM.wAppRID = InstantRebateApplication.RowID;
            }

            TransferModelExtend TCME = new TransferModelExtend();
            TCME.FinancialTranType = "";
            TCME.ActionType = MarkerActionType;
            int _TranID = 1;
            int _tmpDtlCount = 1;

            #region "Create"

            if (IsPageActionNew) {
                foreach (var item in IOUSplitLst) {
                    List<IOUTranSourceDtl> _IOUSourceDtl = new List<IOUTranSourceDtl> { };
                    foreach (var subitem in IOUSplitLst_SubIOUSource.Where(q => q.wRefRID == item.RowID)) {
                        _IOUSourceDtl.Add(new IOUTranSourceDtl() {
                            DtlID = _tmpDtlCount,
                            wRefRID = subitem.wRefRID,
                            wAmount = subitem.wAmount,
                            wIOUSource = subitem.wIOUSource,
                            wIOUContractNo = PageMarkerType != MarkerType.CH ? subitem.wContractNo : "",
                            wCashIOUContractNo = PageMarkerType == MarkerType.CH ? subitem.wContractNo : "",
                            wMaxIOUHoldAmt = item.wMaxIOUHoldAmt * subitem.wAmount / IOUSplitLst_SubIOUSource.Where(q => q.wRefRID == item.RowID).Sum(s => s.wAmount),
                            wCreditAgentCodeIn = subitem.wAgentCodeIn
                        });
                    }

                    decimal _MthRateToHKD = 1;
                    if (UcAmountVM.IsMonthRate) {
                        _MthRateToHKD = SysInfo.CurrencyList_All.Where(q => q.wCurrCode == UcAmountVM.wSourceCurrCode && q.wToCurrCode == "HKD").Select(x => x.wFxRate).FirstOrDefault() ?? 1;
                    }

                    //Gen FROM Record
                    pTM.TransferDtl.Add(new TransferModelDtl() {
                        TranID = _TranID,
                        DtlID = _tmpDtlCount,
                        wTranSeq = _tmpDtlCount,
                        wTransferTranType = TransferTranType.FROM,
                        wTransferType = (Vis_IOU ? TransferType.IOU : TransferType.SPIOU),
                        RowID = -1,
                        wAgentCodeIn = UcAgentVM.wAgentCodeIn,
                        wType = wIOUType,
                        wCompNo = UcCompanyVM.wCompNo,
                        wCageCodeIn = UcCompanyVM.wCageCodeIn,
                        wCounter = LoginInfo.wCounter,
                        wAmount = item.wAmount,
                        wCurrCode = UcAmountVM.wCurrCode,
                        wFxRate = UcAmountVM.wFxRate,
                        wFxRateToHKD = UcAmountVM.IsMonthRate ? UcAmountVM.wSourceFxRate * _MthRateToHKD : UcAmountVM.wFxRate,
                        wRefNo = wRefNo,
                        wRemark = wRemark,
                        //2019-04-09 電投或好E投綜合理財或Marker加入系統備註, Format: [入場編號:3123456]
                        wSysRemark = wExtendSysRemark,
                        IOUDtl = new IOUTranDtl() {
                            DtlID = _tmpDtlCount,
                            wTranType = item.wTranType,
                            wAgentCodeInRoll = UcAgentVM_Rolling.wAgentCodeIn,
                            wCreditDay = item.wCreditDay,
                            wPenaltyRate = item.wPenaltyRate,
                            wBadDebt = item.wBadDebt,
                            wBPlayRefNo = wBPlayRefNo,
                            wOperateRefNo = wOperateRefNo,
                            wForeignTourNo = wForeignTourNo,
                            wConditionType = item.wConditionType,
                            wTelbSessionID = wTelbSessionID,
                            wTelebetRid = wTelebetRid,
                            wTelebetSessionID = wTelebetSessionID,
                            wRollSource = item.wRollSource,
                            wIOUContractNo = PageMarkerType != MarkerType.CH ? item.wContractNo : "",
                            wCashIOUContractNo = PageMarkerType == MarkerType.CH ? item.wContractNo : "",
                            wRateType = wRateType,
                            wHoldStoreRate = Vis_HoldStoreAmt ? wHoldStoreRate : 0,
                            wMaxIOUHoldAmt = item.wMaxIOUHoldAmt,
                            wCreditAgentCodeIn = item.wAgentCodeIn,
                            wCheckOutDateTime = UcDateVM_CheckOut.wDate,
                            wOrgDate = UcDateVM.wDate,
                            wSite = wSite,
                            wAmountForeign = item.wAmount,
                            wBetLocation = wBetLocation,
                            wFxRateHKD = UcAmountVM.wFxRate,
                            wSourceCurrCode = UcAmountVM.IsMonthRate ? UcAmountVM.wSourceCurrCode : UcAmountVM.wCurrCode,
                            wSourceFxRate = UcAmountVM.IsMonthRate ? UcAmountVM.wSourceFxRate : 1,
                            wIOUDialRID = LoginInfo.wIOUCallingList_RowID,
                            wHoldYearMth = Vis_HoldYearMth ? wHoldYearMth : ""
                        },

                        IOUSourceDtl = _IOUSourceDtl
                    });
                    _tmpDtlCount++;

                    //Gen To Record
                    pTM.TransferDtl.Add(new TransferModelDtl() {
                        TranID = _TranID,
                        DtlID = _tmpDtlCount,
                        wTranSeq = _tmpDtlCount,
                        wTransferTranType = TransferTranType.TO,
                        wTransferType = TransferType.CASH,
                        RowID = 0,
                        wAgentCodeIn = UcAgentVM_Rolling.wAgentCodeIn,
                        wType = "",
                        wCompNo = UcCompanyVM.wCompNo,
                        wCageCodeIn = UcCompanyVM.wCageCodeIn,
                        wCounter = LoginInfo.wCounter,
                        wAmount = item.wAmount,
                        wCurrCode = UcAmountVM.wCurrCode,
                        wFxRate = UcAmountVM.wFxRate,
                        wRefNo = "",
                        wRemark = wRemark,
                        //2019-04-09 電投或好E投綜合理財或Marker加入系統備註, Format: [入場編號:3123456]
                        wSysRemark = wExtendSysRemark
                    });

                    _tmpDtlCount++;
                    _TranID++;
                }

                // MTB Version
                if (IsFlow) {
                    if (((MarkerModel)ParamIn).bFlowCd == "MTBWalletCashIn" || ((MarkerModel)ParamIn).bFlowCd == "MTBEasyBetRequest") {

                        //FM
                        pTM.TransferDtl.Add(new TransferModelDtl() {
                            TranID = _TranID,
                            DtlID = _tmpDtlCount,
                            wTranSeq = _tmpDtlCount,
                            wTransferTranType = TransferTranType.FROM,
                            wTransferType = TransferType.CASH,
                            RowID = 0,
                            wAgentCodeIn = wPropsChipAgentCodeIn,
                            wType = "CASH",
                            wCompNo = LoginInfo.wCompNo,
                            wCageCodeIn = LoginInfo.wCageCodeIn,
                            wCounter = LoginInfo.wCounter,
                            wAmount = UcAmountVM.wAmount,
                            wCurrCode = UcAmountVM.wCurrCode,
                            wFxRate = 1,
                            wFxRateToHKD = SysInfo.CurrencyList.Where(q => q.wCurrCode == UcAmountVM.wCurrCode & q.wToCurrCode == "HKD").Select(s => s.wFxRate).FirstOrDefault() ?? 1,
                            wRefNo = "",
                            wRemark = wRemark,
                            wSysRemark = wExtendSysRemark,
                            ChipDtl = new ChipTranDtl() { DtlID = _tmpDtlCount }
                        });

                        _tmpDtlCount++;

                        //To
                        pTM.TransferDtl.Add(new TransferModelDtl() {
                            TranID = _TranID,
                            DtlID = _tmpDtlCount,
                            wTranSeq = _tmpDtlCount,
                            wTransferTranType = TransferTranType.TO,
                            wTransferType = TransferType.CHIP,
                            RowID = 0,
                            wAgentCodeIn = wPropsChipAgentCodeIn,
                            wType = "B",
                            wCompNo = LoginInfo.wCompNo,
                            wCageCodeIn = LoginInfo.wCageCodeIn,
                            wCounter = LoginInfo.wCounter,
                            wAmount = UcAmountVM.wAmount,
                            wCurrCode = UcAmountVM.wCurrCode,
                            wFxRate = 1,
                            wFxRateToHKD = SysInfo.CurrencyList.Where(q => q.wCurrCode == UcAmountVM.wCurrCode & q.wToCurrCode == "HKD").Select(s => s.wFxRate).FirstOrDefault() ?? 1,
                            wRefNo = "",
                            wRemark = wRemark,
                            wSysRemark = wExtendSysRemark,
                            ChipDtl = new ChipTranDtl() { DtlID = _tmpDtlCount, wStoreType = "STORE_C_N" }
                        });

                        _tmpDtlCount++;
                        _TranID++;
                    }
                }
                //-------------------------------------------------------------------

                //Hold 卡
                if (MarkerActionType == "HOLD_STORE") {
                    pTM.TransferDtl.Add(new TransferModelDtl() {
                        TranID = _TranID,
                        DtlID = _tmpDtlCount,
                        wTranSeq = _tmpDtlCount,
                        wTransferTranType = TransferTranType.TO,
                        wTransferType = TransferType.CAPITAL,
                        RowID = 0,
                        wAgentCodeIn = UcAgentVM.wAgentCodeIn,
                        wType = "H",
                        wCompNo = UcCompanyVM.wCompNo,
                        wCageCodeIn = UcCompanyVM.wCageCodeIn,
                        wCounter = LoginInfo.wCounter,
                        wAmount = UcAmountVM_Hold.wAmount,
                        wCurrCode = UcAmountVM_Hold.wCurrCode,
                        wFxRate = UcAmountVM_Hold.wFxRate,
                        wFxRateToHKD = UcAmountVM_Hold.wFxRate,
                        wRefNo = wRefNo,
                        wRemark = wRemark,
                        //2019-04-09 電投或好E投綜合理財或Marker加入系統備註, Format: [入場編號:3123456]
                        wSysRemark = wRemark + wExtendSysRemark,
                        CapitalDtl = new CapitalTranDtl() {
                            DtlID = _tmpDtlCount
                            ,
                            wBPlayRefNo = wBPlayRefNo
                            ,
                            wForeignRefNo = wForeignTourNo
                            ,
                            wOperateRefNo = wOperateRefNo
                            ,
                            wIOURefNo = ""
                            ,
                            wIOURid = -1
                            ,
                            wIOUType = wIOUType
                        }
                    });
                }
            }

            #endregion "Create"

            #region "Update"

            else {
                //Check Amount for send sms
                //pTM.pSendSMS = __wAmount != UcAmountVM.wAmount;
                pTM.pSendSMS = false;

                foreach (var item in IOUSplitLst) {
                    pTM.TransferDtl.Add(new TransferModelDtl() {
                        TranID = _TranID,
                        DtlID = _tmpDtlCount,
                        wTranSeq = _tmpDtlCount,
                        wTransferTranType = TransferTranType.UPDATE,
                        wTransferType = (Vis_IOU ? TransferType.IOU : TransferType.SPIOU),
                        RowID = item.RowID,
                        wAgentCodeIn = UcAgentVM.wAgentCodeIn,
                        wType = wIOUType,
                        wCompNo = UcCompanyVM.wCompNo,
                        wCageCodeIn = UcCompanyVM.wCageCodeIn,
                        wCounter = LoginInfo.wCounter,
                        wAmount = item.wAmount,
                        wCurrCode = UcAmountVM.wCurrCode,
                        wFxRate = UcAmountVM.wFxRate,
                        wRefNo = item.wRefNo,
                        wRemark = wRemark,

                        IOUDtl = new IOUTranDtl() {
                            DtlID = _tmpDtlCount,
                            wTranType = item.wTranType,
                            wAgentCodeInRoll = UcAgentVM_Rolling.wAgentCodeIn,
                            wCreditDay = item.wCreditDay,
                            wPenaltyRate = item.wPenaltyRate,
                            wBadDebt = item.wBadDebt,
                            wBPlayRefNo = wBPlayRefNo,
                            wOperateRefNo = wOperateRefNo,
                            wForeignTourNo = wForeignTourNo,
                            wConditionType = item.wConditionType,
                            wTelbSessionID = wTelbSessionID,
                            wTelebetRid = wTelebetRid,
                            wTelebetSessionID = wTelebetSessionID,
                            wRollSource = item.wRollSource,
                            wIOUContractNo = PageMarkerType != MarkerType.CH ? item.wContractNo : "",
                            wCashIOUContractNo = PageMarkerType == MarkerType.CH ? item.wContractNo : "",
                            wRateType = wRateType,
                            wHoldStoreRate = Vis_HoldStoreAmt ? wHoldStoreRate : 0,
                            wMaxIOUHoldAmt = item.wMaxIOUHoldAmt,
                            wCreditAgentCodeIn = item.wAgentCodeIn,
                            wCheckOutDateTime = UcDateVM_CheckOut.wDate,
                            wOrgDate = UcDateVM.wDate,
                            wSite = wSite,
                            wAmountForeign = UcAmountVM.wAmount,
                            wBetLocation = wBetLocation,
                            wFxRateHKD = UcAmountVM.wFxRate
                        }
                    });

                    _tmpDtlCount++;
                    _TranID++;
                }
            }

            #endregion "Update"

            pTCM.pTM = pTM;
            pTCM.pTME = TCME;
            if (__isOnlyUpdatePhoto && IsPageActionNew) {
                Save_Image(IOUTranResult.wCustomerRowID.ToString(), isPrint);
                Run_CloseCommand();
                return;
            }

            if (IsFlow) {
                if (pTCM.pTME == null) {
                    pTCM.pTME = new TransferModelExtend();
                }
                pTCM.pTME.FlowCd = ((MarkerModel)ParamIn).bFlowCd;
                if (ParamIn.bActionType == ActionType.INSERT) {
                    if (((MarkerModel)ParamIn).bFlowCd == "SCMv3_APlay" || ((MarkerModel)ParamIn).bFlowCd == "SCMv3_BPlay") {
                        pTCM.pTME.TelebetTranDtlRowID = wTelebetTranDtlRowID;
                        pTCM.pTME.ActionType = "MARKER";//((MarkerModel)ParamIn).bType;
                    } else if (((MarkerModel)ParamIn).bFlowCd == "EasyBetWallet_V3" || ((MarkerModel)ParamIn).bFlowCd == "SCMv3_EasyBet" || ((MarkerModel)ParamIn).bFlowCd == "MTBEasyBetRequest") {
                        pTCM.pTME.wTelebetWalletRowID = wTelebetWalletRowID;
                        pTCM.pTME.ActionType = "MARKER";//這個是動作，可以知道好E投錢包這次的操作，表示要update 到TelebetWalletTran的UUIDMarker
                    }
                }
            }

            if (ParamIn.bFunctionCd == ViewModelCode.POKERCENTREDTL) {
                if (pTCM.pTME == null) {
                    pTCM.pTME = new TransferModelExtend();
                }
                pTCM.pTME.FlowCd = ViewModelCode.POKERCENTREDTL;
                pTCM.pTME.PokerTranCentreRowID = ((ModelBase)ParamIn.bData).bRowID;
                pTCM.pTME.RecType = ((ModelBase)ParamIn.bData).bType;
                string[] _amt = ParamIn.bMsg.Split(';');
                pTCM.pTME.CardCode = _amt[3];
            }

            if (ParamIn.bFunctionCd == ViewModelCode.POKERAGENTROLLLST) {
                if (pTCM.pTME == null) {
                    pTCM.pTME = new TransferModelExtend();
                }
                pTCM.pTME.FlowCd = ViewModelCode.POKERAGENTROLLLST;
                pTCM.pTME.PokerTranCentreRowID = ((ModelBase)ParamIn.bData).bRowID;
                pTCM.pTME.RecType = ((ModelBase)ParamIn.bData).bType;
                string[] _amt = ParamIn.bMsg.Split(';');
                pTCM.pTME.CardCode = _amt[3];


            }

            bool _RtnResult = Set_Transfer(ref pTCM, true);

            if (_RtnResult) {
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);

                //sendMessage
                if (LoginInfo.wIsCounter) {
                    Func.SendMoniterMessage(new DualMonDataModel() {
                        wAgentCode = UcAgentVM.wAgentCode,
                        wAgentCName = UcAgentVM.wAgentCName,
                        wType = "IOU",
                        wTranType = SelectTranTypeItem.Key,
                        wAmount = UcAmountVM.wAmount,
                        //wTotalAmount = (UcCustomerVM.wCustCName == UcAgentVM.wAgentCName || __AuthLst.Where(q => q.wCName == UcCustomerVM.wCustCName).Any()) ? IOUTranResult.wAgentSelfTotalAmount : null
                    });
                }

                long _tempRowId = pTCM.TransferCentreResult.Where(x => x.wTranType == SelectTranTypeItem.Key).Select(p => p.RowID).FirstOrDefault() ?? -1;

                if (pTCM.TransferCentreResult != null && pTCM.TransferCentreResult.Count() > 0) {
                    if ((pTCM.TransferCentreResult.Select(s => s.RowID).FirstOrDefault() ?? 0) > 0) {
                        long _rid = pTCM.TransferCentreResult.Select(s => s.wCustomerRID).FirstOrDefault() ?? 0;
                        UcPhotoVM.SaveFile(_rid.ToString(), base.UpdateUserRid ?? 0);
                    }
                }

                if (IsFlow) {
                    if ((((MarkerModel)ParamIn).bFlowCd) == "Telebet_V2" || (((MarkerModel)ParamIn).bFlowCd) == "TelebetB_V2" || (((MarkerModel)ParamIn).bFlowCd) == "EasyBet"
                        || (((MarkerModel)ParamIn).bFlowCd) == "EasyBetWallet" || (((MarkerModel)ParamIn).bFlowCd) == "EasyBetWallet_V3" || (((MarkerModel)ParamIn).bFlowCd) == "SCMv3_EasyBet") {
                        string _iouGuid = pTCM.TransferCentreResult.Any(x => x.wTransferType == "IOU") ? pTCM.pGUID : "";
                        string _HoldRefNo = pTCM.TransferCentreResult.Where(x => x.wTransferType == "CAPITAL").Select(p => p.wRefNo).FirstOrDefault() ?? "";
                        if ((((MarkerModel)ParamIn).bFlowCd) == "EasyBetWallet") {
                            UpdateTelebetAgentWalletTran(_iouGuid, _HoldRefNo);
                        }
                        //else if ((((MarkerModel)ParamIn).bFlowCd) == "EasyBetWallet_V3") {//已經改為在wcf call了，另外，這個時候不需要發SMS，因為錢包的狀態還沒完成
                        //    //2018-11-14 R#52752  SCM V3 
                        //    //未完成
                        //    UpdateTelebetWalletTran(_iouGuid, _HoldRefNo);
                        //} else if ((((MarkerModel)ParamIn).bFlowCd) == "SCMv3_EasyBet") {
                        //    UpdateTelebetWalletTran(_iouGuid, _HoldRefNo);
                        //} 
                        else {
                            UpdateTelebetTranDtl(_iouGuid, _HoldRefNo);
                        }

                    }
                }
                //OP#19745 加GUID 到LOG (eIVRActionVerifyRequestDtl.wTranGuid)
                if (__isFromIVRAction) {
                    string _iouGuid = pTCM.TransferCentreResult.Any(x => x.wTransferType == "IOU") ? pTCM.pGUID : "";
                    UpdateIVRActionVerifyRequestDtl(_iouGuid);
                }

                if (_tempRowId > 0) {
                    ParamIn.bRowID = _tempRowId;
                    ParamIn.bActionType = ActionType.UPDATE;
                } else {
                    __isOnlyUpdatePhoto = true;
                }

                if (UcCustomerVM.UcPhotoVM.NewPhoto) {
                    if (!__isOnlyUpdatePhoto) {
                        LoadData();
                    }
                    //Save Image
                    string _customerRID = pTCM.TransferCentreResult.Where(x => x.wTranType == SelectTranTypeItem.Key).FirstOrDefault().wCustomerRID.ToString();
                    UcCustomerVM.wCustomerRID = pTCM.TransferCentreResult.Where(x => x.wTranType == SelectTranTypeItem.Key).FirstOrDefault().wCustomerRID;
                    Save_Image(_customerRID, isPrint);
                } else {
                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                }

                if (isPrint) {
                    //方法裏有close
                    BasePrint(pTCM.TransferCentreResult);
                } else {
                    Run_CloseCommand(_RtnResult);
                }
            }
        }

        private async void LoadAuth() {
            GetAgentAuthByCodeInRt _rt = new GetAgentAuthByCodeInRt() { pAgentCodeIn = UcAgentVM.wAgentCodeIn, pType = "IOU" };
            GetAgentAuthByCodeInRp _rp = await __repository.GetAgentAuthByCodeIn(_rt);
            if (_rp.msg == "OK" && _rp.wRecordCount > 0) {
                __AuthLst = _rp.wLst.ToList();
            }
        }

        private void Save_Image(string pCustomerRID, bool pIsPrint) {
            if (UcCustomerVM.UcPhotoVM.SaveFile(pCustomerRID)) {
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
            }
        }

        private async void LoadAgentIOUConctractNo(string pAgentCodeIn, string pIOUType, long pRowID, string pActionType = "") {
            GetAgentIOUContractNoListRt _rt = new GetAgentIOUContractNoListRt() {
                pAgentCodeIn = pAgentCodeIn,
                pIOUType = pIOUType,
                pRowID = pRowID,
                pAction = pActionType
            };
            GetAgentIOUContractNoListRp _rp = await __repository.GetAgentIOUContractNoList(_rt);
            if (_rp.msg == "OK") {
                if (_rp.wRecordCount > 0) {
                    AgentConTractNoLstResult = new ObservableCollection<GetAgentIOUContractNoListResult>(_rp.wLst);
                } else {
                    AgentConTractNoLstResult = new ObservableCollection<GetAgentIOUContractNoListResult>();
                }
            } else {//end _rp.msg=="OK"
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rp.msg);
            }

            //if (wIOUType == "IOU") {
            //    SelectedAgentIOUContractNo = IOUTranResult.wIOUContractNo;
            //}
        }

        private void LoadIOUConctractNo(string pAgentCodeIn, string pIOUType) {
            GetIOUContractNoRt _rt = new GetIOUContractNoRt() {
                pAgentCodeIn = pAgentCodeIn,
                pIOUType = pIOUType
            };
            GetIOUContractNoRp _rp = __repository.GetIOUContractNo(_rt);
            if (_rp.msg == "OK") {
                if (_rp.wRecordCount > 0) {
                    IOUConTractNoResult = new ObservableCollection<GetIOUContractNoResult>(_rp.wLst);
                } else {
                    IOUConTractNoResult = new ObservableCollection<GetIOUContractNoResult>();
                }
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
            }
        }

        private async void LoadIOUTran_ByGuid(string pGuid) {
            GetIOUTran_ByGuidRp _rp = await __repository.GetIOUTran_ByGuidAsync(new GetIOUTran_ByGuidRt() { pGuid = pGuid });
            if (_rp.msg == "OK") {
                if (_rp.wRecordCount > 0) {
                    Create_IOUSplitLst();

                    if (AgentLst == null) {
                        List<Option> _rtn = new List<Option>();

                        foreach (var item in _rp.wLst) {
                            _rtn.Add(new Option() { Key = item.wAgentCodeIn, Title = item.wAgentCode_Display });
                        }

                        AgentLst = _rtn;
                    }

                    foreach (var item in _rp.wLst) {
                        IOUSplitLst.Add(new IOUSplitModel() {
                            wAgentCodeIn = item.wAgentCodeIn,
                            wAgentCode_Display = item.wAgentCode_Display,
                            RowID = item.RowID,
                            wRefNo = item.wRefNo,
                            wDisplayAmount = item.wDisplayAmount,
                            wAmount = item.wAmount,
                            wPendingAmount = item.wPendingAmount,
                            wPenaltyRtnAmount = item.wPenaltyRtnAmount,
                            wPenaltyAmount = item.wPenaltyAmount,
                            wTTLPendingAmount = item.wTTLPendingAmount,
                            wMaxIOUHoldAmt = item.wMaxIOUHoldAmt,
                            wTTLMaxIOUHoldAmt = item.wTTLMaxIOUHoldAmt,
                            wTranType = item.wTranType,
                            wRollSource = item.wRollSource,
                            wContractNo = item.wContractNo,

                            wCreditDay = item.wCreditDay,
                            wPenaltyRate = item.wPenaltyRate,
                            wBadDebt = item.wBadDebt,

                            wConditionType = item.wConditionType
                        });

                        if (wRefNo == item.wRefNo) {
                            wPendingAmount = item.wPendingAmount;
                            wMaxIOUHoldAmt = item.wMaxIOUHoldAmt;
                        }

                        wTTLPendingAmount = item.wTTLPendingAmount;
                        wTTLMaxIOUHoldAmt = item.wTTLMaxIOUHoldAmt;

                        wMaxPenaltyAmount = item.wTTLPenalty;

                        //OP#38950 綜合借貸 顯示個人借貸利息到期日
                        wTTLPenalty_CH_ExpiryDate = item.wTTLPenalty_CH_ExpiryDate;
                    }

                    foreach (var item in IOUSplitLst.ToList()) {
                        OrgIOUSplitLst.Add(item);
                    }
                } else {
                    IOUConTractNoResult = new ObservableCollection<GetIOUContractNoResult>();
                }

                LoadIOUTranSource_ByGuid(pGuid);
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
            }
        }

        private async void LoadIOUTranSource_ByGuid(string pGuid) {
            GetIOUTranSource_ByGuidRp _rp = await __repository.GetIOUTranSource_ByGuidAsync(new GetIOUTran_ByGuidRt() { pGuid = pGuid });
            if (_rp.msg == "OK") {
                if (_rp.wRecordCount > 0) {
                    IOUSplitLst_SubIOUSource = new ObservableCollection<IOUSplitModel>();

                    foreach (var item in _rp.wLst) {
                        IOUSplitLst_SubIOUSource.Add(new IOUSplitModel() {
                            wAgentCodeIn = item.wAgentCodeIn,
                            wAgentCode_Display = item.wAgentCode_Display,
                            RowID = item.RowID,
                            wRefNo = item.wRefNo,
                            wDisplayAmount = item.wDisplayAmount,
                            wAmount = item.wAmount,
                            wPendingAmount = item.wPendingAmount,
                            wTTLPendingAmount = item.wTTLPendingAmount,
                            wMaxIOUHoldAmt = item.wMaxIOUHoldAmt,
                            wTTLMaxIOUHoldAmt = item.wTTLMaxIOUHoldAmt,
                            wTranType = item.wTranType,
                            wIOUSource = item.wIOUSource,
                            wContractNo = item.wContractNo
                        });
                    }

                    IOUSplitLst_IOUSource = new ObservableCollection<IOUSplitModel>();

                    foreach (var item in IOUSplitLst_SubIOUSource) {
                        if (IOUSplitLst_IOUSource.Where(q => q.wAgentCodeIn == item.wAgentCodeIn && q.wIOUSource == item.wIOUSource).Count() > 0) {
                            IOUSplitModel _subitem = IOUSplitLst_IOUSource.Where(q => q.wAgentCodeIn == item.wAgentCodeIn && q.wIOUSource == item.wIOUSource).FirstOrDefault();

                            _subitem.wDisplayAmount = _subitem.wDisplayAmount + item.wDisplayAmount;
                            _subitem.wAmount = _subitem.wAmount + item.wAmount;
                            _subitem.wPendingAmount = _subitem.wPendingAmount + item.wPendingAmount;
                            _subitem.wMaxIOUHoldAmt = _subitem.wMaxIOUHoldAmt + item.wMaxIOUHoldAmt;
                        } else {
                            IOUSplitLst_IOUSource.Add(new IOUSplitModel() {
                                wAgentCodeIn = item.wAgentCodeIn,
                                wAgentCode_Display = item.wAgentCode_Display,
                                RowID = item.RowID,
                                wRefNo = item.wRefNo,
                                wDisplayAmount = item.wDisplayAmount,
                                wAmount = item.wAmount,
                                wPendingAmount = item.wPendingAmount,
                                wTTLPendingAmount = item.wTTLPendingAmount,
                                wMaxIOUHoldAmt = item.wMaxIOUHoldAmt,
                                wTTLMaxIOUHoldAmt = item.wTTLMaxIOUHoldAmt,
                                wTranType = item.wTranType,
                                wIOUSource = item.wIOUSource,
                                wContractNo = item.wContractNo
                            });
                        }
                    }
                }
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
            }
        }

        private async void LoadIOUCreditSummary() {
            if (IsPageActionNew) {
                string _newAgentCodeIn = (UcAgentVM.AgentData != null) ? UcAgentVM.AgentData.wAgentCodeIn : "";
                if (!string.IsNullOrEmpty(_newAgentCodeIn)) {
                    GetIOUCreditSummaryRt _rt = new GetIOUCreditSummaryRt() {
                        pAgentCodeIn = _newAgentCodeIn,
                        pCageCodeIn = LoginInfo.wCageCodeIn,
                        pLocation = LoginInfo.wLocation,
                        pLocationGrp = LoginInfo.wCompLocationGrp,
                        pCurrCode = UcAmountVM.wCurrCode
                    };
                    GetIOUCreditSummaryRp _rp = await __repository.GetIOUCreditSummary(_rt);
                    if (_rp.msg == "OK" && _rp.wLst != null) {
                        IOUCreditSummary = _rp.wLst.ToList().FirstOrDefault();
                    } else {
                        IOUCreditSummary = null;
                    }
                } else {
                    IOUCreditSummary = null;
                }
                UpdateCreditDay("");
            }
        }

        private GetIOUCreditSummaryV2Result GetIOUCreditDays(string wRollSource) {
            GetIOUCreditSummaryV2Result IOUCreditSummaryV2 = null;
            string _newAgentCodeIn = (UcAgentVM.AgentData != null) ? UcAgentVM.AgentData.wAgentCodeIn : "";

            if (!string.IsNullOrEmpty(_newAgentCodeIn)) {
                GetIOUCreditSummaryV2Rt _rt = new GetIOUCreditSummaryV2Rt() {
                    pAgentCodeIn = _newAgentCodeIn,
                    pCageCodeIn = LoginInfo.wCageCodeIn,
                    pLocation = LoginInfo.wLocation,
                    pLocationGrp = LoginInfo.wCompLocationGrp,
                    pCurrCode = UcAmountVM.wCurrCode,
                    pRollSource = wRollSource
                };
                GetIOUCreditSummaryV2Rp _rp = __repository.GetIOUCreditSummaryV2(_rt);
                if (_rp.msg == "OK" && _rp.wLst != null) {
                    IOUCreditSummaryV2 = _rp.wLst.ToList().FirstOrDefault();
                } else {
                    IOUCreditSummaryV2 = null;
                }
            }

            return IOUCreditSummaryV2;
        }

        private void OnEditCreditDayRateCommand() {
            IsEnableCreditDayRate = !IsEnableCreditDayRate;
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

                AgentSummaryCredit = new ObservableCollection<GetAgentSummaryCredit_UpLvl_V3Result>(_rp.wLst.Where(q => q.wAgentLevel >= 2));

                //======================================================================

                //AgentCreditLstResult = new ObservableCollection<AgentCreditModel>();
                //if (_rp.wRecordCount > 0) {
                //    Base.BaseService.GetAgentSummaryCredit_UpLvl_V3Result _agentCredit = _rp.wLst.Where(q => q.wAgentCodeIn == pAgentCodeIn).FirstOrDefault();
                //    if (_agentCredit != null) {
                //        decimal _totCredit = _agentCredit.wCredit_Sum;
                //        decimal _totDebit = _agentCredit.wRealOutstanding_Sum;

                //        //1 股本 Popup
                //        AgentCreditLstResult.Add(new AgentCreditModel() {
                //            wDesc = Lang.wCapitalAmt,
                //            wCreditAmt = _agentCredit.wCapitalAmt ?? 0,
                //            wOsIOUAmt = 0,
                //            wCreditRemain = _agentCredit.wRealOutstanding_CAPITAL_Bal > 0 ? _agentCredit.wRealOutstanding_CAPITAL_Bal : 0,
                //            wURemark = "",
                //            wColor = "BLUE",
                //            PopUpType = AgentCreditPopUpType.CAPITAL
                //        });
                //        //2 月息
                //        AgentCreditLstResult.Add(new AgentCreditModel() {
                //            wDesc = Lang.wMthInterestAmt,
                //            wCreditAmt = _agentCredit.wMthInterestAmt ?? 0,
                //            wOsIOUAmt = 0,
                //            wCreditRemain = _agentCredit.wRealOutstanding_MTHINT_Bal > 0 ? _agentCredit.wRealOutstanding_MTHINT_Bal : 0
                //        });
                //        //3 U可簽
                //        AgentCreditLstResult.Add(new AgentCreditModel() {
                //            wDesc = Lang.wCreditCapitalAmt,
                //            wCreditAmt = _agentCredit.wCreditCapitalAmt ?? 0,
                //            wOsIOUAmt = 0,
                //            wCreditRemain = _agentCredit.wRealOutstanding_IO_Bal > 0 ? _agentCredit.wRealOutstanding_IO_Bal : 0,
                //            wURemark = (_agentCredit.wURemark.Contains("CIOU")) ? "CIOU" : "",
                //            wColor = string.Empty,
                //            PopUpType = AgentCreditPopUpType.NONE
                //        });
                //        //4 信貸額 Popup
                //        AgentCreditLstResult.Add(new AgentCreditModel() {
                //            wDesc = Lang.txtCredit + " (" + Lang.global_txtTenk + ")",
                //            wCreditAmt = _agentCredit.wCreditAmt ?? 0,
                //            wOsIOUAmt = 0,
                //            wCreditRemain = _agentCredit.wRealOutstanding_CREDIT_Bal > 0 ? _agentCredit.wRealOutstanding_CREDIT_Bal : 0,
                //            wURemark = string.Empty,
                //            wColor = "BLUE",
                //            PopUpType = AgentCreditPopUpType.CREDIT
                //        });
                //        //5 娛樂場
                //        AgentCreditLstResult.Add(new AgentCreditModel() {
                //            wDesc = Lang.wMasterCasinoCreditAmt,
                //            wCreditAmt = _agentCredit.wMasterCasinoCreditAmt ?? 0,
                //            wOsIOUAmt = 0,
                //            wCreditRemain = 0,
                //            wURemark = string.Empty,
                //            wColor = string.Empty,
                //            PopUpType = AgentCreditPopUpType.NONE
                //        });
                //        //6 凍結
                //        AgentCreditLstResult.Add(new AgentCreditModel() {
                //            wDesc = Lang.txtFreezeAmt10K,
                //            wCreditAmt = 0,
                //            wOsIOUAmt = _agentCredit.wFreezeAmt ?? 0,
                //            wCreditRemain = 0,
                //            wURemark = string.Empty,
                //            wColor = string.Empty,
                //            PopUpType = AgentCreditPopUpType.NONE
                //        });
                //        //7
                //        AgentCreditLstResult.Add(new AgentCreditModel() {
                //            wDesc = string.Empty,
                //            wCreditAmt = (_agentCredit == null) ? 0 : _totCredit,
                //            wOsIOUAmt = _totDebit,
                //            wCreditRemain = _totCredit - _totDebit,
                //            //wURemark = (_agentCredit.wURemark.Contains("PAUSE")) ? "PAUSE" : "",
                //            wColor = string.Empty,
                //            PopUpType = AgentCreditPopUpType.NONE
                //        });
                //    }

                //}
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
            }
        }

        private async void LoadAgentChipSummary_AmountByCurrCode() {
            if (UcAgentVM.AgentData != null) {
                UcCompAllStatusVM.wLocation = "";
                GetAgentChipSummary_AmountByCurrCodeRt _rt = new GetAgentChipSummary_AmountByCurrCodeRt() {
                    pAgentCodeIn = UcAgentVM.AgentData.wAgentCodeIn,
                    pLocation = UcCompAllStatusVM.SelectedLocation == null ? "" : UcCompAllStatusVM.SelectedLocation.wLocation,
                    pCompNo = UcCompAllStatusVM.SelectedCompany == null ? 0 : UcCompAllStatusVM.SelectedCompany.wCompNo,
                    bCageCodeIn = UcCompAllStatusVM.SelectedCompany == null ? "" : UcCompAllStatusVM.SelectedCompany.wCageCodeIn

                };
                GetAgentChipSummary_AmountByCurrCodeRp _rp = await __repository.GetAgentChipSummary_AmountByCurrCode(_rt);
                if (_rp.msg == "OK") {
                    if (_rp.wRecordCount > 0) {
                        if (__CheckTtlField) {
                            wTtlStoreChip = _rp.wLst.Where(q => q.wCurrCode == "").FirstOrDefault().wBAmount ?? 0;
                            wTtlHoldChip = _rp.wLst.Where(q => q.wCurrCode == "").FirstOrDefault().wHoldChipAmt ?? 0;
                            wTtlAvaStoreChip = wTtlStoreChip - wTtlHoldChip;
                        }

                        AgentChipSummary_AmountByCurrCodeResult = new ObservableCollection<GetAgentChipSummary_AmountByCurrCodeResult>(_rp.wLst);
                    } else {
                        if (AgentChipSummary_AmountByCurrCodeResult != null) {
                            AgentChipSummary_AmountByCurrCodeResult.Clear();
                        }
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }

                    __CheckTtlField = false;
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }
            }
        }

        private async void GetInstantRebateApplication_ByAgentCodeIn(string pAgentCodeIn, string pCurrCode, string pMainType) {
            try {

                GetInstantRebateApplication_ByAgentCodeInRt _rt = new GetInstantRebateApplication_ByAgentCodeInRt() {
                    pAgentCodeIn = pAgentCodeIn
                    , pCurrCode = pCurrCode
                    , pMainType = pMainType
                };

                GetInstantRebateApplication_ByAgentCodeInRp _rp = await __repository.GetInstantRebateApplication_ByAgentCodeInAsync(_rt);
                if (_rp.msg == "OK") {

                    GetInstantRebateApplication_ByAgentCodeInResult _tmpresult = null;
                    if (InstantRebateApplication != null) {
                        _tmpresult = InstantRebateApplication;
                    }

                    if (_rp.wLst != null && _rp.wLst.Any()) {
                        InstantRebateApplicationLst = new ObservableCollection<GetInstantRebateApplication_ByAgentCodeInResult>() { new GetInstantRebateApplication_ByAgentCodeInResult() { RowID = 0, RefNo = "" } };

                        foreach (var item in _rp.wLst) {
                            InstantRebateApplicationLst.Add(item);
                        }

                        if (_tmpresult != null) {
                            if (InstantRebateApplicationLst.Where(q => q.RowID == _tmpresult.RowID).Count() > 0) {
                                InstantRebateApplication = InstantRebateApplicationLst.Where(q => q.RowID == _tmpresult.RowID).First();
                                RaisePropertyChanged("InstantRebateApplication");
                            }
                        }

                    } else {
                        InstantRebateApplicationLst = null;
                    }
                } else {
                    ShowMessage(DialogType.Error, _rp.msg);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, ex.Message);
            } finally {
            }
        }

        private void InitYearMth() {
            string _array = null;
            if (!String.IsNullOrWhiteSpace(LoginInfo.wPeriodCodeIn)) {
                var arrayPeriod = LoginInfo.wPeriodCodeIn.Split('_');
                if (arrayPeriod.Length > 1) {
                    _array = arrayPeriod[1];
                }
            } else {
                _array = DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATE_YEARMTH);
            }

            __wYear = _array.Substring(0, 4);
            __wMonth = _array.Substring(4, 2);
        }
        private void InitHoldYearMth() {

            string _yearmth;
            wHoldYearMthopt = new List<Option>() { };

            int Logininputdate = ((DateTime)LoginInfo.wInputDate).Day;

            bool va = new int[] { 1, 2, 3, 4 }.Contains(Logininputdate);
            bool vb = ((DateTime)LoginInfo.wInputDate).ToString("yyyyMM") != __wYear + __wMonth;

            if (va || vb) {
                _yearmth = new DateTime(int.Parse(__wYear), int.Parse(__wMonth), 1).AddMonths(-1).ToString("yyyyMM");
                wHoldYearMthopt.Add(new Option() { Key = _yearmth, Title = _yearmth });
            }

            _yearmth = __wYear + __wMonth;
            wHoldYearMthopt.Add(new Option() { Key = _yearmth, Title = _yearmth });

        }


        private async void LoadIOUReturnRecords() {
            if (PageMarkerType == MarkerType.CH || PageMarkerType == MarkerType.IOU) {
                IOUTranReturnLstResult = new ObservableCollection<GetIOUTran_Return_MarkerDtlResult>();
                if (IOUTranResult != null) {
                    if (!string.IsNullOrEmpty(IOUTranResult.wRefNo)) {
                        GetIOUTran_ReturnRt _rt = new GetIOUTran_ReturnRt() {
                            pRefNo = IOUTranResult.wRefNo,
                            pTranType = "R",
                            pLineGrp = LoginInfo.wLineGrp
                        };
                        GetIOUTran_Return_MarkerDtlRp _rp = await __repository.GetIOUTran_Return_MarkerDtl(_rt);
                        if (_rp.msg == "OK") {
                            IOUTranReturnLstResult = new ObservableCollection<GetIOUTran_Return_MarkerDtlResult>(_rp.wLst);
                            ReturnLstRecordCount = IOUTranReturnLstResult.Count();
                        } else {
                            ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rp.msg);
                        }
                    }
                }
            } else {
                SPIOUTranReturnLstResult = new ObservableCollection<GetSpecialIOUTranByCage_ReturnResult>();

                if (SPIOUTranResult != null) {
                    if (!string.IsNullOrEmpty(SPIOUTranResult.wRefNo)) {
                        GetSpecialIOUTranByCage_ReturnRt _rt = new GetSpecialIOUTranByCage_ReturnRt() {
                            pCageCodeIn = "",
                            pTranType = SPIOUTranResult.wTranType,
                            pRefNo = SPIOUTranResult.wRefNo,
                            pLineGrp = LoginInfo.wLineGrp
                        };

                        GetSpecialIOUTranByCage_ReturnRp _u = await __repository.GetSpecialIOUTranByCage_Return(_rt);

                        if (_u.msg == "OK") {
                            SPIOUTranReturnLstResult = new ObservableCollection<GetSpecialIOUTranByCage_ReturnResult>(_u.wLst);
                            ReturnLstRecordCount = SPIOUTranReturnLstResult.Count();
                        } else {
                            ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _u.msg);
                        }
                    }
                }
            }
        }

        private void Cal_wHoldStoreRate() {
            if (__SkipAmountTrigger) {
                if (UcAmountVM.wAmount > 0 && UcAmountVM_Hold.wAmount > 0) {
                    wHoldStoreRate = 1 / (UcAmountVM.wAmount / UcAmountVM_Hold.wAmount);
                } else {
                    wHoldStoreRate = 0;
                }
            } else {
                if (SysInfo.CurrencyList_All.Where(q => q.wCurrCode == UcAmountVM_Hold.wCurrCode && q.wToCurrCode == UcAmountVM.wCurrCode).Count() > 0) {
                    if (wRateType == 'D') {
                        wHoldStoreRate = SysInfo.CurrencyList_All.Where(q => q.wCurrCode == UcAmountVM_Hold.wCurrCode && q.wToCurrCode == UcAmountVM.wCurrCode).Select(x => x.wFxRateDivide).FirstOrDefault() ?? 1;

                        //wHoldStoreRate = 1 / wHoldStoreRate;
                    } else {
                        if (UcAmountVM_Hold.wCurrCode == UcAmountVM.wSourceCurrCode) {
                            wHoldStoreRate = UcAmountVM.wSourceFxRate;
                        } else {
                            wHoldStoreRate = SysInfo.CurrencyList_All.Where(q => q.wCurrCode == UcAmountVM_Hold.wCurrCode && q.wToCurrCode == UcAmountVM.wSourceCurrCode).Select(x => x.wFxRateDivide).FirstOrDefault() ?? 1;

                            //wHoldStoreRate = 1 / wHoldStoreRate;
                        }
                    }

                } else {
                    wHoldStoreRate = 1;
                }
            }
        }

        private void OnReturnCommand() {
            if (PageMarkerType == MarkerType.CH || PageMarkerType == MarkerType.IOU) {
                if (IOUTranResult != null) {
                    CreatePopup(typeof(MarkerReturnDtlView), "", new ModelBase() {
                        bRowID = IOUTranResult.RowID,
                        bData = IOUTranResult,
                        bFunctionCd = (PageMarkerType == MarkerType.IOU ? ViewModelCode.MARKERRETURNDTL : ViewModelCode.MARKERRETURNDTL_C),
                        bActionType = ActionType.EDIT
                    }, true, ActionType.EDIT);
                }
            } else {
                if (SPIOUTranResult != null) {
                    CreatePopup(typeof(SpecialMarkerReturnView), "", new ModelBase() {
                        bRowID = SPIOUTranResult.RowID,
                        bData = SPIOUTranResult,
                        bFunctionCd = (PageMarkerType == MarkerType.F ? ViewModelCode.SPECIALMARKERRETURN_F : ViewModelCode.SPECIALMARKERRETURN_Y),
                        bActionType = ActionType.EDIT
                    }, true, ActionType.EDIT);
                }
            }
        }

        private void OnAgentCreditPopupCommand(AgentCreditModel pData) {
            switch (pData.PopUpType) {
                case AgentCreditPopUpType.CAPITAL:
                    Pop_Page(pData.PopUpType);
                    break;

                case AgentCreditPopUpType.CREDIT:
                    Pop_Page(pData.PopUpType);
                    break;

                case AgentCreditPopUpType.CREDITU:
                    Pop_Page(pData.PopUpType);
                    break;

                case AgentCreditPopUpType.NONE:
                default:
                    break;
            }
        }

        private void Pop_Page(object pValue) {
            string _pPage = (pValue as object[])[0].ToString();
            string _pValue = (pValue as object[]).Count() > 1 ? (pValue as object[])[1].ToString() : "";
            object _pRecord = (pValue as object[]).Count() > 2 ? (pValue as object[])[2] : null;

            Share.Helper.Converters.Amount10kConvertor __converter_10K = new Share.Helper.Converters.Amount10kConvertor();

            #region Define GridViewColumn

            var _GridView = new GridView();

            GridViewColumn _Col_wRemark = new GridViewColumn { Header = Lang.wRemark, CellTemplate = Application.Current.FindResource("Template_Remark") as DataTemplate };

            // Text
            GridViewColumn _Col_wCurrCode = new GridViewColumn { Header = Lang.global_txtCurrCode, DisplayMemberBinding = new Binding("wCurrCode") { Converter = new StatusToStrConverter(), ConverterParameter = Share.Global.OptionLst.CurrCodeLst.Options } };
            GridViewColumn _Col_wCompCName = new GridViewColumn { Header = Lang.wComp, DisplayMemberBinding = new Binding("wCompCName") };
            GridViewColumn _Col_wCageCName = new GridViewColumn { Header = Lang.wComp, DisplayMemberBinding = new Binding("wCageCName") };
            GridViewColumn _Col_wRefNo_Text = new GridViewColumn { Header = Lang.wRefNo, DisplayMemberBinding = new Binding("wRefNo") };
            GridViewColumn _Col_wDepositor = new GridViewColumn { Header = Lang.wDepositor, DisplayMemberBinding = new Binding("wDepositor") };
            GridViewColumn _Col_wUpdByCName = new GridViewColumn { Header = Lang.wUpdBy, DisplayMemberBinding = new Binding("wUpdByCName") };
            GridViewColumn _Col_wToCurrCode = new GridViewColumn { Header = Lang.global_txtCurrCode, DisplayMemberBinding = new Binding("wCurrCode") { Converter = new OptionConverter(), ConverterParameter = Share.Global.OptionLst.CurrCodeLst.Options } };
            //集團
            GridViewColumn _Col_wBAmount = new GridViewColumn { Header = Lang.wBAmount_10k, DisplayMemberBinding = new Binding("wBAmount") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wBChip_Win = new GridViewColumn { Header = Lang.global_txtChipWin, DisplayMemberBinding = new Binding("wBChip_Win") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wBAmountHKD = new GridViewColumn { Header = Lang.txtToHKD, DisplayMemberBinding = new Binding("wBAmountHKD") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wHoldChipAmt = new GridViewColumn { Header = Lang.global_txtHoldChipAmt10K, DisplayMemberBinding = new Binding("wHoldChipAmt") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wHoldChipAmtHKD = new GridViewColumn { Header = Lang.txtToHKD, DisplayMemberBinding = new Binding("wHoldChipAmtHKD") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };

            // Amount

            GridViewColumn _Col_wCapitalAmt = new GridViewColumn { Header = Lang.txtShowShareCredit, DisplayMemberBinding = new Binding("wCapitalAmt") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wForeignCapitalAmt = new GridViewColumn { Header = Lang.wForeignCapitalAmt, DisplayMemberBinding = new Binding("wForeignCapitalAmt") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wCapitalAmtHKD = new GridViewColumn { Header = Lang.wCapitalAmtHKD, DisplayMemberBinding = new Binding("wCapitalAmtRatedTo") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wCreditAmt = new GridViewColumn { Header = Lang.txtCreditAmt, DisplayMemberBinding = new Binding("wCreditAmt") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wCreditAmtHKD = new GridViewColumn { Header = Lang.wCreditAmtHKD, DisplayMemberBinding = new Binding("wCreditAmtHKD") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wCashChip = new GridViewColumn { Header = Lang.wCashChip_Tenk, DisplayMemberBinding = new Binding("wCashChip") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wCreditAmtRatedTo = new GridViewColumn { Header = Lang.wCreditAmtRatedTo, DisplayMemberBinding = new Binding("wCreditAmtRatedTo") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wCapitalAmtRatedTo = new GridViewColumn { Header = Lang.txtCapitalAmtRatedTo10K, DisplayMemberBinding = new Binding("wCapitalAmtRatedTo") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            //DateTime
            GridViewColumn _Col_wCurDateTime = new GridViewColumn { Header = Lang.wCurDateTime, DisplayMemberBinding = new Binding("wCurDateTime") { StringFormat = ConstantString.STR_DATETIME } };
            GridViewColumn _Col_wDate = new GridViewColumn { Header = Lang.global_txtInputDate, DisplayMemberBinding = new Binding("wDate") { StringFormat = ConstantString.STR_DATE } };

            //Type
            GridViewColumn _Col_wTranType_Chip = new GridViewColumn { Header = Lang.wType, DisplayMemberBinding = new Binding("wTranType") { Converter = new StatusToStrConverter(), ConverterParameter = Share.Global.OptionLst.ChipTranTypeLst.Options } };

            #endregion Define GridViewColumn

            #region Grid Template

            switch (_pPage) {
                case "CAPITAL":
                    _GridView.Columns.Add(_Col_wCurrCode);
                    _GridView.Columns.Add(_Col_wCapitalAmt);
                    _GridView.Columns.Add(_Col_wForeignCapitalAmt);
                    _GridView.Columns.Add(_Col_wToCurrCode);
                    _GridView.Columns.Add(_Col_wCapitalAmtRatedTo);

                    break;

                case "CREDIT":
                    _GridView.Columns.Add(_Col_wCurrCode);
                    _GridView.Columns.Add(_Col_wCreditAmt);
                    _GridView.Columns.Add(_Col_wToCurrCode);
                    _GridView.Columns.Add(_Col_wCreditAmtRatedTo);
                    //_GridView.Columns.Add(_Col_wCreditAmtHKD);
                    break;

                case "PopCS_CA_ChipTranB":
                    _GridView.Columns.Add(_Col_wCageCName);
                    _GridView.Columns.Add(_Col_wCurrCode);
                    _GridView.Columns.Add(_Col_wBChip_Win);
                    _GridView.Columns.Add(_Col_wBAmount);
                    break;

                case "PopCS_CA_HoldChipAmt":
                    _GridView.Columns.Add(_Col_wCageCName);
                    _GridView.Columns.Add(_Col_wCurrCode);
                    _GridView.Columns.Add(_Col_wHoldChipAmt);
                    break;

                case "PopCS_CA_ChipTranI":
                    _GridView.Columns.Add(_Col_wCageCName);
                    _GridView.Columns.Add(_Col_wCurDateTime);
                    _GridView.Columns.Add(_Col_wRefNo_Text);
                    _GridView.Columns.Add(_Col_wDepositor);
                    _GridView.Columns.Add(_Col_wTranType_Chip);
                    _GridView.Columns.Add(_Col_wCurrCode);
                    _GridView.Columns.Add(_Col_wCashChip);
                    _GridView.Columns.Add(_Col_wRemark);
                    _GridView.Columns.Add(_Col_wDate);
                    _GridView.Columns.Add(_Col_wUpdByCName);
                    break;
            }

            #endregion Grid Template

            switch (_pPage) {
                case "CAPITAL":

                    #region PopCAPITAL

                    GetAgentCapitalRp _Pop_wCapitalAmtData = __repository.GetAgentCapital(new GetAgentCapitalRt() { pAgentCodeIn = UcAgentVM.wAgentCodeIn, pCurrCode = "HKD" });
                    if (_Pop_wCapitalAmtData.msg == "OK") {
                        if (_Pop_wCapitalAmtData.wRecordCount > 0) {
                            CreatePopup_List(new PopupListModel() {
                                pView = _GridView,
                                pDataSet = new List<object>(_Pop_wCapitalAmtData.wLst.OrderBy(o => o.wCurrCode)),
                                pTitle = Lang.txtDetailInfo
                            });
                        } else {
                            ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                        }
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _Pop_wCapitalAmtData.msg);
                    }

                    #endregion PopCAPITAL

                    break;

                case "CREDIT":

                    #region PopCAPITAL

                    GetAgentCredit_AgentSummaryRp _Pop_wCreditAmtData = __repository.GetAgentCredit_AgentSummary(new GetAgentCapitalRt() { pAgentCodeIn = UcAgentVM.wAgentCodeIn, pCurrCode = "HKD" });
                    if (_Pop_wCreditAmtData.msg == "OK") {
                        if (_Pop_wCreditAmtData.wRecordCount > 0) {
                            CreatePopup_List(new PopupListModel() {
                                pView = _GridView,
                                pDataSet = new List<object>(_Pop_wCreditAmtData.wLst.OrderBy(o => o.wCurrCode)),
                                pTitle = Lang.txtDetailInfo
                            });
                        } else {
                            ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                        }
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _Pop_wCreditAmtData.msg);
                    }

                    #endregion PopCAPITAL

                    break;

                case "PopCS_CA_ChipTranB":

                    GetAgentSummary_BAmountByCurrCodeRp _PopBAmountByCurrCodeRp =
                        __repository.GetAgentSummary_BAmountByCurrCode(new GetAgentSummary_BAmountByCurrCodeRt() {
                            pAgentCodeIn = UcAgentVM.wAgentCodeIn,
                            pYear = __wYear,
                            pMonth = __wMonth,
                            pCompNo = UcCompAllStatusVM.wCompNo,
                            bCageCodeIn = UcCompAllStatusVM.wCageCodeIn,
                            pCurrCode = ((GetAgentChipSummary_AmountByCurrCodeResult)_pRecord).wCurrCode,
                            pLocation = UcCompAllStatusVM.wLocation
                        });

                    if (((GetAgentChipSummary_AmountByCurrCodeResult)_pRecord).wCurrCode != "HKD")
                        _GridView.Columns.Add(_Col_wBAmountHKD);
                    if (_PopBAmountByCurrCodeRp.msg == "OK") {
                        if (_PopBAmountByCurrCodeRp.wRecordCount > 0) {
                            CreatePopup("RollsMary.Agent.dll", "RollsMary.Agent.View.Popup.PopupAgentSummaryListView", "",
                            new PopupAgentSummaryListModel() {
                                pView = _GridView,
                                pDataSet = new List<object>(_PopBAmountByCurrCodeRp.wLst),
                                pTitle = Lang.txtDetailInfo,
                                pAgentCodeIn = UcAgentVM.wAgentCodeIn,
                                pYear = __wYear,
                                pMonth = __wMonth,
                                pCompNo = UcCompAllStatusVM.wCompNo,
                                pCageCodeIn = UcCompAllStatusVM.wCageCodeIn,
                                pCurrCode = ((GetAgentChipSummary_AmountByCurrCodeResult)_pRecord).wCurrCode,
                                pLocation = UcCompAllStatusVM.wLocation,
                                pPage = _pPage
                            },
                            true, ActionType.INSERT);
                        } else {
                            ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                        }
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _PopBAmountByCurrCodeRp.msg);
                    }

                    break;

                case "PopCS_CA_HoldChipAmt":

                    GetAgentSummary_HoldChipAmtByCurrCodeRp _PopHoldChipAmtByCurrCodeRp =
                        __repository.GetAgentSummary_HoldChipAmtByCurrCode(new GetAgentSummary_HoldChipAmtByCurrCodeRt() {
                            pAgentCodeIn = UcAgentVM.wAgentCodeIn,
                            pYear = __wYear,
                            pMonth = __wMonth,
                            pCompNo = UcCompAllStatusVM.wCompNo,
                            bCageCodeIn = UcCompAllStatusVM.wCageCodeIn,
                            pCurrCode = ((GetAgentChipSummary_AmountByCurrCodeResult)_pRecord).wCurrCode,
                            pLocation = UcCompAllStatusVM.wLocation
                        });
                    if (((GetAgentChipSummary_AmountByCurrCodeResult)_pRecord).wCurrCode != "HKD")
                        _GridView.Columns.Add(_Col_wHoldChipAmtHKD);
                    if (_PopHoldChipAmtByCurrCodeRp.msg == "OK") {
                        if (_PopHoldChipAmtByCurrCodeRp.wRecordCount > 0) {
                            CreatePopup("RollsMary.Agent.dll", "RollsMary.Agent.View.Popup.PopupAgentSummaryListView", "",
                            new PopupAgentSummaryListModel() {
                                pView = _GridView,
                                pDataSet = new List<object>(_PopHoldChipAmtByCurrCodeRp.wLst),
                                pTitle = Lang.txtDetailInfo,
                                pAgentCodeIn = UcAgentVM.wAgentCodeIn,
                                pYear = __wYear,
                                pMonth = __wMonth,
                                pCompNo = UcCompAllStatusVM.wCompNo,
                                pCageCodeIn = UcCompAllStatusVM.wCageCodeIn,
                                pCurrCode = ((GetAgentChipSummary_AmountByCurrCodeResult)_pRecord).wCurrCode,
                                pLocation = UcCompAllStatusVM.wLocation,
                                pPage = _pPage
                            },
                            true, ActionType.INSERT);
                        } else {
                            ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                        }
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _PopHoldChipAmtByCurrCodeRp.msg);
                    }

                    break;

                case "PopCS_CA_ChipTranI":
                    _pRecord.ToString();

                    GetChipTranRp _PopChipTranRp =
                        __repository.GetChipTran(new GetChipTranRt() {
                            pAgentCodeIn = UcAgentVM.wAgentCodeIn,
                            pCompNo = UcCompAllStatusVM.wCompNo,
                            pCurrCode = ((GetAgentChipSummary_AmountByCurrCodeResult)_pRecord).wCurrCode,
                            pType = char.Parse(_pValue),
                            pLocation = UcCompAllStatusVM.wLocation,
                            pIsInternal = "Y",
                            pIsIncForeignGrp = "Y",
                            bPageNum = 1,
                            bPageSize = int.MaxValue,
                            bCageCodeIn = UcCompAllStatusVM.wCageCodeIn
                        });
                    if (_PopChipTranRp.msg == "OK") {
                        if (_PopChipTranRp.wRecordCount > 0) {
                            CreatePopup_List(new PopupListModel() {
                                pView = _GridView,
                                pDataSet = new List<object>(_PopChipTranRp.wLst),
                                pTitle = Lang.txtDetailInfo
                            });
                        } else {
                            ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                        }
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _PopChipTranRp.msg);
                    }

                    break;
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

            if (IsEnabled) {
                Create_IOUSplitLst();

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
                    string _wRollSource = "";
                    bool _wIsDirectCreditAcc = false;
                    bool _Over = false;

                    GetAgentSummaryCredit_UpLvl_V3Result _AgentSummaryCredit = AgentSummaryCredit.Where(q => q.wAgentCodeIn == UcAgentVM.wAgentCodeIn).FirstOrDefault();
                    _startAgentLv = _AgentSummaryCredit?.wAgentLevel ?? 0;
                    wCreditAgentCodeIn = UcAgentVM.wAgentCodeIn;
                    wCreditAgentCode_Display = UcAgentVM.AgentData.wAgentCode_Display;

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

                                #region POKER

                                if (_startAgentLv == i && (MarkerActionType == "POKER" || MarkerActionType == "POKERPROS")) {

                                    _Bal = 0;
                                    _Bal = _AgentSummaryCredit.wRealOutstanding_POKER_Bal;

                                    _wRealAmount = 0;
                                    /*if (_OutStandingAmountHKD > 0 && _Bal > 0)*/
                                    {
                                        _wRollSource = "POKER";
                                        _Over = _OutStandingAmountHKD > _Bal;
                                        //_tmpIOUAmountHKD = _Bal >= _OutStandingAmountHKD ? _OutStandingAmountHKD : _Bal;

                                        _tmpIOUAmountHKD = _OutStandingAmountHKD;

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
                                    }

                                }

                                #endregion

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
                        if (new string[] { "HOLD_STORE", "HOLD_COMM", "TIMELY", "CIO" }.Contains(_wRollSource)) {
                            if (IOUConTractNoResult.Where(q => q.wLvlAgentCodeIn == _wCreditAgentCodeIn).Count() > 0) {
                                _wContractNo = IOUConTractNoResult.Where(q => q.wLvlAgentCodeIn == _wCreditAgentCodeIn).FirstOrDefault().wAgentIOUContractNo;
                            }

                            IOUSplitLst.Add(new IOUSplitModel() {
                                wAgentCodeIn = _wCreditAgentCodeIn,
                                wAgentCode_Display = _wCreditAgentCode_Display,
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
                            wDisplayAmount = UcAmountVM.wAmount,
                            wAmount = UcAmountVM.wAmount,
                            wPendingAmount = UcAmountVM.wAmount,
                            wRollSource = "IOU",
                            wContractNo = _wContractNo
                        });

                        //Edit
                        if (!IsPageActionNew) {
                            IOUSplitLst.FirstOrDefault().RowID = OrgIOUSplitLst.Select(s => s.RowID).FirstOrDefault();
                            IOUSplitLst.FirstOrDefault().wRefNo = OrgIOUSplitLst.Select(s => s.wRefNo).FirstOrDefault();
                        }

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

                    foreach (var item in IOUSplitLst) {
                        item.wTranType = RollSource.Options_RollSource_All.Where(q => q.Key == item.wRollSource).FirstOrDefault().wTranType;
                        item.wMaxIOUHoldAmt = wTTLMaxIOUHoldAmt * item.wPendingAmount / UcAmountVM.wAmount;
                    }

                    if (_Over) {
                        ShowDialogMessage(Lang.msgOverCredit, DialogType.Warning);
                    }

                    if (ParamIn.bFunctionCd == "MARKERIVR" && ParamIn.bAgentCodeIn == UcAgentVM.wAgentCodeIn && ParamIn.bData != null) {

                        this.UcMarkerCallingListVM.CallingList = (ObservableCollection<IOUCallingListModel>)ParamIn.bData;

                    } else {
                        LoadCallingList();
                    }
                }


                Cal_IOUSource();
                UpdateCreditDay("");
            }
        }

        private void Cal_IOUSource() {
            /*

            Marker 自動計算借貸來源 計法

            以唱M 數(五大類)基數
            計算出個人五類借貸後

            以 股本 > 月息 > 娛樂場額 > 批額 > IOU > 公U 次序
            作為借貸來源
            1.以ROLLSOURCE 為基礎再分拆出IOU SOURCE
            2.如個人所有額不足則以上線為借貸來源

            扣數次序
            1. 各數各自對扣
            2. CAP + IO + CH 以 股本>月息>娛樂場>批額>IOU 次序對扣
            3. 海外營運 爆數以 IOU>批額>娛樂場>月息>股本 次序對扣

            ******IOU Source******

            無過期 同 有過期都一樣計法
            對扣自己額類,
            爆左再 (1)股本(2)月息(3)娛樂場(4)信貸額(5)U可簽 順扣一次
            最後出餘數, 多左推上上線
            * 下線U額已簽不用對扣 U額, 因為都是上線的

            */

            if (IsEnabled) {
                IOUSplitLst_IOUSource = new ObservableCollection<IOUSplitModel>();

                if (!string.IsNullOrEmpty(UcAgentVM.wAgentCodeIn) && UcAmountVM.wAmount > 0 && AgentSummaryCredit != null) {
                    int _startAgentLv = 0;
                    string _wContractNo = "";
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
                    string _wIOUSource = "";
                    bool _wIsDirectCreditAcc = false;
                    bool _Over = false;

                    GetAgentSummaryCredit_UpLvl_V3Result _AgentSummaryCredit = AgentSummaryCredit.Where(q => q.wAgentCodeIn == UcAgentVM.wAgentCodeIn).FirstOrDefault();
                    _startAgentLv = _AgentSummaryCredit?.wAgentLevel ?? 0;
                    wCreditAgentCodeIn = UcAgentVM.wAgentCodeIn;
                    wCreditAgentCode_Display = UcAgentVM.AgentData.wAgentCode_Display;

                    if (PageMarkerType == MarkerType.IOU) {

                        #region IOU

                        if (MarkerActionType == "HOLD_STORE") {
                            _wIOUSource = "HOLD_STORE";
                        } else if (MarkerActionType == "HOLD_COMM") {
                            _wIOUSource = "HOLD_COMM";
                        } else if (MarkerActionType == "TIMELY") {
                            _wIOUSource = "TIMELY";
                        } else {
                            for (int i = _startAgentLv; i > 2; i--) {
                                _AgentSummaryCredit = AgentSummaryCredit.Where(q => q.wAgentLevel == i).FirstOrDefault();
                                _wIsDirectCreditAcc = _AgentSummaryCredit.wIsDirectCreditAcc == 'Y';
                                _wCreditAgentCodeIn = _AgentSummaryCredit.wAgentCodeIn;
                                _wCreditAgentCode_Display = _AgentSummaryCredit.wAgentCode_Display;
                                _OutStandingAmountHKD = _TtlIOUAmountHKD - _tmpTTLIOUAmountHKD;
                                _wContractNo = "";

                                #region POKER

                                if (_startAgentLv == i && (MarkerActionType == "POKER" || MarkerActionType == "POKERPROS")) {

                                    _Bal = 0;
                                    _Bal = _AgentSummaryCredit.wRealOutstanding_POKER_Bal;

                                    _wRealAmount = 0;
                                    /*if (_OutStandingAmountHKD > 0 && _Bal > 0)*/
                                    {
                                        _wIOUSource = "POKER";

                                        //_tmpIOUAmountHKD = _Bal >= _OutStandingAmountHKD ? _OutStandingAmountHKD : _Bal;
                                        _tmpIOUAmountHKD = _OutStandingAmountHKD;

                                        Cal_RealAmount(_TtlIOUAmount, _TtlIOUAmountHKD, _Bal, _tmpIOUAmountHKD, _tmpTTLIOUAmountHKD, out _wRealAmount, out _tmpTTLIOUAmountHKD, out _OutStandingAmountHKD);

                                        if (IOUConTractNoResult.Where(q => q.wLvlAgentCodeIn == _wCreditAgentCodeIn).Count() > 0) {
                                            _wContractNo = IOUConTractNoResult.Where(q => q.wLvlAgentCodeIn == _wCreditAgentCodeIn).FirstOrDefault().wAgentIOUContractNo;
                                        }

                                        if (_wRealAmount > 0) {
                                            IOUSplitLst_IOUSource.Add(new IOUSplitModel() {
                                                wAgentCodeIn = _wCreditAgentCodeIn,
                                                wAgentCode_Display = _wCreditAgentCode_Display,
                                                wDisplayAmount = _wRealAmount,
                                                wAmount = _wRealAmount,
                                                wPendingAmount = _wRealAmount,
                                                wIOUSource = _wIOUSource,
                                                wContractNo = _wContractNo
                                            });
                                        }
                                    }

                                }

                                #endregion

                                #region 股本

                                _Bal = 0;
                                _Bal = _AgentSummaryCredit.wIOUS_RealOutstanding_CAPITAL_Bal;

                                _wRealAmount = 0;
                                if (_OutStandingAmountHKD > 0 && _Bal > 0) {
                                    _wIOUSource = _startAgentLv != i ? "CAPITAL_M" : "CAPITAL";

                                    _tmpIOUAmountHKD = _Bal >= _OutStandingAmountHKD ? _OutStandingAmountHKD : _Bal;

                                    Cal_RealAmount(_TtlIOUAmount, _TtlIOUAmountHKD, _Bal, _tmpIOUAmountHKD, _tmpTTLIOUAmountHKD, out _wRealAmount, out _tmpTTLIOUAmountHKD, out _OutStandingAmountHKD);

                                    if (IOUConTractNoResult.Where(q => q.wLvlAgentCodeIn == _wCreditAgentCodeIn).Count() > 0) {
                                        _wContractNo = IOUConTractNoResult.Where(q => q.wLvlAgentCodeIn == _wCreditAgentCodeIn).FirstOrDefault().wAgentIOUContractNo;
                                    }

                                    if (_wRealAmount > 0) {
                                        IOUSplitLst_IOUSource.Add(new IOUSplitModel() {
                                            wAgentCodeIn = _wCreditAgentCodeIn,
                                            wAgentCode_Display = _wCreditAgentCode_Display,
                                            wDisplayAmount = _wRealAmount,
                                            wAmount = _wRealAmount,
                                            wPendingAmount = _wRealAmount,
                                            wIOUSource = _wIOUSource,
                                            wContractNo = _wContractNo
                                        });
                                    }
                                }

                                #endregion 股本

                                #region 月息

                                _Bal = 0;
                                _Bal = _AgentSummaryCredit.wIOUS_RealOutstanding_MTHINT_Bal;

                                _wRealAmount = 0;

                                if (_OutStandingAmountHKD > 0 && _Bal > 0) {
                                    _wIOUSource = _startAgentLv != i ? "MTHINT_M" : "MTHINT";

                                    _tmpIOUAmountHKD = _Bal >= _OutStandingAmountHKD ? _OutStandingAmountHKD : _Bal;
                                    Cal_RealAmount(_TtlIOUAmount, _TtlIOUAmountHKD, _Bal, _tmpIOUAmountHKD, _tmpTTLIOUAmountHKD, out _wRealAmount, out _tmpTTLIOUAmountHKD, out _OutStandingAmountHKD);

                                    if (IOUConTractNoResult.Where(q => q.wLvlAgentCodeIn == _wCreditAgentCodeIn).Count() > 0) {
                                        _wContractNo = IOUConTractNoResult.Where(q => q.wLvlAgentCodeIn == _wCreditAgentCodeIn).FirstOrDefault().wAgentIOUContractNo;
                                    }

                                    if (_wRealAmount > 0) {
                                        IOUSplitLst_IOUSource.Add(new IOUSplitModel() {
                                            wAgentCodeIn = _wCreditAgentCodeIn,
                                            wAgentCode_Display = _wCreditAgentCode_Display,
                                            wDisplayAmount = _wRealAmount,
                                            wAmount = _wRealAmount,
                                            wPendingAmount = _wRealAmount,
                                            wIOUSource = _wIOUSource,
                                            wContractNo = _wContractNo
                                        });
                                    }
                                }

                                #endregion 月息

                                //直接授信---------------------------------------------------------------------------------------------------------------------------------------

                                #region 娛樂場額

                                _Bal = 0;
                                _Bal = _AgentSummaryCredit.wIOUS_RealOutstanding_MASTER_Bal;

                                _wRealAmount = 0;

                                if (_OutStandingAmountHKD > 0 && _Bal > 0) {
                                    _wIOUSource = "MASTER";

                                    _tmpIOUAmountHKD = _Bal >= _OutStandingAmountHKD ? _OutStandingAmountHKD : _Bal;
                                    Cal_RealAmount(_TtlIOUAmount, _TtlIOUAmountHKD, _Bal, _tmpIOUAmountHKD, _tmpTTLIOUAmountHKD, out _wRealAmount, out _tmpTTLIOUAmountHKD, out _OutStandingAmountHKD);

                                    if (IOUConTractNoResult.Where(q => q.wLvlAgentCodeIn == _wCreditAgentCodeIn).Count() > 0) {
                                        _wContractNo = IOUConTractNoResult.Where(q => q.wLvlAgentCodeIn == _wCreditAgentCodeIn).FirstOrDefault().wAgentIOUContractNo;
                                    }

                                    if (_wRealAmount > 0) {
                                        IOUSplitLst_IOUSource.Add(new IOUSplitModel() {
                                            wAgentCodeIn = _wCreditAgentCodeIn,
                                            wAgentCode_Display = _wCreditAgentCode_Display,
                                            wDisplayAmount = _wRealAmount,
                                            wAmount = _wRealAmount,
                                            wPendingAmount = _wRealAmount,
                                            wIOUSource = _wIOUSource,
                                            wContractNo = _wContractNo
                                        });
                                    }
                                }

                                #endregion 娛樂場額

                                #region 批額

                                _Bal = 0;
                                _Bal = _AgentSummaryCredit.wIOUS_RealOutstanding_CREDIT_Bal;
                                _wRealAmount = 0;

                                if (_OutStandingAmountHKD > 0
                                    && _Bal > 0 && _wIsDirectCreditAcc) {
                                    _wIOUSource = "CREDIT";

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
                                    //if (IOUSplitLst.Where(q => q.wAgentCodeIn == _tmpAgentSummaryCredit.wAgentCodeIn && q.wIOUSource == _wIOUSource).Count() > 0) {
                                    //    _MaxCreditBal = _MaxCreditBal - IOUSplitLst.Where(q => q.wAgentCodeIn == _tmpAgentSummaryCredit.wAgentCodeIn && q.wIOUSource == _wIOUSource).FirstOrDefault().wAmount;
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
                                            if (IOUSplitLst_IOUSource.Where(q => q.wAgentCodeIn == _tmpAgentSummaryCredit.wAgentCodeIn && q.wIOUSource == _wIOUSource).Count() > 0) {
                                                IOUSplitModel _tmpIOUSplitLst = IOUSplitLst_IOUSource.Where(q => q.wAgentCodeIn == _tmpAgentSummaryCredit.wAgentCodeIn && q.wIOUSource == _wIOUSource).FirstOrDefault();
                                                _tmpIOUSplitLst.wAmount = _tmpIOUSplitLst.wAmount + _wRealAmount;
                                                _tmpIOUSplitLst.wPendingAmount = _tmpIOUSplitLst.wPendingAmount + _wRealAmount;
                                            } else {
                                                IOUSplitLst_IOUSource.Add(new IOUSplitModel() {
                                                    wAgentCodeIn = _tmpAgentSummaryCredit.wAgentCodeIn,
                                                    wAgentCode_Display = _tmpAgentSummaryCredit.wAgentCode_Display,
                                                    wDisplayAmount = _wRealAmount,
                                                    wAmount = _wRealAmount,
                                                    wPendingAmount = _wRealAmount,
                                                    wIOUSource = _wIOUSource,
                                                    wContractNo = _wContractNo
                                                });
                                            }
                                        }
                                    }
                                }

                                #endregion 批額

                                #region IOU

                                _Bal = 0;
                                _Bal = _AgentSummaryCredit.wIOUS_RealOutstanding_IO_Bal;
                                _wRealAmount = 0;

                                if (_OutStandingAmountHKD > 0
                                    && _Bal > 0
                                    && (i == 3 || _wIsDirectCreditAcc)) {
                                    //可以用批額ge條件係一定要係 直接授信 / 第三層 中左其中一個就係真批額 (其他有批額的要睇上線簽緊咩去顯示)
                                    if (_AgentSummaryCredit.wURemark == "CIOU") {
                                        _wIOUSource = "CIO";
                                    } else {
                                        _wIOUSource = "IOU";
                                    }

                                    _tmpIOUAmountHKD = _Bal >= _OutStandingAmountHKD ? _OutStandingAmountHKD : _Bal;
                                    Cal_RealAmount(_TtlIOUAmount, _TtlIOUAmountHKD, _Bal, _tmpIOUAmountHKD, _tmpTTLIOUAmountHKD, out _wRealAmount, out _tmpTTLIOUAmountHKD, out _OutStandingAmountHKD);

                                    if (IOUConTractNoResult.Where(q => q.wLvlAgentCodeIn == _wCreditAgentCodeIn).Count() > 0) {
                                        _wContractNo = IOUConTractNoResult.Where(q => q.wLvlAgentCodeIn == _wCreditAgentCodeIn).FirstOrDefault().wAgentIOUContractNo;
                                    }
                                    if (_wRealAmount > 0) {
                                        IOUSplitLst_IOUSource.Add(new IOUSplitModel() {
                                            wAgentCodeIn = _wCreditAgentCodeIn,
                                            wAgentCode_Display = _wCreditAgentCode_Display,
                                            wDisplayAmount = _wRealAmount,
                                            wAmount = _wRealAmount,
                                            wPendingAmount = _wRealAmount,
                                            wIOUSource = _wIOUSource,
                                            wContractNo = _wContractNo
                                        });
                                    }
                                    _wIOUSource = "";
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
                        if (new string[] { "HOLD_STORE", "HOLD_COMM", "TIMELY", "CIO" }.Contains(_wIOUSource)) {
                            if (IOUConTractNoResult.Where(q => q.wLvlAgentCodeIn == _wCreditAgentCodeIn).Count() > 0) {
                                _wContractNo = IOUConTractNoResult.Where(q => q.wLvlAgentCodeIn == _wCreditAgentCodeIn).FirstOrDefault().wAgentIOUContractNo;
                            }

                            IOUSplitLst_IOUSource.Add(new IOUSplitModel() {
                                wAgentCodeIn = _wCreditAgentCodeIn,
                                wAgentCode_Display = _wCreditAgentCode_Display,
                                wDisplayAmount = _TtlIOUAmount,
                                wAmount = _TtlIOUAmount,
                                wPendingAmount = _TtlIOUAmount,
                                wIOUSource = _wIOUSource,
                                wContractNo = _wContractNo
                            });
                        }

                        //最後一層 如果乜都冇出公U
                        if (_OutStandingAmountHKD > 0) {
                            _Over = true;
                            _AgentSummaryCredit = AgentSummaryCredit.Where(q => q.wAgentLevel == 3 || q.wIsDirectCreditAcc == 'Y').OrderByDescending(o => o.wAgentLevel).FirstOrDefault();
                            _wCreditAgentCodeIn = _AgentSummaryCredit.wAgentCodeIn;
                            _wCreditAgentCode_Display = _AgentSummaryCredit.wAgentCode_Display;

                            _wIOUSource = "CIO";

                            if (IOUConTractNoResult.Where(q => q.wLvlAgentCodeIn == _wCreditAgentCodeIn).Count() > 0) {
                                _wContractNo = IOUConTractNoResult.Where(q => q.wLvlAgentCodeIn == _wCreditAgentCodeIn).FirstOrDefault().wAgentIOUContractNo;
                            }

                            _finalAmount = _TtlIOUAmount - IOUSplitLst_IOUSource.Sum(s => s.wAmount);

                            if (IOUSplitLst_IOUSource.Where(q => q.wAgentCodeIn == _wCreditAgentCodeIn && q.wIOUSource == _wIOUSource).Count() > 0) {
                                IOUSplitModel _tmpIOUSplitLst = IOUSplitLst_IOUSource.Where(q => q.wAgentCodeIn == _wCreditAgentCodeIn && q.wIOUSource == _wIOUSource).FirstOrDefault();

                                _tmpIOUSplitLst.wAmount = _tmpIOUSplitLst.wAmount + _finalAmount;
                                _tmpIOUSplitLst.wPendingAmount = _tmpIOUSplitLst.wPendingAmount + _finalAmount;
                                _tmpIOUSplitLst.wDisplayAmount = _tmpIOUSplitLst.wDisplayAmount + _finalAmount;

                                //_tmpIOUSplitLst.wAmount = _tmpIOUSplitLst.wAmount + Math.Floor(_TtlIOUAmount * (_OutStandingAmountHKD / _TtlIOUAmountHKD));
                                //_tmpIOUSplitLst.wPendingAmount = _tmpIOUSplitLst.wPendingAmount + Math.Floor(_TtlIOUAmount * (_OutStandingAmountHKD / _TtlIOUAmountHKD));
                                //_tmpIOUSplitLst.wDisplayAmount = _tmpIOUSplitLst.wDisplayAmount + Math.Floor(_TtlIOUAmount * (_OutStandingAmountHKD / _TtlIOUAmountHKD));
                            } else {
                                IOUSplitLst_IOUSource.Add(new IOUSplitModel() {
                                    wAgentCodeIn = _wCreditAgentCodeIn,
                                    wAgentCode_Display = _wCreditAgentCode_Display,

                                    wDisplayAmount = _finalAmount,
                                    wAmount = _finalAmount,
                                    wPendingAmount = _finalAmount,

                                    //wDisplayAmount = Math.Floor(_TtlIOUAmount * (_OutStandingAmountHKD / _TtlIOUAmountHKD)),
                                    //wAmount = Math.Floor(_TtlIOUAmount * (_OutStandingAmountHKD / _TtlIOUAmountHKD)),
                                    //wPendingAmount = Math.Floor(_TtlIOUAmount * (_OutStandingAmountHKD / _TtlIOUAmountHKD)),
                                    wIOUSource = _wIOUSource,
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

                        IOUSplitLst_IOUSource.Add(new IOUSplitModel() {
                            wAgentCodeIn = UcAgentVM.wAgentCodeIn,
                            wAgentCode_Display = UcAgentVM.AgentData.wAgentCode_Display,
                            wDisplayAmount = UcAmountVM.wAmount,
                            wAmount = UcAmountVM.wAmount,
                            wPendingAmount = UcAmountVM.wAmount,
                            wIOUSource = "IOU",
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
                                    IOUSplitLst_IOUSource.Add(new IOUSplitModel() {
                                        wAgentCodeIn = _wCreditAgentCodeIn,
                                        wAgentCode_Display = _wCreditAgentCode_Display,
                                        wDisplayAmount = _wRealAmount,
                                        wAmount = _wRealAmount,
                                        wPendingAmount = _wRealAmount,
                                        wIOUSource = "IOU",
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

                            _wIOUSource = "CIO";

                            if (IOUConTractNoResult.Where(q => q.wLvlAgentCodeIn == _wCreditAgentCodeIn).Count() > 0) {
                                _wContractNo = IOUConTractNoResult.Where(q => q.wLvlAgentCodeIn == _wCreditAgentCodeIn).FirstOrDefault().wAgentIOUContractNo;
                            }

                            _finalAmount = _TtlIOUAmount - IOUSplitLst_IOUSource.Sum(s => s.wAmount);

                            IOUSplitLst_IOUSource.Add(new IOUSplitModel() {
                                wAgentCodeIn = _wCreditAgentCodeIn,
                                wAgentCode_Display = _wCreditAgentCode_Display,

                                wDisplayAmount = _finalAmount,
                                wAmount = _finalAmount,
                                wPendingAmount = _finalAmount,

                                //wDisplayAmount = Math.Floor(_TtlIOUAmount * (_OutStandingAmountHKD / _TtlIOUAmountHKD)),
                                //wAmount = Math.Floor(_TtlIOUAmount * (_OutStandingAmountHKD / _TtlIOUAmountHKD)),
                                //wPendingAmount = Math.Floor(_TtlIOUAmount * (_OutStandingAmountHKD / _TtlIOUAmountHKD)),
                                wIOUSource = _wIOUSource,
                                wContractNo = _wContractNo
                            });
                        }

                        #endregion 海外 | 營運
                    }

                    foreach (var item in IOUSplitLst_IOUSource) {
                        //2019-07-22 15:15:29 Fix Options_RollSource_All沒有對應的Record時, 會有Error
                        item.wTranType = RollSource.Options_RollSource_All.Where(q => q.Key == item.wIOUSource).Select(s => s.wTranType).FirstOrDefault();
                        ///item.wTranType = RollSource.Options_RollSource_All.Where(q => q.Key == item.wIOUSource).FirstOrDefault().wTranType;
                        item.wMaxIOUHoldAmt = wTTLMaxIOUHoldAmt * item.wPendingAmount / UcAmountVM.wAmount;
                    }
                }

                if (IsPageActionNew) {
                    Cal_SubIOUSource();
                }
            }
        }

        private void Cal_SubIOUSource() {
            IOUSplitLst_SubIOUSource = new ObservableCollection<IOUSplitModel>();

            long _rowid = 1;
            long _subrowid = 1;
            decimal _RollAmt = 0;
            decimal _IOUAmt = 0;

            if (IsPageActionNew) {
                foreach (var item in IOUSplitLst) {
                    item.RowID = _rowid;
                    _rowid++;
                }
                foreach (var item in IOUSplitLst_IOUSource) {
                    item.RowID = _subrowid;
                    _subrowid++;
                }
            }

            _rowid = 1;
            _subrowid = 1;

            foreach (var item in IOUSplitLst) {
                _rowid = item.RowID;
                _RollAmt = item.wAmount;

                foreach (var subitem in IOUSplitLst_IOUSource) {
                    _subrowid = subitem.RowID;
                    _IOUAmt = subitem.wAmount - IOUSplitLst_SubIOUSource.Where(q => q.RowID == _subrowid).Sum(s => s.wAmount);
                    if (_IOUAmt > 0) {
                        IOUSplitModel _insertitem = new IOUSplitModel() {
                            RowID = _subrowid,
                            wRefRID = _rowid,
                            wAgentCodeIn = subitem.wAgentCodeIn,
                            wAgentCode_Display = subitem.wAgentCode_Display,
                            wDisplayAmount = _IOUAmt,
                            wAmount = _IOUAmt,
                            wPendingAmount = _IOUAmt,
                            wRollSource = subitem.wRollSource,
                            wIOUSource = subitem.wIOUSource,
                            wTranType = subitem.wTranType,
                            wContractNo = subitem.wContractNo
                        };

                        if (_RollAmt >= _IOUAmt) {
                            _RollAmt = _RollAmt - _IOUAmt;
                        } else {
                            _insertitem.wDisplayAmount = _RollAmt;
                            _insertitem.wPendingAmount = _RollAmt;
                            _insertitem.wAmount = _RollAmt;
                            _RollAmt = 0;
                        }

                        IOUSplitLst_SubIOUSource.Add(_insertitem);

                        if (_RollAmt == 0) {
                            continue;
                        }
                    }
                }
            }
        }

        /// <summary>
        /// 計算最大可借額, 因唱M 為HKD 需要轉換
        /// </summary>
        /// <param name="pTtlIOUAmount">總需要借貸額</param>
        /// <param name="pTtlIOUAmountHKD">總需要借貸額 HKD</param>
        /// <param name="pBal">最大額 HKD</param>
        /// <param name="ptmpIOUAmountHKD">最大可扣數額 HKD</param>
        /// <param name="ptmpTTLIOUAmountHKD">已扣數額 HKD</param>
        /// <param name="oRealAmount">實際借貸額</param>
        /// <param name="otmpTTLIOUAmountHKD">已扣數額 HKD</param>
        /// <param name="oOutStandingAmountHKD">剩餘扣數額 HKD</param>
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

        private async void Load_OperateRefNo(string pRefNo) {
            string _OperateRefNo = pRefNo.ToUpper();
            string _bindRefNo = "";
            string _msg = "";
            if (_OperateRefNo != "" && __LoadDataTrigger) {
                CheckBindingOperateRefNoResultCollectionRp _u = await __repository.CheckBindingOperateRefNo(_OperateRefNo, "Y");

                List<CheckBindingOperateRefNoResult> _OperateRefNoResult = _u.wLst.ToList();
                if (_OperateRefNoResult.Where(q => q.wAlreadyBind == "Y").Count() > 0) {
                    foreach (CheckBindingOperateRefNoResult _rec in _OperateRefNoResult.Where(q => q.wAlreadyBind == "Y").ToList()) {
                        _bindRefNo += _rec.wRefNo + ", ";
                    }
                    _msg = string.Format("{0}:{1}", Lang.txtOperateNoAlreadyBind, _bindRefNo);
                    ShowMessage(DialogType.Caution, _msg);

                    wOperateRefNo = "";
                } else {
                    if (_OperateRefNoResult.Where(q => q.wAlreadyBind == "").Count() > 0) {
                        CheckBindingOperateRefNoResult _rec = _OperateRefNoResult.Where(q => q.wAlreadyBind == "").OrderByDescending(q => q.wOpSeqNo).Take(1).FirstOrDefault();
                        UcAgentVM.wAgentCodeIn = _rec.wOpIntroducerCodeIn;
                        wBetLocation = _rec.wOPGameSiteName;

                        if (IsPageActionNew) {
                            UcAmountVM.wCurrCode = _rec.wCurrCode;
                            UcAmountVM.wAmount = Convert.ToDecimal(_rec.wOpCapitalHKD);
                        }
                    } else {
                        _msg = string.Format("{0}:{1}", Lang.txtMsgCannotFind, Lang.txtOperateRefNo);
                        ShowMessage(DialogType.Caution, _msg);

                        wOperateRefNo = "";
                    }
                }
            }
        }

        private async void chkInvalidForeignTourNo(string value) {
            if (__LoadDataTrigger) {
                string _msg = "";

                if (value == "")
                    return;
                CheckForeignTourNoRt _rt = new CheckForeignTourNoRt() { pAgentCodeIn = UcAgentVM.wAgentCodeIn, pForeignTourNo = value, pLocation = wSite };
                CheckForeignTourNoRp _u = await __repository.CheckForeignTourNo(_rt);
                if (!_u.wResult) {
                    _msg = string.Format("{0}:{1}", Lang.txtMsgCannotFind, Lang.txtForeignTourNo);
                    ShowMessage(DialogType.Caution, _msg);

                    wForeignTourNo = string.Empty;
                }
            }
        }

        private void CallFlow() {
            if (IsFlow) {
                Set_FlowPage(new FlowModel() {
                    bFunctionCd = FunctionCd,
                    bFlowCd = FlowCd,
                    bActionType = ActionType.EDIT,
                    pBPlayRefNo = wBPlayRefNo,
                    pTelebetTranDtlRowID = wTelebetTranDtlRowID
                }, !(PageActionType == ActionType.INSERT));
            }
        }

        private void Create_IOUSplitLst() {
            if (IOUSplitLst != null) {
                IOUSplitLst.CollectionChanged -= IOUSplitLst_CollectionChanged;
            }

            IOUSplitLst = new ObservableCollection<IOUSplitModel>();
            IOUSplitLst.CollectionChanged += IOUSplitLst_CollectionChanged;
        }

        private void Del_IOUSplit(IOUSplitModel pdata) {
            IOUSplitLst.Remove(pdata);
        }

        private void Add_IOUSplit() {
            if (!string.IsNullOrEmpty(UcAgentVM.wAgentCodeIn) && UcAmountVM.wAmount > 0 && AgentSummaryCredit != null) {
                IOUSplitLst.Add(new IOUSplitModel() {
                    wAgentCodeIn = UcAgentVM.wAgentCodeIn,
                    wAgentCode_Display = UcAgentVM.wAgentCode_DisPlay,
                    wDisplayAmount = 0,
                    wAmount = 0,
                    wPendingAmount = 0,
                    wContractNo = IOUConTractNoResult.Where(q => q.wLvlAgentCodeIn == UcAgentVM.wAgentCodeIn).Select(s => s.wAgentIOUContractNo).FirstOrDefault()
                });
            }
        }

        private void UpdateCreditDay(string pEditMode) {
            if (IsEnabled) {
                if (IOUSplitLst != null) {
                    //bool _IOUCreditSummary_Check = false;

                    foreach (IOUSplitModel item in IOUSplitLst) {

                        //if (IOUCreditSummary != null) {
                        //    if (IOUCreditSummary.wCreditDay != 0 && Convert.ToDecimal(IOUCreditSummary.wPercent) != 0) {
                        //        item.wCreditDay = IOUCreditSummary.wCreditDay;
                        //        item.wPenaltyRate = Convert.ToDecimal(IOUCreditSummary.wPercent);
                        //        _IOUCreditSummary_Check = true;
                        //    }
                        //}

                        //if (!_IOUCreditSummary_Check) {
                        //    if (pEditMode == "wConditionType") {
                        //        if (item.wConditionType == "30DAY") {
                        //            item.wCreditDay = 30;
                        //        } else if (UcAmountVM.wCurrCode == "CNY" || item.wRollSource == "MTHINT") {
                        //            item.wCreditDay = 25;
                        //        } else if (item.wRollSource == "MTHINT_M") {
                        //            item.wCreditDay = 15;
                        //        } else {
                        //            item.wCreditDay = 15;
                        //        }
                        //    } else {
                        //        if (UcAmountVM.wCurrCode == "CNY" || item.wRollSource == "MTHINT") {
                        //            item.wCreditDay = 25;
                        //        } else if (item.wRollSource == "MTHINT_M") {
                        //            item.wCreditDay = 15;
                        //        } else if (item.wConditionType == "30DAY") {
                        //            item.wCreditDay = 30;
                        //        } else {
                        //            item.wCreditDay = 15;
                        //        }
                        //    }
                        //}

                        var _cd = GetIOUCreditDays(item.wRollSource);

                        int _wCreditDay = 0;
                        decimal _wPenaltyRate = 0;

                        if (IOUCreditSummary != null) {
                            _wCreditDay = IOUCreditSummary.wCreditDay;
                            _wPenaltyRate = Convert.ToDecimal(IOUCreditSummary.wPercent);
                        }

                        if (_cd != null) {
                            _wCreditDay = _cd.wCreditDay;
                            _wPenaltyRate = Convert.ToDecimal(_cd.wPercent);
                        }

                        if (_wPenaltyRate > 0) {
                            item.wPenaltyRate = _wPenaltyRate;
                        }

                        //如果直接改30天期最優先
                        //澳門 人民幣,月息優先
                        //如果-1 即係搵唔到..要用mCreditDaySet
                        if (pEditMode == "wConditionType" && item.wConditionType == "30DAY") {
                            item.wCreditDay = 30;
                        } else if ((LoginInfo.wLocation == "macau" && (UcAmountVM.wCurrCode == "CNY" || item.wRollSource == "MTHINT") && _cd == null) || _wCreditDay == -1) {

                            string _SearchAgentType = "AGENT";

                            if (UcAgentVM.AgentFurtherData != null) {
                                if (UcAgentVM.AgentFurtherData.wCapitalAmt > 0) {
                                    _SearchAgentType = "PARTICIPANT";
                                }
                            }

                            List<mCreditDaySetModel> _mcs = SysInfo.CreditDaySetModelLst.Where(q => q.wLocation == LoginInfo.wLocation
                            && q.wAgentType == _SearchAgentType
                            && q.wCurrCode == UcAmountVM.wCurrCode
                            && q.wRollSource == ""
                            && q.wIsDefault == 'N').ToList();

                            if (item.wRollSource == "MTHINT"
                                //|| item.wRollSource == "MTHINT_M"
                                ) {
                                _mcs = SysInfo.CreditDaySetModelLst.Where(q => q.wLocation == LoginInfo.wLocation
                                && q.wAgentType == _SearchAgentType
                                && q.wCurrCode == UcAmountVM.wCurrCode
                                && q.wRollSource == item.wRollSource
                                && q.wIsDefault == 'N').ToList();
                            }

                            if (_mcs.Count == 0) {
                                _mcs = SysInfo.CreditDaySetModelLst.Where(q => q.wLocation == LoginInfo.wLocation && q.wAgentType == _SearchAgentType && q.wIsDefault == 'Y').ToList();
                            }

                            item.wCreditDay = _mcs.Select(s => s.wCreditDay).FirstOrDefault();

                        } else if (_wCreditDay > 0) {
                            item.wCreditDay = _wCreditDay;
                        } else if (item.wConditionType == "30DAY") {
                            item.wCreditDay = 30;
                        } else {
                            item.wCreditDay = 15;
                        }

                    }
                }




            }
        }

        //-------------------------
        private void OnRefNo_LostFocusCommmand(TextBox tb) {
            //if (isIOURefNo_AutoGen == true) return;

            //if (!string.IsNullOrEmpty(tb.Text)) {
            //    System.Text.RegularExpressions.Regex r = new System.Text.RegularExpressions.Regex("^[a-zA-Z0-9]*$");
            //    if (r.IsMatch(tb.Text)) {
            //        tb.Text = tb.Text.ToUpper();
            //        //LoadSameRefNo(tb.Text, IOUTranResult.RowID, tb);
            //    } else {
            //        ShowMessage(DialogType.Information, Lang.msgInfoRefNoOnlyAlphaNumeric);
            //        tb.Text = string.Empty;
            //        tb.Focus();
            //    }
            //}
        }

        private void OnCentroidPersonCheckCommand() {
            if (!string.IsNullOrEmpty(UcAgentVM.wAgentCodeIn)) {
                CreatePopup(typeof(PopupCentroidPersonCheckView), "Pop_CentroidPerson", new CentroidPersonCheckModel() {
                    AgentCodeIn = UcAgentVM.wAgentCodeIn,
                    AgentCode = UcAgentVM.wAgentCode,
                    AgentName = string.IsNullOrEmpty(UcAgentVM.wAgentCName) ? UcAgentVM.AgentData.wEName : UcAgentVM.wAgentCName,
                    Birthdate = (DateTime)UcAgentVM.AgentData.wBirthDate,
                    IDType = UcAgentVM.AgentData.wIDType,
                    IDNo = UcAgentVM.AgentData.wIDNo,
                    JunketCode = SysInfo.mSysTable.Where(w => w.wItemCode == "CENTROID_JUNKET_CODE").Select(s => s.wValue).FirstOrDefault() ?? ""
                }, true, ActionType.EDIT);
            }
        }

        private void Del_Return(object pRtnRecord) {
            if (pRtnRecord is GetSpecialIOUTranByCage_ReturnResult) {
                CreatePopup_TransferAllTran(((GetSpecialIOUTranByCage_ReturnResult)pRtnRecord).wGuid);
            } else {
                CreatePopup_TransferAllTran(((GetIOUTran_Return_MarkerDtlResult)pRtnRecord).wGuid);
            }
        }

        private void UpdateTelebetTranDtl(string pIOUGuid, string pHoldRefNo) {
            GetTelebetTranDtlRp _u = __repository.GetTelebetTranDtl(new GetTelebetTranDtlRt() { pRowID = wTelebetTranDtlRowID });

            if (_u.wRecordCount > 0) {
                GetTelebetTranDtlResult _tranDtldata = _u.wLst.FirstOrDefault();
                _tranDtldata.wIOUGuid = pIOUGuid;
                //_tranDtldata.wHoldRefNo = pHoldRefNo;

                SetTelebetTranDtlRp _setTranDtlRp = __repository.SetTelebetTranDtl(_tranDtldata, 'U');
            }
        }


        private void LoadCallingList() {

            UcMarkerCallingListVM.CallingList = new ObservableCollection<Base.Model.IOUCallingListModel>();
            ObservableCollection<Base.Model.IOUCallingListModel> _CallingList = new ObservableCollection<Base.Model.IOUCallingListModel>();
            if (LoginInfo.wIOUCallingList_RowID == 0) {

                foreach (var item in IOUSplitLst) {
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
                        wGuid = ""

                    });
                }
            }
            if (IOUSplitLst.Where(x => x.wRollSource == "CIO").Any()) {

                _CallingList.Add(new Base.Model.IOUCallingListModel() {
                    RowID = 0,
                    wAgentCodeIn = "",
                    wAgentCode_Display = "CIO",
                    wAgentCName = "CIO",
                    wKey = "",
                    wStatus = "",
                    IsCalled = false,
                    wCurrCode = UcAmountVM.wCurrCode,
                    wAmount = UcAmountVM.wAmount,
                    wGuid = ""

                });
            }

            UcMarkerCallingListVM.CallingList = _CallingList;

        }

        /// <summary>
        /// OP#17393 好E投錢包管理 
        /// </summary>
        /// <param name="pIOUGuid"></param>
        /// <param name="pHoldRefNo"></param>
        private void UpdateTelebetAgentWalletTran(string pIOUGuid, string pHoldRefNo) {
            //
            // wTelebetWalletRowID
            //先用wTelebetWalletRowID Get  eTelebetAgentWalletTran, 然后 Update  wIOUGuid
            //update  telb.eTelebetAgentWalletTran set wIOUGuid = pIOUGuid  where rowid = wTelebetWalletRowID
            GetTelebetAgentWalletTranByRowIDRp _rp = __repository.GetTelebetAgentWalletTranByRowID(new GetTelebetAgentWalletTranByRowIDRt() { pRowID = wTelebetWalletRowID });
            if (_rp.wLst.Count() > 0) {
                List<GetTelebetAgentWalletTranByRowIDResult> _list = _rp.wLst.ToList();
                _list.ForEach(r => {
                    r.wIOUGuid = pIOUGuid;
                    // r.wStatus = "C";2018-04-12 17:53  要加柴戶口才算完成
                    r.RecordState = "U";
                });
                SetProcessTelebetAgentWalletTranRt _rt = new SetProcessTelebetAgentWalletTranRt() { pData = _list.ToArray() };
                SetProcessTelebetAgentWalletTranRp _rtnRp = __repository.SetProcessTelebetAgentWalletTran(_rt);
                if (_rtnRp.msg != "OK") {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rtnRp.msg);

                } else {
                    SendTelbAgentWalletSMS(UcAgentVM.wAgentCodeIn, _rp.wLst.Select(s => s.wGuid).FirstOrDefault());
                }
            }
        }
        /// <summary>
        /// 2018-11-14 R#52752  SCM V3 未完成
        /// </summary>
        /// <param name="pIOUGuid"></param>
        /// <param name="pHoldRefNo"></param>
        //private void UpdateTelebetWalletTran(string pIOUGuid, string pHoldRefNo) {
        //    //要更新SUNERP.dbo.TelebetWalletTran
        //    GetTelebetWalletTranByRowIDRp _u = __repository.GetTelebetWalletTranByRowID(new GetTelebetWalletTranByRowIDRt() { pRowID = wTelebetWalletRowID });
        //    if (_u.wRecordCount > 0) {
        //        _u.wLst.ToList().ForEach(r => {
        //            r.UUIDMarker = pIOUGuid;
        //            //  r.SysStatus = "C"; 要加柴戶口才算完成
        //            r.RecordState = "U";
        //        });

        //        SetProcessTelebetWalletTranRt _rt = new SetProcessTelebetWalletTranRt() {
        //            pData = _u.wLst,
        //            bActionType = 'U',
        //            bMainCompNo = LoginInfo.wCompMainNo,
        //            bCageCodeIn = LoginInfo.wCageCodeIn
        //        };

        //        SetProcessTelebetWalletTranRp _setTranDtlRp = __repository.SetProcessTelebetWalletTran(_rt);
        //        if (_setTranDtlRp.msg != "OK") {
        //            ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _setTranDtlRp.msg);
        //        } else {
        //            //sms
        //            SendTelbWalletSMS(UcAgentVM.wAgentCodeIn, _u.wLst.Select(s => s.UUID).FirstOrDefault());
        //        }

        //    }
        //}

        //OP#19745 加GUID 到LOG (eIVRActionVerifyRequestDtl.wTranGuid) 
        private async void UpdateIVRActionVerifyRequestDtl(string pIOUGuid) {
            GetIVRActionVerifyRequestDtlByRidRp _rp = await __repository.GetIVRActionVerifyRequestDtlByRid(new GetIVRActionVerifyRequestDtlByRidRt() { pRowID = __IVRActionVerifyRequestDtlRid });
            if (_rp.wRecordCount > 0) {
                List<GetIVRActionVerifyRequestDtlByRidResult> _list = _rp.wLst.ToList();
                _list.ForEach(r => {
                    r.wTranGuid = pIOUGuid;
                    r.RecordState = "U";
                });
                SetIVRActionVerifyRequestDtlRt _setRt = new SetIVRActionVerifyRequestDtlRt() { pData = _list.ToArray() };
                SetIVRActionVerifyRequestDtlRp _setRp = await __repository.SetIVRActionVerifyRequestDtl(_setRt);
                if (_setRp.msg != "OK") {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _setRp.msg);
                }


            }
        }

        private void SendTelbAgentWalletSMS(string pAgentCodeIn, string pGuid) {
            if (SysInfo.GetLoginInfoSysParam("IS_ENABLE_SMS_TELB_AGENT_WALLET", "") == "Y") {
                List<Share.Models.SMS.SetSMSModel> smsModelList = new List<Share.Models.SMS.SetSMSModel>();

                Share.Models.SMS.SetSMSModel _smsModel = new Share.Models.SMS.SetSMSModel();
                _smsModel.wAgentCodeIn = pAgentCodeIn;
                _smsModel.SMSType = SMSTemplateType.SMS_TELB_AGENT_WALLET;
                _smsModel.MainCompNo = LoginInfo.wCompMainNo;
                _smsModel.ActionType = 'I';
                _smsModel.pGuid = pGuid;
                _smsModel.pUpdBy = base.UpdateUserRid ?? 0;
                smsModelList.Add(_smsModel);
                BaseSetSMS(smsModelList);
            }

        }

        //private void SendTelbWalletSMS(string pAgentCodeIn, string pGuid) {
        //    // if (SysInfo.GetLoginInfoSysParam("IS_ENABLE_SMS_TELB_AGENT_WALLET", "") == "Y") {
        //    List<Share.Models.SMS.SetSMSModel> smsModelList = new List<Share.Models.SMS.SetSMSModel>();

        //    Share.Models.SMS.SetSMSModel _smsModel = new Share.Models.SMS.SetSMSModel();
        //    _smsModel.wAgentCodeIn = pAgentCodeIn;
        //    _smsModel.SMSType = SMSTemplateType.SMS_SCMV3_TELB_WALLET;
        //    _smsModel.MainCompNo = LoginInfo.wCompMainNo;
        //    _smsModel.ActionType = 'I';
        //    _smsModel.pGuid = pGuid;
        //    _smsModel.pUpdBy = base.UpdateUserRid ?? 0;
        //    smsModelList.Add(_smsModel);
        //    BaseSetSMS(smsModelList);
        //    // }

        //}

        private async void LoadAgentOverdueMarkerSummaryByAgentCodeIn(string pAgentCodeIn) {
            IsReturnIOUNotify = false;

            if (string.IsNullOrWhiteSpace(pAgentCodeIn)) {
                return;
            }
            var _rp = await __repository.GetAgentOverdueMarkerSummaryByAgentCodeIn(new GetAgentOverdueMarkerSummaryByAgentCodeInRt { pAgentCodeIn = pAgentCodeIn });
            if (_rp.msg == "OK") {
                if (_rp.wLst != null && _rp.wLst.Count() > 0) {
                    if (_rp.wLst[0].IsReturnIOUNotify == "Y") {
                        IsReturnIOUNotify = true;
                    }
                }
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
            }

        }



        //2019-08-19 客人名稱名稱中客人黑名單時需要彈出提示並顯示
        private async void LoadBlackListInfoByMatchKey(int pCompNo, BlackListCheckModel[] pChecklist, bool isAddNew) {
            var _rp = await __repository.GetBlackListInfoByMatchKeyV2(new MarkerService.GetBlackListInfoByMatchKeyV2Rt { pCompNo = pCompNo, pCheckLst = pChecklist });
            if (_rp == null)
            {
                /*OP#476 追蹤用*/
                LogFatal(
                    "\r\n" +
                    string.Concat("\r\n DateTime : ", DateTime.UtcNow.AddHours(8)) +
                    string.Concat("\r\n session : ", LoginInfo.wLoginGuid, " ", LoginInfo.wUserId) +
                    string.Concat("\r\n Process : ", "MarkerDtlV2ViewModel LoadBlackListInfoByMatchKey() _rp is Null") +
                    "\r\n"
                );
            }
            if (_rp.msg == "OK") {
                //記錄有提示的黑名單
                List<BlackListItem> _BlackListItem = new List<BlackListItem>();
                bool _isMatch = (_rp.wLst != null && _rp.wLst.Count() > 0);
                if (isAddNew) {
                    AddBlackListMatch(pChecklist[0].LogType, pChecklist[0].AgentCodeIn, pChecklist[0].CustomerRID, pChecklist[0].CustName, _isMatch);
                }
                if (_rp.wLst != null && _rp.wLst.Count() > 0) {
                    foreach (var item in _rp.wLst) {
                        string _blackListType = "";
                        _blackListType = string.IsNullOrWhiteSpace(item.BlackListType) ? "" : LogBlackListTypeOptLst.Options.Where(w => w.Key == item.BlackListType).FirstOrDefault()?.Title;

                        byte[] pbyte = null;
                        if (item.PhotoData != null) {
                            pbyte = item.PhotoData.Bytes;
                        }
                        _BlackListItem.Add(new BlackListItem() {
                            BlackListName = item.BlackListName,
                            BlackListType = _blackListType,
                            BlackListCompName = item.BlackListCompName,
                            IDNo = item.IDNo,
                            IDTypeName = item.IDTypeName,
                            BirthDate = item.BirthDate,
                            IsMatchBirthDate = item.IsMatchBirthDate,
                            IsMatchIDNo = item.IsMatchIDNo,
                            IsMatchName = item.IsMatchName,
                            Remark = item.Remark,
                            //Photo = _image,
                            PhotoByte = pbyte,
                            PhotoGuid = item.PhotoUUID
                        });
                    }

                    Messenger.Default.Send(new BlackLstMessage {
                        Title = Lang.txtBalckLst,
                        BlackList = _BlackListItem
                    });
                }
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
            }
        }

        /// <summary>
        /// 記錄現時的戶口或客人是否中了黑名單
        /// </summary>
        private void AddBlackListMatch(string pLogType, string pAgentCodeIn, long? pCustomerRID, string pCustName, bool pIsMatch) {
            BlackListMatchModel _item = __blackListMatchList.Where(s => s.pLogType == pLogType && s.pAgentCodeIn == pAgentCodeIn && s.pCustomerRID == pCustomerRID && s.pCustName == pCustName).FirstOrDefault();
            if (_item != null) {
                __blackListMatchList.Remove(_item);
            }
            __blackListMatchList.Add(new BlackListMatchModel() {
                pLogType = pLogType,
                pAgentCodeIn = pAgentCodeIn,
                pCustomerRID = pCustomerRID,
                pCustName = pCustName,
                IsMatch = pIsMatch
            });
        }

        /// <summary>
        /// Check是否黑名單記錄
        /// </summary>
        /// <param name="pAgentCodeIn"></param>
        /// <param name="pCustomerRID"></param>
        /// <param name="pCustName"></param>
        /// <returns></returns>
        private bool CheckIsBlackListTran(string pAgentCodeIn, long? pCustomerRID, string pCustName) {
            if (__blackListMatchList.Where(s => s.pLogType == "AGENT" && s.pAgentCodeIn == pAgentCodeIn && s.IsMatch == true).Count() > 0) {
                return true;
            }
            if (pCustomerRID != null) {
                if (__blackListMatchList.Where(s => s.pLogType == "CUST" && s.pCustomerRID == pCustomerRID && s.IsMatch == true).Count() > 0) {
                    return true;
                }
            } else {
                if (__blackListMatchList.Where(s => s.pLogType == "CUST" && !string.IsNullOrEmpty(s.pCustName) && s.pCustName == pCustName && s.IsMatch == true).Count() > 0) {
                    return true;
                }
            }


            return false;
        }

    }
    #endregion private functions
}
