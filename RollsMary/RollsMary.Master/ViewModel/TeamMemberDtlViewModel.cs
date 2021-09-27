using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel;
using RollsMary.Master.MasterService;
using RollsMary.Master.Service;
using RollsMary.Master.ViewModel.UsersControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;
using System.Windows.Input;

namespace RollsMary.Master.ViewModel {
    /// <summary>
    /// CRM > 基本管理 > 部門組別管理
    /// </summary>
    public class TeamMemberDtlViewModel : ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<TeamMemberDtlViewModel>(TypeKey);
        }

        #region private properties
        private IMasterRepository _repository;
        #endregion private properties


        public TeamMemberDtlViewModel(IMasterRepository pRepository) {
            _repository = pRepository;
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.TEAMMEMBERDTL;
            ModuleTitle = "TEAMMEMBERDTL";
            TitleName = Lang.typeTEAMMEMBERDTL_Core;
            base.Set_ViewModel();
        }

        private bool _IstbTeamNameEnable;

        public bool IstbTeamNameEnable {
            get { return _IstbTeamNameEnable; }
            set {
                Set(() => IstbTeamNameEnable, ref _IstbTeamNameEnable, value);
                RaisePropertyChanged();
                RaisePropertyChanged("IstbTeamNameEnable");
            }
        }



        private string _txtTeamName;
        public string txtTeamName {
            get { return _txtTeamName; }
            set {
                Set(() => txtTeamName, ref _txtTeamName, value);
                RaisePropertyChanged("txtTeamName");
            }
        }

        private GetTeamListResult _team;
        public GetTeamListResult Team {
            get { return _team; }
            set {
                Set(() => Team, ref _team, value);
                RaisePropertyChanged("Team");
            }
        }

        public string DeptName {
            get { return (Team != null) ? Team.wDeptName : " "; }
            set {
                Team.wDeptName = value.Split('(')[0];
                RaisePropertyChanged("DeptName");
                LoadNonTeamMemberList();
            }
        }

        public string DeptRID {

            get { return (Team != null) ? Team.wDept.ToString() : "0"; }
            set {
                IsMDGroupVis = Visibility.Collapsed;
                IsOtherGroupVis = Visibility.Visible;
                if (SysInfo.Department.Where(s => s.RowID == Convert.ToInt64(value)).Select(s => s.wCode).FirstOrDefault().Equals("DEVELOP")) {
                    IsMDGroupVis = Visibility.Visible;
                    IsOtherGroupVis = Visibility.Collapsed;
                }
                Team.wDept = Convert.ToInt64(value);
                //DeptName = DepartmentLst.Options.Single(v => v.Key.Equals(value)).Title;
                if (!value.Equals("0"))
                    DeptName = CRMDeptLst.Options.Single(v => v.Key.Equals(value)).Title;

                RaisePropertyChanged("DeptRID");

                MemberListData.ToList().ForEach(m => this.RemoveMember(m));
                MemberListData = new ObservableCollection<GetTeamMemberListResult>();
                RaisePropertyChanged("NonMemberListData");
                LoadNonTeamMemberList();

                if (value == __curDept) {
                    MemberListData = new ObservableCollection<GetTeamMemberListResult>(__curMemberList);
                    RaisePropertyChanged("MemberListData");
                }

                wSearchText = "";
            }
        }

        public bool IsTeamActivate {
            get { return (Team != null) ? Team.wStatus.Equals('A') : false; }
            set {
                Team.wStatus = value ? 'A' : 'S';
                RaisePropertyChanged("IsTeamActivate");
            }
        }

        public bool wExcludeMDKPI {
            get { return (Team != null) ? Team.wExcludeMDKPI.Equals('Y') : false; }
            set {
                Team.wExcludeMDKPI = value ? 'Y' : 'N';
                RaisePropertyChanged("wExcludeMDKPI");
            }
        }

        public bool wIncludeCreditRatioTarget {
            get { return (Team != null) ? Team.wIncludeCreditRatioTarget.Equals('Y') : false; }
            set {
                Team.wIncludeCreditRatioTarget = value ? 'Y' : 'N';
                RaisePropertyChanged("wIncludeCreditRatioTarget");
            }
        }

        private UcTelInputViewModel __UcTelInputVM;

        public UcTelInputViewModel UcTelInputVM {
            get {
                if (__UcTelInputVM == null) {
                    __UcTelInputVM = new UcTelInputViewModel();
                }
                return __UcTelInputVM;
            }
        }

        private DataList<GetTeamTelByRidResult> __inputDataListOriginal;

        public DataList<GetTeamTelByRidResult> InputDataListOriginal {
            get {
                if (__inputDataListOriginal == null) {
                    __inputDataListOriginal = new DataList<GetTeamTelByRidResult>();
                }

                return __inputDataListOriginal;
            }
        }

        private Visibility _isMDGroupVis = Visibility.Collapsed;
        public Visibility IsMDGroupVis {
            get { return _isMDGroupVis; }
            set { Set(() => IsMDGroupVis, ref _isMDGroupVis, value); }
        }

        private Visibility _isOtherGroupVis = Visibility.Visible;
        public Visibility IsOtherGroupVis {
            get { return _isOtherGroupVis; }
            set { Set(() => IsOtherGroupVis, ref _isOtherGroupVis, value); }
        }

        private string __curDept;
        private IEnumerable<GetTeamMemberListResult> __curMemberList = null;

        public override void Preload() {
            //Initialize the collection
            TeamMemberTransaction = new ObservableCollection<SetTeamMemberDTL>();
            MemberListData = new ObservableCollection<GetTeamMemberListResult>();
            NonMemberListData = new ObservableCollection<GetNonTeamMemberListResult>();
            Team = new GetTeamListResult { wStatus = 'S' };
            UcTelInputVM.InputDataList = new DataList<GetTeamTelByRidResult>();
            if (ParamIn != null) {
                switch (ParamIn.bActionType) {
                    case ActionType.UPDATE:
                        Team = ParamIn.bData as GetTeamListResult;
                        IsTeamActivate = Team.wStatus.Equals('A');
                        wExcludeMDKPI = Team.wExcludeMDKPI.Equals('Y');
                        wIncludeCreditRatioTarget = Team.wIncludeCreditRatioTarget.Equals('Y');
                        //DeptCode = Team.wDeptCode ?? string.Empty;
                        DeptRID = Team.wDept.ToString();
                        DeptName = Team.wDeptName ?? "";
                        IstbTeamNameEnable = true;
                        LoadTeamMembersList();
                        LoadTeamTel_ByRid(Team.RowID);
                        Set_CommandEnable(CommandLst.DelCommand, false);
                        break;
                    case ActionType.INSERT:
                        IstbTeamNameEnable = true;
                        Set_CommandEnable(CommandLst.DelCommand, false);
                        IsTeamActivate = true;
                        wExcludeMDKPI = true;
                        DeptRID = (LoginInfo.wDeptRid ?? 0).ToString();
                        break;
                }
            }

            __curDept = DeptRID;
            //ActionType: Update or Insert
            Set_CommandEnable(CommandLst.SaveCommand, true, false);

            LoadNonTeamMemberList();

            base.Preload();
        }

        public override bool Before_SaveCommand() {
            if (Team.wName == null || string.IsNullOrEmpty(Team.wName.Trim())) {
                //Team Name is missing
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.txtCRMTeam));
                return false;

                //} else if (Team.wGroupID == null || string.IsNullOrEmpty(Team.wGroupID.Trim())) {
                //    //Group ID is missing
                //    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.txtTeam));
                //    return false;

                //} else if (SysInfo.Department.Where(s => s.RowID == Team.wDept).Select(s => s.wCode).FirstOrDefault().Equals("DEVELOP") && !MDTeamLst.Options.Any(s => s.Key == Team.wGroupID)) {
                //    //Group ID is wrong.
                //    Team.wGroupID = string.Empty;
                //    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.txtTeam));
                //    return false;
            } else if (UcTelInputVM.InputDataList == null || UcTelInputVM.InputDataList.Count() == 0) {
                //Group ID is missing
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.txtSunPeopleGrp));
                return false;
            } else if (DeptName == null || string.IsNullOrEmpty(DeptName.Trim())) {
                //Department is missing
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.txtCRMDeptCode));
                return false;
            }

            if (Team.wExcludeMDKPI == 'N' && Team.wKPIDevelopmentRateType == null) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.txtKPIDevelopmentRate));
                return false;
            }

            return base.Before_SaveCommand();
        }


        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }

        private void SaveData(bool isPrint = false) {
            SaveTeam(ParamIn.bActionType);
        }

        public override void Run_DelCommand() {
            try {

                base.Run_DelCommand();
                SaveTeam(ActionType.DELETE);
                Run_CloseCommand();
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, ex.Message);
            }
        }


        private void SaveTeam(ActionType type) {
            try {
                SetTeamRt rt = new SetTeamRt();
                SetTeamRp _u = new SetTeamRp();

                var tmp = TeamMemberTransaction.ToList();
                tmp.RemoveAll(m => m.RecordState == 'I' || m.RecordState == 'U');

                TeamMemberTransaction = new ObservableCollection<SetTeamMemberDTL>(tmp);

                foreach (GetTeamMemberListResult Member in MemberListData) {
                    if (Member.RowID != 0) {
                        TeamMemberTransaction.Add(new SetTeamMemberDTL { wUsrRID = (long)Member.wUsrRID, wTeamRID = ParamIn.bRowID, RecordState = 'U', wStatus = 'A', RowID = Member.RowID ?? 0, wRole = Member.wRole });
                    } else
                        TeamMemberTransaction.Add(new SetTeamMemberDTL { wUsrRID = (long)Member.wUsrRID, wTeamRID = ParamIn.bRowID, RecordState = 'I', wStatus = 'A', RowID = 0, wRole = Member.wRole });
                }

                if (Team.wExcludeMDKPI == 'Y' && Team.wKPIDevelopmentRateType == null) {
                    Team.wKPIDevelopmentRateType = "";
                }

                List<GetTeamListResult> list = new List<GetTeamListResult>();
                list.Add(new GetTeamListResult {
                    RowID = Team.RowID,
                    wName = Team.wName ?? "",
                    wDept = Team.wDept,
                    //, wDeptCode = Team.wDeptCode
                    // wUpdBy = LoginInfo.wUserRid ?? 0,
                    wStatus = Team.wStatus,
                    wGroupID = Team.wGroupID,
                    wSunPeopleID = "",
                    wLocation = Team.wLocation,
                    wExcludeMDKPI = Team.wExcludeMDKPI,
                    wKPIDevelopmentRateType = Team.wKPIDevelopmentRateType,
                    wIncludeCreditRatioTarget = Team.wIncludeCreditRatioTarget,
                    wUpdBy = LoginInfo.wUserRid ?? 0
                });

                rt.pLst = list.ToArray();
                rt.pDtlLst = TeamMemberTransaction.ToArray();
                rt.bMainCompNo = LoginInfo.wCompMainNo;
                _u = _repository.SetTeam(rt, type);

                SetUsrSMSTel1Rt pRt = new SetUsrSMSTel1Rt();
                List<GetTeamTelByRidResult> tmpData = new List<GetTeamTelByRidResult>();

                if (_u.msg == "OK") {
                    Team.RowID = _u.wLst.FirstOrDefault().RowID ?? 0;
                    GetTeamTelByRidRp _rp = _repository.GetTeamTelByRid(new GetTeamTelByRidRt() {
                        pTeamRid = (long)Team.RowID
                    });

                    if (_rp.msg == "OK") {
                        __inputDataListOriginal = new DataList<GetTeamTelByRidResult>(_rp.wLst.Where(w => !string.IsNullOrWhiteSpace(w.Tel)).ToList());
                        foreach (GetTeamTelByRidResult UsrTel_Display in UcTelInputVM.InputDataList.Where(m => !string.IsNullOrWhiteSpace(m.Tel))) {
                            if (UsrTel_Display.RowID == 0) {
                                tmpData.Add(new GetTeamTelByRidResult() { RowID = 0, FlowType = "FOLLOW", UserLineGrp = "", DialCode = "", Tel = UsrTel_Display.Tel, SMSGrp = "", Seq = 0, SunBinding = 'N', RefTable = "mTeam", RefRID = Team.RowID, RecipientType = 5, IsHoldable = 'N', RecordState = "I" });
                            } else {
                                if (UsrTel_Display.Tel != InputDataListOriginal.Where(m => m.RowID == UsrTel_Display.RowID).FirstOrDefault().Tel) {
                                    tmpData.Add(new GetTeamTelByRidResult() {
                                        RowID = UsrTel_Display.RowID,
                                        AgentCodeIn = UsrTel_Display.AgentCodeIn,
                                        CustomerRID = UsrTel_Display.CustomerRID,
                                        FlowType = UsrTel_Display.FlowType,
                                        UserLineGrp = UsrTel_Display.UserLineGrp,
                                        DialCode = UsrTel_Display.DialCode,
                                        Tel = UsrTel_Display.Tel,
                                        SMSGrp = UsrTel_Display.SMSGrp,
                                        ManageLvlAgentCodeIn = UsrTel_Display.ManageLvlAgentCodeIn,
                                        Seq = UsrTel_Display.Seq,
                                        CountryCode = UsrTel_Display.CountryCode,
                                        SunBinding = UsrTel_Display.SunBinding,
                                        Lang = UsrTel_Display.Lang,
                                        RefTable = UsrTel_Display.RefTable,
                                        RefRID = UsrTel_Display.RefRID,
                                        RecipientType = UsrTel_Display.RecipientType,
                                        IsHoldable = UsrTel_Display.IsHoldable,
                                        RecordState = "U"
                                    });
                                }
                            }
                        }
                        foreach (GetTeamTelByRidResult UsrTel_Delete in UcTelInputVM.DeleteDataList.Where(m => !string.IsNullOrWhiteSpace(m.Tel))) {
                            if (UsrTel_Delete.RowID != 0) {
                                tmpData.Add(new GetTeamTelByRidResult() {
                                    RowID = UsrTel_Delete.RowID,
                                    AgentCodeIn = UsrTel_Delete.AgentCodeIn,
                                    CustomerRID = UsrTel_Delete.CustomerRID,
                                    FlowType = UsrTel_Delete.FlowType,
                                    UserLineGrp = UsrTel_Delete.UserLineGrp,
                                    DialCode = UsrTel_Delete.DialCode,
                                    Tel = UsrTel_Delete.Tel,
                                    SMSGrp = UsrTel_Delete.SMSGrp,
                                    ManageLvlAgentCodeIn = UsrTel_Delete.ManageLvlAgentCodeIn,
                                    Seq = UsrTel_Delete.Seq,
                                    CountryCode = UsrTel_Delete.CountryCode,
                                    SunBinding = UsrTel_Delete.SunBinding,
                                    Lang = UsrTel_Delete.Lang,
                                    RefTable = UsrTel_Delete.RefTable,
                                    RefRID = UsrTel_Delete.RefRID,
                                    RecipientType = UsrTel_Delete.RecipientType,
                                    IsHoldable = UsrTel_Delete.IsHoldable,
                                    RecordState = "D"
                                });
                            }
                        }
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _rp.msg);
                    }
                    pRt.pData = tmpData.ToArray();
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    string _rtn_Tel = _repository.SetUsrSMSTel1(pRt);
                    if (_rtn_Tel == "OK") {
                        ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                        base.Run_CloseCommand();
                    } else {
                        ShowMessage(DialogType.Error, _rtn_Tel);
                    }
                } else {
                    ShowMessage(DialogType.Error, _u.msg);
                }

                //if (_u.wLst != null && _u.wLst.Length > 0)
                //    return _u.wLst.FirstOrDefault().RowID ?? 0;
                //return 0;
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, ex.Message);
            }
            //return 0;
        }



        #region Load Data
        private async void LoadNonTeamMemberList(string Name = "") {
            Name = Name ?? wSearchText;
            IsBusy = true;
            try {
                //GetNonTeamMemberListRp _u = await _repository.GetNonTeamMemberListAsync(new GetNonTeamMemberListRt { pTeamID = ParamIn.bRowID,pDeptCode = DeptCode });
                GetNonTeamMemberListRp _u = await _repository.GetNonTeamMemberListAsync(new GetNonTeamMemberListRt { pName = Name, pTeamID = ParamIn.bRowID, pDeptRid = Convert.ToInt64(DeptRID) });

                if (_u.msg.Equals("OK")) {
                    var _tmpLst = (_u as GetNonTeamMemberListRp).wLst.Where(n => !TeamMemberTransaction.Where(d => d.RecordState == 'I').Select(m => m.wUsrRID).Contains(n.wUsrRID)).ToList();
                    NonMemberListData = new ObservableCollection<GetNonTeamMemberListResult>((_u as GetNonTeamMemberListRp).wLst);
                    ////Move that row between tables

                    string _dept = NonMemberListData.Select(s => s.wDept).FirstOrDefault();
                } else {
                    NonMemberListData = new ObservableCollection<GetNonTeamMemberListResult>();
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private async void LoadTeamMembersList() {
            IsBusy = true;
            try {
                GetTeamMemberListRp _u = await _repository.GetTeamMemberListAsync(new GetTeamMemberListRt { pTeamRid = ParamIn.bRowID });

                if (_u.msg.Equals("OK") && _u.wRecordCount > 0) {
                    MemberListData = new ObservableCollection<GetTeamMemberListResult>(_u.wLst);

                    if (__curMemberList == null) {
                        __curMemberList = _u.wLst;
                    }
                } else {
                    MemberListData = new ObservableCollection<GetTeamMemberListResult>(_u.wLst);
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }

        }

        private async void LoadTeamTel_ByRid(long? __pTeamRid) {
            GetTeamTelByRidRp _rp = await _repository.GetTeamTelByRidAsync(new GetTeamTelByRidRt() {
                pTeamRid = (long)__pTeamRid
            });

            if (_rp.msg == "OK") {
                UcTelInputVM.InputDataList = new DataList<GetTeamTelByRidResult>(_rp.wLst.Where(w => !string.IsNullOrWhiteSpace(w.Tel)).ToList());
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _rp.msg);
            }
        }

        #endregion

        private string _wSearchText;
        public string wSearchText {
            get { return _wSearchText; }
            set {
                Set(() => wSearchText, ref _wSearchText, value);
            }
        }

        private void OnGetNonMember(string Name = "") {
            Name = Name ?? wSearchText;

            if (String.IsNullOrEmpty(Name)) {
                DisplayNonMemberListData = NonMemberListData;
            } else {
                DisplayNonMemberListData = new ObservableCollection<GetNonTeamMemberListResult>(NonMemberListData.Where(m => m.wCName.ToLower().Contains(Name.ToLower()) || m.wName.ToLower().Contains(Name.ToLower())));
            }
        }

        #region Grid Command
        private ICommand _getNonMember;
        public ICommand GetNonMember {
            get {
                if (_getNonMember == null) {
                    _getNonMember = new RelayCommand<object>((param) => OnGetNonMember(param as string));
                }
                return _getNonMember;
            }
        }


        private ICommand _removeMember;
        public ICommand removeMember {
            get {
                if (_removeMember == null) {
                    _removeMember = new RelayCommand<object>((param) => RemoveMember(param));
                }
                return _removeMember;
            }
        }
        private ICommand _addMember;
        public ICommand addMember {
            get {
                if (_addMember == null) {
                    _addMember = new RelayCommand<object>((param) => AddMember(param));
                }
                return _addMember;
            }
        }

        public ICommand __addTelCommand;

        public ICommand AddTelCommand {
            get {
                if (__addTelCommand == null) {
                    __addTelCommand = new RelayCommand(() => this.OnAddTelCommand(), () => true);
                }

                return __addTelCommand;
            }
        }

        private void OnAddTelCommand() {
            UcTelInputVM.AddData(new GetTeamTelByRidResult() { Tel = "" });
        }


        private void RemoveMember(object pRecord) {
            try {
                //Team Member to be removed
                GetTeamMemberListResult Member = pRecord as GetTeamMemberListResult;
                GetNonTeamMemberListResult NonMember = new GetNonTeamMemberListResult { wUsrId = Member.wUsrId, wCName = Member.wCName, wName = Member.wName, wUsrRID = Member.wUsrRID ?? 0, wDept = DeptName };

                //To avoid users add and remove the same person repeatedly to produce big collection
                if (TeamMemberTransaction.FirstOrDefault(i => i.wUsrRID == NonMember.wUsrRID && i.RecordState == 'I') != null)
                    TeamMemberTransaction.Remove(TeamMemberTransaction.Where(i => i.wUsrRID == NonMember.wUsrRID && i.RecordState == 'I').Single());
                else
                    TeamMemberTransaction.Add(new SetTeamMemberDTL { wUsrRID = (long)Member.wUsrRID, wTeamRID = ParamIn.bRowID, RecordState = 'D', wStatus = 'T', RowID = Member.RowID ?? 0, wRole = Member.wRole });

                //Move that row between tables
                MemberListData.Remove(Member);
                NonMemberListData.Insert(0, NonMember);
                OnGetNonMember(this.wSearchText);
                //Update Pager
                //__UcPagerVM.RecordCount++;
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, ex.Message);
            }
        }

        private void AddMember(object pRecord) {
            try {
                //Non Team Member to be added
                GetNonTeamMemberListResult NonMember = pRecord as GetNonTeamMemberListResult;
                GetTeamMemberListResult Member = new GetTeamMemberListResult { wUsrId = NonMember.wUsrId, wCName = NonMember.wCName, wDept = DeptName, wName = NonMember.wName, wUsrRID = NonMember.wUsrRID, wRole = "MEMBER", RowID = 0 };

                //To avoid users add and remove the same person repeatedly to produce big collection
                //if (TeamMemberTransaction.FirstOrDefault(i => i.wUsrRID == Member.wUsrRID && i.RecordState == 'D') != null)
                //    TeamMemberTransaction.Remove(TeamMemberTransaction.Where(i => i.wUsrRID == Member.wUsrRID && i.RecordState == 'D').Single());
                //else
                //    TeamMemberTransaction.Add(new SetTeamMemberDTL { wUsrRID = (long)Member.wUsrRID, wTeamRID = ParamIn.bRowID, RecordState = 'I', wStatus = 'A', RowID = 0 });

                ////Move that row between tables
                NonMemberListData.Remove(NonMember);
                MemberListData.Insert(0, Member);
                OnGetNonMember(this.wSearchText);
                //Update Pager
                //__UcPagerVM.RecordCount--;
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, ex.Message);
            }
        }
        #endregion

        #region Data Binding
        private ObservableCollection<SetTeamMemberDTL> __TeamMemberTransaction;
        public ObservableCollection<SetTeamMemberDTL> TeamMemberTransaction {
            get { return __TeamMemberTransaction; }
            set { Set(() => TeamMemberTransaction, ref __TeamMemberTransaction, value); }
        }

        private ObservableCollection<GetTeamMemberListResult> __MemberListData;
        public ObservableCollection<GetTeamMemberListResult> MemberListData {
            get { return __MemberListData; }
            set {
                Set(() => MemberListData, ref __MemberListData, value);
                RaisePropertyChanged("MemberListData");
            }
        }

        private ObservableCollection<GetNonTeamMemberListResult> __NonMemberListData;
        public ObservableCollection<GetNonTeamMemberListResult> NonMemberListData {
            get { return __NonMemberListData; }
            set {
                Set(() => NonMemberListData, ref __NonMemberListData, value);
                RaisePropertyChanged("NonMemberListData");
                DisplayNonMemberListData = NonMemberListData;
            }
        }

        private ObservableCollection<GetNonTeamMemberListResult> __DisplayNonMemberListData;
        public ObservableCollection<GetNonTeamMemberListResult> DisplayNonMemberListData {
            get { return __DisplayNonMemberListData; }
            set {
                Set(() => DisplayNonMemberListData, ref __DisplayNonMemberListData, value);
                RaisePropertyChanged("DisplayNonMemberListData");
            }
        }

        #endregion

    }
}
