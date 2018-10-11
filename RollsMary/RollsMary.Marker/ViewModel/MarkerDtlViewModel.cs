using GalaSoft.MvvmLight.Command;
using GalaSoft.MvvmLight.Messaging;
using RollsMary.Base.Model;
using RollsMary.Base.View.Popup;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Marker.MarkerService;
using RollsMary.Marker.Model;
using RollsMary.Marker.Service;
using RollsMary.Marker.View;
using RollsMary.Marker.ViewModel.UserControls;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Helper.Converters;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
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
    public class MarkerDtlViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (_UcAgentCdVM != null) {
                _UcAgentCdVM.PropertyChanged -= _UcAgentCdVM_PropertyChanged;
                _UcAgentCdVM.Cleanup();
            }
            if (_UcAgentRollCdVM != null) {
                _UcAgentRollCdVM.Cleanup();
            }
            if (_UcCustomerVM != null) {
                _UcCustomerVM.PropertyChanged -= _UcCustomerVM_PropertyChanged;
                _UcCustomerVM.Cleanup();
            }
            if (_UcCfRelatedIOUVM != null) {
                _UcCfRelatedIOUVM.Cleanup();
            }

            if (_UcCompAllStatusVM != null) {
                _UcCompAllStatusVM.PropertyChanged -= _UcCompAllStatusVM_PropertyChanged;
                _UcCompAllStatusVM.Cleanup();
            }
            Messenger.Default.Unregister(this);
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<MarkerDtlViewModel>(TypeKey);
        }

        //private properties

        #region "private properties"

        private IMarkerRepository _repository;
        private const int DEFAULT_CREDIT_DAY = 20;

        public string __prevBPlayRefNo = "";
        public string __prevFBPlayRefNo = "";
        private bool __isIOURefNo_AutoGen;
        private string __isEnableCashContractNo = "";
        private string __isEnableCashPrintContractNo = "";
        private List<GetAgentAuthByCodeInResult> __AuthLst = new List<GetAgentAuthByCodeInResult>();

        /// <summary>
        /// 如果保存Marker正常，但保存圖片失敗，並且Marker沒有返回RowID，則下次Save時僅更新Photo
        /// </summary>
        private bool __isOnlyUpdatePhoto = false;

        private string __sunCityline;
        private bool __loadingSameRefNo = false;
        private string __lastLoadSelectedAgentCodeIn = string.Empty;
        private string _wYear = string.Empty;
        private string _wMonth = string.Empty;
        private decimal __wAmount = 0;

        private AuthorizedModel __Authorized = null;

        private long __IVRActionVerifyRequestDtlRid; //OP#19745 加GUID 到LOG (eIVRActionVerifyRequestDtl.wTranGuid)
        private bool __isFromIVRAction = false;

        #endregion "private properties"

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.MARKERDTL;
            //@@ModuleTitle = Lang.typeMARKERDTL_Core;
            SetDtlTitleName(Lang.typeMARKERDTL_Core);
            base.Set_ViewModel();
        }

        public MarkerDtlViewModel(IMarkerRepository pRepository) {
            _repository = pRepository;
            EditCreditDayRateCommand = new RelayCommand(OnEditCreditDayRateCommand);
            RefNo_LostFocusCommmand = new RelayCommand<TextBox>(OnRefNo_LostFocusCommmand);
            BPlayRefNo_LostFocusCommmand = new RelayCommand<TextBox>(OnBPlayRefNo_LostFocusCommmand);
            ConditionType_SelectionChangedCommmand = new RelayCommand(OnConditionType_SelectionChangedCommmand);
            ReturnCommand = new RelayCommand(OnReturnCommand);
            DeleteReturnCommand = new RelayCommand<GetIOUTran_Return_MarkerDtlResult>(OnDeleteReturnCommand);
            AgentCreditPopupCommand = new RelayCommand<AgentCreditModel>(OnAgentCreditPopupCommand);
            Messenger.Default.Register<MessengerAction>(this, OnReladData);
        }

        //commands

        #region "commands"

        //修改寬限天數，息率是否ReadOnly
        public RelayCommand EditCreditDayRateCommand { get; set; }

        public RelayCommand<TextBox> RefNo_LostFocusCommmand { get; set; }

        public RelayCommand<TextBox> BPlayRefNo_LostFocusCommmand { get; set; }
        public RelayCommand ConditionType_SelectionChangedCommmand { get; set; }

        private RelayCommand __centroidPersonCheckCommand;

        public RelayCommand CentroidPersonCheckCommand {
            get {
                if (__centroidPersonCheckCommand == null)
                    __centroidPersonCheckCommand = new RelayCommand(OnCentroidPersonCheckCommand);
                return __centroidPersonCheckCommand;
            }
        }

        public override bool Before_SavePrintCommand() {
            if (!Validation()) return false;
            //Check Customer Name
            //If no input , auto fill agent name
            if (string.IsNullOrEmpty(UcCustomerVM.wCustCName)) {
                UcCustomerVM.wCustCName = UcAgentCdVM.wAgentCName;
            }
            return base.Before_SavePrintCommand();
        }

        public override bool Before_SaveCommand() {
            if (!Validation()) return false;
            //Check Customer Name
            //If no input , auto fill agent name
            if (string.IsNullOrEmpty(UcCustomerVM.wCustCName)) {
                UcCustomerVM.wCustCName = UcAgentCdVM.wAgentCName;
            }
            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }

        public override void Run_DelCommand() {
            //if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_MsgAskConfirmDel, MessageBoxButton.OKCancel) == MessageBoxResult.OK) {
            //DELETE
            DeleteData(IOUTranResult);
            //}
            base.Run_DelCommand();
        }

        public override void Run_SavePrintCommand() {
            SaveData(true);
            base.Run_SavePrintCommand();
        }

        //發SMS
        public override void Run_SMSCommand() {
            ProcessSMS();
            base.Run_SMSCommand();
        }

        public override void Run_CloseCommand(PopupResultType pResult) {
            base.Run_CloseCommand(pResult);
            CallFlow();
        }

        public RelayCommand ReturnCommand { get; set; }

        public RelayCommand<GetIOUTran_Return_MarkerDtlResult> DeleteReturnCommand { get; set; }

        public RelayCommand<AgentCreditModel> AgentCreditPopupCommand { get; set; }

        private ICommand _EliteCommand;

        public ICommand EliteCommand {
            get { return _EliteCommand ?? (_EliteCommand = new RelayCommand(EliteData)); }
        }

        private ICommand _UploadIDCommand;

        public ICommand UploadIDCommand {
            get { return _UploadIDCommand ?? (_UploadIDCommand = new RelayCommand(UploadIDData)); }
        }

        private ICommand _UploadPassportCommand;

        public ICommand UploadPassportCommand {
            get { return _UploadPassportCommand ?? (_UploadPassportCommand = new RelayCommand(UploadPassportData)); }
        }

        private ICommand _UploadPhotoCommand;

        public ICommand UploadPhotoCommand {
            get { return _UploadPhotoCommand ?? (_UploadPhotoCommand = new RelayCommand(UploadPhotoData)); }
        }

        private ICommand _UploadAppFormCommand;

        public ICommand UploadAppFormCommand {
            get { return _UploadAppFormCommand ?? (_UploadAppFormCommand = new RelayCommand(UploadAppFormData)); }
        }

        private ICommand _editGrid;

        public ICommand editGrid {
            get {
                if (_editGrid == null) {
                    _editGrid = new RelayCommand<object>((param) => EditData(param));
                }
                return _editGrid;
            }
        }

        private ICommand _SMSCommand;

        public ICommand SMSCommand {
            get { return _SMSCommand ?? (_SMSCommand = new RelayCommand(SMSData)); }
        }

        private ICommand _PopPageCommand;

        public ICommand PopPageCommand {
            get {
                if (_PopPageCommand == null) {
                    _PopPageCommand = new RelayCommand<object>((param) => Popup_Page(param));
                }
                return _PopPageCommand;
            }
        }

        #endregion "commands"

        //getters and setters

        #region "getters and setters"

        //IOUTran記錄
        private GetIOUTran_ByRowIDResult _IOUTranResult;

        //M息記錄
        private GetIOUPenalty_Grp_FirstRow_MarkerResult _IOUPenaltyResult;

        private GetIOUCreditSummaryResult _creditSummaryResult;

        //dgMarker
        private ObservableCollection<GetIOUTran_Return_MarkerDtlResult> _IOUTranReturnLstResult;

        private ObservableCollection<GetAgentIOUContractNoListResult> _AgentConTractNoLstResult;

        private GetAgentIOUContractNoListResult _SelectedAgentIOUContractNoItem;
        private string _SelectedAgentIOUContractNo;

        private ObservableCollection<AgentCreditModel> _AgentCreditLstResult;

        private ObservableCollection<Option> _TranTypeOptList = new ObservableCollection<Option>(IOUTranTypeLst.Options_IOU_O);

        private string _CheckedAgentCodeIn = "";
        private bool _checked = false;

        public ObservableCollection<Option> TranTypeOptList {
            get { return _TranTypeOptList; }
            set { Set(() => TranTypeOptList, ref _TranTypeOptList, value); }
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

        private ObservableCollection<RollSourceModel> _IOUSourceOptList = new ObservableCollection<RollSourceModel>(RollSource.Options_RollSource);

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

        private string __IsVisCentroid;

        public string isVisCentroid { get { return SysInfo.GetLoginInfoSysParam("IS_VIS_CENTROID", ""); } }

        //公司 ReadOnly
        private UcCompanyViewModel _UcCompanyVM;

        private UcCustomerViewModel _UcCustomerVM;

        //當查找不到結果時，新增
        private bool _isResultNeedActionNew = false;

        //月結M凍結
        private GetIOUBonusStatusResult _IOUBonusResult;

        //月結M凍結文字
        private string _TxtIOUFreezeOrReturn = Lang.txtIOUMonthlyFreeze;

        private GetCapitalTranFreezeDtl_Amount_ByRefNoIOUTypeResult _FreezeDtlAmountResult;

        //還款記錄數
        private int _ReturnLstRecordCount = 0;

        /// <summary>
        ///舊版： spMarker.DataContext as vwIOUTran
        /// </summary>
        public GetIOUTran_ByRowIDResult IOUTranResult {
            get { return _IOUTranResult; }
            set { Set(() => IOUTranResult, ref _IOUTranResult, value); }
        }

        //private GetPrintData_IOUTranResult _IOUTranPrintResult;
        //public GetPrintData_IOUTranResult IOUTranPrintResult {
        //    get { return _IOUTranPrintResult; }
        //    set { Set(() => IOUTranPrintResult, ref _IOUTranPrintResult, value); }
        //}

        public GetIOUPenalty_Grp_FirstRow_MarkerResult IOUPenaltyResult {
            get { return _IOUPenaltyResult; }
            set { Set(() => IOUPenaltyResult, ref _IOUPenaltyResult, value); }
        }

        //還款記錄
        public ObservableCollection<GetIOUTran_Return_MarkerDtlResult> IOUTranReturnLstResult {
            get { return _IOUTranReturnLstResult; }
            set { Set(() => IOUTranReturnLstResult, ref _IOUTranReturnLstResult, value); }
        }

        //月結M凍結
        public GetIOUBonusStatusResult IOUBonusResult {
            get { return _IOUBonusResult; }
            set { Set(() => IOUBonusResult, ref _IOUBonusResult, value); }
        }

        //月結M凍結文字
        public string TxtIOUFreezeOrReturn {
            get { return _TxtIOUFreezeOrReturn; }
            set { Set(() => TxtIOUFreezeOrReturn, ref _TxtIOUFreezeOrReturn, value); }
        }

        public GetCapitalTranFreezeDtl_Amount_ByRefNoIOUTypeResult FreezeDtlAmountResult {
            get { return _FreezeDtlAmountResult; }
            set { Set(() => FreezeDtlAmountResult, ref _FreezeDtlAmountResult, value); }
        }

        public ObservableCollection<GetAgentIOUContractNoListResult> AgentConTractNoLstResult {
            get { return _AgentConTractNoLstResult; }
            set {
                Set(() => AgentConTractNoLstResult, ref _AgentConTractNoLstResult, value);

                var _qContract = AgentConTractNoLstResult.Where(q => q.wAgentIOUContractNo == IOUTranResult.wIOUContractNo);
                if (_qContract.Any()) {
                    SelectedAgentIOUContractNoItem = _qContract.FirstOrDefault();
                }
            }
        }

        public GetAgentIOUContractNoListResult SelectedAgentIOUContractNoItem {
            get { return _SelectedAgentIOUContractNoItem; }
            set {
                Set(() => SelectedAgentIOUContractNoItem, ref _SelectedAgentIOUContractNoItem, value);
                if (value != null) {
                    IOUTranResult.wIOUContractNo = value.wAgentIOUContractNo;
                    IOUTranResult.wIOUContractNoAgentCodeIn = value.wLvlAgentCodeIn;
                }
            }
        }

        public string SelectedAgentIOUContractNo {
            get { return _SelectedAgentIOUContractNo; }
            set {
                Set(() => SelectedAgentIOUContractNo, ref _SelectedAgentIOUContractNo, value);
                if (AgentConTractNoLstResult.Where(q => q.wAgentIOUContractNo == SelectedAgentIOUContractNo).Any()) {
                    SelectedAgentIOUContractNoItem = AgentConTractNoLstResult.Where(q => q.wAgentIOUContractNo == SelectedAgentIOUContractNo).FirstOrDefault();
                }
            }
        }

        public ObservableCollection<AgentCreditModel> AgentCreditLstResult {
            get { return _AgentCreditLstResult; }
            set {
                Set(() => AgentCreditLstResult, ref _AgentCreditLstResult, value);
            }
        }

        public UcCompanyViewModel UcCompanyVM {
            get {
                //Load when using control
                if (_UcCompanyVM == null) {
                    _UcCompanyVM = new RollsMary.Base.ViewModel.UserControls.UcCompanyViewModel();
                    _UcCompanyVM.IsShowAllLocation = UcCompanyVM.IsShowComp = _UcCompanyVM.IsShowCurrCode = _UcCompanyVM.IsShowAllCompany = _UcCompanyVM.IsShowLocation = false;
                    _UcCompanyVM.IsShowDropDownComp = true;
                    _UcCompanyVM.wCurrCode = LoginInfo.wCurrCode;
                }
                return _UcCompanyVM;
            }
        }

        public UcCustomerViewModel UcCustomerVM {
            get {
                if (_UcCustomerVM == null) {
                    _UcCustomerVM = new UcCustomerViewModel();
                    _UcCustomerVM.PropertyChanged += _UcCustomerVM_PropertyChanged;
                }
                return _UcCustomerVM;
            }
        }

        private UcPhotoViewModel __ucPhotoVM;

        public UcPhotoViewModel UcPhotoVM {
            get {
                if (__ucPhotoVM == null) {
                    __ucPhotoVM = new UcPhotoViewModel("", FileCategory.CUSTOMER.ToString(), "mCustomer", null, FileType.ID.ToString(), false);
                    __ucPhotoVM.borderThickness = 0;
                    __ucPhotoVM.ucPhotoHeight = "240";
                    __ucPhotoVM.ucPhotoWidth = "240";
                    __ucPhotoVM.IsShowDefaultPhoto = true;
                    __ucPhotoVM.wRefRID = null;
                    __ucPhotoVM.PropertyChanged += __ucPhotoVM_PropertyChanged;
                }

                return __ucPhotoVM;
            }
        }

        private void __ucPhotoVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
        }

        /// <summary>
        /// 是否新增
        /// </summary>
        public bool IsPageActionNew {
            get {
                if (_isResultNeedActionNew || ParamIn == null) return true;
                return ParamIn.bActionType == ActionType.INSERT;
            }
        }

        //還款記錄數
        public int ReturnLstRecordCount {
            get { return _ReturnLstRecordCount; }
            set { Set(() => ReturnLstRecordCount, ref _ReturnLstRecordCount, value); }
        }

        private IOUType __pageType = IOUType.IOU;

        public IOUType PageType {
            get { return __pageType; }
            set {
                if (!ReferenceEquals(__pageType, value)) {
                    Set(() => PageType, ref __pageType, value);
                    IsVisHiddenIsCHType = (__pageType == IOUType.CH) ? Visibility.Collapsed : Visibility.Visible;
                }
            }
        }

        private UcAgentViewModel _UcAgentCdVM;

        public UcAgentViewModel UcAgentCdVM {
            get {
                if (_UcAgentCdVM == null) {
                    _UcAgentCdVM = new UcAgentViewModel(this.FunctionCd);
                    _UcAgentCdVM.PropertyChanged += _UcAgentCdVM_PropertyChanged;
                }
                return _UcAgentCdVM;
            }
        }

        private UcAgentViewModel _UcAgentRollCdVM;

        public UcAgentViewModel UcAgentRollCdVM {
            get { return _UcAgentRollCdVM; }
            set { Set(() => UcAgentRollCdVM, ref _UcAgentRollCdVM, value); }
        }

        private UcAmountViewModel _UcAmountVM;

        public UcAmountViewModel UcAmountVM {
            get {
                if (_UcAmountVM == null) {
                    _UcAmountVM = new UcAmountViewModel() {
                        IsMonthRate = false, //MARKER 暫時用月RATE
                        wTxtAmount = Lang.txtIOU10k
                    };
                    UcAmountVM.PropertyChanged += _UcAmountVM_PropertyChanged;
                }
                return _UcAmountVM;
            }
        }

        private UcCfRelatedIOUViewModel _UcCfRelatedIOUVM;

        public UcCfRelatedIOUViewModel UcCfRelatedIOUVM {
            get {
                if (_UcCfRelatedIOUVM == null) {
                    _UcCfRelatedIOUVM = new UcCfRelatedIOUViewModel() { Mode = "IOU" };
                }
                return _UcCfRelatedIOUVM;
            }
            set { Set(() => UcCfRelatedIOUVM, ref _UcCfRelatedIOUVM, value); }
        }

        private Share.Helper.Converters.Amount10kConvertor __converter_10K = new Share.Helper.Converters.Amount10kConvertor();

        private UcCompanyViewModel _UcCompAllStatusVM;

        public UcCompanyViewModel UcCompAllStatusVM {
            get {
                if (_UcCompAllStatusVM == null) {
                    _UcCompAllStatusVM = new UcCompanyViewModel();
                    _UcCompAllStatusVM.IsShowCurrCode = false;
                    _UcCompAllStatusVM.IsShowComp = false;
                    _UcCompAllStatusVM.wLocationText = Lang.txtArea;
                    _UcCompAllStatusVM.wCompNo = 0;
                    _UcCompAllStatusVM.PropertyChanged += _UcCompAllStatusVM_PropertyChanged;
                }
                return _UcCompAllStatusVM;
            }
        }

        private ObservableCollection<GetAgentChipSummary_AmountByCurrCodeResult> _AgentChipSummary_AmountByCurrCodeResult;

        public ObservableCollection<GetAgentChipSummary_AmountByCurrCodeResult> AgentChipSummary_AmountByCurrCodeResult {
            get { return _AgentChipSummary_AmountByCurrCodeResult; }
            set { Set(() => AgentChipSummary_AmountByCurrCodeResult, ref _AgentChipSummary_AmountByCurrCodeResult, value); }
        }

        //匯率類型：月Rate OR 即日Rate
        private char _RateType;
        public char RateType {
            get { return _RateType; }
            set {
                Set(() => RateType, ref _RateType, value);
                if (RateType == 'M') {//月Rate
                    UcAmountVM.IsMonthRate = true;
                } else {//即日Rate
                    UcAmountVM.IsMonthRate = false;
                }
            }
        }

        private bool _isRateType = true;
        public bool IsRateTypeEnable {
            //OP#1565 澳門和馬尼拉地區封鎖公司匯率出M
            get { return (!new string[] { "macau", "philippines", "manila" }.Contains(LoginInfo.wLocation)) && _isRateType; }
            set {
                Set(() => IsRateTypeEnable, ref _isRateType, value);
            }
        }

        private string __centroidHTML = "<html><head><title>test by jay</title></head><script>alert('Hello, World!');</ script><body><div id=\"test\">test centroid content <img src=\"https://scontent-hkg3-1.xx.fbcdn.net/v/t1.0-9/13344496_10154108887795479_4096867080429452370_n.jpg?oh=4825ecf9af0c2e4d23766e5b96bf584c&oe=57C907C7\" /></div></body></html>";
        public string CentroidHTML {
            get { return __centroidHTML; }
            set { Set(() => CentroidHTML, ref __centroidHTML, value); }
        }
        #endregion "getters and setters"

        //visibility

        #region "visibility"

        //CH個人貸款時不顯示，其他一般貸款顯示.
        private Visibility _IsVisHiddenIsCHType = Visibility.Visible;

        //M息，根據LoadIOUPenalty，有記錄才顯示
        private Visibility _IsVisIOUPenalty = Visibility.Collapsed;

        //btnReturn
        private Visibility _IsVisBtnReturn = Visibility.Collapsed;

        //spReturnAndOrgDate & spReturnType
        private Visibility _IsVisReturn = Visibility.Collapsed;

        //是否顯示轉碼戶口
        private Visibility _IsVisAgentRoll = Visibility.Visible;

        //CH個人借貸不顯示，一般貸款，僅LoginInfo.wIsEnabledElite才顯示
        private Visibility _IsVisElite = Visibility.Collapsed;

        //新增時不顯示日期
        private Visibility _IsVisData = Visibility.Visible;

        //結算日期，僅LoginInfo.wCompLocationGrp != "mac01"時顯示
        private Visibility _IsVisSettleDate = Visibility.Collapsed;

        //合同編號
        private Visibility _IsVisIOUContractNo = Visibility.Collapsed;

        //現金合同編號
        private Visibility _IsVisCashIOUContractNo = Visibility.Collapsed;

        //歸還類,修改時僅wTranType == "SR"/ "IR" / "CIR" 才顯示
        private Visibility _IsVisReturnType = Visibility.Collapsed;

        //凍M
        private Visibility _IsVisFreezeIOUAmount = Visibility.Collapsed;

        private Visibility _IsVisReturnRecords = Visibility.Visible;
        private Visibility _IsVisPendingAmount = Visibility.Visible;
        private Visibility _IsVisRtnIOUPenalty = Visibility.Collapsed;
        private Visibility _IsVisReturnAndOrgDate = Visibility.Collapsed;
        private Visibility _IsVisMarkerDate = Visibility.Collapsed;
        private Visibility _IsVisFreeze = Visibility.Collapsed;
        private Visibility _IsVisRelatedIOU = Visibility.Collapsed;
        private Visibility _IsVisUcRelatedIOU = Visibility.Collapsed;
        private Visibility _IsVisHiddenIOUSource = Visibility.Visible;

        //ListView Marker -> is hide borrower column
        private bool _IsVisibleMarkerBorrower = true;

        public Visibility IsVisHiddenIsCHType {
            get { return _IsVisHiddenIsCHType; }
            set { Set(() => IsVisHiddenIsCHType, ref _IsVisHiddenIsCHType, value); }
        }

        public Visibility IsVisHiddenIOUSource {
            get { return _IsVisHiddenIOUSource; }
            set { Set(() => IsVisHiddenIOUSource, ref _IsVisHiddenIOUSource, value); }
        }

        public Visibility IsVisIOUPenalty {
            get { return _IsVisIOUPenalty; }
            set { Set(() => IsVisIOUPenalty, ref _IsVisIOUPenalty, value); }
        }

        public Visibility IsVisBtnReturn {
            get { return _IsVisBtnReturn; }
            set { Set(() => IsVisBtnReturn, ref _IsVisBtnReturn, value); }
        }

        /// <summary>
        /// 是否顯示轉碼戶口,CH個人借貸不顯示
        /// </summary>
        public Visibility IsVisAgentRoll {
            get { return _IsVisAgentRoll; }
            set { Set(() => IsVisAgentRoll, ref _IsVisAgentRoll, value); }
        }

        public Visibility IsVisReturn {
            get { return _IsVisReturn; }
            set { Set(() => IsVisReturn, ref _IsVisReturn, value); }
        }

        /// <summary>
        ///CH個人借貸不顯示，一般貸款，僅LoginInfo.wIsEnabledElite才顯示
        /// </summary>
        public Visibility IsVisElite {
            get { return _IsVisElite; }
            set { Set(() => IsVisElite, ref _IsVisElite, value); }
        }

        //新增時不顯示日期
        public Visibility IsVisData {
            get { return _IsVisData; }
            set { Set(() => IsVisData, ref _IsVisData, value); }
        }

        //結算日期
        public Visibility IsVisSettleDate {
            get { return _IsVisSettleDate; }
            set { Set(() => IsVisSettleDate, ref _IsVisSettleDate, value); }
        }

        //合同編號(一般借貸)
        public Visibility IsVisIOUContractNo {
            get { return _IsVisIOUContractNo; }
            set { Set(() => IsVisIOUContractNo, ref _IsVisIOUContractNo, value); }
        }

        //Cash合同編號(CH個人借貸)
        public Visibility IsVisCashIOUContractNo {
            get { return _IsVisCashIOUContractNo; }
            set { Set(() => IsVisCashIOUContractNo, ref _IsVisCashIOUContractNo, value); }
        }

        //歸還類,修改時僅wTranType == "SR"/ "IR" / "CIR" 才顯示
        public Visibility IsVisReturnType {
            get { return _IsVisReturnType; }
            set { Set(() => IsVisReturnType, ref _IsVisReturnType, value); }
        }

        //凍M
        public Visibility IsVisFreezeIOUAmount {
            get { return _IsVisFreezeIOUAmount; }
            set { Set(() => IsVisFreezeIOUAmount, ref _IsVisFreezeIOUAmount, value); }
        }

        public Visibility IsVisReturnRecords {
            get { return _IsVisReturnRecords; }
            set { Set(() => IsVisReturnRecords, ref _IsVisReturnRecords, value); }
        }

        public Visibility IsVisPendingAmount {
            get { return _IsVisPendingAmount; }
            set { Set(() => IsVisPendingAmount, ref _IsVisPendingAmount, value); }
        }

        public Visibility IsVisRtnIOUPenalty {
            get { return _IsVisRtnIOUPenalty; }
            set { Set(() => IsVisRtnIOUPenalty, ref _IsVisRtnIOUPenalty, value); }
        }

        public Visibility IsVisReturnAndOrgDate {
            get { return _IsVisReturnAndOrgDate; }
            set { Set(() => IsVisReturnAndOrgDate, ref _IsVisReturnAndOrgDate, value); }
        }

        public Visibility IsVisMarkerDate {
            get { return _IsVisMarkerDate; }
            set { Set(() => IsVisMarkerDate, ref _IsVisMarkerDate, value); }
        }

        public Visibility IsVisFreeze {
            get { return _IsVisFreeze; }
            set { Set(() => IsVisFreeze, ref _IsVisFreeze, value); }
        }

        public Visibility IsVisRelatedIOU {
            get { return _IsVisRelatedIOU; }
            set { Set(() => IsVisRelatedIOU, ref _IsVisRelatedIOU, value); }
        }

        public Visibility IsVisUcRelatedIOU {
            get { return _IsVisUcRelatedIOU; }
            set { Set(() => IsVisUcRelatedIOU, ref _IsVisUcRelatedIOU, value); }
        }

        public bool Vis_Centroid { get { return isVisCentroid == "Y"; } }

        //ListView Marker -> is hide borrower column
        public bool IsVisibleMarkerBorrower {
            get { return _IsVisibleMarkerBorrower; }
            set { Set(() => IsVisibleMarkerBorrower, ref _IsVisibleMarkerBorrower, value); }
        }

        #endregion "visibility"

        //IsEnabled /readOnly

        #region "IsEnabled/ReadOnly"

        private bool _IsEnableBtnReturn = true;
        private bool _IsEnableRefNo = true;
        private bool _IsReadOnlyRefNo = false;

        //類型
        private bool _IsEnableTranType = true;

        private bool _IsEnableIOUType = false;
        private bool _IsEnabledConditionType = true;
        private bool _IsEnabledReturnType = true;
        private bool _IsEnabledBPlayRefNo = true;
        private bool _IsEnabledFBPlayRefNo = true;
        private bool _IsEnabledIOUType = true;
        private bool _IsEnabledRealDate = true;
        private bool _IsEnableCreditDayRate = false;

        public bool IsEnableBtnReturn {
            get { return _IsEnableBtnReturn; }
            set { Set(() => IsEnableBtnReturn, ref _IsEnableBtnReturn, value); }
        }

        public bool IsEnableRefNo {
            get { return _IsEnableRefNo; }
            set { Set(() => IsEnableRefNo, ref _IsEnableRefNo, value); }
        }

        public bool IsReadOnlyRefNo {
            get { return _IsReadOnlyRefNo; }
            set { Set(() => IsReadOnlyRefNo, ref _IsReadOnlyRefNo, value); }
        }

        //類型
        public bool IsEnableTranType {
            get { return _IsEnableTranType; }
            set { Set(() => IsEnableTranType, ref _IsEnableTranType, value); }
        }

        public bool IsEnableIOUType {
            get { return _IsEnableIOUType; }
            set { Set(() => IsEnableIOUType, ref _IsEnableIOUType, value); }
        }

        public bool IsEnabledConditionType {
            get { return _IsEnabledConditionType; }
            set { Set(() => IsEnabledConditionType, ref _IsEnabledConditionType, value); }
        }

        public bool IsEnabledReturnType {
            get { return _IsEnabledReturnType; }
            set { Set(() => IsEnabledReturnType, ref _IsEnabledReturnType, value); }
        }

        public bool IsEnabledBPlayRefNo {
            get { return _IsEnabledBPlayRefNo; }
            set { Set(() => IsEnabledBPlayRefNo, ref _IsEnabledBPlayRefNo, value); }
        }

        public bool IsEnabledFBPlayRefNo {
            get { return _IsEnabledFBPlayRefNo; }
            set { Set(() => IsEnabledFBPlayRefNo, ref _IsEnabledFBPlayRefNo, value); }
        }

        public bool IsEnabledRealDate {
            get { return _IsEnabledRealDate; }
            set { Set(() => IsEnabledRealDate, ref _IsEnabledRealDate, value); }
        }

        public bool IsEnableCreditDayRate {
            get { return _IsEnableCreditDayRate; }
            set { Set(() => IsEnableCreditDayRate, ref _IsEnableCreditDayRate, value); }
        }

        #endregion "IsEnabled/ReadOnly"

        #region "Max Min Value"

        private double _MaxPenaltyRtnAmount;

        //numPenaltyRtnAmount.Maximum
        public double MaxPenaltyRtnAmount {
            get { return _MaxPenaltyRtnAmount; }
            set { Set(() => MaxPenaltyRtnAmount, ref _MaxPenaltyRtnAmount, value); }
        }

        #endregion "Max Min Value"

        //public functions

        #region "public functions"

        public override void Preload() {
            GenTransferGuid();

            PageType = IOUType.IOU;
            if (ParamIn.bFunctionCd == ViewModelCode.MARKERDTL_C || ParamIn.bFunctionCd == ViewModelCode.MARKERLST_C) {
                PageType = IOUType.CH;
                FunctionCd = ViewModelCode.MARKERDTL_C;
            }

            InitPage();

            UcAgentCdVM.wAgentCodeText = Lang.txtIOUAgent;
            UcAgentRollCdVM = new UcAgentViewModel() { IsShowAgentRemark = false };
            UcAgentRollCdVM.wAgentCodeText = Lang.wAgentCodeInRoll;
            UcAgentRollCdVM.wAgentCodeIn = ParamIn.bAgentCodeIn;

            InitYearMth();

            RaisePropertyChanged("Vis_Centroid");

            LoadData(true);
            base.Preload();
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            if (pActionType == "VIEW") {
                UcAgentCdVM.wAgentCodeIn = _CheckedAgentCodeIn;
                UcAgentRollCdVM.wAgentCodeIn = _UcAgentCdVM.wAgentCodeIn;
                _checked = true;
            } else {
                ActionType _type = (ActionType)Utils.ParseEnum<ActionType>(pActionType);
                switch (_type) {
                    case ActionType.UPDATE:
                        break;
                    case ActionType.DELETE:
                        DeleteReturnData((GetIOUTran_Return_MarkerDtlResult)pParam.bData);
                        break;

                    case ActionType.PRINT:
                        break;

                    default:
                        break;
                }
            }
        }

        public override void Run_PrintCommand() {
            base.Run_PrintCommand();
            if (IOUTranResult.RowID > 0) {
                Print(IOUTranResult.RowID);
            }
        }

        private void Print(long wRowID) {
            BaseSinglePrint(wRowID, TransferType.IOU.ToString());
            //if (IOUTranResult.wCompLocationGrp == "aust01" || IOUTranResult.wCompLocationGrp == "aust02") {
            //    //var printObj = new PrintPreviewMarker_AustMessage() {
            //    //    RowID = -1,
            //    //    wCompGroupID = LoginInfo.wCompGroupID,
            //    //    wCompNo = LoginInfo.wCompNo,
            //    //    wLineGrp = LoginInfo.wLineGrp,
            //    //    //wTableName = "PrintPreviewMarker_Aust",
            //    //    wTableName = string.Empty,
            //    //    wAmount = IOUTranResult.wAmount,
            //    //    wCashIOUContractNo = IOUTranResult.wCashIOUContractNo,
            //    //    wIOUContractNo = IOUTranResult.wIOUContractNo,
            //    //    wIOUType = IOUTranResult.wIOUType,
            //    //    wPenaltyRtnAmount = IOUTranResult.wPenaltyRtnAmount ?? 0,
            //    //    wPenaltyRtnAmountHKD = IOUTranResult.wPenaltyRtnAmountHKD,
            //    //    wRemark = IOUTranResult.wRemark,
            //    //    wReturnType = IOUTranResult.wReturnType,
            //    //    wTranType = IOUTranResult.wTranType,
            //    //    w__isIOURefNo_AutoGen = __isIOURefNo_AutoGen,
            //    //    w__isEnableContractNo = __isEnableCashContractNo,
            //    //    w__isEnablePrintContractNo = __isEnableCashPrintContractNo
            //    //};
            //    //printObj.wTableName = "PrintPreviewMarker_Aust";
            //    ////Messenger.Default.Send(new FunctionMessage() {
            //    ////    IsPopup = true,
            //    ////    pViewType = typeof(RollsMary.Marker.View.Popup.PrintPreviewMarker_Aust),
            //    ////    pParam = new ModelBase() { bData = printObj }
            //    ////});
            //    //CreatePopup(typeof(RollsMary.Marker.View.Popup.PrintPreviewMarker_Aust), "", new ModelBase() { bData = printObj });
            //    var printObject = new GetIOUTran_RptAustResult();
            //    if (wRowID > 0) {
            //        var _rt = new GetIOUTran_RptAustRt() {
            //            RowID = wRowID,
            //            pIsEnablePrintContractNo = __isEnableCashPrintContractNo
            //        };
            //        var _rp = await _repository.GetIOUTran_RptAust(_rt);
            //        if (_rp.msg == "OK") {
            //            printObject = _rp.m_result;
            //        }
            //    }
            //    var printObj = new RollsMary.Base.Model.Messages.PrintMessageBase() {
            //        RowID = -1,
            //        wCompGroupID = LoginInfo.wCompGroupID,
            //        wCompNo = LoginInfo.wCompNo,
            //        wLineGrp = LoginInfo.wLineGrp,
            //        wTableName = "Marker_Aust",
            //        wSource = printObject,
            //        wPrinterName = LoginInfo.wPrinterIOU
            //    };
            //    CreatePopup("RollsMary.Base.dll", "RollsMary.Base.View.Popup.PrintLayoutView", "PrintLayout",
            //                new ModelBase() { bData = printObj });
            //} else {
            //    //var printObj = new PrintPreviewMarkerMessage() {
            //    //    RowID = -1,
            //    //    wCompGroupID = LoginInfo.wCompGroupID,
            //    //    wCompNo = LoginInfo.wCompNo,
            //    //    wLineGrp = LoginInfo.wLineGrp,
            //    //    //wTableName = "PrintPreviewMarker_Aust",
            //    //    wTableName = string.Empty,
            //    //    wAmount = IOUTranResult.wAmount ?? 0,
            //    //    wCashIOUContractNo = IOUTranResult.wCashIOUContractNo,
            //    //    wIOUContractNo = IOUTranResult.wIOUContractNo,
            //    //    wIOUType = IOUTranResult.wIOUType,
            //    //    wPenaltyRtnAmountHKD = IOUTranResult.wPenaltyRtnAmountHKD ?? 0,
            //    //    wReturnType = IOUTranResult.wReturnType,
            //    //    wTranType = IOUTranResult.wTranType,
            //    //    wBorrower = IOUTranResult.wBorrower,
            //    //    wRefNo = IOUTranResult.wRefNo,
            //    //    wAgentCodeIn = IOUTranResult.wAgentCodeIn,
            //    //    wAgentStaff = IOUTranResult.wAgentStaff,
            //    //    wCurDateTime = IOUTranResult.wCurDateTime,
            //    //    wIDNo = IOUTranResult.wIDNo,
            //    //    wRemark = IOUTranResult.wRemark,
            //    //    DataRowID = IOUTranResult.RowID
            //    //};
            //    ////printObj.wTableName = "PrintPreviewMarker";
            //    //CreatePopup(typeof(RollsMary.Marker.View.Popup.PrintPreviewMarker), "", new ModelBase() { bData = printObj });
            //    var printObject = new GetPrintData_IOUTranResult();
            //    if (wRowID > 0) {
            //        var rt = new GetPrintData_IOUTranRt() {
            //            pRowId = wRowID,
            //            pIsEnablePrintContractNo = __isEnableCashPrintContractNo,
            //            pIsIOURefNo_AutoGen = __isIOURefNo_AutoGen,
            //            pExtLineGrp = LoginInfo.wExtLineGrp
            //        };
            //        GetPrintData_IOUTranRp _rp = await _repository.GetPrintData_IOUTran(rt);
            //        if (_rp.msg == "OK") {
            //            printObject = _rp.wResult;
            //        }
            //    }

            //    var printObj = new RollsMary.Base.Model.Messages.PrintMessageBase() {
            //        RowID = -1,
            //        wCompGroupID = LoginInfo.wCompGroupID,
            //        wCompNo = LoginInfo.wCompNo,
            //        wLineGrp = LoginInfo.wLineGrp,
            //        wTableName = "Marker",
            //        wSource = printObject,
            //        wPrinterName = LoginInfo.wPrinterIOU
            //    };
            //    CreatePopup("RollsMary.Base.dll", "RollsMary.Base.View.Popup.PrintLayoutView", "PrintLayout",
            //                new ModelBase() { bData = printObj });
            //}

            Set_CommandEnable(CommandLst.SaveCommand, true);
            Set_CommandEnable(CommandLst.SavePrintCommand, true);
            Set_CommandEnable(CommandLst.DelCommand, true);
            Set_CommandEnable(CommandLst.PrintCommand, true);

            //Run_CloseCommand();//保存和列印 也是要跳到上個case
        }

        //public override void Run_ListViewExportCommand(object pListView) {
        //    string _tag = Func.GetListViewTag(pListView);
        //    switch (_tag) {
        //        case "AgentCreditModel":
        //            base.Base_ListViewExport<AgentCreditModel>(pListView);
        //            break;

        //        case "GetIOUTran_Return_MarkerDtlResult":
        //            base.Base_ListViewExport<GetIOUTran_Return_MarkerDtlResult>(pListView);
        //            break;
        //    }
        //}

        #endregion "public functions"

        //private functions

        #region "private functions"

        private async void LoadData(bool pIsInit) {
            try {
                long _RowID = -1;
                string _pRefNo = null;

                if (ParamIn != null) {
                    _RowID = ParamIn.bRowID;
                    _pRefNo = ParamIn.bRefNo; // Add for anywhere to call
                }

                GetIOUTran_ByRowIDRt _rt = new GetIOUTran_ByRowIDRt() { pRowID = _RowID, pRefNo = _pRefNo };
                GetIOUTran_ByRowIDRp _rp = await _repository.GetIOUTran_ByRowID(_rt);
                if (_rp.msg == "OK") {
                    IOUTranResult = _rp.wLst;
                    if (IOUTranResult != null) {
                    } else {
                        UcCompanyVM.SelectedCompany = UcCompanyVM.CompanyResult.Where(r => r.wCompNo == LoginInfo.wCompNo).FirstOrDefault();
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }
                __isFromIVRAction = false;
                if (IOUTranResult == null || IsPageActionNew) {
                    if (!IsPageActionNew) {
                        _isResultNeedActionNew = true;
                    }
                    SetCompControlVisibility(true);
                    IOUTranResult = new GetIOUTran_ByRowIDResult() {
                        wCompNo = LoginInfo.wCompNo,
                        wCageCodeIn = LoginInfo.wCageCodeIn,
                        wCompLocationGrp = LoginInfo.wCompLocationGrp,
                        wAgentCodeIn = (ParamIn != null) ? ParamIn.bAgentCodeIn : null,
                        wAgentCodeInRoll = (ParamIn != null) ? ParamIn.bAgentCodeIn : null,
                        wDate = LoginInfo.wInputDate ?? DateTime.UtcNow.AddHours(8),
                        wShift = char.Parse(LoginInfo.wInputShift),
                        wCounter = LoginInfo.wCounter,
                        wOrgDate = Utils.Now,
                        wCurrCode = LoginInfo.wCurrCode,
                        wCurDateTime = DateTime.UtcNow.AddHours(8),
                        // 海外廳客人要完團先計Credit Day, 但不可以超過8日
                        //wCheckOutDateTime = AcsShared.LoginInfo.wLocation == "macau" || (__type == "C") ? DateTime.UtcNow.AddHours(8) : DateTime.UtcNow.AddHours(8).AddDays(8),
                        wCheckOutDateTime = Utils.Now,       // 統一用開單日
                        wAmount = 0,
                        wAmountHKD = 0,
                        wTotSetAmt = 0,
                        wTotSetAmtHKD = 0,
                        wTranType = "IO",
                        //wIOUType = "IOU",
                        wIOUType = PageType.ToString(),
                        wStatus = 'O',
                        wConditionType = LoginInfo.wCompLocationGrp == "mac01" || SysInfo.IsManilaComp() ? "NORMAL" : "30DAY",
                        wSMSSelected = "N",
                        wIDNo = "",
                        wCustomerRowID = 0,
                        wPenaltyRtnAmount = 0,
                        wPenaltyRtnAmountHKD = 0,
                        wBadDebt = "N",
                        wFxRate = UcAmountVM.wFxRate,
                        wIOUContractNo = "",
                        wCashIOUContractNo = "",
                        wLineGrp = "",
                        wIsVoid = 'N',
                        wFBPlayRefNo = __prevFBPlayRefNo,
                        wBPlayRefNo = __prevBPlayRefNo,
                        wRollSource = "CAPITAL"
                    };

                    //Bplay New Record
                    if (ParamIn is MarkerModel) {
                        //Input from Flow, Set default value
                        switch (((MarkerModel)ParamIn).bFlowCd) {
                            case "BPlay":
                                IOUTranResult.wBPlayRefNo = ((MarkerModel)ParamIn).wBPlayRefNo;
                                break;

                            case "Telebet":
                                IOUTranResult.wTelbSessionID = ((MarkerModel)ParamIn).wSessionIDStr + "_" + ((MarkerModel)ParamIn).wTelebetRowID;
                                IOUTranResult.wTelebetRid = ((MarkerModel)ParamIn).wTelebetRowID;
                                IOUTranResult.wTelebetSessionID = ((MarkerModel)ParamIn).wSessionID;
                                break;

                            case "TelebetB":
                                IOUTranResult.wBPlayRefNo = ((MarkerModel)ParamIn).wBPlayRefNo;
                                IOUTranResult.wTelbSessionID = ((MarkerModel)ParamIn).wSessionID + "_" + ((MarkerModel)ParamIn).wTelebetRowID;
                                IOUTranResult.wTelebetRid = ((MarkerModel)ParamIn).wTelebetRowID;
                                IOUTranResult.wTelebetSessionID = ((MarkerModel)ParamIn).wSessionID;
                                break;
                        }

                        IOUTranResult.wAmount = ((MarkerModel)ParamIn).wAmount;
                        IOUTranResult.wCurrCode = ((MarkerModel)ParamIn).wCurrCode;
                        IOUTranResult.wCustomerRowID = ((MarkerModel)ParamIn).wCustomerRID;
                    } else if (ParamIn is IVRActionVerifyRequestModel) {
                        __isFromIVRAction = true;
                        IOUTranResult.wAmount = ((IVRActionVerifyRequestModel)ParamIn).wAmount;
                        IOUTranResult.wCurrCode = ((IVRActionVerifyRequestModel)ParamIn).wCurrCode;
                        //OP#19745 加GUID 到LOG (eIVRActionVerifyRequestDtl.wTranGuid)
                        __IVRActionVerifyRequestDtlRid = ((IVRActionVerifyRequestModel)ParamIn).wIVRActionVerifyRequestDtlRid;
                    }

                    IsEnableBtnReturn = false;
                    IsVisReturnType = Visibility.Collapsed;
                    IsVisFreezeIOUAmount = Visibility.Collapsed;

                    //判斷是否要月Rate
                    if (Share.Global.OptionLst.NeedMonthRateCountryLst.Options.Where(c => c.Key == LoginInfo.wLocation).FirstOrDefault() != null) {
                        RateType = 'M';//月Rate
                    } else {
                        RateType = 'D';//即日Rate
                    }

                    //圖片部分新版有BaseControl spCustomerPhoto.DataContext = __newCustomerPhoto;
                    //***tpTime頁面不顯示，不用處理***tpTime.Value = DateTime.UtcNow.AddHours(8);
                    /****舊版有從首頁搜索進來MarkerDtl，但新版沒有，所以以下Code不用正理***
                             if (AcsShared.PageParam.ReturnKey is spqGetAgentByAgentCodeResult) {
                                 ucAgent.BindingAgentCodeIn = ((spqGetAgentByAgentCodeResult)AcsShared.PageParam.ReturnKey).wAgentCodeIn;
                             }
                             if (AcsShared.PageParam.Key is vwIOUTran) {
                            vwIOUTran _it = AcsShared.PageParam.Key as vwIOUTran;
                            if (_it.wEliteMarkerInfoResult is spqGetEliteMarkerInfoResult) {
                                spqGetEliteMarkerInfoResult _mir = _it.wEliteMarkerInfoResult as spqGetEliteMarkerInfoResult;

                                UpdateEliteInfo(_mir);
                                }
                            }
                     ****end 舊版*/
                }//end new record
                else { // edit
                    //2016-04-14 帳房要求不能修改金額 OP#1202
                    UcAmountVM.IsReadOnlywFxRate = UcAmountVM.IsReadOnlywAmount = true;

                    //Log Amount for Compare send SMS
                    __wAmount = IOUTranResult.wAmount ?? 0;

                    //set IsEnabled
                    SetCompControlVisibility(false);
                    //編輯時，借款人不可修改
                    UcCustomerVM.wIsEnabled = false;
                    if (IOUTranResult.wCustomerRowID > 0)
                        UcPhotoVM.wRefRID = IOUTranResult.wCustomerRowID;

                    /*舊版 ucRelatedIOU.SelectedIOURefNo = _data.wSPIOURefNo;*/
                    if (UcCfRelatedIOUVM != null) {
                        UcCfRelatedIOUVM.TxtRefNo = IOUTranResult.wSPIOURefNo;
                    }

                    UcCompanyVM.SelectedCompany = UcCompanyVM.CompanyResult.Where(r => r.wCompNo == IOUTranResult.wCompNo).FirstOrDefault();
                    UcAmountVM.wCompNo = IOUTranResult.wCompNo;
                    UcAmountVM.wCurrCode = IOUTranResult.wCurrCode;
                    UcAmountVM.wFxRate = IOUTranResult.wFxRate ?? 1;

                    UcAgentCdVM.wIsEnabled = false;
                    IsEnableRefNo = false;
                    UcCustomerVM.wIsEnabled = false;

                    // 唔係同一更唔可以改金額
                    bool _isSameDateShift = IOUTranResult.wCageCodeIn == LoginInfo.wCageCodeIn && IOUTranResult.wDate == LoginInfo.wInputDate && LoginInfo.wInputShift.First() == IOUTranResult.wShift;
                    if (!_isSameDateShift || IOUTranResult.wIsVoid == 'Y' || IOUTranResult.wTotSetAmt != 0) {
                        UcAmountVM.IsReadOnlywFxRate = UcAmountVM.IsReadOnlywAmount = true;
                        UcAmountVM.IsEnabledwCurrCode = false;
                        IsEnableTranType = IsEnableIOUType = IsEnabledConditionType = IsEnabledReturnType = false;
                        UcAgentRollCdVM.wIsEnabled = false;
                        IsEnabledBPlayRefNo = IsEnabledFBPlayRefNo = false;
                        IsRateTypeEnable = false;
                    }

                    if (IOUTranResult.wCompNo != LoginInfo.wCompNo) {
                        Set_CommandEnable(CommandLst.SaveCommand, false);
                        Set_CommandEnable(CommandLst.DelCommand, false);
                        Set_CommandEnable(CommandLst.SMSCommand, false);
                        Set_CommandEnable(CommandLst.PrintCommand, false);
                        IsEnableBtnReturn = false;
                    }

                    //Return Records
                    if (IOUTranResult.wTranType == "SR" || IOUTranResult.wTranType == "IR" || IOUTranResult.wTranType == "CIR") {
                        IsEnableTranType = false;
                        IsEnableIOUType = false;
                        IsVisBtnReturn = Visibility.Collapsed;
                        //btnSave.IsEnabled = btnDelete.IsEnabled = btnSaveAndPrint.IsEnabled = false;
                        //numAmount.Maximum = (double)(((_data.wPendingAmount ?? 0) + _data.wAmount) / AcsUtils.AmtBase());
                        //***未加 *** ucAmount.numAmount.Maximum = (double)(((IOUTranResult.wPendingAmount ?? 0) + IOUTranResult.wAmount) / Utils.AmtBase());
                        //cbTranType.ItemsSource = new IOUTranTypeLst();
                        string _tranType = IOUTranResult.wTranType;
                        TranTypeOptList = new ObservableCollection<Option>(IOUTranTypeLst.Options_IOU);
                        foreach (var _typeItem in TranTypeOptList) {
                            if (_typeItem.Key == IOUTranResult.wTranType) {
                                SelectTranTypeItem = _typeItem;
                            }
                        }

                        IsVisReturnRecords = Visibility.Collapsed;
                        IsVisPendingAmount = Visibility.Collapsed;
                        IsVisRtnIOUPenalty = (IOUTranResult.wPenaltyRtnAmount ?? 0) == 0 ? Visibility.Collapsed : Visibility.Visible;
                        //ValueToLabel _convertor = new ValueToLabel();
                        //txtAmount.Text = (string)_convertor.Convert(Lang.IOUReturn10k, null, null, null);
                        UcAmountVM.wTxtAmount = Lang.txtIOUReturn_10K;
                        UcAmountVM.wTxtAmountHKD = "HKD " + Lang.txtIOUReturn_10K;
                        IsVisReturnAndOrgDate = Visibility.Visible;

                        IsVisReturnType = Visibility.Visible;
                        Set_CommandEnable(CommandLst.DelCommand, true, false);
                        //btnPrint.Visibility = Visibility.Collapsed; //Edit by Jacky 22-08-14

                        if (IOUTranResult.wIsVoid == 'Y') {
                            Set_CommandEnable(CommandLst.DelCommand, false);
                        }
                    } else {//Marker Records
                        //cbTranType.IsEnabled = (_data.wTotSetAmt ?? 0) == 0;
                        IsVisBtnReturn = Visibility.Visible;

                        //**此舊代碼不用，因為下面已經Hidden,btnDelete.IsEnabled = (IOUTranResult.wTotSetAmt ?? 0) == 0;
                        Set_CommandEnable(CommandLst.DelCommand, false);
                        IsVisReturnType = Visibility.Collapsed;
                        IsVisMarkerDate = Visibility.Visible;
                    }//end Return Records

                    //LoadIOUBonus
                    LoadIOUBonus(IOUTranResult.wRefNo);

                    //LoadCapitalTranFreezeDtl
                    LoadCapitalTranFreezeDtl(IOUTranResult.wRefNo, IOUTranResult.wIOUType);

                    if (string.IsNullOrEmpty(IOUTranResult.wRateType.ToString())) {
                        RateType = 'D';//如果為空，默認為即日Rate，正常是不會出現這種情況的
                    } else {
                        RateType = IOUTranResult.wRateType;
                    }
                }//end edit record

                // Done已經處理，改為前面加上IOUTranResult (舊代碼 spMarker.DataContext = ddsIOUTran.DataView.CurrentItem)
                UcAgentCdVM.wAgentCodeIn = IOUTranResult.wAgentCodeIn;
                UcCustomerVM.wCustomerRID = IOUTranResult.wCustomerRowID;

                if (!pIsInit || !string.IsNullOrEmpty(IOUTranResult.wAgentCodeInRoll))
                    UcAgentRollCdVM.wAgentCodeIn = IOUTranResult.wAgentCodeInRoll;
                //if (!IsPageActionNew) {
                //    UcCustomerVM.wIsEnabled = false;
                //    UcCustomerVM.IsPopup = false;
                //}
                // UcCustomerVM.wAgentCodeIn = IOUTranResult.wAgentCodeIn;
                // UcCustomerVM.wCustCName = IOUTranResult.wBorrower;
                if (IOUTranResult.wStatus == 'C') {
                    IsEnableBtnReturn = false;
                }
                //**tpTime頁面已經隱藏，不用 tpTime.Value = ((vwIOUTran)ddsIOUTran.DataView.CurrentItem).wDate;
                //set IsEnabled

                UcAmountVM.wAmount = IOUTranResult.wAmount ?? 0;//Func.GetValueByBase(IOUTranResult.wAmount);
                UcAmountVM.IsReadOnlywFxRate = true;
                if (!(IOUTranResult.wCurrCode == LoginInfo.wCurrCode && PageType != IOUType.CH && IOUTranResult.wCurrCode == "HKD" && LoginInfo.wCurrCode == LoginInfo.wCurrCodeAvailable)) {
                    UcAmountVM.wCurrCode = IOUTranResult.wCurrCode;
                    //要Check一下這個EnableHKD是什麼 ucAmount.EnableHKD = true;
                    UcAmountVM.IsReadOnlywFxRate = false;
                }
                if (IOUTranResult.wStatus == 'C') {
                    UcAmountVM.IsReadOnlywAmount = true;
                    IsRateTypeEnable = false;
                }

                /***LoadData***/
                //還款記錄
                LoadIOUReturnRecords();

                if (IsPageActionNew)
                    LoadIOUCreditSummary();

                //M息
                LoadIOUPenalty();
                UcAgentCdVM.wAgentCodeText = Lang.txtIOUAgent;
                UcAgentRollCdVM.wAgentCodeText = Lang.wAgentCodeInRoll;
                if (!IsPageActionNew)
                    UcCustomerVM.wIsEnabled = false;

                if (LoginInfo.wCompLocationGrp == "mac01" && IOUTranResult.wCompLocationGrp != "mac01") {
                    IsVisSettleDate = Visibility.Visible;
                    IsEnabledRealDate = false;
                }

                // IsBusy = true;

                if ((LoginInfo.wInputDate == IOUTranResult.wDate &&
                    LoginInfo.wInputShift == IOUTranResult.wShift.ToString()) && (IOUTranResult.wLastSettleDate == null) &&
                    IOUTranResult.wTranType.EndsWith("O") == true) {
                    IsEnableTranType = true;
                } else {
                    IsEnableTranType = false;
                }

                //---------------------------------------------------------------------------------------------------------------------------------------------------------
                //For editing the wLineGrp of the record to determine the agent come from suncity or outbound line
                __sunCityline = ((LoginInfo.wExtLineGrp ?? "").Contains('|' + IOUTranResult.wLineGrp + '|') ? "N" : "Y") ?? "N";

                if (PageType == IOUType.CH) {
                    this.IsVisIOUContractNo = IsVisRelatedIOU = Visibility.Collapsed;
                    if (__isEnableCashContractNo == "Y" && __sunCityline == "Y")
                        this.IsVisCashIOUContractNo = Visibility.Visible;
                    else
                        this.IsVisCashIOUContractNo = Visibility.Collapsed;
                } else {
                    if (__sunCityline == "Y") {
                        this.IsVisCashIOUContractNo = Visibility.Collapsed;
                        this.IsVisIOUContractNo = Visibility.Visible;
                        if (IsPageActionNew) {
                            LoadAgentIOUConctractNo(IOUTranResult.wAgentCodeIn, "IOU", 0, "");
                        } else if (!IsPageActionNew)//edit
                            LoadAgentIOUConctractNo(IOUTranResult.wAgentCodeIn, "IOU", IOUTranResult.RowID, "");
                    } else {
                        this.IsVisIOUContractNo = Visibility.Collapsed;
                    }
                }
            } catch (Exception) {
                throw;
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

        private void OnReladData(MessengerAction pMessage) {
            if (pMessage == MessengerAction.RETURN_REFRESH) {
                LoadData(false);
            }
        }

        private void SaveData(bool isPrint = false) {
            TransferCentreModel pTCM = new Base.Model.TransferCentreModel();
            pTCM.pGUID = TransferGuid;

            TransferModel pTM = new TransferModel();
            pTM.wCustomerRid = UcCustomerVM.wCustomerRID;
            pTM.wDepositor = UcCustomerVM.wCustCName;
            pTM.wIDNo = IOUTranResult.wIDNo;
            pTM.wFuncCd = FunctionCd;
            pTM.TransferDtl = new System.Collections.Generic.List<TransferModelDtl>();
            int _tmpDtlCount = 1;

            //Create

            #region "Create"

            if (IsPageActionNew) {
                //Gen FROM Record
                pTM.TransferDtl.Add(new TransferModelDtl() {
                    TranID = 1,
                    DtlID = _tmpDtlCount,
                    wTranSeq = _tmpDtlCount,
                    wTransferTranType = TransferTranType.FROM,
                    wTransferType = TransferType.IOU,
                    RowID = IOUTranResult.RowID,
                    wAgentCodeIn = UcAgentCdVM.wAgentCodeIn,
                    wType = IOUTranResult.wIOUType,
                    wCompNo = IOUTranResult.wCompNo,
                    wAmount = UcAmountVM.wAmount,
                    wCurrCode = UcAmountVM.wCurrCode,
                    wFxRate = UcAmountVM.wFxRate,
                    wRefNo = IOUTranResult.wRefNo,
                    wRemark = IOUTranResult.wRemark,

                    IOUDtl = new IOUTranDtl() {
                        DtlID = _tmpDtlCount,
                        wReturnType = IOUTranResult.wReturnType,
                        wTranType = IOUTranResult.wTranType,
                        wAgentCodeInRoll = UcAgentRollCdVM.wAgentCodeIn,
                        wCreditDay = IOUTranResult.wCreditDay,
                        wPenaltyRate = IOUTranResult.wPenaltyRate,
                        wBadDebt = IOUTranResult.wBadDebt,
                        wBPlayRefNo = IOUTranResult.wBPlayRefNo,
                        wConditionType = IOUTranResult.wConditionType,
                        wTelbSessionID = IOUTranResult.wTelbSessionID,
                        wTelebetRid = IOUTranResult.wTelebetRid,
                        wTelebetSessionID = IOUTranResult.wTelebetSessionID,
                        wRollSource = IOUTranResult.wRollSource,
                        wIOUContractNo = IOUTranResult.wIOUContractNo,
                        wCashIOUContractNo = IOUTranResult.wCashIOUContractNo,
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
                    wAgentCodeIn = UcAgentRollCdVM.wAgentCodeIn,
                    wType = "",
                    wCompNo = UcCompanyVM.wCompNo,
                    wAmount = UcAmountVM.wAmount,
                    wCurrCode = UcAmountVM.wCurrCode,
                    wFxRate = UcAmountVM.wFxRate,
                    wRefNo = "",
                    wRemark = IOUTranResult.wRemark,
                    wIsOffline = LoginInfo.wIsOffline ? 'Y' : 'N'
                });
            }

            #endregion "Create"

            #region "Update"

            else {
                //Check Amount for send sms
                pTM.pSendSMS = __wAmount != UcAmountVM.wAmount;

                pTM.TransferDtl.Add(new TransferModelDtl() {
                    TranID = 1,
                    DtlID = _tmpDtlCount,
                    wTranSeq = _tmpDtlCount,
                    wTransferTranType = TransferTranType.UPDATE,
                    wTransferType = TransferType.IOU,
                    RowID = IOUTranResult.RowID,
                    wAgentCodeIn = UcAgentCdVM.wAgentCodeIn,
                    wType = IOUTranResult.wIOUType,
                    wCompNo = IOUTranResult.wCompNo,
                    wAmount = UcAmountVM.wAmount,
                    wPenalty = 0,
                    wCurrCode = UcAmountVM.wCurrCode,
                    wFxRate = UcAmountVM.wFxRate,
                    wRefNo = IOUTranResult.wRefNo,
                    wRemark = IOUTranResult.wRemark,

                    IOUDtl = new IOUTranDtl() {
                        DtlID = _tmpDtlCount,
                        wReturnType = IOUTranResult.wReturnType,
                        wTranType = IOUTranResult.wTranType,//IOUTranResult.wTranType
                        wAgentCodeInRoll = UcAgentRollCdVM.wAgentCodeIn,
                        wCreditDay = IOUTranResult.wCreditDay,
                        wPenaltyRate = IOUTranResult.wPenaltyRate,
                        wBadDebt = IOUTranResult.wBadDebt,
                        wBPlayRefNo = IOUTranResult.wBPlayRefNo,
                        wConditionType = IOUTranResult.wConditionType,
                        wTelbSessionID = IOUTranResult.wTelbSessionID,
                        wTelebetRid = IOUTranResult.wTelebetRid,
                        wTelebetSessionID = IOUTranResult.wTelebetSessionID,
                        wIOUContractNo = IOUTranResult.wIOUContractNo,
                        wCashIOUContractNo = IOUTranResult.wCashIOUContractNo,
                        wRateType = RateType,
                        wRollSource = IOUTranResult.wRollSource
                    },
                    wIsOffline = LoginInfo.wIsOffline ? 'Y' : 'N'
                });
            }

            #endregion "Update"

            pTCM.pTM = pTM;
            if (__isOnlyUpdatePhoto && IsPageActionNew) {
                Save_Image(IOUTranResult.wCustomerRowID.ToString(), isPrint);
                Run_CloseCommand();
                return;
            }

            bool _RtnResult = Set_Transfer(ref pTCM, true);

            if (_RtnResult) {
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);

                //sendMessage
                if (LoginInfo.wIsCounter) {
                    Func.SendMoniterMessage(new DualMonDataModel() {
                        wAgentCode = UcAgentCdVM.wAgentCode,
                        wAgentCName = UcAgentCdVM.wAgentCName,
                        wType = "IOU",
                        wTranType = IOUTranResult.wTranType,
                        wAmount = UcAmountVM.wAmount,
                        wTotalAmount = (IOUTranResult.wBorrower == UcAgentCdVM.wAgentCName || __AuthLst.Where(q => q.wCName == IOUTranResult.wBorrower).Any()) ? IOUTranResult.wAgentSelfTotalAmount : null
                    });
                }

                //long _tempRowId = pTCM.TransferCentreResult.Where(x => x.wTranType == IOUTranResult.wTranType).FirstOrDefault().RowID ?? -1;
                long _tempRowId = pTCM.TransferCentreResult.Where(x => x.wTranType == IOUTranResult.wTranType).Select(p => p.RowID).FirstOrDefault() ?? -1;

                if (pTCM.TransferCentreResult != null && pTCM.TransferCentreResult.Count() > 0) {
                    if ((pTCM.TransferCentreResult.Select(s => s.RowID).FirstOrDefault() ?? 0) > 0) {
                        long _rid = pTCM.TransferCentreResult.Select(s => s.wCustomerRID).FirstOrDefault() ?? 0;
                        UcPhotoVM.SaveFile(_rid.ToString(), base.UpdateUserRid ?? 0);
                    }
                }

                if (_tempRowId > 0) {
                    ParamIn.bRowID = _tempRowId;
                    ParamIn.bActionType = ActionType.UPDATE;
                } else {
                    __isOnlyUpdatePhoto = true;
                }

                //OP#19745 加GUID 到LOG (eIVRActionVerifyRequestDtl.wTranGuid)
                if (__isFromIVRAction) {
                    string _iouGuid = pTCM.TransferCentreResult.Any(x => x.wTransferType == "IOU") ? pTCM.pGUID : "";
                    UpdateIVRActionVerifyRequestDtl(_iouGuid);
                }

                if (UcCustomerVM.UcPhotoVM.NewPhoto) {
                    if (!__isOnlyUpdatePhoto) {
                        LoadData(false);
                    }
                    //Save Image
                    string _customerRID = pTCM.TransferCentreResult.Where(x => x.wTranType == IOUTranResult.wTranType).FirstOrDefault().wCustomerRID.ToString();
                    IOUTranResult.wCustomerRowID = pTCM.TransferCentreResult.Where(x => x.wTranType == IOUTranResult.wTranType).FirstOrDefault().wCustomerRID;
                    Save_Image(_customerRID, isPrint);
                } else {
                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                }

                if (isPrint) {
                    //方法裏有close
                    BasePrint(pTCM.TransferCentreResult);
                    //Print(ParamIn.bRowID);
                } else {
                    Run_CloseCommand(_RtnResult);
                }
            }
        }

        private bool Validation() {
            if (IOUTranResult.wCompNo != LoginInfo.wCompNo) {
                ShowMessage(DialogType.Caution, Lang.global_msgInfoCannotEditOtherCompanyData);
                return false;
            }

            return DoValidation(new Dictionary<string, bool>() {
                {string.Format(Lang.global_msgInfoFieldInputMissing,UcAgentCdVM.wAgentCodeText), UcAgentCdVM.wAgentCodeIn==null},
                {string.Format(Lang.global_msgInfoFieldInputMissing,Lang.wBorrower),UcCustomerVM==null||string.IsNullOrEmpty(UcCustomerVM.wCustCName)},
                {string.Format(Lang.global_msgInfoFieldInputMissing, Lang.global_txtRefNo),__isIOURefNo_AutoGen==false&&string.IsNullOrEmpty(IOUTranResult.wRefNo)},
                {string.Format(Lang.global_msgErrFieldCannotBeZero,UcAmountVM.wTxtAmount),UcAmountVM.wAmount==0  },
                {string.Format(Lang.global_msgInfoFieldSelectMissing,Lang.wIOUType) ,string.IsNullOrEmpty(IOUTranResult.wIOUType)},
                {string.Format(Lang.global_msgInfoFieldSelectMissing,Lang.wTranType) ,string.IsNullOrEmpty(IOUTranResult.wTranType)},
                {string.Format(Lang.global_msgInfoFieldSelectMissing,Lang.wCurrCode) ,string.IsNullOrEmpty(UcAmountVM.wCurrCode)},
                {string.Format(Lang.global_msgInfoFieldInputMissing,Lang.txtFromDate) ,IsVisSettleDate== Visibility.Visible&&IOUTranResult.wCheckOutDateTime==null},
                {string.Format(Lang.global_msgInfoFieldInputMissing,Lang.wCreditDay),IOUTranResult.wCreditDay < 0},
                 {string.Format(Lang.global_msgInfoFieldInputMissing,Lang.wPenaltyRate),IOUTranResult.wPenaltyRate < 0},
                {Lang.msgInfoPlsWaitForChecking,__loadingSameRefNo==true}
            });
            /*IOUTranResult.wPenaltyRate
            ucAgent.SelectedAgent == null || string.IsNullOrEmpty(tbBorrower.Text.Trim()) ||
                   (__isIOURefNo_AutoGen == false && string.IsNullOrEmpty(tbRefNo.Text)) ||
                   (ucAmount.numAmount.Value == 0 && numPenaltyRtnAmount.Value == 0) || cbIOUType.SelectedItem == null ||
                   cbTranType.SelectedItem == null || ucAmount.cbCurrCode.SelectedItem == null || (spSettleDate.Visibility == Visibility.Visible && dpRealDate.SelectedDate == null)*/
            //if (UcAmountVM.wAmount == 0) {
            //    ShowMessage(DialogType.Caution, Lang.global_msgErrCannotBeZero);
            //    return false;
            //}
        }

        private void ProcessSMS() {
            List<Share.Models.SMS.SetSMSModel> smsModelList = new List<Share.Models.SMS.SetSMSModel>();

            Share.Models.SMS.SetSMSModel _smsModel = new Share.Models.SMS.SetSMSModel();
            _smsModel.wAgentCodeIn = IOUTranResult.wAgentCodeIn;
            _smsModel.RowID = IOUTranResult.RowID;
            _smsModel.SMSType = SMSTemplateType.SMS_IOU;
            _smsModel.MainCompNo = LoginInfo.wCompMainNo;
            _smsModel.ActionType = 'I';
            smsModelList.Add(_smsModel);
            BaseSetSMS(smsModelList);
        }

        private void Save_Image(string pCustomerRID, bool pIsPrint) {
            if (UcCustomerVM.UcPhotoVM.SaveFile(pCustomerRID)) {
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                //if (pIsPrint) {
                //    if (IOUTranResult.RowID > 0) {
                //        Print(IOUTranResult.RowID);
                //    }
                //} else {
                //    Run_CloseCommand();
                //}
            }
        }

        //IOU/CH不同時，頁面有些部分要隱藏/顯示，舊代碼OnNavigatedTo
        private void InitPage() {
            //to load the system setting from mSystem table
            //IS_ENABLE_CASHCONTRACTNO
            //IS_ENABLE_PRINT_CASHCONTRACTNO
            __isEnableCashContractNo = SysInfo.GetLoginInfoSysParam("IS_ENABLE_CASHCONTRACTNO");
            __isEnableCashPrintContractNo = SysInfo.GetLoginInfoSysParam("IS_ENABLE_PRINT_CASHCONTRACTNO");
            Set_CommandEnable(CommandLst.DelCommand, true, false);
            Set_CommandEnable(CommandLst.SaveCommand, true, false);
            Set_CommandEnable(CommandLst.SavePrintCommand, true, false);
            //個人借貸
            if (__pageType == IOUType.CH) { //__type == "C"
                SetDtlTitleName(Lang.typeMARKERDTL_C_Core);
                IsVisAgentRoll = Visibility.Collapsed;
                IsVisElite = Visibility.Collapsed;

                //spConditionType.Visibility = Visibility.Collapsed;
                //cbConditionType.Visibility = Visibility.Collapsed;
                //以上兩個= IsVisHiddenIsCHType
                IsVisibleMarkerBorrower = false;
                IsEnableTranType = false;
                if (IOUTranResult != null) {
                    IOUTranResult.wTranType = "IO";
                }
                /**背景顏色未處理 gHeader.Background = new SolidColorBrush(Colors.Cyan);**/
                IsVisIOUContractNo = Visibility.Collapsed;
                if (__isEnableCashContractNo == "Y") {
                    IsVisCashIOUContractNo = Visibility.Visible;
                }
            } else { //一般借貸
                SetDtlTitleName(Lang.typeMARKERDTL_Core);
                IsVisUcRelatedIOU = Visibility.Visible;
                IsVisElite = (LoginInfo.wIsEnabledElite) ? Visibility.Visible : Visibility.Collapsed;
                IsVisCashIOUContractNo = Visibility.Collapsed;
                IsVisIOUContractNo = Visibility.Visible;
            }
            if (LoginInfo.wCompLocationGrp != "mac01") {
                IsVisSettleDate = Visibility.Visible;
            }
        }

        private void SetCompControlVisibility(bool pIsActionNew) {
            // ***此段代碼未加上，因UcAgent沒有CanReadSCard, ucAgent.CanReadSCard = AcsUtils.GetLoginInfoCtrlParam("IS_SHOW_AGENT_CARD") == "Y";
            __isIOURefNo_AutoGen = (SysInfo.GetLoginInfoCtrlParam("IS_AUTOGEN_IOU_REFNO" +
                                        ((LoginInfo.wExtLineGrp ?? "").Contains('|' + LoginInfo.wLineGrp + '|') ? '_' + LoginInfo.wLineGrp : "")) ?? "N") == "Y";
            if (pIsActionNew) {
                IsReadOnlyRefNo = __isIOURefNo_AutoGen;
                IsVisData = Visibility.Collapsed;
                Set_CommandEnable(CommandLst.DelCommand, false);
                Set_CommandEnable(CommandLst.PrintCommand, false);
                Set_CommandEnable(CommandLst.SMSCommand, false);
                UcAmountVM.IsEnabledwCurrCode = true;
            }
        }

        private async void LoadAgentIOUConctractNo(string pAgentCodeIn, string pIOUType, long pRowID, string pActionType = "") {
            GetAgentIOUContractNoListRt _rt = new GetAgentIOUContractNoListRt() {
                pAgentCodeIn = pAgentCodeIn,
                pIOUType = pIOUType,
                pRowID = pRowID,
                pAction = pActionType
            };
            GetAgentIOUContractNoListRp _rp = await _repository.GetAgentIOUContractNoList(_rt);
            if (_rp.msg == "OK") {
                if (_rp.wRecordCount > 0) {
                    AgentConTractNoLstResult = new ObservableCollection<GetAgentIOUContractNoListResult>(_rp.wLst);
                } else {
                    AgentConTractNoLstResult = new ObservableCollection<GetAgentIOUContractNoListResult>();
                }
            } else {//end _rp.msg=="OK"
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rp.msg);
            }
            if (IOUTranResult.wIOUType == "IOU") {
                SelectedAgentIOUContractNo = IOUTranResult.wIOUContractNo;
            }
        }

        //舊版: ddsIOUTranReturn.GetVwIOUTranByCage
        // <dds:Parameter ParameterName="CageCodeIn" Value="" /> <dds:Parameter ParameterName="TranType" Value="R" />
        private async void LoadIOUReturnRecords() {
            //Only for test
            IOUTranReturnLstResult = new ObservableCollection<GetIOUTran_Return_MarkerDtlResult>();
            if (IOUTranResult != null) {
                if (!string.IsNullOrEmpty(IOUTranResult.wRefNo)) {
                    GetIOUTran_ReturnRt _rt = new GetIOUTran_ReturnRt() {
                        pRefNo = IOUTranResult.wRefNo,
                        pTranType = "R",
                        pLineGrp = LoginInfo.wLineGrp
                    };
                    GetIOUTran_Return_MarkerDtlRp _rp = await _repository.GetIOUTran_Return_MarkerDtl(_rt);
                    if (_rp.msg == "OK") {
                        IOUTranReturnLstResult = new ObservableCollection<GetIOUTran_Return_MarkerDtlResult>(_rp.wLst);
                        ReturnLstRecordCount = IOUTranReturnLstResult.Count();
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rp.msg);
                    }
                }
            }
        }

        private async void LoadIOUCreditSummary() {
            string _newAgentCodeIn = (UcAgentCdVM.AgentData != null) ? UcAgentCdVM.AgentData.wAgentCodeIn : "";
            if (!string.IsNullOrEmpty(_newAgentCodeIn)) {
                GetIOUCreditSummaryRt _rt = new GetIOUCreditSummaryRt() {
                    pAgentCodeIn = _newAgentCodeIn,
                    pCageCodeIn = LoginInfo.wCageCodeIn,
                    pLocation = LoginInfo.wLocation,
                    pLocationGrp = LoginInfo.wCompLocationGrp,
                    pCurrCode = UcAmountVM.wCurrCode
                };
                GetIOUCreditSummaryRp _rp = await _repository.GetIOUCreditSummary(_rt);
                if (_rp.msg == "OK" && _rp.wLst != null) {
                    _creditSummaryResult = _rp.wLst.ToList().FirstOrDefault();
                } else {
                    _creditSummaryResult = null;
                }

                OnIOUSource_SelectionChangedCommmand();
            }
        }

        //取得M息,編輯的時候才Load, Load後於頁面spIOUPenalty顯示出來(公司下一行)
        private async void LoadIOUPenalty() {
            string _rollAgentCodeIn = "";
            long? _iouRid = null;
            long? _penaltyRid = null;
            string _outstandOnly = "Y";
            IsVisIOUPenalty = Visibility.Collapsed;
            if (!IsPageActionNew && IOUTranResult != null) {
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
                            pMtype = "IOU",
                            pLocation = string.Empty
                        };
                        GetIOUPenalty_Grp_FirstRow_MarkerRp _rp = await _repository.GetIOUPenalty_Grp_FirstRow(_rt);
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
                                    }
                                    IsVisIOUPenalty = Visibility.Visible;
                                    if (_agentIOUPenalty.wOutstandAmt > 0 && SysInfo.GetLoginInfoCtrlParam("IS_ENABLE_CAGERTN_IOUPENALTY") == "Y") {
                                        IsEnableBtnReturn = true;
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

        private async void LoadIOUBonus(string pRefNo) {
            GetIOUBonusStatusRt _rt = new GetIOUBonusStatusRt() {
                pRefNo = pRefNo
            };
            GetIOUBonusStatusRp _rp = await _repository.GetIOUBonusStatus(_rt);
            if (_rp.msg == "OK") {
                if (_rp.wRecordCount > 0 && IOUTranResult.wTranType.EndsWith("O") && IOUTranResult.wPenaltyAmount != 0) {
                    IOUBonusResult = _rp.wLst.FirstOrDefault();
                    if (IOUTranResult.wAgentCodeIn == IOUBonusResult.wHoldAgentCodeIn) {
                        TxtIOUFreezeOrReturn = Lang.txtIOUReturn;
                    } else {
                        TxtIOUFreezeOrReturn = Lang.txtIOUMonthlyFreeze;//redmine Coding #340
                    }
                    IsVisFreeze = Visibility.Visible;
                } else {
                    IOUBonusResult = null;
                    IsVisFreeze = Visibility.Collapsed;
                }
            }//end  _rp.msg=="OK"
            else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
            }
        }

        private async void LoadCapitalTranFreezeDtl(string pRefNo, string pIOUType) {
            GetCapitalTranFreezeDtl_Amount_ByRefNoIOUTypeRt _rt = new GetCapitalTranFreezeDtl_Amount_ByRefNoIOUTypeRt() {
                pRefNo = pRefNo,
                pIOUType = pIOUType
            };
            GetCapitalTranFreezeDtl_Amount_ByRefNoIOUTypeRp _rp = await _repository.GetCapitalTranFreezeDtl_Amount_ByRefNoIOUType(_rt);
            if (_rp.msg == "OK") {
                if (_rp.wRecordCount > 0) {
                    FreezeDtlAmountResult = _rp.wLst.FirstOrDefault();
                } else {
                    FreezeDtlAmountResult = new GetCapitalTranFreezeDtl_Amount_ByRefNoIOUTypeResult() { wRemainFreezeAmount = 0 };
                }

                if (FreezeDtlAmountResult.wRemainFreezeAmount == 0) {
                    IsVisFreezeIOUAmount = Visibility.Collapsed;
                } else {
                    IsVisFreezeIOUAmount = Visibility.Visible;
                }
            } else {//end _rp.msg=="OK"
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
            }
        }

        private void _UcAgentCdVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "AgentData") {
                if (_UcAgentCdVM.AgentData != null && IsPageActionNew) {
                    CheckAgentCreditExpireDay();
                }
                //
                if (_UcAgentCdVM.AgentData != null && _UcAgentCdVM.AgentData.wAgentCodeIn != __lastLoadSelectedAgentCodeIn) {
                    __lastLoadSelectedAgentCodeIn = _UcAgentCdVM.AgentData.wAgentCodeIn;
                    UcAgentRollCdVM.wAgentCodeIn = _UcAgentCdVM.AgentData.wAgentCodeIn;
                    LoadSelectedAgentOtherData();
                } else {
                    UcAgentRollCdVM.wAgentCodeIn = null;
                }
            }
        }

        private void _UcCustomerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "CustomerDataFullLst") {
                if (IOUTranResult != null) {
                    UcCustomerVM.wCustCName = IOUTranResult.wBorrower;
                    if (!IsPageActionNew) {
                        UcCustomerVM.wIsEnabled = false;
                        // UcCustomerVM.IsPopList = false;
                        UcCustomerVM.IsPopup = false;
                    }
                }
            } else if (e.PropertyName == "wCustCName") {
                if (IsPageActionNew) {
                    IOUTranResult.wBorrower = UcCustomerVM.wCustCName;
                    IOUTranResult.wIDNo = (UcCustomerVM.CustomerData != null) && UcCustomerVM.wCustomerRID != null ? UcCustomerVM.CustomerData.wIDNo : "";
                }
            } else if (e.PropertyName == "wRefRID") {
                UcPhotoVM.wRefRID = UcCustomerVM.wRefRID;
            }
        }

        private async void CheckAgentCreditExpireDay() {
            GetCheckAgentCreditExpiryDateRt _rt = new GetCheckAgentCreditExpiryDateRt() { pAgentCodeIn = UcAgentCdVM.AgentData.wAgentCodeIn };
            GetCheckAgentCreditExpiryDateRp _rp = await _repository.GetCheckAgentCreditExpiryDateAsync(_rt);
            if (_rp.msg == "OK" && _rp.wResult != null) {
                if (_rp.wResult.wIsCreditExpire == "Y") {
                    if (_CheckedAgentCodeIn != UcAgentCdVM.AgentData.wAgentCodeIn || _checked == false) {
                        _CheckedAgentCodeIn = UcAgentCdVM.AgentData.wAgentCodeIn;
                        UcAgentCdVM.wAgentCodeIn = "";
                        _checked = false;
                        ShowMessage(DialogType.Caution, Lang.msgCreditExpire);
                        AuthorizedModel _Authorized = __Authorized;
                        _Authorized = null;
                        Check_ActionCodeProcess("VIEW", null, "AGENTCREDITEXPIRE", _Authorized);
                    }
                }
            }
        }

        //舊版對應 ucAgent_SearchCompleted
        private void LoadSelectedAgentOtherData() {
            if (IOUTranResult != null) {
                if (IsPageActionNew) {
                    //send message
                    if (LoginInfo.wIsCounter) {
                        Func.SendMoniterMessage(new DualMonDataModel() {
                            wAgentCode = _UcAgentCdVM.wAgentCode,
                            wAgentCName = _UcAgentCdVM.wAgentCName,
                            wType = "IOU",
                            wTranType = (IOUTranResult.wTranType ?? "")
                        });
                    }
                }
            }
            string _newAgentCodeIn = (UcAgentCdVM.AgentData != null) ? UcAgentCdVM.AgentData.wAgentCodeIn : "";
            string _newLineGrp = (UcAgentCdVM.AgentData != null) ? UcAgentCdVM.AgentData.wLineGrp : "";
            if (UcAgentCdVM.AgentData != null) {
                IOUTranResult.wLineGrp = _newLineGrp;

                __sunCityline = ((LoginInfo.wExtLineGrp ?? "").Contains('|' + _newLineGrp + '|') ? "N" : "Y") ?? "N";

                //舊版ucCustSearch.setAgentAllCustomerLst(ucAgent.SelectedAgent.wAgentCodeIn);
                if (_newAgentCodeIn != UcCustomerVM.wAgentCodeIn) {
                    UcCustomerVM.wAgentCodeIn = _newAgentCodeIn;
                }

                if (IsPageActionNew) {
                    if (PageType == IOUType.CH && __sunCityline == "Y") {
                        this.IsVisIOUContractNo = Visibility.Collapsed;
                        this.IsVisCashIOUContractNo = Visibility.Visible;
                    } else
                        this.IsVisCashIOUContractNo = Visibility.Collapsed;
                }
            }

            LoadAgentSummary_UpLvInfo(_newAgentCodeIn);
            LoadAuth();
            if (IsPageActionNew) LoadIOUCreditSummary();
            //loadWinLossTran();

            //--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
            __sunCityline = ((LoginInfo.wExtLineGrp ?? "").Contains('|' + _newLineGrp + '|') ? "N" : "Y") ?? "N";

            if (IsPageActionNew) {
                if (UcAgentCdVM.wIsEnabled) {
                    //舊版 tbBorrower.Text = "";
                    UcCustomerVM.wAgentCodeIn = _newAgentCodeIn;
                    UcCustomerVM.wCustCName = "";
                    UcCustomerVM.wIsEnabled = true;
                }
                //spCustomerPhoto.DataContext = __newCustomerPhoto;
                if (PageType != IOUType.CH) {
                    if (__sunCityline == "Y") {
                        this.IsVisIOUContractNo = Visibility.Visible;
                        LoadAgentIOUConctractNo(_newAgentCodeIn, "IOU", 0, "");
                    } else
                        this.IsVisIOUContractNo = Visibility.Collapsed;
                }
            } else {
                //舊版ucCustSearch.tbCustCNameSearch.IsEnabled = false;
                //舊版 ucCustSearch.lbPreviousBorrowers.IsEnabled = false;
                UcCustomerVM.wIsEnabled = false;
                // UcCustomerVM.IsPopList = false;
                UcCustomerVM.IsPopup = false;
            }
        }

        private async void LoadAgentSummary_UpLvInfo(string pAgentCodeIn) {
            GetAgentSummary_UpLvInfoRt _rt = new GetAgentSummary_UpLvInfoRt() {
                bCageCodeIn = LoginInfo.wCageCodeIn,
                pAgentCodeIn = pAgentCodeIn,
                pShow2ndShareIOU = "N"
            };
            GetAgentSummary_UpLvInfoRp _rp = await _repository.GetAgentSummary_UpLvInfo(_rt);
            if (_rp.msg == "OK") {
                AgentCreditLstResult = new ObservableCollection<AgentCreditModel>();
                if (_rp.wRecordCount > 0) {
                    GetAgentSummary_UpLvInfoResult _agentCreditTmp = _rp.wLst.Where(q => q.wAgentCodeIn == pAgentCodeIn && q.wGroupType == "UP").FirstOrDefault();
                    if (_agentCreditTmp != null) {
                        bool _IsIncludeSpecialIOU = false;
                        decimal _totCredit = (decimal)_agentCreditTmp.wMthInterestAmtGroup + _agentCreditTmp.wCreditCapitalAmtGroup + (decimal)_agentCreditTmp.wCapitalAmtGroup +
                                          _agentCreditTmp.wCreditAmtGroup + _agentCreditTmp.wMasterCasinoCreditAmtGroup;
                        decimal _totDebit = _agentCreditTmp.wOutStandAmt ?? 0 +
                                            ((_IsIncludeSpecialIOU == true) ? (decimal)((_agentCreditTmp.wSIOUOutstandingAmtYellow ?? 0) + (_agentCreditTmp.wSIOUOutstandingAmtForeign ?? 0)) : 0);
                        //1
                        AgentCreditLstResult.Add(new AgentCreditModel() {
                            wDesc = Lang.wMthInterestAmt,
                            wCreditAmt = (decimal)_agentCreditTmp.wMthInterestAmtGroup,
                            wOsIOUAmt = 0,
                            wCreditRemain = 0
                        });
                        //2 Popup
                        AgentCreditLstResult.Add(new AgentCreditModel() {
                            wDesc = Lang.wCapitalAmt,
                            wCreditAmt = (decimal)_agentCreditTmp.wCapitalAmtGroup,
                            wOsIOUAmt = 0,
                            wCreditRemain = 0,
                            wURemark = "",
                            wColor = "BLUE",
                            PopUpType = AgentCreditPopUpType.CAPITAL
                        });
                        //3
                        AgentCreditLstResult.Add(new AgentCreditModel() {
                            wDesc = Lang.wCreditCapitalAmt,
                            wCreditAmt = (_agentCreditTmp == null) ? 0 : _agentCreditTmp.wCreditCapitalAmtGroup,
                            wOsIOUAmt = 0,
                            wCreditRemain = 0,
                            //wURemark = (_agentCreditTmp.wURemark.Contains("CIOU")) ? "CIOU" : "BLUE",   舊版本也是用BLUE，這個是不正確的
                            wURemark = (_agentCreditTmp.wURemark.Contains("CIOU")) ? "CIOU" : "",
                            wColor = string.Empty,
                            PopUpType = AgentCreditPopUpType.NONE
                        });
                        //4 Popup
                        AgentCreditLstResult.Add(new AgentCreditModel() {
                            wDesc = Lang.txtCredit + " (" + Lang.global_txtTenk + ")",
                            wCreditAmt = (_agentCreditTmp == null) ? 0 : _agentCreditTmp.wCreditAmtGroup,
                            wOsIOUAmt = 0,
                            wCreditRemain = 0,
                            wURemark = string.Empty,
                            wColor = "BLUE",
                            PopUpType = AgentCreditPopUpType.CREDIT
                        });
                        //5
                        AgentCreditLstResult.Add(new AgentCreditModel() {
                            wDesc = Lang.wMasterCasinoCreditAmt,
                            wCreditAmt = (_agentCreditTmp == null) ? 0 : _agentCreditTmp.wMasterCasinoCreditAmtGroup,
                            wOsIOUAmt = 0,
                            wCreditRemain = 0,
                            wURemark = string.Empty,
                            wColor = string.Empty,
                            PopUpType = AgentCreditPopUpType.NONE
                        });
                        //6
                        AgentCreditLstResult.Add(new AgentCreditModel() {
                            wDesc = Lang.txtFreezeAmt10K,
                            wCreditAmt = 0,
                            wOsIOUAmt = (decimal)_agentCreditTmp.wFreezeAmount,
                            wCreditRemain = 0,
                            wURemark = string.Empty,
                            wColor = string.Empty,
                            PopUpType = AgentCreditPopUpType.NONE
                        });
                        //7
                        AgentCreditLstResult.Add(new AgentCreditModel() {
                            wDesc = string.Empty,
                            wCreditAmt = (_agentCreditTmp == null) ? 0 : _totCredit,
                            wOsIOUAmt = _totDebit,
                            wCreditRemain = _totCredit - _totDebit + (decimal)_agentCreditTmp.wFreezeAmount,
                            wURemark = (_agentCreditTmp.wURemark.Contains("PAUSE")) ? "PAUSE" : "",
                            wColor = string.Empty,
                            PopUpType = AgentCreditPopUpType.NONE
                        });
                    }

                    LoadAgentChipSummary_AmountByCurrCode();
                }
                //AgentCreditLstResult = _agentCreditLstResult;
            } else { //end _rp.msg =="OK"
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
            }
        }

        private async void LoadAuth() {
            GetAgentAuthByCodeInRt _rt = new GetAgentAuthByCodeInRt() { pAgentCodeIn = UcAgentCdVM.wAgentCodeIn, pType = "IOU" };
            GetAgentAuthByCodeInRp _rp = await _repository.GetAgentAuthByCodeIn(_rt);
            if (_rp.msg == "OK" && _rp.wRecordCount > 0) {
                __AuthLst = _rp.wLst.ToList();
            }
        }

        private void EliteData() {
        }

        //修改寬限天數，息率是否ReadOnly
        private void OnEditCreditDayRateCommand() {
            IsEnableCreditDayRate = !IsEnableCreditDayRate;
        }

        private void OnRefNo_LostFocusCommmand(TextBox tb) {
            if (__isIOURefNo_AutoGen == true) return;

            if (!string.IsNullOrEmpty(tb.Text)) {
                System.Text.RegularExpressions.Regex r = new System.Text.RegularExpressions.Regex("^[a-zA-Z0-9]*$");
                if (r.IsMatch(tb.Text)) {
                    tb.Text = tb.Text.ToUpper();
                    LoadSameRefNo(tb.Text, IOUTranResult.RowID, tb);
                } else {
                    ShowMessage(DialogType.Information, "Lang.msgInfoRefNoOnlyAlphaNumeric");
                    tb.Text = string.Empty;
                    tb.Focus();
                }
            }
        }

        private async void OnBPlayRefNo_LostFocusCommmand(TextBox tb) {
            tb.Text = tb.Text.ToUpper();
            if (!string.IsNullOrEmpty(tb.Text) && __prevBPlayRefNo != tb.Text) {
                IOUTranResult.wFBPlayRefNo = "";
                __prevFBPlayRefNo = "";

                CheckBindingBPlayRefNoResultCollectionRp _rp = await _repository.CheckBindingBPlayRefNo(tb.Text, "I");
                string _bindRefNo = "";
                if (_rp.msg == "OK") {
                    List<CheckBindingBPlayRefNoResult> _dtlList = _rp.wLst.ToList();
                    if (_dtlList.Where(q => q.wAlreadyBind == "Y").Count() > 0) {
                        foreach (CheckBindingBPlayRefNoResult _rec in _dtlList.Where(q => q.wAlreadyBind == "Y").ToList()) {
                            _bindRefNo += _rec.wRefNo + ", ";
                        }
                        tb.Text = ""; //Clean when Already Bind
                        tb.Focus();
                        ShowMessage(DialogType.Information, Lang.txtOperateNoAlreadyBind + ": " + _bindRefNo);
                    } else {
                        if (_dtlList.Where(q => q.wAlreadyBind == "").Count() > 0) {
                            CheckBindingBPlayRefNoResult _rec = _dtlList.Where(q => q.wAlreadyBind == "").OrderByDescending(q => q.wBpSeqNo).Take(1).FirstOrDefault();
                            // ucAmount.numAmount.Value = Convert.ToDouble(_rec.wBpCapitalHKD);
                            if (IsPageActionNew) {
                                UcAmountVM.wAmount = Convert.ToDecimal(_rec.wBpCapitalHKD) * Utils.AmtBase();
                            }
                            __prevBPlayRefNo = tb.Text;
                        } else {
                            tb.Text = "";
                            tb.Focus();
                            ShowMessage(DialogType.Information, Lang.txtMsgCannotFind + Lang.txtBPlayRefNo2);
                        }
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }
            }
        }

        private async void LoadSameRefNo(string pRefNo, long pRowID, TextBox tb) {
            GetIOUTran_Count_WithSameRefNoRt _rt = new GetIOUTran_Count_WithSameRefNoRt() {
                pRefNo = pRefNo,
                pRowID = pRowID
            };
            GetIOUTran_Count_WithSameRefNoRp _rp = await _repository.GetIOUTran_Count_WithSameRefNo(_rt);
            if (_rp.msg == "OK") {
                //舊代碼 btnSaveAndPrint.IsEnabled = btnSave.IsEnabled = lo.Entities.Count() == 0;
                if (_rp.wRecordCount > 0) {
                    ShowMessage(DialogType.Caution, "Lang.msgInfoSameRefNo");
                    tb.Text = "";
                    //此句用不了，改爲 Dispatcher.BeginInvoke(() => { tbRefNo.Focus(); });
                    tb.Focus();
                }
            } else {//end _rp.msg=="OK"
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
            }
        }

        private void OnReturnCommand() {
            if (_IOUTranResult != null) {
                CreatePopup(typeof(MarkerReturnDtlView), "", new ModelBase() {
                    bRowID = IOUTranResult.RowID,
                    bData = IOUTranResult,
                    bFunctionCd = FunctionCd == ViewModelCode.MARKERLST ? ViewModelCode.MARKERRETURNDTL : ViewModelCode.MARKERRETURNDTL_C,
                    bActionType = ActionType.EDIT
                }
        , true, ActionType.EDIT);
            }
        }

        private void OnDeleteReturnCommand(GetIOUTran_Return_MarkerDtlResult pData) {
            if (pData != null) {
                CreatePopup_TransferAllTran(((GetIOUTran_Return_MarkerDtlResult)pData).wGuid);

                //if (pData.wCompNo != LoginInfo.wCompNo || (pData.wCurrCode != LoginInfo.wCurrCode && LoginInfo.wIsMultCurrCode != "Y")) {
                //    ShowMessage(DialogType.Information, Lang.global_msgInfoCannotEditOtherCompanyData);
                //}
                //else if ((pData.wIsVoid) == 'Y') {
                //    ShowMessage(DialogType.Information, Lang.global_MsgInfoViodedCannotVoid);
                //}
                //else {
                //    if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_MsgAskConfirmDel, MessageBoxButton.OKCancel) == MessageBoxResult.OK) {
                //        Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pData, bActionType = ActionType.DELETE });
                //    }
                //}
            }
        }

        private void DeleteReturnData(GetIOUTran_Return_MarkerDtlResult pData) {
            try {
                TransferCentreModel pTCM = new Base.Model.TransferCentreModel();
                pTCM.pGUID = TransferGuid;

                TransferModel pTM = new TransferModel();
                pTM.wCustomerRid = UcCustomerVM.wCustomerRID;
                pTM.wDepositor = UcCustomerVM.wCustCName;
                pTM.wFuncCd = FunctionCd;
                pTM.TransferDtl = new System.Collections.Generic.List<TransferModelDtl>();
                int _tmpDtlCount = 1;

                #region "Void"

                pTM.TransferDtl.Add(new TransferModelDtl() {
                    TranID = 1,
                    DtlID = _tmpDtlCount,
                    wTranSeq = _tmpDtlCount,
                    wTransferTranType = TransferTranType.VOID,
                    wTransferType = TransferType.IOU,
                    RowID = pData.RowID,
                    wAgentCodeIn = UcAgentCdVM.wAgentCodeIn,
                    wType = IOUTranResult.wIOUType,
                    wCompNo = IOUTranResult.wCompNo,
                    wAmount = pData.wAmount ?? 0,
                    wPenalty = 0,
                    wCurrCode = pData.wCurrCode,
                    wFxRate = UcAmountVM.wFxRate,
                    wRefNo = IOUTranResult.wRefNo,
                    wRemark = IOUTranResult.wRemark + "[" + Lang.txtCancel + IOUTranResult.wCurDateTime.ToString(ConstantString.STR_DATETIME) + Lang.txtReturnIOU + "]",

                    IOUDtl = new IOUTranDtl() {
                        DtlID = _tmpDtlCount,
                        wReturnType = pData.wReturnType,
                        wTranType = "IO"//IOUTranResult.wTranType
                    },
                    wIsOffline = LoginInfo.wIsOffline ? 'Y' : 'N'
                });

                #endregion "Void"

                pTCM.pTM = pTM;
                bool _RtnResult = Set_Transfer(ref pTCM, true);
                if (_RtnResult) {
                    Messenger.Default.Send<MessengerAction>(MessengerAction.RETURN_REFRESH);
                    ShowMessage(DialogType.Information, Lang.global_msgDelSuccess);
                    // Run_CloseCommand();
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, ex.Message);
            }
        }

        private void DeleteData(GetIOUTran_ByRowIDResult pData) {
            try {
                TransferCentreModel pTCM = new Base.Model.TransferCentreModel();
                pTCM.pGUID = TransferGuid;

                TransferModel pTM = new TransferModel();
                pTM.wCustomerRid = UcCustomerVM.wCustomerRID;
                pTM.wDepositor = UcCustomerVM.wCustCName;
                pTM.wIDNo = IOUTranResult.wIDNo;
                pTM.wFuncCd = FunctionCd;
                pTM.TransferDtl = new System.Collections.Generic.List<TransferModelDtl>();
                int _tmpDtlCount = 1;

                #region "Void"

                pTM.TransferDtl.Add(new TransferModelDtl() {
                    TranID = 1,
                    DtlID = _tmpDtlCount,
                    wTranSeq = _tmpDtlCount,
                    wTransferTranType = TransferTranType.VOID,
                    wTransferType = TransferType.IOU,
                    RowID = IOUTranResult.RowID,
                    wAgentCodeIn = UcAgentCdVM.wAgentCodeIn,
                    wType = IOUTranResult.wIOUType,
                    wCompNo = IOUTranResult.wCompNo,
                    wAmount = UcAmountVM.wAmount,
                    wPenalty = 0,
                    wCurrCode = UcAmountVM.wCurrCode,
                    wFxRate = UcAmountVM.wFxRate,
                    wRefNo = IOUTranResult.wRefNo,
                    wRemark = IOUTranResult.wRemark + "[" + Lang.txtCancel + IOUTranResult.wCurDateTime.ToString(ConstantString.STR_DATETIME) + (IOUTranResult.wTranType.Last() == 'R' ? Lang.txtReturnIOU : Lang.txtGrpMarker) + "]",

                    IOUDtl = new IOUTranDtl() {
                        DtlID = _tmpDtlCount,
                        wReturnType = IOUTranResult.wReturnType,
                        wTranType = "IO"//IOUTranResult.wTranType
                    },
                    wIsOffline = LoginInfo.wIsOffline ? 'Y' : 'N'
                });

                #endregion "Void"

                pTCM.pTM = pTM;
                bool _RtnResult = Set_Transfer(ref pTCM, true);
                if (_RtnResult) {
                    ShowMessage(DialogType.Information, Lang.global_msgDelSuccess);
                    Run_CloseCommand();
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, ex.Message);
            }
        }

        private void OnConditionType_SelectionChangedCommmand() {
            if (IsPageActionNew) {
                if (IOUTranResult != null && !string.IsNullOrEmpty(IOUTranResult.wConditionType) && (IOUTranResult.wConditionType ?? "").Length >= 2) {
                    int _day = -1;

                    if (int.TryParse((IOUTranResult.wConditionType.Substring(0, 2)), out _day)) {
                        IOUTranResult.wCreditDay = _day;
                    } else
                        OnIOUSource_SelectionChangedCommmand();
                }
            }
        }

        private void OnTranType_SelectionChangedCommmand() {
            IsVisHiddenIOUSource = Visibility.Visible;
            IOUSourceOptList = new ObservableCollection<RollSourceModel>(RollSource.Options_RollSource);
            if (IsPageActionNew) IOUTranResult.wRollSource = "CAPITAL";

            //if (IOUTranResult.wTranType == "SO" || IOUTranResult.wTranType == "SR") {
            //    IsVisHiddenIOUSource = Visibility.Visible;
            //    IOUSourceOptList = new ObservableCollection<Option>(IOUSource.Options_SO);
            //    if (IsPageActionNew) IOUTranResult.wRollSource = "CAPITAL";
            //}
            //else if (IOUTranResult.wTranType == "IO" || IOUTranResult.wTranType == "IR") {
            //    IOUSourceOptList = new ObservableCollection<Option>(IOUSource.Options_IO);
            //    IsVisHiddenIOUSource = Visibility.Collapsed;
            //    if (IsPageActionNew) IOUTranResult.wRollSource = "IOU";
            //}
            //else if (IOUTranResult.wTranType == "CIO" || IOUTranResult.wTranType == "CIR") {
            //    IOUSourceOptList = new ObservableCollection<Option>(IOUSource.Options_CIO);
            //    IsVisHiddenIOUSource = Visibility.Collapsed;
            //    if (IsPageActionNew) IOUTranResult.wRollSource = "CIOU";
            //}
            //else {
            //    IsVisHiddenIOUSource = Visibility.Collapsed;
            //    IOUSourceOptList = new ObservableCollection<Option>(IOUSource.Options_Other);
            //    if (IsPageActionNew) IOUTranResult.wRollSource = "";
            //}
        }

        private void OnIOUSource_SelectionChangedCommmand() {
            if (IsPageActionNew) {

                int _wCreditDay = 0;
                decimal _wPenaltyRate = 0;

                if (_creditSummaryResult != null) {
                    _wCreditDay = _creditSummaryResult.wCreditDay;
                    _wPenaltyRate = Convert.ToDecimal(_creditSummaryResult.wPercent);
                }


                if (_wPenaltyRate > 0) {
                    IOUTranResult.wPenaltyRate = _wPenaltyRate;
                }


                //澳門 人民幣,月息優先
                //如果-1 即係搵唔到..要用mCreditDaySet
                if ((LoginInfo.wLocation == "macau" && (UcAmountVM.wCurrCode == "CNY" || IOUTranResult.wRollSource == "MTHINT")) || _wCreditDay == -1) {

                    string _SearchAgentType = "AGENT";

                    if (UcAgentCdVM.AgentFurtherData != null) {
                        if (UcAgentCdVM.AgentFurtherData.wCapitalAmt > 0) {
                            _SearchAgentType = "PARTICIPANT";
                        }
                    }

                    List<mCreditDaySetModel> _mcs = SysInfo.CreditDaySetModelLst.Where(q => q.wLocation == LoginInfo.wLocation
                    && q.wAgentType == _SearchAgentType
                    && q.wCurrCode == UcAmountVM.wCurrCode
                    && q.wRollSource == ""
                    && q.wIsDefault == 'N').ToList();

                    if (IOUTranResult.wRollSource == "MTHINT"
                        //|| IOUTranResult.wRollSource == "MTHINT_M"
                        ) {
                        _mcs = SysInfo.CreditDaySetModelLst.Where(q => q.wLocation == LoginInfo.wLocation
                        && q.wAgentType == _SearchAgentType
                        && q.wCurrCode == UcAmountVM.wCurrCode
                        && q.wRollSource == IOUTranResult.wRollSource
                        && q.wIsDefault == 'N').ToList();
                    }

                    if (_mcs.Count == 0) {
                        _mcs = SysInfo.CreditDaySetModelLst.Where(q => q.wLocation == LoginInfo.wLocation && q.wAgentType == _SearchAgentType && q.wIsDefault == 'Y').ToList();
                    }

                    IOUTranResult.wCreditDay = _mcs.Select(s => s.wCreditDay).FirstOrDefault();

                } else if (_wCreditDay > 0) {
                    IOUTranResult.wCreditDay = _wCreditDay;
                } else if (IOUTranResult.wConditionType == "30DAY") {
                    IOUTranResult.wCreditDay = 30;
                } else {
                    IOUTranResult.wCreditDay = 15;
                }


                ////澳門 人民幣,月息優先
                //if (LoginInfo.wLocation == "macau" && (UcAmountVM.wCurrCode == "CNY" || IOUTranResult.wRollSource == "MTHINT")) {
                //    IOUTranResult.wCreditDay = __IOU_CREDIT_DAY_01;
                //}else if (_creditSummaryResult != null) {
                //    IOUTranResult.wCreditDay = _creditSummaryResult.wCreditDay;
                //    IOUTranResult.wPenaltyRate = Convert.ToDecimal(_creditSummaryResult.wPercent);
                //} else if (new string[] { "australia","australia_hkd","korea","vietnam" }.Contains(LoginInfo.wLocation)) {
                //    IOUTranResult.wCreditDay = __IOU_CREDIT_DAY_02;
                //} else if (new string[] { "manila", "philippines" }.Contains(LoginInfo.wLocation)) {
                //    IOUTranResult.wCreditDay = __IOU_CREDIT_DAY_03;
                //}  else if (IOUTranResult.wRollSource == "MTHINT_M") {
                //    IOUTranResult.wCreditDay = 15;
                //} else if (IOUTranResult.wConditionType == "30DAY") {
                //    IOUTranResult.wCreditDay = 30;
                //} else {
                //    IOUTranResult.wCreditDay = 15;
                //}
            }
        }

        private async void OnAgentCreditPopupCommand(AgentCreditModel pData) {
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

        private void OnCentroidPersonCheckCommand() {
            if (!string.IsNullOrEmpty(UcAgentCdVM.wAgentCodeIn)) {
                CreatePopup(typeof(PopupCentroidPersonCheckView), "Pop_CentroidPerson", new CentroidPersonCheckModel() {
                    AgentCodeIn = UcAgentCdVM.wAgentCodeIn,
                    AgentCode = UcAgentCdVM.wAgentCode,
                    AgentName = string.IsNullOrEmpty(UcAgentCdVM.wAgentCName) ? UcAgentCdVM.AgentData.wEName : UcAgentCdVM.wAgentCName,
                    Birthdate = (DateTime)UcAgentCdVM.AgentData.wBirthDate,
                    IDType = UcAgentCdVM.AgentData.wIDType,
                    IDNo = UcAgentCdVM.AgentData.wIDNo,
                    JunketCode = SysInfo.mSysTable.Where(w => w.wItemCode == "CENTROID_JUNKET_CODE").Select(s => s.wValue).FirstOrDefault() ?? ""
                }, true, ActionType.EDIT);
            }
        }

        private void Pop_Page(object pValue) {
            string _pPage = pValue.ToString();
            //string _pValue = (pValue as object[]).Count() > 1 ? (pValue as object[])[1].ToString() : "";
            //object _pRecord = (pValue as object[]).Count() > 2 ? (pValue as object[])[2] : null;

            Share.Helper.Converters.Amount10kConvertor __converter_10K = new Share.Helper.Converters.Amount10kConvertor();

            #region Define GridViewColumn

            var _GridView = new GridView();

            // Text
            GridViewColumn _Col_wCurrCode = new GridViewColumn { Header = Lang.global_txtCurrCode, DisplayMemberBinding = new Binding("wCurrCode") { Converter = new OptionConverter(), ConverterParameter = Share.Global.OptionLst.CurrCodeLst.Options } };
            GridViewColumn _Col_wToCurrCode = new GridViewColumn { Header = Lang.global_txtCurrCode, DisplayMemberBinding = new Binding("wCurrCode") { Converter = new OptionConverter(), ConverterParameter = Share.Global.OptionLst.CurrCodeLst.Options } };

            // Amount

            GridViewColumn _Col_wCapitalAmt = new GridViewColumn { Header = Lang.txtShowShareCredit, DisplayMemberBinding = new Binding("wCapitalAmt") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wForeignCapitalAmt = new GridViewColumn { Header = Lang.wForeignCapitalAmt, DisplayMemberBinding = new Binding("wForeignCapitalAmt") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wCapitalAmtHKD = new GridViewColumn { Header = Lang.wCapitalAmtHKD, DisplayMemberBinding = new Binding("wCapitalAmtHKD") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wCreditAmt = new GridViewColumn { Header = Lang.txtCreditAmt, DisplayMemberBinding = new Binding("wCreditAmt") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wCreditAmtHKD = new GridViewColumn { Header = Lang.wCreditAmtHKD, DisplayMemberBinding = new Binding("wCreditAmtHKD") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wCreditAmtRatedTo = new GridViewColumn { Header = Lang.wCreditAmtRatedTo, DisplayMemberBinding = new Binding("wCreditAmtRatedTo") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wCapitalAmtRatedTo = new GridViewColumn { Header = Lang.txtCapitalAmtRatedTo10K, DisplayMemberBinding = new Binding("wCapitalAmtRatedTo") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            #endregion Define GridViewColumn

            #region Grid Template

            switch (_pPage) {
                case "CAPITAL":
                    _GridView.Columns.Add(_Col_wCurrCode);
                    _GridView.Columns.Add(_Col_wCapitalAmt);
                    _GridView.Columns.Add(_Col_wForeignCapitalAmt);
                    //_GridView.Columns.Add(_Col_wCapitalAmtHKD);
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
            }

            #endregion Grid Template

            switch (_pPage) {
                case "CAPITAL":

                    #region PopCAPITAL

                    GetAgentCapitalRp _Pop_wCapitalAmtData = _repository.GetAgentCapital(new GetAgentCapitalRt() { pAgentCodeIn = UcAgentCdVM.wAgentCodeIn, pCurrCode = "HKD" });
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

                    GetAgentCredit_AgentSummaryRp _Pop_wCreditAmtData = _repository.GetAgentCredit_AgentSummary(new GetAgentCapitalRt() { pAgentCodeIn = UcAgentCdVM.wAgentCodeIn, pCurrCode = "HKD" });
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
            }
        }

        private void Popup_Page(object pValue) {
            string _pPage = (pValue as object[])[0].ToString();
            string _pValue = (pValue as object[]).Count() > 1 ? (pValue as object[])[1].ToString() : "";
            object _pRecord = (pValue as object[]).Count() > 2 ? (pValue as object[])[2] : null;

            #region Define GridViewColumn

            var _GridView = new GridView();

            GridViewColumn _Col_wRemark = new GridViewColumn { Header = Lang.wRemark, CellTemplate = Application.Current.FindResource("Template_Remark") as DataTemplate };

            // Text
            GridViewColumn _Col_wCurrCode = new GridViewColumn { Header = Lang.global_txtCurrCode, DisplayMemberBinding = new Binding("wCurrCode") { Converter = new OptionConverter(), ConverterParameter = Share.Global.OptionLst.CurrCodeLst.Options } };
            GridViewColumn _Col_wToCurrCode = new GridViewColumn { Header = Lang.global_txtCurrCode, DisplayMemberBinding = new Binding("wToCurrCode") { Converter = new OptionConverter(), ConverterParameter = Share.Global.OptionLst.CurrCodeLst.Options } };
            GridViewColumn _Col_wCompCName = new GridViewColumn { Header = Lang.wComp, DisplayMemberBinding = new Binding("wCompCName") };
            GridViewColumn _Col_wRefNo_Text = new GridViewColumn { Header = Lang.wRefNo, DisplayMemberBinding = new Binding("wRefNo") };
            GridViewColumn _Col_wDepositor = new GridViewColumn { Header = Lang.wDepositor, DisplayMemberBinding = new Binding("wDepositor") };
            GridViewColumn _Col_wUpdByCName = new GridViewColumn { Header = Lang.wUpdBy, DisplayMemberBinding = new Binding("wUpdByCName") };

            //集團
            GridViewColumn _Col_wBAmount = new GridViewColumn { Header = Lang.wBAmount_10k, DisplayMemberBinding = new Binding("wBAmount") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wBChip_Win = new GridViewColumn { Header = Lang.global_txtChipWin, DisplayMemberBinding = new Binding("wBChip_Win") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wBAmountHKD = new GridViewColumn { Header = Lang.txtToHKD, DisplayMemberBinding = new Binding("wBAmountHKD") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wHoldChipAmt = new GridViewColumn { Header = Lang.global_txtHoldChipAmt10K, DisplayMemberBinding = new Binding("wHoldChipAmt") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wHoldChipAmtHKD = new GridViewColumn { Header = Lang.txtToHKD, DisplayMemberBinding = new Binding("wHoldChipAmtHKD") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };

            // Amount

            GridViewColumn _Col_wCapitalAmt = new GridViewColumn { Header = Lang.txtShowShareCredit, DisplayMemberBinding = new Binding("wCapitalAmt") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wForeignCapitalAmt = new GridViewColumn { Header = Lang.wForeignCapitalAmt, DisplayMemberBinding = new Binding("wForeignCapitalAmt") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wCapitalAmtHKD = new GridViewColumn { Header = Lang.wCapitalAmtHKD, DisplayMemberBinding = new Binding("wCapitalAmtHKD") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wCreditAmt = new GridViewColumn { Header = Lang.txtCreditAmt, DisplayMemberBinding = new Binding("wCreditAmt") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wCreditAmtHKD = new GridViewColumn { Header = Lang.wCreditAmtHKD, DisplayMemberBinding = new Binding("wCreditAmtHKD") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wCreditAmtRatedTo = new GridViewColumn { Header = Lang.wCreditAmtRatedTo, DisplayMemberBinding = new Binding("wCreditAmtRatedTo") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wCashChip = new GridViewColumn { Header = Lang.wCashChip_Tenk, DisplayMemberBinding = new Binding("wCashChip") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };

            //DateTime
            GridViewColumn _Col_wCurDateTime = new GridViewColumn { Header = Lang.wCurDateTime, DisplayMemberBinding = new Binding("wCurDateTime") { StringFormat = ConstantString.STR_DATETIME } };
            GridViewColumn _Col_wDate = new GridViewColumn { Header = Lang.global_txtInputDate, DisplayMemberBinding = new Binding("wDate") { StringFormat = ConstantString.STR_DATE } };

            //Type
            GridViewColumn _Col_wTranType_Chip = new GridViewColumn { Header = Lang.wType, DisplayMemberBinding = new Binding("wTranType") { Converter = new OptionConverter(), ConverterParameter = Share.Global.OptionLst.ChipTranTypeLst.Options } };

            #endregion Define GridViewColumn

            #region Grid Template

            switch (_pPage) {
                case "PopCS_CA_ChipTranB":
                    _GridView.Columns.Add(_Col_wCompCName);
                    _GridView.Columns.Add(_Col_wCurrCode);
                    _GridView.Columns.Add(_Col_wBChip_Win);
                    _GridView.Columns.Add(_Col_wBAmount);
                    break;

                case "PopCS_CA_HoldChipAmt":
                    _GridView.Columns.Add(_Col_wCompCName);
                    _GridView.Columns.Add(_Col_wCurrCode);
                    _GridView.Columns.Add(_Col_wHoldChipAmt);
                    break;

                case "PopCS_CA_ChipTranI":
                    _GridView.Columns.Add(_Col_wCompCName);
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
                case "PopCS_CA_ChipTranB":

                    GetAgentSummary_BAmountByCurrCodeRp _PopBAmountByCurrCodeRp =
                        _repository.GetAgentSummary_BAmountByCurrCode(new GetAgentSummary_BAmountByCurrCodeRt() {
                            pAgentCodeIn = UcAgentCdVM.wAgentCodeIn,
                            pYear = _wYear,
                            pMonth = _wMonth,
                            pCompNo = UcCompAllStatusVM.wCompNo,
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
                                pAgentCodeIn = UcAgentCdVM.wAgentCodeIn,
                                pYear = _wYear,
                                pMonth = _wMonth,
                                pCompNo = UcCompAllStatusVM.wCompNo,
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
                        _repository.GetAgentSummary_HoldChipAmtByCurrCode(new GetAgentSummary_HoldChipAmtByCurrCodeRt() {
                            pAgentCodeIn = UcAgentCdVM.wAgentCodeIn,
                            pYear = _wYear,
                            pMonth = _wMonth,
                            pCompNo = UcCompAllStatusVM.wCompNo,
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
                                pAgentCodeIn = UcAgentCdVM.wAgentCodeIn,
                                pYear = _wYear,
                                pMonth = _wMonth,
                                pCompNo = UcCompAllStatusVM.wCompNo,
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
                        _repository.GetChipTran(new GetChipTranRt() {
                            pAgentCodeIn = UcAgentCdVM.wAgentCodeIn,
                            pCompNo = UcCompAllStatusVM.wCompNo,
                            pCurrCode = ((GetAgentChipSummary_AmountByCurrCodeResult)_pRecord).wCurrCode,
                            pType = char.Parse(_pValue),
                            pLocation = UcCompAllStatusVM.wLocation,
                            pIsInternal = "Y",
                            pIsIncForeignGrp = "Y",
                            bPageNum = 1,
                            bPageSize = int.MaxValue,
                            bCageCodeIn = LoginInfo.wCageCodeIn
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

        private void EditData(object pData) {
        }

        private void UploadIDData() {
        }

        private void UploadPassportData() {
        }

        private void UploadPhotoData() {
        }

        private void UploadAppFormData() {
        }

        private void ReturnData() {
        }

        private void SMSData() {
        }

        private void CallFlow() {
            //if (!string.IsNullOrEmpty(IOUTranResult.wBPlayRefNo) && PageActionType == ActionType.INSERT && IsFlow) {
            //    Set_FlowPage(new FlowModel() {
            //        bFunctionCd = FunctionCd,
            //        bFlowCd = FlowCd,
            //        bActionType = ActionType.EDIT,
            //        pBPlayRefNo = IOUTranResult.wBPlayRefNo
            //    });
            //} else
            if (IsFlow) {
                Set_FlowPage(new FlowModel() {
                    bFunctionCd = FunctionCd,
                    bFlowCd = FlowCd,
                    bActionType = ActionType.EDIT,
                    pBPlayRefNo = IOUTranResult.wBPlayRefNo
                }, !(PageActionType == ActionType.INSERT));
            }
        }

        private async void LoadAgentChipSummary_AmountByCurrCode() {
            //InitYearMth();

            UcCompAllStatusVM.wLocation = "";
            GetAgentChipSummary_AmountByCurrCodeRt _rt = new GetAgentChipSummary_AmountByCurrCodeRt() {
                pAgentCodeIn = UcAgentCdVM.wAgentCodeIn,
                //pLocation = "", --2015年7月28日09:26:53
                pLocation = UcCompAllStatusVM.SelectedLocation == null ? "" : UcCompAllStatusVM.SelectedLocation.wLocation,
                //pCompNo = LoginInfo.wCompNo --2015年7月28日09:28:54
                pCompNo = UcCompAllStatusVM.SelectedCompany == null ? 0 : UcCompAllStatusVM.SelectedCompany.wCompNo
            };
            GetAgentChipSummary_AmountByCurrCodeRp _rp = await _repository.GetAgentChipSummary_AmountByCurrCode(_rt);
            if (_rp.msg == "OK") {
                if (_rp.wRecordCount > 0) {
                    AgentChipSummary_AmountByCurrCodeResult = new ObservableCollection<GetAgentChipSummary_AmountByCurrCodeResult>(_rp.wLst);
                } else {
                    if (AgentChipSummary_AmountByCurrCodeResult != null) {
                        AgentChipSummary_AmountByCurrCodeResult.Clear();
                    }
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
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

            _wYear = _array.Substring(0, 4);
            _wMonth = _array.Substring(4, 2);
        }

        #endregion "private functions"

        #region "sms"

        /*
        SMSEngineCore __SMSEngine = null;
        public SMSEngineCore SMSEngine {
            get {
                if (__SMSEngine == null)
                    __SMSEngine = new SMSEngineCore();
                return __SMSEngine;
            }

            private set {
                __SMSEngine = value;
            }
        }

        private async void ProcessSMS() {
            string _templateType = TemplateType.SMS_IOU.ToString();
            string _langType = "zh-TW";
            RecipientType _recipientType = RecipientType.ROLLING_AGENT;
            SMSEbola __SMSEbola = new SMSEbola() {
                Lang = "zh-TW",
                TemplateType = (TemplateType)Enum.Parse(typeof(TemplateType), _templateType),
                RecipientType = _recipientType
            };

            List<mSMSLexL1Info> _Lvl1List = new List<mSMSLexL1Info>();
            List<mSMSLexL2Info> _Lvl2List = new List<mSMSLexL2Info>();
            List<mSMSLexL3Info> _Lvl3List = new List<mSMSLexL3Info>();
            GetSMSLvl1TemplateRp _lvl1Rp = await _repository.GetSMSLvl1Template(_templateType, (int)_recipientType, _langType, 9999, 1);
            if (_lvl1Rp != null) {
                if (_lvl1Rp.wLst != null) {
                    //  Lvl1Template = new ObservableCollection<GetSMSLvl1TemplateResult>(_lvl1Rp.wLst);

                    foreach (GetSMSLvl1TemplateResult _r1 in _lvl1Rp.wLst) {
                        _Lvl1List.Add(_r1.CastWithPropertyNames<mSMSLexL1Info>());
                    }
                }
            }

            GetSMSLvl2TemplateRp _lvl2Rp = await _repository.GetSMSLvl2Template(_templateType, (int)_recipientType, _langType, 9999, 1);
            if (_lvl2Rp != null) {
                if (_lvl2Rp.wLst != null) {
                    // Lvl2Template = new ObservableCollection<GetSMSLvl2TemplateResult>(_lvl2Rp.wLst);

                    foreach (GetSMSLvl2TemplateResult _r2 in _lvl2Rp.wLst) {
                        _Lvl2List.Add(_r2.CastWithPropertyNames<mSMSLexL2Info>());
                    }
                }
            }

            GetSMSLvl3TemplateRp _lvl3Rp = await _repository.GetSMSLvl3Template(_templateType, (int)_recipientType, _langType, 9999, 1);
            if (_lvl3Rp != null) {
                if (_lvl3Rp.wLst != null) {
                    // Lvl3Template = new ObservableCollection<GetSMSLvl3TemplateResult>(_lvl3Rp.wLst);

                    foreach (GetSMSLvl3TemplateResult _r3 in _lvl3Rp.wLst) {
                        _Lvl3List.Add(_r3.CastWithPropertyNames<mSMSLexL3Info>());
                    }
                }
            }

            //SMSEngine.SetRules(_Lvl1List, _Lvl2List, _Lvl3List);

            Dictionary<string, object> _dataSourceList = new Dictionary<string, object>();
            dynamic _spObj = new ExpandoObject();
            _spObj.wName = "GetIOUTran_ByRowID";
            _spObj.wRowID = IOUTranResult.RowID;
            _dataSourceList.Add("vwIOU", _spObj);
            foreach (string _key in _dataSourceList.Keys) {
                // do something with entry.Value or entry.Key

                GetDataTableRp _dRp = null;

                if (_dataSourceList[_key] is string)
                    _dRp = await _repository.GetLastRowDataWithName(_dataSourceList[_key] as string);
                else {
                    _dRp = await _repository.GetDataWithStoredProcedure((_dataSourceList[_key] as dynamic).wName, (_dataSourceList[_key] as dynamic).wRowID);
                }

                if (_dRp != null && _dRp.wData != null) {
                    if (_key == "vwIOU") {
                        IOUModel _data = _dRp.wData.DataTableToList<IOUModel>().FirstOrDefault();
                        if (_data != null) {
                            __SMSEbola.Data.Add(_key, _data);
                        }
                    }
                }

                List<SMSEbola> _SMSList = new List<SMSEbola>();

                __SMSEbola = SMSEngine.SMSEngineProcess(
                    __SMSEbola
                    , _SMSList);
                string _sms = __SMSEbola.L4SmsResult;

                //save to db
            }
        }
         * */

        #endregion "sms"


        //OP#19745 加GUID 到LOG (eIVRActionVerifyRequestDtl.wTranGuid) 
        private async void UpdateIVRActionVerifyRequestDtl(string pIOUGuid) {
            GetIVRActionVerifyRequestDtlByRidRp _rp = await _repository.GetIVRActionVerifyRequestDtlByRid(new GetIVRActionVerifyRequestDtlByRidRt() { pRowID = __IVRActionVerifyRequestDtlRid });
            if (_rp.wRecordCount > 0) {
                List<GetIVRActionVerifyRequestDtlByRidResult> _list = _rp.wLst.ToList();
                _list.ForEach(r => {
                    r.wTranGuid = pIOUGuid;
                    r.RecordState = "U";
                });
                SetIVRActionVerifyRequestDtlRt _setRt = new SetIVRActionVerifyRequestDtlRt() { pData = _list.ToArray() };
                SetIVRActionVerifyRequestDtlRp _setRp = await _repository.SetIVRActionVerifyRequestDtl(_setRt);
                if (_setRp.msg != "OK") {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _setRp.msg);
                }


            }
        }

        //private async void LoadPrintData(long wRowID) {
        //    GetIOUTran_ByRowIDRt _rt = new GetIOUTran_ByRowIDRt() { pRowID = wRowID };
        //    GetIOUTran_ByRowIDRp _rp = await _repository.GetIOUTran_ByRowID(_rt);
        //    if (_rp.msg == "OK") {
        //        IOUTranResult = _rp.wLst;
        //        Print();
        //    } else {
        //        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
        //    }
        //}

        private void _UcAmountVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (IsPageActionNew) {
                switch (e.PropertyName) {
                    case "wCurrCode":
                        if (IsPageActionNew) LoadIOUCreditSummary();
                        break;
                    default:
                        break;
                }
            }
        }
    }
}