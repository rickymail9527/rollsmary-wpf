using GalaSoft.MvvmLight.Command;
using RollsMary.Agent.Model;
using RollsMary.Agent.Service;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System.Collections.ObjectModel;
using System.Windows.Input;

namespace RollsMary.Agent.ViewModel.ProfileAgent {

    public class ProfileAgentMthEndUtilViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<ProfileAgentMthEndUtilViewModel>(TypeKey);
        }

        #region Constructor
        public ProfileAgentMthEndUtilViewModel() {
            __repository = new AgentRepository();
        }
        #endregion

        #region private properties

        private IAgentRepository __repository;
        #endregion private properties

        #region public function
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.PROFILEAGENTMTHENDUTIL;
            ModuleTitle = Lang.typePROFILEAGENTMTHENDUTIL_Core;
            SetDtlTitleName(Lang.typePROFILEAGENTMTHENDUTIL_Core);

            base.Set_ViewModel();
        }

        public override void Preload() {
            base.Preload();
        }

        public override void Run_AddCommand() {
            OnAddProfileAgent_MthEnd();
            base.Run_AddCommand();
        }

        public override bool Before_SaveCommand() {
            if (ProfileAgent_MthEndLst == null || ProfileAgent_MthEndLst.Count == 0) {
                ShowMessage(DialogType.Caution, Lang.global_msgInfMOneEntryAtLeastRequired);
                return false;
            }
            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }

        public override void Run_CloseCommand() {
            base.Run_CloseCommand();
        }
        #endregion

        #region ICommands
        private ICommand _DelProfileAgent_MthEndCommand;
        public ICommand DelProfileAgent_MthEndCommand {
            get {
                if (_DelProfileAgent_MthEndCommand == null) {
                    _DelProfileAgent_MthEndCommand = new RelayCommand<ProfileAgent_MthEndModel>((param) => OnDelProfileAgent_MthEnd(param));
                }
                return _DelProfileAgent_MthEndCommand;
            }
        }

        private ICommand _ExcludeAgentListCommand;
        public ICommand ExcludeAgentListCommand {
            get {
                if (_ExcludeAgentListCommand == null) {
                    _ExcludeAgentListCommand = new RelayCommand<ProfileAgent_MthEndModel>((param) => OnExcludeAgentList(param));
                }
                return _ExcludeAgentListCommand;
            }
        }
        #endregion

        #region Getter / Setter
        private ObservableCollection<ProfileAgent_MthEndModel> _ProfileAgent_MthEndLst;
        public ObservableCollection<ProfileAgent_MthEndModel> ProfileAgent_MthEndLst {
            get {
                if (_ProfileAgent_MthEndLst == null) {
                    _ProfileAgent_MthEndLst = new ObservableCollection<ProfileAgent_MthEndModel>();
                }
                return _ProfileAgent_MthEndLst;
            }
            set { Set(() => ProfileAgent_MthEndLst, ref _ProfileAgent_MthEndLst, value); }
        }
        #endregion

        #region private Function
        private async void LoadData() {
            //var _rp = await __repository.GetMOpFollowShift_ByRowID(new GetMOpFollowShift_ByRowIDRt() { pRowID = ParamIn.bRowID });
            //if (_rp.msg == "OK") {
            //    OpFollowShiftResult = _rp.wLst;
            //} else {
            //    ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rp.msg);
            //}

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

        private void OnAddProfileAgent_MthEnd() {
            ProfileAgent_MthEndModel _newModel = new ProfileAgent_MthEndModel() {
                wSetType = "AGENT"
            };
            ProfileAgent_MthEndLst.Add(_newModel);
        }

        private void OnDelProfileAgent_MthEnd(ProfileAgent_MthEndModel pParam) {
            ProfileAgent_MthEndLst.Remove(pParam);
        }

        private void OnExcludeAgentList(ProfileAgent_MthEndModel pParam) {

        }
        #endregion
    }
}
