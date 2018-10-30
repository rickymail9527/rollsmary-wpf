using GalaSoft.MvvmLight.CommandWpf;
using RollsMary.Agent.AgentService;
using RollsMary.Agent.Model;
using RollsMary.Agent.Service;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Data;
using System.Windows.Input;

namespace RollsMary.Agent.ViewModel.Popup {
    public class PopupExcludeAgentListViewModel : ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupAgentListViewModel>(TypeKey);
        }

        #region Constructor
        public PopupExcludeAgentListViewModel() {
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

            base.Set_ViewModel();
        }

        public override void Preload() {
            base.Preload();
        }

        public override bool Before_SaveCommand() {
            if (AgentSubLevelLst == null || AgentSubLevelLst.Count == 0) {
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

        #region Getter / Setter
        private ObservableCollection<GetAgentSubLevelList_ByAgentCodeInResult> _AgentSubLevelLst;
        public ObservableCollection<GetAgentSubLevelList_ByAgentCodeInResult> AgentSubLevelLst {
            get {
                if (_AgentSubLevelLst == null) {
                    _AgentSubLevelLst = new ObservableCollection<GetAgentSubLevelList_ByAgentCodeInResult>();
                }
                return _AgentSubLevelLst;
            }
            set { Set(() => AgentSubLevelLst, ref _AgentSubLevelLst, value); }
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
        #endregion
    }
}
