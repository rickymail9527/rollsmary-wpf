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
    public class CreditControlTmpCreditViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (UcAgentVM != null) {
                UcAgentVM.Cleanup();
            }

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<CreditControlTmpCreditViewModel>(TypeKey);
        }

        private CreditControlRepository _repository = new CreditControlRepository();

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.CREDITCONTROL_TMPCREDIT;
            ModuleTitle = Lang.typeCREDITCONTROL_TMPCREDIT_Core;

            TitleName = Lang.typeCREDITCONTROL_TMPCREDIT_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            LoadData();
            base.Preload();
        }

        #region Binding

        private GetCreditControlTmpCredit_ByRowIDResult _TmpCreditResult;
        public GetCreditControlTmpCredit_ByRowIDResult TmpCreditResult {
            get { return _TmpCreditResult; }
            set { Set(() => TmpCreditResult, ref _TmpCreditResult, value); }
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
                    TmpCreditResult = new GetCreditControlTmpCredit_ByRowIDResult() {
                        RowID = -1,
                        wDate = DateTime.Now.Date,
                        wCompNo = LoginInfo.wCompNo,
                        wCageCodeIn = LoginInfo.wCageCodeIn,
                        wCurDateTime = Share.Utils.Now,
                        wUpdDt = Share.Utils.Now,
                        wPeriodCodeIn = LoginInfo.wPeriodCodeIn,
                        wShift = (LoginInfo.wInputShift ?? "").FirstOrDefault(),
                        wRemark = string.Empty,
                        wNoticeDate = Share.Utils.Now,
                        wCreditTmpAmt = 0,
                        //wCreditDate = null,
                        wCreditMarker = 0

                    };
                    if (!string.IsNullOrEmpty(ParamIn.bAgentCodeIn)) {
                        UcAgentVM.wAgentCodeIn = ParamIn.bAgentCodeIn;
                    }
                    Set_CommandEnable(CommandLst.DelCommand, false);
                    break;
                case ActionType.EDIT:
                    GetCreditControlTmpCredit_ByRowIDRp _u = await _repository.GetCreditControlTmpCredit_ByRowIDAsync(new CreditControlService.GetByRowIdRt() { RowID = (ParamIn == null) ? -1 : ParamIn.bRowID });
                    UcAgentVM.wIsEnabled = false;
                    if (_u.wRecordCount > 0) {
                        TmpCreditResult = _u.wLst;
                        UcAgentVM.wAgentCodeIn = TmpCreditResult.wAgentCodeIn;
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgNoRecord);
                        Run_CloseCommand();
                    }
                    break;
            }
        }

        private async void LoadAssessData() {
            //Get Last Record for Ref
            //GetCreditControlAssessRp _u = await _repository.GetCreditControlAssessAsync(new GetCreditControlAssessRt() { pAgentCodeIn = UcAgentVM.wAgentCodeIn, pDept = LoginInfo.wDept, bPageNum = 1, bPageSize = 1 });

            //if (_u.wRecordCount > 0) {
            //    AssessResult.wStopM = _u.wLst.FirstOrDefault().wStopM;
            //    if (PageActionType == ActionType.INSERT) {
            //        AssessResult.wRemark = _u.wLst.FirstOrDefault().wRemark;
            //    }
            //} else {
            //    AssessResult.wStopM = 'N';
            //    AssessResult.wRemark = "";
            //}

        }

        private void SaveData() {

            TmpCreditResult.wUpdBy = base.UpdateUserRid ?? 0;
            TmpCreditResult.wAgentCodeIn = UcAgentVM.wAgentCodeIn;

            SetCreditControlTmpCreditRp _rtn = _repository.SetCreditControlTmpCredit(new SetCreditControlTmpCreditRt() {
                bActionType = PageActionType.HasFlag(ActionType.INSERT) ? 'I' : 'U'
                ,
                bMainCompNo = LoginInfo.wCompMainNo
                ,
                pLst = new List<GetCreditControlTmpCredit_ByRowIDResult>() { TmpCreditResult }.ToArray()


            });
            if (_rtn.ErrCode == 0) {
                ParamOut = new ModelBase() { bAgentCodeIn = TmpCreditResult.wAgentCodeIn };
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                Run_CloseCommand(PopupResultType.Success);
            } else {
                ShowMessage(DialogType.Error, string.Format("{0}({1})", Lang.global_msgFail, _rtn.ErrCode) + "\n" + _rtn.msg);
            }
        }

        private void DelData() {

            TmpCreditResult.wUpdBy = base.UpdateUserRid ?? 0;
            TmpCreditResult.wAgentCodeIn = UcAgentVM.wAgentCodeIn;

            SetCreditControlTmpCreditRp _rtn = _repository.SetCreditControlTmpCredit(new SetCreditControlTmpCreditRt() {
                bActionType = 'D',
                bMainCompNo = LoginInfo.wCompMainNo,
                pLst = new List<GetCreditControlTmpCredit_ByRowIDResult>() { TmpCreditResult }.ToArray()


            });
            if (_rtn.ErrCode == 0) {
                ParamOut = new ModelBase() { bAgentCodeIn = TmpCreditResult.wAgentCodeIn };
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                Run_CloseCommand(PopupResultType.Success);
            } else {
                ShowMessage(DialogType.Error, string.Format("{0}({1})", Lang.global_msgFail, _rtn.ErrCode) + "\n" + _rtn.msg);
            }
        }

        void _UcAgentVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {

            if (e.PropertyName == "wAgentCodeIn") {
                TmpCreditResult.wAgentCodeIn = UcAgentVM.wAgentCodeIn;
                //LoadAssessData();
            }

        }

        #endregion

    }

}