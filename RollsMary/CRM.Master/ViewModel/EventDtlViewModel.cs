using CRM.Master.MasterService;
using CRM.Master.Service;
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
            //Clean all the vm which u use in this vm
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
        private GetEventResult __oldEventResult;
        #endregion

        #region PROPERTY
        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return __statusLst; }
            set { Set(() => StatusLst, ref __statusLst, value); }
        }

        private GetEventResult __eventResult;
        public GetEventResult EventResult {
            get { return __eventResult ?? (__eventResult = new GetEventResult()); }
            set { Set(() => EventResult, ref __eventResult, value); }
        }

        private UcUpdatedbyViewModel __ucUpdatedbyVM;
        public UcUpdatedbyViewModel UcUpdatedbyVM {
            get { return __ucUpdatedbyVM ?? (__ucUpdatedbyVM = new UcUpdatedbyViewModel()); }
        }
        #endregion

        #region Constructor
        public EventDtlViewModel(IMasterRepository pRepository) {
            __repository = pRepository;
        }
        #endregion

        #region OVERRIDE
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.CRMEVENTDTL;
            ModuleTitle = "CRMEVENTDTL";
            TitleName = Lang.typeCRMEVENTDTL_Core;

            base.Set_ViewModel();

        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.SearchCommand, false);

            this.OnLoaded();
        }

        private async void OnLoaded() {
            this.IsBusy = true;

            LoadDropDownData();

            if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                __oldEventResult = new GetEventResult() { wStatus = "A" };
                EventResult.wStatus = "A";
                UcUpdatedbyVM.IsShow = false;
            } else if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                var hasError = await this.LoadEventData(ParamIn.bRowID);
                if (hasError) {
                    base.PopupClose();
                    return;
                }

                __oldEventResult = (GetEventResult)RollsMary.Share.Utils.CloneObject(EventResult);
                UcUpdatedbyVM.wUpdByCName = EventResult.wUpdByCName;
                UcUpdatedbyVM.wUpdDt = EventResult.wUpdDt;
                UcUpdatedbyVM.wCreateDate = EventResult.wCrtDt;
                UcUpdatedbyVM.wCreatedByCName = EventResult.wCreatedByCName;
                UcUpdatedbyVM.IsShow = true;

                if (EventResult.wStatus.Equals('T'))
                    Set_CommandEnable(CommandLst.ResetCommand, false);
            }

            Set_CommandEnable(CommandLst.DelCommand, this.CanDelete && new[] { "P", "A" }.Contains(EventResult.wStatus?.ToUpper()));

            base.Preload();

            this.IsBusy = false;
        }

        public override void Run_ResetCommand() {
            if (ParamIn.bActionType.Equals(ActionType.INSERT))
                EventResult = new GetEventResult();

            base.Run_ResetCommand();
        }

        public override bool Before_SaveCommand() {
            if (string.IsNullOrEmpty(EventResult.wCode) || EventResult.wCode.Trim() == "") {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.typeCRMEVENTDTL_Core, " " + Lang.wCode)));
                return false;
            } else if (string.IsNullOrEmpty(EventResult.wName) || EventResult.wName.Trim() == "") {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.typeCRMEVENTDTL_Core, " " + Lang.txtCRMEventName)));
                return false;
            } else if (EventResult.wStartDate <= DateTime.MinValue) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.typeCRMEVENTDTL_Core, " " + Lang.txtStartdate)));
                return false;
            } else if (EventResult.wEndDate <= DateTime.MinValue) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.typeCRMEVENTDTL_Core, " " + Lang.txtEnddate)));
                return false;
            } else if (EventResult.wEndDate <= EventResult.wStartDate) {
                ShowMessage(DialogType.Caution, Lang.global_msgWarnDateFromLargerThanDateTo);
                return false;
            } else if (string.IsNullOrWhiteSpace(EventResult.wColorRGB)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.typeCRMEVENTDTL_Core, " " + Lang.wColorRGB)));
                return false;
            } else if (string.IsNullOrWhiteSpace(EventResult.wStatus)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.typeCRMEVENTDTL_Core, " " + Lang.wStatus)));
                return false;
            }

            return base.Before_SaveCommand();
        }

        public override async void Run_SaveCommand() {
            try {
                this.IsBusy = true;

                var hasError = await this.SaveResult();

                if (!hasError) {
                    base.Run_SaveCommand();
                    Run_CloseCommand();
                }

            } catch (Exception e) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.typeCRMEVENTDTL_Core, ParamIn.bActionType.ToString(), e.Message));
            } finally {
                IsBusy = false;
            }
        }

        public override async void Run_DelCommand() {
            try {
                this.IsBusy = true;

                var hasError = await this.DeleteEvent(__oldEventResult);
                if (!hasError) {
                    base.Run_DelCommand();
                    base.Run_CloseCommand();
                }
            } catch (Exception e) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", Lang.wEventCode, e.Message));
            } finally {
                this.IsBusy = false;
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

        #region Private Function
        private void LoadDropDownData() {
            StatusLst = Helper.Utils.GetLookupList("COMMON_STATUS");
        }

        private async Task<bool> LoadEventData(long pEventRid) {
            var hasError = true;

            try {
                var _rt = new GetEventRt {
                    pRowID = ParamIn.bRowID,
                    bLangCd = LoginInfo.wUsrSysLang,
                    bIp = LoginInfo.wCurrentIp
                };

                var _rp = await Task.Factory.StartNew(() => this.__repository.GetEvent(_rt));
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

        private async Task<bool> SaveResult() {
            bool hasError = false;

            var _result = new SetEventResult {
                wType = "MD",
                RowID = EventResult.RowID,
                wCode = EventResult.wCode,
                wName = string.IsNullOrWhiteSpace(EventResult.wName) ? string.Empty : EventResult.wName,
                wStartDate = EventResult.wStartDate,
                wEndDate = EventResult.wEndDate,
                wColorRGB = EventResult.wColorRGB.Length > 7 ? EventResult.wColorRGB.Replace("#FF", "#") : EventResult.wColorRGB,
                wStatus = EventResult.wStatus,
                wBookingStartDate = EventResult.wBookingStartDate?.Date == DateTime.MinValue.Date ? null : EventResult.wBookingStartDate?.Date,
                wBookingEndDate = EventResult.wBookingEndDate?.Date == DateTime.MinValue.Date ? null : EventResult.wBookingEndDate?.Date,
                wSunCRMStartDate = EventResult.wSunCRMStartDate?.Date == DateTime.MinValue.Date ? null : EventResult.wSunCRMStartDate?.Date,
                wSunCRMEndDate = EventResult.wSunCRMEndDate?.Date == DateTime.MinValue.Date ? null : EventResult.wSunCRMEndDate?.Date,
                wCrtBy = base.UpdateUserRid ?? 0,
                wCrtDt = DateTime.Now,
                wUpdBy = base.UpdateUserRid ?? 0,
                wUpdDt = DateTime.Now,
            };

            var _rt = new SetEventRt();
            _rt.pLst = new[] { _result };
            _rt.bActionType = ParamIn.bActionType.ToString()[0];
            _rt.bMainCompNo = LoginInfo.wCompMainNo;
            _rt.bIp = LoginInfo.wCurrentIp;

            var _rp = await Task.Factory.StartNew(() => __repository.SetEvent(_rt, ParamIn.bActionType));
            if (_rp.msg != "OK") {
                hasError = true;
                string _msg = _rp.msg.Replace("(50001)", "");
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.typeCRMEVENTDTL_Core, ParamIn.bActionType.ToString(), _msg));
            } else {
                ShowMessage(DialogType.Information, string.Format("{0}{1}", Lang.typeCRMEVENTDTL_Core, Lang.Msg_SaveSuccess));
            }

            return hasError;
        }

        private async Task<bool> DeleteEvent(GetEventResult result) {
            bool hasError = false;

            if (result?.RowID > 0) {
                var list = new[] {
                        new SetEventResult {
                            wType = "MD",
                            RowID = result.RowID,
                            wCode = result.wCode,
                            wName = result.wName,
                            wStartDate = result.wStartDate,
                            wEndDate = result.wEndDate,
                            wColorRGB = result.wColorRGB.Length > 7 ? result.wColorRGB.Replace("#FF", "#") : result.wColorRGB,
                            wStatus = result.wStatus,
                            wCrtBy = result.wCrtBy,
                            wCrtDt = result.wCrtDt,
                            wUpdDt = DateTime.Now,
                            wUpdBy = base.UpdateUserRid ?? 0
                        }
                    };

                var _rt = new SetEventRt();
                _rt.pLst = list;
                _rt.bActionType = 'D';
                _rt.bMainCompNo = LoginInfo.wCompMainNo;
                _rt.bIp = LoginInfo.wCurrentIp;

                var _rp = await Task.Factory.StartNew(() => __repository.SetEvent(_rt, ActionType.DELETE));
                if (_rp.msg != "OK") {
                    hasError = true;
                    ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Delete Event", _rp.msg));
                }
            }

            return hasError;
        }

        private bool CompareEventDtl() {
            if (EventResult.wName != __oldEventResult.wName)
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
