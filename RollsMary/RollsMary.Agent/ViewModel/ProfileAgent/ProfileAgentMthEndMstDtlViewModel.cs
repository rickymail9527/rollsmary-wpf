using RollsMary.Agent.AgentService;
using RollsMary.Agent.Service;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System.Collections.ObjectModel;

namespace RollsMary.Agent.ViewModel.ProfileAgent {
    public class ProfileAgentMthEndMstDtlViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<ProfileAgentMthEndMstDtlViewModel>(TypeKey);
        }

        #region private properties

        private IAgentRepository __repository;
        #endregion private properties

        public ProfileAgentMthEndMstDtlViewModel(IAgentRepository pRepository) {
            __repository = pRepository;
        }

        #region getters and setters

        private GetProfileAgent_MthEndMstDtlResult _ProfileAgentMthEndMstDtlResult;
        public GetProfileAgent_MthEndMstDtlResult ProfileAgentMthEndMstDtlResult {
            get { return _ProfileAgentMthEndMstDtlResult; }
            set { Set(() => ProfileAgentMthEndMstDtlResult, ref _ProfileAgentMthEndMstDtlResult, value); }
        }

        private ObservableCollection<GetProfileAgent_MthEndMstDtlListResult> _ProfileAgent_MthEndMstDtlListResult;
        public ObservableCollection<GetProfileAgent_MthEndMstDtlListResult> ProfileAgent_MthEndMstDtlListResult {
            get { return _ProfileAgent_MthEndMstDtlListResult; }
            set { Set(() => ProfileAgent_MthEndMstDtlListResult, ref _ProfileAgent_MthEndMstDtlListResult, value); }
        }

        #endregion

        #region public function
        //Command Function
        public override bool Before_SaveCommand() {
            //if (OpFollowShiftResult.wShiftName == null || OpFollowShiftResult.wShortName == null || OpFollowShiftResult.wStatus == null) {
            //    ShowMessage(DialogType.Caution, Lang.msgFollowShiftInput);
            //    return false;
            //}
            //if (OpFollowShiftResult.wIsUnlimited == "N" && (OpFollowShiftResult.wStartTime > OpFollowShiftResult.wEndTime)) {
            //    ShowMessage(DialogType.Caution, Lang.msgStartTimeLagerThanEndTime);
            //    return false;
            //}
            return base.Before_SaveCommand();
        }
        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.PROFILEAGENTMTHENDMSTDTL;
            ModuleTitle = Lang.typePROFILEAGENTMTHENDMSTDTL_Core;
            SetDtlTitleName(Lang.typePROFILEAGENTMTHENDMSTDTL_Core);

            base.Set_ViewModel();

        }
        public override void Preload() {
            switch (PageActionType) {
                case ActionType.INSERT:
                    //var defTime = new System.TimeSpan(0, 0, 0);
                    //OpFollowShiftResult = new GetMOpFollowShift_ByRowIDResult() { RowID = -1, wStartTime = defTime, wEndTime = defTime, wIsUnlimited = "N" };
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
            IsBusy = true;
            try {
                var _rp = await __repository.GetProfileAgent_MthEndMstDtl(new GetProfileAgent_MthEndMstDtlRt() { pSetType = "MTHEND", pLocGrp = (string)ParamIn.bData });
                var _rp2 = await __repository.GetProfileAgent_MthEndMstDtlList(new GetProfileAgent_MthEndMstDtlListRt() { pSetType = "MTHEND", pLocGrp = (string)ParamIn.bData });
                var _rpPointSetDtlList = await __repository.GetProfileAgent_PointSetDtlList(new GetProfileAgent_PointSetDtlListRt() { pAgentCodeIn ="" });
                if (_rp.msg == "OK" && _rp2.msg == "OK"&& _rpPointSetDtlList.msg == "OK") {
                    ProfileAgentMthEndMstDtlResult = _rp.wLst[0];
                    ProfileAgent_MthEndMstDtlListResult = new ObservableCollection<GetProfileAgent_MthEndMstDtlListResult>(_rp2.wLst);
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rp.msg + "  " + _rp2.msg);
                }
            } catch (System.Exception) {

                throw;
            } finally {
                IsBusy = false;
            }
        }

        private async void SaveData() {
            //OpFollowShiftResult.wUpdBy = base.UpdateUserRid ?? 0;
            //OpFollowShiftResult.RecordState = PageActionType == ActionType.INSERT ? 'I' : 'U';
            //OpFollowShiftResult.wIsStartNextDay = OpFollowShiftResult.wStartTime.Ticks == 0 ? "Y" : "N";
            //List<GetMOpFollowShift_ByRowIDResult> lst = new List<GetMOpFollowShift_ByRowIDResult>();
            //lst.Add(OpFollowShiftResult);
            //var _rtn = await __repository.SetProcessMOpFollowShift(new SetProcessMOpFollowShiftRt() {
            //    pMOpFollowShiftLst = lst.ToArray(),
            //    pReturnResultSet = 'N'
            //});
            //if (_rtn.msg == "OK") {
            //    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
            //    base.Run_CloseCommand();
            //} else {
            //    ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn.msg);
            //}
        }

        #endregion
    }
}