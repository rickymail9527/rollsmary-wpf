using RollsMary.Operate.OperateDbService;
using RollsMary.Operate.Service;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Operate.ViewModel {
    public class OperateMasterFollowShiftDtlViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<OperateMasterFollowShiftDtlViewModel>(TypeKey);
        }

        #region private properties

        private OperateDbRepository __repository;
        #endregion private properties

        public OperateMasterFollowShiftDtlViewModel() {
            __repository = new OperateDbRepository();
        }

        #region getters and setters

        private GetMOpFollowShift_ByRowIDResult _OpFollowShiftResult;
        public GetMOpFollowShift_ByRowIDResult OpFollowShiftResult {
            get { return _OpFollowShiftResult; }
            set { Set(() => OpFollowShiftResult, ref _OpFollowShiftResult, value); }
        }

        #endregion

        #region public function
        //Command Function
        public override bool Before_SaveCommand() {
            if (OpFollowShiftResult.wShiftName == null || OpFollowShiftResult.wShortName == null || OpFollowShiftResult.wStatus == null) {
                ShowMessage(DialogType.Caution, Lang.msgFollowShiftInput);
                return false;
            }
            if (OpFollowShiftResult.wIsUnlimited == "N" && (OpFollowShiftResult.wStartTime > OpFollowShiftResult.wEndTime)) {
                ShowMessage(DialogType.Caution, Lang.msgStartTimeLagerThanEndTime);
                return false;
            }
            return base.Before_SaveCommand();
        }
        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.OPERATEMASTERFOLLOWSHIFTDTL;
            ModuleTitle = Lang.typeOPERATEMASTERFOLLOWSHIFTDTL_Core;
            SetDtlTitleName(Lang.typeOPERATEMASTERFOLLOWSHIFTDTL_Core);

            base.Set_ViewModel();

        }
        public override void Preload() {
            switch (PageActionType) {
                case ActionType.INSERT:
                    var defTime = new System.TimeSpan(0, 0, 0);
                    OpFollowShiftResult = new GetMOpFollowShift_ByRowIDResult() { RowID = -1, wStartTime = defTime, wEndTime = defTime, wIsUnlimited = "N" };
                    break;
                case ActionType.EDIT:
                    LoadData();
                    break;
                default:
                    break;
            }
            base.Preload();
        }

        public override void Run_CloseCommand() {
            base.Run_CloseCommand();
        }
        #endregion

        #region private Function
        private async void LoadData() {
            var _rp = await __repository.GetMOpFollowShift_ByRowID(new GetMOpFollowShift_ByRowIDRt() { pRowID = ParamIn.bRowID });
            if (_rp.msg == "OK") {
                OpFollowShiftResult = _rp.wLst;
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rp.msg);
            }

        }

        private async void SaveData() {
            OpFollowShiftResult.wUpdBy = base.UpdateUserRid ?? 0;
            OpFollowShiftResult.RecordState = PageActionType == ActionType.INSERT ? 'I' : 'U';
            OpFollowShiftResult.wIsStartNextDay = OpFollowShiftResult.wStartTime.Ticks == 0 ? "Y" : "N";
            List<GetMOpFollowShift_ByRowIDResult> lst = new List<GetMOpFollowShift_ByRowIDResult>();
            lst.Add(OpFollowShiftResult);
            var _rtn = await __repository.SetProcessMOpFollowShift(new SetProcessMOpFollowShiftRt() {
                pMOpFollowShiftLst = lst.ToArray(),
                pReturnResultSet = 'Y',
                bMainCompNo = Share.Global.LoginInfo.wCompMainNo
            });
            if (_rtn.msg == "OK") {
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                base.Run_CloseCommand();
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn.msg);
            }
        }

        #endregion
    }
}
