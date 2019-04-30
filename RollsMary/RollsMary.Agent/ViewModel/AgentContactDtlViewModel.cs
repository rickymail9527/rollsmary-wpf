using RollsMary.Agent.AgentService;
using RollsMary.Agent.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Agent.ViewModel {
    public class AgentContactDtlViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        public override void Cleanup() {
            if (_UcAgentCodeVM != null) {
                _UcAgentCodeVM.Reset();
                _UcAgentCodeVM = null;
            }
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<AgentContactDtlViewModel>(TypeKey);
        }

        #region private properties
        private IAgentRepository _repository;
        private char __ActionType = 'I';
        #endregion

        #region Constructor
        public AgentContactDtlViewModel(IAgentRepository pRepository) {
            _repository = pRepository;

        }
        #endregion

        #region getters and setters
        private RollsMary.Base.ViewModel.UserControls.UcAgentViewModel _UcAgentCodeVM;
        public RollsMary.Base.ViewModel.UserControls.UcAgentViewModel UcAgentCodeVM {
            get {
                //Load when using control
                if (_UcAgentCodeVM == null) {
                    _UcAgentCodeVM = new RollsMary.Base.ViewModel.UserControls.UcAgentViewModel(this.FunctionCd);
                }
                return _UcAgentCodeVM;
            }
        }

        private RollsMary.Base.ViewModel.UserControls.UcDepartmentViewModel _UcDepartmentVM;
        public RollsMary.Base.ViewModel.UserControls.UcDepartmentViewModel UcDepartmentVM {
            get {
                //Load when using control
                if (_UcDepartmentVM == null) {
                    _UcDepartmentVM = new RollsMary.Base.ViewModel.UserControls.UcDepartmentViewModel();
                    _UcDepartmentVM.IsShowAllDepartment = false;
                    _UcDepartmentVM.IsShowAllTeam = false;
                    _UcDepartmentVM.IsShowAllTeamMember = false;

                }
                return _UcDepartmentVM;
            }
        }



        private RollsMary.Base.ViewModel.UserControls.UcDateViewModel _UcContactDateVM;
        public RollsMary.Base.ViewModel.UserControls.UcDateViewModel UcContactDateVM {
            get {
                if (_UcContactDateVM == null) {
                    _UcContactDateVM = new RollsMary.Base.ViewModel.UserControls.UcDateViewModel();
                    _UcContactDateVM.IsShowDate = true;
                    _UcContactDateVM.IsShowTime = true;
                    _UcContactDateVM.IsShowYear = false;
                    _UcContactDateVM.IsShowYearMth = false;
                    _UcContactDateVM.wDateText = Lang.wContactDate;
                    _UcContactDateVM.wDate = Share.Utils.Now;
                    _UcContactDateVM.wTime = Share.Utils.Now;
                }
                return _UcContactDateVM;
            }
        }

        private GetAgentContactResult _AgentContactResult;
        public GetAgentContactResult AgentContactResult {
            get { return _AgentContactResult; }
            set {
                Set(() => AgentContactResult, ref _AgentContactResult, value);
            }
        }

        private string _AgentContactMethod;
        public string AgentContactMethod {
            get { return _AgentContactMethod; }
            set {
                Set(() => AgentContactMethod, ref _AgentContactMethod, value);
                RaisePropertyChanged("IsPhoneContact");
                RaisePropertyChanged("IsMeetingContact");
            }
        }

        public bool IsPhoneContact {
            get { return (AgentContactMethod == "PHONE"); }
        }

        public bool IsMeetingContact {
            get { return (AgentContactMethod == "MEETING"); }
        }

        private bool _IsNew = false;
        public bool IsNew { get { return _IsNew; } set { Set(() => IsNew, ref _IsNew, value); } }

        private bool _IsEdit = false;
        public bool IsEdit { get { return _IsEdit; } set { Set(() => IsEdit, ref _IsEdit, value); } }

        #endregion

        #region Command

        #endregion

        #region public function
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.AGENTCONTACTDTL;
            TitleName = Lang.typeAGENTCONTACTDTL_CORE;

            base.Set_ViewModel();
        }

        public override void Preload() {
            LoadData();
            base.Preload();
        }

        public override bool Before_SaveCommand() {
            if (string.IsNullOrEmpty(UcAgentCodeVM.wAgentCodeIn)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wAgent));
                return false;
            }
            if (UcDepartmentVM.wDepartmentRid == 0) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wDepartment));
                return false;
            }
            if (UcDepartmentVM.wTeamRid == 0) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.global_txtTeam));
                return false;
            }
            if (UcDepartmentVM.wTeamMemberRid == 0) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.global_txtTeamMember));
                return false;
            }
            if (IsPhoneContact && string.IsNullOrEmpty(AgentContactResult.wContactNumber)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.global_txtTelNo));
                return false;
            }
            if (IsMeetingContact && string.IsNullOrEmpty(AgentContactResult.wContactLocation)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wContactLocation));
                return false;
            }
            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }

        public override void Run_DelCommand() {
            __ActionType = 'D';
            SaveData();
            base.Run_DelCommand();
        }

        #endregion

        #region private Function
        private void LoadData() {
            switch (PageActionType) {
                case ActionType.INSERT:
                    IsNew = true;
                    __ActionType = 'I';
                    AgentContactMethod = "PHONE";
                    UcAgentCodeVM.wAgentCodeIn = ParamIn.bAgentCodeIn ?? "";
                    UcDepartmentVM.wDepartmentRid = LoginInfo.wDeptRid ?? 0;
                    UcDepartmentVM.wTeamRid = LoginInfo.wTeamRid;
                    UcDepartmentVM.wTeamMemberRid = LoginInfo.wUserRid ?? 0;

                    AgentContactResult = new GetAgentContactResult() {
                        RowID = -1,
                        wAgentCodeIn = ParamIn.bAgentCodeIn ?? "",
                        wDeptRid = 0,
                        wTeamRid = 0,
                        wContactMethod = "PHONE",
                        wContactCategory = "CREDIT",
                        wContactPersonRid = 0,
                        wContactNumber = string.Empty,
                        wContactLocation = string.Empty,
                        wContactDateTime = Share.Utils.Now,
                        wContactContent = string.Empty,
                        wCurrCode = "HKD",
                        wExpenseAmt = 0,
                        wTeamShare = string.Empty,
                        wDeptShare = string.Empty,
                        wRemark = string.Empty,
                        wUpdBy = 0
                    };
                    Set_CommandEnable(CommandLst.DelCommand, false);
                    break;
                case ActionType.EDIT:
                    __ActionType = 'U';
                    IsEdit = true;
                    if (ParamIn != null) {
                        AgentContactResult = ParamIn.bData as GetAgentContactResult;
                        AgentContactMethod = AgentContactResult.wContactMethod;
                        UcAgentCodeVM.wAgentCodeIn = AgentContactResult.wAgentCodeIn;
                        UcAgentCodeVM.wIsEnabled = false;

                        UcDepartmentVM.wDepartmentRid = AgentContactResult.wDeptRid;
                        UcDepartmentVM.wTeamRid = AgentContactResult.wTeamRid;
                        UcDepartmentVM.wTeamMemberRid = AgentContactResult.wContactPersonRid;

                    }

                    break;
            }
        }

        private async void SaveData() {
            try {
                IsBusy = true;

                AgentContactResult.wAgentCodeIn = UcAgentCodeVM.wAgentCodeIn ?? "";
                AgentContactResult.wDeptRid = UcDepartmentVM.wDepartmentRid;
                AgentContactResult.wTeamRid = UcDepartmentVM.wTeamRid;
                AgentContactResult.wContactPersonRid = UcDepartmentVM.wTeamMemberRid;
                AgentContactResult.wContactMethod = AgentContactMethod;
                AgentContactResult.wContactDateTime = UcContactDateVM.wDateTime ?? Share.Utils.Now;
                AgentContactResult.wUpdBy = base.UpdateUserRid ?? 0;

                List<GetAgentContactResult> _tempResult = new List<GetAgentContactResult>();
                _tempResult.Add(AgentContactResult);

                SetAgentContactRt _rt = new SetAgentContactRt() { pData = _tempResult.ToArray(), bActionType = __ActionType };
                string _msg = await _repository.SetAgentContact(_rt);
                if (_msg == "OK") {
                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                    base.Run_CloseCommand(PopupResultType.Success);
                    Set_CommandEnable(CommandLst.SaveCommand, true);
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _msg);
                }
            } catch (System.Exception) {
                throw;
            } finally {
                IsBusy = false;
            }
        }
        #endregion

    }

}