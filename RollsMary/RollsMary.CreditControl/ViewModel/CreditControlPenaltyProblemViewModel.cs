using RollsMary.Base.ViewModel.UserControls;
using RollsMary.CreditControl.CreditControlService;
using RollsMary.CreditControl.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.CreditControl.ViewModel {
    public class CreditControlPenaltyProblemViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (UcAgentVM != null) {
                UcAgentVM.Cleanup();
            }

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<CreditControlPenaltyProblemViewModel>(TypeKey);
        }

        private CreditControlRepository _repository = new CreditControlRepository();

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.CREDITCONTROL_PENALTYPROBLEM;
            ModuleTitle = Lang.txtCreditControlPenaltyProblem;

            TitleName = Lang.txtCreditControlPenaltyProblem;
            base.Set_ViewModel();
        }

        public override void Preload() {
            LoadData();
            base.Preload();
        }

        #region Binding

        private GetCreditControlPenaltyProblem_ByRowIDResult _PenaltyProblemResult;
        public GetCreditControlPenaltyProblem_ByRowIDResult PenaltyProblemResult {
            get { return _PenaltyProblemResult; }
            set { Set(() => PenaltyProblemResult, ref _PenaltyProblemResult, value); }
        }

        private UcAgentViewModel __UcAgentVM;
        public UcAgentViewModel UcAgentVM {
            get {
                if (__UcAgentVM == null) {
                    __UcAgentVM = new UcAgentViewModel(this.FunctionCd);
                    __UcAgentVM.PropertyChanged += _UcAgentVM_PropertyChanged;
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
            DelData();
            base.Run_DelCommand();
        }

        #endregion

        #region Function
        private async void LoadData() {
            switch (PageActionType) {
                case ActionType.INSERT:
                    PenaltyProblemResult = new GetCreditControlPenaltyProblem_ByRowIDResult() {
                        RowID = -1,
                        wDate = DateTime.Now.Date,
                        wCompNo = LoginInfo.wCompNo,
                        wCageCodeIn = LoginInfo.wCageCodeIn,
                        wCurDateTime = Share.Utils.Now,
                        wShift = (LoginInfo.wInputShift ?? "").FirstOrDefault(),
                        wUpdDt = Share.Utils.Now,
                        wRemark = string.Empty,
                        wPeriodCodeIn = LoginInfo.wPeriodCodeIn,
                        wInputDate = Share.Utils.Now,
                        wPenaltyProblem = string.Empty
                    };
                    if (!string.IsNullOrEmpty(ParamIn.bAgentCodeIn)) {
                        UcAgentVM.wAgentCodeIn = ParamIn.bAgentCodeIn;
                    }
                    Set_CommandEnable(CommandLst.DelCommand, false);
                    break;
                case ActionType.EDIT:
                    GetCreditControlPenaltyProblem_ByRowIDRp _u = await _repository.GetCreditControlPenaltyProblem_ByRowIDAsync(new CreditControlService.GetByRowIdRt() { RowID = (ParamIn == null) ? -1 : ParamIn.bRowID });
                    UcAgentVM.wIsEnabled = false;
                    if (_u.wRecordCount > 0) {
                        PenaltyProblemResult = _u.wLst;
                        UcAgentVM.wAgentCodeIn = PenaltyProblemResult.wAgentCodeIn;
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgNoRecord);
                        Run_CloseCommand();
                    }
                    break;
            }
        }



        private void SaveData() {

            PenaltyProblemResult.wUpdBy = base.UpdateUserRid ?? 0;
            PenaltyProblemResult.wAgentCodeIn = UcAgentVM.wAgentCodeIn;

            SetCreditControlPenaltyProblemRp _rtn = _repository.SetCreditControlPenaltyProblem(new SetCreditControlPenaltyProblemRt() {
                bActionType = PageActionType.HasFlag(ActionType.INSERT) ? 'I' : 'U'
                ,
                bMainCompNo = LoginInfo.wCompMainNo
                ,
                pLst = new List<GetCreditControlPenaltyProblem_ByRowIDResult>() { PenaltyProblemResult }.ToArray()


            });
            if (_rtn.ErrCode == 0) {
                ParamOut = new ModelBase() { bAgentCodeIn = PenaltyProblemResult.wAgentCodeIn };
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                Run_CloseCommand(PopupResultType.Success);
            } else {
                ShowMessage(DialogType.Error, string.Format("{0}({1})", Lang.global_msgFail, _rtn.ErrCode) + "\n" + _rtn.msg);
            }
        }

        private void DelData() {

            PenaltyProblemResult.wUpdBy = base.UpdateUserRid ?? 0;
            PenaltyProblemResult.wAgentCodeIn = UcAgentVM.wAgentCodeIn;

            SetCreditControlPenaltyProblemRp _rtn = _repository.SetCreditControlPenaltyProblem(new SetCreditControlPenaltyProblemRt() {
                bActionType = 'D',
                bMainCompNo = LoginInfo.wCompMainNo,
                pLst = new List<GetCreditControlPenaltyProblem_ByRowIDResult>() { PenaltyProblemResult }.ToArray()


            });
            if (_rtn.ErrCode == 0) {
                ParamOut = new ModelBase() { bAgentCodeIn = PenaltyProblemResult.wAgentCodeIn };
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                Run_CloseCommand(PopupResultType.Success);
            } else {
                ShowMessage(DialogType.Error, string.Format("{0}({1})", Lang.global_msgFail, _rtn.ErrCode) + "\n" + _rtn.msg);
            }
        }

        void _UcAgentVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {

            if (e.PropertyName == "wAgentCodeIn") {
                PenaltyProblemResult.wAgentCodeIn = UcAgentVM.wAgentCodeIn;

            }

        }

        #endregion

    }

}