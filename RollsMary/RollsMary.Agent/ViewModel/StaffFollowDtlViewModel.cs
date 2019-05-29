using GalaSoft.MvvmLight.Command;
using RollsMary.Agent.AgentService;
using RollsMary.Agent.Service;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models.SMS;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.ComponentModel;
using System.Linq;
using System.Threading.Tasks;
using System.Windows.Input;

namespace RollsMary.Agent.ViewModel {
    public class StaffFollowDtlViewModel : ViewModelBase {

        public override void Cleanup() {
            if (_UcAgentCodeVM != null) {
                _UcAgentCodeVM.PropertyChanged -= _UcAgentCodeVM_PropertyChanged;
                _UcAgentCodeVM.Reset();
                _UcAgentCodeVM = null;
            }

            if (__UcDepartmentVM != null) {
                __UcDepartmentVM.PropertyChanged -= __UcDepartmentVM_PropertyChanged;
                __UcDepartmentVM.Reset();
                __UcDepartmentVM = null;
            }
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<StaffFollowDtlViewModel>(TypeKey);
        }

        #region private properties
        private IAgentRepository __repository;
        private int __tempRid = 1;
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

        private UcDepartmentViewModel __UcDepartmentVM;
        public UcDepartmentViewModel UcDepartmentVM {
            get {
                if (__UcDepartmentVM == null) {
                    __UcDepartmentVM = new UcDepartmentViewModel();
                    __UcDepartmentVM.PropertyChanged += __UcDepartmentVM_PropertyChanged;
                }
                return __UcDepartmentVM;
            }
        }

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

        private GetStaffFollowLstResult __StaffFollowData = new GetStaffFollowLstResult();
        public GetStaffFollowLstResult StaffFollowData {
            get { return __StaffFollowData; }
            set {
                Set(() => StaffFollowData, ref __StaffFollowData, value);
            }
        }

        private bool __IsChkAll = false;

        public bool IsChkAll {
            get { return __IsChkAll; }
            set { Set(() => IsChkAll, ref __IsChkAll, value); }
        }

        public int HideColumns { get; set; }

        private bool __isBusy_Agent;
        public bool IsBusy_Agent { get { return __isBusy_Agent; } set { Set(() => IsBusy_Agent, ref __isBusy_Agent, value); } }

        private DataList<GetStaffFollowDtlResult> __StaffFollowDtlList = new DataList<GetStaffFollowDtlResult>();
        public DataList<GetStaffFollowDtlResult> StaffFollowDtlList { get { return __StaffFollowDtlList; } set { Set(() => StaffFollowDtlList, ref __StaffFollowDtlList, value); } }

        private ObservableCollection<GetAgent_ByFollowResult> __AgentList = new ObservableCollection<GetAgent_ByFollowResult>();
        public ObservableCollection<GetAgent_ByFollowResult> AgentList { get { return __AgentList; } set { Set(() => AgentList, ref __AgentList, value); } }

        private DataList<GetStaffFollowDtlResult> __DelStaffFollowDtlList;
        public DataList<GetStaffFollowDtlResult> DelStaffFollowDtlList { get { return __DelStaffFollowDtlList; } set { Set(() => DelStaffFollowDtlList, ref __DelStaffFollowDtlList, value); } }

        private List<GetStaffFollowDtlResult> __OrgStaffFollowDtlList = new List<GetStaffFollowDtlResult>();
        public List<GetStaffFollowDtlResult> OrgStaffFollowDtlList { get { return __OrgStaffFollowDtlList; } set { Set(() => OrgStaffFollowDtlList, ref __OrgStaffFollowDtlList, value); } }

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
        #endregion

        #region Command
        private ICommand _RemoveAgentCommand;
        public ICommand RemoveAgentCommand {
            get {
                if (_RemoveAgentCommand == null) {
                    _RemoveAgentCommand = new RelayCommand<GetStaffFollowDtlResult>((param) => RemoveAgent(param));
                }
                return _RemoveAgentCommand;
            }
        }
        private ICommand _AddAgentCommand;
        public ICommand AddAgentCommand {
            get {
                if (_AddAgentCommand == null) {
                    _AddAgentCommand = new RelayCommand<object>((param) => AddAgent(param));
                }
                return _AddAgentCommand;
            }
        }

        private ICommand __ChkAllCommand;
        public ICommand ChkAllCommand {
            get {
                if (__ChkAllCommand == null) {
                    __ChkAllCommand = new RelayCommand<object>((value) => ChkAllRows(value));
                }
                return __ChkAllCommand;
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

        private ICommand _LoadAgentCommand;
        public ICommand LoadAgentCommand {
            get {
                if (_LoadAgentCommand == null) {
                    _LoadAgentCommand = new RelayCommand(() => Load_Agent());
                }
                return _LoadAgentCommand;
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

        public bool SelectTakeOverVis { get; set; }

        #region public function
        public StaffFollowDtlViewModel(IAgentRepository pRepository) {
            __repository = pRepository;
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.STAFFFOLLOWDTL;
            TitleName = Lang.typeSTAFFFOLLOWDTL_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            if (ParamIn != null) {
                __ActionType = ParamIn.bActionType;
                switch (ParamIn.bActionType) {
                    case ActionType.UPDATE:
                        StaffFollowData = ParamIn.bData as GetStaffFollowLstResult;
                        DelStaffFollowDtlList = new DataList<GetStaffFollowDtlResult>();

                        UcDepartmentVM.wDepartmentRid = StaffFollowData.wDeptRid;
                        UcDepartmentVM.wTeamRid = StaffFollowData.wTeamRid;
                        UcDepartmentVM.wTeamMemberRid = StaffFollowData.wUsrRid;
                        UcDepartmentVM.wIsEnabled = false;

                        UcCopyDepartmentVM.wDepartmentRid = StaffFollowData.wDeptRid;
                        UcCopyDepartmentVM.wTeamRid = StaffFollowData.wTeamRid;

                        GetStaffFollowDtl(UcDepartmentVM.wTeamMemberRid);

                        SelectTakeOverVis = true;
                        RaisePropertyChanged("SelectTakeOverVis");
                        break;
                    case ActionType.INSERT:
                        DelStaffFollowDtlList = new DataList<GetStaffFollowDtlResult>();
                        UcDepartmentVM.wIsEnabled = true;

                        SelectTakeOverVis = false;
                        //  HideColumns = 8;
                        RaisePropertyChanged("SelectTakeOverVis");
                        //   RaisePropertyChanged("HideColumns");
                        break;
                }
                UcDepartmentVM.IsShowAllDepartment = false;
                UcDepartmentVM.IsShowAllTeam = false;
                UcDepartmentVM.IsShowAllTeamMember = false;

                UcCopyDepartmentVM.IsShowAllDepartment = false;
                UcCopyDepartmentVM.IsShowAllTeam = false;
                UcCopyDepartmentVM.IsShowAllTeamMember = false;

                base.Preload();
            }
        }

        public override bool Before_SaveCommand() {
            return DoValidation(new Dictionary<string, bool>() {
                        {string.Format(Lang.global_msgInfoFieldSelectMissing, Lang.txtStaff), UcDepartmentVM.SelectedTeamMember.wUsrRID == null}, //必需填入代理
                   });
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
                    if (!string.IsNullOrEmpty(UcAgentCodeVM.wAgentCodeIn)) {
                        Load_Agent();
                    }
                    break;
            }
        }

        void __UcDepartmentVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wTeamMemberRid":
                    break;
                case "SelectedTeamMember":
                    GetStaffFollowDtl(__UcDepartmentVM.SelectedTeamMember.wUsrRID ?? 0);
                    SelectTakeOverVis = true;
                    RaisePropertyChanged("SelectTakeOverVis");

                    break;
                default:
                    break;
            }
        }

        private async void GetStaffFollowDtl(long pUsrRid) {
            try {
                IsBusy = true;
                DelStaffFollowDtlList = new DataList<GetStaffFollowDtlResult>();
                GetStaffFollowDtlRt _StaffFollowDtlRt = new GetStaffFollowDtlRt();
                _StaffFollowDtlRt.pUsrRid = pUsrRid;
                _StaffFollowDtlRt.pDeptRid = UcDepartmentVM.wDepartmentRid;
                _StaffFollowDtlRt.pTeamRid = UcDepartmentVM.wTeamRid;
                // _StaffFollowDtlRt.pStatus = 'A';
                _StaffFollowDtlRt.pStatus = ' ';
                _StaffFollowDtlRt.bPageNum = 1;
                _StaffFollowDtlRt.bPageSize = 999999;

                GetStaffFollowDtlRp _StaffFollowDtlRp = await __repository.GetStaffFollowDtlAsync(_StaffFollowDtlRt);
                if (_StaffFollowDtlRp.msg == "OK") {
                    if (_StaffFollowDtlRp.wRecordCount > 0) {
                        StaffFollowDtlList = new DataList<GetStaffFollowDtlResult>(_StaffFollowDtlRp.wLst);
                        OrgStaffFollowDtlList = new List<GetStaffFollowDtlResult>(_StaffFollowDtlRp.wLst);
                        if (StaffFollowDtlList.Count != 0) {
                            UcCopyDepartmentVM.wDepartmentRid = UcDepartmentVM.wDepartmentRid;
                            UcCopyDepartmentVM.wTeamRid = UcDepartmentVM.wTeamRid;
                        }


                    } else {
                        //_UcPagerVM.RecordCount = 0;
                        StaffFollowDtlList = new DataList<GetStaffFollowDtlResult>();
                        OrgStaffFollowDtlList = new List<GetStaffFollowDtlResult>();
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _StaffFollowDtlRp.msg);
                }
            } catch (System.Exception) {
                throw;
            } finally {
                IsBusy = false;
            }
        }

        private async void Load_Agent() {
            try {
                IsBusy_Agent = true;
                GetAgent_ByFollowRp _u = await __repository.GetAgent_ByFollowAsync(new GetAgent_ByFollowRt() {
                    pAgentCodeIn = _UcAgentCodeVM.wAgentCodeIn ?? "",
                    pSubsidiary = wSubsidiary,
                    bPageNum = 1,
                    bPageSize = 999999
                });
                if (_u.msg == "OK") {
                    if (_u.wResult.Count() > 0) {
                        AgentList = new ObservableCollection<GetAgent_ByFollowResult>(_u.wResult.Where(s => !StaffFollowDtlList.Where(d => d.wStatus == 'A').Select(m => m.wAgentCodeIn).Contains(s.wAgentCodeIn)).ToList());

                    } else {
                        if (AgentList != null)
                            AgentList.Clear();

                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } finally {
                IsBusy_Agent = false;
            }
        }

        private void RemoveAgent(GetStaffFollowDtlResult pItem) {
            try {
                if (StaffFollowDtlList != null) {
                    pItem.wStatus = 'T';
                    pItem.wIsMainInCharge = 'N';
                    pItem.RecordState = "D";
                    pItem.wTakeOverUsrRid = 0;
                    pItem.wTakeOverCName = "";
                    if (pItem.wAgentFollowRid != 0 && pItem.RowID != 0)
                        DelStaffFollowDtlList.Add(pItem);
                }
                StaffFollowDtlList.Remove(pItem);

                AgentList.Add(new GetAgent_ByFollowResult() {
                    wAgentCodeIn = pItem.wAgentCodeIn,
                    wAgentCode_Display = pItem.wAgentCode_Display,
                    wCName = pItem.wCName
                });

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, ex.Message);
            }
        }

        private void AddAgent(object pRecord) {
            var _r = pRecord as GetAgent_ByFollowResult;

            try {
                if (DelStaffFollowDtlList.Where(m => m.wAgentCodeIn == _r.wAgentCodeIn).Any()) {
                    var _i = DelStaffFollowDtlList.Where(m => m.wAgentCodeIn == _r.wAgentCodeIn).Single();
                    DelStaffFollowDtlList.Remove(_i);
                    _i.RecordState = "I";
                    _i.wStatus = 'A';
                    StaffFollowDtlList.Add(_i);
                } else {
                    StaffFollowDtlList.Add(new GetStaffFollowDtlResult() {
                        RowID = 0,
                        wAgentFollowRid = 0,
                        wDeptRid = UcDepartmentVM.wDepartmentRid,
                        wTeamRid = UcDepartmentVM.wTeamRid,
                        wUsrRid = UcDepartmentVM.wTeamMemberRid,
                        wAgentCodeIn = _r.wAgentCodeIn,
                        wAgentCode_Display = _r.wAgentCode_Display,
                        wCName = _r.wCName,
                        wTakeOverUsrRid = 0,
                        wTakeOverCName = "",
                        RecordState = "I",
                        wYearMth = LoginInfo.wYearMth,
                        wIsMainInCharge = 'N',
                        wStatus = 'A',
                        wIsComm = 'N',
                        wIsNewComm = "N"
                    });
                }

                AgentList.Remove(AgentList.FirstOrDefault(m => m.wAgentCodeIn == _r.wAgentCodeIn));

                __tempRid++;
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, ex.Message);
            }
        }

        private void ChkAllRows(object value) {
            if (value is bool) {
                if (StaffFollowDtlList != null) {
                    bool flag = Convert.ToBoolean(value);
                    //IOULst.ForEach(e => e.wIsSelect = ((flag == true) ? 1 : 0));
                    foreach (var item in StaffFollowDtlList) {
                        item.wIsSelect = ((flag == true) ? 1 : 0);
                    }
                }
            }
        }

        private void SetTakeOver() {
            if (UcCopyDepartmentVM.SelectedTeamMember.wUsrRID == null) {
                ShowMessage(DialogType.Error, string.Format(Lang.global_msgInfoFieldSelectMissing, Lang.txtStaff));
                return;
            }

            var _takeOverUsrRid = UcCopyDepartmentVM.wTeamMemberRid;
            var _takeOverUsrCName = "(" + UcCopyDepartmentVM.SelectedTeamName + ") " + UcCopyDepartmentVM.SelectedTeamMember.wCName;

            foreach (GetStaffFollowDtlResult item in StaffFollowDtlList) {
                if (item.wIsSelect == 1) {
                    if (UcDepartmentVM.SelectedDepartment.Key == UcCopyDepartmentVM.SelectedDepartment.Key &&
                        UcDepartmentVM.SelectedTeam.RowID == UcCopyDepartmentVM.SelectedTeam.RowID &&
                        UcDepartmentVM.SelectedTeamMember.wUsrRID == UcCopyDepartmentVM.SelectedTeamMember.wUsrRID) {

                        item.wDeptRid = UcDepartmentVM.wDepartmentRid;
                        item.wTeamRid = UcDepartmentVM.wTeamRid;
                        item.wTakeOverUsrRid = 0;
                        item.wTakeOverCName = "";
                    } else {
                        item.wDeptRid = UcCopyDepartmentVM.wDepartmentRid;
                        item.wTeamRid = UcCopyDepartmentVM.wTeamRid;
                        item.wTakeOverUsrRid = _takeOverUsrRid;
                        item.wTakeOverCName = _takeOverUsrCName;
                        item.wIsNewCommEnabled = true;
                    }
                }
            }
        }

        private async void SaveData(bool isPrint = false) {
            IsBusy = true;
            try {
                RaisePropertyChanged("wIsNewComm");
                List<GetStaffFollowDtlResult> _SetStaffFollowDtlLst = new List<GetStaffFollowDtlResult>();
                List<GetStaffFollowDtlResult> _modifiedLst = new List<GetStaffFollowDtlResult>(StaffFollowDtlList.GetChange());
                List<SMSAgentFollowUpdModel> _smsfollowUpdLst = new List<SMSAgentFollowUpdModel>();
                List<string> _smsIntroduceFollowStaffAgentLst = new List<string>();

                foreach (GetStaffFollowDtlResult item in _modifiedLst.Where(a => a.wStatus == 'A')) {
                    if (item.wIsComm == 'Y' && item.wIsNewComm == "Y") {
                        //  throw new InvalidOperationException(Lang.msg_ValidateNewIsComm);
                        ShowMessage(DialogType.Error, Lang.msg_ValidateNewIsComm);
                        return;
                    }


                    if (item.wTakeOverUsrRid != 0 && item.RowID != 0) {
                        // Terminate old record
                        var _org = new GetStaffFollowDtlResult();

                        _org.wUsrRid = item.wUsrRid;
                        _org.wAgentFollowRid = item.wAgentFollowRid;
                        _org.wStatus = 'T';
                        _org.wIsMainInCharge = 'N';
                        _org.RecordState = "D";
                        _org.RowID = item.RowID;
                        _org.wIsComm = 'N';


                        _SetStaffFollowDtlLst.Add(_org);

                        // Create new record with diff user, team & dept
                        item.wUsrRid = item.wTakeOverUsrRid;
                        item.RecordState = "I";
                        item.wYearMth = "";
                        item.RowID = 0;
                        item.wAgentFollowRid = 0;
                        if (item.wIsNewComm == "Y") {
                            item.wUsrRid = item.wTakeOverUsrRid;
                            item.wIsComm = 'Y';
                        }
                        _SetStaffFollowDtlLst.Add(item);

                        var _newMD = UcCopyDepartmentVM.AllTeamMemberResult.Where(t => t.wUsrRID == item.wTakeOverUsrRid).FirstOrDefault();
                        var _oldMD = UcDepartmentVM.SelectedTeamMember;

                        Dictionary<long, string> _ADAccounts = new Dictionary<long, string>();

                        if (!_ADAccounts.ContainsKey(_newMD.wUsrRID ?? 0)) _ADAccounts.Add(_newMD.wUsrRID ?? 0, _newMD.wADAccount ?? "");
                        if (!_ADAccounts.ContainsKey(_oldMD.wUsrRID ?? 0)) _ADAccounts.Add(_oldMD.wUsrRID ?? 0, _oldMD.wADAccount ?? "");

                        var _smsfollowUpd = new SMSAgentFollowUpdModel() {
                            wAgentCodeIn = item.wAgentCodeIn,
                            wType = Lang.txtSMSAGENTFOLLOWUPD_CHG,
                            wContent = string.Empty,
                            wAgentFollow = string.Format("{0}" + Environment.NewLine + "{1}",
                            "<wtxtNewMDFollow>:" + UcCopyDepartmentVM.AllTeamResult.Where(t => t.RowID == item.wTeamRid).Select(s => s.wName).FirstOrDefault() + "-" + (_newMD != null ? _newMD.wCName : ""),
                            "<wtxtOrgMDFollow>:" + UcDepartmentVM.SelectedTeam.wName + "-" + UcDepartmentVM.SelectedTeamMember.wCName),
                            wADAccounts = _ADAccounts
                        };
                        if (UcDepartmentVM.SelectedDepartment.Key == "DEVELOP") {
                            _smsfollowUpdLst.Add(_smsfollowUpd);
                        }

                        if ((UcCopyDepartmentVM.SelectedDepartment.Key == "DEVELOP" || UcCopyDepartmentVM.SelectedDepartment.Key == "HOUSEKEEPER") && item.wIsMainInCharge == 'Y') {//2018-03-23 R#45990,R#16177,Feature 新開戶及新會籍SMS 介紹助理部分
                            _smsIntroduceFollowStaffAgentLst.Add(item.wAgentCodeIn);
                        }

                    } else {
                        _SetStaffFollowDtlLst.Add(item);

                        var _MD = UcDepartmentVM.SelectedTeamMember;
                        Dictionary<long, string> _ADAccounts = new Dictionary<long, string>();

                        if (!_ADAccounts.ContainsKey(_MD.wUsrRID ?? 0)) _ADAccounts.Add(_MD.wUsrRID ?? 0, _MD.wADAccount);

                        if (item.RecordState == "I") {
                            var _smsfollowUpd = new SMSAgentFollowUpdModel() {
                                wAgentCodeIn = item.wAgentCodeIn,
                                wType = Lang.txtSMSAGENTFOLLOWUPD_NEW,
                                wDateTime = DateTime.UtcNow.AddHours(8),
                                wCompNo = LoginInfo.wCompNo,
                                wAgentFollow = string.Format("{0}", "<wtxtMDFollow>:" + UcDepartmentVM.SelectedTeam.wName + "-" + _MD.wCName),
                                wADAccounts = _ADAccounts
                            };
                            if (UcDepartmentVM.SelectedDepartment.Key == "DEVELOP") {
                                _smsfollowUpdLst.Add(_smsfollowUpd);
                            }
                        } else if (item.RecordState == "D") {
                            var _smsfollowUpd = new SMSAgentFollowUpdModel() {
                                wAgentCodeIn = item.wAgentCodeIn,
                                wType = Lang.txtSMSAGENTFOLLOWUPD_DEL,
                                wContent = string.Empty,
                                wAgentFollow = string.Format("{0}", "<wtxtMDFollow>:" + UcDepartmentVM.SelectedTeam.wName + "-" + _MD.wCName),
                                wADAccounts = _ADAccounts
                            };
                            if (UcDepartmentVM.SelectedDepartment.Key == "DEVELOP") {
                                _smsfollowUpdLst.Add(_smsfollowUpd);
                            }
                        }

                        if ((UcDepartmentVM.SelectedDepartment.Key == "DEVELOP" || UcDepartmentVM.SelectedDepartment.Key == "HOUSEKEEPER") && item.wIsMainInCharge == 'Y') {//2018-03-23 R#45990,R#16177,Feature 新開戶及新會籍SMS 介紹助理部分
                            if (OrgStaffFollowDtlList.Where(s => s.wAgentCodeIn == item.wAgentCodeIn && s.wIsMainInCharge == 'N').Any()) {
                                _smsIntroduceFollowStaffAgentLst.Add(item.wAgentCodeIn);
                            }
                        }
                    }
                }

                SetStaffFollowInfoRt _staffFollowInfoRt = new SetStaffFollowInfoRt();
                _staffFollowInfoRt.pData = _SetStaffFollowDtlLst.Where(s => s.RecordState != null).ToArray();
                //_agentFollowInfoRt.pDataDtl = AgentFollowDtlListFinal.ToArray();
                _staffFollowInfoRt.pUpdBy = base.UpdateUserRid ?? 0;
                _staffFollowInfoRt.bActionType = 'I';

                SetStaffFollowInfoRp _rp = await __repository.SetStaffAgentFollow(_staffFollowInfoRt);
                if (_rp.msg == "OK") {
                    if (UcDepartmentVM.SelectedDepartment.Key == "DEVELOP") {
                        await Task.Run(() => _smsfollowUpdLst.ForEach(e => SendAgentFollowUpdSMS(e)));
                    }
                    await Task.Run(() => _smsIntroduceFollowStaffAgentLst.ForEach(e => SendIntroduceFollowStaffSMS(e)));//2018-03-23 R#45990,R#16177,Feature 新開戶及新會籍SMS 介紹助理部分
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
                    GetSMSIntroduceFollowStaffTemplateTypeRp _rp = await __repository.GetSMSIntroduceFollowStaffTemplateType(new GetSMSIntroduceFollowStaffTemplateTypeRt() {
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


        private void OnIsNewCommCheckedCommand(object obj) {
            var _list = (GetStaffFollowDtlResult)obj;
            if (_list.wIsNewComm == "Y") {
                _list.wIsComm = 'N';
            }
        }

        private void OnIsCommCheckedCommand(object obj) {
            var _list = (GetStaffFollowDtlResult)obj;
            if (_list.wIsComm == 'Y') {
                _list.wIsNewComm = "N";
            }
        }

        #endregion
    }
}
