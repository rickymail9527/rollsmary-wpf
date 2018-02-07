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
            if (__UcPagerVM != null) {
                __UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                __UcPagerVM.Cleanup();
            }
            __spvm.Cleanup();
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<RoomAllotmentDailyRecordLstViewModel>(TypeKey);
            /**************************************************************/
        }
        private IBookingRepository __repository;

        private UcPagerViewModel __UcPagerVM;
        public UcPagerViewModel UcPagerVM {
            get {
                if (__UcPagerVM == null) {
                    __UcPagerVM = new UcPagerViewModel();
                    __UcPagerVM.PageSize = 100;
                    __UcPagerVM.PageNum = 1;
                    __UcPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;
                }
                return __UcPagerVM;
            }
        }

        public RoomAllotmentDailyRecordLstViewModel(IBookingRepository pRepository) {
            __repository = pRepository;
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.ROOMALLOTMENTDAILYRECORDLST;
            ModuleTitle = "ROOMALLOTMENTDAILYRECORDLST";
            TitleName = Lang.typeROOMALLOTMENTDAILYRECORDLST_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            //Set_CommandEnable(CommandLst.SearchCommand, true);
            //Set_CommandEnable(CommandLst.ResetCommand, true);
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);
            LoadRoomAllotmentDailyRecordData();
            base.Preload();
        }

        public async override void Run_ListViewExportAllCommand(object pListView) {
            this.IsBusy = true;

            var list = await this.LoadRoomAllotmentDailyRecordData(1, int.MaxValue);
            if (list?.Any() == true) {
                ExportToExcel.ExportFromListView<GetRoomAllotmentDailyRecordResult>(pListView as ListView, list);
            }

            base.Run_ListViewExportAllCommand(pListView);

            this.IsBusy = false;
        }

        #region Command

        #region ResetCommand
        public override void Run_ResetCommand() {
            if (__spvm != null) {
                //__spvm.Reset();
                __spvm.UcList2VM.SelectedItem = null;
                __spvm.UcList3VM.SelectedItem = null;
                __spvm.UcList4VM.SelectedItem = null;
                __spvm.UcList1VM.SelectedItem = null;
                __spvm.UcDateVM.wDate = null;
                __spvm.UcDate2VM.wDate = null;
            }
            LoadRoomAllotmentDailyRecordData();
            //Run_Base_Command(CommandLst.SearchCommand);
            base.Run_ResetCommand();
        }
        #endregion

        #region SearchCommand
        public override bool Before_SearchCommand() {
            SearchStr = __spvm.GetSearchStr();
            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            __UcPagerVM.PageNum = 1;
            //LoadRoomAllotmentDailyRecordData(); This command is run inside __UcPagerVM Property Changed.            
            base.Run_SearchCommand();
        }

        public override void Run_AddCommand() {
            ModelBase _param = new ModelBase() { bData = RoomAllotmentDailyRecordResult, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.ROOMALLOTMENTDAILYRECORDDTL };
            CreatePopup(typeof(RoomAllotmentDailyRecordDtlView), "", _param, true, ActionType.INSERT);
            LoadRoomAllotmentDailyRecordData();
            base.Run_AddCommand();
        }

        #endregion

        #region Command

        #region EditRoomAllotmentDailyRecord
        private ICommand __editRoomAllotmentDailyRecord;
        public ICommand editRoomAllotmentDailyRecord {
            get {
                if (__editRoomAllotmentDailyRecord == null) {
                    __editRoomAllotmentDailyRecord = new RelayCommand<object>((param) => EditRoomAllotmentDailyRecord(param));
                }
                return __editRoomAllotmentDailyRecord;
            }
        }

        private void EditRoomAllotmentDailyRecord(object pRecord) {

            GetRoomAllotmentDailyRecordResult _result = pRecord as GetRoomAllotmentDailyRecordResult;
            ModelBase _param = new ModelBase() { bRowID = _result.RowId, bData = _result, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.ROOMALLOTMENTDAILYRECORDDTL };
            CreatePopup(typeof(RoomAllotmentDailyRecordDtlView), "", _param, true, ActionType.UPDATE);
            LoadRoomAllotmentDailyRecordData();
        }
        #endregion

        #region RemoveRoomAllotmentDailyRecord
        private ICommand __removeRoomAllotmentDailyRecord;
        public ICommand removeRoomAllotmentDailyRecord {
            get {
                if (__removeRoomAllotmentDailyRecord == null)
                    __removeRoomAllotmentDailyRecord = new RelayCommand<object>((param) => RemoveRoomAllotmentDailyRecord(param));
                return __removeRoomAllotmentDailyRecord;
            }
        }

        private void RemoveRoomAllotmentDailyRecord(object pRecord) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord });
            }
        }

        private void OnDeleteData(GetRoomAllotmentDailyRecordResult pRecord) {
            IsBusy = true;
            try {
                GetRoomAllotmentDailyRecordResult result = pRecord;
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
                __repository.SetRoomAllotmentDailyRecord(rt, ActionType.DELETE);
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Hotel Room Delete", ex.Message));
            } finally {
                IsBusy = false;
            }
            LoadRoomAllotmentDailyRecordData();
        }

        #region ProcessAction
        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            OnDeleteData(pParam.bData as GetRoomAllotmentDailyRecordResult);
        }
        #endregion

        #endregion

        #endregion

        #endregion

        private bool __isReturnBusy = false;
        public bool IsReturnBusy {
            get { return __isReturnBusy; }
            set { Set(() => IsReturnBusy, ref __isReturnBusy, value); }
        }

        #region Data Binding
        private ObservableCollection<GetRoomAllotmentDailyRecordResult> __RoomAllotmentDailyRecordResult;
        public ObservableCollection<GetRoomAllotmentDailyRecordResult> RoomAllotmentDailyRecordResult {
            get { return __RoomAllotmentDailyRecordResult; }
            set { Set(() => RoomAllotmentDailyRecordResult, ref __RoomAllotmentDailyRecordResult, value); }
        }

        #endregion

        #region Function
        private async void LoadRoomAllotmentDailyRecordData() {
            this.IsBusy = true;

            var list = await this.LoadRoomAllotmentDailyRecordData(__UcPagerVM.PageNum, __UcPagerVM.PageSize);
            if (list?.Any() == true) {
                RoomAllotmentDailyRecordResult = new ObservableCollection<GetRoomAllotmentDailyRecordResult>(list);
                __UcPagerVM.RecordCount = RoomAllotmentDailyRecordResult.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                if (__spvm != null) {
                    __spvm.ShowShortSearchPanel();
                }
            } else {
                if (RoomAllotmentDailyRecordResult != null)
                    RoomAllotmentDailyRecordResult.Clear();

                __UcPagerVM.RecordCount = 0;
            }

            this.IsBusy = false;
        }

        private async Task<GetRoomAllotmentDailyRecordResult[]> LoadRoomAllotmentDailyRecordData(int pageNum, int pageSize) {
            GetRoomAllotmentDailyRecordRt request = new GetRoomAllotmentDailyRecordRt() {
                bPageNum = pageNum,
                bPageSize = pageSize,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            if (!string.IsNullOrEmpty(__spvm.UcList1VM.Key))
                request.pwStatus = Convert.ToChar(string.IsNullOrEmpty(__spvm.UcList1VM.Key) ? "" : __spvm.UcList1VM.Key);
            if (!string.IsNullOrEmpty(__spvm.UcList2VM.Key))
                request.pwHotelRid = Convert.ToInt64(__spvm.UcList2VM.Key);
            if (!string.IsNullOrEmpty(__spvm.UcList3VM.Key))
                request.pwRoomRid = Convert.ToInt64(__spvm.UcList3VM.Key);
            if (!string.IsNullOrEmpty(__spvm.UcList4VM.Key))
                request.pwAllotmentGroupRid = Convert.ToInt64(__spvm.UcList4VM.Key);
            if (__spvm.UcDateVM.wDate.HasValue)
                request.pwFromDate = __spvm.UcDateVM.wDate;
            if (__spvm.UcDate2VM.wDate.HasValue)
                request.pwToDate = __spvm.UcDate2VM.wDate;

            try {
                var response = await __repository.GetRoomAllotmentDailyRecordAsync(request);
                if (response.msg == "OK") {
                    if (response.wRecordCount > 0) {
                        var list = response.wLst;
                        string _sort = __UcPagerVM.SortParam ?? "";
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
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + response.msg);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }

            return null;
        }
        #endregion

        #region UC
        //Search Panel Binding
        private SearchPanelViewModel __spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (__spvm == null) {
                    __spvm = new SearchPanelViewModel(this.FunctionCd);
                    __spvm.SearchPanelModel = new List<SearchPanelModel>();

                    LoadFilterData();

                    __spvm.SearchPanelModel.Add(
                       new SearchPanelModel {
                           pControl = SearchControl.UcList1,
                           pUcList_ItemListName = Lang.wStatus,
                           pVisibility = true,
                           pSeq = 6,
                           pParentPanel = ParentPanel.NormalPanel,
                           pUcList_ItemList = StatusLst,
                           pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                           pUcList_ShowType = UcListShowType.ComboBox
                       });

                    __spvm.SearchPanelModel.Add(
                      new SearchPanelModel {
                          pControl = SearchControl.UcList2,
                          pUcList_ItemListName = Lang.wHotel,
                          pVisibility = true,
                          pSeq = 1,
                          pParentPanel = ParentPanel.NormalPanel,
                          pUcList_ItemList = HotelLst,
                          pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                          pUcList_ShowType = UcListShowType.ComboBox
                      });

                    __spvm.UcList2VM.PropertyChanged += UcList2VM_PropertyChanged;

                    __spvm.SearchPanelModel.Add(
                     new SearchPanelModel {
                         pControl = SearchControl.UcList3,
                         pUcList_ItemListName = Lang.wRoomName,
                         pVisibility = true,
                         pSeq = 2,
                         pParentPanel = ParentPanel.NormalPanel,
                         pUcList_ItemList = RoomLst,
                         pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                         pUcList_ShowType = UcListShowType.ComboBox
                     });

                    __spvm.UcList3VM.PropertyChanged += UcList3VM_PropertyChanged;

                    __spvm.SearchPanelModel.Add(
                     new SearchPanelModel {
                         pControl = SearchControl.UcList4,
                         pUcList_ItemListName = Lang.wAllotment,
                         pVisibility = true,
                         pSeq = 3,
                         pParentPanel = ParentPanel.NormalPanel,
                         pUcList_ItemList = RoomAllotmentLst,
                         pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                         pUcList_ShowType = UcListShowType.ComboBox
                     });

                    __spvm.SearchPanelModel.Add(
                   new SearchPanelModel {
                       pControl = SearchControl.Date,
                       pUcList_ItemListName = Lang.wDateFrom,
                       pDate_DateText = Lang.wDateFrom,
                       pVisibility = true,
                       pSeq = 4,
                       pParentPanel = ParentPanel.NormalPanel,
                       pDateIsShowDate = true
                   });

                    __spvm.SearchPanelModel.Add(
                    new SearchPanelModel {
                        pControl = SearchControl.Date2,
                        pUcList_ItemListName = Lang.wDateTo,
                        pDate_DateText = Lang.wDateTo,
                        pVisibility = true,
                        pSeq = 5,
                        pParentPanel = ParentPanel.NormalPanel,
                        pDateIsShowDate = true
                    });
                }
                return __spvm;
            }
        }

        private List<Option> __statusLst;
        public List<Option> StatusLst {
            get { return this.__statusLst; }
            set {
                Set(() => StatusLst, ref __statusLst, value);
                RaisePropertyChanged("StatusLst");
            }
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
            set {
                Set(() => RoomLst, ref __roomLst, value);
                RaisePropertyChanged("RoomLst");
            }
        }

        private List<Option> __serviceCounterLst;
        public List<Option> ServiceCounterLst {
            get { return __serviceCounterLst; }
            set {
                Set(() => ServiceCounterLst, ref __serviceCounterLst, value);
                RaisePropertyChanged("ServiceCounterLst");
            }
        }

        private List<Option> __roomAllotmentLst;
        public List<Option> RoomAllotmentLst {
            get { return __roomAllotmentLst; }
            set {
                Set(() => RoomAllotmentLst, ref __roomAllotmentLst, value);
                RaisePropertyChanged("RoomAllotmentLst");
            }
        }


        private void UcList2VM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "SelectedItem") {
                if (sender != null) {
                    if (__spvm.UcList2VM.SelectedItem != null && HotelRoomList != null && HotelRoomList.Count > 0) {
                        __roomLst = new List<Option>();
                        __roomLst.Add(new Option { Title = string.Empty, Key = "" });
                        foreach (var item in HotelRoomList) {
                            if (item.wHotelRid.ToString().Equals(__spvm.UcList2VM.SelectedItem.Key)) {
                                __roomLst.Add(new Option { Title = item.wCode + " - " + item.wName.Trim(), Key = item.RowID.ToString() });
                            }
                        }
                        RoomLst = __roomLst;
                        __spvm.UcList3VM.ItemList = RoomLst;
                        LoadRoomAllotmentNameList();
                    }
                }
            }
        }

        private void UcList3VM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "SelectedItem") {
                if (sender != null) {
                    if (__spvm.UcList3VM.SelectedItem != null && HotelRoomAllotmentLst != null && HotelRoomAllotmentLst.Count > 0) {
                        __roomAllotmentLst = new List<Option>();
                        __roomAllotmentLst.Add(new Option { Title = string.Empty, Key = "" });
                        foreach (GetRoomAllotmentNotServiceCounter_BookingResult item in HotelRoomAllotmentLst) {
                            if (item.wRoomRid.ToString().Equals(__spvm.UcList3VM.SelectedItem.Key)) {
                                __roomAllotmentLst.Add(new Option { Title = item.wCode + " - " + item.wName.Trim(), Key = item.RowID.ToString() });
                            }
                            if (__spvm.UcList3VM.SelectedItem.Key == "") {
                                if ((__roomAllotmentLst != null && __roomAllotmentLst.Where(s => s.Key == item.RowID.ToString()).FirstOrDefault() == null)) {
                                    __roomAllotmentLst.Add(new Option { Title = item.wCode + " - " + item.wName.Trim(), Key = item.RowID.ToString() });
                                }
                            }
                        }
                        RoomAllotmentLst = __roomAllotmentLst;
                        __spvm.UcList4VM.ItemList = RoomAllotmentLst;
                    }
                }
            }
        }


        private void LoadFilterData() {
            IsBusy = true;
            try {
                LoadStatusDropDown();
                LoadHotelDropDown();
                LoadRoomDropDown();

                __roomAllotmentLst = new List<Option>();
                __roomAllotmentLst.Add(new Option { Title = string.Empty, Key = "" });
                RoomAllotmentLst = __roomAllotmentLst;

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void LoadStatusDropDown() {
            StatusLst = Helper.Utils.GetLookupList("COMMON_STATUS").ToList();
        }

        private void LoadHotelDropDown() {
            __hotelLstt = new List<Option>();
            __hotelLstt.Add(new Option { Title = string.Empty, Key = "" });
            GetHotelListRt _rt = new GetHotelListRt() {
                pIsLoadBaseHotel = '1',
                bLangCd = LoginInfo.wUsrSysLang,
                bPageNum = 1,
                bPageSize = 999,
                bIp = LoginInfo.wCurrentIp
            };
            GetHotelListRp _u = __repository.GetHotelList(_rt);
            if (_u.msg.Equals("OK") && _u.wLst.Count() > 0) {
                foreach (GetHotelListResult item in _u.wLst) {
                    __hotelLstt.Add(new Option { Title = item.wCode + " - " + item.wName, Key = item.RowID.ToString() });
                }
                HotelLst = __hotelLstt;
            }
        }

        private void LoadRoomDropDown() {
            List<GetHotelRoom_BookingResult> _hotelRoomLst = new List<GetHotelRoom_BookingResult>();
            GetHotelRoomRt _rt = new GetHotelRoomRt() {
                pStatus = ' ',
                bLangCd = LoginInfo.wUsrSysLang,
                bPageNum = 1,
                bPageSize = 999,
                bIp = LoginInfo.wCurrentIp
            };

            var response = __repository.GetHotelRoom(_rt);
            if (response.msg.Equals("OK") && response.wLst.Count() > 0) {
                HotelRoomList = response.wLst.ToList();
            }
            __roomLst = new List<Option>();
            __roomLst.Add(new Option { Title = string.Empty, Key = "" });
            RoomLst = __roomLst;

        }

        private void LoadRoomAllotmentNameList() {
            GetRoomAllotmentRt _rt = new GetRoomAllotmentRt() {
                pStatus = ' ',
                bPageNum = 1,
                bPageSize = 999,
                pwHotelRid = Convert.ToInt64(__spvm.UcList2VM.Key),
                bIp = LoginInfo.wCurrentIp
            };
            var response = __repository.GetRoomAllotmentNoServiceCounter(_rt);
            __roomAllotmentLst.Add(new Option { Title = string.Empty, Key = "" });
            if (HotelRoomAllotmentLst != null) {
                HotelRoomAllotmentLst.Clear();
            }
            if (response.msg.Equals("OK") && response.wRecordCount > 0) {
                HotelRoomAllotmentLst = response.wLst.ToList();

            }
            __roomAllotmentLst = new List<Option>();
            __roomAllotmentLst.Add(new Option { Title = string.Empty, Key = "" });

            foreach (GetRoomAllotmentNotServiceCounter_BookingResult item in HotelRoomAllotmentLst) {
                if ((__roomAllotmentLst != null && __roomAllotmentLst.Where(s => s.Key == item.RowID.ToString()).FirstOrDefault() == null)) {
                    __roomAllotmentLst.Add(new Option { Title = item.wCode + " - " + item.wName.Trim(), Key = item.RowID.ToString() });
                }

            }
            RoomAllotmentLst = __roomAllotmentLst;
            __spvm.UcList4VM.ItemList = RoomAllotmentLst;

        }

        #endregion

        #region UcPagerVM
        void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    LoadRoomAllotmentDailyRecordData();
                    break;
            }
        }
        #endregion
    }
}