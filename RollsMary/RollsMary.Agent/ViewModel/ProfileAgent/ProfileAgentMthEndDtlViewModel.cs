using GalaSoft.MvvmLight.Command;
using RollsMary.Agent.AgentService;
using RollsMary.Agent.Service;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System.Collections.ObjectModel;
using System.Linq;

namespace RollsMary.Agent.ViewModel.ProfileAgent {
    public class ProfileAgentMthEndDtlViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<ProfileAgentMthEndDtlViewModel>(TypeKey);
        }

        #region private properties

        private IAgentRepository __repository;
        #endregion private properties

        public ProfileAgentMthEndDtlViewModel(IAgentRepository pRepository) {
            __repository = pRepository;
        }

        #region getters and setters

        private GetProfileAgent_MthEndDtlResult _ProfileAgentMthEndDtlResult;
        public GetProfileAgent_MthEndDtlResult ProfileAgentMthEndDtlResult {
            get { return _ProfileAgentMthEndDtlResult; }
            set { Set(() => ProfileAgentMthEndDtlResult, ref _ProfileAgentMthEndDtlResult, value); }
        }

        private ObservableCollection<GetProfileAgent_MthEndDtlListResult> _ProfileAgentMthEndDtlLstResult;
        public ObservableCollection<GetProfileAgent_MthEndDtlListResult> ProfileAgentMthEndDtlLstResult {
            get { return _ProfileAgentMthEndDtlLstResult; }
            set { Set(() => ProfileAgentMthEndDtlLstResult, ref _ProfileAgentMthEndDtlLstResult, value); }
        }

        private ObservableCollection<GetProfileAgent_MthEndDtlListResult> _ProfileAgentMthEndDtlDnLstResult;
        public ObservableCollection<GetProfileAgent_MthEndDtlListResult> ProfileAgentMthEndDtlDnLstResult {
            get { return _ProfileAgentMthEndDtlDnLstResult; }
            set { Set(() => ProfileAgentMthEndDtlDnLstResult, ref _ProfileAgentMthEndDtlDnLstResult, value); }
        }

        #endregion

        private RelayCommand<object> __popPageCommand;

        public RelayCommand<object> PopPageCommand {
            get {
                return __popPageCommand ??
                       (__popPageCommand =
                           new RelayCommand<object>(OnPopPageCommand, item => !IsBusy)
                       );
            }
        }

        private void OnPopPageCommand(object pItem) {
            string tranNo = (string)pItem;
            //CreatePopupCustom(typeof(View.Popup.PopupOperateTranFollowDtlView), this.FunctionCd, new ModelBase() { bRefNo = tranNo },
            //                  false, ActionType.NONE, true, true, false);
        }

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
            FunctionCd = ViewModelCode.PROFILEAGENTMTHENDDTL;
            ModuleTitle = Lang.typePROFILEAGENTMTHENDDTL_Core;
            SetDtlTitleName(Lang.typePROFILEAGENTMTHENDDTL_Core);

            base.Set_ViewModel();

        }
        public override void Preload() {
            switch (PageActionType) {
                case ActionType.INSERT:
                    var defTime = new System.TimeSpan(0, 0, 0);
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
                var _rpAgent = await __repository.GetProfileAgent_MthEndDtl(new GetProfileAgent_MthEndDtlRt() { pAgentCodeIn = ParamIn.bAgentCodeIn });
                if (_rpAgent.msg == "OK") {
                    ProfileAgentMthEndDtlResult = _rpAgent.wLst;
                }
                var _rp = await __repository.GetProfileAgent_MthEndDtlList(new GetProfileAgent_MthEndDtlListRt() { pSetType = "MTHEND", pAgentCodeIn = ParamIn.bAgentCodeIn });
                if (_rp.msg == "OK") {
                    ProfileAgentMthEndDtlLstResult = new ObservableCollection<GetProfileAgent_MthEndDtlListResult>(_rp.wLst.Where(w => w.wSetType == "AGENT"));
                    ProfileAgentMthEndDtlDnLstResult = new ObservableCollection<GetProfileAgent_MthEndDtlListResult>(_rp.wLst.Where(w => w.wSetType == "AGENTDN"));
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rp.msg);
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