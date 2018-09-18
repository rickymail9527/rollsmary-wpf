
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using RollsMary.VIP.Model;
using RollsMary.VIP.Service;
using RollsMary.VIP.VIPService;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;
using System.Windows.Input;

namespace RollsMary.VIP.ViewModel.PopUp {
    public class VIPRealTimeWorkPopUpViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {


            _UcAgentVM.Cleanup();
            _UcStaffVM.Cleanup();



            base.Cleanup();

            /*****一定要加***********************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<VIPServicePopUpViewModel>(TypeKey);
            /************************************************/
        }

        private IVIPRepository __repository;

        public VIPRealTimeWorkPopUpViewModel(IVIPRepository pRepository) {
            __repository = pRepository;
        }

        public override void Set_ViewModel() {


            FunctionCd = ViewModelCode.VIPREALTIMEWORKPOP;
            ModuleTitle = Lang.typeVIPREALTIMEWORKPOP_Core;
            TitleName = Lang.typeVIPREALTIMEWORKPOP_Core;



            base.Set_ViewModel();
        }


        #region "get set properties"

        private GetVIPRealTimeWorkRecordListResult _VIPServiceData;
        public GetVIPRealTimeWorkRecordListResult VIPServiceData {
            get {
                if (_VIPServiceData == null) {
                    _VIPServiceData = new GetVIPRealTimeWorkRecordListResult();
                    _VIPServiceData.PropertyChanged += __VIPServiceData_PropertyChanged;
                }
                return _VIPServiceData;
            }
            set {
                Set(() => VIPServiceData, ref _VIPServiceData, value);
                //_VIPServiceData.PropertyChanged -= __VIPServiceData_PropertyChanged;
                //_VIPServiceData.PropertyChanged += __VIPServiceData_PropertyChanged;

                VIPServiceData.PropertyChanged -= __VIPServiceData_PropertyChanged;
                VIPServiceData.PropertyChanged += __VIPServiceData_PropertyChanged;

            }
        }

        private ObservableCollection<mLookupModel> _WorkTypeOptLst;
        public ObservableCollection<mLookupModel> WorkTypeOptLst {
            get {

                return _WorkTypeOptLst;
            }
            set { Set(() => WorkTypeOptLst, ref _WorkTypeOptLst, value); }
        }

        private ObservableCollection<mLookupModel> _SubWorkTypeOptLst;
        public ObservableCollection<mLookupModel> SubWorkTypeOptLst {
            get {

                return _SubWorkTypeOptLst;
            }
            set { Set(() => SubWorkTypeOptLst, ref _SubWorkTypeOptLst, value); }
        }


        private ObservableCollection<mLookupModel> _LocationTypeLst;
        public ObservableCollection<mLookupModel> LocationTypeLst {
            get {

                return _LocationTypeLst;
            }
            set { Set(() => LocationTypeLst, ref _LocationTypeLst, value); }
        }



        private DataList<GetVIPServiceStaffResult> _GetVIPServiceStaffLst;
        public DataList<GetVIPServiceStaffResult> GetVIPServiceStaffLst {
            get {
                if (_GetVIPServiceStaffLst == null)
                    _GetVIPServiceStaffLst = new DataList<GetVIPServiceStaffResult>();
                return _GetVIPServiceStaffLst;
            }
            set { Set(() => GetVIPServiceStaffLst, ref _GetVIPServiceStaffLst, value); }
        }






        private UcAgentViewModel _UcAgentVM;
        public UcAgentViewModel UcAgentVM {
            get {
                //Load when using control
                if (_UcAgentVM == null) {
                    _UcAgentVM = new UcAgentViewModel(this.FunctionCd);
                    _UcAgentVM.VisAgentCodeText = Visibility.Collapsed;
                    _UcAgentVM.isVisRating = System.Windows.Visibility.Collapsed;

                    _UcAgentVM.PropertyChanged += __ucAgentVM_PropertyChanged;
                }
                return _UcAgentVM;
            }
        }


        private UcStaffViewModel _UcStaffVM;
        public UcStaffViewModel UcStaffVM {
            get {
                if (_UcStaffVM == null) {
                    _UcStaffVM = new UcStaffViewModel();
                    // _UcStaffVM.PropertyChanged += _UcStaffVM_PropertyChanged;
                }
                return _UcStaffVM;
            }
            set {
                Set(() => UcStaffVM, ref _UcStaffVM, value);
            }
        }







        private ICommand _RemoveUserCommand;
        public ICommand RemoveUserCommand {
            get {
                if (_RemoveUserCommand == null) {
                    _RemoveUserCommand = new RelayCommand<GetVIPServiceStaffResult>((param) => RemoveUserCommandAction(param));
                }
                return _RemoveUserCommand;
            }
        }




        private ICommand __AddUsrCommand;
        public ICommand AddUsrCommand {
            get {
                if (__AddUsrCommand == null) {
                    __AddUsrCommand = new RelayCommand<object>((param) => AddUsrCommandAction());
                }
                return __AddUsrCommand;
            }
        }



        private ICommand __CancelCommand;
        public ICommand CancelCommand {
            get {
                if (__CancelCommand == null) {
                    __CancelCommand = new RelayCommand<object>((param) => OnCancel());
                }
                return __CancelCommand;
            }
        }

        private ICommand __ConfirmCommand;
        public ICommand ConfirmCommand {
            get {
                if (__ConfirmCommand == null) {
                    __ConfirmCommand = new RelayCommand<object>((param) => OnConfirm());
                }
                return __ConfirmCommand;
            }
        }



        private UcDateViewModel __UcDateVM = null;
        public UcDateViewModel UcDateVM {
            get {
                if (__UcDateVM == null) {
                    __UcDateVM = new UcDateViewModel();
                    __UcDateVM.IsShowDate = true;
                    __UcDateVM.IsShowTime = true;
                    __UcDateVM.IsShowYear = false;
                    __UcDateVM.IsShowYearMth = false;
                    __UcDateVM.IsShowDateText = false;
                    __UcDateVM.wDate = DateTime.Now;
                    __UcDateVM.wTime = DateTime.Now;
                }

                return __UcDateVM;
            }
        }


        private bool _IsFrmLocComp = false;
        public bool IsFrmLocComp {
            get {

                return _IsFrmLocComp;
            }
            set { Set(() => IsFrmLocComp, ref _IsFrmLocComp, value); }
        }

        private bool _IsToLocComp = false;
        public bool IsToLocComp {
            get {

                return _IsToLocComp;
            }
            set { Set(() => IsToLocComp, ref _IsToLocComp, value); }
        }

        private string _wTeamName;
        public string wTeamName {
            get {

                return _wTeamName;
            }
            set { Set(() => wTeamName, ref _wTeamName, value); }
        }

        private string _wInputUsrId;
        public string wInputUsrId {
            get {

                return _wInputUsrId;
            }
            set { Set(() => wInputUsrId, ref _wInputUsrId, value); }
        }

        private string _wUsrId;
        public string wUsrId {
            get {

                return _wUsrId;
            }
            set { Set(() => wUsrId, ref _wUsrId, value); }
        }

        private string _wStaffName;
        public string wStaffName {
            get {

                return _wStaffName;
            }
            set { Set(() => wStaffName, ref _wStaffName, value); }
        }

        private string _wNonLocationType;
        public string wNonLocationType {
            get {

                return _wNonLocationType;
            }
            set {
                Set(() => wNonLocationType, ref _wNonLocationType, value);
                SetNonJobLocationType();

            }
        }

        private int _wNonLocationCompNo;
        public int wNonLocationCompNo {
            get {

                return _wNonLocationCompNo;
            }
            set {
                Set(() => wNonLocationCompNo, ref _wNonLocationCompNo, value);
            }
        }

        private string _wNonLocationName;
        public string wNonLocationName {
            get {

                return _wNonLocationName;
            }
            set { Set(() => wNonLocationName, ref _wNonLocationName, value); }
        }

        private bool _IsNonLocComp = false;
        public bool IsNonLocComp {
            get {

                return _IsNonLocComp;
            }
            set { Set(() => IsNonLocComp, ref _IsNonLocComp, value); }
        }


        private bool _IsNonJob = false;
        public bool IsNonJob {
            get {

                return _IsNonJob;
            }
            set { Set(() => IsNonJob, ref _IsNonJob, value); }
        }

        private bool _IsJob = false;
        public bool IsJob {
            get {

                return _IsJob;
            }
            set { Set(() => IsJob, ref _IsJob, value); }
        }

        private UcStaffViewModel _UcStaffVMManager;
        public UcStaffViewModel UcStaffVMManager {
            get {
                if (_UcStaffVMManager == null) {
                    _UcStaffVMManager = new UcStaffViewModel();
                    _UcStaffVMManager.VisStaffTextV2 = Visibility.Collapsed;
                    _UcStaffVMManager.isVisCNameV2 = Visibility.Collapsed;
                    _UcStaffVMManager.PropertyChanged += _UcStaffVMManager_PropertyChanged;
                }
                return _UcStaffVMManager;
            }
            set {
                Set(() => UcStaffVMManager, ref _UcStaffVMManager, value);
            }
        }

        #endregion


        public override void Preload() {
            InitControl();

            if (ParamIn.bActionType == ActionType.INSERT) {

                ModuleTitle = Lang.typeVIPSERVICEPOP_Add;
                TitleName = Lang.typeVIPSERVICEPOP_Add;

                if (ParamIn.bData != null) {

                    GetVIPRealTimeWorkHdrModel listdata = (GetVIPRealTimeWorkHdrModel)(ParamIn.bData);
                    UcStaffVMManager.OnGetStaffCommand(listdata.wUsrId);
                    UcStaffVMManager.wIsEnabled = false;

                    VIPServiceData.RowID = 0;
                    VIPServiceData.wVIPRealTimeWorkRid = listdata.RowId;

                }



            } else {
                GetVIPRealTimeWorkRecordListResult listdata = (GetVIPRealTimeWorkRecordListResult)(ParamIn.bData);

                if (listdata.wType == "BREAK")
                    GetSubWorkTypeOptLst("BREAK_TYPE");
                else if (listdata.wType == "NONAGENTJOB")
                    GetSubWorkTypeOptLst("NON_JOB_TYPE");

                VIPServiceData = listdata;
                UcDateVM.wDate = listdata.wRecordDatetime;
                UcDateVM.wTime = listdata.wRecordDatetime;

                UcStaffVMManager.OnGetStaffCommand(listdata.wUpdUsrEmpNo);
                UcStaffVMManager.wIsEnabled = false;


                if (listdata.wType == "BREAK" || listdata.wType == "NONAGENTJOB") {
                    IsNonLocComp = (VIPServiceData.wLocationType == "COMPNO");
                    IsNonJob = true;
                    IsJob = false;
                } else {
                    IsFrmLocComp = (VIPServiceData.wLocationType == "COMPNO");
                    IsToLocComp = (VIPServiceData.wToLocationType == "COMPNO");
                    IsNonJob = false;
                    IsJob = true;
                }

                LoadStaffData();
            }

            base.Preload();
        }

        public void InitControl() {

            WorkTypeOptLst = new ObservableCollection<mLookupModel>(SysInfo.mLookup.Where(x => x.wType == "WORK_TYPE").OrderBy(q => q.wSeqNo));
            LocationTypeLst = new ObservableCollection<mLookupModel>(SysInfo.mLookup.Where(x => x.wType == "LOCATIONTYPE").OrderBy(q => q.wSeqNo));
        }



        private void __ucAgentVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "wAgentCodeIn") {
                if (!string.IsNullOrEmpty(_UcAgentVM.wAgentCodeIn)) {

                    VIPServiceData.wAgentCodeIn = _UcAgentVM.wAgentCodeIn;
                }
            }

        }

        private void GetSubWorkTypeOptLst(string pType) {

            SubWorkTypeOptLst = new ObservableCollection<mLookupModel>(SysInfo.mLookup.Where(x => x.wType == pType).OrderBy(q => q.wSeqNo));
        }

        private void __VIPServiceData_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {

            if (e.PropertyName == "wType") {

                VIPServiceData.wWorkType = "";

                SubWorkTypeOptLst = new ObservableCollection<mLookupModel>();

                if (VIPServiceData.wType == "BREAK") {

                    //SubWorkTypeOptLst = new ObservableCollection<mLookupModel>(SysInfo.mLookup.Where(x => x.wType == "BREAK_TYPE").OrderBy(q => q.wSeqNo));
                    GetSubWorkTypeOptLst("BREAK_TYPE");
                    VIPServiceData.wWorkType = SubWorkTypeOptLst.Select(x => x.wCode).FirstOrDefault();
                    IsNonJob = true;
                    IsJob = false;

                } else if (VIPServiceData.wType == "NONAGENTJOB") {

                    //SubWorkTypeOptLst = new ObservableCollection<mLookupModel>(SysInfo.mLookup.Where(x => x.wType == "NON_JOB_TYPE").OrderBy(q => q.wSeqNo));
                    GetSubWorkTypeOptLst("NON_JOB_TYPE");
                    VIPServiceData.wWorkType = SubWorkTypeOptLst.Select(x => x.wCode).FirstOrDefault();

                    IsNonJob = true;
                    IsJob = false;

                } else {

                    IsNonJob = false;
                    IsJob = true;
                }

                ResetLocationType();
            }

            if (e.PropertyName == "wLocationType") {
                if (VIPServiceData.wLocationType == "COMPNO") {
                    VIPServiceData.wLocationCompNo = LoginInfo.wCompNo;
                    IsFrmLocComp = true;
                } else {

                    IsFrmLocComp = false;
                    VIPServiceData.wLocationCompNo = 0;
                    VIPServiceData.wLocationName = "";
                }

            }

            if (e.PropertyName == "wToLocationType") {
                if (VIPServiceData.wToLocationType == "COMPNO") {
                    VIPServiceData.wToLocationCompNo = LoginInfo.wCompNo;
                    IsToLocComp = true;
                } else {

                    IsToLocComp = false;
                    VIPServiceData.wToLocationCompNo = 0;
                    VIPServiceData.wToLocationName = "";
                }

            }



        }





        private void _UcStaffVMManager_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {

            if (e.PropertyName == "UsrData") {
                wUsrId = UcStaffVMManager.UsrData.wUsrId;
                wStaffName = UcStaffVMManager.UsrData.wCName;
                wTeamName = UcStaffVMManager.UsrData.wTeamName;
            }

        }




        private async void LoadStaffData() {

            try {
                IsBusy = true;

                GetVIPServiceStaffRt _rt = new GetVIPServiceStaffRt() {
                    pTableRID = VIPServiceData.wVIPRealTimeWorkRid,
                    pTableName = "eVIPRealTimeWorkDtl"

                };


                GetVIPServiceStaffRp _rp = await __repository.GetVIPServiceStaffAsync(_rt);
                if (_rp.msg == "OK") {
                    if (_rp.wRecordCount > 0) {

                        GetVIPServiceStaffLst = new DataList<GetVIPServiceStaffResult>(_rp.wLst);

                    } else {
                        GetVIPServiceStaffLst = new DataList<GetVIPServiceStaffResult>();
                    }

                }

                GetVIPServiceStaffListRt _agentRt = new GetVIPServiceStaffListRt {
                    pTableRowId = VIPServiceData.RowID,
                    pTableName = "eVIPRealTimeWorkDtl"
                };
                GetVIPServiceAgentListRp _rpAgent = await __repository.GetVIPServiceAgentListAsync(_agentRt);
                if (_rpAgent.msg == "OK") {
                    if (_rpAgent.wRecordCount > 0) {

                        // GetVIPServiceAgentLst = new DataList<GetVIPServiceAgentListResult>(_rpAgent.wLst);
                        UcAgentVM.wAgentCodeIn = _rpAgent.wLst.FirstOrDefault().wAgentCodeIn;
                    }

                }


            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }

        }






        private void RemoveUserCommandAction(GetVIPServiceStaffResult pRecord) {
            try {
                GetVIPServiceStaffLst.Remove(pRecord);
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, ex.Message);
            }
        }


        //private void RemoveAgentCommandAction(GetVIPServiceAgentListResult pRecord) {
        //    try {
        //        GetVIPServiceAgentLst.Remove(pRecord);
        //    } catch (Exception ex) {
        //        ShowMessage(DialogType.Error, ex.Message);
        //    }
        //}




        private void AddUsrCommandAction() {
            if (UcStaffVM.UsrData != null && !GetVIPServiceStaffLst.Where(x => x.wUsrRID == UcStaffVM.UsrData.RowID).Any()) {
                GetVIPServiceStaffLst.Add(new GetVIPServiceStaffResult() {
                    RowID = 0,
                    wUsrRID = UcStaffVM.UsrData.RowID,
                    wUsrId = UcStaffVM.UsrData.wUsrId,
                    wTableRid = VIPServiceData.RowID,
                    wCName = UcStaffVM.UsrData.wCName,
                    wTableName = "eVIPRealTimeWorkDtl",
                    wTitle = UcStaffVM.UsrData.wTitle

                });
            }

            UcStaffVM.Reset();
        }



        private void OnCancel() {

            PopupClose(false);
        }

        private void OnConfirm() {

            Check_ActionCodeProcess("UPDATE", new ModelBase() {
                bActionType = ActionType.UPDATE
            }, ViewModelCode.VIPSERVICEPOP);

        }

        private void ResetLocationType() {
            if (IsJob) {
                wNonLocationCompNo = 0;
                wNonLocationName = "";
                wNonLocationType = "";
            } else {
                VIPServiceData.wLocationCompNo = 0;
                VIPServiceData.wLocationName = "";
                VIPServiceData.wLocationType = "";
                VIPServiceData.wToLocationCompNo = 0;
                VIPServiceData.wToLocationName = "";
                VIPServiceData.wToLocationType = "";

            }

        }

        private void SetNonJobLocationType() {

            if (wNonLocationType == "COMPNO") {
                wNonLocationCompNo = LoginInfo.wCompNo;
                IsNonLocComp = true;
            } else {

                IsNonLocComp = false;
                wNonLocationCompNo = 0;
                //wNonLocationName = "";
            }
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {

            SaveData();

        }



        private async void SaveData() {
            //   IsBusy = true;
            try {
                //if (string.IsNullOrEmpty(UcAgentVM.wAgentCodeIn)) {

                //    return;
                //}

                if (GetVIPServiceStaffLst.Count() == 0) {
                    ShowMessage(DialogType.Caution, Lang.global_msgInfoInputMissing + " - " + Lang.txtStaff);
                    return;
                }

                if (UcAgentVM.AgentData == null) {
                    ShowMessage(DialogType.Caution, Lang.global_msgInfoInputMissing + " - " + Lang.global_txtAgent);
                    return;

                }

                //VIPServiceData.wUpdBy = UpdateUserRid ?? 0;


                List<VIPRealTimeWorkRecordHdrModel> HdrData = new List<VIPRealTimeWorkRecordHdrModel>();
                HdrData.Add(new VIPRealTimeWorkRecordHdrModel {
                    RowID = VIPServiceData.wVIPRealTimeWorkRid,
                    wCurDateTime = VIPServiceData.wRecordDatetime,
                    wIsAPI = 'N',
                    wLatitude = 0,
                    wLongitude = 0,
                    wPublicIP = "",
                    wUpdBy = UpdateUserRid ?? 0,
                    wUpdDt = DateTime.Now,
                    wUsrRid = UcStaffVMManager.wRowId



                });

                List<GetVIPRealTimeWorkRecordListResult> DtlData = new List<GetVIPRealTimeWorkRecordListResult>();
                VIPServiceData.wUsrRid = UcStaffVMManager.wRowId;
                VIPServiceData.wUpdUsrId = UpdateUserRid ?? 0;
                VIPServiceData.wUpdDt = DateTime.Now;
                VIPServiceData.wRecordDatetime = UcDateVM.wDateTime ?? DateTime.Now;

                DtlData.Add(VIPServiceData);

                if (IsNonJob) {
                    DtlData.FirstOrDefault().wLocationType = wNonLocationType;
                    DtlData.FirstOrDefault().wLocationName = wNonLocationName;
                    DtlData.FirstOrDefault().wLocationCompNo = wNonLocationCompNo;

                }

                List<GetVIPServiceAgentListResult> AgentData = new List<GetVIPServiceAgentListResult>();
                AgentData.Add(new GetVIPServiceAgentListResult() {
                    RowID = 0,
                    wTableRid = VIPServiceData.RowID,
                    wTableName = "eVIPRealTimeWorkDtl",
                    wAgentCName = UcAgentVM.AgentData.wCName,
                    wAgentCodeIn = UcAgentVM.AgentData.wAgentCodeIn,
                    wAgentCode = UcAgentVM.AgentData.wAgentCode,
                    wAgentCode_Display = UcAgentVM.AgentData.wAgentCode_Display,
                    wAgentCode_Old = UcAgentVM.AgentData.wAgentCode_Old


                });


                SUNVIP_SetVIPRealTimeWorkRecordRt _rt = new SUNVIP_SetVIPRealTimeWorkRecordRt {
                    GetVIPServiceData = HdrData.ToArray(),
                    GetVIPServiceDtlData = DtlData.ToArray(),
                    StaffData = GetVIPServiceStaffLst.ToArray(),
                    AgentData = AgentData.ToArray(),
                    pActionType = ParamIn.bActionType == ActionType.INSERT ? 'I' : 'U'

                };

                SUNVIP_SetVIPRealTimeWorkRecordRp _rp = await __repository.SUNVIP_SetVIPRealTimeWorkRecordAsync(_rt);

                if (_rp.msg == "OK") {
                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                    base.Run_CloseCommand(true);
                } else {

                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);


                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }

            //finally {
            //    IsBusy = false;
            //}
        }





    }
}
