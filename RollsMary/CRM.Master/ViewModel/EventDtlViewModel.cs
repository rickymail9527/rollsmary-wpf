using CRM.Master.MasterService;
using CRM.Master.Service;
using CRM.Share.ViewModel;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;

namespace CRM.Master.ViewModel {
    class EventDtlViewModel : ViewModelBase {
        //Cleanup Action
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

        #region Constructor
        public EventDtlViewModel(IMasterRepository pRepository) {
            __repository = pRepository;
            EventResultData = new GetEventResult();
        }
        #endregion

        #region private properties
        private IMasterRepository __repository;
        private GetEventResult __eventResultData;
        private List<Option> __statusLst;
        private GetEventResult _oldEventResultData;
        private UcUpdatedbyViewModel __ucUpdatedbyVM;
        #endregion

        #region Public Properties

        public List<Option> StatusLst {
            get { return this.__statusLst; }
            set { Set(() => StatusLst, ref __statusLst, value); }
        }

        public GetEventResult EventResultData {
            get { return __eventResultData; }
            set { Set(() => EventResultData, ref __eventResultData, value); }
        }

        public UcUpdatedbyViewModel UcUpdatedbyVM {
            get {
                if (__ucUpdatedbyVM == null) {
                    __ucUpdatedbyVM = new UcUpdatedbyViewModel();
                }
                return __ucUpdatedbyVM;
            }
        }
        #endregion

        #region Public Function
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.CRMEVENTDTL;
            ModuleTitle = "CRMEVENTDTL";
            TitleName = Lang.typeCRMEVENTDTL_Core;
            base.Set_ViewModel();

        }
        public async override void Preload() {
            Set_CommandEnable(CommandLst.SearchCommand, false);

            _oldEventResultData = new GetEventResult();
            LoadDropDownData();
            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                var result = await Task.Factory.StartNew(() => this.__repository.GetEvent(new GetEventRt {
                    pRowID = ParamIn.bRowID,
                    bLangCd = LoginInfo.wUsrSysLang,
                    bIp = LoginInfo.wCurrentIp
                }));
                if (result.msg == "OK") {
                    if (result.wLst?.Any() == true) {
                        ParamIn.bData = result.wLst.FirstOrDefault();
                    } else {
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, result.msg);
                }

                EventResultData = new GetEventResult();
                EventResultData = (ParamIn.bData as GetEventResult);
                _oldEventResultData = (GetEventResult)RollsMary.Share.Utils.CloneObject(ParamIn.bData);
                UcUpdatedbyVM.wUpdByCName = EventResultData.wUpdByCName;
                UcUpdatedbyVM.wUpdDt = EventResultData.wUpdDt;
                UcUpdatedbyVM.wCreateDate = EventResultData.wCrtDt;
                UcUpdatedbyVM.wCreatedByCName = EventResultData.wCreatedByCName;
                UcUpdatedbyVM.IsShow = true;
                if (EventResultData.wStatus.Equals('T')) {
                    Set_CommandEnable(CommandLst.ResetCommand, false);
                }
            } else if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                EventResultData.wStatus = "A";
                UcUpdatedbyVM.IsShow = false;
                _oldEventResultData.wStatus = "A";
            }
            Set_CommandEnable(CommandLst.DelCommand, this.CanDelete &&
               (string.Equals(EventResultData.wStatus.ToString(), "P", StringComparison.OrdinalIgnoreCase) ||
               string.Equals(EventResultData.wStatus.ToString(), "A", StringComparison.OrdinalIgnoreCase)));
            base.Preload();
        }


        #endregion

        #region Private Function
        private void LoadDropDownData() {
            StatusLst = Helper.Utils.GetLookupList("COMMON_STATUS").ToList();
        }
        #endregion

        #region Command

        #region Save command
        public override bool Before_SaveCommand() {
            if (string.IsNullOrEmpty(EventResultData.wCode) || EventResultData.wCode.Trim() == "") {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.typeCRMEVENTDTL_Core, " " + Lang.wCode)));
                return false;
            } else if (string.IsNullOrEmpty(EventResultData.wName) || EventResultData.wName.Trim() == "") {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.typeCRMEVENTDTL_Core, " " + Lang.txtCRMEventName)));
                return false;
            } else if (EventResultData.wStartDate <= DateTime.MinValue) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.typeCRMEVENTDTL_Core, " " + Lang.txtStartdate)));
                return false;
            } else if (EventResultData.wEndDate <= DateTime.MinValue) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.typeCRMEVENTDTL_Core, " " + Lang.txtEnddate)));
                return false;
            } else if (EventResultData.wEndDate <= EventResultData.wStartDate) {
                ShowMessage(DialogType.Caution, Lang.global_msgWarnDateFromLargerThanDateTo);
                return false;
            } else if (string.IsNullOrEmpty(EventResultData.wColorRGB) || EventResultData.wColorRGB.Trim() == "") {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.typeCRMEVENTDTL_Core, " " + Lang.wColorRGB)));
                return false;
            } else if (string.IsNullOrEmpty(EventResultData.wStatus) || EventResultData.wStatus.Trim() == "") {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.typeCRMEVENTDTL_Core, " " + Lang.wStatus)));
                return false;
            }
            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            try {
                List<SetEventResult> list = new List<SetEventResult>();
                list.Add(
                     new SetEventResult {
                         wType = "MD",
                         RowID = EventResultData.RowID,
                         wCode = EventResultData.wCode,
                         wName = string.IsNullOrWhiteSpace(EventResultData.wName) ? string.Empty : EventResultData.wName,
                         wStartDate = EventResultData.wStartDate,
                         wEndDate = EventResultData.wEndDate,
                         wColorRGB = EventResultData.wColorRGB.Length > 7 ? EventResultData.wColorRGB.Replace("#FF", "#") : EventResultData.wColorRGB,
                         wStatus = EventResultData.wStatus,
                         wCrtBy = base.UpdateUserRid ?? 0,
                         wCrtDt = DateTime.Now,
                         wUpdBy = base.UpdateUserRid ?? 0,
                         wUpdDt = DateTime.Now,
                     });
                SetEventRt rt = new SetEventRt();
                SetEventRp rp = new SetEventRp();
                rt.bIp = LoginInfo.wCurrentIp;
                rt.pLst = list.ToArray();
                rt.bActionType = ParamIn.bActionType.ToString().ToCharArray()[0];
                rt.bMainCompNo = LoginInfo.wCompMainNo;
                rp = __repository.SetEvent(rt, ParamIn.bActionType);
                if (!rp.msg.Equals("OK") || rp.msg.Contains("50001")) {
                    string _msg = rp.msg.Replace("(50001)", "");
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.typeCRMEVENTDTL_Core, ParamIn.bActionType.ToString(), _msg));
                } else {
                    ShowMessage(DialogType.Information, string.Format("{0}{1}", Lang.typeCRMEVENTDTL_Core, Lang.Msg_SaveSuccess));
                    Run_CloseCommand();

                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.typeCRMEVENTDTL_Core, ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }
            base.Run_SaveCommand();
        }
        #endregion

        #region ResetCommand
        public override void Run_ResetCommand() {
            if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                EventResultData = new GetEventResult();
                LoadDropDownData();
            }
            base.Run_ResetCommand();
        }
        #endregion

        #region CloseCommand
        public override bool Before_CloseCommand() {
            if (!IsDirty) {
                IsDirty = CompareEventCodeDtl();
            }
            bool result = base.Before_CloseCommand();
            if (!result) {
                Run_Base_Command(CommandLst.SaveCommand);
            }
            return result;
        }
        #endregion

        #region DeleteCommand
        public override void Run_DelCommand() {
            try {
                GetEventResult result = _oldEventResultData;
                List<SetEventResult> list = new List<SetEventResult>();
                list.Add(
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
                    });
                SetEventRt rt = new SetEventRt();
                rt.bIp = LoginInfo.wCurrentIp;
                rt.pLst = list.ToArray();
                rt.bActionType = 'D';
                rt.bMainCompNo = LoginInfo.wCompMainNo;
                __repository.SetEvent(rt, ActionType.DELETE);
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", Lang.wEventCode, ex.Message));
            }
            base.Run_DelCommand();
            base.Run_CloseCommand();
        }
        #endregion
        #endregion

        #region PrivateMethods
        private bool CompareEventCodeDtl() {

            if (EventResultData.wName != _oldEventResultData.wName)
                return true;
            else if (EventResultData.wCode != _oldEventResultData.wCode)
                return true;
            else if (EventResultData.wStartDate != _oldEventResultData.wStartDate)
                return true;
            else if (EventResultData.wEndDate != _oldEventResultData.wEndDate)
                return true;
            else if (EventResultData.wColorRGB != _oldEventResultData.wColorRGB)
                return true;
            else if (EventResultData.wStatus != _oldEventResultData.wStatus)
                return true;

            return false;
        }
        #endregion
    }
}
