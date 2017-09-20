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
        private IBookingRepository __repository;
        private ObservableCollection<Option> __statusLst;
        private UcPagerViewModel __ucPagerVM;
        private ICommand __displayDetail;
        private ObservableCollection<GetHotelDailyCheckInRecordResult> __hotelDailyCheckInRecordData;
        #endregion private properties

        #region public properties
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
            LoadData();
            base.Preload();
        }

        #endregion

        #region Command
        public override void Run_ResetCommand() {
            if (__spvm != null) {
                __spvm.UcList2VM.SelectedItem = null;
                __spvm.UcList3VM.SelectedItem = null;
                __spvm.UcList4VM.SelectedItem = null;
                __spvm.UcList1VM.SelectedItem = null;
                __spvm.UcDateVM.wDate = null;
                __spvm.UcDate2VM.wDate = null;
            }
            LoadData();
            Run_Base_Command(CommandLst.SearchCommand);
            base.Run_ResetCommand();
        }

        public override bool Before_SearchCommand() {
            SearchStr = __spvm.GetSearchStr();

            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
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
                bLangCd = LoginInfo.wUsrSysLang,
                bPageNum = pageNum,
                bPageSize = pageSize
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
                            } else if (_sort.IndexOf("|wPrice_DESC|") == 0) {
                                list = list.OrderByDescending(s => s.wPrice).ToArray();
                            } else if (_sort.IndexOf("|wPrice|") == 0) {
                                list = list.OrderBy(s => s.wPrice).ToArray();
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
        #endregion

        #region Search Panel Binding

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

        private List<GetRoomAllotment_BookingResult> __hotelroomAllotmentLst;
        public List<GetRoomAllotment_BookingResult> HotelRoomAllotmentLst {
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
                         pControl = SearchControl.UcList2,
                         pUcList_ItemListName = Lang.wHotel,
                         pVisibility = true,
                         pSeq = 1,
                         pParentPanel = ParentPanel.NormalPanel,
                         pUcList_ItemList = HotelLst,
                         pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                         pUcList_ShowType = UcListShowType.ComboBox,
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

                    __spvm.SearchPanelModel.Add(
                     new SearchPanelModel {
                         pControl = SearchControl.UcList1,
                         pUcList_ItemListName = Lang.wStatus,
                         pVisibility = true,
                         pSeq = 6,
                         pParentPanel = ParentPanel.NormalPanel,
                         pUcList_ItemList = StatusLst.ToList(),
                         pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                         pUcList_ShowType = UcListShowType.ComboBox
                     });


                }
                return __spvm;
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
                        foreach (var item in HotelRoomAllotmentLst.Where(item => item.wRoomRid.ToString().Equals(__spvm.UcList3VM.SelectedItem.Key))) {
                            __roomAllotmentLst.Add(new Option { Title = item.wCode + " - " + item.wName.Trim(), Key = item.RowID.ToString() });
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
                LoadStatus();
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

        private void LoadHotelDropDown() {
            var request = new GetHotelListRt() {
                pIsLoadBaseHotel = '1',
                bLangCd = LoginInfo.wUsrSysLang,
                bPageNum = 1,
                bPageSize = 999
            };

            var response = __repository.GetHotelList(request);
            if (response.msg.Equals("OK") && response.wLst.Count() > 0) {
                var list = new List<Option>();
                list.Add(new Option { Title = string.Empty, Key = "" });
                list.AddRange(response.wLst.Select(item => new Option { Title = item.wCode + " - " + item.wName, Key = item.RowID.ToString() }));

                this.HotelLst = list;
            }
        }

        private void LoadRoomDropDown() {
            var request = new GetHotelRoomRt() {
                pStatus = ' ',
                bPageNum = 1,
                bPageSize = 999,
                bLangCd = LoginInfo.wUsrSysLang
            };

            var response = __repository.GetHotelRoom(request);
            if (response.msg.Equals("OK") && response.wLst.Count() > 0) {
                HotelRoomList = response.wLst.ToList();
            }

            var rooms = new List<Option>();
            rooms.Add(new Option { Title = string.Empty, Key = "" });
            this.RoomLst = rooms;
        }

        private void LoadStatus() {
            IsBusy = true;
            try {
                StatusLst = Helper.Utils.GetLookupList("COMMON_STATUS");

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void LoadRoomAllotmentNameList() {
            GetRoomAllotmentRt _rt = new GetRoomAllotmentRt() {
                pStatus = ' ',
                bPageNum = 1,
                bPageSize = 999,
                pwHotelRid = Convert.ToInt64(__spvm.UcList2VM.Key)
            };
            var response = __repository.GetRoomAllotment(_rt);
            __roomAllotmentLst.Add(new Option { Title = string.Empty, Key = "" });
            if (response.msg.Equals("OK") && response.wRecordCount > 0) {
                HotelRoomAllotmentLst = response.wLst.ToList();
            }
            __roomAllotmentLst = new List<Option>();
            __roomAllotmentLst.Add(new Option { Title = string.Empty, Key = "" });
            RoomAllotmentLst = __roomAllotmentLst;
        }
        #endregion

        #region UcPagerVM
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
