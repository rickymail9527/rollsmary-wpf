using GalaSoft.MvvmLight.Command;
using GalaSoft.MvvmLight.Messaging;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using RollsMary.VIP.Model;
using RollsMary.VIP.Service;
using RollsMary.VIP.View.PopUp;
using RollsMary.VIP.VIPService;
using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.Linq;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;

namespace RollsMary.VIP.ViewModel {
    public class VIPRealTimeWorkListViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm

            UcDateTimePeriodVM.Cleanup();
            UcStaffVM.Cleanup();

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<VIPRealTimeWorkListViewModel>(TypeKey);
            //  GalaSoft.MvvmLight.Messaging.Messenger.Default.Unregister<ChartDisplayModelMessage>(this, OnCreatePageFromChart);
        }



        #region "private properties"
        private IVIPRepository __repository;

        public RelayCommand ShowFilterCommand { get; private set; }

        #endregion "private properties"

        public VIPRealTimeWorkListViewModel(IVIPRepository pRepository) {
            __repository = pRepository;
            ShowFilterCommand = new RelayCommand(ShowFilter);
        }


        private RelayCommand<object> __SortingCommand;

        public RelayCommand<object> SortingCommand {
            get {
                if (__SortingCommand == null) {
                    __SortingCommand = new RelayCommand<object>((param) => OnSetSortingCommand(param));
                }
                return __SortingCommand;
            }
        }


        private bool __IsShowFilter = true;
        public bool IsShowFilter {
            get { return __IsShowFilter; }
            set {
                Set(() => IsShowFilter, ref __IsShowFilter, value);
            }
        }

        private WorkSortingList __SortingLst;
        public WorkSortingList SortingLst {
            get {
                if (__SortingLst == null)
                    __SortingLst = new WorkSortingList();
                return __SortingLst;
            }
            set {
                Set(() => SortingLst, ref __SortingLst, value);
            }
        }

        private List<Option> _TeamLst = new List<Option>();
        public List<Option> TeamLst {
            get {
                return _TeamLst;
            }
            set { Set(() => TeamLst, ref _TeamLst, value); }
        }



        private List<Option> _TeamFollowStaff = new List<Option>();
        public List<Option> TeamFollowStaff {
            get {
                return _TeamFollowStaff;
            }
            set { Set(() => TeamFollowStaff, ref _TeamFollowStaff, value); }
        }

        private bool _IsShowAllLog = false;
        public bool IsShowAllLog {
            get {
                return _IsShowAllLog;
            }
            set { Set(() => IsShowAllLog, ref _IsShowAllLog, value); }
        }



        private long? _wStaffId = 0;
        public long? wStaffId { get { return _wStaffId; } set { Set(() => wStaffId, ref _wStaffId, value); } }

        private long? _wTeamId = 0;
        public long? wTeamId {
            get { return _wTeamId; }
            set {
                Set(() => wTeamId, ref _wTeamId, value);
                SetFilterUsr(wTeamId ?? 0);

            }
        }

        private string _wTouchStatus = "";
        public string wTouchStatus { get { return _wTouchStatus; } set { Set(() => wTouchStatus, ref _wTouchStatus, value); } }

        private UcDateTimePeriodViewModel _UcDateTimePeriodVM;
        public UcDateTimePeriodViewModel UcDateTimePeriodVM {
            get {
                if (_UcDateTimePeriodVM == null) {

                    _UcDateTimePeriodVM = new UcDateTimePeriodViewModel();
                    _UcDateTimePeriodVM.IsShowTime = false;
                    _UcDateTimePeriodVM.IsShowDateShift = false;
                    //UcDateTimePeriodVM.wFmDate = UcDateTimePeriodVM.wToDate = null;
                    UcDateTimePeriodVM.wFmDate = UcDateTimePeriodVM.wToDate = DateTime.Now;
                    UcDateTimePeriodVM.VisTxtDate = Visibility.Collapsed;
                    UcDateTimePeriodVM.txtDate = Lang.txtDateOption + ":";



                }

                return _UcDateTimePeriodVM;
            }
            set { Set(() => UcDateTimePeriodVM, ref _UcDateTimePeriodVM, value); }
        }


        private UcAgentViewModel _UcAgentVM;
        public UcAgentViewModel UcAgentVM {
            get {
                //Load when using control
                if (_UcAgentVM == null) {
                    _UcAgentVM = new UcAgentViewModel(this.FunctionCd);
                    _UcAgentVM.VisAgentCodeText = Visibility.Collapsed;
                    //_UcAgentCodeVM.PropertyChanged += _UcAgentCodeVM_PropertyChanged;
                }
                return _UcAgentVM;
            }
        }

        private UcDepartmentViewModel _UcTeamVM;
        public UcDepartmentViewModel UcTeamVM {
            get {
                //Load when using control
                if (_UcTeamVM == null) {
                    _UcTeamVM = new UcDepartmentViewModel();
                    _UcTeamVM.PropertyChanged += UcTeamVM_PropertyChanged;

                }
                return _UcTeamVM;
            }
        }

        private UcDepartmentViewModel _UcTeamMemberVM;
        public UcDepartmentViewModel UcTeamMemberVM {
            get {
                //Load when using control
                if (_UcTeamMemberVM == null) {
                    _UcTeamMemberVM = new UcDepartmentViewModel();

                }
                return _UcTeamMemberVM;
            }
        }

        private List<GetVIPRealTimeWorkHdrModel> _GetVIPRealTimeWorkHdrLst;
        public List<GetVIPRealTimeWorkHdrModel> GetVIPRealTimeWorkHdrLst {
            get { return _GetVIPRealTimeWorkHdrLst; }
            set { Set(() => GetVIPRealTimeWorkHdrLst, ref _GetVIPRealTimeWorkHdrLst, value); }
        }



        private List<GetVIPRealTimeWorkRecordListResult> _GetVIPRealTimeWorkRecordLst;
        public List<GetVIPRealTimeWorkRecordListResult> GetVIPRealTimeWorkRecordLst {
            get { return _GetVIPRealTimeWorkRecordLst; }
            set { Set(() => GetVIPRealTimeWorkRecordLst, ref _GetVIPRealTimeWorkRecordLst, value); }
        }



        private RelayCommand<object> __ShowLogCommand;
        public RelayCommand<object> ShowLogCommand {
            get {
                if (__ShowLogCommand == null) {
                    __ShowLogCommand = new RelayCommand<object>((param) => OnShowLog(param));
                }
                return __ShowLogCommand;
            }
        }

        private RelayCommand<object> __ShowAllLogCommand;
        public RelayCommand<object> ShowAllLogCommand {
            get {
                if (__ShowAllLogCommand == null) {
                    __ShowAllLogCommand = new RelayCommand<object>((param) => OnShowAllLog(param));
                }
                return __ShowAllLogCommand;
            }
        }

        private RelayCommand<string> __Base_PopPageCommand;
        public RelayCommand<string> Base_PopPageCommand {
            get {
                if (__Base_PopPageCommand == null) {
                    __Base_PopPageCommand = new RelayCommand<string>((param) => CreatePopup_AgentSummary(param));
                }
                return __Base_PopPageCommand;
            }
        }

        private RelayCommand __exportCommand;
        public RelayCommand ExportCommand {
            get {
                if (__exportCommand == null)
                    __exportCommand = new RelayCommand(OnExportCommand);
                return __exportCommand;
            }
        }

        private UcUserViewModel _UcStaffVM;
        public UcUserViewModel UcStaffVM {
            get {
                if (_UcStaffVM == null) {
                    _UcStaffVM = new UcUserViewModel();
                    _UcStaffVM.wDeptFilter = "HOUSEKEEPER";
                    _UcStaffVM.VisNameLabel = Visibility.Collapsed;
                }
                return _UcStaffVM;
            }
            set {
                Set(() => UcStaffVM, ref _UcStaffVM, value);
            }
        }

        private UcCompanyViewModelV2 _UcCompanyVM;
        public UcCompanyViewModelV2 UcCompanyVM {
            get {
                //Load when using control
                if (_UcCompanyVM == null) {
                    _UcCompanyVM = new UcCompanyViewModelV2();
                    UcCompanyVM.IsShowComp = UcCompanyVM.IsShowCurrCode = false;
                    UcCompanyVM.IsShowAllLocation = true;
                    UcCompanyVM.IsShowLocation = true;
                    UcCompanyVM.IsShowDropDownComp = true;
                    UcCompanyVM.wCompNo = 0;
                    _UcCompanyVM.wCurrCode = LoginInfo.wCurrCode;
                }
                return _UcCompanyVM;
            }
        }


        #region "public function"
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.VIPREALTIMEWORKLST;
            ModuleTitle = Lang.typeVIPREALTIMEWORKLST_Core;
            TitleName = Lang.typeVIPREALTIMEWORKLST_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {
            // Run_Base_Command(CommandLst.SearchCommand);

            InitControl();
            //LoadData();
            _UcTeamVM.SelectedDepartment = _UcTeamVM.DepartmentResult.Where(a => a.Key == "HOUSEKEEPER").FirstOrDefault();
            base.Preload();
        }


        public override void Run_AddCommand() {
            CreatePopupCustom(typeof(VIPRealTimeWorkPopUpView), TypeKey, new ModelBase { bActionType = ActionType.INSERT }, true, ActionType.INSERT, true, false, false, ScrollBarVisibility.Disabled, Lang.txtAddWorkRecord);

        }


        public override void Run_SearchCommand() {
            LoadData();
            //LoadDtlData();


            base.Run_SearchCommand();
        }

        public override void Run_ExportCommand() {
            OnExportCommand();
            base.Run_ExportCommand();
        }




        private ICommand _EditServiceCommand;

        public ICommand EditServiceCommand {
            get {
                if (_EditServiceCommand == null) {
                    _EditServiceCommand = new RelayCommand<object>((param) => OnEditService(param));
                }
                return _EditServiceCommand;
            }
        }

        private ICommand _AddServiceCommand;

        public ICommand AddServiceCommand {
            get {
                if (_AddServiceCommand == null) {
                    _AddServiceCommand = new RelayCommand(OnAddService);
                }
                return _AddServiceCommand;
            }
        }

        private ICommand _AddServiceDtlCommand;

        public ICommand AddServiceDtlCommand {
            get {
                if (_AddServiceDtlCommand == null) {
                    _AddServiceDtlCommand = new RelayCommand<object>((param) => OnAddServiceDtl(param));
                }
                return _AddServiceDtlCommand;
            }
        }


        private ICommand _SearchCommand;

        public ICommand SearchCommand {
            get {
                if (_SearchCommand == null) {
                    _SearchCommand = new RelayCommand(Run_SearchCommand);
                }
                return _SearchCommand;
            }
        }

        private ICommand _DelCommand;

        public ICommand DelCommand {
            get {
                if (_DelCommand == null) {
                    _DelCommand = new RelayCommand<GetVIPServiceListResult>((param) => OnDeleteService(param));
                }
                return _DelCommand;
            }
        }



        public override void Run_ResetCommand() {
            // Cleanup();

            UcDateTimePeriodVM = null;
            UcStaffVM = null;

            base.Run_ResetCommand();
        }

        void UcTeamVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "SelectedTeam":

                    _UcStaffVM.wTeamFilter = UcTeamVM.SelectedTeam == null ? 0 : UcTeamVM.SelectedTeam.RowID;

                    break;

            }
        }

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            if (pRtnType == PopupResultType.Success) {
                Run_Base_Command(CommandLst.SearchCommand);
            }
        }

        public void CreatePopup_AgentSummary(string pAgentCodeIn) {
            Messenger.Default.Send(new Base.Model.FunctionMessage {
                pLibraryName = "RollsMary.Agent.dll",
                //pNamespace = !string.IsNullOrEmpty(SysInfo.mSysTable.Where(x => x.wItemCode == "IS_SHOW_CRM_DASHBOARD" && x.wType == "SYS" && x.wValue == "Y").Select(s => s.wValue).FirstOrDefault() ?? "") ?
                //    "RollsMary.Agent.View.CRMDashboardView" : "RollsMary.Agent.View.AgentSummaryView",
                pNamespace = "RollsMary.Agent.View.AgentSummaryMainView",
                pRtnToken = "",
                pAuthorized = null,
                pParentTypeKey = TypeKey,
                pCallMethod = CallMethod.Popup,
                IsPopupButton = true,
                pActionType = ActionType.NONE,
                IsPopupAutoLocation = false,
                pScrollBarVisibility = ScrollBarVisibility.Disabled,
                //IsFixedHeight = true, //Fix  Popup 可以跟番果 main page location (dual mon)
                IsPopupFullScreen = true,
                pParam = new ModelBase() { bAgentCodeIn = pAgentCodeIn }
            });
        }

        public void ShowFilter() {

            IsShowFilter = !IsShowFilter;
        }

        #endregion

        #region "private function"
        private void InitControl() {

            TeamLst.Add(new Option {
                KeyID = 0,
                Title = Lang.txtAll
            });

            foreach (var item in UcTeamMemberVM.AllTeamResult.Where(x => x.wDeptCode == "HOUSEKEEPER").Select(i => new { i.RowID, i.wName }).Distinct()) {
                TeamLst.Add(new Option {
                    KeyID = item.RowID,
                    Title = item.wName
                });
            }


            TeamFollowStaff.Add(new Option {
                KeyID = 0,
                Title = Lang.txtAll
            });

            foreach (var item in UcTeamMemberVM.AllTeamMemberResult.Where(x => x.wDept == "HOUSEKEEPER").Select(i => new { i.wUsrRID, i.wCName }).Distinct()) {
                TeamFollowStaff.Add(new Option {
                    KeyID = item.wUsrRID ?? 0,
                    Title = item.wCName
                });
            }


            // 
            UcTeamVM.SelectedDepartment = UcTeamMemberVM.DepartmentResult.Where(x => x.Key == "HOUSEKEEPER").FirstOrDefault();
            UcTeamVM.IsShowTeamMember = false;
            UcTeamVM.IsShowDepartment = false;
            UcTeamVM.IsShowTeam = true;
            UcTeamVM.IsShowAllDepartment = false;
            UcTeamVM.IsShowDepartmentLabel = false;
            UcTeamVM.IsShowTeamLabel = false;
            UcTeamVM.IsShowTeamMemberLabel = false;

            UcTeamMemberVM.SelectedDepartment = UcTeamMemberVM.DepartmentResult.Where(x => x.Key == "HOUSEKEEPER").FirstOrDefault();
            UcTeamMemberVM.IsShowTeamMember = true;
            UcTeamMemberVM.IsShowDepartment = false;
            UcTeamMemberVM.IsShowTeam = false;
            UcTeamMemberVM.IsShowAllDepartment = false;
            UcTeamMemberVM.IsShowDepartmentLabel = false;
            UcTeamMemberVM.IsShowTeamLabel = false;
            UcTeamMemberVM.IsShowTeamMemberLabel = false;
        }

        private void SetFilterUsr(long pTeamID) {

            List<Option> _tempTeamFollowStaff = new List<Option>();

            _tempTeamFollowStaff.Add(new Option {
                KeyID = 0,
                Title = Lang.txtAll
            });

            foreach (var item in UcTeamMemberVM.AllTeamMemberResult.Where(x => x.wDept == "HOUSEKEEPER" && (x.wTeamRID == pTeamID || pTeamID == 0)).Select(i => new { i.wUsrRID, i.wCName }).Distinct()) {
                _tempTeamFollowStaff.Add(new Option {
                    KeyID = item.wUsrRID ?? 0,
                    Title = item.wCName
                });
            }

            TeamFollowStaff = _tempTeamFollowStaff;
        }


        private async void LoadData() {

            try {
                IsBusy = true;
                GetVIPRealTimeWorkRecordListRt _rt = new GetVIPRealTimeWorkRecordListRt() {
                    pFromDate = UcDateTimePeriodVM.wFmDate,
                    pToDate = UcDateTimePeriodVM.wToDate,
                    //pUsrRid = wStaffId ?? 0,
                    pUsrRid = UcStaffVM.wUsrRid ?? 0,
                    pTeamRid = UcTeamVM.SelectedTeam == null ? 0 : UcTeamVM.SelectedTeam.RowID,
                    pLocation = UcCompanyVM.SelectedLocation == null ? "" : UcCompanyVM.SelectedLocation.wLocation,
                    pCompNo = UcCompanyVM.SelectedCompany == null ? 0 : UcCompanyVM.SelectedCompany.wCompNo,

                };


                GetVIPRealTimeWorkRecordListRp _rp = await __repository.GetVIPRealTimeWorkRecordListAsync(_rt);
                if (_rp.msg == "OK") {
                    if (_rp.wRecordCount > 0) {
                        //GetVIPServiceList = new List<GetVIPServiceListResult>();
                        //GetVIPServiceList = _rp.wLst.ToList();

                        GetVIPRealTimeWorkHdrLst = new List<GetVIPRealTimeWorkHdrModel>();

                        foreach (var item in _rp.wLst.Select(i => new { wDate = i.wRecordDatetime.Date, i.wUpdUsrId, i.wUpdUsrEmpNo, i.wUpdUsrCName, i.wTeamRid, i.wTeamName }).Distinct()) {
                            GetVIPRealTimeWorkHdrLst.Add(new GetVIPRealTimeWorkHdrModel {
                                IsShowLog = false,
                                RowId = 0,
                                wDate = item.wDate,
                                wTeamRid = item.wTeamRid,
                                wTeamName = item.wTeamName,
                                wUsrRId = item.wUpdUsrId,
                                wUsrId = item.wUpdUsrEmpNo,
                                wUsrName = item.wUpdUsrCName,
                                GetVIPRealTimeWorkRecordList = _rp.wLst.Where(x => x.wRecordDatetime.Date == item.wDate && x.wTeamRid == item.wTeamRid && x.wUpdUsrId == item.wUpdUsrId).OrderBy(x => x.wRecordDatetime).ToList()

                            });

                        }


                    } else {
                        //GetVIPServiceList = new List<GetVIPServiceListResult>();
                        GetVIPRealTimeWorkHdrLst = new List<GetVIPRealTimeWorkHdrModel>();
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }

        }



        private void OnShowLog(object pData) {

            ((GetVIPRealTimeWorkHdrModel)pData).IsShowLog = ((GetVIPRealTimeWorkHdrModel)pData).IsShowLog != true ? true : false;

            //if (((GetVIPServiceListResult)pData).IsShowLog) {

            //    SetRowDtl((GetVIPServiceListResult)pData);
            //}


        }

        private void OnShowAllLog(object pData) {

            IsShowAllLog = !IsShowAllLog;


            if (GetVIPRealTimeWorkHdrLst != null && GetVIPRealTimeWorkHdrLst.Count > 0)
                (from p in GetVIPRealTimeWorkHdrLst select p).ToList().ForEach(
                                                                        x => {
                                                                            x.IsShowLog = IsShowAllLog;
                                                                        });




        }


        private void OnSetSortingCommand(object pSortObj) {


            string _OrderByStr = (pSortObj as object[])[0].ToString();



            //IsBusy = true;

            ClearSorting(_OrderByStr, SortingLst);

            switch (_OrderByStr) {
                case "wDate":

                    SortingLst.wDateDesc = !SortingLst.wDateDesc;
                    if (SortingLst.wDateDesc) {
                        GetVIPRealTimeWorkHdrLst = GetVIPRealTimeWorkHdrLst.OrderByDescending(x => x.wDate).ToList();
                    } else {
                        GetVIPRealTimeWorkHdrLst = GetVIPRealTimeWorkHdrLst.OrderBy(x => x.wDate).ToList();
                    }
                    break;
                case "wUsrName":

                    SortingLst.wUsrNameDesc = !SortingLst.wUsrNameDesc;
                    if (SortingLst.wUsrNameDesc) {
                        GetVIPRealTimeWorkHdrLst = GetVIPRealTimeWorkHdrLst.OrderByDescending(x => x.wUsrName).ToList();
                    } else {
                        GetVIPRealTimeWorkHdrLst = GetVIPRealTimeWorkHdrLst.OrderBy(x => x.wUsrName).ToList();
                    }
                    break;
                case "wUsrId":

                    SortingLst.wUsrIdDesc = !SortingLst.wUsrIdDesc;
                    if (SortingLst.wUsrIdDesc) {
                        GetVIPRealTimeWorkHdrLst = GetVIPRealTimeWorkHdrLst.OrderByDescending(x => x.wUsrId).ToList();
                    } else {
                        GetVIPRealTimeWorkHdrLst = GetVIPRealTimeWorkHdrLst.OrderBy(x => x.wUsrId).ToList();
                    }
                    break;
                case "wTeamName":

                    SortingLst.wTeamNameDesc = !SortingLst.wTeamNameDesc;
                    if (SortingLst.wTeamNameDesc) {
                        GetVIPRealTimeWorkHdrLst = GetVIPRealTimeWorkHdrLst.OrderByDescending(x => x.wTeamName).ToList();
                    } else {
                        GetVIPRealTimeWorkHdrLst = GetVIPRealTimeWorkHdrLst.OrderBy(x => x.wTeamName).ToList();
                    }
                    break;



            }

            IsBusy = false;
        }

        private void ClearSorting(string pOrderStr, WorkSortingList pSortList) {
            if (pOrderStr != "wDate") pSortList.wDateDesc = true;
            if (pOrderStr != "wUsrName") pSortList.wUsrNameDesc = true;
            if (pOrderStr != "wUsrId") pSortList.wUsrIdDesc = true;
            if (pOrderStr != "wTeamName") pSortList.wTeamNameDesc = true;



        }

        private void OnEditService(object param) {
            ActionType _at = ActionType.UPDATE;

            //Check_ActionCodeProcess(_at.ToString(), new ModelBase() { bData = param, bActionType = _at, bPageActionType = _at }, ViewModelCode.VIPREALTIMEWORKPOP);

            ModelBase pParam = new ModelBase() { bData = param, bActionType = _at, bPageActionType = _at };
            CreatePopupCustom(typeof(VIPRealTimeWorkPopUpView),
                 TypeKey, pParam, true, pParam.bActionType, true, false, false, ScrollBarVisibility.Disabled, Lang.typeVIPREALTIMEWORKPOP_Core);

        }

        private void OnAddService() {
            ActionType _at = ActionType.INSERT;

            // Check_ActionCodeProcess(_at.ToString(), new ModelBase() { bActionType = _at, bPageActionType = _at }, ViewModelCode.VIPREALTIMEWORKPOP);
            ModelBase pParam = new ModelBase() { bActionType = _at, bPageActionType = _at };

            CreatePopupCustom(typeof(VIPRealTimeWorkPopUpView),
                  TypeKey, pParam, true, pParam.bActionType, true, false, false, ScrollBarVisibility.Disabled, Lang.txtAddWorkRecord);

        }

        private void OnAddServiceDtl(object param) {
            ActionType _at = ActionType.INSERT;

            // Check_ActionCodeProcess(_at.ToString(), new ModelBase() { bData = param, bActionType = _at, bPageActionType = _at }, ViewModelCode.VIPREALTIMEWORKPOP);

            ModelBase pParam = new ModelBase() { bData = param, bActionType = _at, bPageActionType = _at };
            CreatePopupCustom(typeof(VIPRealTimeWorkPopUpView),
                  TypeKey, pParam, true, pParam.bActionType, true, false, false, ScrollBarVisibility.Disabled, Lang.typeVIPREALTIMEWORKPOP_Core);

        }


        private void OnDeleteService(GetVIPServiceListResult pData) {
            ActionType _at = ActionType.DELETE;

            //Check_ActionCodeProcess(_at.ToString(), new ModelBase() { bActionType = _at, bPageActionType = _at, bData = pData }, ViewModelCode.VIPSERVICELST);
            DeleteData(pData);
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            if (pActionType == ActionType.UPDATE.ToString() || pActionType == ActionType.INSERT.ToString()) {
                CreatePopupCustom(typeof(VIPRealTimeWorkPopUpView),
                    TypeKey, pParam, true, pParam.bActionType, true, false, false, ScrollBarVisibility.Disabled, pActionType == ActionType.INSERT.ToString() ? Lang.txtAddWorkRecord : Lang.typeVIPREALTIMEWORKPOP_Core);
            } else if (pActionType == ActionType.DELETE.ToString()) {

                DeleteData((GetVIPServiceListResult)pParam.bData);
            }


        }
        #endregion

        private async void DeleteData(GetVIPServiceListResult pData) {
            //   IsBusy = true;
            try {
                GetVIPServiceResult VIPServiceData = new GetVIPServiceResult();

                VIPServiceData.RowID = pData.RowID ?? 0;
                VIPServiceData.wStatus = pData.wStatus ?? 'P';
                VIPServiceData.wInTouchType = pData.wInTouchType;
                VIPServiceData.wServiceCategory = pData.wServiceCategory;
                VIPServiceData.wServiceSubCategory = pData.wServiceSubCategory;
                VIPServiceData.wCompNo = pData.wCompNo ?? LoginInfo.wCompNo;
                VIPServiceData.wIsCrossborder = pData.wIsCrossBorder ?? 'N';
                VIPServiceData.wIsAPI = pData.wIsAPI ?? 'N';
                VIPServiceData.wPublicIP = pData.wPublicIP;
                VIPServiceData.wLongitude = pData.wLongitude ?? 0;
                VIPServiceData.wLatitude = pData.wLatitude ?? 0;
                VIPServiceData.wRollTranNo = pData.wRollTranNo;
                VIPServiceData.wRemark = pData.wRemark;
                VIPServiceData.wAgentCodeIn = pData.wAgentCodeIn;
                VIPServiceData.wUpdBy = UpdateUserRid ?? 0;



                List<GetVIPServiceResult> serviceData = new List<GetVIPServiceResult>();
                serviceData.Add(VIPServiceData);

                List<GetVIPServiceDtlResult> serviceDtlData = new List<GetVIPServiceDtlResult>();

                serviceDtlData.Add(new GetVIPServiceDtlResult {
                    RowID = 0,
                    wVIPServiceRid = VIPServiceData.RowID,
                    wStatus = 'T',
                    wRemark = VIPServiceData.wRemark,
                    wUpdBy = UpdateUserRid ?? 0
                });

                List<GetVIPInTouchAgentIdentityResult> agentData = new List<GetVIPInTouchAgentIdentityResult>();

                List<GetVIPServiceStaffResult> staffData = new List<GetVIPServiceStaffResult>();

                SUNVIP_SetVIPServiceRecordRt _rt = new SUNVIP_SetVIPServiceRecordRt {
                    GetVIPServiceData = serviceData.ToArray(),
                    GetVIPServiceDtlData = serviceDtlData.ToArray(),
                    AgentIdentityData = agentData.ToArray(),
                    StaffData = staffData.ToArray(),
                    InsertUpdate_Mode = 'U'

                };

                SUNVIP_SetVIPServiceRecordRp _rp = await __repository.SUNVIP_SetVIPServiceRecordAsync(_rt);

                if (_rp.msg == "OK") {
                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                    Run_SearchCommand();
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


        private void OnExportCommand() {
            String strExtend = string.Format("pReport={0}&pFromDate={1}&pToDate={2}&pUsrRid={3}&pTeamRid={4}&pLocation={5}&pCompNo={6}",
                                             "VIPREALTIMEWORKRPT",
                                             Utils.DateTimeToString(UcDateTimePeriodVM.wFmDate, ConstantString.STR_DATE),
                                             Utils.DateTimeToString(UcDateTimePeriodVM.wToDate, ConstantString.STR_DATE),
                                             //wStaffId ?? 0,
                                             UcStaffVM.wUsrRid ?? 0,
                                             wTeamId ?? 0,
                                             UcCompanyVM.SelectedLocation == null ? "" : UcCompanyVM.SelectedLocation.wLocation,
                                             UcCompanyVM.SelectedCompany == null ? 0 : UcCompanyVM.SelectedCompany.wCompNo
                                             );

            Call_ExcelExport(strExtend, base.FunctionCd);
        }

        private async void Call_ExcelExport(string pParam, string pFunctionCd = null, int filterRowNumber = 0) {
            IsBusy = true;
            try {
                GenAccessTokenRp _rp = await __repository.GenAccessToken(pParam);
                if (_rp == null) return;
                if (_rp.msg == ConstantString.STR_OK) {
                    GetExcelExportRp _grp = await __repository.GetExcelExport(_rp.bToken);
                    if (_grp.msg == "OK") {
                        if (_grp.pData == null || _grp.pData.Length == 0)
                            throw new CustomException(Lang.global_msgNoRecord);
                        Open_Files(_grp.pData, pFunctionCd, ExportFileType.EXCEL, 0);
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _grp.msg + _grp.msgInfo);
                    }

                } else {
                }
            } catch (CustomException _ce) {
                ShowMessage(_ce.dialogType, _ce.Message);
            } catch (Exception ex) {
                throw ex;
            } finally {
                IsBusy = false;
            }
        }


    }
    public class WorkSortingList : INotifyPropertyChanged {
        private bool _wDateDesc = true;
        public bool wDateDesc {
            get { return _wDateDesc; }
            set {
                _wDateDesc = value;
                OnPropertyChanged("wDateDesc");
            }
        }

        private bool _wUsrNameDesc = true;
        public bool wUsrNameDesc {
            get { return _wUsrNameDesc; }
            set {
                _wUsrNameDesc = value;
                OnPropertyChanged("wUsrNameDesc");
            }
        }


        private bool _wUsrIdDesc = true;
        public bool wUsrIdDesc {
            get { return _wUsrIdDesc; }
            set {
                _wUsrIdDesc = value;
                OnPropertyChanged("wUsrIdDesc");
            }
        }

        private bool _wTeamNameDesc = true;
        public bool wTeamNameDesc {
            get { return _wTeamNameDesc; }
            set {
                _wTeamNameDesc = value;
                OnPropertyChanged("wTeamNameDesc");
            }
        }





        public event PropertyChangedEventHandler PropertyChanged;

        private void OnPropertyChanged(string propertyName) {
            PropertyChangedEventHandler changed = PropertyChanged;
            if (changed != null) changed(this, new PropertyChangedEventArgs(propertyName));
        }






    }
}
