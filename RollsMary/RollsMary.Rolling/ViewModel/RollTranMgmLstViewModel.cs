using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Rolling.RollingService;
using RollsMary.Rolling.Service;
using RollsMary.Rolling.View;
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
using System.Windows.Input;

namespace RollsMary.Rolling.ViewModel {
    public class RollTranMgmLstViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<RollTranMgmLstViewModel>(TypeKey);
        }

        private RollingRepository _repository = new RollingRepository();


        public RollTranMgmLstViewModel(IRollingRepository pRepository) {
            //_repository = pRepository;
            ShowNameColumnCommand = new RelayCommand(OnShowNameColumnCommand);
        }




        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.ROLLTRANMGMLST;
            //@@ModuleTitle = Lang.txtRollTranMgmLst;

            this.TitleName = Lang.txtRollTranMgmLst;
            base.Set_ViewModel();
        }

        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();

                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.AgentCode, pSeq = 1, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Text1, pSeq = 2, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pText_Text = Lang.txtCompany, pIsEnable = false });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.DateTimePeriod, pSeq = 3, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pDatePeriod_txtDatePeriod = Lang.wDate });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Text2, pSeq = 4, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pText_Text = Lang.global_txtRefNo });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcList1, pSeq = 5, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pUcList_ItemList = WinLossChipTypeList.Options, pUcList_ItemListName = Lang.txtChipType, pUcList_ShowType = UcListShowType.ComboBox });
                }
                _spvm.wText1 = LoginInfo.wCompCName;
                return _spvm;
            }
        }

        private UcPagerViewModel __ucPagerVM;
        public UcPagerViewModel UcPagerVM {
            get {
                if (__ucPagerVM == null) {
                    __ucPagerVM = new UcPagerViewModel();
                    __ucPagerVM.PropertyChanged += __ucPagerVM_PropertyChanged;
                }
                return __ucPagerVM;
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

        private List<ChipModel> _ChipCodeResult;
        public List<ChipModel> ChipCodeResult {
            get {
                _ChipCodeResult = SysInfo.ChipList.Where(q => q.wCageCodeIn == LoginInfo.wCageCodeIn).ToList();
                return _ChipCodeResult;
            }
            set {
                Set(() => ChipCodeResult, ref _ChipCodeResult, value);
            }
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

        private ObservableCollection<GetRollTranForUpdateByCageResult> __RollTranList;
        public ObservableCollection<GetRollTranForUpdateByCageResult> RollTranList {
            get { return __RollTranList; }
            set { Set(() => RollTranList, ref __RollTranList, value); }
        }

        private ObservableCollection<GetRollTranDtlForUpdateResult> __RollTranDtlList;
        public ObservableCollection<GetRollTranDtlForUpdateResult> RollTranDtlList {
            get { return __RollTranDtlList; }
            set { Set(() => RollTranDtlList, ref __RollTranDtlList, value); }
        }

        private ObservableCollection<GetRollTranDtlRatioResult> __RollTranDtlRatioList;
        public ObservableCollection<GetRollTranDtlRatioResult> RollTranDtlRatioList {
            get { return __RollTranDtlRatioList; }
            set { Set(() => RollTranDtlRatioList, ref __RollTranDtlRatioList, value); }
        }

        private GetRollTranForUpdateByCageResult __SelectedRollTran;
        public GetRollTranForUpdateByCageResult SelectedRollTran {
            get { return __SelectedRollTran; }
            set { Set(() => SelectedRollTran, ref __SelectedRollTran, value); }
        }

        private GetRollTranDtlForUpdateResult __SelectedRollTranDtl;
        public GetRollTranDtlForUpdateResult SelectedRollTranDtl {
            get { return __SelectedRollTranDtl; }
            set {
                Set(() => SelectedRollTranDtl, ref __SelectedRollTranDtl, value);
                //if (__SelectedRollTranDtl != null) {
                //    __SelectedRollTranDtl.wChipCode = LoginInfo.wCurrCode;
                //    __SelectedRollTranDtl.wCurrCode = LoginInfo.wCurrCode;
                //}
                NewThisRollTranCommand.RaiseCanExecuteChanged();
                //SaveThisRollTranCommand.RaiseCanExecuteChanged();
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
            }
        }

        private string __HideColumns = "";

        public string HideColumns { get { return __HideColumns; } set { Set(() => HideColumns, ref __HideColumns, value); } }

        private string _wIOURef = "";
        public string wIOURef {
            get { return _wIOURef; }
            set {
                //Check IOU RefNo
                if (SelectedRollTranDtl != null) {
                    GetIOUTranForRollingUpdateRp _u = _repository.GetIOUTranForRollingUpdate(new GetIOUTranForRollingUpdateRt() { pAgentCodeIn = SelectedRollTranDtl.wAgentCodeIn, pCurrCode = SelectedRollTranDtl.wCurrCode, pIOURefNo = value });
                    if (_u.wRecordCount == 0) {
                        if (!string.IsNullOrEmpty(value)) {
                            value = _wIOURef;

                            ShowMessage(DialogType.Caution, string.Concat(Lang.txtIOURecord, Lang.global_txtInvalid));
                        }
                    } else {
                        wRollSource = _u.wLst.FirstOrDefault().wRollSource;
                    }
                }
                Set(() => wIOURef, ref _wIOURef, value);
            }
        }

        //spRollTranDtlRatio_Edit
        private Visibility __RollTranDtlRatio_EditVisibility = Visibility.Visible;
        public Visibility RollTranDtlRatio_EditVisibility { get { return __RollTranDtlRatio_EditVisibility; } set { Set(() => RollTranDtlRatio_EditVisibility, ref __RollTranDtlRatio_EditVisibility, value); } }
        //spRollTranDtlRatio
        private Visibility __RollTranDtlRatioVisibility = Visibility.Visible;
        public Visibility RollTranDtlRatioVisibility { get { return __RollTranDtlRatioVisibility; } set { Set(() => RollTranDtlRatioVisibility, ref __RollTranDtlRatioVisibility, value); } }
        //spKey
        private Visibility __PanelKeyVisibility = Visibility.Collapsed;
        public Visibility PanelKeyVisibility { get { return __PanelKeyVisibility; } set { Set(() => PanelKeyVisibility, ref __PanelKeyVisibility, value); } }
        //spNorm
        private Visibility __PanelNormVisibility = Visibility.Visible;
        public Visibility PanelNormVisibility { get { return __PanelNormVisibility; } set { Set(() => PanelNormVisibility, ref __PanelNormVisibility, value); } }

        private Visibility _VisSettleCurrCode = Visibility.Collapsed;
        public Visibility VisSettleCurrCode {
            get { return _VisSettleCurrCode; }
            set { Set(() => VisSettleCurrCode, ref _VisSettleCurrCode, value); }
        }

        protected bool __IsRollTranBusy;
        public bool IsRollTranBusy { get { return __IsRollTranBusy; } set { Set(() => IsRollTranBusy, ref __IsRollTranBusy, value); } }

        protected bool __IsRollTranDtlBusy;
        public bool IsRollTranDtlBusy { get { return __IsRollTranDtlBusy; } set { Set(() => IsRollTranDtlBusy, ref __IsRollTranDtlBusy, value); } }
        //cbCurrCode
        protected bool __CurrCodeEnabled;
        public bool CurrCodeEnabled { get { return __CurrCodeEnabled; } set { Set(() => CurrCodeEnabled, ref __CurrCodeEnabled, value); } }
        //cbCurrCode
        protected bool __ChipCodeEnabled;
        public bool ChipCodeEnabled { get { return __ChipCodeEnabled; } set { Set(() => ChipCodeEnabled, ref __ChipCodeEnabled, value); } }
        //spPlayType
        private Visibility __PanelPlayTypeVisibility = Visibility.Visible;
        public Visibility PanelPlayTypeVisibility { get { return __PanelPlayTypeVisibility; } set { Set(() => PanelPlayTypeVisibility, ref __PanelPlayTypeVisibility, value); } }
        //spRollChipOpt
        //private Visibility __PanelRollChipOptVisibility = Visibility.Visible;
        //public Visibility PanelRollChipOptVisibility { get { return __PanelRollChipOptVisibility; } set { Set(() => PanelRollChipOptVisibility, ref __PanelRollChipOptVisibility, value); } }


        private Visibility _VisCustType = Visibility.Collapsed;
        public Visibility VisCustType { get { return _VisCustType; } set { Set(() => VisCustType, ref _VisCustType, value); } }

        private string _wRollCombo;
        public string wRollCombo {
            get {
                return _wRollCombo;
            }
            set {
                Set(() => wRollCombo, ref _wRollCombo, value);
                RaisePropertyChanged("SettleCurrCodeList");
            }
        }


        private RichTextBox _rtbPrintContent;
        public RichTextBox rtbPrintContent {
            get { return _rtbPrintContent; }
            set {
                Set(() => rtbPrintContent, ref _rtbPrintContent, value);
            }
        }

        private string _rtbPrintContenttxt;
        public string rtbPrintContenttxt {
            get { return _rtbPrintContenttxt; }
            set {
                Set(() => rtbPrintContenttxt, ref _rtbPrintContenttxt, value);
            }
        }

        private bool __PrintQRCode = false;
        public bool PrintQRCode {
            get { return __PrintQRCode; }
            set {
                Set(() => PrintQRCode, ref __PrintQRCode, value);
            }
        }

        public override void Preload() {
            if (!base.CheckRollingIsAllowToUseThisFunction()) {
                return;
            }
            Run_Base_Command(CommandLst.SearchCommand);
            LoadCurrencyAndChip();

            PanelPlayTypeVisibility = SysInfo.IsAllSelectRollModeComp() ? Visibility.Visible : Visibility.Collapsed;
            string _enableSettleCurrCode = SysInfo.mSysTable.Where(x => x.wItemCode == "IS_NOT_ENABLE_RATE_TYPE_LOCATION" && x.wType == "SYS").Select(s => s.wValue).FirstOrDefault() ?? "N";
            string[] _enableSettleCurrCodeList = string.IsNullOrEmpty(_enableSettleCurrCode) ? new string[] { } : _enableSettleCurrCode.Split(',');
            VisSettleCurrCode = !_enableSettleCurrCodeList.Any(x => x == LoginInfo.wLocation.ToString()) ? Visibility.Visible : Visibility.Collapsed;
            HideColumns = VisSettleCurrCode == Visibility.Visible ? "" : "6";
            //PanelRollChipOptVisibility = SysInfo.IsManilaComp() ? Visibility.Visible : Visibility.Collapsed;
            //ChipCodeEnabled = SysInfo.IsManilaComp() ? false : true;
            //CurrCodeEnabled = SysInfo.IsManilaComp() ? false : true;
            ChipCodeEnabled = false;
            CurrCodeEnabled = false;

            switch (LoginInfo.wCompNo) {
                case 35:
                case 42:
                    VisCustType = Visibility.Visible;
                    break;
                default:
                    VisCustType = Visibility.Collapsed;
                    break;
            }

            string _allowQRScan = SysInfo.mSysTable.Where(x => x.wItemCode == "ALLOW_QR_SCAN" && x.wType == "SYS" && x.wCompNo == LoginInfo.wCompMainNo).Select(s => s.wValue).FirstOrDefault() ?? "";
            if (string.IsNullOrEmpty(_allowQRScan)) {
                _allowQRScan = SysInfo.mSysTable.Where(x => x.wItemCode == "ALLOW_QR_SCAN" && x.wType == "SYS").Select(s => s.wValue).FirstOrDefault() ?? "";
            }
            PrintQRCode = _allowQRScan == "Y";

            SettleCurrCodeList = SysInfo.CurrencyList;

            base.Preload();
        }

        #region ICommand
        public override void Run_ResetCommand() {
            _spvm.Reset();
            Run_Base_Command(CommandLst.SearchCommand);
            base.Run_ResetCommand();
        }

        public override bool Before_SearchCommand() {
            SearchStr = _spvm.GetSearchStr();
            __PageAgentCodeIn = _spvm.UcAgentCodeVM.wAgentCodeIn;

            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            SearchStr_Org = _spvm.GetSearchStr();
            //LoadData();
            __ucPagerVM.PageNum = 1;
            base.Run_SearchCommand();
        }
        public override void Run_AddCommand() {
            ModelBase _param = new ModelBase() { bActionType = ActionType.INSERT };
            CreatePageRollingDtl(_param);
            base.Run_AddCommand();
        }

        private ICommand __RollingTran_SelectionChangedCommand;
        public ICommand RollingTran_SelectionChangedCommand {
            get {
                if (__RollingTran_SelectionChangedCommand == null) {
                    __RollingTran_SelectionChangedCommand = new RelayCommand<GetRollTranForUpdateByCageResult>((param) => RollingTran_SelectionChanged(param));
                }
                return __RollingTran_SelectionChangedCommand;
            }
        }

        private ICommand __RollingTranDtl_SelectionChangedCommand;
        public ICommand RollingTranDtl_SelectionChangedCommand {
            get {
                if (__RollingTranDtl_SelectionChangedCommand == null) {
                    __RollingTranDtl_SelectionChangedCommand = new RelayCommand<GetRollTranDtlForUpdateResult>((param) => RollingTranDtl_SelectionChanged(param));
                }
                return __RollingTranDtl_SelectionChangedCommand;
            }
        }

        private RelayCommand __NewThisRollTranCommand;
        public RelayCommand NewThisRollTranCommand {
            get {
                if (__NewThisRollTranCommand == null) {
                    __NewThisRollTranCommand = new RelayCommand(() => NewThisRollTran(), () => CanNewThisRollTran());
                }
                return __NewThisRollTranCommand;
            }
        }

        //private RelayCommand<GetRollTranDtlForUpdateResult> __SaveThisRollTranCommand;
        //public RelayCommand<GetRollTranDtlForUpdateResult> SaveThisRollTranCommand {
        //    get {
        //        if (__SaveThisRollTranCommand == null) {
        //            __SaveThisRollTranCommand = new RelayCommand<GetRollTranDtlForUpdateResult>((obj) => SaveThisRollTran(obj), (obj) => CanSaveThisRollTran(obj));
        //        }
        //        return __SaveThisRollTranCommand;
        //    }
        //}

        private RelayCommand<GetRollTranDtlForUpdateResult> __PrintRollTranDtlCommand;
        public RelayCommand<GetRollTranDtlForUpdateResult> PrintRollTranDtlCommand {
            get {
                if (__PrintRollTranDtlCommand == null) {
                    __PrintRollTranDtlCommand = new RelayCommand<GetRollTranDtlForUpdateResult>((obj) => PrintRollTranDtl(obj));
                }
                return __PrintRollTranDtlCommand;
            }
        }

        private RelayCommand __PrintRollTranDtlLstCommand;
        public RelayCommand PrintRollTranDtlLstCommand {
            get {
                if (__PrintRollTranDtlLstCommand == null) {
                    __PrintRollTranDtlLstCommand = new RelayCommand(() => PrintSlipMulti());
                }
                return __PrintRollTranDtlLstCommand;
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

        private ICommand _refGrid;
        public ICommand refGrid {
            get {
                if (_refGrid == null) {
                    _refGrid = new RelayCommand<GetRollTranForUpdateByCageResult>((param) => RefData(param));
                }
                return _refGrid;
            }
        }

        private ICommand __EditRollingCentreCommand;
        public ICommand EditRollingCentreCommand {
            get {
                if (__EditRollingCentreCommand == null) {
                    __EditRollingCentreCommand = new RelayCommand<object>((param) => OnEditRollingCentre(param));
                }
                return __EditRollingCentreCommand;
            }
        }

        public RelayCommand ShowNameColumnCommand { get; private set; }

        private bool __VisNameColumn = false;

        public bool VisNameColumn {
            get { return __VisNameColumn; }
            set { Set(() => VisNameColumn, ref __VisNameColumn, value); }
        }




        #endregion

        #region Function
        private void RollChipOpt_SelectionChanged(string value) {
            if (SelectedRollTranDtl != null && value != null) {
                var values = value.Split('|');
                SelectedRollTranDtl.wChipCode = values[0];
                SelectedRollTranDtl.wCurrCode = values[1];

                //mRollCombo, wSettleCurrCode, 韓人揀果個交易貨幣要睇返呢個feild

                if (SysInfo.RollCombo != null && !string.IsNullOrEmpty(wRollCombo)) {
                    string[] wSettleCurrCodeList = SysInfo.RollCombo.Where(r => r.wRollCombo == wRollCombo).FirstOrDefault().wSettleCurrCode.Split(',');
                    SettleCurrCodeList = SysInfo.CurrencyList.Where(x => wSettleCurrCodeList.Contains(x.wCurrCode)).ToList();
                    RaisePropertyChanged("SettleCurrCodeList");
                }

            }
        }

        private void PlayTypeOpt_SelectionChanged(string value) {
            if (SelectedRollTranDtl != null) {
                RollComboLst = SysInfo.RollCombo.Where(q => q.wCompNo == LoginInfo.wCompNo && q.wPlayType == (value ?? "") && q.wShowType == (string.IsNullOrEmpty(SelectedRollTran.wRefNo) ? "" : "B")).ToList();
                //wRollCombo = ManilaCompRollComboLst.FirstOrDefault().wRollCombo;
            }
        }
        private void PrintRollTranDtl(GetRollTranDtlForUpdateResult RollTranDtl) {
            DateTimeToLocalConverter _localDatetimeConverter = new DateTimeToLocalConverter();
            rtbPrintContent = new RichTextBox();
            string richTextData = LoginInfo.wLineGrpCompCName + "\r\n";
            string _currChipStr = " " + RollTranDtl.wChipCode + "/" + RollTranDtl.wCurrCode;
            //string _currChipStr = " /" + RollTranDtl.wCurrCode;
            richTextData += Lang.wAgent + ": " + RollTranDtl.wAgentCode + RollTranDtl.wCardCode + "\r\n";
            richTextData += Lang.wRollDateTime + ": " + ((DateTime)_localDatetimeConverter.Convert(RollTranDtl.wRollDateTime, null, null, null)).ToString(ConstantString.STR_DATETIME) + "\r\n";
            if (RollTranDtl.wSetType == "KEY") {
                string _printAmt = "";
                if (RollTranDtl.wRollInputCapital != 0) _printAmt += string.Format("{0} ({1})  ", Func.GetValueByBase(RollTranDtl.wRollInputCapital).ToString(ConstantString.STR_AMT_FORMAT), "M");
                if (RollTranDtl.wRollInputCash != 0) _printAmt += string.Format("{0} ({1})  ", Func.GetValueByBase(RollTranDtl.wRollInputCash).ToString(ConstantString.STR_AMT_FORMAT), "C"); //Lang.txtCashShort
                if (RollTranDtl.wRollInputIOU != 0) _printAmt += string.Format("{0} ({1})  ", Func.GetValueByBase(RollTranDtl.wRollInputIOU).ToString(ConstantString.STR_AMT_FORMAT), "M");
                if (RollTranDtl.wRollInputCIOU != 0) _printAmt += string.Format("{0} ({1})  ", Func.GetValueByBase(RollTranDtl.wRollInputCIOU).ToString(ConstantString.STR_AMT_FORMAT), "M"); //Lang.txtCiouShort
                if (RollTranDtl.wRollInputMIOU != 0) _printAmt += string.Format("{0} ({1})  ", Func.GetValueByBase(RollTranDtl.wRollInputMIOU).ToString(ConstantString.STR_AMT_FORMAT), "M");
                //PRINT MORE DETAIL HERE
                richTextData += Lang.wRolling_10K + ": " + _printAmt + _currChipStr + "\r\n";
            } else {
                richTextData += Lang.wRolling_10K + ": " + Func.GetValueByBase(RollTranDtl.wRolling).ToString("#,##0.####") + _currChipStr + "\r\n";
            }
            richTextData += Lang.wDailyBal + ": " + Func.GetValueByBase(RollTranDtl.wCageDailyBal).ToString("#,##0.####") + _currChipStr + "\r\n";
            richTextData += Lang.wGame10K + ": " + Func.GetValueByBase(RollTranDtl.wRollTranRolling).ToString("#,##0.####") + _currChipStr + "\r\n";
            richTextData += "\r\n\r\n";
            rtbPrintContenttxt = richTextData;

            if (PrintQRCode) {
                var _str = RollTranDtl.wAgentCode + "|" + RollTranDtl.wCardCode + "|" + RollTranDtl.wCName;
                Share.Helper.SymCryptography _symCrpt = new Share.Helper.SymCryptography(Share.Helper.SymCryptography.ServiceProviderEnum.AES);
                _symCrpt.Salt = Share.Resources.DbLang.wSalt2;
                string _encryptedStr = _symCrpt.Encrypt(_str).Replace('=', ';');
                var _qrCode = Utils.StringToQRCode("``a" + Func.StringToNonCaseSensitive(_encryptedStr, false, '-') + "``z");

                BasePrintSlipWithQRCode(rtbPrintContenttxt, _qrCode, RollTranDtl.wAgentCode + " " + RollTranDtl.wCardCode, LoginInfo.wPrinterRolling);
            } else {
                BasePrintSlip(rtbPrintContenttxt, LoginInfo.wPrinterRolling);
            }

        }

        private void PrintSlipMulti() {
            if (RollTranDtlList != null && RollTranDtlList.Count > 0) {
                DateTimeToLocalConverter _localDatetimeConverter = new DateTimeToLocalConverter();
                List<GetRollTranDtlForUpdateResult> RollDtlLst = RollTranDtlList.ToList();

                string richTextData = LoginInfo.wLineGrpCompCName + "\r\n";
                richTextData += Lang.wAgent + ": " + RollTranDtlList.FirstOrDefault().wAgentCode + RollTranDtlList.FirstOrDefault().wCardCode + "\r\n";
                richTextData += Lang.txtPrintTime + ": " + DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATEMINUTE) + "\r\n";
                richTextData += RollTranDtlList.FirstOrDefault().wChipCode + "/" + RollTranDtlList.FirstOrDefault().wCurrCode + "\r\n";
                richTextData += Lang.txtRollingSummaryPrintTableHeader + "\r\n";

                foreach (GetRollTranDtlForUpdateResult rollDtlData in RollTranDtlList) {
                    richTextData += rollDtlData.wSeqNo.ToString("000") + "  " +
                        ((DateTime)_localDatetimeConverter.Convert(rollDtlData.wRollDateTime, null, null, null)).ToString("HH:mm").PadLeft(7) +
                        ShowNumberInString(rollDtlData.wRolling) +
                        ShowNumberInString(rollDtlData.wRollTranRolling ?? 0) +
                        ShowNumberInString(rollDtlData.wDailyBal) + "\r\n";
                    if (!string.IsNullOrEmpty(rollDtlData.wRemark)) {
                        richTextData += Lang.wRemark + ": " + rollDtlData.wRemark + "\r\n";
                    }
                }
                rtbPrintContenttxt = richTextData;

                if (PrintQRCode) {
                    var _str = RollTranDtlList.FirstOrDefault().wAgentCode + "|" + RollTranDtlList.FirstOrDefault().wCardCode + "|" + RollTranDtlList.FirstOrDefault().wCName;
                    Share.Helper.SymCryptography _symCrpt = new Share.Helper.SymCryptography(Share.Helper.SymCryptography.ServiceProviderEnum.AES);
                    _symCrpt.Salt = Share.Resources.DbLang.wSalt2;
                    string _encryptedStr = _symCrpt.Encrypt(_str).Replace('=', ';');
                    var _qrCode = Utils.StringToQRCode("``a" + Func.StringToNonCaseSensitive(_encryptedStr, false, '-') + "``z");

                    BasePrintSlipWithQRCode(rtbPrintContenttxt, _qrCode, RollTranDtlList.FirstOrDefault().wAgentCode + " " + RollTranDtlList.FirstOrDefault().wCardCode, LoginInfo.wPrinterRolling);
                } else {
                    BasePrintSlip(rtbPrintContenttxt, LoginInfo.wPrinterRolling);
                }

            }
        }

        private string ShowNumberInString(decimal num) {
            return (num % 10000 == 0) ? Convert.ToInt32(Func.GetValueByBase((decimal)num)).ToString().PadLeft(8) + Lang.global_txtTenk :
                    (Func.GetValueByBase((decimal)num) != 0) ? string.Format("{0:F4}", (Convert.ToDouble(num) / 10000.0)).ToString().TrimEnd('0').PadLeft(8) + Lang.global_txtTenk : string.Empty;

        }


        void __ucPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    if (SearchStr_Org != _spvm.GetSearchStr()) {
                        Run_Base_Command(CommandLst.SearchCommand);
                    } else {
                        LoadData();
                    }
                    break;
            }
        }

        private void NewThisRollTran() {
            //if (string.IsNullOrEmpty(LoginInfo.wLineGrp) && __authByUserRID == null) {
            //    //spqGetRollTranDtlForUpdateResult _data = (spqGetRollTranDtlForUpdateResult)spRollTranDtlRatio.DataContext;
            //    //PopupAuthBy _popupAuth = new PopupAuthBy(_data, null);
            //    //_popupAuth.AuthEntry = AgentLockType.INS_ROLL;
            //    //_popupAuth.FromButton = sender;
            //    //_popupAuth.Closed += _popupAuth_NewTran_Closed;
            //    //_popupAuth.Show();
            //    //_popupAuth.ucActionCode.Focus();
            //}
            //else {
            if (SelectedRollTranDtl != null) {
                Check_ActionCodeProcess("INSERT", new ModelBase() {
                    bActionType = ActionType.INSERT,
                    bData = SelectedRollTranDtl
                });
            }
            //}
        }
        private bool CanNewThisRollTran() {
            return SelectedRollTranDtl != null && String.IsNullOrEmpty(SelectedRollTranDtl.wShift4TranNo);
        }
        private async void SaveThisRollTran(object obj) {
            if (SelectedRollTranDtl != null) {
                //object _obj = new GetRollTranDtl_ByRowIDResult();
                //Utils.CopyClassProperties(obj, ref _obj);
                var _data = SelectedRollTranDtl;
                _data.wUpdBy = base.UpdateUserRid ?? 0;
                _data.wAuthBy = base.UpdateAuthRid ?? 0;
                _data.wUpdDt = DateTime.UtcNow.AddHours(8);
                string _rtn = await _repository.SetRollingTranDtlUpd(new List<GetRollTranDtlForUpdateResult>() { _data });
                if (_rtn == "OK") {
                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                    LoadData();
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _rtn);
                }
            }
        }

        private void RefData(GetRollTranForUpdateByCageResult pRecord) {
            CreatePopup(typeof(RollingEditRefNoView), "RollingEditRefNoView", new RollingTranModel() {
                wAgentCodeIn = pRecord.wAgentCodeIn,
                wTranNo = pRecord.wTranNo,
                wAgentCardCodeDisplay = pRecord.wAgentCardCodeDisplay,
                wAgentCode = pRecord.wAgentCode,
                wCardCode = pRecord.wCardCode,
                wOperateRefNo = pRecord.wRefNoOperate,
                wForeignRefNo = pRecord.wRefNoForeign,
                wBPlayRefNo = pRecord.wRefNoBPlay,

                wCanEditTableCheckOut = true,
                wRollingKey = pRecord.wRollingKey ?? 0,
                wTableCheckOutAmt = pRecord.wTableCheckOutAmt.Value,
                wTips = pRecord.wTips.Value,
                wWinLoss = pRecord.wWinLoss.Value,


            }, true);
        }

        private void OnEditRollingCentre(Object pRecord) {
            //Call Edit Rolling Centre Model 
            if (pRecord == null || !(pRecord is GetRollTranForUpdateByCageResult)) {
                return;
            }

            if (String.IsNullOrEmpty((pRecord as GetRollTranForUpdateByCageResult).wRelatedRefNo)) {
                return;
            } else if ((pRecord as GetRollTranForUpdateByCageResult).wPlayType.ToUpper() == "A") {

                if (string.IsNullOrEmpty(pRecord.GetType().GetProperty("wBatchGuid").GetValue(pRecord, null).ToString())) {
                    return;
                }

                //-------------For edit unit "A' Record---
                CreatePage(typeof(RollingCenterDtlView).Module.Name
                    , typeof(RollingCenterDtlView).FullName
                    , ViewModelCode.ROLLCENTERDTL
                    , new ModelBase() {
                        bActionType = ActionType.EDIT
                                        , bAgentCodeIn = (pRecord as GetRollTranForUpdateByCageResult).wAgentCodeIn
                                        , bGuid = (pRecord as GetRollTranForUpdateByCageResult).wBatchGuid
                                        , bRefNo = (pRecord as GetRollTranForUpdateByCageResult).wRelatedRefNo
                    }
                    , ActionType.EDIT);
            } else if ((pRecord as GetRollTranForUpdateByCageResult).wPlayType.ToUpper() == "B") {
                //---------------For edit unit "B" Record---
                call_B_unit_popup(pRecord);
            }
        }

        private async void call_B_unit_popup(Object pRecord) {
            try {
                IsBusy = true;
                GetRollTranForUpdateByCageResult objGetRollTranForUpdateByCageResult = (GetRollTranForUpdateByCageResult)pRecord;

                if (!string.IsNullOrEmpty(objGetRollTranForUpdateByCageResult.wRelatedRefNo)) {
                    GetBPlayTranDtlRp _u = await new RollingRepository().GetBPlayTranDtlAsync(new GetBPlayTranDtlRt() {
                        pAgentCodeIn = objGetRollTranForUpdateByCageResult.wAgentCodeIn,
                        pStartDate = null,
                        pEndDate = null,
                        pGameSite = 0,
                        pBPlayTranRefNo = objGetRollTranForUpdateByCageResult.wRelatedRefNo,
                        pSettleDate = null,
                        pStatusBPlay = null,
                        pRollTranYearMth = null,
                        pLineGrp = LoginInfo.wLineGrp,
                        pCageCodeIn = "",
                        bPageNum = 1,
                        bPageSize = 20
                    });
                    if (_u.wRecordCount > 0) {
                        GetBPlayTranDtlResult _bRst = new GetBPlayTranDtlResult();
                        _bRst = _u.wLst.FirstOrDefault();
                        CreateFlowPopup("RollsMary.BPlay.dll", "RollsMary.BPlay.View.BPlayDtlView", ViewModelCode.BPLAY_DTL,
                            new FlowModel() { bFlowCd = "BPlay", pBPlayRefNo = _bRst.wRefNo, pCapitalType = _bRst.wCapitalType, pCapLimit = _bRst.wCapLimit ?? 'N', pBPlayRollSource = _bRst.wRollSource, bActionType = ActionType.EDIT, pRateType = _bRst.wRateType },
                            new BPlayModel() { bRowID = _bRst.RowID, bRefNo = _bRst.wRefNo, pBPlayTranRID = _bRst.wBPlayTranRID }, ActionType.EDIT);
                    }
                }
            } catch (Exception) {
            } finally {
                IsBusy = false;
            }
        }


        public override bool Before_SaveCommand() {
            if (SelectedRollTranDtl == null)
                return false;

            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            this.SaveData();
        }

        private async void SaveData() {
            if (SelectedRollTranDtl != null) {
                //object _obj = new GetRollTranDtl_ByRowIDResult();
                //Utils.CopyClassProperties(obj, ref _obj);
                var _data = SelectedRollTranDtl;
                _data.wUpdBy = base.UpdateUserRid ?? 0;
                _data.wAuthBy = base.UpdateAuthRid ?? 0;
                _data.wUpdDt = DateTime.UtcNow.AddHours(8);
                _data.wIOURefNo = wIOURef;
                _data.wRollSource = wRollSource;
                _data.wSettleCurrCode = VisSettleCurrCode == Visibility.Visible ? _data.wSettleCurrCode : _data.wCurrCode;

                string _rtn = await _repository.SetRollingTranDtlUpd(new List<GetRollTranDtlForUpdateResult>() { _data });
                if (_rtn == "OK") {
                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                    LoadData();
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _rtn);
                }
            }
        }

        private bool CanSaveThisRollTran(object obj) {
            return SelectedRollTranDtl != null && String.IsNullOrEmpty(SelectedRollTranDtl.wShift4TranNo);
        }
        private async void RollingTran_SelectionChanged(GetRollTranForUpdateByCageResult obj) {
            if (obj != null) {
                IsRollTranDtlBusy = true;
                try {
                    GetRollTranDtlForUpdateRp _a = await _repository.GetRollTranDtlForUpdate(Convert.ToInt64(obj.wTranNo));
                    if (_a.msg == "OK" && _a.wRecordCount > 0) {
                        RollTranDtlList = new ObservableCollection<GetRollTranDtlForUpdateResult>(_a.wLst);
                    } else {
                        if (RollTranDtlList != null) {
                            RollTranDtlList.Clear();
                        }
                        //ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } finally {
                    IsRollTranDtlBusy = false;
                }
            }
        }

        private async void RollingTranDtl_SelectionChanged(GetRollTranDtlForUpdateResult obj) {
            RollTranDtlRatioVisibility = Visibility.Visible;
            RollTranDtlRatio_EditVisibility = Visibility.Visible;

            if (obj != null && SelectedRollTran != null) {
                if (SelectedRollTran.wIsIOUBonusI == 1) {
                    ShowMessage(DialogType.Information, Lang.global_msgInfoHasIOUBonusI);
                    RollTranDtlRatio_EditVisibility = Visibility.Collapsed;

                } else {
                    if (obj.wPeriodCodeIn == LoginInfo.wPeriodCodeIn || true) {
                        if ((obj.wLatestSettleInstantDt ?? DateTime.MinValue) >= obj.wRollDateTime) {
                            ShowMessage(DialogType.Information, Lang.global_msgInfoHasSettleInstant);
                            RollTranDtlRatio_EditVisibility = Visibility.Collapsed;
                        }

                        PanelKeyVisibility = (obj.wSetType == "KEY") ? Visibility.Visible : Visibility.Collapsed;
                        PanelNormVisibility = (PanelKeyVisibility == Visibility.Visible) ? Visibility.Collapsed : Visibility.Visible;

                        if (SelectedRollTranDtl != null) {
                            PlayTypeOpt_SelectionChanged(SelectedRollTranDtl.wPlayType);
                            wRollCombo = SelectedRollTranDtl.wChipCode + "|" + SelectedRollTranDtl.wCurrCode;
                            RollChipOpt_SelectionChanged(wRollCombo);

                            wRollSource = SelectedRollTranDtl.wRollSource;
                            wIOURef = SelectedRollTranDtl.wIOURefNo;
                        } else {
                            wRollSource = "";
                            wIOURef = "";
                        }

                        GetRollTranDtlRatioRp _a = await _repository.GetRollTranDtlRatio(obj.RowID);
                        if (_a.msg == "OK" && _a.wRecordCount > 0) {
                            RollTranDtlRatioList = new ObservableCollection<GetRollTranDtlRatioResult>(_a.wLst);
                        } else {
                            if (RollTranDtlRatioList != null) {
                                RollTranDtlRatioList.Clear();
                            }
                            //ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                        }
                    } else {
                        RollTranDtlRatio_EditVisibility = Visibility.Collapsed;
                        RollTranDtlRatioVisibility = Visibility.Collapsed;
                    }
                }
            } else {
                PanelKeyVisibility = Visibility.Collapsed;
                PanelNormVisibility = Visibility.Visible;
                if (RollTranDtlRatioList != null) {
                    RollTranDtlRatioList.Clear();
                }
            }
        }

        private void LoadCurrencyAndChip() {
            string _currCodeAvailable = LoginInfo.wCurrCodeAvailable;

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

            CurrencyLst = SysInfo.CurrencyList.OrderBy(p => p.wCurrCode).Where(q => _includeCurrCode.Contains(q.wCurrCode)).ToList();
        }

        private async void LoadData() {
            IsRollTranBusy = true;
            try {
                if (RollTranList != null) {
                    RollTranList.Clear();
                }

                if (RollTranDtlList != null) {
                    RollTranDtlList.Clear();
                }

                if (RollTranDtlRatioList != null) {
                    RollTranDtlRatioList.Clear();
                }

                GetRollTranForUpdateByCageRt _rt = new GetRollTranForUpdateByCageRt();
                _rt.pCompNo = LoginInfo.wCompNo;
                _rt.pAgentCodeIn = SearchPanelVM.UcAgentCodeVM.wAgentCodeIn;
                _rt.pCardCode = SearchPanelVM.UcAgentCodeVM.wCardCode;
                _rt.pInDateTimeFrom = SearchPanelVM.UcDateTimePeriodVM.wFmDate;
                _rt.pInDateTimeTo = SearchPanelVM.UcDateTimePeriodVM.wToDate;
                _rt.pCageCodeIn = LoginInfo.wCageCodeIn;
                _rt.pLineGrp = LoginInfo.wLineGrp;
                _rt.pRefNo = SearchPanelVM.wText2;
                _rt.pChipType = SearchPanelVM.UcList1VM.SelectedItem == null ? "" : SearchPanelVM.UcList1VM.SelectedItem.Key;//TODO
                _rt.bPageNum = UcPagerVM.PageNum;
                _rt.bPageSize = UcPagerVM.PageSize;
                _rt.bSort = UcPagerVM.SortParam;
                GetRollTranForUpdateByCageRp _a = await _repository.GetRollTranForUpdateByCage(_rt);
                if (_a.msg == "OK" && _a.wRecordCount > 0) {
                    RollTranList = new ObservableCollection<GetRollTranForUpdateByCageResult>(_a.wLst);
                    UcPagerVM.RecordCount = RollTranList.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                    if (_spvm != null) {
                        _spvm.ShowShortSearchPanel();
                    }
                } else {
                    PanelKeyVisibility = Visibility.Collapsed;
                    PanelNormVisibility = Visibility.Visible;
                    UcPagerVM.RecordCount = 0;
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            } finally {
                IsRollTranBusy = false;
            }
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            if (pActionType == "SEARCH_SECRET" && pFunctionCd == ViewModelCode.ROLLTRANMGMLST) {
                if (pParam.bType == "ShowNameColumn") {
                    VisNameColumn = true;
                    return;
            }
            }else {
                // Core View
             CreatePageRollingDtl(pParam);
            }
        }

        //public override void Run_ListViewExportCommand(object pListView) {
        //    string _tag = Func.GetListViewTag(pListView);
        //    switch (_tag) {
        //        case "GetRollTranForUpdateByCageResult":
        //            base.Base_ListViewExport<GetRollTranForUpdateByCageResult>(pListView);
        //            break;
        //        case "GetRollTranDtlForUpdateResult":
        //            base.Base_ListViewExport<GetRollTranDtlForUpdateResult>(pListView);
        //            break;
        //        case "GetRollTranDtlRatioResult":
        //            base.Base_ListViewExport<GetRollTranDtlRatioResult>(pListView);
        //            break;
        //    }
        //}

        private void CreatePageRollingDtl(ModelBase pParam) {

            CreatePage(typeof(RollingView).Module.Name, typeof(RollingView).FullName, ViewModelCode.ROLLINGDTL, pParam, pParam.bActionType);

        }

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            if (pFunctionCd == "ROLLINGEDITREFNO" && pRtnType == PopupResultType.Success) {
                LoadData();
            }
            base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);
        }


        private void OnShowNameColumnCommand() {

            if (!VisNameColumn) {

                SearchStr = "轉碼管理 - 中文名字";
                Check_ActionCodeProcess("SEARCH_SECRET", new ModelBase { bFunctionCd = ViewModelCode.ROLLTRANMGMLST, bType = "ShowNameColumn" }, ViewModelCode.ROLLTRANMGMLST);

                SearchStr = "";

            }
        }










        #endregion
    }
}
