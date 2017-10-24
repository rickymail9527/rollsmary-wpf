using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Base.ViewModel.UserControls.CRMBar;
using RollsMary.Place.PlaceService;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.ComponentModel;
using System.Linq;

namespace RollsMary.Place.ViewModel {
    public class PlaceCustDtlViewModelV2 : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {

            base.Cleanup();

            /*****一定要加***********************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PlaceCustDtlViewModelV2>(TypeKey);
            /************************************************/
        }

        #region private properties

        private Service.IPlaceRepository __repository;

        private const string EXPO_PREFIX = "#";
        private string __opPrefixStr = "(" + Lang.txtOperating + ")";

        private bool __crmBarV2_OnOff = true;

        #endregion

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.POP_CUSTOMERTRAVEL;

            base.Set_ViewModel();
        }

        public PlaceCustDtlViewModelV2(Service.IPlaceRepository pRepository) {
            __repository = pRepository;

            RightBarClickCommand = new RelayCommand(OnRightBarClickCommand);
            TopBarClickCommand = new RelayCommand(OnTopBarClickCommand);

        }

        #region commands

        public RelayCommand RightBarClickCommand { get; private set; }
        public RelayCommand TopBarClickCommand { get; private set; }

        #endregion

        #region getters and setters

        private string __AgentCodeIn;
        public string AgentCodeIn { get { return __AgentCodeIn; } set { Set(() => AgentCodeIn, ref __AgentCodeIn, value); } }

        private bool __showCRMBar = (LoginInfo.wLineGrp == "" ? true : false);
        public bool ShowCRMBar { get { return !string.IsNullOrEmpty(SysInfo.mSysTable.Where(x => x.wItemCode == "IS_CRM_BAR_V2" && x.wType == "SYS" && x.wValue == "Y").Select(s => s.wValue).FirstOrDefault() ?? "") && __showCRMBar == true; } }

        private bool __showCRMRightBar = (LoginInfo.wLineGrp == "" ? true : false);
        public bool ShowCRMRightBar { get { return ShowCRMBar && __showCRMRightBar; } set { Set(() => ShowCRMRightBar, ref __showCRMRightBar, value); } }

        private bool __showCRMTopBar = (LoginInfo.wLineGrp == "" ? true : false);
        public bool ShowCRMTopBar { get { return ShowCRMBar && __showCRMTopBar; } set { Set(() => ShowCRMTopBar, ref __showCRMTopBar, value); } }

        //CRM URL
        private bool __showCRMURLRightBar = (LoginInfo.wLineGrp == "" ? true : false);
        public bool ShowCRMURLRightBar { get { return ShowCRMURLBar && __showCRMURLRightBar; } set { Set(() => ShowCRMURLRightBar, ref __showCRMURLRightBar, value); } }

        private bool __showCRMURLTopBar = (LoginInfo.wLineGrp == "" ? true : false);
        public bool ShowCRMURLTopBar { get { return ShowCRMURLBar && __showCRMURLTopBar; } set { Set(() => ShowCRMURLTopBar, ref __showCRMURLTopBar, value); } }

        private bool __showCRMURLBar = (LoginInfo.wLineGrp == "" ? true : false);
        public bool ShowCRMURLBar { get { return !string.IsNullOrEmpty(SysInfo.mSysTable.Where(x => x.wItemCode == "CRM_BAR_SHOW_URL" && x.wType == "SYS" && x.wValue == "Y").Select(s => s.wValue).FirstOrDefault() ?? "") && __showCRMURLBar == true; } }


        private string __CRM_RightBarURL;

        public string CRM_RightBarURL {
            get { return __CRM_RightBarURL; }
            set { Set(() => CRM_RightBarURL, ref __CRM_RightBarURL, value); }
        }

        private string __CRM_TopBarURL;

        public string CRM_TopBarURL {
            get { return __CRM_TopBarURL; }
            set { Set(() => CRM_TopBarURL, ref __CRM_TopBarURL, value); }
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

        private UcCRMTopBarViewModel _UcCRMTopBarVM;

        public UcCRMTopBarViewModel UcCRMTopBarVM {
            get {
                if (_UcCRMTopBarVM == null && __crmBarV2_OnOff) {
                    _UcCRMTopBarVM = new UcCRMTopBarViewModel();
                }
                return _UcCRMTopBarVM;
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

        private bool __IsLoadedCRM = false;

        public bool IsLoadedCRM {
            get { return __IsLoadedCRM; }
            set { Set(() => IsLoadedCRM, ref __IsLoadedCRM, value); }
        }

        #region Customer Info
        private string _wAgentStaff;

        public string wAgentStaff {
            get { return _wAgentStaff; }
            set { Set(() => wAgentStaff, ref _wAgentStaff, value); }
        }

        private string _wBplayRefNo;

        public string wBplayRefNo {
            get { return _wBplayRefNo; }
            set { Set(() => wBplayRefNo, ref _wBplayRefNo, value); }
        }

        private string _wPercentageSign;

        public string wPercentageSign {
            get { return _wPercentageSign; }
            set { Set(() => wPercentageSign, ref _wPercentageSign, value); }
        }

        private string _wCapLimitAmt;

        public string wCapLimitAmt {
            get { return _wCapLimitAmt; }
            set { Set(() => wCapLimitAmt, ref _wCapLimitAmt, value); }
        }

        private string _wtVIPCard;

        public string wtVIPCard {
            get { return _wtVIPCard; }
            set { Set(() => wtVIPCard, ref _wtVIPCard, value); }
        }

        private string _wFollowStaff;

        public string wFollowStaff {
            get { return _wFollowStaff; }
            set { Set(() => wFollowStaff, ref _wFollowStaff, value); }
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

        private string __operateType = "";
        public string OperateType {
            get { return __operateType; }
            set { Set(() => OperateType, ref __operateType, value); }
        }

        private GetCustWinLoss_PLACEResult __custWinLossData;

        public GetCustWinLoss_PLACEResult CustWinLossData {
            get { return __custWinLossData; }
            set {
                Set(() => CustWinLossData, ref __custWinLossData, value);
                CustWinLossData.PropertyChanged -= CustWinLossData_PropertyChanged;
                CustWinLossData.PropertyChanged += CustWinLossData_PropertyChanged;

                if (value != null) {
                    RaisePropertyChanged("CustWinLossData");
                }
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

        private string __seatID;
        public string SeatID {
            get { return __seatID; }
            set {
                Set(() => SeatID, ref __seatID, value);

                if (!string.IsNullOrEmpty(__seatID))
                    CustWinLossData.wSeatID = int.Parse(__seatID);
            }
        }

        List<Option> __currCodeList = new List<Option>();
        public List<Option> CurrCodeList {
            get { return __currCodeList; }
            set { Set(() => CurrCodeList, ref __currCodeList, value); }
        }

        List<Option> __seatNumberList;
        public List<Option> SeatNumberList {
            get {
                __seatNumberList = new List<Option>();
                __seatNumberList.Add(new Option() { Key = "1", Title = "1" });
                __seatNumberList.Add(new Option() { Key = "2", Title = "2" });
                __seatNumberList.Add(new Option() { Key = "3", Title = "3" });
                __seatNumberList.Add(new Option() { Key = "4", Title = "4" });
                __seatNumberList.Add(new Option() { Key = "5", Title = "5" });
                __seatNumberList.Add(new Option() { Key = "6", Title = "6" });
                __seatNumberList.Add(new Option() { Key = "7", Title = "7" });
                __seatNumberList.Add(new Option() { Key = "8", Title = "8" });

                return __seatNumberList;
            }

            set { Set(() => SeatNumberList, ref __seatNumberList, value); }
        }

        private UcDateViewModel __UcDateVM_In = null;

        public UcDateViewModel UcDateVM_In {
            get {
                if (__UcDateVM_In == null) {
                    __UcDateVM_In = new UcDateViewModel();
                    __UcDateVM_In.IsShowDate = true;
                    __UcDateVM_In.IsShowTime = true;
                    __UcDateVM_In.IsShowYear = false;
                    __UcDateVM_In.IsShowYearMth = false;
                    __UcDateVM_In.IsShowDateText = false;
                    __UcDateVM_In.wDate = LoginInfo.wPlaceDate;
                    __UcDateVM_In.wTime = LoginInfo.wPlaceDate;
                }

                return __UcDateVM_In;
            }
        }

        private UcDateViewModel __UcDateVM_Out = null;

        public UcDateViewModel UcDateVM_Out {
            get {
                if (__UcDateVM_Out == null) {
                    __UcDateVM_Out = new UcDateViewModel();
                    __UcDateVM_Out.IsShowDate = true;
                    __UcDateVM_Out.IsShowTime = true;
                    __UcDateVM_Out.IsShowYear = false;
                    __UcDateVM_Out.IsShowYearMth = false;
                    __UcDateVM_Out.IsShowDateText = false;
                    __UcDateVM_Out.wDate = LoginInfo.wPlaceDate;
                }

                return __UcDateVM_Out;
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

        #endregion

        #endregion

        #region private functions
        private void OnRightBarClickCommand() {
            ShowCRMRightBar = !ShowCRMRightBar;
        }

        private void OnTopBarClickCommand() {
            ShowCRMTopBar = !ShowCRMTopBar;
        }

        private void OnRightURLBarClickCommand() {
            ShowCRMURLRightBar = !ShowCRMURLRightBar;
        }

        private void OnTopBarURLClickCommand() {
            ShowCRMURLTopBar = !ShowCRMURLTopBar;
        }

        private void ReloadAgentSummaryHtml() {

            string _rightBarURL = SysInfo.mSysTable.Where(x => x.wItemCode == "CRM_BAR_RIGHT_URL" && x.wType == "SYS").Select(s => s.wValue).FirstOrDefault() ?? "";
            if (!string.IsNullOrEmpty(_rightBarURL)) {
                _rightBarURL += "?agentCodeIn=" + AgentCodeIn + SysInfo.mSysTable.Where(x => x.wItemCode == "CRM_BAR_URL_EXTRA" && x.wType == "SYS").Select(s => s.wValue).FirstOrDefault() ?? "";
                CRM_RightBarURL = _rightBarURL;
            }

            string _topBarURL = SysInfo.mSysTable.Where(x => x.wItemCode == "CRM_BAR_TOP_URL" && x.wType == "SYS").Select(s => s.wValue).FirstOrDefault() ?? "";
            if (!string.IsNullOrEmpty(_topBarURL)) {
                _topBarURL += "?agentCodeIn=" + AgentCodeIn + SysInfo.mSysTable.Where(x => x.wItemCode == "CRM_BAR_URL_EXTRA" && x.wType == "SYS").Select(s => s.wValue).FirstOrDefault() ?? "";
                CRM_TopBarURL = _topBarURL;
            }
        }

        public override void Preload() {
            if (ParamIn.bData is GetCustWinLoss_PLACEResult) {
                CustWinLossData = ParamIn.bData as GetCustWinLoss_PLACEResult;
            }
            else if (ParamIn.bData is GetCustWinLossTranByCompResult) {
                CustWinLossData = ParamIn.bData.CastWithPropertyNames<GetCustWinLoss_PLACEResult>();
            }
            LoadCustomer();
            LoadData();
            base.Preload();
        }

        private void CustWinLossData_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wTableCodeIn":
                    if (CompTableDataList != null) {
                        if (__custWinLossData.wTableCodeIn == null) {
                            //大堂
                            GameCName = string.Empty;
                        }
                        else {
                            //其他
                            GetCompTableResult _rtn = CompTableDataList.Where(s => s.wTableCodeIn == __custWinLossData.wTableCodeIn).FirstOrDefault();
                            GameCName = _rtn.wGameCName ?? string.Empty;
                        }
                    }
                    break;
            }
        }

        private void LoadCustomer() {
            //Load Agent Identity
            //AgentCodeIn = GetAgentSummaryRt.pAgentCodeIn;
            ReloadAgentSummaryHtml();
            IsLoadedCRM = false;
            //IsLoadedSummary = false;
            //if (ShowAgentSummary) { LoadAgentSummary(); } else { LoadCRMDashboard(); }
            //Load Bar
            if (__crmBarV2_OnOff) {
                UcCRMTopBarVM.LoadAgentCRMBar("1000010180");
                UcCRMRightBarVM.LoadAgentCRMBar("1000010180");
            }
        }

        private async void LoadCustWinLoss(long pRowID) {
            IsBusy = true;
            try {
                GetCustWinLossRp _rp = await __repository.GetCustWinLoss(pRowID, LoginInfo.wLineGrp, "", 99999, 1);

                if ((_rp.msg == "" || _rp.msg == "OK") && _rp.wRecordCount > 0) {
                    CustWinLossData = _rp.wLst.FirstOrDefault();

                    UcDateVM_In.wDate = CustWinLossData.wStartTime;
                    UcDateVM_In.wTime = CustWinLossData.wStartTime;
                    UcDateVM_Out.wDate = CustWinLossData.wEndTime;
                    UcDateVM_Out.wTime = CustWinLossData.wEndTime;
                    // remove duplicate (營運) / # / * (previous 私營sign)
                    CapitalRemark = (string.IsNullOrEmpty(CustWinLossData.wCapitalRemark)) ? "" : CustWinLossData.wCapitalRemark.Replace(EXPO_PREFIX, string.Empty).Replace(__opPrefixStr, string.Empty).Replace("*", string.Empty) ?? "";
                    //__capitalRemarkStr = CapitalRemark;
                    //CapitalRemark = __capitalRemarkStr;
                    LeaveRemark = CustWinLossData.wLeaveRemark ?? "";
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
                }
                else {
                    CustWinLossData.wOccupiedTable = 'N';
                }
            }
            catch (Exception ex) {
                throw ex;
            }
            finally {
                IsBusy = false;
            }
        }


        private async void LoadData() {
            IsBusy = true;

            try {
                GetCompTableRp _compTableRp = await __repository.GetCompTable(LoginInfo.wCompNo, LoginInfo.wCageCodeIn, "O", 99999, 1);

                if (_compTableRp != null) {
                    CompTableDataList = new ObservableCollection<GetCompTableResult>(_compTableRp.wLst);
                }

                LoadCustWinLoss(CustWinLossData.RowID);

                UcDateVM_In.wDate = CustWinLossData.wStartTime;
                UcDateVM_In.wTime = CustWinLossData.wStartTime;
                UcDateVM_Out.wDate = CustWinLossData.wEndTime;
                UcDateVM_Out.wTime = CustWinLossData.wEndTime;
                if (CustWinLossData.wSeatID != null)
                    SeatID = CustWinLossData.wSeatID.ToString();

                string _currCodeAvailable = LoginInfo.wCurrCodeAvailable;
                if (LoginInfo.wCompLocationGrp == "mac01") {
                    _currCodeAvailable += ",HKD";
                    _currCodeAvailable += ",CNY";
                }
                else {
                    _currCodeAvailable += ",CNY"; // oversea, if R card, then 'RMB'
                    if (LoginInfo.wIsMultCurrCode != "Y") {
                    }
                }
                string[] _includeCurrCode = _currCodeAvailable.Split(",".ToCharArray(), StringSplitOptions.RemoveEmptyEntries);
                CurrCodeList = CurrCodeLst.Options.OrderBy(p => p.Title).Where(q => _includeCurrCode.Contains(q.Key)).Distinct().ToList();
            }
            catch (Exception ex) {
                ShowMessage(DialogType.Error, ex.Message);
            }
            finally {
                IsBusy = false;
            }
        }
        #endregion
    }
}
