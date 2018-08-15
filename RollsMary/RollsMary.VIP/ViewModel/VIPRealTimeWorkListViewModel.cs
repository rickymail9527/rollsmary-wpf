using GalaSoft.MvvmLight.Command;
using GalaSoft.MvvmLight.Messaging;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using RollsMary.VIP.Model;
using RollsMary.VIP.Service;
using RollsMary.VIP.View.PopUp;
using RollsMary.VIP.VIPService;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;

namespace RollsMary.VIP.ViewModel {
    public class VIPRealTimeWorkListViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm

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


        //private RelayCommand<object> __SetSortingCommand;

        //public RelayCommand<object> SetSortingCommand {
        //    get {
        //        if (__SetSortingCommand == null) {
        //            __SetSortingCommand = new RelayCommand<object>((param) => OnSetSortingCommand(param));
        //        }
        //        return __SetSortingCommand;
        //    }
        //}


        private bool __IsShowFilter = true;
        public bool IsShowFilter {
            get { return __IsShowFilter; }
            set {
                Set(() => IsShowFilter, ref __IsShowFilter, value);
            }
        }

        private SortingList __SortingLst;
        public SortingList SortingLst {
            get { return __SortingLst; }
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
                    UcDateTimePeriodVM.wFmDate = UcDateTimePeriodVM.wToDate = null;
                    UcDateTimePeriodVM.txtDate = "";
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
        }

        private UcDepartmentViewModel _UcTeamVM;
        public UcDepartmentViewModel UcTeamVM {
            get {
                //Load when using control
                if (_UcTeamVM == null) {
                    _UcTeamVM = new UcDepartmentViewModel();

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

        #region "public function"
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.VIPREALTIMEWORKLST;
            ModuleTitle = Lang.typeVIPREALTIMEWORKLST_Core;
            TitleName = Lang.typeVIPREALTIMEWORKLST_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {
            // Run_Base_Command(CommandLst.SearchCommand);
            //LoadData();
            InitControl();
            base.Preload();
        }


        public override void Run_AddCommand() {
            CreatePopupCustom(typeof(VIPServicePopUpView), TypeKey, new ModelBase { bActionType = ActionType.INSERT }, true, ActionType.INSERT, true, false, false, ScrollBarVisibility.Disabled, Lang.typeVIPSERVICEPOP_Add);
            base.Run_AddCommand();
        }


        public override void Run_SearchCommand() {
            LoadData();
            //LoadDtlData();


            base.Run_SearchCommand();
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
            Run_SearchCommand();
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
                    pUsrRid = wStaffId ?? 0,
                    pTeamRid = wTeamId ?? 0,

                };


                GetVIPRealTimeWorkRecordListRp _rp = await __repository.GetVIPRealTimeWorkRecordListAsync(_rt);
                if (_rp.msg == "OK") {
                    if (_rp.wRecordCount > 0) {
                        //GetVIPServiceList = new List<GetVIPServiceListResult>();
                        //GetVIPServiceList = _rp.wLst.ToList();

                        GetVIPRealTimeWorkHdrLst = new List<GetVIPRealTimeWorkHdrModel>();
                        int _row = 0;
                        foreach (var item in _rp.wLst.Select(i => new { wDate = i.wRecordDatetime.Date, i.wUpdUsrId, i.wUpdUsrEmpNo, i.wUpdUsrCName, i.wTeamRid, i.wTeamName }).Distinct()) {
                            GetVIPRealTimeWorkHdrLst.Add(new GetVIPRealTimeWorkHdrModel {
                                IsShowLog = false,
                                RowId = _row,
                                wDate = item.wDate,
                                wTeamRid = item.wTeamRid ?? 0,
                                wTeamName = item.wTeamName,
                                wUsrRId = item.wUpdUsrId,
                                wUsrId = item.wUpdUsrEmpNo,
                                wUsrName = item.wUpdUsrCName,
                                GetVIPRealTimeWorkRecordList = _rp.wLst.Where(x => x.wRecordDatetime.Date == item.wDate && x.wTeamRid == item.wTeamRid && x.wUpdUsrId == item.wUpdUsrId).OrderBy(x => x.wRecordDatetime).ToList()

                            });
                            _row++;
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

        //private async void LoadDtlData() {

        //    try {
        //        //   if (pData.GetVIPServiceDtlLst == null) {

        //        GetVIPServiceListRt _rt = new GetVIPServiceListRt() {
        //            pRowID = 0,
        //            pFromDate = UcDateTimePeriodVM.wFmDate,
        //            pToDate = UcDateTimePeriodVM.wToDate,
        //            pAgentCodeIn = UcAgentVM.wAgentCodeIn,
        //            pUsrId = wStaffId,
        //            pStatus = wTouchStatus != "" ? Convert.ToChar(wTouchStatus) : ' '
        //        };

        //        GetVIPServiceDtlByLstFilterRp _rp = await __repository.GetVIPServiceDtlByLstFilterAsync(_rt);

        //        if (_rp.msg == "OK") {
        //            if (_rp.wRecordCount > 0) {

        //                GetVIPServiceDtlByLstFilterLst = new List<GetVIPServiceDtlByLstFilterResult>();
        //                GetVIPServiceDtlByLstFilterLst = _rp.wLst.ToList();


        //            } else {

        //                GetVIPServiceDtlByLstFilterLst = new List<GetVIPServiceDtlByLstFilterResult>();
        //            }

        //            //      }
        //        }


        //    } catch (Exception ex) {
        //        ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
        //    }
        //}

        //private void SetRowDtl(GetVIPServiceListResult pData) {
        //    if (GetVIPServiceDtlByLstFilterLst.Count > 0) {

        //        if (pData.GetVIPServiceDtlLst == null)
        //            pData.GetVIPServiceDtlLst = GetVIPServiceDtlByLstFilterLst.Where(x => x.wVIPServiceRid == pData.RowID).OrderByDescending(x => x.wUpdDt).ToArray();


        //    }

        //}



        private void OnShowLog(object pData) {

            ((GetVIPRealTimeWorkHdrModel)pData).IsShowLog = ((GetVIPRealTimeWorkHdrModel)pData).IsShowLog != true ? true : false;

            //if (((GetVIPServiceListResult)pData).IsShowLog) {

            //    SetRowDtl((GetVIPServiceListResult)pData);
            //}


        }

        private void OnShowAllLog(object pData) {

            IsShowAllLog = !IsShowAllLog;



            (from p in GetVIPRealTimeWorkHdrLst select p).ToList().ForEach(
                                                                    x => {
                                                                        x.IsShowLog = IsShowAllLog;
                                                                    });




        }


        //private void OnSetSortingCommand(object pSortObj) {


        //    string _OrderByStr = (pSortObj as object[])[0].ToString();



        //    //IsBusy = true;

        //    ClearSorting(_OrderByStr, SortingLst);

        //    switch (_OrderByStr) {
        //        case "wAgentCode":

        //            SortingLst.wAgentCodeDesc = !SortingLst.wAgentCodeDesc;
        //            if (SortingLst.wAgentCodeDesc) {
        //                GetVIPServiceList = GetVIPServiceList.OrderByDescending(x => x.wAgentCode_Display).ToList();
        //            } else {
        //                GetVIPServiceList = GetVIPServiceList.OrderBy(x => x.wAgentCode_Display).ToList();
        //            }
        //            break;
        //        case "wCName":

        //            SortingLst.wCNameDesc = !SortingLst.wCNameDesc;
        //            if (SortingLst.wCNameDesc) {
        //                GetVIPServiceList = GetVIPServiceList.OrderByDescending(x => x.wAgentCName).ToList();
        //            } else {
        //                GetVIPServiceList = GetVIPServiceList.OrderBy(x => x.wAgentCName).ToList();
        //            }
        //            break;
        //        case "wAgentType":

        //            SortingLst.wAgentTypeDesc = !SortingLst.wAgentTypeDesc;
        //            if (SortingLst.wAgentTypeDesc) {
        //                GetVIPServiceList = GetVIPServiceList.OrderByDescending(x => x.wAgentType).ToList();
        //            } else {
        //                GetVIPServiceList = GetVIPServiceList.OrderBy(x => x.wAgentType).ToList();
        //            }
        //            break;
        //        case "wTouchType":

        //            SortingLst.wTouchTypeDesc = !SortingLst.wTouchTypeDesc;
        //            if (SortingLst.wTouchTypeDesc) {
        //                GetVIPServiceList = GetVIPServiceList.OrderByDescending(x => x.wTouchTypeTitle).ToList();
        //            } else {
        //                GetVIPServiceList = GetVIPServiceList.OrderBy(x => x.wTouchTypeTitle).ToList();
        //            }
        //            break;
        //        case "wServiceCategory":

        //            SortingLst.wServiceCategoryDesc = !SortingLst.wServiceCategoryDesc;
        //            if (SortingLst.wServiceCategoryDesc) {
        //                GetVIPServiceList = GetVIPServiceList.OrderByDescending(x => x.wServiceCategory).ToList();
        //            } else {
        //                GetVIPServiceList = GetVIPServiceList.OrderBy(x => x.wServiceCategory).ToList();
        //            }
        //            break;
        //        case "wServiceSubCategory":

        //            SortingLst.wServiceSubCategoryDesc = !SortingLst.wServiceSubCategoryDesc;
        //            if (SortingLst.wServiceSubCategoryDesc) {
        //                GetVIPServiceList = GetVIPServiceList.OrderByDescending(x => x.wServiceSubCategory).ToList();
        //            } else {
        //                GetVIPServiceList = GetVIPServiceList.OrderBy(x => x.wServiceSubCategory).ToList();
        //            }
        //            break;
        //        case "wIsCrossBorder":

        //            SortingLst.wIsCrossBorderDesc = !SortingLst.wIsCrossBorderDesc;
        //            if (SortingLst.wIsCrossBorderDesc) {
        //                GetVIPServiceList = GetVIPServiceList.OrderByDescending(x => x.wIsCrossBorder).ToList();
        //            } else {
        //                GetVIPServiceList = GetVIPServiceList.OrderBy(x => x.wIsCrossBorder).ToList();
        //            }
        //            break;
        //        case "wUsrName":

        //            SortingLst.wUsrNameDesc = !SortingLst.wUsrNameDesc;
        //            if (SortingLst.wUsrNameDesc) {
        //                GetVIPServiceList = GetVIPServiceList.OrderByDescending(x => x.wUsrName).ToList();
        //            } else {
        //                GetVIPServiceList = GetVIPServiceList.OrderBy(x => x.wUsrName).ToList();
        //            }
        //            break;

        //        case "wStatus":

        //            SortingLst.wStatusDesc = !SortingLst.wStatusDesc;
        //            if (SortingLst.wStatusDesc) {
        //                GetVIPServiceList = GetVIPServiceList.OrderByDescending(x => x.wStatus).ToList();
        //            } else {
        //                GetVIPServiceList = GetVIPServiceList.OrderBy(x => x.wStatus).ToList();
        //            }
        //            break;


        //    }

        //    IsBusy = false;
        //}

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

            Check_ActionCodeProcess(_at.ToString(), new ModelBase() { bData = param, bActionType = _at, bPageActionType = _at }, ViewModelCode.VIPREALTIMEWORKPOP);
        }

        private void OnAddService() {
            ActionType _at = ActionType.INSERT;

            Check_ActionCodeProcess(_at.ToString(), new ModelBase() { bActionType = _at, bPageActionType = _at }, ViewModelCode.VIPREALTIMEWORKPOP);
        }

        private void OnDeleteService(GetVIPServiceListResult pData) {
            ActionType _at = ActionType.DELETE;

            Check_ActionCodeProcess(_at.ToString(), new ModelBase() { bActionType = _at, bPageActionType = _at, bData = pData }, ViewModelCode.VIPSERVICELST);
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            if (pActionType == ActionType.UPDATE.ToString() || pActionType == ActionType.INSERT.ToString()) {
                CreatePopupCustom(typeof(VIPRealTimeWorkPopUpView), 
                    TypeKey, pParam, true, pParam.bActionType, true, false, false, ScrollBarVisibility.Disabled, pActionType == ActionType.INSERT.ToString() ? Lang.typeVIPSERVICEPOP_Add : Lang.typeVIPSERVICEPOP_Core);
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

    }
    //public class SortingList : INotifyPropertyChanged {
    //    private bool _wAgentCodeDesc = true;
    //    public bool wAgentCodeDesc {
    //        get { return _wAgentCodeDesc; }
    //        set {
    //            _wAgentCodeDesc = value;
    //            OnPropertyChanged("wAgentCodeDesc");
    //        }
    //    }

    //    private bool _wCNameDesc = true;
    //    public bool wCNameDesc {
    //        get { return _wCNameDesc; }
    //        set {
    //            _wCNameDesc = value;
    //            OnPropertyChanged("wCNameDesc");
    //        }
    //    }

    //    private bool _wAgentTypeDesc = true;
    //    public bool wAgentTypeDesc {
    //        get { return _wAgentTypeDesc; }
    //        set {
    //            _wAgentTypeDesc = value;
    //            OnPropertyChanged("wAgentTypeDesc");
    //        }
    //    }

    //    private bool _wTouchTypeDesc = true;
    //    public bool wTouchTypeDesc {
    //        get { return _wTouchTypeDesc; }
    //        set {
    //            _wTouchTypeDesc = value;
    //            OnPropertyChanged("wTouchTypeDesc");
    //        }
    //    }

    //    private bool _wServiceCategoryDesc = true;
    //    public bool wServiceCategoryDesc {
    //        get { return _wServiceCategoryDesc; }
    //        set {
    //            _wServiceCategoryDesc = value;
    //            OnPropertyChanged("wServiceCategoryDesc");
    //        }
    //    }

    //    private bool _wServiceSubCategoryDesc = true;
    //    public bool wServiceSubCategoryDesc {
    //        get { return _wServiceSubCategoryDesc; }
    //        set {
    //            _wServiceSubCategoryDesc = value;
    //            OnPropertyChanged("wServiceSubCategoryDesc");
    //        }
    //    }

    //    private bool _wIsCrossBorderDesc = true;
    //    public bool wIsCrossBorderDesc {
    //        get { return _wIsCrossBorderDesc; }
    //        set {
    //            _wIsCrossBorderDesc = value;
    //            OnPropertyChanged("wIsCrossBorderDesc");
    //        }
    //    }

    //    private bool _wUsrNameDesc = true;
    //    public bool wUsrNameDesc {
    //        get { return _wUsrNameDesc; }
    //        set {
    //            _wIsCrossBorderDesc = value;
    //            OnPropertyChanged("wUsrNameDesc");
    //        }
    //    }

    //    private bool _wStatusDesc = true;
    //    public bool wStatusDesc {
    //        get { return _wStatusDesc; }
    //        set {
    //            _wIsCrossBorderDesc = value;
    //            OnPropertyChanged("wStatusDesc");
    //        }
    //    }


    //    public event PropertyChangedEventHandler PropertyChanged;

    //    private void OnPropertyChanged(string propertyName) {
    //        PropertyChangedEventHandler changed = PropertyChanged;
    //        if (changed != null) changed(this, new PropertyChangedEventArgs(propertyName));
    //    }






    //}
}
