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
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Helper.Converters;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.ComponentModel;
using System.Linq;
using System.Reflection;
using System.Threading.Tasks;

namespace RollsMary.Place.ViewModel {
    public class PlaceCustDtlViewModel : Base.ViewModel.ViewModelBase {

        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__startUcDateVM != null)
                __startUcDateVM.Cleanup();

            if (CustWinLossData != null) {
                CustWinLossData.PropertyChanged -= CustWinLossData_PropertyChanged;
            }
            Messenger.Default.Unregister<PopupReturnMessage>(this, OnPopupReturnMessage);
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PlaceCustDtlViewModel>(TypeKey);
        }

        private string __GuidType = "CWL";
        private string __Guid = "";

        private string smsStatusLog = "";

        #region private properties

        private IPlaceRepository __repository;

        private const string EXPO_PREFIX = "#";
        private string __opPrefixStr = "(" + Lang.txtOperating + ")";
        private string __compExclude = SysInfo.GetLoginInfoSysParam("COMP_EXCLUDE_FOLLOWER", "");
        private string __IsEnableSCMv3 = SysInfo.GetLoginInfoSysParam("IS_ENABLE_SCMV3", "");
        private GetTelebetCompSet_RollingResult __telebetCompSetResult = null;

        #endregion private properties

        //Constructor
        public PlaceCustDtlViewModel(IPlaceRepository pRepository) {
            __repository = pRepository;
        }

        #region commands

        private RelayCommand __RightBarClickCommand;
        public RelayCommand RightBarClickCommand {
            get {
                if (__RightBarClickCommand == null)
                    __RightBarClickCommand = new RelayCommand(OnRightBarClickCommand);
                return __RightBarClickCommand;
            }
        }

        private RelayCommand __TopBarClickCommand;
        public RelayCommand TopBarClickCommand {
            get {
                if (__TopBarClickCommand == null)
                    __TopBarClickCommand = new RelayCommand(OnTopBarClickCommand);
                return __TopBarClickCommand;
            }
        }

        private RelayCommand<object> __searchCustomerCommand;
        public RelayCommand<object> SearchCustomerCommand {
            get {
                if (__searchCustomerCommand == null) {
                    __searchCustomerCommand = new RelayCommand<object>((pTextBox) => OnSearchCustomerCommand(pTextBox));
                }

                return __searchCustomerCommand;
            }
        }

        private RelayCommand __operateTypeChangedCommand;
        public RelayCommand OperateTypeChangedCommand {
            get {
                if (__operateTypeChangedCommand == null)
                    __operateTypeChangedCommand = new RelayCommand(OnOperateTypeChangedCommand);
                return __operateTypeChangedCommand;
            }
        }

        private RelayCommand __nowCommand;

        public RelayCommand NowCommand {
            get {
                if (__nowCommand == null)
                    __nowCommand = new RelayCommand(OnNowCommand);
                return __nowCommand;
            }
        }

        private RelayCommand __saveCommand;
        public RelayCommand SaveCommand {
            get {
                if (__saveCommand == null)
                    __saveCommand = new RelayCommand(OnSaveCommand);
                return __saveCommand;
            }
        }

        private RelayCommand __capitalRemarkCommand;
        public RelayCommand CapitalRemarkCommand {
            get {
                if (__capitalRemarkCommand == null)
                    __capitalRemarkCommand = new RelayCommand(OnCapitalRemarkCommand);
                return __capitalRemarkCommand;
            }
        }

        private RelayCommand __leaveRemarkCommand;
        public RelayCommand LeaveRemarkCommand {
            get {
                if (__leaveRemarkCommand == null)
                    __leaveRemarkCommand = new RelayCommand(OnLeaveRemarkCommand);
                return __leaveRemarkCommand;
            }
        }

        private RelayCommand __IpadCapitalRemarkCommand;
        public RelayCommand IpadCapitalRemarkCommand {
            get {
                if (__IpadCapitalRemarkCommand == null)
                    __IpadCapitalRemarkCommand = new RelayCommand(OnIpadCapitalRemarkCommand);
                return __IpadCapitalRemarkCommand;
            }
        }

        private RelayCommand __IpadLeaveRemarkCommand;
        public RelayCommand IpadLeaveRemarkCommand {
            get {
                if (__IpadLeaveRemarkCommand == null)
                    __IpadLeaveRemarkCommand = new RelayCommand(OnIpadLeaveRemarkCommand);
                return __IpadLeaveRemarkCommand;
            }
        }

        private RelayCommand __checkOutCommand;
        public RelayCommand CheckOutCommand {
            get {
                if (__checkOutCommand == null)
                    __checkOutCommand = new RelayCommand(OnCheckOutCommand);
                return __checkOutCommand;
            }
        }

        private RelayCommand __getRollTranRollingCommand;
        public RelayCommand GetRollTranRollingCommand {
            get {
                if (__getRollTranRollingCommand == null)
                    __getRollTranRollingCommand = new RelayCommand(OnGetRollTranRollingCommand);
                return __getRollTranRollingCommand;
            }
        }

        private RelayCommand __GetWinLossCommand;
        public RelayCommand GetWinLossCommand {
            get {
                if (__GetWinLossCommand == null)
                    __GetWinLossCommand = new RelayCommand(OnGetWinLossCommand);
                return __GetWinLossCommand;
            }
        }

        private RelayCommand __ProgrammerModeCommand;
        public RelayCommand ProgrammerModeCommand {
            get {
                if (__ProgrammerModeCommand == null)
                    __ProgrammerModeCommand = new RelayCommand(OnProgrammerModeCommand);
                return __ProgrammerModeCommand;
            }
        }

        private RelayCommand __followStaffCommand;

        public RelayCommand FollowStaffCommand {
            get {
                if (__followStaffCommand == null)
                    __followStaffCommand = new RelayCommand(OnFollowStaffCommand);
                return __followStaffCommand;
            }
        }

        private RelayCommand<string> __IpadRemarkCopyCommand;

        public RelayCommand<string> IpadRemarkCopyCommand {
            get {
                if (__IpadRemarkCopyCommand == null)
                    __IpadRemarkCopyCommand = new RelayCommand<string>(OnIpadRemarkCopyCommand);
                return __IpadRemarkCopyCommand;
            }
        }

        private RelayCommand __CreateLiveGameAdmissionCommand;

        public RelayCommand CreateLiveGameAdmissionCommand {
            get {
                if (__CreateLiveGameAdmissionCommand == null)
                    __CreateLiveGameAdmissionCommand = new RelayCommand(OnCreateLiveGameAdmissionCommand);
                return __CreateLiveGameAdmissionCommand;
            }
        }

        public void OnProgrammerModeCommand() {
            ShowMessage(DialogType.Information, "wRollTranNo : " + CustWinLossData.wRollTranNo + ", RowID : " + CustWinLossData.RowID);
        }

        #endregion commands

        #region getters and setters

        private UcDateViewModel __startUcDateVM = null;

        public UcDateViewModel StartUcDateVM {
            get {
                if (__startUcDateVM == null) {
                    __startUcDateVM = new UcDateViewModel();
                    __startUcDateVM.IsShowDate = true;
                    __startUcDateVM.IsShowTime = true;
                    __startUcDateVM.IsShowYear = false;
                    __startUcDateVM.IsShowYearMth = false;
                    __startUcDateVM.wDateText = Lang.wInDateTime;
                    __startUcDateVM.wDate = LoginInfo.wPlaceDate;
                    __startUcDateVM.wTime = LoginInfo.wPlaceDate;
                }

                return __startUcDateVM;
            }
        }

        private UcDateViewModel __endUcDateVM = null;

        public UcDateViewModel EndUcDateVM {
            get {
                if (__endUcDateVM == null) {
                    __endUcDateVM = new UcDateViewModel();
                    __endUcDateVM.IsShowDate = true;
                    __endUcDateVM.IsShowTime = true;
                    __endUcDateVM.IsShowYear = false;
                    __endUcDateVM.IsShowYearMth = false;
                    __endUcDateVM.wDateText = Lang.wOutDateTime;
                    __endUcDateVM.wDate = LoginInfo.wPlaceDate;
                }

                return __endUcDateVM;
            }
        }

        private UcAgentViewModel __ucAgentVM = null;

        public UcAgentViewModel UcAgentVM {
            get {
                if (__ucAgentVM == null) {
                    __ucAgentVM = new UcAgentViewModel(this.FunctionCd);
                    __ucAgentVM.isVisNickName = System.Windows.Visibility.Visible;
                    __ucAgentVM.isNickNameEnabled = LoginInfo.RoleFunctionList.Any(r => r.wActionType == "EDITNICKNAME" && r.wFunctionCd == "PLACE");
                    __ucAgentVM.PropertyChanged += __ucAgentVM_PropertyChanged;
                }

                return __ucAgentVM;
            }

            private set {
                Set(() => UcAgentVM, ref __ucAgentVM, value);
            }
        }

        private UcCustomerViewModel __ucCustomerVM = null;

        public UcCustomerViewModel UcCustomerVM {
            get {
                if (__ucCustomerVM == null) {
                    __ucCustomerVM = new UcCustomerViewModel();
                    __ucCustomerVM.ShowUpload = false;
                    __ucCustomerVM.PropertyChanged += __ucCustomerVM_PropertyChanged;


                }

                return __ucCustomerVM;
            }

            //private set {
            //    Set(() => UcCustomerVM, ref __ucCustomerVM, value);
            //}
        }

        private CheckSMSCustWinLossModel __preCustWinLossData;
        public CheckSMSCustWinLossModel PreCustWinLossData {
            get {
                if (__preCustWinLossData == null) {
                    __preCustWinLossData = new CheckSMSCustWinLossModel();
                }

                return __preCustWinLossData;
            }

            set {
                Set(() => PreCustWinLossData, ref __preCustWinLossData, value);
            }
        }

        private CheckSMSCustWinLossModel __postCustWinLossData;
        public CheckSMSCustWinLossModel PostCustWinLossData {
            get { return __postCustWinLossData; }
            set {
                Set(() => PostCustWinLossData, ref __postCustWinLossData, value);
            }
        }

        private GetCustWinLoss_PLACEResult __custWinLossData;

        public GetCustWinLoss_PLACEResult CustWinLossData {
            get { return __custWinLossData; }
            set {
                Set(() => CustWinLossData, ref __custWinLossData, value);
                CustWinLossData.PropertyChanged -= CustWinLossData_PropertyChanged;
                CustWinLossData.PropertyChanged += CustWinLossData_PropertyChanged;

                if (value != null) {
                    UcCustomerVM.wAgentCodeIn = value.wAgentCodeIn;
                    RaisePropertyChanged("CustWinLossData");
                }
            }
        }

        private List<VarianceModel> __custWinLossDiff;

        private List<VarianceModel> __custWinLossDiffQuickTran;

        //private GetCustWinLoss_PLACEResult __OrgCustWinLossData;
        //public GetCustWinLoss_PLACEResult OrgCustWinLossData {
        //    get { return __OrgCustWinLossData; }
        //    set {
        //        Set(() => OrgCustWinLossData, ref __OrgCustWinLossData, value);
        //    }
        //}

        private GetCustWinLoss_PLACEResult __CurrCustWinLossData;
        public GetCustWinLoss_PLACEResult CurrCustWinLossData {
            get { return __CurrCustWinLossData; }
            set {
                Set(() => CurrCustWinLossData, ref __CurrCustWinLossData, value);
            }
        }

        private ObservableCollection<GetPlaceShiftResult> __PlaceShiftCutDataList;
        public ObservableCollection<GetPlaceShiftResult> PlaceShiftCutDataList {
            get { return __PlaceShiftCutDataList; }
            set {
                Set(() => PlaceShiftCutDataList, ref __PlaceShiftCutDataList, value);
            }
        }


        private void CustWinLossData_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wTableCodeIn":
                    if (CompTableDataList != null) {
                        //foreach (GetCompTableResult result in CompTableDataList) {
                        //    //大堂
                        //    if (__custWinLossData.wTableCodeIn == null) {
                        //        GameCName = string.Empty;
                        //        break;
                        //    }
                        //    //其他
                        //    if (result.wTableCodeIn.Equals(__custWinLossData.wTableCodeIn)) {
                        //        GameCName = result.wGameCName;
                        //        break;
                        //    }
                        //}

                        if (__custWinLossData.wTableCodeIn == null) {
                            //大堂
                            GameCName = string.Empty;
                        } else {
                            //其他
                            GetCompTableResult _rtn = CompTableDataList.Where(s => s.RowID == __custWinLossData.wTableCodeIn).FirstOrDefault();
                            GameCName = _rtn.wGameCName ?? string.Empty;
                        }
                    }

                    break;

                case "wSeatID":
                    if (!CheckSeat()) {
                        ShowMessage(DialogType.Error, Lang.msgSelectSeatError);
                    }

                    break;
            }
        }

        private string __gameCName;
        public string GameCName {
            get { return (__gameCName != null) ? this.__gameCName : string.Empty; }
            set {
                Set(() => GameCName, ref __gameCName, value);
                RaisePropertyChanged("GameCName");
            }
        }

        private ObservableCollection<GetCompTableResult> __compTableDataList;

        public ObservableCollection<GetCompTableResult> CompTableDataList {
            get {
                return __compTableDataList;
            }

            set {
                __compTableDataList = value;
                if (__compTableDataList != null) {
                    __compTableDataList.Add(new GetCompTableResult() { wTableCName = Lang.global_txtLobby });
                }
                RaisePropertyChanged("CompTableDataList");
            }
        }

        private ObservableCollection<GetCustWinLossRemarkResult> __custWinLossRemarkDataList;
        public ObservableCollection<GetCustWinLossRemarkResult> CustWinLossRemarkDataList {
            get {
                return __custWinLossRemarkDataList;
            }

            set {
                Set(() => CustWinLossRemarkDataList, ref __custWinLossRemarkDataList, value);
            }
        }

        private ObservableCollection<GetCustWinLossRemarkResult> __leaveRemarkDataList;
        public ObservableCollection<GetCustWinLossRemarkResult> LeaveRemarkDataList {
            get {
                if (__leaveRemarkDataList == null)
                    __leaveRemarkDataList = new ObservableCollection<GetCustWinLossRemarkResult>();

                return __leaveRemarkDataList;
            }

            set {
                Set(() => LeaveRemarkDataList, ref __leaveRemarkDataList, value);
            }
        }

        private ObservableCollection<GetCustWinLossRemarkResult> __capitalRemarkDataLst;
        public ObservableCollection<GetCustWinLossRemarkResult> CapitalRemarkDataLst {
            get {
                if (__capitalRemarkDataLst == null)
                    __capitalRemarkDataLst = new ObservableCollection<GetCustWinLossRemarkResult>();

                return __capitalRemarkDataLst;
            }

            set {
                Set(() => CapitalRemarkDataLst, ref __capitalRemarkDataLst, value);
            }
        }

        private ObservableCollection<GetSMSCustWinLossRemarkResult> __smsPreRemarkDataList;
        public ObservableCollection<GetSMSCustWinLossRemarkResult> SMSPreRemarkDataList {
            get {
                if (__smsPreRemarkDataList == null)
                    __smsPreRemarkDataList = new ObservableCollection<GetSMSCustWinLossRemarkResult>();

                return __smsPreRemarkDataList;
            }

            set {
                Set(() => SMSPreRemarkDataList, ref __smsPreRemarkDataList, value);
            }
        }

        private ObservableCollection<GetSMSCustWinLossRemarkResult> __smsRemarkDataList;
        public ObservableCollection<GetSMSCustWinLossRemarkResult> SMSRemarkDataList {
            get {
                if (__smsRemarkDataList == null)
                    __smsRemarkDataList = new ObservableCollection<GetSMSCustWinLossRemarkResult>();

                return __smsRemarkDataList;
            }

            set {
                Set(() => SMSRemarkDataList, ref __smsRemarkDataList, value);
            }
        }

        private ObservableCollection<GetIOUByRollTranNo_PLACEResult> __IOUDataList;
        public ObservableCollection<GetIOUByRollTranNo_PLACEResult> IOUDataList {
            get {
                return __IOUDataList;
            }

            set {
                Set(() => IOUDataList, ref __IOUDataList, value);
            }
        }

        private ObservableCollection<GetCustWinLossStaffResult> __FollowStaffLst;
        public ObservableCollection<GetCustWinLossStaffResult> FollowStaffLst {
            get { return __FollowStaffLst; }
            set { Set(() => FollowStaffLst, ref __FollowStaffLst, value); }
        }

        private ObservableCollection<GetSMSCustWinLossTripResult> __CustWinLossTripLst;
        public ObservableCollection<GetSMSCustWinLossTripResult> CustWinLossTripLst {
            get { return __CustWinLossTripLst; }
            set { Set(() => CustWinLossTripLst, ref __CustWinLossTripLst, value); }
        }

        private List<Share.Models.SMS.SMSWinLossTripModel> __TripDataList;
        public List<Share.Models.SMS.SMSWinLossTripModel> TripDataList {
            get { return __TripDataList; }
            set { Set(() => TripDataList, ref __TripDataList, value); }
        }

        private string __currCode = "*";
        public string CurrCode {
            get { return __currCode; }
            set {
                Set(() => CurrCode, ref __currCode, value);
            }
        }

        private bool __allowSave = false;

        public bool AllowSave {
            get { return __allowSave; }
            set { Set(() => AllowSave, ref __allowSave, value); }
        }

        private bool __allowCheckout = false;
        public bool AllowCheckout {
            get { return __allowCheckout; }
            set { Set(() => AllowCheckout, ref __allowCheckout, value); }
        }

        private bool __allowDelete = false;

        public bool AllowDelete {
            get { return __allowDelete; }
            set { Set(() => AllowDelete, ref __allowDelete, value); }
        }

        private bool __allowCapitalRemark = false;
        public bool AllowCapitalRemark {
            get { return __allowCapitalRemark; }
            set { Set(() => AllowCapitalRemark, ref __allowCapitalRemark, value); }
        }

        private bool __allowLeaveRemark = false;

        public bool AllowLeaveRemark {
            get { return __allowCapitalRemark; }
            set { Set(() => AllowLeaveRemark, ref __allowLeaveRemark, value); }
        }

        private bool __allowCurrCode = false;
        public bool AllowCurrCode {
            get { return __allowCurrCode; }
            set { Set(() => AllowCurrCode, ref __allowCurrCode, value); }
        }

        private bool __allowChipCode = false;
        public bool AllowChipCode {
            get { return __allowChipCode; }
            set { Set(() => AllowChipCode, ref __allowChipCode, value); }
        }

        private bool __IsEnableFollow = false;
        public bool IsEnableFollow {
            get { return __IsEnableFollow; }
            set { Set(() => IsEnableFollow, ref __IsEnableFollow, value); }
        }

        private bool __showConnectedRoute = false;

        public bool ShowConnectedRoute {
            get { return __showConnectedRoute; }
            set { Set(() => ShowConnectedRoute, ref __showConnectedRoute, value); }
        }

        private bool __showNotConnectedRoute = false;
        public bool NotConnectedRoute {
            get { return __showNotConnectedRoute; }
            set { Set(() => NotConnectedRoute, ref __showNotConnectedRoute, value); }
        }

        private bool __IsEnableAdmissionID = false;
        public bool IsEnableAdmissionID {
            get { return __IsEnableAdmissionID; }
            set { Set(() => IsEnableAdmissionID, ref __IsEnableAdmissionID, value); }
        }

        private bool __ShowCreateLiveGameAdmission = false;
        public bool ShowCreateLiveGameAdmission {
            get { return __ShowCreateLiveGameAdmission; }
            set { Set(() => ShowCreateLiveGameAdmission, ref __ShowCreateLiveGameAdmission, value); }
        }

        private bool __IsEnableCreateLiveGameAdmission = false;
        public bool IsEnableCreateLiveGameAdmission {
            get { return __IsEnableCreateLiveGameAdmission; }
            set { Set(() => IsEnableCreateLiveGameAdmission, ref __IsEnableCreateLiveGameAdmission, value); }
        }

        private bool __showOperateType = true;
        public bool ShowOperateType {
            get { return __showOperateType; }
            set { Set(() => ShowOperateType, ref __showOperateType, value); }
        }

        private bool __showElite = false;

        public bool ShowElite {
            get { return __showElite; }
            set { Set(() => ShowElite, ref __showElite, value); }
        }

        private string __custName = "";

        public string CustName {
            get { return __custName; }
            set {
                Set(() => CustName, ref __custName, value);
            }
        }

        private string __custRemark = "";
        public string CustRemark {
            get { return __custRemark; }
            set { Set(() => CustRemark, ref __custRemark, value); }
        }

        private string __likeRemark = "";
        public string LikeRemark {
            get { return __likeRemark; }
            set { Set(() => LikeRemark, ref __likeRemark, value); }
        }

        private string __capitalRemark = "";
        public string CapitalRemark {
            get { return __capitalRemark; }
            set { Set(() => CapitalRemark, ref __capitalRemark, value); }
        }

        private string __leaveRemark = "";
        public string LeaveRemark {
            get { return __leaveRemark; }
            set { Set(() => LeaveRemark, ref __leaveRemark, value); }
        }

        private string __capitalPrefix = "";

        public string CapitalPrefix {
            get { return __capitalPrefix; }
            set { Set(() => CapitalPrefix, ref __capitalPrefix, value); }
        }

        private string __IpadCapitalRemark = "";
        public string IpadCapitalRemark {
            get { return __IpadCapitalRemark; }
            set { Set(() => IpadCapitalRemark, ref __IpadCapitalRemark, value); }
        }

        private string __IpadLeaveRemark = "";
        public string IpadLeaveRemark {
            get { return __IpadLeaveRemark; }
            set { Set(() => IpadLeaveRemark, ref __IpadLeaveRemark, value); }
        }

        private string __IpadRemark = "";
        public string IpadRemark {
            get { return __IpadRemark; }
            set { Set(() => IpadRemark, ref __IpadRemark, value); }
        }

        private string __operateType = "";
        public string OperateType {
            get { return __operateType; }
            set { Set(() => OperateType, ref __operateType, value); }
        }

        private string __BPlayRefNo = "";

        public string BPlayRefNo {
            get { return __BPlayRefNo; }
            set { Set(() => BPlayRefNo, ref __BPlayRefNo, value); }
        }

        private decimal __BPlayCapLimitAmt = 0;
        public decimal BPlayCapLimitAmt {
            get { return __BPlayCapLimitAmt; }
            set { Set(() => BPlayCapLimitAmt, ref __BPlayCapLimitAmt, value); }
        }

        private decimal __BPlayRatio = 0;
        public decimal BPlayRatio {
            get { return __BPlayRatio; }
            set { Set(() => BPlayRatio, ref __BPlayRatio, value); }
        }

        List<Option> __chipCodeList = new List<Option>();
        public List<Option> ChipCodeList {
            get { return __chipCodeList; }
            set { Set(() => ChipCodeList, ref __chipCodeList, value); }
        }

        List<Option> __currCodeList = new List<Option>();
        public List<Option> CurrCodeList {
            get { return __currCodeList; }
            set { Set(() => CurrCodeList, ref __currCodeList, value); }
        }

        private decimal __capitalAmt;
        public decimal CapitalAmt {
            get { return __capitalAmt; }
            set { Set(() => CapitalAmt, ref __capitalAmt, value); }
        }

        private decimal __preCapitalAmt;
        public decimal PreCapitalAmt {
            get { return __preCapitalAmt; }
            set { Set(() => PreCapitalAmt, ref __preCapitalAmt, value); }
        }

        private decimal __capitalCashAmt;
        public decimal CapitalCashAmt {
            get { return __capitalCashAmt; }
            set { Set(() => CapitalCashAmt, ref __capitalCashAmt, value); }
        }

        private char __prevStatus = 'O';

        public char PrevStatus {
            get { return __prevStatus; }
            set {
                Set(() => PrevStatus, ref __prevStatus, value);
            }
        }

        List<Option> __seatNumberList;
        public List<Option> SeatNumberList {
            get {
                __seatNumberList = new List<Option>();
                __seatNumberList.Add(new Option() { Key = "1", Title = "1" });
                __seatNumberList.Add(new Option() { Key = "2", Title = "2" });
                __seatNumberList.Add(new Option() { Key = "3", Title = "3" });
                //__seatNumberList.Add(new Option() { Key = "4", Title = "4" });//20171212 場面V1,V2,PitPad和之後的新版pitpad也需移走4號位
                __seatNumberList.Add(new Option() { Key = "5", Title = "5" });
                __seatNumberList.Add(new Option() { Key = "6", Title = "6" });
                __seatNumberList.Add(new Option() { Key = "7", Title = "7" });
                __seatNumberList.Add(new Option() { Key = "8", Title = "8" });
                __seatNumberList.Add(new Option() { Key = "9", Title = "9" });//20171212 場面V1,V2,PitPad和之後的新版pitpad也需移走4號位

                return __seatNumberList;
            }

            set { Set(() => SeatNumberList, ref __seatNumberList, value); }
        }

        private string __seatID;
        public string SeatID {
            get { return __seatID; }
            set {
                Set(() => SeatID, ref __seatID, value);

                if (!string.IsNullOrEmpty(__seatID))
                    CustWinLossData.wSeatID = int.Parse(__seatID);
            }
        }

        private bool __showPLCRightBar = true;
        public bool ShowPLCRightBar {
            get { return ShowPLCBar1 && __showPLCRightBar && IsAgentCodeHasValue(); }
            set { Set(() => ShowPLCRightBar, ref __showPLCRightBar, value); }
        }

        private bool __showPLCTopBar = true;
        public bool ShowPLCTopBar { get { return ShowPLCBar2 && __showPLCTopBar && IsAgentCodeHasValue(); } set { Set(() => ShowPLCTopBar, ref __showPLCTopBar, value); } }

        private bool __showPLCBar1 = false;
        public bool ShowPLCBar1 { get { return IsAgentCodeHasValue() && !string.IsNullOrEmpty(SysInfo.mSysTable.Where(x => x.wItemCode == "CRM_BAR_RIGHT_URL" && x.wType == "SYS").Select(s => s.wValue).FirstOrDefault() ?? ""); } }

        private bool __showPLCBar2 = false;
        public bool ShowPLCBar2 { get { return IsAgentCodeHasValue() && !string.IsNullOrEmpty(SysInfo.mSysTable.Where(x => x.wItemCode == "CRM_BAR_TOP_URL" && x.wType == "SYS").Select(s => s.wValue).FirstOrDefault() ?? ""); } }

        private string __PLC_RightBarURL;
        public string PLC_RightBarURL {
            get { return __PLC_RightBarURL; }
            set { Set(() => PLC_RightBarURL, ref __PLC_RightBarURL, value); }
        }

        private string __PLC_TopBarURL;
        public string PLC_TopBarURL {
            get { return __PLC_TopBarURL; }
            set { Set(() => PLC_TopBarURL, ref __PLC_TopBarURL, value); }
        }

        private bool __wCapitalRemarkChange = false;
        public bool wCapitalRemarkChange {
            get { return __wCapitalRemarkChange; }
            set {
                Set(() => wCapitalRemarkChange, ref __wCapitalRemarkChange, value);
            }
        }

        private bool __wLeaveRemarkChange = false;
        public bool wLeaveRemarkChange {
            get { return __wLeaveRemarkChange; }
            set {
                Set(() => wLeaveRemarkChange, ref __wLeaveRemarkChange, value);
            }
        }

        private void OnRightBarClickCommand() {
            if (CheckCRMBar_Special_Right(__ucAgentVM.wAgentCodeIn)) {
                if (!ShowPLCRightBar) {
                    Check_ActionCodeProcess("VIEW", new ModelBase() { bPageActionType = "SHOWCRMRIGHTBAR" }, "CRMBAR_SPECIAL_RIGHT");
                } else {
                    ShowPLCRightBar = !ShowPLCRightBar;
                }
            } else {
                ShowPLCRightBar = !ShowPLCRightBar;
            }
        }

        private void OnTopBarClickCommand() {
            if (CheckCRMBar_Special_Right(__ucAgentVM.wAgentCodeIn)) {
                if (!ShowPLCTopBar) {
                    Check_ActionCodeProcess("VIEW", new ModelBase() { bPageActionType = "SHOWCRMTOPBAR" }, "CRMBAR_SPECIAL_RIGHT");
                } else {
                    ShowPLCTopBar = !ShowPLCTopBar;
                }
            } else {
                ShowPLCTopBar = !ShowPLCTopBar;
            }
        }

        private ObservableCollection<GetCustomerMemberClub_CompanyResult> __CustomerMemberClubLst;
        public ObservableCollection<GetCustomerMemberClub_CompanyResult> CustomerMemberClubLst {
            get { return __CustomerMemberClubLst; }
            set {
                Set(() => CustomerMemberClubLst, ref __CustomerMemberClubLst, value);
            }
        }

        #endregion getters and setters

        #region public functions

        public override void Set_ViewModel() {
            FunctionCd = Share.Global.Constants.ViewModelCode.PLACE_CUST;
            TitleName = Lang.global_txtCustomer;

            base.Set_ViewModel();
        }

        public override void Preload() {
            ShowOperateType = LoginInfo.wLineGrp == "";
            CurrCode = LoginInfo.wCurrCode;
            ShowOperateType = LoginInfo.wLineGrp == "" ? true : false;
            __GuidType = "CWL";
            __Guid = "";

            if (ParamIn.bData is GetCustWinLoss_PLACEResult) {
                CustWinLossData = ParamIn.bData as GetCustWinLoss_PLACEResult;
            } else if (ParamIn.bData is GetCustWinLossTranByCompResult) {
                CustWinLossData = ParamIn.bData.CastWithPropertyNames<GetCustWinLoss_PLACEResult>();
            }

            string _currCodeAvailable = LoginInfo.wCurrCodeAvailable;
            string _chipCodeAvailable = LoginInfo.wChipCodeAvailable;
            if (LoginInfo.wCompLocationGrp == "mac01") {
                _currCodeAvailable += ",HKD";
                _currCodeAvailable += ",CNY";
            } else {
                _currCodeAvailable += ",CNY"; // oversea, if R card, then 'RMB'                
                AllowCurrCode = LoginInfo.wIsMultCurrCode == "Y";
            }

            string[] _includeCurrCode = _currCodeAvailable.Split(",".ToCharArray(), StringSplitOptions.RemoveEmptyEntries);
            string[] _includeChipCode = _chipCodeAvailable.Split(",".ToCharArray(), StringSplitOptions.RemoveEmptyEntries);

            //CurrCodeDataList = new ObservableCollection<Option>(SysInfo.CurrencyList
            //                                                    .GroupBy(p => new { p.wCurrCode })
            //                                                    .Select(g => g.First())
            //                                                    .ToList()
            //                                                    .Select(s => new Option() { Key = s.wCurrCode, Title = s.wCName })
            //                                                    .OrderBy(p => p.Title)
            //                                                    .Where(q => _includeCurrCode.Contains(q.Key))
            //                                                    .ToList());

            //ChipDataList = new ObservableCollection<Option>(SysInfo.ChipList
            //                                                    .GroupBy(p => new { p.wChipCode })
            //                                                    .Select(g => g.First())
            //                                                    .ToList()
            //                                                    .Select(s => new Option() { Key = s.wChipCode, Title = s.wCName })
            //                                                    .OrderBy(p => p.Title)
            //                                                    .Where(q => _includeCurrCode.Contains(q.Key))
            //                                                    .ToList());

            AllowCurrCode = PageActionType.HasFlag(ActionType.INSERT);
            AllowChipCode = PageActionType.HasFlag(ActionType.INSERT);
            UcAgentVM.wIsEnabled = string.IsNullOrEmpty(CustWinLossData.wAgentCodeIn);
            AllowCurrCode = string.IsNullOrEmpty(CustWinLossData.wCurrCode);
            AllowChipCode = string.IsNullOrEmpty(CustWinLossData.wChipCode);

            decimal _capitalRemarkAmt = decimal.Zero;
            decimal _leaveRemarkAmt = decimal.Zero;
            decimal _capitalCashAmt = decimal.Zero;
            GetCapitalLeaveAmt(ref _capitalRemarkAmt, ref _leaveRemarkAmt, ref _capitalCashAmt);
            PreCapitalAmt = _capitalRemarkAmt;
            //GetTelebetCompSet();
            LoadData();

            GameCName = CustWinLossData.wGameCName;
            Messenger.Default.Unregister<PopupReturnMessage>(this, OnPopupReturnMessage);
            Messenger.Default.Register<PopupReturnMessage>(this, OnPopupReturnMessage);
            base.Preload();
        }

        public override bool Before_SaveCommand() {
            string isCheckCustWinLoss = "Y";
            decimal _capitalRemarkAmt = decimal.Zero;
            decimal _leaveRemarkAmt = decimal.Zero;
            decimal _capitalCashAmt = decimal.Zero;
            decimal totalWinLoss = decimal.Zero;
            decimal lastWinLoss = decimal.Zero;
            string capitalLeaveStr = "";
            string winLossStr = "";
            decimal convertWinLoss = decimal.Zero;
            capitalLeaveStr = GetCapitalLeaveAmt(ref _capitalRemarkAmt, ref _leaveRemarkAmt, ref _capitalCashAmt);
            CapitalAmt = _capitalRemarkAmt;
            CapitalCashAmt = _capitalCashAmt;

            Amount10kConvertor _convertor = new Amount10kConvertor();
            winLossStr = GetWinLossAmt(ref lastWinLoss);
            totalWinLoss += lastWinLoss;
            totalWinLoss += CustWinLossData.wWinLoss ?? 0;
            convertWinLoss = (decimal)_convertor.Convert(totalWinLoss, null, null, null);

            if (CustWinLossData.wStatus == 'C' && CustWinLossData.wDate == LoginInfo.wPlaceDate) {
                isCheckCustWinLoss = SysInfo.GetLoginInfoSysParam("IS_CHECK_CUSTWINLOSS", "");
                if (isCheckCustWinLoss != "N") {
                    if (convertWinLoss != _leaveRemarkAmt - _capitalRemarkAmt) {
                        ShowMessage(DialogType.Information, Lang.global_msgWinLossInputAmountError +
                            "\r\n" + capitalLeaveStr +
                            "\r\n- " + winLossStr +
                            "\r\n= " + Lang.global_txtThisWinLoss + " (" + string.Format(ConstantString.STR_AMT_FORMAT_SMS, (_leaveRemarkAmt - (_capitalRemarkAmt + (decimal)_convertor.Convert(lastWinLoss, null, null, null)))) + ")");
                        return false;
                    }
                }
            }

            //OP#24350, 海外現場路紙機加on/off flag
            //客人離場，並且投注方法是 (空白)/現場/現場（路址機）才Check
            // no 電投 now - 2020-11-09
            //string[] _CheckPitGamingInfoPlayType = { "", "LIVE", "LIVE_RM" };
            //if (SysInfo.GetLoginInfoSysParam("IS_ENABLE_CHECK_PITGAMINGINFO", "") == "Y" && CustWinLossData.wAdmissionID > 0 && CustWinLossData.wStatus == 'C' && _CheckPitGamingInfoPlayType.Contains(CustWinLossData.wPlayType)) {
            //    decimal _piGamingInfoCapitalAmt = decimal.Zero;
            //    decimal _piGamingInfoWinLossAmt = decimal.Zero;
            //    decimal _piGamingInfoCheckOutAmt = decimal.Zero;
            //    decimal _piGamingInfoCapitalAmt10k = decimal.Zero;
            //    decimal _piGamingInfoWinLossAmt10k = decimal.Zero;
            //    decimal _piGamingInfoCheckOutAmt10k = decimal.Zero;
            //    bool _isError = false;
            //    GetPitGamingInfo(CustWinLossData.RowID, ref _piGamingInfoCapitalAmt, ref _piGamingInfoWinLossAmt, ref _piGamingInfoCheckOutAmt, ref _isError);
            //    if (_isError) {
            //        return false;
            //    } else {
            //        _piGamingInfoCapitalAmt10k = (decimal)_convertor.Convert(_piGamingInfoCapitalAmt, null, null, null);
            //        _piGamingInfoWinLossAmt10k = (decimal)_convertor.Convert(_piGamingInfoWinLossAmt, null, null, null);
            //        _piGamingInfoCheckOutAmt10k = (decimal)_convertor.Convert(_piGamingInfoCheckOutAmt, null, null, null);
            //        if ((_capitalRemarkAmt != _piGamingInfoCapitalAmt10k || (convertWinLoss) != _piGamingInfoWinLossAmt10k || _leaveRemarkAmt != _piGamingInfoCheckOutAmt10k)) {
            //            ShowMessage(DialogType.Information, Lang.global_msgInputAmountError +
            //            "\r\n" + Lang.global_txtCapital + ":" + string.Format(ConstantString.STR_AMT_FORMAT_SMS, _capitalRemarkAmt) + Lang.global_txt10k + "," + Lang.global_txtRouteMachine + Lang.global_txtCapital + ":" + string.Format(ConstantString.STR_AMT_FORMAT_SMS, _piGamingInfoCapitalAmt10k) + Lang.global_txt10k +
            //            "\r\n" + Lang.global_txtShowAgentSummaryWinLoss + ":" + string.Format(ConstantString.STR_AMT_FORMAT_SMS, convertWinLoss) + Lang.global_txt10k + "," + Lang.global_txtRouteMachine + Lang.global_txtShowAgentSummaryWinLoss + ":" + string.Format(ConstantString.STR_AMT_FORMAT_SMS, _piGamingInfoWinLossAmt10k) + Lang.global_txt10k +
            //            "\r\n" + Lang.txtTableCheckOut + ":" + string.Format(ConstantString.STR_AMT_FORMAT_SMS, _leaveRemarkAmt) + Lang.global_txt10k + "," + Lang.global_txtRouteMachine + Lang.txtTableCheckOut + ":" + string.Format(ConstantString.STR_AMT_FORMAT_SMS, _piGamingInfoCheckOutAmt10k) + Lang.global_txt10k);
            //            return false;
            //        }
            //    }

            //}

            #region check same cust in Place
            //List<GetCustWinLossTranByCustomerResult> _custWinLossLst = new List<GetCustWinLossTranByCustomerResult>();
            //_custWinLossLst = GetCustWinLossTranByCustomer();
            //int count = 0;
            //foreach (GetCustWinLossTranByCustomerResult winLossResult in _custWinLossLst) {
            //    if (winLossResult.RowID != CustWinLossData.RowID && string.IsNullOrEmpty(winLossResult.wBatchNo) && string.IsNullOrEmpty(CustWinLossData.wBatchNo)) {
            //        if (winLossResult.wCustomerRid == CustWinLossData.wCustomerRid)
            //            count++;
            //    }
            //}
            //if (count > 0) {
            //    ShowMessage(DialogType.Information, Lang.global_msgDuplicateCustomer);
            //    return false;
            //}
            #endregion check same cust in Place
            #region Place Follower
            bool isFollowStaffPending = false;
            LoadFollowStaffData();
            string IsCheckFollower = SysInfo.GetLoginInfoSysParam("IS_CHECK_PLACE_FOLLOWER", "");
            if ((!string.IsNullOrEmpty(CustWinLossData.wOperateType) || CustWinLossData.wIsOperateTran == 'Y' ||
                !string.IsNullOrEmpty(CustWinLossData.wRefNoBPlay) || CustWinLossData.wCurrCode == "CNY")) {
                bool followStaffRtn = false;
                if (FollowStaffLst != null) {
                    if (FollowStaffLst.Where(s => s.wStatus == 'O' || s.wStatus == 'C').Count() > 0) {
                        followStaffRtn = true;
                        __custWinLossStaffResult = FollowStaffLst.Where(s => s.wStatus == 'O').FirstOrDefault();
                    }

                    if (FollowStaffLst.Where(s => s.wStatus == 'P').Count() > 0) {
                        isFollowStaffPending = true;
                    }
                }

                string[] __compExcludeCompNo = __compExclude.Split(',').Select(x => x).ToArray();
                if (CustWinLossData.wStatus == 'C') {
                    if (IsCheckFollower == "Y" && !__compExcludeCompNo.Contains(CustWinLossData.wCompNo.ToString())) {
                        if (!followStaffRtn) {
                            ShowMessage(DialogType.Information, Lang.global_txtNoFollowStaff);
                            return false;
                        }
                    }
                }
            }

            if (CustWinLossData.wStatus == 'C' && isFollowStaffPending) {
                ShowMessage(DialogType.Information, Lang.txtSettleSetNotConfirm + Lang.wPendFollowStaff);
                return false;
            }

            #endregion

            if (CustWinLossData.wStatus == 'O' && CustWinLossData.wTableCodeIn > 0) {
                if (SeatID == null) {
                    ShowMessage(DialogType.Error, Lang.msgNoSelectSeat);
                    return false;
                }

                if (!CheckSeat()) {
                    ShowMessage(DialogType.Error, Lang.msgSelectSeatError);
                    return false;
                }
            }

            if (CustWinLossData.wStatus == 'C' && __endUcDateVM.wDateTime == null) {
                ShowMessage(DialogType.Error, Lang.msgNoEndTime);
                return false;
            }

            if (!Check_AgentNickname(UcAgentVM.wAgentNickName)) {
                ShowMessage(DialogType.Error, Lang.msgAgent_Nickname_Error);
                return false;
            }

            if (CustWinLossData.wIsCertification == 'Y' && (string.IsNullOrEmpty(CustWinLossData.wIDNo) || string.IsNullOrEmpty(CustWinLossData.wIDType))) {
                ShowMessage(DialogType.Error, Lang.msgIsCertification);
                return false;
            }

            if (_capitalRemarkAmt <= 0) {
                ShowMessage(DialogType.Error, Lang.global_msgMissingCapitalAmt);
                return false;
            }

            if (CustWinLossData.wStatus == 'C' && CustWinLossData.RowID == 0) {
                ShowMessage(DialogType.Error, Lang.global_msgMissingCustWinLossOpen);
                return false;
            }

            if (CustWinLossData.wStatus == 'C' && __endUcDateVM.wDateTime < __startUcDateVM.wDateTime) {
                ShowMessage(DialogType.Error, Lang.msgEndTimeSmallerThanStartTime);
                return false;
            }

            if (StartUcDateVM.wDateTime > DateTime.UtcNow.AddHours(8)) {
                ShowMessage(DialogType.Error, Lang.msgStartTimeLargerThanCurrentTime);
                return false;
            }

            if (EndUcDateVM.wDateTime > DateTime.UtcNow.AddHours(8)) {
                ShowMessage(DialogType.Error, Lang.msgEndTimeLargerThanCurrentTime);
                return false;
            }

            //Task.Run(async () => { await OnLoadPlaceShiftCut(); }).Wait();

            //GetPlaceShiftResult ShiftCutStartData = PlaceShiftCutDataList.Where(a => a.wDate == CustWinLossData.wDate).FirstOrDefault();
            //GetPlaceShiftResult ShiftCutEndData = PlaceShiftCutDataList.Where(a => a.wDate == LoginInfo.wPlaceDate && a.wComplete == 1).FirstOrDefault();

            //if (ShiftCutStartData != default(GetPlaceShiftResult) && StartUcDateVM.wDateTime < ShiftCutStartData.wEndDateTime) {
            //    ShowMessage(DialogType.Error, Lang.msgStartTimeSmallerThanShitfCutStartTime);
            //    return false;
            //}

            //if (ShiftCutEndData != default(GetPlaceShiftResult) && EndUcDateVM.wDateTime < ShiftCutEndData.wEndDateTime) {
            //    ShowMessage(DialogType.Error, Lang.msgStartTimeSmallerThanShitfCutSEndTime);
            //    return false;
            //}



            return base.Before_SaveCommand();
        }



        public decimal CalWinLoss() {
            decimal thisWinLoss = decimal.Zero;
            decimal __capitalRemarkAmt = decimal.Zero;
            decimal __leaveRemarkAmt = decimal.Zero;
            decimal __capitalCashAmt = decimal.Zero;
            decimal totalWinLoss = decimal.Zero;
            Amount10kConvertor _convertor = new Amount10kConvertor();
            GetCapitalLeaveAmt(ref __capitalRemarkAmt, ref __leaveRemarkAmt, ref __capitalCashAmt);
            GetWinLossAmt(ref totalWinLoss);
            decimal convertWinLoss = (decimal)_convertor.Convert(totalWinLoss, null, null, null);
            thisWinLoss = __leaveRemarkAmt - (__capitalRemarkAmt + convertWinLoss);
            return thisWinLoss;
        }

        public string GetCapitalLeaveAmt(ref decimal __capitalRemarkAmt, ref decimal __leaveRemarkAmt, ref decimal __capitalCashAmt) {
            __capitalRemarkAmt = decimal.Zero;
            __leaveRemarkAmt = decimal.Zero;
            __capitalCashAmt = decimal.Zero;

            return __repository.GetCapitalLeaveAmt(CustWinLossData.RowID, __capitalRemarkChangeList, __leaveRemarkChangeList, ref __capitalRemarkAmt, ref __leaveRemarkAmt, ref __capitalCashAmt);

            // Change to RollsMary\RollsMary.Wcf\Helpers\CalWinLoss by Nick at 2016-07-25
            //List<GetRemark_PLACEResult> _lst = new List<GetRemark_PLACEResult>();
            //GetRemarkRp _rp = __repository.GetRemark(CustWinLossData.RowID, "", 99999, 1);
            //string capitalRemarkStr = "";
            //string leaveRemarkStr = "";
            //if (_rp != null && _rp.msg == "OK")
            //    _lst = _rp.wLst.ToList();
            //foreach (GetRemark_PLACEResult remarkData in __capitalRemarkChangeList) {
            //    if (remarkData.wIsAddCapital == 'Y' && remarkData.wRemarkType == "CAPITAL" && remarkData.RecordState != "D") {
            //        __capitalRemarkAmt += remarkData.wAmt;
            //        capitalRemarkStr += (string.IsNullOrEmpty(capitalRemarkStr) ? "" : " + ") + string.Format(ConstantString.STR_AMT_FORMAT_SMS, remarkData.wAmt);
            //    }
            //}
            //foreach (GetRemark_PLACEResult remarkData in __leaveRemarkChangeList) {
            //    if (remarkData.wRemarkType == "LEAVE" && remarkData.RecordState != "D") {
            //        __leaveRemarkAmt += remarkData.wAmt;
            //        leaveRemarkStr += (string.IsNullOrEmpty(leaveRemarkStr) ? "" : " + ") + string.Format(ConstantString.STR_AMT_FORMAT_SMS, remarkData.wAmt);
            //    }
            //}
            //foreach (GetRemark_PLACEResult remarkData in _lst) {
            //    if (remarkData.wIsAddCapital == 'Y' && remarkData.wRemarkType == "CAPITAL" && __capitalRemarkChangeList.Count == 0) {
            //        __capitalRemarkAmt += remarkData.wAmt;
            //        capitalRemarkStr += (string.IsNullOrEmpty(capitalRemarkStr) ? "" : " + ") + string.Format(ConstantString.STR_AMT_FORMAT_SMS, remarkData.wAmt);
            //    } else if (remarkData.wRemarkType == "LEAVE" && __leaveRemarkChangeList.Count == 0) {
            //        __leaveRemarkAmt += remarkData.wAmt;
            //        leaveRemarkStr += (string.IsNullOrEmpty(leaveRemarkStr) ? "" : " + ") + string.Format(ConstantString.STR_AMT_FORMAT_SMS, remarkData.wAmt);
            //    }
            //}
            //return Lang.txtOutSite + "(" + leaveRemarkStr + ")\r\n- " + Lang.txtCapital + Lang.btnSetType + "(" + capitalRemarkStr + ")";
        }

        public string GetWinLossAmt(ref decimal winLossAmt) {
            return __repository.GetWinLossAmt(CustWinLossData.wRelateCustWLTranRID ?? 0, CustWinLossData.RowID, CustWinLossData.wRollTranNo, ref winLossAmt);

            // Change to RollsMary\RollsMary.Wcf\Helpers\CalWinLoss by Nick at 2016-07-25
            //List<GetCustWinLossTranByCustomerResult> _custWinLossLst = new List<GetCustWinLossTranByCustomerResult>();
            //_custWinLossLst = GetCustWinLossTranByCustomer();
            //Amount10kConvertor _convertor = new Amount10kConvertor();
            //string custWinLossStr = "";
            //foreach (GetCustWinLossTranByCustomerResult winLossResult in _custWinLossLst) {
            //    if (winLossResult.RowID != CustWinLossData.RowID) {
            //        winLossAmt += (decimal)winLossResult.wWinLoss;
            //        custWinLossStr += (string.IsNullOrEmpty(custWinLossStr) ? "" : " + ") + "(" + winLossResult.wDate.ToString("dd/MM/yyyy") + ") " + string.Format(ConstantString.STR_AMT_FORMAT_SMS, (decimal)_convertor.Convert(winLossResult.wWinLoss, null, null, null));
            //    }
            //}
            //return Lang.global_txtLastWinLoss + "(" + custWinLossStr + ")";
        }

        public void GetPitGamingInfo(long pCustWinLossRID, ref decimal pCapitalAmt, ref decimal pWinLossAmt, ref decimal pCheckOutAmt, ref bool pIsError) {
            try {
                GetPitGamingInfoTotalAmtRt _getRt = new GetPitGamingInfoTotalAmtRt() {
                    pCustWinLossTranRID = pCustWinLossRID
                };
                GetPitGamingInfoTotalAmtRp _getRp = __repository.GetPitGamingInfoTotalAmt(_getRt);
                if (_getRp.msg == "OK") {
                    if (_getRp.wResult != null) {
                        pCapitalAmt = _getRp.wResult.CapitalAmt ?? 0;
                        pWinLossAmt = _getRp.wResult.WinLossAmt ?? 0;
                        pCheckOutAmt = _getRp.wResult.CheckOutAmt ?? 0;
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _getRp.msg);
                    pIsError = true;
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, _ex.Message);
                pIsError = true;
            }
        }

        //public void GetTelebetCompSet() {
        //    try {
        //        GetTelebetCompSetRt _getRt = new GetTelebetCompSetRt() {
        //            pCompNo = LoginInfo.wCompNo,
        //            pCageCodeIn = LoginInfo.wCageCodeIn
        //        };
        //        GetTelebetCompSetRp _getRp = __repository.GetTelebetCompSet(_getRt);
        //        if (_getRp.msg == "OK") {
        //            if (_getRp.wResult != null) {
        //                __telebetCompSetResult = _getRp.wResult;
        //            }
        //        } else {
        //            ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _getRp.msg);
        //        }
        //    } catch (Exception _ex) {
        //        ShowMessage(DialogType.Error, _ex.Message);
        //    }
        //}

        // Change to RollsMary\RollsMary.Wcf\Helpers\CalWinLoss by Nick at 2016-07-25
        //public List<GetCustWinLossTranByCustomerResult> GetCustWinLossTranByCustomer() {
        //    List<GetCustWinLossTranByCustomerResult> _custWinLossLst = new List<GetCustWinLossTranByCustomerResult>();
        //    long CustWLRID = ((CustWinLossData.wRelateCustWLTranRID??0) == 0 ? CustWinLossData.RowID : CustWinLossData.wRelateCustWLTranRID??0);
        //    GetCustWinLossTranByCustomerRp _custWinLossRp = __repository.GetCustWinLossTranByCustomer(new GetCustWinLossTranByCustomerRt() { pRollTranNo = CustWinLossData.wRollTranNo, pRowID = CustWLRID, pCustomerRid = 0 });
        //    if (_custWinLossRp != null && _custWinLossRp.msg == "OK")
        //        _custWinLossLst = _custWinLossRp.wLst.Where(s=>s.RowID == CustWLRID || s.wRelateCustWLTranRID == CustWLRID).ToList();

        //    return _custWinLossLst;
        //}

        public override void Run_SaveCommand() {
            OnSaveCommand();
            base.Run_SaveCommand();
        }

        public override void Run_DelCommand() {
            if (CustWinLossData.wStartTime == CustWinLossData.wRealStartTime)
                CustWinLossData.wRealStartTime = __startUcDateVM.wDateTime ?? null; //__startUcDateVM.wDate;

            CustWinLossData.wStartTime = __startUcDateVM.wDateTime ?? null; //__startUcDateVM.wDate;
            CustWinLossData.wEndTime = __endUcDateVM.wDateTime ?? null; //__endUcDateVM.wDate;

            if (CustWinLossData.wCurrCode == null)
                CustWinLossData.wCurrCode = LoginInfo.wCurrCode;

            if (CustWinLossData.wStatus == 'O') {
                CustWinLossData.wEndTime = null;
                CustWinLossData.wRealEndTime = null;
            } else {
                CustWinLossData.wRealEndTime = CustWinLossData.wEndTime;
            }

            CustWinLossData.wUpdBy = this.UpdateUserRid;
            CustWinLossData.wUpdDt = DateTime.UtcNow.AddHours(8);

            char _spActionType = 'D';

            SetCustWinLossData(_spActionType);

            base.Run_DelCommand();
        }

        private async void LoadData() {
            IsBusy = true;

            try {
                GetCompTableRp _compTableRp = await __repository.GetCompTable(LoginInfo.wCompNo, LoginInfo.wCageCodeIn, "O", 99999, 1);

                if (_compTableRp != null) {
                    CompTableDataList = new ObservableCollection<GetCompTableResult>(_compTableRp.wLst);
                }

                if (CustWinLossData != null) {
                    AllowSave = AllowCheckout = (LoginInfo.wCompNo == CustWinLossData.wCompNo && LoginInfo.wCageCodeIn == CustWinLossData.wCageCodeIn);
                    AllowDelete = ((LoginInfo.wCompNo == CustWinLossData.wCompNo && LoginInfo.wCageCodeIn == CustWinLossData.wCageCodeIn) && (LoginInfo.wPlaceDate == CustWinLossData.wDate));

                    __ucCustomerVM.ShowUpload = AllowSave;
                    Set_CommandEnable(CommandLst.SaveCommand, AllowSave);
                    Set_CommandEnable(CommandLst.DelCommand, AllowDelete);

                    if (!AllowSave) {
                        if (CustWinLossData.RowID != 0) {
                            StartUcDateVM.wDate = CustWinLossData.wStartTime;
                            StartUcDateVM.wTime = CustWinLossData.wStartTime;
                            EndUcDateVM.wDate = CustWinLossData.wEndTime;
                            EndUcDateVM.wTime = CustWinLossData.wEndTime;
                            UcAgentVM.wAgentCodeIn = CustWinLossData.wAgentCodeIn;
                        }
                    }

                    if (CustWinLossData.RowID == 0) {
                        TitleName = Lang.global_btnAdd;

                        // Get Customer Feature and Like Remark
                        if (CustWinLossData.wCustName != null && CustWinLossData.wCustName != "") {
                            string _rollNum = (CustWinLossData.wRollTranNo == "-1") ? "" : CustWinLossData.wRollTranNo;
                            LoadCustomer(CustWinLossData.wAgentCodeIn, _rollNum, CustWinLossData.wCustName);
                        }
                        __Guid = GenGuid(__GuidType);
                    } else {
                        TitleName = Lang.global_btnEdit;
                    }

                    LoadCustWinLoss(CustWinLossData.RowID);
                    if (!string.IsNullOrEmpty(CustWinLossData.wRollTranNo)) {
                        LoadRelateIOUByRollTranNo(CustWinLossData.wRollTranNo);
                    }

                    StartUcDateVM.wDate = CustWinLossData.wStartTime;
                    StartUcDateVM.wTime = CustWinLossData.wStartTime;
                    EndUcDateVM.wDate = CustWinLossData.wEndTime;
                    EndUcDateVM.wTime = CustWinLossData.wEndTime;

                    if (!string.IsNullOrEmpty(CustWinLossData.wAgentCodeIn)) {
                        UcAgentVM.wAgentCodeIn = CustWinLossData.wAgentCodeIn;
                        if (string.IsNullOrEmpty(CustWinLossData.wEliteCodeIn)) {
                            //__ucAgentVM.IsEnabled = false;
                        }
                    }

                    string _currCodeAvailable = LoginInfo.wCurrCodeAvailable;
                    string _chipCodeAvailable = LoginInfo.wChipCodeAvailable;
                    if (LoginInfo.wCompLocationGrp == "mac01") {
                        _currCodeAvailable += ",HKD";
                        _currCodeAvailable += ",CNY";
                    } else {
                        _currCodeAvailable += ",CNY"; // oversea, if R card, then 'RMB'
                        if (LoginInfo.wIsMultCurrCode != "Y") {
                            AllowCurrCode = false;
                        }
                    }

                    string[] _includeCurrCode = _currCodeAvailable.Split(",".ToCharArray(), StringSplitOptions.RemoveEmptyEntries);
                    string[] _includeChipCode = _chipCodeAvailable.Split(",".ToCharArray(), StringSplitOptions.RemoveEmptyEntries);

                    CurrCodeLst _currCodeTypeLst = new CurrCodeLst();
                    ChipCodeTypeLst _chipCodeTypeLst = new ChipCodeTypeLst();

                    CurrCodeList = CurrCodeLst.Options.OrderBy(p => p.Title).Where(q => _includeCurrCode.Contains(q.Key)).Distinct().ToList();
                    //cbCurrCode.SelectedValue = AcsShared.LoginInfo.wCurrCode;
                    //
                    ChipCodeList = ChipCodeTypeLst.Options.OrderBy(p => p.Title).Where(q => _includeChipCode.Contains(q.Key)).Distinct().ToList();

                    ////Get Original Data for SMS first
                    //if (CustWinLossData.RowID != 0) {
                    //    _tmpSMSRp = await __repository.GetSMSCustWinLossAsync(new GetSMSCustWinLossRt() { pRowID = CustWinLossData.RowID });
                    //    if (_tmpSMSRp != null)
                    //        __orgSMSWinLossData = _tmpSMSRp.wLst.Select(s => s.CastWithPropertyNames<Share.Models.SMS.SMSWinLossModel>()).FirstOrDefault();
                    //}
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, _ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private async void LoadCustomer(string pAgentCodeIn, string pRollTranNo, string pCustName) {
            IsBusy = true;
            try {
                GetCustomerRp _rp = await __repository.GetCustomer(pAgentCodeIn, pRollTranNo, pCustName, null, 'A', 99999, 1);

                if (_rp.wRecordCount > 0) {
                    //CustRemark = "";
                    //LikeRemark = "";

                    if (_rp != null && _rp.wLst.Count() > 0 && CustWinLossData != null) {
                        GetCustomer_PLACEResult _data = _rp.wLst.FirstOrDefault();

                        if (string.IsNullOrEmpty(CustWinLossData.wCustRemark))
                            CustWinLossData.wCustRemark = _data.wFeatureRemark == null ? "" : _data.wFeatureRemark;

                        if (string.IsNullOrEmpty(CustWinLossData.wLikeRemark))
                            CustWinLossData.wLikeRemark = _data.wLikeRemark == null ? "" : _data.wLikeRemark;
                    }

                    //CustRemark = _data.wFeatureRemark == null ? "" : _data.wFeatureRemark;
                    //LikeRemark = _data.wLikeRemark == null ? "" : _data.wLikeRemark;
                }

                CustName = pCustName;
                GetCustomerMemberClub_CompanyRt _rt = new GetCustomerMemberClub_CompanyRt();
                _rt.pCustomerRID = CustWinLossData.wCustomerRid ?? 0;
                _rt.pCompNo = CustWinLossData.wCompNo;
                _rt.pAgentCodeIn = CustWinLossData.wAgentCodeIn;
                GetCustomerMemberClub_CompanyRp _memClubRp = await __repository.GetCustomerMemberClub_CompanyAsync(_rt);
                CustomerMemberClubLst = new ObservableCollection<GetCustomerMemberClub_CompanyResult>(_memClubRp.wLst);
            } catch (Exception ex) {
                throw ex;
            } finally {
                IsBusy = false;
            }
        }

        private void __ucAgentVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "wAgentCodeIn") {
                if (__ucAgentVM.wAgentCodeIn != null) {
                    //vwCustWinLossTranDisplay _data = ((vwCustWinLossTranDisplay)DataContext);
                    if (CheckCRMBar_Special_Right(__ucAgentVM.wAgentCodeIn)) {
                        ShowPLCTopBar = false;
                        ShowPLCRightBar = false;
                        Check_ActionCodeProcess("VIEW", new ModelBase() { bPageActionType = "SHOWCRMTOPBAR" }, "CRMBAR_SPECIAL_RIGHT");

                    } else {
                        //Load Agent Html Info
                        ReloadPlaceCustDtlHtml(__ucAgentVM.wAgentCodeIn);
                    }

                    // load BPlayTranDtl
                    if (!string.IsNullOrEmpty(CustWinLossData.wRefNoBPlay)) {
                        LoadBPlayTranDtl();
                    }

                    UcCustomerVM.wAgentCodeIn = __ucAgentVM.wAgentCodeIn;
                }

                RaisedCustDtlHtml();
            }
        }

        private void __ucCustomerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "CustomerDataFullLst") {
                if (CustWinLossData != null)
                    UcCustomerVM.wCustCName = CustWinLossData.wCustName;
            } else if (e.PropertyName == "wCustCName") {
                CustWinLossData.wCustName = UcCustomerVM.wCustCName;
                CustWinLossData.wCustomerRid = UcCustomerVM.wCustomerRID;
                CustWinLossData.wCustRemark = "";
                CustWinLossData.wIDNo = UcCustomerVM.wIDNo;
                CustWinLossData.wIDType = UcCustomerVM.wIDType;
                CustWinLossData.wIsCertification = UcCustomerVM.wIsCertification;
                if (UcCustomerVM.wCustomerRID > 0)
                    LoadCustomer("", CustWinLossData.wRollTranNo, UcCustomerVM.wCustCName);
            }
        }

        private async void LoadBPlayTranDtl() {
            GetBPlayTranDtlRp _BPlayRp = await __repository.GetBPlayTranDtl(CustWinLossData.wAgentCodeIn, CustWinLossData.wRefNoBPlay, 99999, 1);
            if (_BPlayRp != null && _BPlayRp.wLst.Count() > 0) {
                GetBPlayTranDtl_PLACEResult _tranDtl = _BPlayRp.wLst.FirstOrDefault();

                if (_tranDtl != null) {
                    BPlayRefNo = _tranDtl.wRefNo;
                    BPlayCapLimitAmt = (decimal)_tranDtl.wCapLimitAmt / Utils.AmtBase();

                    GetBPlayTranAgentRp _BPlayAgentRp = await __repository.GetBPlayTranAgent(_tranDtl.wAgentCodeIn, _tranDtl.wBPlayTranRID, 99999, 1);

                    if (_BPlayAgentRp != null && _BPlayAgentRp.wLst.Count() > 0) {
                        GetBPlayTranAgent_PLACEResult _tranAgent = _BPlayAgentRp.wLst.FirstOrDefault();
                        BPlayRatio = _BPlayAgentRp.wLst.Select(s => s.wRatio).FirstOrDefault();
                    }
                }
            }
        }

        private async void LoadCustWinLoss(long pRowID) {
            IsBusy = true;
            try {
                GetCustWinLossRp _rp = await __repository.GetCustWinLoss(pRowID, LoginInfo.wLineGrp, "", 99999, 1);

                if ((_rp.msg == "" || _rp.msg == "OK") && _rp.wRecordCount > 0) {
                    CustWinLossData = _rp.wLst.FirstOrDefault();
                    PreCustWinLossData = _rp.wLst.FirstOrDefault().CastWithPropertyNames<CheckSMSCustWinLossModel>();
                    //OrgCustWinLossData = _rp.wLst.FirstOrDefault();//.CastWithPropertyNames<CheckQuickTranCustWinLossModel>();
                    PrevStatus = CustWinLossData.wLastStatus ?? 'O';

                    StartUcDateVM.wDate = CustWinLossData.wStartTime;
                    StartUcDateVM.wTime = CustWinLossData.wStartTime;
                    EndUcDateVM.wDate = CustWinLossData.wEndTime;
                    EndUcDateVM.wTime = CustWinLossData.wEndTime;
                    // remove duplicate (營運) / # / * (previous 私營sign)
                    CapitalRemark = (string.IsNullOrEmpty(CustWinLossData.wCapitalRemark)) ? "" : CustWinLossData.wCapitalRemark.Replace(EXPO_PREFIX, string.Empty).Replace(__opPrefixStr, string.Empty).Replace("*", string.Empty) ?? "";
                    IpadCapitalRemark = (string.IsNullOrEmpty(CustWinLossData.wIpadCapitalRemark)) ? "" : CustWinLossData.wIpadCapitalRemark.Replace(EXPO_PREFIX, string.Empty).Replace(__opPrefixStr, string.Empty).Replace("*", string.Empty) ?? "";
                    //__capitalRemarkStr = CapitalRemark;
                    //CapitalRemark = __capitalRemarkStr;
                    LeaveRemark = CustWinLossData.wLeaveRemark ?? "";
                    IpadLeaveRemark = CustWinLossData.wIpadLeaveRemark ?? "";
                    IpadRemark = CustWinLossData.wIpadRemark ?? "";

                    //if (__capitalRemarkStr == string.Empty) __capitalRemarkStr = tbCapitalRemark.Text ?? "";
                    CapitalPrefix = (CustWinLossData.wOperateType == null) ? ""
                        : (CustWinLossData.wOperateType == "EXOP") ? EXPO_PREFIX
                        : (CustWinLossData.wOperateType == "OP") ? __opPrefixStr : "";

                    //if (string.IsNullOrEmpty(CustWinLossData.wRouteSessionID)) {
                    //    ShowConnectedRoute = false;
                    //    NotConnectedRoute = true;
                    //} else {
                    //    ShowConnectedRoute = true;
                    //    NotConnectedRoute = false;
                    //}

                    if (CustWinLossData.wSeatID != null)
                        SeatID = CustWinLossData.wSeatID.ToString();

                    GetCustWinLossRemarkRp _remarkRp = await __repository.GetCustWinLossRemark(CustWinLossData.RowID, 99999, 1);

                    bool _hasL = false;
                    bool _hasC = false;

                    if (_remarkRp.msg == "OK") {
                        foreach (GetCustWinLossRemarkResult _rec in _remarkRp.wLst) {
                            if (_rec.wRemarkType == "LEAVE") {
                                LeaveRemarkDataList.Add(_rec);
                                _hasL = true;
                            }

                            if (_rec.wRemarkType == "CAPITAL") {
                                CapitalRemarkDataLst.Add(_rec);
                                _hasC = true;
                            }
                        }
                    }

                    //GetSMSCustWinLossRemarkRp _smsRemarkRp = await __repository.GetSMSCustWinLossRemark(CustWinLossData.wLastRowID ?? CustWinLossData.RowID);

                    //if (_smsRemarkRp.msg == "OK") {
                    //    SMSPreRemarkDataList = new ObservableCollection<GetSMSCustWinLossRemarkResult>(_smsRemarkRp.wLst.ToList());
                    //}

                    UcCustomerVM.wIsEnabled = true;
                    if (_remarkRp.wLst.Any()) {
                        if (_remarkRp.wLst.Where(s => s.wDate != null).Count() > 0)
                            UcCustomerVM.wIsEnabled = false;
                    }

                    if (_hasC || (!_hasC && string.IsNullOrEmpty(CapitalRemark)))
                        AllowCapitalRemark = false;
                    if (_hasL || (!_hasL && string.IsNullOrEmpty(LeaveRemark)))
                        AllowLeaveRemark = false;
                    IsEnableFollow = true;

                    GetSMSCustWinLossTripRp _TripRp = await __repository.GetSMSCustWinLossTripAsync(new GetSMSCustWinLossTripRt {
                        pTableName = "eCustWinLossTran",
                        pTableRid = CustWinLossData.wLastRowID ?? CustWinLossData.RowID,
                        pSMSType = SMSTemplateType.SMS_MD_TRIP // Using SMS_MD_TRIP as pSMSType can make sure that both SMS_MD_TRIP and SMS_CUSTWINLOSS_GAMBLERS_TRIP_V2 can get data
                    });

                    if ((_TripRp.msg == "" || _TripRp.msg == "OK") && _TripRp.wLst.Count() > 0) {
                        CustWinLossTripLst = new ObservableCollection<GetSMSCustWinLossTripResult>(_TripRp.wLst.ToList());
                        TripDataList = new List<Share.Models.SMS.SMSWinLossTripModel>();

                        var _recWithMaxDT = CustWinLossTripLst.GroupBy(g => g.wRelateCustWLTranRID).Select(s => new { wRelateCustWLTranRID = s.Key, wEndTime = s.Max(g => g.wEndTime) }).ToList();

                        foreach (var _rec in _recWithMaxDT) {
                            foreach (var _wltx in CustWinLossTripLst) {
                                if (_wltx.wRelateCustWLTranRID == _rec.wRelateCustWLTranRID && _wltx.wEndTime == _rec.wEndTime
                                    && _wltx.RowID == (CustWinLossData.wLastRowID ?? CustWinLossData.RowID)) {
                                    TripDataList.Add(_wltx.CastWithPropertyNames<Share.Models.SMS.SMSWinLossTripModel>());
                                }
                            }
                        }

                        foreach (Share.Models.SMS.SMSWinLossTripModel data in TripDataList) {
                            GetSMSCustWinLossRemarkRp _smsRemarkTripRp = await __repository.GetSMSCustWinLossRemark(data.RowID ?? 0);
                            string newCapitalStr = "";
                            string newLeaveStr = "";
                            if (_smsRemarkTripRp.wLst != null) {
                                foreach (GetSMSCustWinLossRemarkResult custWinLossRemark in _smsRemarkTripRp.wLst.ToList()) {
                                    if (custWinLossRemark.wIsAddCapital == 'Y') {
                                        newCapitalStr += (string.IsNullOrEmpty(newCapitalStr) ? "" : " + ") + string.Format(ConstantString.STR_AMT_FORMAT_SMS, custWinLossRemark.wAmt) + ConventRemark(custWinLossRemark.wAmtType, custWinLossRemark.wRemarkType);
                                    } else if (custWinLossRemark.wRemarkType == "LEAVE") {
                                        newLeaveStr += (string.IsNullOrEmpty(newLeaveStr) ? "" : " + ") + ConventRemarkAction(custWinLossRemark.wAction) + string.Format(ConstantString.STR_AMT_FORMAT_SMS, custWinLossRemark.wAmt) + ConventRemark(custWinLossRemark.wAmtType, custWinLossRemark.wRemarkType);
                                    }
                                }
                            }
                            data.wCapitalRemark = newCapitalStr;
                            data.wLeaveRemark = newLeaveStr;
                        }
                    }

                } else {
                    CustWinLossData.wOccupiedTable = 'N';
                }

                if (__IsEnableSCMv3 == "Y") {//R#56132, OP#25532，[UI]如果SCMv3 flag on了，要改成手動輸入入場編號，不自動生成
                    //if ((CustWinLossData.RowID <= 0 && __telebetCompSetResult != null) || (CustWinLossData.RowID > 0 && !string.IsNullOrEmpty(CustWinLossData.wZoneCD))) {//SUNERP.dbo.TelebetCompSet有ZoneCd才需要獲取入場編號
                    //    IsEnableAdmissionID = true;
                    //}
                    ShowCreateLiveGameAdmission = false;
                } else {
                    //SUNERP.dbo.TelebetCompSet有ZoneCd才需要獲取入場編號
                    //if ((CustWinLossData.wAdmissionID ?? 0) == 0 && !string.IsNullOrEmpty(CustWinLossData.wZoneCD)) {
                    //    IsEnableCreateLiveGameAdmission = true;
                    //}
                    IsEnableAdmissionID = false;
                    ShowCreateLiveGameAdmission = true;
                }
            } catch (Exception ex) {
                throw ex;
            } finally {
                IsBusy = false;
            }
        }

        private async void LoadRelateIOUByRollTranNo(string pRollTranNo) {
            try {
                GetIOUByRollTranNo_PLACERp _rp = await __repository.GetIOUByRollTranNo_PLACE(pRollTranNo);

                if ((_rp.msg == "" || _rp.msg == "OK") && _rp.wRecordCount > 0) {
                    IOUDataList = new ObservableCollection<GetIOUByRollTranNo_PLACEResult>(_rp.wLst);
                }
            } catch (Exception ex) {
                throw ex;
            }
        }

        private void LoadFollowStaffData() {
            try {
                IsBusy = true;
                GetCustWinLossStaffRt _rt = new GetCustWinLossStaffRt();
                _rt.pCustWinLossTranRID = CustWinLossData.RowID;
                GetCustWinLossStaffRp _a = __repository.GetCustWinLossStaff(_rt);
                if (_a.msg == "OK") {
                    if (_a.wRecordCount > 0) {
                        FollowStaffLst = new ObservableCollection<GetCustWinLossStaffResult>(_a.wLst);
                    } else {
                        if (FollowStaffLst != null) {
                            FollowStaffLst.Clear();
                        }

                        //ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _a.msg);
                }
            } finally {
                IsBusy = false;
            }
        }

        public override void Run_ResetCommand() {
            base.Run_ResetCommand();
        }

        public override void Run_SearchCommand() {
            LoadData();
            base.Run_SearchCommand();
        }


        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            CustWinLossData.wGuid = __Guid;
            if (pParam.bActionType.HasFlag(ActionType.INSERT)) {
                CustWinLossData.wCompNo = LoginInfo.wCompNo;
                CustWinLossData.wCageCodeIn = LoginInfo.wCageCodeIn;
                CustWinLossData.wDate = LoginInfo.wPlaceDate ?? DateTime.UtcNow.AddHours(8).Date;
                CustWinLossData.wAgentCodeIn = __ucAgentVM.wAgentCodeIn;
                CustWinLossData.wCapitalRemark = CapitalPrefix + CapitalRemark;
                CustWinLossData.wLeaveRemark = LeaveRemark;
                CustWinLossData.wIpadCapitalRemark = CapitalPrefix + IpadCapitalRemark;
                CustWinLossData.wIpadLeaveRemark = IpadLeaveRemark;
                CustWinLossData.wIpadRemark = IpadRemark;

            } else if (pParam.bActionType.HasFlag(ActionType.UPDATE)) {
                CustWinLossData.wCapitalRemark = CapitalPrefix + CapitalRemark;
                CustWinLossData.wLeaveRemark = LeaveRemark;
                CustWinLossData.wIpadCapitalRemark = CapitalPrefix + IpadCapitalRemark;
                CustWinLossData.wIpadLeaveRemark = IpadLeaveRemark;
                CustWinLossData.wIpadRemark = IpadRemark;
            }

            if (CustWinLossData.wStartTime == CustWinLossData.wRealStartTime)
                CustWinLossData.wRealStartTime = __startUcDateVM.wDateTime; //__startUcDateVM.wDate;

            CustWinLossData.wStartTime = __startUcDateVM.wDateTime ?? null; //__startUcDateVM.wDate;
            CustWinLossData.wEndTime = __endUcDateVM.wDateTime ?? null; //__endUcDateVM.wDate;
                                                                        //CustWinLossData.wSeatID = int.Parse(SeatID);

            if (CustWinLossData.wCurrCode == null)
                CustWinLossData.wCurrCode = LoginInfo.wCurrCode;

            if (CustWinLossData.wStatus == 'O') {
                CustWinLossData.wEndTime = null;
                CustWinLossData.wRealEndTime = null;
            } else {
                CustWinLossData.wRealEndTime = CustWinLossData.wEndTime;
            }

            if ((pParam.bActionType.HasFlag(ActionType.INSERT) || CustWinLossData.wStatus == 'C') && !pParam.bActionType.HasFlag(ActionType.DELETE)) {
                //Views.Popup.PopupSMSPreview_MLang _popupSms = new Views.Popup.PopupSMSPreview_MLang();

                //_popupSms.DataContext = CustWinLossData;
                //_popupSms.SMSActionDt = DateTime.UtcNow.AddHours(8);
                //_popupSms.ucActionCode.BindingMode = ucActionCode.BindingMode;
                //_popupSms.ucActionCode.BindingActionCode = ucActionCode.BindingActionCode;
                //_popupSms.ucActionCode.BindingCardCode = ucActionCode.BindingCardCode;
                //_popupSms.Visibility = Visibility.Collapsed;
                //_popupSms.Closed += _popupSms_Closed;
                //if (_data.wStatus == "O") {
                //    _popupSms.setTemplateMode(AcsSMSTemplateType.SMS_CUSTWINLOSS_OPEN, _data.wUpdBy ?? -1);
                //}
                //else {
                //    _popupSms.setTemplateMode(AcsSMSTemplateType.SMS_CUSTWINLOSS_EXIT, _data.wUpdBy ?? -1);
                //}
                //_popupSms.Show();
            }

            char _spActionType = pParam.bActionType.HasFlag(ActionType.INSERT) ? 'I'
                : pParam.bActionType.HasFlag(ActionType.UPDATE) ? 'U'
                : pParam.bActionType.HasFlag(ActionType.DELETE) ? 'D'
                : '\0';

            if (_spActionType != '\0') {
                SetCustWinLossData(_spActionType);
            }

            if (pActionType == "COPY") {
                if (!string.IsNullOrEmpty(pParam.bMsg)) {
                    UpdateCustWinLossRemark_CopyAll(pParam.bMsg);
                }
            }

            if (pFunctionCd == "CRMBAR_SPECIAL_RIGHT") {
                if (pParam.bPageActionType.ToString() == "SHOWCRMRIGHTBAR") {
                    ShowPLCRightBar = true;
                } else if (pParam.bPageActionType.ToString() == "SHOWCRMTOPBAR") {
                    ShowPLCTopBar = true;
                }
                ReloadPlaceCustDtlHtml(__ucAgentVM.wAgentCodeIn);
            }
        }

        private async void SetCustWinLossData(char pSPActionType) {
            IsBusy = true;
            try {
                GetSMSCustWinLossRemarkRp _orgSmsRemarkRp = await __repository.GetSMSCustWinLossRemark(CustWinLossData.wLastRowID ?? CustWinLossData.RowID);

                if (_orgSmsRemarkRp.msg == "OK") {
                    SMSPreRemarkDataList = new ObservableCollection<GetSMSCustWinLossRemarkResult>(_orgSmsRemarkRp.wLst.ToList());
                }

                bool _isPotentialSMS = false;
                bool _isGamblersFollow = false;
                string IsSameFollower = SysInfo.GetLoginInfoSysParam("IS_SAME_PLACE_USER", "");
                string IsCheckFollower = SysInfo.GetLoginInfoSysParam("IS_CHECK_PLACE_FOLLOWER", "");
                string IsCalAgentTypeV2 = SysInfo.GetLoginInfoSysParam("IS_CAL_AGENTTYPE_V2", "");

                decimal _followAmtStart = 1000000;
                decimal _followAmtEnd = 3000000;

                decimal _potentialCapitalAmt = 3000000;
                string _potentialValue = SysInfo.GetLoginInfoSysParam("Potential_Capital_" + CustWinLossData.wCurrCode, "");
                if (!string.IsNullOrEmpty(_potentialValue)) {
                    decimal.TryParse(_potentialValue, out _potentialCapitalAmt);
                }
                decimal _followCapitalAmt = 1000000;
                string _followValue = SysInfo.GetLoginInfoSysParam("Follow_Capital_" + CustWinLossData.wCurrCode, "");
                if (!string.IsNullOrEmpty(_potentialValue)) {
                    decimal.TryParse(_followValue, out _followCapitalAmt);
                }

                if ((!string.IsNullOrEmpty(CustWinLossData.wOperateType) || CustWinLossData.wIsOperateTran == 'Y' ||
                        !string.IsNullOrEmpty(CustWinLossData.wRefNoBPlay) || CustWinLossData.wCurrCode == "CNY") && IsSameFollower == "Y") {
                    if (pSPActionType == 'U') {
                        if (__custWinLossStaffResult != null) {
                            if (__custWinLossStaffResult.wFollowBy != this.UpdateUserRid) {
                                ShowMessage(DialogType.Error, Lang.typePLACE_FOLLOWSTAFF_Core + Lang.txtError);
                                IsBusy = false;
                                return;
                            }
                        } else if (CustWinLossData.wUpdBy != this.UpdateUserRid) {
                            ShowMessage(DialogType.Error, Lang.typePLACE_FOLLOWSTAFF_Core + Lang.txtError);
                            IsBusy = false;
                            return;
                        }
                    }
                }
                //C=加彩  G=加彩跟進  P=加彩巨額  F=跟進    Y=巨額
                bool _isPreStatusAddCap = false;
                CustWinLossData.wUpdBy = this.UpdateUserRid;
                //CustWinLossData.wUpdDt = DateTime.UtcNow.AddHours(8);
                if (CustWinLossData.wIsShareGame != 'Y')
                    CustWinLossData.wIsShareGame = 'N';
                if (CustWinLossData.wIsGambleTableUp != 'Y')
                    CustWinLossData.wIsGambleTableUp = 'N';
                if (CustWinLossData.wPotentialSMS != 'Y' && CustWinLossData.wPotentialSMS != 'F' && CustWinLossData.wPotentialSMS != 'C' && CustWinLossData.wPotentialSMS != 'G' && CustWinLossData.wPotentialSMS != 'P')
                    CustWinLossData.wPotentialSMS = 'N';
                if (CustWinLossData.wShowSMSRemark != 'Y')
                    CustWinLossData.wShowSMSRemark = 'N';

                if (CustWinLossData.wPotentialSMS != 'Y' && CustWinLossData.wPotentialSMS != 'P') {
                    if (CustWinLossData.wIsShareGame == 'Y' || CustWinLossData.wIsGambleTableUp == 'Y' || (CapitalAmt * 10000) >= _potentialCapitalAmt || CustWinLossData.wOperateType == "EXOP") {
                        _isPotentialSMS = true;
                        if (CustWinLossData.wPotentialSMS == 'C' || CustWinLossData.wPotentialSMS == 'G') {
                            _isPreStatusAddCap = true;
                            CustWinLossData.wPotentialSMS = 'P';   //前加彩 轉 巨額
                        } else
                            CustWinLossData.wPotentialSMS = 'Y';  //直接 巨額
                    }
                }

                if (CustWinLossData.wPotentialSMS != 'Y' && CustWinLossData.wPotentialSMS != 'F' && CustWinLossData.wPotentialSMS != 'G' && CustWinLossData.wPotentialSMS != 'P') {
                    //if ((CustWinLossData.wCompLocation == null ? LoginInfo.wLocation : CustWinLossData.wCompLocation) == "macau" &&
                    //    (CustWinLossData.wCurrCode == "HKD" || CustWinLossData.wCurrCode == "CNY") &&
                    //    CapitalCashAmt * 10000 >= _followCapitalAmt && CapitalCashAmt * 10000 < _potentialCapitalAmt) {
                    if (CapitalCashAmt * 10000 >= _followCapitalAmt && CapitalCashAmt * 10000 < _potentialCapitalAmt) {
                        _isGamblersFollow = true;
                        if (CustWinLossData.wPotentialSMS == 'C')
                            CustWinLossData.wPotentialSMS = 'G';
                        else
                            CustWinLossData.wPotentialSMS = 'F';
                    }
                }

                CustWinLossData.wAgentNickName = UcAgentVM.wAgentNickName;
                // Prepare model to compare with Pre-edit
                PostCustWinLossData = CustWinLossData.CastWithPropertyNames<CheckSMSCustWinLossModel>();

                CurrCustWinLossData = CustWinLossData;//.CastWithPropertyNames<CheckQuickTranCustWinLossModel>();

                bool _isAddCapital = false;
                bool _isUpdateSMS = false;
                bool _isUpdateSMSTrip = false;
                bool _isSendTrip = false;

                GetCustWinLossDataDiff();

                if (PreCustWinLossData.wCapitalRemark == null)
                    PreCustWinLossData.wCapitalRemark = "";
                if (PostCustWinLossData.wCapitalRemark == null)
                    PostCustWinLossData.wCapitalRemark = "";

                string[] PreCapitalLst = PreCustWinLossData.wCapitalRemark.Split('+');
                string[] PostCapitalLst = PostCustWinLossData.wCapitalRemark.Split('+');

                if (pSPActionType != 'I' && PreCustWinLossData.wOpenSMSStatus != 'N') {
                    if (CapitalAmt > PreCapitalAmt) {
                        _isAddCapital = true;
                        if (CustWinLossData.wPotentialSMS == 'N')
                            CustWinLossData.wPotentialSMS = 'C';
                        else if (CustWinLossData.wPotentialSMS == 'F')
                            CustWinLossData.wPotentialSMS = 'G';
                        else if (CustWinLossData.wPotentialSMS == 'Y')
                            CustWinLossData.wPotentialSMS = 'P';
                    }
                }
                CustWinLossData.wOpenSMSStatus = 'Y';
                CustWinLossData.wPlayType = CustWinLossData.wPlayType ?? "";

                SetCustWinLossRp _rp = await __repository.SetCustWinLoss(CustWinLossData, pSPActionType);
                string _CapitalRemarkTraceID = Func.GenTraceID() + "CapitalRemark";
                string _LeaveRemarkTraceID = Func.GenTraceID() + "LeaveRemark";

                if (_rp.msg == "" || _rp.msg == "OK") {

                    if (_rp != null && _rp.wCustWinLossRowID > 0) {
                        if (__capitalRemarkChangeList.Count() > 0) {
                            __capitalRemarkChangeList.ForEach(e => e.wCustWinLossTranRID = _rp.wCustWinLossRowID);
                            wCapitalRemarkChange = true;

                            if (SaveCapitalRemarkChanges(__capitalRemarkChangeList.Where(s => s.wRemarkType == "CAPITAL").ToList(), _CapitalRemarkTraceID))
                                __capitalRemarkChangeList.Clear();
                        }

                        if (__leaveRemarkChangeList.Count() > 0) {
                            __leaveRemarkChangeList.ForEach(e => e.wCustWinLossTranRID = _rp.wCustWinLossRowID);
                            wLeaveRemarkChange = true;

                            if (SaveLeaveRemarkChanges(__leaveRemarkChangeList.Where(s => s.wRemarkType == "LEAVE").ToList(), _LeaveRemarkTraceID))
                                __leaveRemarkChangeList.Clear();
                        }
                    }

                    if (pSPActionType != 'I' && PreCustWinLossData.wOpenSMSStatus != 'N') {

                        //
                        GetSMSCustWinLossRemarkRp _smsRemarkRp = await __repository.GetSMSCustWinLossRemark(CustWinLossData.wLastRowID ?? CustWinLossData.RowID);

                        if (_smsRemarkRp.msg == "OK") {
                            SMSRemarkDataList = new ObservableCollection<GetSMSCustWinLossRemarkResult>(_smsRemarkRp.wLst.ToList());
                        }

                        //bool _isUpdateCapital = IsUpdateCapital();
                        var _PreCustWinLossRemarkLst = SMSPreRemarkDataList.ToList();
                        var _CustWinLossRemarkLst = SMSRemarkDataList.ToList();
                        int _PreRemarkCount = _PreCustWinLossRemarkLst.Where(s => s.wIsAddCapital == 'Y').Count();
                        int _CurRemarkCount = _CustWinLossRemarkLst.Where(s => s.wIsAddCapital == 'Y').Count();
                        bool _isOpenSMS = false;
                        bool _isUpdateCapital = false;

                        //if (CustWinLossData.wLastStatus == 'C' && CustWinLossData.wStatus == 'O')
                        //    _isUpdateSMSTrip = true;

                        smsStatusLog += "V1 _CurRemarkCount : " + _CurRemarkCount + " _PreRemarkCount : " + _PreRemarkCount + " CapitalAmt : " + CapitalAmt + " PreCapitalAmt : " + PreCapitalAmt;
                        smsStatusLog += " wLastStatus : " + CustWinLossData.wLastStatus + " wStatus : " + CustWinLossData.wStatus + " IsUpdateCapital : " + IsUpdateCapital();

                        //if (_CurRemarkCount == 1 && (CapitalAmt != PreCapitalAmt || _CurRemarkCount != _PreRemarkCount || (CustWinLossData.wLastStatus == 'C' && CustWinLossData.wStatus == 'O'))) {
                        if (_CurRemarkCount == 1 && CustWinLossData.wStatus == 'O' && IsUpdateCapital()) {
                            _isOpenSMS = true;
                            _isUpdateSMS = true;
                            _isUpdateSMSTrip = true;
                            _isAddCapital = false;
                        } else if (_CurRemarkCount != _PreRemarkCount || IsUpdateCapital() || (CustWinLossData.wLastStatus == 'C' && CustWinLossData.wStatus == 'O')) {
                            if (CapitalAmt == PreCapitalAmt || CapitalAmt < PreCapitalAmt || _CurRemarkCount <= _PreRemarkCount ||
                                (CustWinLossData.wLastStatus == 'C' && CustWinLossData.wStatus == 'O')) {
                                _isPreStatusAddCap = true;
                                _isUpdateSMS = true;
                                _isUpdateSMSTrip = true;
                                _isUpdateCapital = true;
                                _isAddCapital = false;
                            } else {
                                _isAddCapital = true;
                                _isUpdateCapital = true;
                            }
                        }

                        if (_isAddCapital) {
                            if (CustWinLossData.wPotentialSMS == 'N')
                                CustWinLossData.wPotentialSMS = 'C';
                            else if (CustWinLossData.wPotentialSMS == 'F')
                                CustWinLossData.wPotentialSMS = 'G';
                            else if (CustWinLossData.wPotentialSMS == 'Y')
                                CustWinLossData.wPotentialSMS = 'P';

                            if (_isUpdateCapital)
                                _isPreStatusAddCap = true;
                        }
                        if (_isOpenSMS) {
                            if (CustWinLossData.wPotentialSMS == 'C')
                                CustWinLossData.wPotentialSMS = 'N';
                            else if (CustWinLossData.wPotentialSMS == 'G')
                                CustWinLossData.wPotentialSMS = 'F';
                            else if (CustWinLossData.wPotentialSMS == 'P')
                                CustWinLossData.wPotentialSMS = 'Y';
                        }



                        smsStatusLog += " _isOpenSMS : " + _isOpenSMS;
                        smsStatusLog += " _isUpdateSMS : " + _isUpdateSMS;
                        smsStatusLog += " _isAddCapital : " + _isAddCapital;
                        smsStatusLog += " _isPreStatusAddCap : " + _isPreStatusAddCap;
                        smsStatusLog += " _isUpdateCapital : " + _isUpdateCapital;


                        //if (_isUpdateCapital && CapitalAmt > PreCapitalAmt) {
                        //    _isAddCapital = true;
                        //} else if ((_isUpdateCapital || IsUpdateOpen()) && ((CustWinLossData.RowID == CustWinLossData.wLastRowID ? CustWinLossData.wStatus : CustWinLossData.wLastStatus) != 'C' || PrevStatus != 'O')) {
                        //    _isUpdateSMS = true;
                        //    if (_isUpdateCapital && ((CustWinLossData.RowID == CustWinLossData.wLastRowID ? CustWinLossData.wStatus : CustWinLossData.wLastStatus) != 'C' || PrevStatus != 'O'))
                        //        _isUpdateSMSTrip = true;
                        //    if (CustWinLossData.wLastPotentialSMS == 'C' || CustWinLossData.wLastPotentialSMS == 'G' || CustWinLossData.wLastPotentialSMS == 'P')
                        //        _isPreStatusAddCap = true;
                        //}
                    }

                    string[] __compExcludeCompNo = __compExclude.Split(',').Select(x => x).ToArray();

                    if (PreCustWinLossData.wOpenSMSStatus == 'N' && pSPActionType != 'D')
                        pSPActionType = 'I';

                    if ((!string.IsNullOrEmpty(CustWinLossData.wOperateType) || CustWinLossData.wIsOperateTran == 'Y' ||
                        !string.IsNullOrEmpty(CustWinLossData.wRefNoBPlay) || CustWinLossData.wCurrCode == "CNY") && (IsCheckFollower == "Y" && !__compExcludeCompNo.Contains(CustWinLossData.wCompNo.ToString()))) {
                        if (/*__custWinLossStaffResult.wStatus != 'O' && */pSPActionType == 'I') {
                            CustWinLossData.RowID = _rp.wCustWinLossRowID;
                            IsBusy = false;
                            CreatePopup(typeof(FollowStaffView), "FOLLOWSTAFF", new ModelBase() { bData = CustWinLossData }, true, ActionType.INSERT);
                        }

                        if (CustWinLossData.wStatus == 'C') {
                            if (__custWinLossStaffResult != null) {
                                __custWinLossStaffResult.wStatus = 'C';
                                __custWinLossStaffResult.wEndDt = CustWinLossData.wEndTime;
                                SetFollowStaff();
                            }
                        }
                    }

                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                    if ((pSPActionType == 'I' || (CustWinLossData.RowID == CustWinLossData.wLastRowID ? CustWinLossData.wStatus : CustWinLossData.wLastStatus) == 'C' ||
                        (pSPActionType == 'U' && (_isPotentialSMS || _isGamblersFollow)) ||
                        (pSPActionType == 'U' && _isAddCapital) ||
                        (pSPActionType == 'U' && _isUpdateSMS))
                        && pSPActionType != 'D') {
                        string _diffStr = "";
                        string _diffStrTrip = "";
                        //更正SMS 所以要已離場/ 不是本次加彩 有轉為isPotentialSMS/ 有更正內容 
                        if (PrevStatus == 'C' || (pSPActionType == 'U' && _isPotentialSMS && !_isAddCapital) || (pSPActionType == 'U' && _isUpdateSMS)) {
                            //GetCustWinLossDataDiff();
                            if (IsUpdateDiffWithSMS_Trip() || (pSPActionType == 'U' && _isUpdateSMSTrip)) {
                                _diffStrTrip = await GetCustWinLossSMSDiff_Trip(_isPotentialSMS, _isUpdateSMSTrip);
                                _isSendTrip = true;
                            }
                            if (IsUpdateDiffWithSMS() || (pSPActionType == 'U' && _isPotentialSMS && !_isAddCapital) || (pSPActionType == 'U' && _isUpdateSMS)) {
                                _diffStr = await GetCustWinLossSMSDiff(_isPotentialSMS, _isUpdateSMS);
                                ProcessSMS(CustWinLossData, _rp.wCustWinLossRowID, pSPActionType, _diffStr, _isAddCapital, _isPreStatusAddCap, _isSendTrip, _diffStrTrip);
                            }
                        } else {
                            _isSendTrip = true;
                            //if (pSPActionType != 'U' || (pSPActionType == 'U' && IsUpdateDiffWithSMS())) //OP#9140, R#31577
                            ProcessSMS(CustWinLossData, _rp.wCustWinLossRowID, pSPActionType, _diffStr, _isAddCapital, _isPreStatusAddCap, _isSendTrip, _diffStrTrip);
                        }
                    }

                    if ((CustWinLossData.wStatus == 'C' || pSPActionType != 'D') && IsCalAgentTypeV2 == "Y")
                        //             UpdateAgentTypeRatio();
                        //   SetQuickTranRequest(pSPActionType);
                        Run_CloseCommand();
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rp.msg);
                }

                //if (pSPActionType == 'I' && __custWinLossStaffResult.wStatus == 'O') {
                //    SetFollowStaff(_rp.wCustWinLossRowID);
                //}
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private bool IsUpdateDiffWithSMS() {
            if (__custWinLossDiff.Where(m => m.IsDiff == true && m.Prop == "wLeaveRemark").Count() > 0) return true;
            if (__custWinLossDiff.Where(m => m.IsDiff == true && m.Prop == "wWinLoss").Count() > 0) return true;
            if (__custWinLossDiff.Where(m => m.IsDiff == true && m.Prop == "wCapitalRemark").Count() > 0) return true;
            if (__custWinLossDiff.Where(m => m.IsDiff == true && m.Prop == "wSMSRemark").Count() > 0) return true;
            if (__custWinLossDiff.Where(m => m.IsDiff == true && m.Prop == "wCustName").Count() > 0) return true;

            return false;
        }

        private bool IsUpdateDiffWithSMS_Trip() {
            if (__custWinLossDiff.Where(m => m.IsDiff == true && m.Prop == "wLeaveRemark").Count() > 0) return true;
            if (__custWinLossDiff.Where(m => m.IsDiff == true && m.Prop == "wWinLoss").Count() > 0) return true;
            if (__custWinLossDiff.Where(m => m.IsDiff == true && m.Prop == "wCapitalRemark").Count() > 0) return true;

            return false;
        }

        private bool IsUpdateCapital() {
            //if (__custWinLossDiff.Where(m => m.IsDiff == true && m.Prop == "wCapitalRemark").Count() > 0) return true;

            string wPreCapitalRemark = "";
            string wPostCapitalRemark = "";
            var _PreCustWinLossRemarkLst = SMSPreRemarkDataList.ToList();
            var _CustWinLossRemarkLst = SMSRemarkDataList.ToList();
            foreach (GetSMSCustWinLossRemarkResult custWinLossRemark in _PreCustWinLossRemarkLst.OrderBy(o => o.wAmtType).OrderBy(o => o.wAmt)) {
                if (custWinLossRemark.wIsAddCapital == 'Y') {
                    wPreCapitalRemark += (string.IsNullOrEmpty(wPreCapitalRemark) ? "" : " + ") + string.Format(ConstantString.STR_AMT_FORMAT_SMS, custWinLossRemark.wAmt) + ConventRemark(custWinLossRemark.wAmtType, custWinLossRemark.wRemarkType);
                }
            }

            foreach (GetSMSCustWinLossRemarkResult changeDate in _CustWinLossRemarkLst.OrderBy(o => o.wAmtType).OrderBy(o => o.wAmt)) {
                if (changeDate.wIsAddCapital == 'Y') {
                    wPostCapitalRemark += (string.IsNullOrEmpty(wPostCapitalRemark) ? "" : " + ") + string.Format(ConstantString.STR_AMT_FORMAT_SMS, changeDate.wAmt) + ConventRemark(changeDate.wAmtType, changeDate.wRemarkType);
                }
            }

            if (wPreCapitalRemark != wPostCapitalRemark) {
                return true;
            }
            return false;
        }

        private bool IsUpdateOpen() {
            if (__custWinLossDiff.Where(m => m.IsDiff == true && m.Prop == "wIsShareGame").Count() > 0) return true;
            if (__custWinLossDiff.Where(m => m.IsDiff == true && m.Prop == "wIsGambleTableUp").Count() > 0) return true;
            if (__custWinLossDiff.Where(m => m.IsDiff == true && m.Prop == "wGambleTableUpAmt").Count() > 0) return true;
            if (__custWinLossDiff.Where(m => m.IsDiff == true && m.Prop == "wCustName").Count() > 0) return true;
            return false;
        }

        private void GetCustWinLossDataDiff() {
            __custWinLossDiff = new List<VarianceModel>();
            PropertyInfo[] _type = PreCustWinLossData.GetType().GetProperties(BindingFlags.Instance | BindingFlags.NonPublic | BindingFlags.Public);

            foreach (var _prop in _type) {
                VarianceModel v = new VarianceModel();
                v.Prop = _prop.Name;
                v.valA = _prop.GetValue(PreCustWinLossData, null);
                v.valB = _prop.GetValue(PostCustWinLossData, null);

                // skip following prop
                if (v.Prop == "wUpdByCName" || v.Prop == "wUpdDt" || v.Prop == "wUsrId")
                    v.IsDiff = false;
                else
                    v.IsDiff = !Equals(v.valA, v.valB);

                __custWinLossDiff.Add(v);
            }
        }

        private async Task<string> GetCustWinLossSMSDiff(bool isPotentialSMS, bool isUpdateSMS) {
            var _returnStr = "";

            if ((__custWinLossDiff.Where(m => m.IsDiff == true).Count() > 0 || wCapitalRemarkChange) && (PrevStatus == 'C' || isPotentialSMS || isUpdateSMS)) {
                _returnStr += "----更正前內容----" + Environment.NewLine;

                var preUpdDt = GetOrgValueByProp("wUpdDt", false) as DateTime?;
                var preUpdByCName = GetOrgValueByProp("wUpdByCName", false) as string;
                var preUsrId = GetOrgValueByProp("wUsrId", false) as string;

                if (preUpdDt != null)
                    _returnStr += "修改時間: " + Func.ConvertDateFormat(((DateTime)preUpdDt), ConstantString.STR_DATEMINUTE, "Y") + Environment.NewLine;

                if (!string.IsNullOrEmpty(preUpdByCName)) {
                    bool _displayUserIdOnly = SysInfo.mSysTable.Where(m => m.wItemCode == "SMS_DISPLAYUSERIDONLY").Select(s => s.wValue).FirstOrDefault() == "Y";
                    string _displayName = _displayUserIdOnly == true ? preUsrId : (preUsrId + " " + preUpdByCName);

                    _returnStr += "經手人: " + _displayName + Environment.NewLine;
                }

                var wOperateType = GetOrgValueByProp("wOperateType") as string;
                if (__custWinLossDiff.Where(m => m.Prop == "wOperateType" && m.IsDiff == true).Any()) {
                    _returnStr += LoginInfo.wLineGrpCompCName;

                    if (!string.IsNullOrEmpty(wOperateType))
                        _returnStr += "[" + "<wtxt" + wOperateType + ">" + "]" + Environment.NewLine;
                    //else
                    //    _returnStr += Environment.NewLine;
                }

                var wAgentType = GetOrgValueByProp("wAgentType") as string;
                if (!string.IsNullOrEmpty(wAgentType))
                    _returnStr += "<wtxtAgentIdentity>" + "：" + "<wtxtCustAgentType_" + wAgentType + ">" + Environment.NewLine;
                //else
                //    _returnStr += "<wtxtAgentIdentity>" + "：" + Environment.NewLine;

                var wIsGambleTableUp = GetOrgValueByProp("wIsGambleTableUp") ?? '\0';
                var wIsShareGame = GetOrgValueByProp("wIsShareGame") ?? '\0';
                var wGambleTableUpAmt = GetOrgValueByProp("wGambleTableUpAmt", false) as decimal?;

                if ((char)wIsGambleTableUp != '\0' || (wGambleTableUpAmt ?? 0) != (CustWinLossData.wGambleTableUpAmt ?? 0) || (char)wIsShareGame != '\0' || wOperateType == "EXOP") {
                    wIsGambleTableUp = GetOrgValueByProp("wIsGambleTableUp", false) ?? '\0';
                    wIsShareGame = GetOrgValueByProp("wIsShareGame", false) ?? '\0';
                    wGambleTableUpAmt = (GetOrgValueByProp("wGambleTableUpAmt", false) as decimal?) ?? 0;
                    wOperateType = GetOrgValueByProp("wOperateType", false) as string;

                    _returnStr += "潛質 : "
                                + ((char)wIsShareGame == 'Y' ? "股東自賭" : "") + " "
                                 + ((char)wIsGambleTableUp == 'Y' ? "升紅" + formatHKGAmtWithString((decimal)wGambleTableUpAmt) : "") + " "
                                 + (wOperateType == "EXOP" ? "<wtxtEXOP>" : "")
                                 + Environment.NewLine;
                }

                var wCustName = GetOrgValueByProp("wCustName") as string;
                if (!string.IsNullOrEmpty(wCustName)) {
                    _returnStr += "客人名稱：" + wCustName + Environment.NewLine;
                }

                var wPlayType = GetOrgValueByProp("wPlayType") as string;
                if (!string.IsNullOrEmpty(wPlayType)) {
                    string _playTypeDesc = "";
                    if (string.IsNullOrEmpty(wPlayType)) {
                        _playTypeDesc = Lang.emptyString;
                    } else if (wPlayType == "LIVE") {
                        _playTypeDesc = Lang.global_txtLive;
                    } else if (wPlayType == "LIVE_RM") {
                        _playTypeDesc = Lang.global_txtLive + " (" + Lang.global_txtGunnerMachine + ")";
                    //} else if (wPlayType == "TEL") {
                    //    _playTypeDesc = Lang.global_txtTel;
                    //} else if (wPlayType == "TEL_RM") {
                    //    _playTypeDesc = Lang.global_txtTel + " (" + Lang.global_txtGunnerMachine + ")";
                    //} else if (wPlayType == "EASYBET") {
                    //    _playTypeDesc = Lang.global_txtEasyBet;
                    }

                    _returnStr += "投注方法：" + _playTypeDesc + Environment.NewLine;
                }

                var wStartTime = GetOrgValueByProp("wStartTime");
                if (wStartTime != null)
                    _returnStr += "開始時間：" + Func.ConvertDateFormat(((DateTime)wStartTime), ConstantString.STR_DATEMINUTE, "Y") + Environment.NewLine;

                var wCurrCode = GetOrgValueByProp("wCurrCode", false) as string;
                var wWinLoss = (GetOrgValueByProp("wWinLoss", false) as decimal?) ?? 0;

                var _custWinLossRelatedRp = await __repository.GetCustWinLossRelated(CustWinLossData.RowID);
                var _seq = _custWinLossRelatedRp.wLst.Count();

                if (PrevStatus == 'C') {
                    if (wCapitalRemarkChange || wLeaveRemarkChange) {
                        var _rtn = "";
                        string wCapitalRemark = "";
                        string wLeaveRemark = "";

                        var _CustWinLossRemarkLst = SMSPreRemarkDataList.ToList();

                        foreach (GetSMSCustWinLossRemarkResult custWinLossRemark in _CustWinLossRemarkLst) {
                            if (custWinLossRemark.wIsAddCapital == 'Y') {
                                wCapitalRemark += (string.IsNullOrEmpty(wCapitalRemark) ? "" : " + ") + string.Format(ConstantString.STR_AMT_FORMAT_SMS, custWinLossRemark.wAmt) + ConventRemark(custWinLossRemark.wAmtType, custWinLossRemark.wRemarkType);
                            } else if (custWinLossRemark.wRemarkType == "LEAVE") {
                                wLeaveRemark += (string.IsNullOrEmpty(wLeaveRemark) ? "" : " + ") + ConventRemarkAction(custWinLossRemark.wAction) + string.Format(ConstantString.STR_AMT_FORMAT_SMS, custWinLossRemark.wAmt) + ConventRemark(custWinLossRemark.wAmtType, custWinLossRemark.wRemarkType);
                            }
                        }

                        string _upDownDetail = "";
                        if (wWinLoss > 0)
                            _upDownDetail = "<wtxtWin>";
                        else if (wWinLoss == 0)
                            _upDownDetail = "<wtxtDraw>";
                        else
                            _upDownDetail = "<wtxtLoss>";

                        //_rtn = _rtn + "\r\n(" + _seq + "<wtxtSeqE>" + ") " + "<wtxtCapital>" + "：" + wCapitalRemark + (string.IsNullOrEmpty(wCapitalRemark) ? "" : " " + wCurrCode);
                        _rtn = _rtn + "\r\n<wtxtCapital>" + "：" + wCapitalRemark + (string.IsNullOrEmpty(wCapitalRemark) ? "" : " " + wCurrCode);
                        _rtn = _rtn + "\r\n" + "<wtxtExitTable>" + "：" + wLeaveRemark + (string.IsNullOrEmpty(wLeaveRemark) ? "" : " " + wCurrCode);
                        _rtn = _rtn + "\r\n" + "<wtxtWinLoss>" + "：" + _upDownDetail + Func.FormatAmtWithBillionString(Func.GetValueByBase(wWinLoss), "HKG", ConstantString.STR_AMT_FORMAT, 'Y').Replace("-", "") + " " + wCurrCode;

                        _returnStr += _rtn + Environment.NewLine;
                    }
                } else {
                    if (wCapitalRemarkChange) {
                        var _rtn = "";
                        string wCapitalRemark = "";

                        var _CustWinLossRemarkLst = SMSPreRemarkDataList.ToList();

                        foreach (GetSMSCustWinLossRemarkResult custWinLossRemark in _CustWinLossRemarkLst) {
                            if (custWinLossRemark.wIsAddCapital == 'Y') {
                                wCapitalRemark += (string.IsNullOrEmpty(wCapitalRemark) ? "" : " + ") + string.Format(ConstantString.STR_AMT_FORMAT_SMS, custWinLossRemark.wAmt) + ConventRemark(custWinLossRemark.wAmtType, custWinLossRemark.wRemarkType);
                            }
                        }

                        //_rtn = _rtn + "\r\n(" + _seq + "<wtxtSeqE>" + ") " + "<wtxtCapital>" + "：" + wCapitalRemark + (string.IsNullOrEmpty(wCapitalRemark) ? "" : " " + wCurrCode);
                        _rtn = _rtn + "\r\n<wtxtCapital>" + "：" + wCapitalRemark + (string.IsNullOrEmpty(wCapitalRemark) ? "" : " " + wCurrCode);
                        _returnStr += _rtn + Environment.NewLine;
                    }
                }

                if (PrevStatus == 'C') {
                    var wSMSRemark = GetOrgValueByProp("wSMSRemark") as string;
                    if (wSMSRemark != null)
                        _returnStr += "備註" + "：" + wSMSRemark + Environment.NewLine;

                    var wEndTime = GetOrgValueByProp("wEndTime");
                    if (wEndTime != null)
                        _returnStr += "<wtxtExitTime>：" + Func.ConvertDateFormat(((DateTime)wEndTime), ConstantString.STR_DATEMINUTE, "Y") + Environment.NewLine;

                    if (PostCustWinLossData.wStatus == 'O')
                        _returnStr += "<wtxtStatus>：<wtxtExit>" + Environment.NewLine;

                    if (wEndTime != null && wStartTime != null) {
                        wStartTime = GetOrgValueByProp("wStartTime", false);
                        wEndTime = GetOrgValueByProp("wEndTime", false);

                        _returnStr += "<wtxtStayTime> : " + (((DateTime)wEndTime) - ((DateTime)wStartTime)).TotalHours.ToString(ConstantString.STR_AMT_FORMAT_ONE) + Environment.NewLine;
                    }

                    var _preWinLoss = PreCustWinLossData.wWinLoss ?? 0;
                    var _postWinLoss = PostCustWinLossData.wWinLoss ?? 0;
                    var _winLossDiff = _postWinLoss - _preWinLoss;

                    if (_winLossDiff != 0 && _seq > 1) {
                        var _postTtlWinLoss = _custWinLossRelatedRp.wLst.Select(m => m.wWinLoss).Sum() ?? 0;
                        var _preTtlWinLoss = _postTtlWinLoss - _winLossDiff;

                        string _upDown = "";
                        if (_preTtlWinLoss > 0)
                            _upDown = "<wtxtWin>";
                        else if (_preTtlWinLoss == 0)
                            _upDown = "<wtxtDraw>";
                        else
                            _upDown = "<wtxtLoss>";

                        var _val = _upDown + Func.FormatAmtWithBillionString(Func.GetValueByBase(_preTtlWinLoss), "HKG", ConstantString.STR_AMT_FORMAT, 'Y').Replace("-", "");

                        _returnStr += "<wtxtTotExitTable>：" + _val + " " + wCurrCode + Environment.NewLine;
                    }

                    var wRollingAmt = GetOrgValueByProp("wRollingAmt") as decimal?;
                    if (wRollingAmt != null) {
                        _returnStr += "<wtxtRolling>：" + Func.FormatAmtWithBillionString(Func.GetValueByBase(wRollingAmt), "HKG", ConstantString.STR_AMT_FORMAT, 'Y') + wCurrCode + Environment.NewLine;
                    }
                }
            }

            return _returnStr;
        }

        private async Task<string> GetCustWinLossSMSDiff_Trip(bool isPotentialSMS, bool isUpdateSMSTrip) {
            var _returnStr = "";

            if ((__custWinLossDiff.Where(m => m.IsDiff == true).Count() > 0 || wCapitalRemarkChange) && (PrevStatus == 'C' || isUpdateSMSTrip)) {
                _returnStr += "----更正前內容----" + Environment.NewLine;

                var preUpdDt = GetOrgValueByProp("wUpdDt", false) as DateTime?;
                var preUpdByCName = GetOrgValueByProp("wUpdByCName", false) as string;
                var preUsrId = GetOrgValueByProp("wUsrId", false) as string;

                if (preUpdDt != null)
                    _returnStr += "修改時間: " + Func.ConvertDateFormat(((DateTime)preUpdDt), ConstantString.STR_DATEMINUTE, "Y") + Environment.NewLine;

                if (!string.IsNullOrEmpty(preUpdByCName)) {
                    bool _displayUserIdOnly = SysInfo.mSysTable.Where(m => m.wItemCode == "SMS_DISPLAYUSERIDONLY").Select(s => s.wValue).FirstOrDefault() == "Y";
                    string _displayName = _displayUserIdOnly == true ? preUsrId : (preUsrId + " " + preUpdByCName);

                    _returnStr += "經手人: " + _displayName + Environment.NewLine;
                }


                var wCurrCode = GetOrgValueByProp("wCurrCode", false) as string;
                var wWinLoss = (GetOrgValueByProp("wWinLoss", false) as decimal?) ?? 0;

                string _cap = "";
                string _leave = "";
                int _idx = 1;

                //List<ClientDetailModel> _currList = new List<ClientDetailModel>();
                ////_currList = TripDataList.Select(s => new ClientDetailModel { wCurrCode = s.wCurrCode, wCapitalRemark = string.Empty, wLeaveRemark = string.Empty }).Distinct().ToList();
                //_currList = TripDataList.GroupBy(g => g.wCurrCode).Select(s => new ClientDetailModel { wCurrCode = s.Key, wCapitalRemark = string.Empty, wLeaveRemark = string.Empty }).ToList();
                //foreach (var _curr in _currList) {
                //    _curr.wCapitalRemark = string.Join(" + ", TripDataList.Where(m => m.wCurrCode == _curr.wCurrCode).Select(s => s.wCapitalRemark).Where(m => !string.IsNullOrEmpty(m)).ToList());
                //    _curr.wLeaveRemark = string.Join(" + ", TripDataList.Where(m => m.wCurrCode == _curr.wCurrCode).Select(s => s.wLeaveRemark).Where(m => !string.IsNullOrEmpty(m)).ToList());
                //}

                //foreach (var _curr in _currList) {
                //    _cap = _cap + (string.IsNullOrEmpty(_curr.wCapitalRemark) ? "" : _curr.wCurrCode + " : " + _curr.wCapitalRemark + (_idx == _currList.Count ? "" : "\r\n"));
                //    _leave = _leave + (string.IsNullOrEmpty(_curr.wLeaveRemark) ? "" : _curr.wCurrCode + " : " + _curr.wLeaveRemark + (_idx == _currList.Count ? "" : "\r\n"));

                //    _idx++;
                //}
                decimal _ThisWinLoss = decimal.Zero;

                if (TripDataList != null) {
                    _cap = string.Join(" + ", TripDataList.Where(m => !string.IsNullOrEmpty(m.wCapitalRemark)).Select(s => s.wCapitalRemark));
                    _leave = string.Join(" + ", TripDataList.Where(m => !string.IsNullOrEmpty(m.wLeaveRemark)).Select(s => s.wLeaveRemark));
                    _ThisWinLoss = TripDataList.Select(s => s.wThisWinLoss).FirstOrDefault();
                }

                _cap += !string.IsNullOrEmpty(_cap) ? " " + CustWinLossData.wCurrCode : "";
                _leave += !string.IsNullOrEmpty(_leave) ? " " + CustWinLossData.wCurrCode : "";

                if (wCapitalRemarkChange || (wLeaveRemarkChange && PrevStatus == 'C')) {
                    var _rtn = "";

                    _rtn = "\r\n<wtxtCapital>" + "：" + _cap;

                    _returnStr += _rtn;
                }

                if (PrevStatus == 'C') {
                    if (wLeaveRemarkChange) {
                        var _rtn = "";

                        _rtn = "\r\n" + "<wtxtExitTable>" + "：" + _leave;

                        _returnStr += _rtn;
                    }

                    if (PostCustWinLossData.wStatus == 'O')
                        _returnStr += "\r\n" + "<wtxtStatus>：<wtxtExit>" + Environment.NewLine;
                }

                var _preWinLoss = PreCustWinLossData.wWinLoss ?? 0;
                var _postWinLoss = PostCustWinLossData.wWinLoss ?? 0;
                var _winLossDiff = _postWinLoss - _preWinLoss;

                if (_winLossDiff != 0) {
                    string _upDown = "";
                    if (_ThisWinLoss > 0)
                        _upDown = "<wtxtWin>";
                    else if (_ThisWinLoss == 0)
                        _upDown = "<wtxtDraw>";
                    else
                        _upDown = "<wtxtLoss>";

                    _returnStr += "\r\n" + "上下數：" + _upDown + Func.FormatAmtWithBillionString(Func.GetValueByBase(_ThisWinLoss), "HKG", ConstantString.STR_AMT_FORMAT, 'Y').Replace("-", "") + CustWinLossData.wCurrCode + Environment.NewLine;
                }

                /*
                if (PrevStatus == 'C') {
                    if (wCapitalRemarkChange || wLeaveRemarkChange) {
                        var _rtn = "";
                        string wCapitalRemark = "";
                        string wLeaveRemark = "";

                        var _CustWinLossRemarkLst = SMSPreRemarkDataList.ToList();

                        foreach (GetSMSCustWinLossRemarkResult custWinLossRemark in _CustWinLossRemarkLst) {
                            if (custWinLossRemark.wIsAddCapital == 'Y') {
                                wCapitalRemark += (string.IsNullOrEmpty(wCapitalRemark) ? "" : " + ") + string.Format(ConstantString.STR_AMT_FORMAT_SMS, custWinLossRemark.wAmt) + ConventRemark(custWinLossRemark.wAmtType, custWinLossRemark.wRemarkType);
                            } else if (custWinLossRemark.wRemarkType == "LEAVE") {
                                wLeaveRemark += (string.IsNullOrEmpty(wLeaveRemark) ? "" : " + ") + ConventRemarkAction(custWinLossRemark.wAction) + string.Format(ConstantString.STR_AMT_FORMAT_SMS, custWinLossRemark.wAmt) + ConventRemark(custWinLossRemark.wAmtType, custWinLossRemark.wRemarkType);
                            }
                        }

                        string _upDownDetail = "";
                        if (wWinLoss > 0)
                            _upDownDetail = "<wtxtWin>";
                        else if (wWinLoss == 0)
                            _upDownDetail = "<wtxtDraw>";
                        else
                            _upDownDetail = "<wtxtLoss>";

                        //_rtn = _rtn + "\r\n(" + _seq + "<wtxtSeqE>" + ") " + "<wtxtCapital>" + "：" + wCapitalRemark + (string.IsNullOrEmpty(wCapitalRemark) ? "" : " " + wCurrCode);
                        _rtn = _rtn + "\r\n<wtxtCapital>" + "：" + wCapitalRemark + (string.IsNullOrEmpty(wCapitalRemark) ? "" : " " + wCurrCode);
                        _rtn = _rtn + "\r\n" + "<wtxtExitTable>" + "：" + wLeaveRemark + (string.IsNullOrEmpty(wLeaveRemark) ? "" : " " + wCurrCode);
                        _rtn = _rtn + "\r\n" + "<wtxtWinLoss>" + "：" + _upDownDetail + Func.FormatAmtWithBillionString(Func.GetValueByBase(wWinLoss), "HKG", ConstantString.STR_AMT_FORMAT, 'Y').Replace("-", "") + " " + wCurrCode;

                        _returnStr += _rtn + Environment.NewLine;
                    }
                }

                if (PrevStatus == 'C') {
                    var _preWinLoss = PreCustWinLossData.wWinLoss ?? 0;
                    var _postWinLoss = PostCustWinLossData.wWinLoss ?? 0;
                    var _winLossDiff = _postWinLoss - _preWinLoss;

                    if (_winLossDiff != 0 && _seq > 1) {
                        var _postTtlWinLoss = _custWinLossRelatedRp.wLst.Select(m => m.wWinLoss).Sum() ?? 0;
                        var _preTtlWinLoss = _postTtlWinLoss - _winLossDiff;

                        string _upDown = "";
                        if (_preTtlWinLoss > 0)
                            _upDown = "<wtxtWin>";
                        else if (_preTtlWinLoss == 0)
                            _upDown = "<wtxtDraw>";
                        else
                            _upDown = "<wtxtLoss>";

                        var _val = _upDown + Func.FormatAmtWithBillionString(Func.GetValueByBase(_preTtlWinLoss), "HKG", ConstantString.STR_AMT_FORMAT, 'Y').Replace("-", "");

                        _returnStr += "<wtxtTotExitTable>：" + _val + " " + wCurrCode + Environment.NewLine;
                    }

                    var wRollingAmt = GetOrgValueByProp("wRollingAmt") as decimal?;
                    if (wRollingAmt != null) {
                        _returnStr += "<wtxtRolling>：" + Func.FormatAmtWithBillionString(Func.GetValueByBase(wRollingAmt), "HKG", ConstantString.STR_AMT_FORMAT, 'Y') + wCurrCode + Environment.NewLine;
                    }
                }*/
            }

            return _returnStr + Environment.NewLine;
        }

        //private void GetCustWinLossDataQuickTranDiff() {
        //    __custWinLossDiffQuickTran = new List<VarianceModel>();

        //    PropertyInfo[] _type = OrgCustWinLossData.GetType().GetProperties(BindingFlags.Instance | BindingFlags.NonPublic | BindingFlags.Public);

        //    foreach (var _prop in _type) {
        //        VarianceModel v = new VarianceModel();
        //        v.Prop = _prop.Name;
        //        v.valA = _prop.GetValue(OrgCustWinLossData, null);
        //        v.valB = _prop.GetValue(CurrCustWinLossData, null);

        //        // skip following prop
        //        if (v.Prop == "wUpdByCName" || v.Prop == "wUpdDt" || v.Prop == "wUsrId")
        //            v.IsDiff = false;
        //        else
        //            v.IsDiff = !Equals(v.valA, v.valB);

        //        __custWinLossDiffQuickTran.Add(v);
        //    }
        //}

        private object GetOrgValueByProp(string propName, bool isDiff = true) {
            if (isDiff == true) {
                return __custWinLossDiff.Where(m => m.Prop == propName && m.IsDiff == true).Select(v => v.valA).FirstOrDefault();
            } else {
                return __custWinLossDiff.Where(m => m.Prop == propName).Select(v => v.valA).FirstOrDefault();
            }
        }

        private async Task OnLoadPlaceShiftCut() {
            IsBusy = true;
            try {
                GetPlaceShiftRp _rp = await __repository.GetPlaceShift(LoginInfo.wCompNo, LoginInfo.wCageCodeIn, 99999, 1);

                if (_rp == null || _rp.wLst == null)
                    return;

                PlaceShiftCutDataList = new ObservableCollection<GetPlaceShiftResult>(_rp.wLst);

                //return PlaceShiftCutDataList;

            } finally {
                IsBusy = false;
            }
        }


        /// <summary>
        /// 20170727 Task #35629 RollsMary auto refresh
        /// </summary>
        private async void SetQuickTranRequest(char pSPActionType) {
            //if (pSPActionType != 'I') {
            //    GetCustWinLossDataQuickTranDiff();
            //}

            //if (__custWinLossDiffQuickTran != null && __custWinLossDiffQuickTran.Where(m => m.IsDiff == true).Count() <= 0 && __custWinLossStaffResult.wStatus != 'C') {
            //    return;
            //}

            try {
                //Task #35629 RollsMary auto refresh  改成save任何野都要refresh 20170821
                SetQuickTranRequestWithLoginUsrRt _rt = new SetQuickTranRequestWithLoginUsrRt() { pCompNo = LoginInfo.wCompNo, pUsrRIDLst = new long[] { this.UpdateUserRid ?? 0 }, bActionType = 'I', bMainCompNo = LoginInfo.wCompMainNo };
                SetQuickTranRequestWithLoginUsrRp _rp = await __repository.SetQuickTranRequestWithLoginUsrAsync(_rt);

                //if (pSPActionType == 'I' || __custWinLossStaffResult.wStatus == 'C' || (__custWinLossDiffQuickTran != null && __custWinLossDiffQuickTran.Where(m => m.IsDiff == true && (m.Prop == "wCustomerRid" || m.Prop == "wCustName" || m.Prop == "wCapitalAmt" || m.Prop == "wPlayType" || m.Prop == "wTableCodeIn" || m.Prop == "wSeatType" || m.Prop == "wSeatID")).Any())) {
                //    SetQuickTranRequestWithLoginUsrRt _rt = new SetQuickTranRequestWithLoginUsrRt() { pCompNo = LoginInfo.wCompNo, pUsrRIDLst = new long[] { this.UpdateUserRid ?? 0 }, bActionType = 'I', bMainCompNo = LoginInfo.wCompMainNo };
                //    SetQuickTranRequestWithLoginUsrRp _rp = await __repository.SetQuickTranRequestWithLoginUsrAsync(_rt);
                //}

            } finally {

            }
        }

        private string ConventRemark(string wAmtType, string remarkType) {
            string _amtType = "";
            //_amtType = (RemarkType == "CAPITAL")
            //        ? (Share.Global.OptionLst.CapitalRemarkTypeLst.Options.Where(w => w.Key == wAmtType).Select(s => s.Title).FirstOrDefault() ?? "")
            //        : (Share.Global.OptionLst.LeaveRemarkTypeLst.Options.Where(w => w.Key == wAmtType).Select(s => s.Title).FirstOrDefault() ?? "");

            _amtType = "<wtxtRemark_" + wAmtType + ">";
            return _amtType;
        }

        private string ConventRemarkAction(string actionType) {
            string _amtType = "";
            //_amtType = (RemarkType == "CAPITAL")
            //        ? (Share.Global.OptionLst.CapitalRemarkTypeLst.Options.Where(w => w.Key == wAmtType).Select(s => s.Title).FirstOrDefault() ?? "")
            //        : (Share.Global.OptionLst.LeaveRemarkTypeLst.Options.Where(w => w.Key == wAmtType).Select(s => s.Title).FirstOrDefault() ?? "");

            _amtType = "<wtxtRemarkAction_" + actionType + ">";
            return _amtType;
        }

        private string formatHKGAmtWithString(decimal pAmount) {
            if (pAmount >= 100000000) {
                return (pAmount / 100000000).ToString("#,##0.########") + " <wtxtOneHundM>";
            } else {
                return (pAmount / 10000).ToString("#,##0.####") + " <wtxtTenK>";
            }
        }

        private async void ProcessSMS(GetCustWinLoss_PLACEResult pCustWinLossData, long pCustWinLossRowID, char pAction, string pSmsDiff, bool pIsAddCapital, bool _isPreStatusAddCap,
            bool pIsSendTrip = false, string pSMSDiff_Trip = "") {
            try {
                //if (__rt != null) {
                //    long _tranRID = -1;
                //    if (long.TryParse(__rt.pRollTranNo, out _tranRID)) {
                //        List<SMSWinLossModel> _dataList = _dRp.wData.DataTableToList<SMSWinLossModel>();
                //        SMSWinLossModel _dataHeader = _dataList.FirstOrDefault();
                //        SMSWinLossModel _dataLatest = _dataList.OrderBy(o => o.wUpdDt).FirstOrDefault();

                //        _dataHeader.wLang = "zh-TW";
                //        _dataHeader.wCompName = "星際";
                //        _dataHeader.wCount = _dataList.Count();
                //        _dataHeader.wDataList = _dataList;
                //        _dataHeader.wLatestStatus = _dataLatest.wStatus;

                //        if (_dataList != null) {
                //            __SMSEbola.Data.Add("WinLossHeader", _dataHeader);
                //            __SMSEbola.Data.Add("WinLossLatest", _dataLatest);
                //        }
                if (pCustWinLossData.wAgentCodeIn != "9500027293") {
                    List<Share.Models.SMS.SetSMSModel> smsModelList = new List<Share.Models.SMS.SetSMSModel>();
                    Share.Models.SMS.SetSMSModel _smsModel = new Share.Models.SMS.SetSMSModel();
                    _smsModel.wAgentCodeIn = pCustWinLossData.wAgentCodeIn;
                    _smsModel.wCurrCode = pCustWinLossData.wCurrCode;
                    _smsModel.pRefNoBPlay = pCustWinLossData.wRefNoBPlay;
                    _smsModel.SMSType = SMSTemplateType.SMS_CUSTWINLOSS_OPEN;
                    _smsModel.MainCompNo = LoginInfo.wCompMainNo;
                    _smsModel.ActionType = pAction;
                    _smsModel.RowID = pCustWinLossRowID;
                    _smsModel.pUpdBy = base.UpdateUserRid ?? 0;
                    _smsModel.pRolling = CapitalAmt * 10000;
                    _smsModel.pPrevStatus = PrevStatus;
                    _smsModel.pIsAddCapital = pIsAddCapital;
                    _smsModel.pIsPreStatusAddCap = _isPreStatusAddCap;
                    _smsModel.pRemark = smsStatusLog;
                    //_smsModel.pSMSWinLossModel = pCustWinLossData.CastWithPropertyNames<SMSWinLossModel>();

                    _smsModel.pCustWinLossDiffStr = pSmsDiff;

                    smsModelList.Add(_smsModel);

                    //場面玩家行程SMS(R#43084,OP#15883)
                    bool _isEnbale_CustWinLoss_Gamblers_Trip = SysInfo.mSysTable.Where(m => m.wItemCode == "IS_ENABLE_CUSTWINLOSS_GAMBLERS_TRIP").Select(s => s.wValue).FirstOrDefault() == "Y";
                    if (_isEnbale_CustWinLoss_Gamblers_Trip) {
                        Share.Models.SMS.SetSMSModel _sms_GamblersModel = new Share.Models.SMS.SetSMSModel();
                        _sms_GamblersModel.wAgentCodeIn = pCustWinLossData.wAgentCodeIn;
                        _sms_GamblersModel.wCurrCode = pCustWinLossData.wCurrCode;
                        _sms_GamblersModel.pRefNoBPlay = pCustWinLossData.wRefNoBPlay;
                        _sms_GamblersModel.SMSType = SMSTemplateType.SMS_CUSTWINLOSS_GAMBLERS_TRIP;//場面玩家行程SMS(R#43084,OP#15883)
                        _sms_GamblersModel.MainCompNo = LoginInfo.wCompMainNo;
                        _sms_GamblersModel.ActionType = pAction;
                        _sms_GamblersModel.RowID = pCustWinLossRowID;
                        _sms_GamblersModel.pUpdBy = base.UpdateUserRid ?? 0;
                        _sms_GamblersModel.pRolling = CapitalAmt * 10000;
                        _sms_GamblersModel.pPrevStatus = PrevStatus;
                        _sms_GamblersModel.pIsAddCapital = pIsAddCapital;
                        _sms_GamblersModel.pIsPreStatusAddCap = _isPreStatusAddCap;
                        _sms_GamblersModel.pCustWinLossDiffStr = pSmsDiff;

                        smsModelList.Add(_sms_GamblersModel);
                    }

                    GetSMSCustWinLossTripRp _rp = await __repository.GetSMSCustWinLossTripAsync(new GetSMSCustWinLossTripRt {
                        pTableName = "eCustWinLossTran",
                        pTableRid = pCustWinLossRowID,
                        pSMSType = SMSTemplateType.SMS_CUSTWINLOSS_GAMBLERS_TRIP_V2
                    });

                    if ((_rp.msg == "" || _rp.msg == "OK") && _rp.wLst.Count() > 0 && pIsSendTrip) {

                        Share.Models.SMS.SetSMSModel _sms_GamblersV2Model = new Share.Models.SMS.SetSMSModel();
                        _sms_GamblersV2Model.wAgentCodeIn = pCustWinLossData.wAgentCodeIn;
                        _sms_GamblersV2Model.wCurrCode = pCustWinLossData.wCurrCode;
                        _sms_GamblersV2Model.pRefNoBPlay = pCustWinLossData.wRefNoBPlay;
                        _sms_GamblersV2Model.SMSType = SMSTemplateType.SMS_CUSTWINLOSS_GAMBLERS_TRIP_V2;
                        _sms_GamblersV2Model.MainCompNo = LoginInfo.wCompMainNo;
                        _sms_GamblersV2Model.ActionType = pAction;
                        _sms_GamblersV2Model.RowID = pCustWinLossRowID;
                        _sms_GamblersV2Model.pUpdBy = base.UpdateUserRid ?? 0;
                        _sms_GamblersV2Model.pRolling = CapitalAmt * 10000;
                        _sms_GamblersV2Model.pPrevStatus = PrevStatus;
                        _sms_GamblersV2Model.pIsAddCapital = pIsAddCapital;
                        _sms_GamblersV2Model.pIsPreStatusAddCap = _isPreStatusAddCap;
                        _sms_GamblersV2Model.pCustWinLossDiffStr = pSmsDiff;
                        _sms_GamblersV2Model.pTripTableName = "eCustWinLossTran";
                        _sms_GamblersV2Model.pCustWinLossDiffStr = pSMSDiff_Trip;

                        smsModelList.Add(_sms_GamblersV2Model);
                    }

                    // SMS_MD_TRIP
                    GetSMSCustWinLossTripRp _rp2 = await __repository.GetSMSCustWinLossTripAsync(new GetSMSCustWinLossTripRt {
                        pTableName = "eCustWinLossTran",
                        pTableRid = pCustWinLossRowID,
                        pSMSType = SMSTemplateType.SMS_MD_TRIP
                    });

                    if ((_rp2.msg == "" || _rp2.msg == "OK") && _rp2.wLst.Count() > 0 && pIsSendTrip) {

                        Share.Models.SMS.SetSMSModel _sms_GamblersV2Model = new Share.Models.SMS.SetSMSModel();
                        _sms_GamblersV2Model.wAgentCodeIn = pCustWinLossData.wAgentCodeIn;
                        _sms_GamblersV2Model.wCurrCode = pCustWinLossData.wCurrCode;
                        _sms_GamblersV2Model.pRefNoBPlay = pCustWinLossData.wRefNoBPlay;
                        _sms_GamblersV2Model.SMSType = SMSTemplateType.SMS_MD_TRIP;
                        _sms_GamblersV2Model.MainCompNo = LoginInfo.wCompMainNo;
                        _sms_GamblersV2Model.ActionType = pAction;
                        _sms_GamblersV2Model.RowID = pCustWinLossRowID;
                        _sms_GamblersV2Model.pUpdBy = base.UpdateUserRid ?? 0;
                        _sms_GamblersV2Model.pRolling = CapitalAmt * 10000;
                        _sms_GamblersV2Model.pPrevStatus = PrevStatus;
                        _sms_GamblersV2Model.pIsAddCapital = pIsAddCapital;
                        _sms_GamblersV2Model.pIsPreStatusAddCap = _isPreStatusAddCap;
                        _sms_GamblersV2Model.pCustWinLossDiffStr = pSmsDiff;
                        _sms_GamblersV2Model.pTripTableName = "eCustWinLossTran";
                        _sms_GamblersV2Model.pCustWinLossDiffStr = pSMSDiff_Trip;

                        smsModelList.Add(_sms_GamblersV2Model);
                    }

                    BaseSetSMS(smsModelList);
                }
                //    } else {
                //        ShowMessage(DialogType.Caution, Lang.global_txtAlready + Lang.global_txtSend + Lang.global_txtSMS + "\r\n" + Lang.global_txtRefNo + Lang.global_txtInvalid);
                //    }
                //}
            } finally {
            }
        }

        private async void UpdateAgentTypeRatio() {
            UpdateAgentTypeRatioRt _rt = new UpdateAgentTypeRatioRt() {
                pAgentCodeIn = CustWinLossData.wAgentCodeIn,
                pDate = CustWinLossData.wDate,
                pCompNo = CustWinLossData.wCompNo,
                bCageCodeIn = CustWinLossData.wCageCodeIn,
            };
            string _rtn = await __repository.UpdateAgentTypeRatioAsync(_rt);
            if (_rtn != "OK") {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn);
            }
        }

        private async void SetFollowStaff() {
            if (__custWinLossStaffResult != null) {
                SetCustWinLossStaffRt _rt = new SetCustWinLossStaffRt();
                _rt.pData = __custWinLossStaffResult;
                _rt.bActionType = 'U';
                _rt.bMainCompNo = LoginInfo.wCompMainNo;
                SetCustWinLossStaffRp _rtn = await __repository.SetCustWinLossStaff(_rt);
                if (_rtn.msg == "OK") {
                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                    base.Run_CloseCommand();
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn.msg);
                }
            }
        }

        #endregion public functions

        #region private functions

        private void OnSearchCustomerCommand(object pTextBox) {
            if (CustWinLossData == null)
                return;

            string _rollNum = (CustWinLossData.wRollTranNo == "-1") ? "" : CustWinLossData.wRollTranNo;

            if (!string.IsNullOrEmpty(CustWinLossData.wCustName))
                LoadCustomer(__ucAgentVM.wAgentCodeIn, _rollNum, CustWinLossData.wCustName);
        }

        private void OnOperateTypeChangedCommand() {
            string _prefix = "";

            _prefix = (CustWinLossData.wOperateType == null) ? ""
                : (CustWinLossData.wOperateType == "EXOP") ? EXPO_PREFIX
                : (CustWinLossData.wOperateType == "OP") ? __opPrefixStr : "";

            CapitalPrefix = _prefix;
        }

        private void OnNowCommand() {
            //__endUcDateVM.wDate = DateTime.UtcNow.AddHours(8);
            //__endUcDateVM.wTime = DateTime.UtcNow.AddHours(8);
        }

        private List<GetRemark_PLACEResult> __capitalRemarkChangeList = new List<GetRemark_PLACEResult>();
        private List<GetRemark_PLACEResult> __leaveRemarkChangeList = new List<GetRemark_PLACEResult>();
        private List<GetRemark_PLACEResult> __IpadCapitalRemarkChangeList = new List<GetRemark_PLACEResult>();
        private List<GetRemark_PLACEResult> __IpadLeaveRemarkChangeList = new List<GetRemark_PLACEResult>();
        private GetCustWinLossStaffResult __custWinLossStaffResult = new GetCustWinLossStaffResult();

        private async void OnCapitalRemarkCommand() {
            Messenger.Default.Register<PopupReturnMessage>(this, TypeKey + "_CAPITAL", m => {
                Messenger.Default.Unregister<PopupReturnMessage>(this, TypeKey + "_CAPITAL");
                if (m.pResult == PopupResultType.Success) {
                    if (m.pResultModel != null) {
                        CapitalRemark = m.pResultModel.bMsg;

                        if (m.pResultModel.bData is List<GetRemark_PLACEResult>)
                            __capitalRemarkChangeList = m.pResultModel.bData as List<GetRemark_PLACEResult>;
                    }
                }
            });

            // Task #38387 場面app修改ver3_場面管理->客人詳細 複製後,點擊需要重新load 20171018
            if (__capitalRemarkChangeList == null || __capitalRemarkChangeList.Count() == 0) {
                //IsBusy = true;
                //try {
                //    List<GetRemark_PLACEResult> _lst = new List<GetRemark_PLACEResult>();
                //    GetRemarkRp _rp = await __repository.GetRemarkAsync(CustWinLossData.RowID, "CAPITAL", string.Empty, 99999, 1);

                //    if (_rp != null && _rp.msg == "OK")
                //        _lst = _rp.wLst.ToList();

                //    __capitalRemarkChangeList = new List<GetRemark_PLACEResult>(_lst.OrderBy(o => o.wDate).OrderBy(o => o.wSeqNo));
                //} finally {
                //    IsBusy = false;
                //}
                LoadRemark("CAPITAL", string.Empty);
            }

            CreatePopup(typeof(PlaceRemarkView), TypeKey + "_CAPITAL", new RemarkDataModel() { pType = "CAPITAL", pInputType = string.Empty, pCustWinLossRID = CustWinLossData.RowID, bData = __capitalRemarkChangeList }, true, ActionType.EDIT, true);
        }

        private async void OnLeaveRemarkCommand() {
            Messenger.Default.Register<PopupReturnMessage>(this, TypeKey + "_LEAVE", m => {
                Messenger.Default.Unregister<PopupReturnMessage>(this, TypeKey + "_LEAVE");
                if (m.pResult == PopupResultType.Success) {
                    if (m.pResultModel != null) {
                        LeaveRemark = m.pResultModel.bMsg;

                        if (m.pResultModel.bData is List<GetRemark_PLACEResult>)
                            __leaveRemarkChangeList = m.pResultModel.bData as List<GetRemark_PLACEResult>;
                    }
                }
            });

            // Task #38387 場面app修改ver3_場面管理->客人詳細 複製後,點擊需要重新load 20171018
            if (__leaveRemarkChangeList == null || __leaveRemarkChangeList.Count() == 0) {
                //IsBusy = true;
                //try {
                //    List<GetRemark_PLACEResult> _lst = new List<GetRemark_PLACEResult>();
                //    GetRemarkRp _rp = await __repository.GetRemarkAsync(CustWinLossData.RowID, "LEAVE", string.Empty, 99999, 1);

                //    if (_rp != null && _rp.msg == "OK")
                //        _lst = _rp.wLst.ToList();

                //    __leaveRemarkChangeList = new List<GetRemark_PLACEResult>(_lst.OrderBy(o => o.wDate).OrderBy(o => o.wSeqNo));
                //} finally {
                //    IsBusy = false;
                //}
                LoadRemark("LEAVE", string.Empty);
            }

            CreatePopup(typeof(PlaceRemarkView), TypeKey + "_LEAVE", new RemarkDataModel() { pType = "LEAVE", pInputType = string.Empty, pCustWinLossRID = CustWinLossData.RowID, bData = __leaveRemarkChangeList }, true, ActionType.EDIT, true);
            //CreatePopup(typeof(PlaceRemarkView), TypeKey + "_LEAVE", new RemarkDataModel() { pType = "LEAVE", pCustWinLossRID = CustWinLossData.RowID }, true, ActionType.EDIT, true);
        }

        private void LoadRemark(string pRemarkType, string pInputType) {
            IsBusy = true;
            try {
                List<GetRemark_PLACEResult> _lst = new List<GetRemark_PLACEResult>();
                GetRemarkRp _rp = __repository.GetRemark(CustWinLossData.RowID, pRemarkType, pInputType, 99999, 1);

                if (_rp != null && _rp.msg == "OK")
                    _lst = _rp.wLst.ToList();
                if (string.IsNullOrEmpty(pInputType)) {
                    if (pRemarkType == "CAPITAL")
                        __capitalRemarkChangeList = new List<GetRemark_PLACEResult>(_lst.OrderBy(o => o.wDate).OrderBy(o => o.wSeqNo));
                    else
                        __leaveRemarkChangeList = new List<GetRemark_PLACEResult>(_lst.OrderBy(o => o.wDate).OrderBy(o => o.wSeqNo));
                } else if (pInputType == "IPAD") {
                    if (pRemarkType == "CAPITAL")
                        __IpadCapitalRemarkChangeList = new List<GetRemark_PLACEResult>(_lst.OrderBy(o => o.wDate).OrderBy(o => o.wSeqNo));
                    else
                        __IpadLeaveRemarkChangeList = new List<GetRemark_PLACEResult>(_lst.OrderBy(o => o.wDate).OrderBy(o => o.wSeqNo));
                }
            } finally {
                IsBusy = false;
            }
        }

        private async void OnIpadCapitalRemarkCommand() {
            //Messenger.Default.Register<PopupReturnMessage>(this, TypeKey + "_IPADCAPITAL", m => {
            //    Messenger.Default.Unregister<PopupReturnMessage>(this, TypeKey + "_IPADCAPITAL");
            //    if (m.pResult == PopupResultType.Success) {
            //        if (m.pResultModel != null) {
            //            IpadCapitalRemark = m.pResultModel.bMsg;

            //            //if (m.pResultModel.bData is List<GetRemark_PLACEResult>)
            //            //    __IpadCapitalRemarkChangeList = m.pResultModel.bData as List<GetRemark_PLACEResult>;
            //        }
            //    }
            //});

            if (__IpadCapitalRemarkChangeList == null || __IpadCapitalRemarkChangeList.Count() == 0) {
                //IsBusy = true;
                //try {
                //    List<GetRemark_PLACEResult> _lst = new List<GetRemark_PLACEResult>();
                //    GetRemarkRp _rp = await __repository.GetRemarkAsync(CustWinLossData.RowID, "CAPITAL", "IPAD", 99999, 1);

                //    if (_rp != null && _rp.msg == "OK")
                //        _lst = _rp.wLst.ToList();

                //    __IpadCapitalRemarkChangeList = new List<GetRemark_PLACEResult>(_lst.OrderBy(o => o.wDate).OrderBy(o => o.wSeqNo));

                //} finally {
                //    IsBusy = false;
                //}
                LoadRemark("CAPITAL", "IPAD");
            }

            CreatePopup(typeof(PlaceRemarkView), TypeKey + "_IPADCAPITAL", new RemarkDataModel() { pType = "CAPITAL", pInputType = "IPAD", pCustWinLossRID = CustWinLossData.RowID, bData = __IpadCapitalRemarkChangeList, pCapitalPrefix = CapitalPrefix }, true, ActionType.EDIT, true);
        }

        private async void OnIpadLeaveRemarkCommand() {
            //Messenger.Default.Register<PopupReturnMessage>(this, TypeKey + "_IPADLEAVE", m => {
            //    Messenger.Default.Unregister<PopupReturnMessage>(this, TypeKey + "_IPADLEAVE");
            //    if (m.pResult == PopupResultType.Success) {
            //        if (m.pResultModel != null) {
            //            IpadLeaveRemark = m.pResultModel.bMsg;

            //            //if (m.pResultModel.bData is List<GetRemark_PLACEResult>)
            //            //    __IpadLeaveRemarkChangeList = m.pResultModel.bData as List<GetRemark_PLACEResult>;
            //        }
            //    }
            //});

            if (__IpadLeaveRemarkChangeList == null || __IpadLeaveRemarkChangeList.Count() == 0) {
                //IsBusy = true;
                //try {
                //    List<GetRemark_PLACEResult> _lst = new List<GetRemark_PLACEResult>();
                //    GetRemarkRp _rp = await __repository.GetRemarkAsync(CustWinLossData.RowID, "LEAVE", "IPAD", 99999, 1);

                //    if (_rp != null && _rp.msg == "OK")
                //        _lst = _rp.wLst.ToList();

                //    __IpadLeaveRemarkChangeList = new List<GetRemark_PLACEResult>(_lst.OrderBy(o => o.wDate).OrderBy(o => o.wSeqNo));

                //} finally {
                //    IsBusy = false;
                //}
                LoadRemark("LEAVE", "IPAD");
            }

            CreatePopup(typeof(PlaceRemarkView), TypeKey + "_IPADLEAVE", new RemarkDataModel() { pType = "LEAVE", pInputType = "IPAD", pCustWinLossRID = CustWinLossData.RowID, pCapitalPrefix = CapitalPrefix, bData = __IpadLeaveRemarkChangeList }, true, ActionType.EDIT, true);
            //CreatePopup(typeof(PlaceRemarkView), TypeKey + "_IpadLeave", new RemarkDataModel() { pType = "IpadLeave", pCustWinLossRID = CustWinLossData.RowID }, true, ActionType.EDIT, true);
        }

        //private async void OnLeaveRemarkCommand() {
        //    Messenger.Default.Register<PopupReturnMessage>(this, TypeKey + "_LEAVE", m => {
        //        Messenger.Default.Unregister<PopupReturnMessage>(this, TypeKey + "_LEAVE");
        //        if (m.pResult == PopupResultType.Success) {
        //            if (m.pResultModel != null) {
        //                LeaveRemark = m.pResultModel.bMsg;

        //                if (m.pResultModel.bData is List<GetRemark_PLACEResult>)
        //                    __leaveRemarkChangeList = m.pResultModel.bData as List<GetRemark_PLACEResult>;
        //            }
        //        }
        //    });

        //    if (__leaveRemarkChangeList == null || __leaveRemarkChangeList.Count() == 0) {
        //        IsBusy = true;
        //        try {
        //            List<GetRemark_PLACEResult> _lst = new List<GetRemark_PLACEResult>();
        //            GetRemarkRp _rp = await __repository.GetRemark(CustWinLossData.RowID, "LEAVE", 99999, 1);

        //            if (_rp != null && _rp.msg == "OK")
        //                _lst = _rp.wLst.ToList();

        //            __leaveRemarkChangeList = new List<GetRemark_PLACEResult>(_lst.OrderBy(o => o.wDate).OrderBy(o => o.wSeqNo));
        //        }
        //        finally {
        //            IsBusy = false;
        //        }
        //    }

        //    CreatePopup(typeof(PlaceRemarkView), TypeKey + "_LEAVE", new RemarkDataModel() { pType = "LEAVE", pCustWinLossRID = CustWinLossData.RowID, bData = __leaveRemarkChangeList }, true, ActionType.EDIT, true);
        //}

        private void OnSaveCommand() {
            if (CustWinLossData != null) {
                if ((CustWinLossData.wStatus == 'C' && (CustWinLossData.wWinLoss == null || __endUcDateVM.wDate == null))
                    || string.IsNullOrEmpty(CustWinLossData.wCustName) || string.IsNullOrEmpty(CustWinLossData.wAgentStaffName) || CustWinLossData.wPlayType == null) {
                    ShowMessage(DialogType.Information, Lang.global_msgInfoInputMissing + " (" + Lang.wCustName + ", " + Lang.wAgentStaffName + ", " + Lang.global_txtBettingMethod
                    + (CustWinLossData.wStatus == 'C' ? ", " + Lang.global_txtWinLoss + ", " + Lang.global_btnNow : "") + ")");
                } else if (string.IsNullOrEmpty(__ucAgentVM.wAgentCodeIn)) {
                    ShowMessage(DialogType.Information, Lang.global_msgInfoAgentRequired);
                } else if (CustWinLossData.wAgentType == null) { // check when addnew
                    ShowMessage(DialogType.Information, Lang.global_msgInfoInputMissing + " (" + Lang.txtAgentType + ")");
                } else if (CustWinLossData.wCurrCode == null) { // check when addnew
                    ShowMessage(DialogType.Information, Lang.global_msgInfoInputMissing + " (" + Lang.global_txtCurrency + ")");
                } else if (CustWinLossData.wChipCode == null) { // check when addnew
                    ShowMessage(DialogType.Information, Lang.global_msgInfoInputMissing + " (" + Lang.global_txtChip + ")");
                } else {
                    if (CustWinLossData.RowID != 0) {
                        Check_ActionCodeProcess(ActionType.EDIT.ToString(), new ModelBase() { bData = null, bActionType = ActionType.UPDATE });
                    } else {
                        Check_ActionCodeProcess(ActionType.EDIT.ToString(), new ModelBase() { bData = null, bActionType = ActionType.INSERT });
                    }
                }
            }
        }

        private bool SaveCapitalRemarkChanges(List<GetRemark_PLACEResult> pChangeList, string pTraceID) {
            SetRemarkRp _rp = __repository.SetCapitalRemark(pChangeList, pTraceID);

            if (_rp.ErrCode != 0) {
                ShowMessage(DialogType.Error, Lang.global_txtInvalid + Lang.global_txtData + ":" + _rp.msg);
                return false;
            }

            return true;
        }

        private bool SaveLeaveRemarkChanges(List<GetRemark_PLACEResult> pChangeList, string pTraceID) {
            SetRemarkRp _rp = __repository.SetLeaveRemark(pChangeList, pTraceID);

            if (_rp.ErrCode != 0) {
                ShowMessage(DialogType.Error, Lang.global_txtInvalid + Lang.global_txtData + ":" + _rp.msg);
                return false;
            }

            return true;
        }

        private void OnCheckOutCommand() {
            //OnNowCommand();

            __custWinLossData.wStatus = 'C';
            __custWinLossData.wIpadStatus = 'C';
            //__endUcDateVM.wDate = __endUcDateVM.wTime = __custWinLossData.wEndTime = DateTime.UtcNow.AddHours(8);
            if (Before_SaveCommand())
                OnSaveCommand();
        }

        private void ExitPlace(object pRecord) {
            ActionType _at = ActionType.EDIT;
            Check_ActionCodeProcess(_at.ToString(), new ModelBase() { bData = pRecord, bActionType = _at });
        }

        private void SendSMS(object pRecord) {
            ActionType _at = ActionType.SMS;
            Check_ActionCodeProcess(_at.ToString(), new ModelBase() { bData = pRecord, bActionType = _at });
        }

        private void OnGetRollTranRollingCommand() {
            CustWinLossData.wRollingAmt = CustWinLossData.wRollTranRollingAmt;
            RaisePropertyChanged("wRollingAmt");
        }

        private void OnGetWinLossCommand() {
            decimal thisWinLoss = CalWinLoss();
            Amount10kConvertor _convertor = new Amount10kConvertor();
            decimal convertBackWinLoss = (decimal)_convertor.ConvertBack(thisWinLoss, null, null, null);
            CustWinLossData.wWinLoss = convertBackWinLoss;
            RaisePropertyChanged("wWinLoss");
        }

        private bool PopFollowStaff() {
            bool rtn = false;
            Messenger.Default.Register<PopupReturnMessage>(this, "FOLLOWSTAFF", m => {
                Messenger.Default.Unregister<PopupReturnMessage>(this, "FOLLOWSTAFF");
                if (m.pResult == PopupResultType.Success) {
                    if (m.pResultModel != null) {
                        if (m.pResultModel.bData is GetCustWinLossStaffResult)
                            __custWinLossStaffResult = m.pResultModel.bData as GetCustWinLossStaffResult;
                        rtn = true;
                    }
                }
            });

            CreatePopup(typeof(FollowStaffView), "FOLLOWSTAFF", new ModelBase() { bData = CustWinLossData }, true);
            //CreatePopup(typeof(PlaceRemarkView), TypeKey + "_CAPITAL", new RemarkDataModel() { pType = "CAPITAL", pCustWinLossRID = CustWinLossData.RowID, bData = __capitalRemarkChangeList }, true, ActionType.EDIT, true);

            return rtn;
        }

        private void OnFollowStaffCommand() {
            PopFollowStaff();
        }

        private async void OnCreateLiveGameAdmissionCommand() {
            if (CustWinLossData.RowID == 0) {
                ShowMessage(DialogType.Information, Lang.global_msgCustWinLossTranNotExists);
                return;
            }

            //if ((CustWinLossData.wAdmissionID ?? 0) > 0) {
            //    ShowMessage(DialogType.Information, Lang.global_msgAdmissionIDExists);
            //    return;
            //}

            IsBusy2 = true;
            try {
                CallCreateLiveGameAdmissionRt _rt = new CallCreateLiveGameAdmissionRt() {
                    pCustWinLossTranRID = CustWinLossData.RowID
                };
                CallCreateLiveGameAdmissionRp _rp = await __repository.CallCreateLiveGameAdmission(_rt);
                if (_rp.msg == "OK") {
                    if (_rp.wAdmissionID > 0) {
                        //CustWinLossData.wAdmissionID = _rp.wAdmissionID;
                        IsEnableCreateLiveGameAdmission = false;
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, _ex.Message);
            } finally {
                IsBusy2 = false;
            }
        }

        private bool CheckSeat() {
            if (CustWinLossData != null && CustWinLossData.wTableCodeIn > 0) {
                CheckCustWinLossSeatRt _rt = new CheckCustWinLossSeatRt();
                _rt.pTableCodeIn = CustWinLossData.wTableCodeIn.ToString();
                _rt.pSeatType = CustWinLossData.wSeatType;
                _rt.pSeatID = int.Parse(SeatID);
                _rt.pCustWinLossRowID = CustWinLossData.RowID;

                CheckCustWinLossSeatRp _rtn = __repository.CheckCustWinLossSeat(_rt);
                return _rtn.wIsCheck;
            }

            return true;
        }

        private bool IsAgentCodeHasValue() {
            return __ucAgentVM != null && __ucAgentVM.wAgentCodeIn != null;
        }

        private void RaisedCustDtlHtml() {
            RaisePropertyChanged("ShowPLCRightBar");
            RaisePropertyChanged("ShowPLCBar1");
            RaisePropertyChanged("ShowPLCTopBar");
            RaisePropertyChanged("ShowPLCBar2");
        }

        private void ReloadPlaceCustDtlHtml(string pAgentCodeIn) {
            string _rightBarURL = SysInfo.mSysTable.Where(x => x.wItemCode == "CRM_BAR_RIGHT_URL" && x.wType == "SYS").Select(s => s.wValue).FirstOrDefault() ?? "";
            if (!string.IsNullOrEmpty(_rightBarURL)) {
                _rightBarURL += "?agentCodeIn=" + pAgentCodeIn + SysInfo.mSysTable.Where(x => x.wItemCode == "CRM_BAR_URL_EXTRA" && x.wType == "SYS").Select(s => s.wValue).FirstOrDefault() ?? "";
                PLC_RightBarURL = _rightBarURL;
            }

            string _topBarURL = SysInfo.mSysTable.Where(x => x.wItemCode == "CRM_BAR_TOP_URL" && x.wType == "SYS").Select(s => s.wValue).FirstOrDefault() ?? "";
            if (!string.IsNullOrEmpty(_topBarURL)) {
                _topBarURL += "?agentCodeIn=" + pAgentCodeIn + SysInfo.mSysTable.Where(x => x.wItemCode == "CRM_BAR_URL_EXTRA" && x.wType == "SYS").Select(s => s.wValue).FirstOrDefault() ?? "";
                PLC_TopBarURL = _topBarURL;
            }
        }

        private void OnPopupReturnMessage(PopupReturnMessage message) {
            if (message != null && message.pFunctionCd == "PLACE_REMARK" && message.pResult == PopupResultType.Success) {
                if (message.pResultModel != null) {
                    string _remarkType = message.pResultModel.bFunctionCd;
                    string _remarkString = message.pResultModel.bMsg;
                    ReloadRemarkData(_remarkType, _remarkString);
                }
            }

        }

        private async void ReloadRemarkData(string remarkType, string remarkString) {
            IsBusy = true;
            try {
                List<GetRemark_PLACEResult> _lst = new List<GetRemark_PLACEResult>();
                GetRemarkRp _rp = await __repository.GetRemarkAsync(CustWinLossData.RowID, remarkType, string.Empty, 99999, 1);

                if (_rp != null && _rp.msg == "OK")
                    _lst = _rp.wLst.ToList();

                switch (remarkType) {
                    case "LEAVE":
                        __leaveRemarkChangeList = new List<GetRemark_PLACEResult>(_lst.OrderBy(o => o.wDate).OrderBy(o => o.wSeqNo));
                        LeaveRemark = remarkString;
                        break;
                    case "CAPITAL":
                        __capitalRemarkChangeList = new List<GetRemark_PLACEResult>(_lst.OrderBy(o => o.wDate).OrderBy(o => o.wSeqNo));
                        CapitalRemark = remarkString;
                        break;
                    default:
                        break;
                }

            } finally {
                IsBusy = false;
            }

        }

        private void OnIpadRemarkCopyCommand(string param) {
            //if (!string.IsNullOrEmpty(param)) {
            //    UpdateCustWinLossRemark_CopyAll(param);
            //}
            Check_ActionCodeProcess("COPY", new ModelBase() { bMsg = param });
        }

        private async void UpdateCustWinLossRemark_CopyAll(string remarkType) {

            try {
                IsBusy = true;
                UpdateCustWinLossRemark_CopyAllRt _rt = new UpdateCustWinLossRemark_CopyAllRt() { pCustWinLossTranRID = CustWinLossData.RowID, pRemarkType = remarkType, bMainCompNo = LoginInfo.wCompMainNo };
                SetBaseRp _rp = await __repository.UpdateCustWinLossRemark_CopyAll(_rt);

                if (_rp.msg == "OK") {
                    ShowMessage(DialogType.Information, Lang.Msg_SaveSuccess);
                    LoadCustWinLoss(CustWinLossData.RowID);
                    LoadRemark("LEAVE", string.Empty);
                    LoadRemark("CAPITAL", string.Empty);
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + ":" + _rp.msg);
                }
            } finally {
                IsBusy = false;

            }

        }
        #endregion private functions
    }

    public class ClientDetailModel {
        public string wCurrCode { get; set; }
        public string wCapitalRemark { get; set; }
        public string wLeaveRemark { get; set; }
    }
}
