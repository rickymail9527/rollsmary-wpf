using CRM.Booking.BookingService;
using CRM.Booking.Service;
using CRM.Booking.View;
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper.Report;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;

namespace CRM.Booking.ViewModel {
    internal class RoomAllotmentDailyRecordLstViewModel : ViewModelBase {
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
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<RoomAllotmentDailyRecordLstViewModel>(TypeKey);
            /**************************************************************/
        }

        #region FIELDS
        private IBookingRepository __repository;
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
            set { Set(() => SearchPanelVM, ref __searchPanelVM, value); }
        }

        private UcPagerViewModel __ucPagerVM;
        public UcPagerViewModel UcPagerVM {
            get {
                if (__ucPagerVM == null) {
                    __ucPagerVM = new UcPagerViewModel {
                        PageNum = 1,
                        PageSize = 100
                    };
                    __ucPagerVM.PropertyChanged += UcPagerVM_PropertyChanged;
                }
                return __ucPagerVM;
            }
        }

        private List<Option> __statusLst;
        public List<Option> StatusLst {
            get { return __statusLst; }
            set { Set(() => StatusLst, ref __statusLst, value); }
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

        private List<Option> __hotelLstt;
        public List<Option> HotelLst {
            get { return __hotelLstt; }
            set { Set(() => HotelLst, ref __hotelLstt, value); }
        }

        private List<Option> __roomLst;
        public List<Option> RoomLst {
            get { return __roomLst; }
            set { Set(() => RoomLst, ref __roomLst, value); }
        }

        private List<Option> __serviceCounterLst;
        public List<Option> ServiceCounterLst {
            get { return __serviceCounterLst; }
            set { Set(() => ServiceCounterLst, ref __serviceCounterLst, value); }
        }

        private List<Option> __roomAllotmentLst;
        public List<Option> RoomAllotmentLst {
            get { return __roomAllotmentLst; }
            set { Set(() => RoomAllotmentLst, ref __roomAllotmentLst, value); }
        }

        private bool __isReturnBusy;
        public bool IsReturnBusy {
            get { return __isReturnBusy; }
            set { Set(() => IsReturnBusy, ref __isReturnBusy, value); }
        }

        private ObservableCollection<GetHotelAllotmentDailyLstResult> __RoomAllotmentDailyRecordResult;
        public ObservableCollection<GetHotelAllotmentDailyLstResult> RoomAllotmentDailyRecordResult {
            get { return __RoomAllotmentDailyRecordResult; }
            set { Set(() => RoomAllotmentDailyRecordResult, ref __RoomAllotmentDailyRecordResult, value); }
        }
        #endregion

        #region ICOMMAND
        private ICommand __editRoomAllotmentDailyRecord;
        public ICommand editRoomAllotmentDailyRecord {
            get { return __editRoomAllotmentDailyRecord ?? (__editRoomAllotmentDailyRecord = new RelayCommand<object>((param) => EditRoomAllotmentDailyRecord(param))); }
        }

        private ICommand __removeRoomAllotmentDailyRecord;
        public ICommand removeRoomAllotmentDailyRecord {
            get { return __removeRoomAllotmentDailyRecord ?? (__removeRoomAllotmentDailyRecord = new RelayCommand<object>((param) => RemoveRoomAllotmentDailyRecord(param))); }
        }
        #endregion

        #region CONSTRUCTOR
        public RoomAllotmentDailyRecordLstViewModel(IBookingRepository pRepository) {
            __repository = pRepository;
        }
        #endregion

        #region OVERRIDE
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.ROOMALLOTMENTDAILYRECORDLST;
            ModuleTitle = "ROOMALLOTMENTDAILYRECORDLST";
            TitleName = Lang.typeROOMALLOTMENTDAILYRECORDLST_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);

            this.OnLoaded();
        }

        private async void OnLoaded() {
            this.IsBusy = true;
            await LoadSearchPanelData();
            if (ParamIn != null && ParamIn.bData != null) {
                var ParamData = ParamIn.bData as GetHotelAllotmentDailyLstRt;
                SearchPanelVM.UcList1VM.SelectedItem = SearchPanelVM.UcList1VM.ItemList.FirstOrDefault(item => item.Key == "A");
                SearchPanelVM.UcList2VM.SelectedItem = SearchPanelVM.UcList2VM.ItemList.FirstOrDefault(item => item.Key == ParamData.pHotelRid.ToString());
                SearchPanelVM.UcList3VM.SelectedItem = SearchPanelVM.UcList3VM.ItemList.FirstOrDefault(item => item.Key == ParamData.pRoomRid.ToString());
                SearchPanelVM.UcDateVM.wDate = ParamData.pFromDate;
                SearchPanelVM.UcDate2VM.wDate = ParamData.pToDate;

            }
            SearchPanelVM.ShowShortSearchPanel();

            this.IsBusy = false;
            Run_Base_Command(CommandLst.SearchCommand);
        }

        public async override void Run_ListViewExportAllCommand(object pListView) {
            this.IsBusy = true;

            var list = await this.LoadRoomAllotmentDailyRecordData(1, int.MaxValue);
            if (list?.Length >= 0)
                ExportToExcel.ExportFromListView<GetHotelAllotmentDailyLstResult>(pListView as ListView, list);

            base.Run_ListViewExportAllCommand(pListView);

            this.IsBusy = false;
        }

        public override void Run_ResetCommand() {
            if (SearchPanelVM != null) {
                SearchPanelVM.UcList2VM.SelectedItem = null;
                SearchPanelVM.UcList3VM.SelectedItem = null;
                SearchPanelVM.UcList4VM.SelectedItem = null;
                SearchPanelVM.UcList1VM.SelectedItem = null;
                SearchPanelVM.UcDateVM.wDate = null;
                SearchPanelVM.UcDate2VM.wDate = null;
            }
            Run_Base_Command(CommandLst.SearchCommand);
        }

        public override bool Before_SearchCommand() {
            SearchStr = SearchPanelVM.GetSearchStr();
            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            SearchStr_Org = SearchPanelVM.GetSearchStr();
            UcPagerVM.PageNum = 1;
            //LoadRoomAllotmentDailyRecordData(); This command is run inside UcPagerVM Property Changed.            
            base.Run_SearchCommand();
        }

        public override void Run_AddCommand() {
            ModelBase _param = new ModelBase() { bData = RoomAllotmentDailyRecordResult, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.ROOMALLOTMENTDAILYRECORDDTL };
            CreatePopup(typeof(RoomAllotmentDailyRecordDtlView), "", _param, true, ActionType.INSERT);
            Run_Base_Command(CommandLst.SearchCommand);
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            OnDeleteData(pParam.bData as GetHotelAllotmentDailyLstResult);
        }
        #endregion

        #region Load Data
        private async Task LoadSearchPanelData() {
            try {
                List<Option> _statusLst = null;
                List<Option> _hotelLst = null;
                List<GetHotelRoom_BookingResult> _roomLst = null;

                await Task.Run(() => {
                    Parallel.Invoke(
                        () => _statusLst = CRM.Share.Global.OptionLst.LookupLst.Get("COMMON_STATUS").ToList(),
                        () => _hotelLst = LoadHotel(),
                        () => _roomLst = LoadRoom());
                });

                StatusLst = _statusLst;
                HotelLst = _hotelLst;
                HotelRoomList = _roomLst;

                RoomLst = new List<Option>() { new Option { Title = string.Empty, Key = "" } };
                RoomAllotmentLst = new List<Option> { new Option { Title = string.Empty, Key = "" } };

                this.SearchPanelVM = this.GetSearchPanelVM();
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }
        }

        private List<Option> LoadHotel() {
            var _hotelLst = new List<Option>() { new Option { Title = string.Empty, Key = "" } };

            var _rt = new GetHotelLstRt() {
                pOnlyBaseHotel = 'Y',
                pBookingRid = 0,
                bIp = LoginInfo.wCurrentIp
            };

            var _rp = __repository.GetHotelLst(_rt);
            _hotelLst.AddRange(_rp?.wLst?.Where(item => item.wStatus == 'A').Select(item => new Option { Title = item.wCode + " - " + item.wName, Key = item.RowID.ToString(), IsEnabled = item.wStatus == 'A' }));

            return _hotelLst;
        }

        private List<GetHotelRoom_BookingResult> LoadRoom() {
            var _roomLst = new List<Option>();
            var _rt = new GetHotelRoomRt() {
                pStatus = 'A',
                pLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            var _rp = __repository.GetHotelRoom(_rt);
            return _rp?.msg == "OK" && _rp.wLst?.Length > 0 ? _rp.wLst.Where(item => item.wStatus == 'A').ToList() : new List<GetHotelRoom_BookingResult>();
        }

        private async Task LoadRoomAllotmentDailyRecordData() {
            var list = await this.LoadRoomAllotmentDailyRecordData(UcPagerVM.PageNum, UcPagerVM.PageSize);
            if (list?.Length > 0) {
                RoomAllotmentDailyRecordResult = new ObservableCollection<GetHotelAllotmentDailyLstResult>(list);
                UcPagerVM.RecordCount = RoomAllotmentDailyRecordResult.Select(item => item.wRecordCount).FirstOrDefault() ?? 0;
                SearchPanelVM.ShowShortSearchPanel();
            } else {
                RoomAllotmentDailyRecordResult?.Clear();
                UcPagerVM.RecordCount = 0;
            }
        }

        private async Task<GetHotelAllotmentDailyLstResult[]> LoadRoomAllotmentDailyRecordData(int pageNum, int pageSize) {
            var _rt = new GetHotelAllotmentDailyLstRt() {
                bPageNum = pageNum,
                bPageSize = pageSize,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            if (!string.IsNullOrEmpty(SearchPanelVM.UcList1VM.Key))
                _rt.pStatus = Convert.ToChar(string.IsNullOrEmpty(SearchPanelVM.UcList1VM.Key) ? "" : SearchPanelVM.UcList1VM.Key);
            if (!string.IsNullOrEmpty(SearchPanelVM.UcList2VM.Key))
                _rt.pHotelRid = Convert.ToInt64(SearchPanelVM.UcList2VM.Key);
            if (!string.IsNullOrEmpty(SearchPanelVM.UcList3VM.Key))
                _rt.pRoomRid = Convert.ToInt64(SearchPanelVM.UcList3VM.Key);
            if (!string.IsNullOrEmpty(SearchPanelVM.UcList4VM.Key))
                _rt.pAllotmentGroupRid = Convert.ToInt64(SearchPanelVM.UcList4VM.Key);
            if (SearchPanelVM.UcDateVM.wDate.HasValue)
                _rt.pFromDate = SearchPanelVM.UcDateVM.wDate;
            if (SearchPanelVM.UcDate2VM.wDate.HasValue)
                _rt.pToDate = SearchPanelVM.UcDate2VM.wDate;

            _rt.pFromDt = _rt.pFromDate?.ToString(ConstantString.STR_DATETIME);
            _rt.pToDt = _rt.pToDate?.ToString(ConstantString.STR_DATETIME);

            try {
                var _rp = await Task.Run(() => __repository.GetHotelAllotmentDailyLst(_rt));
                if (_rp.msg == "OK") {
                    if (_rp.wLst?.Length > 0) {
                        var list = _rp.wLst;
                        string _sort = UcPagerVM.SortParam ?? "";
                        if (!string.IsNullOrEmpty(_sort)) {

                            if (_sort.IndexOf("|wHotelName_DESC|") == 0) {//wHotelName
                                list = list.OrderByDescending(s => s.wHotelName).ToArray();
                            } else if (_sort.IndexOf("|wHotelName|") == 0) {
                                list = list.OrderBy(s => s.wHotelName).ToArray();
                            }
                            if (_sort.IndexOf("|wHotelRoomName_DESC|") == 0) {//
                                list = list.OrderByDescending(s => s.wHotelRoomName).ToArray();
                            } else if (_sort.IndexOf("|wHotelRoomName|") == 0) {
                                list = list.OrderBy(s => s.wHotelRoomName).ToArray();
                            }
                            if (_sort.IndexOf("|wAllotmentGroupName_DESC|") == 0) {//wAllotmentGroupName
                                list = list.OrderByDescending(s => s.wAllotmentGroupName).ToArray();
                            } else if (_sort.IndexOf("|wAllotmentGroupName|") == 0) {
                                list = list.OrderBy(s => s.wAllotmentGroupName).ToArray();
                            }
                            if (_sort.IndexOf("|wAllotmentGroupRid_DESC|") == 0) {//wAllotmentGroupRid
                                list = list.OrderByDescending(s => s.wAllotmentGroupRid).ToArray();
                            } else if (_sort.IndexOf("|wAllotmentGroupRid|") == 0) {
                                list = list.OrderBy(s => s.wAllotmentGroupRid).ToArray();
                            }
                            if (_sort.IndexOf("|wDate_DESC|") == 0) {//wDate
                                list = list.OrderByDescending(s => s.wDate).ToArray();
                            } else if (_sort.IndexOf("|wDate|") == 0) {
                                list = list.OrderBy(s => s.wDate).ToArray();
                            }
                            if (_sort.IndexOf("|wCurrCode_DESC|") == 0) {//wCurrCode
                                list = list.OrderByDescending(s => s.wCurrCode).ToArray();
                            } else if (_sort.IndexOf("|wCurrCode|") == 0) {
                                list = list.OrderBy(s => s.wCurrCode).ToArray();
                            }
                            if (_sort.IndexOf("|wRoomPrice_DESC|") == 0) {//wRoomPrice
                                list = list.OrderByDescending(s => s.wRoomPrice).ToArray();
                            } else if (_sort.IndexOf("|wRoomPrice|") == 0) {
                                list = list.OrderBy(s => s.wRoomPrice).ToArray();
                            }
                            if (_sort.IndexOf("|wBreakfastPrice_DESC|") == 0) {//wBreakfastPrice
                                list = list.OrderByDescending(s => s.wBreakfastPrice).ToArray();
                            } else if (_sort.IndexOf("|wBreakfastPrice|") == 0) {
                                list = list.OrderBy(s => s.wBreakfastPrice).ToArray();
                            }
                            if (_sort.IndexOf("|wRoomCost_DESC|") == 0) {//wRoomCost
                                list = list.OrderByDescending(s => s.wRoomCost).ToArray();
                            } else if (_sort.IndexOf("|wRoomCost|") == 0) {
                                list = list.OrderBy(s => s.wRoomCost).ToArray();
                            }
                            if (_sort.IndexOf("|wIsCustomized_DESC|") == 0) {//wIsCustomized
                                list = list.OrderByDescending(s => s.wIsCustomized).ToArray();
                            } else if (_sort.IndexOf("|wIsCustomized|") == 0) {
                                list = list.OrderBy(s => s.wIsCustomized).ToArray();
                            }
                            if (_sort.IndexOf("|wStatus_DESC|") == 0) {//wStatus
                                list = list.OrderByDescending(s => s.wStatus).ToArray();
                            } else if (_sort.IndexOf("|wStatus|") == 0) {
                                list = list.OrderBy(s => s.wStatus).ToArray();
                            }
                            if (_sort.IndexOf("|wCrtDt_DESC|") == 0) {//wCrtDt
                                list = list.OrderByDescending(s => s.wCrtDt).ToArray();
                            } else if (_sort.IndexOf("|wCrtDt|") == 0) {
                                list = list.OrderBy(s => s.wCrtDt).ToArray();
                            }
                            if (_sort.IndexOf("|wCrtBy_DESC|") == 0) {//wCrtBy
                                list = list.OrderByDescending(s => s.wCrtBy).ToArray();
                            } else if (_sort.IndexOf("|wCrtBy|") == 0) {
                                list = list.OrderBy(s => s.wCrtBy).ToArray();
                            }
                            if (_sort.IndexOf("|wUpdDt_DESC|") == 0) {//wUpdDt
                                list = list.OrderByDescending(s => s.wUpdDt).ToArray();
                            } else if (_sort.IndexOf("|wUpdDt|") == 0) {
                                list = list.OrderBy(s => s.wUpdDt).ToArray();
                            }
                            if (_sort.IndexOf("|wUpdBy_DESC|") == 0) {//wUpdBy
                                list = list.OrderByDescending(s => s.wUpdBy).ToArray();
                            } else if (_sort.IndexOf("|wUpdBy|") == 0) {
                                list = list.OrderBy(s => s.wUpdBy).ToArray();
                            }
                            if (_sort.IndexOf("|wAllotmentQty_DESC|") == 0) {//wAllotmentQty
                                list = list.OrderByDescending(s => s.wAllotmentQty).ToArray();
                            } else if (_sort.IndexOf("|wAllotmentQty|") == 0) {
                                list = list.OrderBy(s => s.wAllotmentQty).ToArray();
                            }
                            if (_sort.IndexOf("|wBookedQty_DESC|") == 0) {//wBookedQty
                                list = list.OrderByDescending(s => s.wBookedQty).ToArray();
                            } else if (_sort.IndexOf("|wBookedQty|") == 0) {
                                list = list.OrderBy(s => s.wBookedQty).ToArray();
                            }
                            if (_sort.IndexOf("|wExtraQty_DESC|") == 0) {//wExtraQty
                                list = list.OrderByDescending(s => s.wExtraQty).ToArray();
                            } else if (_sort.IndexOf("|wExtraQty|") == 0) {
                                list = list.OrderBy(s => s.wExtraQty).ToArray();
                            }
                            if (_sort.IndexOf("|wRoomsLeft_DESC|") == 0) {//wRoomsLeft
                                list = list.OrderByDescending(s => s.wRoomsLeft).ToArray();
                            } else if (_sort.IndexOf("|wRoomsLeft|") == 0) {
                                list = list.OrderBy(s => s.wRoomsLeft).ToArray();
                            }
                        }

                        return list;
                    } else {
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }

            return null;
        }

        private async void OnDeleteData(GetHotelAllotmentDailyLstResult pRecord) {
            try {
                IsBusy = true;
                GetHotelAllotmentDailyLstResult result = pRecord;
                List<SetRoomAllotmentDailyRecordResult> list = new List<SetRoomAllotmentDailyRecordResult>();
                list.Add(
                    new SetRoomAllotmentDailyRecordResult {
                        RowId = result.RowId,
                        //wUpdBy = (long)LoginInfo.wUserRid,
                        wUpdBy = base.UpdateUserRid ?? 0,
                        wStatus = 'T',
                        wIsCustomized = '0'
                    });
                SetRoomAllotmentDailyRecordRt rt = new SetRoomAllotmentDailyRecordRt();
                rt.pLst = list.ToArray();
                rt.bActionType = 'D';
                rt.bIp = LoginInfo.wCurrentIp;
                await Task.Run(() => __repository.SetRoomAllotmentDailyRecord(rt, ActionType.DELETE));
                await this.LoadRoomAllotmentDailyRecordData();
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Hotel Room Delete", ex.Message));
            } finally {
                IsBusy = false;
            }
        }

        private void LoadRoomAllotmentNameLst() {
            HotelRoomAllotmentLst?.Clear();
            var _rt = new GetRoomAllotmentNoServiceCounterRt() {
                pStatus = ' ',
                bPageNum = 1,
                bPageSize = int.MaxValue,
                pHotelRid = Convert.ToInt64(SearchPanelVM.UcList2VM.Key),
                bIp = LoginInfo.wCurrentIp
            };
            var _rp = __repository.GetRoomAllotmentNoServiceCounter(_rt);
            if (_rp?.msg == "OK" && _rp.wLst?.Length > 0)
                HotelRoomAllotmentLst = _rp.wLst.ToList();

            var _roomAllotmentLst = new List<Option>() { new Option { Title = string.Empty, Key = "" } };
            if (HotelRoomAllotmentLst != null) {
                foreach (var item in HotelRoomAllotmentLst) {
                    if ((_roomAllotmentLst != null && _roomAllotmentLst.Where(s => s.Key == item.RowID.ToString()).FirstOrDefault() == null)) {
                        _roomAllotmentLst.Add(new Option { Title = item.wCode + " - " + item.wName.Trim(), Key = item.RowID.ToString() });
                    }
                }
            }

            RoomAllotmentLst = _roomAllotmentLst;
            SearchPanelVM.UcList4VM.ItemList = _roomAllotmentLst;
        }
        #endregion

        #region PROPERTY CHANGED EVENT
        private async void UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    if (SearchStr_Org != SearchPanelVM.GetSearchStr()) {
                        Run_Base_Command(CommandLst.SearchCommand);
                    } else {
                        this.IsBusy = true;
                        await this.LoadRoomAllotmentDailyRecordData();
                        this.IsBusy = false;
                    }
                    break;
            }
        }

        private void UcList2VM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "SelectedItem") {
                if (sender != null) {
                    if (SearchPanelVM.UcList2VM.SelectedItem != null && HotelRoomList != null && HotelRoomList.Count > 0) {
                        var _roomLst = new List<Option> { new Option { Title = string.Empty, Key = "" } };
                        foreach (var item in HotelRoomList) {
                            if (item.wHotelRid.ToString().Equals(SearchPanelVM.UcList2VM.SelectedItem.Key)) {
                                _roomLst.Add(new Option { Title = item.wCode + " - " + item.wName.Trim(), Key = item.RowID.ToString() });
                            }
                        }
                        RoomLst = _roomLst;
                        SearchPanelVM.UcList3VM.ItemList = _roomLst;
                        LoadRoomAllotmentNameLst();
                    }
                }
            }
        }

        private void UcList3VM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "SelectedItem") {
                if (sender != null) {
                    if (SearchPanelVM.UcList3VM.SelectedItem != null && HotelRoomAllotmentLst != null && HotelRoomAllotmentLst.Count > 0) {
                        var _roomAllotmentLst = new List<Option>() { new Option { Title = string.Empty, Key = "" } };
                        foreach (var item in HotelRoomAllotmentLst) {
                            if (item.wRoomRid.ToString().Equals(SearchPanelVM.UcList3VM.SelectedItem.Key)) {
                                _roomAllotmentLst.Add(new Option { Title = item.wCode + " - " + item.wName.Trim(), Key = item.RowID.ToString() });
                            }
                            if (SearchPanelVM.UcList3VM.SelectedItem.Key == "") {
                                if ((_roomAllotmentLst != null && _roomAllotmentLst.Where(s => s.Key == item.RowID.ToString()).FirstOrDefault() == null)) {
                                    _roomAllotmentLst.Add(new Option { Title = item.wCode + " - " + item.wName.Trim(), Key = item.RowID.ToString() });
                                }
                            }
                        }
                        RoomAllotmentLst = _roomAllotmentLst;
                        SearchPanelVM.UcList4VM.ItemList = _roomAllotmentLst;
                    }
                }
            }
        }
        #endregion

        #region PRIVATE FUNCTIONS
        private void RemoveRoomAllotmentDailyRecord(object pRecord) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord });
            }
        }

        private async void EditRoomAllotmentDailyRecord(object pRecord) {
            var _result = pRecord as GetHotelAllotmentDailyLstResult;
            ModelBase _param = new ModelBase() { bRowID = _result.RowId, bData = _result, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.ROOMALLOTMENTDAILYRECORDDTL };
            CreatePopup(typeof(RoomAllotmentDailyRecordDtlView), "", _param, true, ActionType.UPDATE);
            this.IsBusy = true;
            await LoadRoomAllotmentDailyRecordData();
            this.IsBusy = false;
        }

        private SearchPanelViewModel GetSearchPanelVM() {
            var _spvm = new SearchPanelViewModel(this.FunctionCd) {
                SearchPanelModel = new List<SearchPanelModel>()
            };

            _spvm.SearchPanelModel.Add(
               new SearchPanelModel {
                   pControl = SearchControl.UcList1,
                   pUcList_ItemListName = Lang.wStatus,
                   pVisibility = true,
                   pSeq = 6,
                   pParentPanel = ParentPanel.NormalPanel,
                   pUcList_ItemList = StatusLst,
                   pUcList_SelectionMode = SelectionMode.Single,
                   pUcList_ShowType = UcListShowType.ComboBox
               });

            _spvm.SearchPanelModel.Add(
              new SearchPanelModel {
                  pControl = SearchControl.UcList2,
                  pUcList_ItemListName = Lang.wHotel,
                  pVisibility = true,
                  pSeq = 1,
                  pParentPanel = ParentPanel.NormalPanel,
                  pUcList_ItemList = HotelLst,
                  pUcList_SelectionMode = SelectionMode.Single,
                  pUcList_ShowType = UcListShowType.ComboBox
              });

            _spvm.UcList2VM.PropertyChanged += UcList2VM_PropertyChanged;

            _spvm.SearchPanelModel.Add(
             new SearchPanelModel {
                 pControl = SearchControl.UcList3,
                 pUcList_ItemListName = Lang.wRoomName,
                 pVisibility = true,
                 pSeq = 2,
                 pParentPanel = ParentPanel.NormalPanel,
                 pUcList_ItemList = RoomLst,
                 pUcList_SelectionMode = SelectionMode.Single,
                 pUcList_ShowType = UcListShowType.ComboBox
             });

            _spvm.UcList3VM.PropertyChanged += UcList3VM_PropertyChanged;

            _spvm.SearchPanelModel.Add(
             new SearchPanelModel {
                 pControl = SearchControl.UcList4,
                 pUcList_ItemListName = Lang.wAllotment,
                 pVisibility = true,
                 pSeq = 3,
                 pParentPanel = ParentPanel.NormalPanel,
                 pUcList_ItemList = RoomAllotmentLst,
                 pUcList_SelectionMode = SelectionMode.Single,
                 pUcList_ShowType = UcListShowType.ComboBox
             });

            _spvm.SearchPanelModel.Add(
               new SearchPanelModel {
                   pControl = SearchControl.Date,
                   pUcList_ItemListName = Lang.wDateFrom,
                   pDate_DateText = Lang.wDateFrom,
                   pVisibility = true,
                   pSeq = 4,
                   pParentPanel = ParentPanel.NormalPanel,
                   pDateIsShowDate = true
               });

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pControl = SearchControl.Date2,
                    pUcList_ItemListName = Lang.wDateTo,
                    pDate_DateText = Lang.wDateTo,
                    pVisibility = true,
                    pSeq = 5,
                    pParentPanel = ParentPanel.NormalPanel,
                    pDateIsShowDate = true
                });
            return _spvm;
        }
        #endregion
    }
}