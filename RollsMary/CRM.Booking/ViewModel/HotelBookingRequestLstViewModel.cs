using CRM.Booking.BookingService;
using CRM.Booking.Service;
using CRM.Booking.View;
using CRM.Share.Helper;
using CRM.Share.View;
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Helper.Report;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.ComponentModel;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;

namespace CRM.Booking.ViewModel {
    internal class HotelBookingRequestLstViewModel : ViewModelBase {
        #region CLEANUP
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__ucPagerVM != null) {
                __ucPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                __ucPagerVM.Cleanup();
            }
            SearchPanelVM.Cleanup();
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<HotelBookingRequestLstViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion CLEANUP

        #region PRIVATE VARIABLES
        private char? __isAgentHotelKey = ' ';
        private char? __isRejectedKey = ' ';
        private DateTime? __crtDtKey;
        private DateTime? __fromStartDateKey = DateTime.MinValue;
        private DateTime? __startDateKey;
        private DateTime? __toStartDateKey = DateTime.MaxValue;
        private IBookingRepository __repository;
        private Int32? __numberOfRoomKey = 0;
        private List<MultipleSelection<long>> __reqCounterRidXMLKeys;
        private List<MultipleSelection<string>> __statusXMLKeys;
        private string __hotelRequestKey = string.Empty;
        private string __regionKey = string.Empty;
        private string __reqAgentCodeInKey = string.Empty;
        private string __taskTypeKey = string.Empty;
        #endregion PRIVATE VARIABLES

        #region PROPERTY
        //Search Panel Binding
        private SearchPanelViewModel __searchPanelVM;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (__searchPanelVM == null) {
                    // Assign ItemList later in Preload()
                    __searchPanelVM = new SearchPanelViewModel(this.FunctionCd) {
                        SearchPanelModel = new List<SearchPanelModel>()
                    };
                    __searchPanelVM.ShowShortSearchPanel();
                }
                return __searchPanelVM;
            }
            set { Set(() => SearchPanelVM, ref __searchPanelVM, value); }
        }

        private UcPagerViewModel __ucPagerVM;
        public UcPagerViewModel UcPagerVM {
            get {
                if (__ucPagerVM == null) {
                    __ucPagerVM = new UcPagerViewModel {
                        PageSize = 100,
                        PageNum = 1
                    };
                    __ucPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;
                }
                return __ucPagerVM;
            }
        }

        private bool __isAllSelected;
        public bool IsAllSelected {
            get { return __isAllSelected; }
            set { Set(() => IsAllSelected, ref __isAllSelected, value); }
        }

        private DataList<Option> __hotelRequestLst;
        public DataList<Option> HotelRequestLst {
            get { return __hotelRequestLst; }
            set { Set(() => HotelRequestLst, ref __hotelRequestLst, value); }
        }

        private DataList<Option> __isAgentHotelLst;
        public DataList<Option> IsAgentHotelLst {
            get { return __isAgentHotelLst; }
            set { Set(() => IsAgentHotelLst, ref __isAgentHotelLst, value); }
        }

        private DataList<Option> __isRejctedLst;
        public DataList<Option> IsRejectedLst {
            get { return __isRejctedLst; }
            set { Set(() => IsRejectedLst, ref __isRejctedLst, value); }
        }

        private DataList<Option> __regionLst;
        public DataList<Option> RegionLst {
            get { return __regionLst; }
            set { Set(() => RegionLst, ref __regionLst, value); }
        }

        private DataList<Option> __reqCounterLst;
        public DataList<Option> ReqCounterLst {
            get { return __reqCounterLst; }
            set { Set(() => ReqCounterLst, ref __reqCounterLst, value); }
        }

        private List<GetHotelBookingRequestResult> __getHotelBookingRequestLst;
        public List<GetHotelBookingRequestResult> GetHotelBookingRequestLst {
            get { return __getHotelBookingRequestLst ?? (__getHotelBookingRequestLst = new List<GetHotelBookingRequestResult>()); }
            set { Set(() => GetHotelBookingRequestLst, ref __getHotelBookingRequestLst, value); }
        }

        private ObservableCollection<GetHotelBookingRequestResult> __hotelBookingRequestResultData;
        public ObservableCollection<GetHotelBookingRequestResult> HotelBookingRequestResultData {
            get { return __hotelBookingRequestResultData; }
            set { Set(() => HotelBookingRequestResultData, ref __hotelBookingRequestResultData, value); }
        }

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return __statusLst; }
            set { Set(() => StatusLst, ref __statusLst, value); }
        }

        private ObservableCollection<Option> __taskTypeLst;
        public ObservableCollection<Option> TaskTypeLst {
            get { return __taskTypeLst; }
            set { Set(() => TaskTypeLst, ref __taskTypeLst, value); }
        }

        private CustomQueryView __customQueryData;
        public CustomQueryView CustomQueryData {
            get { return __customQueryData ?? (__customQueryData = new CustomQueryView()); }
        }

        private string __sortedCustomQueryColumn = "";
        public string SortedCustomQueryColumn {
            get { return __sortedCustomQueryColumn; }
            set { Set(() => SortedCustomQueryColumn, ref __sortedCustomQueryColumn, value); }
        }

        private bool __sortedCustomQueryColumnAcsc;
        public bool SortedCustomQueryColumnAcsc {
            get { return __sortedCustomQueryColumnAcsc; }
            set { Set(() => SortedCustomQueryColumnAcsc, ref __sortedCustomQueryColumnAcsc, value); }
        }

        private string __sortedCustomQueryColumnName = "";
        public string SortedCustomQueryColumnName {
            get { return __sortedCustomQueryColumnName; }
            set { Set(() => SortedCustomQueryColumnName, ref __sortedCustomQueryColumnName, value); }
        }

        private Option __visibleCustomQueryColumn;
        public Option VisibleCustomColumn {
            get { return __visibleCustomQueryColumn; }
            set { Set(() => VisibleCustomColumn, ref __visibleCustomQueryColumn, value); }
        }
        #endregion PROPERTY

        #region ICOMMAND
        private ICommand __acceptCommand;
        public ICommand acceptCommand {
            get { return __acceptCommand ?? (__acceptCommand = new RelayCommand<object>((param) => AcceptCommand(param))); }
        }

        private ICommand __assignRoomData;
        public ICommand assignRoomData {
            get { return __assignRoomData ?? (__assignRoomData = new RelayCommand<object>((param) => AssignRoomData(param))); }
        }

        private ICommand __editHotelBookingRequest;
        public ICommand editHotelBookingRequest {
            get { return __editHotelBookingRequest ?? (__editHotelBookingRequest = new RelayCommand<object>((param) => EditHotelBookingRequest(param))); }
        }

        private ICommand _editGrid;
        public ICommand editGrid {
            get { return _editGrid ?? (_editGrid = new RelayCommand<object>((param) => EditData(param))); }
        }

        private ICommand _isSelect;
        public ICommand isSelect {
            get { return _isSelect ?? (_isSelect = new RelayCommand<object>((param) => SelectedData(param))); }
        }

        private ICommand _rejectCommand;
        public ICommand RejectCommand {
            get { return _rejectCommand ?? (_rejectCommand = new RelayCommand<object>((param) => RejectAssignRoom(param))); }
        }

        private ICommand __selectAllCommand;
        public ICommand selectAllCommand {
            get { return __selectAllCommand ?? (__selectAllCommand = new RelayCommand<object>((param) => SelectAllCommand(param))); }
        }
        #endregion

        #region CONSTRUCTOR
        public HotelBookingRequestLstViewModel(IBookingRepository pRepository) {
            __repository = pRepository;
        }
        #endregion CONSTRUCTOR

        #region OVERRIDE FUNCTIONS
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.HOTELREQUESTLST;
            ModuleTitle = "HOTELREQUESTLST";
            TitleName = Lang.typeHOTELREQUESTLST_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {
            this.OnLoaded();
        }

        private async void OnLoaded() {
            this.IsBusy = true;

            await this.LoadSearchPanelData();
            this.SetCustomQuery();
            this.SetDateCustomQuery();
            this.SearchPanelVM.ShowShortSearchPanel();

            this.IsBusy = false;
            Run_Base_Command(CommandLst.SearchCommand);
        }

        public override void Run_SearchCommand() {
            SearchStr = SearchPanelVM.GetSearchStr();
            GetFilterResult(false);
            SearchStr_Org = SearchPanelVM.GetSearchStr();
            __ucPagerVM.PageNum = 1;
            //This command is run while __ucPagerVM.PageNum Property Changed.
            //LoadHotelData();
        }

        public override void Run_AddCommand() {
            ModelBase _param = new ModelBase() { bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.HOTELREQUESTDTL };
            CreatePopup(typeof(HotelRequestDtlView), "", _param, true, ActionType.INSERT);

            Run_Base_Command(CommandLst.SearchCommand);
        }

        public override void Run_ResetCommand() {
            SearchPanelVM?.Reset();

            #region Custom Query
            CustomQueryData.StartLoadingCustomQueryView(true, FunctionCd, SearchPanelVM, LoginInfo.wUsrSysLang, typeof(GetHotelBookingRequestResult));

            SortedCustomQueryColumn = CustomQueryData.SortedColumn;
            SortedCustomQueryColumnAcsc = CustomQueryData.SortedColumnAcsc;
            SortedCustomQueryColumnName = CustomQueryData.SortedColumnName;

            GetFilterResult(SearchPanelVM.ItemList.FirstOrDefault(item => item.IsSelected) == null);
            #endregion Custom Query

            this.SetDateCustomQuery();
        }

        private async void RejectAssignRoom(object pRecord) {
            if (GetHotelBookingRequestLst?.Any(x => x.wIsSelected == true) == true) {
                try {
                    this.IsBusy = true;

                    var request = new GetHotelRequestDtlLstRt {
                        pHotelRequestRids = string.Join(",", GetHotelBookingRequestLst.Select(item => item.RowID)),
                        bLangCd = LoginInfo.wUsrSysLang,
                        bIp = LoginInfo.wCurrentIp
                    };
                    //獲取選中查詢的所有查詢結果
                    var result = await Task.Factory.StartNew(() => this.__repository.GetHotelRequestDtlLst(request));
                    if (result.msg != "OK") {
                        ShowMessage(DialogType.Error, result.msg);
                    } else {
                        var lst = new List<Share.ShareService.GetTaskSheetResult>();
                        if (result.wLst?.Length > 0) {
                            lst.AddRange(result.wLst.Where(item => item.wServiceCounter == LoginInfo.wServiceCounterRid).Select(item => new Share.ShareService.GetTaskSheetResult {
                                wRelatedRid = item.RowID,
                                wRelatedType = "eHotelRequestDtl",
                                wRelateAgentCodeIn = GetHotelBookingRequestLst.FirstOrDefault(x => x.RowID == item.wHotelRequestRid)?.wAgentCodeIn
                            }));
                        }
                        ModelBase _param = new ModelBase() {
                            bRowID = LoginInfo.wUserRid ?? 0,
                            bActionType = ActionType.INSERT,
                            bData = lst,
                            bPageActionType = "eHotelRequestDtl",
                            bType = "Lst"
                        };
                        CreatePopup(typeof(TaskSheetDtlView), "", _param, true, ActionType.INSERT);
                        if (_param != null && _param.bType == "1") {
                            //if (MessageBox.Show(Lang.wRejectSelection, Lang.global_txtAskConfirm, MessageBoxButton.YesNo).Equals(MessageBoxResult.Yes)) {
                            int invalidRecordCounter = 0;
                            if (GetHotelBookingRequestLst.Count > 0) {
                                StringBuilder _hotelRids = new StringBuilder();

                                ActionHotelBookingRequestRt rt = new ActionHotelBookingRequestRt();
                                rt.pResult = new ActionHotelRequestRt();
                                List<SetHotelBookingRequestDtlResult> setHotelBookingRequestDtlResultList = new List<SetHotelBookingRequestDtlResult>();
                                List<string> requestRefNoLst = new List<string>();
                                foreach (var hotelRequestDtl in GetHotelBookingRequestLst.Where(x => x.wIsSelected == true && x.wIsEligibleForReject == true)) {
                                    SetHotelBookingRequestDtlResult currentSetHotelBookingRequestDtlResult = new SetHotelBookingRequestDtlResult() {
                                        //拒絕登錄場館下的所有酒店派房，不需要傳RowID，通過wServiceCounterRid + wHotelRequestRid 全部拒絕
                                        //RowID = hotelRequestDtl.wRequestRID,
                                        wHotelRequestRid = hotelRequestDtl.RowID,
                                        wIsReject = 'Y',
                                        wUpdBy = base.UpdateUserRid ?? 0,
                                        wUpdDt = RollsMary.Share.Utils.Now,
                                    };

                                    bool _isLocked = await Task.Factory.StartNew(() => CheckIsLockEnabled(hotelRequestDtl.RowID));
                                    mSysTableModel _item = SysInfo.mSysTable.FirstOrDefault(p => p.wItemCode.Equals("CENTRAL_COUNTER"));
                                    string serviceCounterId = _item.wValue;

                                    var isLoginAsCentralServiceCounter = (LoginInfo.wServiceCounterRid.ToString() == serviceCounterId) ? true : false;
                                    //Central service counter can reject any of the request.
                                    if (isLoginAsCentralServiceCounter) {
                                        setHotelBookingRequestDtlResultList.Add(currentSetHotelBookingRequestDtlResult);
                                    } else {
                                        //Check whether hotel exists for login service counter:
                                        GetAssignedHotelBookingDetailsRt _rt = new GetAssignedHotelBookingDetailsRt() {
                                            pHotelRequestId = hotelRequestDtl.RowID,
                                            bPageSize = int.MaxValue,
                                            bIp = LoginInfo.wCurrentIp
                                        };
                                        GetAssignedHotelBookingDetailsRp _u = await Task.Factory.StartNew(() => __repository.GetAssignedHotelBookingDetails(_rt));
                                        ObservableCollection<GetAssignedHotelBookingDetailsResult> AssignedHotelBookingDetails = null;
                                        if (_u.msg == "OK") {
                                            if (_u.wRecordCount > 0) {
                                                GetAssignedHotelBookingDetailsResult[] _lst = _u.wLst;
                                                AssignedHotelBookingDetails = new ObservableCollection<GetAssignedHotelBookingDetailsResult>(_lst);
                                            }
                                        }

                                        var isHotelAvailableForSC = AssignedHotelBookingDetails.Where(x => x.ServiceCounterRID == LoginInfo.wServiceCounterRid).Count();
                                        //var approvedQuantity = AssignedHotelBookingDetails.Where(x => x.ServiceCounterRID == LoginInfo.wServiceCounterRid && x.QtyApproved > 0).Count();
                                        if (_isLocked || isHotelAvailableForSC == 0) {
                                            requestRefNoLst.Add(hotelRequestDtl.wRequestNo);
                                            invalidRecordCounter++;
                                        } else {
                                            setHotelBookingRequestDtlResultList.Add(currentSetHotelBookingRequestDtlResult);
                                        }
                                    }
                                }

                                if (invalidRecordCounter > 0) {
                                    ShowMessage(DialogType.Warning, Lang.wHotelRequestLockedWarningForReject + "(" + string.Join(",", requestRefNoLst) + ")");
                                }

                                SetHotelBookingRequestResult setHotelBookingRequestResult = new SetHotelBookingRequestResult() {
                                    RowID = 0,
                                    wHotelCodeSCV = string.Empty,
                                    wApprovalAgentCodeIn = string.Empty,
                                    wAssBookerTel = string.Empty,
                                    wAsstBooker = string.Empty,
                                    wBedType = string.Empty,
                                    wCrtBy = 0,
                                    wCrtDt = RollsMary.Share.Utils.Now,
                                    wDayOfStay = 0,
                                    wDebitAgentCodeIn = string.Empty,
                                    wDebitCounterRid = 0,
                                    wDebitCustomerRid = 0,
                                    wEndDate = RollsMary.Share.Utils.Now,
                                    wIsAgentHotel = 'N',
                                    //wIsLock = 'N',
                                    wLockCounterRid = 0,
                                    wNumberOfRoom = 0,
                                    wRegion = string.Empty,
                                    wRemark = string.Empty,
                                    wReqAgentCodeIn = string.Empty,
                                    wReqCounterRid = 0,
                                    wReqCustomerRid = 0,
                                    wReqDepartment = string.Empty,
                                    wRequestNo = string.Empty,
                                    wReqUserRid = 0,
                                    //wSeqNo = 0,
                                    wStartDate = RollsMary.Share.Utils.Now,
                                    wStatus = string.Empty,
                                    wUpdBy = 0,
                                    wUpdDt = RollsMary.Share.Utils.Now,
                                    wCounterRid = LoginInfo.wServiceCounterRid
                                };
                                rt.pResult.pSetHotelBookingRequestResult = setHotelBookingRequestResult;
                                rt.pResult.pSetHotelBookingRequestDtlResult = setHotelBookingRequestDtlResultList.ToArray<SetHotelBookingRequestDtlResult>();
                                rt.bActionType = ActionType.DELETE.ToString().ToCharArray()[0];
                                rt.bMainCompNo = LoginInfo.wCompMainNo;
                                rt.bIp = LoginInfo.wCurrentIp;
                                await Task.Factory.StartNew(() => __repository.ActionHotelBookingRequest(rt, ActionType.DELETE));

                                await LoadData();
                                GetHotelBookingRequestLst = new List<GetHotelBookingRequestResult>();
                                invalidRecordCounter = 0;
                                IsAllSelected = false;
                            }
                        }
                    }
                } catch (Exception e) {
                    ShowMessage(DialogType.Error, string.Format("{0} - {1}", Lang.typeTRAVELAGENCYINVOICEDTL_Core, e.Message));
                } finally {
                    this.IsBusy = false;
                }
            } else
                MessageBox.Show(Lang.statusPlsSelect, Lang.global_btnSelect, MessageBoxButton.OK);
        }

        public async override void Run_ListViewExportAllCommand(object pListView) {
            try {
                this.IsBusy = true;
                var _rp = await Task.Factory.StartNew(() => this.LoadData(1, int.MaxValue));
                var list = this.LoadDataCallback(_rp);
                if (list?.Length > 0)
                    ExportToExcel.ExportFromListView<GetHotelBookingRequestResult>(pListView as ListView, list);
            } catch (Exception e) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", Lang.typeTRAVELAGENCYINVOICEDTL_Core, e.Message));
            } finally {
                this.IsBusy = false;
            }
        }
        #endregion OVERRIDE FUNCTIONS

        #region PROPERTY CHANGED EVENT
        /// <summary>
        /// Method AddPropertyChangedForColumnCheckBox add handler for all check boxes
        /// </summary>
        private void AddPropertyChangedForColumnCheckBox() {
            if (SearchPanelVM.UcList8VM?.ItemList?.Count > 0) {
                foreach (var item in SearchPanelVM.UcList8VM.ItemList) {
                    item.PropertyChanged -= OnUcList8VMItemPropertyChanged;
                    item.PropertyChanged += OnUcList8VMItemPropertyChanged;
                }
            }
        }

        private async void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    if (SearchStr_Org != SearchPanelVM.GetSearchStr()) {
                        Run_Base_Command(CommandLst.SearchCommand);
                    } else {
                        this.IsBusy = true;
                        await this.LoadData();
                        this.IsBusy = false;
                    }
                    break;
            }
        }

        /// <summary>
        /// Event OnSPVMSelectedItemPropertyChanged will handle category selection
        /// However, reset will also trigger this method
        /// </summary>
        /// <param name="sender"></param>
        /// <param name="e"></param>
        private void OnSPVMSelectedItemPropertyChanged(object sender, PropertyChangedEventArgs e) {
            try {
                CustomQueryData.StartLoadingCustomQueryView(false, FunctionCd, SearchPanelVM, LoginInfo.wUsrSysLang, typeof(GetHotelBookingRequestResult), "", 0, (sender as Option).Key);
                if ((sender as Option).Key != "")
                    AddPropertyChangedForColumnCheckBox();

                SortedCustomQueryColumn = CustomQueryData.SortedColumn;
                SortedCustomQueryColumnAcsc = CustomQueryData.SortedColumnAcsc;
                SortedCustomQueryColumnName = CustomQueryData.SortedColumnName;

                SearchPanelVM.RefreshLayout();
                this.SetDateCustomQuery();
                Run_Base_Command(CommandLst.SearchCommand);
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }

        /// <summary>
        /// Event OnUcList8VMItemPropertyChanged will listen to all column check boxes
        /// It will also be useful when initialize the column check boxes list
        /// </summary>
        /// <param name="sender"></param>
        /// <param name="e"></param>
        private void OnUcList8VMItemPropertyChanged(object sender, PropertyChangedEventArgs e) {
            try {
                VisibleCustomColumn = null;
                VisibleCustomColumn = sender as Option;
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }

        /// <summary>
        /// Event SPVM_PropertyChanged will handle spvm property notification
        /// This must be created before event OnSPVMSelectedItemPropertyChanged so that category notification can be received
        /// </summary>
        /// <param name="sender"></param>
        /// <param name="e"></param>
        private void SPVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            SearchPanelViewModel _item = sender as SearchPanelViewModel;
            if (e.PropertyName != "SelectedItem" || _item.SelectedItem == null)
                return;

            _item.SelectedItem.PropertyChanged -= OnSPVMSelectedItemPropertyChanged;
            _item.SelectedItem.PropertyChanged += OnSPVMSelectedItemPropertyChanged;
        }
        #endregion PROPERTY CHANGED EVENT

        #region PRIVATE FUNCTIONS
        private async void AcceptCommand(object pRecord) {
            if (GetHotelBookingRequestLst?.Count(item => item.wIsSelected == true) > 0) {
                if (MessageBox.Show(Lang.wAcceptSelection, Lang.global_txtAskConfirm, MessageBoxButton.YesNo).Equals(MessageBoxResult.Yes)) {
                    try {
                        this.IsBusy = true;

                        int invalidRecordCounter = 0;

                        StringBuilder _hotelRids = new StringBuilder();
                        ActionHotelBookingRequestRt rt = new ActionHotelBookingRequestRt();
                        rt.pResult = new ActionHotelRequestRt();
                        List<SetHotelBookingRequestDtlResult> setHotelBookingRequestDtlResultList = new List<SetHotelBookingRequestDtlResult>();
                        List<string> requestRefNoLst = new List<string>();
                        foreach (var hotelRequestDtl in GetHotelBookingRequestLst.Where(x => x.wIsSelected == true && x.wIsEligibleForReject == true)) {
                            SetHotelBookingRequestDtlResult currentSetHotelBookingRequestDtlResult = new SetHotelBookingRequestDtlResult() {
                                //RowID = hotelRequestDtl.wRequestRID.GetValueOrDefault(-1),
                                //RowID = hotelRequestDtl.wRequestRID,
                                wHotelRequestRid = hotelRequestDtl.RowID,
                                wIsReject = 'N',
                                //wUpdBy = (long)LoginInfo.wUserRid,
                                wUpdBy = base.UpdateUserRid ?? 0,
                                wUpdDt = RollsMary.Share.Utils.Now,
                            };

                            bool _isLocked = await Task.Factory.StartNew(() => CheckIsLockEnabled(hotelRequestDtl.RowID));
                            mSysTableModel _item = SysInfo.mSysTable.FirstOrDefault(p => p.wItemCode.Equals("CENTRAL_COUNTER"));
                            string serviceCounterId = _item.wValue;

                            var isLoginAsCentralServiceCounter = LoginInfo.wServiceCounterRid.ToString() == serviceCounterId;
                            //Central service counter can reject any of the request.
                            if (isLoginAsCentralServiceCounter) {
                                setHotelBookingRequestDtlResultList.Add(currentSetHotelBookingRequestDtlResult);
                            } else {
                                //Check whether hotel exists for login service counter:
                                GetAssignedHotelBookingDetailsRt _rt = new GetAssignedHotelBookingDetailsRt() {
                                    pHotelRequestId = hotelRequestDtl.RowID,
                                    bPageSize = int.MaxValue,
                                    bIp = LoginInfo.wCurrentIp
                                };
                                GetAssignedHotelBookingDetailsRp _u = await Task.Factory.StartNew(() => __repository.GetAssignedHotelBookingDetails(_rt));
                                ObservableCollection<GetAssignedHotelBookingDetailsResult> AssignedHotelBookingDetails = null;
                                if (_u.msg == "OK" && _u.wLst?.Length > 0) {
                                    AssignedHotelBookingDetails = new ObservableCollection<GetAssignedHotelBookingDetailsResult>(_u.wLst);
                                }

                                var isHotelAvailableForSC = AssignedHotelBookingDetails?.Count(x => x.ServiceCounterRID == LoginInfo.wServiceCounterRid) ?? 0;
                                //var approvedQuantity = AssignedHotelBookingDetails.Where(x => x.ServiceCounterRID == LoginInfo.wServiceCounterRid && x.QtyApproved > 0).Count();
                                if (_isLocked || isHotelAvailableForSC == 0) {
                                    requestRefNoLst.Add(hotelRequestDtl.wRequestNo);
                                    invalidRecordCounter++;
                                } else {
                                    setHotelBookingRequestDtlResultList.Add(currentSetHotelBookingRequestDtlResult);
                                }
                            }
                        }

                        if (invalidRecordCounter > 0) {
                            ShowMessage(DialogType.Warning, Lang.wHotelRequestLockedWarningForAccept + "(" + string.Join(",", requestRefNoLst) + ")");
                        }

                        SetHotelBookingRequestResult setHotelBookingRequestResult = new SetHotelBookingRequestResult() {
                            RowID = 0,
                            wHotelCodeSCV = string.Empty,
                            wApprovalAgentCodeIn = string.Empty,
                            wAssBookerTel = string.Empty,
                            wAsstBooker = string.Empty,
                            wBedType = string.Empty,
                            wCrtBy = 0,
                            wCrtDt = RollsMary.Share.Utils.Now,
                            wDayOfStay = 0,
                            wDebitAgentCodeIn = string.Empty,
                            wDebitCounterRid = 0,
                            wDebitCustomerRid = 0,
                            wEndDate = RollsMary.Share.Utils.Now,
                            wIsAgentHotel = 'N',
                            //wIsLock = 'N',
                            wLockCounterRid = 0,
                            wNumberOfRoom = 0,
                            wRegion = string.Empty,
                            wRemark = string.Empty,
                            wReqAgentCodeIn = string.Empty,
                            wReqCounterRid = 0,
                            wReqCustomerRid = 0,
                            wReqDepartment = string.Empty,
                            wRequestNo = string.Empty,
                            wReqUserRid = 0,
                            //wSeqNo = 0,
                            wStartDate = RollsMary.Share.Utils.Now,
                            wStatus = string.Empty,
                            wUpdBy = 0,
                            wUpdDt = RollsMary.Share.Utils.Now,
                            wCounterRid = LoginInfo.wServiceCounterRid
                        };
                        rt.pResult.pSetHotelBookingRequestResult = setHotelBookingRequestResult;
                        rt.pResult.pSetHotelBookingRequestDtlResult = setHotelBookingRequestDtlResultList.ToArray();
                        rt.bActionType = ActionType.DELETE.ToString()[0];
                        rt.bMainCompNo = LoginInfo.wCompMainNo;
                        rt.bIp = LoginInfo.wCurrentIp;
                        await Task.Factory.StartNew(() => __repository.ActionHotelBookingRequest(rt, ActionType.DELETE));

                        await LoadData();
                        GetHotelBookingRequestLst = new List<GetHotelBookingRequestResult>();
                        invalidRecordCounter = 0;
                        IsAllSelected = false;
                    } catch (Exception e) {
                        ShowMessage(DialogType.Error, string.Format("{0} - {1}", Lang.typeTRAVELAGENCYINVOICEDTL_Core, e.Message));
                    } finally {
                        this.IsBusy = false;
                    }
                }
            } else {
                MessageBox.Show(Lang.statusPlsSelect, Lang.global_btnSelect, MessageBoxButton.OK);
            }
        }

        private async void AssignRoomData(object pRecord) {
            GetHotelBookingRequestResult result = pRecord as GetHotelBookingRequestResult;
            ModelBase _param = new ModelBase() { bRowID = result.RowID, bData = result, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.HOTELREQUESTLST };
            CreatePopup(typeof(HotelBookingRequestAssignView), "", _param, true, ActionType.UPDATE);

            this.IsBusy = true;
            await LoadData();
            this.IsBusy = false;
        }

        private bool CheckIsLockEnabled(long hotelRequestId) {
            GetLockServiceCounterForHotelRequestRt _rt = new GetLockServiceCounterForHotelRequestRt() {
                wHotelRequestRid = hotelRequestId,
                bLangCd = LoginInfo.wUsrSysLang,
                bPageSize = int.MaxValue,
                bIp = LoginInfo.wCurrentIp
            };
            GetLockServiceCounterForHotelRequestRp _u = __repository.GetLockServiceCounterForHotelRequest(_rt);
            if (_u.msg == "OK" && _u.wLst?.Length > 0) {
                return (_u.wLst[0].wLockCounterRid != 0 && _u.wLst[0].wLockCounterRid != LoginInfo.wServiceCounterRid);
            }
            return false;
        }

        private async void EditData(object pRecord) {
            GetHotelBookingRequestResult result = pRecord as GetHotelBookingRequestResult;
            ModelBase _param = new ModelBase() { bRowID = result.RowID, bData = result, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.HOTELREQUESTLST };
            CreatePopup(typeof(HotelRequestDtlView), "", _param, true, ActionType.UPDATE);

            this.IsBusy = true;
            await LoadData();
            this.IsBusy = false;
        }

        private void EditHotelBookingRequest(object pRecord) {
        }

        private void GetFilterResult(bool pIsInit) {
            __crtDtKey = null;
            __fromStartDateKey = null;
            __hotelRequestKey = null;
            __isAgentHotelKey = null;
            __isRejectedKey = null;
            __numberOfRoomKey = null;
            __regionKey = null;
            __reqAgentCodeInKey = null;
            __reqCounterRidXMLKeys = new List<MultipleSelection<long>>();
            __startDateKey = null;
            __statusXMLKeys = new List<MultipleSelection<string>>();
            __taskTypeKey = null;
            __toStartDateKey = null;

            if (!pIsInit) {
                int _val;
                __reqAgentCodeInKey = SearchPanelVM.UcAgentCodeVM.wAgentCodeIn;
                __regionKey = SearchPanelVM.UcList2VM.Key;
                __isAgentHotelKey = Char.Parse(SearchPanelVM.UcList5VM.Key);
                __isRejectedKey = Char.Parse(SearchPanelVM.UcList3VM.Key);
                __taskTypeKey = SearchPanelVM.UcList6VM.Key;

                if (SearchPanelVM.UcDateVM.wDate != null)
                    __crtDtKey = SearchPanelVM.UcDateVM.wDate.Value.Date;

                if (SearchPanelVM.UcDateTimePeriodVM.wFmDate != null)
                    __fromStartDateKey = SearchPanelVM.UcDateTimePeriodVM.wFmDate.Value.Date;

                if (SearchPanelVM.UcDateTimePeriodVM.wToDate != null) {
                    if (SearchPanelVM.UcDateTimePeriodVM.wFmDate.Value.Date == SearchPanelVM.UcDateTimePeriodVM.wToDate.Value.Date)
                        __toStartDateKey = SearchPanelVM.UcDateTimePeriodVM.wToDate.Value.Date.AddDays(1).AddMilliseconds(-1);
                    else
                        __toStartDateKey = SearchPanelVM.UcDateTimePeriodVM.wToDate.Value.Date;
                }

                SearchPanelVM.UcList1VM.ItemList.Where(obj => obj.IsSelected == true).ToList().ForEach(obj => { __reqCounterRidXMLKeys.Add(new MultipleSelection<long>() { SelectionItem = long.Parse(obj.Key) }); });

                if (!string.IsNullOrEmpty(SearchPanelVM.UcList4VM.Key))
                    __hotelRequestKey = SearchPanelVM.UcList4VM.Key + ",";

                if (Int32.TryParse(SearchPanelVM.wText1, out _val))
                    __numberOfRoomKey = _val;

                if (SearchPanelVM.UcDate2VM.wDate != null)
                    __startDateKey = SearchPanelVM.UcDate2VM.wDate.Value.Date;

                SearchPanelVM.UcList7VM.ItemList.Where(obj => obj.IsSelected == true).ToList().ForEach(obj => { __statusXMLKeys.Add(new MultipleSelection<string>() { SelectionItem = obj.Key }); });
            }
        }
        private void SetDateCustomQuery() {
            if (SearchPanelVM.SelectedItem?.Key == "HOTELREQUESTLST_FOLLOWUP" || SearchPanelVM.SelectedItem?.Key == "HOTELREQUESTLST_TODAY") {
                SearchPanelVM.UcDate2VM.wDate = DateTime.Now;
            }
        }

        private void SelectAllCommand(object pRecord) {
            if (IsAllSelected) {
                HotelBookingRequestResultData.Where(x => x.wIsEligibleForReject == true).ToList().ForEach(x => x.wIsSelected = true);
                HotelBookingRequestResultData.Where(x => x.wIsEligibleForReject == false).ToList().ForEach(x => x.wIsSelected = false);
                IsAllSelected = true;
                GetHotelBookingRequestLst = HotelBookingRequestResultData.ToList();
            } else {
                HotelBookingRequestResultData.Where(x => x.wIsEligibleForReject == true).ToList().ForEach(x => x.wIsSelected = false);
                IsAllSelected = false;
                GetHotelBookingRequestLst.Clear();
            }
        }

        private void SelectedData(object pRecord) {
            GetHotelBookingRequestResult result = (GetHotelBookingRequestResult)pRecord;
            if (GetHotelBookingRequestLst.Contains(result) == false) {
                GetHotelBookingRequestLst.Add(result);
            } else if (GetHotelBookingRequestLst.Contains(result) == true) {
                GetHotelBookingRequestLst.Remove(result);
            }
        }

        private async Task LoadSearchPanelData() {
            try {
                DataList<Option> _reqCounterLst = null;
                DataList<Option> _regionLst = null;
                DataList<Option> _yesOrNotLst = null;
                DataList<Option> _hotelReqLst = null;
                ObservableCollection<Option> _statusLst = null;
                ObservableCollection<Option> _taskTypeLst = null;

                await Task.Factory.StartNew(() => {
                    Parallel.Invoke(
                        () => _reqCounterLst = this.LoadReqCounter(),
                        () => _regionLst = this.LoadRegion(),
                        () => _yesOrNotLst = this.LoadYesOrNo(),
                        () => _statusLst = this.LoadStatus(),
                        () => _taskTypeLst = this.LoadTaskType(),
                        () => _hotelReqLst = this.LoadHotelRequest());
                });

                ReqCounterLst = _reqCounterLst;
                RegionLst = _regionLst;
                IsRejectedLst = _yesOrNotLst;
                IsAgentHotelLst = _yesOrNotLst;
                StatusLst = _statusLst;
                TaskTypeLst = _taskTypeLst;
                HotelRequestLst = _hotelReqLst;

                this.SearchPanelVM = this.SetSearchPanelVM();
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }
        }

        private DataList<Option> LoadHotelRequest() {
            var _hotelReqtLst = new DataList<Option>() { new Option { Title = string.Empty, Key = string.Empty } };
            var _rp = __repository.GetHotelList(new GetHotelListRt { pIsLoadBaseHotel = '0', bLangCd = LoginInfo.wUsrSysLang, pBookingRid = null, bPageNum = 1, bPageSize = int.MaxValue, bIp = LoginInfo.wCurrentIp });

            if (_rp.wLst?.Length > 0) {
                foreach (var item in _rp.wLst.Where(item => item.wIsBase == '1')) {
                    _hotelReqtLst.Add(new Option { Title = item.wCode + " - " + item.wName, Key = item.wCode });
                }
            }

            return _hotelReqtLst;
        }

        private DataList<Option> LoadRegion() {
            return new DataList<Option>(Helper.Utils.GetLookupList("REGION", true, true));
        }

        private DataList<Option> LoadReqCounter() {
            DataList<Option> _reqCounterLst = new DataList<Option>();

            if (SysInfo.mServiceCounter?.Count > 0) {
                foreach (var item in SysInfo.mServiceCounter)
                    _reqCounterLst.Add(new Option { Title = item.wCode + " - " + item.wName, Key = item.RowID.ToString() });
            }

            return _reqCounterLst;
        }

        private ObservableCollection<Option> LoadStatus() {
            return Helper.Utils.GetLookupList("HOTEL_BOOKING_STATUS", false);
        }

        private ObservableCollection<Option> LoadTaskType() {
            return Helper.Utils.GetLookupList("HOTEL_REQUEST_TASK_TYPE");
        }

        private DataList<Option> LoadYesOrNo() {
            DataList<Option> _yesOrNotLst = new DataList<Option>() { new Option { Title = string.Empty, Key = " " } };

            if (CRMYesNoOptionLst.Options?.Count > 0) {
                foreach (Option _result in CRMYesNoOptionLst.Options)
                    _yesOrNotLst.Add(_result);
            }

            return _yesOrNotLst;
        }

        private async Task LoadData() {
            try {
                var _rp = await Task.Factory.StartNew(() => this.LoadData(__ucPagerVM.PageNum, __ucPagerVM.PageSize));
                var list = this.LoadDataCallback(_rp);
                if (list?.Length > 0) {
                    HotelBookingRequestResultData = new ObservableCollection<GetHotelBookingRequestResult>(list);
                    __ucPagerVM.RecordCount = HotelBookingRequestResultData.FirstOrDefault()?.wRecordCount ?? 0;

                    SearchPanelVM.ShowShortSearchPanel();
                } else {
                    HotelBookingRequestResultData?.Clear();
                    __ucPagerVM.RecordCount = 0;
                }
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }
        }

        private GetHotelBookingRequestRp LoadData(int pageNum, int pageSize) {
            var request = new GetHotelBookingRequestDtlRt() {
                pCrtDt = __crtDtKey,
                pReqCounterRidXML = __reqCounterRidXMLKeys.ToArray(),
                pReqAgentCodeIn = __reqAgentCodeInKey,
                pRegion = __regionKey,
                pIsRejected = __isRejectedKey,
                pHotelRequest = __hotelRequestKey,
                pNumberOfRoom = __numberOfRoomKey,
                pStartDate = __startDateKey,
                pFromStartDate = __fromStartDateKey,
                pToStartDate = __toStartDateKey,
                pCounterRid = LoginInfo.wServiceCounterRid,
                pIsAgentHotel = __isAgentHotelKey,
                pStatusXML = __statusXMLKeys.ToArray(),
                pSort = SortedCustomQueryColumn,
                pTaskType = __taskTypeKey,
                bLangCd = LoginInfo.wUsrSysLang,
                bPageNum = pageNum,
                bPageSize = pageSize,
                bIp = LoginInfo.wCurrentIp,
                pCrtDate = __crtDtKey?.ToString(ConstantString.STR_DATETIME),
                pStartDt = __startDateKey?.ToString(ConstantString.STR_DATETIME),
                pFromStartDt = __fromStartDateKey?.ToString(ConstantString.STR_DATETIME),
                pToStartDt = __toStartDateKey?.ToString(ConstantString.STR_DATETIME)
            };

            return __repository.GetHotelBookingRequestDtl(request);
        }

        private GetHotelBookingRequestResult[] LoadDataCallback(GetHotelBookingRequestRp response) {
            GetHotelBookingRequestResult[] list = null;

            if (response.msg == "OK") {
                if (response.wRecordCount > 0) {
                    list = response.wLst;
                    string _sort = __ucPagerVM.SortParam ?? "";
                    if (!string.IsNullOrEmpty(_sort)) {
                        if (_sort.IndexOf("|wRequestNo_DESC|") == 0) {
                            list = list.OrderByDescending(s => s.wRequestNo).ToArray();
                        } else if (_sort.IndexOf("|wRequestNo|") == 0) {
                            list = list.OrderBy(s => s.wRequestNo).ToArray();
                        } else if (_sort.IndexOf("|wRegion_DESC|") == 0) {
                            list = list.OrderByDescending(s => s.wRegion).ToArray();
                        } else if (_sort.IndexOf("|wRegion|") == 0) {
                            list = list.OrderBy(s => s.wRegion).ToArray();
                        } else if (_sort.IndexOf("|wNumberOfRoom_DESC|") == 0) {
                            list = list.OrderByDescending(s => s.wNumberOfRoom).ToArray();
                        } else if (_sort.IndexOf("|wNumberOfRoom|") == 0) {
                            list = list.OrderBy(s => s.wNumberOfRoom).ToArray();
                        } else if (_sort.IndexOf("|wwDayOfStay_DESC|") == 0) {
                            list = list.OrderByDescending(s => s.wDayOfStay).ToArray();
                        } else if (_sort.IndexOf("|wDayOfStay|") == 0) {
                            list = list.OrderBy(s => s.wDayOfStay).ToArray();
                        } else if (_sort.IndexOf("|wStartDate_DESC|") == 0) {
                            list = list.OrderByDescending(s => s.wStartDate).ToArray();
                        } else if (_sort.IndexOf("|wStartDate|") == 0) {
                            list = list.OrderBy(s => s.wStartDate).ToArray();
                        } else if (_sort.IndexOf("wEndDate_DESC|") == 0) {
                            list = list.OrderByDescending(s => s.wEndDate).ToArray();
                        } else if (_sort.IndexOf("|wEndDate|") == 0) {
                            list = list.OrderBy(s => s.wEndDate).ToArray();
                        } else if (_sort.IndexOf("|wStatus_DESC|") == 0) {
                            list = list.OrderByDescending(s => s.wStatus).ToArray();
                        } else if (_sort.IndexOf("|wStatus|") == 0) {
                            list = list.OrderBy(s => s.wStatus).ToArray();
                        } else if (_sort.IndexOf("|wIsAgentHotel_DESC|") == 0) {
                            list = list.OrderByDescending(s => s.wIsAgentHotel).ToArray();
                        } else if (_sort.IndexOf("|wIsAgentHotel|") == 0) {
                            list = list.OrderBy(s => s.wIsAgentHotel).ToArray();
                        } else if (_sort.IndexOf("|wBedType_DESC|") == 0) {
                            list = list.OrderByDescending(s => s.wBedType).ToArray();
                        } else if (_sort.IndexOf("|wBedType|") == 0) {
                            list = list.OrderBy(s => s.wBedType).ToArray();
                        } else if (_sort.IndexOf("|wCrtDt_DESC|") == 0) {
                            list = list.OrderByDescending(s => s.wCrtDt).ToArray();
                        } else if (_sort.IndexOf("|wCrtDt|") == 0) {
                            list = list.OrderBy(s => s.wCrtDt).ToArray();
                        }
                    }
                } else {
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + response.msg);
            }

            return list;
        }

        private SearchPanelViewModel SetSearchPanelVM() {
            // Assign ItemList later in Preload()
            var _spvm = new SearchPanelViewModel(this.FunctionCd) {
                ItemList = new DataList<Option>(),
                SelectedItem = new Option(),
                ItemListConfig = true,
                SearchPanelModel = new List<SearchPanelModel>()
            };

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pCrtDt",
                    pControl = SearchControl.Date,
                    pSeq = 1,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pDate_DateText = Lang.txtQueryCrtDt,
                    pDateIsShowDate = true
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pReqCounterRidXML",
                    pControl = SearchControl.UcList1,
                    pSeq = 2,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = ReqCounterLst.ToList(),
                    pUcList_ItemListName = Lang.txtQueryRequestedServiceCounter,
                    pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Multiple,
                    pUcList_ShowType = UcListShowType.ListBox
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pReqAgentCodeIn",
                    pControl = SearchControl.AgentCode,
                    pSeq = 3,
                    pVisibility = true,
                    pAgentCode_Text = Lang.txtQueryReqAgentCode_Display
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pRegion",
                    pControl = SearchControl.UcList2,
                    pSeq = 4,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = RegionLst.ToList(),
                    pUcList_ItemListName = Lang.txtQueryRegion,
                    pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                    pUcList_ShowType = UcListShowType.ComboBox
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pIsRejected",
                    pControl = SearchControl.UcList3,
                    pSeq = 5,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = IsRejectedLst.ToList(),
                    pUcList_ItemListName = Lang.txtQueryIsRejected,
                    pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                    pUcList_ShowType = UcListShowType.ComboBox
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pHotelRequest",
                    pControl = SearchControl.UcList4,
                    pSeq = 6,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = HotelRequestLst.ToList(),
                    pUcList_ItemListName = Lang.txtQueryHotelRequest,
                    pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                    pUcList_ShowType = UcListShowType.ComboBox
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pNumberOfRoom",
                    pControl = SearchControl.Text1,
                    pSeq = 7,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pText_Text = Lang.txtQueryNumberOfRoom
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pStartDate",
                    pControl = SearchControl.Date2,
                    pSeq = 8,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pDate_DateText = Lang.txtQueryFromStartDate,
                    pDateIsShowDate = true
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pFromStartDate",
                    pControl = SearchControl.DateTimePeriod,
                    pSeq = 9,
                    pVisibility = true,
                    pDatePeriod_txtDatePeriod = Lang.txtQueryStartDate,
                    pDatePeriod_IsShowDateShift = false,
                    pDatePeriod_IsShowTime = false
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pIsAgentHotel",
                    pControl = SearchControl.UcList5,
                    pSeq = 10,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = IsAgentHotelLst.ToList(),
                    pUcList_ItemListName = Lang.txtQueryIsAgentHotel,
                    pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                    pUcList_ShowType = UcListShowType.ComboBox
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pControl = SearchControl.UcList6,
                    pUcList_ItemListName = Lang.wTaskType,
                    pVisibility = true,
                    pSeq = 11,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = TaskTypeLst.ToList(),
                    pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                    pUcList_ShowType = UcListShowType.ComboBox
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pStatusXML",
                    pControl = SearchControl.UcList7,
                    pUcList_ItemListName = Lang.wStatus,
                    pVisibility = true,
                    pSeq = 12,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = StatusLst.ToList(),
                    pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Multiple,
                    pUcList_ShowType = UcListShowType.ListBox
                });

            // Assign ItemList later in Preload()
            // Name must be CustomQueryView
            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "CustomQueryView",
                    pControl = SearchControl.UcList8,
                    pUcList_ItemListName = Lang.txtVisibleColumn,
                    pVisibility = true,
                    pSeq = 13,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = new List<Option>(),
                    pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Multiple,
                    pUcList_ShowType = UcListShowType.CheckBox
                });

            _spvm.UcAgentCodeVM.IsPopup = false;
            _spvm.UcAgentCodeVM.IsShowAgentRemark = false;
            _spvm.ShowShortSearchPanel();

            return _spvm;
        }

        private void SetCustomQuery() {
            CustomQueryData.VisibleColumn = new Option();
            CustomQueryData.VisibleColumn.PropertyChanged -= OnUcList8VMItemPropertyChanged;
            CustomQueryData.VisibleColumn.PropertyChanged += OnUcList8VMItemPropertyChanged;
            CustomQueryData.StartLoadingCustomQueryView(true, FunctionCd, SearchPanelVM, LoginInfo.wUsrSysLang, typeof(GetHotelBookingRequestResult));

            //Avoid repeating property change after StartLoadingCustomQueryView
            SearchPanelVM.PropertyChanged -= SPVM_PropertyChanged;
            SearchPanelVM.PropertyChanged += SPVM_PropertyChanged;

            if (SearchPanelVM.ItemList.FirstOrDefault(item => item.IsSelected) != null)
                AddPropertyChangedForColumnCheckBox();

            SortedCustomQueryColumn = CustomQueryData.SortedColumn;
            SortedCustomQueryColumnAcsc = CustomQueryData.SortedColumnAcsc;
            SortedCustomQueryColumnName = CustomQueryData.SortedColumnName;

            GetFilterResult(SearchPanelVM.ItemList.FirstOrDefault(item => item.IsSelected) == null);
        }
        #endregion PRIVATE FUNCTIONS
    }
}