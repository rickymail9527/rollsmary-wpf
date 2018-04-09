using CRM.Booking.BookingService;
using CRM.Booking.Service;
using CRM.Booking.View;
using CRM.Share.Helper;
using CRM.Share.View.Popup;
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
using System.Threading.Tasks;
using System.Windows.Controls;
using System.Windows.Input;

namespace CRM.Booking.ViewModel {
    public class RoomBookingLstViewModel : ViewModelBase {
        #region CLEANUP
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (UcPagerVM != null) {
                UcPagerVM.PropertyChanged -= UcPagerVM_PropertyChanged;
                UcPagerVM.Cleanup();
            }
            SearchPanelVM.Cleanup();
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<RoomBookingLstViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion CLEANUP

        #region PRIVATE VARIABLES
        private char? __callCustomer = ' ';
        private char? __hasClientGetKey = ' ';
        private char? __hasStaffGetKey = ' ';
        private char? __isCleaning = ' ';
        private char? __isConnectedRoom = ' ';
        private char? __isConsigned = ' ';
        private char? __isExtension = ' ';
        private char? __noteRemark = ' ';
        private char? __quickCollectKey = ' ';
        private char? __roomSMSSent = ' ';
        private char? __sameFloor = ' ';
        private char? __warmReminderSMS = ' ';
        private DateTime? __checkOutDtKey = DateTime.MinValue;
        private DateTime? __fromDtKey = DateTime.MinValue;
        private DateTime? __toDtKey = DateTime.MaxValue;
        private IBookingRepository __repository;
        private List<MultipleSelection<long>> __debitCounterRidXMLKeys;
        private List<MultipleSelection<string>> __bookingStatusXMLKeys;
        private long? __hotelRidKey = 0;
        private long? __roomRidKey = 0;
        private string __assBookerTel = string.Empty;
        private string __confirmationNo = string.Empty;
        private string __debitAgentCodeInKey = string.Empty;
        private string __followUpDeptCodeKey = string.Empty;
        private string __getKeyMethodKey = string.Empty;
        private string __getKeyPassCodeKey = string.Empty;
        private string __orderNoKey = string.Empty;
        private string __refNoKey = string.Empty;
        private string __reqAgentCodeInKey = string.Empty;
        private string __reqDeptCodeKey = string.Empty;
        private string __roomNoKey = string.Empty;
        #endregion PRIVATE VARIABLES

        #region PROPERTY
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
                    __ucPagerVM = new UcPagerViewModel() { PageSize = 100, PageNum = 1 };
                    __ucPagerVM.PropertyChanged += UcPagerVM_PropertyChanged;
                }
                return __ucPagerVM;
            }
        }

        private DataList<Option> __followUpDeptCodeLst;
        public DataList<Option> FollowUpDeptCodeLst {
            get { return __followUpDeptCodeLst; }
            set { Set(() => FollowUpDeptCodeLst, ref __followUpDeptCodeLst, value); }
        }

        private DataList<Option> __getKeyLst;
        public DataList<Option> GetKeyLst {
            get { return __getKeyLst; }
            set { Set(() => GetKeyLst, ref __getKeyLst, value); }
        }

        private DataList<Option> __hintsLst;
        public DataList<Option> HintsLst {
            get { return __hintsLst; }
            set { Set(() => HintsLst, ref __hintsLst, value); }
        }

        private DataList<Option> __hotelLst;
        public DataList<Option> HotelLst {
            get { return __hotelLst; }
            set { Set(() => HotelLst, ref __hotelLst, value); }
        }

        private DataList<Option> __keyMethodLst;
        public DataList<Option> KeyMethodLst {
            get { return __keyMethodLst; }
            set { Set(() => KeyMethodLst, ref __keyMethodLst, value); }
        }

        private DataList<Option> __reqDeptCodeLst;
        public DataList<Option> ReqDeptCodeLst {
            get { return __reqDeptCodeLst; }
            set { Set(() => ReqDeptCodeLst, ref __reqDeptCodeLst, value); }
        }

        private DataList<Option> __roomLst;
        public DataList<Option> RoomLst {
            get { return __roomLst; }
            set { Set(() => RoomLst, ref __roomLst, value); }
        }

        private DataList<Option> __serviceCounterLst;
        public DataList<Option> ServiceCounterLst {
            get { return __serviceCounterLst; }
            set { Set(() => ServiceCounterLst, ref __serviceCounterLst, value); }
        }

        private List<GetRoomBookingLstResult> __getRoomBookingLst;
        public List<GetRoomBookingLstResult> GetRoomBookingLst {
            get { return __getRoomBookingLst; }
            set { Set(() => GetRoomBookingLst, ref __getRoomBookingLst, value); }
        }

        private ObservableCollection<GetRoomBookingLstResult> __roomBookingDetailsResult;
        public ObservableCollection<GetRoomBookingLstResult> RoomBookingDetailsResult {
            get { return __roomBookingDetailsResult; }
            set { Set(() => RoomBookingDetailsResult, ref __roomBookingDetailsResult, value); }
        }

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return __statusLst; }
            set { Set(() => StatusLst, ref __statusLst, value); }
        }

        #region Custom Query
        private CustomQueryView __customQueryData;
        public CustomQueryView CustomQueryData {
            get { return __customQueryData ?? (__customQueryData = new CustomQueryView()); }
        }

        private bool __sortedCustomQueryColumnAcsc;
        public bool SortedCustomQueryColumnAcsc {
            get { return __sortedCustomQueryColumnAcsc; }
            set { Set(() => SortedCustomQueryColumnAcsc, ref __sortedCustomQueryColumnAcsc, value); }
        }

        private Option __visibleCustomQueryColumn;
        public Option VisibleCustomColumn {
            get { return __visibleCustomQueryColumn; }
            set { Set(() => VisibleCustomColumn, ref __visibleCustomQueryColumn, value); }
        }

        private string __sortedCustomQueryColumn = string.Empty;
        public string SortedCustomQueryColumn {
            get { return __sortedCustomQueryColumn; }
            set { Set(() => SortedCustomQueryColumn, ref __sortedCustomQueryColumn, value); }
        }

        private string __sortedCustomQueryColumnName = string.Empty;
        public string SortedCustomQueryColumnName {
            get { return __sortedCustomQueryColumnName; }
            set { Set(() => SortedCustomQueryColumnName, ref __sortedCustomQueryColumnName, value); }
        }
        #endregion Custom Query
        #endregion PROPERTY

        #region ICOMMAND
        private ICommand __editRoomRoomBookingRecord;
        public ICommand editRoomRoomBookingRecord {
            get { return __editRoomRoomBookingRecord ?? (__editRoomRoomBookingRecord = new RelayCommand<object>((param) => EditRoomRoomBooking(param))); }
        }

        private ICommand __sendSMS;
        public ICommand sendSMS {
            get { return __sendSMS ?? (__sendSMS = new RelayCommand<object>((param) => SendSMS(param))); }
        }
        #endregion

        #region CONSTRUCTOR
        public RoomBookingLstViewModel(IBookingRepository pRepository) {
            __repository = pRepository;
            GetRoomBookingLst = new List<GetRoomBookingLstResult>();
        }
        #endregion CONSTRUCTOR

        #region OVERRIDE FUNCTIONS
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.ROOMBOOKINGLST;
            ModuleTitle = "ROOMBOOKINGLST";
            TitleName = Lang.typeROOMBOOKINGLST_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            this.OnLoaded();
        }

        private async void OnLoaded() {
            this.IsBusy = true;

            await this.LoadSearchPanelData();
            this.SetCustomQuery();
            this.SearchPanelVM.ShowShortSearchPanel();

            this.IsBusy = false;

            base.Run_Base_Command(CommandLst.SearchCommand);
        }

        public override async void Run_ResetCommand() {
            SearchPanelVM.Reset();

            #region Custom Query
            CustomQueryData.StartLoadingCustomQueryView(true, FunctionCd, SearchPanelVM, LoginInfo.wUsrSysLang, typeof(GetRoomBookingLstResult));

            SortedCustomQueryColumn = CustomQueryData.SortedColumn;
            SortedCustomQueryColumnAcsc = CustomQueryData.SortedColumnAcsc;
            SortedCustomQueryColumnName = CustomQueryData.SortedColumnName;

            GetFilterResult(SearchPanelVM.ItemList.FirstOrDefault(item => item.IsSelected) == null);
            #endregion Custom Query

            if (string.IsNullOrWhiteSpace(this.SearchPanelVM.SelectedItem?.Key)) {
                this.IsBusy = true;
                await this.LoadData();
                this.IsBusy = false;
            }
        }

        public override bool Before_SearchCommand() {
            SearchStr = SearchPanelVM.GetSearchStr();
            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            SearchStr = SearchPanelVM.GetSearchStr();
            GetFilterResult(false);
            SearchStr_Org = SearchPanelVM.GetSearchStr();
            UcPagerVM.PageNum = 1;
            //LoadRoomDetails(); This command is run inside __UcPagerVM Property Changed.
            base.Run_SearchCommand();
        }

        public async override void Run_ListViewExportAllCommand(object pListView) {
            try {
                this.IsBusy = true;
                var _rp = await Task.Factory.StartNew(() => this.LoadData(1, int.MaxValue));
                var list = this.LoadDataCallback(_rp);
                if (list?.Length > 0)
                    ExportToExcel.ExportFromListView<GetRoomBookingLstResult>(pListView as ListView, list);
            } catch (Exception e) {
                ShowMessage(DialogType.Error, e.Message);
            } finally {
                this.IsBusy = false;
            }
        }
        #endregion OVERRIDE FUNCTIONS

        #region Load Data
        private async Task LoadSearchPanelData() {
            try {
                ObservableCollection<Option> _statusLst = null;
                DataList<Option> _keyMethodLst = null;
                DataList<Option> _getKeyLst = null;
                DataList<Option> _hintsLst = null;
                DataList<Option> _serviceCounterLst = null;
                DataList<Option> _departmentLst = null;
                DataList<Option> _hotelLst = null;
                DataList<Option> _roomLst = null;

                await Task.Factory.StartNew(() => {
                    Parallel.Invoke(
                        () => _statusLst = Helper.Utils.GetLookupList("ROOM_BOOKING_STATUS", false),
                        () => _keyMethodLst = new DataList<Option>(Helper.Utils.GetLookupList("GET_KEY_METHOD", true)),
                        () => _getKeyLst = LoadGetKey(),
                        () => _hintsLst = LoadHints(),
                        () => _serviceCounterLst = LoadServiceCounter(),
                        () => _departmentLst = LoadDepartment(),
                        () => _hotelLst = LoadHotel(),
                        () => _roomLst = LoadRoom());
                });

                this.StatusLst = _statusLst;
                this.KeyMethodLst = _keyMethodLst;
                this.GetKeyLst = _getKeyLst;
                this.HintsLst = _hintsLst;
                this.ServiceCounterLst = _serviceCounterLst;
                this.ReqDeptCodeLst = _departmentLst;
                this.FollowUpDeptCodeLst = _departmentLst;
                this.HotelLst = _hotelLst;
                this.RoomLst = _roomLst;

                this.SearchPanelVM = this.GetSearchPanelVM();
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }
        }

        private DataList<Option> LoadServiceCounter() {
            var _serviceCounterLst = new DataList<Option>();

            if (SysInfo.mServiceCounter?.Count > 0)
                _serviceCounterLst.AddRange(SysInfo.mServiceCounter.Select(item => new Option { Title = item.wCode + " - " + item.wName, Key = item.RowID.ToString() }));

            return _serviceCounterLst;
        }

        private DataList<Option> LoadDepartment() {
            var _departmentLst = new DataList<Option>() { new Option { Title = string.Empty, Key = string.Empty } };

            if (DepartmentLst.OptionsForRealDept?.Count > 0)
                _departmentLst.AddRange(DepartmentLst.OptionsForRealDept.Select(item => new Option { Title = item.Key.Trim() + " - " + item.Title.Trim(), Key = item.Key.ToString() }));

            return _departmentLst;
        }

        private DataList<Option> LoadHints() {
            return CRMRoomHintsLst.Options?.Count > 0 ? new DataList<Option>(CRMRoomHintsLst.Options) : new DataList<Option>();
        }

        private DataList<Option> LoadGetKey() {
            var _getKeyLst = new DataList<Option> { new Option { Title = string.Empty, Key = " " } };
            _getKeyLst.AddRange(CRMYesNoOptionLst.Options);

            return _getKeyLst;
        }

        private DataList<Option> LoadHotel() {
            var _hotelLst = new DataList<Option> { new Option { Title = string.Empty, Key = "0" } };

            var _rt = new GetHotelListRt {
                pIsLoadBaseHotel = '0',
                bLangCd = LoginInfo.wUsrSysLang,
                pBookingRid = null,
                bPageNum = 1,
                bPageSize = int.MaxValue,
                bIp = LoginInfo.wCurrentIp
            };

            var _rp = __repository.GetHotelList(_rt);
            if (_rp?.msg == "OK" && _rp.wLst?.Length > 0)
                _hotelLst.AddRange(_rp.wLst.Select(item => new Option { Title = item.wCode + " - " + item.wName, Key = item.RowID.ToString() }));

            return _hotelLst;
        }

        private DataList<Option> LoadRoom() {
            var _roomLst = new DataList<Option> { new Option { Title = string.Empty, Key = "0" } };
            var _rt = new GetHotelRoomRt() {
                pStatus = 'A',
                bLangCd = LoginInfo.wUsrSysLang,
                bPageNum = 1,
                bPageSize = int.MaxValue,
                bIp = LoginInfo.wCurrentIp
            };

            var _rp = __repository.GetHotelRoom(_rt);
            if (_rp?.msg == "OK" && _rp.wLst?.Length > 0)
                _roomLst.AddRange(_rp.wLst.Select(item => new Option { Title = item.wCode + " - " + item.wName.Trim(), Key = item.RowID.ToString() }));

            return _roomLst;
        }

        private async Task LoadData() {
            try {
                var _rp = await Task.Factory.StartNew(() => this.LoadData(UcPagerVM.PageNum, UcPagerVM.PageSize));
                var list = this.LoadDataCallback(_rp);
                if (list?.Length > 0) {
                    RoomBookingDetailsResult = new ObservableCollection<GetRoomBookingLstResult>(list);
                    UcPagerVM.RecordCount = RoomBookingDetailsResult.FirstOrDefault()?.wRecordCount ?? 0;

                    SearchPanelVM.ShowShortSearchPanel();
                } else {
                    RoomBookingDetailsResult?.Clear();
                    UcPagerVM.RecordCount = 0;
                }
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }
        }

        private GetRoomBookingLstRp LoadData(int pageNum, int pageSize) {
            var _rt = new GetRoomBookingLstRt() {
                pOrderNo = __orderNoKey,
                pFromDt = __fromDtKey,
                pToDt = __toDtKey,
                pDebitCounterRidXML = __debitCounterRidXMLKeys.ToArray(),
                pHotelRid = __hotelRidKey,
                pDebitAgentCodeIn = __debitAgentCodeInKey,
                pReqAgentCodeIn = __reqAgentCodeInKey,
                pReqDeptCode = __reqDeptCodeKey,
                pFollowUpDeptCode = __followUpDeptCodeKey,
                pAssBookerTel = __assBookerTel,
                pRoomRid = __roomRidKey,
                pRoomNo = __roomNoKey,
                pGetKeyMethod = __getKeyMethodKey,
                pHasClientGetKey = __hasClientGetKey,
                pGetKeyPasscode = __getKeyPassCodeKey,
                pCheckOutDt = __checkOutDtKey,
                pRefNo = __refNoKey,
                pCounterRid = LoginInfo.wServiceCounterRid,
                pConfirmationNo = __confirmationNo,
                pIsExtension = __isExtension,
                pIsConsigned = __isConsigned,
                pCallCustomer = __callCustomer,
                pQuickCollectKey = __quickCollectKey,
                pIsCleaning = __isCleaning,
                pNoteRemark = __noteRemark,
                pWarmReminderSMS = __warmReminderSMS,
                pIsConnectedRoom = __isConnectedRoom,
                pRoomSMSSent = __roomSMSSent,
                pSameFloor = __sameFloor,
                pHasStaffGetKey = __hasStaffGetKey,
                pBookingStatusXML = __bookingStatusXMLKeys.ToArray(),
                pSort = SortedCustomQueryColumn,
                bLangCd = LoginInfo.wUsrSysLang,
                bPageNum = pageNum,
                bPageSize = pageSize,
                bIp = LoginInfo.wCurrentIp,
                pFromDate = __fromDtKey?.ToString(ConstantString.STR_DATETIME),
                pToDate = __toDtKey?.ToString(ConstantString.STR_DATETIME),
                pCheckOutDate = __checkOutDtKey?.ToString(ConstantString.STR_DATETIME)
            };

            var _converter = new RollsMary.Share.Helper.Converters.CRMRoomHintsConverter();
            var _rp = __repository.GetRoomBookingLst(_rt);
            _rp.wLst.Foreach(x => {
                x.wHotelRoomCodeAndName = x.wHotelRoomCode + x.wHotelRoomName;
                x.wHints = string.Join(",",
                    _converter.Convert(x.wIsExtension, null, "IsExtension", null).ToString().Trim(','),
                    _converter.Convert(x.wIsConsigned, null, "wIsConsigned", null).ToString().Trim(','),
                    _converter.Convert(x.wCallCustomer, null, "wCallCustomer", null).ToString().Trim(','),
                    _converter.Convert(x.wQuickCollectKey, null, "wQuickCollectKey", null).ToString().Trim(','),
                    _converter.Convert(x.wIsCleaning, null, "wIsCleaning", null).ToString().Trim(','),
                    _converter.Convert(x.wNoteRemark, null, "wNoteRemark", null).ToString().Trim(','),
                    _converter.Convert(x.wWarmReminderSMS, null, "wWarmReminderSMS", null).ToString().Trim(','),
                    _converter.Convert(x.wIsConnectedRoom, null, "wIsConnectedRoom", null).ToString().Trim(','),
                    _converter.Convert(x.wRoomSMSSent, null, "wRoomSMSSent", null).ToString().Trim(','),
                    _converter.Convert(x.wSameFloor, null, "wSameFloor", null).ToString().Trim(',')).Trim(',');
            });

            return _rp;
        }

        private GetRoomBookingLstResult[] LoadDataCallback(GetRoomBookingLstRp _rp) {
            GetRoomBookingLstResult[] list = null;
            if (_rp?.msg == "OK") {
                if (_rp.wLst?.Length > 0) {
                    list = _rp.wLst;

                    string _sort = UcPagerVM.SortParam ?? string.Empty;
                    if (!string.IsNullOrEmpty(_sort)) {
                        if (_sort.IndexOf("|wwDayOfStay_DESC|") == 0) {
                            list = list.OrderByDescending(s => s.wDayOfStay).ToArray();
                        } else if (_sort.IndexOf("|wDayOfStay|") == 0) {
                            list = list.OrderBy(s => s.wDayOfStay).ToArray();
                        } else if (_sort.IndexOf("|wStartDate_DESC|") == 0) {
                            list = list.OrderByDescending(s => s.wStartDate).ToArray();
                        } else if (_sort.IndexOf("|wStartDate|") == 0) {
                            list = list.OrderBy(s => s.wStartDate).ToArray();
                        } else if (_sort.IndexOf("|wStatus_DESC|") == 0) {
                            list = list.OrderByDescending(s => s.wStatus).ToArray();
                        } else if (_sort.IndexOf("|wStatus|") == 0) {
                            list = list.OrderBy(s => s.wStatus).ToArray();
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
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
            }

            return list;
        }
        #endregion

        #region PROPERTY CHANGED EVENTS
        private async void UcPagerVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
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
        #endregion

        #region PRIVATE FUNCTIONS
        private async void EditRoomRoomBooking(object pRecord) {
            GetRoomBookingLstResult result = pRecord as GetRoomBookingLstResult;
            ModelBase _param = new ModelBase() { bRowID = result.RowID, bData = result, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.ROOMBOOKINGDETAILS };
            CreatePopup(typeof(RoomBookingDtlView), "", _param, true, ActionType.UPDATE);

            this.GetFilterResult(false);
            this.IsBusy = true;
            await this.LoadData();
            this.IsBusy = false;
        }

        private void SendSMS(object pRecord) {
            try {
                GetRoomBookingLstResult result = pRecord as GetRoomBookingLstResult;

                // Send SMS
                CreatePopup(typeof(PopupCRMSMSPreviewView), "", new ModelBase() {
                    bPageActionType = result.wGetKeyMethod == "1" ? SMSTemplateType.SMS_CRM_ROOMBOOKING_COUNTERCOLLECTKEY : SMSTemplateType.SMS_CRM_ROOMBOOKING_HOTELCOLLECTKEY,
                    bRowID = result.RowID,
                    bRefNo = "SMS_CRM_ROOMBOOKING"
                }, true);
                //-----------------------------------------------------------------
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Send SMS - Room Booking", ex.Message));
            } finally {
                IsBusy = false;
            }
        }

        private void GetFilterResult(bool pIsInit) {
            __assBookerTel = null;
            __callCustomer = null;
            __checkOutDtKey = null;
            __confirmationNo = null;
            __debitAgentCodeInKey = null;
            __debitCounterRidXMLKeys = new List<MultipleSelection<long>>();
            __followUpDeptCodeKey = null;
            __fromDtKey = null;
            __getKeyMethodKey = null;
            __getKeyPassCodeKey = null;
            __hasClientGetKey = null;
            __hasStaffGetKey = null;
            __hotelRidKey = null;
            __isCleaning = null;
            __isConnectedRoom = null;
            __isConsigned = null;
            __isExtension = null;
            __noteRemark = null;
            __orderNoKey = null;
            __quickCollectKey = null;
            __refNoKey = "";
            __reqAgentCodeInKey = null;
            __reqDeptCodeKey = null;
            __roomNoKey = null;
            __roomRidKey = null;
            __roomSMSSent = null;
            __sameFloor = null;
            __bookingStatusXMLKeys = new List<MultipleSelection<string>>();
            __toDtKey = null;
            __warmReminderSMS = null;

            if (!pIsInit) {
                if (SearchPanelVM.SelectedItem?.Key == "ROOMBOOKINGLST_TODAYCHECKIN" || SearchPanelVM.SelectedItem?.Key == "ROOMBOOKINGLST_KEYNOTDELIVERED" || SearchPanelVM.SelectedItem?.Key == "ROOMBOOKINGLST_KEYNOTDELIVEREDTOCUSTOMER") {
                    SearchPanelVM.UcDateTimePeriodVM.wFmDate = DateTime.Now;
                    SearchPanelVM.UcDateTimePeriodVM.wToDate = DateTime.Now;
                }
                if (SearchPanelVM.SelectedItem?.Key == "ROOMBOOKINGLST_TODAYDUEOUT")
                    SearchPanelVM.UcDateVM.wDate = DateTime.Now;
                __refNoKey = SearchPanelVM.wText1;
                __assBookerTel = SearchPanelVM.wText2;
                __confirmationNo = SearchPanelVM.wText4;
                __debitAgentCodeInKey = SearchPanelVM.UcAgentCodeVM2.wAgentCodeIn;
                __followUpDeptCodeKey = SearchPanelVM.UcList4VM.Key;
                __getKeyMethodKey = SearchPanelVM.UcList6VM.Key;
                __getKeyPassCodeKey = SearchPanelVM.wText7;
                __hasClientGetKey = Char.Parse(SearchPanelVM.UcList8VM.Key);
                __hasStaffGetKey = Char.Parse(SearchPanelVM.UcList7VM.Key);
                __hotelRidKey = long.Parse(SearchPanelVM.UcList2VM.Key);
                __orderNoKey = SearchPanelVM.wText3;
                __reqAgentCodeInKey = SearchPanelVM.UcAgentCodeVM.wAgentCodeIn;
                __reqDeptCodeKey = SearchPanelVM.UcList3VM.Key;
                __roomNoKey = SearchPanelVM.wText5;
                __roomRidKey = long.Parse(SearchPanelVM.UcList5VM.Key);

                if (SearchPanelVM.UcDateTimePeriodVM.wFmDate != null)
                    __fromDtKey = SearchPanelVM.UcDateTimePeriodVM.wFmDate.Value.Date;

                if (SearchPanelVM.UcDateTimePeriodVM.wToDate != null) {
                    if (SearchPanelVM.UcDateTimePeriodVM.wFmDate.Value.Date == SearchPanelVM.UcDateTimePeriodVM.wToDate.Value.Date)
                        __toDtKey = SearchPanelVM.UcDateTimePeriodVM.wToDate.Value.Date.AddDays(1).AddMilliseconds(-1);
                    else
                        __toDtKey = SearchPanelVM.UcDateTimePeriodVM.wToDate.Value.Date;
                }

                if (SearchPanelVM.UcDateVM.wDate != null)
                    __checkOutDtKey = SearchPanelVM.UcDateVM.wDate.Value.Date;

                SearchPanelVM.UcList1VM.ItemList.Where(obj => obj.IsSelected == true).ToList().ForEach(obj => { __debitCounterRidXMLKeys.Add(new MultipleSelection<long>() { SelectionItem = long.Parse(obj.Key) }); });

                SearchPanelVM.UcList10VM.ItemList.Where(obj => obj.IsSelected == true).ToList().ForEach(obj => { __bookingStatusXMLKeys.Add(new MultipleSelection<string>() { SelectionItem = obj.Key }); });

                __callCustomer = SearchPanelVM.UcList9VM.ItemList.Where(obj => obj.Key == "wCallCustomer").FirstOrDefault().IsSelected ? 'Y' : ' ';
                __isCleaning = SearchPanelVM.UcList9VM.ItemList.Where(obj => obj.Key == "wIsCleaning").FirstOrDefault().IsSelected ? 'Y' : ' ';
                __isConnectedRoom = SearchPanelVM.UcList9VM.ItemList.Where(obj => obj.Key == "wIsConnectedRoom").FirstOrDefault().IsSelected ? 'Y' : ' ';
                __isConsigned = SearchPanelVM.UcList9VM.ItemList.Where(obj => obj.Key == "wIsConsigned").FirstOrDefault().IsSelected ? 'Y' : ' ';
                __isExtension = SearchPanelVM.UcList9VM.ItemList.Where(obj => obj.Key == "IsExtension").FirstOrDefault().IsSelected ? 'Y' : ' ';
                __noteRemark = SearchPanelVM.UcList9VM.ItemList.Where(obj => obj.Key == "wNoteRemark").FirstOrDefault().IsSelected ? 'Y' : ' ';
                __quickCollectKey = SearchPanelVM.UcList9VM.ItemList.Where(obj => obj.Key == "wQuickCollectKey").FirstOrDefault().IsSelected ? 'Y' : ' ';
                __roomSMSSent = SearchPanelVM.UcList9VM.ItemList.Where(obj => obj.Key == "wRoomSMSSent").FirstOrDefault().IsSelected ? 'Y' : ' ';
                __sameFloor = SearchPanelVM.UcList9VM.ItemList.Where(obj => obj.Key == "wSameFloor").FirstOrDefault().IsSelected ? 'Y' : ' ';
                __warmReminderSMS = SearchPanelVM.UcList9VM.ItemList.Where(obj => obj.Key == "wWarmReminderSMS").FirstOrDefault().IsSelected ? 'Y' : ' ';
            }
        }

        private SearchPanelViewModel GetSearchPanelVM() {
            var _spvm = new SearchPanelViewModel(this.FunctionCd) {
                SearchPanelModel = new List<SearchPanelModel>(),
                ItemList = new DataList<Option>(),
                SelectedItem = new Option(),
                ItemListConfig = true
            };

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pRefNo",
                    pControl = SearchControl.Text1,
                    pSeq = 1,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pText_Text = Lang.txtQueryRefNo
                });

            //Used by check-in & check-out
            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pFromDt",
                    pControl = SearchControl.DateTimePeriod,
                    pSeq = 2,
                    pVisibility = true,
                    pDatePeriod_txtDatePeriod = Lang.txtQueryStartDate,
                    pDatePeriod_IsShowDateShift = false,
                    pDatePeriod_IsShowTime = false
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pCheckOutDt",
                    pControl = SearchControl.Date,
                    pSeq = 3,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pDate_DateText = Lang.txtQueryEndDate,
                    pDateIsShowDate = true
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pDebitCounterRidXML",
                    pControl = SearchControl.UcList1,
                    pSeq = 4,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = ServiceCounterLst.ToList(),
                    pUcList_ItemListName = Lang.txtQueryDebitServiceCounter,
                    pUcList_SelectionMode = SelectionMode.Multiple,
                    pUcList_ShowType = UcListShowType.ListBox
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pHotelRid",
                    pControl = SearchControl.UcList2,
                    pSeq = 5,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = HotelLst.ToList(),
                    pUcList_ItemListName = Lang.wHotel,
                    pUcList_SelectionMode = SelectionMode.Single,
                    pUcList_ShowType = UcListShowType.ComboBox
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pReqAgentCodeIn",
                    pControl = SearchControl.AgentCode,
                    pSeq = 6,
                    pVisibility = true,
                    pAgentCode_Text = Lang.txtQueryReqAgentCode_Display
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pDebitAgentCodeIn",
                    pControl = SearchControl.AgentCode2,
                    pSeq = 7,
                    pVisibility = true,
                    pAgentCode_Text = Lang.txtQueryAgentCode_Display
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pReqDeptCode",
                    pControl = SearchControl.UcList3,
                    pSeq = 8,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = ReqDeptCodeLst.ToList(),
                    pUcList_ItemListName = Lang.txtQueryReqDepartment,
                    pUcList_SelectionMode = SelectionMode.Single,
                    pUcList_ShowType = UcListShowType.ComboBox
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pFollowUpDeptCode",
                    pControl = SearchControl.UcList4,
                    pSeq = 9,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = FollowUpDeptCodeLst.ToList(),
                    pUcList_ItemListName = Lang.txtQueryDeptFollwedCd,
                    pUcList_SelectionMode = SelectionMode.Single,
                    pUcList_ShowType = UcListShowType.ComboBox
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pAssBookerTel",
                    pControl = SearchControl.Text2,
                    pSeq = 10,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pText_Text = Lang.txtQueryAsstBookerTel
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pRoomRid",
                    pControl = SearchControl.UcList5,
                    pSeq = 11,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = RoomLst.ToList(),
                    pUcList_ItemListName = Lang.txtQueryHotelRoomName,
                    pUcList_SelectionMode = SelectionMode.Single,
                    pUcList_ShowType = UcListShowType.ComboBox
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pOrderNo",
                    pControl = SearchControl.Text3,
                    pSeq = 12,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pText_Text = Lang.txtQueryOrderNo
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pConfirmationNo",
                    pControl = SearchControl.Text4,
                    pSeq = 13,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pText_Text = Lang.txtQueryConfirmationNo
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pRoomNo",
                    pControl = SearchControl.Text5,
                    pSeq = 14,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pText_Text = Lang.txtQueryRoomNo
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pGetKeyPasscode",
                    pControl = SearchControl.Text7,
                    pSeq = 15,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pText_Text = Lang.txtQueryGetKeyPasscode
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pGetKeyMethod",
                    pControl = SearchControl.UcList6,
                    pSeq = 16,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = KeyMethodLst.ToList(),
                    pUcList_ItemListName = Lang.txtQueryGetKeyMethod,
                    pUcList_SelectionMode = SelectionMode.Single,
                    pUcList_ShowType = UcListShowType.ComboBox
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pHasStaffGetKey",
                    pControl = SearchControl.UcList7,
                    pSeq = 17,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = GetKeyLst.ToList(),
                    pUcList_ItemListName = Lang.txtQueryHasStaffGetKey,
                    pUcList_SelectionMode = SelectionMode.Single,
                    pUcList_ShowType = UcListShowType.ComboBox
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pHasClientGetKey",
                    pControl = SearchControl.UcList8,
                    pSeq = 18,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = GetKeyLst.ToList(),
                    pUcList_ItemListName = Lang.txtQueryHasClientGetKey,
                    pUcList_SelectionMode = SelectionMode.Single,
                    pUcList_ShowType = UcListShowType.ComboBox
                });

            _spvm.SearchPanelModel.Add(
               new SearchPanelModel {
                   pName = "pIsExtension",
                   pControl = SearchControl.UcList9,
                   pVisibility = true,
                   pSeq = 19,
                   pParentPanel = ParentPanel.NormalPanel,
                   pUcList_ItemList = HintsLst.ToList(),
                   pUcList_ItemListName = Lang.txtQueryIsExtension,
                   pUcList_SelectionMode = SelectionMode.Multiple,
                   pUcList_ShowType = UcListShowType.ListBox
               });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pStatusXML",
                    pControl = SearchControl.UcList10,
                    pUcList_ItemListName = Lang.wStatus,
                    pVisibility = true,
                    pSeq = 20,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = StatusLst.ToList(),
                    pUcList_SelectionMode = SelectionMode.Multiple,
                    pUcList_ShowType = UcListShowType.ListBox
                });

            // Assign ItemList later in Preload()
            // Name must be CustomQueryView
            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "CustomQueryView",
                    pControl = SearchControl.UcList11,
                    pUcList_ItemListName = Lang.txtVisibleColumn,
                    pVisibility = true,
                    pSeq = 21,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = new List<Option>(),
                    pUcList_SelectionMode = SelectionMode.Multiple,
                    pUcList_ShowType = UcListShowType.CheckBox
                });

            _spvm.UcAgentCodeVM.IsPopup = false;
            _spvm.UcAgentCodeVM.IsShowAgentRemark = false;
            _spvm.UcAgentCodeVM2.IsPopup = false;
            _spvm.UcAgentCodeVM2.IsShowAgentRemark = false;

            return _spvm;
        }

        #region Custom Query
        private void SetCustomQuery() {
            CustomQueryData.VisibleColumn = new Option();
            CustomQueryData.VisibleColumn.PropertyChanged -= OnUcList11VMItemPropertyChanged;
            CustomQueryData.VisibleColumn.PropertyChanged += OnUcList11VMItemPropertyChanged;
            CustomQueryData.StartLoadingCustomQueryView(true, FunctionCd, SearchPanelVM, LoginInfo.wUsrSysLang, typeof(GetRoomBookingLstResult));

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

        /// <summary>
        /// Method AddPropertyChangedForColumnCheckBox add handler for all check boxes
        /// </summary>
        private void AddPropertyChangedForColumnCheckBox() {
            try {
                foreach (Option _item in SearchPanelVM.UcList11VM.ItemList.ToList()) {
                    _item.PropertyChanged -= OnUcList11VMItemPropertyChanged;
                    _item.PropertyChanged += OnUcList11VMItemPropertyChanged;
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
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
                CustomQueryData.StartLoadingCustomQueryView(false, FunctionCd, SearchPanelVM, LoginInfo.wUsrSysLang, typeof(GetRoomBookingLstResult), "", 0, (sender as Option).Key);
                if ((sender as Option).Key != "")
                    AddPropertyChangedForColumnCheckBox();

                SortedCustomQueryColumn = CustomQueryData.SortedColumn;
                SortedCustomQueryColumnAcsc = CustomQueryData.SortedColumnAcsc;
                SortedCustomQueryColumnName = CustomQueryData.SortedColumnName;

                Run_Base_Command(CommandLst.SearchCommand);
                SearchPanelVM.RefreshLayout();
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }

        /// <summary>
        /// Event OnUcList11VMItemPropertyChanged will listen to all column check boxes
        /// It will also be useful when initialize the column check boxes list
        /// </summary>
        /// <param name="sender"></param>
        /// <param name="e"></param>
        private void OnUcList11VMItemPropertyChanged(object sender, PropertyChangedEventArgs e) {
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
        #endregion Custom Query
        #endregion PRIVATE FUNCTIONS
    }
}