using GalaSoft.MvvmLight.Command;
using GalaSoft.MvvmLight.Messaging;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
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
    public class VIPServiceListViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm

            UcDateTimePeriodVM.Cleanup();
            UcAgentVM.Cleanup();
            UcStaffVM.Cleanup();
            UcTeamMemberVM.Cleanup();

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<VIPServiceListViewModel>(TypeKey);
            //  GalaSoft.MvvmLight.Messaging.Messenger.Default.Unregister<ChartDisplayModelMessage>(this, OnCreatePageFromChart);
        }



        #region "private properties"
        private IVIPRepository __repository;

        public RelayCommand ShowFilterCommand { get; private set; }

        #endregion "private properties"

        public VIPServiceListViewModel(IVIPRepository pRepository) {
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

        private SortingList __SortingLst;
        public SortingList SortingLst {
            get {
                if (__SortingLst == null)
                    __SortingLst = new SortingList();

                return __SortingLst;
            }
            set {
                Set(() => SortingLst, ref __SortingLst, value);
            }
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



        private long? _wStaffId;
        public long? wStaffId { get { return _wStaffId; } set { Set(() => wStaffId, ref _wStaffId, value); } }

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
                    UcDateTimePeriodVM.txtDate = Lang.txtDateOption + ":";
                    UcDateTimePeriodVM.VisTxtDate = Visibility.Collapsed;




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
            set {
                Set(() => UcAgentVM, ref _UcAgentVM, value);
            }
        }

        private UcUserViewModel _UcStaffVM;
        public UcUserViewModel UcStaffVM {
            get {
                if (_UcStaffVM == null) {
                    _UcStaffVM = new UcUserViewModel();
                    // _UcStaffVM.PropertyChanged += _UcStaffVM_PropertyChanged;
                    _UcStaffVM.wDeptFilter = "HOUSEKEEPER";
                    _UcStaffVM.VisNameLabel = Visibility.Collapsed;
                    //_UcStaffVM.UsrDataLst = _UcStaffVM.UsrDataLst.Where(a => a.wDept == "HOUSEKEEPER").ToList();
                    //_UcStaffVM.UsrDataFullLst = _UcStaffVM.UsrDataFullLst.Where(a => a.wDept == "HOUSEKEEPER").ToList();
                }
                return _UcStaffVM;
            }
            set {
                Set(() => UcStaffVM, ref _UcStaffVM, value);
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
            set {
                Set(() => UcTeamMemberVM, ref _UcTeamMemberVM, value);
            }
        }

        private List<GetVIPServiceListResult> _GetVIPServiceList;
        public List<GetVIPServiceListResult> GetVIPServiceList {
            get { return _GetVIPServiceList; }
            set { Set(() => GetVIPServiceList, ref _GetVIPServiceList, value); }
        }

        private GetVIPServiceListResult _SelectedGetVIPService;
        public GetVIPServiceListResult SelectedGetVIPService {
            get { return _SelectedGetVIPService; }
            set { Set(() => SelectedGetVIPService, ref _SelectedGetVIPService, value); }
        }


        private List<GetVIPServiceDtlByLstFilterResult> _GetVIPServiceDtlByLstFilterLst;
        public List<GetVIPServiceDtlByLstFilterResult> GetVIPServiceDtlByLstFilterLst {
            get { return _GetVIPServiceDtlByLstFilterLst; }
            set { Set(() => GetVIPServiceDtlByLstFilterLst, ref _GetVIPServiceDtlByLstFilterLst, value); }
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

        #region "public function"
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.VIPSERVICELST;
            ModuleTitle = Lang.typeVIPSERVICELST_Core;
            TitleName = Lang.typeVIPSERVICELST_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {
            // Run_Base_Command(CommandLst.SearchCommand);
            //LoadData();
            InitControl();
            // LoadData();

            base.Preload();
        }


        public override void Run_ResetCommand() {
            // Cleanup();

            UcDateTimePeriodVM = null;
            UcAgentVM = null;
            UcStaffVM = null;
            UcTeamMemberVM = null;
            wTouchStatus = "";

            base.Run_ResetCommand();
        }

        public override void Run_AddCommand() {
            CreatePopupCustom(typeof(VIPServicePopUpView), TypeKey, new ModelBase { bActionType = ActionType.INSERT }, true, ActionType.INSERT, true, false, false, ScrollBarVisibility.Disabled, Lang.typeVIPSERVICEPOP_Add);
            base.Run_AddCommand();
        }


        public override void Run_SearchCommand() {
            LoadData();
            LoadDtlData();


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



        //public override void Run_ResetCommand() {
        //    SearchPanelVM.Reset();
        //    LoadData();
        //    base.Run_ResetCommand();
        //}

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



            foreach (var item in UcTeamMemberVM.AllTeamMemberResult.Where(x => x.wDept == "HOUSEKEEPER").Select(i => new { i.wUsrRID, i.wCName }).Distinct()) {
                TeamFollowStaff.Add(new Option {
                    KeyID = item.wUsrRID ?? 0,
                    Title = item.wCName
                });
            }


            // 

            UcTeamMemberVM.SelectedDepartment = UcTeamMemberVM.DepartmentResult.Where(x => x.Key == "HOUSEKEEPER").FirstOrDefault();
            UcTeamMemberVM.IsShowTeamMember = true;
            UcTeamMemberVM.IsShowDepartment = false;
            UcTeamMemberVM.IsShowTeam = false;
            UcTeamMemberVM.IsShowAllDepartment = false;
            UcTeamMemberVM.IsShowDepartmentLabel = false;
            UcTeamMemberVM.IsShowTeamLabel = false;
            UcTeamMemberVM.IsShowTeamMemberLabel = false;
        }


        private async void LoadData() {

            try {
                IsBusy = true;

                GetVIPServiceListRt _rt = new GetVIPServiceListRt() {
                    pRowID = 0,
                    pFromDate = UcDateTimePeriodVM.wFmDate,
                    pToDate = UcDateTimePeriodVM.wToDate,
                    pAgentCodeIn = UcAgentVM.wAgentCodeIn,
                    // pUsrId = wStaffId,
                    pUsrId = UcStaffVM.wUsrRid ?? 0,
                    pStatus = wTouchStatus != "" ? Convert.ToChar(wTouchStatus) : ' '
                };


                GetVIPServiceListRp _rp = await __repository.GetVIPServiceListAsync(_rt);
                if (_rp.msg == "OK") {
                    if (_rp.wRecordCount > 0) {
                        GetVIPServiceList = new List<GetVIPServiceListResult>();
                        GetVIPServiceList = _rp.wLst.ToList();


                    } else {
                        GetVIPServiceList = new List<GetVIPServiceListResult>();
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

        private async void LoadDtlData() {

            try {
                //   if (pData.GetVIPServiceDtlLst == null) {

                GetVIPServiceListRt _rt = new GetVIPServiceListRt() {
                    pRowID = 0,
                    pFromDate = UcDateTimePeriodVM.wFmDate,
                    pToDate = UcDateTimePeriodVM.wToDate,
                    pAgentCodeIn = UcAgentVM.wAgentCodeIn,
                    //pUsrId = wStaffId,
                    pUsrId = UcStaffVM.wUsrRid,
                    pStatus = wTouchStatus != "" ? Convert.ToChar(wTouchStatus) : ' '
                };

                GetVIPServiceDtlByLstFilterRp _rp = await __repository.GetVIPServiceDtlByLstFilterAsync(_rt);

                if (_rp.msg == "OK") {
                    if (_rp.wRecordCount > 0) {

                        GetVIPServiceDtlByLstFilterLst = new List<GetVIPServiceDtlByLstFilterResult>();
                        GetVIPServiceDtlByLstFilterLst = _rp.wLst.ToList();


                    } else {

                        GetVIPServiceDtlByLstFilterLst = new List<GetVIPServiceDtlByLstFilterResult>();
                    }

                    //      }
                }


            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }
        }

        private void SetRowDtl(GetVIPServiceListResult pData) {
            if (GetVIPServiceDtlByLstFilterLst != null && GetVIPServiceDtlByLstFilterLst.Count > 0) {

                if (pData.GetVIPServiceDtlLst == null)
                    pData.GetVIPServiceDtlLst = GetVIPServiceDtlByLstFilterLst.Where(x => x.wVIPServiceRid == pData.RowID).OrderByDescending(x => x.wUpdDt).ToArray();


            }

        }



        private void OnShowLog(object pData) {

            ((GetVIPServiceListResult)pData).IsShowLog = ((GetVIPServiceListResult)pData).IsShowLog != true ? true : false;

            if (((GetVIPServiceListResult)pData).IsShowLog) {

                SetRowDtl((GetVIPServiceListResult)pData);
            }


        }

        private void OnShowAllLog(object pData) {

            IsShowAllLog = !IsShowAllLog;

            if (IsShowAllLog && GetVIPServiceList != null)
                foreach (var item in GetVIPServiceList) {
                    SetRowDtl(item);
                }

            if (GetVIPServiceList != null)
                (from p in GetVIPServiceList select p).ToList().ForEach(
                                                                        x => {
                                                                            x.IsShowLog = IsShowAllLog;
                                                                        });

            RaisePropertyChanged("GetVIPServiceList");


        }


        private void OnSetSortingCommand(object pSortObj) {


            string _OrderByStr = (pSortObj as object[])[0].ToString();



            //IsBusy = true;

            ClearSorting(_OrderByStr, SortingLst);

            switch (_OrderByStr) {
                case "wRecordDatetime":

                    SortingLst.wRecordDatetime = !SortingLst.wRecordDatetime;
                    if (SortingLst.wRecordDatetime) {
                        GetVIPServiceList = GetVIPServiceList.OrderByDescending(x => x.wRecordDatetime).ToList();
                    } else {
                        GetVIPServiceList = GetVIPServiceList.OrderBy(x => x.wRecordDatetime).ToList();
                    }
                    break;

                case "wAgentCode":

                    SortingLst.wAgentCodeDesc = !SortingLst.wAgentCodeDesc;
                    if (SortingLst.wAgentCodeDesc) {
                        GetVIPServiceList = GetVIPServiceList.OrderByDescending(x => x.wAgentCode_Display).ToList();
                    } else {
                        GetVIPServiceList = GetVIPServiceList.OrderBy(x => x.wAgentCode_Display).ToList();
                    }
                    break;
                case "wCName":

                    SortingLst.wCNameDesc = !SortingLst.wCNameDesc;
                    if (SortingLst.wCNameDesc) {
                        GetVIPServiceList = GetVIPServiceList.OrderByDescending(x => x.wAgentCName).ToList();
                    } else {
                        GetVIPServiceList = GetVIPServiceList.OrderBy(x => x.wAgentCName).ToList();
                    }
                    break;
                case "wAgentType":

                    SortingLst.wAgentTypeDesc = !SortingLst.wAgentTypeDesc;
                    if (SortingLst.wAgentTypeDesc) {
                        GetVIPServiceList = GetVIPServiceList.OrderByDescending(x => x.wAgentType).ToList();
                    } else {
                        GetVIPServiceList = GetVIPServiceList.OrderBy(x => x.wAgentType).ToList();
                    }
                    break;
                case "wTouchType":

                    SortingLst.wTouchTypeDesc = !SortingLst.wTouchTypeDesc;
                    if (SortingLst.wTouchTypeDesc) {
                        GetVIPServiceList = GetVIPServiceList.OrderByDescending(x => x.wTouchTypeTitle).ToList();
                    } else {
                        GetVIPServiceList = GetVIPServiceList.OrderBy(x => x.wTouchTypeTitle).ToList();
                    }
                    break;
                case "wServiceCategory":

                    SortingLst.wServiceCategoryDesc = !SortingLst.wServiceCategoryDesc;
                    if (SortingLst.wServiceCategoryDesc) {
                        GetVIPServiceList = GetVIPServiceList.OrderByDescending(x => x.wServiceCategory).ToList();
                    } else {
                        GetVIPServiceList = GetVIPServiceList.OrderBy(x => x.wServiceCategory).ToList();
                    }
                    break;
                case "wServiceSubCategory":

                    SortingLst.wServiceSubCategoryDesc = !SortingLst.wServiceSubCategoryDesc;
                    if (SortingLst.wServiceSubCategoryDesc) {
                        GetVIPServiceList = GetVIPServiceList.OrderByDescending(x => x.wServiceSubCategory).ToList();
                    } else {
                        GetVIPServiceList = GetVIPServiceList.OrderBy(x => x.wServiceSubCategory).ToList();
                    }
                    break;
                case "wIsCrossBorder":

                    SortingLst.wIsCrossBorderDesc = !SortingLst.wIsCrossBorderDesc;
                    if (SortingLst.wIsCrossBorderDesc) {
                        GetVIPServiceList = GetVIPServiceList.OrderByDescending(x => x.wIsCrossBorder).ToList();
                    } else {
                        GetVIPServiceList = GetVIPServiceList.OrderBy(x => x.wIsCrossBorder).ToList();
                    }
                    break;
                case "wUsrName":

                    SortingLst.wUsrNameDesc = !SortingLst.wUsrNameDesc;
                    if (SortingLst.wUsrNameDesc) {
                        GetVIPServiceList = GetVIPServiceList.OrderByDescending(x => x.wUsrName).ToList();
                    } else {
                        GetVIPServiceList = GetVIPServiceList.OrderBy(x => x.wUsrName).ToList();
                    }
                    break;

                case "wStatus":

                    SortingLst.wStatusDesc = !SortingLst.wStatusDesc;
                    if (SortingLst.wStatusDesc) {
                        GetVIPServiceList = GetVIPServiceList.OrderByDescending(x => x.wStatus).ToList();
                    } else {
                        GetVIPServiceList = GetVIPServiceList.OrderBy(x => x.wStatus).ToList();
                    }
                    break;

                case "wCompCName":

                    SortingLst.wCompCName = !SortingLst.wCompCName;
                    if (SortingLst.wCompCName) {
                        GetVIPServiceList = GetVIPServiceList.OrderByDescending(x => x.wCompCName).ToList();
                    } else {
                        GetVIPServiceList = GetVIPServiceList.OrderBy(x => x.wCompCName).ToList();
                    }
                    break;




            }

            IsBusy = false;
        }

        private void ClearSorting(string pOrderStr, SortingList pSortList) {
            if (pOrderStr != "wAgentCode") pSortList.wAgentCodeDesc = true;
            if (pOrderStr != "wCName") pSortList.wCNameDesc = true;
            if (pOrderStr != "wAgentType") pSortList.wAgentTypeDesc = true;
            if (pOrderStr != "wTouchType") pSortList.wTouchTypeDesc = true;
            if (pOrderStr != "wServiceCategory") pSortList.wServiceCategoryDesc = true;
            if (pOrderStr != "wServiceSubCategory") pSortList.wServiceSubCategoryDesc = true;
            if (pOrderStr != "wIsCrossBorder") pSortList.wIsCrossBorderDesc = true;
            if (pOrderStr != "wUsrName") pSortList.wUsrNameDesc = true;
            if (pOrderStr != "wStatus") pSortList.wStatusDesc = true;


        }

        private void OnEditService(object param) {
            ActionType _at = ActionType.UPDATE;

            //Check_ActionCodeProcess(_at.ToString(), new ModelBase() { bData = param, bActionType = _at, bPageActionType = _at }, ViewModelCode.VIPSERVICEPOP);
            ModelBase pParam = new ModelBase() { bData = param, bActionType = _at, bPageActionType = _at };
            CreatePopupCustom(typeof(VIPServicePopUpView), TypeKey, pParam, true, pParam.bActionType, true, false, false, ScrollBarVisibility.Disabled, Lang.typeVIPSERVICEPOP_Core);

        }

        private void OnAddService() {
            ActionType _at = ActionType.INSERT;

            //Check_ActionCodeProcess(_at.ToString(), new ModelBase() { bActionType = _at, bPageActionType = _at }, ViewModelCode.VIPSERVICEPOP);

            ModelBase pParam = new ModelBase() { bActionType = _at, bPageActionType = _at };
            CreatePopupCustom(typeof(VIPServicePopUpView), TypeKey, pParam, true, pParam.bActionType, true, false, false, ScrollBarVisibility.Disabled, Lang.typeVIPSERVICEPOP_Add);


        }

        private void OnDeleteService(GetVIPServiceListResult pData) {
            //ActionType _at = ActionType.DELETE;

            //Check_ActionCodeProcess(_at.ToString(), new ModelBase() { bActionType = _at, bPageActionType = _at, bData = pData }, ViewModelCode.VIPSERVICELST);
            DeleteData(pData);

        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            if (pActionType == ActionType.UPDATE.ToString() || pActionType == ActionType.INSERT.ToString()) {
                CreatePopupCustom(typeof(VIPServicePopUpView), TypeKey, pParam, true, pParam.bActionType, true, false, false, ScrollBarVisibility.Disabled, pActionType == ActionType.INSERT.ToString() ? Lang.typeVIPSERVICEPOP_Add : Lang.typeVIPSERVICEPOP_Core);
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
                    wAuditLog = "更新狀態",
                    wRemark = VIPServiceData.wRemark,
                    wUpdBy = UpdateUserRid ?? 0,
                    wUpdDt = DateTime.Now
                });

                List<GetVIPInTouchAgentIdentityResult> agentData = new List<GetVIPInTouchAgentIdentityResult>();

                List<GetVIPServiceStaffResult> staffData = new List<GetVIPServiceStaffResult>();

                SUNVIP_SetVIPServiceRecordRt _rt = new SUNVIP_SetVIPServiceRecordRt {
                    GetVIPServiceData = serviceData.ToArray(),
                    GetVIPServiceDtlData = serviceDtlData.ToArray(),
                    AgentIdentityData = agentData.ToArray(),
                    StaffData = staffData.ToArray(),
                    InsertUpdate_Mode = 'U',
                    CompNo = LoginInfo.wCompNo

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
            String strExtend = string.Format("pReport={0}&pFromDate={1}&pToDate={2}&pAgentCodeIn={3}&pUsrId={4}&pStatus={5}",
                                             "VIPSERVICERECORDRPT",
                                             UcDateTimePeriodVM.wFmDate,
                                             UcDateTimePeriodVM.wToDate,
                                              UcAgentVM.wAgentCodeIn,
                                             UcStaffVM.wUsrRid ?? 0,
                                             wTouchStatus != "" ? Convert.ToChar(wTouchStatus) : ' '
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
    public class SortingList : INotifyPropertyChanged {
        private bool _wRecordDatetime = true;
        public bool wRecordDatetime {
            get { return _wRecordDatetime; }
            set {
                _wRecordDatetime = value;
                OnPropertyChanged("wRecordDatetime");
            }
        }

        private bool _wAgentCodeDesc = true;
        public bool wAgentCodeDesc {
            get { return _wAgentCodeDesc; }
            set {
                _wAgentCodeDesc = value;
                OnPropertyChanged("wAgentCodeDesc");
            }
        }

        private bool _wCNameDesc = true;
        public bool wCNameDesc {
            get { return _wCNameDesc; }
            set {
                _wCNameDesc = value;
                OnPropertyChanged("wCNameDesc");
            }
        }

        private bool _wAgentTypeDesc = true;
        public bool wAgentTypeDesc {
            get { return _wAgentTypeDesc; }
            set {
                _wAgentTypeDesc = value;
                OnPropertyChanged("wAgentTypeDesc");
            }
        }

        private bool _wTouchTypeDesc = true;
        public bool wTouchTypeDesc {
            get { return _wTouchTypeDesc; }
            set {
                _wTouchTypeDesc = value;
                OnPropertyChanged("wTouchTypeDesc");
            }
        }

        private bool _wServiceCategoryDesc = true;
        public bool wServiceCategoryDesc {
            get { return _wServiceCategoryDesc; }
            set {
                _wServiceCategoryDesc = value;
                OnPropertyChanged("wServiceCategoryDesc");
            }
        }

        private bool _wServiceSubCategoryDesc = true;
        public bool wServiceSubCategoryDesc {
            get { return _wServiceSubCategoryDesc; }
            set {
                _wServiceSubCategoryDesc = value;
                OnPropertyChanged("wServiceSubCategoryDesc");
            }
        }

        private bool _wIsCrossBorderDesc = true;
        public bool wIsCrossBorderDesc {
            get { return _wIsCrossBorderDesc; }
            set {
                _wIsCrossBorderDesc = value;
                OnPropertyChanged("wIsCrossBorderDesc");
            }
        }

        private bool _wUsrNameDesc = true;
        public bool wUsrNameDesc {
            get { return _wUsrNameDesc; }
            set {
                _wIsCrossBorderDesc = value;
                OnPropertyChanged("wUsrNameDesc");
            }
        }

        private bool _wStatusDesc = true;
        public bool wStatusDesc {
            get { return _wStatusDesc; }
            set {
                _wIsCrossBorderDesc = value;
                OnPropertyChanged("wStatusDesc");
            }
        }

        private bool _wCompCName = true;
        public bool wCompCName {
            get { return _wCompCName; }
            set {
                _wCompCName = value;
                OnPropertyChanged("wCompCName");
            }
        }



        public event PropertyChangedEventHandler PropertyChanged;

        private void OnPropertyChanged(string propertyName) {
            PropertyChangedEventHandler changed = PropertyChanged;
            if (changed != null) changed(this, new PropertyChangedEventArgs(propertyName));
        }






    }
}
