using CRM.Booking.BookingService;
using CRM.Booking.Service;
using CRM.Share.ViewModel;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;

namespace CRM.Booking.ViewModel {
    /// <summary>
    /// CRM > 基本管理 > 證件簽發地管理
    /// </summary>
    public class HotelAllotmentDailyRecordDtlViewModel : ViewModelBase {

        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__ucUpdatedbyVM != null) {
                __ucUpdatedbyVM.PropertyChanged -= __ucUpdatedbyVM_PropertyChanged;
                __ucUpdatedbyVM.Cleanup();
            }
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<HotelAllotmentDailyRecordDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        #region private properties
        private IBookingRepository __repository;
        #endregion private properties

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return this.__statusLst; }
            set {
                Set(() => StatusLst, ref __statusLst, value);
                RaisePropertyChanged("StatusLst");
            }
        }

        private UcUpdatedbyViewModel __ucUpdatedbyVM;
        public UcUpdatedbyViewModel UcUpdatedbyVM {
            get {
                //Load when using control
                if (__ucUpdatedbyVM == null) {
                    __ucUpdatedbyVM = new UcUpdatedbyViewModel();
                    __ucUpdatedbyVM.PropertyChanged += __ucUpdatedbyVM_PropertyChanged;
                }
                return __ucUpdatedbyVM;
            }
        }

        private void __ucUpdatedbyVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            RaisePropertyChanged("UcUpdatedbyViewModel" + "_" + e.PropertyName);
        }

        private long __noOfRoomsLeft;
        public long NoOfRoomsLeft {
            get { return this.__noOfRoomsLeft; }
            set {
                Set(() => NoOfRoomsLeft, ref __noOfRoomsLeft, value);
                RaisePropertyChanged("NoOfRoomsLeft");
            }
        }

        private string __Date;
        public string Date {
            get { return this.__Date; }
            set {
                Set(() => Date, ref __Date, value);
                RaisePropertyChanged("Date");
            }
        }

        private string __HotelName;
        public string HotelName {
            get { return this.__HotelName; }
            set {
                Set(() => HotelName, ref __HotelName, value);
                RaisePropertyChanged("HotelName");
            }
        }

        private long __HotelId;
        public long HotelId {
            get { return this.__HotelId; }
            set {
                Set(() => HotelId, ref __HotelId, value);
                RaisePropertyChanged("HotelId");
            }
        }

        private int? __totalRoomAllotmentOfHotel;
        public int? TotalRoomAllotmentOfHotel {
            get { return this.__totalRoomAllotmentOfHotel; }
            set {
                Set(() => TotalRoomAllotmentOfHotel, ref __totalRoomAllotmentOfHotel, value);
                RaisePropertyChanged("TotalRoomAllotmentOfHotel");
            }
        }

        private int? __noOfExtraRoomsInHotel;
        public int? NoOfExtraRoomsInHotel {
            get { return this.__noOfExtraRoomsInHotel; }
            set {
                Set(() => NoOfExtraRoomsInHotel, ref __noOfExtraRoomsInHotel, value);
                RaisePropertyChanged("NoOfExtraRoomsInHotel");
            }
        }

        private char __status;
        public char Status {
            get { return this.__status; }
            set {
                Set(() => Status, ref __status, value);
                RaisePropertyChanged("Status");
            }
        }

        private int? __noOfRoomsBookedInHotel;
        public int? NoOfRoomsBookedInHotel {
            get { return this.__noOfRoomsBookedInHotel; }
            set {
                Set(() => NoOfRoomsBookedInHotel, ref __noOfRoomsBookedInHotel, value);
                RaisePropertyChanged("NoOfRoomsBookedInHotel");
            }
        }

        private int? __noOfRoomsLeftInHotel;
        public int? NoOfRoomsLeftInHotel {
            get { return this.__noOfRoomsLeftInHotel; }
            set {
                Set(() => NoOfRoomsLeftInHotel, ref __noOfRoomsLeftInHotel, value);
                RaisePropertyChanged("NoOfRoomsLeftInHotel");
            }
        }

        private ObservableCollection<GetRoomAllotmentDailyRecordResult> __RoomAllotmentDailyRecordResult;
        public ObservableCollection<GetRoomAllotmentDailyRecordResult> RoomAllotmentDailyRecordResult {
            get { return __RoomAllotmentDailyRecordResult; }
            set { Set(() => RoomAllotmentDailyRecordResult, ref __RoomAllotmentDailyRecordResult, value); }
        }


        //Search Panel Binding
        private SearchPanelViewModel __spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (__spvm == null) {
                    __spvm = new SearchPanelViewModel(this.FunctionCd);
                    __spvm.SearchPanelModel = new List<SearchPanelModel>();
                    __spvm.SearchPanelModel.Add(
                       new SearchPanelModel {
                           pControl = SearchControl.UcList1,
                           pUcList_ItemListName = Lang.wStatus,
                           pVisibility = true,
                           pSeq = 1,
                           pParentPanel = ParentPanel.NormalPanel,
                           pUcList_ItemList = StatusLst.ToList(),
                           pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                           pUcList_ShowType = UcListShowType.ComboBox
                       });
                }
                return __spvm;
            }
        }

        public HotelAllotmentDailyRecordDtlViewModel(IBookingRepository pRepository) {
            __repository = pRepository;
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.HOTELALLOTMENTDAILYRECORDDTL;
            ModuleTitle = "HOTELALLOTMENTDAILYRECORDDTL";
            TitleName = Lang.typeHOTELALLOTMENTDAILYRECORDDTL_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.SearchCommand, false);
            Set_CommandEnable(CommandLst.ResetCommand, false);
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);
            Set_CommandEnable(CommandLst.SaveCommand, false);
            RoomAllotmentDailyRecordResult = new ObservableCollection<GetRoomAllotmentDailyRecordResult>();
            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                HotelId = (ParamIn.bData as GetHotelAllotmentDailyRecordResult).RowID;
                HotelName = (ParamIn.bData as GetHotelAllotmentDailyRecordResult).wName;
                TotalRoomAllotmentOfHotel = (ParamIn.bData as GetHotelAllotmentDailyRecordResult).wAllotmentQty;
                NoOfExtraRoomsInHotel = (ParamIn.bData as GetHotelAllotmentDailyRecordResult).wExtraQty;
                NoOfRoomsBookedInHotel = (ParamIn.bData as GetHotelAllotmentDailyRecordResult).wBookedQty;
                NoOfRoomsLeft = (int)(ParamIn.bData as GetHotelAllotmentDailyRecordResult).wRoomsLeft;
                Date = ((ParamIn.bData as GetHotelAllotmentDailyRecordResult).wDate).ToShortDateString();
                Status = (ParamIn.bData as GetHotelAllotmentDailyRecordResult).wStatus;
                UcUpdatedbyVM.wUpdByCName = (ParamIn.bData as GetHotelAllotmentDailyRecordResult).wUpdByCName;
                UcUpdatedbyVM.wUpdDt = (ParamIn.bData as GetHotelAllotmentDailyRecordResult).wUpdDt;
                UcUpdatedbyVM.wCreateDate = (ParamIn.bData as GetHotelAllotmentDailyRecordResult).wCrtDt;
                UcUpdatedbyVM.wCreatedByCName = (ParamIn.bData as GetHotelAllotmentDailyRecordResult).wCreatedByCName;
                UcUpdatedbyVM.IsShow = true;

                LoadRoomAllotmentDailyRecordData();
                TitleName = string.Format("{0} - {1}", HotelName, Date);
            }

            IsInitState = false;
            base.Preload();
        }

        #region Function

        private void LoadRoomAllotmentDailyRecordData() {
            IsBusy = true;
            try {
                GetRoomAllotmentDailyRecordRt _rt = new GetRoomAllotmentDailyRecordRt() {
                    pwStatus = null,
                    bPageNum = 1,
                    bPageSize = 999,
                    pwHotelRid = HotelId,
                    pwFromDate = (ParamIn.bData as GetHotelAllotmentDailyRecordResult).wDate,
                    pwToDate = (ParamIn.bData as GetHotelAllotmentDailyRecordResult).wDate,
                    bIp = LoginInfo.wCurrentIp
                };
                GetRoomAllotmentDailyRecordRp _u = __repository.GetRoomAllotmentDailyRecord(_rt);

                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        GetRoomAllotmentDailyRecordResult[] _lst = _u.wLst;
                        RoomAllotmentDailyRecordResult = new ObservableCollection<GetRoomAllotmentDailyRecordResult>(_lst);
                        if (__spvm != null) {
                            __spvm.ShowShortSearchPanel();
                        }
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        #endregion

    }
}
