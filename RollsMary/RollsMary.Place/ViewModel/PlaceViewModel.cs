using GalaSoft.MvvmLight.Command;
using GalaSoft.MvvmLight.Messaging;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Place.Model;
using RollsMary.Place.PlaceService;
using RollsMary.Place.Service;
using RollsMary.Place.View;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Helper.Converters;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.IO;
using System.Linq;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Data;
using System.Windows.Media;
using System.Windows.Media.Imaging;
using System.Windows.Threading;

namespace RollsMary.Place.ViewModel {

    public class PlaceViewModel : Base.ViewModel.ViewModelBase {

        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            __ucCompanyVM.Cleanup();
            __ucDateVM.Cleanup();

            Messenger.Default.Unregister<UpdateCountMessage>(this, OnUpdateCountMessage);
            Messenger.Default.Unregister<PlaceShiftCutMessage>(this, OnPlaceShiftCutMessage);
            Messenger.Default.Unregister<UpdateRowIDMessage>(this, OnUpdateRowIDMessage);
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PlaceViewModel>(TypeKey);
        }

        #region private properties

        private IPlaceRepository __repository;
        private bool __InLoading = false;
        private DispatcherTimer __notifyTimer;

        #endregion private properties

        //Constructor
        public PlaceViewModel(IPlaceRepository pRepository) {
            __repository = pRepository;

            __notifyTimer = new DispatcherTimer();
            __notifyTimer.Tick += TelbTimer_Tick;
            __notifyTimer.Interval = new TimeSpan(0, 0, 0, 0, 550);
            __notifyTimer.Start();

            ShowNameColumnCommand = new RelayCommand(OnShowNameColumnCommand);
            ShoweRollNameColumnCommand = new RelayCommand(OnShoweRollNameColumnCommand);

        }

        #region commands

        private RelayCommand __refreshCommand;

        public RelayCommand RefreshCommand {
            get {
                if (__refreshCommand == null) {
                    __refreshCommand = new RelayCommand(() => Run_Base_Command(CommandLst.SearchCommand));
                }
                return __refreshCommand;
            }
        }

        private RelayCommand<object> __ShowMDBossCommand;

        public RelayCommand<object> ShowMDBossCommand {
            get {
                if (__ShowMDBossCommand == null) {
                    __ShowMDBossCommand = new RelayCommand<object>((param) => OnShowMDBossCommand(param));
                }
                return __ShowMDBossCommand;
            }
        }

        private RelayCommand __todayCommand;

        public RelayCommand TodayCommand {
            get {
                if (__todayCommand == null) {
                    __todayCommand = new RelayCommand(OnTodayCommand);
                }

                return __todayCommand;
            }
        }

        private RelayCommand<object> __followStaffCommand;

        public RelayCommand<object> FollowStaffCommand {
            get {
                if (__followStaffCommand == null) {
                    __followStaffCommand = new RelayCommand<object>((pRecord) => OnFollowStaffCommand(pRecord));
                }
                return __followStaffCommand;
            }
        }

        private RelayCommand<object> __editWinLossCommand;

        public RelayCommand<object> EditWinLossCommand {
            get {
                if (__editWinLossCommand == null) {
                    __editWinLossCommand = new RelayCommand<object>((pRecord) => OnEditWinLossCommand(pRecord));
                }
                return __editWinLossCommand;
            }
        }

        private RelayCommand<object> __PopEditLogCommand;

        public RelayCommand<object> PopEditLogCommand {
            get {
                if (__PopEditLogCommand == null) {
                    __PopEditLogCommand = new RelayCommand<object>((pRecord) => OnPopEditLogCommand(pRecord));
                }
                return __PopEditLogCommand;
            }
        }

        private RelayCommand<object> __addWinLossCommand;

        public RelayCommand<object> AddWinLossCommand {
            get {
                if (__addWinLossCommand == null) {
                    __addWinLossCommand = new RelayCommand<object>((pRecord) => OnAddWinLossCommand(pRecord));
                }
                return __addWinLossCommand;
            }
        }

        private RelayCommand<object> _checkoutWinLossCommand;

        public RelayCommand<object> CheckoutWinLossCommand {
            get {
                if (_checkoutWinLossCommand == null) {
                    _checkoutWinLossCommand = new RelayCommand<object>((pRecord) => OnCheckoutWinLossCommand(pRecord));
                }
                return _checkoutWinLossCommand;
            }
        }

        private RelayCommand<object> __SMSWinLossCommand;

        public RelayCommand<object> SMSWinLossCommand {
            get {
                if (__SMSWinLossCommand == null) {
                    __SMSWinLossCommand = new RelayCommand<object>((pRecord) => OnSMSWinLossCommand(pRecord));
                }
                return __SMSWinLossCommand;
            }
        }

        private RelayCommand<object> __exportCustWinLossCommand;

        public RelayCommand<object> ExportCustWinLossCommand {
            get {
                if (__exportCustWinLossCommand == null) {
                    __exportCustWinLossCommand = new RelayCommand<object>((pListView) => OnExportCustWinLossCommand(pListView));
                }
                return __exportCustWinLossCommand;
            }
        }

        //Run_ListViewExportCommand
        //private RelayCommand<object> __exportRollTranCommand;

        //public RelayCommand<object> ExportRollTranCommand {
        //    get {
        //        if (__exportRollTranCommand == null) {
        //            __exportRollTranCommand = new RelayCommand<object>((pListView) => OnExportRollTranCommand(pListView));
        //        }
        //        return __exportRollTranCommand;
        //    }
        //}

        private RelayCommand<object> __exportRollTranDtlCommand;

        public RelayCommand<object> ExportRollTranDtlCommand {
            get {
                if (__exportRollTranDtlCommand == null) {
                    __exportRollTranDtlCommand = new RelayCommand<object>((pListView) => OnExportRollTranDtlCommand(pListView));
                }
                return __exportRollTranDtlCommand;
            }
        }

        private RelayCommand<object> __rollingTranSelectionChangedCommand;

        public RelayCommand<object> RollingTranSelectionChangedCommand {
            get {
                if (__rollingTranSelectionChangedCommand == null) {
                    __rollingTranSelectionChangedCommand = new RelayCommand<object>((pRecord) => OnRollingTranSelectionChangedCommand(pRecord));
                }
                return __rollingTranSelectionChangedCommand;
            }
        }

        private RelayCommand __newCustWinLossCommand;

        public RelayCommand NewCustWinLossCommand {
            get {
                if (__newCustWinLossCommand == null)
                    __newCustWinLossCommand = new RelayCommand(OnNewCustWinLossCommand);
                return __newCustWinLossCommand;
            }
        }

        private RelayCommand __placeShiftCutCommand;

        public RelayCommand PlaceShiftCutCommand {
            get {
                if (__placeShiftCutCommand == null)
                    __placeShiftCutCommand = new RelayCommand(OnPlaceShiftCutCommand);
                return __placeShiftCutCommand;
            }
        }

        private RelayCommand __exportCommand;
        public RelayCommand ExportCommand {
            get {
                if (__exportCommand == null)
                    __exportCommand = new RelayCommand(OnExportCommand);
                return __exportCommand;
            }
        }

        private RelayCommand __telebetDetailPlaceCommand;

        public RelayCommand TelebetDetailPlaceCommand {
            get {
                if (__telebetDetailPlaceCommand == null)
                    __telebetDetailPlaceCommand = new RelayCommand(OnTelebetDetailPlaceCommand);
                return __telebetDetailPlaceCommand;
            }
        }

        private RelayCommand __operateCommand;

        public RelayCommand OperateCommand {
            get {
                if (__operateCommand == null)
                    __operateCommand = new RelayCommand(OnOperateCommand);
                return __operateCommand;
            }
        }

        private RelayCommand __notifyCommand;

        public RelayCommand NotifyCommand {
            get {
                if (__notifyCommand == null)
                    __notifyCommand = new RelayCommand(OnNotifyCommand);
                return __notifyCommand;
            }
        }

        public RelayCommand ShowNameColumnCommand { get; private set; }

        private bool __VisNameColumn = false;

        public bool VisNameColumn {
            get { return __VisNameColumn; }
            set { Set(() => VisNameColumn, ref __VisNameColumn, value); }
        }

        public RelayCommand ShoweRollNameColumnCommand { get; private set; }

        private bool __ViseRollNameColumn = false;

        public bool ViseRollNameColumn {
            get { return __ViseRollNameColumn; }
            set { Set(() => ViseRollNameColumn, ref __ViseRollNameColumn, value); }
        }

        #endregion commands

        #region getters and setters

        private UcCompanyViewModel __ucCompanyVM;

        public UcCompanyViewModel UcCompanyVM {
            get {
                if (__ucCompanyVM == null) {
                    __ucCompanyVM = new UcCompanyViewModel();
                    __ucCompanyVM.IsShowAllLocation = __ucCompanyVM.IsShowLocation = false;
                    __ucCompanyVM.IsShowAllCompany = true;
                    __ucCompanyVM.IsShowDropDownComp = true;
                    __ucCompanyVM.IsShowCurrCode = true;
                    __ucCompanyVM.IsShowAllCurrency = true;

                    __ucCompanyVM.PropertyChanged += __ucCompanyVM_PropertyChanged;
                }
                return __ucCompanyVM;
            }
        }

        private UcDateViewModel __ucDateVM = null;

        public UcDateViewModel UcDateVM {
            get {
                if (__ucDateVM == null) {
                    __ucDateVM = new UcDateViewModel();
                    __ucDateVM.IsShowDate = true;
                    __ucDateVM.IsShowYear = false;
                    __ucDateVM.IsShowYearMth = false;
                    if (__ucDateVM.wDate != LoginInfo.wPlaceDate)
                        __ucDateVM.wDate = LoginInfo.wPlaceDate;

                    __ucDateVM.PropertyChanged += __ucDateVM_PropertyChanged;
                }

                return __ucDateVM;
            }
        }

        private void __ucDateVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "wDate") {
                //Run_Base_Command(CommandLst.SearchCommand);
            }
        }

        private ObservableCollection<GetCustWinLossTranByCompResult> __custWinLossTranByCompDataList;

        public ObservableCollection<GetCustWinLossTranByCompResult> CustWinLossTranByCompDataList {
            get {
                return __custWinLossTranByCompDataList;
            }
            set {
                Set(() => CustWinLossTranByCompDataList, ref __custWinLossTranByCompDataList, value);
                RefreshTotalValue();
            }
        }

        private GetCustWinLossTranByCompResult __custWinLossTranByCompDataListSelected;

        public GetCustWinLossTranByCompResult CustWinLossTranByCompDataListSelected {
            get {
                return __custWinLossTranByCompDataListSelected;
            }
            set {
                Set(() => CustWinLossTranByCompDataListSelected, ref __custWinLossTranByCompDataListSelected, value);
            }
        }

        private ObservableCollection<GetRollTranInForPlaceByCageResult> __rollTranInForPlaceByCagDataList;

        public ObservableCollection<GetRollTranInForPlaceByCageResult> RollTranInForPlaceByCageDataList {
            get {
                return __rollTranInForPlaceByCagDataList;
            }
            set {
                Set(() => RollTranInForPlaceByCageDataList, ref __rollTranInForPlaceByCagDataList, value);
            }
        }

        private ObservableCollection<GetRollTranDtlByTranResult> __rollTranDtlByTran;

        public ObservableCollection<GetRollTranDtlByTranResult> RollTranDtlByTran {
            get {
                return __rollTranDtlByTran;
            }
            set {
                Set(() => RollTranDtlByTran, ref __rollTranDtlByTran, value);
            }
        }

        private SolidColorBrush __notifyBtnForegroundColor = new SolidColorBrush(Colors.White);

        public SolidColorBrush NotifyBtnForegroundColor {
            get { return __notifyBtnForegroundColor; }
            set { Set(() => NotifyBtnForegroundColor, ref __notifyBtnForegroundColor, value); }
        }

        private SolidColorBrush __notifyBtnBackgroundColor = new SolidColorBrush(Colors.Black);

        public SolidColorBrush NotifyBtnBackgroundColor {
            get { return __notifyBtnBackgroundColor; }
            set { Set(() => NotifyBtnBackgroundColor, ref __notifyBtnBackgroundColor, value); }
        }

        private void TelbTimer_Tick(object sender, EventArgs e) {
            if (PotentialAgentCount > 0) {
                if (Colors.Red.Equals(NotifyBtnBackgroundColor.Color)) {
                    Color color = (Color)ColorConverter.ConvertFromString("#545554");
                    NotifyBtnBackgroundColor = new SolidColorBrush(color);
                } else {
                    NotifyBtnBackgroundColor = new SolidColorBrush(Colors.Red);
                }
            } else {
                Color color = (Color)ColorConverter.ConvertFromString("#545554");
                NotifyBtnBackgroundColor = new SolidColorBrush(color);
                NotifyBtnForegroundColor = new SolidColorBrush(Colors.White);
            }
        }

        //private List<CurrencyModel> __currCodeList = new List<CurrencyModel>();
        //public List<CurrencyModel> CurrCodeList {
        //    get {
        //        __currCodeList = SysInfo.Currency.Where(w => LoginInfo.wCurrCodeAvailable.Contains(w.wCurrCode)).ToList();

        //        if (LoginInfo.wCurrCodeAvailable.Contains(","))
        //            __currCodeList.Add(new CurrencyModel() { wCurrCode = "*", wCName = Lang.txtAll });

        //        return __currCodeList.OrderBy(q => q.wCurrCode).ToList();
        //    }
        //    set {
        //        Set(() => CurrCodeList, ref __currCodeList, value);
        //    }
        //}



        //public string __showCompany = "N";

        //public string ShowCompany {
        //    get { return __showCompany; }
        //    set { Set(() => ShowCompany, ref __showCompany, value); }
        //}

        private string __HideColumns = "";
        public string HideColumns { get { return __HideColumns; } set { Set(() => HideColumns, ref __HideColumns, value); } }

        public bool __isCurrent = false;
        public bool IsCurrent {
            get { return __isCurrent; }
            set {
                bool _previousValue = __isCurrent;

                Set(() => IsCurrent, ref __isCurrent, value);
                if (_previousValue != value)
                    FilterCustWinLossData();


            }
        }

        private bool __isShiftCutOff = false;

        public bool IsShiftCutOff {
            get { return __isShiftCutOff; }
            set {
                Set(() => IsShiftCutOff, ref __isShiftCutOff, value);
            }
        }

        //private string __currCode = "*";

        //public string CurrCode {
        //    get { return __ucCompanyVM.wCurrCode; }
        //    set {
        //        __ucCompanyVM.wCurrCode = value;

        //        //RefreshTotalValue();

        //        //if (_totWinLoss >= 0)
        //        //    tbTotWinLossVal.Foreground = new SolidColorBrush(Color.FromArgb(100, 0, 0, 255));
        //        //else
        //        //    tbTotWinLossVal.Foreground = new SolidColorBrush(Color.FromArgb(100, 255, 0, 0));

        //        //TotWinLossVal.Text = AcsUtils.GetValueByBase(_totWinLoss).ToString("#,##0.####");

        //        //tbTotWinVal.Text = AcsUtils.GetValueByBase(_totWin).ToString("#,##0.####");
        //        //tbTotLossVal.Text = AcsUtils.GetValueByBase(_totLoss).ToString("#,##0.####");
        //    }
        //}
        private string __totalWinLossValStr = "";
        public string TotalWinLossValStr {
            get { return __totalWinLossValStr; }
            set { Set(() => TotalWinLossValStr, ref __totalWinLossValStr, value); }
        }

        private string __totalWinValStr = "";
        public string TotalWinValStr {
            get { return __totalWinValStr; }
            set { Set(() => TotalWinValStr, ref __totalWinValStr, value); }
        }

        private string __totalLossValStr = "";
        public string TotalLossValStr {
            get { return __totalLossValStr; }
            set { Set(() => TotalLossValStr, ref __totalLossValStr, value); }
        }

        private decimal __totalWinLossVal = 0;

        public decimal TotalWinLossVal {
            get { return __totalWinLossVal; }
            set { Set(() => TotalWinLossVal, ref __totalWinLossVal, value); }
        }

        private decimal __totalWinVal = 0;

        public decimal TotalWinVal {
            get { return __totalWinVal; }
            set { Set(() => TotalWinVal, ref __totalWinVal, value); }
        }

        private decimal __totalLossVal = 0;

        public decimal TotalLossVal {
            get { return __totalLossVal; }
            set { Set(() => TotalLossVal, ref __totalLossVal, value); }
        }

        private int __potentialAgentCount = 0;

        public int PotentialAgentCount {
            get { return __potentialAgentCount; }
            set { Set(() => PotentialAgentCount, ref __potentialAgentCount, value); }
        }

        private int __telBCount = 0;

        public int TelBCount {
            get { return __telBCount; }
            set { Set(() => TelBCount, ref __telBCount, value); }
        }

        private int __operateCount = 0;

        public int OperateCount {
            get { return __operateCount; }
            set { Set(() => OperateCount, ref __operateCount, value); }
        }

        private bool __allowRefresh = false;

        public bool AllowRefresh {
            get { return __allowRefresh; }
            set { Set(() => AllowRefresh, ref __allowRefresh, value); }
        }


        private string __txtNumberOfCustomer = "0";

        public string txtNumberOfCustomer {
            get { return __txtNumberOfCustomer; }
            set { Set(() => txtNumberOfCustomer, ref __txtNumberOfCustomer, value); }
        }

        private string __txtNumberOfCustomerIn = "0";

        public string txtNumberOfCustomerIn {
            get { return __txtNumberOfCustomerIn; }
            set { Set(() => txtNumberOfCustomerIn, ref __txtNumberOfCustomerIn, value); }
        }

        private string __txtNumberOfCustomerOut = "0";

        public string txtNumberOfCustomerOut {
            get { return __txtNumberOfCustomerOut; }
            set { Set(() => txtNumberOfCustomerOut, ref __txtNumberOfCustomerOut, value); }
        }

        private string _txtNumberOfTelbet = "0";
        public string txtNumberOfTelbet {
            get { return _txtNumberOfTelbet; }
            set { Set(() => txtNumberOfTelbet, ref _txtNumberOfTelbet, value); }
        }

        private string _txtNumberOfTelbetIn = "0";
        public string txtNumberOfTelbetIn {
            get { return _txtNumberOfTelbetIn; }
            set { Set(() => txtNumberOfTelbetIn, ref _txtNumberOfTelbetIn, value); }
        }

        private string _txtNumberOfTelbetOut = "0";
        public string txtNumberOfTelbetOut {
            get { return _txtNumberOfTelbetOut; }
            set { Set(() => txtNumberOfTelbetOut, ref _txtNumberOfTelbetOut, value); }
        }

        private string _txtNumberOfLive = "0";
        public string txtNumberOfLive {
            get { return _txtNumberOfLive; }
            set { Set(() => txtNumberOfLive, ref _txtNumberOfLive, value); }
        }

        private string _txtNumberOfLiveIn = "0";
        public string txtNumberOfLiveIn {
            get { return _txtNumberOfLiveIn; }
            set { Set(() => txtNumberOfLiveIn, ref _txtNumberOfLiveIn, value); }
        }

        private string _txtNumberOfLiveOut = "0";
        public string txtNumberOfliveOut {
            get { return _txtNumberOfLiveOut; }
            set { Set(() => txtNumberOfliveOut, ref _txtNumberOfLiveOut, value); }
        }

        private string _txtNumberOfEasyBet = "0";
        public string txtNumberOfEasyBet {
            get { return _txtNumberOfEasyBet; }
            set { Set(() => txtNumberOfEasyBet, ref _txtNumberOfEasyBet, value); }
        }

        private string _txtNumberOfEasyBetIn = "0";
        public string txtNumberOfEasyBetIn {
            get { return _txtNumberOfEasyBetIn; }
            set { Set(() => txtNumberOfEasyBetIn, ref _txtNumberOfEasyBetIn, value); }
        }

        private string _txtNumberOfEasyBetOut = "0";
        public string txtNumberOfEasyBetOut {
            get { return _txtNumberOfEasyBetOut; }
            set { Set(() => txtNumberOfEasyBetOut, ref _txtNumberOfEasyBetOut, value); }
        }


        private bool __showTelbDet;
        public bool ShowTelbDet {
            get {
                return __showTelbDet && LoginInfo.RoleFunctionList.Where(q => q.wFunctionCd == "CUSTOMERTELBLST" && q.wActionType != "MENU").Any();
            }
            set { Set(() => ShowTelbDet, ref __showTelbDet, value); }
        }


        private Visibility __VisAgentMeetUp;

        public Visibility VisAgentMeetUp {
            get { return __VisAgentMeetUp; }
            set { Set(() => VisAgentMeetUp, ref __VisAgentMeetUp, value); }
        }

        private Visibility __VisCashNotify;

        public Visibility VisCashNotify {
            get { return __VisCashNotify; }
            set { Set(() => VisCashNotify, ref __VisCashNotify, value); }
        }
        #endregion getters and setters

        #region public functions

        public override void Set_ViewModel() {
            FunctionCd = Share.Global.Constants.ViewModelCode.PLACE;
            ModuleTitle = Lang.typePLACE_Core;
            TitleName = Lang.typePLACE_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {
            ShowTelbDet = false;
            if (LoginInfo.wLineGrp == "") {
                ShowTelbDet = true;
            }
            if (!SysInfo.isTelbComp()) {
                ShowTelbDet = false;
            }

            if (LoginInfo.wIsPlaceNotifyTranMD) {
                VisAgentMeetUp = Visibility.Visible;
                VisCashNotify = Visibility.Collapsed;
            } else {
                VisCashNotify = Visibility.Visible;
                VisAgentMeetUp = Visibility.Collapsed;
            }

            UcCompanyVM.wCurrCode = "";//LoginInfo.wCurrCode;
            UcCompanyVM.wCompNo = LoginInfo.wCompNo;
            UcCompanyVM.wCageCodeIn = LoginInfo.wCageCodeIn;
            UcDateVM.wDate = LoginInfo.wPlaceDate;
            Run_Base_Command(CommandLst.SearchCommand);
            RegisterMessage();

            base.Preload();
        }

        public override void Run_ResetCommand() {
            base.Run_ResetCommand();
        }

        public override bool Before_SearchCommand() {
            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            LoadData();
            base.Run_SearchCommand();
        }

        public override void Run_ExportCommand() {
            OnExportCommand();
            base.Run_ExportCommand();
        }

        public override void Run_AddCommand() {
            Messenger.Default.Register<PopupReturnMessage>(this, TypeKey + "_INSERT", m => {
                Messenger.Default.Unregister<PopupReturnMessage>(this, TypeKey + "_INSERT");
                Run_Base_Command(CommandLst.SearchCommand);
            });

            CreatePopup(typeof(PlaceCustDtlView), TypeKey + "_INSERT", new ModelBase() { bData = NewCustWinLoss(null) }, true, ActionType.INSERT, false, false, true, ScrollBarVisibility.Disabled);
            //Messenger.Default.Send(new FunctionMessage {
            //    pLibraryName = "RollsMary.Place.dll",
            //    pNamespace = "RollsMary.Place.View.PlaceCustDtlView",
            //    pRtnToken = TypeKey + "_INSERT",
            //    pAuthorized = null,
            //    pParentTypeKey = TypeKey,
            //    pCallMethod = CallMethod.Popup,
            //    IsPopupButton = true,
            //    pActionType = ActionType.INSERT,
            //    IsPopupAutoLocation = false,
            //    //IsFixedHeight = true, //Fix  Popup 可以跟番果 main page location (dual mon)
            //    IsPopupFullScreen = true,
            //    pScrollBarVisibility = ScrollBarVisibility.Disabled,
            //    pParam = new ModelBase() { bData = NewCustWinLoss(null) }
            //});
            base.Run_AddCommand();
        }


        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            if (pActionType == "SEARCH_SECRET" && pFunctionCd == ViewModelCode.PLACE) {
                if (pParam.bType == "ShowNameColumn") {
                    VisNameColumn = true;
                    return;
                }

                if (pParam.bType == "ShoweRollNameColumn") {
                    ViseRollNameColumn = true;
                    return;
                }
            } else

            if (pParam != null) {
                PlaceActionType _pat = (PlaceActionType)pParam.bPageActionType;

                if (_pat.HasFlag(PlaceActionType.ENTER)) {
                    if (pParam.bData is GetRollTranInForPlaceByCageResult)
                        pParam.bData = NewCustWinLoss(pParam.bData as GetRollTranInForPlaceByCageResult);

                    //Messenger.Default.Register<PopupReturnMessage>(this, TypeKey + "_ENTER", m => {
                    //    Messenger.Default.Unregister<PopupReturnMessage>(this, TypeKey + "_ENTER");
                    //    LoadData();
                    //});

                    CreatePopup(typeof(PlaceCustDtlView), TypeKey + "_ENTER", pParam, true, pParam.bActionType, true, false, true, ScrollBarVisibility.Disabled);
                    //Messenger.Default.Send(new FunctionMessage {
                    //    pLibraryName = "RollsMary.Place.dll",
                    //    pNamespace = "RollsMary.Place.View.PlaceCustDtlView",
                    //    pRtnToken = TypeKey + "_INSERT",
                    //    pAuthorized = null,
                    //    pParentTypeKey = TypeKey,
                    //    pCallMethod = CallMethod.Popup,
                    //    IsPopupButton = true,
                    //    pActionType = pParam.bActionType,
                    //    IsPopupAutoLocation = false,
                    //    //IsFixedHeight = true, //Fix  Popup 可以跟番果 main page location (dual mon)
                    //    IsPopupFullScreen = true,
                    //    pScrollBarVisibility = ScrollBarVisibility.Disabled,
                    //    pParam = pParam
                    //});
                } else if (_pat.HasFlag(PlaceActionType.CHECKOUT)) {
                    Messenger.Default.Register<PopupReturnMessage>(this, TypeKey + "_CHECKOUT", m => {
                        Messenger.Default.Unregister<PopupReturnMessage>(this, TypeKey + "_CHECKOUT");
                        LoadData();
                    });
                    if ((((GetRollTranInForPlaceByCageResult)pParam.bData).wTelbSessionID ?? -1) != -1) {
                        GetMCustomerTelbLogBySessionIDRp _rp = new GetMCustomerTelbLogBySessionIDRp();
                        _rp = __repository.GetMCustomerTelbLogBySessionID(
                                    new GetMCustomerTelbLogBySessionIDRt {
                                        pSessionID = Convert.ToInt64(((GetRollTranInForPlaceByCageResult)pParam.bData).wTelbSessionID),
                                        pRollTranRid = ((GetRollTranInForPlaceByCageResult)pParam.bData).RowID
                                    }
                        );
                        if (_rp.wLst.FirstOrDefault().wRollingStatus == '2') {
                            CreatePopup(typeof(PlaceCheckoutView), TypeKey + "_CHECKOUT", pParam, true, pParam.bActionType, true);
                        } else {
                            ShowMessage(DialogType.Information, Lang.msgSCMCustExitYet);
                        }
                    } else {
                        CreatePopup(typeof(PlaceCheckoutView), TypeKey + "_CHECKOUT", pParam, true, pParam.bActionType, true);
                    }
                } else if (_pat.HasFlag(PlaceActionType.EDIT)) {
                    if (pParam.bData is GetCustWinLossTranByCompResult) {
                        //Messenger.Default.Register<PopupReturnMessage>(this, TypeKey + "_INSERT", m => {
                        //    Messenger.Default.Unregister<PopupReturnMessage>(this, TypeKey + "_INSERT");
                        //    LoadData();
                        //});

                        CreatePopup(typeof(PlaceCustDtlView), TypeKey + "_INSERT", pParam, true, pParam.bActionType, false, false, true, ScrollBarVisibility.Disabled);
                        //Messenger.Default.Send(new FunctionMessage {
                        //    pLibraryName = "RollsMary.Place.dll",
                        //    pNamespace = "RollsMary.Place.View.PlaceCustDtlView",
                        //    pRtnToken = TypeKey + "_INSERT",
                        //    pAuthorized = null,
                        //    pParentTypeKey = TypeKey,
                        //    pCallMethod = CallMethod.Popup,
                        //    IsPopupButton = true,
                        //    pActionType = pParam.bActionType,
                        //    IsPopupAutoLocation = false,
                        //    //IsFixedHeight = true, //Fix  Popup 可以跟番果 main page location (dual mon)
                        //    IsPopupFullScreen = true,
                        //    pScrollBarVisibility = ScrollBarVisibility.Disabled,
                        //    pParam = pParam
                        //});
                    }
                } else if (_pat.HasFlag(PlaceActionType.SMS)) {
                    if (pParam.bData is GetRollTranInForPlaceByCageResult) {
                        GetRollTranInForPlaceByCageResult _data = pParam.bData as GetRollTranInForPlaceByCageResult;
                        bool _hasErrorUpdateWinLoss = false;

                        if (_data.wCustExternalRollRid != null) {
                            SetProcessCustExternalRollRp _rtnCustExtRoll = __repository.SetProcessCustExternalRoll(
                                                                new SetProcessCustExternalRollRt {
                                                                    wLst = new SetProcessCustExternalRollModel[] {
                                                                                new SetProcessCustExternalRollModel {
                                                                                        wCompNo = LoginInfo.wCompNo,
                                                                                        wSysStage = '4',
                                                                                        wSysStatus = 'C',
                                                                                        wCustomerID = _data.wCustExternalCustID,
                                                                                        wCustomerRid = _data.wCustExternalRollCustRid ?? 0,
                                                                                        wCustExternalRollRid = _data.wCustExternalRollRid ?? 0,
                                                                                        wCapitalAmt = _data.wCustExternalRollCapitalAmt ?? 0,
                                                                                        wRollTranRid = _data.RowID,
                                                                                        wWinLossAmt = _data.wCustWinLoss ?? 0,
                                                                                        wUpdBy = base.UpdateUserRid ?? 0
                                                                                        }
                                                                    },
                                                                    bActionType = 'E',
                                                                    bMainCompNo = LoginInfo.wCompMainNo
                                                                });
                            if (_rtnCustExtRoll.msg != "OK") {
                                _hasErrorUpdateWinLoss = true;
                                ShowMessage(DialogType.Error, _rtnCustExtRoll.msg);
                            }
                        }

                        if (!_hasErrorUpdateWinLoss) {
                            //Send winloss sms
                            pParam.bRt = new GetIOURt() {
                                pCompNo = _data.wCompNo,
                                pStartDateTime = _data.wInDateTime,
                                pRollTranNo = _data.RowID.ToString(),
                                pCurrCode = LoginInfo.wCurrCode,
                                pCurrCodeAvailable = LoginInfo.wCurrCodeAvailable,
                                pAgentCodeIn = _data.wAgentCodeIn,
                                pRefNoBPlay = _data.wRefNoBPlay
                            };

                            CreatePopup(typeof(PlaceIOUView), "", pParam, true, pParam.bActionType, true);
                        }
                    }
                }
            }
        }

        public override void Run_CloseCommand() {
            base.Run_CloseCommand();
        }

        //public override void Run_ListViewExportCommand(object pListView) {
        //    string _tag = Func.GetListViewTag(pListView);
        //    switch (_tag) {
        //        case "GetRollTranInForPlaceByCageResult":
        //            base.Base_ListViewExport<GetRollTranInForPlaceByCageResult>(pListView);
        //            break;

        //        case "GetRollTranDtlByTranResult":
        //            base.Base_ListViewExport<GetRollTranDtlByTranResult>(pListView);
        //            break;

        //        //case "GetCustWinLossTranByCompResult":
        //        default:
        //            base.Base_ListViewExport<GetCustWinLossTranByCompResult>(pListView);
        //            break;
        //    }
        //}

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            if (pFunctionCd == ViewModelCode.PLACE_SHIFTCUT) {
                if (pRtnType == PopupResultType.Success) {
                    GetSwitchPlaceShift();
                }
                IsShiftCutOff = false;
            } else
                Run_SearchCommand();
        }

        #endregion public functions

        #region private functions

        private void LoadData() {
            Set_CommandEnable(CommandLst.SMSCommand, false);
            HideColumns = __ucCompanyVM.SelectedCompany.wCompNo == 0 ? "" : "2";
            LoadDataAll();
            GetCustomerCountTelebetTran();
            LoadOperateNotifyCount();
            LoadPlaceNotifyCount();
            LoadCustWinLossTran();
        }

        private void RegisterMessage() {
            Messenger.Default.Unregister<UpdateCountMessage>(this, OnUpdateCountMessage);
            Messenger.Default.Unregister<PlaceShiftCutMessage>(this, OnPlaceShiftCutMessage);
            Messenger.Default.Unregister<UpdateCustomerTelebetLogMessage>(this, OnUpdateCustomerTelebetLogMessage);
            Messenger.Default.Unregister<UpdateRowIDMessage>(this, OnUpdateRowIDMessage);

            Messenger.Default.Register<UpdateCountMessage>(this, OnUpdateCountMessage);
            Messenger.Default.Register<PlaceShiftCutMessage>(this, OnPlaceShiftCutMessage);
            Messenger.Default.Register<UpdateCustomerTelebetLogMessage>(this, OnUpdateCustomerTelebetLogMessage);
            Messenger.Default.Register<UpdateRowIDMessage>(this, OnUpdateRowIDMessage);
        }

        private void OnUpdateCountMessage(UpdateCountMessage pMsg) {
            if (pMsg.Type == Share.Global.Constants.SignalRCode.AgentRollTran_PLACE) {
                //PotentialAgentCount = pMsg.Count;
                LoadPlaceNotifyCount();
            } else if (pMsg.Type == Share.Global.Constants.SignalRCode.CustomerTelebetLog_PLACE) {
                TelBCount = pMsg.Count;
            } else if (pMsg.Type == Share.Global.Constants.SignalRCode.OperateTran_PLACE) {
                OperateCount = pMsg.Count;
            } else if (pMsg.Type == Share.Global.Constants.SignalRCode.RollTran_PLACE) {
                AllowRefresh = true;
            }
        }

        private void OnUpdateRowIDMessage(UpdateRowIDMessage pMsg) {
            if (pMsg.Type == Share.Global.Constants.SignalRCode.QuickTranRequest) { // && pMsg.RowIDLst.Contains(LoginInfo.wUserRid ?? 0)
                //  LoadCustWinLossTran();
                //20171106 新數/加彩 trigger auto refresh
                LoadDataAll();
            }
        }


        private void OnPlaceShiftCutMessage(PlaceShiftCutMessage pMessage) {
            if (!IsShiftCutOff)
                OnTodayCommand();
        }

        private void OnUpdateCustomerTelebetLogMessage(UpdateCustomerTelebetLogMessage pMessage) {
            GetCustomerCountTelebetTran();
        }

        private async void GetCustomerCountTelebetTran(bool pIsChangeComp = false) {
            try {
                GetCustomerCountTelebetTranRt _rt = new GetCustomerCountTelebetTranRt() { pCompNo = LoginInfo.wCompNo, pOperateType = "PLACE" };
                GetCustomerCountTelebetTranRp _u = await __repository.GetCustomerCountTelebetTran(_rt);
                if (_u.msg == "OK") {
                    if (_u.wLst == null) {
                        ShowMessage(DialogType.Information, Lang.txtNoData);
                    } else {
                        GetCustomerCountTelebetTranResult _data = _u.wLst.FirstOrDefault();
                        TelBCount = _data.cnt ?? 0;
                    }
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, _ex.Message);
            }
        }

        private async void LoadDataAll() {
            if (!__InLoading) {
                __InLoading = true;
                IsBusy = true;
                try {
                    IsCurrent = false;
                    GetCustWinLossTranByCompRp _wlRp = await __repository.GetCustWinLossTranByComp(
                            "",
                            "",
                            __ucCompanyVM.SelectedCompany == null ? LoginInfo.wCompNo : __ucCompanyVM.SelectedCompany.wCompNo,
                            __ucCompanyVM.SelectedCompany == null ? LoginInfo.wCageCodeIn : __ucCompanyVM.SelectedCompany.wCageCodeIn,
                            LoginInfo.wLineGrp,
                            UcDateVM.wDate ?? System.DateTime.Now,
                            __ucCompanyVM.wCurrCode ?? "",
                            99999,
                            1);

                    if (_wlRp.wRecordCount > 0) {
                        CustWinLossTranByCompDataList = new ObservableCollection<GetCustWinLossTranByCompResult>(_wlRp.wLst);

                        txtNumberOfCustomer = _wlRp.wRecordCount.ToString();
                        txtNumberOfCustomerIn = _wlRp.wLst.Where(q => q.wStatus == 'O').Count().ToString();
                        txtNumberOfCustomerOut = _wlRp.wLst.Where(q => q.wStatus == 'C').Count().ToString();

                    } else {
                        if (CustWinLossTranByCompDataList != null)
                            CustWinLossTranByCompDataList.Clear();

                        txtNumberOfCustomer = "0";
                        txtNumberOfCustomerIn = "0";
                        txtNumberOfCustomerOut = "0";

                        TotalWinLossValStr = "0";
                        TotalWinValStr = "0";
                        TotalLossValStr = "0";

                        //ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }




                    GetRollTranInForPlaceByCageRp _rollRp = await __repository.GetRollTranInForPlaceByCage(
                        __ucCompanyVM.SelectedCompany == null ? LoginInfo.wCompNo : __ucCompanyVM.SelectedCompany.wCompNo,
                        __ucCompanyVM.SelectedCompany == null ? LoginInfo.wCageCodeIn : __ucCompanyVM.SelectedCompany.wCageCodeIn,
                        LoginInfo.wLineGrp,
                        "N",
                        LoginInfo.wInputDate ?? System.DateTime.Now,
                        99999,
                        1);

                    if (_rollRp.wRecordCount > 0) {
                        RollTranInForPlaceByCageDataList = new ObservableCollection<GetRollTranInForPlaceByCageResult>(_rollRp.wLst);
                    } else {
                        if (RollTranInForPlaceByCageDataList != null)
                            RollTranInForPlaceByCageDataList.Clear();

                        //ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }

                    RefreshColor();
                } catch (Exception ex) {
                    throw ex;
                } finally {
                    IsBusy = false;
                    __InLoading = false;
                }
            }
        }

        private async void LoadPlaceNotifyCount() {
            try {
                IsBusy = true;
                GetPlaceNotifyTranLstRt _rt = new GetPlaceNotifyTranLstRt();
                _rt.pCompNo = __ucCompanyVM.SelectedCompany == null ? LoginInfo.wCompNo : __ucCompanyVM.SelectedCompany.wCompNo;

                if (LoginInfo.wIsPlaceNotifyTranMD) {
                    GetPlaceNotifyTranMDLstRp _a = await __repository.GetPlaceNotifyTranMDLst(_rt);
                    if (_a.msg == "OK") {
                        PotentialAgentCount = _a.wRecordCount ?? 0;
                    } else {
                        PotentialAgentCount = 0;
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _a.msg);
                    }

                } else {
                    GetPlaceNotifyTranLstRp _a = await __repository.GetPlaceNotifyTranLst(_rt);
                    if (_a.msg == "OK") {
                        //if (_a.wRecordCount > 0) {
                        //    PlaceNotifyTranLstResult = new ObservableCollection<GetPlaceNotifyTranLstResult>(_a.wLst);
                        //} else {
                        //    if (PlaceNotifyTranLstResult != null) {
                        //        PlaceNotifyTranLstResult.Clear();
                        //    }
                        //    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                        //}
                        PotentialAgentCount = _a.wRecordCount ?? 0;
                    } else {
                        PotentialAgentCount = 0;
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _a.msg);
                    }
                }

            } finally {
                IsBusy = false;
            }
        }

        private async void LoadOperateNotifyCount() {
            try {
                IsBusy = true;
                if (LoginInfo.wIsOperateNewDbFlow) {
                    GetOperateTranDtl_PLACE_CntRt _rt = new GetOperateTranDtl_PLACE_CntRt();
                    _rt.pCompNo = LoginInfo.wCompNo;
                    GetOperateTranDtl_PLACE_CntRp _rp = await __repository.GetOperateTranDtl_PLACE_Cnt(_rt);
                    OperateCount = _rp.wRecordCount ?? 0;
                } else {
                    GetOperateTranDtl_PLACERt _rt = new GetOperateTranDtl_PLACERt();
                    _rt.pCompNo = LoginInfo.wCompNo;
                    GetOperateTranDtl_PLACERp _rp = await __repository.GetOperateTranDtl_PLACE(_rt);
                    OperateCount = (_rp.wLst == null) ? 0 : _rp.wLst.Count();
                }

            } finally {
                IsBusy = false;
            }
        }

        private async void LoadCustWinLossTran() {
            IsBusy = true;
            try {
                IsCurrent = false;
                GetCustWinLossTranByCompRp _wlRp = await __repository.GetCustWinLossTranByComp(
                        "",
                        "",
                        __ucCompanyVM.SelectedCompany == null ? LoginInfo.wCompNo : __ucCompanyVM.SelectedCompany.wCompNo,
                        __ucCompanyVM.SelectedCompany == null ? LoginInfo.wCageCodeIn : __ucCompanyVM.SelectedCompany.wCageCodeIn,
                        LoginInfo.wLineGrp,
                        UcDateVM.wDate ?? System.DateTime.Now,
                        __ucCompanyVM.wCurrCode ?? "",
                        99999,
                        1);

                if (_wlRp.wRecordCount > 0) {
                    CustWinLossTranByCompDataList = new ObservableCollection<GetCustWinLossTranByCompResult>(_wlRp.wLst);

                    txtNumberOfCustomer = _wlRp.wRecordCount.ToString();
                    txtNumberOfCustomerIn = _wlRp.wLst.Where(q => q.wStatus == 'O').Count().ToString();
                    txtNumberOfCustomerOut = _wlRp.wLst.Where(q => q.wStatus == 'C').Count().ToString();

                    IEnumerable<GetCustWinLossTranByCompResult> _teleBetlst = _wlRp.wLst.Where(q => q.wPlayType != null && q.wPlayType.Contains("TEL"));
                    IEnumerable<GetCustWinLossTranByCompResult> _liveLst = _wlRp.wLst.Where(q => q.wPlayType == null || q.wPlayType.Contains("LIVE") || q.wPlayType == "");
                    IEnumerable<GetCustWinLossTranByCompResult> _easyBetLst = _wlRp.wLst.Where(q => q.wPlayType == "EASYBET");


                    txtNumberOfTelbet = _teleBetlst.Count().ToString();
                    txtNumberOfTelbetIn = _teleBetlst.Where(q => q.wStatus == 'O').Count().ToString();
                    txtNumberOfTelbetOut = _teleBetlst.Where(q => q.wStatus == 'C').Count().ToString();
                    txtNumberOfLive = _liveLst.Count().ToString();
                    txtNumberOfLiveIn = _liveLst.Where(q => q.wStatus == 'O').Count().ToString();
                    txtNumberOfliveOut = _liveLst.Where(q => q.wStatus == 'C').Count().ToString();
                    txtNumberOfEasyBet = _easyBetLst.Count().ToString();
                    txtNumberOfEasyBetIn = _easyBetLst.Where(q => q.wStatus == 'O').Count().ToString();
                    txtNumberOfEasyBetOut = _easyBetLst.Where(q => q.wStatus == 'C').Count().ToString();
                } else {
                    if (CustWinLossTranByCompDataList != null)
                        CustWinLossTranByCompDataList.Clear();

                    txtNumberOfCustomer = "0";
                    txtNumberOfCustomerIn = "0";
                    txtNumberOfCustomerOut = "0";

                    TotalWinLossValStr = "0";
                    TotalWinValStr = "0";
                    TotalLossValStr = "0";

                    //ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }

                RefreshColor();
            } catch (Exception ex) {
                throw ex;
            } finally {
                IsBusy = false;
            }

        }

        private void FilterCustWinLossData() {
            if (IsCurrent)
                CustWinLossTranByCompDataList = new ObservableCollection<GetCustWinLossTranByCompResult>(CustWinLossTranByCompDataList.Where(w => w.wStatus == 'O').ToList());
            else
                Run_Base_Command(CommandLst.SearchCommand);
        }

        private void OnEditWinLossCommand(object pRecord) {
            ActionType _at = ActionType.EDIT;
            PlaceActionType _pat = PlaceActionType.EDIT;
            Check_ActionCodeProcess(_at.ToString(), new ModelBase() { bData = pRecord, bActionType = _at, bPageActionType = _pat });
        }

        private void OnPopEditLogCommand(object pRecord) {
            //ActionType _at = ActionType.EDIT;
            //PlaceActionType _pat = PlaceActionType.EDIT;
            //Check_ActionCodeProcess(_at.ToString(), new ModelBase() { bData = pRecord, bActionType = _at, bPageActionType = _pat });

            var _Task_GetCustWinLossTranLog = Task.Run(() => __repository.GetCustWinLossTranLog(
                    new GetCustWinLossTranLogRt {
                        pCustWinLossTranRID = ((GetCustWinLossTranByCompResult)pRecord).RowID
                    }
                ));

            Task.WaitAll(_Task_GetCustWinLossTranLog);


            List<GetCustWinLossTranLogResult> GetCustWinLossTranLogLst = _Task_GetCustWinLossTranLog.Result.wLst.ToList();

            if (GetCustWinLossTranLogLst != null) {

                var _GridView = new GridView();

                Share.Helper.Converters.Amount10kConvertor __converter_10K = new Share.Helper.Converters.Amount10kConvertor();


                GridViewColumn _Col_AgentCode_Display = new GridViewColumn { Header = Lang.mAgentCode, DisplayMemberBinding = new Binding("wAgentCode_Display") };
                GridViewColumn _Col_wCName = new GridViewColumn { Header = Lang.txtAgentName, DisplayMemberBinding = new Binding("wCName") };
                GridViewColumn _Col_wAccountType = new GridViewColumn { Header = Lang.global_txtAgentLevelAndType, DisplayMemberBinding = new Binding("wAccountType") { Converter = new OptionConverter(), ConverterParameter = Share.Global.OptionLst.AgentAccountTypeLst.Options_All } };
                GridViewColumn _Col_wDealCName = new GridViewColumn { Header = Lang.global_txtAgentStaffName, DisplayMemberBinding = new Binding("wDealCName") };
                GridViewColumn _Col_wPlayRatio = new GridViewColumn { Header = Lang.global_txtPercentageSign, DisplayMemberBinding = new Binding("wPlayRatio") { StringFormat = ConstantString.STR_PERCENT_FORMAT_SHORT } };
                GridViewColumn _Col_wCustName = new GridViewColumn { Header = Lang.wCustName, DisplayMemberBinding = new Binding("wCustName") };
                GridViewColumn _Col_wCapitalRemark = new GridViewColumn { Header = Lang.global_txtCapitalRemark, DisplayMemberBinding = new Binding("wCapitalRemark") };
                GridViewColumn _Col_wLeaveRemark = new GridViewColumn { Header = Lang.global_txtLeaveRemark, DisplayMemberBinding = new Binding("wLeaveRemark") };
                GridViewColumn _Col_wCustRemark = new GridViewColumn { Header = Lang.global_txtRemark, DisplayMemberBinding = new Binding("wCustRemark") };
                GridViewColumn _Col_wLikeRemark = new GridViewColumn { Header = Lang.wCustRemark, DisplayMemberBinding = new Binding("wLikeRemark") };
                GridViewColumn _Col_wRealStartTime = new GridViewColumn { Header = Lang.global_txtStartTime, DisplayMemberBinding = new Binding("wRealStartTime") { StringFormat = ConstantString.STR_DATETIME } };
                GridViewColumn _Col_wRealEndTime = new GridViewColumn { Header = Lang.global_txtEndTime, DisplayMemberBinding = new Binding("wRealEndTime") { StringFormat = ConstantString.STR_DATETIME } };
                GridViewColumn _Col_wCurrCode = new GridViewColumn { Header = Lang.txtQueryCurrCode, DisplayMemberBinding = new Binding("wCurrCode") };
                GridViewColumn _Col_wWinLossAmt = new GridViewColumn { Header = Lang.global_txtWinLoss10k, DisplayMemberBinding = new Binding("wWinLossAmt") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
                GridViewColumn _Col_wRollingAmt = new GridViewColumn { Header = Lang.wRolling_10K, DisplayMemberBinding = new Binding("wRollingAmt") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
                GridViewColumn _Col_wPlayType = new GridViewColumn { Header = Lang.global_txtBettingMethod, DisplayMemberBinding = new Binding("wPlayType") { Converter = new OptionConverter(), ConverterParameter = Share.Global.OptionLst.WinLossPlayTypeList.Options } };
                GridViewColumn _Col_wRefNoBPlay = new GridViewColumn { Header = Lang.global_txtBPlayRefNo2, DisplayMemberBinding = new Binding("wRefNoBPlay") };
                GridViewColumn _Col_wTopAmt = new GridViewColumn { Header = Lang.global_txtCapLimitAmt, DisplayMemberBinding = new Binding("wTopAmt") };
                GridViewColumn _Col_wUpdByCName = new GridViewColumn { Header = Lang.global_txtUpdBy, DisplayMemberBinding = new Binding("wUpdByCName") };
                GridViewColumn _Col_wUpdDt = new GridViewColumn { Header = Lang.wModifiedDate, DisplayMemberBinding = new Binding("wUpdDt") { StringFormat = ConstantString.STR_DATETIME } };

                _GridView.Columns.Add(_Col_AgentCode_Display);
                _GridView.Columns.Add(_Col_wCName);
                _GridView.Columns.Add(_Col_wAccountType);
                _GridView.Columns.Add(_Col_wDealCName);
                _GridView.Columns.Add(_Col_wPlayRatio);
                _GridView.Columns.Add(_Col_wCustName);
                _GridView.Columns.Add(_Col_wCapitalRemark);
                _GridView.Columns.Add(_Col_wLeaveRemark);
                _GridView.Columns.Add(_Col_wCustRemark);
                _GridView.Columns.Add(_Col_wLikeRemark);
                _GridView.Columns.Add(_Col_wRealStartTime);
                _GridView.Columns.Add(_Col_wRealEndTime);
                _GridView.Columns.Add(_Col_wCurrCode);
                _GridView.Columns.Add(_Col_wWinLossAmt);
                _GridView.Columns.Add(_Col_wRollingAmt);
                _GridView.Columns.Add(_Col_wPlayType);
                _GridView.Columns.Add(_Col_wRefNoBPlay);
                _GridView.Columns.Add(_Col_wTopAmt);
                _GridView.Columns.Add(_Col_wUpdByCName);
                _GridView.Columns.Add(_Col_wUpdDt);

                CreatePopup_List(new PopupListModel() {
                    pView = _GridView,
                    pDataSet = new List<object>(GetCustWinLossTranLogLst),
                    pTitle = Lang.txtEditLog
                });

            } else {
                ShowMessage(DialogType.Information, Lang.txtNoData);
            }
        }


        private void OnFollowStaffCommand(object pRecord) {
            CreatePopup(typeof(FollowStaffView), "FOLLOWSTAFF", new ModelBase() { bData = pRecord }, true);
        }

        private void OnTodayCommand() {
            if (__ucDateVM.wDate != LoginInfo.wPlaceDate) {
                __ucDateVM.wDate = LoginInfo.wPlaceDate;
                Run_Base_Command(CommandLst.SearchCommand);
            }
        }

        private void OnAddWinLossCommand(object pRecord) {
            ActionType _at = ActionType.INSERT;
            PlaceActionType _pat = PlaceActionType.ENTER;
            Check_ActionCodeProcess(_at.ToString(), new ModelBase() { bData = pRecord, bActionType = _at, bPageActionType = _pat });
        }

        private void OnNewCustWinLossCommand() {
            ActionType _at = ActionType.INSERT;
            PlaceActionType _pat = PlaceActionType.ENTER;
            Check_ActionCodeProcess(_at.ToString(), new ModelBase() { bData = NewCustWinLoss(null), bActionType = _at, bPageActionType = _pat });
        }

        public void OnCheckoutWinLossCommand(object pRecord) {
            ActionType _at = ActionType.EDIT;
            PlaceActionType _pat = PlaceActionType.CHECKOUT;
            Check_ActionCodeProcess(_at.ToString(), new ModelBase() { bData = pRecord, bActionType = _at, bPageActionType = _pat });
        }

        private void OnSMSWinLossCommand(object pRecord) {
            ActionType _at = ActionType.SMS;
            PlaceActionType _pat = PlaceActionType.SMS;
            Check_ActionCodeProcess(_at.ToString(), new ModelBase() { bData = pRecord, bActionType = _at, bPageActionType = _pat });
        }


        private void OnExportCommand() {
            String strExtend = string.Format("pReport={0}&pCompNo={1}&pDate={2}&pLineGrp={3}&pLocation={4}&pLocationName={5}&pCurrCode={6}&pCageCodeIn={7}",
                                             "rPlaceCust", __ucCompanyVM.SelectedCompany == null ? LoginInfo.wCompNo : __ucCompanyVM.SelectedCompany.wCompNo,
                                             Utils.DateTimeToString(UcDateVM.wDate),
                                             LoginInfo.wLineGrp,
                                             LoginInfo.wLocation,
                                             LoginInfo.wCompLocationGrp,
                                             __ucCompanyVM.wCurrCode ?? "",
                                             __ucCompanyVM.SelectedCompany == null ? LoginInfo.wCageCodeIn : __ucCompanyVM.SelectedCompany.wCageCodeIn);

            Call_ExcelExport(strExtend, base.FunctionCd);
        }

        private async void Call_ExcelExport(string pParam, string pFunctionCd = null, int filterRowNumber = 0) {
            IsBusy = true;
            try {
                GenAccessTokenRp _rp = await __repository.GenAccessToken(pParam);
                if (_rp == null) return;
                if (_rp.msg == ConstantString.STR_OK) {
                    GetExcelExportRp _grp = await __repository.GetExcelExport(_rp.bToken);
                    if (_grp.msg == "OK") {
                        if (_grp.pData == null || _grp.pData.Length == 0)
                            throw new CustomException(Lang.global_msgNoRecord);
                        Open_Files(_grp.pData, pFunctionCd, ExportFileType.EXCEL, 0);
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _grp.msg + _grp.msgInfo);
                    }

                } else {
                }
            } catch (CustomException _ce) {
                ShowMessage(_ce.dialogType, _ce.Message);
            } catch (Exception ex) {
                throw ex;
            } finally {
                IsBusy = false;
            }
        }

        private GetCustWinLoss_PLACEResult NewCustWinLoss(GetRollTranInForPlaceByCageResult pRollTran) {
            GetCustWinLoss_PLACEResult _data = null;
            if (pRollTran != null) {
                _data = new GetCustWinLoss_PLACEResult() {
                    wCompNo = LoginInfo.wCompNo,
                    wCageCodeIn = LoginInfo.wCageCodeIn,
                    wAgentCodeIn = pRollTran.wAgentCodeIn,
                    //wCustName = pRollTran.wCName, // OP#20894
                    wCurrCode = pRollTran.wCurrCode,
                    wChipCode = pRollTran.wChipCode,
                    wRollTranNo = pRollTran.wTranNo,
                    wStartTime = pRollTran.wInDateTime,
                    wRealStartTime = pRollTran.wInDateTime,
                    wAgentStaffName = pRollTran.wAgentStaffName,
                    wIsOperateTran = pRollTran.wIsOperateTran,
                    wOpAmount = pRollTran.wOpAmount,
                    wOperateTranDtlRID = pRollTran.wOperateTranDtlRID,
                    wOpRolling = pRollTran.wOpRolling,
                    wOpStatusOperate = pRollTran.wOpStatusOperate,
                    wOpStatusPlace = pRollTran.wOpStatusPlace,
                    wOpWinLoss = pRollTran.wOpWinLoss,
                    wRefNoBPlay = pRollTran.wRefNoBPlay,
                    wWinLoss = 0,
                    wStatus = 'O',
                    wRollTranRollingAmt = pRollTran.wRolling,
                    wShowSMSRemark = 'Y'
                };

                //如果有綁定營運, 設為營運類型
                if (!string.IsNullOrEmpty(pRollTran.wRefNoOperate)) {
                    _data.wOperateType = "OP";
                }
            } else {
                _data = new GetCustWinLoss_PLACEResult() {
                    wRollTranNo = "-1",
                    wCompNo = LoginInfo.wCompNo,
                    wCageCodeIn = LoginInfo.wCageCodeIn,
                    wStartTime = DateTime.UtcNow.AddHours(8),
                    wRealStartTime = DateTime.UtcNow.AddHours(8),
                    wWinLoss = 0,
                    wStatus = 'O',
                    wGameRid = 1,
                    wGameCName = Lang.txtGameType1
                };
            }

            return _data;
        }

        private void OnExportCustWinLossCommand(object pListView) {
            if (pListView is ListView) {
                Share.Helper.Report.ExportToExcel.ExportFromListView<GetCustWinLossTranByCompResult>(pListView as ListView);
            }
        }

        //private void OnExportRollTranCommand(object pListView) {
        //    if (pListView is ListView) {
        //        Share.Helper.Report.ExportToExcel.ExportFromListView<GetRollTranInForPlaceByCageResult>(pListView as ListView);
        //    }
        //}

        private void OnExportRollTranDtlCommand(object pListView) {
            if (pListView is ListView) {
                Share.Helper.Report.ExportToExcel.ExportFromListView<GetRollTranDtlByTranResult>(pListView as ListView);
            }
        }

        private async void OnRollingTranSelectionChangedCommand(object pRecord) {
            if (pRecord is GetRollTranInForPlaceByCageResult) {
                GetRollTranInForPlaceByCageResult _data = pRecord as GetRollTranInForPlaceByCageResult;
                GetRollTranDtlByTranRp _rtn = await __repository.GetRollTranDtlByTran(_data.wTranNo, 1, 99999);
                if (_rtn.wRecordCount > 0) {
                    RollTranDtlByTran = new ObservableCollection<GetRollTranDtlByTranResult>(_rtn.wLst);
                } else {
                    if (RollTranDtlByTran != null)
                        RollTranDtlByTran.Clear();
                }

                CustWinLossTranByCompDataListSelected = new GetCustWinLossTranByCompResult();
                CustWinLossTranByCompDataListSelected = CustWinLossTranByCompDataList.Where(w => w.wRollTranNo == _data.wTranNo).FirstOrDefault();
                RaisePropertyChanged("CustWinLossTranByCompDataListSelected");
            }
        }

        private void RefreshTotalValue() {
            if (CustWinLossTranByCompDataList == null) {
                TotalWinLossValStr = "0";
                TotalWinValStr = "0";
                TotalLossValStr = "0";

                TotalWinLossVal = 0;
                TotalWinVal = 0;
                TotalLossVal = 0;
                return;
            }
            TotalWinLossValStr = "";
            TotalWinValStr = "";
            TotalLossValStr = "";
            List<CustWinLossSummaryModel> _dataLstGrpSum = new List<CustWinLossSummaryModel>();
            List<CustWinLossSummaryModel> _dataLstGrpWinSum = new List<CustWinLossSummaryModel>();
            List<CustWinLossSummaryModel> _dataLstGrpLossSum = new List<CustWinLossSummaryModel>();
            // Total
            _dataLstGrpSum = CustWinLossTranByCompDataList.Where(q => UcCompanyVM.wCurrCode == "" || q.wCurrCode == UcCompanyVM.wCurrCode)
                                                .GroupBy(x => new { wCurrCode = x.wCurrCode })
                                                .Select(g => new CustWinLossSummaryModel() {
                                                    wCurrCode = g.First().wCurrCode,
                                                    wCustWinLossAmt = g.Sum(a => (a.wWinLoss ?? 0) * -1),
                                                }).ToList();
            if (_dataLstGrpSum.Any()) {
                foreach (var item in _dataLstGrpSum.OrderBy(o => o.wCurrCode)) {
                    TotalWinLossValStr = TotalWinLossValStr + ((TotalWinLossValStr != "") ? Environment.NewLine : "") +
                                        item.wCurrCode + " " + (item.wCustWinLossAmt / 10000).ToString("#,##0.####");
                }
            } else {
                TotalWinLossValStr = "0";
            }

            // Win
            _dataLstGrpWinSum = CustWinLossTranByCompDataList.Where(q => (UcCompanyVM.wCurrCode == "" || q.wCurrCode == UcCompanyVM.wCurrCode) && (q.wWinLoss ?? 0) >= 0)
                                                .GroupBy(x => new { wCurrCode = x.wCurrCode })
                                                .Select(g => new CustWinLossSummaryModel() {
                                                    wCurrCode = g.First().wCurrCode,
                                                    wCustWinLossAmt = g.Sum(a => (a.wWinLoss ?? 0)),
                                                }).ToList();
            if (_dataLstGrpWinSum.Any()) {
                foreach (var item in _dataLstGrpWinSum.OrderBy(o => o.wCurrCode)) {
                    TotalWinValStr = TotalWinValStr + ((TotalWinValStr != "") ? Environment.NewLine : "") +
                                        item.wCurrCode + " " + (item.wCustWinLossAmt / 10000).ToString("#,##0.####");
                }
            } else {
                TotalWinValStr = "0";
            }

            // Loss
            _dataLstGrpLossSum = CustWinLossTranByCompDataList.Where(q => (UcCompanyVM.wCurrCode == "" || q.wCurrCode == UcCompanyVM.wCurrCode) && (q.wWinLoss ?? 0) < 0)
                                                .GroupBy(x => new { wCurrCode = x.wCurrCode })
                                                .Select(g => new CustWinLossSummaryModel() {
                                                    wCurrCode = g.First().wCurrCode,
                                                    wCustWinLossAmt = g.Sum(a => (a.wWinLoss ?? 0)),
                                                }).ToList();
            if (_dataLstGrpLossSum.Any()) {
                foreach (var item in _dataLstGrpLossSum.OrderBy(o => o.wCurrCode)) {
                    TotalLossValStr = TotalLossValStr + ((TotalLossValStr != "") ? Environment.NewLine : "") +
                                        item.wCurrCode + " " + (item.wCustWinLossAmt / 10000).ToString("#,##0.####");
                }
            } else {
                TotalLossValStr = "0";
            }

            //TotalWinLossVal = -1 * (CustWinLossTranByCompDataList.Where(q => UcCompanyVM.wCurrCode == "*" || q.wCurrCode == UcCompanyVM.wCurrCode).Sum(q => q.wWinLoss) ?? 0);
            //         TotalWinVal = CustWinLossTranByCompDataList.Where(q => UcCompanyVM.wCurrCode == "*" || q.wCurrCode == UcCompanyVM.wCurrCode).Where(q => (q.wWinLoss ?? 0) >= 0).Sum(q => (q.wWinLoss ?? 0));
            //         TotalLossVal = CustWinLossTranByCompDataList.Where(q => UcCompanyVM.wCurrCode == "*" || q.wCurrCode == UcCompanyVM.wCurrCode).Where(q => (q.wWinLoss ?? 0) < 0).Sum(q => (q.wWinLoss ?? 0));
        }

        private void RefreshColor() {
            if (RollTranInForPlaceByCageDataList == null || RollTranInForPlaceByCageDataList.Count() <= 0)
                return;

            if (CustWinLossTranByCompDataList == null || CustWinLossTranByCompDataList.Count() <= 0)
                return;

            foreach (GetRollTranInForPlaceByCageResult _rec in RollTranInForPlaceByCageDataList) {
                _rec.wIsCustomerExist = CustWinLossTranByCompDataList.Where(w => w.wRollTranNo == _rec.wTranNo).Any();
            }

            RollTranInForPlaceByCageDataList = new ObservableCollection<GetRollTranInForPlaceByCageResult>(RollTranInForPlaceByCageDataList.OrderBy(ob => ob.wIsCustomerExist ? 1 : 0));
        }

        private void __ucCompanyVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "SelectedCompany") {
                //ShowCompany = __ucCompanyVM.SelectedCompany.wCompNo == 0 ? "Y" : "N";

                //改公司一定會改currcode, 就算係一樣, 所以用下面果個LoadData();
                //LoadData();
            } else if (e.PropertyName == "wCurrCode") {
                //Run_Base_Command(CommandLst.SearchCommand);
            } else if (e.PropertyName == "VisCurrCode") {
                if (__ucCompanyVM.SelectedCompany.wCompNo == 0 && __ucCompanyVM.VisCurrCode != System.Windows.Visibility.Visible)
                    __ucCompanyVM.VisCurrCode = System.Windows.Visibility.Visible;
            }
        }

        private void OnPlaceShiftCutCommand() {
            try {
                int switchShiftCount = 0;
                if (CustWinLossTranByCompDataList != null) {
                    switchShiftCount = CustWinLossTranByCompDataList.Where(s => s.wFollowStatus == 'O').Count();
                }
                //string isCheckFollower = SysInfo.GetLoginInfoSysParam("IS_CHECK_PLACE_FOLLOWER", "");
                //if (switchShiftCount > 0 && isCheckFollower == "Y") {
                //    ShowMessage(DialogType.Error, Lang.global_txtNoFollowStaff_SwitchShift);
                //    return;
                //} else
                IsShiftCutOff = true;
                CreatePopup(typeof(Place.View.PlaceShiftCutView), "", new ModelBase() { }, true);
            } catch (Exception) {
            }
        }

        private async void GetSwitchPlaceShift() {
            GetLastPlaceShiftRp _rtnRp = await __repository.GetLastPlaceShiftAsync(new GetLastPlaceShiftRt() { pCompNo = LoginInfo.wCompNo, pCageCodeIn = LoginInfo.wCageCodeIn });
            if (_rtnRp.wLst != null) {
                if (__ucDateVM.wDate != _rtnRp.wLst.FirstOrDefault().wDate) {
                    __ucDateVM.wDate = _rtnRp.wLst.FirstOrDefault().wDate;
                    Run_Base_Command(CommandLst.SearchCommand);
                }
            }
        }

        private void OnTelebetDetailPlaceCommand() {
            try {
                CreatePage("RollsMary.TeleBet.dll", "RollsMary.TeleBet.View.TelbApprovalDtlView", ViewModelCode.TELBAPPROVALDTL, new ModelBase() { bRefNo = "PLACE" });//這裡的bRefNo當pOperateType用
            } catch (Exception) {
            }
        }

        private void OnOperateCommand() {
            try {
                if (LoginInfo.wIsOperateNewDbFlow) {
                    CreatePopup("RollsMary.Operate.dll", "RollsMary.Operate.View.OperatingPlaceApprovalView", "",
                         new ModelBase() { bData = LoginInfo.wCompNo }, true, ActionType.NONE, false);

                } else {
                    CreatePopup(typeof(OperatingApprovalView), "", new ModelBase() { bData = LoginInfo.wCompNo }, true);
                }

            } catch (Exception) {
            }
        }

        private void OnNotifyCommand() {
            try {
                if (LoginInfo.wIsPlaceNotifyTranMD) {
                    // CreatePopup(typeof(PopUpCustomerTravelMeetUpView), "", new ModelBase() { bData = __ucCompanyVM.SelectedCompany == null ? LoginInfo.wCompNo : __ucCompanyVM.SelectedCompany.wCompNo }, true);
                    ////



                    //CreatePopupCustom(typeof(PopUpCustomerTravelMeetUpView), this.FunctionCd, new ModelBase() { bData = __ucCompanyVM.SelectedCompany == null ? LoginInfo.wCompNo : __ucCompanyVM.SelectedCompany.wCompNo },
                    //    false, ActionType.NONE, true, true, false, ScrollBarVisibility.Auto, Lang.txtCustomerTravelMeetUp);

                    //CreatePopupCustom(typeof(PopUpCustomeInfoView), this.FunctionCd, new ModelBase() { bData = __ucCompanyVM.SelectedCompany == null ? LoginInfo.wCompNo : __ucCompanyVM.SelectedCompany.wCompNo },
                    //    false, ActionType.NONE, true, true, true, ScrollBarVisibility.Auto, Lang.txtCustomerTravelMeetUp);

                    //CreatePopupCustom(typeof(PopUpCustomerAddTravelView), this.FunctionCd, new ModelBase() { bData = __ucCompanyVM.SelectedCompany == null ? LoginInfo.wCompNo : __ucCompanyVM.SelectedCompany.wCompNo },
                    //   false, ActionType.NONE, true, true, false, ScrollBarVisibility.Auto, Lang.txtAddNewCustomerTravel);

                    CreatePopupCustom(typeof(PlaceManagementView), this.FunctionCd, new ModelBase() { bData = __ucCompanyVM.SelectedCompany == null ? LoginInfo.wCompNo : __ucCompanyVM.SelectedCompany.wCompNo },
                       false, ActionType.NONE, true, true, false, ScrollBarVisibility.Auto, Lang.txtAddNewCustomerTravel);

                } else {

                    CreatePopup(typeof(PlaceNotifyApprovalView), "", new ModelBase() { bData = __ucCompanyVM.SelectedCompany == null ? LoginInfo.wCompNo : __ucCompanyVM.SelectedCompany.wCompNo }, true);
                }


            } catch (Exception) {
            }
        }

        private async void OnShowMDBossCommand(object pData) {

            var defaultImage = new Image {
                Source = new BitmapImage(
                   new Uri(
                       "pack://application:,,,/RollsMary.Share;Component/Resources/Images/DefaultPhoto.png"))
            };

            if (((GetCustWinLossTranByCompResult)pData).wMDBossPhotoImage == null) {

                GetMDBossPhoto_ByAgentCodeInRp _u = await __repository.GetMDBossPhoto_ByAgentCodeIn(new GetMDBossPhoto_ByAgentCodeInRt { pAgentCodeIn = ((GetCustWinLossTranByCompResult)pData).wAgentCodeIn, pSizeType = 'M' });
                if (_u.wRecordCount > 0) {
                    ((GetCustWinLossTranByCompResult)pData).wMDBossPhotoImage = LoadImage(_u.wLst.FirstOrDefault().wFileData);
                } else {

                    ((GetCustWinLossTranByCompResult)pData).wMDBossPhotoImage = defaultImage.Source as BitmapImage;
                }
            }
        }

        private BitmapImage LoadImage(Binary imageBin) {
            BitmapImage wPhoto;

            var defaultImage = new Image {
                Source = new BitmapImage(
                    new Uri(
                        "pack://application:,,,/RollsMary.Share;Component/Resources/Images/DefaultPhoto.png"))
            };
            wPhoto = defaultImage.Source as BitmapImage;

            if (imageBin != null) {
                byte[] imageData = imageBin.Bytes;
                if (imageData == null || imageData.Length == 0) return null;
                var image = new BitmapImage();
                using (var mem = new MemoryStream(imageData)) {
                    mem.Position = 0;
                    image.BeginInit();
                    image.CreateOptions = BitmapCreateOptions.PreservePixelFormat;
                    image.CacheOption = BitmapCacheOption.OnLoad;
                    image.UriSource = null;
                    image.StreamSource = mem;
                    image.EndInit();
                }
                wPhoto = image;
            }

            return wPhoto;
        }

        private void OnShowNameColumnCommand() {

            if (!VisNameColumn) {

                SearchStr = "場面 - 場面管理 - 中文姓名";
                Check_ActionCodeProcess("SEARCH_SECRET", new ModelBase { bFunctionCd = ViewModelCode.PLACE, bType = "ShowNameColumn" }, ViewModelCode.PLACE);

                SearchStr = "";

            }
        }

        private void OnShoweRollNameColumnCommand() {

            if (!ViseRollNameColumn) {

                SearchStr = "場面 - 場面管理 - 轉碼卡中文姓名";
                Check_ActionCodeProcess("SEARCH_SECRET", new ModelBase { bFunctionCd = ViewModelCode.PLACE, bType = "ShoweRollNameColumn" }, ViewModelCode.PLACE);

                SearchStr = "";

            }
        }









        #endregion private functions
    }
}