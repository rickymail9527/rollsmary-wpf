using GalaSoft.MvvmLight.Command;
using RollsMary.Agent.AgentService;
using RollsMary.Agent.Model;
using RollsMary.Agent.Service;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.Agent.ViewModel.Popup {
    public class PopupExcludeAgentListViewModel : ViewModelBase {
        public override void Cleanup() {
            if (UcAgentCdVM != null) {
                UcAgentCdVM.Cleanup();
            }
            if (UcDownLineAgentCdVM != null) {
                UcDownLineAgentCdVM.Cleanup();
            }
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupExcludeAgentListViewModel>(TypeKey);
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
            FunctionCd = ViewModelCode.POPUPEXCLUDEAGENTLIST;
            ModuleTitle = Lang.typePOPUPEXCLUDEAGENTLIST_Core;
            TitleName = Lang.typePOPUPEXCLUDEAGENTLIST_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {
            if (ParamIn != null && ParamIn.bData != null && ParamIn.bData is ProfileAgent_MthEndModel) {
                ParamInData = ParamIn.bData as ProfileAgent_MthEndModel;
                UcAgentCdVM.wAgentCodeIn = ParamInData.wAgentCodeIn;
            }
            LoadData();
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

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);
        }
        #endregion

        #region ICommands
        private ICommand _AddAgentSubLevelCommand;
        public ICommand AddAgentSubLevelCommand {
            get {
                if (_AddAgentSubLevelCommand == null) {
                    _AddAgentSubLevelCommand = new RelayCommand(() => OnAddAgentSubLevel());
                }
                return _AddAgentSubLevelCommand;
            }
        }

        private ICommand _DelAgentSubLevelCommand;
        public ICommand DelAgentSubLevelCommand {
            get {
                if (_DelAgentSubLevelCommand == null) {
                    _DelAgentSubLevelCommand = new RelayCommand<GetAgentSubLevelList_ByAgentCodeInResult>((param) => OnDelAgentSubLevel(param));
                }
                return _DelAgentSubLevelCommand;
            }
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

        private ObservableCollection<GetAgentSubLevelList_ByAgentCodeInResult> _AllAgentSubLevelLst;
        public ObservableCollection<GetAgentSubLevelList_ByAgentCodeInResult> AllAgentSubLevelLst {
            get {
                if (_AllAgentSubLevelLst == null) {
                    _AllAgentSubLevelLst = new ObservableCollection<GetAgentSubLevelList_ByAgentCodeInResult>();
                }
                return _AllAgentSubLevelLst;
            }
            set { Set(() => AgentSubLevelLst, ref _AllAgentSubLevelLst, value); }
        }

        private UcAgentViewModel __ucAgentCdVM;
        public UcAgentViewModel UcAgentCdVM {
            get {
                //Load when using control
                if (__ucAgentCdVM == null) {
                    __ucAgentCdVM = new UcAgentViewModel(this.FunctionCd);
                    __ucAgentCdVM.wIsEnabled = false;
                }
                return __ucAgentCdVM;
            }
        }

        private UcAgentViewModel __ucDownLineAgentCdVM;
        public UcAgentViewModel UcDownLineAgentCdVM {
            get {
                //Load when using control
                if (__ucDownLineAgentCdVM == null) {
                    __ucDownLineAgentCdVM = new UcAgentViewModel(this.FunctionCd);
                }
                return __ucDownLineAgentCdVM;
            }
        }

        private ProfileAgent_MthEndModel __ParamInData;
        public ProfileAgent_MthEndModel ParamInData {
            get {
                if (__ParamInData == null) {
                    __ParamInData = new ProfileAgent_MthEndModel();
                }
                return __ParamInData;
            }
            set {
                Set(() => ParamInData, ref __ParamInData, value);
            }
        }
        #endregion

        #region private Function
        private async void LoadData() {
            IsBusy = true;
            try {
                GetAgentSubLevelList_ByAgentCodeInRt _rt = new GetAgentSubLevelList_ByAgentCodeInRt() {
                    pAgentCodeIn = ParamInData.wAgentCodeIn
                };

                var _rp = await __repository.GetAgentSubLevelList_ByAgentCodeIn(_rt);

                if (_rp.msg != "OK") {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                } else {
                    if (_rp.wRecordCount > 0) {
                        AllAgentSubLevelLst = new ObservableCollection<GetAgentSubLevelList_ByAgentCodeInResult>(_rp.wLst);
                        if (!string.IsNullOrEmpty(ParamInData.wExcludeAgentList)) {
                            string[] _excluedeAgentList = ParamInData.wExcludeAgentList.Split(',');
                            foreach (string temp in _excluedeAgentList) {
                                AgentSubLevelLst.Add(AllAgentSubLevelLst.Where(s => s.wAgentCode_Old == temp).FirstOrDefault());
                            }
                        }
                    } else {
                        if (AllAgentSubLevelLst != null) {
                            AllAgentSubLevelLst.Clear();
                        }
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void OnAddAgentSubLevel() {
            if (UcDownLineAgentCdVM.wAgentCodeIn == null) {
                ShowMessage(DialogType.Caution, Lang.global_msgMissData);
                return;
            }

            if (AgentSubLevelLst.Where(s => s.wAgentCodeIn == UcDownLineAgentCdVM.wAgentCodeIn).Any()) {
                ShowMessage(DialogType.Caution, Lang.global_msgRecordExist);
                return;
            }

            if (!AllAgentSubLevelLst.Where(s => s.wAgentCodeIn == UcDownLineAgentCdVM.wAgentCodeIn).Any()) {
                ShowMessage(DialogType.Caution, Lang.global_msgCannotAddNotDownLineAgent);
                return;
            }

            AgentSubLevelLst.Add(AllAgentSubLevelLst.Where(s => s.wAgentCodeIn == UcDownLineAgentCdVM.wAgentCodeIn).FirstOrDefault());
        }

        private void OnDelAgentSubLevel(GetAgentSubLevelList_ByAgentCodeInResult pParam) {
            AgentSubLevelLst.Remove(pParam);
        }

        private void SaveData() {
            ParamOut = new ModelBase() { bData = string.Join(",", AgentSubLevelLst.Select(s => s.wAgentCode_Old).ToArray()) };
            base.Run_CloseCommand(PopupResultType.Success);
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
