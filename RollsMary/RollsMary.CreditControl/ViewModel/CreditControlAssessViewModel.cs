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
    public class CreditControlAssessViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (UcAgentVM != null) {
                UcAgentVM.Cleanup();
            }

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<CreditControlAssessViewModel>(TypeKey);
        }

        private CreditControlRepository _repository = new CreditControlRepository();

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.CREDITCONTROL_ASSESS;
            ModuleTitle = Lang.txtCreditControlContact;

            TitleName = Lang.txtCreditControlContact;
            base.Set_ViewModel();
        }

        public override void Preload() {
            LoadData();
            base.Preload();
        }

        #region Binding

        private GetCreditControlAssess_ByRowIDResult _AssessResult;
        public GetCreditControlAssess_ByRowIDResult AssessResult {
            get { return _AssessResult; }
            set { Set(() => AssessResult, ref _AssessResult, value); }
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
                    AssessResult = new GetCreditControlAssess_ByRowIDResult() {
                        RowID = -1,
                        wDate = DateTime.Now.Date,
                        wCompNo = LoginInfo.wCompNo,
                        wCageCodeIn = LoginInfo.wCageCodeIn,
                        wCurDateTime = Share.Utils.Now,
                        wUpdDt = Share.Utils.Now,
                        wRemark = string.Empty,
                        wDept = LoginInfo.wDept,
                        wStopM = 'N',
                        wStatus = 'A',
                        wLocation = string.Empty,
                        wAssessors = string.Empty
                    };
                    if (!string.IsNullOrEmpty(ParamIn.bAgentCodeIn)) {
                        UcAgentVM.wAgentCodeIn = ParamIn.bAgentCodeIn;
                    }
                    Set_CommandEnable(CommandLst.DelCommand, false);
                    break;
                case ActionType.EDIT:
                    GetCreditControlAssess_ByRowIDRp _u = await _repository.GetCreditControlAssess_ByRowIDAsync(new CreditControlService.GetByRowIdRt() { RowID = (ParamIn == null) ? -1 : ParamIn.bRowID });
                    UcAgentVM.wIsEnabled = false;
                    if (_u.wRecordCount > 0) {
                        AssessResult = _u.wLst;
                        UcAgentVM.wAgentCodeIn = AssessResult.wAgentCodeIn;
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgNoRecord);
                        Run_CloseCommand();
                    }
                    break;
            }
        }

        private async void LoadAssessData() {
            //Get Last Record for Ref
            GetCreditControlAssessRp _u = await _repository.GetCreditControlAssessAsync(new GetCreditControlAssessRt() { pAgentCodeIn = UcAgentVM.wAgentCodeIn, pDept = LoginInfo.wDept, bPageNum = 1, bPageSize = 1 });

            if (_u.wRecordCount > 0) {
                AssessResult.wStopM = _u.wLst.FirstOrDefault().wStopM;
                if (PageActionType == ActionType.INSERT) {
                    AssessResult.wRemark = _u.wLst.FirstOrDefault().wRemark;
                }
            } else {
                AssessResult.wStopM = 'N';
                AssessResult.wRemark = "";
            }

        }

        private void SaveData() {

            AssessResult.wUpdBy = base.UpdateUserRid ?? 0;
            AssessResult.wAgentCodeIn = UcAgentVM.wAgentCodeIn;

            SetCreditControlAssessRp _rtn = _repository.SetCreditControlAssess(new SetCreditControlAssessRt() {
                bActionType = PageActionType.HasFlag(ActionType.INSERT) ? 'I' : 'U'
                ,
                bMainCompNo = LoginInfo.wCompMainNo
                ,
                pLst = new List<GetCreditControlAssess_ByRowIDResult>() { AssessResult }.ToArray()


            });
            if (_rtn.ErrCode == 0) {
                ParamOut = new ModelBase() { bAgentCodeIn = AssessResult.wAgentCodeIn };
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                Run_CloseCommand(PopupResultType.Success);
            } else {
                ShowMessage(DialogType.Error, string.Format("{0}({1})", Lang.global_msgFail, _rtn.ErrCode) + "\n" + _rtn.msg);
            }
        }

        private void DelData() {

            AssessResult.wUpdBy = base.UpdateUserRid ?? 0;
            AssessResult.wAgentCodeIn = UcAgentVM.wAgentCodeIn;

            SetCreditControlAssessRp _rtn = _repository.SetCreditControlAssess(new SetCreditControlAssessRt() {
                bActionType = 'D',
                bMainCompNo = LoginInfo.wCompMainNo,
                pLst = new List<GetCreditControlAssess_ByRowIDResult>() { AssessResult }.ToArray()


            });
            if (_rtn.ErrCode == 0) {
                ParamOut = new ModelBase() { bAgentCodeIn = AssessResult.wAgentCodeIn };
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                Run_CloseCommand(PopupResultType.Success);
            } else {
                ShowMessage(DialogType.Error, string.Format("{0}({1})", Lang.global_msgFail, _rtn.ErrCode) + "\n" + _rtn.msg);
            }
        }

        void _UcAgentVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {

            if (e.PropertyName == "wAgentCodeIn") {
                AssessResult.wAgentCodeIn = UcAgentVM.wAgentCodeIn;
                LoadAssessData();
            }

        }

        #endregion


    }

}