using GalaSoft.MvvmLight.Command;
using GalaSoft.MvvmLight.Messaging;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Rolling.Model;
using RollsMary.Rolling.Model.Messages;
using RollsMary.Rolling.RollingService;
using RollsMary.Rolling.Service;
using RollsMary.Rolling.View;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;

namespace RollsMary.Rolling.ViewModel {
    /// <summary>
    /// 櫃數表V2
    /// </summary>
    public class CounterBalViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (CounterBalV3Result != null) {
                CounterBalV3Result.PropertyChanged -= CounterBalV2Result_PropertyChanged;
                CounterBalV3Result = null;
            }
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<CounterBalViewModel>(TypeKey);
        }

        //OldCode tips 舊代碼簡要
        #region OldCode tips 舊代碼簡要
        /* 
     *  參考Rollex.Views.Rolling.CounterBalV2.xaml.cs
     * 1.dds
     *  1.1 ddsCounterBalAudit.GetCounterBalAuditV2=  
     *  SortDescriptor=Ascending
     *  1.2 ddsCounterRollInfo.GetCounterRollInfoV2=  
     *   SortDescriptor=rAgentCode
     */
        #endregion  OldCode tips 舊代碼簡要

        #region "Current sp tips"
        /*
        GetCounterBalV2
        金額  Get/Save

        GetCounterBalAuditV2
         帳戶日結表

       GetCounterRollInfoV2
         ListView轉碼列表
         * */
        #endregion

        #region private properties
        private IRollingRepository _repository;
        private int __pxCompNo = LoginInfo.wCompNo;
        private string __pxCageCodeIn = "";
        private bool __CheckCurrCode = false;
        private string __prevCurrCodeAvailable = "";
        private int __CurrCounterBalIndex = 0;
        private System.ComponentModel.BackgroundWorker _bwForBack;
        #endregion private properties

        //Constructor
        public CounterBalViewModel(IRollingRepository pRepository) {
            _repository = pRepository;
            //ShowAgentInfoLiteCommand = new RelayCommand<object>(OnShowAgentInfoLiteCommand);
            Amount_LostFocusCommmand = new RelayCommand<object>(OnAmount_LostFocusCommmand);
            BuyChipCommand = new RelayCommand(OnBuyChipCommand);
            ChipTranBShiftCommand = new RelayCommand(OnChipTranBShiftCommand);
            CustChipTranBShiftCommand = new RelayCommand(OnCustChipTranBShiftCommand);
            BuyChipCurrMthRptCommand = new RelayCommand(OnBuyChipCurrMthRptCommand);
            PrintAllSettleCommand = new RelayCommand(OnPrintAllSettleCommand);
            PrintRollDtlCommand = new RelayCommand(OnPrintRollDtlCommand);
            ShiftChipIOutAmtCommand = new RelayCommand<object>(OnShiftChipIOutAmtCommand);
            GroupByCardCodeChangeCommand = new RelayCommand(OnGroupByCardCodeChangeCommand);
            PopPageCommand = new RelayCommand<object>(OnPopPageCommand);
            ShowNameColumnCommand = new RelayCommand(OnShowNameColumnCommand);

            if (CounterBalV3Result == null) {
                CounterBalV3Result = new SetCounterBalV3Result();
            }
            CounterBalV3Result.PropertyChanged += CounterBalV2Result_PropertyChanged;
            Messenger.Default.Register<MessengerAction>(this, OnReladData);
            Messenger.Default.Register<ShiftCutMessage>(this, OnShiftCutMessage);
        }



        #region "getters and setters"

        ////時間    
        //private UcDateViewModel _UcDateVM;
        //public UcDateViewModel UcDateVM {
        //    get {
        //        if (_UcDateVM == null) {
        //            _UcDateVM = new UcDateViewModel();
        //            _UcDateVM.wDate = LoginInfo.wInputDate;
        //            _UcDateVM.IsShowDate = true;
        //            _UcDateVM.wDateText = Lang.wCurDateTime;
        //        }
        //        return _UcDateVM;
        //    }
        //}

        ////公司 ReadOnly
        //private UcCompanyViewModel _UcCompanyVM;
        //public UcCompanyViewModel UcCompanyVM {
        //    get {
        //        //Load when using control
        //        if (_UcCompanyVM == null) {
        //            _UcCompanyVM = new RollsMary.Base.ViewModel.UserControls.UcCompanyViewModel();
        //            _UcCompanyVM.IsShowAllLocation = UcCompanyVM.IsShowCage = _UcCompanyVM.IsShowCurrCode = _UcCompanyVM.IsShowAllCompany = _UcCompanyVM.IsShowLocation = false;
        //            _UcCompanyVM.IsShowDropDownComp = true;
        //            _UcCompanyVM.wCurrCode = LoginInfo.wCurrCode;
        //            _UcCompanyVM.wCompNo = LoginInfo.wCompNo;
        //            if (_UcCompanyVM.CompanyResult != null)
        //                _UcCompanyVM.SelectedCompany = _UcCompanyVM.CompanyResult.Where(q => q.wCompNo == _UcCompanyVM.wCompNo).FirstOrDefault();
        //        }
        //        return _UcCompanyVM;
        //    }
        //}

        ////選擇的更期
        //private string _SelectedShift = LoginInfo.wInputShift;
        //public string SelectedShift {
        //    get { return _SelectedShift; }
        //    set { Set(() => SelectedShift, ref  _SelectedShift, value); }
        //}

        //選擇的籌碼代號
        /* OldCode: cbChipCode.SelectedValue = AcsShared.LoginInfo.wCurrCode;
         =wCurrCode 並非Copy錯，舊代碼如此*/
        //private string _SelectedChipCode = LoginInfo.wCurrCode;
        //public string SelectedChipCode {
        //    get { return _SelectedChipCode; }
        //    set {
        //        if (!ReferenceEquals(SelectedCurrCode, value)) {
        //            Set(() => SelectedChipCode, ref _SelectedChipCode, value);
        //            //舊代碼這一句未加上 (SPanel1.Visibility == System.Windows.Visibility.Visible) 
        //            if (CounterBalV2Rt.pShowType == "") {
        //                LoadChipTranBShift(_spvm.UcDateShiftVM.wDate, _spvm.UcDateShiftVM.wShift, _spvm.UcCompanyVM.wCompNo, false, "AGENT");
        //            }
        //            LoadAuditV2Data();
        //        }
        //    }
        //}

        //Search Panel Binding
        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    //Share.Global.OptionLst.CounterBalChipCodeTypeOptLst.ReGet();
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();
                    //時間， 公司，更期，籌碼代號
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.DateShift, pSeq = 1, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Company, pSeq = 2, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.UcList2,
                        pSeq = 3,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pUcList_ItemList = (base.MenuFunctionCd == ViewModelCode.COUNTERBAL_EASYBET) ? Share.Global.OptionLst.CounterBalChipCodeTypeOptLst.Options_EAB : ((base.MenuFunctionCd == ViewModelCode.COUNTERBAL_B) ? Share.Global.OptionLst.CounterBalChipCodeTypeOptLst.Options_B : Share.Global.OptionLst.CounterBalChipCodeTypeOptLst.Options_A),
                        pUcList_ItemListName = Lang.wChipCode
                    });


                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Text1, pSeq = 4, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pText_Text = Lang.txtLineGrp, pIsEnable = false });

                    _spvm.UcDateShiftVM.wDateShiftText = Lang.wShift;
                    _spvm.UcDateShiftVM.wDate = LoginInfo.wInputDate;
                    _spvm.UcDateShiftVM.wShift = LoginInfo.wInputShift;

                    _spvm.UcCompanyVM.IsShowAllLocation = _spvm.UcCompanyVM.IsShowComp = _spvm.UcCompanyVM.IsShowCurrCode = _spvm.UcCompanyVM.IsShowAllCompany = _spvm.UcCompanyVM.IsShowLocation = false;
                    _spvm.UcCompanyVM.wIsEnabled = false;
                    _spvm.UcCompanyVM.IsShowDropDownComp = true;
                    _spvm.UcCompanyVM.wCurrCode = LoginInfo.wCurrCode;
                    _spvm.UcCompanyVM.wCompNo = LoginInfo.wCompNo;
                    _spvm.UcCompanyVM.wCageCodeIn = LoginInfo.wCageCodeIn;

                    if (_spvm.UcCompanyVM.CompanyResult != null)
                        _spvm.UcCompanyVM.SelectedCompany = _spvm.UcCompanyVM.CompanyResult.Where(q => q.wCompNo == _spvm.UcCompanyVM.wCompNo && q.wCageCodeIn == _spvm.UcCompanyVM.wCageCodeIn).FirstOrDefault();

                    _spvm.UcList2VM.PropertyChanged += UcList2VM_PropertyChanged;
                    SetInitSearchPanel();
                }
                return _spvm;
            }
        }

        public List<Option> CounterBalList {
            get {
                return new List<Option>() {
                    new Option { Key = "A", Title = Lang.txtACounterBal },
                    new Option { Key = "B", Title = Lang.txtBCounterBal }
                };
            }
        }

        private int _SelectCounterBalIndex;
        public int SelectCounterBalIndex {
            get { return _SelectCounterBalIndex; }
            set { Set(() => SelectCounterBalIndex, ref _SelectCounterBalIndex, value); }
        }

        private Option _SelectCounterBal;
        public Option SelectCounterBal {
            get { return _SelectCounterBal; }
            set {
                //2019-09-11 OP#26300,加入櫃數表切換功能
                if (SelectCounterBalIndex != __CurrCounterBalIndex) {
                    Type = CounterBalActionType.SwitchCounterBal;
                    Check_ActionCodeProcess(ActionType.SEARCH.ToString(), new ModelBase { }, value.Key == "A" ? ViewModelCode.COUNTERBAL : ViewModelCode.COUNTERBAL_B);

                    if (_bwForBack == null) {
                        _bwForBack = new System.ComponentModel.BackgroundWorker();
                        _bwForBack.DoWork += _bwForBack_DoWork;
                    }
                    if (!_bwForBack.IsBusy) {
                        _bwForBack.RunWorkerAsync();
                    }
                }
                Set(() => SelectCounterBal, ref _SelectCounterBal, value);
            }
        }

        private void _bwForBack_DoWork(object sender, System.ComponentModel.DoWorkEventArgs e) {
            //切換沒權限時，還原選擇的櫃數表
            System.Threading.Thread.Sleep(100);
            SelectCounterBalIndex = __CurrCounterBalIndex;
        }

        private bool _CounterBalListVis = false;
        public bool CounterBalListVis {
            get { return _CounterBalListVis; }
            set { Set(() => CounterBalListVis, ref _CounterBalListVis, value); }
        }

        //貨幣 是否可以修改IsEnabled
        public bool IsCurrCodeEnabled {
            get {
                /*oldCode: Page_Loaded*/
                if (LoginInfo.wCompLocationGrp == "mac01") {
                }
                else {
                    if (LoginInfo.wIsMultCurrCode != "Y") {
                        return false;
                    }
                }
                return true;
            }
        }

        //選擇的貨幣
        private string _SelectedCurrCode = LoginInfo.wCurrCode;

        public string SelectedCurrCode {
            get { return _SelectedCurrCode; }
            set {
                if (!ReferenceEquals(_SelectedCurrCode, value)) {
                    Set(() => SelectedCurrCode, ref _SelectedCurrCode, value);

                    CounterBalV3Rt.pCageCodeIn = _spvm.UcCompanyVM.wCageCodeIn;
                    CounterBalV3Rt.pCompNo = _spvm.UcCompanyVM.wCompNo;
                    if (string.IsNullOrEmpty(CounterBalV3Rt.pShowType)) {
                        //未完成 OldCode:LoadChipTranBShift(dpSystemDate.SelectedDate, _shiftNo, __pxCompNo, false, "AGENT");
                    }

                    //未完成OldCode:LoadAuditData();
                }


            }
        }


        // 金額  Get/Save 參數
        private SetCounterBalV3Rt _CounterBalV3Rt = new SetCounterBalV3Rt();

        public SetCounterBalV3Rt CounterBalV3Rt {
            get { return _CounterBalV3Rt; }
            set { Set(() => CounterBalV3Rt, ref _CounterBalV3Rt, value); }
        }

        //金额
        private SetCounterBalV3Result _CounterBalV3Result;
        public SetCounterBalV3Result CounterBalV3Result {
            get { return _CounterBalV3Result; }
            set { Set(() => CounterBalV3Result, ref _CounterBalV3Result, value); }
        }

        //轉碼List
        private ObservableCollection<GetCounterRollInfoV2Result> _CounterRollInfoV2Result;

        public ObservableCollection<GetCounterRollInfoV2Result> CounterRollInfoV2Result {
            get { return _CounterRollInfoV2Result; }
            set { Set(() => CounterRollInfoV2Result, ref _CounterRollInfoV2Result, value); }
        }

        private ObservableCollection<GetPokerAgentRollInfoResult> _PokerRollInfoResult;

        public ObservableCollection<GetPokerAgentRollInfoResult> PokerRollInfoResult {
            get { return _PokerRollInfoResult; }
            set { Set(() => PokerRollInfoResult, ref _PokerRollInfoResult, value); }
        }


        //櫃數表V2 -> 帳戶日結表
        private GetCounterBalAuditV2Result _CounterBalAuditV2Result;

        //櫃數表V2 -> 帳戶日結表
        public GetCounterBalAuditV2Result CounterBalAuditV2Result {
            get { return _CounterBalAuditV2Result; }
            set { Set(() => CounterBalAuditV2Result, ref _CounterBalAuditV2Result, value); }
        }

        //頁面顯示的diff金額
        private string _TxtDiffAmt;
        public string TxtDiffAmt {
            get { return _TxtDiffAmt; }
            set { Set(() => TxtDiffAmt, ref _TxtDiffAmt, value); }
        }

        //B數櫃數表不顯示
        private Visibility _VisHiddenIsBShowType = Visibility.Visible;

        public Visibility VisHiddenIsBShowType {
            get { return _VisHiddenIsBShowType; }
            set { Set(() => VisHiddenIsBShowType, ref _VisHiddenIsBShowType, value); }
        }


        //好E投櫃數表不顯示 2018-08-13 OP#20985 好E投櫃數表
        private Visibility _VisHiddenIsEasyBetShowType = Visibility.Visible;

        public Visibility VisHiddenIsEasyBetShowType {
            get { return _VisHiddenIsEasyBetShowType; }
            set { Set(() => VisHiddenIsEasyBetShowType, ref _VisHiddenIsEasyBetShowType, value); }
        }

        //是否以卡號分開
        private bool _IsGroupByCardCode;
        public bool IsGroupByCardCode { get { return _IsGroupByCardCode; } set { Set(() => IsGroupByCardCode, ref _IsGroupByCardCode, value); } }

        private Visibility _VisCounterBalAuditV2 = Visibility.Visible;
        public Visibility VisCounterBalAuditV2 {
            get { return _VisCounterBalAuditV2; }
            set { Set(() => VisCounterBalAuditV2, ref _VisCounterBalAuditV2, value); }
        }


        private CounterBalActionType _Type;
        public CounterBalActionType Type {
            get { return _Type; }
            set { Set(() => Type, ref _Type, value); }
        }

        //公司Summary總數
        private GetCompSummaryResult _CompSummaryResult;
        public GetCompSummaryResult CompSummaryResult {
            get { return _CompSummaryResult; }
            set { Set(() => CompSummaryResult, ref _CompSummaryResult, value); }
        }

        //公司Summary所有CurrCode總數
        private ObservableCollection<GetCompSummaryTotalResult> _CompSummaryTotalResult;
        public ObservableCollection<GetCompSummaryTotalResult> CompSummaryTotalResult {
            get { return _CompSummaryTotalResult; }
            set { Set(() => CompSummaryTotalResult, ref _CompSummaryTotalResult, value); }
        }

        private decimal _TotalIOUAmt;
        public decimal TotalIOUAmt {
            get { return _TotalIOUAmt; }
            set { Set(() => TotalIOUAmt, ref _TotalIOUAmt, value); }
        }

        private decimal _TotalCashDepositeAmt;
        public decimal TotalCashDepositeAmt {
            get { return _TotalCashDepositeAmt; }
            set { Set(() => TotalCashDepositeAmt, ref _TotalCashDepositeAmt, value); }
        }

        private decimal _TotalCardDepositeAmt;
        public decimal TotalCardDepositeAmt {
            get { return _TotalCardDepositeAmt; }
            set { Set(() => TotalCardDepositeAmt, ref _TotalCardDepositeAmt, value); }
        }

        private decimal _TotalRollingAmt;
        public decimal TotalRollingAmt {
            get { return _TotalRollingAmt; }
            set { Set(() => TotalRollingAmt, ref _TotalRollingAmt, value); }
        }

        private decimal _TotalAppsAmt;
        public decimal TotalAppsAmt {
            get { return _TotalAppsAmt; }
            set { Set(() => TotalAppsAmt, ref _TotalAppsAmt, value); }
        }
        private decimal _TotalBookingAmt;
        public decimal TotalBookingAmt {
            get { return _TotalBookingAmt; }
            set { Set(() => TotalBookingAmt, ref _TotalBookingAmt, value); }
        }
        //本更存卡數
        private decimal? _ChipTranBShiftAmount;
        public decimal? ChipTranBShiftAmount {
            get { return _ChipTranBShiftAmount; }
            set { Set(() => ChipTranBShiftAmount, ref _ChipTranBShiftAmount, value); }
        }

        //本更電投存卡數
        private decimal? _CustChipTranBShiftAmount;

        public decimal? CustChipTranBShiftAmount {
            get { return _CustChipTranBShiftAmount; }
            set { Set(() => CustChipTranBShiftAmount, ref _CustChipTranBShiftAmount, value); }
        }

        //CompSummaryCurrList   

        private ObservableCollection<Option> _CompSummaryCurrList;

        public ObservableCollection<Option> CompSummaryCurrList {
            get { return _CompSummaryCurrList; }
            set { Set(() => CompSummaryCurrList, ref _CompSummaryCurrList, value); }
        }

        private Option _CompSummaryCurrSelectedItem;

        public Option CompSummaryCurrSelectedItem {
            get { return _CompSummaryCurrSelectedItem; }
            set {
                if (_CompSummaryCurrSelectedItem != value) {
                    Set(() => CompSummaryCurrSelectedItem, ref _CompSummaryCurrSelectedItem, value);
                    LoadCompSummaryData();
                }
            }
        }


        private Visibility _VisCompSummaryCurrCode;

        public Visibility VisCompSummaryCurrCode {
            get { return _VisCompSummaryCurrCode; }
            set { Set(() => VisCompSummaryCurrCode, ref _VisCompSummaryCurrCode, value); }
        }



        //系統日期 
        public DateTime? SystemDate {
            get { return _spvm.UcDateShiftVM.wDate; }

        }

        //列印日期
        private string _PrintDate;
        public string PrintDate {
            get { return _PrintDate; }
            set { Set(() => PrintDate, ref _PrintDate, value); }
        }

        //
        private string _TotalCountAmt;
        public string TotalCountAmt {
            get { return _TotalCountAmt; }
            set { Set(() => TotalCountAmt, ref _TotalCountAmt, value); }
        }


        //搜索之后才能看到经手人
        private Visibility _VisPanel = Visibility.Collapsed;

        public Visibility VisPanel {
            get { return _VisPanel; }
            set { Set(() => VisPanel, ref _VisPanel, value); }
        }

        public bool IsMainBusy {
            get {
                return IsSaveBusy || IsCounterBalV2Busy || IsCounterRollInfoV2Busy || IsCounterBalAuditBusy || IsChipTranBusy;
            }
        }


        private bool __IsCounterBalV2Busy;
        public bool IsCounterBalV2Busy {
            get { return __IsCounterBalV2Busy; }
            set { Set(() => IsCounterBalV2Busy, ref __IsCounterBalV2Busy, value); RaisePropertyChanged("IsMainBusy"); }
        }

        private bool __IsCounterRollInfoV2Busy;
        public bool IsCounterRollInfoV2Busy {
            get { return __IsCounterRollInfoV2Busy; }
            set { Set(() => IsCounterBalV2Busy, ref __IsCounterRollInfoV2Busy, value); RaisePropertyChanged("IsMainBusy"); }
        }

        private bool __IsPokerRollInfoBusy;
        public bool IsPokerRollInfoBusy {
            get { return __IsPokerRollInfoBusy; }
            set { Set(() => IsPokerRollInfoBusy, ref __IsPokerRollInfoBusy, value); RaisePropertyChanged("IsMainBusy"); }
        }

        private bool __IsCounterBalAuditBusy;
        public bool IsCounterBalAuditBusy {
            get { return __IsCounterBalAuditBusy; }
            set { Set(() => IsCounterBalAuditBusy, ref __IsCounterBalAuditBusy, value); RaisePropertyChanged("IsMainBusy"); }
        }

        private bool __IsChipTranBusy;
        public bool IsChipTranBusy {
            get { return __IsChipTranBusy; }
            set { Set(() => IsChipTranBusy, ref __IsChipTranBusy, value); RaisePropertyChanged("IsMainBusy"); }
        }

        private bool __IsCompSummaryBusy = false;
        public bool IsCompSummaryBusy {
            get { return __IsCompSummaryBusy; }
            set { Set(() => IsCompSummaryBusy, ref __IsCompSummaryBusy, value); }
        }
        private bool __IsSaveBusy;
        public bool IsSaveBusy {
            get { return __IsSaveBusy; }
            set { Set(() => IsSaveBusy, ref __IsSaveBusy, value); RaisePropertyChanged("IsMainBusy"); }
        }

        private Visibility _VisCounterBalRollingAmtDetail = Visibility.Collapsed;
        public Visibility VisCounterBalRollingAmtDetail {
            get { return _VisCounterBalRollingAmtDetail; }
            set { Set(() => VisCounterBalRollingAmtDetail, ref _VisCounterBalRollingAmtDetail, value); }
        }

        private Visibility _VisIsPokerBal = Visibility.Collapsed;
        public Visibility VisIsPokerBal {
            get { return _VisIsPokerBal; }
            set { Set(() => VisIsPokerBal, ref _VisIsPokerBal, value); }
        }
        #endregion "getters and setters"

        #region Commands
        public override void Run_ResetCommand() {
            //重設SearchPanel
            SetInitSearchPanel();
            Run_Base_Command(CommandLst.SearchCommand);
            base.Run_ResetCommand();
        }

        public override bool Before_SearchCommand() {
            SearchStr = _spvm.GetSearchStr();

            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            SearchData();
            base.Run_SearchCommand();
        }

        public override void PopupClose(bool pResult = false) {
            SearchData();
        }

        public override bool Before_SaveCommand() {

            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            bool _isSavecounterBalAudit = false;
            //非B數 三更時要保存BalAudit
            if (_spvm.UcDateShiftVM.wShift == "3" && (CounterBalV3Rt.pShowType != "B" && FunctionCd != ViewModelCode.COUNTERBAL_POKER)) {
                //OldCode:btnUpdate.Visibility = Visibility.Collapsed;
                // btnSaveCounterBalAudit.Visibility = Visibility.Visible;
                _isSavecounterBalAudit = true;
            }
            else {
                //OldCode: btnUpdate.Visibility = Visibility.Visible;
                //btnSaveCounterBalAudit.Visibility = Visibility.Collapsed;
            }
            SaveData(_isSavecounterBalAudit);
            base.Run_SaveCommand();
        }

        public override void Run_ExportCommand() {
            ExcelReport();
            base.Run_ExportCommand();
        }

        public override void Run_PrintCommand() {
            PrintReport();
            base.Run_PrintCommand();
        }

        //public RelayCommand<object> ShowAgentInfoLiteCommand { get; set; }
        public RelayCommand<object> Amount_LostFocusCommmand { get; set; }

        //買碼
        public RelayCommand BuyChipCommand { get; set; }

        //查看本更存卡數Popup
        public RelayCommand ChipTranBShiftCommand { get; set; }

        //查看 本更電投存卡數Popup
        public RelayCommand CustChipTranBShiftCommand { get; set; }

        //列印三更結算表
        public RelayCommand PrintAllSettleCommand { get; set; }

        //本月買碼表
        public RelayCommand BuyChipCurrMthRptCommand { get; set; }

        //列印轉碼細數表
        public RelayCommand PrintRollDtlCommand { get; set; }

        //以卡號分類Command
        public RelayCommand GroupByCardCodeChangeCommand { get; set; }

        public RelayCommand<object> ShiftChipIOutAmtCommand { get; set; }

        //本月、本日、本更
        public RelayCommand<object> PopPageCommand { get; set; }

        public RelayCommand ShowNameColumnCommand { get; private set; }

        private bool __VisNameColumn = false;

        public bool VisNameColumn {
            get { return __VisNameColumn; }
            set { Set(() => VisNameColumn, ref __VisNameColumn, value); }
        }

        #endregion Commands

        #region public functions

        public override void Preload() {
            //title
            if (base.MenuFunctionCd == ViewModelCode.COUNTERBAL_B) {
                FunctionCd = ViewModelCode.COUNTERBAL_B;
                //@@ModuleTitle = Lang.typeCOUNTERBAL_B_Core;

                this.TitleName = Lang.typeCOUNTERBAL_B_Core;
                CounterBalV3Rt.pShowType = "B";
                VisHiddenIsBShowType = Visibility.Collapsed;
                VisHiddenIsEasyBetShowType = Visibility.Visible;
                Set_CommandEnable(CommandLst.SearchCommand, true, false);
                Set_CommandEnable(CommandLst.ExportCommand, true, false);
                Set_CommandEnable(CommandLst.PrintCommand, true, false);
                Set_CommandEnable(CommandLst.SaveCommand, true, false);
                SelectCounterBalIndex = __CurrCounterBalIndex = 1;
                CounterBalListVis = true;
            }
            else if (base.MenuFunctionCd == ViewModelCode.COUNTERBAL_EASYBET) {
                //2018-08-13 OP#20985 好E投櫃數表
                FunctionCd = ViewModelCode.COUNTERBAL_EASYBET;
                this.TitleName = Lang.typeCOUNTERBAL_EASYBET_Core;
                CounterBalV3Rt.pShowType = "EAB";
                VisHiddenIsBShowType = Visibility.Collapsed;
                VisHiddenIsEasyBetShowType = Visibility.Collapsed;
                VisCounterBalRollingAmtDetail = Visibility.Visible;
                Set_CommandEnable(CommandLst.SearchCommand, true, false);
                Set_CommandEnable(CommandLst.ExportCommand, true, false);
                Set_CommandEnable(CommandLst.PrintCommand, true, false);
                Set_CommandEnable(CommandLst.SaveCommand, true, false);
            }
            else if (base.MenuFunctionCd == ViewModelCode.COUNTERBAL_POKER) {
                FunctionCd = ViewModelCode.COUNTERBAL_POKER;
                this.TitleName = Lang.typeCOUNTERBAL_POKER_Core;
                CounterBalV3Rt.pShowType = "";
                VisHiddenIsBShowType = Visibility.Visible;
                VisHiddenIsEasyBetShowType = Visibility.Collapsed;
            }
            else {
                FunctionCd = ViewModelCode.COUNTERBAL;
                //@@ModuleTitle = Lang.txtCounterBal;
                VisHiddenIsBShowType = Visibility.Visible;
                VisHiddenIsEasyBetShowType = Visibility.Visible;
                this.TitleName = Lang.txtCounterBal;
                CounterBalV3Rt.pShowType = "";
                SelectCounterBalIndex = __CurrCounterBalIndex = 0;
                CounterBalListVis = true;
            }
            int _tempCompNo = _spvm.UcCompanyVM.wCompNo;

            //init properties
            InitData();
            Run_Base_Command(CommandLst.SearchCommand);
            /*v1 remove
            SetInitSearchPanel();
            LoadCompSummaryData();
            LoadData(Type);
             */
            if (_spvm != null) {
                _spvm.VisSearchPanel = Visibility.Visible;
            }
            base.Preload();

        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.COUNTERBAL;
            //this.TitleName = "Counter Bal";
            this.TitleName = Lang.txtCounterBal;
            base.Set_ViewModel();
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {

            if (pActionType == "SEARCH_SECRET" && pFunctionCd == ViewModelCode.COUNTERBAL) {
                if (pParam.bType == "ShowNameColumn") VisNameColumn = true; return;
            }

            switch (Type) {
                case CounterBalActionType.BuyChipCurrMthRpt:
                    // CreatePage(typeof(BuyChipCurrMthView).Module.Name, typeof(BuyChipCurrMthView).FullName, ViewModelCode.BUYCHIPCURRMTH, pParam, pParam.bActionType);
                    CreatePopup(typeof(BuyChipCurrMthView), "",
                            new ModelBase() {
                                bRowID = -1,
                                bData = pParam,
                                bFunctionCd = ViewModelCode.BUYCHIPCURRMTH,
                                bActionType = pParam.bActionType
                            }, true, ActionType.EDIT);
                    break;
                case CounterBalActionType.AddNewBalanceToBe:
                    //  CreatePage(typeof(BuyChipDtlView).Module.Name, typeof(BuyChipDtlView).FullName, ViewModelCode.BUYCHIPDTL, pParam, pParam.bActionType);
                    CreatePopup(typeof(BuyChipDtlView), "",
                          new ModelBase() {
                              bRowID = -1,
                              bData = pParam,
                              bFunctionCd = ViewModelCode.BUYCHIPDTL,
                              bActionType = pParam.bActionType
                          }, true, ActionType.EDIT);
                    break;
                case CounterBalActionType.BuyChip:
                    // CreatePage(typeof(BuyChipDtlView).Module.Name, typeof(BuyChipDtlView).FullName, ViewModelCode.BUYCHIPDTL, pParam, pParam.bActionType);
                    CreatePopup(typeof(BuyChipDtlView), "",
                        new ModelBase() {
                            bRowID = -1,
                            bData = pParam,
                            bFunctionCd = ViewModelCode.BUYCHIPDTL,
                            bActionType = pParam.bActionType
                        }, true, ActionType.EDIT);
                    break;
                case CounterBalActionType.ShiftChipIOutAmt:
                    // CreatePage(typeof(CounterBalAuditDtlView).Module.Name, typeof(CounterBalAuditDtlView).FullName, ViewModelCode.COUNTERBALAUDITDTL, pParam, pParam.bActionType);
                    CreatePopup(typeof(CounterBalAuditDtlView), "",
                         new ModelBase() {
                             bRowID = -1,
                             bData = pParam,
                             bFunctionCd = ViewModelCode.COUNTERBALAUDITDTL,
                             bActionType = pParam.bActionType
                         }, true, ActionType.EDIT);

                    break;
                case CounterBalActionType.GET:
                    LoadAuditV2Data();
                    LoadData(Type);
                    break;
                case CounterBalActionType.UPD:
                    LoadData(Type);
                    break;
                //AgentInfoLite已经改成Template
                //case CounterBalActionType.AgentInfoLite:
                //    if (pParam.bData is GetCounterRollInfoResult) {
                //        GetCounterRollInfoResult _data = pParam.bData as GetCounterRollInfoResult;

                //        CreatePopup_AgentSummary(_data.rAgentCodeIn);

                //    }
                //    break;
                case CounterBalActionType.ChipTranBShift:
                    // CreatePage(typeof(ChipTranBShiftView).Module.Name, typeof(ChipTranBShiftView).FullName, ViewModelCode.CHIPTRANBSHIFT, pParam, pParam.bActionType);
                    CreatePopup(typeof(ChipTranBShiftView), "",
                            new ModelBase() {
                                bRowID = -1,
                                bData = pParam,
                                bFunctionCd = ViewModelCode.CHIPTRANBSHIFT,
                                bActionType = pParam.bActionType
                            }, true, ActionType.EDIT);
                    break;
                case CounterBalActionType.CustChipTranBShift:
                    //CreatePage(typeof(CustChipTranTBShiftView).Module.Name, typeof(CustChipTranTBShiftView).FullName, ViewModelCode.CUSTCHIPTRANTBSHIFT, pParam, pParam.bActionType);
                    CreatePopup(typeof(CustChipTranTBShiftView), "",
                                new ModelBase() {
                                    bRowID = -1,
                                    bData = pParam,
                                    bFunctionCd = ViewModelCode.CUSTCHIPTRANTBSHIFT,
                                    bActionType = pParam.bActionType
                                }, true, ActionType.EDIT);
                    break;
                case CounterBalActionType.PrintAllSettle:
                    // CreatePage(typeof(CounterBalSettleView).Module.Name, typeof(CounterBalSettleView).FullName, ViewModelCode.COUNTERBALSETTLE, pParam, pParam.bActionType);
                    CreatePopup(typeof(CounterBalSettleView), "",
                                new CounterBalSettleMessage() {
                                    pShowType = CounterBalV3Rt.pShowType,
                                    pVersion = "2",
                                    bFunctionCd = ViewModelCode.COUNTERBALSETTLE,
                                    bActionType = pParam.bActionType
                                }, true, ActionType.EDIT);
                    break;
                case CounterBalActionType.PrintRollDtl:
                    PrintRollDtl();
                    break;
                case CounterBalActionType.SaveCounterbalAudit:
                    SaveCounterBalAuditV2();
                    break;
                case CounterBalActionType.SwitchCounterBal:
                    CreatePage(typeof(CounterBalView).Module.Name, typeof(CounterBalView).FullName, pFunctionCd, new ModelBase());
                    break;
            }
        }

        //public override void Run_ListViewExportCommand(object pListView) {
        //    base.Base_ListViewExport<GetCounterRollInfoV2Result>(pListView);
        //}

        #endregion public functions

        #region "private functions"

        private void InitData() {
            /*OldCode
             * 要Check頁面是否已經Load ItemSource
            if (cbCurrCode.SelectedValue == null || cbChipCode.SelectedValue == null) {
                _CheckCurrCode = false;
            } else {
                _CheckCurrCode = true;
            }*/

            __CheckCurrCode = (string.IsNullOrEmpty(_spvm.UcList2VM.SelectedItem.Key) || string.IsNullOrEmpty(_spvm.UcDateShiftVM.wShift)) ? false : true;
            //初始化/重設SearchPanel
            SetInitSearchPanel();
        }

        //用於Check & LoadData
        private void SearchData() {
            // OldCode:btnLoadShift_Click
            if (_spvm.UcCompanyVM != null && _spvm.UcCompanyVM.SelectedCompany == null) {
                ShowMessage(DialogType.Information, Lang.txtStatusPlsSelect + Environment.NewLine + Lang.wComp);
                return;
            }
            //GetCounterBal V2
            VisPanel = Visibility.Visible;

            //Show/Hide Poker Section
            VisIsPokerBal = _spvm.UcList2VM.SelectedItem.Key == "POKER" ? Visibility.Visible : Visibility.Collapsed;

            //LoadCompSummaryData();
            LoadCompSummaryTotalData();
            LoadCompSummaryTotal_AppsPayData();
            LoadData(CounterBalActionType.GET);
            if (_spvm != null) {
                _spvm.ShowShortSearchPanel();
            }
        }
        //Load CounterBalV2
        private async void LoadData(CounterBalActionType pType) {

            CounterBalV3Rt.pType = pType.ToString();
            if (pType == CounterBalActionType.GET || pType == CounterBalActionType.UPD) {
                LoadAuditV2Data();
                LoadCounterBalV3Data();
            }
        }

        private void OnReladData(MessengerAction pMessage) {
            if (pMessage == MessengerAction.COUNTER_REFRESH) {
                LoadData(CounterBalActionType.GET);
            }

        }
        // Load /Update 櫃數表金額
        private async void LoadCounterBalV3Data() {
            IsCounterBalV2Busy = true;
            try {
                //Fix 新版&舊版不一致的問題，因為可能的原因就是參數沒有SearchPanel沒有Set值之前就Load Data了.
                if (_spvm.UcDateShiftVM.wDate.Value == null) {
                    CounterBalV3Rt.pDate = LoginInfo.wInputDate;
                    _spvm.UcDateShiftVM.wDate = LoginInfo.wInputDate;
                }
                else {
                    CounterBalV3Rt.pDate = (DateTime?)_spvm.UcDateShiftVM.wDate.Value.Date;
                }

                CounterBalV3Rt.pCageCodeIn = _spvm.UcCompanyVM.wCageCodeIn;
                CounterBalV3Rt.pCompNo = _spvm.UcCompanyVM.wCompNo;
                CounterBalV3Rt.pShift = string.IsNullOrEmpty(_spvm.UcDateShiftVM.wShift) ? LoginInfo.wInputShift : _spvm.UcDateShiftVM.wShift;
                if (_spvm.UcList2VM.SelectedItem == null) {
                    Option _op;

                    if (base.MenuFunctionCd == ViewModelCode.COUNTERBAL_POKER) {
                        _op = Share.Global.OptionLst.CounterBalChipCodeTypeOptLst.Options_POKER[0];
                    }
                    else {
                        _op = (base.MenuFunctionCd == ViewModelCode.COUNTERBAL_B) ? Share.Global.OptionLst.CounterBalChipCodeTypeOptLst.Options_B[0] : Share.Global.OptionLst.CounterBalChipCodeTypeOptLst.Options_A[0];
                    }

                    _spvm.UcList2VM.SelectedItem = _op;

                    CounterBalV3Rt.pCounterChipCode = _op.Key;
                }
                else {
                    CounterBalV3Rt.pCounterChipCode = _spvm.UcList2VM.SelectedItem.Key;
                }

                CounterBalV3Rt.pCounter = "1";
                CounterBalV3Rt.pLineGrp = LoginInfo.wLineGrp;
                #region "Get/UPD"
                if (CounterBalV3Rt.pType == CounterBalActionType.GET.ToString()) {
                    CounterBalV3Rt.pTranNo = "";
                    CounterBalV3Rt.pNNChip_Cur = 0;
                    CounterBalV3Rt.pNNChip_Safes = 0;
                    CounterBalV3Rt.pCChip_Cur = 0;
                    CounterBalV3Rt.pCChip_Safes = 0;
                    CounterBalV3Rt.pCompCapital = 0;
                    CounterBalV3Rt.pCompCapital_Lend = 0;
                    CounterBalV3Rt.pStoreChip_Lend = 0;
                    CounterBalV3Rt.pCash = 0;
                    CounterBalV3Rt.pCheque = 0;
                    CounterBalV3Rt.pIOU = 0;

                }
                else if (CounterBalV3Rt.pType == CounterBalActionType.UPD.ToString()) {
                    CounterBalV3Rt.pTranNo = CounterBalV3Result.rTranNo;
                    //將萬 轉為金額
                    CounterBalV3Rt.pNNChip_Cur = Func.GetValueMultiBase(CounterBalV3Result.rNNChip_Cur);
                    CounterBalV3Rt.pNNChip_Safes = 0;
                    CounterBalV3Rt.pCChip_Cur = Func.GetValueMultiBase(CounterBalV3Result.rCChip_Cur);
                    CounterBalV3Rt.pCChip_Safes = 0;
                    CounterBalV3Rt.pCompCapital = Func.GetValueMultiBase(CounterBalV3Result.rCompCapital);
                    CounterBalV3Rt.pCompCapital_Lend = Func.GetValueMultiBase(CounterBalV3Result.rCompCapital_Lend);
                    CounterBalV3Rt.pStoreChip_Lend = Func.GetValueMultiBase(CounterBalV3Result.rStoreChip_Lend);
                    CounterBalV3Rt.pCash = Func.GetValueMultiBase(CounterBalV3Result.rCash);
                    CounterBalV3Rt.pCheque = Func.GetValueMultiBase(CounterBalV3Result.rCheque);
                    //本廳Marker不用GetValueMultiBase，舊代碼沒有乘
                    CounterBalV3Rt.pIOU = CounterBalV3Result.rIOU;
                    CounterBalV3Rt.pUpdBy = base.UpdateUserRid ?? 0;
                }
                #endregion

                if (CounterBalV3Rt.pShowType == null) {
                    if (base.MenuFunctionCd == ViewModelCode.COUNTERBAL_B) {
                        CounterBalV3Rt.pShowType = "B";
                    }
                    else if (base.MenuFunctionCd == ViewModelCode.COUNTERBAL_EASYBET) {
                        //2019-02-23，EAB和TAB一樣，現在統一為EAB，sp中的TAB暫時沒去除
                        CounterBalV3Rt.pShowType = "EAB";
                        //if (_spvm.UcList2VM.SelectedItem.Key == "EB") {
                        //    //2018-08-13 好E投櫃數表
                        //    CounterBalV3Rt.pShowType = "EAB";
                        //} else {
                        //    //2019-01-13 電投櫃數表
                        //    CounterBalV3Rt.pShowType = "TAB";
                        //}

                    }
                    else {
                        CounterBalV3Rt.pShowType = "";
                    }
                }

                SetCounterBalV3Rp _u = await _repository.SetCounterBalV3Async(CounterBalV3Rt);
                if (_u.msg == "OK") {
                    if (_u.wLst != null && _u.wLst.Count() > 0) {
                        SetCounterBalV3Result _result = _u.wLst.FirstOrDefault();
                        //設置頁面屬性參考OldCode-> _lo_Completed
                        //LoadRollInfoList();
                        if (_result.rTranNo == "") {
                            ShowMessage(DialogType.Information, Lang.txtBFShiftCounterBal);
                        }
                        else {
                            CounterBalV3Result = _result;
                            _spvm.wText1 = CounterBalV3Result.rLineGrp;//改成SearchPanel
                            if (CounterBalV3Rt.pShowType == "B") {
                                //舊代碼這部分已經直接轉為頁面控制是否顯示
                                //根據VisHiddenIsBShowType
                            }
                            //轉碼列表
                            if (base.MenuFunctionCd == ViewModelCode.COUNTERBAL_POKER) {
                                LoadPokerRollInfoListData();
                            }
                            else {
                                LoadRollInfoListData();
                            }
                        }
                    }
                    else {
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }

                }
                else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
                LoadChipTranBShift(_spvm.UcDateShiftVM.wDate, _spvm.UcDateShiftVM.wShift, _spvm.UcCompanyVM.wCompNo, _spvm.UcCompanyVM.wCageCodeIn, false, "AGENT");

            }
            finally {
                IsCounterBalV2Busy = false;
            }
        }

        // Load 帳戶日結表
        private async void LoadAuditV2Data() {
            // For Hidden 第三更 每日日結表
            IsCounterBalAuditBusy = true;
            try {  //2018-08-13 B數 & 好E投 不顯示日結表
                VisCounterBalAuditV2 = (_spvm.UcDateShiftVM.wShift == "3" && CounterBalV3Rt.pShowType != "B" && CounterBalV3Rt.pShowType != "EAB" && CounterBalV3Rt.pShowType != "TAB" && FunctionCd != ViewModelCode.COUNTERBAL_POKER) ? Visibility.Visible : Visibility.Collapsed;
                if (_spvm.UcDateShiftVM.wShift == "3" && CounterBalV3Rt.pShowType != "B" && CounterBalV3Rt.pShowType != "EAB" && CounterBalV3Rt.pShowType != "TAB" && FunctionCd != ViewModelCode.COUNTERBAL_POKER) {
                    //原來用於控件顯示兩個Button其中之一，改為Save時判斷，
                    //btnUpdate.Visibility = ....

                    TxtDiffAmt = string.Empty;
                    GetCounterBalAuditV2Rt _rt = new GetCounterBalAuditV2Rt() {
                        pCompNo = _spvm.UcCompanyVM.wCompNo,
                        pCageCodeIn = _spvm.UcCompanyVM.wCageCodeIn,
                        pDate = _spvm.UcDateShiftVM.wDate,
                        pShift = _spvm.UcDateShiftVM.wShift,
                        pLineGrp = LoginInfo.wLineGrp,
                        pUpdBy = base.UpdateUserRid ?? 0,
                        pCurrCode = SelectedCurrCode
                    };
                    GetCounterBalAuditV2Rp _rp = await _repository.GetCounterBalAuditV2(_rt);
                    if (_rp.msg == "OK") {
                        if (_rp.wLst != null && _rp.wLst.Count() > 0) {
                            CounterBalAuditV2Result = _rp.wLst.FirstOrDefault();
                            TotalCountAmt = ((CounterBalAuditV2Result.wCashAmt + CounterBalAuditV2Result.wCashChipAmt + CounterBalAuditV2Result.wNNChipAmt + CounterBalAuditV2Result.wNNChipForeignAmt + CounterBalAuditV2Result.wPromissoryNoteAmt + CounterBalAuditV2Result.wBalToBeSettledAmt) / (1000)).ToString(ConstantString.STR_AMT_FORMAT);
                        }
                        else {
                            // ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                        }

                    }
                    else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                    }
                    PrintDate = DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME);
                }
                else {
                    CounterBalAuditV2Result = null;
                    TxtDiffAmt = string.Empty;
                }
            }
            finally {
                IsCounterBalAuditBusy = false;
            }

        }

        //Load 轉碼List
        private async void LoadRollInfoListData() {
            //OldCode: LoadRollInfoList()
            IsCounterRollInfoV2Busy = true;
            try {
                GetCounterRollInfoV2Rt _rt = new GetCounterRollInfoV2Rt() {
                    pCompNo = _spvm.UcCompanyVM.wCompNo,
                    pCageCodeIn = _spvm.UcCompanyVM.wCageCodeIn,
                    pDate = _spvm.UcDateShiftVM.wDate,
                    pShift = _spvm.UcDateShiftVM.wShift,
                    pLineGrp = LoginInfo.wLineGrp,
                    pGroupByCardCode = IsGroupByCardCode ? "Y" : "N",
                    pCounterChipCode = _spvm.UcList2VM.SelectedItem.Key,
                    pShowType = CounterBalV3Rt.pShowType
                };
                CounterRollInfoV2Result = new ObservableCollection<GetCounterRollInfoV2Result>();
                GetCounterRollInfoV2Rp _rp = await _repository.GetCounterRollInfoV2(_rt);
                if (_rp.msg == "OK") {
                    if (_rp.wLst != null && _rp.wLst.Count() > 0) {
                        CounterRollInfoV2Result = new ObservableCollection<GetCounterRollInfoV2Result>(_rp.wLst.OrderBy(s => s.rSort1).ThenBy(s => s.rSort2));
                    }
                    else {
                        // ShowMessage(DialogType.Information, Lang.global_msgNoRecord);

                    }
                }
                else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }
            }
            finally {
                IsCounterRollInfoV2Busy = false;
            }



        }

        private async void LoadPokerRollInfoListData() {
            //OldCode: LoadRollInfoList()
            IsPokerRollInfoBusy = true;
            try {
                GetPokerAgentRollInfoRt _rt = new GetPokerAgentRollInfoRt() {
                    pCompNo = _spvm.UcCompanyVM.wCompNo,
                    pCageCodeIn = _spvm.UcCompanyVM.wCageCodeIn,
                    pDate = _spvm.UcDateShiftVM.wDate,
                    pShift = _spvm.UcDateShiftVM.wShift,
                    pLineGrp = LoginInfo.wLineGrp,
                    pCounterChipCode = _spvm.UcList2VM.SelectedItem.Key,

                };
                PokerRollInfoResult = new ObservableCollection<GetPokerAgentRollInfoResult>();
                GetPokerAgentRollInfoRp _rp = await _repository.GetPokerAgentRollInfo(_rt);
                if (_rp.wLst != null && _rp.wLst.Count() > 0) {
                    PokerRollInfoResult = new ObservableCollection<GetPokerAgentRollInfoResult>(_rp.wLst.OrderBy(s => s.Sort1).ThenBy(s => s.Sort2));
                } //else {
                  //ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                  //}
            }
            finally {
                IsCounterRollInfoV2Busy = false;
            }



        }

        private async void LoadChipTranBShift(DateTime? pDateTime, string pShift, int pCompNo, string pCageCodeIn, bool pIsPopup, string pShowType) {
            List<GetCounterChipTranV2Result> _chipTranList = null;
            List<GetCounterCustChipTranResult> _custChipTranList = null;
            IsChipTranBusy = true;
            try {
                GetCounterChipTranV2Rt _rt = new GetCounterChipTranV2Rt() {
                    pDate = pDateTime ?? DateTime.Now,
                    pShift = pShift,
                    pType = "B",
                    pLineGrp = LoginInfo.wLineGrp,
                    pCurrCode = SelectedCurrCode,
                    pCageCodeIn = pCageCodeIn
                };
                GetCounterChipTranV2Rp _rp = await _repository.GetCounterChipTranV2(_rt);
                if (_rp.msg == "OK") {
                    _chipTranList = new List<GetCounterChipTranV2Result>(_rp.wLst);
                }
                else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }

                GetCounterCustChipTranRt _rtCust = new GetCounterCustChipTranRt() {
                    pCompNo = pCompNo,
                    pCageCodeIn = pCageCodeIn,
                    pDate = pDateTime,
                    pShift = _spvm.UcDateShiftVM.wShift,
                    pType = "TB",
                    pLineGrp = LoginInfo.wLineGrp,
                    pCurrCode = SelectedCurrCode
                };

                GetCounterCustChipTranRp _rpCust = await _repository.GetCounterCustChipTran(_rtCust);
                if (_rpCust.msg == "OK") {
                    _custChipTranList = new List<GetCounterCustChipTranResult>(_rpCust.wLst);
                }
                else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rpCust.msg);
                }

                if (_chipTranList == null) {
                    _chipTranList = new List<GetCounterChipTranV2Result>();
                }
                if (_custChipTranList == null) {
                    _custChipTranList = new List<GetCounterCustChipTranResult>();
                }

                //agent
                if (pIsPopup && pShowType == "AGENT") {
                    //show ChipTranBShift
                    ActionType At = ActionType.SEARCH;
                    Type = CounterBalActionType.ChipTranBShift;
                    //Popup
                    if (_chipTranList != null && _chipTranList.Count() > 0) {
                        Check_ActionCodeProcess(At.ToString(), new ViewChipTranMessage() { pCounterChipTranV2 = _chipTranList, pIsV2 = true });
                    }
                    else {
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }

                }
                else if (pIsPopup && pShowType == "CUST") {
                    ActionType At = ActionType.SEARCH;
                    Type = CounterBalActionType.CustChipTranBShift;
                    //Popup
                    if (_custChipTranList != null && _custChipTranList.Count() > 0) {
                        Check_ActionCodeProcess(At.ToString(), new ViewCustChipTranMessage() { pCounterCustChipTranData = _custChipTranList });
                    }
                    else {
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }

                }
                else {
                    ChipTranBShiftAmount = Func.GetValueByBase(_chipTranList.Sum(q => (q.wTranType == "CS" ? 1 : -1) * (q.wCashChip ?? 0)));
                    CustChipTranBShiftAmount = Func.GetValueByBase(_custChipTranList.Sum(q => (q.wTranType == "CS" ? 1 : -1) * (q.wCashChip ?? 0)));
                }
            }
            finally {
                IsChipTranBusy = false;
            }
        }

        private async void SaveData(bool pIsSaveCounterBalAudit = false) {
            LoadData(CounterBalActionType.UPD);
            //非B數三更時要保存 BalAudit
            if (pIsSaveCounterBalAudit) {
                SaveCounterBalAuditV2();
            }
        }

        private async void SaveCounterBalAuditV2() {
            List<GetCounterBalAuditV2Result> _lst = new List<GetCounterBalAuditV2Result>();
            _lst.Add(CounterBalAuditV2Result);
            SetCounterBalAuditV2Rt _rt = new SetCounterBalAuditV2Rt() {
                pData = _lst.ToArray()
            };
            //  未找到_rt.p = base.UpdateUserRid ?? 0;
            try {
                IsSaveBusy = true;
                SetBaseRp _rp = await _repository.SetCounterBalAuditV2(_rt);
                if (_rp.msg == "OK") {
                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                    base.Run_CloseCommand();
                }
                else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }

            }
            finally {
                IsSaveBusy = false;
            }
        }

        private void OnShiftChipIOutAmtCommand(object pRecord) {
            string _type = string.Empty;
            string _tranType = string.Empty;
            switch (pRecord.ToString()) {
                case "btnShiftChipIInAmt":
                    _type = "ChipI";
                    _tranType = "CS";
                    break;
                case "btnShiftChipIOutAmt":
                    _type = "ChipI";
                    _tranType = "CR";
                    break;
                case "btnShiftChipBInAmt":
                    _type = "ChipB";
                    _tranType = "CS";
                    break;
                case "btnShiftChipBOutAmt":
                    _type = "ChipB";
                    _tranType = "CR";
                    break;
                case "btnShiftIOUInAmt":
                    _type = "IOU";
                    _tranType = "O";
                    break;
                case "btnShiftIOUOutAmt":
                    _type = "IOU";
                    _tranType = "R";
                    break;
                case "btnShiftRollingAmt":
                    _type = "Rolling";
                    _tranType = "";
                    break;
                case "btnShiftCapitalInAmt":
                    _type = "CapitalS";
                    _tranType = "CS";
                    break;
                case "btnShiftCapitalOutAmt":
                    _type = "CapitalS";
                    _tranType = "CR";
                    break;
                case "btnShiftFreezeInAmt":
                    _type = "CapitalF";
                    _tranType = "CS";
                    break;
                case "btnShiftFreezeOutAmt":
                    _type = "CapitalF";
                    _tranType = "CR";
                    break;
                case "btnShiftYellowInAmt":
                    _type = "CapitalY";
                    _tranType = "CS";
                    break;
                case "btnShiftYellowOutAmt":
                    _type = "CapitalY";
                    _tranType = "CR";
                    break;
                case "btnShiftCapitalMInAmt":
                    _type = "CapitalM";
                    _tranType = "CS";
                    break;
                case "btnShiftCapitalMOutAmt":
                    _type = "CapitalM";
                    _tranType = "CR";
                    break;
                case "btnShiftCustChipBInAmt":
                    _type = "CustChipB";
                    _tranType = "CS";
                    break;
                case "btnShiftCustChipBOutAmt":
                    _type = "CustChipB";
                    _tranType = "CR";
                    break;
                case "btnShiftCapitalGInAmt":
                    _type = "CapitalG";
                    _tranType = "CS";
                    break;
                case "btnShiftCapitalGOutAmt":
                    _type = "CapitalG";
                    _tranType = "CR";
                    break;
                default:
                    _type = _tranType = "";
                    break;
            }
            Type = CounterBalActionType.ShiftChipIOutAmt;
            ActionType _at = ActionType.EDIT;
            Check_ActionCodeProcess(_at.ToString(), new ViewCounterBalAuditDtlMessage() { Type = _type, TranType = _tranType, CurrCode = SelectedCurrCode, PopDate = (DateTime)SystemDate, Shift = _spvm.UcDateShiftVM.wShift });
        }

        //顯示Agent信息  //AgentInfoLite已经改成Template
        //private void OnShowAgentInfoLiteCommand(object pRecord) {
        //    Type = CounterBalActionType.AgentInfoLite;
        //    ActionType _at = ActionType.EDIT;
        //    Check_ActionCodeProcess(_at.ToString(), new ModelBase() { bData = pRecord, bActionType = _at });
        //}

        private void OnGroupByCardCodeChangeCommand() {
            LoadRollInfoListData();
        }

        //重置SearchPanel
        private void SetInitSearchPanel() {
            Type = CounterBalActionType.GET;
            VisCounterBalAuditV2 = Visibility.Collapsed;
            IsGroupByCardCode = true;
            _spvm.UcDateShiftVM.wDate = LoginInfo.wInputDate;
            _spvm.UcCompanyVM.wCompNo = LoginInfo.wCompNo;

            if (ParamIn is ModelBase) {
                ModelBase _ParamIn = ParamIn as ModelBase;
                if (_ParamIn != null) {
                    if (base.MenuFunctionCd == ViewModelCode.COUNTERBAL_POKER) {
                        _spvm.UcList2VM.ItemList = Share.Global.OptionLst.CounterBalChipCodeTypeOptLst.Options_POKER;
                    }
                    else {
                        _spvm.UcList2VM.ItemList = (base.MenuFunctionCd == ViewModelCode.COUNTERBAL_EASYBET) ? Share.Global.OptionLst.CounterBalChipCodeTypeOptLst.Options_EAB : ((base.MenuFunctionCd == ViewModelCode.COUNTERBAL_B) ? Share.Global.OptionLst.CounterBalChipCodeTypeOptLst.Options_B_CounterBal : Share.Global.OptionLst.CounterBalChipCodeTypeOptLst.Options_A);
                    }
                    //這裡的bAgentCodeIn暫時當公司名稱用，bRefNo當籌碼代號用
                    _spvm.UcCompanyVM.wCompNo = _spvm.UcCompanyVM.CompanyResult.Where(p => p.wCName == ParamIn.bAgentCodeIn).FirstOrDefault() == null ? LoginInfo.wCompNo : _spvm.UcCompanyVM.CompanyResult.Where(p => p.wCName == ParamIn.bAgentCodeIn).FirstOrDefault().wCompNo;
                    if (_spvm.UcList2VM.ItemList.Where(p => p.Key == ParamIn.bRefNo).FirstOrDefault() != null) {
                        _spvm.UcList2VM.SelectedItem = _spvm.UcList2VM.ItemList.Where(p => p.Key == ParamIn.bRefNo).FirstOrDefault();
                    }

                    //2019-03-19  Mary問題PART8.docx->1.    預設tick住e城碼
                    if (base.MenuFunctionCd == ViewModelCode.COUNTERBAL_EASYBET) {
                        var _ecItem = _spvm.UcList2VM.ItemList.Where(s => s.Key == "EC").FirstOrDefault();
                        if (_ecItem != null) {
                            _spvm.UcList2VM.SelectedItem = _ecItem;
                        }
                    }
                }
            }

        }

        //公司Summary總數
        private async void LoadCompSummaryData() {
            try {
                IsCompSummaryBusy = true;
                GetCompSummaryRt _CompRt = new GetCompSummaryRt();
                _CompRt.pCompNo = LoginInfo.wCompNo != 0 ? LoginInfo.wCompNo : LoginInfo.wCompMainNo;
                _CompRt.pType = "A";
                _CompRt.pCurrCode = (CompSummaryCurrSelectedItem == null) ? string.Empty : CompSummaryCurrSelectedItem.Key;
                _CompRt.pLineGrp = "";
                GetCompSummaryRp _b = await _repository.GetCompSummary(_CompRt);
                if (_b.msg == "OK" && _b.wRecordCount > 0) {
                    CompSummaryResult = new ObservableCollection<GetCompSummaryResult>(_b.wLst).FirstOrDefault();
                    if (CompSummaryResult != null) {
                        bool _isCompSummaryCurrNull = CompSummaryCurrList == null || CompSummaryCurrList.Count() == 0;
                        if (_isCompSummaryCurrNull || CompSummaryResult.wCurrCodeAvailable != __prevCurrCodeAvailable) {
                            __prevCurrCodeAvailable = CompSummaryResult.wCurrCodeAvailable;
                            VisCompSummaryCurrCode = (CompSummaryResult.wCurrCodeAvailable ?? "").Contains(",") ? Visibility.Visible : Visibility.Collapsed;
                            List<Option> _lst = new List<Option>();
                            string[] split = CompSummaryResult.wCurrCodeAvailable.Split(new Char[] { ',' });

                            foreach (string s in split) {
                                _lst.Add(new Option() { Key = s.Trim(), Title = s.Trim() });
                            }

                            CompSummaryCurrList = new ObservableCollection<Option>(_lst.OrderBy(s => s.Key));
                            CompSummaryCurrSelectedItem = CompSummaryCurrList.Where(s => s.Key == CompSummaryResult.wCurrCode).FirstOrDefault();
                        }
                    }

                }
                else {
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            }
            finally {
                IsCompSummaryBusy = false;
            }
        }

        private async void LoadCompSummaryTotalData() {
            try {
                IsCompSummaryBusy = true;
                GetCompSummaryTotalRt _CompRt = new GetCompSummaryTotalRt();
                _CompRt.pCompNo = LoginInfo.wCompNo != 0 ? LoginInfo.wCompNo : LoginInfo.wCompMainNo;
                _CompRt.pCageCodeIn = LoginInfo.wCageCodeIn != "" ? LoginInfo.wCageCodeIn : LoginInfo.wCageMainCodeIn;
                _CompRt.pType = "A";
                _CompRt.pLineGrp = LoginInfo.wLineGrp;//2017-05-08 R#30371 傳LoginInfo的wLineGrp
                GetCompSummaryTotalRp _b = await _repository.GetCompSummaryTotal(_CompRt);
                if (_b.msg == "OK" && _b.wRecordCount > 0) {
                    CompSummaryTotalResult = new ObservableCollection<GetCompSummaryTotalResult>(_b.wLst);
                    TotalIOUAmt = CompSummaryTotalResult.Select(x => x.wTotalIOU).Sum();
                    TotalCashDepositeAmt = CompSummaryTotalResult.Select(x => x.wTotalCashDeposite).Sum();
                    TotalCardDepositeAmt = CompSummaryTotalResult.Select(x => x.wTotalCardDeposite).Sum();
                    TotalRollingAmt = CompSummaryTotalResult.Select(x => x.wTotalRolling).Sum();
                }
                else {
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            }
            finally {
                IsCompSummaryBusy = false;
            }
        }

        private async void LoadCompSummaryTotal_AppsPayData() {
            try {
                GetCompSummaryTotal_AppsPayRt _CompRt = new GetCompSummaryTotal_AppsPayRt();
                _CompRt.pCompNo = LoginInfo.wCompNo != 0 ? LoginInfo.wCompNo : LoginInfo.wCompMainNo;
                _CompRt.pCageCodeIn = LoginInfo.wCageCodeIn != "" ? LoginInfo.wCageCodeIn : LoginInfo.wCageMainCodeIn;

                GetCompSummaryTotal_AppsPayRp _b = await _repository.GetCompSummaryTotal_AppsPay(_CompRt);
                if (_b.msg == "OK" && _b.wRecordCount > 0) {
                    GetCompSummaryTotal_AppsPayResult _tmp = _b.wLst.FirstOrDefault();
                    TotalAppsAmt = _tmp.wTotalAppsPay;
                }
                else {
                    TotalAppsAmt = 0;
                }
            }
            finally {

            }
        }

        //PropertyChanged沒有效果，暫時不用
        private void CounterBalV2Result_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "rNNChip_Cur":
                case "rCChip_Cur":
                case "rIOU":
                case "rCash":
                case "rCompCapital_Lend":
                case "rCompCapital":
                case "rStoreChip_Lend":
                    CalTotal();
                    break;
                default:
                    break;
            }
        }

        //金額變動時，重新計算對比
        private void OnAmount_LostFocusCommmand(object pReocrd) {
            CalTotal();
        }

        //買碼Popup
        private void OnBuyChipCommand() {
            Type = CounterBalActionType.BuyChip;
            ActionType _at = ActionType.EDIT;
            var _checkCurrCode = true;
            string _Chipcode = string.Empty;
            if (_spvm.UcList2VM.SelectedItem == null || SelectedCurrCode == null) {
                _checkCurrCode = false;
            }
            _Chipcode = "";
            if (CounterBalV3Result != null) {
                if (FunctionCd == ViewModelCode.COUNTERBAL_POKER) {
                    _Chipcode = "POKER";
                }
                else if (FunctionCd == ViewModelCode.COUNTERBAL_EASYBET) {
                    //2018-08-13 OP#20985 好E投櫃數表
                    _Chipcode = SysInfo.RollCombo.Where(q => q.wCompNo == LoginInfo.wCompNo && q.wCounterChipCode == CounterBalV3Result.rCounterChipCode && q.wChipCode == _spvm.UcList2VM.SelectedItem.Key).FirstOrDefault().wChipCode;

                }
                else {
                    if (SysInfo.RollCombo.Where(q => q.wCompNo == LoginInfo.wCompNo && q.wCounterChipCode == CounterBalV3Result.rCounterChipCode && q.wShowType == (FunctionCd == ViewModelCode.COUNTERBAL_B ? "B" : "")).Count() > 0) {
                        _Chipcode = SysInfo.RollCombo.Where(q => q.wCompNo == LoginInfo.wCompNo && q.wCounterChipCode == CounterBalV3Result.rCounterChipCode && q.wShowType == (FunctionCd == ViewModelCode.COUNTERBAL_B ? "B" : "")).FirstOrDefault().wChipCode;
                    }
                }
            }
            if (!string.IsNullOrEmpty(_Chipcode)) {
                Check_ActionCodeProcess(_at.ToString(), new EditCounterBalMessage() { pFatherType = "CounterBalV2Result", rTranNo = CounterBalV3Result.rTranNo, pCheckCurrCode = _checkCurrCode, pChipCode = _Chipcode, bType = CounterBalV3Rt.pShowType });
            }
            else {
                ShowMessage(DialogType.Error, "沒有對應籌碼");
            }
        }


        //查看本更存卡數Popup
        private void OnChipTranBShiftCommand() {
            LoadChipTranBShift(_spvm.UcDateShiftVM.wDate, _spvm.UcDateShiftVM.wShift, _spvm.UcCompanyVM.wCompNo, _spvm.UcCompanyVM.wCageCodeIn, true, "AGENT");
        }

        //查看本更電投存卡數Popup
        private void OnCustChipTranBShiftCommand() {
            LoadChipTranBShift(_spvm.UcDateShiftVM.wDate, _spvm.UcDateShiftVM.wShift, _spvm.UcCompanyVM.wCompNo, _spvm.UcCompanyVM.wCageCodeIn, true, "CUST");
        }

        //本月買碼表
        private void OnBuyChipCurrMthRptCommand() {
            Type = CounterBalActionType.BuyChipCurrMthRpt;
            ActionType _at = ActionType.EDIT;
            Check_ActionCodeProcess(_at.ToString(), new BuyChipCurrMthMessage() {
                pLineGrp = LoginInfo.wLineGrp,
                pCompNo = _spvm.UcCompanyVM.wCompNo,
                pCageCodeIn = _spvm.UcCompanyVM.wCageCodeIn,
                pYearMth = ((DateTime)SystemDate).ToString(ConstantString.STR_DATE_YEARMTH),
                pShowType = CounterBalV3Rt.pShowType,
                pCounterChipCode = CounterBalV3Rt.pCounterChipCode
            });

        }

        //Print三更結算表
        private void OnPrintAllSettleCommand() {
            Type = CounterBalActionType.PrintAllSettle;
            ActionType _at = ActionType.EDIT;
            Check_ActionCodeProcess(_at.ToString(), new ModelBase() { bActionType = _at });
        }

        //Print 轉碼細數表
        private void OnPrintRollDtlCommand() {
            Type = CounterBalActionType.PrintRollDtl;
            ActionType _at = ActionType.EDIT;
            Check_ActionCodeProcess(_at.ToString(), new ModelBase() { bActionType = _at });
        }

        //Print 轉碼細數表
        private void PrintRollDtl() {
            try {
                __pxCompNo = 0;
                __pxCageCodeIn = "";
                if (_spvm.UcCompanyVM.SelectedCompany != null) {
                    __pxCompNo = _spvm.UcCompanyVM.SelectedCompany.wCompNo;
                    __pxCageCodeIn = _spvm.UcCompanyVM.SelectedCompany.wCageCodeIn;
                }

                //舊代碼，幷非copy錯：    _pwCurrCode = cbChipCode.SelectedValue.ToString();
                string _rptFnctionCd = "rRollingListDtlV2";
                string _rptParam = string.Format("pReport={0}&pAgentCodeIn={1}&pShowSubLevel={2}&pCompanies={3}&pCages={4}"
                                            + "&pShiftDate={5}&pShift={6}&pFDate={7}&pTDate={8}"
                                            + "&pLineGrp={9}&pAgentID={10}&pAgentCName={11}&pRtnCur={12}&pLocationGrp={13}&pCounterChipCode={14}&pShowType={15}&pLocationName={16}",

                                            "rRollingListDtlV2", "", "N", __pxCompNo, __pxCageCodeIn
                                            , _spvm.UcDateShiftVM.wDate.Value.ToString(ConstantString.STR_DATETIME), _spvm.UcDateShiftVM.wShift, null, null
                                            , LoginInfo.wLineGrp, "", "", _spvm.UcList2VM.SelectedItem.Key, _spvm.UcCompanyVM.wLocation
                                            , _spvm.UcList2VM.SelectedItem.Key, CounterBalV3Rt.pShowType, (_spvm.UcCompanyVM.SelectedLocation != null) ? _spvm.UcCompanyVM.SelectedLocation.wTitle : string.Empty);


                Call_ExcelExport(_rptParam, base.FunctionCd);
            }
            catch (CustomException _ce) {
                ShowMessage(_ce.dialogType, _ce.Message);
            }
            catch (Exception) {
                throw;
            }
        }

        //Print 本月、本日、本更轉碼數
        private void OnPopPageCommand(object pValue) {
            string _pRangeType = pValue.ToString();

            CreatePopup(typeof(CounterBalRollingAmtView), "",
                          new CounterBalRollingAmtMessage() {
                              pCompNo = CounterBalV3Rt.pCompNo,
                              pCageCodeIn = CounterBalV3Rt.pCageCodeIn,
                              pDate = CounterBalV3Rt.pDate,
                              pShift = CounterBalV3Rt.pShift,
                              pLineGrp = CounterBalV3Rt.pLineGrp,
                              pShowType = CounterBalV3Rt.pShowType,
                              pCounterChipCode = CounterBalV3Rt.pCounterChipCode,
                              pRangeType = _pRangeType,
                              bFunctionCd = ViewModelCode.COUNTERBALROLLINGAMT
                          }, true, ActionType.EDIT);
        }


        // 計算對比金額
        //舊代碼:CalTot
        private bool CalTotal() {
            try {
                CounterBalV3Result.rCounterBalAmt = (CounterBalV3Result.rNNChip_Cur + CounterBalV3Result.rCChip_Cur + CounterBalV3Result.rIOU + CounterBalV3Result.rCash) - (CounterBalV3Result.rCompCapital_Lend + CounterBalV3Result.rCompCapital + CounterBalV3Result.rStoreChip_Lend) ?? 0;
                CounterBalV3Result.rRollingBalAmt = ((CounterBalV3Result.rNNChip_BF + CounterBalV3Result.rNNChip_Buy) - CounterBalV3Result.rRollingShift) - CounterBalV3Result.rNNChip_Cur ?? 0;
                CounterBalV3Result.rCounterBalNoIOU = CounterBalV3Result.rCompCapital - CounterBalV3Result.rCompCapital_Lend - CounterBalV3Result.rStoreChip_Lend ?? 0;
                CounterBalV3Result.rCanUsedCompCapital = CounterBalV3Result.rCompCapital + CounterBalV3Result.rCompCapital_Lend + CounterBalV3Result.rStoreChip_Lend ?? 0;
                CounterBalV3Result.rCanUsedCompCapital = CounterBalV3Result.rCompCapital ?? 0 + CounterBalV3Result.rCompCapital_Lend ?? 0 + CounterBalV3Result.rStoreChip_Lend ?? 0;
                return true;
            }
            catch {
                return false;
            }
        }

        //Print
        private void PrintReport() {
            __pxCompNo = 0;
            __pxCageCodeIn = "";
            if (_spvm.UcCompanyVM.SelectedCompany != null) {
                __pxCompNo = _spvm.UcCompanyVM.SelectedCompany.wCompNo;
                __pxCageCodeIn = _spvm.UcCompanyVM.SelectedCompany.wCageCodeIn;
            }
            /*pReport={0}&pCompNo={1}&pCageCodeIn={2}&pCompanies={3}&pShift={4}&pDate={5}&pLineGrp={6}&pGroupByCardCode={7}&pCurrCode={8}&pShowType={9}&pCurrCodeStr={10}&pChipCode={11}*/
            string strExtend = string.Format("pReport={0}&pCompNo={1}&pCageCodeIn={2}&bCageCodeIn={2}&pCompanies={3}&pShift={4}&pDate={5}&pLineGrp={6}&pGroupByCardCode={7}&pCounterChipCode={8}&pShowType={9}&pCurrCodeStr={10}",
                                "eCounterBalV2", __pxCompNo.ToString(), __pxCageCodeIn,
                                _spvm.UcCompanyVM.SelectedCompany.wCName,
                                _spvm.UcDateShiftVM.wShift,
                                SystemDate.Value.ToString(ConstantString.STR_DATE),
                                LoginInfo.wLineGrp,
                                IsGroupByCardCode == true ? "Y" : "N",
                                _spvm.UcList2VM.SelectedItem.Key,
                                CounterBalV3Rt.pShowType,
                                _spvm.UcList2VM.SelectedItem.Key
                                );
            string pFunctionCd = "eCounterBalV2";
            Call_ActiveReport(strExtend, base.FunctionCd);
        }

        private async void Call_ActiveReport(string pParam, string pFunctionCd = null, int filterRowNumber = 0) {
            try {
                GenAccessTokenRp _rp = await _repository.GenAccessToken(pParam);
                if (_rp == null) return;
                if (_rp.msg == ConstantString.STR_OK) {
                    GetActiveRptRp _grp = await _repository.GetActiveReport(_rp.bToken);
                    if (_grp.msg == "OK") {
                        if (_grp.pData == null || _grp.pData.Length == 0)
                            throw new CustomException(Lang.global_msgNoRecord);
                        Open_Files(_grp.pData, pFunctionCd, ExportFileType.PDF, 0);
                    }
                    else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _grp.msg);
                    }

                }
                else {
                    //AppMessages.StatusMessage.Send(new StatusChangeMessage() { Message = _rp.msg });
                }
            }
            catch (CustomException _ce) {
                ShowMessage(_ce.dialogType, _ce.Message);
            }
            catch (Exception ex) {
                throw ex;
            }
        }


        //Excel
        private void ExcelReport() {
            __pxCompNo = 0;
            __pxCageCodeIn = "";
            string _pwCurrCode = string.Empty;
            string _pwLocationGrp = string.Empty;

            if (_spvm.UcCompanyVM.SelectedCompany != null) {
                __pxCompNo = _spvm.UcCompanyVM.SelectedCompany.wCompNo;
                __pxCageCodeIn = _spvm.UcCompanyVM.SelectedCompany.wCageCodeIn;
                _pwCurrCode = _spvm.UcCompanyVM.SelectedCompany.wCurrCode;
                _pwLocationGrp = (_spvm.UcCompanyVM.SelectedLocation != null) ? _spvm.UcCompanyVM.SelectedLocation.wLocationGrp : string.Empty;
            }

            DateTime? _shiftDate = Convert.ToDateTime(SystemDate);
            string _shift = _spvm.UcDateShiftVM.wShift.ToString();

            string strExtend = "";
            strExtend = string.Format("pReport={0}&pAgentCodeIn={1}&pShowSubLevel={2}&pCompanies={3}"
                                        + "&pShiftDate={4}&pShift={5}&pFDate={6}&pTDate={7}"
                                        + "&pLineGrp={8}&pAgentID={9}&pAgentCName={10}&pRtnCur={11}&pLocationGrp={12}&pChipType={13}",
                                        "RROLLINGLISTDTLRPT", "", "N", __pxCompNo
                                        , Utils.DateTimeToString(_shiftDate), _shift, null, null
                                        , LoginInfo.wLineGrp, "", "", _pwCurrCode, _pwLocationGrp, "A");
            //string pFunctionCd = "RROLLINGLISTDTLRPT";
            Call_ExcelExport(strExtend, base.FunctionCd);
        }

        private async void Call_ExcelExport(string pParam, string pFunctionCd = null, int filterRowNumber = 0) {
            IsSaveBusy = true;
            try {
                GenAccessTokenRp _rp = await _repository.GenAccessToken(pParam);
                if (_rp == null) return;
                if (_rp.msg == ConstantString.STR_OK) {
                    GetExcelExportRp _grp = await _repository.GetExcelExport(_rp.bToken);
                    if (_grp.msg == "OK") {
                        if (_grp.pData == null || _grp.pData.Length == 0)
                            throw new CustomException(Lang.global_msgNoRecord);
                        Open_Files(_grp.pData, pFunctionCd, ExportFileType.EXCEL, 0);
                    }
                    else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _grp.msg + _grp.msgInfo);
                    }

                }
                else {
                    //AppMessages.StatusMessage.Send(new StatusChangeMessage() { Message = _rp.msg });
                }
            }
            catch (CustomException _ce) {
                ShowMessage(_ce.dialogType, _ce.Message);
            }
            catch (Exception ex) {
                throw ex;
            }
            finally {
                IsSaveBusy = false;
            }
        }

        void UcList2VM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "SelectedItem") {
                if (base.MenuFunctionCd == ViewModelCode.COUNTERBAL_EASYBET) {
                    //2019-02-23，EAB和TAB一樣，現在統一為EAB，sp中的TAB暫時沒去除
                    CounterBalV3Rt.pShowType = "EAB";
                    //if (_spvm.UcList2VM.SelectedItem.Key == "EB") {
                    //    CounterBalV3Rt.pShowType = "EAB";
                    //} else {
                    //    CounterBalV3Rt.pShowType = "TAB";
                    //}
                }
                //舊代碼這一句未加上 (SPanel1.Visibility == System.Windows.Visibility.Visible) 
                if (CounterBalV3Rt.pShowType == "") {
                    LoadChipTranBShift(_spvm.UcDateShiftVM.wDate, _spvm.UcDateShiftVM.wShift, _spvm.UcCompanyVM.wCompNo, _spvm.UcCompanyVM.wCageCodeIn, false, "AGENT");
                }
                LoadAuditV2Data();
            }
        }

        private void OnShiftCutMessage(ShiftCutMessage pMessage) {
            if (SearchPanelVM != null && SearchPanelVM.UcDateShiftVM != null) {
                SearchPanelVM.UcDateShiftVM.wDate = pMessage.CurrentCompDate;
                SearchPanelVM.UcDateShiftVM.wShift = (pMessage.CurrentCompShift ?? ' ').ToString();
            }
        }

        private void OnShowNameColumnCommand() {

            if (!VisNameColumn) {

                SearchStr = "櫃數表 - 中文名字";
                Check_ActionCodeProcess("SEARCH_SECRET", new ModelBase { bFunctionCd = ViewModelCode.COUNTERBAL, bType = "ShowNameColumn" }, ViewModelCode.COUNTERBAL);

                SearchStr = "";

            }
        }


        #endregion "private functions"
    }
}
