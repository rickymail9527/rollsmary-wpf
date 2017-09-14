using CRM.Booking.BookingService;
using CRM.Booking.Service;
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
    /// <summary>
    /// CRM > Hotel Daily Check In Records Details page
    /// </summary>
    public class HotelDailyCheckInRecordDtlViewModel : ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<HotelDailyCheckInRecordDtlViewModel>(TypeKey);
            /**************************************************************/
        }

        #region Private properties
        private IBookingRepository __repository;
        private GetHotelDailyCheckInRecordResult __hotelDailyCheckInResultData;
        private ObservableCollection<Option> __statusLst;
        private string __nonceGuid = Guid.NewGuid().ToString();
        #endregion private properties

        #region Public Properties
        public GetHotelDailyCheckInRecordResult HotelDailyCheckInResultData {
            get { return __hotelDailyCheckInResultData; }
            set {
                Set(() => HotelDailyCheckInResultData, ref __hotelDailyCheckInResultData, value);
                RaisePropertyChanged("HotelDailyCheckInResultData");
            }
        }

        public HotelDailyCheckInRecordDtlViewModel(IBookingRepository pRepository) {
            __repository = pRepository;
        }

        #endregion

        #region Data binding
        public ObservableCollection<Option> StatusLst {
            get { return this.__statusLst; }
            set {
                Set(() => StatusLst, ref __statusLst, value);
                RaisePropertyChanged("StatusLst");
            }
        }
        #endregion

        #region Preload methods
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.HOTELDAILYCHECKINRECORDDTL;
            ModuleTitle = "HOTELDAILYCHECKINRECORDDTL";
            TitleName = Lang.typeHOTELDAILYCHECKINRECORDDTL_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            HotelDailyCheckInResultData = ParamIn.bData as GetHotelDailyCheckInRecordResult;
            Set_CommandEnable(CommandLst.SearchCommand, false);
            Set_CommandEnable(CommandLst.ResetCommand, false);
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);
            //Set_CommandEnable(CommandLst.SaveCommand, true);
            LoadStatus();
            KeepOldValues();

            IsInitState = false;
            base.Preload();
        }

        private void LoadStatus() {
            IsBusy = true;
            try {
                StatusLst = Helper.Utils.GetLookupList("COMMON_STATUS", false);

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        #endregion

        #region Save Command

        public override async void Run_SaveCommand() {
            try {
                IsBusy = true;
                List<SetHotelDailyCheckInRecordResult> list = new List<SetHotelDailyCheckInRecordResult>();
                list.Add(
                      new SetHotelDailyCheckInRecordResult {
                          RowID = HotelDailyCheckInResultData.RowID,
                          wPrice = HotelDailyCheckInResultData.wPrice,
                          wAgencyRoom = HotelDailyCheckInResultData.IsAgencyRoom.HasValue ? 'Y' : 'N',
                          wCost = HotelDailyCheckInResultData.wCost,
                          wDismiss = HotelDailyCheckInResultData.wDismiss,
                          wExtent = HotelDailyCheckInResultData.wExtent,
                          wExtraRoom = HotelDailyCheckInResultData.wExtraRoom,
                          wStatus = HotelDailyCheckInResultData.wStatus,
                          wIncludeBreakfast = HotelDailyCheckInResultData.wIncludeBreakfast,
                          //wUpdBy = (long)LoginInfo.wUserRid
                          wUpdBy = base.UpdateUserRid ?? 0
                      });

                SetHotelDailyCheckInRecordRt _rt = new SetHotelDailyCheckInRecordRt();

                _rt.pLst = list.ToArray();
                _rt.bActionType = ParamIn.bActionType.ToString().ToCharArray()[0];
                _rt.bMainCompNo = LoginInfo.wCompMainNo;
                _rt.bNonceToken = __nonceGuid;

                SetHotelDailyCheckInRecordRp _rp = await Task.Factory.StartNew(() => __repository.SetHotelDailyCheckInRecord(_rt, ParamIn.bActionType));

                ParamOut = ParamIn;
                if (_rp.msg.Equals("OK")) {
                    ShowMessage(DialogType.Information, Lang.Msg_SaveSuccess);
                    ParamIn.bActionType = ActionType.UPDATE;
                } else
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Booking Details", ParamIn.bActionType.ToString(), _rp.msg));
                Run_CloseCommand();
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Hotel Booking", ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }
            base.Run_SaveCommand();
        }

        #endregion

        #region Close Command
        private GetHotelDailyCheckInRecordResult __hotelDailyCheckInOldData { get; set; }

        public override bool Before_CloseCommand() {
            if (!IsDirty && CompareChanges())
                IsDirty = true;
            bool result = base.Before_CloseCommand();
            if (!result) {
                Run_Base_Command(CommandLst.SaveCommand);
            }
            return result;
        }

        private void KeepOldValues() {
            __hotelDailyCheckInOldData = (GetHotelDailyCheckInRecordResult)RollsMary.Share.Utils.CloneObject(HotelDailyCheckInResultData);
            IsDirty = false;
        }

        private bool CompareChanges() {
            if (__hotelDailyCheckInOldData.wPrice != HotelDailyCheckInResultData.wPrice)
                return true;
            else if (__hotelDailyCheckInOldData.wCost != HotelDailyCheckInResultData.wCost)
                return true;
            else if (__hotelDailyCheckInOldData.wIncludeBreakfast != HotelDailyCheckInResultData.wIncludeBreakfast)
                return true;
            return false;
        }

        #endregion

    }
}
