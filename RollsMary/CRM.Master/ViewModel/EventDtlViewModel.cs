using CRM.Master.MasterService;
using CRM.Master.Service;
using CRM.Share.Global.OptionLst;
using CRM.Share.ViewModel;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.ObjectModel;
using System.Linq;
using System.Threading.Tasks;

namespace CRM.Master.ViewModel {
    public class EventDtlViewModel : ViewModelBase {
        #region CLEANUP
        public override void Cleanup() {
            if (__ucUpdatedbyVM != null) {
                __ucUpdatedbyVM.Cleanup();
            }

            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<EventDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion

        #region FIELD
        private IMasterRepository __repository;
        #endregion

        #region PROPERTY
        private UcUpdatedbyViewModel __ucUpdatedbyVM;
        public UcUpdatedbyViewModel UcUpdatedbyVM {
            get { return __ucUpdatedbyVM ?? (__ucUpdatedbyVM = new UcUpdatedbyViewModel { IsShow = false }); }
        }

        private GetEventResult __oldEventResult = new GetEventResult() { wStatus = "A" };
        private GetEventResult __eventResult;
        public GetEventResult EventResult {
            get { return __eventResult ?? (__eventResult = new GetEventResult { wStatus = "A" }); }
            set { Set(() => EventResult, ref __eventResult, value); }
        }

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return __statusLst; }
            set { Set(() => StatusLst, ref __statusLst, value); }
        }

        private bool __isActive = true;
        public bool IsActive {
            get { return __isActive; }
            set { Set(() => IsActive, ref __isActive, value); }
        }
        #endregion

        #region CONSTRUCTOR
        public EventDtlViewModel(IMasterRepository pRepository) {
            __repository = pRepository;
        }
        #endregion

        #region OVERRIDE
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.CRMEVENTDTL;
            ModuleTitle = "CRMEVENTDTL";
            TitleName = Lang.typeCRMEVENTDTL_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.SearchCommand, false);
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);
            Set_CommandEnable(CommandLst.ResetCommand, false);

            this.OnLoaded();
        }

        private async void OnLoaded() {
            this.IsBusy = true;

            this.LoadDropDownData();

            if (ParamIn.bActionType == ActionType.UPDATE) {
                var hasError = await this.LoadEventData(ParamIn.bRowID);
                if (hasError) {
                    base.PopupClose();
                    return;
                }

                __oldEventResult = (GetEventResult)RollsMary.Share.Utils.CloneObject(EventResult);

                UcUpdatedbyVM.IsShow = true;
                UcUpdatedbyVM.wCreateDate = EventResult.wCrtDt;
                UcUpdatedbyVM.wCreatedByCName = EventResult.wCreatedByCName;
                UcUpdatedbyVM.wUpdDt = EventResult.wUpdDt;
                UcUpdatedbyVM.wUpdByCName = EventResult.wUpdByCName;

                this.IsActive = EventResult.wStatus == "A";

                if (!this.IsActive) {
                    Set_CommandEnable(CommandLst.SaveCommand, false);
                }
            }

            this.IsBusy = false;

            base.Preload();
        }

        public override bool Before_SaveCommand() {
            if (string.IsNullOrWhiteSpace(EventResult.wCode)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wCode));
                return false;
            } else if (string.IsNullOrWhiteSpace(EventResult.wName)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.txtCRMEventName));
                return false;
            } else if (EventResult.wStartDate <= DateTime.MinValue) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.txtStartdate));
                return false;
            } else if (EventResult.wEndDate <= DateTime.MinValue) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.txtEnddate));
                return false;
            } else if (EventResult.wEndDate <= EventResult.wStartDate) {
                ShowMessage(DialogType.Caution, Lang.global_msgWarnDateFromLargerThanDateTo);
                return false;
            } else if (string.IsNullOrWhiteSpace(EventResult.wColorRGB)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wColorRGB));
                return false;
            } else if (string.IsNullOrWhiteSpace(EventResult.wStatus)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wStatus));
                return false;
            }

            return base.Before_SaveCommand();
        }

        public override async void Run_SaveCommand() {
            if (!this.IsBusy) {
                try {
                    var pUpdBy = base.UpdateUserRid ?? 0;
                    // 如果沒有經手人，拋出異常
                    if (pUpdBy <= 0)
                        throw new ArgumentException(Lang.global_msgMissActionCode);

                    this.IsBusy = true;

                    var _rt = new SetEventRt {
                        bActionType = ParamIn.bActionType.ToString()[0],
                        bMainCompNo = LoginInfo.wCompMainNo,
                        bIp = LoginInfo.wCurrentIp,
                    };
                    _rt.pLst = new[] {
                        new SetEventResult {
                            wType = "MD",
                            RowID = EventResult.RowID,
                            wCode = EventResult.wCode,
                            wName = EventResult.wName,
                            wStartDate = EventResult.wStartDate,
                            wEndDate = EventResult.wEndDate,
                            wColorRGB = EventResult.wColorRGB.Length > 7 ? EventResult.wColorRGB.Replace("#FF", "#") : EventResult.wColorRGB,
                            wStatus = EventResult.wStatus,
                            wBookingStartDate = EventResult.wBookingStartDate?.Date == DateTime.MinValue.Date ? null : EventResult.wBookingStartDate?.Date,
                            wBookingEndDate = EventResult.wBookingEndDate?.Date == DateTime.MinValue.Date ? null : EventResult.wBookingEndDate?.Date,
                            wSunCRMStartDate = EventResult.wSunCRMStartDate?.Date == DateTime.MinValue.Date ? null : EventResult.wSunCRMStartDate?.Date,
                            wSunCRMEndDate = EventResult.wSunCRMEndDate?.Date == DateTime.MinValue.Date ? null : EventResult.wSunCRMEndDate?.Date,
                            wUpdBy = pUpdBy,
                        }
                    };

                    var _rp = await Task.Run(() => __repository.SetEvent(_rt, ParamIn.bActionType));
                    if (_rp.msg == "OK") {
                        ShowMessage(DialogType.Information, string.Format("{0}{1}", Lang.typeCRMEVENTDTL_Core, Lang.Msg_SaveSuccess));

                        Run_CloseCommand();
                    } else {
                        ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.typeCRMEVENTDTL_Core, ParamIn.bActionType.ToString(), _rp.msg.Replace("(50001)", "")));
                    }
                } catch (Exception e) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.typeCRMEVENTDTL_Core, ParamIn.bActionType.ToString(), e.Message));
                } finally {
                    IsBusy = false;
                }
            }
        }

        public override bool Before_CloseCommand() {
            if (!IsDirty) {
                IsDirty = CompareEventDtl();
            }

            bool result = base.Before_CloseCommand();

            if (!result) {
                Run_Base_Command(CommandLst.SaveCommand);
            }

            return result;
        }
        #endregion

        #region PRIVATE FUNCTION
        private void LoadDropDownData() {
            StatusLst = LookupLst.Get("COMMON_STATUS");
        }

        private async Task<bool> LoadEventData(long pEventRid) {
            var hasError = true;

            try {
                var _rt = new GetEventRt {
                    pRowID = ParamIn.bRowID,
                    pLangCd = LoginInfo.wUsrSysLang,
                    bIp = LoginInfo.wCurrentIp
                };

                var _rp = await Task.Run(() => this.__repository.GetEvent(_rt));
                if (_rp.msg == "OK") {
                    if (_rp.wLst?.Length > 0) {
                        EventResult = _rp.wLst.First();
                        hasError = false;
                    } else {
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, _rp.msg);
                }
            } catch (Exception e) {
                ShowMessage(DialogType.Error, e.Message);
            }

            return hasError;
        }

        private bool CompareEventDtl() {
            if (EventResult.RowID <= 0)
                return true;
            else if (EventResult.wName != __oldEventResult.wName)
                return true;
            else if (EventResult.wCode != __oldEventResult.wCode)
                return true;
            else if (EventResult.wStartDate != __oldEventResult.wStartDate)
                return true;
            else if (EventResult.wEndDate != __oldEventResult.wEndDate)
                return true;
            else if (EventResult.wColorRGB != __oldEventResult.wColorRGB)
                return true;
            else if (EventResult.wStatus != __oldEventResult.wStatus)
                return true;
            else if (EventResult.wBookingStartDate != __oldEventResult.wBookingStartDate)
                return true;
            else if (EventResult.wBookingEndDate != __oldEventResult.wBookingEndDate)
                return true;

            return false;
        }
        #endregion
    }
}
