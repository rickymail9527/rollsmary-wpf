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
            if (__ucPagerVM != null) {
                __ucPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                __ucPagerVM.Cleanup();
            }
            __spvm.Cleanup();
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<HotelDailyCheckInRecordLstViewModel>(TypeKey);
            /**************************************************************/
        }

        #region Private properties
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
        private UcPagerViewModel __ucPagerVM;
        #endregion private properties

        #region public properties
        public HotelDailyCheckInRecordLstViewModel(IBookingRepository pRepository) {
            __repository = pRepository;
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.HOTELDAILYCHECKINRECORDLST;
            ModuleTitle = "HOTELDAILYCHECKINRECORDLST";
            TitleName = Lang.typeHOTELDAILYCHECKINRECORDLST_Core;
            base.Set_ViewModel();

        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.AddCommand, false);
            //Set_CommandEnable(CommandLst.SearchCommand, true);
            //Set_CommandEnable(CommandLst.ResetCommand, true);

            #region Custom Query
            CustomQueryData.VisibleColumn = new Option();
            CustomQueryData.VisibleColumn.PropertyChanged -= OnUcList9VMItemPropertyChanged;
            CustomQueryData.VisibleColumn.PropertyChanged += OnUcList9VMItemPropertyChanged;
            CustomQueryData.StartLoadingCustomQueryView(true, FunctionCd, __spvm, LoginInfo.wUsrSysLang, typeof(GetHotelDailyCheckInRecordResult));

            //Avoid repeating property change after StartLoadingCustomQueryView
            __spvm.PropertyChanged -= SPVM_PropertyChanged;
            __spvm.PropertyChanged += SPVM_PropertyChanged;

            if (__spvm.ItemList.Where(obj => obj.IsSelected).FirstOrDefault() != null)
                AddPropertyChangedForColumnCheckBox();

            SortedCustomQueryColumn = CustomQueryData.SortedColumn;
            SortedCustomQueryColumnAcsc = CustomQueryData.SortedColumnAcsc;
            SortedCustomQueryColumnName = CustomQueryData.SortedColumnName;

            GetFilterResult(__spvm.ItemList.Where(obj => obj.IsSelected).FirstOrDefault() == null);
            #endregion

            __spvm.UcDateVM.wDate = DateTime.Now.Date;
            __spvm.UcDate2VM.wDate = DateTime.Now.Date;
            __roomEndDateKey = DateTime.Now.Date;
            __roomStartDateKey = DateTime.Now.Date;
            LoadData();
            base.Preload();
        }

        #endregion

        #region Command
        public override void Run_ResetCommand() {
            if (__spvm != null) {
                __spvm.Reset();
            }

            #region Custom Query
            CustomQueryData.StartLoadingCustomQueryView(true, FunctionCd, __spvm, LoginInfo.wUsrSysLang, typeof(GetHotelDailyCheckInRecordResult));

            SortedCustomQueryColumn = CustomQueryData.SortedColumn;
            SortedCustomQueryColumnAcsc = CustomQueryData.SortedColumnAcsc;
            SortedCustomQueryColumnName = CustomQueryData.SortedColumnName;

            GetFilterResult(__spvm.ItemList.Where(obj => obj.IsSelected).FirstOrDefault() == null);
            #endregion
            __spvm.UcDateVM.wDate = DateTime.Now.Date;
            __spvm.UcDate2VM.wDate = DateTime.Now.Date;
            __roomEndDateKey = DateTime.Now.Date;
            __roomStartDateKey = DateTime.Now.Date;
            LoadData();
            base.Run_ResetCommand();
        }

        public override bool Before_SearchCommand() {
            SearchStr = __spvm.GetSearchStr();

            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            SearchStr = __spvm.GetSearchStr();
            GetFilterResult(false);
            __ucPagerVM.PageNum = 1;
            //LoadData(); This command is run inside __UcPagerVM Property Changed.
            base.Run_SearchCommand();
        }

        public async override void Run_ListViewExportAllCommand(object pListView) {
            this.IsBusy = true;

            var list = await this.LoadData(1, int.MaxValue);
            if (list?.Any() == true) {
                ExportToExcel.ExportFromListView<GetHotelDailyCheckInRecordResult>(pListView as ListView, list);
            }

            base.Run_ListViewExportAllCommand(pListView);

            this.IsBusy = false;
        }

        #endregion

        #region Grid Command

        public ICommand DisplayDetail {
            get {
                if (__displayDetail == null) {
                    __displayDetail = new RelayCommand<object>((param) => DisplayDetails(param));
                }
                return __displayDetail;
            }
        }

        private void DisplayDetails(object pRecord) {
            GetHotelDailyCheckInRecordResult result = pRecord as GetHotelDailyCheckInRecordResult;
            ModelBase _param = new ModelBase() { bRowID = result.RowID, bData = result, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.HOTELDAILYCHECKINRECORDDTL };
            CreatePopup(typeof(HotelDailyCheckInRecordDtlView), "", _param, true, ActionType.UPDATE);
            LoadData();
        }

        #endregion

        #region Data binding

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
            set {
                Set(() => ServiceCounterLst, ref __serviceCounterLst, value);
            }
        }

        private DataList<Option> __debitCounterRegionLst;
        public DataList<Option> DebitCounterRegionLst {
            get { return __debitCounterRegionLst; }
            set {
                Set(() => DebitCounterRegionLst, ref __debitCounterRegionLst, value);
            }
        }

        private DataList<Option> __hotelRegionLst;
        public DataList<Option> HotelRegionLst {
            get { return __hotelRegionLst; }
            set {
                Set(() => HotelRegionLst, ref __hotelRegionLst, value);
            }
        }

        private DataList<Option> __agencyRoomLst;
        public DataList<Option> AgencyRoomLst {
            get { return __agencyRoomLst; }
            set {
                Set(() => AgencyRoomLst, ref __agencyRoomLst, value);
            }
        }

        public ObservableCollection<GetHotelDailyCheckInRecordResult> HotelDailyCheckInRecordData {
            get { return __hotelDailyCheckInRecordData; }
            set { Set(() => HotelDailyCheckInRecordData, ref __hotelDailyCheckInRecordData, value); }
        }

        public ObservableCollection<Option> StatusLst {
            get { return this.__statusLst; }
            set {
                Set(() => StatusLst, ref __statusLst, value);
                RaisePropertyChanged("StatusLst");
            }
        }

        #region Custom Query
        private CustomQueryView __customQueryData;
        public CustomQueryView CustomQueryData {
            get {
                if (__customQueryData == null)
                    __customQueryData = new CustomQueryView();
                return __customQueryData;
            }
        }

        private Option __visibleCustomQueryColumn;
        public Option VisibleCustomColumn {
            get { return __visibleCustomQueryColumn; }
            set {
                Set(() => VisibleCustomColumn, ref __visibleCustomQueryColumn, value);
                RaisePropertyChanged("VisibleCustomColumn");
            }
        }

        private string __sortedCustomQueryColumn = "";
        public string SortedCustomQueryColumn {
            get { return __sortedCustomQueryColumn; }
            set {
                Set(() => SortedCustomQueryColumn, ref __sortedCustomQueryColumn, value);
            }
        }

        private bool __sortedCustomQueryColumnAcsc = false;
        public bool SortedCustomQueryColumnAcsc {
            get { return __sortedCustomQueryColumnAcsc; }
            set {
                Set(() => SortedCustomQueryColumnAcsc, ref __sortedCustomQueryColumnAcsc, value);
            }
        }

        private string __sortedCustomQueryColumnName = "";
        public string SortedCustomQueryColumnName {
            get { return __sortedCustomQueryColumnName; }
            set {
                Set(() => SortedCustomQueryColumnName, ref __sortedCustomQueryColumnName, value);
            }
        }
        #endregion
        #endregion

        #region Function
        private async void LoadData() {
            this.IsBusy = true;

            var list = await this.LoadData(UcPagerVM.PageNum, UcPagerVM.PageSize);
            if (list?.Any() == true) {
                HotelDailyCheckInRecordData = new ObservableCollection<GetHotelDailyCheckInRecordResult>(list);
                __ucPagerVM.RecordCount = HotelDailyCheckInRecordData.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                if (__spvm != null) {
                    __spvm.ShowShortSearchPanel();
                }
            } else {
                __ucPagerVM.RecordCount = 0;
                if (HotelDailyCheckInRecordData != null)
                    HotelDailyCheckInRecordData.Clear();

                __ucPagerVM.RecordCount = 0;
                ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
            }

            this.IsBusy = false;
        }

        private async Task<GetHotelDailyCheckInRecordResult[]> LoadData(int pageNum, int pageSize) {
            var request = new GetHotelDailyCheckInRecordListRt() {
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
                bIp = LoginInfo.wCurrentIp
            };

            try {
                var response = await __repository.GetHotelDailyCheckInRecordListAsync(request);
                if (response.msg == "OK") {
                    if (response.wRecordCount > 0) {
                        var list = response.wLst;

                        string _sort = __ucPagerVM.SortParam ?? "";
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

                        return list;
                    } else {
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + response.msg);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }

            return null;
        }

        private void LoadFilterData() {
            IsBusy = true;
            try {
                LoadHotelDropDown();
                LoadRoomDropDown();
                LoadServiceCounter();
                LoadRegion();
                LoadAgencyRoom();
                LoadStatus();

                __roomAllotmentLst = new List<Option>();
                __roomAllotmentLst.Add(new Option { Title = string.Empty, Key = "0" });
                RoomAllotmentLst = __roomAllotmentLst;

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void LoadHotelDropDown() {
            var request = new GetHotelListRt() {
                pIsLoadBaseHotel = '1',
                bLangCd = LoginInfo.wUsrSysLang,
                bPageNum = 1,
                bPageSize = 999,
                bIp = LoginInfo.wCurrentIp
            };

            var response = __repository.GetHotelList(request);
            if (response.msg.Equals("OK") && response.wLst.Count() > 0) {
                var list = new List<Option>();
                list.Add(new Option { Title = string.Empty, Key = "0" });
                list.AddRange(response.wLst.Select(item => new Option { Title = item.wCode + " - " + item.wName, Key = item.RowID.ToString() }));

                this.HotelLst = list;
            }
        }

        private void LoadRoomDropDown() {
            var request = new GetHotelRoomRt() {
                pStatus = ' ',
                bPageNum = 1,
                bPageSize = 999,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            var response = __repository.GetHotelRoom(request);
            if (response.msg.Equals("OK") && response.wLst.Count() > 0) {
                HotelRoomList = response.wLst.ToList();
            }

            var rooms = new List<Option>();
            rooms.Add(new Option { Title = string.Empty, Key = "0" });
            this.RoomLst = rooms;
        }

        private void LoadStatus() {
            IsBusy = true;
            try {
                StatusLst = Helper.Utils.GetLookupList("COMMON_STATUS", false);
                StatusLst.Insert(0, new Option() { Title = string.Empty, Key = " " });
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void LoadRoomAllotmentNameList() {
            List<Option> _roomAllotmentLst = new List<Option>();
            _roomAllotmentLst.Add(new Option { Title = string.Empty, Key = "0" });

            if (__spvm.UcList1VM.Key != "0") {
                GetRoomAllotmentRt _rt = new GetRoomAllotmentRt() {
                    pStatus = ' ',
                    bPageNum = 1,
                    bPageSize = 999,
                    pwHotelRid = Convert.ToInt64(__spvm.UcList1VM.Key),
                    bIp = LoginInfo.wCurrentIp
                };
                var response = __repository.GetRoomAllotmentNoServiceCounter(_rt);

                if (HotelRoomAllotmentLst != null) {
                    HotelRoomAllotmentLst.Clear();
                }

                if (response.msg.Equals("OK") && response.wRecordCount > 0) {
                    HotelRoomAllotmentLst = response.wLst.ToList();
                }

                foreach (GetRoomAllotmentNotServiceCounter_BookingResult item in HotelRoomAllotmentLst) {
                    if (_roomAllotmentLst.Where(s => s.Key == item.RowID.ToString()).FirstOrDefault() == null) {
                        _roomAllotmentLst.Add(new Option { Title = item.wCode + " - " + item.wName.Trim(), Key = item.RowID.ToString() });
                    }
                }
            }

            RoomAllotmentLst = _roomAllotmentLst;
            __spvm.UcList3VM.ItemList = RoomAllotmentLst;
        }

        private void LoadServiceCounter() {
            try {
                DataList<Option> _serviceCounterLst = new DataList<Option>();

                if (SysInfo.mServiceCounter != null && SysInfo.mServiceCounter.Count > 0) {
                    foreach (mServiceCounterModel _result in SysInfo.mServiceCounter.ToList())
                        _serviceCounterLst.Add(new Option { Title = _result.wCode + " - " + _result.wName, Key = _result.RowID.ToString() });
                }

                ServiceCounterLst = _serviceCounterLst;
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }

        private void LoadRegion() {
            try {
                DataList<Option> _hotelregionLst = new DataList<Option>(Helper.Utils.GetLookupList("REGION", true, true));
                DataList<Option> _debitCounterRegionLst = new DataList<Option>(Helper.Utils.GetLookupList("REGION", false));

                HotelRegionLst = _hotelregionLst;
                DebitCounterRegionLst = _debitCounterRegionLst;
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }

        private void LoadAgencyRoom() {
            try {
                DataList<Option> _agencyRoomLst = new DataList<Option>();
                _agencyRoomLst.Add(new Option { Title = string.Empty, Key = " " });

                if (CRMYesNoOptionLst.Options != null && CRMYesNoOptionLst.Options.Count() > 0) {
                    foreach (Option _result in CRMYesNoOptionLst.Options)
                        _agencyRoomLst.Add(_result);
                }

                AgencyRoomLst = _agencyRoomLst;
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }

        #region Custom Query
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
                CustomQueryData.StartLoadingCustomQueryView(false, FunctionCd, __spvm, LoginInfo.wUsrSysLang, typeof(GetHotelDailyCheckInRecordResult), "", 0, (sender as Option).Key);
                if ((sender as Option).Key != "")
                    AddPropertyChangedForColumnCheckBox();

                SortedCustomQueryColumn = CustomQueryData.SortedColumn;
                SortedCustomQueryColumnAcsc = CustomQueryData.SortedColumnAcsc;
                SortedCustomQueryColumnName = CustomQueryData.SortedColumnName;

                GetFilterResult(false);
                UcPagerVM.PageNum = 1;
                //LoadRoomDetails(); This command is run inside __UcPagerVM Property Changed.
                __spvm.RefreshLayout();
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }

        /// <summary>
        /// Method AddPropertyChangedForColumnCheckBox add handler for all check boxes
        /// </summary>
        private void AddPropertyChangedForColumnCheckBox() {
            try {
                foreach (Option _item in __spvm.UcList9VM.ItemList.ToList()) {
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
                __hotelRidKey = long.Parse(__spvm.UcList1VM.Key);
                __roomRidKey = long.Parse(__spvm.UcList2VM.Key);
                __allotmentGroupRid = long.Parse(__spvm.UcList3VM.Key);
                __hotelRegionKey = __spvm.UcList6VM.Key;
                __agencyRoomKey = char.Parse(__spvm.UcList7VM.Key);
                __statusKey = char.Parse(__spvm.UcList8VM.Key);

                if (__spvm.UcDateVM.wDate != null)
                    __roomStartDateKey = __spvm.UcDateVM.wDate.Value.Date;

                if (__spvm.UcDate2VM.wDate != null)
                    __roomEndDateKey = __spvm.UcDate2VM.wDate.Value.Date;

                __spvm.UcList4VM.ItemList.Where(obj => obj.IsSelected == true).ToList().ForEach(obj => { __debitCounterRegionXMLKeys.Add(new MultipleSelection<string>() { SelectionItem = obj.Key }); });

                __spvm.UcList5VM.ItemList.Where(obj => obj.IsSelected == true).ToList().ForEach(obj => { __debitCounterRidXMLKeys.Add(new MultipleSelection<long>() { SelectionItem = long.Parse(obj.Key) }); });
            }
        }
        #endregion

        #region Search Panel Binding
        //Search Panel Binding
        private SearchPanelViewModel __spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (__spvm == null) {
                    // Assign ItemList later in Preload()
                    __spvm = new SearchPanelViewModel(this.FunctionCd) {
                        ItemList = new DataList<Option>(),
                        SelectedItem = new Option(),
                        ItemListConfig = true
                    };
                    __spvm.SearchPanelModel = new List<SearchPanelModel>();

                    LoadFilterData();

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pHotelRid",
                            pControl = SearchControl.UcList1,
                            pSeq = 1,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = HotelLst,
                            pUcList_ItemListName = Lang.wHotel,
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                            pUcList_ShowType = UcListShowType.ComboBox,
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pRoomRid",
                            pControl = SearchControl.UcList2,
                            pSeq = 2,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = RoomLst,
                            pUcList_ItemListName = Lang.txtQueryHotelRoomName,
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                            pUcList_ShowType = UcListShowType.ComboBox
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pAllotmentGroupRid",
                            pControl = SearchControl.UcList3,
                            pSeq = 3,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = RoomAllotmentLst,
                            pUcList_ItemListName = Lang.wAllotment,
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                            pUcList_ShowType = UcListShowType.ComboBox
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pRoomStartDate",
                            pControl = SearchControl.Date,
                            pSeq = 4,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pDate_DateText = Lang.wDateFrom,
                            pDateIsShowDate = true
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pRoomEndDate",
                            pControl = SearchControl.Date2,
                            pSeq = 5,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pDate_DateText = Lang.wDateTo,
                            pDateIsShowDate = true
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pDebitCounterRegionXML",
                            pControl = SearchControl.UcList4,
                            pSeq = 6,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = DebitCounterRegionLst.ToList(),
                            pUcList_ItemListName = Lang.txtQueryDebitServiceCounterRegion,
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Multiple,
                            pUcList_ShowType = UcListShowType.ListBox
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pDebitCounterRidXML",
                            pControl = SearchControl.UcList5,
                            pSeq = 7,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = ServiceCounterLst.ToList(),
                            pUcList_ItemListName = Lang.txtQueryDebitServiceCounter,
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Multiple,
                            pUcList_ShowType = UcListShowType.ListBox
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pHotelRegion",
                            pControl = SearchControl.UcList6,
                            pSeq = 8,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = HotelRegionLst.ToList(),
                            pUcList_ItemListName = Lang.txtQueryHotelRegion,
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                            pUcList_ShowType = UcListShowType.ComboBox
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "pAgencyRoom",
                            pControl = SearchControl.UcList7,
                            pSeq = 9,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = AgencyRoomLst.ToList(),
                            pUcList_ItemListName = Lang.txtQueryAgencyRoom,
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                            pUcList_ShowType = UcListShowType.ComboBox
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pControl = SearchControl.UcList8,
                            pUcList_ItemListName = Lang.wStatus,
                            pVisibility = true,
                            pSeq = 10,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = StatusLst.ToList(),
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                            pUcList_ShowType = UcListShowType.ComboBox
                        });

                    // Assign ItemList later in Preload()
                    // Name must be CustomQueryView
                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pName = "CustomQueryView",
                            pControl = SearchControl.UcList9,
                            pUcList_ItemListName = Lang.txtVisibleColumn,
                            pVisibility = true,
                            pSeq = 11,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = new List<Option>(),
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Multiple,
                            pUcList_ShowType = UcListShowType.CheckBox
                        });

                    __spvm.UcList1VM.PropertyChanged += UcList1VM_PropertyChanged;

                    __spvm.UcList2VM.PropertyChanged += UcList2VM_PropertyChanged;
                }
                return __spvm;
            }
        }

        private void UcList1VM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            List<Option> _roomLst = new List<Option>();
            _roomLst.Add(new Option { Title = string.Empty, Key = "0" });

            if (e.PropertyName == "SelectedItem") {
                if (sender != null) {
                    if (__spvm.UcList1VM.SelectedItem != null && HotelRoomList != null && HotelRoomList.Count > 0) {
                        foreach (var item in HotelRoomList) {
                            if (item.wHotelRid.ToString().Equals(__spvm.UcList1VM.SelectedItem.Key)) {
                                _roomLst.Add(new Option { Title = item.wCode + " - " + item.wName.Trim(), Key = item.RowID.ToString() });
                            }
                        }
                        RoomLst = _roomLst;
                        __spvm.UcList2VM.ItemList = RoomLst;
                        LoadRoomAllotmentNameList();
                    }
                }
            }
        }

        private void UcList2VM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "SelectedItem") {
                if (sender != null) {
                    if (__spvm.UcList2VM.SelectedItem != null && HotelRoomAllotmentLst != null && HotelRoomAllotmentLst.Count > 0) {
                        __roomAllotmentLst = new List<Option>();
                        __roomAllotmentLst.Add(new Option { Title = string.Empty, Key = "0" });
                        foreach (var item in HotelRoomAllotmentLst.Where(item => item.wRoomRid.ToString().Equals(__spvm.UcList2VM.SelectedItem.Key))) {
                            __roomAllotmentLst.Add(new Option { Title = item.wCode + " - " + item.wName.Trim(), Key = item.RowID.ToString() });
                        }
                        if (__spvm.UcList2VM.SelectedItem.Key == "") {
                            foreach (var item in HotelRoomAllotmentLst) {
                                if ((__roomAllotmentLst != null && __roomAllotmentLst.Where(s => s.Key == item.RowID.ToString()).FirstOrDefault() == null)) {
                                    __roomAllotmentLst.Add(new Option { Title = item.wCode + " - " + item.wName.Trim(), Key = item.RowID.ToString() });
                                }
                            }
                        }
                        RoomAllotmentLst = __roomAllotmentLst;
                        __spvm.UcList3VM.ItemList = RoomAllotmentLst;
                    }
                }
            }
        }

        #endregion

        #region UcPagerVM
        public UcPagerViewModel UcPagerVM {
            get {
                if (__ucPagerVM == null) {
                    __ucPagerVM = new UcPagerViewModel();
                    __ucPagerVM.PageSize = 100;
                    __ucPagerVM.PageNum = 1;
                    __ucPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;
                }
                return __ucPagerVM;
            }
        }

        void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    LoadData();
                    break;
            }
        }
        #endregion
    }
}
