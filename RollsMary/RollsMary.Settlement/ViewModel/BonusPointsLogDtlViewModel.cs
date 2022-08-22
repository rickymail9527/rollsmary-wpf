using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Settlement.Service;
using RollsMary.Settlement.SettlementService;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;

namespace RollsMary.Settlement.ViewModel {
    public class BonusPointsLogDtlViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<BonusPointsLogDtlViewModel>(TypeKey);
        }

        #region private properties
        private ISettlementRepository _repository;
        #endregion

        #region Constructor
        public BonusPointsLogDtlViewModel(ISettlementRepository repository) {
            _repository = repository;
        }
        #endregion

        #region override

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.BONUSPOINTSLOGDTL;
            //@@ModuleTitle = Lang.typeBONUSPOINTSLOGDTL_Core;
            SetDtlTitleName(Lang.typeBONUSPOINTSLOGDTL_Core);
            base.Set_ViewModel();
        }

        public override void Run_SaveCommand() {
            base.Run_SaveCommand();
            SaveData();
        }
        #endregion override

        #region properties

        private UcAgentViewModel _AgentVM;
        public UcAgentViewModel AgentVM {
            get {
                if (_AgentVM == null) {
                    _AgentVM = new UcAgentViewModel(this.FunctionCd);
                    _AgentVM.wAgentCodeText = Lang.mAgent;
                }
                return _AgentVM;
            }
        }

        private UcYearMthViewModel _YearMthVM;
        public UcYearMthViewModel YearMthVM {
            get {
                if (_YearMthVM == null) {
                    _YearMthVM = new UcYearMthViewModel();
                    _YearMthVM.Label = Lang.global_txtYearMth;
                    _YearMthVM.BindingPeriodCodeIn = LoginInfo.wPeriodCodeIn;
                }
                return _YearMthVM;
            }
        }

        private GetBonusPointsLogResult _BPLog;
        public GetBonusPointsLogResult BPLog {
            get {
                if (_BPLog == null) {
                    _BPLog = new GetBonusPointsLogResult() {
                        RowID = -1,
                        wCompNo = LoginInfo.wCompNo,
                        wCurDateTime = DateTime.UtcNow.AddHours(8),
                        wLineGrp = string.Empty,
                        wUpdDt = DateTime.UtcNow.AddHours(8),

                        wPoints = 0,
                        wRolling = 0,
                        wLineRolling = 0,
                        wSubReceive = 0,
                        wStatus = 'N',
                        wStatusA = "N",
                        wSMSStatus = 'N',
                        wIsVoid = 'N'
                    };
                }
                return _BPLog;
            }
        }
        #endregion

        #region function

        public async void SaveData() {

            BPLog.wUpdDt = DateTime.UtcNow.AddHours(8);
            BPLog.wCurDateTime = DateTime.UtcNow.AddHours(8);
            BPLog.wAgentCodeIn = AgentVM.wAgentCodeIn;
            BPLog.wAgentCode = AgentVM.wAgentCode;
            BPLog.wYearMth = YearMthVM.YearMth;
            BPLog.wUpdBy = UpdateUserRid;

            if (string.IsNullOrEmpty(BPLog.wAgentCodeIn)) {
                ShowMessage(DialogType.Information, Lang.msgInfoPlsInput + Lang.mAgent);
                return;
            }

            List<GetBonusPointsLogResult> lst = new List<GetBonusPointsLogResult>();
            lst.Add(BPLog);

            var rt = new SetBonusPointsLogRt() {
                wLst = lst.ToArray(),
                bActionType = 'I',
                bMainCompNo = LoginInfo.wCompMainNo,
                bNonceToken = string.Empty
            };

            var rp = await _repository.SetBonusPointsLog(rt);
            if (SysInfo.IsOK(rp.msg)) {
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
            } else {
                ShowMessage(DialogType.Error, rp.msg);
            }
            Run_CloseCommand();
        }

        #endregion
    }
}
