using CRM.Booking.BookingService;
using CRM.Booking.Service;
using CRM.Share.ViewModel;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Threading.Tasks;

namespace CRM.Booking.ViewModel {
    internal class RoomAllotmentDailyRecordDtlViewModel : ViewModelBase {

        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__ucUpdatedbyVM != null) {
                __ucUpdatedbyVM.PropertyChanged -= __ucUpdatedbyVM_PropertyChanged;
                __ucUpdatedbyVM.Cleanup();
            }
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<RoomAllotmentDailyRecordDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        #region private properties
        private IBookingRepository __repository;
        private GetRoomAllotmentDailyRecordResult _oldRoomAllotmentDailyRecordResult;
        #endregion private properties

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return this.__statusLst; }
            set {
                Set(() => StatusLst, ref __statusLst, value);
                RaisePropertyChanged("StatusLst");
            }
        }
        private int __noOfRoomsLeft;
        public int NoOfRoomsLeft {
            get { return this.__noOfRoomsLeft; }
            set {
                Set(() => NoOfRoomsLeft, ref __noOfRoomsLeft, value);
                RaisePropertyChanged("NoOfRoomsLeft");
            }
        }

        private bool __isEnableEdit;
        public bool IsEnableEdit {
            get { return this.__isEnableEdit; }
            set {
                Set(() => IsEnableEdit, ref __isEnableEdit, value);
                RaisePropertyChanged("IsEnableEdit");
            }
        }

        private bool __isEnableRoom;
        public bool IsEnableRoom {
            get { return this.__isEnableRoom; }
            set {
                Set(() => IsEnableRoom, ref __isEnableRoom, value);
                RaisePropertyChanged("IsEnableRoom");
            }
        }

        private bool __wIsCustomized;
        public bool wIsCustomized {
            get { return this.__wIsCustomized; }
            set {
                Set(() => wIsCustomized, ref __wIsCustomized, value);
                RaisePropertyChanged("wIsCustomized");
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

        private string __dailyAllotmentDate;
        public string dailyAllotmentDate {
            get { return this.__dailyAllotmentDate; }
            set {
                Set(() => dailyAllotmentDate, ref __dailyAllotmentDate, value);
                RaisePropertyChanged("dailyAllotmentDate");
            }
        }

        private GetRoomAllotmentDailyRecordResult _RoomAllotmentDailyRecordResult;
        public GetRoomAllotmentDailyRecordResult RoomAllotmentDailyRecordResult {
            get { return _RoomAllotmentDailyRecordResult; }
            set {
                Set(() => RoomAllotmentDailyRecordResult, ref _RoomAllotmentDailyRecordResult, value);
                RaisePropertyChanged("RoomAllotmentDailyRecordResult");
            }
        }

        public RoomAllotmentDailyRecordDtlViewModel(IBookingRepository pRepository) {
            __repository = pRepository;
        }
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.ROOMALLOTMENTDAILYRECORDDTL;
            ModuleTitle = "ROOMALLOTMENTDAILYRECORDDTL";
            TitleName = Lang.typeROOMALLOTMENTDAILYRECORDDTL_Core;
            base.Set_ViewModel();
        }
        private bool __isDetailEnable = true;
        public bool IsDetailEnable {
            get { return this.__isDetailEnable; }
            set {
                Set(() => IsDetailEnable, ref __isDetailEnable, value);
            }
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.SearchCommand, false);
            Set_CommandEnable(CommandLst.ResetCommand, false);
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);
            //Set_CommandEnable(CommandLst.SaveCommand, true);
            RoomAllotmentDailyRecordResult = new GetRoomAllotmentDailyRecordResult();
            _oldRoomAllotmentDailyRecordResult = new GetRoomAllotmentDailyRecordResult();
            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                _oldRoomAllotmentDailyRecordResult = (GetRoomAllotmentDailyRecordResult)RollsMary.Share.Utils.CloneObject(ParamIn.bData);
                IsEnableEdit = false;
                RoomAllotmentDailyRecordResult.RowId = (ParamIn.bData as GetRoomAllotmentDailyRecordResult).RowId;
                RoomAllotmentDailyRecordResult.wHotelName = (ParamIn.bData as GetRoomAllotmentDailyRecordResult).wHotelName;
                RoomAllotmentDailyRecordResult.wHotelRoomName = (ParamIn.bData as GetRoomAllotmentDailyRecordResult).wHotelRoomName;
                RoomAllotmentDailyRecordResult.wAllotmentGroupName = (ParamIn.bData as GetRoomAllotmentDailyRecordResult).wAllotmentGroupName;
                RoomAllotmentDailyRecordResult.wAllotmentGroupRid = (ParamIn.bData as GetRoomAllotmentDailyRecordResult).wAllotmentGroupRid;
                RoomAllotmentDailyRecordResult.wDate = (ParamIn.bData as GetRoomAllotmentDailyRecordResult).wDate;
                RoomAllotmentDailyRecordResult.wCurrCode = (ParamIn.bData as GetRoomAllotmentDailyRecordResult).wCurrCode;
                RoomAllotmentDailyRecordResult.wRoomPrice = (ParamIn.bData as GetRoomAllotmentDailyRecordResult).wRoomPrice;
                RoomAllotmentDailyRecordResult.wBreakfastPrice = (ParamIn.bData as GetRoomAllotmentDailyRecordResult).wBreakfastPrice;
                RoomAllotmentDailyRecordResult.wRoomCost = (ParamIn.bData as GetRoomAllotmentDailyRecordResult).wRoomCost;
                RoomAllotmentDailyRecordResult.wStatus = (ParamIn.bData as GetRoomAllotmentDailyRecordResult).wStatus;
                RoomAllotmentDailyRecordResult.wAllotmentStatus = (ParamIn.bData as GetRoomAllotmentDailyRecordResult).wAllotmentStatus;
                RoomAllotmentDailyRecordResult.wCrtDt = (ParamIn.bData as GetRoomAllotmentDailyRecordResult).wCrtDt;
                RoomAllotmentDailyRecordResult.wCrtBy = (ParamIn.bData as GetRoomAllotmentDailyRecordResult).wCrtBy;
                RoomAllotmentDailyRecordResult.wUpdDt = (ParamIn.bData as GetRoomAllotmentDailyRecordResult).wUpdDt;
                RoomAllotmentDailyRecordResult.wUpdBy = (ParamIn.bData as GetRoomAllotmentDailyRecordResult).wUpdBy;
                RoomAllotmentDailyRecordResult.wAllotmentQty = (ParamIn.bData as GetRoomAllotmentDailyRecordResult).wAllotmentQty;
                RoomAllotmentDailyRecordResult.wBookedQty = (ParamIn.bData as GetRoomAllotmentDailyRecordResult).wBookedQty;
                RoomAllotmentDailyRecordResult.wExtraQty = (ParamIn.bData as GetRoomAllotmentDailyRecordResult).wExtraQty;
                NoOfRoomsLeft = (RoomAllotmentDailyRecordResult.wAllotmentQty + RoomAllotmentDailyRecordResult.wExtraQty) - RoomAllotmentDailyRecordResult.wBookedQty;
                RoomAllotmentDailyRecordResult.wRecordCount = (ParamIn.bData as GetRoomAllotmentDailyRecordResult).wRecordCount;
                wIsCustomized = (ParamIn.bData as GetRoomAllotmentDailyRecordResult).wIsCustomized == 'Y';
                TitleName = RoomAllotmentDailyRecordResult.wDate.ToShortDateString();
                dailyAllotmentDate = RoomAllotmentDailyRecordResult.wDate.ToShortDateString();


                UcUpdatedbyVM.wUpdByCName = (ParamIn.bData as GetRoomAllotmentDailyRecordResult).wUpdByCName;
                UcUpdatedbyVM.wUpdDt = (ParamIn.bData as GetRoomAllotmentDailyRecordResult).wUpdDt;
                UcUpdatedbyVM.wCreateDate = (ParamIn.bData as GetRoomAllotmentDailyRecordResult).wCrtDt;
                UcUpdatedbyVM.wCreatedByCName = (ParamIn.bData as GetRoomAllotmentDailyRecordResult).wCreatedByCName;

                UcUpdatedbyVM.IsShow = true;

                Set_CommandEnable(CommandLst.DelCommand, this.CanDelete &&
               (string.Equals(RoomAllotmentDailyRecordResult.wStatus.ToString(), "P", StringComparison.OrdinalIgnoreCase) ||
               string.Equals(RoomAllotmentDailyRecordResult.wStatus.ToString(), "A", StringComparison.OrdinalIgnoreCase)));

                if (RoomAllotmentDailyRecordResult.wStatus.ToString() == "T") { IsDetailEnable = false; }
            }

            IsInitState = false;
            base.Preload();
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

        private bool CompareRoomAllotmentDtl() {
            char isEdited = wIsCustomized == true ? 'Y' : 'N';
            if (RoomAllotmentDailyRecordResult.wAllotmentQty != _oldRoomAllotmentDailyRecordResult.wAllotmentQty)
                return true;
            else if (isEdited != _oldRoomAllotmentDailyRecordResult.wIsCustomized)
                return true;

            return false;
        }

        public override async void Run_SaveCommand() {
            try {
                IsBusy = true;
                if (_oldRoomAllotmentDailyRecordResult != null) {
                    if (RoomAllotmentDailyRecordResult.wAllotmentQty != _oldRoomAllotmentDailyRecordResult.wAllotmentQty) {
                        wIsCustomized = true;
                    }
                }
                List<SetRoomAllotmentDailyRecordResult> list = new List<SetRoomAllotmentDailyRecordResult>();
                list.Add(
                     new SetRoomAllotmentDailyRecordResult {
                         RowId = RoomAllotmentDailyRecordResult.RowId,
                         //wUpdBy = (long)LoginInfo.wUserRid,
                         wUpdBy = base.UpdateUserRid ?? 0,
                         wStatus = RoomAllotmentDailyRecordResult.wStatus,
                         wAllotmentQty = RoomAllotmentDailyRecordResult.wAllotmentQty,
                         wIsCustomized = wIsCustomized ? 'Y' : 'N'
                     });

                SetRoomAllotmentDailyRecordRt rt = new SetRoomAllotmentDailyRecordRt();

                rt.pLst = list.ToArray();
                rt.bActionType = ParamIn.bActionType.ToString().ToCharArray()[0];
                rt.bMainCompNo = LoginInfo.wCompMainNo;
                rt.bIp = LoginInfo.wCurrentIp;
                await Task.Factory.StartNew(() => __repository.SetRoomAllotmentDailyRecord(rt, ParamIn.bActionType));
                Run_CloseCommand();
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Set Room Allotment Daily Record ", ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }
            base.Run_SaveCommand();
        }

        public override bool Before_CloseCommand() {
            if (!IsDirty) {
                IsDirty = CompareRoomAllotmentDtl();
            }

            bool result = base.Before_CloseCommand();
            if (!result) {
                Run_Base_Command(CommandLst.SaveCommand);
            }
            return result;
        }


        #region DeleteCommand
        public override void Run_DelCommand() {
            try {
                GetRoomAllotmentDailyRecordResult result = _oldRoomAllotmentDailyRecordResult;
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
            }

            base.Run_DelCommand();
            base.Run_CloseCommand();
        }
        #endregion

    }
}

