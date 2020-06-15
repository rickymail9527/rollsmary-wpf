using CRM.Marketing.MarketingService;
using CRM.Marketing.Service;
using CRM.Share.Global.Constants;
using CRM.Share.Global.OptionLst;
using CRM.Share.ViewModel.UserControls;
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.ComponentModel;
using System.Linq;
using System.Windows;
using System.Windows.Input;

namespace CRM.Marketing.ViewModel {
    public class GiftDtlViewModel : ViewModelBase {
        public override void Cleanup() {
            //if (__ucCompanyVM != null) {
            //    __ucCompanyVM.Cleanup();
            //    __ucCompanyVM = null;
            //}
            if (__ucAgentVM != null) {
                __ucAgentVM.Cleanup();
                __ucAgentVM = null;
            }
            if (__ucDateVM != null) {
                __ucDateVM.Cleanup();
                __ucDateVM = null;
            }

            if (__ucTaskSheetLstViewModel != null) {
                __ucTaskSheetLstViewModel.Cleanup();
                __ucTaskSheetLstViewModel = null;
            }

            if (__giftResultData != null) {
                __giftResultData = null;
            }

            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<GiftDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        #region private properties
        private IMarketingRepository __repository;
        //#endregion private properties

        private GetGiftResult __giftResultData;
        private CRM.Share.ShareService.GetTaskSheetLst_BaseRt __taskSheetLstRt;
        private UcTaskSheetLstViewModel __ucTaskSheetLstViewModel;

        #endregion

        #region "getter / setter"
        /*
        private UcUserViewModel __ucUserVM;
        public UcUserViewModel UcUserVM {
            get {
                if (__ucUserVM == null) {
                    __ucUserVM = new UcUserViewModel();
                    __ucUserVM.PropertyChanged += __ucUserVM_PropertyChanged;
                }
                return __ucUserVM;
            }
        }*/

        /*
        private void __ucUserVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wUsrRid":
                    if (GiftResultData != null) {
                        GiftResultData.wReqStaffRid = __ucUserVM.wUsrRid ?? 0;
                    }
                    break;
                case "UsrDataIndex":
                    if (DepartmentLst != null) {
                        var _q = DepartmentLst.Where(q => q.Key == __ucUserVM.wDeptCd);
                        if (_q.Any()) {
                            GiftResultData.wReqDeptCd = __ucUserVM.wDeptCd;
                        }
                    }
                    break;
                default:
                    break;
            }
            if (e.PropertyName == "wUsrRid") {

            } else if (e.PropertyName == "UsrDataIndex") {

            }
        }
        */
        /* private UcCompanyViewModel __ucCompanyVM;

        public UcCompanyViewModel UcCompanyVM {
            get {
                if (__ucCompanyVM == null) {
                    __ucCompanyVM = new UcCompanyViewModel();
                    __ucCompanyVM.IsShowCurrCode = false;
                    __ucCompanyVM.IsShowLocation = false;
                    __ucCompanyVM.IsShowAllCompany = false;
                    __ucCompanyVM.wLocation = LoginInfo.wLocation;
                    __ucCompanyVM.wCompNo = LoginInfo.wCompNo;
                }
                return __ucCompanyVM;
            }
        }*/

        private ObservableCollection<Option> __serviceCountLst;

        public ObservableCollection<Option> ServiceCountLst {
            get { return this.__serviceCountLst; }
            set {
                Set(() => ServiceCountLst, ref __serviceCountLst, value);
            }
        }

        private string __selectedServiceCounter;

        public string selectedServiceCounter {
            get { return this.__selectedServiceCounter; }
            set {
                Set(() => selectedServiceCounter, ref __selectedServiceCounter, value);
            }
        }

        private Option __selectedServiceStrCounter;

        public Option SelectedServiceStrCounter {
            get {
                return __selectedServiceStrCounter;
            }
            set {
                Set(() => SelectedServiceStrCounter, ref __selectedServiceStrCounter, value);
                selectedServiceCounter = value != null ? value.Key : string.Empty;
            }
        }

        private bool __isServiceCounterEnable = true;

        public bool IsServiceCounterEnable {
            get { return this.__isServiceCounterEnable; }
            set {
                Set(() => IsServiceCounterEnable, ref __isServiceCounterEnable, value);
            }
        }
        private UcAgentViewModel __ucAgentVM;

        public UcAgentViewModel UcAgentVM {
            get {
                if (__ucAgentVM == null) {
                    __ucAgentVM = new UcAgentViewModel(this.FunctionCd) { wIsEnabled = true };
                    __ucAgentVM.IncludeTerminate = "I";
                }
                return __ucAgentVM;
            }
        }

        private UcDateViewModel __ucDateVM;
        public UcDateViewModel UcDateVM {
            get {
                //Load when using control
                if (__ucDateVM == null) {
                    __ucDateVM = new UcDateViewModel();
                    __ucDateVM.IsShowDate = true;
                }
                return __ucDateVM;
            }
        }

        private Option __selectedDeparture;
        public Option SelectedDeparture {
            get { return this.__selectedDeparture; }
            set {
                Set(() => SelectedDeparture, ref __selectedDeparture, value);
                if (GiftResultData != null) { GiftResultData.wReqDeptCd = value != null ? value.Key : string.Empty; }
            }
        }

        private Provider.EventCodeSuggestionProvider __eventCodeSuggestionProvider;
        public Provider.EventCodeSuggestionProvider EventCodeSuggestionProvider {
            get { return __eventCodeSuggestionProvider ?? (__eventCodeSuggestionProvider = new Provider.EventCodeSuggestionProvider()); }
        }
        private string __eventCodeText;
        public string EventCodeText {
            get { return __eventCodeText; }
            set { Set(() => EventCodeText, ref __eventCodeText, value); }
        }
        private List<Option> __eventCodeLst;
        public List<Option> EventCodeLst {
            get { return __eventCodeLst; }
            set { Set(() => EventCodeLst, ref __eventCodeLst, value); }
        }

        private Option __selectedEventCode;
        public Option SelectedEventCode {
            get { return __selectedEventCode; }
            set {
                Set(() => SelectedEventCode, ref __selectedEventCode, value);
            }
        }
        #endregion
        private ObservableCollection<Option> __GiftTypeLst;
        public ObservableCollection<Option> GiftTypeLst {
            get { return this.__GiftTypeLst; }
            set {
                Set(() => GiftTypeLst, ref __GiftTypeLst, value);
            }
        }

        private ObservableCollection<Option> __GiftSubTypeLst;
        public ObservableCollection<Option> GiftSubTypeLst {
            get { return __GiftSubTypeLst; }
            set {
                Set(() => GiftSubTypeLst, ref __GiftSubTypeLst, value);
            }
        }

        private ObservableCollection<Option> __giftReasonLst;
        public ObservableCollection<Option> GiftReasonLst {
            get { return this.__giftReasonLst; }
            set {
                Set(() => GiftReasonLst, ref __giftReasonLst, value);
            }
        }


        private bool __IsEnableReasonCd = true;
        public bool IsEnableReasonCd {
            get { return this.__IsEnableReasonCd; }
            set {
                Set(() => IsEnableReasonCd, ref __IsEnableReasonCd, value);
            }
        }

        private bool __isReceived;
        public bool IsReceived {
            get { return this.__isReceived; }
            set {
                Set(() => IsReceived, ref __isReceived, value);
            }
        }


        //public ObservableCollection<Option> DepartmentLst {
        //    get {
        //        return new ObservableCollection<Option>(RollsMary.Share.Global.OptionLst.DepartmentLst.OptionsForRealDept);
        //    }
        //}

        private GetUsers_ByDeptRp __mUsersLists;
        public GetUsers_ByDeptRp MUsersLists {
            get { return this.__mUsersLists; }
            set {
                Set(() => MUsersLists, ref __mUsersLists, value);
            }
        }

        private bool _isEnableMode = true;
        public bool IsEnableMode {
            get { return _isEnableMode; }
            set { Set(() => IsEnableMode, ref _isEnableMode, value); }
        }

        private bool __isUpdate;
        public bool IsUpdate {
            get { return this.__isUpdate; }
            set {
                Set(() => IsUpdate, ref __isUpdate, value);
            }
        }

        private string __comboText;
        public string ComboText {
            get {
                return __comboText;
            }
            set {
                Set(() => ComboText, ref __comboText, value);
                IsDirty = true;
            }
        }

        private string __cmbStaffText;
        public string cmbStaffText {
            get {
                return __cmbStaffText;
            }
            set {
                if (__cmbStaffText == value)
                    return;

                Set(() => cmbStaffText, ref __cmbStaffText, value);
                if (__tmpStaffLst != null) {
                    if (!string.IsNullOrEmpty(value))
                        StaffLst = __tmpStaffLst.Where(obj => obj.wCName.ToLower().Contains(value.ToLower())).ToList();
                    else
                        StaffLst = __tmpStaffLst.ToList();
                }

                if (!IsInitState) {
                    ComboText = value;
                }
                RaisePropertyChanged("ShowStaffDropDown");
            }
        }

        private List<Share.ShareService.GetUsers_ByDeptResult> __tmpStaffLst;
        private List<Share.ShareService.GetUsers_ByDeptResult> __staffLst;
        public List<Share.ShareService.GetUsers_ByDeptResult> StaffLst {
            get { return this.__staffLst; }
            set {
                Set(() => StaffLst, ref __staffLst, value);
                if (StaffLst != null)
                    System.Diagnostics.Debug.WriteLine("####StaffLst" + StaffLst.Count().ToString() + cmbStaffText);
            }
        }

        private string __wStaff;

        public string wStaff {
            get { return this.__wStaff; }
            set {
                Set(() => wStaff, ref __wStaff, value);
            }
        }

        private string __wStaffName;

        public string wStaffName {
            get { return this.__wStaffName; }
            set {
                Set(() => wStaffName, ref __wStaffName, value);
            }
        }
        private Share.ShareService.GetUsers_ByDeptResult __selectedStaff;

        public Share.ShareService.GetUsers_ByDeptResult SelectedStaff {
            get { return this.__selectedStaff; }
            set {
                Set(() => SelectedStaff, ref __selectedStaff, value);
                if (__selectedStaff != null) {
                    wStaffName = __selectedStaff.wCName;
                    wStaff = __selectedStaff.RowID.ToString();
                }
            }
        }

        private Option __selectedDepartment;

        public Option SelectedDepartment {
            get {
                return __selectedDepartment;
            }
            set {
                Set(() => SelectedDepartment, ref __selectedDepartment, value);
                wDepartment = value != null ? value.Key : string.Empty;
            }
        }

        private string __wDepartment;

        public string wDepartment {
            get { return this.__wDepartment; }
            set {
                if (__wDepartment == value)
                    return;

                Set(() => wDepartment, ref __wDepartment, value);
                if (!IsUpdate) {
                    if (!string.IsNullOrEmpty(__wDepartment)) {
                        var tempMUsersLists = CRM.Share.Global.OptionLst.UserLst.GetUsers_ByDept(__wDepartment, "ACTIVE", LoginInfo.wUsrSysLang); //__repository.GetUsers_ByDept(new GetUsers_ByDeptRt { pDept = __wDepartment, pStatus = "ACTIVE", bLangCd = LoginInfo.wUsrSysLang });
                        if (tempMUsersLists != null && tempMUsersLists.Count() > 0) {
                            StaffLst = tempMUsersLists;
                            __tmpStaffLst = StaffLst.Select(s => s).ToList();
                        }
                    } else {
                        StaffLst = new List<Share.ShareService.GetUsers_ByDeptResult>();
                        __tmpStaffLst = new List<Share.ShareService.GetUsers_ByDeptResult>();
                        wStaffName = string.Empty;
                        wStaff = string.Empty;
                    }
                }
                if (!string.IsNullOrEmpty(__wDepartment)) {
                    var pMUsersLists = CRM.Share.Global.OptionLst.UserLst.GetUsers_ByDept(__wDepartment, "ACTIVE", LoginInfo.wUsrSysLang); //__repository.GetUsers_ByDept(new GetUsers_ByDeptRt { pDept = __wDepartment, pStatus = "ACTIVE", bLangCd = LoginInfo.wUsrSysLang });
                    if (pMUsersLists != null && pMUsersLists.Count() > 0) {
                        StaffLst = pMUsersLists;
                        __tmpStaffLst = StaffLst.Select(s => s).ToList();
                    }
                }
            }
        }
        private string __serviceStrCounterName;
        public string ServiceStrCounterName {
            get { return this.__serviceStrCounterName; }
            set {
                Set(() => ServiceStrCounterName, ref __serviceStrCounterName, value);
            }
        }
        private string __departmentName;
        public string DepartmentName {
            get { return this.__departmentName; }
            set {
                Set(() => DepartmentName, ref __departmentName, value);
            }
        }
        private ObservableCollection<Option> __departmentLst;

        public ObservableCollection<Option> DepartmentLst {
            get { return this.__departmentLst; }
            set {
                Set(() => DepartmentLst, ref __departmentLst, value);
            }
        }

        private ICommand _getStaffCommand;

        public ICommand GetStaffCommand {
            get {
                if (_getStaffCommand == null) {
                    _getStaffCommand = new RelayCommand<object>((param) => OnGetStaffCommand((param as string)));
                }
                return _getStaffCommand;
            }
        }

        private Visibility __IsVisRefBookingInfo;
        public Visibility IsVisRefBookingInfo {
            get { return __IsVisRefBookingInfo; }
            set {
                Set(() => IsVisRefBookingInfo, ref __IsVisRefBookingInfo, value);
            }
        }
        private Visibility __IsVisRefInventoryInfo;
        public Visibility IsVisRefInventoryInfo {
            get { return __IsVisRefInventoryInfo; }
            set {
                Set(() => IsVisRefInventoryInfo, ref __IsVisRefInventoryInfo, value);
            }
        }

        public ObservableCollection<Option> StatusLst {
            get {
                var _q = from q in SysInfo.mCRMDBLookup
                         where q.wType == "COMMON_STATUS" && q.wStatus == 'A'
                         orderby q.wSeqNo
                         select new Option() {
                             Key = q.wCode,
                             Title = q.wTitle
                         };
                return new ObservableCollection<Option>(_q);
            }
        }

        public GetGiftResult GiftResultData {
            get {
                return __giftResultData;
            }
            set {
                Set(() => GiftResultData, ref __giftResultData, value);
                __giftResultData.PropertyChanged += __giftResultData_PropertyChanged;
            }
        }

        private void __giftResultData_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            if (e.PropertyName == "wType") {
                LoadGiftSubType();
            }
        }

        private ObservableCollection<MarketingService.GetDocumentByRefTable_MarketingResult> __DocumentLstResultData;
        public ObservableCollection<MarketingService.GetDocumentByRefTable_MarketingResult> DocumentLstResultData {
            get { return this.__DocumentLstResultData; }
            set {
                Set(() => DocumentLstResultData, ref __DocumentLstResultData, value);
            }
        }

        public CRM.Share.ShareService.GetTaskSheetLst_BaseRt TaskSheetLstRt {
            get { return __taskSheetLstRt ?? (__taskSheetLstRt = UcTaskSheetLstViewModel.TaskSheetLstRt); }
        }
        public UcTaskSheetLstViewModel UcTaskSheetLstViewModel {
            get {
                return __ucTaskSheetLstViewModel ?? (__ucTaskSheetLstViewModel = new UcTaskSheetLstViewModel());
            }
        }

        private UcDateViewModel _UcDateVMFrom;
        public UcDateViewModel UcDateVMFrom {
            get {
                //Load when using control
                if (_UcDateVMFrom == null) {
                    _UcDateVMFrom = new UcDateViewModel();
                    _UcDateVMFrom.IsShowDate = true;
                    _UcDateVMFrom.IsShowTime = true;
                    _UcDateVMFrom.IsShowDateText = false;
                }
                return _UcDateVMFrom;
            }
        }

        private UcDateViewModel _UcDateVMTo;
        public UcDateViewModel UcDateVMTo {
            get {
                //Load when using control
                if (_UcDateVMTo == null) {
                    _UcDateVMTo = new UcDateViewModel();
                    _UcDateVMTo.IsShowDate = true;
                    _UcDateVMTo.IsShowTime = true;
                    _UcDateVMTo.IsShowDateText = false;
                }
                return _UcDateVMTo;
            }
        }

        private Visibility __IsVisAddMode;
        public Visibility IsVisAddMode {
            get { return __IsVisAddMode; }
            set {
                Set(() => IsVisAddMode, ref __IsVisAddMode, value);
            }
        }

        private ICommand __newDocumentCmd;
        public ICommand AddDocumentCmd {
            get {
                if (__newDocumentCmd == null) {
                    __newDocumentCmd = new RelayCommand(() => NewDocumentDtl());
                }
                return __newDocumentCmd;
            }
        }

        private void NewDocumentDtl() {
            CreatePopup("CRM.Share.dll",
                                  "CRM.Share.View.Popup.PopupUploadFileView",
                                  "",
                                  new UploadFileModel() {
                                      wRefRID = GiftResultData.RowID.ToString(),
                                      wRefTable = "eGift",
                                      wType = "PHOTO",
                                      wCategory = "Customer",
                                      pShowType = FileType.PHOTO | FileType.PASSPORT | FileType.ID | FileType.VISA | FileType.APPLICATION | FileType.APPLICATION | FileType.SIGNATURE | FileType.DOC | FileType.ASSET | FileType.OTHER
                                  },
                                  true,
                                  ActionType.INSERT);
            LoadDocumentData();
        }

        private ICommand __editDocumentCmd;
        public ICommand EditDocumentCmd {
            get {
                if (__editDocumentCmd == null) {
                    __editDocumentCmd = new RelayCommand<object>((param) => EditDocumentData(param));
                }
                return __editDocumentCmd;
            }
        }

        private ICommand __deleteDocumentCmd;
        public ICommand DeleteDocumentCmd {
            get {
                if (__deleteDocumentCmd == null) {
                    __deleteDocumentCmd = new RelayCommand<object>((param) => DeleteDocumentData(param));
                }
                return __deleteDocumentCmd;
            }
        }

        public RelayCommand<object> PopupLinkCmd { get; private set; }

        private bool __isActive = true;
        public bool IsActive {
            get { return this.__isActive; }
            set {
                Set(() => IsActive, ref __isActive, value);
            }
        }
        private void EditDocumentData(object pRecord) {
            MarketingService.GetDocumentByRefTable_MarketingResult _rec = pRecord as MarketingService.GetDocumentByRefTable_MarketingResult;
            //ModelBase _param = new ModelBase() { bData = _rec, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.CRM_GIFTUSRDTL, bRowID = (pRecord as GetDocumentByRefTable_MarketingResult).RowID };

            UploadFileModel model = new UploadFileModel();
            model.wFile = _rec.wDocName + "." + _rec.wDocExt;
            model.wRefRID = _rec.wRefRID.ToString();
            model.wDesc = _rec.wDesc;
            model.wCategory = _rec.wCategory;
            model.RowID = _rec.RowID;
            model.wStatus = _rec.wStatus;
            model.wType = _rec.wType;
            model.wFileName = _rec.wDocName;
            model.wFileExt = _rec.wDocExt;
            model.wRefTable = _rec.wRefTable;
            model.pShowType = FileType.PHOTO | FileType.PASSPORT | FileType.ID | FileType.VISA | FileType.APPLICATION | FileType.APPLICATION | FileType.SIGNATURE | FileType.DOC | FileType.ASSET | FileType.OTHER;
            CreatePopup("CRM.Share.dll",
                       "CRM.Share.View.Popup.PopupUploadFileView",
                       "",
                       model,
                       true,
                       ActionType.EDIT);
            //CreatePopup(typeof(PopupUploadFileView), "", _param, true, _param.bActionType);
            LoadDocumentData();
        }

        private void DeleteDocumentData(object pRecord) {
            MarketingService.GetDocumentByRefTable_MarketingResult _rec = pRecord as MarketingService.GetDocumentByRefTable_MarketingResult;
            Check_ActionCodeProcess("DELETE", new ModelBase { bActionType = ActionType.DELETE, bRowID = _rec.RowID, bData = _rec }, ViewModelCode.POPUPUPLOADFILE);
        }

        private void PopupLinkInfo(string pRefTableName) {
            if (pRefTableName == "eBooking") {
                if (GiftResultData.wRefTableRid > 0 && !string.IsNullOrEmpty(GiftResultData.wSubType)) {
                    ModelBase _param = new ModelBase() { bRowID = GiftResultData.wRefTableRid, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.CRM_GIFTDTL };
                    switch (GiftResultData.wSubType) {
                        //私人飛機
                        case "0205":
                            CreatePopup("CRM.Booking.dll", "CRM.Booking.View.BookingPrivatePlaneDtlView", "", _param, true, ActionType.UPDATE, true, false);
                            break;
                        //其他禮物
                        case "0208":
                            CreatePopup("CRM.Booking.dll", "CRM.Booking.View.AdditionalExpensesInfoDtlView", "", _param, true, ActionType.UPDATE, true, false);
                            break;

                        //房間
                        case "0209":
                            // // 只需要傳eBookingRoom.RowID就可以打開房間訂單
                            // eGift.wRefTableRid關聯到eBooking.RowID，此處需要去獲取一下eBookingRoom.RowID
                            // 房間需要注意：續房（wAction=EX），eGift.wRefTableRid = eHotelChange.wBookingRid，其他，eGift.wRefTableRid = eBookingRoom.wBookingRid
                            var _rt = new GetRoomBookingRefNoForMarketingRt() { pBookingRid = GiftResultData.wRefTableRid, bIp = LoginInfo.wCurrentIp };
                            var _rp = __repository.GetRoomBookingRefNoForMarketing(_rt);
                            if (_rp != null && _rp.wLst != null && _rp.wLst.wBookingRoomRid > 0) {
                                _param.bRowID = _rp.wLst.wBookingRoomRid.Value;
                                CreatePopup("CRM.Booking.dll", "CRM.Booking.View.RoomBookingDtlView", "", _param, true, ActionType.UPDATE, true, false);
                            }
                            break;
                        //直升機票
                        case "0213":
                            CreatePopup("CRM.Booking.dll", "CRM.Booking.View.BookingHeliDtlView", "", _param, true, ActionType.UPDATE, true, false);
                            break;

                        //門票
                        case "0215":
                            CreatePopup("CRM.Booking.dll", "CRM.Booking.View.BookingShowTicketDtlView", "", _param, true, ActionType.UPDATE, true, false);
                            break;
                        //流動登機服務
                        case "0217":
                            CreatePopup("CRM.Booking.dll", "CRM.Booking.View.BookingCheckInDtlView", "", _param, true, ActionType.UPDATE, true, false);
                            break;

                        //船票
                        case "0223":
                            CreatePopup("CRM.Booking.dll", "CRM.Booking.View.BookingFerryDtlView", "", _param, true, ActionType.UPDATE, true, false);
                            break;

                        //機票
                        case "0228":
                            CreatePopup("CRM.Booking.dll", "CRM.Booking.View.BookingAirTicketDtlView", "", _param, true, ActionType.UPDATE, true, false);
                            break;

                        //旅遊套票
                        case "0235":
                            CreatePopup("CRM.Booking.dll", "CRM.Booking.View.BookingTravelPackageDtlView", "", _param, true, ActionType.UPDATE, true, false);
                            break;

                        //導遊服務
                        case "0236":
                            CreatePopup("CRM.Booking.dll", "CRM.Booking.View.TourGuideDtlView", "", _param, true, ActionType.UPDATE, true, false);
                            break;

                        //機場貴賓服務
                        case "0237":
                            CreatePopup("CRM.Booking.dll", "CRM.Booking.View.PickupServiceDtlView", "", _param, true, ActionType.UPDATE, true, false);
                            break;

                        //警察開路
                        case "0238":
                            CreatePopup("CRM.Booking.dll", "CRM.Booking.View.LeadingServiceDtlView", "", _param, true, ActionType.UPDATE, true, false);
                            break;

                        //簽證服務
                        case "0239":
                            CreatePopup("CRM.Booking.dll", "CRM.Booking.View.BookingVisaApplicationDtlView", "", _param, true, ActionType.UPDATE, true, false);
                            break;

                        default:
                            ShowMessage(DialogType.Caution, GiftResultData.wSubType + " " + Lang.global_msgInfoNotFound);
                            break;
                    }
                }
            } else if (pRefTableName == "eStockSales") {
                if (GiftResultData.wRefTableRid > 0) {
                    ModelBase _param = new ModelBase() { bRowID = GiftResultData.wRefTableRid, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.CRM_GIFTDTL };
                    CreatePopup("CRM.Inventory.dll", "CRM.Inventory.View.StockSalesDtlView", "", _param, true, ActionType.UPDATE, true, false);
                }
            }
        }
        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            OnDeleteData(pParam.bRowID);
        }

        private async void OnDeleteData(long pRowID) {

            IsBusy = true;
            try {
                List<GetDocumentByRowID_MarketingResult> agentDocLst = new List<GetDocumentByRowID_MarketingResult>();
                agentDocLst.Add(new GetDocumentByRowID_MarketingResult() {
                    RowID = pRowID,
                    wCageCodeIn = LoginInfo.wCageCodeIn,
                    wCompNo = LoginInfo.wCompNo,
                    wRefTable = "",
                    wRefRID = 0,//Convert.ToInt64(UcAgentVM.wAgentCodeIn),
                    wStatus = ' ',
                    wType = "",//FileType.DOC.ToString(),
                    wUpdDt = DateTime.UtcNow.AddHours(8),
                    wCategory = "",
                    wDesc = "",
                    wDocExt = "",
                    wDocName = "",
                    wUpdBy = base.UpdateUserRid ?? 0,
                    wSysRemark = LoginInfo.wCompNo.ToString()
                });

                CRM.Marketing.MarketingService.SetDocumentRp _rtn = new CRM.Marketing.MarketingService.SetDocumentRp();
                CRM.Marketing.MarketingService.SetDocumentRt rt = new CRM.Marketing.MarketingService.SetDocumentRt() {
                    bActionType = 'D',
                    pDocumentModel = agentDocLst.ToArray(),
                    bMainCompNo = LoginInfo.wCompMainNo,
                    bIp = LoginInfo.wCurrentIp
                };
                _rtn = await __repository.SetDocumentAsync(rt);

                if (_rtn.ErrCode == 0) {
                    ShowMessage(DialogType.Information, Lang.global_msgDelSuccess);
                    LoadDocumentData();
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgDelFail + "\n" + _rtn.msg);
                }
            } finally {
                IsBusy = false;
            }
        }

        private async void LoadDocumentData() {
            try {
                if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                    if ((ParamIn.bData as GetGiftLstResult) != null) {
                        MarketingService.GetDocumentByRefTableRt _rt = new MarketingService.GetDocumentByRefTableRt() {
                            pRefRID = (ParamIn.bData as GetGiftLstResult).RowID,
                            pRefTable = "eGift",
                            pType = "",
                            bPageSize = 99999,
                            bPageNum = 1,
                            bIp = LoginInfo.wCurrentIp
                        };
                        MarketingService.GetDocumentByRefTableRp _u = await __repository.GetDocumentByRefTableAsync(_rt);
                        if (_u.msg == "OK") {
                            if (_u.wRecordCount > 0) {

                                MarketingService.GetDocumentByRefTable_MarketingResult[] _lst = _u.pLst;
                                DocumentLstResultData = new ObservableCollection<MarketingService.GetDocumentByRefTable_MarketingResult>(_lst);
                            } else {
                                if (DocumentLstResultData != null)
                                    DocumentLstResultData.Clear();
                                //ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                            }
                        } else {
                            //ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                        }
                    }
                }

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }


        }
        public GiftDtlViewModel(IMarketingRepository pRepository) {
            __repository = pRepository;
            PopupLinkCmd = new RelayCommand<object>((param) => PopupLinkInfo(param as string));
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.CRM_GIFTDTL;
            ModuleTitle = TitleName = Lang.typeCRM_GIFTDTL_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            //Set_CommandEnable(CommandLst.ResetCommand, true);
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);
            //Set_CommandEnable(CommandLst.SaveCommand, true);
            GiftReasonLst = LookupLst.Get(CRMConstant.GiftReason);

            IsVisAddMode = IsVisRefBookingInfo = IsVisRefInventoryInfo = Visibility.Collapsed;
            IsEnableMode = true;
            LoadDepartment();
            LoadGiftType();
            this.EventCodeSuggestionProvider.LoadData();
            LoadEventCode();

            // List<Task> _taskList = new List<Task>();
            // _taskList.Add(Task.Factory.StartNew(() => LoadDropDownData()));

            if (ParamIn.bAgentCodeIn != null) {
                UcAgentVM.wAgentCodeIn = ParamIn.bAgentCodeIn;
                SelectedStaff = StaffLst.Where(q => q.RowID == LoginInfo.wUserRid).FirstOrDefault();
            }

            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                IsVisAddMode = Visibility.Visible;
                if (ParamIn.bRowID > 0) {
                    TaskSheetLstRt.pRelatedRid = ParamIn.bRowID;
                    TaskSheetLstRt.pRelatedType = "eGift";
                    LoadData(ParamIn.bRowID);
                    LoadDocumentData();
                }
            } else {
                IsVisAddMode = Visibility.Collapsed;
                IsReceived = false;
                GiftResultData = new GetGiftResult() {
                    wReqAgentCodeIn = string.Empty,
                    wDate = Utils.Now.Date,
                    wCompNo = LoginInfo.wCompNo,
                    wCurrCode = LoginInfo.wCurrCode,
                    wAmount = 0,
                    wCost = 0,
                    wStatus = 'A',
                    wRemark = string.Empty,
                    wBookingRefNo = string.Empty,
                    wRefTableName = string.Empty,
                    wRefTableRid = 0,
                    wOriActionType = string.Empty,
                    wRecipient = string.Empty,
                    wType = string.Empty,
                    wSubType = string.Empty,
                    wReasonCd = string.Empty,
                    wIsReceived = 'N'
                };
                IsEnableReasonCd = true;
                UcDateVM.wDate = DateTime.Now;

                if (SysInfo.mServiceCounter != null && SysInfo.mServiceCounter.Count > 0) {
                    if (LoginInfo.wServiceCounterRid > 0) {
                        ObservableCollection<Option> _strCounterList = new ObservableCollection<Option>();
                        mServiceCounterModel _rec = SysInfo.mServiceCounter.Where(s => s.RowID == LoginInfo.wServiceCounterRid).FirstOrDefault();
                        _strCounterList.Add(new Option { Title = _rec.wCode + " - " + _rec.wName, Key = _rec.RowID.ToString() });
                        SelectedServiceStrCounter = _strCounterList.FirstOrDefault();
                    }
                }
            }

            base.Preload();
        }

        #region Command

        //#region SaveCommand
        public override bool Before_SaveCommand() {
            //服務櫃檯
            if (SelectedServiceStrCounter == null) {
                Provider.ServiceCounterSuggestionProvider _serviceCounterLst = new Provider.ServiceCounterSuggestionProvider();
                if (!string.IsNullOrWhiteSpace(ServiceStrCounterName) && _serviceCounterLst.ServiceCounterList != null) {
                    if (_serviceCounterLst.ServiceCounterList.Where(obj => obj.Title == ServiceStrCounterName).ToList().Count == 0) {
                        ServiceStrCounterName = string.Empty;
                        ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.global_txtServiceCounter)));
                        return false;
                    } else {
                        SelectedServiceStrCounter = _serviceCounterLst.ServiceCounterList.Where(dl => dl.Title == ServiceStrCounterName).FirstOrDefault();
                    }
                } else if (!string.IsNullOrWhiteSpace(ServiceStrCounterName) && (_serviceCounterLst.ServiceCounterList == null)) {
                    ServiceStrCounterName = string.Empty;
                    ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.global_txtServiceCounter)));
                    return false;
                }
            }
            //部門
            if (SelectedDepartment == null) {
                if (!string.IsNullOrWhiteSpace(DepartmentName) && DepartmentLst != null && DepartmentLst.Count > 0) {
                    if (DepartmentLst.Where(obj => obj.Title == DepartmentName).ToList().Count == 0) {
                        DepartmentName = string.Empty;
                        ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.wDepartment)));
                        return false;
                    } else {
                        SelectedDepartment = DepartmentLst.Where(dl => dl.Title == DepartmentName).FirstOrDefault();
                    }
                } else if (!string.IsNullOrWhiteSpace(DepartmentName) && (DepartmentLst == null || DepartmentLst.Count == 0)) {
                    DepartmentName = string.Empty;
                    ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.wDepartment)));
                    return false;
                }
            }
            //活動代碼
            if (SelectedEventCode == null) {
                if (!string.IsNullOrWhiteSpace(EventCodeText) && EventCodeLst?.Count > 0) {
                    if (EventCodeLst.Count(obj => obj.Title == EventCodeText) == 0) {
                        EventCodeText = string.Empty;
                        ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.wEventCode)));
                        return false;
                    } else {
                        SelectedEventCode = EventCodeLst.FirstOrDefault(dl => dl.Title == EventCodeText);
                    }
                } else if (!string.IsNullOrWhiteSpace(EventCodeText) && (EventCodeLst == null || EventCodeLst.Count == 0)) {
                    EventCodeText = string.Empty;
                    ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.wEventCode)));
                    return false;
                }
            }
            if (string.IsNullOrEmpty(selectedServiceCounter)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.global_txtServiceCounter)));
                return false;
            } else if (UcAgentVM.AgentData == null) {
                ShowMessage(DialogType.Warning, Lang.global_msgInfoAgentNotFound);
                return false;
            } else if (String.IsNullOrEmpty(GiftResultData.wType)) {
                ShowMessage(DialogType.Warning, Lang.global_msgInfoInputMissing + ", " + Lang.wType);
                return false;
            } else if (SelectedDepartment == null || string.IsNullOrEmpty(SelectedDepartment.Key)) {
                ShowMessage(DialogType.Warning, Lang.global_msgInfoInputMissing + ", " + Lang.txtDepartment);
                return false;
            }
            return base.Before_SaveCommand();
        }


        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }

        public override bool Before_DelCommand() {
            return base.Before_DelCommand();
        }

        public override void Run_DelCommand() {
            DelData();
            base.Run_DelCommand();
        }

        private async void DelData() {
            try {

                SetGiftRt pRt = new SetGiftRt();
                GetGiftResult _data = Utils.CloneObject(GiftResultData) as GetGiftResult;
                _data.wDebitCounterRid = LoginInfo.wServiceCounterRid;
                pRt.bIp = LoginInfo.wCurrentIp;
                pRt.pLst = new GetGiftResult[] { _data };
                pRt.bActionType = Utils.ParseActionType(ActionType.DELETE);

                SetGiftRp _rp = await __repository.SetGiftAsync(pRt);

                if (!_rp.msg.Equals("OK")) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Gift Details", ParamIn.bActionType.ToString(), _rp.msg));

                } else {
                    if (_rp != null && _rp.wLst.Count() > 0) {
                        ParamIn.bActionType = ActionType.UPDATE;
                    }
                    ShowMessage(DialogType.Information, Lang.global_msgDelSuccess);
                    base.Run_CloseCommand(true);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Gift Details", ParamIn.bActionType.ToString(), ex.Message));

            }
        }

        private async void SaveData() {
            try {
                if (ParamIn.bActionType == ActionType.INSERT) {
                    GiftResultData.wCrtBy = base.UpdateUserRid ?? 0;
                    GiftResultData.wCrtDt = Utils.Now;
                }

                GiftResultData.wDate = UcDateVM.wDate.Value;
                GiftResultData.wReqAgentCodeIn = UcAgentVM.AgentData.wAgentCodeIn;

                GiftResultData.wDebitCounterRid = Func.ConvertStringToInt64(selectedServiceCounter);
                GiftResultData.wCompNo = SysInfo.mServiceCounter.Where(x => x.RowID == GiftResultData.wDebitCounterRid).FirstOrDefault().wRollexCompNo;

                // It would be pass to SP to handle
                GiftResultData.wCageCodeIn = "";

                GiftResultData.wReqDeptCd = SelectedDepartment.Key;
                GiftResultData.wEventCodeRid = SelectedEventCode != null ? Convert.ToInt64(SelectedEventCode.Key) : 0;
                GiftResultData.wReqStaffRid = SelectedStaff == null ? 0 : SelectedStaff.RowID;

                // GiftResultData.wCompNo = UcCompanyVM.wCompNo;
                //  GiftResultData.wCageCodeIn = UcCompanyVM.wCageCodeIn;

                GiftResultData.RecordState = Utils.ParseActionType(ParamIn.bActionType).ToString();
                GiftResultData.wUpdBy = base.UpdateUserRid ?? 0;
                GiftResultData.wUpdDt = Utils.Now;
                GiftResultData.wIsReceived = IsReceived ? 'Y' : 'N';


                SetGiftRt pRt = new SetGiftRt();
                pRt.pLst = new GetGiftResult[] { GiftResultData };
                pRt.bActionType = Utils.ParseActionType(ParamIn.bActionType);
                pRt.bMainCompNo = LoginInfo.wCompMainNo;
                pRt.bIp = LoginInfo.wCurrentIp;

                SetGiftRp _rp = await __repository.SetGiftAsync(pRt);

                if (!_rp.msg.Equals("OK")) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Gift Details", ParamIn.bActionType.ToString(), _rp.msg));

                } else {
                    if (_rp != null && _rp.wLst.Count() > 0) {
                        ParamIn.bActionType = ActionType.UPDATE;
                    }
                    ShowMessage(DialogType.Information, Lang.Msg_SaveSuccess);
                    IsVisAddMode = Visibility.Visible;
                    TaskSheetLstRt.pRelatedRid = (long)_rp.wLst[0].RowID;
                    TaskSheetLstRt.pRelatedType = "eGift";
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Gift Details", ParamIn.bActionType.ToString(), ex.Message));

            }


        }
        #endregion

        #region private Function
        private async void LoadData(long pRowID) {
            GetGiftRt _rt = new GetGiftRt {
                pRowID = pRowID,
                pLangCd = LoginInfo.wUsrSysLang
            };
            GetGiftRp _u = await __repository.GetGiftAsync(_rt);

            if (_u.msg == "OK") {
                GiftResultData = _u.wLst;
                //UcUserVM.SetUsrData(__giftResultData.wReqStaffRid);
                UcAgentVM.IncludeTerminate = "Y";
                UcAgentVM.wAgentCodeIn = GiftResultData.wReqAgentCodeIn;
                UcAgentVM.IncludeTerminate = string.Empty;
                // UcCompanyVM.wCompNo = GiftResultData.wCompNo;
                // UcCompanyVM.wCageCodeIn = GiftResultData.wCageCodeIn;
                UcDateVM.wDate = GiftResultData.wDate;

                IsReceived = GiftResultData.wIsReceived == 'Y' ? true : false;

                //if (DepartmentLst != null && DepartmentLst.Count > 0 && GiftResultData.wReqDeptCd != null) {
                //    SelectedDeparture = DepartmentLst.Where(obj => obj.Key == GiftResultData.wReqDeptCd).FirstOrDefault();
                //}

                if (SysInfo.mServiceCounter != null && SysInfo.mServiceCounter.Count > 0) {
                    ObservableCollection<Option> _strCounterList = new ObservableCollection<Option>();
                    if (SysInfo.mServiceCounter.Where(s => s.RowID == GiftResultData.wDebitCounterRid).Any() && GiftResultData.wDebitCounterRid > 0) {
                        mServiceCounterModel _rec = SysInfo.mServiceCounter.Where(s => s.RowID == GiftResultData.wDebitCounterRid).FirstOrDefault();
                        _strCounterList.Add(new Option { Title = _rec.wCode + " - " + _rec.wName, Key = _rec.RowID.ToString() });
                        SelectedServiceStrCounter = _strCounterList.FirstOrDefault();
                    }
                }

                SelectedDepartment = DepartmentLst.Where(q => q.Key == GiftResultData.wReqDeptCd).FirstOrDefault();


                SelectedStaff = StaffLst.Where(q => q.RowID == GiftResultData.wReqStaffRid).FirstOrDefault();



                if (GiftResultData?.wEventCodeRid > 0)
                    this.SelectedEventCode = this.EventCodeLst?.FirstOrDefault(item => item.Key == GiftResultData.wEventCodeRid.ToString());

                if (GiftResultData.wStatus == 'T') {
                    IsActive = false;
                }

                if (GiftResultData.wRefTableName == "eBooking") {
                    //if (GiftResultData.wSubType == "0209") {

                    IsVisRefBookingInfo = Visibility.Visible;
                    IsEnableMode = false;
                    IsEnableReasonCd = false;
                    //}
                } else if (GiftResultData.wRefTableName == "eStockSales") {
                    IsVisRefInventoryInfo = Visibility.Visible;
                    IsEnableMode = false;
                    IsEnableReasonCd = false;
                } else if (!string.IsNullOrEmpty(GiftResultData.wRefTableName)) {    //Other Transaction Case    
                    IsEnableMode = false;
                    IsEnableReasonCd = false;
                } else {
                    IsEnableReasonCd = true;
                }
                LoadGiftSubType();
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + Environment.NewLine + _u.msg);
            }

        }
        private void LoadGiftType() {
            IsBusy = true;
            try {
                ObservableCollection<Option> _giftTypeLst = new ObservableCollection<Option>();
                _giftTypeLst.Add(new Option { Title = string.Empty, Key = "" });
                if (SysInfo.mLookup != null && SysInfo.mCRMDBLookup.Count > 0) {
                    foreach (mCRMLookupModel result in SysInfo.mCRMDBLookup.Where(obj => obj.wType == "GIFT_TYPE").ToList())
                        _giftTypeLst.Add(new Option { Title = result.wTitle, Key = result.wCode.ToString() });
                }
                GiftTypeLst = _giftTypeLst;

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }

        }

        private void LoadGiftSubType() {
            string _selectedType = GiftResultData.wType ?? "";
            var _q = (from q in SysInfo.mCRMDBLookup
                      where q.wType == "GIFT_SUB_TYPE" && q.wStatus == 'A' && q.wParentCode == _selectedType
                      orderby q.wSeqNo
                      select new Option() {
                          Key = q.wCode,
                          Title = q.wTitle
                      });

            GiftSubTypeLst = new ObservableCollection<Option>(_q);
        }
        public void OnGetStaffCommand(string pInputStaff) {
        }

        private void LoadDepartment() {
            DepartmentLst = new ObservableCollection<Option>(RollsMary.Share.Global.OptionLst.DepartmentLst.OptionsForRealDeptWithCode);

            // Do not show the first element by default.
            if (DepartmentLst.Count > 0) {
                if (DepartmentLst.Where(w => w.Key == LoginInfo.wDept).Any())
                    SelectedDepartment = DepartmentLst.Where(w => w.Key == LoginInfo.wDept).FirstOrDefault();
                else
                    SelectedDepartment = DepartmentLst[0];
            }
        }
        private void LoadEventCode() {
            var _eventCodeLst = new List<Option>() { new Option { Title = string.Empty, Key = " " } };
            var _rt = new GetEventCodeListRt() { pStatus = string.Empty, pLangCd = LoginInfo.wUsrSysLang, bIp = LoginInfo.wCurrentIp };
            var _rp = __repository.GetEventCodeList(_rt);
            if (_rp.msg == "OK" && _rp.wLst?.Length > 0) {
                _eventCodeLst.AddRange(_rp.wLst.Where(item => item.wStatus == 'A').Select(result => new Option { Title = result.wEventCode + " - " + result.Name, Key = result.RowID.ToString() }));
            }

            EventCodeLst = _eventCodeLst;
        }
        private void LoadDropDownData() {

        }

        #endregion


    }
}
