using CRM.Other.OtherService;
using CRM.Other.Service;
using CRM.Other.View;
using CRM.Share.ShareService;
using CRM.Share.ViewModel.UserControls;
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;
using System.Windows.Input;

namespace CRM.Other.ViewModel {

    /// <summary>
    /// CRM > 其他 > 投訴管理 
    /// </summary>
    public class ComplaintDtlViewModel : ViewModelBase {
        public override void Cleanup() {
            if (_UcAgentVM != null) {
                _UcAgentVM.Reset();
                _UcAgentVM = null;
            }
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<ComplaintDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        private IOtherRepository _repository;


        private bool _IsEnableTranDt;
        public bool IsEnableTranDt {
            get { return this._IsEnableTranDt; }
            set {
                Set(() => IsEnableTranDt, ref _IsEnableTranDt, value);
            }
        }

        private ObservableCollection<Option> __ComplaintStatusLst;
        public ObservableCollection<Option> ComplaintStatusLst {
            get { return this.__ComplaintStatusLst; }
            set {
                Set(() => ComplaintStatusLst, ref __ComplaintStatusLst, value);
            }
        }
        private string _SelectedComplaintStatus;
        public string SelectedComplaintStatus {
            get { return this._SelectedComplaintStatus; }
            set {
                Set(() => SelectedComplaintStatus, ref _SelectedComplaintStatus, value);
                if (_SelectedComplaintStatus == "CANCEL") {
                    IsVisCancelRemark = Visibility.Visible;
                } else {
                    IsVisCancelRemark = Visibility.Collapsed;
                    ComplaintResultData.wCancelRemark = "";
                }
            }
        }

        private ObservableCollection<Option> __TypeLst;
        public ObservableCollection<Option> TypeLst {
            get { return this.__TypeLst; }
            set {
                Set(() => TypeLst, ref __TypeLst, value);
            }
        }

        private string _SelectedType;
        public string SelectedType {
            get { return this._SelectedType; }
            set {
                Set(() => SelectedType, ref _SelectedType, value);
            }
        }

        private ObservableCollection<Option> __ChannelLst;
        public ObservableCollection<Option> ChannelLst {
            get { return this.__ChannelLst; }
            set {
                Set(() => ChannelLst, ref __ChannelLst, value);
            }
        }

        private string _SelectedChannel;
        public string SelectedChannel {
            get { return this._SelectedChannel; }
            set {
                Set(() => SelectedChannel, ref _SelectedChannel, value);
            }
        }



        //UC TaskSheetLst
        private GetTaskSheetLst_Base_ShareRt __taskSheetLstRt;
        public GetTaskSheetLst_Base_ShareRt TaskSheetLstRt {
            get { return __taskSheetLstRt ?? (__taskSheetLstRt = UcTaskSheetLstViewModel.TaskSheetLstRt); }
        }
        private UcTaskSheetLstViewModel __ucTaskSheetLstViewModel;
        public UcTaskSheetLstViewModel UcTaskSheetLstViewModel {
            get {
                return __ucTaskSheetLstViewModel ?? (__ucTaskSheetLstViewModel = new UcTaskSheetLstViewModel());
            }
        }

        private Visibility __IsVisAddMode;
        public Visibility IsVisAddMode {
            get { return __IsVisAddMode; }
            set {
                Set(() => IsVisAddMode, ref __IsVisAddMode, value);
            }
        }

        private ObservableCollection<Option> __ComplainCompNoLst;
        public ObservableCollection<Option> ComplainCompNoLst {
            get { return this.__ComplainCompNoLst; }
            set {
                Set(() => ComplainCompNoLst, ref __ComplainCompNoLst, value);
            }
        }
        private int _SelectedComplainCompNo;
        public int SelectedComplainCompNo {
            get { return this._SelectedComplainCompNo; }
            set {
                Set(() => SelectedComplainCompNo, ref _SelectedComplainCompNo, value);
            }
        }

        private string __comboReceivedText;
        public string ComboReceivedText {
            get {
                return __comboReceivedText;
            }
            set {
                Set(() => ComboReceivedText, ref __comboReceivedText, value);
                IsDirty = true;
            }
        }

        private string __cmbReceivedStaffText;
        public string cmbReceivedStaffText {
            get {
                return __cmbReceivedStaffText;
            }
            set {
                if (__cmbReceivedStaffText == value)
                    return;

                Set(() => cmbReceivedStaffText, ref __cmbReceivedStaffText, value);
                if (__tmpReceivedStaffLst != null) {
                    if (!string.IsNullOrEmpty(value))
                        ReceivedStaffLst = __tmpReceivedStaffLst.Where(obj => obj.wCName.ToLower().Contains(value.ToLower())).ToList();
                    else
                        ReceivedStaffLst = __tmpReceivedStaffLst.ToList();
                }

                if (!IsInitState) {
                    ComboReceivedText = value;
                }
                RaisePropertyChanged("ShowReceivedStaffDropDown");
            }
        }

        private List<Share.ShareService.GetUsers_ByDeptResult> __tmpReceivedStaffLst;
        private List<Share.ShareService.GetUsers_ByDeptResult> __ReceivedStaffLst;
        public List<Share.ShareService.GetUsers_ByDeptResult> ReceivedStaffLst {
            get { return this.__ReceivedStaffLst; }
            set {
                Set(() => ReceivedStaffLst, ref __ReceivedStaffLst, value);
                if (ReceivedStaffLst != null)
                    System.Diagnostics.Debug.WriteLine("####ReceivedStaffLst" + ReceivedStaffLst.Count().ToString() + cmbReceivedStaffText);
            }
        }

        private Share.ShareService.GetUsers_ByDeptResult __selectedReceivedStaff;

        public Share.ShareService.GetUsers_ByDeptResult SelectedReceivedStaff {
            get { return this.__selectedReceivedStaff; }
            set {
                Set(() => SelectedReceivedStaff, ref __selectedReceivedStaff, value);
                if (__selectedReceivedStaff != null) {
                    wReceivedStaffName = __selectedReceivedStaff.wCName;
                    wReceivedStaff = __selectedReceivedStaff.RowID.ToString();
                }
                if (string.IsNullOrEmpty(ComplaintResultData.wReceivedLocation) && __selectedReceivedStaff != null) {
                    CRM.Other.OtherService.GetCompByUserRidRt _rt = new CRM.Other.OtherService.GetCompByUserRidRt();
                    _rt.bIp = LoginInfo.wCurrentIp;
                    _rt.pUserRid = __selectedReceivedStaff.RowID;
                    _rt.pLangCd = LoginInfo.wUsrSysLang.ToLower() == "en-gb" ? "en-us" : LoginInfo.wUsrSysLang;
                    CRM.Other.OtherService.GetCompByUserRidRp _rp = _repository.GetCompByUserRid(_rt);
                    if (_rp != null && _rp.wRecordCount > 0 && _rp.wLst.Count() > 0) {
                        ComplaintResultData.wReceivedLocation = _rp.wLst.FirstOrDefault().wCompName;
                    }
                }
            }
        }

        private string __wReceivedStaffName;

        public string wReceivedStaffName {
            get { return this.__wReceivedStaffName; }
            set {
                Set(() => wReceivedStaffName, ref __wReceivedStaffName, value);
            }
        }

        private string __wReceivedStaff;

        public string wReceivedStaff {
            get { return this.__wReceivedStaff; }
            set {
                Set(() => wReceivedStaff, ref __wReceivedStaff, value);
            }
        }

        private bool __isUpdate;
        public bool IsUpdate {
            get { return this.__isUpdate; }
            set {
                Set(() => IsUpdate, ref __isUpdate, value);
            }
        }

        private GetUsers_ByDeptRp __ReceivedMUsersLists;
        public GetUsers_ByDeptRp ReceivedMUsersLists {
            get { return this.__ReceivedMUsersLists; }
            set {
                Set(() => ReceivedMUsersLists, ref __ReceivedMUsersLists, value);
            }
        }

        private Option __selectedReceivedDepartment;

        public Option SelectedReceivedDepartment {
            get {
                return __selectedReceivedDepartment;
            }
            set {
                Set(() => SelectedReceivedDepartment, ref __selectedReceivedDepartment, value);
                wReceivedDepartment = value != null ? value.Key : string.Empty;
            }
        }

        private string __wReceivedDepartment;

        public string wReceivedDepartment {
            get { return this.__wReceivedDepartment; }
            set {
                if (__wReceivedDepartment == value)
                    return;

                Set(() => wReceivedDepartment, ref __wReceivedDepartment, value);
                if (!IsUpdate) {
                    if (!string.IsNullOrEmpty(__wReceivedDepartment)) {
                        var tempReceivedMUsersLists = CRM.Share.Global.OptionLst.UserLst.GetUsers_ByDept(__wReceivedDepartment, "ACTIVE", LoginInfo.wUsrSysLang); //_repository.GetUsers_ByDept(new GetUsers_ByDeptRt { pDept = __wReceivedDepartment, pStatus = "ACTIVE", bLangCd = LoginInfo.wUsrSysLang });
                        if (tempReceivedMUsersLists != null && tempReceivedMUsersLists.Count > 0) {
                            ReceivedStaffLst = tempReceivedMUsersLists;
                            __tmpReceivedStaffLst = ReceivedStaffLst.Select(s => s).ToList();
                        }
                    } else {
                        ReceivedStaffLst = new List<Share.ShareService.GetUsers_ByDeptResult>();
                        __tmpReceivedStaffLst = new List<Share.ShareService.GetUsers_ByDeptResult>();
                        wReceivedStaffName = string.Empty;
                        wReceivedStaff = string.Empty;
                    }
                }
                if (!string.IsNullOrEmpty(__wReceivedDepartment)) {
                    var pReceivedMUsersLists = CRM.Share.Global.OptionLst.UserLst.GetUsers_ByDept(__wReceivedDepartment, "ACTIVE", LoginInfo.wUsrSysLang);  //_repository.GetUsers_ByDept(new GetUsers_ByDeptRt { pDept = __wReceivedDepartment, pStatus = "ACTIVE", bLangCd = LoginInfo.wUsrSysLang });
                    if (pReceivedMUsersLists != null && pReceivedMUsersLists.Count() > 0) {
                        ReceivedStaffLst = pReceivedMUsersLists;
                        __tmpReceivedStaffLst = ReceivedStaffLst.Select(s => s).ToList();
                    }
                }
            }
        }

        private ObservableCollection<Option> __departmentLst;

        public ObservableCollection<Option> DepartmentLst {
            get { return this.__departmentLst; }
            set {
                Set(() => DepartmentLst, ref __departmentLst, value);
            }
        }

        private Option __selectedComplainDepartment;

        public Option SelectedComplainDepartment {
            get {
                return __selectedComplainDepartment;
            }
            set {
                Set(() => SelectedComplainDepartment, ref __selectedComplainDepartment, value);
                wComplainDepartment = value != null ? value.Key : string.Empty;
            }
        }

        private string __comboComplainText;
        public string ComboComplainText {
            get {
                return __comboComplainText;
            }
            set {
                Set(() => ComboComplainText, ref __comboComplainText, value);
                IsDirty = true;
            }
        }

        private string __cmbComplainStaffText;
        public string cmbComplainStaffText {
            get {
                return __cmbComplainStaffText;
            }
            set {
                if (__cmbComplainStaffText == value)
                    return;

                Set(() => cmbComplainStaffText, ref __cmbComplainStaffText, value);
                if (__tmpComplainStaffLst != null) {
                    if (!string.IsNullOrEmpty(value))
                        ComplainStaffLst = __tmpComplainStaffLst.Where(obj => obj.wCName.ToLower().Contains(value.ToLower())).ToList();
                    else
                        ComplainStaffLst = __tmpComplainStaffLst.ToList();
                }

                if (!IsInitState) {
                    ComboComplainText = value;
                }
                RaisePropertyChanged("ShowStaffDropDown");
            }
        }

        private List<Share.ShareService.GetUsers_ByDeptResult> __tmpComplainStaffLst;
        private List<Share.ShareService.GetUsers_ByDeptResult> __ComplainStaffLst;
        public List<Share.ShareService.GetUsers_ByDeptResult> ComplainStaffLst {
            get { return this.__ComplainStaffLst; }
            set {
                Set(() => ComplainStaffLst, ref __ComplainStaffLst, value);
                if (ComplainStaffLst != null)
                    System.Diagnostics.Debug.WriteLine("####ComplainStaffLst" + ComplainStaffLst.Count().ToString() + cmbComplainStaffText);
            }
        }

        private Share.ShareService.GetUsers_ByDeptResult __selectedComplainStaff;

        public Share.ShareService.GetUsers_ByDeptResult SelectedComplainStaff {
            get { return this.__selectedComplainStaff; }
            set {
                Set(() => SelectedComplainStaff, ref __selectedComplainStaff, value);
                if (__selectedComplainStaff != null) {
                    wComplainStaffName = __selectedComplainStaff.wCName;
                    wComplainStaff = __selectedComplainStaff.RowID.ToString();
                }
                if (string.IsNullOrEmpty(ComplaintResultData.wComplainLocation) && __selectedComplainStaff != null) {
                    CRM.Other.OtherService.GetCompByUserRidRt _rt = new CRM.Other.OtherService.GetCompByUserRidRt();
                    _rt.bIp = LoginInfo.wCurrentIp;
                    _rt.pUserRid = __selectedComplainStaff.RowID;
                    _rt.pLangCd = LoginInfo.wUsrSysLang.ToLower() == "en-gb" ? "en-us" : LoginInfo.wUsrSysLang;
                    CRM.Other.OtherService.GetCompByUserRidRp _rp = _repository.GetCompByUserRid(_rt);
                    if (_rp != null && _rp.wRecordCount > 0 && _rp.wLst.Count() > 0) {
                        ComplaintResultData.wComplainLocation = _rp.wLst.FirstOrDefault().wCompName;
                    }
                }
            }
        }

        private string __wComplainStaffName;

        public string wComplainStaffName {
            get { return this.__wComplainStaffName; }
            set {
                Set(() => wComplainStaffName, ref __wComplainStaffName, value);
            }
        }

        private string __wComplainStaff;

        public string wComplainStaff {
            get { return this.__wComplainStaff; }
            set {
                Set(() => wComplainStaff, ref __wComplainStaff, value);
            }
        }



        private GetUsers_ByDeptRp __ComplainMUsersLists;
        public GetUsers_ByDeptRp ComplainMUsersLists {
            get { return this.__ComplainMUsersLists; }
            set {
                Set(() => ComplainMUsersLists, ref __ComplainMUsersLists, value);
            }
        }


        private string __wComplainDepartment;

        public string wComplainDepartment {
            get { return this.__wComplainDepartment; }
            set {
                if (__wComplainDepartment == value)
                    return;

                Set(() => wComplainDepartment, ref __wComplainDepartment, value);
                if (!IsUpdate) {
                    if (!string.IsNullOrEmpty(__wComplainDepartment)) {
                        var tempComplainMUsersLists = CRM.Share.Global.OptionLst.UserLst.GetUsers_ByDept(__wComplainDepartment, "ACTIVE", LoginInfo.wUsrSysLang);//_repository.GetUsers_ByDept(new GetUsers_ByDeptRt { pDept = __wComplainDepartment, pStatus = "ACTIVE", bLangCd = LoginInfo.wUsrSysLang });
                        if (tempComplainMUsersLists != null && tempComplainMUsersLists.Count() > 0) {
                            ComplainStaffLst = tempComplainMUsersLists;
                            __tmpComplainStaffLst = ComplainStaffLst.Select(s => s).ToList();
                        }
                    } else {
                        ComplainStaffLst = new List<Share.ShareService.GetUsers_ByDeptResult>();
                        __tmpComplainStaffLst = new List<Share.ShareService.GetUsers_ByDeptResult>();
                        wComplainStaffName = string.Empty;
                        wComplainStaff = string.Empty;
                    }
                }
                if (!string.IsNullOrEmpty(__wComplainDepartment)) {
                    var pComplainMUsersLists = CRM.Share.Global.OptionLst.UserLst.GetUsers_ByDept(__wComplainDepartment, "ACTIVE", LoginInfo.wUsrSysLang); //_repository.GetUsers_ByDept(new GetUsers_ByDeptRt { pDept = __wComplainDepartment, pStatus = "ACTIVE", bLangCd = LoginInfo.wUsrSysLang });
                    if (pComplainMUsersLists != null && pComplainMUsersLists.Count() > 0) {
                        ComplainStaffLst = pComplainMUsersLists;
                        __tmpComplainStaffLst = ComplainStaffLst.Select(s => s).ToList();
                    }
                }
            }
        }

        private ObservableCollection<Option> __StatusLst;
        public ObservableCollection<Option> StatusLst {
            get { return this.__StatusLst; }
            set {
                Set(() => StatusLst, ref __StatusLst, value);
            }
        }
        private char _SelectedStatus;
        public char SelectedStatus {
            get { return this._SelectedStatus; }
            set {
                Set(() => SelectedStatus, ref _SelectedStatus, value);
            }
        }

        private long _ComplaintRid;
        public long ComplaintRid {
            get { return this._ComplaintRid; }
            set {
                Set(() => ComplaintRid, ref _ComplaintRid, value);

            }
        }

        private Visibility _IsVisDtlLst;
        public Visibility IsVisDtlLst {
            get { return this._IsVisDtlLst; }
            set {
                Set(() => IsVisDtlLst, ref _IsVisDtlLst, value);
            }
        }

        private Visibility __IsVisCancelRemark = Visibility.Collapsed;
        public Visibility IsVisCancelRemark {
            get { return __IsVisCancelRemark; }
            set {
                Set(() => IsVisCancelRemark, ref __IsVisCancelRemark, value);
            }
        }

        private bool __isEnable;
        public bool IsEnable {
            get { return __isEnable; }
            set {
                Set(() => IsEnable, ref __isEnable, value);
            }
        }
        private bool __IsEnable_Agent;
        public bool IsEnable_Agent {
            get { return __IsEnable_Agent; }
            set {
                Set(() => IsEnable_Agent, ref __IsEnable_Agent, value);
            }
        }
        private string __RefNo;
        public string RefNo {
            get { return __RefNo; }
            set {
                Set(() => RefNo, ref __RefNo, value);
            }
        }
        private string __receivedDepName;
        public string ReceivedDepName {
            get { return __receivedDepName; }
            set {
                Set(() => ReceivedDepName, ref __receivedDepName, value);
            }
        }
        private string __complainDepName;
        public string ComplainDepName {
            get { return __complainDepName; }
            set {
                Set(() => ComplainDepName, ref __complainDepName, value);
            }
        }
        private string __compNoName;
        public string CompNoName {
            get { return __compNoName; }
            set {
                Set(() => CompNoName, ref __compNoName, value);
            }
        }
        private GetComplaintResult __ComplaintResultData;
        public GetComplaintResult ComplaintResultData {
            get { return __ComplaintResultData; }
            set {
                Set(() => ComplaintResultData, ref __ComplaintResultData, value);
            }
        }

        private ObservableCollection<GetComplaintLstResult> __ComplaintLstData;
        public ObservableCollection<GetComplaintLstResult> ComplaintLstData {
            get { return __ComplaintLstData; }
            set { Set(() => ComplaintLstData, ref __ComplaintLstData, value); }
        }

        private ObservableCollection<GetComplaintFollowLstResult> __ComplaintFollowLstData;
        public ObservableCollection<GetComplaintFollowLstResult> ComplaintFollowLstData {
            get { return __ComplaintFollowLstData; }
            set { Set(() => ComplaintFollowLstData, ref __ComplaintFollowLstData, value); }
        }

        private ObservableCollection<GetComplaintUserLstResult> __ComplaintUserLstData;
        public ObservableCollection<GetComplaintUserLstResult> ComplaintUserLstData {
            get { return __ComplaintUserLstData; }
            set { Set(() => ComplaintUserLstData, ref __ComplaintUserLstData, value); }
        }

        private GetComplaintLstResult _AgentResult;
        public GetComplaintLstResult AgentResult {
            get {
                return _AgentResult;
            }
            set {
                Set(() => AgentResult, ref _AgentResult, value);
            }
        }

        private GetComplaintLstResult _GuestResult;
        public GetComplaintLstResult GuestResult {
            get {
                return _GuestResult;
            }
            set {
                Set(() => GuestResult, ref _GuestResult, value);
            }
        }
        private Option __selectedCompNo;
        public Option SelectedCompNo {
            get { return this.__selectedCompNo; }
            set {
                Set(() => SelectedCompNo, ref __selectedCompNo, value);
                SelectedComplainCompNo = value != null ? Convert.ToInt32(value.Key) : 0;
            }
        }
        //private ObservableCollection<GetComplaintLstResult> __CorpEventGuestLstData;
        //public ObservableCollection<GetComplaintLstResult> CorpEventGuestLstData {
        //    get { return __ComplaintLstData; }
        //    set { Set(() => ComplaintLstData, ref __ComplaintLstData, value); }
        //}

        private RollsMary.Base.ViewModel.UserControls.UcAgentViewModel _UcAgentVM;
        public RollsMary.Base.ViewModel.UserControls.UcAgentViewModel UcAgentVM {
            get {
                //Load when using control
                if (_UcAgentVM == null) {
                    _UcAgentVM = new RollsMary.Base.ViewModel.UserControls.UcAgentViewModel(this.FunctionCd);
                    _UcAgentVM.IncludeTerminate = "I";
                    _UcAgentVM.PropertyChanged += _UcAgentVM_PropertyChanged;
                }
                return _UcAgentVM;
            }
        }
        void _UcAgentVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "AgentData" && (string.IsNullOrEmpty(ComplaintResultData.wComplainantName) &&
                                                  string.IsNullOrEmpty(ComplaintResultData.wComplainantNickname) &&
                                                  string.IsNullOrEmpty(ComplaintResultData.wComplainantTitle))
                 ) {

                if (_UcAgentVM.AgentData != null) {
                    GetAgentAuthList_ByAgentCodeRp _rp = _repository.GetAgentAuthList_ByAgentCode(new GetAgentAuthList_ByAgentCodeRt() {
                        pAgentCode = _UcAgentVM.AgentData.wAgentCode_Old,
                        bLangCd = LoginInfo.wUsrSysLang,
                        bIp = LoginInfo.wCurrentIp
                    });
                    if (_rp != null && _rp.wRecordCount > 0 && _rp.wLst.Count() > 0) {
                        GetAgentAuthList_ByAgentCode_OtherResult _rtn = _rp.wLst.Where(q => q.wAuthIdentity.ToUpper() == "OWNER").FirstOrDefault();
                        if (_rp.wRecordCount > 0 && _rtn != null) {
                            ComplaintResultData.wComplainantName = _rtn.wCName;
                            ComplaintResultData.wComplainantNickname = _rtn.wNickName;
                            ComplaintResultData.wComplainantTitle = Lang.global_AuthIdentityOWNER;
                            ComplaintResultData.wComplainantTel = _rtn.wTel;
                        }
                    }
                }
            }
        }

        private ICommand __newFollowCmd;
        public ICommand NewFollowCmd {
            get {
                if (__newFollowCmd == null) {
                    __newFollowCmd = new RelayCommand(() => NewFollowDtl());
                }
                return __newFollowCmd;
            }
        }
        private ICommand __editGuestCmd;
        public ICommand EditGuestCmd {
            get {
                if (__editGuestCmd == null) {
                    __editGuestCmd = new RelayCommand<object>((param) => EditGuestDtl(param));
                }
                return __editGuestCmd;
            }
        }



        private void NewFollowDtl() {
            ModelBase _param = new ModelBase() { bData = new ComplaintFollowDtlView(), bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
            _param.bPageActionType = "ComplaintFollowDetail";
            _param.bData = ComplaintResultData;
            _param.bRowID = ComplaintRid;
            _param.bAgentCodeIn = ComplaintResultData.wAgentCodeIn;
            _param.bRefNo = RefNo;
            CreatePopup(typeof(ComplaintFollowDtlView), "", _param, true, ActionType.INSERT);
            LoadComplaintFollowData(ComplaintResultData.RowID);
        }
        private void EditGuestDtl(object pRecord) {
            ModelBase _param = new ModelBase() { bData = new ComplaintFollowDtlView(), bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd };
            _param.bRowID = ((GetComplaintFollowLstResult)pRecord).RowID;
            _param.bPageActionType = "EditComplaintFollowDetail";
            _param.bData = (GetComplaintFollowLstResult)pRecord;
            _param.bRefNo = RefNo;
            CreatePopup(typeof(ComplaintFollowDtlView), "", _param, true, ActionType.UPDATE);
            LoadComplaintFollowData(ComplaintResultData.RowID);
        }
        public ComplaintDtlViewModel(IOtherRepository pRepository) {
            _repository = pRepository;
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.COMPLAINTDTL;
            ModuleTitle = "COMPLAINTDTL";
            TitleName = Lang.typeCOMPLAINTDTL_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.SearchCommand, false);
            //Set_CommandEnable(CommandLst.ResetCommand, true);
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);
            //Set_CommandEnable(CommandLst.SaveCommand, true);
            IsEnable = true;
            IsEnable_Agent = true;
            UcAgentVM.wIsEnabled = true;
            IsVisDtlLst = Visibility.Collapsed;
            IsEnableTranDt = true;
            ComplaintResultData = new GetComplaintResult();
            IsVisAddMode = Visibility.Collapsed;
            SelectedComplaintStatus = "UNTREATED";


            //LoadComplaintUserData();
            ChannelLst = CRM.Share.Helper.Utils.GetLookupList("COMPLAINT_FROM");
            TypeLst = CRM.Share.Helper.Utils.GetLookupList("COMPLAINT_CATEGORY");
            //ReceivedDeptCdLst = ComplainDeptCdLst = new ObservableCollection<Option>(RollsMary.Share.Global.OptionLst.DepartmentLst.OptionsForRealDept);
            DepartmentLst = new ObservableCollection<Option>(RollsMary.Share.Global.OptionLst.DepartmentLst.OptionsForRealDeptWithCode);
            LoadStatus();
            LoadCompany();


            if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                if (ParamIn.bRowID > 0) {
                    LoadComplaint(ParamIn.bRowID);
                } else {
                    SelectedComplaintStatus = "UNTREATED";
                    SelectedStatus = 'A';
                }

            } else {
                if ((ParamIn.bData as GetComplaintLstResult) != null) {
                    ComplaintRid = (ParamIn.bData as GetComplaintLstResult).RowID;
                }
                SelectedStatus = 'A';
                ComplaintResultData.wContent = "";
                ComplaintResultData.wIntroduction = "";
                ComplaintResultData.wTranDt = DateTime.UtcNow.AddHours(8);
                ComplaintResultData.wComplainantNickname = "";


                SelectedComplaintStatus = "UNTREATED";
                IsVisCancelRemark = Visibility.Collapsed;
            }

            // Load Option Items
            LoadComplaintStatus();

            RefNo = ParamIn.bRefNo;
            UcAgentVM.IsPopup = false;
            UcAgentVM.IsShowAgentRemark = false;
            UcAgentVM.wAgentCodeMinWidth = 100;

            if (ComplainCompNoLst != null && ComplainCompNoLst.Count > 0 && SelectedComplainCompNo > 0) {
                SelectedCompNo = ComplainCompNoLst.Where(obj => obj.Key == SelectedComplainCompNo.ToString()).FirstOrDefault();
            }
            base.Preload();
        }

        private void LoadComplaint(long pRowID) {
            try {

                GetComplaintRt _rt = new GetComplaintRt() {
                    pRowID = pRowID,
                    bIp = LoginInfo.wCurrentIp
                };
                GetComplaintRp _u = _repository.GetComplaint(_rt);
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        GetComplaintResult[] _lst = _u.wLst;
                        ComplaintResultData = _lst.FirstOrDefault();

                        ComplaintRid = _lst.FirstOrDefault().RowID;

                        SelectedType = ComplaintResultData.wType;
                        SelectedChannel = ComplaintResultData.wChannel;
                        //SelectedReceivedBy = ComplaintResultData.wReceivedBy;
                        //SelectedStaff.RowID =UcUserVM_ReceivedBy.SetUsrData(ComplaintResultData.wReceivedBy);                    

                        if (!string.IsNullOrEmpty(ComplaintResultData.wReceivedDeptCd) && DepartmentLst.Where(q => q.Key == ComplaintResultData.wReceivedDeptCd).Any()) {
                            SelectedReceivedDepartment = DepartmentLst.Where(q => q.Key == ComplaintResultData.wReceivedDeptCd).FirstOrDefault();

                            if (ComplaintResultData.wReceivedBy > 0 && ReceivedStaffLst.Where(q => q.RowID == ComplaintResultData.wReceivedBy).Any()) {
                                SelectedReceivedStaff = ReceivedStaffLst.Where(q => q.RowID == ComplaintResultData.wReceivedBy).FirstOrDefault();
                            }
                        }



                        SelectedComplaintStatus = ComplaintResultData.wComplaintStatus;
                        //SelectedReceivedDeptCd = ComplaintResultData.wReceivedDeptCd;
                        //SelectedComplainBy = ComplaintResultData.wComplainBy;

                        //UcUserVM_ComplainBy.SetUsrData(ComplaintResultData.wComplainBy);
                        //SelectedComplainDeptCd = ComplaintResultData.wComplainDeptCd;

                        if (!string.IsNullOrEmpty(ComplaintResultData.wComplainDeptCd) && DepartmentLst.Where(q => q.Key == ComplaintResultData.wComplainDeptCd).Any()) {
                            SelectedComplainDepartment = DepartmentLst.Where(q => q.Key == ComplaintResultData.wComplainDeptCd).FirstOrDefault();

                            if (ComplaintResultData.wComplainBy > 0 && ComplainStaffLst.Where(q => q.RowID == ComplaintResultData.wComplainBy).Any()) {
                                SelectedComplainStaff = ComplainStaffLst.Where(q => q.RowID == ComplaintResultData.wComplainBy).FirstOrDefault();
                            }
                        }



                        SelectedComplainCompNo = ComplaintResultData.wComplainCompNo;

                        SelectedStatus = ComplaintResultData.wStatus;

                        IsEnableTranDt = false;
                        UcAgentVM.IsShowAgentRemark = false;
                        //UcAgentVM.wIsEnabled = false;
                        UcAgentVM.isVisbrdShareInt = Visibility.Collapsed;
                        UcAgentVM.IncludeTerminate = "Y";
                        UcAgentVM.wAgentCodeIn = ComplaintResultData.wAgentCodeIn;
                        UcAgentVM.IncludeTerminate = string.Empty;

                        IsVisCancelRemark = ComplaintResultData.wComplaintStatus == "CANCEL" ? Visibility.Visible : Visibility.Collapsed;
                        IsVisDtlLst = Visibility.Visible;
                        LoadComplaintFollowData(ComplaintResultData.RowID);

                        if (ComplaintResultData.RowID > 0) {
                            IsVisAddMode = Visibility.Visible;
                            TaskSheetLstRt.pRelatedRid = ComplaintResultData.RowID;
                            TaskSheetLstRt.pRelatedType = "eComplaint";
                        }

                    } else {
                        if (ComplaintLstData != null)
                            ComplaintLstData.Clear();
                        //ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }
        }
        #region Command

        //#region SaveCommand
        public override bool Before_SaveCommand() {
            if (!ValidateAutoComplete()) return false;
            if (string.IsNullOrEmpty(SelectedComplaintStatus)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wComplaintStatus)));
                return false;
            } else if (string.IsNullOrEmpty(UcAgentVM.wAgentCodeIn)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.mAgent)));
                return false;
            } else if (string.IsNullOrEmpty(ComplaintResultData.wComplainantName)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wComplainantName)));
                return false;
                //} else if (string.IsNullOrEmpty(ComplaintResultData.wComplainantNickname)) {
                //    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wComplainantNickname)));
                //    return false;
            } else if (string.IsNullOrEmpty(ComplaintResultData.wComplainantTitle)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wComplainantTitle)));
                return false;
            } else if (string.IsNullOrEmpty(ComplaintResultData.wComplainantTel)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wTel)));
                return false;
            } else if (string.IsNullOrEmpty(SelectedType)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.global_txtTypeCode)));
                return false;
            } else if (string.IsNullOrEmpty(SelectedChannel)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wChannel)));
                return false;
            }
            //else if (UcUserVM_ReceivedBy.UsrData == null ||  UcUserVM_ReceivedBy.UsrData.RowID <= 0) {
            //    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wReceivedBy)));
            //    return false;
            //} 
            //else if (UcUserVM_ComplainBy.UsrData == null || UcUserVM_ComplainBy.UsrData.RowID <= 0) {
            //    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wComplainBy)));
            //    return false;
            //} 

            /******/
            //else if (UcUserVM_ComplainBy.UsrData != null && UcUserVM_ReceivedBy.UsrData != null && UcUserVM_ComplainBy.UsrData.RowID == UcUserVM_ReceivedBy.UsrData.RowID) {
            //    ShowMessage(DialogType.Caution, Lang.txtNotAllowSameComplainByAndReceivedBy);
            //      return false;
            //    }

            //else if (SelectedComplainCompNo <= 0) {
            //    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wComplainCompNo)));
            //    return false;
            //} 
            //else if (string.IsNullOrEmpty(SelectedReceivedDeptCd)) {
            //    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wReceivedDeptCd)));
            //    return false;
            //} 
            //else if (string.IsNullOrEmpty(SelectedComplainDeptCd)) {
            //    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wComplainDeptCd)));
            //    return false;
            //} 
            else if (string.IsNullOrEmpty(ComplaintResultData.wReceivedLocation)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wReceivedLocation)));
                return false;
            } else if (string.IsNullOrEmpty(ComplaintResultData.wComplainLocation)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wComplainLocation)));
                return false;
            } else if (string.IsNullOrWhiteSpace(ComplaintResultData.wIntroduction)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wIntro));
                return false;
            } else if (ComplaintResultData.wTranDt == DateTime.MinValue) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.txtDateAndTime));
                return false;
            }
            return base.Before_SaveCommand();
        }
        private bool ValidateAutoComplete() {
            //接收部門
            Provider.DepartmentSuggestionProvider _departLst = new Provider.DepartmentSuggestionProvider();
            if (SelectedReceivedDepartment == null) {
                if (!string.IsNullOrWhiteSpace(ReceivedDepName) && _departLst.ReceivedDeptCdLst != null) {
                    if (_departLst.ReceivedDeptCdLst.Where(obj => obj.Title == ReceivedDepName).ToList().Count == 0) {
                        ReceivedDepName = string.Empty;
                        ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.wReceivedDeptCd)));
                        return false;
                    } else {
                        SelectedReceivedDepartment = _departLst.ReceivedDeptCdLst.Where(dl => dl.Title == ReceivedDepName).FirstOrDefault();
                    }
                } else if (!string.IsNullOrWhiteSpace(ReceivedDepName) && (_departLst.ReceivedDeptCdLst == null)) {
                    ReceivedDepName = string.Empty;
                    ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.wReceivedDeptCd)));
                    return false;
                }
            }
            //投訴部門
            if (SelectedComplainDepartment == null) {
                if (!string.IsNullOrWhiteSpace(ComplainDepName) && _departLst.ReceivedDeptCdLst != null) {
                    if (_departLst.ReceivedDeptCdLst.Where(obj => obj.Title == ComplainDepName).ToList().Count == 0) {
                        ComplainDepName = string.Empty;
                        ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.wComplainDeptCd)));
                        return false;
                    } else {
                        SelectedComplainDepartment = _departLst.ReceivedDeptCdLst.Where(dl => dl.Title == ComplainDepName).FirstOrDefault();
                    }
                } else if (!string.IsNullOrWhiteSpace(ComplainDepName) && (_departLst.ReceivedDeptCdLst == null)) {
                    ComplainDepName = string.Empty;
                    ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.wComplainDeptCd)));
                    return false;
                }
            }
            //投訴場館
            if (SelectedCompNo == null) {
                if (!string.IsNullOrWhiteSpace(CompNoName) && ComplainCompNoLst != null && ComplainCompNoLst.Count > 0) {
                    if (ComplainCompNoLst.Where(obj => obj.Title == CompNoName).ToList().Count == 0) {
                        CompNoName = string.Empty;
                        ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.wComplainCompNo)));
                        return false;
                    } else {
                        SelectedCompNo = ComplainCompNoLst.Where(dl => dl.Title == CompNoName).FirstOrDefault();
                    }
                } else if (!string.IsNullOrWhiteSpace(CompNoName) && (ComplainCompNoLst == null || ComplainCompNoLst.Count == 0)) {
                    CompNoName = string.Empty;
                    ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputError, string.Concat(Lang.wComplainCompNo)));
                    return false;
                }
            }
            return true;
        }
        public override void Run_SaveCommand() {
            try {
                bool isNoError = SaveResults();
                if (isNoError) {
                    if (ParamIn.bActionType == ActionType.INSERT) {
                        ParamIn.bActionType = ActionType.UPDATE;
                        LoadComplaintStatus();
                        //IsEnable_AddAgent = true;
                        //IsEnable_AddGuest = true;
                        IsVisDtlLst = Visibility.Visible;
                    } else {
                        Run_CloseCommand();
                    }
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Corp Event Agent Detail", ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }
            base.Run_SaveCommand();
        }


        private bool SaveResults() {
            try {
                ComplaintResultData.RowID = ComplaintRid;
                ComplaintResultData.wAgentCodeIn = UcAgentVM.wAgentCodeIn;
                ComplaintResultData.wComplaintStatus = SelectedComplaintStatus;
                ComplaintResultData.wType = SelectedType;
                ComplaintResultData.wChannel = SelectedChannel;
                ComplaintResultData.wReceivedDeptCd = SelectedReceivedDepartment != null ? SelectedReceivedDepartment.Key : "";
                ComplaintResultData.wReceivedBy = SelectedReceivedStaff != null ? SelectedReceivedStaff.RowID : 0;
                ComplaintResultData.wComplainBy = SelectedComplainStaff != null ? SelectedComplainStaff.RowID : 0;
                ComplaintResultData.wComplainDeptCd = SelectedComplainDepartment != null ? SelectedComplainDepartment.Key : "";
                ComplaintResultData.wComplainCompNo = SelectedComplainCompNo;
                ComplaintResultData.wStatus = SelectedStatus;
                ComplaintResultData.wUpdBy = (long)LoginInfo.wUserRid;

                SetComplaintRt _rt = new SetComplaintRt();
                GetComplaintResult[] _lst = new GetComplaintResult[1];
                _lst[0] = ComplaintResultData;
                _rt.bIp = LoginInfo.wCurrentIp;
                _rt.pLst = _lst;
                SetComplaintRp _rp = _repository.SetComplaint(_rt, ParamIn.bActionType);
                if (!_rp.msg.Equals("OK")) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Complaint Details", ParamIn.bActionType.ToString(), _rp.msg));
                    return false;
                } else {
                    if (_rp != null && _rp.wLst.Count() > 0) {
                        ComplaintResultData.RowID = _rp.wLst.FirstOrDefault().RowID;

                        if (ParamIn.bActionType == ActionType.INSERT)
                            LoadComplaint(_rp.wLst.FirstOrDefault().RowID);

                    }
                    ShowMessage(DialogType.Information, Lang.Msg_SaveSuccess);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Complaint Details", ParamIn.bActionType.ToString(), ex.Message));
                return false;
            }
            return true;
        }
        #endregion

        private async void LoadComplaintFollowData(long pComplaintRid) {
            try {
                if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                    if ((pComplaintRid > 0)) {
                        GetComplaintFollowLstRt _rt = new GetComplaintFollowLstRt() {
                            pComplaintRid = pComplaintRid,
                            pStatus = ' ',
                            pLangCd = LoginInfo.wUsrSysLang,
                            pPageSize = 99999,
                            pPageNum = 1,
                            bIp = LoginInfo.wCurrentIp
                        };
                        GetComplaintFollowLstRp _u = await _repository.GetComplaintFollowLstAsync(_rt);
                        if (_u.msg == "OK") {
                            if (_u.wRecordCount > 0) {
                                GetComplaintFollowLstResult[] _lst = _u.wLst;
                                ComplaintFollowLstData = new ObservableCollection<GetComplaintFollowLstResult>(_lst);
                            } else {
                                if (ComplaintFollowLstData != null)
                                    ComplaintFollowLstData.Clear();
                                //ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                            }
                        } else {
                            ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                        }
                    }
                }

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }
        }

        private void LoadStatus() {
            //IsBusy = true;
            try {

                ObservableCollection<Option> statusList = new ObservableCollection<Option>();
                if (SysInfo.mCRMDBLookup != null && SysInfo.mCRMDBLookup.Count > 0) {
                    foreach (mCRMLookupModel result in SysInfo.mCRMDBLookup.Where(obj => obj.wType == "COMMON_STATUS").ToList())
                        statusList.Add(new Option { Title = result.wTitle, Key = result.wCode.ToString() });
                }
                StatusLst = statusList;

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                //IsBusy = false;
            }
        }

        private void LoadComplaintStatus() {
            IsBusy = true;
            try {
                string _scopeType = "STATE";
                string _processType = "OTHER_COMPLAINT";

                ObservableCollection<Option> _lst = new ObservableCollection<Option>();
                GetProcessLstRp _rp = _repository.GetProcessLst(new GetProcessLstRt() { pScopeType = _scopeType, pProcessType = _processType, bIp = LoginInfo.wCurrentIp });

                // add current status
                //_lst.Add(new Option { Title = RollsMary.Share.Utils.GetLangByKey(_processType + "_" + SelectedComplaintStatus), Key = SelectedComplaintStatus });
                _lst.Add(new Option { Title = SysInfo.mCRMDBLookup.Where(x => x.wType.Equals(_processType) && x.wCode.Equals(SelectedComplaintStatus)).FirstOrDefault().wTitle, Key = SelectedComplaintStatus });

                if (ParamIn.bActionType == ActionType.UPDATE) {
                    if (_rp != null && _rp.wLst.Count() > 0) {
                        foreach (GetProcessLst_OtherResult result in _rp.wLst.Where(q => q.wPreviousStepValue == SelectedComplaintStatus).ToList())
                            //_lst.Add(new Option { Title = RollsMary.Share.Utils.GetLangByKey(_processType + "_" + result.wCurrectStepValue), Key = result.wCurrectStepValue });
                            _lst.Add(new Option { Title = SysInfo.mCRMDBLookup.Where(x => x.wType.Equals(_processType) && x.wCode.Equals(result.wCurrectStepValue)).FirstOrDefault().wTitle, Key = result.wCurrectStepValue });
                    }
                }
                ComplaintStatusLst = _lst;

                if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                    SelectedComplaintStatus = ComplaintResultData.wComplaintStatus;
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void LoadCompany() {
            ObservableCollection<Option> strList = new ObservableCollection<Option>();
            strList.Add(new Option { Title = string.Empty, Key = "" });
            if (SysInfo.UcCompany != null && SysInfo.UcCompany.Count > 0) {
                foreach (UcCompanyModel result in SysInfo.UcCompany.ToList())
                    if (result.wCageCodeIn != null) {
                        if (LoginInfo.wUsrSysLang.ToLower().Equals("en-gb")) {
                            strList.Add(new Option { Title = result.wEName, Key = result.wCompNo.ToString() });
                        } else {
                            strList.Add(new Option { Title = result.wCName, Key = result.wCompNo.ToString() });
                        }
                    }
            }
            ComplainCompNoLst = strList;

        }

    }

}
