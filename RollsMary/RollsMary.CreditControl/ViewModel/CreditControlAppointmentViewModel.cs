using RollsMary.Base.ViewModel.UserControls;
using RollsMary.CreditControl.CreditControlService;
using RollsMary.CreditControl.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;

namespace RollsMary.CreditControl.ViewModel {
    public class CreditControlAppointmentViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (UcAgentVM != null) {
                UcAgentVM.Cleanup();
            }

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<CreditControlAppointmentViewModel>(TypeKey);
        }

        private CreditControlRepository _repository = new CreditControlRepository();

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.CREDITCONTROL_APPOINTMENT;
            ModuleTitle = Lang.typeCREDITCONTROL_APPOINTMENT_Core;

            TitleName = Lang.typeCREDITCONTROL_APPOINTMENT_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            LoadData();
            base.Preload();
        }

        #region Binding

        private GetCreditControlAppointment_ByRowIDResult __ContactAppointmentResult;
        public GetCreditControlAppointment_ByRowIDResult ContactAppointmentResult {
            get { return __ContactAppointmentResult; }
            set {
                Set(() => ContactAppointmentResult, ref __ContactAppointmentResult, value);
            }
        }

        private UcAgentViewModel __UcAgentVM;
        public UcAgentViewModel UcAgentVM {
            get {
                if (__UcAgentVM == null) {
                    __UcAgentVM = new UcAgentViewModel(this.FunctionCd);
                    //__UcAgentVM.PropertyChanged += _UcAgentVM_PropertyChanged;
                }
                return __UcAgentVM;
            }
        }

        #endregion

        #region Command

        public override bool Before_SaveCommand() {
            if (string.IsNullOrEmpty(UcAgentVM.wAgentCodeIn)) {
                ShowMessage(DialogType.Caution, Lang.global_msgMissData);
                return false;
            }
            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }

        public override void Run_DelCommand() {
            base.Run_DelCommand();
        }

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);

            if (pRtnType == PopupResultType.Success) {
                Run_CloseCommand(PopupResultType.Success);
            }
        }
        #endregion

        #region Function
        private async void LoadData() {
            switch (PageActionType) {
                case ActionType.INSERT:
                    ContactAppointmentResult = new GetCreditControlAppointment_ByRowIDResult() {
                        RowID = -1,
                        wDate = DateTime.Now,
                        wUpdDt = Share.Utils.Now,
                        wAppointmentContent = string.Empty,
                        wAmount = 0
                    };
                    if (!string.IsNullOrEmpty(ParamIn.bAgentCodeIn)) {
                        UcAgentVM.wAgentCodeIn = ParamIn.bAgentCodeIn;
                    }
                    Set_CommandEnable(CommandLst.DelCommand, false);
                    break;
                case ActionType.EDIT:
                    GetCreditControlAppointment_ByRowIDRp _u = await _repository.GetCreditControlAppointment_ByRowIDAsync(new CreditControlService.GetByRowIdRt() { RowID = (ParamIn == null) ? -1 : ParamIn.bRowID });
                    if (_u.wRecordCount > 0) {
                        ContactAppointmentResult = _u.wLst;
                        UcAgentVM.wAgentCodeIn = ContactAppointmentResult.wAgentCodeIn;
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgNoRecord);
                        Run_CloseCommand();
                    }
                    break;
            }
        }

        private void SaveData() {

            ContactAppointmentResult.wUpdBy = base.UpdateUserRid ?? 0;
            ContactAppointmentResult.wAgentCodeIn = UcAgentVM.wAgentCodeIn;

            SetCreditControlAppointmentRp _rtn = _repository.SetCreditControlAppointment(new SetCreditControlAppointmentRt() {
                bActionType = PageActionType.HasFlag(ActionType.INSERT) ? 'I' : 'U',
                bMainCompNo = LoginInfo.wCompMainNo,
                pLst = new List<GetCreditControlAppointment_ByRowIDResult>() { ContactAppointmentResult }.ToArray()
            });

            if (_rtn.ErrCode == 0) {
                ParamOut = new ModelBase() { bAgentCodeIn = ContactAppointmentResult.wAgentCodeIn };
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                Run_CloseCommand(PopupResultType.Success);
            } else {
                ShowMessage(DialogType.Error, string.Format("{0}({1})", Lang.global_msgFail, _rtn.ErrCode) + "\n" + _rtn.msg);
            }
        }

        #endregion


    }

}