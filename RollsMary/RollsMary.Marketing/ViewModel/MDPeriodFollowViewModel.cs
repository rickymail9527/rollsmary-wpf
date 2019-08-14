using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Marketing.MarketingService;
using RollsMary.Marketing.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.ComponentModel;
using System.Data;
using System.Linq;
using System.Windows.Input;


namespace RollsMary.Marketing.ViewModel {
    public class MDPeriodFollowViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            _spvm.Cleanup();
            base.Cleanup();

            if (_UcAgentCodeVM != null) {
                _UcAgentCodeVM.PropertyChanged -= _UcAgentCodeVM_PropertyChanged;
                _UcAgentCodeVM.Reset();
                _UcAgentCodeVM = null;
            }

            if (_UcPagerVM != null) {
                _UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                _UcPagerVM.Cleanup();
            }

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<ReturnMCommisionSettingViewModel>(TypeKey);
        }

        private IMarketingRepository _repository;

        public MDPeriodFollowViewModel(IMarketingRepository pRepository) { _repository = pRepository; }

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.MDPERIODFOLLOW;
            ModuleTitle = Lang.typeMDPERIODFOLLOW_Core;
            TitleName = Lang.typeMDPERIODFOLLOW_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {


            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.SaveCommand, false);
            Run_Base_Command(CommandLst.SearchCommand);

            _UcTeamVM.SelectedDepartment = _UcTeamVM.DepartmentResult.Where(a => a.Key == "DEVELOP").FirstOrDefault();
            preLoadTeamMemberLst();
            base.Preload();
            Load_Data();

        }




        #region private

        private long _selectedTeamRid;
        public long selectedTeamRid {
            get {
                return _selectedTeamRid;
            }

            set { Set(() => selectedTeamRid, ref _selectedTeamRid, value); }
        }

        private long _defaultDeptRid;
        public long defaultDeptRid {
            get {
                return _defaultDeptRid;
            }

            set { Set(() => defaultDeptRid, ref _defaultDeptRid, value); }
        }

        private string _selectedTeamName;
        public string selectedTeamName {
            get {
                return _selectedTeamName;
            }

            set { Set(() => selectedTeamName, ref _selectedTeamName, value); }
        }

        private string _selectedYearMonth;
        public string selectedYearMonth {
            get {
                return _selectedYearMonth;
            }

            set { Set(() => selectedYearMonth, ref _selectedYearMonth, value); }
        }

        private DataList<GetAgentFollowByIsCommResult> _agentFollowByIsCommlst_Org = new DataList<GetAgentFollowByIsCommResult>();
        public DataList<GetAgentFollowByIsCommResult> agentFollowByIsCommlst_Org {
            get { return _agentFollowByIsCommlst_Org; }
            set {
                Set(() => agentFollowByIsCommlst_Org, ref _agentFollowByIsCommlst_Org, value);
            }
        }

        private DataList<GetAgentFollowByIsCommResult> _agentFollowByIsCommlst = new DataList<GetAgentFollowByIsCommResult>();
        public DataList<GetAgentFollowByIsCommResult> agentFollowByIsCommlst {
            get { return _agentFollowByIsCommlst; }
            set {
                Set(() => agentFollowByIsCommlst, ref _agentFollowByIsCommlst, value);
            }
        }

        private DataList<GetAgentFollowByIsCommResult> _agentFollowByIsCommlstByAgenCodeIn = new DataList<GetAgentFollowByIsCommResult>();
        public DataList<GetAgentFollowByIsCommResult> agentFollowByIsCommlstByAgenCodeIn {
            get { return _agentFollowByIsCommlstByAgenCodeIn; }
            set {
                Set(() => agentFollowByIsCommlstByAgenCodeIn, ref _agentFollowByIsCommlstByAgenCodeIn, value);
            }
        }

        private ObservableCollection<GetTeamMemberList_ByDeptCodeResult> _AllTeamMemList = new ObservableCollection<GetTeamMemberList_ByDeptCodeResult>();
        public ObservableCollection<GetTeamMemberList_ByDeptCodeResult> AllTeamMemList {
            get { return _AllTeamMemList; }
            set {
                Set(() => AllTeamMemList, ref _AllTeamMemList, value);
            }
        }

        private async void RealTimefilter(string wAgentCodeIn) {
            try {


                if (selectedTeamRid == 0) {
                    EReturnAgentFollowSetData = new DataList<GetAgentFollowByIsCommResult>(agentFollowByIsCommlst.Where(s => s.wAgentCodeIn == wAgentCodeIn).Skip((UcPagerVM.PageNum - 1) * UcPagerVM.PageSize).Take(UcPagerVM.PageSize));
                    agentFollowByIsCommlstByAgenCodeIn = new DataList<GetAgentFollowByIsCommResult>(agentFollowByIsCommlst.Where(s => s.wAgentCodeIn == wAgentCodeIn));
                } else {

                    EReturnAgentFollowSetData = new DataList<GetAgentFollowByIsCommResult>(agentFollowByIsCommlst.Where(s => s.wAgentCodeIn == wAgentCodeIn && s.wTeamRid == selectedTeamRid).Skip((UcPagerVM.PageNum - 1) * UcPagerVM.PageSize).Take(UcPagerVM.PageSize));
                    agentFollowByIsCommlstByAgenCodeIn = new DataList<GetAgentFollowByIsCommResult>(agentFollowByIsCommlst.Where(s => s.wAgentCodeIn == wAgentCodeIn && s.wTeamRid == selectedTeamRid));

                }

                GetTeamMemberList();
            } finally {


            }
        }
        private async void preLoadTeamMemberLst() {
            try {
                GetTeamMemberList_ByDeptCodeRt TeamMemberListrt = new GetTeamMemberList_ByDeptCodeRt() {
                    pDeptCode = "DEVELOP"

                };

                GetTeamMemberList_ByDeptCodeRp TeamMemRp = await _repository.GetTeamMemberList_ByDeptCode(TeamMemberListrt);
                AllTeamMemList = new ObservableCollection<GetTeamMemberList_ByDeptCodeResult>(TeamMemRp.wLst);
            } finally {

            }
        }
        private void RealTimeUserfilter(long? wUsrRid) {
            try {
                if (selectedTeamRid == 0) {
                    EReturnAgentFollowSetData = new DataList<GetAgentFollowByIsCommResult>(agentFollowByIsCommlst.Where(s => s.wUsrRid == wUsrRid).Skip((UcPagerVM.PageNum - 1) * UcPagerVM.PageSize).Take(UcPagerVM.PageSize));
                } else {
                    EReturnAgentFollowSetData = new DataList<GetAgentFollowByIsCommResult>(agentFollowByIsCommlst.Where(s => s.wUsrRid == wUsrRid && s.wTeamRid == selectedTeamRid).Skip((UcPagerVM.PageNum - 1) * UcPagerVM.PageSize).Take(UcPagerVM.PageSize));

                }
                //  agentFollowByIsCommlstByAgenCodeIn = new DataList<GetAgentFollowByIsCommResult>(agentFollowByIsCommlst.Where(s => s.wUsrRid == wUsrRid));

            } finally {


            }
        }
        private void getPageList() {
            if (!string.IsNullOrEmpty(UcAgentCodeVM.wAgentCodeIn)) {
                EReturnAgentFollowSetData = new DataList<GetAgentFollowByIsCommResult>(agentFollowByIsCommlstByAgenCodeIn.Skip((UcPagerVM.PageNum - 1) * UcPagerVM.PageSize).Take(UcPagerVM.PageSize));

            } else {
                EReturnAgentFollowSetData = new DataList<GetAgentFollowByIsCommResult>(agentFollowByIsCommlst.Skip((UcPagerVM.PageNum - 1) * UcPagerVM.PageSize).Take(UcPagerVM.PageSize));
            }
        }

        private void SelectIsComm(object pRecord) {
            var _r = pRecord as GetAgentFollowByIsCommResult;

            agentFollowByIsCommlst.Where(_dtl => _dtl.wAgentCodeIn == _r.wAgentCodeIn && _dtl.wUsrRid == _r.wUsrRid && _dtl.RowID <= 0)
                           .ToList().ForEach(s => { s.RecordState = "I"; });

            agentFollowByIsCommlst.Where(_dtl => _dtl.wAgentCodeIn == _r.wAgentCodeIn && _dtl.wUsrRid == _r.wUsrRid && _dtl.RowID > 0)
                           .ToList().ForEach(s => { s.RecordState = "U"; });


            agentFollowByIsCommlst.Where(_dtl => _dtl.wAgentCodeIn == _r.wAgentCodeIn && _dtl.wUsrRid != _r.wUsrRid && _dtl.wIsComm == 'Y' && _dtl.RowID > 0)
             .ToList().ForEach(s => { s.RecordState = "U"; s.wIsComm = 'N'; });

            agentFollowByIsCommlst.Where(_dtl => _dtl.wAgentCodeIn == _r.wAgentCodeIn && _dtl.wUsrRid != _r.wUsrRid && _dtl.RowID > 0)
               .ToList().ForEach(s => s.wIsComm = 'N');
            agentFollowByIsCommlst.Where(_dtl => _dtl.wAgentCodeIn == _r.wAgentCodeIn && _dtl.wUsrRid != _r.wUsrRid && _dtl.wIsComm == 'Y' && _dtl.RowID <= 0)
               .ToList().ForEach(s => { s.RecordState = "I"; s.wIsComm = 'N'; });


            if (!string.IsNullOrEmpty(UcAgentCodeVM.wAgentCodeIn)) {
                agentFollowByIsCommlstByAgenCodeIn.Where(_dtl => _dtl.wAgentCodeIn == _r.wAgentCodeIn && _dtl.wUsrRid != _r.wUsrRid && _dtl.wIsComm == 'Y' && _dtl.RowID <= 0)
                 .ToList().ForEach(s => { s.RecordState = "I"; s.wIsComm = 'N'; });

                agentFollowByIsCommlstByAgenCodeIn.Where(_dtl => _dtl.wAgentCodeIn == _r.wAgentCodeIn && _dtl.wUsrRid != _r.wUsrRid && _dtl.wIsComm == 'Y' && _dtl.RowID > 0)
            .ToList().ForEach(s => { s.RecordState = "U"; s.wIsComm = 'N'; });

                agentFollowByIsCommlstByAgenCodeIn.Where(_dtl => _dtl.wAgentCodeIn == _r.wAgentCodeIn && _dtl.wUsrRid != _r.wUsrRid && _dtl.RowID > 0)
                         .ToList().ForEach(s => s.wIsComm = 'N');
            }

            EReturnAgentFollowSetData.Where(_dtl => _dtl.wAgentCodeIn == _r.wAgentCodeIn && _dtl.wUsrRid != _r.wUsrRid && _dtl.wIsComm == 'Y' && _dtl.RowID <= 0)
           .ToList().ForEach(s => { s.RecordState = "I"; s.wIsComm = 'N'; });

            EReturnAgentFollowSetData.Where(_dtl => _dtl.wAgentCodeIn == _r.wAgentCodeIn && _dtl.wUsrRid != _r.wUsrRid && _dtl.wIsComm == 'Y' && _dtl.RowID > 0)
             .ToList().ForEach(s => { s.RecordState = "U"; s.wIsComm = 'N'; });

            EReturnAgentFollowSetData.Where(_dtl => _dtl.wAgentCodeIn == _r.wAgentCodeIn && _dtl.wUsrRid != _r.wUsrRid && _dtl.RowID > 0)
            .ToList().ForEach(s => s.wIsComm = 'N');




        }

        private void AddMember(object pRecord) {
            try {
                GetTeamMemberList_ByDeptCodeResult _NonMemberData = pRecord as GetTeamMemberList_ByDeptCodeResult;
                NonTeamMemList.Remove(_NonMemberData);


                GetAgentFollowByIsCommResult addNewMember = new GetAgentFollowByIsCommResult {
                    wAgentCodeIn = UcAgentCodeVM.wAgentCodeIn,
                    wAgentCode_Display = UcAgentCodeVM.wAgentCode_DisPlay,
                    wAgentName = UcAgentCodeVM.wAgentCName,
                    wUsrId = _NonMemberData.wUsrId,
                    wUsrRid = _NonMemberData.wUsrRID ?? 0,
                    wUsrName = _NonMemberData.wCName,
                    wStatus = 'A',
                    wIsComm = 'N',
                    wDeptRid = defaultDeptRid,
                    wTeamRid = selectedTeamRid,
                    wTeamName = selectedTeamName,
                    wYearMth = selectedYearMonth,
                    RecordState = "I"
                };
                agentFollowByIsCommlst.Add(addNewMember);
                EReturnAgentFollowSetData.Add(addNewMember);
                agentFollowByIsCommlstByAgenCodeIn.Add(addNewMember);
                _UcPagerVM.RecordCount += 1;

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, ex.Message);
            }
        }

        private async void Call_ExcelExport(string pParam, string pFunctionCd = null, int filterRowNumber = 0) {
           // IsBusy = true;
            try {
                GenAccessTokenRp _rp = await _repository.GenAccessToken(pParam);
                if (_rp == null) return;
                if (_rp.msg == ConstantString.STR_OK) {
                    GetExcelExportRp _grp = await _repository.GetExcelExport(_rp.bToken);
                    if (_grp.msg == "OK") {
                        if (_grp.pData == null || _grp.pData.Length == 0)
                            throw new Share.Helper.CustomException(Lang.global_msgNoRecord);
                        Open_Files(_grp.pData, pFunctionCd, ExportFileType.EXCEL, 0);
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _grp.msg);
                    }
                } else {
                    //AppMessages.StatusMessage.Send(new StatusChangeMessage() { Message = _rp.msg });
                }
            } catch (Share.Helper.CustomException _ce) {
                ShowMessage(_ce.dialogType, _ce.Message);
            } catch (Exception ex) {
                throw ex;
            } finally {
              //  IsBusy = false;
            }
        }

        private void OnExportExcel() {


            String strExtend = string.Format("pReport={0}&pYearMth={1}&pTeamRID={2}&pStatus={3}&pIsComm={4}&pDeptCode={5}"
                                                    , "MDPERIODFOLLOW", _spvm.UcDateVM.wYearMth, 0, _spvm.UcList2VM.SelectedItem.Key, _spvm.UcList3VM.SelectedItem.Key, "DEVELOP");
            Call_ExcelExport(strExtend, base.FunctionCd);
        }

        public override void Run_ExportCommand() {

            if (_spvm.UcDateVM.wYearMth != null) {
                OnExportExcel();
                base.Run_ExportCommand();


            } else {
                ShowMessage(DialogType.Warning, Lang.txtMDWinLossReportWarningMsg);
            }

        }


        private async void GetTeamMemberList() {
            try {

                if (selectedTeamRid == 0) {
                    NonTeamMemList = null;
                } else {

                    NonTeamMemList = new ObservableCollection<GetTeamMemberList_ByDeptCodeResult>(AllTeamMemList.Where(w =>
                    !EReturnAgentFollowSetData.Select(s => s.wUsrRid).Contains(w.wUsrRID ?? 0) && w.wTeamRID == selectedTeamRid));
                }
            } finally {

            }
        }


        private List<Option> LoadTeamOptionList(long pDeptId) {
            List<Option> _opLst = new List<Option>();
            try {
                GetTeamList_MarketingRt _rt = new GetTeamList_MarketingRt() { pLineGrp = LoginInfo.wLineGrp, pStatus = "A", pDeptRID = pDeptId };
                GetTeamList_MarketingRp _rp = _repository.GetTeamList_Marketing(_rt);
                if (_rp.msg == "OK") {
                    if (_rp.wRecordCount > 0) {
                        _opLst = (from o in _rp.wLst
                                  select new Option {
                                      Key = o.RowID.ToString(),
                                      Title = o.wName
                                  }).ToList();
                        _opLst.Insert(0, new Option() { Key = null, Title = Lang.All });
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "/n" + _rp.msg);
                }

                return _opLst;
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + "/n" + _ex.Message);
                return _opLst;
            }
        }


        #endregion

        #region UC

        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();
                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.Date,
                        pSeq = 1,
                        pVisibility = true,
                        pDateIsShowDate = false,
                        pDateIsShowYear = false,
                        pDateIsShowYearMth = true,
                        pDate_YearMthText = Lang.wYearMth,
                    });

                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.UcDepartment,
                    });
                    List<Option> DepartmentResult = _spvm.UcDepartmentVM.DepartmentResult;
                    long? keyid = DepartmentResult.Where(a => a.Key == "DEVELOP").Select(s => s.KeyID).FirstOrDefault();
                    defaultDeptRid = keyid.GetValueOrDefault();

                    /*
                                        _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                                            pControl = SearchControl.UcList1,
                                            pVisibility = true,
                                            pSeq = 2,

                                            pUcList_ItemList = LoadTeamOptionList(defaultDeptRid),
                                            pUcList_ItemListName = Lang.txtTeam,
                                            pUcList_ShowType = UcListShowType.ComboBox,
                                            pParentPanel = ParentPanel.NormalPanel
                                        });*/

                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.UcList2,
                        pSeq = 3,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pUcList_ShowType = UcListShowType.ComboBox,
                        pUcList_ItemList = Share.Global.OptionLst.ActiveStatusLst.OptionsAll,
                        pUcList_ItemListName = Lang.global_txtStatus
                    });

                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.UcList3,
                        pSeq = 4,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pUcList_ShowType = UcListShowType.ComboBox,
                        pUcList_ItemList = Share.Global.OptionLst.MDPeriodFollowOptLst.Options,
                        pUcList_ItemListName = Lang.txtIsComm
                    });
                }



                return _spvm;
            }
        }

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
        void _UcAgentCodeVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wAgentCodeIn":
                    SetReturnAagentFollowListItemByAgentCode();

                    break;
            }
        }
        private void SetReturnAagentFollowListItemByAgentCode() {
            if (!string.IsNullOrEmpty(UcAgentCodeVM.wAgentCodeIn)) {
                UcPagerVM.PageNum = 1;
                UcStaffVMManager.Reset();
                UcStaffVMManager.wDisplayTitle = null;
                RealTimefilter(UcAgentCodeVM.wAgentCodeIn);
                _UcPagerVM.RecordCount = EReturnAgentFollowSetData.Count();

            } else {
                if (UcStaffVMManager.wUsrRid == null || UcStaffVMManager.wUsrRid == 0) {
                    UcPagerVM.PageNum = 1;

                    if (selectedTeamRid == 0) {
                        _UcPagerVM.RecordCount = agentFollowByIsCommlst.Count();
                        EReturnAgentFollowSetData = new DataList<GetAgentFollowByIsCommResult>(agentFollowByIsCommlst.Skip((UcPagerVM.PageNum - 1) * UcPagerVM.PageSize).Take(UcPagerVM.PageSize));
                    } else {
                        _UcPagerVM.RecordCount = agentFollowByIsCommlst.Where(s => s.wTeamRid == selectedTeamRid).Count();
                        EReturnAgentFollowSetData = new DataList<GetAgentFollowByIsCommResult>(agentFollowByIsCommlst.Where(s => s.wTeamRid == selectedTeamRid).Skip((UcPagerVM.PageNum - 1) * UcPagerVM.PageSize).Take(UcPagerVM.PageSize));
                    }


                    NonTeamMemList = null;
                }
            }
        }


        private RollsMary.Base.ViewModel.UserControls.UcDepartmentViewModel _UcTeamVM;
        public RollsMary.Base.ViewModel.UserControls.UcDepartmentViewModel UcTeamVM {
            get {
                //Load when using control
                if (_UcTeamVM == null) {
                    _UcTeamVM = new RollsMary.Base.ViewModel.UserControls.UcDepartmentViewModel();
                    _UcTeamVM.IsShowTeamMember = false;
                    _UcTeamVM.IsShowDepartment = false;
                    _UcTeamVM.IsShowTeamLabel = false;
                    _UcTeamVM.PropertyChanged += UcTeamVM_PropertyChanged;
                }

                return _UcTeamVM;
            }
        }

        void UcTeamVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "SelectedTeam":
                    if (_UcTeamVM.SelectedTeam.RowID == 0) {
                        selectedTeamRid = 0;
                        selectedTeamName = "";
                    } else {
                        selectedTeamRid = _UcTeamVM.SelectedTeam.RowID;
                        selectedTeamName = _UcTeamVM.SelectedTeam.wName;
                    }
                    if (!string.IsNullOrEmpty(UcAgentCodeVM.wAgentCodeIn)) {
                        SetReturnAagentFollowListItemByAgentCode();

                    } else {
                        SetReturnAagentFollowListItemByStaff();
                    }

                    break;

            }
        }


        private UcUserViewModel _UcStaffVMManager;
        public UcUserViewModel UcStaffVMManager {
            get {
                if (_UcStaffVMManager == null) {
                    _UcStaffVMManager = new UcUserViewModel();
                    _UcStaffVMManager.wDeptFilter = "DEVELOP";
                    _UcStaffVMManager.PropertyChanged += _UcStaffVMManager_PropertyChanged;
                }

                return _UcStaffVMManager;
            }
            set {
                Set(() => UcStaffVMManager, ref _UcStaffVMManager, value);
            }
        }
        void _UcStaffVMManager_PropertyChanged(object sender, PropertyChangedEventArgs e) {

            switch (e.PropertyName) {
                case "wUsrRid":
                    SetReturnAagentFollowListItemByStaff();

                    break;
            }
        }

        private void SetReturnAagentFollowListItemByStaff() {
            if (!(UcStaffVMManager.wUsrRid == null || UcStaffVMManager.wUsrRid == 0)) {
                UcPagerVM.PageNum = 1;
                UcAgentCodeVM.Reset();
                NonTeamMemList = null;
                RealTimeUserfilter(UcStaffVMManager.wUsrRid);
                _UcPagerVM.RecordCount = EReturnAgentFollowSetData.Count();
            } else {
                if (string.IsNullOrEmpty(UcAgentCodeVM.wAgentCodeIn)) {
                    UcPagerVM.PageNum = 1;

                    if (selectedTeamRid == 0) {
                        _UcPagerVM.RecordCount = agentFollowByIsCommlst.Count();
                        EReturnAgentFollowSetData = new DataList<GetAgentFollowByIsCommResult>(agentFollowByIsCommlst.Skip((UcPagerVM.PageNum - 1) * UcPagerVM.PageSize).Take(UcPagerVM.PageSize));

                    } else {
                        _UcPagerVM.RecordCount = agentFollowByIsCommlst.Where(s => s.wTeamRid == selectedTeamRid).Count();
                        EReturnAgentFollowSetData = new DataList<GetAgentFollowByIsCommResult>(agentFollowByIsCommlst.Where(s => s.wTeamRid == selectedTeamRid).Skip((UcPagerVM.PageNum - 1) * UcPagerVM.PageSize).Take(UcPagerVM.PageSize));

                    }
                    NonTeamMemList = null;
                }
            }
        }




        private UcPagerViewModel _UcPagerVM;
        public UcPagerViewModel UcPagerVM {
            get {
                if (_UcPagerVM == null) {
                    _UcPagerVM = new UcPagerViewModel();
                    _UcPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;

                }
                return _UcPagerVM;
            }
        }

        void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                    if (SearchStr_Org != _spvm.GetSearchStr()) {
                        getPageList();
                    } else {

                    }
                    break;
            }
        }


        #endregion

        #region Command

        public override bool Before_SearchCommand() {
            SearchStr = _spvm.GetSearchStr();
            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            Load_Data(true);
            base.Run_SearchCommand();
        }

        public override void Run_ResetCommand() {
            _spvm.Reset();
            Run_Base_Command(CommandLst.SearchCommand);

            base.Run_ResetCommand();
        }



        public override void Run_AddCommand() {

            Insert_Data();
            base.Run_AddCommand();
        }

        public override bool Before_SaveCommand() {

            if (EReturnAgentFollowSetData.GetChange().Count == 0) {
                ShowMessage(DialogType.Caution, Lang.global_msgNoChange);
                return false;
            }
            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            Save_Data();
            __AddedRecord = 0;
            base.Run_SaveCommand();
        }

        private ICommand __DelCommand;
        public ICommand DelCommand {
            get {
                if (__DelCommand == null) {
                    __DelCommand = new RelayCommand<object>((param) => Del_Data((GetAgentFollowByIsCommResult)param));
                }
                return __DelCommand;
            }
        }




        private async void Load_Data(bool search = false) {

            try {
                int pageSize = _UcPagerVM.PageSize;
                int pageNum = _UcPagerVM.PageNum - 1;

                GetAgentFollowByIsCommRt rt = new GetAgentFollowByIsCommRt() { };
                if (search) {
                    IsBusy = true;

                    rt.pYearMth = _spvm.UcDateVM.wYearMth;
                    rt.pTeamRID = 0;
                    if (string.IsNullOrEmpty(_spvm.UcList2VM.SelectedItem.Key)) {
                        rt.pStatus = "";
                    } else {
                        rt.pStatus = _spvm.UcList2VM.SelectedItem.Key;
                    }


                    if (string.IsNullOrEmpty(_spvm.UcList3VM.SelectedItem.Key)) {
                        rt.pIsComm = "";
                    } else {
                        rt.pIsComm = _spvm.UcList3VM.SelectedItem.Key;
                    }
                    rt.pDeptCode = "DEVELOP";


                    //    selectedTeamName = _spvm.UcList1VM.SelectedItem.Title;
                    //   selectedTeamRid = Convert.ToInt64(_spvm.UcList1VM.SelectedItem.Key);
                    selectedYearMonth = _spvm.UcDateVM.wYearMth;
                }

                if (SearchPanelVM != null)
                    SearchPanelVM.ShowShortSearchPanel();



                GetAgentFollowByIsCommRp _u = await _repository.GetAgentFollowByIsComm(rt);

                if (_u.wRecordCount > 0) {
                    UcStaffVMManager.Reset();
                    UcStaffVMManager.wDisplayTitle = null;
                    UcAgentCodeVM.Reset();


                    UcTeamVM.SelectedTeam = UcTeamVM.AllTeamResult.Where(s => s.RowID == 0).FirstOrDefault();
                    agentFollowByIsCommlst_Org = new DataList<GetAgentFollowByIsCommResult>(_u.wLst);
                    agentFollowByIsCommlst = new DataList<GetAgentFollowByIsCommResult>(_u.wLst);
                    EReturnAgentFollowSetData = new DataList<GetAgentFollowByIsCommResult>(_u.wLst.Skip(pageNum * pageSize).Take(pageSize));
                    _UcPagerVM.RecordCount = _u.wLst.Count();
                } else {
                    UcStaffVMManager.Reset();
                    UcTeamVM.SelectedTeam = UcTeamVM.AllTeamResult.Where(s => s.RowID == 0).FirstOrDefault();
                    UcStaffVMManager.wDisplayTitle = null;
                    UcAgentCodeVM.Reset();
                    agentFollowByIsCommlst_Org = new DataList<GetAgentFollowByIsCommResult>();
                    agentFollowByIsCommlst = new DataList<GetAgentFollowByIsCommResult>();
                    EReturnAgentFollowSetData = new DataList<GetAgentFollowByIsCommResult>();
                    _UcPagerVM.RecordCount = 0;
                }

                Set_CommandEnable(CommandLst.SaveCommand, true, false);
            } finally {
                IsBusy = false;
            }
        }

        private void Insert_Data() {

        }


        private void Del_Data(GetAgentFollowByIsCommResult pItem) {

        }

        private async void Save_Data() {
            try {
                IsBusy = true;

                SetAgentFollowInfoByDateRt SetAgentFollowInfoByDateRt = new SetAgentFollowInfoByDateRt();
                SetAgentFollowInfoByDateRt.pData = agentFollowByIsCommlst.Where(s => s.RecordState != "N").ToArray();
                SetAgentFollowInfoByDateRt.pUpdBy = base.UpdateUserRid ?? 0;
                SetAgentFollowInfoByDateRp _u = await _repository.SetAgentFollowInfoByDate(SetAgentFollowInfoByDateRt);

                if (_u.ErrCode == 0 || _u.ErrCode == null) {

                    Load_Data(true);
                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + _u.msg);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }




        private ICommand _IsCommCheckedCommand;

        public ICommand IsCommCheckedCommand {
            get {
                if (_IsCommCheckedCommand == null) {
                    _IsCommCheckedCommand = new RelayCommand<object>((param) => SelectIsComm(param));
                }
                return _IsCommCheckedCommand;
            }
        }


        #endregion

        #region Data Binding

        private ICommand _AddMemberCommand;
        public ICommand AddMemberCommand {
            get {
                if (_AddMemberCommand == null) {
                    _AddMemberCommand = new RelayCommand<object>((param) => AddMember(param));
                }
                return _AddMemberCommand;
            }
        }

        private ObservableCollection<GetTeamMemberList_ByDeptCodeResult> __NonTeamMemList = new ObservableCollection<GetTeamMemberList_ByDeptCodeResult>();
        public ObservableCollection<GetTeamMemberList_ByDeptCodeResult> NonTeamMemList { get { return __NonTeamMemList; } set { Set(() => NonTeamMemList, ref __NonTeamMemList, value); } }

        private DataList<GetAgentFollowByIsCommResult> __EReturnAgentFollowSetData = null;
        public DataList<GetAgentFollowByIsCommResult> EReturnAgentFollowSetData {
            get { return __EReturnAgentFollowSetData; }
            set {
                Set(() => EReturnAgentFollowSetData, ref __EReturnAgentFollowSetData, value);
                //_UcPagerVM.PageNum = 1;
            }
        }

        private string __HideColumns = "30";

        public string HideColumns { get { return __HideColumns; } set { Set(() => HideColumns, ref __HideColumns, value); } }

        public int __AddedRecord = 0;





    }

    #endregion



}
