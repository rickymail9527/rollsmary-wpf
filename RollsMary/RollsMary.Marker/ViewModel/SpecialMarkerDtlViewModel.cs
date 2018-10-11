using GalaSoft.MvvmLight.Command;
using GalaSoft.MvvmLight.Messaging;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Marker.MarkerService;
using RollsMary.Marker.Model;
using RollsMary.Marker.Service;
using RollsMary.Marker.View;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;
using System.Windows.Input;

namespace RollsMary.Marker.ViewModel {
    public class SpecialMarkerDtlViewModel : ViewModelBase {

        public override void Cleanup() {
            if (_UcAgentVM != null) {
                _UcAgentVM.PropertyChanged -= _UcAgentVM_PropertyChanged;
            }
            if (_UcAmountVM1 != null) {
                _UcAmountVM1.PropertyChanged -= _UcAmountVM1_PropertyChanged;
                _UcAmountVM1 = null;
            }
            if (_UcAmountVM2 != null) {
                _UcAmountVM2.PropertyChanged -= _UcAmountVM2_PropertyChanged;
                _UcAmountVM2 = null;
            }
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<SpecialMarkerDtlViewModel>(TypeKey);
        }

        #region properties
        private IMarkerRepository __repository;

        private List<GetAgentSummary_UpLvInfoResult> __tempAgentCreditLst;
        //reset the text
        private List<GetSpecialIOUTran_SameRefNoResult> __SameRefNoResult;
        private GetIOUCreditSummaryResult __CreditSummaryResult;

        private string __prevOperateRefNo = "";
        private bool __IsPageActionNew = true;

        public decimal? __tmpFixRate = 0.00M;
        public decimal? __tmpAmountF = 0.00M;
        public decimal? __tmpFixRateHKD = 0.00M;
        public decimal? __tmpAmount = 0.00M;
        private string __pTranType = "";
        private GetSpecialIOUTran_ByRowIdResult _printData;

        private bool __isSendSMS = false;
        private bool __isOnlyUpdatePhoto = false;
        private decimal __wAmount = 0;

        private string _CheckedAgentCodeIn = "";
        private bool _checked = false;
        private AuthorizedModel __Authorized = null;

        #endregion properties

        public SpecialMarkerDtlViewModel(IMarkerRepository pRepository) {
            __repository = pRepository;
            ReturnCommand = new RelayCommand(ReturnClick);
            OperateRefNoCommand = new RelayCommand<object>((value) => OperateRefNo_LostFocus(value));
            ForeignTourNoCommand = new RelayCommand<string>((value) => ForeignTourNo_LostFocus(value));
            RefNoCommand = new RelayCommand<string>((value) => RefNo_LostFocus(value));
            EditAmtHKDCommand = new RelayCommand(EditAmtHKDClick);
            EditCommand = new RelayCommand(EditClick);
            TranTypeCommand = new RelayCommand<string>((value) => TranTypeChange(value));
            DeleteCommand = new RelayCommand<GetSpecialIOUTranByCage_ReturnResult>(OnDeleteReturnData);
            Messenger.Default.Register<MessengerAction>(this, OnReladData);
        }

        #region getter and setter

        //dtl基本信息

        #region 幾個數據源
        private GetSpecialIOUTran_ByRowIdResult _IOUTranResult;
        public GetSpecialIOUTran_ByRowIdResult IOUTranResult { get { return _IOUTranResult; } set { Set(() => IOUTranResult, ref _IOUTranResult, value); } }

        //M息記錄
        private GetIOUPenalty_Grp_FirstRow_MarkerResult _IOUPenaltyResult;
        public GetIOUPenalty_Grp_FirstRow_MarkerResult IOUPenaltyResult { get { return _IOUPenaltyResult; } set { Set(() => IOUPenaltyResult, ref _IOUPenaltyResult, value); } }

        //限額
        private List<AgentCreditModel> _AgentCreditLstLst;
        public List<AgentCreditModel> AgentCreditLst { get { return _AgentCreditLstLst; } set { Set(() => AgentCreditLst, ref _AgentCreditLstLst, value); } }

        //還款記錄
        private List<GetSpecialIOUTranByCage_ReturnResult> _MarkerReturnLst;
        public List<GetSpecialIOUTranByCage_ReturnResult> MarkerReturnLst { get { return _MarkerReturnLst; } set { Set(() => MarkerReturnLst, ref _MarkerReturnLst, value); } }

        private GetSpecialIOUTranByCage_ReturnResult _MarkerReturnResult;
        public GetSpecialIOUTranByCage_ReturnResult MarkerReturnResult { get { return _MarkerReturnResult; } set { Set(() => MarkerReturnResult, ref _MarkerReturnResult, value); } }
        #endregion

        private ObservableCollection<Option> _TranTypeOptLst = new ObservableCollection<Option>(RollsMary.Share.Global.OptionLst.IOUTranTypeLst.Options_SPIOU_F);
        public ObservableCollection<Option> TranTypeOptLst {
            get { return _TranTypeOptLst; }
            set {
                Set(() => TranTypeOptLst, ref _TranTypeOptLst, value);
            }
        }

        private ObservableCollection<RollSourceModel> _IOUSourceOptList = new ObservableCollection<RollSourceModel>(Share.Global.OptionLst.RollSource.Options_RollSource);

        public ObservableCollection<RollSourceModel> IOUSourceOptList {
            get { return _IOUSourceOptList; }
            set { Set(() => IOUSourceOptList, ref _IOUSourceOptList, value); }
        }

        private RollSourceModel _SelectIOUSourceItem;

        public RollSourceModel SelectIOUSourceItem {
            get { return _SelectIOUSourceItem; }
            set {
                Set(() => SelectIOUSourceItem, ref _SelectIOUSourceItem, value);
                if (_SelectIOUSourceItem != null) {
                    IOUTranResult.wRollSource = _SelectIOUSourceItem.Key;
                    IOUTranResult.wTranType = _SelectIOUSourceItem.wTranType;
                    OnIOUSource_SelectionChangedCommmand();
                }
            }
        }

        private Option _SelectTranTypeItem;

        public Option SelectTranTypeItem {
            get { return _SelectTranTypeItem; }
            set {
                Set(() => SelectTranTypeItem, ref _SelectTranTypeItem, value);
                if (_SelectTranTypeItem != null) {
                    IOUTranResult.wTranType = _SelectTranTypeItem.Key;
                    //OnTranType_SelectionChangedCommmand();
                }
            }
        }

        #region UcControl

        private UcCompanyViewModel _UcCompanyVM;
        public UcCompanyViewModel UcCompanyVM {
            get {
                if (_UcCompanyVM == null) {
                    _UcCompanyVM = new UcCompanyViewModel();
                    _UcCompanyVM.IsShowAllCompany = false;
                    _UcCompanyVM.IsShowAllLocation = false;
                    _UcCompanyVM.IsShowCurrCode = false;
                    _UcCompanyVM.IsShowLocation = false;
                }
                return _UcCompanyVM;
            }
        }

        private UcAgentViewModel _UcAgentVM;
        public UcAgentViewModel UcAgentVM {
            get {
                if (_UcAgentVM == null) {
                    _UcAgentVM = new UcAgentViewModel(this.FunctionCd);
                    _UcAgentVM.wAgentCodeText = Lang.txtIOUAgent;
                    _UcAgentVM.PropertyChanged += _UcAgentVM_PropertyChanged;
                }
                return _UcAgentVM;
            }
            set {
                Set(() => UcAgentVM, ref _UcAgentVM, value);
                _UcAgentVM.PropertyChanged += _UcAgentVM_PropertyChanged;
            }
        }

        void _UcAgentVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "wAgentCodeIn") {
                LoadSelectedAgentOtherData();
            }
            if (e.PropertyName == "AgentData") {
                if (_UcAgentVM.AgentData != null && __IsPageActionNew) {
                    CheckAgentCreditExpireDay();
                }
            }
        }

        private UcCustomerViewModel _UcCustomerVM;
        public UcCustomerViewModel UcCustomerVM {
            get {
                if (_UcCustomerVM == null) {
                    _UcCustomerVM = new UcCustomerViewModel();
                    _UcCustomerVM.PropertyChanged += _UcCustomerVM_PropertyChanged;
                }
                return _UcCustomerVM;
            }
        }

        private UcAmountViewModel _UcAmountVM1;
        public UcAmountViewModel UcAmountVM1 {
            get {
                //Load when using control
                if (_UcAmountVM1 == null) {
                    _UcAmountVM1 = new UcAmountViewModel();
                    _UcAmountVM1.IsTenk = true;
                    _UcAmountVM1.wTxtCurrCode = Lang.txtMarkerCurrency;
                    _UcAmountVM1.wTxtFxRate = Lang.wCurrRate;
                    _UcAmountVM1.wTxtAmount = Lang.wSumAmount;
                    _UcAmountVM1.wCurrCode = LoginInfo.wCurrCode;
                    _UcAmountVM1.PropertyChanged += _UcAmountVM1_PropertyChanged;
                }
                return _UcAmountVM1;
            }
        }


        private UcAmountViewModel _UcAmountVM2;
        public UcAmountViewModel UcAmountVM2 {
            get {
                //Load when using control
                if (_UcAmountVM2 == null) {
                    _UcAmountVM2 = new UcAmountViewModel();
                    _UcAmountVM2.IsTenk = true;
                    _UcAmountVM2.wTxtCurrCode = Lang.txtSettleCurrency;
                    _UcAmountVM2.wTxtFxRate = Lang.txtHKDFxRate;
                    _UcAmountVM2.wTxtAmount = Lang.wSumAmount;
                    _UcAmountVM2.wTxtAmountHKD = Lang.wPendingAmount;
                    _UcAmountVM2.wCurrCode = LoginInfo.wCurrCode;
                    _UcAmountVM2.IsEnabledwCurrCode = false;
                    _UcAmountVM2.PropertyChanged += _UcAmountVM2_PropertyChanged;
                }
                return _UcAmountVM2;
            }
        }

        #endregion

        //TextBlock文本
        #region TextBlock文本
        private string _wHeaderTitle;
        public string wHeaderTitle { get { return _wHeaderTitle; } set { Set(() => wHeaderTitle, ref _wHeaderTitle, value); } }

        private string _TxtwAmount = Lang.txtIOUHK;
        public string TxtwAmount { get { return _TxtwAmount; } set { Set(() => TxtwAmount, ref _TxtwAmount, value); } }

        private string _TxtAmountForeign = Lang.txtIOU10k;
        public string TxtAmountForeign { get { return _TxtAmountForeign; } set { Set(() => TxtAmountForeign, ref _TxtAmountForeign, value); } }

        private string _TxtAmount = Lang.txtIOU10k;
        public string TxtAmount { get { return _TxtAmount; } set { Set(() => TxtAmount, ref _TxtAmount, value); } }

        private string _TxtRealDate = Lang.txtFromDate;
        public string TxtRealDate { get { return _TxtRealDate; } set { Set(() => TxtRealDate, ref _TxtRealDate, value); } }

        #endregion

        //visibility of control
        #region visibility of control
        private Visibility _VisBtnReturn = Visibility.Collapsed;
        public Visibility VisBtnReturn { get { return _VisBtnReturn; } set { Set(() => VisBtnReturn, ref _VisBtnReturn, value); } }

        private Visibility _VisSpIOUPenalty = Visibility.Visible;
        public Visibility VisSpIOUPenalty { get { return _VisSpIOUPenalty; } set { Set(() => VisSpIOUPenalty, ref _VisSpIOUPenalty, value); } }

        private Visibility _VisSpForeignRefNo = Visibility.Visible;
        public Visibility VisSpForeignRefNo { get { return _VisSpForeignRefNo; } set { Set(() => VisSpForeignRefNo, ref _VisSpForeignRefNo, value); } }

        private Visibility _VisSpRtnIOUPenalty = Visibility.Collapsed;
        public Visibility VisSpRtnIOUPenalty { get { return _VisSpRtnIOUPenalty; } set { Set(() => VisSpRtnIOUPenalty, ref _VisSpRtnIOUPenalty, value); } }

        private Visibility _VisBrdReturnRecords = Visibility.Visible;
        public Visibility VisBrdReturnRecords { get { return _VisBrdReturnRecords; } set { Set(() => VisBrdReturnRecords, ref _VisBrdReturnRecords, value); } }

        private Visibility _VisSpArea = Visibility.Visible;
        public Visibility VisSpArea { get { return _VisSpArea; } set { Set(() => VisSpArea, ref _VisSpArea, value); } }

        private Visibility _VisSpSite = Visibility.Visible;
        public Visibility VisSpSite { get { return _VisSpSite; } set { Set(() => VisSpSite, ref _VisSpSite, value); } }

        private Visibility _VisSpReturnAndOrgDate = Visibility.Collapsed;
        public Visibility VisSpReturnAndOrgDate { get { return _VisSpReturnAndOrgDate; } set { Set(() => VisSpReturnAndOrgDate, ref _VisSpReturnAndOrgDate, value); } }

        private Visibility _VisSpReturnType = Visibility.Visible;
        public Visibility VisSpReturnType { get { return _VisSpReturnType; } set { Set(() => VisSpReturnType, ref _VisSpReturnType, value); } }

        private Visibility _VisSpCurrRateHKD = Visibility.Visible;
        public Visibility VisSpCurrRateHKD { get { return _VisSpCurrRateHKD; } set { Set(() => VisSpCurrRateHKD, ref _VisSpCurrRateHKD, value); } }

        private Visibility _VisSpPendingAmount = Visibility.Visible;
        public Visibility VisSpPendingAmount { get { return _VisSpPendingAmount; } set { Set(() => VisSpPendingAmount, ref _VisSpPendingAmount, value); } }

        private Visibility _VisSpAmountHKD = Visibility.Collapsed;
        public Visibility VisSpAmountHKD { get { return _VisSpAmountHKD; } set { Set(() => VisSpAmountHKD, ref _VisSpAmountHKD, value); } }

        private Visibility _VisSpOperateRefNo = Visibility.Visible;
        public Visibility VisSpOperateRefNo { get { return _VisSpOperateRefNo; } set { Set(() => VisSpOperateRefNo, ref _VisSpOperateRefNo, value); } }

        private Visibility _IsVisHiddenIOUSource = Visibility.Visible;
        public Visibility IsVisHiddenIOUSource {
            get { return _IsVisHiddenIOUSource; }
            set { Set(() => IsVisHiddenIOUSource, ref _IsVisHiddenIOUSource, value); }
        }
        #endregion

        #region enble of of Control
        //enble of of Control
        /// <summary>
        /// Is__Edit設置的IsReadOnly
        /// /// </summary>
        private bool _IsOperateRefNoEnable = true;
        public bool IsOperateRefNoEnable { get { return _IsOperateRefNoEnable; } set { Set(() => IsOperateRefNoEnable, ref _IsOperateRefNoEnable, value); } }

        private bool _IsReturnEnable = true;
        public bool IsReturnEnable { get { return _IsReturnEnable; } set { Set(() => IsReturnEnable, ref _IsReturnEnable, value); } }

        private bool _IsAreaEnable = true;
        public bool IsAreaEnable { get { return _IsAreaEnable; } set { Set(() => IsAreaEnable, ref _IsAreaEnable, value); } }

        private bool _IsLoanDateEnable = true;
        public bool IsLoanDateEnable { get { return _IsLoanDateEnable; } set { Set(() => IsLoanDateEnable, ref _IsLoanDateEnable, value); } }

        private bool _IsRealDateEnable = true;
        public bool IsRealDateEnable { get { return _IsRealDateEnable; } set { Set(() => IsRealDateEnable, ref _IsRealDateEnable, value); } }

        private bool _IsRefNoEdit = false;
        public bool IsRefNoEdit { get { return _IsRefNoEdit; } set { Set(() => IsRefNoEdit, ref _IsRefNoEdit, value); } }

        private bool _IsRefNoEnable;
        public bool IsRefNoEnable { get { return _IsRefNoEnable; } set { Set(() => IsRefNoEnable, ref _IsRefNoEnable, value); } }

        private bool _IsAmountHKDEnable = false;
        public bool IsAmountHKDEnable { get { return _IsAmountHKDEnable; } set { Set(() => IsAmountHKDEnable, ref _IsAmountHKDEnable, value); } }

        private bool _IsCreditDayEnable = false;
        public bool IsCreditDayEnable { get { return _IsCreditDayEnable; } set { Set(() => IsCreditDayEnable, ref _IsCreditDayEnable, value); } }

        private bool _IsPenaltyRateEnable = false;
        public bool IsPenaltyRateEnable { get { return _IsPenaltyRateEnable; } set { Set(() => IsPenaltyRateEnable, ref _IsPenaltyRateEnable, value); } }

        private bool _IsTranTypeEnable = true;
        public bool IsTranTypeEnable { get { return _IsTranTypeEnable; } set { Set(() => IsTranTypeEnable, ref _IsTranTypeEnable, value); } }

        private bool _IsReturnTypeEnable = true;
        public bool IsReturnTypeEnable { get { return _IsReturnTypeEnable; } set { Set(() => IsReturnTypeEnable, ref _IsReturnTypeEnable, value); } }

        private bool _IsAgentBusy;
        public bool IsAgentBusy { get { return _IsAgentBusy; } set { Set(() => IsAgentBusy, ref _IsAgentBusy, value); } }

        //設置文本框的最大值和最小值
        private double _MaxPenaltyRtnAmount = ConstantString.FloatMax;
        public double MaxPenaltyRtnAmount { get { return _MaxPenaltyRtnAmount; } set { Set(() => MaxPenaltyRtnAmount, ref _MaxPenaltyRtnAmount, value); } }

        private double _MaxAmountHKD = ConstantString.FloatMax;
        public double MaxAmountHKD { get { return _MaxAmountHKD; } set { Set(() => MaxAmountHKD, ref _MaxAmountHKD, value); } }

        private double _MinAmountHKD = ConstantString.FloatMin;
        public double MinAmountHKD { get { return _MinAmountHKD; } set { Set(() => MinAmountHKD, ref _MinAmountHKD, value); } }


        //private double _MaxAmount = ConstantString.FloatMax;
        //public double MaxAmount { get { return _MaxAmount; } set { Set(() => MaxAmount, ref _MaxAmount, value); } }

        //private double _MinAmount = ConstantString.FloatMin;
        //public double MinAmount { get { return _MinAmount; } set { Set(() => MinAmount, ref _MinAmount, value); } }
        #endregion

        //匯率類型：月Rate OR 即日Rate
        private char _RateType;
        public char RateType {
            get { return _RateType; }
            set {
                Set(() => RateType, ref _RateType, value);
                if (RateType == 'M') {//月Rate
                    UcAmountVM1.IsMonthRate = true;
                } else {//即日Rate
                    UcAmountVM1.IsMonthRate = false;
                }
            }
        }

        private bool _isRateType = true;
        public bool IsRateTypeEnable {
            get { return _isRateType; }
            set {
                Set(() => IsRateTypeEnable, ref _isRateType, value);
            }
        }
        #endregion getter and setter

        #region ICommands
        public ICommand ReturnCommand { get; set; }

        public ICommand OperateRefNoCommand { get; set; }

        public ICommand ForeignTourNoCommand { get; set; }

        public ICommand RefNoCommand { get; set; }

        public ICommand CurrCodeCommand { get; set; }

        public ICommand FxRateCommand { get; set; }

        public ICommand AmountForeignCommand { get; set; }

        public ICommand SettleCurrCodeCommand { get; set; }

        public ICommand FxRateHKDCommand { get; set; }

        public ICommand AmountCommand { get; set; }

        public ICommand EditAmtHKDCommand { get; set; }

        public ICommand EditCommand { get; set; }

        public ICommand TranTypeCommand { get; set; }

        public ICommand DeleteCommand { get; set; }

        #endregion ICommands

        #region public functions
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.SPECIALMARKERDTL_F;
            base.Set_ViewModel();
        }

        public override void Preload() {
            GenTransferGuid();
            InitControl();
            LoadIOUData();
            base.Preload();
        }


        public override bool Before_SaveCommand() {
            if (!Validation()) {
                return false;
            }

            return base.Before_SaveCommand();
        }

        public override bool Before_SavePrintCommand() {
            if (!Validation()) {
                return false;
            }
            return Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }


        public override void Run_PrintCommand() {
            PrintData();
            base.Run_PrintCommand();
        }

        public override void Run_SavePrintCommand() {
            SaveAndPrintData();
            base.Run_SavePrintCommand();
        }
        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            if (pActionType == "VIEW") {
                _UcAgentVM.wAgentCodeIn = _CheckedAgentCodeIn;
                _checked = true;
            } else {
                ActionType _type = (ActionType)Utils.ParseEnum<ActionType>(pActionType);
                switch (_type) {
                    case ActionType.UPDATE:
                        CreatePage(typeof(SpecialMarkerReturnView).Module.Name, typeof(SpecialMarkerReturnView).FullName, MenuFunctionCd, pParam, pParam.bActionType);
                        break;
                    default:
                        DeleteReturnData((GetSpecialIOUTranByCage_ReturnResult)pParam.bData);
                        break;
                }
            }
        }

        public override void Run_DelCommand() {
            DeleteData();
            base.Run_DelCommand();
        }

        //public override void Run_ListViewExportCommand(object pListView) {
        //    string _tag = Func.GetListViewTag(pListView);
        //    switch (_tag) {
        //        case "AgentCreditModel":
        //            base.Base_ListViewExport<AgentCreditModel>(pListView);
        //            break;
        //        case "GetSpecialIOUTranByCage_ReturnResult":
        //            base.Base_ListViewExport<GetSpecialIOUTranByCage_ReturnResult>(pListView);
        //            break;
        //    }
        //}

        #endregion public functions

        #region private functions

        private void OnReladData(MessengerAction pMessage) {
            if (pMessage == MessengerAction.RETURN_REFRESH) {
                LoadIOUData();
            }

        }
        void _UcAmountVM2_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wAmount":
                    calcwAmount("numAmount");
                    break;
                case "wFxRate":
                    calcwAmount("numFxRateHKD");
                    break;
                default:
                    break;
            }
        }

        void _UcAmountVM1_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wAmount":
                    calcwAmount("numAmountForeign");
                    break;
                case "wFxRate":
                    calcwAmount("numFxRate");
                    break;
                default:
                    break;
            }
        }
        private void _UcCustomerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "CustomerDataFullLst") {
                if (IOUTranResult != null) {
                    UcCustomerVM.wCustCName = IOUTranResult.wBorrower;
                    if (!__IsPageActionNew) {
                        UcCustomerVM.wIsEnabled = false;
                        // UcCustomerVM.IsPopList = false;
                        UcCustomerVM.IsPopup = false;
                    }
                }
            } else if (e.PropertyName == "wCustCName") {
                if (!__IsPageActionNew) {
                    IOUTranResult.wBorrower = UcCustomerVM.wCustCName;
                }
            } else if (e.PropertyName == "CustomerData") {
                if (__IsPageActionNew) {
                    IOUTranResult.wIDNo = (UcCustomerVM.CustomerData != null) ? UcCustomerVM.CustomerData.wIDNo : "";
                }
            }
        }

        private void LoadSelectedAgentOtherData() {
            if (IOUTranResult != null) {
                if (__IsPageActionNew) {

                    //sendMessage
                    if (LoginInfo.wIsCounter) {
                        Func.SendMoniterMessage(new DualMonDataModel() {
                            wAgentCode = UcAgentVM.wAgentCode,
                            wAgentCName = UcAgentVM.wAgentCName,
                            wType = "IOU",
                            wTranType = (IOUTranResult.wTranType ?? "")
                        });
                    }
                }
            }
            //string _newAgentCodeIn = (UcAgentVM.AgentData != null) ? UcAgentVM.AgentData.wAgentCodeIn : "";
            //string _newLineGrp = (UcAgentVM.AgentData != null) ? UcAgentVM.AgentData.wLineGrp : "";
            string _newAgentCodeIn = _UcAgentVM.wAgentCodeIn;
            string _newLineGrp = (_UcAgentVM.AgentData != null) ? _UcAgentVM.AgentData.wLineGrp : "";
            if (UcAgentVM.wAgentCodeIn != null) {
                IOUTranResult.wLineGrp = _newLineGrp;
                if (_newAgentCodeIn != UcCustomerVM.wAgentCodeIn) {
                    UcCustomerVM.wAgentCodeIn = _newAgentCodeIn;
                }
                //舊版ucCustSearch.setAgentAllCustomerLst(ucAgent.SelectedAgent.wAgentCodeIn);

                LoadAgentSummary();

                if (__IsPageActionNew) LoadIOUCreditSummary();

                if (IOUTranResult.wTranType != "CWO" && IOUTranResult.wTranType != "TSO")
                    if (IOUTranResult.RowID == -1) LoadIOUCreditSummary();
                //loadWinLossTran();

                //-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
                if (UcAgentVM.wIsEnabled) {
                    //舊版 tbBorrower.Text = "";
                    UcCustomerVM.wAgentCodeIn = _newAgentCodeIn;
                    UcCustomerVM.wCustCName = "";
                    UcCustomerVM.wIsEnabled = true;
                }
                //spCustomerPhoto.DataContext = __newCustomerPhoto
            } else {
                //舊版ucCustSearch.tbCustCNameSearch.IsEnabled = false;
                //舊版 ucCustSearch.lbPreviousBorrowers.IsEnabled = false;
                UcCustomerVM.wIsEnabled = false;
                // UcCustomerVM.IsPopList = false;
                UcCustomerVM.IsPopup = false;

            }
        }
        //控件的初始化
        private void InitControl() {
            if (ParamIn.bFunctionCd == ViewModelCode.SPECIALMARKERDTL_Y) {
                FunctionCd = ViewModelCode.SPECIALMARKERDTL_Y;
                wHeaderTitle = Lang.txtSPECIALMARKERLST_YRecord;
                this.TitleName = Lang.txtSPECIALMARKERLST_YRecord;
                VisSpArea = Visibility.Collapsed;
            } else {
                FunctionCd = ViewModelCode.SPECIALMARKERDTL_F;
                wHeaderTitle = Lang.txtSPECIALMARKERLST_FRecord;
                this.TitleName = Lang.txtSPECIALMARKERLST_FRecord;
                VisSpSite = Visibility.Collapsed;
                VisSpOperateRefNo = Visibility.Collapsed;
            }

            base.TitleName = this.TitleName;
            //UcAgentVM = new UcAgentViewModel(this);
            //UcAgentVM.wAgentCodeText = Lang.txtIOUAgent;
            if (ParamIn.bActionType == ActionType.INSERT) {
                Set_CommandEnable(CommandLst.PrintCommand, false);
            }
        }

        private void EnableControl() {
            //SetCompControlVisibility
            IsRefNoEdit = true;
            if (IOUTranResult.wType == "Y") {
                string _tranType = IOUTranResult.wTranType;
                TranTypeOptLst = new ObservableCollection<Option>(RollsMary.Share.Global.OptionLst.IOUTranTypeLst.Options_SPIOU_Y);
                SelectTranTypeItem = TranTypeOptLst.Where(e => e.Key == _tranType).FirstOrDefault();
                //IsSettleCurrCodeEnable = false;
                UcAmountVM2.IsEnabledwCurrCode = false;
                VisSpForeignRefNo = Visibility.Collapsed;
            }
            if (SysInfo.GetLoginInfoCtrlParam("IS_ENABLE_SMS_SPECIALIOU") == "Y")
                __isSendSMS = true;
            if (SysInfo.GetLoginInfoCtrlParam("IS_ENABLE_CURRCODE_SPECIALIOU") == "Y") {
                UcAmountVM2.IsEnabledwCurrCode = false;
                IsAmountHKDEnable = false;
                UcAmountVM2.IsReadOnlywFxRate = true;
            }
            if (__IsPageActionNew) {
                IsReturnEnable = false;
                VisSpReturnType = Visibility.Collapsed;
                VisSpReturnAndOrgDate = Visibility.Collapsed;
                UcAmountVM1.IsEnabledwCurrCode = true;
            } else {
                UcAgentVM.wIsEnabled = false;
                IsRefNoEnable = false;
                IsOperateRefNoEnable = false;
                IsAreaEnable = false;

                //IsSettleCurrCodeEnable = false;
                UcAmountVM1.IsEnabledwCurrCode = false;
                UcAmountVM2.IsEnabledwCurrCode = false;
                if (IOUTranResult.wShift.ToString() != LoginInfo.wInputShift || IOUTranResult.wDate != LoginInfo.wInputDate || IOUTranResult.wIsVoid == 'Y') {
                    IsTranTypeEnable = IsReturnTypeEnable = false;
                    if (IOUTranResult.wTotSetAmt != 0 || IOUTranResult.wIsVoid == 'Y') {
                        //IsFxRateHKDEdit = IsAmountHKDEdit = IsFxRateEdit = IsAmountEdit = IsAmountForeignEdit = true;
                        UcAmountVM1.IsReadOnlywFxRate = UcAmountVM1.IsReadOnlywAmount = UcAmountVM2.IsReadOnlywFxRate = UcAmountVM2.IsReadOnlywAmount = true;
                        UcAmountVM1.IsEnabledwCurrCode = UcAmountVM2.IsEnabledwCurrCode = false;
                        IsRateTypeEnable = false;
                    }
                }
                if (IOUTranResult.wCompNo != LoginInfo.wCompNo) {
                    Set_CommandEnable(CommandLst.SavePrintCommand, false);
                    Set_CommandEnable(CommandLst.PrintCommand, false);
                }

                //Return Records
                if (IOUTranResult.wTranType == "SR" || IOUTranResult.wTranType == "IR" || IOUTranResult.wTranType == "CIR" || IOUTranResult.wTranType == "TSR") {
                    IsTranTypeEnable = false;
                    VisBtnReturn = Visibility.Collapsed;
                    VisBrdReturnRecords = Visibility.Collapsed;
                    VisSpPendingAmount = Visibility.Collapsed;
                    VisSpRtnIOUPenalty = (IOUTranResult.wPenaltyRtnAmount ?? 0) == 0 ? Visibility.Collapsed : Visibility.Visible;
                    RollsMary.Share.Helper.ValueToLabel _convertor = new RollsMary.Share.Helper.ValueToLabel();
                    TxtwAmount = (string)_convertor.Convert(Lang.txtIOUReturnHK, null, null, null);
                    TxtAmountForeign = (string)_convertor.Convert(Lang.txtIOUReturnHK, null, null, null);
                    TxtAmount = (string)_convertor.Convert(Lang.txtIOUReturnHK, null, null, null);
                    string _tranType = IOUTranResult.wTranType;
                    TranTypeOptLst = new ObservableCollection<Option>(RollsMary.Share.Global.OptionLst.IOUTranTypeLst.Options_All);
                    SelectTranTypeItem = TranTypeOptLst.Where(e => e.Key == _tranType).FirstOrDefault();
                    VisSpReturnAndOrgDate = Visibility.Visible;
                    VisSpReturnType = Visibility.Visible;
                    Set_CommandEnable(CommandLst.DelCommand, true);
                    Set_CommandEnable(CommandLst.PrintCommand, false);
                    TxtRealDate = Lang.txtReturnDateTime + " : ";
                    if (IOUTranResult.wIsVoid == 'Y') Set_CommandEnable(CommandLst.DelCommand, false);
                    VisSpForeignRefNo = Visibility.Collapsed;
                } else //Marker Records
                  {
                    VisBtnReturn = Visibility.Visible;
                    Set_CommandEnable(CommandLst.DelCommand, IOUTranResult.wTotSetAmt == 0);
                    VisSpReturnType = Visibility.Collapsed;
                    IsLoanDateEnable = false;
                    IsRealDateEnable = true;
                }
                __prevOperateRefNo = IOUTranResult.wOperateRefNo;



            }
            UcCompanyVM.wCompNo = IOUTranResult.wCompNo;
            if (!__IsPageActionNew)
                UcAgentVM.wAgentCodeIn = IOUTranResult.wAgentCodeIn ?? "";
            if (IOUTranResult.wStatus == 'C') IsReturnEnable = false;
            //if (IOUTranResult.wSettleCurrCode == "HKD") {
            //    EnableHKDCurr(false);
            //} else {
            //    EnableHKDCurr(true);
            //}
            IsAmountHKDEnable = false;


        }

        private async void LoadIOUData() {
            try {
                IsBusy = true;
                //RowID,wType         
                long _RowId = 0;
                string _wRefNo = null;
                string _wType = null;
                if (ParamIn != null) {
                    if (ParamIn.bData is GetSpecialIOUTranByCageResult) {
                        GetSpecialIOUTranByCageResult param = ParamIn.bData as GetSpecialIOUTranByCageResult;
                        _RowId = param.RowID;
                        _wRefNo = ParamIn.bRefNo;
                        _wType = param.wType;
                    }

                    if (ParamIn.bRowID != 0) {
                        _RowId = ParamIn.bRowID;
                    }

                    if (!string.IsNullOrEmpty(ParamIn.bRefNo)) {
                        _wRefNo = ParamIn.bRefNo;
                    }
                }

                __IsPageActionNew = ParamIn.bActionType == ActionType.INSERT;
                //add
                if (__IsPageActionNew) {
                    IOUTranResult = new GetSpecialIOUTran_ByRowIdResult() {
                        wCompNo = LoginInfo.wCompNo,
                        wCageCodeIn = LoginInfo.wCageCodeIn,
                        wDate = LoginInfo.wInputDate ?? DateTime.UtcNow.AddHours(8),
                        wShift = (LoginInfo.wInputShift ?? "").FirstOrDefault(),
                        wCounter = LoginInfo.wCounter,
                        wOrgDate = DateTime.UtcNow.AddHours(8),
                        wCurrCode = LoginInfo.wCurrCode,
                        wCurDateTime = DateTime.UtcNow.AddHours(8),
                        wLoanDateTime = DateTime.UtcNow.AddHours(8).Date,
                        wBetLocation = "",
                        wSettleCurrCode = LoginInfo.wCurrCode,
                        wFxRate = 1,
                        wFxRateHKD = 1,
                        wAmountHKD = 0,
                        wAmount = 0,
                        wAmountForeign = 0,
                        wPenaltyAmount = 0,
                        wTotSetAmt = 0,
                        wTotSetAmtHKD = 0,
                        wTranType = "IO",
                        wIOUType = "IOU",
                        wType = _wType,
                        wStatus = 'O',
                        wConditionType = "NORMAL",
                        wSMSSelected = "N",
                        wIDNo = "",
                        wCustomerRowID = 0,
                        wPenaltyRtnAmount = 0,
                        wBadDebt = "N",
                        wRateType = 'D',
                        wRollSource = "CAPITAL"
                    };

                    //判斷是否要月Rate
                    if (Share.Global.OptionLst.NeedMonthRateCountryLst.Options.Where(c => c.Key == LoginInfo.wLocation).FirstOrDefault() != null) {
                        RateType = 'M';//月Rate
                    } else {
                        RateType = 'D';//即日Rate
                    }
                }
                //Edit
                else {
                    //2016-04-14 帳房要求不能修改金額 OP#1202
                    UcAmountVM1.IsReadOnlywFxRate = UcAmountVM1.IsReadOnlywAmount = true;
                    //GetSpeicialIOUTran_ByRowId中的wOperateStatus和wOperateStatusDesc涉及到eOperateTran（RollsMary_Operate的db）,但是暫時沒用到這兩個字段，先不做處理
                    GetSpecialIOUTran_ByRowIdRt _rt = new GetSpecialIOUTran_ByRowIdRt() { pRowId = _RowId, pRefNo = _wRefNo };
                    GetSpecialIOUTran_ByRowIdRp _u = await __repository.GetSpecialIOUTran_ByRowId(_rt);
                    if (_u.msg == "OK" && _u.wLst != null) {
                        IOUTranResult = _u.wLst;

                        __wAmount = IOUTranResult.wAmount ?? 0;

                        UcCustomerVM.wIsEnabled = false;
                        __tmpAmountF = Convert.ToDecimal(IOUTranResult.wAmountForeign) / 10000;
                        __tmpFixRate = Convert.ToDecimal(IOUTranResult.wFxRate);
                        __tmpAmount = Convert.ToDecimal(IOUTranResult.wAmount) / 10000;
                        __tmpFixRateHKD = Convert.ToDecimal(IOUTranResult.wFxRateHKD);

                        //如果是從單號進來，重新綁定
                        if (!string.IsNullOrEmpty(_wRefNo) && _RowId == 0) {
                            ParamIn.bFunctionCd = IOUTranResult.wType == "F" ? ParamIn.bFunctionCd = ViewModelCode.SPECIALMARKERDTL_F : ViewModelCode.SPECIALMARKERDTL_Y;
                            InitControl();
                            base.Preload();
                        }
                    }
                }
                //必須在UcAmountVM1，UcAmountVM2 set value 前，否則會因爲SelectTranTypeItem清零
                EnableControl();

                //設置文本框的範圍
                TranTypeChange(IOUTranResult.wTranType);

                //AmountForeign
                UcAmountVM1.wCurrCode = IOUTranResult.wCurrCode ?? "";
                UcAmountVM1.wFxRate = IOUTranResult.wFxRate ?? 0;
                UcAmountVM1.wAmount = IOUTranResult.wAmountForeign ?? 0;
                //Amount
                UcAmountVM2.wCurrCode = IOUTranResult.wSettleCurrCode ?? "";
                UcAmountVM2.wFxRate = IOUTranResult.wFxRateHKD ?? 0;
                UcAmountVM2.wAmount = IOUTranResult.wAmount ?? 0;
                SelectTranTypeItem = TranTypeOptLst.Where(e => e.Key == IOUTranResult.wTranType).FirstOrDefault();

                LoadIOUPenalty();
                LoadIOUReturnRecords();//LoadIOUReturnRecords
                LoadIOUCreditSummary();
                LoadAgentSummary();

                if (string.IsNullOrEmpty(IOUTranResult.wRateType.ToString())) {
                    RateType = 'D';//如果為空，默認為即日Rate，正常是不會出現這種情況的
                } else {
                    RateType = IOUTranResult.wRateType;
                }
            } catch (Exception ex) {
                throw;
            } finally {
                IsBusy = false;
            }

        }

        private async void LoadAgentSummary() {
            IsAgentBusy = true;
            try {
                GetAgentSummary_UpLvInfoResult _tempAgentCredit = new GetAgentSummary_UpLvInfoResult();
                GetAgentSummary_UpLvInfoRt _rt = new GetAgentSummary_UpLvInfoRt() {
                    pAgentCodeIn = UcAgentVM.wAgentCodeIn ?? "",
                    pCageCodeIn = LoginInfo.wCageCodeIn,
                    pShow2ndShareIOU = "N"
                };
                GetAgentSummary_UpLvInfoRp _u = await __repository.GetAgentSummary_UpLvInfo(_rt);
                if (_u.wLst != null && _u.msg == "OK") {
                    __tempAgentCreditLst = _u.wLst.ToList();
                    _tempAgentCredit = __tempAgentCreditLst.Where(q => q.wAgentCodeIn == UcAgentVM.wAgentCodeIn && q.wGroupType == "UP").FirstOrDefault();
                    if (_tempAgentCredit != null) {
                        bool _IsIncludeSpecialIOU = false;
                        decimal _totCredit = _tempAgentCredit.wMthInterestAmtGroup + _tempAgentCredit.wCreditCapitalAmtGroup + _tempAgentCredit.wCapitalAmtGroup +
                                          _tempAgentCredit.wCreditAmtGroup + _tempAgentCredit.wMasterCasinoCreditAmtGroup;
                        decimal _totDebit = _tempAgentCredit.wOutStandAmt ?? 0 +
                                            ((_IsIncludeSpecialIOU == true) ? ((_tempAgentCredit.wSIOUOutstandingAmtYellow ?? 0) + (_tempAgentCredit.wSIOUOutstandingAmtForeign ?? 0)) : 0);
                        AgentCreditLst = new List<AgentCreditModel>();
                        AgentCreditLst.Add(new AgentCreditModel() { wDesc = Lang.wMthInterestAmt, wCreditAmt = _tempAgentCredit.wMthInterestAmtGroup, wOsIOUAmt = 0, wCreditRemain = 0 });
                        AgentCreditLst.Add(new AgentCreditModel() { wDesc = Lang.wCapitalAmt, wCreditAmt = _tempAgentCredit.wCapitalAmtGroup, wOsIOUAmt = 0, wCreditRemain = 0 });
                        AgentCreditLst.Add(new AgentCreditModel() { wDesc = Lang.wCreditCapitalAmt, wCreditAmt = (_tempAgentCredit == null) ? 0 : _tempAgentCredit.wCreditCapitalAmtGroup, wOsIOUAmt = 0, wCreditRemain = 0, wURemark = (_tempAgentCredit.wURemark.Contains("CIOU")) ? "CIOU" : null });
                        AgentCreditLst.Add(new AgentCreditModel() { wDesc = Lang.txtCredit + " (" + Lang.global_txtTenk + ")", wCreditAmt = (_tempAgentCredit == null) ? 0 : _tempAgentCredit.wCreditAmtGroup, wOsIOUAmt = 0, wCreditRemain = 0 });
                        AgentCreditLst.Add(new AgentCreditModel() { wDesc = Lang.wMasterCasinoCreditAmt, wCreditAmt = (_tempAgentCredit == null) ? 0 : _tempAgentCredit.wMasterCasinoCreditAmtGroup, wOsIOUAmt = 0, wCreditRemain = 0 });
                        AgentCreditLst.Add(new AgentCreditModel() { wDesc = Lang.txtFreezeAmt10K, wCreditAmt = 0, wOsIOUAmt = _tempAgentCredit.wFreezeAmount, wCreditRemain = 0 });
                        AgentCreditLst.Add(new AgentCreditModel() {
                            wDesc = "",
                            wCreditAmt = (_tempAgentCredit == null) ? 0 : _totCredit,
                            wOsIOUAmt = _totDebit,
                            wCreditRemain = _totCredit - _totDebit + _tempAgentCredit.wFreezeAmount,
                            wURemark = (_tempAgentCredit.wURemark.Contains("PAUSE")) ? "PAUSE" : null
                        });
                    } else {
                        if (AgentCreditLst != null) {
                            AgentCreditLst.Clear();
                        }
                    }
                }
            } finally {
                IsAgentBusy = false;
            }
        }

        private async void CheckAgentCreditExpireDay() {
            GetCheckAgentCreditExpiryDateRt _rt = new GetCheckAgentCreditExpiryDateRt() { pAgentCodeIn = _UcAgentVM.AgentData.wAgentCodeIn };
            GetCheckAgentCreditExpiryDateRp _rp = await __repository.GetCheckAgentCreditExpiryDateAsync(_rt);
            if (_rp.msg == "OK" && _rp.wResult != null) {
                if (_rp.wResult.wIsCreditExpire == "Y") {
                    if (_CheckedAgentCodeIn != _UcAgentVM.AgentData.wAgentCodeIn || _checked == false) {
                        _CheckedAgentCodeIn = _UcAgentVM.AgentData.wAgentCodeIn;
                        _UcAgentVM.wAgentCodeIn = "";
                        _checked = false;
                        ShowMessage(DialogType.Caution, Lang.msgCreditExpire);
                        AuthorizedModel _Authorized = __Authorized;
                        _Authorized = null;
                        Check_ActionCodeProcess("VIEW", null, "AGENTCREDITEXPIRE", _Authorized);
                    }
                }
            }
        }

        private async void LoadIOUReturnRecords() {
            if (!string.IsNullOrEmpty(IOUTranResult.wRefNo)) {
                GetSpecialIOUTranByCage_ReturnRt _rt = new GetSpecialIOUTranByCage_ReturnRt() {
                    pCageCodeIn = "",
                    pTranType = IOUTranResult.wTranType,
                    pRefNo = IOUTranResult.wRefNo,
                    pLineGrp = LoginInfo.wLineGrp
                };

                GetSpecialIOUTranByCage_ReturnRp _u = await __repository.GetSpecialIOUTranByCage_Return(_rt);
                if (_u.wRecordCount > 0) {
                    MarkerReturnLst = _u.wLst.ToList();
                } else {
                    if (MarkerReturnLst != null)
                        MarkerReturnLst.Clear();
                }
            }
        }

        private async void LoadIOUPenalty() {
            string _rollAgentCodeIn = "";
            long? _iouRid = null;
            long? _penaltyRid = null;
            string _outstandOnly = "Y";
            VisSpIOUPenalty = Visibility.Collapsed;
            if (!__IsPageActionNew && IOUTranResult != null) {
                if (IOUTranResult.RowID != 0) {
                    if (IOUTranResult.wTranType == "SO" || IOUTranResult.wTranType == "IO" || IOUTranResult.wTranType == "CIO") {
                        _rollAgentCodeIn = (IOUTranResult.wAgentCodeInRoll == null || IOUTranResult.wAgentCodeInRoll == "") ? IOUTranResult.wAgentCodeIn : IOUTranResult.wAgentCodeInRoll;
                        _iouRid = IOUTranResult.RowID;
                    } else {
                        _penaltyRid = IOUTranResult.wPenaltyRtnRid ?? -1;
                        _outstandOnly = "N";
                    }
                    if (_penaltyRid != -1) {
                        //Load
                        GetIOUPenalty_Grp_FirstRow_MarkerRt _rt = new GetIOUPenalty_Grp_FirstRow_MarkerRt() {
                            pAgentCodeIn = _rollAgentCodeIn,
                            pIOURid = _iouRid,
                            pPenaltyRID = _penaltyRid,
                            pOutStandOnly = _outstandOnly,
                            pMtype = IOUTranResult.wType,
                            pLocation = string.Empty
                        };
                        GetIOUPenalty_Grp_FirstRow_MarkerRp _rp = await __repository.GetIOUPenalty_Grp_FirstRow(_rt);
                        if (_rp.msg == "OK") {
                            if (LoginInfo.wLineGrp != "") {
                                return;
                            }
                            if (_rp.wLst != null) {
                                GetIOUPenalty_Grp_FirstRow_MarkerResult _agentIOUPenalty = _rp.wLst;
                                if (IOUTranResult.wTranType == "SO" || IOUTranResult.wTranType == "IO" || IOUTranResult.wTranType == "CIO") {
                                    IOUPenaltyResult = _agentIOUPenalty;
                                    if (SysInfo.GetLoginInfoCtrlParam("IS_ENABLE_CAGERTN_IOUPENALTY") == "Y") {
                                        IOUTranResult.wPenaltyAmount = _agentIOUPenalty.wOutstandAmt;
                                        IOUTranResult.wPenaltyAmountHKD = _agentIOUPenalty.wOutstandAmt * IOUTranResult.wFxRateHKD;
                                    }
                                    VisSpIOUPenalty = Visibility.Visible;
                                    if (_agentIOUPenalty.wOutstandAmt > 0 && (SysInfo.GetLoginInfoCtrlParam("IS_ENABLE_CAGERTN_IOUPENALTY") == "Y")) {
                                        IsReturnEnable = true;
                                    }
                                } else {
                                    MaxPenaltyRtnAmount = (double)(((_agentIOUPenalty.wOutstandAmt ?? 0) + (IOUTranResult.wPenaltyRtnAmount ?? 0)) / Utils.AmtBase());
                                }

                            } else {
                                IOUPenaltyResult = new GetIOUPenalty_Grp_FirstRow_MarkerResult() {
                                    wOutstandAmt = 0

                                };
                                MaxPenaltyRtnAmount = (double)((IOUTranResult.wPenaltyRtnAmount ?? 0) / Utils.AmtBase());
                            }

                        }//end _rp.msg=="ok"
                        else {
                            ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                        }
                    }
                }
            }
        }

        private async void LoadIOUCreditSummary() {
            string _newAgentCodeIn = (!string.IsNullOrEmpty(UcAgentVM.wAgentCodeIn)) ? UcAgentVM.wAgentCodeIn : "";
            if (!string.IsNullOrEmpty(_newAgentCodeIn) && __IsPageActionNew) {
                GetIOUCreditSummaryRt _rt = new GetIOUCreditSummaryRt() {
                    pAgentCodeIn = UcAgentVM.wAgentCodeIn ?? "",
                    pCageCodeIn = LoginInfo.wCageCodeIn,
                    pLocation = LoginInfo.wLocation,
                    pLocationGrp = LoginInfo.wCompLocationGrp
                };
                GetIOUCreditSummaryRp _u = await __repository.GetIOUCreditSummary(_rt);
                if (_u.wLst != null && _u.msg == "OK") {
                    __CreditSummaryResult = _u.wLst.ToList().FirstOrDefault();
                    IOUTranResult.wCreditDay = __CreditSummaryResult.wCreditDay;
                    IOUTranResult.wPenaltyRate = Convert.ToDecimal(__CreditSummaryResult.wPercent);
                } else {
                    if (__CreditSummaryResult != null) {
                        __CreditSummaryResult = null;
                    }
                    IOUTranResult.wCreditDay = 15;
                }
            }
        }

        private void ReturnClick() {
            if (IOUTranResult != null) {
                // Check_ActionCodeProcess("UPDATE", new ModelBase() { bData = IOUTranResult });
                CreatePopup(typeof(SpecialMarkerReturnView), "", new ModelBase() {
                    bRowID = IOUTranResult.RowID,
                    bData = IOUTranResult,
                    bFunctionCd = (FunctionCd == ViewModelCode.SPECIALMARKERDTL_F ? ViewModelCode.SPECIALMARKERRETURN_F : ViewModelCode.SPECIALMARKERRETURN_Y),
                    bActionType = ActionType.EDIT
                },
                     true, ActionType.EDIT);
            }
        }

        private bool Validation() {
            if ((UcAgentVM.wAgentCodeIn == null || IOUTranResult.wSite == null) && IOUTranResult.wForeignTourNo == "" || IOUTranResult.wForeignTourNo == "" || IOUTranResult.wForeignTourNo == null) {
                IOUTranResult.wForeignTourNo = string.Empty;
            } else if (UcAgentVM.wAgentCodeIn != "" && IOUTranResult.wSite != "" && IOUTranResult.wForeignTourNo != "") {
                chkInvalidForeignTourNo(IOUTranResult.wForeignTourNo);
            }

            //if (UcAgentVM.wAgentCodeIn == null || string.IsNullOrEmpty(UcCustomerVM.wCustCName) ||
            //       (UcAmountVM1.wAmount == 0 && UcAmountVM2.wAmount == 0) ||
            //       (UcAmountVM2.wFxRate == 0 && IOUTranResult.wAmountHKD == 0) || UcAmountVM2.wCurrCode == null ||
            //       IOUTranResult.wTranType == null || UcAmountVM1.wCurrCode == null ||
            //       (IOUTranResult.wType == "F" && IOUTranResult.wSite == null) || UcAmountVM1.wFxRate == 0.0M ||
            //       (UcAmountVM2.wAmount != 0 && UcAmountVM1.wAmount == 0) ||
            //       (IOUTranResult.wLoanDateTime.ToString() == "")) {
            //    ShowMessage(DialogType.Information, Lang.txtMsgInfoInputMissing);
            //    return false;
            //} else if (IOUTranResult.wCreditDay == 0 || IOUTranResult.wPenaltyRate == 0) {
            //    ShowMessage(DialogType.Information, Lang.txtMsgInfoInputMissing + " (" + Lang.wCreditDay + ", " + Lang.wPenaltyRate + ")");
            //    return false;
            //}
            return DoValidation(new Dictionary<string, bool>() {
                { string.Format(Lang.global_msgInfoFieldInputMissing, UcAgentVM.wAgentCodeText), UcAgentVM.wAgentCodeIn == null},
                { string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wBorrower), string.IsNullOrEmpty(UcCustomerVM.wCustCName) },
                { string.Format(Lang.global_msgInfoFieldInputMissing, UcAmountVM1.wTxtAmount), UcAmountVM1.wAmount == 0},
                //{ string.Format(Lang.global_msgInfoFieldInputMissing, UcAmountVM1.wTxtAmount), UcAmountVM1.wAmount == 0 && UcAmountVM2.wAmount == 0},
                //{ string.Format(Lang.global_msgInfoFieldInputMissing, UcAmountVM2.wTxtCurrCode), UcAmountVM2.wCurrCode == null},
                { string.Format(Lang.global_msgInfoFieldInputMissing,Lang.wTranType), IOUTranResult.wTranType == null},
                { string.Format(Lang.global_msgInfoFieldInputMissing,UcAmountVM1.wTxtCurrCode), UcAmountVM1.wCurrCode == null},
                { string.Format(Lang.global_msgInfoFieldInputMissing,Lang.txtArea), IOUTranResult.wType == "F" && IOUTranResult.wSite == null},
                { string.Format(Lang.global_msgInfoFieldInputMissing,UcAmountVM1.wTxtFxRate), UcAmountVM1.wFxRate == 0.0M},
                { string.Format(Lang.global_msgInfoFieldInputMissing,Lang.wAmount), UcAmountVM1.wAmount == 0},
                //{ string.Format(Lang.global_msgInfoFieldInputMissing,Lang.wAmount), UcAmountVM2.wAmount != 0 && UcAmountVM1.wAmount == 0},
                { string.Format(Lang.global_msgInfoFieldInputMissing,Lang.txtIOUDate), IOUTranResult.wLoanDateTime.ToString() == ""},
                {string.Format(Lang.global_msgErrFieldCannotBeZero,Lang.wCreditDay),IOUTranResult.wCreditDay==0  },
                {string.Format(Lang.global_msgErrFieldCannotBeZero,Lang.wPenaltyRate),IOUTranResult.wPenaltyRate==0  },
                //{Lang.txtMsgInfoInputMissing + " (" + Lang.wCreditDay + ", " + Lang.wPenaltyRate + ")", IOUTranResult.wCreditDay == 0 || IOUTranResult.wPenaltyRate == 0 }
            });

        }

        #region TextBox_LostFocus
        private async void OperateRefNo_LostFocus(object tbOperateRefNo) {
            System.Windows.Controls.TextBox tbOper = tbOperateRefNo as System.Windows.Controls.TextBox;
            string _OperateRefNo = tbOper.Text.ToUpper();
            string _bindRefNo = "";
            string _msg = "";
            if (_OperateRefNo != "" && __prevOperateRefNo != _OperateRefNo) {
                CheckBindingOperateRefNoResultCollectionRp _u = await __repository.CheckBindingOperateRefNo(_OperateRefNo, "Y");
                if (_u.msg == "OK") {
                    List<CheckBindingOperateRefNoResult> _OperateRefNoResult = _u.wLst.ToList();

                    if (_OperateRefNoResult.Where(q => q.wAlreadyBind == "Y").Count() > 0) {
                        foreach (CheckBindingOperateRefNoResult _rec in _OperateRefNoResult.Where(q => q.wAlreadyBind == "Y").ToList()) {
                            _bindRefNo += _rec.wRefNo + ", ";
                        }
                        _msg = string.Format("{0}:{1}", Lang.txtOperateNoAlreadyBind, _bindRefNo);
                        ShowMessage(DialogType.Caution, _msg);
                    } else {
                        if (_OperateRefNoResult.Where(q => q.wAlreadyBind == "").Count() > 0) {
                            CheckBindingOperateRefNoResult _rec = _OperateRefNoResult.Where(q => q.wAlreadyBind == "").OrderByDescending(q => q.wOpSeqNo).Take(1).FirstOrDefault();
                            UcAgentVM.wAgentCodeIn = _rec.wOpIntroducerCodeIn;
                            IOUTranResult.wBetLocation = _rec.wOPGameSiteName;
                            if (__IsPageActionNew) {
                                UcAmountVM1.wAmount = Convert.ToDecimal(_rec.wOpCapitalHKD);
                                UcAmountVM2.wAmount = Convert.ToDecimal(_rec.wOpCapitalHKD);
                            }
                            __prevOperateRefNo = _OperateRefNo;
                        } else {
                            _msg = string.Format("{0}:{1}", Lang.txtMsgCannotFind, Lang.txtOperateRefNo);
                            ShowMessage(DialogType.Caution, _msg);
                        }
                    }
                } else {
                    _msg = Lang.global_msgError + "\n" + _u.msg;
                    ShowMessage(DialogType.Error, _msg);

                }

            }
        }

        private void ForeignTourNo_LostFocus(string value) {
            if (UcAgentVM.wAgentCodeIn == null || IOUTranResult.wSite == null) {
                IOUTranResult.wForeignTourNo = string.Empty;
            } else if (UcAgentVM.wAgentCodeIn != "" && IOUTranResult.wSite != "") {
                chkInvalidForeignTourNo(value);
            } else {
                IOUTranResult.wForeignTourNo = string.Empty;

            }
        }

        private async void chkInvalidForeignTourNo(string value) {
            if (IOUTranResult.wType != "F" || value == "")
                return;
            CheckForeignTourNoRt _rt = new CheckForeignTourNoRt() { pAgentCodeIn = UcAgentVM.wAgentCodeIn, pForeignTourNo = value, pLocation = IOUTranResult.wSite };
            CheckForeignTourNoRp _u = await __repository.CheckForeignTourNo(_rt);
            if (!_u.wResult) {
                IOUTranResult.wForeignTourNo = string.Empty;
            }
        }

        private async void RefNo_LostFocus(string value) {
            if (!String.IsNullOrEmpty(value)) {
                System.Text.RegularExpressions.Regex r = new System.Text.RegularExpressions.Regex("^[a-zA-Z0-9]*$");
                if (r.IsMatch(value)) {
                    string refNo = IOUTranResult.wRefNo.ToUpper();
                    GetSpecialIOUTran_SameRefNoRt _rt = new GetSpecialIOUTran_SameRefNoRt() { pRefNo = refNo, pRowId = IOUTranResult.RowID };
                    GetSpecialIOUTran_SameRefNoRp _u = await __repository.GetSpecialIOUTran_SameRefNo(_rt);
                    if (_u.wRecordCount > 0) {
                        __SameRefNoResult = _u.wLst.ToList();
                        ShowMessage(DialogType.Caution, Lang.txtMsgInfoSameRefNo);
                        IOUTranResult.wRefNo = "";
                    } else {
                        __SameRefNoResult = new List<GetSpecialIOUTran_SameRefNoResult>();
                    }
                    Set_CommandEnable(CommandLst.SavePrintCommand, __SameRefNoResult.Count == 0);
                    Set_CommandEnable(CommandLst.SaveCommand, __SameRefNoResult.Count == 0);
                } else {
                    ShowMessage(DialogType.Caution, Lang.txtMsgInfoRefNoOnlyAlphaNumeric);
                    IOUTranResult.wRefNo = "";
                }
            }
        }

        private void calcwAmount(string sender) {
            //if (IOUTranResult == null) return;
            //if (UcAmountVM2.wCurrCode != null && UcAmountVM1.wCurrCode != null) {
            //    if (UcAmountVM2.wCurrCode == UcAmountVM1.wCurrCode) {
            //        if (sender != "numFxRate")
            //            if (sender != "numAmount")
            //                UcAmountVM1.wFxRate = 1;
            //    }
            //    //if currency code  = HKD,
            //    if (UcAmountVM2.wCurrCode == "HKD") {
            //        IOUTranResult.wFxRateHKD = UcAmountVM1.wFxRate;
            //        if (sender != "numAmount") //do not set numAmount if numAmount changed, numAmountHKD <= numAmount
            //            UcAmountVM2.wAmount = UcAmountVM1.wAmount * UcAmountVM1.wFxRate;
            //        IOUTranResult.wAmountHKD = UcAmountVM2.wAmount;
            //        EnableHKDCurr(false);
            //    } else { //not HKD settlecurrcode
            //        EnableHKDCurr(true);

            //        if (sender != "numAmount")
            //            //貨幣兌換
            //            UcAmountVM2.wAmount = (UcAmountVM1.wAmount * UcAmountVM1.wFxRate);
            //        IOUTranResult.wAmountHKD = (UcAmountVM2.wAmount * UcAmountVM2.wFxRate);
            //    }

            //    __tmpAmountF = UcAmountVM1.wAmount;
            //    __tmpFixRate = UcAmountVM1.wFxRate;
            //    __tmpAmount = UcAmountVM2.wAmount;
            //    __tmpFixRateHKD = UcAmountVM2.wFxRate;
            //}
        }
        #endregion

        #region ComboBox_Change
        private void TranTypeChange(string value) {
            if (IOUTranResult.wTranType == null) {
                MaxAmountHKD = ConstantString.FloatMax;
                MinAmountHKD = 0;
                UcAmountVM1.MaxAmount = ConstantString.FloatMax;
                UcAmountVM1.MinAmount = 0;
                UcAmountVM2.MaxAmount = ConstantString.FloatMax;
                UcAmountVM2.MinAmount = 0;
            } else {
                UcAmountVM1.wAmount = 0;
                UcAmountVM1.wAmountHKD = 0;
                UcAmountVM2.wAmount = 0;
                UcAmountVM2.wAmountHKD = 0;
                if (IOUTranResult.wTranType == "TSO" || IOUTranResult.wTranType == "TSR" || IOUTranResult.wTranType == "CWO" || IOUTranResult.wTranType == "CWR") {
                    MaxAmountHKD = 0;
                    MinAmountHKD = ConstantString.FloatMin;
                    IOUTranResult.wCreditDay = 0;
                    IOUTranResult.wPenaltyRate = 0;

                    UcAmountVM1.MaxAmount = 0;
                    UcAmountVM1.MinAmount = ConstantString.FloatMin;
                    UcAmountVM2.MaxAmount = 0;
                    UcAmountVM2.MinAmount = ConstantString.FloatMin;
                } else {
                    if (__pTranType == "TSO" || __pTranType == "TSR" || __pTranType == "CWO" || __pTranType == "CWR") {
                        LoadIOUCreditSummary();
                    }
                    MaxAmountHKD = ConstantString.FloatMax;
                    MinAmountHKD = 0;
                    UcAmountVM1.MaxAmount = ConstantString.FloatMax;
                    UcAmountVM1.MinAmount = 0;
                    UcAmountVM2.MaxAmount = ConstantString.FloatMax;
                    UcAmountVM2.MinAmount = 0;
                }
                __pTranType = IOUTranResult.wTranType;
            }

        }
        #endregion

        #region Img_button_Click

        //文本框可編輯控制
        private void EditAmtHKDClick() {
            IsAmountHKDEnable = !IsAmountHKDEnable;
        }

        //文本框可編輯控制
        private void EditClick() {
            IsCreditDayEnable = IsPenaltyRateEnable = !IsPenaltyRateEnable;
        }

        #endregion

        private void EnableHKDCurr(bool pShow = false) {
            if (!pShow) {
                VisSpAmountHKD = System.Windows.Visibility.Collapsed;
            } else {
                VisSpAmountHKD = System.Windows.Visibility.Visible;
            }
        }

        private void OnDeleteReturnData(GetSpecialIOUTranByCage_ReturnResult pData) {
            if (pData != null) {
                CreatePopup_TransferAllTran(((GetSpecialIOUTranByCage_ReturnResult)pData).wGuid);

                //if (pData.wCompNo != LoginInfo.wCompNo || (pData.wCurrCode != LoginInfo.wCurrCode && LoginInfo.wIsMultCurrCode != "Y")) {
                //    ShowMessage(DialogType.Information, Lang.global_msgInfoCannotEditOtherCompanyData);
                //} else if ((pData.wIsVoid ?? ' ') == 'Y') {
                //    ShowMessage(DialogType.Information, Lang.global_MsgInfoViodedCannotVoid);
                //} else {
                //    if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_MsgAskConfirmDeleteVoucher, MessageBoxButton.OKCancel) == MessageBoxResult.OK) {
                //        Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pData, bActionType = ActionType.DELETE });
                //    }
                //}
            }
        }

        private void OnTranType_SelectionChangedCommmand() {
            //if (IOUTranResult.wTranType == "SO" || IOUTranResult.wTranType == "SR") {
            //    IsVisHiddenIOUSource = Visibility.Visible;
            //    IOUSourceOptList = new ObservableCollection<Option>(RollsMary.Share.Global.OptionLst.IOUSource.Options_SO);
            //    if (__IsPageActionNew) IOUTranResult.wRollSource = "CAPITAL";
            //} else if (IOUTranResult.wTranType == "IO" || IOUTranResult.wTranType == "IR") {
            //    IOUSourceOptList = new ObservableCollection<Option>(RollsMary.Share.Global.OptionLst.IOUSource.Options_IO);
            //    IsVisHiddenIOUSource = Visibility.Collapsed;
            //    if (__IsPageActionNew) IOUTranResult.wRollSource = "IOU";
            //} else if (IOUTranResult.wTranType == "CIO" || IOUTranResult.wTranType == "CIR") {
            //    IOUSourceOptList = new ObservableCollection<Option>(RollsMary.Share.Global.OptionLst.IOUSource.Options_CIO);
            //    IsVisHiddenIOUSource = Visibility.Collapsed;
            //    if (__IsPageActionNew) IOUTranResult.wRollSource = "CIOU";
            //} else {
            //    IsVisHiddenIOUSource = Visibility.Collapsed;
            //    IOUSourceOptList = new ObservableCollection<Option>(RollsMary.Share.Global.OptionLst.IOUSource.Options_Other);
            //    if (__IsPageActionNew) IOUTranResult.wRollSource = "";
            //}

        }

        private void OnIOUSource_SelectionChangedCommmand() {
            if (IOUTranResult.wRollSource == "MTHINT" && __IsPageActionNew) {
                IOUTranResult.wCreditDay = 20;
            }
        }

        //刪除還款記錄
        private void DeleteReturnData(GetSpecialIOUTranByCage_ReturnResult pReturnData) {
            if (pReturnData != null) {
                TransferCentreModel pTCM = new Base.Model.TransferCentreModel();
                pTCM.pGUID = TransferGuid;

                TransferModel pTM = new TransferModel();
                pTM.wCustomerRid = UcCustomerVM.wCustomerRID;
                pTM.wDepositor = UcCustomerVM.wCustCName;
                pTM.wFuncCd = FunctionCd;
                pTM.TransferDtl = new System.Collections.Generic.List<TransferModelDtl>();
                int _tmpDtlCount = 1;

                //VOID
                #region "Void"

                //Gen FROM Record
                pTM.TransferDtl.Add(new TransferModelDtl() {
                    TranID = 1,
                    DtlID = _tmpDtlCount,
                    wTranSeq = _tmpDtlCount,
                    wTransferTranType = TransferTranType.VOID,
                    wTransferType = TransferType.SPIOU,
                    RowID = pReturnData.RowID,
                    wAgentCodeIn = pReturnData.wAgentCodeIn,
                    wType = IOUTranResult.wType,
                    wCompNo = pReturnData.wCompNo,
                    wAmount = pReturnData.wAmount ?? 0,
                    wCurrCode = pReturnData.wCurrCode,
                    wFxRate = pReturnData.wFxRate ?? 0,
                    wRefNo = pReturnData.wRefNo,
                    wRemark = IOUTranResult.wRemark + "[" + Lang.txtCancel + pReturnData.wCurDateTime.Value.ToString(ConstantString.STR_DATETIME) + Lang.txtReturnIOU + "]",
                    IOUDtl = new IOUTranDtl() {
                        DtlID = _tmpDtlCount,
                        wReturnType = pReturnData.wReturnType,
                        wTranType = pReturnData.wTranType
                    },
                    wIsOffline = LoginInfo.wIsOffline ? 'Y' : 'N'
                });
                _tmpDtlCount++;
                /*
                                //Gen To Record
                                pTM.TransferDtl.Add(new TransferModelDtl() {
                                    TranID = 1,
                                    DtlID = _tmpDtlCount,
                                    wTranSeq = _tmpDtlCount,
                                    wTransferTranType = TransferTranType.TO,
                                    wTransferType = TransferType.CASH,
                                    RowID = 0,
                                    wAgentCodeIn = pReturnData.wAgentCodeIn,
                                    wType = "",
                                    wCompNo = pReturnData.wCompNo,
                                    wAmount = pReturnData.wAmount ?? 0,
                                    wCurrCode = pReturnData.wCurrCode,
                                    wFxRate = pReturnData.wFxRate ?? 0,
                                    wRefNo = "",
                                    wRemark = pReturnData.wRemark,
                    
                                });
                                */
                #endregion

                pTCM.pTM = pTM;
                bool _RtnResult = Set_Transfer(ref pTCM, true);
                if (_RtnResult) {
                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                    Messenger.Default.Send<MessengerAction>(MessengerAction.RETURN_REFRESH);
                }
            }
        }
        //刪除記錄
        private void DeleteData() {
            Set_CommandEnable(CommandLst.DelCommand, false);
            //if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel) == MessageBoxResult.OK) {
            DeleteCurrentData();
            //}
        }

        private void DeleteCurrentData() {
            if (IOUTranResult != null) {
                TransferCentreModel pTCM = new Base.Model.TransferCentreModel();
                pTCM.pGUID = TransferGuid;

                TransferModel pTM = new TransferModel();
                pTM.wCustomerRid = UcCustomerVM.wCustomerRID;
                pTM.wDepositor = UcCustomerVM.wCustCName;
                pTM.wFuncCd = FunctionCd;
                pTM.TransferDtl = new System.Collections.Generic.List<TransferModelDtl>();
                int _tmpDtlCount = 1;

                //VOID
                #region "Void"

                //Gen FROM Record
                pTM.TransferDtl.Add(new TransferModelDtl() {
                    TranID = 1,
                    DtlID = _tmpDtlCount,
                    wTranSeq = _tmpDtlCount,
                    wTransferTranType = TransferTranType.VOID,
                    wTransferType = TransferType.SPIOU,
                    RowID = IOUTranResult.RowID,
                    wAgentCodeIn = IOUTranResult.wAgentCodeIn,
                    wType = IOUTranResult.wType,
                    wCompNo = IOUTranResult.wCompNo,
                    wAmount = IOUTranResult.wAmount ?? 0,
                    wCurrCode = IOUTranResult.wCurrCode,
                    wFxRate = IOUTranResult.wFxRate ?? 0,
                    wRefNo = IOUTranResult.wRefNo,
                    wRemark = IOUTranResult.wRemark + "[" + Lang.txtCancel + IOUTranResult.wCurDateTime.Value.ToString(ConstantString.STR_DATETIME) + Lang.txtGrpMarker + "]",
                    IOUDtl = new IOUTranDtl() {
                        DtlID = _tmpDtlCount,
                        wReturnType = IOUTranResult.wReturnType,
                        wTranType = IOUTranResult.wTranType
                    },
                    wIsOffline = LoginInfo.wIsOffline ? 'Y' : 'N'
                });
                _tmpDtlCount++;
                #endregion

                pTCM.pTM = pTM;
                bool _RtnResult = Set_Transfer(ref pTCM, true);
                if (_RtnResult) {
                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                    Run_CloseCommand();
                } else {
                    Set_CommandEnable(CommandLst.DelCommand, true);
                }
            }

        }

        private void PrintData() {
            if (IOUTranResult == null) {
                ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                return;
            }
            BaseSinglePrint(IOUTranResult.RowID, TransferType.SPIOU.ToString());
            //if (LoginInfo.wCompGroupID != "SUNCITY") {
            //    return;
            //}
            //_printData = IOUTranResult;
            //if (_printData == null) {
            //    return;
            //}

            //var printObj = new RollsMary.Base.Model.Messages.PrintMessageBase() {
            //    RowID = -1,
            //    wCompGroupID = LoginInfo.wCompGroupID,
            //    wCompNo = LoginInfo.wCompNo,
            //    wLineGrp = LoginInfo.wLineGrp,
            //    wTableName = "SpecialMarker",
            //    wSource = _printData,
            //    wPrinterName = LoginInfo.wPrinterIOU
            //};
            //CreatePopup("RollsMary.Base.dll", "RollsMary.Base.View.Popup.PrintLayoutView", "PrintLayout",
            //            new ModelBase() { bData = printObj });
        }

        //保存并列印
        private void SaveAndPrintData() {
            SaveData(true);

        }

        //保存Dtl頁面的記錄
        private void SaveData(bool isPrint = false) {

            //reset IOUTranResult
            IOUTranResult.wAgentCodeIn = UcAgentVM.wAgentCodeIn ?? "";
            IOUTranResult.wCompNo = UcCompanyVM.wCompNo;
            IOUTranResult.wCurrCode = UcAmountVM1.wCurrCode;
            IOUTranResult.wFxRate = UcAmountVM1.wFxRate;
            IOUTranResult.wAmountForeign = UcAmountVM1.wAmount;
            //IOUTranResult.wSettleCurrCode = UcAmountVM2.wCurrCode;
            IOUTranResult.wSettleCurrCode = UcAmountVM1.wCurrCode;
            //IOUTranResult.wFxRateHKD = UcAmountVM2.wFxRate;
            IOUTranResult.wFxRateHKD = UcAmountVM1.wFxRate;
            //IOUTranResult.wAmount = UcAmountVM2.wAmount;--cancel 2015年6月27日16:41:13
            //IOUTranResult.wAmount = UcAmountVM2.wAmount;
            IOUTranResult.wAmount = UcAmountVM1.wAmount;
            IOUTranResult.wUpdBy = base.UpdateUserRid ?? 0;
            IOUTranResult.wAuthBy = base.UpdateAuthRid ?? 0;
            IOUTranResult.wUpdDt = DateTime.Now;
            IOUTranResult.wBorrower = UcCustomerVM.wCustCName;
            //IOUTranResult.wPendingAmount = IOUTranResult.wAmount - IOUTranResult.wTotSetAmt ?? 0; --cancel 2015年6月27日16:41:31
            //IOUTranResult.wPendingAmount = UcAmountVM2.wAmount - IOUTranResult.wTotSetAmt;
            IOUTranResult.wPendingAmount = UcAmountVM1.wAmount - IOUTranResult.wTotSetAmt;
            if (IOUTranResult.wSettleCurrCode == "HKD") {
                IOUTranResult.wFxRateHKD = 1;
            }
            if (VisSpAmountHKD == Visibility.Collapsed) {
                //IOUTranResult.wAmountHKD = UcAmountVM2.wAmountHKD;
                IOUTranResult.wAmountHKD = UcAmountVM1.wAmountHKD;
            }
            if (IOUTranResult.wType == "Y") {
                IOUTranResult.wSite = "";
            }
            Set_CommandEnable(CommandLst.SaveCommand, false);
            Set_CommandEnable(CommandLst.SavePrintCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);

            TransferCentreModel pTCM = new Base.Model.TransferCentreModel();
            pTCM.pGUID = TransferGuid;

            TransferModel pTM = new TransferModel();
            pTM.wCustomerRid = UcCustomerVM.wCustomerRID;
            pTM.wDepositor = UcCustomerVM.wCustCName;
            pTM.wIDNo = (UcCustomerVM.CustomerData != null) ? UcCustomerVM.CustomerData.wIDNo : "";
            pTM.wFuncCd = FunctionCd;
            pTM.TransferDtl = new System.Collections.Generic.List<TransferModelDtl>();
            int _tmpDtlCount = 1;

            //Create
            #region "Create"
            if (__IsPageActionNew) {
                //Gen FROM Record
                pTM.TransferDtl.Add(new TransferModelDtl() {
                    TranID = 1,
                    DtlID = _tmpDtlCount,
                    wTranSeq = _tmpDtlCount,
                    wTransferTranType = TransferTranType.FROM,
                    wTransferType = TransferType.SPIOU,
                    RowID = IOUTranResult.RowID,
                    wAgentCodeIn = IOUTranResult.wAgentCodeIn,
                    wType = IOUTranResult.wType,
                    wCompNo = IOUTranResult.wCompNo,
                    wAmount = IOUTranResult.wAmount ?? 0,
                    wCurrCode = IOUTranResult.wCurrCode,
                    wFxRate = IOUTranResult.wFxRate ?? 0,
                    wRefNo = IOUTranResult.wRefNo,
                    wRemark = IOUTranResult.wRemark,
                    wFxRateToHKD = IOUTranResult.wFxRateHKD ?? 1,

                    IOUDtl = new IOUTranDtl() {
                        DtlID = _tmpDtlCount,
                        //wReturnType = IOUTranResult.wReturnType,
                        wTranType = IOUTranResult.wTranType,
                        wCreditDay = IOUTranResult.wCreditDay,
                        wPenaltyRate = IOUTranResult.wPenaltyRate,
                        wBadDebt = IOUTranResult.wBadDebt,
                        wOperateRefNo = IOUTranResult.wOperateRefNo,
                        wForeignTourNo = IOUTranResult.wForeignTourNo,
                        wSettleCurrCode = IOUTranResult.wSettleCurrCode,
                        wCheckOutDateTime = IOUTranResult.wCheckOutDateTime,
                        wFxRateHKD = IOUTranResult.wFxRateHKD ?? 1,
                        wAmountForeign = IOUTranResult.wAmountForeign ?? 0,
                        wForeignRefNo = IOUTranResult.wForeignRefNo,
                        wSite = IOUTranResult.wSite,
                        wBetLocation = IOUTranResult.wBetLocation,
                        wConditionType = IOUTranResult.wConditionType,
                        wRollSource = IOUTranResult.wRollSource,
                        wRateType = RateType
                    },
                    wIsOffline = LoginInfo.wIsOffline ? 'Y' : 'N'
                });
                _tmpDtlCount++;

                //Gen To Record
                pTM.TransferDtl.Add(new TransferModelDtl() {
                    TranID = 1,
                    DtlID = _tmpDtlCount,
                    wTranSeq = _tmpDtlCount,
                    wTransferTranType = TransferTranType.TO,
                    wTransferType = TransferType.CASH,
                    RowID = 0,
                    wAgentCodeIn = IOUTranResult.wAgentCodeIn,
                    wType = "",
                    wCompNo = IOUTranResult.wCompNo,
                    wAmount = IOUTranResult.wAmount ?? 0,
                    wCurrCode = IOUTranResult.wCurrCode,
                    wFxRate = IOUTranResult.wFxRate ?? 0,
                    wRefNo = "",
                    wRemark = IOUTranResult.wRemark,
                    wFxRateToHKD = IOUTranResult.wFxRateHKD ?? 0,
                    wIsOffline = LoginInfo.wIsOffline ? 'Y' : 'N'
                });
            }
            #endregion

            #region "Update"
            else {

                pTM.pSendSMS = __wAmount != IOUTranResult.wAmount;

                pTM.TransferDtl.Add(new TransferModelDtl() {
                    TranID = 1,
                    DtlID = _tmpDtlCount,
                    wTranSeq = _tmpDtlCount,
                    wTransferTranType = TransferTranType.UPDATE,
                    wTransferType = TransferType.SPIOU,
                    RowID = IOUTranResult.RowID,
                    wAgentCodeIn = UcAgentVM.wAgentCodeIn,
                    wType = IOUTranResult.wType,
                    wCompNo = IOUTranResult.wCompNo,
                    wAmount = IOUTranResult.wAmount ?? 0,
                    wPenalty = 0,
                    wCurrCode = IOUTranResult.wCurrCode,
                    wFxRate = IOUTranResult.wFxRate ?? 0,
                    wRefNo = IOUTranResult.wRefNo,
                    wRemark = IOUTranResult.wRemark,
                    wFxRateToHKD = IOUTranResult.wFxRateHKD ?? 1,

                    IOUDtl = new IOUTranDtl() {
                        DtlID = _tmpDtlCount,
                        wReturnType = IOUTranResult.wReturnType,
                        wTranType = IOUTranResult.wTranType,//IOUTranResult.wTranType
                        wCreditDay = IOUTranResult.wCreditDay,
                        wPenaltyRate = IOUTranResult.wPenaltyRate,
                        wOperateRefNo = IOUTranResult.wOperateRefNo,
                        wForeignTourNo = IOUTranResult.wForeignTourNo,
                        wBetLocation = IOUTranResult.wBetLocation,
                        wConditionType = IOUTranResult.wConditionType,
                        wAmountForeign = IOUTranResult.wAmountForeign ?? 0,
                        wFxRateHKD = IOUTranResult.wFxRateHKD ?? 0,
                        wCheckOutDateTime = IOUTranResult.wCheckOutDateTime,
                        wRateType = RateType
                    },
                    wIsOffline = LoginInfo.wIsOffline ? 'Y' : 'N'
                });
            }
            #endregion "Update"

            pTCM.pTM = pTM;
            if (__isOnlyUpdatePhoto && __IsPageActionNew) {
                Save_Image(IOUTranResult.wCustomerRowID.ToString());
                Run_CloseCommand(true);
                return;
            }
            bool _RtnResult = Set_Transfer(ref pTCM, true);
            if (_RtnResult) {
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                //long _tempRowId = pTCM.TransferCentreResult.Where(x => x.wTranType == IOUTranResult.wTranType).FirstOrDefault().RowID ?? -1;
                long _tempRowId = pTCM.TransferCentreResult.Where(x => x.wTranType == IOUTranResult.wTranType).Select(p => p.RowID).FirstOrDefault() ?? -1;
                if (_tempRowId > 0) {
                    ParamIn.bRowID = _tempRowId;
                    ParamIn.bActionType = ActionType.UPDATE;
                } else {
                    __isOnlyUpdatePhoto = true;
                }


                if (UcCustomerVM.UcPhotoVM.NewPhoto) {
                    if (!__isOnlyUpdatePhoto) {
                        LoadIOUData();
                    }
                    //Save Image
                    string _customerRID = pTCM.TransferCentreResult.Where(x => x.wTranType == IOUTranResult.wTranType).FirstOrDefault().wCustomerRID.ToString();
                    IOUTranResult.wCustomerRowID = pTCM.TransferCentreResult.Where(x => x.wTranType == IOUTranResult.wTranType).FirstOrDefault().wCustomerRID;
                    Save_Image(_customerRID);
                } else {
                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                }
            }

            if ((IOUTranResult.wTranType != "TSO" && IOUTranResult.wTranType != "TSR" && IOUTranResult.wTranType != "CWO" && IOUTranResult.wTranType != "CWR" && !IOUTranResult.wTranType.Contains("O")) && __isSendSMS) {
                SMSData();
            }

            Set_CommandEnable(CommandLst.SaveCommand, true);
            Set_CommandEnable(CommandLst.SavePrintCommand, true);
            Set_CommandEnable(CommandLst.DelCommand, true);

            if (_RtnResult) {
                if (isPrint) {
                    //方法裏有close
                    BasePrint(pTCM.TransferCentreResult);
                    //PrintData();
                } else {
                    Run_CloseCommand(true);
                }
            }
        }

        //保存图片
        private void Save_Image(string pCustomerRID) {
            if (UcCustomerVM.UcPhotoVM.SaveFile(pCustomerRID)) {
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                //Run_CloseCommand();
            }
        }

        /// <summary>
        /// 發送SMS
        /// </summary>
        private void SMSData() {

        }
        #endregion private functions
    }
}
