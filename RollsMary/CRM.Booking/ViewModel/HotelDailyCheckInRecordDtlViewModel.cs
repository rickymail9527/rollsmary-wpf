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
using System.Linq;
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

        #region FIELDS
        private IBookingRepository __repository;
        private string __nonceGuid = Guid.NewGuid().ToString();
        private GetHotelDailyCheckInRecordResult __oldHotelDailyCheckInData;
        private List<MultipleSelection<long>> __debitCounterRidXMLKeys;
        private List<MultipleSelection<string>> __bookingStatusXMLKeys;
        #endregion

        #region PROPERTY
        private UcAgentViewModel __ucAgentVM;
        public UcAgentViewModel UcAgentVM {
            get { return __ucAgentVM ?? (__ucAgentVM = new UcAgentViewModel(this.FunctionCd)); }
        }

        private GetHotelDailyCheckInRecordResult __hotelDailyCheckInResultData;
        public GetHotelDailyCheckInRecordResult HotelDailyCheckInResultData {
            get { return __hotelDailyCheckInResultData; }
            set { Set(() => HotelDailyCheckInResultData, ref __hotelDailyCheckInResultData, value); }
        }

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return __statusLst; }
            set { Set(() => StatusLst, ref __statusLst, value); }
        }

        private List<Option> __counterLst;
        public List<Option> CounterLst {
            get { return __counterLst; }
            set { Set(() => CounterLst, ref __counterLst, value); }
        }

        private long __wCounterRID;
        public long wCounterRID {
            get { return __wCounterRID; }
            set { Set(() => wCounterRID, ref __wCounterRID, value); }
        }

        private string __bookingRefNo;
        public string BookingRefNo {
            get { return __bookingRefNo; }
            set { this.Set(() => BookingRefNo, ref __bookingRefNo, value); }
        }

        private bool __isEnable;
        public bool IsEnable {
            get { return __isEnable; }
            set { Set(() => IsEnable, ref __isEnable, value); }
        }

        #endregion

        #region CONSTRUCTOR
        public HotelDailyCheckInRecordDtlViewModel(IBookingRepository pRepository) {
            __repository = pRepository;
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
            Set_CommandEnable(CommandLst.SearchCommand, false);
            Set_CommandEnable(CommandLst.ResetCommand, false);
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);

            this.OnLoaded();
        }

        private async void OnLoaded() {
            this.IsBusy = true;

            await this.LoadDropdownData();

            HotelDailyCheckInResultData = ParamIn.bData as GetHotelDailyCheckInRecordResult;
            UcAgentVM.wAgentCodeText = Lang.wDebitAgent;
            UcAgentVM.IsPopup = false;
            IsEnable = false;
            UcAgentVM.IsShowAgentRemark = false;
            if (HotelDailyCheckInResultData != null) {
                UcAgentVM.IncludeTerminate = "Y";
                UcAgentVM.wAgentCodeIn = HotelDailyCheckInResultData.wDebitAgentCodeIn;
                UcAgentVM.IncludeTerminate = string.Empty;
                wCounterRID = HotelDailyCheckInResultData.wDebitCounterRid.GetValueOrDefault(0);
                BookingRefNo = HotelDailyCheckInResultData.wRoomBookingRefNo;
                IsEnable = (HotelDailyCheckInResultData?.IsAgencyRoom ?? false) && HotelDailyCheckInResultData.wBookingStatus == "P" ? true : false;
            }
            KeepOldValues();

            IsInitState = false;
            base.Preload();

            this.IsBusy = false;
        }

        public override async void Run_SaveCommand() {
            try {
                this.IsBusy = true;

                var list = new[] {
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
                          wUpdBy = base.UpdateUserRid ?? 0,
                          wBookingStatus=HotelDailyCheckInResultData.wBookingStatus

                      }
                };

                var _rt = new SetHotelDailyCheckInRecordRt() {
                    pLst = list,
                    bActionType = ParamIn.bActionType.ToString()[0],
                    bMainCompNo = LoginInfo.wCompMainNo,
                    bNonceToken = __nonceGuid,
                    bIp = LoginInfo.wCurrentIp
                };

                var _rp = await Task.Factory.StartNew(() => __repository.SetHotelDailyCheckInRecord(_rt, ParamIn.bActionType));
                ParamOut = ParamIn;
                if (_rp.msg == "OK") {
                    ShowMessage(DialogType.Information, Lang.Msg_SaveSuccess);
                    ParamIn.bActionType = ActionType.UPDATE;
                } else
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Booking Details", ParamIn.bActionType.ToString(), _rp.msg));
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Hotel Booking", ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                this.IsBusy = false;
                base.Run_SaveCommand();
            }
        }

        public override bool Before_CloseCommand() {
            if (!IsDirty && CompareChanges())
                IsDirty = true;
            bool result = base.Before_CloseCommand();
            if (!result) {
                Run_Base_Command(CommandLst.SaveCommand);
            }
            return result;
        }


        #endregion

        #region Event Funtion
        public async void ShowRelatedBooking() {
            __debitCounterRidXMLKeys = new List<MultipleSelection<long>>();
            __bookingStatusXMLKeys = new List<MultipleSelection<string>>();
            var _rt = new GetRoomBookingLstRt() {
                pDebitCounterRidXML = __debitCounterRidXMLKeys.ToArray(),
                pRoomBookingRID = HotelDailyCheckInResultData.wRoomBookingRid,
                pCounterRid = LoginInfo.wServiceCounterRid,
                pBookingStatusXML = __bookingStatusXMLKeys.ToArray(),
                bLangCd = LoginInfo.wUsrSysLang,
                bPageNum = 1,
                bPageSize = 20,
                bIp = LoginInfo.wCurrentIp
            };

            try {
                var _rp = await Task.Factory.StartNew(() => __repository.GetRoomBookingLst(_rt));
                if (_rp?.msg == "OK") {
                    if (_rp.wLst?.Length > 0) {
                        var result = _rp.wLst.FirstOrDefault();
                        ModelBase _param = new ModelBase() { bRowID = result.RowID, bData = result, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.ROOMBOOKINGDETAILS };
                        CreatePopup(typeof(RoomBookingDtlView), "", _param, true, ActionType.UPDATE);
                    } else {
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }
        }
        #endregion

        #region Private Function
        private async Task LoadDropdownData() {
            try {
                ObservableCollection<Option> _statusLst = null;
                List<Option> _serviceCountList = null;

                await Task.Factory.StartNew(() => {
                    Parallel.Invoke(
                        () => _statusLst = Helper.Utils.GetLookupList("COMMON_STATUS", false),
                        () => _serviceCountList = this.LoadServerCounter());
                });

                this.StatusLst = _statusLst;
                this.CounterLst = _serviceCountList;
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }
        }

        public List<Option> LoadServerCounter() {
            return SysInfo.mServiceCounter.Select(item => new Option { Title = item.wCode.Trim() + " - " + item.wName.Trim(), Key = item.RowID.ToString() }).ToList();
        }

        private void KeepOldValues() {
            __oldHotelDailyCheckInData = (GetHotelDailyCheckInRecordResult)RollsMary.Share.Utils.CloneObject(HotelDailyCheckInResultData);
            IsDirty = false;
        }

        private bool CompareChanges() {
            if (__oldHotelDailyCheckInData.wRoomPrice != HotelDailyCheckInResultData.wRoomPrice)
                return true;
            else if (__oldHotelDailyCheckInData.wCost != HotelDailyCheckInResultData.wCost)
                return true;
            else if (__oldHotelDailyCheckInData.wIncludeBreakfast != HotelDailyCheckInResultData.wIncludeBreakfast)
                return true;
            return false;
        }
        #endregion
    }
}
