using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.ComponentModel;
using System.Linq;
using System.Threading.Tasks;
using System.Windows.Input;
using GalaSoft.MvvmLight.Command;
using RollsMary.Agent.AgentService;
using RollsMary.Agent.Service;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models.SMS;
using RollsMary.Share.Resources;

namespace RollsMary.Agent.ViewModel {
    public class AgentFollowDtlViewModel : ViewModelBase {

        public override void Cleanup() {
            if (_UcAgentCodeVM != null) {
                _UcAgentCodeVM.PropertyChanged -= _UcAgentCodeVM_PropertyChanged;
                _UcAgentCodeVM.Reset();
                _UcAgentCodeVM = null;
            }
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<AgentFollowDtlViewModel>(TypeKey);
        }

        #region private properties
        private IAgentRepository _repository;
        private long __tempRid = -1;
        private ActionType __ActionType;

        #endregion private properties

        #region getters and setters
        private RollsMary.Base.ViewModel.UserControls.UcAgentViewModel _UcAgentCodeVM;
        public RollsMary.Base.ViewModel.UserControls.UcAgentViewModel UcAgentCodeVM {
            get {
                //Load when using control
                if (_UcAgentCodeVM == null) {
                    _UcAgentCodeVM = new RollsMary.Base.ViewModel.UserControls.UcAgentViewModel(this.FunctionCd);
                    _UcAgentCodeVM.IncludeTerminate = "I";
                    _UcAgentCodeVM.PropertyChanged += _UcAgentCodeVM_PropertyChanged;
                }
                return _UcAgentCodeVM;
            }
        }

        private bool __EnableDepartmentLst = false;
        public bool EnableDepartmentLst {
            get { return __EnableDepartmentLst; }
            set {
                Set(() => EnableDepartmentLst, ref __EnableDepartmentLst, value);
            }
        }

        private string __wDepartmentCode;
        public string wDepartmentCode {
            get { return __wDepartmentCode; }
            set {
                Set(() => wDepartmentCode, ref __wDepartmentCode, value);

            }
        }


        private long __DeptRid = 0;
        public long DeptRid {
            get { return __DeptRid; }
            set {
                Set(() => DeptRid, ref __DeptRid, value);
                if (__ActionType == ActionType.INSERT) {
                    ResetAllDataList();

                    LoadData();
                    LoadTeamList();
                }
            }
        }

        private string __wIsCopy;
        public string wIsCopy {
            get { return __wIsCopy; }
            set {
                Set(() => wIsCopy, ref __wIsCopy, value);
                if (value == "Y")
                    wIsCopyEnable = true;
                else
                    wIsCopyEnable = false;
            }
        }

        private bool __wIsCopyEnable = false;
        public bool wIsCopyEnable {
            get { return __wIsCopyEnable; }
            set { Set(() => wIsCopyEnable, ref __wIsCopyEnable, value); }
        }

        private bool __wCanSelect = false;
        public bool wCanSelect {
            get { return __wCanSelect; }
            set { Set(() => wCanSelect, ref __wCanSelect, value); }
        }

        private string __wSubsidiary;
        public string wSubsidiary {
            get { return __wSubsidiary; }
            set {
                Set(() => wSubsidiary, ref __wSubsidiary, value);
            }
        }



        //Save data
        private ObservableCollection<GetAgentFollowResult> __AgentFollowList = new ObservableCollection<GetAgentFollowResult>();
        public ObservableCollection<GetAgentFollowResult> AgentFollowList { get { return __AgentFollowList; } set { Set(() => AgentFollowList, ref __AgentFollowList, value); } }

        private ObservableCollection<GetAgentFollowResult> __AgentFollowListFinal = new ObservableCollection<GetAgentFollowResult>();
        public ObservableCollection<GetAgentFollowResult> AgentFollowListFinal { get { return __AgentFollowListFinal; } set { Set(() => AgentFollowListFinal, ref __AgentFollowListFinal, value); } }

        private ObservableCollection<GetTeamMemberListByAgentResult> __TeamMemberListByAgent = new ObservableCollection<GetTeamMemberListByAgentResult>();
        public ObservableCollection<GetTeamMemberListByAgentResult> TeamMemberListByAgent { get { return __TeamMemberListByAgent; } set { Set(() => TeamMemberListByAgent, ref __TeamMemberListByAgent, value); } }

        private GetAgentFollowResult __AgentFollowData = new GetAgentFollowResult();
        public GetAgentFollowResult AgentFollowData {
            get { return __AgentFollowData; }
            set {
                Set(() => AgentFollowData, ref __AgentFollowData, value);
            }
        }

        private GetAgentFollowResult __SelectedAgentFollowData = new GetAgentFollowResult();
        public GetAgentFollowResult SelectedAgentFollowData {
            get { return __SelectedAgentFollowData; }
            set {
                Set(() => SelectedAgentFollowData, ref __SelectedAgentFollowData, value);
                if (SelectedAgentFollowData != null) {
                    GetTeamMemberList(SelectedAgentFollowData.wTeamRid);
                    AgentFollowDtlList = new ObservableCollection<GetAgentFollowDtlResult>(AgentFollowDtlListFinal.Where(w => w.wAgentFollowRid == SelectedAgentFollowData.RowID && w.wStatus == 'A'));
                    UcCopyDepartmentVM.wTeamRid = SelectedAgentFollowData.wTeamRid;
                }
            }
        }

        private ObservableCollection<GetAgentFollowDtlResult> __AgentFollowDtlList = new ObservableCollection<GetAgentFollowDtlResult>();
        public ObservableCollection<GetAgentFollowDtlResult> AgentFollowDtlList { get { return __AgentFollowDtlList; } set { Set(() => AgentFollowDtlList, ref __AgentFollowDtlList, value); } }

        private DataList<GetAgentFollowDtlResult> __AgentFollowDtlListFinal = new DataList<GetAgentFollowDtlResult>();
        public DataList<GetAgentFollowDtlResult> AgentFollowDtlListFinal { get { return __AgentFollowDtlListFinal; } set { Set(() => AgentFollowDtlListFinal, ref __AgentFollowDtlListFinal, value); } }

        //Team
        private ObservableCollection<GetTeamList_AgentResult> __AllTeamList = new ObservableCollection<GetTeamList_AgentResult>();
        public ObservableCollection<GetTeamList_AgentResult> AllTeamList { get { return __AllTeamList; } set { Set(() => AllTeamList, ref __AllTeamList, value); } }

        private ObservableCollection<GetTeamList_AgentResult> __TeamList = new ObservableCollection<GetTeamList_AgentResult>();
        public ObservableCollection<GetTeamList_AgentResult> TeamList { get { return __TeamList; } set { Set(() => TeamList, ref __TeamList, value); } }

        private ObservableCollection<GetTeamList_AgentResult> __NonTeamList = new ObservableCollection<GetTeamList_AgentResult>();
        public ObservableCollection<GetTeamList_AgentResult> NonTeamList { get { return __NonTeamList; } set { Set(() => NonTeamList, ref __NonTeamList, value); } }

        //TeamMember
        private ObservableCollection<GetTeamMemberList_AgentResult> __AllTeamMemList = new ObservableCollection<GetTeamMemberList_AgentResult>();
        public ObservableCollection<GetTeamMemberList_AgentResult> AllTeamMemList { get { return __AllTeamMemList; } set { Set(() => AllTeamMemList, ref __AllTeamMemList, value); } }

        private ObservableCollection<GetTeamMemberList_AgentResult> __TeamMemList = new ObservableCollection<GetTeamMemberList_AgentResult>();
        public ObservableCollection<GetTeamMemberList_AgentResult> TeamMemList { get { return __TeamMemList; } set { Set(() => TeamMemList, ref __TeamMemList, value); } }

        private ObservableCollection<GetTeamMemberList_AgentResult> __NonTeamMemList = new ObservableCollection<GetTeamMemberList_AgentResult>();
        public ObservableCollection<GetTeamMemberList_AgentResult> NonTeamMemList { get { return __NonTeamMemList; } set { Set(() => NonTeamMemList, ref __NonTeamMemList, value); } }

        public bool SelectTakeOverVis { get; set; }

        private UcDepartmentViewModel __UcCopyDepartmentVM;
        public UcDepartmentViewModel UcCopyDepartmentVM {
            get {
                if (__UcCopyDepartmentVM == null) {
                    __UcCopyDepartmentVM = new UcDepartmentViewModel();
                    //__UcDepartmentVM.PropertyChanged += __UcDepartmentVM_PropertyChanged;
                }
                return __UcCopyDepartmentVM;
            }
        }

        #endregion

        #region Command
        private ICommand _RemoveTeamCommand;
        public ICommand RemoveTeamCommand {
            get {
                if (_RemoveTeamCommand == null) {
                    _RemoveTeamCommand = new RelayCommand<object>((param) => RemoveTeam(param));
                }
                return _RemoveTeamCommand;
            }
        }
        private ICommand _AddTeamCommand;
        public ICommand AddTeamCommand {
            get {
                if (_AddTeamCommand == null) {
                    _AddTeamCommand = new RelayCommand<object>((param) => AddTeam(param));
                }
                return _AddTeamCommand;
            }
        }

        private ICommand _RemoveMemberCommand;
        public ICommand RemoveMemberCommand {
            get {
                if (_RemoveMemberCommand == null) {
                    _RemoveMemberCommand = new RelayCommand<object>((param) => RemoveMember(param));
                }
                return _RemoveMemberCommand;
            }
        }
        private ICommand _AddMemberCommand;
        public ICommand AddMemberCommand {
            get {
                if (_AddMemberCommand == null) {
                    _AddMemberCommand = new RelayCommand<object>((param) => AddMember(param));
                }
                return _AddMemberCommand;
            }
        }

        private ICommand _SelectMainInChargeCommand;

        public ICommand SelectMainInChargeCommand {
            get {
                if (_SelectMainInChargeCommand == null) {
                    _SelectMainInChargeCommand = new RelayCommand<object>((param) => SelectMainInCharge(param));
                }
                return _SelectMainInChargeCommand;
            }
        }

        private ICommand _SetTakeOverCommand;
        public ICommand SetTakeOverCommand {
            get {
                if (_SetTakeOverCommand == null) {
                    _SetTakeOverCommand = new RelayCommand(() => SetTakeOver());
                }
                return _SetTakeOverCommand;
            }
        }

        private ICommand _IsNewCommCheckedCommand;
        public ICommand IsNewCommCheckedCommand {
            get {
                if (_IsNewCommCheckedCommand == null) {
                    _IsNewCommCheckedCommand = new RelayCommand<object>((param) => OnIsNewCommCheckedCommand(param));
                }
                return _IsNewCommCheckedCommand;
            }
        }

        private ICommand _IsCommCheckedCommand;
        public ICommand IsCommCheckedCommand {
            get {
                if (_IsCommCheckedCommand == null) {
                    _IsCommCheckedCommand = new RelayCommand<object>((param) => OnIsCommCheckedCommand(param));
                }
                return _IsCommCheckedCommand;
            }
        }


        #endregion

        #region public function
        public AgentFollowDtlViewModel(IAgentRepository pRepository) {
            _repository = pRepository;
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.AGENTFOLLOWDTL;
            TitleName = Lang.typeAGENTFOLLOWDTL_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            if (ParamIn != null) {
                __ActionType = ParamIn.bActionType;
                switch (ParamIn.bActionType) {
                    case ActionType.UPDATE:
                        AgentFollowData = ParamIn.bData as GetAgentFollowResult;
                        DeptRid = AgentFollowData.wDeptRid;
                        UcAgentCodeVM.wAgentCodeIn = AgentFollowData.wAgentCodeIn;
                        UcAgentCodeVM.wIsEnabled = false;
                        EnableDepartmentLst = false;
                        wDepartmentCode = AgentFollowData.wDepartmentCode;

                        UcCopyDepartmentVM.wDepartmentRid = DeptRid;
                        //LoadData();
                        //LoadTeamList();
                        SelectTakeOverVis = true;
                        RaisePropertyChanged("SelectTakeOverVis");

                        break;
                    case ActionType.INSERT:
                        UcAgentCodeVM.wIsEnabled = true;
                        EnableDepartmentLst = true;
                        DeptRid = LoginInfo.wDeptRid ?? 0;
                        wDepartmentCode = LoginInfo.wDept;
                        break;
                }
                base.Preload();
            }
        }

        public override bool Before_SaveCommand() {
            if (string.IsNullOrEmpty(UcAgentCodeVM.wAgentCodeIn)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wAgent));
                return false;
            }
            foreach (var item in AgentFollowListFinal.Where(x => x.RecordState == 'I')) {
                if (!AgentFollowDtlListFinal.Where(x => x.RecordState == 'I' && x.wAgentFollowRid == item.RowID).Any()) {
                    ShowMessage(DialogType.Caution, String.Format(Lang.global_msgInfoFieldSelectMissing, Lang.txtAgentFollowDtl));
                    return false;
                }
            }
            return base.Before_SaveCommand();
        }


        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }

        public override void Run_DelCommand() {
            try {

                base.Run_DelCommand();
                //SaveTeam(ActionType.DELETE);
                Run_CloseCommand();
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, ex.Message);
            }
        }

        #endregion

        #region private funciton
        void _UcAgentCodeVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wAgentCodeIn":
                    ResetAllDataList();

                    LoadData();
                    LoadTeamList();
                    break;
                default:
                    break;
            }
        }

        private async void LoadData() {
            IsBusy = true;
            try {
                if (UcAgentCodeVM.wAgentCodeIn != null) {
                    if (!string.IsNullOrEmpty(UcAgentCodeVM.wAgentCodeIn)) {
                        GetAgentFollowRt _rt = new GetAgentFollowRt();
                        _rt.pAgentCodeIn = UcAgentCodeVM.wAgentCodeIn ?? "";
                        _rt.pDeptRid = DeptRid;
                        _rt.pLineGrp = LoginInfo.wLineGrp;
                        _rt.pStatus = 'A';
                        _rt.bPageNum = 1;
                        _rt.bPageSize = int.MaxValue;

                        GetAgentFollowRp _c = _repository.GetAgentFollow(_rt);
                        if (_c.msg == "OK") {
                            if (_c.wRecordCount > 0) {
                                //__ActionType = ActionType.UPDATE;
                                //DeptRid = _c.wLst.FirstOrDefault().wDeptRid;
                                AgentFollowList = new DataList<GetAgentFollowResult>(_c.wLst);
                                foreach (var item in AgentFollowList) {
                                    item.RecordState = 'N';
                                }
                            } else {
                                //_UcPagerVM.RecordCount = 0;
                                AgentFollowList = new DataList<GetAgentFollowResult>();
                                ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                            }
                        } else {
                            ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _c.msg);
                        }

                        GetTeamMemberListByAgentRt _rtDtl = new GetTeamMemberListByAgentRt();
                        _rtDtl.pAgentCodeIn = UcAgentCodeVM.wAgentCodeIn ?? "";
                        _rtDtl.pDeptRid = DeptRid;
                        _rtDtl.pTeamRid = 0;

                        GetTeamMemberListByAgentRp _rp = await _repository.GetTeamMemberListByAgent(_rtDtl);
                        if (_rp.msg == "OK") {
                            if (_rp.wRecordCount > 0) {
                                TeamMemberListByAgent = new DataList<GetTeamMemberListByAgentResult>(_rp.wLst);
                                foreach (var item in TeamMemberListByAgent) {
                                    AgentFollowDtlListFinal.Add(new GetAgentFollowDtlResult {
                                        RowID = item.RowID,
                                        wAgentFollowRid = item.wAgentFollowRid,
                                        wStatus = item.wStatus,
                                        wIsMainInCharge = item.wIsMainInCharge,
                                        wIsComm = item.wIsComm,
                                        wUsrRid = item.wUsrRid,
                                        wCName = item.wCName,
                                        wUpdBy = item.wUpdBy,
                                        wUpdDt = item.wUpdDt,

                                        RecordState = 'N'
                                    });
                                }

                            } else {
                                TeamMemberListByAgent = new DataList<GetTeamMemberListByAgentResult>();
                                ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                            }
                        } else {
                            ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _c.msg);
                        }
                    }
                }
            } catch (System.Exception) {
                throw;
            } finally {
                IsBusy = false;
            }
        }

        private async void LoadTeamList() {
            IsBusy = true;
            try {
                GetTeamList_AgentRt _teamRt = new GetTeamList_AgentRt();
                _teamRt.pTeamName = "";
                _teamRt.pDeptRID = DeptRid;
                _teamRt.pDeptCode = "";
                _teamRt.pLineGrp = LoginInfo.wLineGrp;
                _teamRt.pStatus = "A";
                GetTeamList_AgentRp _teamRp = await _repository.GetTeamList_Agent(_teamRt);
                if (_teamRp.msg == "OK") {
                    if (_teamRp.wRecordCount > 0) {
                        AllTeamList = new ObservableCollection<GetTeamList_AgentResult>(_teamRp.wLst);
                        NonTeamList = new ObservableCollection<GetTeamList_AgentResult>(_teamRp.wLst.Where(w => !AgentFollowList.Select(s => s.wTeamRid).Contains(w.RowId)));
                    } else {
                        //_UcPagerVM.RecordCount = 0;
                        AllTeamList = new ObservableCollection<GetTeamList_AgentResult>();
                        NonTeamList = new ObservableCollection<GetTeamList_AgentResult>();
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _teamRp.msg);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private async void GetTeamMemberList(long pTeamRid) {
            IsBusy = true;
            try {
                GetTeamMemberList_AgentRt _teamMemRt = new GetTeamMemberList_AgentRt();
                _teamMemRt.pTeamRid = pTeamRid;
                GetTeamMemberList_AgentRp _teamMemRp = await _repository.GetTeamMemberList_Agent(_teamMemRt);
                if (_teamMemRp.msg == "OK") {
                    if (_teamMemRp.wRecordCount > 0) {
                        AllTeamMemList = new ObservableCollection<GetTeamMemberList_AgentResult>(_teamMemRp.wLst);
                        NonTeamMemList = new ObservableCollection<GetTeamMemberList_AgentResult>(_teamMemRp.wLst.Where(w => !AgentFollowDtlList.Select(s => s.wUsrRid).Contains(w.wUsrRID ?? 0)));
                    } else {
                        //_UcPagerVM.RecordCount = 0;
                        AllTeamMemList = new ObservableCollection<GetTeamMemberList_AgentResult>();
                        NonTeamMemList = new ObservableCollection<GetTeamMemberList_AgentResult>();
                    }

                    //if (AgentFollowDtlListFinal.Any()) {
                    //	foreach (var item in AgentFollowDtlListFinal) {
                    //		NonTeamMemList.ToList().RemoveAll(r => r.wUsrRID == item.wTeamMemberRid);
                    //	}
                    //}
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _teamMemRp.msg);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void RemoveTeam(object pRecord) {
            try {
                GetAgentFollowResult _TeamData = pRecord as GetAgentFollowResult;
                GetTeamList_AgentResult _NonTeamData = new GetTeamList_AgentResult();
                _NonTeamData = AllTeamList.Where(w => w.RowId == _TeamData.wTeamRid).FirstOrDefault();

                //To avoid users add and remove the same team repeatedly
                if (AgentFollowListFinal.FirstOrDefault(i => i.wTeamRid == _NonTeamData.RowId && i.RecordState == 'I') != null)
                    AgentFollowListFinal.Remove(AgentFollowListFinal.Where(i => i.wTeamRid == _TeamData.wTeamRid && i.RecordState == 'I').Single());
                else
                    AgentFollowListFinal.Add(new GetAgentFollowResult { RowID = _TeamData.RowID, wTeamRid = _TeamData.wTeamRid, wTeamName = _TeamData.wTeamName, RecordState = 'D', wStatus = 'T' });

                AgentFollowList.Remove(_TeamData);
                NonTeamList.Add(_NonTeamData);

                AgentFollowDtlList = new ObservableCollection<GetAgentFollowDtlResult>();
                //AgentFollowDtlListFinal = new ObservableCollection<GetAgentFollowDtlResult>(AgentFollowDtlListFinal.Where(w => w.wAgentFollowRid != _TeamData.RowID || w.RecordState == 'N'));
                foreach (var item in AgentFollowDtlListFinal.Where(d => d.wAgentFollowRid == _TeamData.RowID).ToList()) {
                    //if (item.wAgentFollowRid == _TeamData.RowID && item.RecordState == 'N') {
                    //    item.RecordState = 'D';
                    //}
                    item.wIsMainInCharge = 'N';

                    if (AgentFollowDtlListFinal.FirstOrDefault(i => i.wUsrRid == item.wUsrRid && i.wAgentFollowRid == item.wAgentFollowRid && i.RecordState == 'I') != null)
                        AgentFollowDtlListFinal.Remove(AgentFollowDtlListFinal.Where(i => i.wUsrRid == item.wUsrRid && i.wAgentFollowRid == item.wAgentFollowRid && i.RecordState == 'I').Single());
                    else
                        AgentFollowDtlListFinal.Where(m => m.RowID == item.RowID).ToList().ForEach(d => { d.RecordState = 'D'; d.wStatus = 'T'; d.wIsMainInCharge = 'N'; });
                }

                NonTeamMemList.Clear();
                SelectedAgentFollowData = AgentFollowList.FirstOrDefault();
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, ex.Message);
            }
        }

        private void AddTeam(object pRecord) {
            try {
                GetTeamList_AgentResult _NonTeamData = pRecord as GetTeamList_AgentResult;
                NonTeamList.Remove(_NonTeamData);
                var _rid = __tempRid;

                //To avoid users add and remove the same team repeatedly
                if (AgentFollowListFinal.FirstOrDefault(i => i.wTeamRid == _NonTeamData.RowId && i.RecordState == 'D') != null) {
                    var _af = AgentFollowListFinal.Where(i => i.wTeamRid == _NonTeamData.RowId && i.RecordState == 'D').Single();
                    _rid = _af.RowID;
                    AgentFollowListFinal.Remove(_af);
                } else
                    AgentFollowListFinal.Add(new GetAgentFollowResult {
                        RowID = __tempRid,
                        wAgentCodeIn = UcAgentCodeVM.wAgentCodeIn,
                        wAgentCode_Display = UcAgentCodeVM.wAgentCode_DisPlay,
                        wDeptRid = DeptRid,
                        wDepartmentCode = Share.Global.OptionLst.DepartmentLst.Options.Where(s => s.KeyID == DeptRid).Select(e => e.Key).FirstOrDefault(),
                        wTeamRid = _NonTeamData.RowId,
                        wTeamName = _NonTeamData.wName,
                        wUpdBy = 0,
                        RecordState = 'I',
                        wStatus = 'A'
                    });

                AgentFollowList.Add(new GetAgentFollowResult() {
                    RowID = _rid,
                    wAgentCodeIn = UcAgentCodeVM.wAgentCodeIn,
                    wAgentCode_Display = UcAgentCodeVM.wAgentCode_DisPlay,
                    wDeptRid = DeptRid,
                    wDepartmentCode = Share.Global.OptionLst.DepartmentLst.Options.Where(s => s.KeyID == DeptRid).Select(e => e.Key).FirstOrDefault(),
                    wTeamRid = _NonTeamData.RowId,
                    wTeamName = _NonTeamData.wName,
                    wUpdBy = 0
                });

                __tempRid--;
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, ex.Message);
            }
        }

        private void RemoveMember(object pRecord) {
            GetAgentFollowDtlResult _MemberData = pRecord as GetAgentFollowDtlResult;
            _MemberData.wIsMainInCharge = 'N';

            GetTeamMemberList_AgentResult _NonMemberData = new GetTeamMemberList_AgentResult();
            _NonMemberData = AllTeamMemList.Where(w => w.wUsrRID == _MemberData.wUsrRid).FirstOrDefault();

            //To avoid users add and remove the same team member repeatedly
            if (AgentFollowDtlListFinal.FirstOrDefault(i => i.wUsrRid == _MemberData.wUsrRid && i.wAgentFollowRid == _MemberData.wAgentFollowRid && i.RecordState == 'I' && i.RowID <= 0) != null)
                AgentFollowDtlListFinal.Remove(AgentFollowDtlListFinal.Where(i => i.wUsrRid == _MemberData.wUsrRid && i.wAgentFollowRid == _MemberData.wAgentFollowRid && i.RecordState == 'I').Single());
            else {
                AgentFollowDtlListFinal.Where(m => m.RowID == _MemberData.RowID).ToList().ForEach(d => { d.RecordState = 'D'; d.wStatus = 'T'; d.wIsMainInCharge = 'N'; });
                //AgentFollowDtlListFinal.Add(new GetAgentFollowDtlResult { RowID = _MemberData.RowID, wUsrRid = _MemberData.wUsrRid, RecordState = 'D', wStatus = 'T', wIsMainInCharge = 'N' });
            }

            AgentFollowDtlList.Remove(_MemberData);
            //AgentFollowDtlListFinal.Remove(_MemberData);
            NonTeamMemList.Add(_NonMemberData);

            if (AgentFollowDtlList.Count == 0) {
                var _TeamData = AgentFollowList.Where(x => x.RowID == _MemberData.wAgentFollowRid).FirstOrDefault();
                GetTeamList_AgentResult _NonTeamData = new GetTeamList_AgentResult();
                _NonTeamData = AllTeamList.Where(w => w.RowId == _TeamData.wTeamRid).FirstOrDefault();

                //To avoid users add and remove the same team repeatedly
                if (AgentFollowListFinal.FirstOrDefault(i => i.wTeamRid == _NonTeamData.RowId && i.RecordState == 'I') != null)
                    AgentFollowListFinal.Remove(AgentFollowListFinal.Where(i => i.wTeamRid == _TeamData.wTeamRid && i.RecordState == 'I').Single());
                else {
                    AgentFollowListFinal.Add(new GetAgentFollowResult { RowID = _TeamData.RowID, wTeamRid = _TeamData.wTeamRid, wTeamName = _TeamData.wTeamName, RecordState = 'D', wStatus = 'T' });

                    //AgentFollowList.Where(x => x.RowID == _MemberData.wAgentFollowRid).ToList().ForEach(d => { d.RecordState = 'D'; d.wStatus = 'T'; });
                    //AgentFollowListFinal.Add(new GetAgentFollowResult { RowID = _TeamData.RowID, wTeamRid = _TeamData.wTeamRid, RecordState = 'D', wStatus = 'T' });
                }

                AgentFollowList.Remove(_TeamData);
                NonTeamList.Add(_NonTeamData);
                NonTeamMemList.Clear();
            }
        }

        private void AddMember(object pRecord) {
            try {
                GetTeamMemberList_AgentResult _NonMemberData = pRecord as GetTeamMemberList_AgentResult;
                NonTeamMemList.Remove(_NonMemberData);

                //Display
                AgentFollowDtlList.Add(new GetAgentFollowDtlResult {
                    RowID = 0,
                    wAgentFollowRid = SelectedAgentFollowData.RowID,
                    wUsrRid = _NonMemberData.wUsrRID ?? 0,
                    wCName = _NonMemberData.wCName,
                    wIsMainInCharge = 'N',
                    RecordState = 'I',
                    wStatus = 'A',
                    wUpdBy = 0
                });

                //To avoid users add and remove the same team member repeatedly
                if (AgentFollowDtlListFinal.FirstOrDefault(i => i.wUsrRid == _NonMemberData.wUsrRID && i.wAgentFollowRid == SelectedAgentFollowData.RowID && i.RecordState == 'D' && i.RowID > 0) != null) {
                    AgentFollowDtlListFinal.Where(i => i.wUsrRid == _NonMemberData.wUsrRID && i.wAgentFollowRid == SelectedAgentFollowData.RowID && i.RecordState == 'D').ToList().ForEach(m => { m.RecordState = 'U'; m.wStatus = 'A'; });
                    //AgentFollowDtlListFinal.Remove(AgentFollowDtlListFinal.Where(i => i.wUsrRid == _NonMemberData.wUsrRID && i.RecordState == 'D').Single());
                } else {
                    AgentFollowDtlListFinal.Add(new GetAgentFollowDtlResult {
                        RowID = 0,
                        wAgentFollowRid = SelectedAgentFollowData.RowID,
                        wUsrRid = _NonMemberData.wUsrRID ?? 0,
                        wCName = _NonMemberData.wCName,
                        wIsMainInCharge = 'N',
                        RecordState = 'I',
                        wStatus = 'A',
                        wUpdBy = 0
                    });
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, ex.Message);
            }
        }

        private void SelectMainInCharge(object pRecord) {
            var _r = pRecord as GetAgentFollowDtlResult;

            if (AgentFollowDtlListFinal.Where(a => a.wIsMainInCharge == 'Y' && a.wAgentFollowRid == _r.wAgentFollowRid).Count() > 1) {
                AgentFollowDtlListFinal.Where(a => a.wIsMainInCharge == 'Y' && a.wAgentFollowRid == _r.wAgentFollowRid).ToList().ForEach(s => { s.wIsMainInCharge = 'N'; s.RecordState = 'U'; });
                _r.wIsMainInCharge = 'Y';
                _r.RecordState = 'U';
            }

            AgentFollowDtlListFinal.Where(_dtl => _dtl.wAgentFollowRid == _r.wAgentFollowRid && _dtl.wUsrRid == _r.wUsrRid && _dtl.RowID > 0)
                .ToList().ForEach(s => { s.wIsMainInCharge = _r.wIsMainInCharge; s.RecordState = 'U'; });

            AgentFollowDtlListFinal.Where(_dtl => _dtl.wAgentFollowRid == _r.wAgentFollowRid && _dtl.wUsrRid == _r.wUsrRid && _dtl.RowID <= 0)
            .ToList().ForEach(s => { s.wIsMainInCharge = _r.wIsMainInCharge; s.RecordState = 'I'; });


            AgentFollowDtlListFinal.Where(_dtl => _dtl.wAgentFollowRid == _r.wAgentFollowRid && _dtl.wUsrRid != _r.wUsrRid && _dtl.wIsMainInCharge == 'Y' && _dtl.RowID <= 0)
                .ToList().ForEach(s => { s.wIsMainInCharge = 'N'; s.RecordState = 'I'; });

            AgentFollowDtlListFinal.Where(_dtl => _dtl.wAgentFollowRid == _r.wAgentFollowRid && _dtl.wUsrRid != _r.wUsrRid && _dtl.wIsMainInCharge == 'Y' && _dtl.RowID > 0)
                .ToList().ForEach(s => { s.wIsMainInCharge = 'N'; s.RecordState = 'U'; });


            AgentFollowDtlList.Where(_dtl => _dtl.wAgentFollowRid == _r.wAgentFollowRid && _dtl.wUsrRid != _r.wUsrRid && _dtl.wIsMainInCharge == 'Y' && _dtl.RowID > 0)
                    .ToList().ForEach(s => { s.wIsMainInCharge = 'N'; s.RecordState = 'U'; });

            AgentFollowDtlList.Where(_dtl => _dtl.wAgentFollowRid == _r.wAgentFollowRid && _dtl.wUsrRid != _r.wUsrRid && _dtl.wIsMainInCharge == 'Y' && _dtl.RowID <= 0)
                .ToList().ForEach(s => { s.wIsMainInCharge = 'N'; s.RecordState = 'I'; });


        }



        private async void SaveData(bool isPrint = false) {
            IsBusy = true;
            try {
                List<SMSAgentFollowUpdModel> _smsfollowUpdLst = new List<SMSAgentFollowUpdModel>();

                bool _isSendIntroduceFollowStaffSMS = false;
                foreach (var item in AgentFollowListFinal) {
                    item.wAgentCodeIn = UcAgentCodeVM.wAgentCodeIn;
                }

                //foreach (var item in AgentFollowDtlListFinal.GetChange()) {
                //    item.RecordState = 'U';
                //}

                foreach (var item in AgentFollowDtlListFinal) {
                    if (item.RowID <= 0) {
                        item.RecordState = 'I';
                    }

                    item.wIsComm = item.wIsComm == '\0' ? 'N' : item.wIsComm;
                    item.wIsNewComm = string.IsNullOrEmpty(item.wIsNewComm) ? "N" : item.wIsNewComm;
                }



                SetAgentFollowInfoRt _agentFollowInfoRt = new SetAgentFollowInfoRt();
                _agentFollowInfoRt.pData = AgentFollowListFinal.ToArray();
                _agentFollowInfoRt.pDataDtl = AgentFollowDtlListFinal.ToArray();
                _agentFollowInfoRt.pUpdBy = base.UpdateUserRid ?? 0;
                _agentFollowInfoRt.bActionType = 'I';

                foreach (var item in AgentFollowDtlListFinal) {
                    var team = AgentFollowList.Concat(AgentFollowListFinal).ToList().Where(m => m.RowID == item.wAgentFollowRid).FirstOrDefault();

                    if (team != null) {
                        Dictionary<long, string> _ADAccounts = new Dictionary<long, string>();

                        _ADAccounts.Add(item.wUsrRid, item.wADAccount ?? "");

                        if (item.RecordState == 'I') {
                            var _smsfollowUpd = new SMSAgentFollowUpdModel() {
                                wAgentCodeIn = team.wAgentCodeIn,
                                wType = Lang.txtSMSAGENTFOLLOWUPD_NEW,
                                wDateTime = DateTime.UtcNow.AddHours(8),
                                wCompNo = LoginInfo.wCompNo,
                                wAgentFollow = string.Format("{0}", "<wtxtMDFollow>：" + team.wTeamName + "-" + item.wCName),
                                wADAccounts = _ADAccounts
                            };
                            if (team.wDepartmentCode == "DEVELOP") {
                                _smsfollowUpdLst.Add(_smsfollowUpd);
                            }

                            if ((team.wDepartmentCode == "DEVELOP" || team.wDepartmentCode == "HOUSEKEEPER") && item.wIsMainInCharge == 'Y' && _isSendIntroduceFollowStaffSMS == false) {//2018-03-23 R#45990,R#16177,Feature 新開戶及新會籍SMS 介紹助理部分
                                _isSendIntroduceFollowStaffSMS = true;
                            }
                        } else if (item.RecordState == 'D') {
                            var _smsfollowUpd = new SMSAgentFollowUpdModel() {
                                wAgentCodeIn = team.wAgentCodeIn,
                                wType = Lang.txtSMSAGENTFOLLOWUPD_DEL,
                                wContent = string.Empty,
                                wAgentFollow = string.Format("{0}", "<wtxtMDFollow>：" + team.wTeamName + "-" + item.wCName),
                                wADAccounts = _ADAccounts
                            };
                            if (team.wDepartmentCode == "DEVELOP") {
                                _smsfollowUpdLst.Add(_smsfollowUpd);
                            }
                        }
                    }

                }

                SetAgentFollowInfoRp _rp = await _repository.SetAgentFollowInfo(_agentFollowInfoRt);

                if (_rp.msg == "OK") {
                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                    if (_smsfollowUpdLst.Count > 0) {
                        await Task.Run(() => _smsfollowUpdLst.ForEach(e => SendAgentFollowUpdSMS(e)));
                    }
                    if (_isSendIntroduceFollowStaffSMS) {//2018-03-23 R#45990,R#16177,Feature 新開戶及新會籍SMS 介紹助理部分
                        await Task.Run(() => SendIntroduceFollowStaffSMS(UcAgentCodeVM.wAgentCodeIn));
                    }
                    base.Run_CloseCommand();
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }

        }

        private void ResetAllDataList() {
            AgentFollowDtlList = new ObservableCollection<GetAgentFollowDtlResult>();
            AgentFollowDtlListFinal = new DataList<GetAgentFollowDtlResult>();
            AllTeamList = new ObservableCollection<GetTeamList_AgentResult>();
            TeamList = new ObservableCollection<GetTeamList_AgentResult>();
            NonTeamList = new ObservableCollection<GetTeamList_AgentResult>();
            AllTeamMemList = new ObservableCollection<GetTeamMemberList_AgentResult>();
            TeamMemList = new ObservableCollection<GetTeamMemberList_AgentResult>();
            NonTeamMemList = new ObservableCollection<GetTeamMemberList_AgentResult>();
        }

        private void SendAgentFollowUpdSMS(SMSAgentFollowUpdModel _model) {
            Task.Run(async () => {
                await Task.Delay(1);
                List<SetSMSModel> smsModelList = new List<SetSMSModel>();

                SetSMSModel _smsModel = new SetSMSModel();
                _smsModel.wAgentCodeIn = _model.wAgentCodeIn;
                _smsModel.SMSType = SMSTemplateType.SMS_AGENT_FOLLOW_UPD;
                _smsModel.MainCompNo = LoginInfo.wCompMainNo;
                _smsModel.ActionType = 'I';
                _smsModel.pUpdBy = base.UpdateUserRid ?? 0;
                _smsModel.pSMSAgentFollowUpdModel = _model;
                smsModelList.Add(_smsModel);
                BaseSetSMS(smsModelList);
            });

        }

        private void SendIntroduceFollowStaffSMS(string pAgentCodeIn) {
            Task.Run(async () => {
                await Task.Delay(1);
                if (SysInfo.GetLoginInfoSysParam("IS_ENABLE_SMS_INTRODUCE_FOLLOWSTAFF", "") == "Y") {
                    GetSMSIntroduceFollowStaffTemplateTypeRp _rp = await _repository.GetSMSIntroduceFollowStaffTemplateType(new GetSMSIntroduceFollowStaffTemplateTypeRt() {
                        pAgentCodeIn = pAgentCodeIn
                    });
                    if (_rp.msg == "OK") {
                        GetSMSIntroduceFollowStaffTemplateTypeResult _result = new GetSMSIntroduceFollowStaffTemplateTypeResult();
                        if (_rp.wLst.Count() > 0) {
                            _result = _rp.wLst.FirstOrDefault();
                        }

                        if (_result.wIsNeedSend == "Y") {
                            List<SetSMSModel> smsModelList = new List<SetSMSModel>();

                            SetSMSModel _smsModel = new SetSMSModel();
                            _smsModel.wAgentCodeIn = pAgentCodeIn;
                            _smsModel.SMSType = SMSTemplateType.SMS_INTRODUCE_FOLLOWSTAFF;
                            _smsModel.MainCompNo = LoginInfo.wCompMainNo;
                            _smsModel.ActionType = 'I';
                            _smsModel.pUpdBy = base.UpdateUserRid ?? 0;
                            _smsModel.pResult = _result.wTemplateType;
                            smsModelList.Add(_smsModel);
                            BaseSetSMS(smsModelList);
                        }

                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _rp.msg);
                    }
                }
            });
        }

        private void SetTakeOver() {
            if (UcCopyDepartmentVM.SelectedTeamMember == null || UcCopyDepartmentVM.SelectedTeamMember.wUsrRID == null || UcCopyDepartmentVM.SelectedTeamMember.wUsrRID == 0) {
                ShowMessage(DialogType.Error, string.Format(Lang.global_msgInfoFieldSelectMissing, Lang.txtStaff));
                return;
            }

            if (UcCopyDepartmentVM.SelectedTeam == null) {
                ShowMessage(DialogType.Error, string.Format(Lang.global_msgInfoFieldSelectMissing, Lang.global_txtTeam));
                return;
            }

            var _takeOverUsrRid = UcCopyDepartmentVM.wTeamMemberRid;
            var _takeOverUsrCName = "(" + UcCopyDepartmentVM.SelectedTeamName + ") " + UcCopyDepartmentVM.SelectedTeamMember.wCName;

            foreach (GetAgentFollowDtlResult item in AgentFollowDtlList) {
                //if (item.wIsSelect == 1) {
                //    if (UcDepartmentVM.SelectedDepartment.Key == UcCopyDepartmentVM.SelectedDepartment.Key &&
                //        UcDepartmentVM.SelectedTeam.RowID == UcCopyDepartmentVM.SelectedTeam.RowID &&
                //        UcDepartmentVM.SelectedTeamMember.wUsrRID == UcCopyDepartmentVM.SelectedTeamMember.wUsrRID) {

                //        item.wDeptRid = UcDepartmentVM.wDepartmentRid;
                //        item.wTeamRid = UcDepartmentVM.wTeamRid;
                //        item.wTakeOverUsrRid = 0;
                //        item.wTakeOverCName = "";
                //    } else {
                //        item.wDeptRid = UcCopyDepartmentVM.wDepartmentRid;
                //        item.wTeamRid = UcCopyDepartmentVM.wTeamRid;
                //        item.wTakeOverUsrRid = _takeOverUsrRid;
                //        item.wTakeOverCName = _takeOverUsrCName;
                //        item.wIsNewCommEnabled = true;
                //    }
                //}

                //item.wDeptRid = UcCopyDepartmentVM.wDepartmentRid;
                //item.wTeamRid = UcCopyDepartmentVM.wTeamRid;


                if (item.wIsSelect == 1) {
                    item.wTakeOverUsrRid = _takeOverUsrRid;
                    item.wTakeOverCName = _takeOverUsrCName;
                    item.wIsNewCommEnabled = true;
                }

            }
        }

        private void OnIsNewCommCheckedCommand(object obj) {
            var _list = (GetAgentFollowDtlResult)obj;
            AgentFollowDtlListFinal.Where(a => a.wIsNewComm == "Y").ToList().ForEach(s => { s.wIsNewComm = "N"; s.RecordState = 'U'; });
            AgentFollowDtlList.Where(a => a.wIsNewComm == "Y").ToList().ForEach(s => { s.wIsNewComm = "N"; s.RecordState = 'U'; });

            _list.wIsNewComm = "Y";
            _list.RecordState = 'U';


            AgentFollowDtlListFinal.Where(a => a.RowID == _list.RowID).FirstOrDefault().wIsNewComm = _list.wIsNewComm;
            AgentFollowDtlListFinal.Where(a => a.RowID == _list.RowID).FirstOrDefault().RecordState = _list.RecordState;

            AgentFollowDtlList.Where(a => a.RowID == _list.RowID).FirstOrDefault().wIsNewComm = _list.wIsNewComm;
            AgentFollowDtlList.Where(a => a.RowID == _list.RowID).FirstOrDefault().RecordState = _list.RecordState;

            if (_list.wIsNewComm == "Y") {
                _list.wIsComm = 'N';
            }
        }

        private void OnIsCommCheckedCommand(object obj) {

            var _list = (GetAgentFollowDtlResult)obj;

            if (wDepartmentCode == "DEVELOP") {
                //市場拓展部 
                AgentFollowDtlListFinal.Where(_dtl => _dtl.wIsComm == 'Y').ToList().ForEach(s => {
                    s.wIsComm = 'N';
                    s.RecordState = 'U';
                });
                AgentFollowDtlList.Where(_dtl => _dtl.wIsComm == 'Y').ToList().ForEach(s => {
                    s.wIsComm = 'N';
                    s.RecordState = 'U';
                });
                _list.wIsComm = _list.wIsComm == 'Y' ? 'N' : 'Y';
                _list.RecordState = 'U';
                AgentFollowDtlListFinal.Where(_dtl => _dtl.wUsrRid == _list.wUsrRid).ToList().ForEach(s => { s.wIsComm = _list.wIsComm; });
            } else {
                AgentFollowDtlListFinal.Where(_dtl => _dtl.wIsComm == 'Y' && _dtl.wAgentFollowRid == _list.wAgentFollowRid).ToList().ForEach(s => {
                    s.wIsComm = 'N';
                    s.RecordState = 'U';
                });
                AgentFollowDtlList.Where(_dtl => _dtl.wIsComm == 'Y' && _dtl.wAgentFollowRid == _list.wAgentFollowRid).ToList().ForEach(s => {
                    s.wIsComm = 'N';
                    s.RecordState = 'U';
                });
                _list.wIsComm = _list.wIsComm == 'Y' ? 'N' : 'Y';
                _list.RecordState = 'U';

                AgentFollowDtlListFinal.Where(_dtl => _dtl.wUsrRid == _list.wUsrRid && _dtl.wAgentFollowRid == _list.wAgentFollowRid).ToList().ForEach(s => { s.wIsComm = _list.wIsComm; });
            }

        }


        #endregion

    }
}
