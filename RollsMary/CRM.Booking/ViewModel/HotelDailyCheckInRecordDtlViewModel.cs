using CRM.Booking.BookingService;
using CRM.Booking.Service;
using CRM.Booking.View;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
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
        private List<MultipleSelection<long>> __debitCounterRidXMLKeys;
        private List<MultipleSelection<string>> __bookingStatusXMLKeys;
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
            UcAgentVM.wAgentCodeText = Lang.wDebitAgent;
            UcAgentVM.IsPopup = false;
            UcAgentVM.IsShowAgentRemark = false;
            if (HotelDailyCheckInResultData != null) {
                UcAgentVM.IncludeTerminate = "Y";
                UcAgentVM.wAgentCodeIn = HotelDailyCheckInResultData.wDebitAgentCodeIn;
                UcAgentVM.IncludeTerminate = string.Empty;
                wCounterRID = HotelDailyCheckInResultData.wDebitCounterRid.GetValueOrDefault(0);
                BookingRefNo = HotelDailyCheckInResultData.wRoomBookingRefNo;
            }
            LoadServerCounter();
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
                          wPrice = HotelDailyCheckInResultData.wRoomPrice,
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
            if (__hotelDailyCheckInOldData.wRoomPrice != HotelDailyCheckInResultData.wRoomPrice)
                return true;
            else if (__hotelDailyCheckInOldData.wCost != HotelDailyCheckInResultData.wCost)
                return true;
            else if (__hotelDailyCheckInOldData.wIncludeBreakfast != HotelDailyCheckInResultData.wIncludeBreakfast)
                return true;
            return false;
        }

        #endregion

        #region UC
        private UcAgentViewModel _UcAgentVM;

        public UcAgentViewModel UcAgentVM {
            get {
                //Load when using control
                if (_UcAgentVM == null) {
                    _UcAgentVM = new UcAgentViewModel(this.FunctionCd);
                }
                return _UcAgentVM;
            }
        }

        #endregion UC

        #region Load serverCounter
        private List<Option> __counterLst;
        public List<Option> CounterLst {
            get { return this.__counterLst; }
            set {
                Set(() => CounterLst, ref __counterLst, value);
            }
        }
        private long __wCounterRID;
        public long wCounterRID {
            get { return __wCounterRID; }
            set {
                Set(() => wCounterRID, ref __wCounterRID, value);
            }
        }
        public void LoadServerCounter() {
            List<Option> _serviceCountList = new List<Option>();
            foreach (mServiceCounterModel result in SysInfo.mServiceCounter)
                _serviceCountList.Add(new Option { Title = result.wCode.Trim() + " - " + result.wName.Trim(), Key = result.RowID.ToString() });
            CounterLst = _serviceCountList;
        }
        #endregion

        #region Related Booking

        private string __bookingRefNo;

        public string BookingRefNo {
            get { return __bookingRefNo; }
            set { this.Set(() => BookingRefNo, ref __bookingRefNo, value); }
        }
        public async void ShowRelatedBooking() {
            GetRoomBookingDetailsResult result = new GetRoomBookingDetailsResult();
            __debitCounterRidXMLKeys = new List<MultipleSelection<long>>();
            __bookingStatusXMLKeys = new List<MultipleSelection<string>>();
            GetRoomBookingDetailsRt request = new GetRoomBookingDetailsRt() {
                pOrderNo = null,
                pFromDt = null,
                pToDt = null,
                pDebitCounterRidXML = __debitCounterRidXMLKeys.ToArray(),
                pHotelRid = null,
                pDebitAgentCodeIn = null,
                pReqAgentCodeIn = null,
                pReqDeptCode = null,
                pFollowUpDeptCode = null,
                pAssBookerTel = null,
                pRoomRid = null,
                pRoomNo = null,
                pGetKeyMethod = null,
                pHasClientGetKey = null,
                pGetKeyPasscode = null,
                pCheckOutDt = null,
                pHotelBookingRID = null,
                pRoomBookingRID = HotelDailyCheckInResultData.wRoomBookingRid,
                pTravelPkgRid = null,
                pRefNo = null,
                pCounterRid = LoginInfo.wServiceCounterRid,
                pConfirmationNo = null,
                pIsExtension = null,
                pIsConsigned = null,
                pCallCustomer = null,
                pQuickCollectKey = null,
                pIsCleaning = null,
                pNoteRemark = null,
                pWarmReminderSMS = null,
                pIsConnectedRoom = null,
                pRoomSMSSent = null,
                pSameFloor = null,
                pHasStaffGetKey = null,
                pBookingStatusXML = __bookingStatusXMLKeys.ToArray(),
                pSort = null,
                bLangCd = LoginInfo.wUsrSysLang,
                bPageNum = 1,
                bPageSize = 20
            };
            try {
                var response = await __repository.GetRoomBookingDetailsAsync(request);
                if (response.msg == "OK") {
                    if (response.wRecordCount > 0) {
                        result = response.wLst[0];
                        ModelBase _param = new ModelBase() { bRowID = result.RowID, bData = result, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.ROOMBOOKINGDETAILS };
                        CreatePopup(typeof(RoomBookingDtlView), "", _param, true, ActionType.UPDATE);
                    } else {
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + response.msg);
                }

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }
        }
        #endregion Related Booking

    }
}
