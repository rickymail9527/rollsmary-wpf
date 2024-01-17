using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.ComponentModel;
using System.Linq;
using System.Windows;
using System.Windows.Input;
using GalaSoft.MvvmLight.Command;
using GalaSoft.MvvmLight.Messaging;
using RollsMary.Base.Model;
using RollsMary.Base.View.Popup;
using RollsMary.Base.ViewModel.Popup;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.BPlay.BPlayService;
using RollsMary.BPlay.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper.Converters;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;

namespace RollsMary.BPlay.ViewModel {
    public class BPlayDtlViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (UcAgentVM != null) {
                __UcAgentVM.PropertyChanged -= UcAgentVM_PropertyChanged;
                UcAgentVM.Cleanup();
            }
            if (UcCompanyVM != null) {
                UcCompanyVM.Cleanup();
            }

            if (BPlayTranDtlData != null) {
                BPlayTranDtlData.PropertyChanged -= BPlayTranDtlData_PropertyChanged;
            }
            if (BPlayTranRatioData != null) {
                ((INotifyPropertyChanged)BPlayTranRatioData).PropertyChanged -= BPlayDtlViewModel_PropertyChanged;
            }
            if (BPlayTranDtlInOutData != null) {
                ((INotifyPropertyChanged)BPlayTranDtlInOutData).PropertyChanged -= BBPlayTranDtlInOutViewModel_PropertyChanged;
            }
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<BPlayDtlViewModel>(TypeKey);
        }

        private IBPlayRepository __repository;
        private decimal __ChipTTL = 0;
        private bool _isAdminMode = false;
        private string _adminActionCode = "123";
        private bool _afterload_Data = false;
        private bool _afterload_Ratio = false;
        private bool _afterCommRateInit = false;

        public BPlayDtlViewModel(IBPlayRepository pRepository) { __repository = pRepository; }

        public override void Set_ViewModel() {

            FunctionCd = ViewModelCode.BPLAY_DTL;
            ModuleTitle = Lang.global_BPLAY_DTL;
            TitleName = Lang.global_BPLAY_DTL;

            Ext1ActionType = "UPLOAD";
            LabelExt1 = "UPLOAD";
            var uriSource = new Uri(@"/RollsMary.Share;Component/Resources/images/icoUpload.png", UriKind.Relative);
            ImageSourceExt1 = new System.Windows.Media.Imaging.BitmapImage(uriSource);

            base.Set_ViewModel();
        }

        public override void Preload() {

            if (PageActionType == ActionType.NONE) {
                PageActionType = ActionType.INSERT;
            }
            if (ParamIn != null) {
                if (!string.IsNullOrEmpty(ParamIn.bRefNo) && (((BPlayModel)ParamIn).bFlowCd == "TelebetB_V2" || (((BPlayModel)ParamIn).bFlowCd == "SCMv3_BPlay" || ((BPlayModel)ParamIn).bFlowCd == "MTB_BPlay"))) {
                    PageActionType = ActionType.EDIT;
                }

            }

            if (((BPlayModel)ParamIn).bFlowCd == "TelebetB_V2" || (((BPlayModel)ParamIn).bFlowCd == "SCMv3_BPlay" || ((BPlayModel)ParamIn).bFlowCd == "MTB_BPlay")) {
                IsStoreLocalAmtEnabled = false;
            }
            RaisePropertyChanged("RollComboSource");


            if (IsRateTypeEnable)
                RateComboSource = Share.Global.OptionLst.RateTypeOption.Options.ToList();
            else
                RateComboSource = Share.Global.OptionLst.RateTypeOption.Options.Where(x => x.Key == "D").ToList();


            Load_Data();
            Load_Capital_Data();
            Load_IOU_Data();
            Load_Ratio_Data();
            Load_Settle_Data();
            Load_InOut_Data();

            if (!string.IsNullOrEmpty(ParamIn.bAgentCodeIn)) {
                UcAgentVM.wAgentCodeIn = ParamIn.bAgentCodeIn;
            }
            if (((BPlayModel)ParamIn) != null) {
                PitRequestRID = ((BPlayModel)ParamIn).wPitRequestRID;
            }

            base.Preload();
        }

        #region UC

        private UcAgentViewModel __UcAgentVM;
        public UcAgentViewModel UcAgentVM {
            get {
                if (__UcAgentVM == null) {
                    __UcAgentVM = new UcAgentViewModel(this.FunctionCd) { IncludeTerminate = "I" };
                    __UcAgentVM.VisAgentCodeText = System.Windows.Visibility.Collapsed;
                    __UcAgentVM.IncludeTerminate = "I";   // OP#42411
                    __UcAgentVM.PropertyChanged += UcAgentVM_PropertyChanged;
                }
                return __UcAgentVM;
            }
        }

        private UcCompanyViewModel __UcCompanyVM;
        public UcCompanyViewModel UcCompanyVM {
            get {
                if (__UcCompanyVM == null) {
                    __UcCompanyVM = new UcCompanyViewModel() {
                        IsShowLocation = false,
                        IsShowComp = true,
                        IsShowCurrCode = false,
                        IsShowBPlayCompany = false,
                        IsShowAllCompany = false,
                        VisCompText = System.Windows.Visibility.Collapsed,
                        IsBPlayCompany = true,
                        wCompNo = LoginInfo.wCompNo
                    };

                    __UcCompanyVM.PropertyChanged += UcCompanyVM_PropertyChanged;
                }
                return __UcCompanyVM;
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

        private UcPhotoViewModel __UcPhotoVM;
        public UcPhotoViewModel UcPhotoVM {
            get {
                if (__UcPhotoVM == null) {
                    __UcPhotoVM = new UcPhotoViewModel("", FileCategory.BPLAY.ToString(), "eBPlayTran", 0, FileType.DOC.ToString(), true);
                    __UcPhotoVM.borderThickness = 0;
                    __UcPhotoVM.IsShowDefaultPhoto = false;
                }

                return __UcPhotoVM;
            }
        }

        #endregion

        #region Command

        public override bool Before_SaveCommand() {
            return Before_Save_Data() && base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            Save_Data();
            base.Run_SaveCommand();
        }

        public override bool Before_SavePrintCommand() {
            return Before_Save_Data() && base.Before_SaveCommand();
        }

        public override void Run_SavePrintCommand() {
            Save_Data(true);

            base.Run_SavePrintCommand();
        }

        public override void Run_PrintCommand() {
            Print_Data();
            base.Run_PrintCommand();
        }

        public override void Run_Ext1Command() {
            if (UcPhotoVM.wPhoto != null) {
                CreatePopup(typeof(PopupUploadFileView), "Pop_BPlayExt1", new UploadFileModel() {
                    wRefRID = BPlayTranDtlData.wBPlayTranRID.ToString(),
                    wDesc = UcPhotoVM.wDesc,
                    wFile = UcPhotoVM.wFileName + "." + UcPhotoVM.wFileExt,
                    RowID = UcPhotoVM.RowID,
                    wStatus = UcPhotoVM.wStatus,
                    wCategory = FileCategory.BPLAY.ToString(),
                    wType = UcPhotoVM.wFileType,
                    pShowType = (FileType.DOC),
                    wFileName = UcPhotoVM.wFileName,
                    wFileExt = UcPhotoVM.wFileExt,
                    wRefTable = "eBPlayTran",
                    wRefNo = BPlayTranDtlData.wRefNo,
                }, true, ActionType.EDIT);
            } else {
                CreatePopup(typeof(PopupUploadFileView), "Pop_BPlayExt1", new UploadFileModel() {
                    wRefRID = BPlayTranDtlData.wBPlayTranRID.ToString(),
                    wRefNo = BPlayTranDtlData.wRefNo,
                    wCategory = FileCategory.BPLAY.ToString(),
                    wRefTable = "eBPlayTran",
                    pShowType = (FileType.DOC)
                }, true, ActionType.INSERT);
            }
            base.Run_Ext1Command();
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

        private ICommand __AddTipsCommand;
        public ICommand AddTipsCommand {
            get {
                if (__AddTipsCommand == null) {
                    __AddTipsCommand = new RelayCommand(Add_Tips);
                }
                return __AddTipsCommand;
            }
        }

        private ICommand __DelTipsCommand;
        public ICommand DelTipsCommand {
            get {
                if (__DelTipsCommand == null) {
                    __DelTipsCommand = new RelayCommand<object>((param) => Del_Tips(param as GetBPlayTranDtlInOutResult));
                }
                return __DelTipsCommand;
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

        private ICommand __ExchangeCommand;
        public ICommand ExchangeCommand {
            get {
                if (__ExchangeCommand == null) {
                    __ExchangeCommand = new RelayCommand(() => Call_Exchange());
                }
                return __ExchangeCommand;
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

        private ICommand _adminActionCommand;
        public ICommand AdminActionCommand {
            get {
                if (_adminActionCommand == null)
                    _adminActionCommand = new RelayCommand(CheckAdminAction);
                return _adminActionCommand;
            }
        }
        #endregion

        #region Data Binding

        private GetBPlayTranDtlResult __BPlayTranDtlData;
        public GetBPlayTranDtlResult BPlayTranDtlData {
            get { return __BPlayTranDtlData; }
            set {
                Set(() => BPlayTranDtlData, ref __BPlayTranDtlData, value);
                BPlayTranDtlData.PropertyChanged -= BPlayTranDtlData_PropertyChanged;
                BPlayTranDtlData.PropertyChanged += BPlayTranDtlData_PropertyChanged;
                Cal_WinLoss();

                // BPlay Status 
                // 1 設定中, 2 要求開場, 
                // 3 要求修改, 4 要求取消, 5 要求加彩, 6 要求離場
                // 9 已取消, 10 已離場, 11 己結算

                // 不同場管, View MODE


                switch (value.wStatusBPlay) {
                    case "1":
                        StatusBPlaySource = Share.Global.OptionLst.BPlay.BPlayStatusLst.Options_Notconfirm;

                        if (PageActionType == ActionType.CONTINUE) {
                            IsEnabled = BPlayStatusType.CONTINUE_NEW;
                        } else {
                            IsEnabled = BPlayStatusType.NEW;
                        }
                        Set_CommandEnable(CommandLst.Ext1Command, false);
                        break;
                    case "2":
                    case "5":
                        StatusBPlaySource = Share.Global.OptionLst.BPlay.BPlayStatusLst.Options_NotApp;
                        if (PageActionType == ActionType.CONTINUE) {
                            IsEnabled = BPlayStatusType.CONTINUE_EDIT;
                        } else {
                            IsEnabled = BPlayStatusType.EDIT;
                        }

                        // 加彩                        
                        RaisePropertyChanged("VisAddCapital");

                        break;
                    case "9":
                        StatusBPlaySource = Share.Global.OptionLst.BPlay.BPlayStatusLst.Options;
                        IsEnabled = BPlayStatusType.CANCEL;
                        break;
                    case "10":
                        StatusBPlaySource = Share.Global.OptionLst.BPlay.BPlayStatusLst.Options;
                        IsEnabled = BPlayStatusType.EXIT;
                        Set_CommandEnable(CommandLst.SaveCommand, false);
                        Set_CommandEnable(CommandLst.SavePrintCommand, false);
                        break;
                    case "11":
                        StatusBPlaySource = Share.Global.OptionLst.BPlay.BPlayStatusLst.Options;
                        IsEnabled = BPlayStatusType.SETTLE;
                        VisSettle = Visibility.Visible;
                        //Set_CommandEnable(CommandLst.SaveCommand, false);
                        Set_CommandEnable(CommandLst.SavePrintCommand, false);
                        break;
                }
                if (value.wExchangeStatus == 'Y') {
                    IsEnabled_ExChangeStatus = BPlayStatusType.EXCHANGESTATUS_Off;
                }
                IsEnabled_ExchangeBtn = true;
                if (value.wGameSite != LoginInfo.wCompNo) { // && !(IsFlow && ((BPlayModel)ParamIn).bFlowCd == "SCMv3_BPlay") //E城出碼電投部分跨館已經需要在開數場館出現，其他場館入來只能看，不能改
                    IsEnabled = BPlayStatusType.VIEW;
                    IsEnabled_ExChangeStatus = BPlayStatusType.VIEW;
                    Set_CommandEnable(CommandLst.SaveCommand, false);
                    Set_CommandEnable(CommandLst.SavePrintCommand, false);
                    IsEnabled_ExchangeBtn = false;
                }
                //2019-02-20 如果是電投的B單 不能在B數裡按交易（直接在B數Menu->B數管理） wChipCode == "TB"
                if (((BPlayModel)ParamIn).wFmFunctionCd == "TELEBETTRANLST" || ((BPlayModel)ParamIn).wFmFunctionCd == "SCMV3TELBTRANLST" || value.wTelebetTranDtlRowID != null || value.wIsTelebetTranV3 == "Y") {
                    IsEnabled_ExchangeBtn = false;
                }
            }
        }

        // Binding to Whole Form IsEnabled
        private BPlayStatusType __IsEnabled = BPlayStatusType.VIEW;
        public BPlayStatusType IsEnabled {
            get { return __IsEnabled; }
            set {
                Set(() => IsEnabled, ref __IsEnabled, value);
                UcAgentVM.wIsEnabled = value == BPlayStatusType.NEW;
                if (IsFlow && (FlowCd == "SCMv3_BPlay" || FlowCd == "MTB_BPlay") && __IsEnabled == BPlayStatusType.NEW) {//如果是E城出碼的確認的B數，DISABLE 凍結柴金額後面的選擇
                    IsEnabled_MaxIOUHoldAmt = BPlayStatusType.VIEW;
                    IsEnabled_RollSourceListBox = BPlayStatusType.VIEW;
                } else {
                    IsEnabled_MaxIOUHoldAmt = __IsEnabled;
                    IsEnabled_RollSourceListBox = __IsEnabled;
                }
            }
        }
        private bool _IsStoreLocalAmtEnabled = true;
        public bool IsStoreLocalAmtEnabled {
            get { return _IsStoreLocalAmtEnabled; }
            set {
                Set(() => IsStoreLocalAmtEnabled, ref _IsStoreLocalAmtEnabled, value);
            }
        }


        private BPlayStatusType __IsEnabled_MaxIOUHoldAmt = BPlayStatusType.VIEW;
        public BPlayStatusType IsEnabled_MaxIOUHoldAmt {
            get { return __IsEnabled_MaxIOUHoldAmt; }
            set {
                Set(() => IsEnabled_MaxIOUHoldAmt, ref __IsEnabled_MaxIOUHoldAmt, value);
            }
        }

        private BPlayStatusType __IsEnabled_RollSourceListBox = BPlayStatusType.VIEW;
        public BPlayStatusType IsEnabled_RollSourceListBox {
            get { return __IsEnabled_RollSourceListBox; }
            set {
                Set(() => IsEnabled_RollSourceListBox, ref __IsEnabled_RollSourceListBox, value);
            }
        }

        private BPlayStatusType __IsEnabled_ExChangeStatus = BPlayStatusType.EXCHANGESTATUS_On;
        public BPlayStatusType IsEnabled_ExChangeStatus { get { return __IsEnabled_ExChangeStatus; } set { Set(() => IsEnabled_ExChangeStatus, ref __IsEnabled_ExChangeStatus, value); } }

        private bool __IsEnabled_ExchangeBtn = false;
        public bool IsEnabled_ExchangeBtn { get { return __IsEnabled_ExchangeBtn; } set { Set(() => IsEnabled_ExchangeBtn, ref __IsEnabled_ExchangeBtn, value); } }

        private bool __VisSecondCurr = false;
        public bool VisSecondCurr { get { return __VisSecondCurr; } set { Set(() => VisSecondCurr, ref __VisSecondCurr, value); } }

        public bool VisAddCapital { get { return BPlayTranDtlData == null ? false : BPlayTranDtlData.wStatusBPlay == "5" ? true : false; } }

        public bool VisExchangeCurrCode { get { return new int[] { 31, 35, 42, 53 }.Contains(LoginInfo.wCompNo); } }

        private List<Share.Models.Option> __StatusBPlaySource;
        public List<Share.Models.Option> StatusBPlaySource { get { return __StatusBPlaySource; } set { Set(() => StatusBPlaySource, ref __StatusBPlaySource, value); } }

        public List<Share.Models.Option> CurrCodeSource { get { return Share.Global.OptionLst.CurrCodeLst.Options.Where(q => LoginInfo.wCurrCodeAvailable.Contains(q.Key)).ToList(); } }
        public List<Share.Models.Option> ChipCodeSource {
            get {
                return Share.Global.OptionLst.ChipCodeOptLst.Options.ToList();
            }
        }

        private long __wTelebetTranDtlRowID = 0;
        public long wTelebetTranDtlRowID { get { return __wTelebetTranDtlRowID; } set { Set(() => wTelebetTranDtlRowID, ref __wTelebetTranDtlRowID, value); } }

        private List<RollComboModel> __RollComboSource = SysInfo.RollCombo.Where(q => q.wCompNo == LoginInfo.wCompNo && q.wShowType == "B").ToList();
        public List<RollComboModel> RollComboSource {
            get {
                return __RollComboSource;
            }
            set {
                Set(() => RollComboSource, ref __RollComboSource, value);
            }
        }


        private List<Share.Models.Option> __RateComboSource;
        public List<Share.Models.Option> RateComboSource {
            get {
                return __RateComboSource;
            }

            set {
                Set(() => RateComboSource, ref __RateComboSource, value);
            }
        }

        private List<CurrencyModel> __CompCurrCodeSource = SysInfo.CurrencyList.Where(q => q.wCurrCodeAvailable == 'Y' & SysInfo.UcCompany.Where(c => c.wCompNo == LoginInfo.wCompNo).FirstOrDefault().wCurrCodeAvailable.Contains(q.wCurrCode)).ToList();

        public List<CurrencyModel> CompCurrCodeSource {
            get {
                return __CompCurrCodeSource;
            }

            set {
                Set(() => CompCurrCodeSource, ref __CompCurrCodeSource, value);
            }
        }

        private GetBPlayTranCommRateHistoryResult __commRateHistory = new GetBPlayTranCommRateHistoryResult();
        public GetBPlayTranCommRateHistoryResult CommRateHistory {
            get {
                return __commRateHistory;
            }
            set {
                Set(() => CommRateHistory, ref __commRateHistory, value);
            }
        }


        #region Summary

        private GetCapitalTran_BPlayResult __GetCapitalTran_BPlayData;
        public GetCapitalTran_BPlayResult GetCapitalTran_BPlayData { get { return __GetCapitalTran_BPlayData; } set { Set(() => GetCapitalTran_BPlayData, ref __GetCapitalTran_BPlayData, value); } }

        private ObservableCollection<GetIOUTran_BPlayResult> __GetIOUTran_BPlayData;
        public ObservableCollection<GetIOUTran_BPlayResult> GetIOUTran_BPlayData {
            get { return __GetIOUTran_BPlayData; }
            set {
                Set(() => GetIOUTran_BPlayData, ref __GetIOUTran_BPlayData, value);
                RaisePropertyChanged("wIOURefNo");
                RaisePropertyChanged("wIOUAmt");
            }
        }

        private ObservableCollection<GetBPlayTranDtlResult> __BPlayTranDtlDataLst;
        public ObservableCollection<GetBPlayTranDtlResult> BPlayTranDtlDataLst { get { return __BPlayTranDtlDataLst; } set { Set(() => BPlayTranDtlDataLst, ref __BPlayTranDtlDataLst, value); } }

        public string wIOURefNo {
            get {
                if (GetIOUTran_BPlayData != null) {
                    string _rtnStr = "";
                    foreach (GetIOUTran_BPlayResult item in GetIOUTran_BPlayData) {
                        _rtnStr = (_rtnStr == "" ? "" : _rtnStr + ",") + item.wRefNo;
                    }
                    return _rtnStr;
                } else {
                    return "";
                }
            }
        }

        public decimal wIOUAmt {
            get {
                if (GetIOUTran_BPlayData != null) {
                    decimal _rtnAmt = 0;
                    foreach (GetIOUTran_BPlayResult item in GetIOUTran_BPlayData) {
                        _rtnAmt = _rtnAmt + item.wAmount ?? 0;
                    }
                    return _rtnAmt;
                } else {
                    return 0;
                }
            }
        }

        private string _wRollCombo;
        public string wRollCombo {
            get { return _wRollCombo; }
            set {
                Set(() => wRollCombo, ref _wRollCombo, value);

                if (RollComboSource.Where(q => q.wRollCombo == wRollCombo).Any()) {
                    var _RollCombo = RollComboSource.Where(q => q.wRollCombo == wRollCombo).FirstOrDefault();
                    BPlayTranDtlData.wCustCurrCode = _RollCombo.wCurrCode;
                    BPlayTranDtlData.wChipCode = _RollCombo.wChipCode;
                }
            }
        }


        private string _adminAction;

        public string AdminAction {
            get { return _adminAction; }
            set {
                Set(() => AdminAction, ref _adminAction, value);
            }
        }

        private long _PitRequestRID = 0;

        public long PitRequestRID {
            get { return _PitRequestRID; }
            set {
                Set(() => PitRequestRID, ref _PitRequestRID, value);
            }
        }


        public bool IsRateTypeEnable {
            get {
                return !SysInfo.mSysTable.Where(x => x.wItemCode == "IS_NOT_ENABLE_RATE_TYPE_LOCATION" && x.wType == "SYS").Select(s => s.wValue).FirstOrDefault().Contains(LoginInfo.wLocation);
            }
        }

        public bool IsSourceCurrCodeEnable {
            get {
                if (BPlayTranDtlData != null) {
                    return BPlayTranDtlData.wRateType == 'M' && IsRateTypeEnable && CompCurrCodeSource.Count() > 0;
                } else {
                    return false;
                }
            }
        }

        public char _wExchangeStatus;
        public char wExchangeStatus {
            get { return _wExchangeStatus; }
            set {
                if (_afterload_Data) {
                    Check_ActionCodeProcess("UPDATE", new ModelBase() { bActionType = ActionType.UPDATE }, ViewModelCode.BPLAY_DTL);
                    value = BPlayTranDtlData.wExchangeStatus ?? 'N';
                }
                Set(() => wExchangeStatus, ref _wExchangeStatus, value);
            }
        }

        #endregion

        #region Ratio

        private DataList<GetBPlayTranAgentResult> __BPlayTranRatioData = new DataList<GetBPlayTranAgentResult>();
        public DataList<GetBPlayTranAgentResult> BPlayTranRatioData {
            get { return __BPlayTranRatioData; }
            set {
                Set(() => BPlayTranRatioData, ref __BPlayTranRatioData, value);

                ((INotifyPropertyChanged)BPlayTranRatioData).PropertyChanged -= BPlayDtlViewModel_PropertyChanged;
                ((INotifyPropertyChanged)BPlayTranRatioData).PropertyChanged += BPlayDtlViewModel_PropertyChanged;
                if (BPlayTranDtlData != null) {
                    if (BPlayTranDtlData.wIsMaxIOU == 'Y')
                        Cal_MaxIOU_Add_ByCapital();
                }
            }
        }

        public decimal wTtlRatio {
            get {

                Cal_Commission();
                Cal_MaxIOU();

                if (BPlayTranRatioData != null) {
                    decimal _rtnRatio = 0;
                    foreach (GetBPlayTranAgentResult item in BPlayTranRatioData) {
                        _rtnRatio = _rtnRatio + item.wRatio + item.wShareRatio;
                    }
                    return _rtnRatio;
                }

                return 0;
            }
        }

        #endregion

        #region Tips

        private DataList<GetBPlayTranDtlInOutResult> __BPlayTranDtlInOutData;
        public DataList<GetBPlayTranDtlInOutResult> BPlayTranDtlInOutData {
            get { return __BPlayTranDtlInOutData; }
            set {
                Set(() => BPlayTranDtlInOutData, ref __BPlayTranDtlInOutData, value);

                ((INotifyPropertyChanged)BPlayTranDtlInOutData).PropertyChanged -= BBPlayTranDtlInOutViewModel_PropertyChanged;
                ((INotifyPropertyChanged)BPlayTranDtlInOutData).PropertyChanged += BBPlayTranDtlInOutViewModel_PropertyChanged;
            }
        }

        public decimal wTtlTips {
            get {
                if (BPlayTranDtlInOutData != null) {
                    decimal _rtnTips = 0;
                    foreach (GetBPlayTranDtlInOutResult item in BPlayTranDtlInOutData) {
                        _rtnTips = _rtnTips + item.wAmount;
                    }
                    if (BPlayTranDtlData != null) {
                        BPlayTranDtlData.wTips = _rtnTips;
                    }
                    return _rtnTips;
                }
                return 0;
            }
        }


        #endregion

        #region Settle

        private ObservableCollection<Model.BPlaySettleModel> __BPlaySettleData;
        public ObservableCollection<Model.BPlaySettleModel> BPlaySettleData { get { return __BPlaySettleData; } set { Set(() => BPlaySettleData, ref __BPlaySettleData, value); } }

        private string __txtSettleTitle = Lang.txtSettle;
        public string txtSettleTitle { get { return __txtSettleTitle; } set { Set(() => txtSettleTitle, ref __txtSettleTitle, value); } }

        private Visibility __VisSettle = Visibility.Collapsed;
        public Visibility VisSettle { get { return __VisSettle; } set { Set(() => VisSettle, ref __VisSettle, value); } }

        private decimal __wAgentComm;

        public decimal wAgentComm { get { return __wAgentComm; } set { Set(() => wAgentComm, ref __wAgentComm, value); } }

        private decimal __wAgentSalary;
        public decimal wAgentSalary { get { return __wAgentSalary; } set { Set(() => wAgentSalary, ref __wAgentSalary, value); } }

        #endregion

        #region Print Slip

        private string _rtbPrintBPlayContenttxt;
        public string rtbPrintBPlayContenttxt {
            get { return _rtbPrintBPlayContenttxt; }
            set {
                Set(() => rtbPrintBPlayContenttxt, ref _rtbPrintBPlayContenttxt, value);
            }
        }

        #endregion

        #endregion

        #region Event

        private void UcAgentVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {

            if (e.PropertyName == "wAgentCodeIn") {
                if (PageActionType == ActionType.INSERT) {

                    List<GetBPlayTranAgentResult> _tmpRemoveLst = BPlayTranRatioData.Where(q => !string.IsNullOrEmpty(q.wAgentCodeIn)).ToList();
                    foreach (GetBPlayTranAgentResult item in _tmpRemoveLst) {
                        BPlayTranRatioData.Remove(item);
                    }
                    if (!string.IsNullOrEmpty(UcAgentVM.wAgentCodeIn)) {
                        BPlayTranRatioData.Add(new GetBPlayTranAgentResult() {
                            RowID = 0,
                            wBPlayTranRID = 0,
                            wAgentCodeIn = UcAgentVM.wAgentCodeIn,
                            wAgentCode = UcAgentVM.wAgentCode,
                            wParticipantType = "",
                            wParticipantName = "",
                            wRatio = 0,
                            wShareRatio = 0,
                            wCommRate = 0,
                            wCName = UcAgentVM.wAgentCName,
                            wAgentCode_Display = UcAgentVM.wAgentCode_DisPlay
                        });


                        UcCustomerVM.wAgentCodeIn = UcAgentVM.wAgentCodeIn;
                    } else {
                        UcCustomerVM.wAgentCodeIn = null;
                    }

                    //LoadBPlayAgentProfileExtData();//2019-07-07 舊版個人化設定停用
                    Cal_MaxIOU();
                }
            }
        }

        private void UcCompanyVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {

            switch (e.PropertyName) {
                case "wCompNo":
                    if (PageActionType == ActionType.INSERT) {
                        Cal_Commission();
                        Cal_MaxIOU();
                    }
                    break;
            }


        }

        private void __ucCustomerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "IsFocusText":
                    if (!UcCustomerVM.IsFocusText && !string.IsNullOrWhiteSpace(UcCustomerVM.wCustCName)) {
                        //2021 - 02 - 03，OP#40521,[黑名單]新增優化
                        var checklist = new BlackListCheckModel[] { new BlackListCheckModel { LogType = "CUST", CustFromDB = "RollsMary", CustomerRID = UcCustomerVM.wCustomerRID, CustName = UcCustomerVM.wCustCName, CustIDNo = UcCustomerVM.wIDNo } };
                        LoadBlackListInfoByMatchKey(LoginInfo.wCompNo, checklist);
                    }
                    break;
            }
        }


        //OP#40521, [黑名單] 黑名單優化 2021-02-03
        private async void LoadBlackListInfoByMatchKey(int pCompNo, BlackListCheckModel[] pChecklist, bool pIsCheckCust = true) {

            string _hitBlackListTitle = pIsCheckCust ? Lang.txtCusHitBalckLst : Lang.txtAuthHitBlackLst;
            try {
                //var _rp = await __repository.GetBlackListInfoByMatchKeyV2(new GetBlackListInfoByMatchKeyV2Rt { pCompNo = pCompNo, pCheckLst = pChecklist });

                var _rp = await __repository.GetBlackListInfoByMatchKeyV2Async(new GetBlackListInfoByMatchKeyV2Rt { pCompNo = pCompNo, pCheckLst = pChecklist });


                if (_rp.msg == "OK") {
                    List<BlackListItem> _BlackListItem = new List<BlackListItem>();
                    if (_rp.wLst != null && _rp.wLst.Count() > 0) {
                        string _blackCName = Lang.txtAgentBlackCName;
                        foreach (var item in _rp.wLst) {
                            string _blackBirthDate = "";
                            if (item.BirthDate != null) {
                                _blackBirthDate = ((DateTime)item.BirthDate).ToString(ConstantString.STR_DATE);
                            }

                            string _blackListType = "";
                            _blackListType = string.IsNullOrWhiteSpace(item.BlackListType) ? "" : RollsMary.Share.Global.OptionLst.LogBlackListTypeOptLst.Options.Where(w => w.Key == item.BlackListType).FirstOrDefault()?.Title;
                            byte[] pbyte = null;
                            if (item.PhotoData != null) {
                                //pbyte = item.PhotoData.ToArray();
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
                                RemarkTitle = (!string.IsNullOrWhiteSpace(item.CheckName) ? string.Format(_hitBlackListTitle, item.CheckName, _blackListType) : ""),
                                IsDisplayRemarkTitle = !string.IsNullOrWhiteSpace(item.CheckName),
                                //Photo = _image,
                                PhotoByte = pbyte,
                                PhotoGuid = item.PhotoUUID
                            }); ;
                        }

                        Messenger.Default.Send(new BlackLstMessage {
                            Title = Lang.txtBalckLst,
                            BlackList = _BlackListItem
                        });
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + e.Message);
            }

        }

        private void BPlayTranDtlData_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wCustType":
                case "wCapitalType":
                //case "wIsSecretPlay":
                case "wPlayType":
                case "wChipCode":
                case "wCustCurrCode":
                    BPlayTranDtlData.wSettleCurrCode = BPlayTranDtlData.wCustCurrCode;
                    BPlayTranDtlData.wCurrCode = BPlayTranDtlData.wSettleCurrCode;
                    if (!VisSecondCurr) {
                        BPlayTranDtlData.wCapitalCurrCode = BPlayTranDtlData.wCustCurrCode;
                    }
                    Cal_Commission();
                    Cal_MaxIOU();

                    if (e.PropertyName == "wPlayType") {
                        RollComboSource = SysInfo.RollCombo.Where(q => q.wCompNo == BPlayTranDtlData.wGameSite && q.wShowType == "B" && (BPlayTranDtlData.wPlayType == q.wPlayType || string.IsNullOrEmpty(q.wPlayType))).ToList();
                        if (RollComboSource.Count > 0) {
                            wRollCombo = RollComboSource.FirstOrDefault().wRollCombo;
                        }
                    }

                    ResetExchangeCurrCode();
                    ResetRateType("wRateType");

                    break;
                case "wCapital":
                    Cal_Amount();
                    BPlayTranDtlData.wOnTableCapitalAmt = BPlayTranDtlData.wCapital;
                    Cal_WinLoss();
                    break;
                case "wTableCheckOutAmt":
                    Cal_WinLoss();
                    if (((BPlayModel)ParamIn).wFmFunctionCd == "TELEBETTRANLST" || ((BPlayModel)ParamIn).wFmFunctionCd == "SCMV3TELBTRANLST") {
                        BPlayTranDtlData.wStoreLocal = 0;
                    } else {
                        BPlayTranDtlData.wStoreLocal = BPlayTranDtlData.wTableCheckOutAmt ?? 0;
                    }
                    break;
                case "wMaxIOUHoldAmt":
                    BPlayTranDtlData.wIsMaxIOU = BPlayTranDtlData.wMaxIOUHoldAmt > 0 ? 'Y' : 'N';
                    Cal_MaxIOU();
                    break;
                case "wStatusBPlay":
                    RaisePropertyChanged("VisAddCapital");
                    break;
                case "wCapitalFxRate":
                case "wCapitalFxRateDiv":
                case "wCustFxRate":
                case "wCustFxRateDiv":
                    Cal_Amount();
                    break;
                case "wMaxIOUHoldAmtTemp":
                    Cal_MaxIOU_Add();
                    break;
                case "wRateType":
                    ResetRateType("wRateType");
                    RaisePropertyChanged("IsSourceCurrCodeEnable");
                    break;
                case "wIsStoreLocal":
                case "wSourceCurrCode":
                    ResetExchangeCurrCode();
                    break;
                case "wCommRate":
                case "wDrinkRate":
                case "wRewardCommRate":
                    if (!_afterCommRateInit) {
                        SetCommRateHistory(false);
                    }
                    break;
            }
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            try {
                switch (pFunctionCd) {
                    case ViewModelCode.BPLAY_DTL:
                        if (pActionType == "UPDATE") {
                            BPlayTranDtlData.wExchangeStatus = (BPlayTranDtlData.wExchangeStatus == 'Y' ? 'N' : 'Y');
                        }
                        break;
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, _ex.Message);
            }
        }

        private void ResetExchangeCurrCode() {
            if (IsEnabled == BPlayStatusType.NEW) {
                if (BPlayTranDtlData.wRateType == 'D') {
                    if (Share.Global.OptionLst.BPlay.BPlayExchangeCurrCodeLst.Options.Where(q => q.Key == BPlayTranDtlData.wCurrCode).Count() > 0) {
                        BPlayTranDtlData.wExchangeCurrCode = BPlayTranDtlData.wCurrCode;
                    } else {
                        BPlayTranDtlData.wExchangeCurrCode = "HKD";
                    }
                } else {
                    if (Share.Global.OptionLst.BPlay.BPlayExchangeCurrCodeLst.Options.Where(q => q.Key == BPlayTranDtlData.wSourceCurrCode).Count() > 0) {
                        BPlayTranDtlData.wExchangeCurrCode = BPlayTranDtlData.wSourceCurrCode;
                    } else {
                        BPlayTranDtlData.wExchangeCurrCode = "HKD";
                    }
                }
            }

        }

        private void ResetRateType(string pFieldName) {

            if (IsEnabled == BPlayStatusType.NEW) {
                if (BPlayTranDtlData.wRateType == 'D') {
                    this.CompCurrCodeSource = SysInfo.CurrencyList.Where(q => q.wCurrCode == "HKD" && q.wToCurrCode == "HKD").ToList();
                    BPlayTranDtlData.wSourceCurrCode = "HKD";
                    if (IsRateTypeEnable) {
                        BPlayTranDtlData.wIsStoreLocal = 'Y';
                    }

                } else {
                    List<CurrencyModel> _tmpCompCurrCodeSource = this.CompCurrCodeSource = SysInfo.CurrencyList.Where(q => q.wCurrCodeAvailable == 'Y').ToList();

                    List<CurrencyModel> _tmpResult = new List<CurrencyModel>();

                    _tmpResult.Add(new CurrencyModel() { wCurrCode = "", wCName = "", wEName = "" });

                    if (SysInfo.RollCombo != null) {
                        string[] wSettleCurrCode = (SysInfo.RollCombo.Where(q => q.wCurrCode == BPlayTranDtlData.wCurrCode).Select(s => s.wSettleCurrCode).FirstOrDefault() ?? "").Split(',');

                        _tmpResult.AddRange(_tmpCompCurrCodeSource.Where(x => wSettleCurrCode.Contains(x.wCurrCode) && x.wCurrCode != BPlayTranDtlData.wCurrCode).ToList());

                        //BPlayTranDtlData.wSourceCurrCode = wSettleCurrCode[0];
                    } else {
                        _tmpResult.AddRange(_tmpCompCurrCodeSource);
                    }

                    this.CompCurrCodeSource = new List<CurrencyModel>(_tmpResult);
                    BPlayTranDtlData.wSourceCurrCode = "";


                    RaisePropertyChanged("IsSourceCurrCodeEnable");
                    if (IsRateTypeEnable) {
                        BPlayTranDtlData.wIsStoreLocal = 'N';
                    }
                }
            } else if (!_afterload_Data) {
                CompCurrCodeSource = SysInfo.CurrencyList.Where(q => q.wCurrCodeAvailable == 'Y').ToList();
                RaisePropertyChanged("BPlayTranDtlData");
            }

            RaisePropertyChanged("CompCurrCodeSource");
        }

        private void BPlayDtlViewModel_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "Count":
                case "wRatio":
                case "wShareRatio":
                    RaisePropertyChanged("wTtlRatio");
                    break;
            }
        }

        private void BBPlayTranDtlInOutViewModel_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "Count":
                case "wAmount":
                    RaisePropertyChanged("wTtlTips");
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
                        GetBPlayTranDtlRp _u = await __repository.GetBPlayTranDtlAsync(new GetBPlayTranDtlRt() { pBPlayTranRefNo = ParamIn.bRefNo, pLineGrp = LoginInfo.wLineGrp, bPageSize = 9999 });

                        if (_u.wRecordCount > 0) {
                            BPlayTranDtlDataLst = new ObservableCollection<GetBPlayTranDtlResult>(_u.wLst.OrderBy(o => o.wSeqNo));
                            GetBPlayTranDtlResult _tmpResult = new GetBPlayTranDtlResult();

                            _tmpResult = Share.Utils.CastWithPropertyNames<GetBPlayTranDtlResult>(BPlayTranDtlDataLst.Where(q => q.RowID == ParamIn.bRowID).FirstOrDefault());

                            //Set Value if Continue
                            if (PageActionType == ActionType.CONTINUE) {
                                _tmpResult.RowID = 0;
                                _tmpResult.wSeqNo = _tmpResult.wSeqNo + 1;
                                _tmpResult.wStatusPlace = "1";
                                _tmpResult.wStatusBPlay = "1";
                                _tmpResult.wStatusSMS = "0";
                                _tmpResult.wRolling = 0;
                                _tmpResult.wWinLoss = 0;
                                _tmpResult.wEndBy = null;
                                _tmpResult.wRollAmount = _tmpResult.wTableCheckOutAmt ?? 0;
                            }

                            //Set ActionType to Continue if wSeqNo > 1
                            if (_tmpResult.wLastSeqNo > 1) {
                                PageActionType = ActionType.CONTINUE;
                            }

                            BPlayTranDtlData = _tmpResult;

                            if (BPlayTranDtlData.wCapitalCurrCode != BPlayTranDtlData.wCustCurrCode || BPlayTranDtlData.wCapitalFxRate != 1 || BPlayTranDtlData.wCapitalFxRateDiv != 1 || BPlayTranDtlData.wCapitalToCompFxRate != 1 || BPlayTranDtlData.wCapitalToCompFxRateDiv != 1) {
                                VisSecondCurr = true;
                            }

                            UcAgentVM.wAgentCodeIn = BPlayTranDtlData.wAgentCodeIn;
                            UcCompanyVM.wCompNo = BPlayTranDtlData.wGameSite;
                            UcCustomerVM.wAgentCodeIn = BPlayTranDtlData.wAgentCodeIn;
                            UcCustomerVM.wCustomerRID = BPlayTranDtlData.wCustomerRID;
                            UcPhotoVM.wRefRID = BPlayTranDtlData.wBPlayTranRID;

                            RollComboSource = SysInfo.RollCombo.Where(q => q.wCompNo == BPlayTranDtlData.wGameSite && q.wShowType == "B" && (BPlayTranDtlData.wPlayType == q.wPlayType || string.IsNullOrEmpty(q.wPlayType))).ToList();
                            wRollCombo = BPlayTranDtlData.wChipCode + "|" + BPlayTranDtlData.wCustCurrCode;
                            wExchangeStatus = BPlayTranDtlData.wExchangeStatus ?? 'N';

                            wTelebetTranDtlRowID = BPlayTranDtlData.wTelebetTranDtlRowID ?? 0;
                            //電投V2 再存入做B數加彩自動跳
                            if (IsFlow && (((BPlayModel)ParamIn).bFlowCd == "TelebetB_V2" || (((((BPlayModel)ParamIn).bFlowCd == "SCMv3_BPlay") || (((BPlayModel)ParamIn).bFlowCd == "MTB_BPlay")) && (((BPlayModel)ParamIn).wIsAddCapital == "Y")))) {//E城出碼電投部分加彩自動跳
                                BPlayTranDtlData.wStatusBPlay = "5";
                                wTelebetTranDtlRowID = ((BPlayModel)ParamIn).wTelebetTranDtlRowID;
                                BPlayTranDtlData.wCapitalTemp = ((BPlayModel)ParamIn).wAmount;
                                if (BPlayTranDtlData.wIsMaxIOU == 'Y')
                                    Cal_MaxIOU_Add_ByCapital();
                            }

                            RaisePropertyChanged("IsSourceCurrCodeEnable");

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

                _afterload_Data = true;
                SetCommRateHistory(true);
            }

        }

        private void New_Data() {
            BPlayTranDtlDataLst = new ObservableCollection<GetBPlayTranDtlResult>();
            BPlayTranDtlData = new GetBPlayTranDtlResult() {

                wSeqNo = 1,
                wCompNo = LoginInfo.wCompNo,
                wCageCodeIn = LoginInfo.wCageCodeIn,
                wCurDateTime = DateTime.UtcNow.AddHours(8),
                wDate = DateTime.UtcNow.AddHours(8),
                wShift = (LoginInfo.wInputShift ?? "").FirstOrDefault(),
                wPeriodCodeIn = LoginInfo.wPeriodCodeIn,
                wCustomerRID = -1,
                wCustCName = "",
                wGameSite = LoginInfo.wCompNo,
                wGameSiteTax = 0,
                wRollTranNo = "0",
                wCommType = "1",
                wCustCurrCode = LoginInfo.wCurrCode,
                wCapitalCurrCode = LoginInfo.wCurrCode,
                wCustFxRate = 1,
                wCapitalFxRate = 1,
                wCustFxRateDiv = 1,
                wCapitalFxRateDiv = 1,
                wCurrCode = LoginInfo.wCurrCode,
                wSettleCurrCode = LoginInfo.wCurrCode,
                wAmount = 0,
                wStatusBPlay = "1",
                wStatusPlace = "1",
                wStatusSMS = "0",
                wRemark = "",
                wSendAgentSMS = "N",
                wCapital = 0,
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
                wBPlayType = "FT",
                wDrinkRate = 0,
                wAddCustType = "Y",
                wCapitalType = "",
                wCustType = 'N',
                wTableCheckOutAmt = 0,
                wCapLimit = 'N',
                wGuarantor = "",
                wExchangeStatus = 'N',
                wCapLimitAmt = 0,
                wForeignType = 'N',
                wForeignCommRate = 0,
                wIsSecretPlay = 'N',
                wIsMaxIOU = 'N',
                wStoreLocal = 0,
                wLocalFxRate = 0,
                wMaxIOUHoldAmt = 0,
                wIsStoreLocal = 'N',
                wAgentCodeIn = null,
                wPlayType = "LIVE",
                wTelbSessionID = "",
                wTelebetRid = null,
                wTelebetSessionID = null,
                //wAgentPaySettle = 'N',
                wChipCode = "",
                //wAuthBy = null
                wExchangeCurrCode = "HKD",
                wIOURtnDigit = -2,
                wRollSource = "",
                wRateType = 'D',
                wSourceCurrCode = "HKD",


            };

            if (ParamIn is BPlayModel) {
                //Input from Flow, Set default value
                switch (((BPlayModel)ParamIn).bFlowCd) {
                    case "TelebetB":
                        BPlayTranDtlData.wPlayType = "TEL";
                        BPlayTranDtlData.wTelbSessionID = ((BPlayModel)ParamIn).wSessionIDStr + "_" + ((BPlayModel)ParamIn).wTelebetRowID;
                        BPlayTranDtlData.wTelebetRid = ((BPlayModel)ParamIn).wTelebetRowID;
                        BPlayTranDtlData.wTelebetSessionID = ((BPlayModel)ParamIn).wSessionID;
                        BPlayTranDtlData.wAgentCodeIn = ((BPlayModel)ParamIn).bAgentCodeIn;
                        BPlayTranDtlData.wCapitalType = "C";
                        UcAgentVM.wAgentCodeIn = ((BPlayModel)ParamIn).bAgentCodeIn;
                        UcCustomerVM.wAgentCodeIn = ((BPlayModel)ParamIn).bAgentCodeIn;
                        UcCustomerVM.wCustomerRID = ((BPlayModel)ParamIn).wCustomerRID;
                        BPlayTranDtlData.wCapital = ((BPlayModel)ParamIn).wAmount;

                        break;
                    case "TelebetB_V2":
                    case "SCMv3_BPlay":
                    case "MTB_BPlay":
                        BPlayTranDtlData.wPlayType = "TEL";
                        BPlayTranDtlData.wAgentCodeIn = ((BPlayModel)ParamIn).bAgentCodeIn;
                        BPlayTranDtlData.wCapitalType = "C";
                        BPlayTranDtlData.wCurrCode = ((BPlayModel)ParamIn).wCurrCode;
                        UcAgentVM.wAgentCodeIn = ((BPlayModel)ParamIn).bAgentCodeIn;
                        UcCustomerVM.wAgentCodeIn = ((BPlayModel)ParamIn).bAgentCodeIn;
                        UcCustomerVM.wCustomerRID = ((BPlayModel)ParamIn).wCustomerRID;
                        BPlayTranDtlData.wCapital = ((BPlayModel)ParamIn).wAmount;
                        wTelebetTranDtlRowID = ((BPlayModel)ParamIn).wTelebetTranDtlRowID;

                        break;
                }

                if (ParamIn.bData is SUNAppQRCodeDtlModel) {
                    BPlayTranDtlData.wAgentCodeIn = ((BPlayModel)ParamIn).bAgentCodeIn;
                    BPlayTranDtlData.wCapitalType = "C";
                    BPlayTranDtlData.wCurrCode = ((SUNAppQRCodeDtlModel)ParamIn.bData).currencyCode;
                    UcAgentVM.wAgentCodeIn = ((BPlayModel)ParamIn).bAgentCodeIn;
                    UcCustomerVM.wAgentCodeIn = ((BPlayModel)ParamIn).bAgentCodeIn;
                    BPlayTranDtlData.wCapital = (((SUNAppQRCodeDtlModel)ParamIn.bData).amount ?? 0) * 10000;

                }

                //2018-07-13 IVR 有填佔成的時候要 新開B數單，預設 戶口,本金,出碼類,戶口佔成
                if (((BPlayModel)ParamIn).wFmFunctionCd == "IVRACTIONVERIFYREQUEST") {
                    UcAgentVM.wAgentCodeIn = ((BPlayModel)ParamIn).bAgentCodeIn;
                    BPlayTranDtlData.wCapital = ((BPlayModel)ParamIn).wCapital;
                    if (!string.IsNullOrEmpty(((BPlayModel)ParamIn).wSourceCurrCode)) {
                        //B數不需要傳凍結金額
                        BPlayTranDtlData.wRateType = 'M';
                        BPlayTranDtlData.wSourceCurrCode = ((BPlayModel)ParamIn).wSourceCurrCode;
                    }
                }
            }

            RollComboSource = SysInfo.RollCombo.Where(q => q.wCompNo == BPlayTranDtlData.wGameSite && q.wShowType == "B" && (BPlayTranDtlData.wPlayType == q.wPlayType || string.IsNullOrEmpty(q.wPlayType))).ToList();
            if (RollComboSource.Count > 0) {
                if (RollComboSource.Where(q => q.wCurrCode == BPlayTranDtlData.wCurrCode || string.IsNullOrEmpty(BPlayTranDtlData.wCurrCode)).Count() > 0) {

                    wRollCombo = RollComboSource.Where(q => q.wCurrCode == BPlayTranDtlData.wCurrCode || string.IsNullOrEmpty(BPlayTranDtlData.wCurrCode)).FirstOrDefault().wRollCombo;
                } else {
                    wRollCombo = RollComboSource.FirstOrDefault().wRollCombo;
                }
            }

            //2018-07-13 IVR 有填佔成的時候要 新開B數單，預設 戶口,本金,出碼類,戶口佔成
            if (ParamIn is BPlayModel && ((BPlayModel)ParamIn).wFmFunctionCd == "IVRACTIONVERIFYREQUEST") {
                if (RollComboSource.Where(q => q.wCurrCode == ((BPlayModel)ParamIn).wCurrCode).Count() > 0) {
                    wRollCombo = RollComboSource.Where(q => q.wCurrCode == ((BPlayModel)ParamIn).wCurrCode).FirstOrDefault().wRollCombo;
                }
            }

            if (IsFlow && (FlowCd == "SCMv3_BPlay" || FlowCd == "MTB_BPlay") && RollComboSource.Count > 0 && RollComboSource.Where(q => (q.wCurrCode == BPlayTranDtlData.wCurrCode || string.IsNullOrEmpty(BPlayTranDtlData.wCurrCode)) && q.wChipCode == ((BPlayModel)ParamIn).wChipCode).Count() > 0) {
                wRollCombo = RollComboSource.Where(q => (q.wCurrCode == BPlayTranDtlData.wCurrCode || string.IsNullOrEmpty(BPlayTranDtlData.wCurrCode)) && q.wChipCode == ((BPlayModel)ParamIn).wChipCode).FirstOrDefault().wRollCombo;
            }

            ////set default
            //if (RollComboSource.Where(q => q.wCurrCode == "HKD" && q.wChipCode == "HKD").Any()) {
            //    wRollCombo = RollComboSource.Where(q => q.wCurrCode == "HKD" && q.wChipCode == "HKD").FirstOrDefault().wRollCombo;
            //} else {
            //    if (RollComboSource.Count > 0) {
            //        wRollCombo = RollComboSource.FirstOrDefault().wRollCombo;
            //    }
            //}

            ////RollCombo Check by Comp
            //if (LoginInfo.wCompNo == 35) {
            //    if (RollComboSource.Where(q => q.wCurrCode == "KRW" && q.wChipCode == "KRW").Any()) {
            //        wRollCombo = RollComboSource.Where(q => q.wCurrCode == "KRW" && q.wChipCode == "KRW").FirstOrDefault().wRollCombo;
            //    }
            //}
        }

        private async void Load_Capital_Data() {

            GetCapitalTran_BPlayRp _u = await __repository.GetCapitalTran_BPlayAsync(new GetBPlayRt() { pBPlayRefNo = ParamIn.bRefNo });

            if (_u.wRecordCount > 0) {
                GetCapitalTran_BPlayData = _u.wLst.FirstOrDefault();
            } else {
                GetCapitalTran_BPlayData = new GetCapitalTran_BPlayResult();
            }
        }

        private async void Load_IOU_Data() {

            GetIOUTran_BPlayRp _u = await __repository.GetIOUTran_BPlayAsync(new GetBPlayRt() { pBPlayRefNo = ParamIn.bRefNo });

            if (_u.wRecordCount > 0) {
                GetIOUTran_BPlayData = new ObservableCollection<GetIOUTran_BPlayResult>(_u.wLst);
            } else {
                GetIOUTran_BPlayData = new ObservableCollection<GetIOUTran_BPlayResult>();
            }
        }

        private async void Load_Ratio_Data() {

            GetBPlayTranAgentRp _u = await __repository.GetBPlayTranAgentAsync(new GetBPlayRt() { pBPlayTranRID = ((BPlayModel)ParamIn).pBPlayTranRID });
            if (_u.wRecordCount > 0) {
                BPlayTranRatioData = new DataList<GetBPlayTranAgentResult>(_u.wLst);

                RaisePropertyChanged("wTtlRatio");

            } else {
                BPlayTranRatioData = new DataList<GetBPlayTranAgentResult>();

                if (PageActionType == ActionType.INSERT) {

                    BPlayTranRatioData.Add(new GetBPlayTranAgentResult() {
                        RowID = 0,
                        wBPlayTranRID = 0,
                        wAgentCodeIn = "",
                        wAgentCode = "",
                        wParticipantType = "COMP",
                        wParticipantName = "公司",
                        wRatio = ParamIn is BPlayModel && ((BPlayModel)ParamIn).wFmFunctionCd == "IVRACTIONVERIFYREQUEST" ? 0 : 100, //2018-07-13 IVR 有填佔成的時候要 新開B數單，預設 戶口,本金,出碼類,戶口佔成
                        wShareRatio = 0,
                        wCommRate = 0,
                        wCName = "公司",
                        wAgentCode_Display = ""
                    });

                    BPlayTranRatioData.Add(new GetBPlayTranAgentResult() {
                        RowID = 0,
                        wBPlayTranRID = 0,
                        wAgentCodeIn = "",
                        wAgentCode = "",
                        wParticipantType = "Operate",
                        wParticipantName = "營運",
                        wRatio = 0,
                        wShareRatio = 0,
                        wCommRate = 0,
                        wCName = "營運",
                        wAgentCode_Display = ""
                    });

                    if (UcAgentVM.wAgentCodeIn != null) {
                        BPlayTranRatioData.Add(new GetBPlayTranAgentResult() {
                            RowID = 0,
                            wBPlayTranRID = 0,
                            wAgentCodeIn = UcAgentVM.wAgentCodeIn,
                            wAgentCode = UcAgentVM.wAgentCode,
                            wParticipantType = "",
                            wParticipantName = "",
                            wRatio = ParamIn is BPlayModel && ((BPlayModel)ParamIn).wFmFunctionCd == "IVRACTIONVERIFYREQUEST" ? ((BPlayModel)ParamIn).wRatio : 0, //2018-07-13 IVR 有填佔成的時候要 新開B數單，預設 戶口,本金,出碼類,戶口佔成
                            wShareRatio = 0,
                            wCommRate = 0,
                            wCName = UcAgentVM.wAgentCName,
                            wAgentCode_Display = UcAgentVM.wAgentCode_DisPlay
                        });
                    }

                }
            }
            BPlayTranRatioData = BaseIsTelB ? new DataList<GetBPlayTranAgentResult>(BPlayTranRatioData.Where(a => a.wParticipantType != "Operate").ToList()) : BPlayTranRatioData;

            _afterload_Ratio = true;
        }

        private async void Load_Settle_Data() {

            GetBPlayTranSettleRp _u = await __repository.GetBPlayTranSettleAsync(new GetBPlayRt() { pBPlayRefNo = ParamIn.bRefNo });
            if (_u.wRecordCount > 0) {


                txtSettleTitle = String.Format("{0}({1})", Lang.txtSettle, new Share.Helper.Converters.OptionConverter().Convert(_u.wLst.FirstOrDefault().wCustCurrCode, null, Share.Global.OptionLst.CurrCodeLst.Options, null));

                // 暫時唔要.....
                //var _CalQuery = from item in _u.wLst
                //             group item by item.wType into x
                //             select new {
                //                 wType = x.Key
                //                            ,
                //                 wSettleCommission = x.Sum(q => q.wSettleCommission)
                //                            ,
                //                 wSettleRealWinLoss = x.Sum(q => q.wSettleRealWinLoss)
                //             };

                //wAgentComm = _CalQuery.Where(q => q.wType == "CUST").FirstOrDefault().wSettleCommission ?? 0;
                //wAgentSalary = _CalQuery.Where(q => q.wType == "COMP").FirstOrDefault().wSettleRealWinLoss ?? 0;

                String _AgentCode = _u.wLst.Where(q => q.wType == "CUST").FirstOrDefault().wAgentCode;

                string[] _mthcomm = new string[] { "MTHCOMM", "MTHCOMMRTN", "LVLMTHCOMM", "REWARDS" };
                //string[] _mthcomm = new string[] { "MTHCOMM", "MTHCOMMRTN", "LVLMTHCOMM" };

                //Update Name 月結
                if (_u.wLst.Where(q => _mthcomm.Contains(q.wType)).Any()) {
                    foreach (var item in _u.wLst.Where(q => _mthcomm.Contains(q.wType))) {
                        if (item.wType == "REWARDS") {
                            item.wBPlayAgentCode_Display = item.wBPlayAgentCode_Display + "(" + Lang.global_txtIsIncludeRewards + ")";
                        } else if (string.IsNullOrEmpty(item.wBPlayAgentCode)) {
                            item.wBPlayAgentCode_Display = item.wBPlayAgentCode_Display + "(" + Lang.txtStoreSettle + ")";
                        } else {
                            item.wBPlayAgentCode_Display = item.wBPlayAgentCode_Display + "(" + Lang.typeSETTLEMENT_Core + ")";
                        }
                    }
                }

                var _SettleQuery = from item in _u.wLst
                                   where (item.wType == "COMP" || _mthcomm.Contains(item.wType)) && item.wBPlayAgentCode_Display != "海外廳"
                                   group item by new { item.wBPlayAgentCode_Display, item.wRatio } into x
                                   select new Model.BPlaySettleModel {

                                       wBPlayAgentCode_Display = x.Key.wBPlayAgentCode_Display
                                                  ,
                                       wRatio = x.Key.wRatio ?? 0
                                                  ,
                                       wSettleCommissionIn = x.Sum(q => q.wBPlayAgentCode == _AgentCode || _mthcomm.Contains(q.wType) ? q.wSettleCommission : 0) ?? 0
                                                  ,
                                       wSettleCommission = x.Sum(q => q.wBPlayAgentCode == _AgentCode || _mthcomm.Contains(q.wType) ? 0 : q.wSettleCommission) ?? 0
                                                  ,
                                       wSettleRealWinLoss = x.Sum(q => q.wSettleRealWinLoss) ?? 0
                                                 ,
                                       wSettleDrink = x.Sum(q => q.wSettleDrink) ?? 0

                                   };

                BPlaySettleData = new ObservableCollection<Model.BPlaySettleModel>(_SettleQuery);
            } else {
                BPlaySettleData = new ObservableCollection<Model.BPlaySettleModel>();
            }
        }

        private async void Load_InOut_Data() {
            if (PageActionType != ActionType.CONTINUE) {
                GetBPlayTranDtlInOutRp _u = await __repository.GetBPlayTranDtlInOutAsync(new GetBPlayRt() { pBPlayTranDtlRID = ParamIn.bRowID });
                if (_u.wRecordCount > 0) {
                    BPlayTranDtlInOutData = new DataList<GetBPlayTranDtlInOutResult>(_u.wLst);
                } else {
                    BPlayTranDtlInOutData = new DataList<GetBPlayTranDtlInOutResult>();
                }
            } else {
                BPlayTranDtlInOutData = new DataList<GetBPlayTranDtlInOutResult>();
            }

            RaisePropertyChanged("wTtlTips");
        }

        private void Show_SecondCurr() {
            VisSecondCurr = !VisSecondCurr;
        }

        private void Add_Ratio() {
            if (UcAgentVM.wAgentCodeIn != null) {
                CreatePopup(typeof(View.Popup.BPlayRatioView), "Pop_BPlayAddRatio", new ModelBase() { bAgentCodeIn = UcAgentVM.wAgentCodeIn, bData = BPlayTranRatioData.Where(q => !string.IsNullOrEmpty(q.wAgentCodeIn)).ToList() }, false);
            }
        }

        private void Add_Tips() {
            BPlayTranDtlInOutData.Add(new GetBPlayTranDtlInOutResult() {
                RowID = 0,
                wBPlayTranDtlRID = BPlayTranDtlData.RowID,
                wInOutType = "TIPS",
                wAmount = 0,
                wCustFxRate = 1,
                wCustFxRateDiv = 1,
                wCustToCompFxRate = 1,
                wCustToCompFxRateDiv = 1,
                wCustToBPlaySiteFxRate = 1,
                wCustToBPlaySiteFxRateDiv = 1,
                wRemark = "",
                wRefNo = BPlayTranDtlData.wRefNo,
                wCustomerRID = BPlayTranDtlData.wCustomerRID,
                wCustCName = BPlayTranDtlData.wCustCName,
                wCustExtName = BPlayTranDtlData.wCustExtName,
                wCurDateTime = DateTime.UtcNow.AddHours(8)
            });
        }

        private void Del_Tips(GetBPlayTranDtlInOutResult pItem) {
            BPlayTranDtlInOutData.Remove(pItem);
        }

        private async void Import_Rolling() {
            GetRollTran_BPlayRp _u = await __repository.GetRollTran_BPlayAsync(new GetBPlayRt() { pBPlayTranDtlRID = BPlayTranDtlData.RowID });
            if (_u.wRecordCount > 0) {
                BPlayTranDtlData.wRolling = _u.wLst.FirstOrDefault().wRolling;
            }
        }

        private bool Before_Save_Data() {
            if (string.IsNullOrEmpty(UcAgentVM.wAgentCodeIn)) {
                ShowMessage(DialogType.Caution, string.Concat(Lang.global_msgInfoInputMissing, ' ', Lang.mAgentCode));
                return false;
            }

            if (string.IsNullOrEmpty(UcCustomerVM.wCustCName)) {
                ShowMessage(DialogType.Caution, string.Concat(Lang.global_msgInfoInputMissing, ' ', Lang.global_txtCustomer));
                return false;
            }

            if (string.IsNullOrEmpty(BPlayTranDtlData.wCapitalType)) {
                ShowMessage(DialogType.Caution, string.Concat(Lang.global_msgInfoInputMissing, ' ', Lang.txtCapitalType));
                return false;
            }

            if (string.IsNullOrEmpty(wRollCombo)) {
                ShowMessage(DialogType.Caution, string.Concat(Lang.global_msgInfoInputMissing, ' ', Lang.txtRollChipOpt));
                return false;
            }

            if (BPlayTranDtlData.wMaxIOUHoldAmt > 0) {

                if (string.IsNullOrEmpty(BPlayTranDtlData.wRollSource)) {
                    ShowMessage(DialogType.Caution, string.Concat(Lang.global_msgInfoInputMissing, ' ', Lang.txtBPlayRollSourceType));
                    return false;
                }

                if (__ChipTTL < BPlayTranDtlData.wMaxIOUHoldAmt && BPlayTranDtlData.wRollSource == "HOLD_STORE" && PageActionType == ActionType.INSERT) {
                    return ShowDialogMessage(Lang.msgBPlayNotenoughStore, DialogType.WarningConfirm);
                }
            }

            if (BPlayTranDtlData.wTelebetTranDtlRowID != null || wTelebetTranDtlRowID != 0) {
                //2019-03-10 R#56561 Fix 電投玩法的B數出現 Warn “好E投B數單不能偷食”
                //電投玩法的B數去掉這個Warn
                bool _isSCMV3BPlay = IsFlow && (FlowCd == "SCMv3_BPlay" || FlowCd == "MTB_BPlay");
                if (BPlayTranDtlData.wIsSecretPlay == 'Y' && !_isSCMV3BPlay) {
                    ShowMessage(DialogType.Caution, Lang.msgBPlayEasyBetCannotSecretPlay);
                    return false;
                }
            }

            if (BPlayTranDtlData.wIsMaxIOU == 'Y' && BPlayTranDtlData.wCompNo > 0 && BPlayTranRatioData.Where(q => q.wAgentCodeIn == UcAgentVM.wAgentCodeIn).Select(s => s.wRatio).FirstOrDefault() > 99) {
                ShowMessage(DialogType.Caution, string.Concat(Lang.msgRatioLargerThan, 99));
                return false;
            }


            if (string.IsNullOrEmpty(BPlayTranDtlData.wSourceCurrCode)) {
                ShowMessage(DialogType.Caution, string.Concat(Lang.global_msgInfoInputMissing, ' ', Lang.txtCompRateCurrCode));
                return false;
            }

            if (BPlayTranRatioData != null && BPlayTranRatioData.Where(s => !string.IsNullOrEmpty(s.wAgentCodeIn) && s.wRatio > 0).Any()) {
                bool _isCanBPlayMaxRatio = CheckCanBPlayMaxRatio(UcCompanyVM.wCompNo, UcCompanyVM.wCageCodeIn, BPlayTranDtlData.wCapitalType, BPlayTranDtlData.wCustType, BPlayTranDtlData.wPlayType, BPlayTranDtlData.wChipCode, BPlayTranDtlData.wCustCurrCode, BPlayTranRatioData.Where(s => !string.IsNullOrEmpty(s.wAgentCodeIn) && s.wRatio > 0).ToList(), BPlayTranDtlData.wPeriodCodeIn);
                if (_isCanBPlayMaxRatio == false) {
                    return false;
                }
            }
            return true;
        }

        private void Save_Data(bool IsPrint = false) {

            LogFatal(
                    "\r\n" +
                    string.Concat("\r\n DateTime : ", DateTime.UtcNow.AddHours(8)) +
                    string.Concat("\r\n session : ", LoginInfo.wLoginGuid, " ", LoginInfo.wUserId) +
                    string.Concat("\r\n Process : ", "BPlayDtlViewModel Save_Data() ) IS START") +
                    "\r\n"
                );

            //Final Check is SecretPlay
            _isAdminMode = false;
            Set_IsSecretPlay();
            Set_ForeignType();

            BPlayTranDtlData.wAgentCodeIn = UcAgentVM.wAgentCodeIn;
            BPlayTranDtlData.wUpdBy = UpdateUserRid ?? 0;
            BPlayTranDtlData.wAuthBy = UpdateAuthRid ?? 0;

            BPlayTranDtlData.wCompNo = UcCompanyVM.wCompNo;
            BPlayTranDtlData.wGameSite = UcCompanyVM.wCompNo;

            BPlayTranDtlData.wCustomerRID = UcCustomerVM.wCustomerRID;
            BPlayTranDtlData.wCustCName = UcCustomerVM.wCustCName;

            BPlayTranDtlData.wCurrCode = BPlayTranDtlData.wCustCurrCode;

            BPlayTranDtlData.wCapLimit = (BPlayTranDtlData.wCapLimitAmt > 0 ? 'Y' : 'N');
            BPlayTranDtlData.wIsDiffRate = BPlayTranDtlData.wIsDiffRate == char.MinValue ? 'N' : BPlayTranDtlData.wIsDiffRate;

            BPlayTranDtlData.wSourceCurrCode = BPlayTranDtlData.wRateType == 'D' ? BPlayTranDtlData.wCurrCode : BPlayTranDtlData.wSourceCurrCode;

            BPlayTranDtlData.PitTranRequestRID = PitRequestRID;

            if (BPlayTranDtlData.wRollAmount == 0 || BPlayTranDtlData.wCapitalTemp > 0) {
                BPlayTranDtlData.wRollAmount = (BPlayTranDtlData.wCapitalTemp ?? 0) > 0 ? BPlayTranDtlData.wCapitalTemp ?? 0 : BPlayTranDtlData.wCapital;
            }

            BPlayModelExtend bExt = null;
            if (IsFlow) {
                if (((BPlayModel)ParamIn).bFlowCd == "SCMv3_BPlay") { //&& PageActionType == ActionType.INSERT) {   //2019-03-18 後面有判斷，update也要處理
                    bExt = new BPlayModelExtend() {
                        pTelebetTranDtlRowID = ((BPlayModel)ParamIn).wTelebetTranDtlRowID,
                        pFlowCd = "SCMv3_BPlay"
                    };
                }
                if (((BPlayModel)ParamIn).bFlowCd == "MTB_BPlay") { //&& PageActionType == ActionType.INSERT) {   //2019-03-18 後面有判斷，update也要處理
                    bExt = new BPlayModelExtend() {
                        pTelebetTranDtlRowID = ((BPlayModel)ParamIn).wTelebetTranDtlRowID,
                        pFlowCd = "MTB_BPlay"
                    };
                }
            }

            SetBPlayRp _u = __repository.SetBPlay(new SetBPlayRt() {
                bMainCompNo = LoginInfo.wCompMainNo,

                pBPlayTranDtl_Lst = new List<GetBPlayTranDtlResult>() { BPlayTranDtlData }.ToArray(),
                pBPlayTranAgent_Lst = BPlayTranRatioData.GetChange().ToArray(),
                pBPlayTranDtlInOut_Lst = BPlayTranDtlInOutData.GetChange().ToArray(),
                pBPlayModelExtend = bExt
            });

            /*OP#476 追蹤用 */
            if (_u == null)
            {
                LogFatal(
                    "\r\n" +
                    string.Concat("\r\n DateTime : ", DateTime.UtcNow.AddHours(8)) +
                    string.Concat("\r\n session : ", LoginInfo.wLoginGuid, " ", LoginInfo.wUserId) +                    
                    string.Concat("\r\n Process : ", "BPlayDtlViewModel Save_Data() ) _u IS NULL") +
                    "\r\n"
                );
            }

            if (_u.ErrCode == 0) {

                BPlayTranDtlData.wRefNo = _u.wLst.FirstOrDefault().BPlayRefNo;

                /*OP#476 追蹤用 */
                if (BPlayTranDtlData.wRefNo == null)
                {
                    LogFatal(
                        "\r\n" +
                        string.Concat("\r\n DateTime : ", DateTime.UtcNow.AddHours(8)) +
                        string.Concat("\r\n session : ", LoginInfo.wLoginGuid, " ", LoginInfo.wUserId) +
                        string.Concat("\r\n ErrCode : ", _u.ErrCode) +
                        string.Concat("\r\n Process : ", "BPlayDtlViewModel Save_Data() BPlayTranDtlData.wRefNo IS NULL") +
                        "\r\n"
                    );
                }

                // SCM V2 Update RefNo to TranDtl record
                if (IsFlow) {
                    if ((((BPlayModel)ParamIn).bFlowCd) == "TelebetB_V2") {
                        UpdateTelebetTranDtl(_u.wLst.FirstOrDefault().BPlayRefNo);
                    }
                }

                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                Run_CloseCommand(PopupResultType.Success);

                if (IsPrint) {
                    Print_Data();
                }

                if (IsFlow && (PageActionType == ActionType.INSERT || BPlayTranDtlData.wStatusBPlay == "5" || (PageActionType == ActionType.CONTINUE && BPlayTranDtlData.wStatusBPlay != "6"))) {
                    int? _SpNextSeq = null;

                    if (PageActionType == ActionType.CONTINUE && BPlayTranDtlData.wStatusBPlay != "5") {
                        _SpNextSeq = 4;
                    }
                    if (IsFlow) {
                        if (BPlayTranDtlData.wCapitalType == "C" && ((((BPlayModel)ParamIn).bFlowCd) == "TelebetB_V2"))
                            _SpNextSeq = 5;
                    }

                    Set_FlowPage(new FlowModel() {
                        bFunctionCd = FunctionCd,
                        bFlowCd = FlowCd,
                        bActionType = ActionType.EDIT,
                        pBPlayRefNo = _u.wLst.FirstOrDefault().BPlayRefNo,
                        pCapitalType = BPlayTranDtlData.wCapitalType,
                        pCapLimit = BPlayTranDtlData.wCapLimit ?? 'N',
                        pBPlayRollSource = BPlayTranDtlData.wRollSource,
                        pRateType = BPlayTranDtlData.wRateType,
                        pTelebetTranDtlRowID = wTelebetTranDtlRowID,
                        pSourceCurrCode = BPlayTranDtlData.wSourceCurrCode
                    }, false, _SpNextSeq);

                } else if (IsFlow) {

                    // ReLoad
                    Set_FlowPage(new FlowModel() {
                        bFunctionCd = FunctionCd,
                        bFlowCd = FlowCd,
                        bActionType = ActionType.EDIT,
                        pBPlayRefNo = _u.wLst.FirstOrDefault().BPlayRefNo,
                        pCapitalType = BPlayTranDtlData.wCapitalType,
                        pCapLimit = BPlayTranDtlData.wCapLimit ?? 'N',
                        pBPlayRollSource = BPlayTranDtlData.wRollSource,
                        pRateType = BPlayTranDtlData.wRateType,
                        pTelebetTranDtlRowID = wTelebetTranDtlRowID,
                        pSourceCurrCode = BPlayTranDtlData.wSourceCurrCode
                    }, true);

                }

                Save_Comm_Rate_History(_u.wLst.FirstOrDefault().BPlayRefNo);

            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + _u.msg);
            }
        }

        private async void Print_Data() {
            if (BPlayTranDtlData == null) {
                ShowMessage(DialogType.Information, Lang.global_msgErrHasNoDataToPrint);
                return;
            }

            var rt = new GetRptBPlayConfirmSheetRt() {
                pRefNo = BPlayTranDtlData.wRefNo
            };
            var rp = await __repository.GetRptBPlayConfirmSheet(rt);
            if (rp.msg != "OK" || rp.wLst == null || rp.wLst.Count() == 0) {
                ShowMessage(DialogType.Information, Lang.global_msgErrHasNoDataToPrint);
                return;
            }
            var e = rp.wLst.First();
            #region Confirm Sheet
            //var _printObj = new PrintPreviewConfirmSheetMessage() {
            //    RowID = -1,
            //    wCompGroupID = LoginInfo.wCompGroupID,
            //    wCompNo = LoginInfo.wCompNo,
            //    wLineGrp = LoginInfo.wLineGrp,
            //    wTableName = "PrintPreviewConfirmSheet",

            //    wCapitalCommission = e.wCapitalCommission,
            //    wCapitalRealWinLoss = e.wCapitalRealWinLoss,
            //    wCapitalWinLoss = e.wCapitalWinLoss,
            //    wRemark = e.wRemark,
            //    wRolling = e.wRolling,
            //    wSettleDateTime = e.wSettleDateTime,
            //    wTableCheckOutAmt = e.wTableCheckOutAmt,
            //    wTips = e.wTips,
            //    wTipsStr = e.wTipsStr,
            //    wWinLoss = e.wWinLoss
            //};

            //CreatePopup(typeof(RollsMary.BPlay.View.Popup.PrintPreviewConfirmSheet), "", new ModelBase() { bData = _printObj });
            #endregion Confirm Sheet

            #region Print B Play Slip
            DateTimeToLocalConverter _localDatetimeConverter = new DateTimeToLocalConverter();

            string richTextData = LoginInfo.wLineGrpCompCName + "\r\n";
            richTextData += Lang.wAgent + ": " + UcAgentVM.wAgentCode + "\r\n";

            richTextData += Lang.txtNumber + ": " + BPlayTranDtlData.wRefNo + (BPlayTranDtlData.wIsSecretPlay == 'Y' ? "^" : "") + "\r\n";
            richTextData += Lang.txtBPlayRatio + ": " + e.wRatio.ToString(ConstantString.STR_AMT_FORMAT) + "%\r\n";
            richTextData += Lang.global_txtCapital + ": " + Func.GetValueByBase(BPlayTranDtlData.wCapital).ToString(ConstantString.STR_AMT_FORMAT) + "\r\n";
            richTextData += Lang.global_txtCapLimitAmt + " : " + Func.GetValueByBase(BPlayTranDtlData.wCapLimitAmt).ToString(ConstantString.STR_AMT_FORMAT) + "\r\n";

            richTextData += Lang.wDate + ": " + ((DateTime)_localDatetimeConverter.Convert(e.wCurDateTime, null, null, null)).ToString(ConstantString.STR_DATETIME) + "\r\n";

            rtbPrintBPlayContenttxt = richTextData;

            BasePrintSlip(rtbPrintBPlayContenttxt, LoginInfo.wPrinterRolling);
            #endregion Print B Play Slip
        }

        private async void Cal_Commission() {
            if ((PageActionType == ActionType.INSERT) ||
                ((PageActionType == ActionType.EDIT) && (IsEnabled == BPlayStatusType.NEW || IsEnabled == BPlayStatusType.EDIT))
                && _afterload_Data && _afterload_Ratio) {

                if (PageActionType == ActionType.INSERT) {
                    _afterCommRateInit = true;
                }

                Set_IsSecretPlay();

                GetBPlayCommRp _u = await __repository.GetBPlayCommAsync(new GetBPlayCommRt() {
                    pCompNo = UcCompanyVM.wCompNo,
                    bCageCodeIn = UcCompanyVM.wCageCodeIn,
                    pCapitalType = BPlayTranDtlData.wCapitalType,
                    pCustType = BPlayTranDtlData.wCustType ?? 'N',
                    pAgentRatio = BPlayTranRatioData.Where(q => q.wAgentCodeIn == UcAgentVM.wAgentCodeIn).Select(s => s.wRatio).FirstOrDefault(),
                    pCurDateTime = BPlayTranDtlData.wCurDateTime,
                    pChipCode = BPlayTranDtlData.wChipCode,
                    pCurrCode = BPlayTranDtlData.wCustCurrCode,
                    pPlayType = BPlayTranDtlData.wPlayType,
                    pAgentCodeIn = UcAgentVM.wAgentCodeIn,
                    pIsSecretPlay = BPlayTranDtlData.wIsSecretPlay,
                    pPeriodCodeIn = BPlayTranDtlData.wPeriodCodeIn
                });


                if (_u.wRecordCount > 0) {

                    bool _OP1324_ON = SysInfo.mSysTable.Where(q => q.wItemCode == "IS_OP1324_ON" && q.wType == "SYS").Select(s => s.wValue).FirstOrDefault() == "Y" ? true : false;

                    if (_OP1324_ON) {
                        //2017-02-03 偷食拎月結佣金 
                        BPlayTranDtlData.wCommRate = _u.wLst.FirstOrDefault().wCommRate;
                        BPlayTranDtlData.wDrinkRate = _u.wLst.FirstOrDefault().wConsumeRate;
                        BPlayTranDtlData.wRewardCommRate = _u.wLst.FirstOrDefault().wRewardCommRate;
                    } else {

                        //偷食...食津變佣金
                        if (BPlayTranDtlData.wIsSecretPlay == 'Y') {
                            BPlayTranDtlData.wCommRate = _u.wLst.FirstOrDefault().wCommRate + _u.wLst.FirstOrDefault().wConsumeRate;
                            BPlayTranDtlData.wDrinkRate = 0;
                        } else {
                            BPlayTranDtlData.wCommRate = _u.wLst.FirstOrDefault().wCommRate;
                            BPlayTranDtlData.wDrinkRate = _u.wLst.FirstOrDefault().wConsumeRate;
                        }
                        BPlayTranDtlData.wRewardCommRate = _u.wLst.FirstOrDefault().wRewardCommRate;
                    }


                    //-----------------------------------------------------------------------------------

                    BPlayTranDtlData.wForeignType = _u.wLst.FirstOrDefault().wForeignType;
                    BPlayTranDtlData.wForeignCommRate = _u.wLst.FirstOrDefault().wForeignCommRate;
                    BPlayTranDtlData.wIsDiffRate = _u.wLst.FirstOrDefault().wIsDiffRate ?? 'N';
                } else {
                    BPlayTranDtlData.wCommRate = 0;
                    BPlayTranDtlData.wDrinkRate = 0;
                    BPlayTranDtlData.wRewardCommRate = 0;

                    BPlayTranDtlData.wForeignType = 'N';
                    BPlayTranDtlData.wForeignCommRate = 0;
                    BPlayTranDtlData.wIsDiffRate = 'N';
                }

                if (_afterCommRateInit) {
                    SetCommRateHistory(_afterCommRateInit);
                    _afterCommRateInit = false;
                }
            }
        }

        private void Set_IsSecretPlay() {
            //Auto Set 偷食
            BPlayTranDtlData.wIsSecretPlay = BPlayTranRatioData.Where(q => q.wAgentCodeIn == UcAgentVM.wAgentCodeIn).Select(s => s.wRatio).FirstOrDefault() > 0 ? 'N' :
                BPlayTranRatioData.Where(q => q.wAgentCodeIn != UcAgentVM.wAgentCodeIn & q.wParticipantName != "公司" & q.wParticipantName != "營運").Count() > 0 ? 'Y' : 'N';
        }

        private void Set_ForeignType() {
            GetBPlayCommRp _u = __repository.GetBPlayComm(new GetBPlayCommRt() {
                pCompNo = UcCompanyVM.wCompNo,
                pCapitalType = BPlayTranDtlData.wCapitalType,
                pCustType = BPlayTranDtlData.wCustType ?? 'N',
                pAgentRatio = BPlayTranRatioData.Where(q => q.wAgentCodeIn == UcAgentVM.wAgentCodeIn).Select(s => s.wRatio).FirstOrDefault(),
                pCurDateTime = BPlayTranDtlData.wCurDateTime,
                pChipCode = BPlayTranDtlData.wChipCode,
                pCurrCode = BPlayTranDtlData.wCustCurrCode,
                pPlayType = BPlayTranDtlData.wPlayType
            });

            if (_u.wRecordCount > 0) {
                BPlayTranDtlData.wForeignType = _u.wLst.FirstOrDefault().wForeignType;
                BPlayTranDtlData.wForeignCommRate = _u.wLst.FirstOrDefault().wForeignCommRate;
            } else {
                BPlayTranDtlData.wForeignType = 'N';
                BPlayTranDtlData.wForeignCommRate = 0;
            }
        }

        private void Cal_WinLoss() {

            #region Cal Win Loss 

            decimal _LastCheckOutAmt = 0;
            decimal _LastCapital = 0;
            decimal _CurrentCheckOutAmt = BPlayTranDtlData.wTableCheckOutAmt ?? 0;
            decimal _CurrentCapital = BPlayTranDtlData.wCapital;
            decimal _CurrentTipsAmt = BPlayTranDtlData.wTips ?? 0;
            decimal _CurrentCashAmt = BPlayTranDtlData.wBPlayCashAmt ?? 0;

            if (BPlayTranDtlDataLst.Where(q => q.wSeqNo == (BPlayTranDtlData.wSeqNo - 1)).Any()) {
                GetBPlayTranDtlResult _data = BPlayTranDtlDataLst.Where(q => q.wSeqNo == (BPlayTranDtlData.wSeqNo - 1)).FirstOrDefault();
                _LastCheckOutAmt = _data.wTableCheckOutAmt ?? 0;
                _LastCapital = _data.wCapital;
            }
            // 今場離枱 - (上場離枱 + 今場本金 - 上場本金) 
            BPlayTranDtlData.wWinLoss = _CurrentCheckOutAmt - (_LastCheckOutAmt + _CurrentCapital - _LastCapital);

            // 2019-01-02
            // 原輸嬴數 = 離枱數 - 本金 + 水錢
            // 更改後輸嬴數 = 離枱數 - 本金 + 水錢 + 取現
            //BPlayTranDtlData.wWinLoss = _CurrentCheckOutAmt - (_LastCheckOutAmt + _CurrentCapital - _LastCapital) + _CurrentTipsAmt + _CurrentCashAmt;


            #endregion

        }

        private async void Cal_MaxIOU() {
            if (PageActionType == ActionType.INSERT) {
                if (BPlayTranDtlData.wIsMaxIOU == 'Y' && BPlayTranDtlData.wCompNo > 0 && UcAgentVM.wAgentCodeIn != null && BPlayTranRatioData.Any(q => q.wAgentCodeIn == UcAgentVM.wAgentCodeIn)) {
                    GetAgentBalRp _u = await __repository.GetAgentBalAsync(new GetAgentBal_BPlay() {
                        pCompNo = UcCompanyVM.wCompNo,
                        pCurrCode = BPlayTranDtlData.wCustCurrCode,
                        pAgentCodeIn = UcAgentVM.wAgentCodeIn
                    });

                    if (_u.wRecordCount > 0) {
                        __ChipTTL = Share.Global.Func.MathExt.Round(_u.wLst.Select(q => new { value = q.wStoreCashChip - q.wHoldChipAmt ?? 0 }).FirstOrDefault().value / 10000, 1) * 10000;
                    } else {
                        __ChipTTL = 0;
                    }

                    decimal pAgentRatio = BPlayTranRatioData.Where(q => q.wAgentCodeIn == UcAgentVM.wAgentCodeIn).FirstOrDefault().wRatio;

                    if (pAgentRatio > 99) {
                        ShowMessage(DialogType.Caution, string.Concat(Lang.msgRatioLargerThan, 99));
                    } else if (pAgentRatio > 0) {
                        decimal Maxiou = (BPlayTranDtlData.wMaxIOUHoldAmt * 10000) / ((100 - pAgentRatio) / 100);
                        Maxiou = Share.Global.Func.MathExt.Round(Maxiou / 10000, 1);
                        // 帳房要求轉至百位..
                        BPlayTranDtlData.wCapital = Math.Truncate(Maxiou / 100) * 100;
                    }

                }


            }
        }

        private async void Cal_MaxIOU_Add() {
            if (BPlayTranDtlData.wIsMaxIOU == 'Y' && BPlayTranDtlData.wCompNo > 0 && UcAgentVM.wAgentCodeIn != null && BPlayTranRatioData.Any(q => q.wAgentCodeIn == UcAgentVM.wAgentCodeIn)) {
                GetAgentBalRp _u = await __repository.GetAgentBalAsync(new GetAgentBal_BPlay() {
                    pCompNo = UcCompanyVM.wCompNo,
                    pCurrCode = BPlayTranDtlData.wCustCurrCode,
                    pAgentCodeIn = UcAgentVM.wAgentCodeIn
                });

                if (_u.wRecordCount > 0) {
                    __ChipTTL = Share.Global.Func.MathExt.Round(_u.wLst.Select(q => new { value = q.wStoreCashChip - q.wHoldChipAmt ?? 0 }).FirstOrDefault().value / 10000, 1) * 10000;
                } else {
                    __ChipTTL = 0;
                }

                decimal pAgentRatio = BPlayTranRatioData.Where(q => q.wAgentCodeIn == UcAgentVM.wAgentCodeIn).FirstOrDefault().wRatio;

                if (pAgentRatio > 99) {
                    ShowMessage(DialogType.Caution, string.Concat(Lang.msgRatioLargerThan, 99));
                } else if (pAgentRatio > 0) {
                    decimal Maxiou = (BPlayTranDtlData.wMaxIOUHoldAmtTemp * 10000) / ((100 - pAgentRatio) / 100);
                    Maxiou = Share.Global.Func.MathExt.Round(Maxiou / 10000, 1);
                    // 帳房要求轉至百位..
                    BPlayTranDtlData.wCapitalTemp = Math.Truncate(Maxiou / 100) * 100;
                }
            }
        }

        private async void Cal_MaxIOU_Add_ByCapital() {
            if (BPlayTranDtlData.wIsMaxIOU == 'Y' && BPlayTranDtlData.wCompNo > 0 && UcAgentVM.wAgentCodeIn != null && BPlayTranRatioData.Any(q => q.wAgentCodeIn == UcAgentVM.wAgentCodeIn)) {
                GetAgentBalRp _u = await __repository.GetAgentBalAsync(new GetAgentBal_BPlay() {
                    pCompNo = UcCompanyVM.wCompNo,
                    pCurrCode = BPlayTranDtlData.wCustCurrCode,
                    pAgentCodeIn = UcAgentVM.wAgentCodeIn
                });

                if (_u.wRecordCount > 0) {
                    __ChipTTL = Share.Global.Func.MathExt.Round(_u.wLst.Select(q => new { value = q.wStoreCashChip - q.wHoldChipAmt ?? 0 }).FirstOrDefault().value / 10000, 1) * 10000;
                } else {
                    __ChipTTL = 0;
                }

                decimal pAgentRatio = BPlayTranRatioData.Where(q => q.wAgentCodeIn == UcAgentVM.wAgentCodeIn).FirstOrDefault().wRatio;

                if (pAgentRatio > 99) {
                    ShowMessage(DialogType.Caution, string.Concat(Lang.msgRatioLargerThan, 99));
                } else if (pAgentRatio > 0) {
                    decimal CapitalIOU = ((BPlayTranDtlData.wCapitalTemp ?? 0) * 10000) * ((100 - pAgentRatio) / 100);
                    CapitalIOU = CapitalIOU / 10000;
                    BPlayTranDtlData.wMaxIOUHoldAmtTemp = Share.Global.Func.MathExt.Round(CapitalIOU, 1);
                }
            }
        }

        private void Call_Settle() {

            CreatePopup(typeof(View.Popup.BPlaySettleView), "Pop_BPlaySettle", new ModelBase() {
                bRt = new SetBPlaySettleRt() {
                    bMainCompNo = LoginInfo.wCompMainNo,
                    pRefNo = BPlayTranDtlData.wRefNo,
                    pIsSettle = "Y",
                    pIsReGen = "N",
                    pIsDelete = "N",
                    pIsAdminMode = _isAdminMode,
                    pIsByPassMthComm = 'N',
                    pIsSecretPlay = BPlayTranDtlData.wIsSecretPlay == 'Y'

                }
            }, false);
        }

        private void Call_Exchange() {

            if (BPlayTranDtlData == null || BPlayTranDtlData.wStatusBPlay != "11") {
                ShowMessage(DialogType.Information, Lang.global_txtSettleStatusOutstanding);
            } else {
                CreatePopup(typeof(View.Popup.BPlayExchangeView), "Pop_BPlayExchange", new BPlayModel() {
                    pCanExchange = BPlayTranDtlData.wExchangeStatus == 'Y' ? false : true,
                    bRt = new SetBPlayExchangeRt() {
                        bMainCompNo = LoginInfo.wCompMainNo,
                        bMainCageCodeIn = LoginInfo.wCageMainCodeIn,
                        bMainCounter = LoginInfo.wCounterMain,
                        pBPlayTranRID = BPlayTranDtlData.wBPlayTranRID,
                        pCompNo = LoginInfo.wCompNo,
                        bCageCodeIn = LoginInfo.wCageCodeIn,
                        bCounter = LoginInfo.wCounter,
                        pRunInsert = 'N',
                        pGuid = "",
                        pIsRtnTable = 'Y',
                        pRtnTable = null
                    }
                }, false);
            }
        }

        private void Cal_Amount() {
            BPlayTranDtlData.wAmount = BPlayTranDtlData.wCapital *
                (BPlayTranDtlData.wCapitalFxRate == 0 ? 1 : BPlayTranDtlData.wCapitalFxRate) *
                (BPlayTranDtlData.wCustFxRate == 0 ? 1 : BPlayTranDtlData.wCustFxRate) /
                (BPlayTranDtlData.wCapitalFxRateDiv == 0 ? 1 : BPlayTranDtlData.wCapitalFxRateDiv) /
                (BPlayTranDtlData.wCustFxRateDiv == 0 ? 1 : BPlayTranDtlData.wCustFxRateDiv) ?? 0;

            BPlayTranDtlData.wCapitalToCompFxRate = BPlayTranDtlData.wCapitalFxRate;
            BPlayTranDtlData.wCustToCompFxRate = BPlayTranDtlData.wCustFxRate;
            BPlayTranDtlData.wCapitalToCompFxRateDiv = BPlayTranDtlData.wCapitalFxRateDiv;
            BPlayTranDtlData.wCustToCompFxRateDiv = BPlayTranDtlData.wCustFxRateDiv;

        }

        private void CheckAdminAction() {
            RaisePropertyChanged("AdminAction");
            if (AdminAction == "#" + _adminActionCode + "#") {

                BPlayTranDtlData.wIsAdminMode = "Y";
                _isAdminMode = true;
                AdminAction = string.Empty;
                ShowMessage(DialogType.Information, "ADMIN MODE");

                IsEnabled = BPlayStatusType.ADMINMODE;
                IsEnabled_ExChangeStatus = BPlayStatusType.EXCHANGESTATUS_On;
                Set_CommandEnable(CommandLst.SaveCommand, true);

                // BPlay Status 
                // 1 設定中, 2 要求開場, 
                // 3 要求修改, 4 要求取消, 5 要求加彩, 6 要求離場
                // 9 已取消, 10 已離場, 11 己結算
                //switch (BPlayTranDtlData.wStatusBPlay) {
                //    case "1":
                //    case "2":
                //        StatusBPlaySource = Share.Global.OptionLst.BPlay.BPlayStatusLst.Options_Notconfirm;
                //        break;

                //    case "3":
                //    case "4":
                //    case "5":
                //    case "6":
                //        StatusBPlaySource = Share.Global.OptionLst.BPlay.BPlayStatusLst.Options_NotApp;
                //        break;
                //}
                string tmpStatusBPlay = BPlayTranDtlData.wStatusBPlay;
                StatusBPlaySource = Share.Global.OptionLst.BPlay.BPlayStatusLst.Options;
                BPlayTranDtlData.wStatusBPlay = tmpStatusBPlay;
            }
        }

        private async void Save_Comm_Rate_History(string pRefNo) {
            try {
                if (CommRateHistory == null || string.IsNullOrEmpty(pRefNo))
                    return;

                if (CommRateHistory.wCommRateFrom == CommRateHistory.wCommRateTo
                    && CommRateHistory.wDrinkRateFrom == CommRateHistory.wDrinkRateTo
                    && CommRateHistory.wRewardCommRateFrom == CommRateHistory.wRewardCommRateTo)
                    return;

                CommRateHistory.RowID = 0;
                CommRateHistory.wRefNo = pRefNo;
                CommRateHistory.wUpdDt = DateTime.UtcNow.AddHours(8);
                CommRateHistory.wUpdBy = base.UpdateUserRid ?? 0;
                CommRateHistory.RecordState = "I";

                SetBPlayTranCommRateHistoryRt _rt = new SetBPlayTranCommRateHistoryRt() {
                    pLst = new GetBPlayTranCommRateHistoryResult[] { CommRateHistory },
                    bMainCompNo = LoginInfo.wCompNo
                };
                SetBPlayTranCommRateHistoryRp _rp = await __repository.SetBPlayTranCommRateHistoryAsync(_rt);

                if (_rp.ErrCode != 0) {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + _rp.msg);
                }

            } catch (Exception) {
            }
        }

        private void SetCommRateHistory(bool pIsReset) {
            if (pIsReset) {
                CommRateHistory.wCommRateFrom = BPlayTranDtlData.wCommRate;
                CommRateHistory.wCommRateTo = BPlayTranDtlData.wCommRate;
                CommRateHistory.wDrinkRateFrom = BPlayTranDtlData.wDrinkRate;
                CommRateHistory.wDrinkRateTo = BPlayTranDtlData.wDrinkRate;
                CommRateHistory.wRewardCommRateFrom = BPlayTranDtlData.wRewardCommRate;
                CommRateHistory.wRewardCommRateTo = BPlayTranDtlData.wRewardCommRate;
            } else {
                CommRateHistory.wCommRateTo = BPlayTranDtlData.wCommRate;
                CommRateHistory.wDrinkRateTo = BPlayTranDtlData.wDrinkRate;
                CommRateHistory.wRewardCommRateTo = BPlayTranDtlData.wRewardCommRate;
            }
        }

        private bool CheckCanBPlayMaxRatio(int pCompNo, string pCageCodeIn, string pCapitalType, char? pCustType, string pPlayType, string pChipCode, string pCurrCode, List<GetBPlayTranAgentResult> pAgentRatioList, string pPeriodCodeIn) {
            bool _isCanBPlayMaxRatio = true;
            try {
                List<CheckCanBPlayMaxRatioModel> _modelList = new List<CheckCanBPlayMaxRatioModel>();
                if (pAgentRatioList != null && pAgentRatioList.Count > 0) {
                    pAgentRatioList.ForEach(s => _modelList.Add(new CheckCanBPlayMaxRatioModel() {
                        CompNo = pCompNo,
                        CageCodeIn = pCageCodeIn,
                        CapitalType = pCapitalType,
                        CustType = pCustType,
                        PlayType = pPlayType,
                        ChipCode = pChipCode,
                        CurrCode = pCurrCode,
                        AgentCodeIn = s.wAgentCodeIn,
                        Ratio = s.wRatio,
                        PeriodCodeIn = pPeriodCodeIn
                    }));
                }
                CheckCanBPlayMaxRatioRt _rt = new CheckCanBPlayMaxRatioRt() { pLst = _modelList.ToArray() };
                CheckCanBPlayMaxRatioRp _u = __repository.CheckCanBPlayMaxRatio(_rt);
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        string AgentListStr = string.Join(Environment.NewLine, _u.wLst.Select(s => s.AgentCode_Display).ToArray());
                        if (MessageBox.Show(Lang.global_msgInfoAskCanBPlayMaxRatio + Environment.NewLine + AgentListStr, Lang.msgAskConfirm, MessageBoxButton.OKCancel) == MessageBoxResult.OK) {
                        } else {
                            _isCanBPlayMaxRatio = false;
                        }
                    }
                } else {
                    _isCanBPlayMaxRatio = false;
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } catch (Exception ex) {
                _isCanBPlayMaxRatio = false;
                ShowMessage(DialogType.Error, ex.Message);
            }
            return _isCanBPlayMaxRatio;
        }


        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            if (pRtnType == PopupResultType.Success) {
                switch (pFunctionCd) {

                    case ViewModelCode.BPLAY_RATIO:
                        //Ratio

                        foreach (var item in (List<GetBPlayTranAgentResult>)pRtn.bData) {
                            if (!BPlayTranRatioData.Where(q => q.wAgentCodeIn == item.wAgentCodeIn).Any()) {
                                BPlayTranRatioData.Add(item);
                            }
                        }

                        List<GetBPlayTranAgentResult> _tmpRemoveLst = BPlayTranRatioData.Where(q => !string.IsNullOrEmpty(q.wAgentCodeIn)).ToList();
                        foreach (var item in _tmpRemoveLst) {
                            if (!((List<GetBPlayTranAgentResult>)pRtn.bData).Where(q => q.wAgentCodeIn == item.wAgentCodeIn).Any()) {
                                BPlayTranRatioData.Remove(item);
                            }
                        }

                        break;

                    case ViewModelCode.BPLAY_SETTLE:
                    case ViewModelCode.BPLAY_EXCHANGE:
                        Run_CloseCommand(PopupResultType.Success);
                        if (IsFlow) {
                            // ReLoad
                            Set_FlowPage(new FlowModel() {
                                bFunctionCd = FunctionCd,
                                bFlowCd = FlowCd,
                                bActionType = ActionType.EDIT,
                                pBPlayRefNo = BPlayTranDtlData.wRefNo,
                                pCapitalType = BPlayTranDtlData.wCapitalType,
                                pCapLimit = BPlayTranDtlData.wCapLimit ?? 'N',
                                pBPlayRollSource = BPlayTranDtlData.wRollSource,
                                pRateType = BPlayTranDtlData.wRateType,
                                pTelebetTranDtlRowID = wTelebetTranDtlRowID
                            }, true);
                        }
                        break;
                    case ViewModelCode.POPUPUPLOADFILE:
                        UcPhotoVM.wRefRID = BPlayTranDtlData.wBPlayTranRID;
                        break;
                }
            }



            base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);
        }
        #endregion



        private void UpdateTelebetTranDtl(string pRefNo) {
            GetTelebetTranDtlRp _u = __repository.GetTelebetTranDtl(new GetTelebetTranDtlRt() { pRowID = wTelebetTranDtlRowID });

            if (_u.wRecordCount > 0) {
                GetTelebetTranDtlResult _tranDtldata = _u.wLst.FirstOrDefault();
                _tranDtldata.wBPlayRefNo = pRefNo;

                SetTelebetTranDtlRp _setTranDtlRp = __repository.SetTelebetTranDtl(_tranDtldata, 'U');
            }
        }
    }

    public enum BPlayStatusType {
        NEW,                // 新單
        EDIT,               // 修改
        CANCEL,             // 取消        
        EXIT,               // 離場
        SETTLE,             // 結算

        CONTINUE_NEW,       // 續場修改
        CONTINUE_EDIT,       // 續場修改

        EXCHANGESTATUS_On,
        EXCHANGESTATUS_Off,

        BTNEXCHANGE_On,
        BTNEXCHANGE_Off,

        ADMINMODE,
        VIEW
    }

    public sealed class IsEnabledConverter : System.Windows.Data.IValueConverter {

        public object Convert(object value, Type targetType, object parameter, System.Globalization.CultureInfo culture) {

            #region New List 新單

            string[] _New_List = new string[]{
                "wGunterID"
                ,"wPlayType"
                ,"wGunterLogin"
                ,"wGunterPassword"
                ,"wAgentCodeIn"
                ,"wExternalAgentCodeName"
                ,"wTableName"
                ,"wCustType"
                ,"wCustCName"
                ,"wGuarantor"
                //,"wIsSecretPlay"
                //,"wGameSite"
                ,"wChipCode"
                //,"wForeignType"
                ,"wCapitalType"
                ,"wMaxIOUHoldAmt"
                //,"wIsMaxIOU"
                ,"wCapital"
                ,"wOnTableCapitalAmt"
                ,"wCapLimitAmt"
                ,"wOpenBalanceRemark"

                //第二貨幣
                ,"btnShowCapitalFxRate"

                //本金貨幣
                ,"wCapitalCurrCode"
                ,"wCapitalFxRate"
                ,"wCapitalFxRateDiv"

                //客人貨幣
                //,"wCustCurrCode"
                ,"wCustFxRate"
                ,"wCustFxRateDiv"

                //結算貨幣
                //,"wAmount"
                ,"wLocalFxRate"
                
                //備註
                ,"wRemark"
                ,"wFollowStaff"
                ,"wStatusBPlay"
                ,"wTerminateDate"
                                

                //佔成
                ,"wRatio"
                ,"wShareRatio"
                ,"wCommRate"
                ,"wDrinkRate"
                ,"BtnRatio_Add"
                ,"wRewardCommRate"

                //水錢
                ,"InOut_Del"
                ,"InOut_wAmount"
                ,"InOut_wCustFxRate"
                ,"InOut_wCustFxRateDiv"
                ,"InOut_wCustToForeignSiteFxRate"
                ,"InOut_wCustToForeignSiteFxRateDiv"
                ,"InOut_wRemark"
                ,"BtnInOut_Add"

                //離枱
                ,"wTableCheckOutAmt"
                ,"wRolling"
                ,"btnImportRolling"
                ,"wStoreLocal"
                ,"wIsStoreLocal"
                //,"wExchangeCurrCode"
                ,"wIOURtnDigit"
                ,"wRollSource"
                ,"wRateType"
                ,"wSourceCurrCode"
            };

            #endregion

            #region EDIT List 修改

            string[] _Edit_List = new string[]{
                //"wGunterID"
                //,"wPlayType"
                //,"wGunterLogin"
                //,"wGunterPassword"
                //,"wAgentCodeIn"
                "wExternalAgentCodeName"
                ,"wTableName"
                ,"wCustType"
                //,"wCustCName"
                //,"wGuarantor"
                //,"wIsSecretPlay"
                //,"wGameSite"
                //,"wChipCode"
                //,"wForeignType"
                //,"wCapitalType"
                ,"wMaxIOUHoldAmt"
                //,"wIsMaxIOU"
                ,"wCapital"
                ,"wOnTableCapitalAmt"
                ,"wCapLimitAmt"
                ,"wOpenBalanceRemark"

                //第二貨幣
                ,"btnShowCapitalFxRate"

                //本金貨幣
                //,"wCapitalCurrCode"
                ,"wCapitalFxRate"
                ,"wCapitalFxRateDiv"

                //客人貨幣
                //,"wCustCurrCode"
                ,"wCustFxRate"
                ,"wCustFxRateDiv"

                //結算貨幣
                //,"wAmount"
                ,"wLocalFxRate"
                
                //備註
                ,"wRemark"
                ,"wFollowStaff"
                ,"wStatusBPlay"
                ,"wTerminateDate"                                

                //佔成
                ,"wRatio"
                ,"wShareRatio"
                ,"wCommRate"
                ,"wDrinkRate"
                ,"BtnRatio_Add"
                ,"wRewardCommRate"

                //水錢
                ,"InOut_Del"
                ,"InOut_wAmount"
                ,"InOut_wCustFxRate"
                ,"InOut_wCustFxRateDiv"
                ,"InOut_wCustToForeignSiteFxRate"
                ,"InOut_wCustToForeignSiteFxRateDiv"
                ,"InOut_wRemark"
                ,"BtnInOut_Add"

                //離枱
                ,"wTableCheckOutAmt"
                ,"wRolling"
                ,"btnImportRolling"
                ,"wStoreLocal"
                ,"wIsStoreLocal"
                //,"wExchangeCurrCode"
                ,"wIOURtnDigit"
                ,"wRollSource"

            };

            #endregion

            #region Cancel List 取消

            string[] _Cancel_List = new string[] { };

            #endregion

            #region Exit List 離場

            string[] _Exit_List = new string[]{
                "wRemark"
                ,"wFollowStaff"

                ,"btnSettle"
            };

            #endregion

            #region Settle List 結算

            string[] _Settle_List = new string[] {
                "wRemark"
                ,"wFollowStaff"
            };

            #endregion

            // Continue

            #region Continue New List 新單

            string[] _CONTINUE_New_List = new string[]{
                //"wGunterID"
                //,"wPlayType"
                //,"wGunterLogin"
                //,"wGunterPassword"
                //,"wAgentCodeIn"
                //,"wExternalAgentCodeName"
                "wTableName"
                //,"wCustType"
                //,"wCustCName"
                //,"wGuarantor"
                //,"wIsSecretPlay"
                //,"wGameSite"
                //,"wChipCode"
                //,"wForeignType"
                //,"wCapitalType"
                //,"wMaxIOUHoldAmt"
                //,"wIsMaxIOU"
                //,"wCapital"
                ,"wOnTableCapitalAmt"
                ,"wCapLimitAmt"
                ,"wOpenBalanceRemark"

                //第二貨幣
                //,"btnShowCapitalFxRate"

                //本金貨幣
                //,"wCapitalCurrCode"
                //,"wCapitalFxRate"
                //,"wCapitalFxRateDiv"

                //客人貨幣
                //,"wCustCurrCode"
                //,"wCustFxRate"
                //,"wCustFxRateDiv"

                //結算貨幣
                //,"wAmount"
                ,"wLocalFxRate"
                
                //備註
                ,"wRemark"
                ,"wFollowStaff"
                ,"wStatusBPlay"
                ,"wTerminateDate"
                                

                //佔成
                //,"wRatio"
                //,"wShareRatio"
                //,"wCommRate"
                //,"wDrinkRate"
                //,"BtnRatio_Add"

                //水錢
                ,"InOut_Del"
                ,"InOut_wAmount"
                ,"InOut_wCustFxRate"
                ,"InOut_wCustFxRateDiv"
                ,"InOut_wCustToForeignSiteFxRate"
                ,"InOut_wCustToForeignSiteFxRateDiv"
                ,"InOut_wRemark"
                ,"BtnInOut_Add"

                //離枱
                ,"wTableCheckOutAmt"
                ,"wRolling"
                ,"btnImportRolling"
                ,"wStoreLocal"
                ,"wIsStoreLocal"
                //,"wExchangeCurrCode"
                ,"wIOURtnDigit"
                ,"wRollSource"
            };

            #endregion

            #region Continue Edit List 續場 - 修改

            string[] _CONTINUE_Edit_List = new string[]{
                //"wGunterID"
                //,"wPlayType"
                //,"wGunterLogin"
                //,"wGunterPassword"
                //,"wAgentCodeIn"
                //"wExternalAgentCodeName"
                "wTableName"
                //,"wCustType"
                //,"wCustCName"
                //,"wGuarantor"
                //,"wIsSecretPlay"
                //,"wGameSite"
                //,"wChipCode"
                //,"wForeignType"
                //,"wCapitalType"
                //,"wMaxIOUHoldAmt"
                //,"wIsMaxIOU"
                //,"wCapital"
                //,"wOnTableCapitalAmt"
                ,"wCapLimitAmt"
                ,"wOpenBalanceRemark"

                //第二貨幣
                //,"btnShowCapitalFxRate"

                //本金貨幣
                //,"wCapitalCurrCode"
                //,"wCapitalFxRate"
                //,"wCapitalFxRateDiv"

                //客人貨幣
                //,"wCustCurrCode"
                //,"wCustFxRate"
                //,"wCustFxRateDiv"

                //結算貨幣
                //,"wAmount"
                ,"wLocalFxRate"
                
                //備註
                ,"wRemark"
                ,"wFollowStaff"
                ,"wStatusBPlay"
                ,"wTerminateDate"                                

                //佔成
                //,"wRatio"
                //,"wShareRatio"
                //,"wCommRate"
                //,"wDrinkRate"
                //,"BtnRatio_Add"

                //水錢
                ,"InOut_Del"
                ,"InOut_wAmount"
                ,"InOut_wCustFxRate"
                ,"InOut_wCustFxRateDiv"
                ,"InOut_wCustToForeignSiteFxRate"
                ,"InOut_wCustToForeignSiteFxRateDiv"
                ,"InOut_wRemark"
                ,"BtnInOut_Add"

                //離枱
                ,"wTableCheckOutAmt"
                ,"wRolling"
                ,"btnImportRolling"
                ,"wStoreLocal"
                ,"wIsStoreLocal"
                //,"wExchangeCurrCode"
                ,"wIOURtnDigit"
                ,"wRollSource"
            };

            #endregion


            // Special for "wExchangeStatus"
            #region wExchangeStatus

            string[] _EXCHANGESTATUS_On_List = new string[]{
                "wExchangeStatus"
                };

            #endregion

            // Sperial for "Admin mode"
            #region Admin Mode

            string[] _Admin_Mode_List = new string[]{
                "wGunterID"
                ,"wPlayType"
                ,"wGunterLogin"
                ,"wGunterPassword"
                //,"wAgentCodeIn"
                ,"wExternalAgentCodeName"
                ,"wTableName"
                ,"wCustType"
                ,"wCustCName"
                ,"wGuarantor"
                ,"wIsSecretPlay"
                ,"wGameSite"
                ,"wChipCode" // 出碼類
                //,"wForeignType"
                ,"wCapitalType"
                ,"wMaxIOUHoldAmt"
                //,"wIsMaxIOU"
                ,"wCapital"
                ,"wOnTableCapitalAmt"
                ,"wCapLimitAmt"
                ,"wOpenBalanceRemark"

                //第二貨幣
                ,"btnShowCapitalFxRate"

                //本金貨幣
                ,"wCapitalCurrCode"
                ,"wCapitalFxRate"
                ,"wCapitalFxRateDiv"

                //客人貨幣
                //,"wCustCurrCode"
                //,"wCustFxRate"
                //,"wCustFxRateDiv"

                //結算貨幣
                //,"wAmount"
                ,"wLocalFxRate"
                
                //備註
                ,"wRemark"
                ,"wFollowStaff"
                ,"wStatusBPlay"
                ,"wTerminateDate"
                                

                //佔成
                ,"wRatio"
                ,"wShareRatio"
                ,"wCommRate"
                ,"wDrinkRate"
                ,"BtnRatio_Add"
                ,"wRewardCommRate"

                //水錢
                ,"InOut_Del"
                ,"InOut_wAmount"
                ,"InOut_wCustFxRate"
                ,"InOut_wCustFxRateDiv"
                ,"InOut_wCustToForeignSiteFxRate"
                ,"InOut_wCustToForeignSiteFxRateDiv"
                ,"InOut_wRemark"
                ,"BtnInOut_Add"

                //離枱
                ,"wTableCheckOutAmt"
                ,"wRolling"
                ,"btnImportRolling"
                ,"wStoreLocal"
                ,"wIsStoreLocal"
                ,"wExchangeCurrCode"
                ,"wIOURtnDigit"
                ,"wRollSource"

                ,"wRateType"
                ,"wSourceCurrCode"

                ,"btnSettle"
            };

            #endregion

            // Sperial for "Admin mode without Status"
            #region Admin Mode without Status

            string[] _Admin_Mode_without_Status_List = new string[]{
                "wGunterID"
                ,"wPlayType"
                ,"wGunterLogin"
                ,"wGunterPassword"
                ,"wAgentCodeIn"
                ,"wExternalAgentCodeName"
                ,"wTableName"
                ,"wCustType"
                ,"wCustCName"
                ,"wGuarantor"
                ,"wIsSecretPlay"
                ,"wGameSite"
                ,"wChipCode" // 出碼類
                //,"wForeignType"
                ,"wCapitalType"
                ,"wMaxIOUHoldAmt"
                //,"wIsMaxIOU"
                ,"wCapital"
                ,"wOnTableCapitalAmt"
                ,"wCapLimitAmt"
                ,"wOpenBalanceRemark"

                //第二貨幣
                ,"btnShowCapitalFxRate"

                //本金貨幣
                ,"wCapitalCurrCode"
                ,"wCapitalFxRate"
                ,"wCapitalFxRateDiv"

                //客人貨幣
                //,"wCustCurrCode"
                //,"wCustFxRate"
                //,"wCustFxRateDiv"

                //結算貨幣
                //,"wAmount"
                ,"wLocalFxRate"
                
                //備註
                ,"wRemark"
                ,"wFollowStaff"
                //,"wStatusBPlay"
                ,"wTerminateDate"
                                

                //佔成
                ,"wRatio"
                ,"wShareRatio"
                ,"wCommRate"
                ,"wDrinkRate"
                ,"BtnRatio_Add"
                ,"wRewardCommRate"

                //水錢
                ,"InOut_Del"
                ,"InOut_wAmount"
                ,"InOut_wCustFxRate"
                ,"InOut_wCustFxRateDiv"
                ,"InOut_wCustToForeignSiteFxRate"
                ,"InOut_wCustToForeignSiteFxRateDiv"
                ,"InOut_wRemark"
                ,"BtnInOut_Add"

                //離枱
                ,"wTableCheckOutAmt"
                ,"wRolling"
                ,"btnImportRolling"
                ,"wStoreLocal"
                ,"wIsStoreLocal"
                ,"wExchangeCurrCode"
                ,"wIOURtnDigit"
                ,"wRollSource"

                ,"wRateType"
                ,"wSourceCurrCode"

                ,"btnSettle"

            };

            #endregion

            switch ((BPlayStatusType)value) {
                case BPlayStatusType.NEW:
                    if (_New_List.Contains((string)parameter)) {
                        return true;
                    }
                    break;
                case BPlayStatusType.EDIT:
                    if (_Edit_List.Contains((string)parameter)) {
                        return true;
                    }
                    break;
                case BPlayStatusType.CANCEL:
                    if (_Cancel_List.Contains((string)parameter)) {
                        return true;
                    }
                    break;
                case BPlayStatusType.EXIT:
                    if (_Exit_List.Contains((string)parameter)) {
                        return true;
                    }
                    break;
                case BPlayStatusType.SETTLE:
                    if (_Settle_List.Contains((string)parameter)) {
                        return true;
                    }
                    break;
                case BPlayStatusType.CONTINUE_NEW:
                    if (_CONTINUE_New_List.Contains((string)parameter)) {
                        return true;
                    }
                    break;
                case BPlayStatusType.CONTINUE_EDIT:
                    if (_CONTINUE_Edit_List.Contains((string)parameter)) {
                        return true;
                    }
                    break;
                case BPlayStatusType.EXCHANGESTATUS_On:
                    if (_EXCHANGESTATUS_On_List.Contains((string)parameter)) {
                        return true;
                    }
                    break;
                case BPlayStatusType.ADMINMODE:
                    if (_Admin_Mode_List.Contains((string)parameter)) {
                        return true;
                    }
                    break;
                case BPlayStatusType.VIEW:
                    return false;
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
