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
using RollsMary.Share.Helper;
using RollsMary.Share.Helper.Report;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.ComponentModel;
using System.Linq;
using System.Threading;
using System.Threading.Tasks;
using System.Windows.Controls;
using System.Windows.Input;

namespace CRM.Booking.ViewModel {
    public class HotelDailyCheckInRecordLstViewModel : ViewModelBase {
        #region CLEANUP
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__ucPagerVM != null) {
                __ucPagerVM.PropertyChanged -= UcPagerVM_PropertyChanged;
                __ucPagerVM.Cleanup();
            }

            SearchPanelVM.Cleanup();

            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<HotelDailyCheckInRecordLstViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion

        #region PRIVATE VARIABLES
        private IBookingRepository __repository;

        // 刷新操作是否已執行
        private bool __isResetSearchDone = false;

        private long? __hotelRidKey = 0;
        private long? __roomRidKey = 0;
        private long? __allotmentGroupRid = 0;
        private char? __agencyRoomKey;
        private char? __statusKey;
        private string __hotelRegionKey;
        private DateTime? __roomEndDateKey;
        private DateTime? __roomStartDateKey;
        private List<MultipleSelection<long>> __debitCounterRidXMLKeys;
        private List<MultipleSelection<string>> __debitCounterRegionXMLKeys;
        #endregion

        #region PROPERTY
        private SearchPanelViewModel __searchPanelVM;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (__searchPanelVM == null) {
                    __searchPanelVM = new SearchPanelViewModel(this.FunctionCd) {
                        SearchPanelModel = new List<SearchPanelModel>()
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

        private ObservableCollection<GetHotelDailyCheckInRecordResult> __hotelDailyCheckInLst;
        public ObservableCollection<GetHotelDailyCheckInRecordResult> HotelDailyCheckInLst {
            get { return __hotelDailyCheckInLst; }
            set { Set(() => HotelDailyCheckInLst, ref __hotelDailyCheckInLst, value); }
        }

        private ObservableCollection<GetHotelRoom_BookingResult> __hotelRoomLst;
        public ObservableCollection<GetHotelRoom_BookingResult> HotelRoomLst {
            get { return __hotelRoomLst; }
            set { Set(() => HotelRoomLst, ref __hotelRoomLst, value); }
        }

        private ObservableCollection<GetRoomAllotmentNotServiceCounter_BookingResult> __hotelRoomAllotmentLst;
        public ObservableCollection<GetRoomAllotmentNotServiceCounter_BookingResult> HotelRoomAllotmentLst {
            get { return __hotelRoomAllotmentLst ?? (__hotelRoomAllotmentLst = new ObservableCollection<GetRoomAllotmentNotServiceCounter_BookingResult>()); }
            set { Set(() => HotelRoomAllotmentLst, ref __hotelRoomAllotmentLst, value); }
        }

        private ObservableCollection<Option> __YNLst;
        public ObservableCollection<Option> YNLst {
            get { return __YNLst; }
            set { Set(() => YNLst, ref __YNLst, value); }
        }

        private ObservableCollection<Option> __hotelLst;
        public ObservableCollection<Option> HotelLst {
            get { return __hotelLst; }
            set { Set(() => HotelLst, ref __hotelLst, value); }
        }

        private ObservableCollection<Option> __serviceCounterLst;
        public ObservableCollection<Option> ServiceCounterLst {
            get { return __serviceCounterLst; }
            set { Set(() => ServiceCounterLst, ref __serviceCounterLst, value); }
        }

        private ObservableCollection<Option> __debitCounterRegionLst;
        public ObservableCollection<Option> DebitCounterRegionLst {
            get { return __debitCounterRegionLst; }
            set { Set(() => DebitCounterRegionLst, ref __debitCounterRegionLst, value); }
        }

        private ObservableCollection<Option> __hotelRegionLst;
        public ObservableCollection<Option> HotelRegionLst {
            get { return __hotelRegionLst; }
            set { Set(() => HotelRegionLst, ref __hotelRegionLst, value); }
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
        private ICommand __showCheckInDetailCommand;
        public ICommand ShowCheckInDetailCommand {
            get { return __showCheckInDetailCommand ?? (__showCheckInDetailCommand = new RelayCommand<GetHotelDailyCheckInRecordResult>(ShowCheckInDetail)); }
        }

        public RelayCommand ShowNameColumnCommand { get; private set; }

        private bool __VisNameColumn = false;

        public bool VisNameColumn {
            get { return __VisNameColumn; }
            set { Set(() => VisNameColumn, ref __VisNameColumn, value); }
        }

        public RelayCommand ShowReqNameColumnCommand { get; private set; }

        private bool __VisReqNameColumn = false;

        public bool VisReqNameColumn {
            get { return __VisReqNameColumn; }
            set { Set(() => VisReqNameColumn, ref __VisReqNameColumn, value); }
        }

        
        #endregion

        #region CONSTRUCTOR
        public HotelDailyCheckInRecordLstViewModel(IBookingRepository pRepository) {
            __repository = pRepository;
            ShowNameColumnCommand = new RelayCommand(OnShowNameColumnCommand);
            ShowReqNameColumnCommand = new RelayCommand(OnShowReqNameColumnCommand);
        }
        #endregion

        #region OVERRIDE
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.HOTELDAILYCHECKINRECORDLST;
            ModuleTitle = "HOTELDAILYCHECKINRECORDLST";
            TitleName = Lang.typeHOTELDAILYCHECKINRECORDLST_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.AddCommand, false);

            this.SearchStr = null;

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

        public override void Run_ResetCommand() {
            this.__isResetSearchDone = false;

            SearchPanelVM.Reset();

            this.ResetCustomQuery();
            this.SetDateCustomQuery();

            // 如果ResetCustomQuery已經搜索過一次，就不再進行搜索
            if (!this.__isResetSearchDone)
                Run_Base_Command(CommandLst.SearchCommand);
        }

        public override void Run_SearchCommand() {
            GetFilterResult(false);
            SearchStr = SearchPanelVM.GetSearchStr();

            UcPagerVM.PageNum = 1;
        }

        public async override void Run_ListViewExportAllCommand(object pListView) {
            try {
                this.IsBusy = true;

                var _rp = await Task.Run(() => this.LoadData(1, int.MaxValue));
                var list = this.LoadDataCallback(_rp);
                if (list?.Length > 0)
                    ExportToExcel.ExportFromListView<GetHotelDailyCheckInRecordResult>(pListView as ListView, list);
            } catch (Exception e) {
                ShowMessage(DialogType.Error, e.Message);
            } finally {
                this.IsBusy = false;
            }
        }
        #endregion

        #region PROPERTY CHANGED EVENTS
        private async void UcPagerVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    // 翻頁時，如果搜索條件有改變，必須要輸入行動碼才能Load數據
                    if (SearchStr != SearchPanelVM.GetSearchStr()) {
                        Run_Base_Command(CommandLst.SearchCommand);
                    } else {
                        this.IsBusy = true;
                        await this.LoadData();
                        this.IsBusy = false;
                    }
                    break;
            }
        }

        // 酒店
        private void UcList1VM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            if (e.PropertyName == "SelectedItem") {
                var _roomLst = new List<Option> { new Option { Title = string.Empty, Key = "0" } };

                if (SearchPanelVM.UcList1VM.SelectedItem != null && HotelRoomLst?.Count > 0) {
                    var _lst = HotelRoomLst.Where(item => item.wHotelRid.ToString() == SearchPanelVM.UcList1VM.SelectedItem.Key);
                    _roomLst.AddRange(_lst.Select(item => new Option { Title = item.wCode + " - " + item.wName.Trim(), Key = item.RowID.ToString() }));
                }

                SearchPanelVM.UcList2VM.ItemList = _roomLst;
                LoadRoomAllotmentLst();
            }
        }

        private void UcList2VM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            if (e.PropertyName == "SelectedItem") {
                var _roomAllotmentLst = new List<Option> { new Option { Title = string.Empty, Key = "0" } };

                if (SearchPanelVM.UcList2VM.SelectedItem != null && HotelRoomAllotmentLst?.Count > 0) {
                    var _lst = HotelRoomAllotmentLst.Where(item => string.IsNullOrWhiteSpace(SearchPanelVM.UcList2VM.SelectedItem.Key) || item.wRoomRid.ToString() == SearchPanelVM.UcList2VM.SelectedItem.Key);
                    _roomAllotmentLst.AddRange(_lst.Select(item => new Option { Title = item.wCode + " - " + item.wName.Trim(), Key = item.RowID.ToString() }).Distinct());
                }

                SearchPanelVM.UcList3VM.ItemList = _roomAllotmentLst;
            }
        }
        #endregion

        #region Load Data
        private async Task LoadSearchPanelData() {
            try {
                ObservableCollection<Option> _YNLst = null;
                ObservableCollection<Option> _hotelLst = null;
                ObservableCollection<GetHotelRoom_BookingResult> _roomLst = null;
                ObservableCollection<Option> _serviceCounterLst = null;
                ObservableCollection<Option> _statusLst = null;
                ObservableCollection<Option> _hotelRegionLst = null;
                ObservableCollection<Option> _debitCounterRegionLst = null;

                await Task.Run(() => {
                    Parallel.Invoke(
                        () => Thread.Sleep(500), // 此處要加個延時，否則線程切換會導致界面卡比較長時間
                        () => _YNLst = LoadYNLst(),
                        () => _hotelLst = LoadHotel(),
                        () => _roomLst = LoadHotelRoom(),
                        () => _serviceCounterLst = LoadServiceCounter(),
                        () => _statusLst = Helper.Utils.GetLookupList("COMMON_STATUS", true),
                        () => _hotelRegionLst = Helper.Utils.GetLookupList("REGION", true, true),
                        () => _debitCounterRegionLst = Helper.Utils.GetLookupList("REGION", false));
                });

                this.YNLst = _YNLst;
                this.HotelLst = _hotelLst;
                this.HotelRoomLst = _roomLst;
                this.ServiceCounterLst = _serviceCounterLst;

                this.StatusLst = _statusLst;
                this.HotelRegionLst = _hotelRegionLst;
                this.DebitCounterRegionLst = _debitCounterRegionLst;

                this.SearchPanelVM = this.GetSearchPanelVM();
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }
        }

        private ObservableCollection<Option> LoadHotel() {
            var _lst = new ObservableCollection<Option>() { new Option { Title = string.Empty, Key = "0" } };

            var _rt = new GetHotelListRt() {
                pOnlyBaseHotel = 'Y',
                pBookingRid = 0,
                bIp = LoginInfo.wCurrentIp
            };

            var _rp = __repository.GetHotelList(_rt);
            _lst.AddRange(_rp?.wLst?.Where(item => item.wStatus == 'A').Select(item => new Option { Title = item.wCode + " - " + item.wName, Key = item.RowID.ToString() }));

            return _lst;
        }

        private ObservableCollection<GetHotelRoom_BookingResult> LoadHotelRoom() {
            var request = new GetHotelRoomRt() {
                pStatus = ' ',
                pLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            var _rp = __repository.GetHotelRoom(request);

            var _lst = new ObservableCollection<GetHotelRoom_BookingResult>();
            _lst.AddRange(_rp?.wLst.Where(item => item.wStatus == 'A'));

            return _lst;
        }

        private ObservableCollection<Option> LoadYNLst() {
            var _YNLst = new ObservableCollection<Option> { new Option { Title = string.Empty, Key = string.Empty } };
            _YNLst.AddRange(CRMYesNoOptionLst.Options);

            return _YNLst;
        }

        private ObservableCollection<Option> LoadServiceCounter() {
            var _lst = new ObservableCollection<Option>();
            _lst.AddRange(SysInfo.mServiceCounter?.Select(item => new Option { Title = item.wCode + " - " + item.wName, Key = item.RowID.ToString() }));

            return _lst;
        }

        private async void LoadRoomAllotmentLst() {
            HotelRoomAllotmentLst.Clear();

            var _roomAllotmentLst = new List<Option>() { new Option { Title = string.Empty, Key = "0" } };

            // 酒店
            if ((SearchPanelVM.UcList1VM?.Key).IsNull("0") != "0") {
                var _rt = new GetRoomAllotmentNoServiceCounterRt() {
                    pStatus = ' ',
                    bPageNum = 1,
                    bPageSize = int.MaxValue,
                    pHotelRid = SearchPanelVM.UcList1VM.Key.TryParse<long>(),
                    bIp = LoginInfo.wCurrentIp
                };

                var _rp = await Task.Run(() => __repository.GetRoomAllotmentNoServiceCounter(_rt));
                HotelRoomAllotmentLst.AddRange(_rp?.wLst);

                _roomAllotmentLst.AddRange(HotelRoomAllotmentLst.Where(item => item.wStatus == 'A').Select(item => new Option { Title = item.wCode + " - " + item.wName.Trim(), Key = item.RowID.ToString() }).Distinct());
            }

            SearchPanelVM.UcList3VM.ItemList = _roomAllotmentLst;
        }

        private async Task LoadData() {
            try {
                var _rp = await Task.Run(() => this.LoadData(UcPagerVM.PageNum, UcPagerVM.PageSize));
                var list = this.LoadDataCallback(_rp);
                if (list?.Length > 0) {
                    HotelDailyCheckInLst = new ObservableCollection<GetHotelDailyCheckInRecordResult>(list);
                    UcPagerVM.RecordCount = HotelDailyCheckInLst.First().wRecordCount ?? 0;

                    SearchPanelVM.ShowShortSearchPanel();
                } else {
                    HotelDailyCheckInLst?.Clear();
                    UcPagerVM.RecordCount = 0;
                }
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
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
                bSort = SortedCustomQueryColumn,
                pRoomStartDt = __roomStartDateKey?.ToString(ConstantString.STR_DATETIME),
                pRoomEndDt = __roomEndDateKey?.ToString(ConstantString.STR_DATETIME),
                bPageNum = pageNum,
                bPageSize = pageSize,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp,
            };

            return __repository.GetHotelDailyCheckInRecordList(_rt);
        }

        private GetHotelDailyCheckInRecordResult[] LoadDataCallback(GetHotelDailyCheckInRecordRp _rp) {
            GetHotelDailyCheckInRecordResult[] list = null;

            if (_rp.msg == "OK") {
                if (_rp.wLst?.Length > 0) {
                    list = _rp.wLst;

                    string _sort = UcPagerVM.SortParam.IsNull(string.Empty);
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
                ShowMessage(DialogType.Error, _rp.msg);
            }

            return list;
        }
        #endregion

        #region PRIVATE FUNCTIONS
        private async void ShowCheckInDetail(GetHotelDailyCheckInRecordResult result) {
            ModelBase _param = new ModelBase() {
                bRowID = result.RowID,
                bData = result,
                bActionType = ActionType.UPDATE,
                bFunctionCd = ViewModelCode.HOTELDAILYCHECKINRECORDDTL
            };
            CreatePopup(typeof(HotelDailyCheckInRecordDtlView), string.Empty, _param, true, ActionType.UPDATE);

            this.IsBusy = true;
            await this.LoadData();
            this.IsBusy = false;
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
                __hotelRidKey = long.Parse(SearchPanelVM.UcList1VM.Key);
                __roomRidKey = long.Parse(SearchPanelVM.UcList2VM.Key);
                __allotmentGroupRid = long.Parse(SearchPanelVM.UcList3VM.Key);
                __hotelRegionKey = SearchPanelVM.UcList6VM.Key;
                __agencyRoomKey = SearchPanelVM.UcList7VM.Key.TryParse<char>(' ');
                __statusKey = SearchPanelVM.UcList8VM.Key.TryParse<char>(' ');

                if (SearchPanelVM.UcDateVM.wDate != null)
                    __roomStartDateKey = SearchPanelVM.UcDateVM.wDate.Value.Date;

                if (SearchPanelVM.UcDate2VM.wDate != null)
                    __roomEndDateKey = SearchPanelVM.UcDate2VM.wDate.Value.Date;

                SearchPanelVM.UcList4VM.ItemList.Where(item => item.IsSelected).Foreach(item => { __debitCounterRegionXMLKeys.Add(new MultipleSelection<string>() { SelectionItem = item.Key }); });

                SearchPanelVM.UcList5VM.ItemList.Where(item => item.IsSelected).Foreach(item => { __debitCounterRidXMLKeys.Add(new MultipleSelection<long>() { SelectionItem = long.Parse(item.Key) }); });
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
                    pName = "pHotelRid",
                    pControl = SearchControl.UcList1,
                    pSeq = 1,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = HotelLst.ToList(),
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
                    pUcList_ItemList = new List<Option> { new Option { Title = string.Empty, Key = "0" } },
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
                    pUcList_ItemList = new List<Option>() { new Option { Title = string.Empty, Key = "0" } },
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
                    pUcList_ItemList = YNLst.ToList(),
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
        #endregion

        #region Custom Query
        private void SetCustomQuery() {
            CustomQueryData.VisibleColumn = new Option();
            CustomQueryData.VisibleColumn.PropertyChanged -= OnUcList9VMItemPropertyChanged;
            CustomQueryData.VisibleColumn.PropertyChanged += OnUcList9VMItemPropertyChanged;
            CustomQueryData.StartLoadingCustomQueryView(true, FunctionCd, SearchPanelVM, LoginInfo.wUsrSysLang, typeof(GetHotelDailyCheckInRecordResult));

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

        private void ResetCustomQuery() {
            CustomQueryData.StartLoadingCustomQueryView(true, FunctionCd, SearchPanelVM, LoginInfo.wUsrSysLang, typeof(GetHotelDailyCheckInRecordResult));

            SortedCustomQueryColumn = CustomQueryData.SortedColumn;
            SortedCustomQueryColumnAcsc = CustomQueryData.SortedColumnAcsc;
            SortedCustomQueryColumnName = CustomQueryData.SortedColumnName;

            GetFilterResult(SearchPanelVM.ItemList.FirstOrDefault(item => item.IsSelected) == null);
        }

        private void SetDateCustomQuery() {
            if (SearchPanelVM.SelectedItem?.Key == "HOTELDAILYCHECKINRECORDLST_GROUPLASTDAY" || SearchPanelVM.SelectedItem?.Key == "HOTELDAILYCHECKINRECORDLST_MACAULASTDAY") {
                SearchPanelVM.UcDateVM.wDate = DateTime.Now.AddDays(-1);
                SearchPanelVM.UcDate2VM.wDate = DateTime.Now.AddDays(-1);
            }
            if (SearchPanelVM.SelectedItem?.Key == "HOTELDAILYCHECKINRECORDLST_GROUPCURRENT" || SearchPanelVM.SelectedItem?.Key == "HOTELDAILYCHECKINRECORDLST_MACAUCURRENT") {
                SearchPanelVM.UcDateVM.wDate = DateTime.Now;
                SearchPanelVM.UcDate2VM.wDate = DateTime.Now;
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
                CustomQueryData.StartLoadingCustomQueryView(false, FunctionCd, SearchPanelVM, LoginInfo.wUsrSysLang, typeof(GetHotelDailyCheckInRecordResult), "", 0, (sender as Option).Key);
                if ((sender as Option).Key != "")
                    AddPropertyChangedForColumnCheckBox();

                SortedCustomQueryColumn = CustomQueryData.SortedColumn;
                SortedCustomQueryColumnAcsc = CustomQueryData.SortedColumnAcsc;
                SortedCustomQueryColumnName = CustomQueryData.SortedColumnName;

                SearchPanelVM.RefreshLayout();
                this.SetDateCustomQuery();

                Run_Base_Command(CommandLst.SearchCommand);

                this.__isResetSearchDone = true;
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }

        /// <summary>
        /// Method AddPropertyChangedForColumnCheckBox add handler for all check boxes
        /// </summary>
        private void AddPropertyChangedForColumnCheckBox() {
            try {
                foreach (Option _item in SearchPanelVM.UcList9VM.ItemList) {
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
            VisibleCustomColumn = sender as Option;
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

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            if (pActionType == "SEARCH_SECRET" && pFunctionCd == ViewModelCode.HOTELDAILYCHECKINRECORDLST) {
                if (pParam.bType == "ShowNameColumn") {
                    VisNameColumn = true;
                    return;
                }
                if (pParam.bType == "ShowReqNameColumn") {
                    VisReqNameColumn = true;
                    return;
                }
            }
        }

        private void OnShowNameColumnCommand() {

            if (!VisNameColumn) {

                SearchStr = "預訂 - 酒店房間 - 每日入住管理 - 扣數戶口名稱";
                Check_ActionCodeProcess("SEARCH_SECRET", new ModelBase { bFunctionCd = ViewModelCode.HOTELDAILYCHECKINRECORDLST, bType = "ShowNameColumn" }, ViewModelCode.HOTELDAILYCHECKINRECORDLST);

                SearchStr = "";

            }
        }

        private void OnShowReqNameColumnCommand() {

            if (!VisReqNameColumn) {

                SearchStr = "預訂 - 酒店房間 - 每日入住管理 - 使用戶口名稱";
                Check_ActionCodeProcess("SEARCH_SECRET", new ModelBase { bFunctionCd = ViewModelCode.HOTELDAILYCHECKINRECORDLST, bType = "ShowReqNameColumn" }, ViewModelCode.HOTELDAILYCHECKINRECORDLST);

                SearchStr = "";

            }
        }





        #endregion
    }
}
