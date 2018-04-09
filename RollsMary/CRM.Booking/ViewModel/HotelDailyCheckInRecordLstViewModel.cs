using CRM.Booking.BookingService;
using CRM.Booking.Service;
using CRM.Booking.View;
using CRM.Share.Helper;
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
    class HotelDailyCheckInRecordLstViewModel : ViewModelBase {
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
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<HotelDailyCheckInRecordLstViewModel>(TypeKey);
            /**************************************************************/
        }

        #region field
        private char? __agencyRoomKey;
        private char? __statusKey;
        private DateTime? __roomEndDateKey;
        private DateTime? __roomStartDateKey;
        private IBookingRepository __repository;
        private ICommand __displayDetail;
        private List<MultipleSelection<long>> __debitCounterRidXMLKeys;
        private List<MultipleSelection<string>> __debitCounterRegionXMLKeys;
        private long? __allotmentGroupRid = 0;
        private long? __hotelRidKey = 0;
        private long? __roomRidKey = 0;
        private ObservableCollection<GetHotelDailyCheckInRecordResult> __hotelDailyCheckInRecordData;
        private ObservableCollection<Option> __statusLst;
        private string __hotelRegionKey;

        #endregion private properties

        #region PROPERTY
        private SearchPanelViewModel __searchPanelVM;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (__searchPanelVM == null) {
                    // Assign ItemList later in Preload()
                    __searchPanelVM = new SearchPanelViewModel(this.FunctionCd) {
                        SearchPanelModel = new List<SearchPanelModel>(),
                        ItemList = new DataList<Option>(),
                        SelectedItem = new Option(),
                        ItemListConfig = true
                    };
                    __searchPanelVM.ShowShortSearchPanel();
                }
                return __searchPanelVM;
            }
            private set { Set(() => SearchPanelVM, ref __searchPanelVM, value); }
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

        private List<Option> __hotelLstt;
        public List<Option> HotelLst {
            get { return __hotelLstt; }
            set { Set(() => HotelLst, ref __hotelLstt, value); }
        }

        private List<GetHotelRoom_BookingResult> __hotelRoomList;
        public List<GetHotelRoom_BookingResult> HotelRoomList {
            get { return __hotelRoomList; }
            set { Set(() => HotelRoomList, ref __hotelRoomList, value); }
        }

        private List<GetRoomAllotmentNotServiceCounter_BookingResult> __hotelroomAllotmentLst;
        public List<GetRoomAllotmentNotServiceCounter_BookingResult> HotelRoomAllotmentLst {
            get { return __hotelroomAllotmentLst; }
            set { Set(() => HotelRoomAllotmentLst, ref __hotelroomAllotmentLst, value); }
        }

        private List<Option> __roomLst;
        public List<Option> RoomLst {
            get { return __roomLst; }
            set { Set(() => RoomLst, ref __roomLst, value); }
        }

        private List<Option> __roomAllotmentLst;
        public List<Option> RoomAllotmentLst {
            get { return __roomAllotmentLst; }
            set { Set(() => RoomAllotmentLst, ref __roomAllotmentLst, value); }
        }

        private DataList<Option> __serviceCounterLst;
        public DataList<Option> ServiceCounterLst {
            get { return __serviceCounterLst; }
            set { Set(() => ServiceCounterLst, ref __serviceCounterLst, value); }
        }

        private DataList<Option> __debitCounterRegionLst;
        public DataList<Option> DebitCounterRegionLst {
            get { return __debitCounterRegionLst; }
            set { Set(() => DebitCounterRegionLst, ref __debitCounterRegionLst, value); }
        }

        private DataList<Option> __hotelRegionLst;
        public DataList<Option> HotelRegionLst {
            get { return __hotelRegionLst; }
            set { Set(() => HotelRegionLst, ref __hotelRegionLst, value); }
        }

        private DataList<Option> __agencyRoomLst;
        public DataList<Option> AgencyRoomLst {
            get { return __agencyRoomLst; }
            set { Set(() => AgencyRoomLst, ref __agencyRoomLst, value); }
        }

        public ObservableCollection<GetHotelDailyCheckInRecordResult> HotelDailyCheckInRecordData {
            get { return __hotelDailyCheckInRecordData; }
            set { Set(() => HotelDailyCheckInRecordData, ref __hotelDailyCheckInRecordData, value); }
        }

        public ObservableCollection<Option> StatusLst {
            get { return __statusLst; }
            set { Set(() => StatusLst, ref __statusLst, value); }
        }

        #region Custom Query
        private CustomQueryView __customQueryData;
        public CustomQueryView CustomQueryData {
            get { return __customQueryData ?? (__customQueryData = new CustomQueryView()); }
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

        private bool __sortedCustomQueryColumnAcsc;
        public bool SortedCustomQueryColumnAcsc {
            get { return __sortedCustomQueryColumnAcsc; }
            set { Set(() => SortedCustomQueryColumnAcsc, ref __sortedCustomQueryColumnAcsc, value); }
        }

        private string __sortedCustomQueryColumnName = string.Empty;
        public string SortedCustomQueryColumnName {
            get { return __sortedCustomQueryColumnName; }
            set { Set(() => SortedCustomQueryColumnName, ref __sortedCustomQueryColumnName, value); }
        }
        #endregion
        #endregion

        #region ICOMMAND
        public ICommand DisplayDetail {
            get { return __displayDetail ?? (__displayDetail = new RelayCommand<object>((param) => DisplayDetails(param))); }
        }
        #endregion

        #region CONSTRUCTOR
        public HotelDailyCheckInRecordLstViewModel(IBookingRepository pRepository) {
            __repository = pRepository;
        }
        #endregion

        #region OVERRIDE
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.HOTELDAILYCHECKINRECORDLST;
            ModuleTitle = "HOTELDAILYCHECKINRECORDLST";
            TitleName = Lang.typeHOTELDAILYCHECKINRECORDLST_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.AddCommand, false);

            this.OnLoaded();
        }

        private async void OnLoaded() {
            this.IsBusy = true;

            await this.LoadSearchPanelData();
            this.SetCustomQuery();
            this.SearchPanelVM.ShowShortSearchPanel();

            SearchPanelVM.UcDateVM.wDate = DateTime.Now.Date;
            SearchPanelVM.UcDate2VM.wDate = DateTime.Now.Date;
            __roomEndDateKey = DateTime.Now.Date;
            __roomStartDateKey = DateTime.Now.Date;

            this.IsBusy = false;
            Run_Base_Command(CommandLst.SearchCommand);
        }

        public override async void Run_ResetCommand() {
            SearchPanelVM.Reset();

            SearchPanelVM.UcDateVM.wDate = DateTime.Now.Date;
            SearchPanelVM.UcDate2VM.wDate = DateTime.Now.Date;
            __roomEndDateKey = DateTime.Now.Date;
            __roomStartDateKey = DateTime.Now.Date;

            #region Custom Query
            CustomQueryData.StartLoadingCustomQueryView(true, FunctionCd, SearchPanelVM, LoginInfo.wUsrSysLang, typeof(GetHotelDailyCheckInRecordResult));

            SortedCustomQueryColumn = CustomQueryData.SortedColumn;
            SortedCustomQueryColumnAcsc = CustomQueryData.SortedColumnAcsc;
            SortedCustomQueryColumnName = CustomQueryData.SortedColumnName;

            GetFilterResult(SearchPanelVM.ItemList.Where(obj => obj.IsSelected).FirstOrDefault() == null);
            #endregion


            if (string.IsNullOrWhiteSpace(SearchPanelVM.SelectedItem?.Key)) {
                this.IsBusy = true;
                await this.LoadData();
                this.IsBusy = false;
            }

            base.Run_ResetCommand();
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
            //LoadData(); This command is run inside __UcPagerVM Property Changed.
            base.Run_SearchCommand();
        }

        public async override void Run_ListViewExportAllCommand(object pListView) {
            try {
                this.IsBusy = true;

                var _rp = await Task.Factory.StartNew(() => this.LoadData(1, int.MaxValue));
                var list = this.LoadDataCallback(_rp);
                if (list?.Length > 0) {
                    ExportToExcel.ExportFromListView<GetHotelDailyCheckInRecordResult>(pListView as ListView, list);
                }
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            } finally {
                this.IsBusy = false;
            }
        }
        #endregion

        #region PROPERTY CHANGED EVENTS
        private void UcList1VM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            var _roomLst = new List<Option> { new Option { Title = string.Empty, Key = "0" } };
            if (e.PropertyName == "SelectedItem") {
                if (sender != null) {
                    if (SearchPanelVM.UcList1VM.SelectedItem != null && HotelRoomList != null && HotelRoomList.Count > 0) {
                        foreach (var item in HotelRoomList) {
                            if (item.wHotelRid.ToString().Equals(SearchPanelVM.UcList1VM.SelectedItem.Key)) {
                                _roomLst.Add(new Option { Title = item.wCode + " - " + item.wName.Trim(), Key = item.RowID.ToString() });
                            }
                        }
                        RoomLst = _roomLst;
                        SearchPanelVM.UcList2VM.ItemList = RoomLst;
                        LoadRoomAllotmentNameList();
                    }
                }
            }
        }

        private void UcList2VM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            if (e.PropertyName == "SelectedItem") {
                if (sender != null) {
                    if (SearchPanelVM.UcList2VM.SelectedItem != null && HotelRoomAllotmentLst != null && HotelRoomAllotmentLst.Count > 0) {
                        RoomAllotmentLst = new List<Option>();
                        RoomAllotmentLst.Add(new Option { Title = string.Empty, Key = "0" });
                        foreach (var item in HotelRoomAllotmentLst.Where(item => item.wRoomRid.ToString().Equals(SearchPanelVM.UcList2VM.SelectedItem.Key))) {
                            RoomAllotmentLst.Add(new Option { Title = item.wCode + " - " + item.wName.Trim(), Key = item.RowID.ToString() });
                        }
                        if (SearchPanelVM.UcList2VM.SelectedItem.Key == "") {
                            foreach (var item in HotelRoomAllotmentLst) {
                                if ((RoomAllotmentLst != null && RoomAllotmentLst.Where(s => s.Key == item.RowID.ToString()).FirstOrDefault() == null)) {
                                    RoomAllotmentLst.Add(new Option { Title = item.wCode + " - " + item.wName.Trim(), Key = item.RowID.ToString() });
                                }
                            }
                        }
                        RoomAllotmentLst = RoomAllotmentLst;
                        SearchPanelVM.UcList3VM.ItemList = RoomAllotmentLst;
                    }
                }
            }
        }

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

        #region Function
        private async Task LoadSearchPanelData() {
            try {
                ObservableCollection<Option> _statusLst = null;
                DataList<Option> _hotelregionLst = null;
                DataList<Option> _debitCounterRegionLst = null;
                DataList<Option> _serviceCounterLst = null;
                DataList<Option> _agencyRoomLst = null;
                GetHotelListRp _hotelRp = null;
                GetHotelRoomRp _roomRp = null;

                await Task.Factory.StartNew(() => {
                    Parallel.Invoke(
                        () => {
                            _statusLst = Helper.Utils.GetLookupList("COMMON_STATUS", false);
                            // Null Value's Key must be " "
                            _statusLst.Insert(0, new Option { Key = " ", Title = string.Empty });
                        },
                        () => _hotelregionLst = new DataList<Option>(Helper.Utils.GetLookupList("REGION", true, true)),
                        () => _debitCounterRegionLst = new DataList<Option>(Helper.Utils.GetLookupList("REGION", false)),
                        () => _serviceCounterLst = LoadServiceCounter(),
                        () => _agencyRoomLst = LoadAgencyRoom(),
                        () => _hotelRp = LoadHotel(),
                        () => _roomRp = LoadHotelRoom());
                });

                this.StatusLst = _statusLst;
                this.HotelRegionLst = _hotelregionLst;
                this.DebitCounterRegionLst = _debitCounterRegionLst;
                this.ServiceCounterLst = _serviceCounterLst;
                this.AgencyRoomLst = _agencyRoomLst;
                this.LoadHotelCallback(_hotelRp);
                this.LoadHotelRoomCallback(_roomRp);
                this.RoomAllotmentLst = new List<Option>() { new Option { Title = string.Empty, Key = "0" } };

                this.SearchPanelVM = this.GetSearchVM();
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }
        }

        private GetHotelListRp LoadHotel() {
            var _rt = new GetHotelListRt() {
                pIsLoadBaseHotel = '1',
                bPageNum = 1,
                bPageSize = int.MaxValue,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return __repository.GetHotelList(_rt);
        }

        private void LoadHotelCallback(GetHotelListRp _rp) {
            if (_rp?.msg == "OK" && _rp.wLst?.Length > 0) {
                var list = new List<Option>() { new Option { Title = string.Empty, Key = "0" } };
                list.AddRange(_rp.wLst.Select(item => new Option { Title = item.wCode + " - " + item.wName, Key = item.RowID.ToString() }));

                this.HotelLst = list;
            }
        }

        private GetHotelRoomRp LoadHotelRoom() {
            var request = new GetHotelRoomRt() {
                pStatus = ' ',
                bPageNum = 1,
                bPageSize = int.MaxValue,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return __repository.GetHotelRoom(request);

        }

        private void LoadHotelRoomCallback(GetHotelRoomRp _rp) {
            if (_rp?.msg == "OK" && _rp.wLst?.Length > 0)
                HotelRoomList = _rp.wLst.ToList();

            this.RoomLst = new List<Option> { new Option { Title = string.Empty, Key = "0" } };
        }

        private DataList<Option> LoadServiceCounter() {
            var _serviceCounterLst = new DataList<Option>();

            if (SysInfo.mServiceCounter?.Count > 0)
                _serviceCounterLst.AddRange(SysInfo.mServiceCounter.Select(item => new Option { Title = item.wCode + " - " + item.wName, Key = item.RowID.ToString() }));

            return _serviceCounterLst;
        }

        private DataList<Option> LoadAgencyRoom() {
            var _agencyRoomLst = new DataList<Option> { new Option { Title = string.Empty, Key = " " } };

            if (CRMYesNoOptionLst.Options?.Count > 0)
                _agencyRoomLst.AddRange(CRMYesNoOptionLst.Options);

            return _agencyRoomLst;
        }

        private async void LoadRoomAllotmentNameList() {
            var _roomAllotmentLst = new List<Option>() { new Option { Title = string.Empty, Key = "0" } };

            if (SearchPanelVM.UcList1VM.Key != "0") {
                var _rt = new GetRoomAllotmentRt() {
                    pStatus = ' ',
                    bPageNum = 1,
                    bPageSize = int.MaxValue,
                    pwHotelRid = Convert.ToInt64(SearchPanelVM.UcList1VM.Key),
                    bIp = LoginInfo.wCurrentIp
                };

                var _rp = await Task.Factory.StartNew(() => __repository.GetRoomAllotmentNoServiceCounter(_rt));
                if (_rp?.msg == "OK" && _rp.wLst?.Length > 0)
                    HotelRoomAllotmentLst = _rp.wLst.ToList();
                else
                    HotelRoomAllotmentLst?.Clear();

                foreach (var item in HotelRoomAllotmentLst) {
                    if (_roomAllotmentLst.FirstOrDefault(x => x.Key == item.RowID.ToString()) == null) {
                        _roomAllotmentLst.Add(new Option { Title = item.wCode + " - " + item.wName.Trim(), Key = item.RowID.ToString() });
                    }
                }
            }

            RoomAllotmentLst = _roomAllotmentLst;
            SearchPanelVM.UcList3VM.ItemList = RoomAllotmentLst;
        }

        private async Task LoadData() {
            try {
                var _rp = await Task.Factory.StartNew(() => this.LoadData(UcPagerVM.PageNum, UcPagerVM.PageSize));
                var list = this.LoadDataCallback(_rp);
                if (list?.Length > 0) {
                    HotelDailyCheckInRecordData = new ObservableCollection<GetHotelDailyCheckInRecordResult>(list);
                    UcPagerVM.RecordCount = HotelDailyCheckInRecordData.FirstOrDefault()?.wRecordCount ?? 0;

                    SearchPanelVM.ShowShortSearchPanel();
                } else {
                    HotelDailyCheckInRecordData?.Clear();
                    UcPagerVM.RecordCount = 0;

                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }
        }

        private GetHotelDailyCheckInRecordRp LoadData(int pageNum, int pageSize) {
            var _rt = new GetHotelDailyCheckInRecordListRt() {
                pHotelRid = __hotelRidKey,
                pRoomRid = __roomRidKey,
                pAllotmentGroupRid = __allotmentGroupRid,
                pRoomStartDate = __roomStartDateKey,
                pRoomEndDate = __roomEndDateKey,
                pDebitCounterRegionXML = __debitCounterRegionXMLKeys.ToArray(),
                pDebitCounterRidXML = __debitCounterRidXMLKeys.ToArray(),
                pHotelRegion = __hotelRegionKey,
                pAgencyRoom = __agencyRoomKey,
                pStatus = __statusKey,
                pSort = SortedCustomQueryColumn,
                pLangCd = LoginInfo.wUsrSysLang,
                bPageNum = pageNum,
                bPageSize = pageSize,
                bIp = LoginInfo.wCurrentIp,
                pRoomStartDt = __roomStartDateKey?.ToString(ConstantString.STR_DATETIME),
                pRoomEndDt = __roomEndDateKey?.ToString(ConstantString.STR_DATETIME)
            };

            return __repository.GetHotelDailyCheckInRecordList(_rt);
        }

        private GetHotelDailyCheckInRecordResult[] LoadDataCallback(GetHotelDailyCheckInRecordRp _rp) {
            GetHotelDailyCheckInRecordResult[] list = null;

            if (_rp.msg == "OK") {
                if (_rp.wRecordCount > 0) {
                    list = _rp.wLst;

                    string _sort = UcPagerVM.SortParam ?? "";
                    if (!string.IsNullOrEmpty(_sort)) {
                        if (_sort.IndexOf("|wBookingDate_DESC|") == 0) {
                            list = list.OrderByDescending(s => s.wBookingDate).ToArray();
                        } else if (_sort.IndexOf("|wBookingDate|") == 0) {
                            list = list.OrderBy(s => s.wBookingDate).ToArray();
                        } else if (_sort.IndexOf("|wHotelName_DESC|") == 0) {
                            list = list.OrderByDescending(s => s.wHotelName).ToArray();
                        } else if (_sort.IndexOf("|wHotelName|") == 0) {
                            list = list.OrderBy(s => s.wHotelName).ToArray();
                        } else if (_sort.IndexOf("|wRoomType_DESC|") == 0) {
                            list = list.OrderByDescending(s => s.wRoomType).ToArray();
                        } else if (_sort.IndexOf("|wRoomType|") == 0) {
                            list = list.OrderBy(s => s.wRoomType).ToArray();
                        } else if (_sort.IndexOf("|wAllotmentType_DESC|") == 0) {
                            list = list.OrderByDescending(s => s.wAllotmentType).ToArray();
                        } else if (_sort.IndexOf("|wAllotmentType|") == 0) {
                            list = list.OrderBy(s => s.wAllotmentType).ToArray();
                        } else if (_sort.IndexOf("|wExtent_DESC|") == 0) {
                            list = list.OrderByDescending(s => s.wExtent).ToArray();
                        } else if (_sort.IndexOf("|wExtent|") == 0) {
                            list = list.OrderBy(s => s.wExtent).ToArray();
                        } else if (_sort.IndexOf("|wDismiss_DESC|") == 0) {
                            list = list.OrderByDescending(s => s.wDismiss).ToArray();
                        } else if (_sort.IndexOf("|wDismiss|") == 0) {
                            list = list.OrderBy(s => s.wDismiss).ToArray();
                        } else if (_sort.IndexOf("|wUpdByCName_DESC|") == 0) {
                            list = list.OrderByDescending(s => s.wUpdByCName).ToArray();
                        } else if (_sort.IndexOf("|wUpdByCName|") == 0) {
                            list = list.OrderBy(s => s.wUpdByCName).ToArray();
                        } else if (_sort.IndexOf("|wUpdDt_DESC|") == 0) {
                            list = list.OrderByDescending(s => s.wUpdDt).ToArray();
                        } else if (_sort.IndexOf("|wUpdDt|") == 0) {
                            list = list.OrderBy(s => s.wUpdDt).ToArray();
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

        private void GetFilterResult(bool pIsInit) {
            __agencyRoomKey = null;
            __allotmentGroupRid = null;
            __debitCounterRegionXMLKeys = new List<MultipleSelection<string>>();
            __debitCounterRidXMLKeys = new List<MultipleSelection<long>>();
            __hotelRegionKey = null;
            __hotelRidKey = null;
            __roomEndDateKey = null;
            __roomRidKey = null;
            __roomStartDateKey = null;
            __statusKey = null;

            if (!pIsInit) {
                if (SearchPanelVM.SelectedItem?.Key == "HOTELDAILYCHECKINRECORDLST_GROUPLASTDAY" || SearchPanelVM.SelectedItem?.Key == "HOTELDAILYCHECKINRECORDLST_MACAULASTDAY") {
                    SearchPanelVM.UcDateVM.wDate = DateTime.Now.AddDays(-1);
                    SearchPanelVM.UcDate2VM.wDate = DateTime.Now.AddDays(-1);
                }
                if (SearchPanelVM.SelectedItem?.Key == "HOTELDAILYCHECKINRECORDLST_GROUPCURRENT" || SearchPanelVM.SelectedItem?.Key == "HOTELDAILYCHECKINRECORDLST_MACAUCURRENT") {
                    SearchPanelVM.UcDateVM.wDate = DateTime.Now;
                    SearchPanelVM.UcDate2VM.wDate = DateTime.Now;
                }
                __hotelRidKey = long.Parse(SearchPanelVM.UcList1VM.Key);
                __roomRidKey = long.Parse(SearchPanelVM.UcList2VM.Key);
                __allotmentGroupRid = long.Parse(SearchPanelVM.UcList3VM.Key);
                __hotelRegionKey = SearchPanelVM.UcList6VM.Key;
                __agencyRoomKey = char.Parse(SearchPanelVM.UcList7VM.Key);
                __statusKey = char.Parse(SearchPanelVM.UcList8VM.Key);

                if (SearchPanelVM.UcDateVM.wDate != null)
                    __roomStartDateKey = SearchPanelVM.UcDateVM.wDate.Value.Date;

                if (SearchPanelVM.UcDate2VM.wDate != null)
                    __roomEndDateKey = SearchPanelVM.UcDate2VM.wDate.Value.Date;

                SearchPanelVM.UcList4VM.ItemList.Where(obj => obj.IsSelected == true).ToList().ForEach(obj => { __debitCounterRegionXMLKeys.Add(new MultipleSelection<string>() { SelectionItem = obj.Key }); });

                SearchPanelVM.UcList5VM.ItemList.Where(obj => obj.IsSelected == true).ToList().ForEach(obj => { __debitCounterRidXMLKeys.Add(new MultipleSelection<long>() { SelectionItem = long.Parse(obj.Key) }); });
            }
        }

        private async void DisplayDetails(object pRecord) {
            GetHotelDailyCheckInRecordResult result = pRecord as GetHotelDailyCheckInRecordResult;
            ModelBase _param = new ModelBase() { bRowID = result.RowID, bData = result, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.HOTELDAILYCHECKINRECORDDTL };
            CreatePopup(typeof(HotelDailyCheckInRecordDtlView), "", _param, true, ActionType.UPDATE);
            this.IsBusy = true;
            await this.LoadData();
            this.IsBusy = false;
        }

        private SearchPanelViewModel GetSearchVM() {
            var _spvm = new SearchPanelViewModel(this.FunctionCd) {
                SearchPanelModel = new List<SearchPanelModel>(),
                ItemList = new DataList<Option>(),
                SelectedItem = new Option(),
                ItemListConfig = true
            };

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pHotelRid",
                    pControl = SearchControl.UcList1,
                    pSeq = 1,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = HotelLst,
                    pUcList_ItemListName = Lang.wHotel,
                    pUcList_SelectionMode = SelectionMode.Single,
                    pUcList_ShowType = UcListShowType.ComboBox,
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pRoomRid",
                    pControl = SearchControl.UcList2,
                    pSeq = 2,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = RoomLst,
                    pUcList_ItemListName = Lang.txtQueryHotelRoomName,
                    pUcList_SelectionMode = SelectionMode.Single,
                    pUcList_ShowType = UcListShowType.ComboBox
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pAllotmentGroupRid",
                    pControl = SearchControl.UcList3,
                    pSeq = 3,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = RoomAllotmentLst,
                    pUcList_ItemListName = Lang.wAllotment,
                    pUcList_SelectionMode = SelectionMode.Single,
                    pUcList_ShowType = UcListShowType.ComboBox
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pRoomStartDate",
                    pControl = SearchControl.Date,
                    pSeq = 4,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pDate_DateText = Lang.wDateFrom,
                    pDateIsShowDate = true
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pRoomEndDate",
                    pControl = SearchControl.Date2,
                    pSeq = 5,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pDate_DateText = Lang.wDateTo,
                    pDateIsShowDate = true
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pDebitCounterRegionXML",
                    pControl = SearchControl.UcList4,
                    pSeq = 6,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = DebitCounterRegionLst.ToList(),
                    pUcList_ItemListName = Lang.txtQueryDebitServiceCounterRegion,
                    pUcList_SelectionMode = SelectionMode.Multiple,
                    pUcList_ShowType = UcListShowType.ListBox
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pDebitCounterRidXML",
                    pControl = SearchControl.UcList5,
                    pSeq = 7,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = ServiceCounterLst.ToList(),
                    pUcList_ItemListName = Lang.txtQueryDebitServiceCounter,
                    pUcList_SelectionMode = SelectionMode.Multiple,
                    pUcList_ShowType = UcListShowType.ListBox
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pHotelRegion",
                    pControl = SearchControl.UcList6,
                    pSeq = 8,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = HotelRegionLst.ToList(),
                    pUcList_ItemListName = Lang.txtQueryHotelRegion,
                    pUcList_SelectionMode = SelectionMode.Single,
                    pUcList_ShowType = UcListShowType.ComboBox
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "pAgencyRoom",
                    pControl = SearchControl.UcList7,
                    pSeq = 9,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = AgencyRoomLst.ToList(),
                    pUcList_ItemListName = Lang.txtQueryAgencyRoom,
                    pUcList_SelectionMode = SelectionMode.Single,
                    pUcList_ShowType = UcListShowType.ComboBox
                });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pControl = SearchControl.UcList8,
                    pUcList_ItemListName = Lang.wStatus,
                    pVisibility = true,
                    pSeq = 10,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = StatusLst.ToList(),
                    pUcList_SelectionMode = SelectionMode.Single,
                    pUcList_ShowType = UcListShowType.ComboBox
                });

            // Assign ItemList later in Preload()
            // Name must be CustomQueryView
            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pName = "CustomQueryView",
                    pControl = SearchControl.UcList9,
                    pUcList_ItemListName = Lang.txtVisibleColumn,
                    pVisibility = true,
                    pSeq = 11,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = new List<Option>(),
                    pUcList_SelectionMode = SelectionMode.Multiple,
                    pUcList_ShowType = UcListShowType.CheckBox
                });

            _spvm.UcList1VM.PropertyChanged += UcList1VM_PropertyChanged;
            _spvm.UcList2VM.PropertyChanged += UcList2VM_PropertyChanged;

            return _spvm;
        }

        #region Custom Query
        private void SetCustomQuery() {
            CustomQueryData.VisibleColumn = new Option();
            CustomQueryData.VisibleColumn.PropertyChanged -= OnUcList9VMItemPropertyChanged;
            CustomQueryData.VisibleColumn.PropertyChanged += OnUcList9VMItemPropertyChanged;
            CustomQueryData.StartLoadingCustomQueryView(true, FunctionCd, SearchPanelVM, LoginInfo.wUsrSysLang, typeof(GetHotelDailyCheckInRecordResult));

            //Avoid repeating property change after StartLoadingCustomQueryView
            SearchPanelVM.PropertyChanged -= SPVM_PropertyChanged;
            SearchPanelVM.PropertyChanged += SPVM_PropertyChanged;

            if (SearchPanelVM.ItemList.Where(obj => obj.IsSelected).FirstOrDefault() != null)
                AddPropertyChangedForColumnCheckBox();

            SortedCustomQueryColumn = CustomQueryData.SortedColumn;
            SortedCustomQueryColumnAcsc = CustomQueryData.SortedColumnAcsc;
            SortedCustomQueryColumnName = CustomQueryData.SortedColumnName;

            GetFilterResult(SearchPanelVM.ItemList.Where(obj => obj.IsSelected).FirstOrDefault() == null);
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

        /// <summary>
        /// Event OnSPVMSelectedItemPropertyChanged will handle category selection
        /// However, reset will also trigger this method
        /// </summary>
        /// <param name="sender"></param>
        /// <param name="e"></param>
        private void OnSPVMSelectedItemPropertyChanged(object sender, PropertyChangedEventArgs e) {
            try {
                CustomQueryData.StartLoadingCustomQueryView(false, FunctionCd, SearchPanelVM, LoginInfo.wUsrSysLang, typeof(GetHotelDailyCheckInRecordResult), "", 0, (sender as Option).Key);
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
        /// Method AddPropertyChangedForColumnCheckBox add handler for all check boxes
        /// </summary>
        private void AddPropertyChangedForColumnCheckBox() {
            try {
                foreach (Option _item in SearchPanelVM.UcList9VM.ItemList.ToList()) {
                    _item.PropertyChanged -= OnUcList9VMItemPropertyChanged;
                    _item.PropertyChanged += OnUcList9VMItemPropertyChanged;
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }

        /// <summary>
        /// Event OnUcList9VMItemPropertyChanged will listen to all column check boxes
        /// It will also be useful when initialize the column check boxes list
        /// </summary>
        /// <param name="sender"></param>
        /// <param name="e"></param>
        private void OnUcList9VMItemPropertyChanged(object sender, PropertyChangedEventArgs e) {
            try {
                VisibleCustomColumn = null;
                VisibleCustomColumn = sender as Option;
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }
        #endregion
        #endregion
    }
}
