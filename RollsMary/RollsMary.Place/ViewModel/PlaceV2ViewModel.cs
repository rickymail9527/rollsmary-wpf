using GalaSoft.MvvmLight.Command;
using GalaSoft.MvvmLight.Messaging;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Base.ViewModel.UserControls.CRMBar;
using RollsMary.Place.Model;
using RollsMary.Place.PlaceService;
using RollsMary.Place.Service;
using RollsMary.Place.View;
using RollsMary.Place.View.PopUp;
using RollsMary.Place.View.UserControls;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.ComponentModel;
using System.IO;
using System.Linq;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;
using System.Windows.Media;
using System.Windows.Media.Imaging;
using System.Windows.Threading;

namespace RollsMary.Place.ViewModel {
    public class PlaceV2ViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {

            base.Cleanup();

            _UcCompanyVM.Cleanup();
            _UcCurrCodeVM.Cleanup();
            _UcDateVM.Cleanup();
            _UcStatusVM.Cleanup();



            Messenger.Default.Unregister<UpdateCountMessage>(this, OnUpdateCountMessage);
            Messenger.Default.Unregister<PlaceShiftCutMessage>(this, OnPlaceShiftCutMessage);
            Messenger.Default.Unregister<UpdateRowIDMessage>(this, OnUpdateRowIDMessage);

            /*****一定要加***********************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PlaceV2ViewModel>(TypeKey);
            /************************************************/
        }



        #region private properties
        private Service.IPlaceRepository __repository;
        private DispatcherTimer __notifyTimer;
        private string __selectedAgentCodeIn = "";
        public RelayCommand ShowFilterCommand { get; private set; }
        public RelayCommand SearchCommand { get; private set; }
        public RelayCommand PlaceTypeSelectedChangedCommand { get; private set; }
        public RelayCommand RightBarClickCommand { get; private set; }

        private bool __crmBarV2_OnOff = true;



        #endregion

        public PlaceV2ViewModel(IPlaceRepository pRepository) {
            __repository = pRepository;
            __crmBarV2_OnOff = (SysInfo.mSysTable.Where(x => x.wItemCode == "IS_CRM_BAR_V2" && x.wType == "SYS").Select(s => s.wValue).FirstOrDefault() ?? "") == "Y";

            ShowFilterCommand = new RelayCommand(ShowFilter);
            SearchCommand = new RelayCommand(OnSearch);
            PlaceTypeSelectedChangedCommand = new RelayCommand(OnSearch);

            RightBarClickCommand = new RelayCommand(OnRightBarClickCommand);



            //ShowSubCustomer_Command = new RelayCommand<object>((param) => ShowSubCustomer(param));

        }

        #region getters and setters

        private bool __IsShowFilter = true;
        public bool IsShowFilter {
            get { return __IsShowFilter; }
            set {
                Set(() => IsShowFilter, ref __IsShowFilter, value);
            }
        }


        private DateTime? _FilterDateTime;
        public DateTime? FilterDateTime {
            get { return _FilterDateTime; }
            set {
                Set(() => FilterDateTime, ref _FilterDateTime, value);
            }
        }

        private int __MeetPlayerInt = 0;
        public int MeetPlayerInt {
            get { return __MeetPlayerInt; }
            set {
                Set(() => MeetPlayerInt, ref __MeetPlayerInt, value);
            }
        }


        private int __OPCount = 0;
        public int OPCount {
            get { return __OPCount; }
            set {
                Set(() => OPCount, ref __OPCount, value);
            }
        }

        private int __TelBCount = 0;
        public int TelBCount {
            get { return __TelBCount; }
            set {
                Set(() => TelBCount, ref __TelBCount, value);
            }
        }

        private List<PlaceCustomerWinLossItem> __CustomerWinLossLst;
        public List<PlaceCustomerWinLossItem> CustomerWinLossLst {
            get { return __CustomerWinLossLst; }
            set {
                Set(() => CustomerWinLossLst, ref __CustomerWinLossLst, value);
            }
        }

        private List<PlaceV2CustomerListItem> __CustomerLst;
        public List<PlaceV2CustomerListItem> CustomerLst {
            get { return __CustomerLst; }
            set {
                Set(() => CustomerLst, ref __CustomerLst, value);
            }
        }

        private List<GetRollTranPlaceAgentPhotoResult> __GetRollTranPlaceAgentPhotoLst;
        public List<GetRollTranPlaceAgentPhotoResult> GetRollTranPlaceAgentPhotoLst {
            get { return __GetRollTranPlaceAgentPhotoLst; }
            set {
                Set(() => GetRollTranPlaceAgentPhotoLst, ref __GetRollTranPlaceAgentPhotoLst, value);
            }
        }

        private List<GetCustWinLossTranByCompV2Result> _GetCustWinLossTranByCompV2Lst;

        public List<GetCustWinLossTranByCompV2Result> GetCustWinLossTranByCompV2Lst {
            get { return _GetCustWinLossTranByCompV2Lst; }
            set {
                Set(() => GetCustWinLossTranByCompV2Lst, ref _GetCustWinLossTranByCompV2Lst, value);
            }
        }

        private List<GetRollTranInForPlaceByCageV2Result> _GetRollTranInForPlaceByCageV2List;

        public List<GetRollTranInForPlaceByCageV2Result> GetRollTranInForPlaceByCageV2List {
            get { return _GetRollTranInForPlaceByCageV2List; }
            set {
                Set(() => GetRollTranInForPlaceByCageV2List, ref _GetRollTranInForPlaceByCageV2List, value);
            }
        }

        private List<LoadedSizeMImage> _LoadedSizeMImageLst;

        public List<LoadedSizeMImage> LoadedSizeMImageLst {
            get {
                if (_LoadedSizeMImageLst == null) {
                    _LoadedSizeMImageLst = new List<LoadedSizeMImage>();
                }
                return _LoadedSizeMImageLst;
            }
            set {
                Set(() => LoadedSizeMImageLst, ref _LoadedSizeMImageLst, value);
            }
        }


        private UcCRMRightBarViewModel _UcCRMRightBarVM;

        public UcCRMRightBarViewModel UcCRMRightBarVM {
            get {
                if (_UcCRMRightBarVM == null && __crmBarV2_OnOff) {
                    _UcCRMRightBarVM = new UcCRMRightBarViewModel();
                }
                return _UcCRMRightBarVM;
            }
        }

        private bool __showCRMBar = (LoginInfo.wLineGrp == "" ? true : false);
        public bool ShowCRMBar { get { return !string.IsNullOrEmpty(SysInfo.mSysTable.Where(x => x.wItemCode == "IS_CRM_BAR_V2" && x.wType == "SYS" && x.wValue == "Y").Select(s => s.wValue).FirstOrDefault() ?? "") && __showCRMBar == true; } }

        private bool __showCRMRightBar = (LoginInfo.wLineGrp == "" ? true : false);
        public bool ShowCRMRightBar { get { return ShowCRMBar && __showCRMRightBar; } set { Set(() => ShowCRMRightBar, ref __showCRMRightBar, value); wMaxWidth = ShowCRMRightBar ? 1550 : 2500; } }

        private ObservableCollection<Option> _PlaceManagementTypeLst;

        public ObservableCollection<Option> PlaceManagementTypeLst {
            get {
                if (_PlaceManagementTypeLst == null) {
                    _PlaceManagementTypeLst = new ObservableCollection<Option>(Share.Global.OptionLst.PlaceManagementTypeLst.OptionsAll);

                }
                return _PlaceManagementTypeLst;
            }
        }

        private ObservableCollection<GetCustWinLossTranByCompResult> __custWinLossTranByCompDataList;

        public ObservableCollection<GetCustWinLossTranByCompResult> CustWinLossTranByCompDataList {
            get {
                return __custWinLossTranByCompDataList;
            }
            set {
                Set(() => CustWinLossTranByCompDataList, ref __custWinLossTranByCompDataList, value);
                LoadWinLossTopBar();
            }
        }

        private string _SelectedPlayType = "";

        public string SelectedPlayType {
            get {
                return _SelectedPlayType;
            }
            set {
                Set(() => SelectedPlayType, ref _SelectedPlayType, value);

                //OnSearch();
            }
        }

        private string _ScrollVecEnable = "Disabled";

        public string ScrollVecEnable {
            get {
                return _ScrollVecEnable;
            }
            set {
                Set(() => ScrollVecEnable, ref _ScrollVecEnable, value);


            }
        }

        private bool _wEnableEdit = false;
        public bool wEnableEdit {
            get {
                return _wEnableEdit;
            }
            set {
                Set(() => wEnableEdit, ref _wEnableEdit, value);


            }
        }

        private decimal _wMaxWidth = 2500;
        public decimal wMaxWidth {
            get {
                return _wMaxWidth;
            }
            set {
                Set(() => wMaxWidth, ref _wMaxWidth, value);


            }
        }

        private GetRollTranInForPlaceByCageV2Result _SelectedRollTranInForPlaceByCageV2;

        public GetRollTranInForPlaceByCageV2Result SelectedRollTranInForPlaceByCageV2 {
            get {
                return _SelectedRollTranInForPlaceByCageV2;
            }
            set {
                Set(() => SelectedRollTranInForPlaceByCageV2, ref _SelectedRollTranInForPlaceByCageV2, value);


            }
        }

        private UcListViewModel _UcSMSStatusVM;

        public UcListViewModel UcSMSStatusVM {
            get {
                if (_UcSMSStatusVM == null) {


                    _UcSMSStatusVM = new UcListViewModel() {
                        ItemList = Share.Global.OptionLst.PlaceSMSStatusOpt.Options,
                        ShowType = UcListShowType.ComboBox,
                        ItemListName = Lang.txtPlaceSMSStatus,
                        IsShowText = true,
                        SelectedValue = Share.Global.OptionLst.PlaceSMSStatusOpt.Options.FirstOrDefault().Key

                    };

                }

                return _UcSMSStatusVM;

            }

        }

        private UcCompanyViewModel _UcCompanyVM;
        public UcCompanyViewModel UcCompanyVM {
            get {
                //Load when using control
                if (_UcCompanyVM == null) {
                    _UcCompanyVM = new UcCompanyViewModel();
                    UcCompanyVM.IsShowAllLocation = UcCompanyVM.IsShowComp = UcCompanyVM.IsShowCurrCode = UcCompanyVM.IsShowLocation = false;
                    UcCompanyVM.IsShowDropDownComp = true;
                    UcCompanyVM.wCompNo = LoginInfo.wCompNo;
                    _UcCompanyVM.wCurrCode = LoginInfo.wCurrCode;
                }
                return _UcCompanyVM;
            }
        }

        private UcCompanyViewModel _UcCurrCodeVM;

        public UcCompanyViewModel UcCurrCodeVM {
            get {
                if (_UcCurrCodeVM == null) {
                    _UcCurrCodeVM = new UcCompanyViewModel();

                    _UcCurrCodeVM.IsShowLocation = false;
                    _UcCurrCodeVM.IsShowComp = false;
                    _UcCurrCodeVM.IsShowCage = false;
                    _UcCurrCodeVM.IsShowDropDownComp = true;
                    _UcCurrCodeVM.IsShowAllCurrency = true;
                    _UcCurrCodeVM.IsShowCurrCode = true;
                    _UcCurrCodeVM.wCompNo = LoginInfo.wCompNo;
                    _UcCurrCodeVM.wCurrCode = "";
                }
                return _UcCurrCodeVM;
            }
        }


        private UcDateViewModel _UcDateVM;

        public UcDateViewModel UcDateVM {
            get {
                if (_UcDateVM == null) {
                    _UcDateVM = new UcDateViewModel();
                    _UcDateVM.IsShowDate = true;
                    _UcDateVM.wDate = LoginInfo.wPlaceDate;
                }
                return _UcDateVM;
            }
        }

        private UcListViewModel _UcStatusVM;

        public UcListViewModel UcStatusVM {
            get {
                if (_UcStatusVM == null) {


                    _UcStatusVM = new UcListViewModel() {
                        ItemList = Share.Global.OptionLst.RollStatusOptLst.OptionsAll,
                        ShowType = UcListShowType.ComboBox,
                        ItemListName = Lang.txtStatus,
                        IsShowText = true
                    };

                }

                return _UcStatusVM;

            }

        }

        private RelayCommand<string> __Base_PopPageCommand;
        public RelayCommand<string> Base_PopPageCommand {
            get {
                if (__Base_PopPageCommand == null) {
                    __Base_PopPageCommand = new RelayCommand<string>((param) => CreatePopup_AgentSummary(param));
                }
                return __Base_PopPageCommand;
            }
        }


        private RelayCommand<object> __ShowSubCustomerCommand;
        public RelayCommand<object> ShowSubCustomerCommand {
            get {
                if (__ShowSubCustomerCommand == null) {
                    __ShowSubCustomerCommand = new RelayCommand<object>((param) => OnShowSubCustomer(param));
                }
                return __ShowSubCustomerCommand;
            }
        }

        private RelayCommand<object> __ShowTabCustomerCommand;
        public RelayCommand<object> ShowTabCustomerCommand {
            get {
                if (__ShowTabCustomerCommand == null) {
                    __ShowTabCustomerCommand = new RelayCommand<object>((param) => OnShowTabCustomer(param));
                }
                return __ShowTabCustomerCommand;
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

        private RelayCommand<object> __PopCustomerTravelViewCommand;
        public RelayCommand<object> PopCustomerTravelViewCommand {
            get {
                if (__PopCustomerTravelViewCommand == null) {
                    __PopCustomerTravelViewCommand = new RelayCommand<object>((param) => OnPopCustomerTravel(param));
                }
                return __PopCustomerTravelViewCommand;
            }
        }

        private RelayCommand<object> __PopCustomerMeetUpViewCommand;
        public RelayCommand<object> PopCustomerMeetUpViewCommand {
            get {
                if (__PopCustomerMeetUpViewCommand == null) {
                    __PopCustomerMeetUpViewCommand = new RelayCommand<object>((param) => OnPopCustomerMeetUp(param));
                }
                return __PopCustomerMeetUpViewCommand;
            }
        }

        private RelayCommand<object> __PopGroupContactViewCommand;
        public RelayCommand<object> PopGroupContactViewCommand {
            get {
                if (__PopGroupContactViewCommand == null) {
                    __PopGroupContactViewCommand = new RelayCommand<object>((param) => OnPopGroupContact(param));
                }
                return __PopGroupContactViewCommand;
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

        private RelayCommand<object> __PopCaptialRollDtlCommand;

        public RelayCommand<object> PopCaptialRollDtlCommand {
            get {
                if (__PopCaptialRollDtlCommand == null) {
                    __PopCaptialRollDtlCommand = new RelayCommand<object>((pRecord) => OnPopCaptialRollDtl(pRecord));
                }
                return __PopCaptialRollDtlCommand;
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

        private RelayCommand __exportCommand;
        public RelayCommand ExportCommand {
            get {
                if (__exportCommand == null)
                    __exportCommand = new RelayCommand(OnExportCommand);
                return __exportCommand;
            }
        }


        private RelayCommand<object> __SortingCommand;

        public RelayCommand<object> SortingCommand {
            get {
                if (__SortingCommand == null) {
                    __SortingCommand = new RelayCommand<object>((param) => OnSortingCommand(param));
                }
                return __SortingCommand;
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
        private RelayCommand<object> __ShowAgentPhotoCommand;

        public RelayCommand<object> ShowAgentPhotoCommand {
            get {
                if (__ShowAgentPhotoCommand == null) {
                    __ShowAgentPhotoCommand = new RelayCommand<object>((param) => OnShowAgentPhotoCommand(param));
                }
                return __ShowAgentPhotoCommand;
            }
        }

        private RelayCommand<object> __ShowAmtCommand;

        public RelayCommand<object> ShowAmtCommand {
            get {
                if (__ShowAmtCommand == null) {
                    __ShowAmtCommand = new RelayCommand<object>((param) => ShowAmt(param));
                }
                return __ShowAmtCommand;
            }
        }


        public override void Run_ExportCommand() {
            OnExportCommand();
            base.Run_ExportCommand();
        }


        private ICommand _editPreference;

        public ICommand editPreference {
            get {
                if (_editPreference == null) {
                    _editPreference = new RelayCommand<object>((param) => EditPrefrenceData(param));
                }
                return _editPreference;
            }
        }

        private ICommand _EditWinLossCommand;

        public ICommand EditWinLossCommand {
            get {
                if (_EditWinLossCommand == null) {
                    _EditWinLossCommand = new RelayCommand<object>((param) => OnEditWinLossCommand(param));
                }
                return _EditWinLossCommand;
            }
        }

        private ICommand _LoadCRMBarCommand;

        public ICommand LoadCRMBarCommand {
            get {
                if (_LoadCRMBarCommand == null) {
                    //_LoadCRMBarCommand = new RelayCommand<object>((param) => OnLoadCRMBar(param));
                    _LoadCRMBarCommand = new RelayCommand(OnLoadCRMBar);
                }
                return _LoadCRMBarCommand;
            }
        }


        private bool __isShiftCutOff = false;

        public bool IsShiftCutOff {
            get { return __isShiftCutOff; }
            set {
                Set(() => IsShiftCutOff, ref __isShiftCutOff, value);
            }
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

        private int __potentialAgentCount = 0;

        public int PotentialAgentCount {
            get { return __potentialAgentCount; }
            set { Set(() => PotentialAgentCount, ref __potentialAgentCount, value); }
        }


        private int __operateCount = 0;

        public int OperateCount {
            get { return __operateCount; }
            set { Set(() => OperateCount, ref __operateCount, value); }
        }

        private bool __showTelbDet;
        public bool ShowTelbDet {
            get {
                return __showTelbDet && LoginInfo.RoleFunctionList.Where(q => q.wFunctionCd == "CUSTOMERTELBLST" && q.wActionType != "MENU").Any();
            }
            set { Set(() => ShowTelbDet, ref __showTelbDet, value); }
        }

        private string __FilterCustomerName;
        public string FilterCustomerName {
            get {
                return __FilterCustomerName;
            }
            set { Set(() => FilterCustomerName, ref __FilterCustomerName, value); }
        }




        private BitmapImage _wDefaultPhoto;
        public BitmapImage wDefaultPhoto {
            get { return _wDefaultPhoto; }
            set { Set(() => wDefaultPhoto, ref _wDefaultPhoto, value); }
        }

        //private PlaceCustomerWinLossItem _PlaceCustomerWinLossItem;

        //public PlaceCustomerWinLossItem PlaceCustomerWinLossItem {
        //    get { return _PlaceCustomerWinLossItem; }
        //    set { Set(() => PlaceCustomerWinLossItem, ref _PlaceCustomerWinLossItem, value); }
        //}


        //private PlaceCustomerWinLossDataItem _PlaceCustomerWinLossDataItem;
        //public PlaceCustomerWinLossDataItem PlaceCustomerWinLossDataItem {
        //    get { return _PlaceCustomerWinLossDataItem; }
        //    set { Set(() => PlaceCustomerWinLossDataItem, ref _PlaceCustomerWinLossDataItem, value); }
        //}



        #endregion
        public override void Set_ViewModel() {
            FunctionCd = Share.Global.Constants.ViewModelCode.PLACEV2;
            ModuleTitle = Lang.typePLACEV2_Core;
            TitleName = Lang.typePLACEV2_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {
            ShowCRMRightBar = false;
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

            Set_CommandEnable(CommandLst.SMSCommand, false);
            Run_Base_Command(CommandLst.SearchCommand);
            RegisterMessage();
            base.Preload();
        }


        public void LoadData() {


            FilterDateTime = UcDateVM.wDate;
            //LoadCustWinLoss();
            GetDefaultPhoto();
            LoadCustomer();
            GetCustomerCountTelebetTran();
            LoadOperateNotifyCount();
            LoadPlaceNotifyCount();
            //LoadCustomerPhoto();

        }




        public override void Run_SearchCommand() {
            LoadData();

            base.Run_SearchCommand();
        }


        public override void Run_AddCommand() {
            Messenger.Default.Register<PopupReturnMessage>(this, TypeKey + "_INSERT", m => {
                Messenger.Default.Unregister<PopupReturnMessage>(this, TypeKey + "_INSERT");
                Run_Base_Command(CommandLst.SearchCommand);
            });
            CreatePopupCustom(typeof(PlaceCustDtlViewV2), TypeKey + "_INSERT", new ModelBase() { bData = NewCustWinLoss(null) }, true, ActionType.INSERT, false, false, true, ScrollBarVisibility.Disabled);
            base.Run_AddCommand();
        }


        public override void Run_CloseCommand() {
            base.Run_CloseCommand();
        }

        public void ShowFilter() {

            IsShowFilter = !IsShowFilter;
        }

        private void OnShowTabCustomer(object pData) {

            //IsBusy = true;

            ((PlaceV2CustomerListItem)pData).IsShowTabCustomer = ((PlaceV2CustomerListItem)pData).IsShowTabCustomer != true ? true : false;

            (from p in ((PlaceV2CustomerListItem)pData).GetRollTranInForPlaceByCageV2Lst select p).ToList()
                                                                           .ForEach(
                                                                                     x => {
                                                                                         x.IsShowSubCustomer = ((PlaceV2CustomerListItem)pData).IsShowTabCustomer;
                                                                                     });


            //IsBusy = false;

        }

        private void OnShowSubCustomer(object pData) {



            ((GetRollTranInForPlaceByCageV2Result)pData).IsShowSubCustomer = ((GetRollTranInForPlaceByCageV2Result)pData).IsShowSubCustomer != true ? true : false;

        }




        private async void LoadCustWinLoss() {

            try {

                GetCustWinLossTranByCompRp _wlRp = await __repository.GetCustWinLossTranByComp(
                           "",
                           "",
                           UcCompanyVM.wCompNo,
                           UcCompanyVM.wCageCodeIn,
                           LoginInfo.wLineGrp,
                           UcDateVM.wDate ?? System.DateTime.Now,
                           UcCurrCodeVM.wCurrCode ?? "",
                           99999,
                           1);

                if (_wlRp.wRecordCount > 0) {
                    CustWinLossTranByCompDataList = new ObservableCollection<GetCustWinLossTranByCompResult>(_wlRp.wLst);


                } else {
                    CustWinLossTranByCompDataList = new ObservableCollection<GetCustWinLossTranByCompResult>();

                }

            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, _ex.Message);
            }

        }




        private void LoadWinLossTopBar() {



            List<PlaceCustomerWinLossItem> _lst = new List<PlaceCustomerWinLossItem>();


            List<PlaceCustomerWinLossDataItem> _DaylstItem = new List<PlaceCustomerWinLossDataItem>();
            _DaylstItem.Add(new PlaceCustomerWinLossDataItem {
                wTitle = Lang.wFullDay,
                wValue = CustWinLossTranByCompDataList.Count.ToString()

            });
            _DaylstItem.Add(new PlaceCustomerWinLossDataItem {
                wTitle = Lang.global_btnStatusAOnly,
                wValue = CustWinLossTranByCompDataList.Where(q => q.wStatus == 'O').Count().ToString()

            });
            _DaylstItem.Add(new PlaceCustomerWinLossDataItem {
                wTitle = Lang.RollStatusOptC,
                wValue = CustWinLossTranByCompDataList.Where(q => q.wStatus == 'C').Count().ToString()

            });


            _lst.Add(new PlaceCustomerWinLossItem {
                wTitle = Lang.txtAllDayCustomer,
                wBackColor = "#347bcc",
                wWidth = 24,
                CustomerWinLossDataItemList = _DaylstItem

            });

            _lst.Add(new PlaceCustomerWinLossItem {
                wTitle = Lang.txtWinLossTotal,
                wBackColor = "#347bcc",
                wWidth = 36,
                CustomerWinLossDataItemList = GetCustomerWinLossDataLst("TOTAL")

            });

            _lst.Add(new PlaceCustomerWinLossItem {
                wTitle = Lang.txtTotalWin,
                wBackColor = "#b0ca00",
                wWidth = 36,
                CustomerWinLossDataItemList = GetCustomerWinLossDataLst("WIN")

            });

            _lst.Add(new PlaceCustomerWinLossItem {
                wTitle = Lang.txtTotalLoss,
                wBackColor = "#e56464",
                wWidth = 36,
                CustomerWinLossDataItemList = GetCustomerWinLossDataLst("LOSS")

            });



            this.CustomerWinLossLst = _lst;



        }

        private List<PlaceCustomerWinLossDataItem> GetCustomerWinLossDataLst(string pType) {
            List<PlaceCustomerWinLossDataItem> _lstItem = new List<PlaceCustomerWinLossDataItem>();

            switch (pType) {
                case "TOTAL":
                    List<CustWinLossSummaryModel> _dataLstGrpSum = new List<CustWinLossSummaryModel>();
                    _dataLstGrpSum = CustWinLossTranByCompDataList.Where(q => UcCurrCodeVM.wCurrCode == "" || q.wCurrCode == UcCurrCodeVM.wCurrCode)
                                                  .GroupBy(x => new { wCurrCode = x.wCurrCode })
                                                  .Select(g => new CustWinLossSummaryModel() {
                                                      wCurrCode = g.First().wCurrCode,
                                                      wCustWinLossAmt = g.Sum(a => (a.wWinLoss ?? 0) * -1),
                                                  }).ToList();

                    if (_dataLstGrpSum.Any()) {
                        foreach (var item in _dataLstGrpSum.OrderBy(o => o.wCurrCode)) {

                            _lstItem.Add(new PlaceCustomerWinLossDataItem {
                                wTitle = item.wCurrCode,
                                wValue = (item.wCustWinLossAmt / 10000).ToString("#,##0.####")
                            });
                        }
                    }
                    break;
                case "WIN":
                    List<CustWinLossSummaryModel> _dataLstGrpWinSum = new List<CustWinLossSummaryModel>();
                    _dataLstGrpWinSum = CustWinLossTranByCompDataList.Where(q => (UcCurrCodeVM.wCurrCode == "" || q.wCurrCode == UcCurrCodeVM.wCurrCode) && (q.wWinLoss ?? 0) >= 0)
                                                .GroupBy(x => new { wCurrCode = x.wCurrCode })
                                                .Select(g => new CustWinLossSummaryModel() {
                                                    wCurrCode = g.First().wCurrCode,
                                                    wCustWinLossAmt = g.Sum(a => (a.wWinLoss ?? 0)),
                                                }).ToList();
                    if (_dataLstGrpWinSum.Any()) {
                        foreach (var item in _dataLstGrpWinSum.OrderBy(o => o.wCurrCode)) {
                            _lstItem.Add(new PlaceCustomerWinLossDataItem {
                                wTitle = item.wCurrCode,
                                wValue = (item.wCustWinLossAmt / 10000).ToString("#,##0.####")
                            });
                        }
                    }
                    break;
                case "LOSS":
                    List<CustWinLossSummaryModel> _dataLstGrpLossSum = new List<CustWinLossSummaryModel>();
                    _dataLstGrpLossSum = CustWinLossTranByCompDataList.Where(q => (UcCurrCodeVM.wCurrCode == "" || q.wCurrCode == UcCurrCodeVM.wCurrCode) && (q.wWinLoss ?? 0) < 0)
                                                .GroupBy(x => new { wCurrCode = x.wCurrCode })
                                                .Select(g => new CustWinLossSummaryModel() {
                                                    wCurrCode = g.First().wCurrCode,
                                                    wCustWinLossAmt = g.Sum(a => (a.wWinLoss ?? 0)),
                                                }).ToList();
                    if (_dataLstGrpLossSum.Any()) {
                        foreach (var item in _dataLstGrpLossSum.OrderBy(o => o.wCurrCode)) {
                            _lstItem.Add(new PlaceCustomerWinLossDataItem {
                                wTitle = item.wCurrCode,
                                wValue = (item.wCustWinLossAmt / 10000).ToString("#,##0.####")
                            });
                        }
                    }
                    break;


            }


            return _lstItem;
        }



        private async void LoadCustomer() {
            IsBusy = true;
            try {

                GetCustWinLossTranByCompV2Rt _rt = new GetCustWinLossTranByCompV2Rt() {

                    pCompNo = UcCompanyVM.wCompNo,
                    pCageCodeIn = UcCompanyVM.wCageCodeIn,

                    // pDate = Convert.ToDateTime("2014-10-04"),


                    pDate = FilterDateTime ?? DateTime.Now,
                    pLineGrp = LoginInfo.wLineGrp,
                    pCurrCode = UcCurrCodeVM.wCurrCode,
                    pLocation = "",
                    pLocationGrp = "",
                    pStatus = UcStatusVM.SelectedValue,
                    pCustomerName = FilterCustomerName

                };

                GetCustWinLossTranByCompV2Rp _u = await __repository.GetCustWinLossTranByCompV2(_rt);
                if (_u.msg == "OK") {
                    if (_u.wLst == null || _u.wRecordCount == 0) {
                        GetCustWinLossTranByCompV2Lst = new List<GetCustWinLossTranByCompV2Result>();
                        //ShowMessage(DialogType.Information, Lang.txtNoData);
                    } else {

                        //pData.GetCustWinLossTranByCompV2Lst = _u.wLst.ToList();
                        GetCustWinLossTranByCompV2Lst = _u.wLst.ToList();


                    }
                }

                GetRollTranInForPlaceByCageV2Rt _rt_Cage = new GetRollTranInForPlaceByCageV2Rt() {

                    pCompNo = UcCompanyVM.wCompNo,
                    pCageCodeIn = UcCompanyVM.wCageCodeIn,
                    pDate = FilterDateTime ?? DateTime.Now,
                    pLineGrp = LoginInfo.wLineGrp,
                    pShowOffline = UcStatusVM.SelectedValue,
                    pRowID = 0,
                    pCustomerName = this.FilterCustomerName,
                    pStatus = UcStatusVM.SelectedValue,
                    pSMSStatus = UcSMSStatusVM.SelectedValue,
                    pSizeType = "S"

                };

                var _Task_LoadCustomerPhoto = Task.Run(() => __repository.GetRollTranPlaceAgentPhoto(_rt_Cage));

                Task.WaitAll(_Task_LoadCustomerPhoto);

                GetRollTranPlaceAgentPhotoLst = _Task_LoadCustomerPhoto.Result.wLst.ToList();

                GetRollTranInForPlaceByCageV2Rp _u_Cage = await __repository.GetRollTranInForPlaceByCageV2(_rt_Cage);
                if (_u_Cage.msg == "OK") {
                    if (_u_Cage.wLst == null || _u_Cage.wRecordCount == 0) {
                        ShowMessage(DialogType.Information, Lang.txtNoData);
                    } else {


                        wEnableEdit = (LoginInfo.wCompNo == UcCompanyVM.wCompNo);

                        foreach (var item in _u_Cage.wLst) {
                            var _custWinLossLst = GetCustWinLossTranByCompV2Lst.Where(x => x.wRollTranNo == item.wTranNo).ToList();

                            if (GetRollTranPlaceAgentPhotoLst.Count > 0 && GetRollTranPlaceAgentPhotoLst.Where(x => x.wAgentCodeIn == item.wAgentCodeIn).Any()) {
                                item.wPhotoImageSizeS = LoadImage(GetRollTranPlaceAgentPhotoLst.Where(x => x.wAgentCodeIn == item.wAgentCodeIn).FirstOrDefault().wFileData, true, item.wAgentCodeIn);
                                item.wPhotoGuid = GetRollTranPlaceAgentPhotoLst.Where(x => x.wAgentCodeIn == item.wAgentCodeIn).FirstOrDefault().wGuid;
                            } else item.wPhotoImageSizeS = wDefaultPhoto;

                            if (LoadedSizeMImageLst.Count > 0 && LoadedSizeMImageLst.Where(x => x.wPhotoGuid == item.wPhotoGuid).Any() && !string.IsNullOrEmpty(item.wPhotoGuid)) {
                                item.wPhotoImageSizeM = LoadImage(LoadedSizeMImageLst.Where(x => x.wPhotoGuid == item.wPhotoGuid).FirstOrDefault().wPhotoImageSizeMFileData, true, item.wAgentCodeIn);
                            }

                            item.wIsCustomerExist = (_custWinLossLst.Count > 0);
                            item.wPlaceCount = _custWinLossLst.Count();
                            item.GetCustWinLossTranByCompV2Lst = _custWinLossLst
                                .OrderByDescending(x => x.wStartTime)
                                .ThenBy(x => x.wAgentCode_Display).ToList();
                            item.wCheckInInfo = GetCheckInInfo(item);
                            item.wRowColor = RefreshColor(item, _custWinLossLst);
                        }

                        //var _Task_LoadCustomerPhoto = Task.Run(() => __repository.GetRollTranPlaceAgentPhoto(_rt_Cage));

                        //Task.WaitAll(_Task_LoadCustomerPhoto);

                        //GetRollTranPlaceAgentPhotoLst = _Task_LoadCustomerPhoto.Result.wLst.ToList();



                        SetCustomerList(_u_Cage);


                    }
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, _ex.Message);
            } finally {
                IsBusy = false;
            }

            //foreach (var item in GetRollTranPlaceAgentPhotoLst) {
            //    foreach (var CustItem in this.CustomerLst) {
            //        if (CustItem.GetRollTranInForPlaceByCageV2Lst.Where(x => x.wAgentCodeIn == item.wAgentCodeIn).Any()) {
            //            (from p in CustItem.GetRollTranInForPlaceByCageV2Lst where p.wAgentCodeIn == item.wAgentCodeIn select p).ToList().ForEach(x => x.wPhotoImage = LoadImage(item.wFileData, true, item.wAgentCodeIn));
            //            break;
            //        }

            //    }

            //}

            GetRollTranPlaceAgentPhotoLst = new List<GetRollTranPlaceAgentPhotoResult>();


        }

        private string RefreshColor(GetRollTranInForPlaceByCageV2Result pRollRt, List<GetCustWinLossTranByCompV2Result> pWinLossLst) {

            string _color = "#f9f9f9";



            if (pRollRt.wStatus_Place == 'C')
                _color = "#f9f9f9";

            if (pRollRt.wSetType == "KEY")
                _color = "#FFFAB9";

            if (!pRollRt.wIsCustomerExist)
                _color = "#FFEBEB";

            if (pWinLossLst.Where(x => x.wIpadStatus == 'C').Any())
                _color = "#DAF8EF";

            if (pWinLossLst.Where(x => x.wIsRollTranKey == true).Any())
                _color = "#FFFAB9";




            return _color;


        }




        private void SetCustomerList(GetRollTranInForPlaceByCageV2Rp _u) {
            List<PlaceV2CustomerListItem> _lst = new List<PlaceV2CustomerListItem>();


            GetRollTranInForPlaceByCageV2List = _u.wLst.ToList();


            if (!string.IsNullOrEmpty(FilterCustomerName)) {

                var WinLossRollTranNo = this.GetCustWinLossTranByCompV2Lst.Select(x => x.wRollTranNo).ToList();
                GetRollTranInForPlaceByCageV2List = GetRollTranInForPlaceByCageV2List.Where(x => WinLossRollTranNo.Contains(x.wTranNo)).ToList();
            }


            this.MeetPlayerInt = _u.wLst.Where(x => x.wOnSiteContactBy != null).Count();
            //this.OPCount = _u.wLst.Where(x => x.wProductType == "Y").Count();
            //this.TelBCount = _u.wLst.Where(x => x.wProductType == "T").Count();



            switch (SelectedPlayType) {
                case "":

                    ScrollVecEnable = "Disabled";
                    _lst.Add(new PlaceV2CustomerListItem {
                        wTitle = Lang.txtAll,
                        GetRollTranInForPlaceByCageV2Lst = GetRollTranInForPlaceByCageV2List.OrderByDescending(ob => ob.wShowHighly_Valued ? 1 : 0).ThenBy(ob => ob.wIsCustomerExist ? 1 : 0).ThenBy(ob => ob.wInDateTime).ToList(),
                        wType = "ALL",
                        SortingList = new SortingList()

                    });
                    break;

                case "A":
                    break;

                case "B":
                    ScrollVecEnable = "Auto";
                    var CurrCodeList = GetRollTranInForPlaceByCageV2List.OrderBy(x => x.wCurrCode).Select(x => x.wCurrCode).Distinct();

                    foreach (var currCode in CurrCodeList) {

                        _lst.Add(new PlaceV2CustomerListItem {
                            wTitle = Share.Global.OptionLst.CurrCodeLst.Options.Where(x => x.Key == currCode).FirstOrDefault().Title,
                            GetRollTranInForPlaceByCageV2Lst = GetRollTranInForPlaceByCageV2List.Where(x => x.wCurrCode == currCode).OrderByDescending(ob => ob.wShowHighly_Valued ? 1 : 0).ThenBy(ob => ob.wIsCustomerExist ? 1 : 0).ThenBy(ob => ob.wInDateTime).ToList(),
                            wType = "CurrCode",
                            SortingList = new SortingList()

                        });

                    }

                    break;

                case "C":
                    ScrollVecEnable = "Auto";
                    var ProductTypeList = GetRollTranInForPlaceByCageV2List.OrderBy(x => x.wProductType).Select(x => x.wProductType).Distinct();

                    foreach (var ProductType in ProductTypeList) {

                        _lst.Add(new PlaceV2CustomerListItem {
                            wTitle = Share.Global.OptionLst.ProductTypeLst.Options.Where(x => x.Key == ProductType).FirstOrDefault().Title,
                            GetRollTranInForPlaceByCageV2Lst = GetRollTranInForPlaceByCageV2List.Where(x => x.wProductType == ProductType).OrderByDescending(ob => ob.wShowHighly_Valued ? 1 : 0).ThenBy(ob => ob.wIsCustomerExist ? 1 : 0).ThenBy(ob => ob.wInDateTime).ToList(),
                            wType = "ProductType",
                            SortingList = new SortingList()

                        });

                    }
                    break;

                case "D":
                    ScrollVecEnable = "Auto";


                    _lst.Add(new PlaceV2CustomerListItem {
                        wTitle = Lang.global_txtCustTelB,
                        GetRollTranInForPlaceByCageV2Lst = GetRollTranInForPlaceByCageV2List.Where(x => x.wPlayType == "TEL").OrderByDescending(ob => ob.wShowHighly_Valued ? 1 : 0).ThenBy(ob => ob.wIsCustomerExist ? 1 : 0).ThenBy(ob => ob.wInDateTime).ToList(),
                        wType = "D_TEL",
                        SortingList = new SortingList()

                    });

                    _lst.Add(new PlaceV2CustomerListItem {
                        wTitle = Lang.global_txtCustTelB,
                        GetRollTranInForPlaceByCageV2Lst = GetRollTranInForPlaceByCageV2List.Where(x => x.wPlayType != "TEL").ToList(),
                        wType = "D_NOT_TEL",
                        SortingList = new SortingList()

                    });



                    break;
            }

            this.CustomerLst = _lst;

        }

        private string GetCheckInInfo(GetRollTranInForPlaceByCageV2Result pData) {
            string _rtn = "";
            if (pData.wIsGrpFirst == 'Y') {
                _rtn = Lang.txtGrpFirst;
            } else if (pData.wMthRollCount != null && pData.wMthRollCount >= 1) {
                _rtn = Lang.txtThisMthChekIn + " " + pData.wMthRollCount.ToString() + " " + Lang.Agent_txtGameType;

            } else if (pData.wDaysAfterLastCheckIn != null && pData.wDaysAfterLastCheckIn >= 30) {
                _rtn = Lang.txtLastCheckIn1 + " " + pData.wDaysAfterLastCheckIn + " " + Lang.txtLastCheckIn2;

            }

            if (pData.wIsCageFirst == 'Y') {

                _rtn = _rtn != "" ? _rtn + "," + Environment.NewLine + Lang.txtFirstCage : Lang.txtFirstCage;
            }


            return _rtn;
        }

        private string GetWinLossColor(decimal? pData) {
            string _rtn = "Black";

            if (pData != null && pData < 0) _rtn = "#3cc0a9";
            else if (pData != null && pData > 0) _rtn = "#f15454";

            return _rtn;
        }

        private BitmapImage LoadImage(Binary imageBin, bool IsUseWaterMark, string pAgentCodeIn) {
            BitmapImage wPhoto = wDefaultPhoto;

            byte[] imageData = imageBin.Bytes;
            try {
                if (IsUseWaterMark) {
                    var _image = new BitmapImage();

                    BitmapSource bitmap = (BitmapSource)new System.Windows.Media.ImageSourceConverter().ConvertFrom(imageData);
                    bitmap = Share.Utils.AddWatermark(bitmap, LoginInfo.wUserId, Color.FromRgb(42, 46, 53));


                    JpegBitmapEncoder encoder = new JpegBitmapEncoder();
                    MemoryStream memoryStream = new MemoryStream();

                    encoder.Frames.Add(BitmapFrame.Create(bitmap));
                    encoder.Save(memoryStream);

                    memoryStream.Position = 0;
                    _image.BeginInit();
                    _image.StreamSource = memoryStream;
                    _image.EndInit();

                    wPhoto = _image;
                } else {
                    var defaultImage = new Image {
                        Source = new BitmapImage(
                            new Uri(
                                "pack://application:,,,/RollsMary.Share;Component/Resources/Images/DefaultPhoto.png"))
                    };
                    wPhoto = defaultImage.Source as BitmapImage;

                    if (imageBin != null) {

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

                }
            } catch (Exception ex) {

                __repository.Add_ErrorLog(new Add_ErrorLogRt {
                    pCompNo = -1,
                    pMainCompNo = LoginInfo.wCompMainNo,
                    pFormID = Share.Global.Constants.ViewModelCode.PLACEV2,
                    pError = "Function Name: 'LoadImage', wAgentCodeIn: " + pAgentCodeIn + ", " + ex.Message
                });
            }

            return wPhoto;
        }



        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            if (pFunctionCd == ViewModelCode.PLACE_SHIFTCUT) {
                if (pRtnType == PopupResultType.Success) {
                    GetSwitchPlaceShift();
                }
                IsShiftCutOff = false;
            } else if (pRtnType == PopupResultType.Success)
                Run_SearchCommand();
        }

        private async void GetSwitchPlaceShift() {
            GetLastPlaceShiftRp _rtnRp = await __repository.GetLastPlaceShiftAsync(new GetLastPlaceShiftRt() { pCompNo = LoginInfo.wCompNo, pCageCodeIn = LoginInfo.wCageCodeIn });
            if (_rtnRp.wLst != null) {
                if (_UcDateVM.wDate != _rtnRp.wLst.FirstOrDefault().wDate) {
                    _UcDateVM.wDate = _rtnRp.wLst.FirstOrDefault().wDate;
                    Run_Base_Command(CommandLst.SearchCommand);
                }
            }
        }



        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            if (pFunctionCd == "CRMBAR_SPECIAL_RIGHT") {
                if (pParam.bPageActionType.ToString() == "SHOWCRMRIGHTBAR") {
                    ShowCRMRightBar = true;
                    UcCRMRightBarVM.UpdateAuthorized(null);
                    UcCRMRightBarVM.UpdatePageAgentCodeIn(__selectedAgentCodeIn);
                    LoadCRMBAR(__selectedAgentCodeIn);
                }
            }
            if (pFunctionCd == "CRMBAR_SCHEDULE" && pActionType == "VIEW") {
                UpdateCRMBarAuthorized();

                new Task(() => { UcCRMRightBarVM.LoadAgentCRMBar(pParam.bAgentCodeIn); }).Start();
            } else if (pActionType == "SEARCH" && pFunctionCd == "PLACEV2") {

                Run_SearchCommand();

            } else if (pFunctionCd == ViewModelCode.AGENTPREFERENCELST) {
                CreatePage("CRM.Marketing.dll", "CRM.Marketing.View.AgentPreferenceLstView", ViewModelCode.AGENTPREFERENCELST, pParam, pParam.bActionType);

            } else if (pFunctionCd == ViewModelCode.SUNERP_PREFERENCEPROFILE) {
                CreatePage("RollsMary.Marketing.dll", "RollsMary.Marketing.View.PreferenceProfileView", ViewModelCode.SUNERP_PREFERENCEPROFILE, pParam, pParam.bActionType);

            } else if (pFunctionCd == ViewModelCode.CUSTOMERLST) {
                CreatePage("RollsMary.Agent.dll", "RollsMary.Agent.View.CustomerDtlView", ViewModelCode.CUSTOMERDTL, pParam, pParam.bActionType);

            } else if (pFunctionCd == ViewModelCode.PLACEV2MEETUP || pFunctionCd == ViewModelCode.PLACEV2TRAVEL) {
                PopCustomerTravel(pParam.bData);
            } else if (pFunctionCd == ViewModelCode.PLACEV2 && pActionType == "SHOWCAPITAL" && pParam.bType == "Main") {
                foreach (var item in this.CustomerLst) {
                    (from p in item.GetRollTranInForPlaceByCageV2Lst where p.RowID == ((GetRollTranInForPlaceByCageV2Result)pParam.bData).RowID select p).ToList()
                    .ForEach(x => x.wIsShowCaptical = true);
                }
            } else if (pFunctionCd == ViewModelCode.PLACEV2 && pActionType == "SHOWROLLING" && pParam.bType == "Main") {
                foreach (var item in this.CustomerLst) {
                    (from p in item.GetRollTranInForPlaceByCageV2Lst where p.RowID == ((GetRollTranInForPlaceByCageV2Result)pParam.bData).RowID select p).ToList()
                    .ForEach(x => x.wIsShowRolling = true);
                }
            } else if (pFunctionCd == ViewModelCode.PLACEV2 && pActionType == "SHOWWINLOSS" && pParam.bType == "Main") {
                foreach (var item in this.CustomerLst) {
                    (from p in item.GetRollTranInForPlaceByCageV2Lst where p.RowID == ((GetRollTranInForPlaceByCageV2Result)pParam.bData).RowID select p).ToList()
                    .ForEach(x => x.wIsShowWinLoss = true);
                }
            } else if (pFunctionCd == ViewModelCode.PLACEV2 && pActionType == "SHOWCAPITAL" && pParam.bType == "Sub") {

                GetCustWinLossTranByCompV2Lst.Where(w => w.RowID == ((GetCustWinLossTranByCompV2Result)pParam.bData).RowID).ToList().ForEach(x => x.wIsShowCaptical = true);

            } else if (pFunctionCd == ViewModelCode.PLACEV2 && pActionType == "SHOWTBCHECKOUT" && pParam.bType == "Sub") {

                GetCustWinLossTranByCompV2Lst.Where(w => w.RowID == ((GetCustWinLossTranByCompV2Result)pParam.bData).RowID).ToList().ForEach(x => x.wIsShowTableCheckOut = true);

            } else if (pFunctionCd == ViewModelCode.PLACEV2 && pActionType == "SHOWWINLOSS" && pParam.bType == "Sub") {

                GetCustWinLossTranByCompV2Lst.Where(w => w.RowID == ((GetCustWinLossTranByCompV2Result)pParam.bData).RowID).ToList().ForEach(x => x.wIsShowWinLoss = true);

            } else if (pParam != null) {
                PlaceActionType _pat = (PlaceActionType)pParam.bPageActionType;


                if (_pat.HasFlag(PlaceActionType.ENTER)) {
                    if (pParam.bData is GetRollTranInForPlaceByCageV2Result) {
                        pParam.bData = NewCustWinLoss(pParam.bData as GetRollTranInForPlaceByCageV2Result);

                        CreatePopupCustom(typeof(PlaceCustDtlViewV2), TypeKey + "_ENTER", pParam, true, pParam.bActionType, true, false, true, ScrollBarVisibility.Disabled);

                        //CreatePopup(typeof(PlaceCustDtlView), TypeKey + "_ENTER", pParam, true, pParam.bActionType, false, false, true, ScrollBarVisibility.Disabled);
                    }

                } else if (_pat.HasFlag(PlaceActionType.EDIT)) {
                    if (pParam.bData is GetCustWinLossTranByCompV2Result) {
                        CreatePopupCustom(typeof(PlaceCustDtlViewV2), TypeKey + "_INSERT", pParam, true, pParam.bActionType, false, false, true, ScrollBarVisibility.Disabled);
                    }
                } else if (_pat.HasFlag(PlaceActionType.CHECKOUT)) {
                    Messenger.Default.Register<PopupReturnMessage>(this, TypeKey + "_CHECKOUT", m => {
                        Messenger.Default.Unregister<PopupReturnMessage>(this, TypeKey + "_CHECKOUT");
                        if (m.pResult == PopupResultType.Success) {
                            LoadCustomer();
                        }

                    });
                    if ((((GetRollTranInForPlaceByCageV2Result)pParam.bData).wTelbSessionID ?? -1) != -1) {
                        GetMCustomerTelbLogBySessionIDRp _rp = new GetMCustomerTelbLogBySessionIDRp();
                        _rp = __repository.GetMCustomerTelbLogBySessionID(
                                    new GetMCustomerTelbLogBySessionIDRt {
                                        pSessionID = Convert.ToInt64(((GetRollTranInForPlaceByCageV2Result)pParam.bData).wTelbSessionID),
                                        pRollTranRid = ((GetRollTranInForPlaceByCageV2Result)pParam.bData).RowID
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
                } else if (_pat.HasFlag(PlaceActionType.SMS)) {
                    if (pParam.bData is GetRollTranInForPlaceByCageV2Result) {
                        GetRollTranInForPlaceByCageV2Result _data = pParam.bData as GetRollTranInForPlaceByCageV2Result;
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

        private void OnAddWinLossCommand(object pRecord) {

            GetRollTranInForPlaceByCageV2Result _result = (GetRollTranInForPlaceByCageV2Result)pRecord;
            ActionType _at = ActionType.INSERT;
            PlaceActionType _pat = PlaceActionType.ENTER;
            Check_ActionCodeProcess(_at.ToString(), new ModelBase() { bData = _result, bActionType = _at, bPageActionType = _pat });
        }

        private void OnPopCustomerTravel(object pRecord) {
            ActionType _at = ActionType.EDIT;
            PlaceActionType _pat = PlaceActionType.ENTER;
            Check_ActionCodeProcess(_at.ToString(), new ModelBase() { bData = pRecord, bActionType = _at, bPageActionType = _pat, bFunctionCd = ViewModelCode.PLACEV2TRAVEL }, ViewModelCode.PLACEV2TRAVEL);
        }

        private void OnPopCustomerMeetUp(object pRecord) {
            ActionType _at = ActionType.EDIT;
            PlaceActionType _pat = PlaceActionType.ENTER;
            Check_ActionCodeProcess(_at.ToString(), new ModelBase() { bData = pRecord, bActionType = _at, bPageActionType = _pat, bFunctionCd = ViewModelCode.PLACEV2MEETUP }, ViewModelCode.PLACEV2MEETUP);
        }

        private void OnPopGroupContact(object pRecord) {
            GroupContactModel _groupContact = new GroupContactModel();
            if (pRecord is GetRollTranInForPlaceByCageV2Result) {
                GetRollTranInForPlaceByCageV2Result _result = (GetRollTranInForPlaceByCageV2Result)pRecord;
                _groupContact.AgentCodeIn = _result.wAgentCodeIn;
                _groupContact.AgentCodeDisplay = _result.wAgentCode_Display;
                _groupContact.wCompNo = _result.wCompNo ?? 0;
            } else {
                GetCustWinLossTranByCompV2Result _result = (GetCustWinLossTranByCompV2Result)pRecord;
                _groupContact.AgentCodeIn = _result.wAgentCodeIn;
                _groupContact.AgentCodeDisplay = _result.wAgentCode_Display;
                _groupContact.wCompNo = _result.wCompNo;
            }
            CreatePopup(typeof(Place.View.PopUp.PopUpGroupContactCefView), "PopUpGroupContactCefView", new ModelBase() { bData = _groupContact }, true);
        }

        private void PopCustomerTravel(object pRecord) {

            if (pRecord is GetRollTranInForPlaceByCageV2Result) {
                GetRollTranInForPlaceByCageV2Result _result = (GetRollTranInForPlaceByCageV2Result)pRecord;
                bool rtnResult = false;

                rtnResult = CreatePopupCustom(typeof(PopUpCustomerTravelMeetUpView), this.FunctionCd,
                    new ModelBase() { bData = _result },
                    false, ActionType.NONE, true, true, false, ScrollBarVisibility.Auto, Lang.txtCustomerTravelMeetUp);
                if (rtnResult)
                    base.Run_CloseCommand(PopupResultType.Success);
            } else {

                GetCustWinLossTranByCompV2Result _result = (GetCustWinLossTranByCompV2Result)pRecord;
                bool rtnResult = false;

                rtnResult = CreatePopupCustom(typeof(PopUpCustomerTravelMeetUpView), this.FunctionCd,
                    new ModelBase() { bData = _result },
                    false, ActionType.NONE, true, true, false, ScrollBarVisibility.Auto, Lang.txtCustomerTravelMeetUp);
                if (rtnResult)
                    base.Run_CloseCommand(PopupResultType.Success);
            }
        }

        private void OnSearch() {

            ActionType _at = ActionType.SEARCH;

            Check_ActionCodeProcess(_at.ToString(), new ModelBase() { bActionType = _at });
        }

        public void OnCheckoutWinLossCommand(object pRecord) {

            GetRollTranInForPlaceByCageV2Result _result = (GetRollTranInForPlaceByCageV2Result)pRecord;
            ActionType _at = ActionType.EDIT;
            PlaceActionType _pat = PlaceActionType.CHECKOUT;
            Check_ActionCodeProcess(_at.ToString(), new ModelBase() { bData = _result, bActionType = _at, bPageActionType = _pat });
        }


        private void OnSMSWinLossCommand(object pRecord) {
            GetRollTranInForPlaceByCageV2Result _result = (GetRollTranInForPlaceByCageV2Result)pRecord;
            ActionType _at = ActionType.SMS;
            PlaceActionType _pat = PlaceActionType.SMS;
            Check_ActionCodeProcess(_at.ToString(), new ModelBase() { bData = _result, bActionType = _at, bPageActionType = _pat });
        }

        private void OnPopCaptialRollDtl(object pRecord) {
            GetRollTranInForPlaceByCageV2Result _result = (GetRollTranInForPlaceByCageV2Result)pRecord;

            bool rtnResult = false;

            rtnResult = CreatePopupCustom(typeof(UcCaptialRollDtlView), this.FunctionCd, new ModelBase() { bData = _result.wTranNo },
                false, ActionType.NONE, true, true, false, ScrollBarVisibility.Auto, Lang.global_txtRollTranDtlKEY);
            if (rtnResult)
                base.Run_CloseCommand(PopupResultType.Success);



        }

        private GetCustWinLoss_PLACEResult NewCustWinLoss(GetRollTranInForPlaceByCageV2Result pRollTran) {
            GetCustWinLoss_PLACEResult _data = null;
            if (pRollTran != null) {
                _data = new GetCustWinLoss_PLACEResult() {
                    wCompNo = LoginInfo.wCompNo,
                    wCageCodeIn = LoginInfo.wCageCodeIn,
                    wAgentCodeIn = pRollTran.wAgentCodeIn,
                    //wCustName = pRollTran.wCName,     // OP#20894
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

        private void GetDefaultPhoto() {

            var image = new Image {
                Source = new BitmapImage(
                    new Uri(
                        "pack://application:,,,/RollsMary.Share;Component/Resources/Images/DefaultPhoto.png"))
            };
            wDefaultPhoto = image.Source as BitmapImage;

        }

        private void EditPrefrenceData(object pRecord) {
            var obj = (GetCustWinLossTranByCompV2Result)pRecord;
            PreferenceProfileFilterModel _filter = new PreferenceProfileFilterModel() {
                agentCodeIn = obj.wAgentCodeIn,
                cageCodeIn = obj.wCageCodeIn,
                customerRID = obj.wCustomerRid ?? 0,
                custType = obj.CustType
            };

            Check_ActionCodeProcess("SEARCH", new ModelBase() {
                bRowID = obj.wCustomerRid ?? 0,
                bAgentCodeIn = obj.wAgentCodeIn,
                bData = _filter
            }, ViewModelCode.SUNERP_PREFERENCEPROFILE);
        }

        private void OnEditWinLossCommand(object param) {
            ActionType _at = ActionType.EDIT;
            PlaceActionType _pat = PlaceActionType.EDIT;
            Check_ActionCodeProcess(_at.ToString(), new ModelBase() { bData = param, bActionType = _at, bPageActionType = _pat });
        }

        private void OnPlaceShiftCutCommand() {
            try {
                int switchShiftCount = 0;
                if (CustWinLossTranByCompDataList != null) {
                    switchShiftCount = CustWinLossTranByCompDataList.Where(s => s.wFollowStatus == 'O').Count();
                }

                IsShiftCutOff = true;
                CreatePopup(typeof(Place.View.PlaceShiftCutView), "", new ModelBase() { }, true);
            } catch (Exception) {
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


                    CreatePopupCustom(typeof(PopUpCustomerTravelMeetUpView), this.FunctionCd, new ModelBase() { bData = _UcCompanyVM.SelectedCompany == null ? LoginInfo.wCompNo : _UcCompanyVM.SelectedCompany.wCompNo },
                         false, ActionType.NONE, true, true, false, ScrollBarVisibility.Auto, Lang.txtCustomerTravelMeetUp);

                } else {

                    CreatePopup(typeof(PlaceNotifyApprovalView), "", new ModelBase() { bData = _UcCompanyVM.SelectedCompany == null ? LoginInfo.wCompNo : _UcCompanyVM.SelectedCompany.wCompNo }, true);
                }


            } catch (Exception) {
            }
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

                LoadPlaceNotifyCount();
            } else if (pMsg.Type == Share.Global.Constants.SignalRCode.CustomerTelebetLog_PLACE) {
                TelBCount = pMsg.Count;
            } else if (pMsg.Type == Share.Global.Constants.SignalRCode.OperateTran_PLACE) {
                OperateCount = pMsg.Count;
            }

        }

        private void OnPlaceShiftCutMessage(PlaceShiftCutMessage pMessage) {
            if (!IsShiftCutOff)
                OnTodayCommand();
        }

        private void OnTodayCommand() {
            if (_UcDateVM.wDate != LoginInfo.wPlaceDate) {
                _UcDateVM.wDate = LoginInfo.wPlaceDate;
                Run_Base_Command(CommandLst.SearchCommand);
            }
        }

        private void OnUpdateRowIDMessage(UpdateRowIDMessage pMsg) {
            if (pMsg.Type == Share.Global.Constants.SignalRCode.QuickTranRequest) { // && pMsg.RowIDLst.Contains(LoginInfo.wUserRid ?? 0)

                LoadData();
            }
        }



        private async void LoadPlaceNotifyCount() {
            try {
                //IsBusy = true;
                GetPlaceNotifyTranLstRt _rt = new GetPlaceNotifyTranLstRt();
                _rt.pCompNo = _UcCompanyVM.SelectedCompany == null ? LoginInfo.wCompNo : _UcCompanyVM.SelectedCompany.wCompNo;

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

                        PotentialAgentCount = _a.wRecordCount ?? 0;
                    } else {
                        PotentialAgentCount = 0;
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _a.msg);
                    }
                }

            } finally {
                // IsBusy = false;
            }
        }

        private async void LoadOperateNotifyCount() {
            try {
                // IsBusy = true;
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
                // IsBusy = false;
            }
        }

        private void OnUpdateCustomerTelebetLogMessage(UpdateCustomerTelebetLogMessage pMessage) {
            GetCustomerCountTelebetTran();
        }

        private async void GetCustomerCountTelebetTran(bool pIsChangeComp = false) {
            try {
                GetCustomerCountTelebetTranRt _rt = new GetCustomerCountTelebetTranRt() { pCompNo = LoginInfo.wCompNo, pOperateType = "PLACE" };
                GetCustomerCountTelebetTranRp _u = await __repository.GetCustomerCountTelebetTran(_rt);
                if (_u.msg == "OK") {
                    if (_u.wLst != null) {

                        GetCustomerCountTelebetTranResult _data = _u.wLst.FirstOrDefault();
                        TelBCount = _data.cnt ?? 0;
                    }
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, _ex.Message);
            }
        }

        private void OnExportCommand() {
            String strExtend = string.Format("pReport={0}&pCompNo={1}&pDate={2}&pLineGrp={3}&pLocation={4}&pLocationName={5}&pCurrCode={6}&pCageCodeIn={7}",
                                             "rPlaceCust", _UcCompanyVM.SelectedCompany == null ? LoginInfo.wCompNo : _UcCompanyVM.SelectedCompany.wCompNo,
                                             Utils.DateTimeToString(UcDateVM.wDate),
                                             LoginInfo.wLineGrp,
                                            string.Empty, //LoginInfo.wLocation, //因為LoadCustomer的pLocationGrp和pLocationGrp傳空,這裡先傳空 20180129 R#43114  匯出報表時沒有顯示人民幣
                                            string.Empty, //LoginInfo.wCompLocationGrp,//因為LoadCustomer的pLocationGrp和pLocationGrp傳空,這裡先傳空  20180129 R#43114  匯出報表時沒有顯示人民幣
                                             UcCurrCodeVM.wCurrCode ?? "",
                                             _UcCompanyVM.SelectedCompany == null ? LoginInfo.wCageCodeIn : _UcCompanyVM.SelectedCompany.wCageCodeIn);

            Call_ExcelExport(strExtend, base.FunctionCd);
        }

        private void OnSortingCommand(object pSortObj) {


            string _OrderByStr = (pSortObj as object[])[0].ToString();

            PlaceV2CustomerListItem _CustomerListItem = ((PlaceV2CustomerListItem)(pSortObj as object[])[1]);

            //IsBusy = true;

            ClearSorting(_OrderByStr, _CustomerListItem.SortingList);

            switch (_OrderByStr) {
                case "wAgentCode":

                    _CustomerListItem.SortingList.wAgentCodeDesc = !_CustomerListItem.SortingList.wAgentCodeDesc;
                    if (_CustomerListItem.SortingList.wAgentCodeDesc) {
                        _CustomerListItem.GetRollTranInForPlaceByCageV2Lst = _CustomerListItem.GetRollTranInForPlaceByCageV2Lst.OrderByDescending(x => x.wAgentCardCode_Display).ToList();
                    } else {
                        _CustomerListItem.GetRollTranInForPlaceByCageV2Lst = _CustomerListItem.GetRollTranInForPlaceByCageV2Lst.OrderBy(x => x.wAgentCardCode_Display).ToList();
                    }
                    break;
                case "wCName":

                    _CustomerListItem.SortingList.wCNameDesc = !_CustomerListItem.SortingList.wCNameDesc;
                    if (_CustomerListItem.SortingList.wCNameDesc) {
                        _CustomerListItem.GetRollTranInForPlaceByCageV2Lst = _CustomerListItem.GetRollTranInForPlaceByCageV2Lst.OrderByDescending(x => x.wCName).ToList();
                    } else {
                        _CustomerListItem.GetRollTranInForPlaceByCageV2Lst = _CustomerListItem.GetRollTranInForPlaceByCageV2Lst.OrderBy(x => x.wCName).ToList();
                    }
                    break;
                case "wNickName":

                    _CustomerListItem.SortingList.wNickNameDesc = !_CustomerListItem.SortingList.wNickNameDesc;
                    if (_CustomerListItem.SortingList.wNickNameDesc) {
                        _CustomerListItem.GetRollTranInForPlaceByCageV2Lst = _CustomerListItem.GetRollTranInForPlaceByCageV2Lst.OrderByDescending(x => x.wNickName).ToList();
                    } else {
                        _CustomerListItem.GetRollTranInForPlaceByCageV2Lst = _CustomerListItem.GetRollTranInForPlaceByCageV2Lst.OrderBy(x => x.wNickName).ToList();
                    }
                    break;
                case "wInDateTime":

                    _CustomerListItem.SortingList.wInDateTimeDesc = !_CustomerListItem.SortingList.wInDateTimeDesc;
                    if (_CustomerListItem.SortingList.wInDateTimeDesc) {
                        _CustomerListItem.GetRollTranInForPlaceByCageV2Lst = _CustomerListItem.GetRollTranInForPlaceByCageV2Lst.OrderByDescending(x => x.wInDateTime).ToList();
                    } else {
                        _CustomerListItem.GetRollTranInForPlaceByCageV2Lst = _CustomerListItem.GetRollTranInForPlaceByCageV2Lst.OrderBy(x => x.wInDateTime).ToList();
                    }
                    break;
                case "wCurrCode":

                    _CustomerListItem.SortingList.wCurrCodeDesc = !_CustomerListItem.SortingList.wCurrCodeDesc;
                    if (_CustomerListItem.SortingList.wCurrCodeDesc) {
                        _CustomerListItem.GetRollTranInForPlaceByCageV2Lst = _CustomerListItem.GetRollTranInForPlaceByCageV2Lst.OrderByDescending(x => x.wCurrCode).ToList();
                    } else {
                        _CustomerListItem.GetRollTranInForPlaceByCageV2Lst = _CustomerListItem.GetRollTranInForPlaceByCageV2Lst.OrderBy(x => x.wCurrCode).ToList();
                    }
                    break;

                case "wProductType":

                    _CustomerListItem.SortingList.wProductTypeDesc = !_CustomerListItem.SortingList.wProductTypeDesc;
                    if (_CustomerListItem.SortingList.wProductTypeDesc) {
                        _CustomerListItem.GetRollTranInForPlaceByCageV2Lst = _CustomerListItem.GetRollTranInForPlaceByCageV2Lst.OrderByDescending(x => x.wProductType).ToList();
                    } else {
                        _CustomerListItem.GetRollTranInForPlaceByCageV2Lst = _CustomerListItem.GetRollTranInForPlaceByCageV2Lst.OrderBy(x => x.wProductType).ToList();
                    }
                    break;

                case "wPlayType":

                    _CustomerListItem.SortingList.wPlayTypeDesc = !_CustomerListItem.SortingList.wPlayTypeDesc;
                    if (_CustomerListItem.SortingList.wPlayTypeDesc) {
                        _CustomerListItem.GetRollTranInForPlaceByCageV2Lst = _CustomerListItem.GetRollTranInForPlaceByCageV2Lst.OrderByDescending(x => x.wPlayType).ToList();
                    } else {
                        _CustomerListItem.GetRollTranInForPlaceByCageV2Lst = _CustomerListItem.GetRollTranInForPlaceByCageV2Lst.OrderBy(x => x.wPlayType).ToList();
                    }
                    break;

                case "wStatus":

                    _CustomerListItem.SortingList.wStatusDesc = !_CustomerListItem.SortingList.wStatusDesc;
                    if (_CustomerListItem.SortingList.wStatusDesc) {
                        _CustomerListItem.GetRollTranInForPlaceByCageV2Lst = _CustomerListItem.GetRollTranInForPlaceByCageV2Lst.OrderByDescending(x => x.wStatus).ToList();
                    } else {
                        _CustomerListItem.GetRollTranInForPlaceByCageV2Lst = _CustomerListItem.GetRollTranInForPlaceByCageV2Lst.OrderBy(x => x.wStatus).ToList();
                    }
                    break;

                case "wProductRefNo":

                    _CustomerListItem.SortingList.wProductRefNoDesc = !_CustomerListItem.SortingList.wProductRefNoDesc;
                    if (_CustomerListItem.SortingList.wProductRefNoDesc) {
                        _CustomerListItem.GetRollTranInForPlaceByCageV2Lst = _CustomerListItem.GetRollTranInForPlaceByCageV2Lst.OrderByDescending(x => x.wProductRefNo).ToList();
                    } else {
                        _CustomerListItem.GetRollTranInForPlaceByCageV2Lst = _CustomerListItem.GetRollTranInForPlaceByCageV2Lst.OrderBy(x => x.wProductRefNo).ToList();
                    }
                    break;

                case "wMDBossCName":

                    _CustomerListItem.SortingList.wMDBossCNameDesc = !_CustomerListItem.SortingList.wMDBossCNameDesc;
                    if (_CustomerListItem.SortingList.wMDBossCNameDesc) {
                        _CustomerListItem.GetRollTranInForPlaceByCageV2Lst = _CustomerListItem.GetRollTranInForPlaceByCageV2Lst.OrderByDescending(x => x.wMDBossCName).ToList();
                    } else {
                        _CustomerListItem.GetRollTranInForPlaceByCageV2Lst = _CustomerListItem.GetRollTranInForPlaceByCageV2Lst.OrderBy(x => x.wMDBossCName).ToList();
                    }
                    break;

                case "wMDBossNickName":

                    _CustomerListItem.SortingList.wMDBossNickNameDesc = !_CustomerListItem.SortingList.wMDBossNickNameDesc;
                    if (_CustomerListItem.SortingList.wMDBossNickNameDesc) {
                        _CustomerListItem.GetRollTranInForPlaceByCageV2Lst = _CustomerListItem.GetRollTranInForPlaceByCageV2Lst.OrderByDescending(x => x.wMDBossNickName).ToList();
                    } else {
                        _CustomerListItem.GetRollTranInForPlaceByCageV2Lst = _CustomerListItem.GetRollTranInForPlaceByCageV2Lst.OrderBy(x => x.wMDBossNickName).ToList();
                    }
                    break;

                case "wCustWinLoss":

                    _CustomerListItem.SortingList.wCustWinLossDesc = !_CustomerListItem.SortingList.wCustWinLossDesc;
                    if (_CustomerListItem.SortingList.wCustWinLossDesc) {
                        _CustomerListItem.GetRollTranInForPlaceByCageV2Lst = _CustomerListItem.GetRollTranInForPlaceByCageV2Lst.OrderByDescending(x => x.wCustWinLoss).ToList();
                    } else {
                        _CustomerListItem.GetRollTranInForPlaceByCageV2Lst = _CustomerListItem.GetRollTranInForPlaceByCageV2Lst.OrderBy(x => x.wCustWinLoss).ToList();
                    }
                    break;

            }

            IsBusy = false;
        }


        private void ClearSorting(string pOrderStr, SortingList pSortList) {
            if (pOrderStr != "wAgentCode") pSortList.wAgentCodeDesc = true;
            if (pOrderStr != "wCName") pSortList.wCNameDesc = true;
            if (pOrderStr != "wNickName") pSortList.wNickNameDesc = true;
            if (pOrderStr != "wInDateTime") pSortList.wInDateTimeDesc = true;
            if (pOrderStr != "wCurrCode") pSortList.wCurrCodeDesc = true;
            if (pOrderStr != "wProductType") pSortList.wProductTypeDesc = true;
            if (pOrderStr != "wPlayType") pSortList.wPlayTypeDesc = true;
            if (pOrderStr != "wStatus") pSortList.wStatusDesc = true;
            if (pOrderStr != "wProductRefNo") pSortList.wProductRefNoDesc = true;
            if (pOrderStr != "wMDBossNickName") pSortList.wMDBossNickNameDesc = true;
            if (pOrderStr != "wMDBossCName") pSortList.wMDBossCNameDesc = true;
            if (pOrderStr != "wCustWinLoss") pSortList.wCustWinLossDesc = true;


        }





        private async void OnShowMDBossCommand(object pData) {

            var defaultImage = new Image {
                Source = new BitmapImage(
                   new Uri(
                       "pack://application:,,,/RollsMary.Share;Component/Resources/Images/DefaultPhoto.png"))
            };

            if (((GetRollTranInForPlaceByCageV2Result)pData).wMDBossPhotoImage == null) {

                GetMDBossPhoto_ByAgentCodeInRp _u = await __repository.GetMDBossPhoto_ByAgentCodeIn(new GetMDBossPhoto_ByAgentCodeInRt { pAgentCodeIn = ((GetRollTranInForPlaceByCageV2Result)pData).wAgentCodeIn, pSizeType = 'M' });
                if (_u.wRecordCount > 0) {
                    ((GetRollTranInForPlaceByCageV2Result)pData).wMDBossPhotoImage = LoadImage(_u.wLst.FirstOrDefault().wFileData, true, ((GetRollTranInForPlaceByCageV2Result)pData).wAgentCodeIn);
                } else {

                    ((GetRollTranInForPlaceByCageV2Result)pData).wMDBossPhotoImage = defaultImage.Source as BitmapImage;
                }

            }
        }

        private async void OnShowAgentPhotoCommand(object pData) {
            List<LoadedSizeMImage> _list = new List<LoadedSizeMImage>();
            _list = this.LoadedSizeMImageLst;

            var defaultImage = new Image {
                Source = new BitmapImage(
                   new Uri(
                       "pack://application:,,,/RollsMary.Share;Component/Resources/Images/DefaultPhoto.png"))
            };
            string _guid = ((GetRollTranInForPlaceByCageV2Result)pData).wPhotoGuid;
            string _agentCodeIn = ((GetRollTranInForPlaceByCageV2Result)pData).wAgentCodeIn;

            if (((GetRollTranInForPlaceByCageV2Result)pData).wPhotoImageSizeM == null && !string.IsNullOrEmpty(_guid)) {
                GetDocumentByGuidRp _PhotoRp = await __repository.GetDocumentByGuidAsync(new GetDocumentByGuidRt {
                    pSizeType = 'M',
                    pGuid = _guid

                });
                if (_PhotoRp.wRecordCount > 0) {

                    foreach (var item in this.CustomerLst) {
                        (from p in item.GetRollTranInForPlaceByCageV2Lst where p.wPhotoGuid == _guid select p).ToList()
                        .ForEach(x => x.wPhotoImageSizeM = LoadImage(_PhotoRp.wLst.FirstOrDefault().wFileData, true, x.wAgentCodeIn));

                    }

                    _list.Add(new LoadedSizeMImage { wPhotoGuid = _guid, wPhotoImageSizeMFileData = _PhotoRp.wLst.FirstOrDefault().wFileData });

                    this.LoadedSizeMImageLst = _list;
                }

            } else if (((GetRollTranInForPlaceByCageV2Result)pData).wPhotoImageSizeM == null && string.IsNullOrEmpty(_guid)) {
                foreach (var item in this.CustomerLst) {
                    (from p in item.GetRollTranInForPlaceByCageV2Lst where p.wAgentCodeIn == _agentCodeIn select p).ToList()
                    .ForEach(x => x.wPhotoImageSizeM = x.wPhotoImageSizeS);

                }
            }

            if (((GetRollTranInForPlaceByCageV2Result)pData).GetFollowTeamMember_ByAgentCodeInLst == null) {

                GetFollowTeamMember_ByAgentCodeInRp _u = await __repository.GetFollowTeamMember_ByAgentCodeIn(new GetFollowTeamMember_ByAgentCodeInRt {
                    pAgentCodeIn = ((GetRollTranInForPlaceByCageV2Result)pData).wAgentCodeIn,
                    pDeptCode = "DEVELOP"
                });
                if (_u.wRecordCount > 0) {
                    ((GetRollTranInForPlaceByCageV2Result)pData).GetFollowTeamMember_ByAgentCodeInLst = _u.wLst.ToList();
                } else {
                    ((GetRollTranInForPlaceByCageV2Result)pData).GetFollowTeamMember_ByAgentCodeInLst = new List<GetFollowTeamMember_ByAgentCodeInResult>();
                }

            }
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

        private void OnLoadCRMBar() {

            //foreach (var item in CustomerLst) {
            //    (from p in item.PlaceCustomerDataLst select p).ToList().ForEach(x => x.GetRollTranInForPlaceByCageV2Data.wIsSelected = false);
            //}

            //((CustomerDataItem)pData).GetRollTranInForPlaceByCageV2Data.wIsSelected = true;

            // __selectedAgentCodeIn = ((CustomerDataItem)pData).GetRollTranInForPlaceByCageV2Data.wAgentCodeIn;

            if (SelectedRollTranInForPlaceByCageV2 != null && __selectedAgentCodeIn != SelectedRollTranInForPlaceByCageV2.wAgentCodeIn) {
                __selectedAgentCodeIn = SelectedRollTranInForPlaceByCageV2.wAgentCodeIn;

                if (ShowCRMRightBar == true) {
                    if (CheckCRMBar_Special_Right(__selectedAgentCodeIn)) {
                        ShowCRMRightBar = false;
                        Check_ActionCodeProcess("VIEW", new ModelBase() { bPageActionType = "SHOWCRMRIGHTBAR" }, "CRMBAR_SPECIAL_RIGHT");
                    } else {
                        UcCRMRightBarVM.UpdateAuthorized(null);
                        UcCRMRightBarVM.UpdatePageAgentCodeIn(__selectedAgentCodeIn);
                        LoadCRMBAR(__selectedAgentCodeIn);
                    }
                }
            } else {
                __selectedAgentCodeIn = "";
            }
        }

        private void UpdateCRMBarAuthorized() {
            if (Authorized == null) {
                return;
            }

            UcCRMRightBarVM.UpdateAuthorized(Authorized);

        }

        private void LoadCRMBAR(string pAgentCodeIn) {
            if (__crmBarV2_OnOff) {
                __PageAgentCodeIn = __selectedAgentCodeIn;
                string _crmBarFunctionCd = "CRMBAR_SCHEDULE";
                Check_ActionCodeProcess("VIEW", new ModelBase() { bAgentCodeIn = pAgentCodeIn }, _crmBarFunctionCd, null);

            }

        }

        private void OnRightBarClickCommand() {
            ShowCRMRightBar = !ShowCRMRightBar;

            //wMaxWidth = ShowCRMRightBar ? 1050 : 1500;

            if (ShowCRMRightBar == true) {
                if (CheckCRMBar_Special_Right(__selectedAgentCodeIn)) {
                    ShowCRMRightBar = false;
                    Check_ActionCodeProcess("VIEW", new ModelBase() { bPageActionType = "SHOWCRMRIGHTBAR" }, "CRMBAR_SPECIAL_RIGHT");
                } else {
                    UcCRMRightBarVM.UpdateAuthorized(null);
                    UcCRMRightBarVM.UpdatePageAgentCodeIn(__selectedAgentCodeIn);
                    LoadCRMBAR(__selectedAgentCodeIn);
                }
            }
        }

        private void ShowAmt(object pValue) {
            string _pShowField = (pValue as object[])[0].ToString();
            string _pValue = (pValue as object[]).Count() > 1 ? (pValue as object[])[1].ToString() : "";
            object _pRecord = (pValue as object[]).Count() > 2 ? (pValue as object[])[2] : null;
            GetRollTranInForPlaceByCageV2Result GetRollTranInForPlaceByCageV2 = new GetRollTranInForPlaceByCageV2Result();
            GetCustWinLossTranByCompV2Result GetCustWinLossTranByCompV2 = new GetCustWinLossTranByCompV2Result();
            switch (_pShowField) {
                case "ShowCapital":
                    GetRollTranInForPlaceByCageV2 = _pRecord as GetRollTranInForPlaceByCageV2Result;
                    Check_ActionCodeProcess("SHOWCAPITAL", new ModelBase() { bData = GetRollTranInForPlaceByCageV2, bType = "Main" }, ViewModelCode.PLACEV2, null, false);
                    break;
                case "ShowRolling":
                    GetRollTranInForPlaceByCageV2 = _pRecord as GetRollTranInForPlaceByCageV2Result;
                    Check_ActionCodeProcess("SHOWROLLING", new ModelBase() { bData = GetRollTranInForPlaceByCageV2, bType = "Main" }, ViewModelCode.PLACEV2, null, false);
                    break;
                case "ShowWinloss":
                    GetRollTranInForPlaceByCageV2 = _pRecord as GetRollTranInForPlaceByCageV2Result;
                    Check_ActionCodeProcess("SHOWWINLOSS", new ModelBase() { bData = GetRollTranInForPlaceByCageV2, bType = "Main" }, ViewModelCode.PLACEV2, null, false);
                    break;
                case "SubShowCapital":
                    GetCustWinLossTranByCompV2 = _pRecord as GetCustWinLossTranByCompV2Result;
                    Check_ActionCodeProcess("SHOWCAPITAL", new ModelBase() { bData = GetCustWinLossTranByCompV2, bType = "Sub" }, ViewModelCode.PLACEV2, null, false);
                    break;
                case "SubShowTableCheckOutAmt":
                    GetCustWinLossTranByCompV2 = _pRecord as GetCustWinLossTranByCompV2Result;
                    Check_ActionCodeProcess("SHOWTBCHECKOUT", new ModelBase() { bData = GetCustWinLossTranByCompV2, bType = "Sub" }, ViewModelCode.PLACEV2, null, false);
                    break;
                case "SubShowWinloss":
                    GetCustWinLossTranByCompV2 = _pRecord as GetCustWinLossTranByCompV2Result;
                    Check_ActionCodeProcess("SHOWWINLOSS", new ModelBase() { bData = GetCustWinLossTranByCompV2, bType = "Sub" }, ViewModelCode.PLACEV2, null, false);
                    break;
            }
        }


    }



    public class PlaceCustomerWinLossItem {

        public string wTitle { get; set; }
        public string wBackColor { get; set; }
        public int wWidth { get; set; }
        public List<PlaceCustomerWinLossDataItem> CustomerWinLossDataItemList { get; set; }
    }

    public class PlaceCustomerWinLossDataItem {
        public string wTitle { get; set; }
        public string wValue { get; set; }

    }


    public class PlaceV2CustomerListItem : INotifyPropertyChanged {
        public string wTitle { get; set; }

        private bool _IsShowTabCustomer = false;
        public bool IsShowTabCustomer {
            get { return _IsShowTabCustomer; }
            set {
                _IsShowTabCustomer = value;
                OnPropertyChanged("IsShowTabCustomer");
            }
        }
        public string wType { get; set; }

        private List<GetRollTranInForPlaceByCageV2Result> _GetRollTranInForPlaceByCageV2Lst;
        public List<GetRollTranInForPlaceByCageV2Result> GetRollTranInForPlaceByCageV2Lst {
            get { return _GetRollTranInForPlaceByCageV2Lst; }
            set {
                _GetRollTranInForPlaceByCageV2Lst = value;
                OnPropertyChanged("GetRollTranInForPlaceByCageV2Lst");
            }
        }

        private SortingList _SortingList;

        public SortingList SortingList {
            get { return _SortingList; }
            set {
                _SortingList = value;
                OnPropertyChanged("SortingList");
            }
        }


        public event PropertyChangedEventHandler PropertyChanged;

        private void OnPropertyChanged(string propertyName) {
            PropertyChangedEventHandler changed = PropertyChanged;
            if (changed != null) changed(this, new PropertyChangedEventArgs(propertyName));
        }



    }

    public class LoadedSizeMImage : INotifyPropertyChanged {
        private string _wPhotoGuid;
        public string wPhotoGuid {
            get { return _wPhotoGuid; }
            set {
                _wPhotoGuid = value;
                OnPropertyChanged("wPhotoGuid");
            }
        }

        private Binary _wPhotoImageSizeMFileData;
        public Binary wPhotoImageSizeMFileData {
            get { return _wPhotoImageSizeMFileData; }
            set {
                _wPhotoImageSizeMFileData = value;
                OnPropertyChanged("wPhotoImageSizeMFileData");
            }
        }

        public event PropertyChangedEventHandler PropertyChanged;

        private void OnPropertyChanged(string propertyName) {
            PropertyChangedEventHandler changed = PropertyChanged;
            if (changed != null) changed(this, new PropertyChangedEventArgs(propertyName));
        }
    }


}
