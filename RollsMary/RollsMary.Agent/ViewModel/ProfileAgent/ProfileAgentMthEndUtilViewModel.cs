using GalaSoft.MvvmLight.Command;
using RollsMary.Agent.Model;
using RollsMary.Agent.Service;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.Agent.ViewModel.ProfileAgent {

    public class ProfileAgentMthEndUtilViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            if (UcAgentCdVM != null) {
                UcAgentCdVM.Cleanup();
            }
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
            TitleName = Lang.typePROFILEAGENTMTHENDUTIL_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {
            base.Preload();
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

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            if (pRtnType == PopupResultType.Success) {
                if (pFunctionCd == "POPUPEXCLUDEAGENTLIST") {
                    if (pRtn != null && pRtn.bData is string) {
                        if (SelectedExcludeProfileAgent_MthEnd != null) {
                            SelectedExcludeProfileAgent_MthEnd.wExcludeAgentList = pRtn.bData.ToString();
                        }
                    }
                }
            }
            base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);
        }
        #endregion

        #region ICommands
        private ICommand _AddProfileAgent_MthEndCommand;
        public ICommand AddProfileAgent_MthEndCommand {
            get {
                if (_AddProfileAgent_MthEndCommand == null) {
                    _AddProfileAgent_MthEndCommand = new RelayCommand(() => OnAddProfileAgent_MthEnd());
                }
                return _AddProfileAgent_MthEndCommand;
            }
        }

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

        private UcAgentViewModel __ucAgentCdVM;
        public UcAgentViewModel UcAgentCdVM {
            get {
                //Load when using control
                if (__ucAgentCdVM == null) {
                    __ucAgentCdVM = new UcAgentViewModel(this.FunctionCd);
                }
                return __ucAgentCdVM;
            }
        }

        private string _TxtAgentCodeIn;
        public string TxtAgentCodeIn {
            get { return _TxtAgentCodeIn; }
            set { Set(() => TxtAgentCodeIn, ref _TxtAgentCodeIn, value); }
        }

        private bool _IsSelf;
        public bool IsSelf {
            get { return _IsSelf; }
            set { Set(() => IsSelf, ref _IsSelf, value); }
        }

        private bool _IsDownLine;
        public bool IsDownLine {
            get { return _IsDownLine; }
            set { Set(() => IsDownLine, ref _IsDownLine, value); }
        }

        private ProfileAgent_MthEndModel _SelectedExcludeProfileAgent_MthEnd;
        public ProfileAgent_MthEndModel SelectedExcludeProfileAgent_MthEnd {
            get { return _SelectedExcludeProfileAgent_MthEnd; }
            set { Set(() => SelectedExcludeProfileAgent_MthEnd, ref _SelectedExcludeProfileAgent_MthEnd, value); }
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
            base.Run_CloseCommand();
        }

        private void OnAddProfileAgent_MthEnd() {
            if (UcAgentCdVM.wAgentCodeIn == null || (IsSelf == false && IsDownLine == false)) {
                ShowMessage(DialogType.Caution, Lang.global_msgMissData);
                return;
            }

            if (IsSelf) {
                if (ProfileAgent_MthEndLst.Where(s => s.wAgentCodeIn == UcAgentCdVM.wAgentCodeIn && s.wSetType == "AGENT").Any()) {
                    ShowMessage(DialogType.Caution, Lang.global_msgRecordExist);
                    return;
                }
                ProfileAgent_MthEndModel _newSelfModel = new ProfileAgent_MthEndModel() {
                    wSetType = "AGENT",
                    wAgentCodeIn = UcAgentCdVM.wAgentCodeIn,
                    wAgentCode_Display = UcAgentCdVM.wAgentCode_DisPlay,
                    wCashGrade = "CLASS_1",
                    wMarkerGrade = "CLASS_3"
                };
                ProfileAgent_MthEndLst.Add(_newSelfModel);
            }

            if (IsDownLine) {
                if (ProfileAgent_MthEndLst.Where(s => s.wAgentCodeIn == UcAgentCdVM.wAgentCodeIn && s.wSetType == "AGENTDN").Any()) {
                    ShowMessage(DialogType.Caution, Lang.global_msgRecordExist);
                    return;
                }
                ProfileAgent_MthEndModel _newDownLineModel = new ProfileAgent_MthEndModel() {
                    wSetType = "AGENTDN",
                    wAgentCodeIn = UcAgentCdVM.wAgentCodeIn,
                    wAgentCode_Display = UcAgentCdVM.wAgentCode_DisPlay,
                    wCashGrade = "CLASS_1",
                    wMarkerGrade = "CLASS_3"
                };
                ProfileAgent_MthEndLst.Add(_newDownLineModel);
            }
        }

        private void OnDelProfileAgent_MthEnd(ProfileAgent_MthEndModel pParam) {
            ProfileAgent_MthEndLst.Remove(pParam);
        }

        private void OnExcludeAgentList(ProfileAgent_MthEndModel pParam) {
            SelectedExcludeProfileAgent_MthEnd = pParam;
            ModelBase _paramIn = new ModelBase() {
                bData = pParam,
                bFunctionCd = ViewModelCode.POPUPEXCLUDEAGENTLIST
            };
            CreatePopup("RollsMary.Agent.dll", "RollsMary.Agent.View.Popup.PopupExcludeAgentListView", ViewModelCode.POPUPCRMUPLOADFILE, _paramIn, true, _paramIn.bActionType, true, false);
        }
        #endregion
    }
}
