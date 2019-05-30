using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Marketing.MarketingService;
using RollsMary.Marketing.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.Marketing.ViewModel {
    public class KPITeamTargetSettingDtlViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        public override void Cleanup() {
            if (UcDepartmentVM != null) {
                UcDepartmentVM.Cleanup();
            }
            if (UcDateVM != null) {
                UcDateVM.Cleanup();
            }





            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<RoleTargetDtlViewModel>(TypeKey);
        }

        private MarketingRepository _repository = new MarketingRepository();
        private GetKPITeamTargetLstRt _paramIn = new GetKPITeamTargetLstRt();

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.ROLETARGETDTL;
            base.TitleName = Lang.typeKPITEAMTARGETLST_Core;
            //SetDtlTitleName(Lang.typeROLETARGETDTL_Core);
            //@@ ModuleTitle = this.TitleName;
            base.Set_ViewModel();
        }

        public override void Preload() {
            _paramIn = ParamIn.bData as GetKPITeamTargetLstRt;
            SetInitSearchPanel();

            TeamLst = UcDepartmentVM.AllTeamResult.Where(m => m.wDeptCode == "DEVELOP").Select(s => new Option() { KeyID = s.RowID, Title = s.wName }).ToList();

            //if (ParamIn.bActionType == ActionType.EDIT) {
            //    LoadData();
            //} 

            //else {
            //    LoadRoleTargetCategory();
            //}

            base.Preload();
        }

        //Search Panel Binding
        //private SearchPanelViewModel _spvm;
        //public SearchPanelViewModel SearchPanelVM {
        //    get {
        //        if (_spvm == null) {
        //            _spvm = new SearchPanelViewModel(this.FunctionCd);
        //            _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();
        //            _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcDepartment, pSeq = 1, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
        //            _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Date, pSeq = 2, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pDateIsShowYearMth = true, pDateIsShowDate = false });
        //            _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcList1, pSeq = 3, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pUcList_ItemList = Share.Global.OptionLst.TeamRoleLst.RoleTargetOptions, pUcList_ItemListName = Lang.wRole, pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single });
        //            _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcList2, pSeq = 4, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pUcList_ItemList = Share.Global.OptionLst.MDTeamLst.Options, pUcList_ItemListName = Lang.txtGroup });

        //        }
        //        return _spvm;
        //    }
        //}

        private UcDepartmentViewModel _UcDepartmentVM;
        public UcDepartmentViewModel UcDepartmentVM {
            get {
                //Load when using control
                if (_UcDepartmentVM == null) {
                    _UcDepartmentVM = new UcDepartmentViewModel();
                }
                return _UcDepartmentVM;
            }
        }

        private UcDateViewModel _UcDateVM;
        public UcDateViewModel UcDateVM {
            get {
                //Load when using control
                if (_UcDateVM == null) {
                    _UcDateVM = new UcDateViewModel();
                    _UcDateVM.IsShowYearMth = true;
                    _UcDateVM.IsShowDate = false;
                }
                return _UcDateVM;
            }
        }

        private List<Option> _TeamLst = new List<Option>();

        public List<Option> TeamLst {
            get {
                return _TeamLst;
            }
            set { Set(() => TeamLst, ref _TeamLst, value); }
        }


        private DataList<GetKPITeamTargetDtlResult> __GetReturnMTargetDtlData_Agent = null;
        public DataList<GetKPITeamTargetDtlResult> GetReturnMTargetDtlData_Agent {
            get {
                return __GetReturnMTargetDtlData_Agent;
            }
            set {
                Set(() => GetReturnMTargetDtlData_Agent, ref __GetReturnMTargetDtlData_Agent, value);
            }
        }

        private DataList<GetKPITeamTargetDtlResult> __GetDevlopTargetDtlData_Agent = null;
        public DataList<GetKPITeamTargetDtlResult> GetDevlopTargetDtlData_Agent {
            get {
                return __GetDevlopTargetDtlData_Agent;
            }
            set {
                Set(() => GetDevlopTargetDtlData_Agent, ref __GetDevlopTargetDtlData_Agent, value);
            }
        }

        private DataList<GetKPITeamTargetDtlResult> __GetReturnMTargetDtlData_Player = null;
        public DataList<GetKPITeamTargetDtlResult> GetReturnMTargetDtlData_Player {
            get {
                return __GetReturnMTargetDtlData_Player;
            }
            set {
                Set(() => GetReturnMTargetDtlData_Player, ref __GetReturnMTargetDtlData_Player, value);
            }
        }

        private DataList<GetKPITeamTargetDtlResult> __GetDevlopTargetDtlData_Player = null;
        public DataList<GetKPITeamTargetDtlResult> GetDevlopTargetDtlData_Player {
            get {
                return __GetDevlopTargetDtlData_Player;
            }
            set {
                Set(() => GetDevlopTargetDtlData_Player, ref __GetDevlopTargetDtlData_Player, value);
            }
        }



        private List<GetKPITeamTargetDtlResult> __TmpDelLst = new List<GetKPITeamTargetDtlResult>();


        private bool __IsCopyLastMthEnabled = true;
        public bool IsCopyLastMthEnabled {
            get {
                return __IsCopyLastMthEnabled;
            }
            set {
                Set(() => IsCopyLastMthEnabled, ref __IsCopyLastMthEnabled, value);
            }
        }

        private DataList<GetKPITeamTargetDtlResult> ReturnMData_Agent = new DataList<GetKPITeamTargetDtlResult>();
        private DataList<GetKPITeamTargetDtlResult> DevelopData_Agent = new DataList<GetKPITeamTargetDtlResult>();

        private DataList<GetKPITeamTargetDtlResult> ReturnMData_Player = new DataList<GetKPITeamTargetDtlResult>();
        private DataList<GetKPITeamTargetDtlResult> DevelopData_Player = new DataList<GetKPITeamTargetDtlResult>();

        private List<GetKPITeamTargetDtlResult> _chgLst = new List<GetKPITeamTargetDtlResult>();


        //Command Function
        public override bool Before_SaveCommand() {
            return OnBeforeSave();
        }

        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }

        private ICommand __CopyLastMthCommand;
        public ICommand CopyLastMthCommand {
            get {
                if (__CopyLastMthCommand == null) {
                    __CopyLastMthCommand = new RelayCommand(() => OnCopyLastMthCommand());
                }
                return __CopyLastMthCommand;
            }
        }

        private ICommand __AddPlayerDTarget;
        public ICommand AddPlayerDTarget {
            get {
                if (__AddPlayerDTarget == null) {
                    __AddPlayerDTarget = new RelayCommand(() => OnAddPlayerDTargetCommand());
                }
                return __AddPlayerDTarget;
            }
        }

        private ICommand __AddPlayerMTarget;
        public ICommand AddPlayerMTarget {
            get {
                if (__AddPlayerMTarget == null) {
                    __AddPlayerMTarget = new RelayCommand(() => OnAddPlayerMTargetCommand());
                }
                return __AddPlayerMTarget;
            }
        }

        private ICommand __AddAgentDTarget;
        public ICommand AddAgentDTarget {
            get {
                if (__AddAgentDTarget == null) {
                    __AddAgentDTarget = new RelayCommand(() => OnAddAgentDTargetCommand());
                }
                return __AddAgentDTarget;
            }
        }

        private ICommand __AddAgentMTarget;
        public ICommand AddAgentMTarget {
            get {
                if (__AddAgentMTarget == null) {
                    __AddAgentMTarget = new RelayCommand(() => OnAddAgentMTargetCommand());
                }
                return __AddAgentMTarget;
            }
        }

        private ICommand __DelPlayerM;
        public ICommand DelPlayerM {
            get {
                if (__DelPlayerM == null) {
                    __DelPlayerM = new RelayCommand<GetKPITeamTargetDtlResult>((param) => OnDelPlayerMCommand(param));
                }
                return __DelPlayerM;
            }
        }

        private ICommand __DelPlayerD;
        public ICommand DelPlayerD {
            get {
                if (__DelPlayerD == null) {
                    __DelPlayerD = new RelayCommand<GetKPITeamTargetDtlResult>((param) => OnDelPlayerDCommand(param));
                }
                return __DelPlayerD;
            }
        }


        private ICommand __DelAgentM;
        public ICommand DelAgentM {
            get {
                if (__DelAgentM == null) {
                    __DelAgentM = new RelayCommand<GetKPITeamTargetDtlResult>((param) => OnDelAgentMCommand(param));
                }
                return __DelAgentM;
            }
        }

        private ICommand __DelAgentD;
        public ICommand DelAgentD {
            get {
                if (__DelAgentD == null) {
                    __DelAgentD = new RelayCommand<GetKPITeamTargetDtlResult>((param) => OnDelAgentDCommand(param));
                }
                return __DelAgentD;
            }
        }




        #region Function
        private async void OnCopyLastMthCommand() {
            string _LastYearMth = new DateTime(Int16.Parse(UcDateVM.wYear), Int16.Parse(UcDateVM.wMonth), 1).AddMonths(-1).ToString(ConstantString.STR_DATE_YEARMTH);
            if (UcDepartmentVM.wDepartmentRid == null || UcDepartmentVM.wDepartmentRid == 0) {

                ShowMessage(DialogType.Error, Lang.global_msgInfoPlsChoose + Lang.global_txtDept);
                return;
            }

            try {
                IsBusy = true;

                GetKPITeamTargetDtlRp _u = await _repository.GetKPITeamTargetDtlAsync(new GetKPITeamTargetLstRt() {
                    pDeptRID = UcDepartmentVM.wDepartmentRid,
                    pYearMth = _LastYearMth

                });


                if (_u.wRecordCount > 0) {


                    (from p in _u.wLst select p).ToList()
                                    .ForEach(x => {
                                        x.RowID = 0;
                                        x.wStatus = 'A';
                                        x.wYearMth = UcDateVM.wYear + UcDateVM.wMonth;
                                        x.wUpdBy = 0;
                                        x.wAmount = 0;
                                        x.wUpdByName = string.Empty;
                                        x.wUpdDt = DateTime.MinValue;
                                        x.RecordState = "I";
                                    });

                    GetReturnMTargetDtlData_Agent = new DataList<GetKPITeamTargetDtlResult>(_u.wLst.Where(x => x.wType == "KPI_RETURNM" && x.wGroupID == "AGENT"));
                    GetDevlopTargetDtlData_Agent = new DataList<GetKPITeamTargetDtlResult>(_u.wLst.Where(x => x.wType == "KPI_DEVELOP" && x.wGroupID == "AGENT"));
                    GetReturnMTargetDtlData_Player = new DataList<GetKPITeamTargetDtlResult>(_u.wLst.Where(x => x.wType == "KPI_RETURNM" && x.wGroupID == "PLAYER"));
                    GetDevlopTargetDtlData_Player = new DataList<GetKPITeamTargetDtlResult>(_u.wLst.Where(x => x.wType == "KPI_DEVELOP" && x.wGroupID == "PLAYER"));


                    IsCopyLastMthEnabled = false;


                } else {
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }

            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private async void LoadData() {
            try {
                IsBusy = true;

                GetKPITeamTargetDtlRp _u = await _repository.GetKPITeamTargetDtlAsync(new GetKPITeamTargetLstRt() {
                    pDeptRID = UcDepartmentVM.wDepartmentRid,
                    pYearMth = UcDateVM.wYearMth

                });

                if (_u.wRecordCount > 0) {
                    GetReturnMTargetDtlData_Agent = new DataList<GetKPITeamTargetDtlResult>(_u.wLst.Where(x => x.wType.Contains("KPI_RETURNM") && x.wGroupID == "AGENT"));
                    GetDevlopTargetDtlData_Agent = new DataList<GetKPITeamTargetDtlResult>(_u.wLst.Where(x => x.wType.Contains("KPI_DEVELOP") && x.wGroupID == "AGENT"));

                    GetReturnMTargetDtlData_Player = new DataList<GetKPITeamTargetDtlResult>(_u.wLst.Where(x => x.wType.Contains("KPI_RETURNM") && x.wGroupID == "PLAYER"));
                    GetDevlopTargetDtlData_Player = new DataList<GetKPITeamTargetDtlResult>(_u.wLst.Where(x => x.wType.Contains("KPI_DEVELOP") && x.wGroupID == "PLAYER"));

                    // LoadRoleTargetCategory();



                    IsCopyLastMthEnabled = false;
                    ParamIn.bActionType = ActionType.EDIT;
                    //if (SearchPanelVM != null)
                    //    SearchPanelVM.ShowShortSearchPanel();
                } else {

                    IsCopyLastMthEnabled = true;
                    ParamIn.bActionType = ActionType.INSERT;
                    //GetNewData();

                    GetReturnMTargetDtlData_Agent = new DataList<GetKPITeamTargetDtlResult>();
                    GetDevlopTargetDtlData_Agent = new DataList<GetKPITeamTargetDtlResult>();

                    GetReturnMTargetDtlData_Player = new DataList<GetKPITeamTargetDtlResult>();
                    GetDevlopTargetDtlData_Player = new DataList<GetKPITeamTargetDtlResult>();
                }

            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private bool OnBeforeSave() {
            ReturnMData_Agent = GetReturnMTargetDtlData_Agent.GetChange();
            DevelopData_Agent = GetDevlopTargetDtlData_Agent.GetChange();

            ReturnMData_Player = GetReturnMTargetDtlData_Player.GetChange();
            DevelopData_Player = GetDevlopTargetDtlData_Player.GetChange();

            _chgLst = new List<GetKPITeamTargetDtlResult>();

            foreach (var item in ReturnMData_Agent) {

                GetKPITeamTargetDtlResult data = new GetKPITeamTargetDtlResult() {
                    RowID = item.RowID,
                    wGroupID = "AGENT",
                    wYearMth = item.wYearMth,
                    wDeptRid = item.wDeptRid,
                    wPoint = item.wPoint,
                    wTarget = item.wTarget,
                    wTeamRid = item.wTeamRid,
                    wAmount = item.wAmount,
                    wType = item.wType,
                    wStatus = item.wStatus,
                    wUpdBy = 0,
                    wUpdDt = item.wUpdDt,
                    wKPIType = "RollComm_MD",
                    RecordState = item.RecordState
                };
                _chgLst.Add(data);
            }

            foreach (var item in DevelopData_Agent) {

                GetKPITeamTargetDtlResult data = new GetKPITeamTargetDtlResult() {
                    RowID = item.RowID,
                    wGroupID = "AGENT",
                    wYearMth = item.wYearMth,
                    wDeptRid = item.wDeptRid,
                    wPoint = item.wPoint,
                    wTarget = item.wTarget,
                    wTeamRid = item.wTeamRid,
                    wAmount = item.wAmount,
                    wType = item.wType,
                    wStatus = item.wStatus,
                    wUpdBy = 0,
                    wUpdDt = item.wUpdDt,
                    wKPIType = "RollComm_MD",
                    RecordState = item.RecordState
                };
                _chgLst.Add(data);
            }

            foreach (var item in ReturnMData_Player) {

                GetKPITeamTargetDtlResult data = new GetKPITeamTargetDtlResult() {
                    RowID = item.RowID,
                    wGroupID = "PLAYER",
                    wYearMth = item.wYearMth,
                    wDeptRid = item.wDeptRid,
                    wPoint = item.wPoint,
                    wTarget = item.wTarget,
                    wTeamRid = item.wTeamRid,
                    wAmount = item.wAmount,
                    wType = item.wType,
                    wStatus = item.wStatus,
                    wUpdBy = 0,
                    wUpdDt = item.wUpdDt,
                    wKPIType = "RollComm_MD",
                    RecordState = item.RecordState
                };
                _chgLst.Add(data);
            }


            foreach (var item in DevelopData_Player) {

                GetKPITeamTargetDtlResult data = new GetKPITeamTargetDtlResult() {
                    RowID = item.RowID,
                    wGroupID = "PLAYER",
                    wYearMth = item.wYearMth,
                    wDeptRid = item.wDeptRid,
                    wPoint = item.wPoint,
                    wTarget = item.wTarget,
                    wTeamRid = item.wTeamRid,
                    wAmount = item.wAmount,
                    wType = item.wType,
                    wStatus = item.wStatus,
                    wUpdBy = 0,
                    wUpdDt = item.wUpdDt,
                    wKPIType = "RollComm_MD",
                    RecordState = item.RecordState
                };
                _chgLst.Add(data);
            }

            return Validation(_chgLst);
        }

        private bool Validation(GetKPITeamTargetDtlResult _obj) {
            Dictionary<string, bool> _toChk = new Dictionary<string, bool>();
            _toChk.Add(string.Format("{0} {1}", Lang.global_txtTeam, Lang.global_txtIsRequired), _obj.wTeamRid == 0);

            return DoValidation(_toChk);
        }

        private bool Validation(List<GetKPITeamTargetDtlResult> _lst) {
            Dictionary<string, bool> _toChk = new Dictionary<string, bool>();
            _toChk.Add(string.Format("{0} {1}", Lang.global_txtTeam, Lang.global_txtIsRequired), _lst.Any(o => o.wTeamRid == 0));

            return DoValidation(_toChk);
        }

        private async void SaveData() {

            if (UcDepartmentVM.wDepartmentRid == null || UcDepartmentVM.wDepartmentRid == 0) {

                ShowMessage(DialogType.Error, Lang.global_msgInfoPlsChoose + Lang.global_txtDept);
                return;
            }

            IsBusy = true;
            try {

                _chgLst.ForEach(e => e.wUpdBy = UpdateUserRid ?? 0);

                foreach (var item in __TmpDelLst) {
                    _chgLst.Where(x => x.RowID == item.RowID).ToList().ForEach(
                         u => {
                             u.RecordState = "T";
                         });
                    //GetKPITeamTargetDtlResult data = new GetKPITeamTargetDtlResult() {
                    //    RowID = item.RowID,
                    //    wGroupID = item.wGroupID,
                    //    wYearMth = item.wYearMth,
                    //    wDeptRid = item.wDeptRid,
                    //    wPoint = item.wPoint,
                    //    wTarget = item.wTarget,
                    //    wTeamRid = item.wTeamRid,
                    //    wType = item.wType,
                    //    wStatus = 'T',
                    //    wUpdBy = UpdateUserRid ?? 0,
                    //    wUpdDt = item.wUpdDt,
                    //    wKPIType = item.wGroupID,
                    //    RecordState = "U"
                    //};
                    //_chgLst.Add(data);
                }


                SetKPITeamTargetRp _u = await _repository.SetKPITeamTargetAsync(new SetKPITeamTargetRt() {
                    bMainCompNo = LoginInfo.wCompMainNo,
                    pData = _chgLst.OrderBy(o => o.RecordState).ToArray()
                });

                if (_u.ErrCode == 0) {
                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                    LoadData();
                    __TmpDelLst.Clear();
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + _u.msg);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);

            } finally {
                IsBusy = false;
            }
        }

        private void SetInitSearchPanel() {
            UcDepartmentVM.PropertyChanged += UcDepartmentVM_PropertyChanged;
            UcDateVM.PropertyChanged += UcDateVM_PropertyChanged;


            // 部門, 小組, 組員
            UcDepartmentVM.wDepartmentRid = _paramIn.pDeptRID;
            UcDepartmentVM.IsShowTeamMember = false;
            UcDepartmentVM.IsShowDepartment = true;
            UcDepartmentVM.IsShowTeam = false;
            UcDepartmentVM.IsShowAllDepartment = false;
            UcDateVM.wYearMth = _paramIn.pYearMth;

        }

        private void UcDateVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wYear":
                case "wMonth":
                    LoadData();
                    break;
            }
        }

        private void UcDepartmentVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wDepartmentRid":
                    LoadData();
                    break;
            }
        }

        //private void LoadRoleTargetCategory() {
        //    ResourceManager _langManager = new ResourceManager(typeof(Lang));
        //    List<UcRoleTargetSettingViewModel> _tmpLst = new List<UcRoleTargetSettingViewModel>();

        //    if (GetRoleTargetDtlData == null) GetRoleTargetDtlData = new DataList<GetRoleTargetDtlResult>();

        //    foreach (var _cat in _RoleTargetCategory) {
        //        _tmpLst.Add(new UcRoleTargetSettingViewModel {
        //            wCategoryTitle = _langManager.GetString("txtRT" + _cat.ToString()),
        //            RoleTargetOptionLst = RoleTargetTypeLst.AllOptions.Where(m => m.Type == _cat.ToString()).ToList(),
        //            paramIn = new GetRoleTargetRt() {
        //                pDeptRid = UcDepartmentVM.wDepartmentRid,
        //                pYearMth = UcDateVM.wYearMth,
        //                pRole = TeamRoleLstVM.SelectedItem.Key
        //            },
        //            GetRoleTargetDtlData = new DataList<GetRoleTargetDtlResult>(GetRoleTargetDtlData.Where(m => m.wCategory == _cat.ToString()).OrderBy(o => o.wUpdDt).ThenBy(t => t.wType).ToList())
        //        });
        //    }

        //    RoleTargetSettingLst = new ObservableCollection<UcRoleTargetSettingViewModel>(_tmpLst);

        //}

        private void GetNewData() {
            DataList<GetKPITeamTargetDtlResult> ReturnMTargetDtlData = new DataList<GetKPITeamTargetDtlResult>();
            DataList<GetKPITeamTargetDtlResult> DevelopTargetDtlData = new DataList<GetKPITeamTargetDtlResult>();

            foreach (var item in RoleTargetTypeLst.ReturnMOptions) {

                ReturnMTargetDtlData.Add(new GetKPITeamTargetDtlResult {
                    RowID = 0,
                    wDeptRid = _paramIn.pDeptRID,
                    wKPIType = "RollComm_MD",
                    wStatus = 'A',
                    wPoint = 0,
                    wTarget = 0,
                    wAmount = 0,
                    wTeamRid = 0,
                    wType = item.Key,
                    wYearMth = _paramIn.pYearMth,
                    RecordState = "I"
                });



            }
            GetReturnMTargetDtlData_Agent = ReturnMTargetDtlData;
            RaisePropertyChanged("GetReturnMTargetDtlData");

            foreach (var item in RoleTargetTypeLst.DevelopOptions) {

                DevelopTargetDtlData.Add(new GetKPITeamTargetDtlResult {
                    RowID = 0,
                    wDeptRid = _paramIn.pDeptRID,
                    wKPIType = "RollComm_MD",
                    wStatus = 'A',
                    wPoint = 0,
                    wTarget = 0,
                    wAmount = 0,
                    wTeamRid = 0,
                    wType = item.Key,
                    wYearMth = _paramIn.pYearMth,
                    RecordState = "I"
                });



            }
            GetDevlopTargetDtlData_Agent = DevelopTargetDtlData;
            RaisePropertyChanged("GetDevlopTargetDtlData");

        }

        private void OnAddPlayerDTargetCommand() {
            if (GetDevlopTargetDtlData_Player == null)
                GetDevlopTargetDtlData_Player = new DataList<GetKPITeamTargetDtlResult>();

            GetDevlopTargetDtlData_Player.Add(new GetKPITeamTargetDtlResult {
                RowID = 0,
                wGroupID = "PLAYER",
                wDeptRid = UcDepartmentVM.wDepartmentRid,
                wKPIType = "RollComm_MD",
                wStatus = 'A',
                wPoint = 0,
                wTarget = 0,
                wAmount = 0,
                wTeamRid = 0,
                wType = "KPI_DEVELOP",
                wYearMth = UcDateVM.wYearMth,
                RecordState = "I"
            });
        }

        private void OnAddPlayerMTargetCommand() {
            if (GetReturnMTargetDtlData_Player == null)
                GetReturnMTargetDtlData_Player = new DataList<GetKPITeamTargetDtlResult>();

            GetReturnMTargetDtlData_Player.Add(new GetKPITeamTargetDtlResult {
                RowID = 0,
                wGroupID = "PLAYER",
                wDeptRid = UcDepartmentVM.wDepartmentRid,
                wKPIType = "RollComm_MD",
                wStatus = 'A',
                wPoint = 0,
                wTarget = 0,
                wAmount = 0,
                wTeamRid = 0,
                wType = "KPI_RETURNM",
                wYearMth = UcDateVM.wYearMth,
                RecordState = "I"
            });
        }

        private void OnAddAgentDTargetCommand() {
            if (GetDevlopTargetDtlData_Agent == null)
                GetDevlopTargetDtlData_Agent = new DataList<GetKPITeamTargetDtlResult>();

            GetDevlopTargetDtlData_Agent.Add(new GetKPITeamTargetDtlResult {
                RowID = 0,
                wGroupID = "AGENT",
                wDeptRid = UcDepartmentVM.wDepartmentRid,
                wKPIType = "RollComm_MD",
                wStatus = 'A',
                wPoint = 0,
                wTarget = 0,
                wAmount = 0,
                wTeamRid = 0,
                wType = "KPI_DEVELOP",
                wYearMth = UcDateVM.wYearMth,
                RecordState = "I"
            });
        }

        private void OnAddAgentMTargetCommand() {
            if (GetReturnMTargetDtlData_Agent == null)
                GetReturnMTargetDtlData_Agent = new DataList<GetKPITeamTargetDtlResult>();

            GetReturnMTargetDtlData_Agent.Add(new GetKPITeamTargetDtlResult {
                RowID = 0,
                wGroupID = "AGENT",
                wDeptRid = UcDepartmentVM.wDepartmentRid,
                wKPIType = "RollComm_MD",
                wStatus = 'A',
                wPoint = 0,
                wTarget = 0,
                wAmount = 0,
                wTeamRid = 0,
                wType = "KPI_RETURNM",
                wYearMth = UcDateVM.wYearMth,
                RecordState = "I"
            });
        }

        private void OnDelAgentMCommand(GetKPITeamTargetDtlResult param) {
            GetReturnMTargetDtlData_Agent.Remove(param);

            if (param.RowID != 0)
                __TmpDelLst.Add(param);
        }
        private void OnDelAgentDCommand(GetKPITeamTargetDtlResult param) {
            GetDevlopTargetDtlData_Agent.Remove(param);

            if (param.RowID != 0)
                __TmpDelLst.Add(param);
        }
        private void OnDelPlayerMCommand(GetKPITeamTargetDtlResult param) {
            GetReturnMTargetDtlData_Player.Remove(param);

            if (param.RowID != 0)
                __TmpDelLst.Add(param);
        }

        private void OnDelPlayerDCommand(GetKPITeamTargetDtlResult param) {
            GetDevlopTargetDtlData_Player.Remove(param);

            if (param.RowID != 0)
                __TmpDelLst.Add(param);
        }
        #endregion

    }
}
