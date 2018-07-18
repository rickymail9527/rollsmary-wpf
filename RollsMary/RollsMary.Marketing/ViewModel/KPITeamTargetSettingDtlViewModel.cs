using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Marketing.MarketingService;
using RollsMary.Marketing.Service;
using RollsMary.Marketing.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Resources;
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
            if (TeamRoleLstVM != null) {
                TeamRoleLstVM.Cleanup();
            }
            if (GroupIDLstVM != null) {
                GroupIDLstVM.Cleanup();
            }

            foreach (var item in RoleTargetSettingLst) {
                if (item != null) {
                    item.Cleanup();
                }
            }

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<RoleTargetDtlViewModel>(TypeKey);
        }

        private MarketingRepository _repository = new MarketingRepository();
        private GetRoleTargetRt _paramIn = new GetRoleTargetRt();

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.ROLETARGETDTL;
            base.TitleName = Lang.typeROLETARGETDTL_Core;
            //SetDtlTitleName(Lang.typeROLETARGETDTL_Core);
            //@@ ModuleTitle = this.TitleName;
            base.Set_ViewModel();
        }

        public override void Preload() {
            _paramIn = ParamIn.bData as GetRoleTargetRt;
            SetInitSearchPanel();

            if (ParamIn.bActionType == ActionType.EDIT) {
                LoadData();
            } else {
                LoadRoleTargetCategory();
            }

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

        private UcListViewModel _TeamRoleLstVM;
        public UcListViewModel TeamRoleLstVM {
            get {
                //Load when using control
                if (_TeamRoleLstVM == null) {
                    _TeamRoleLstVM = new UcListViewModel();
                    _TeamRoleLstVM.ItemList = TeamRoleLst.RoleTargetOptions;
                    _TeamRoleLstVM.ItemListName = Lang.wRole;
                }
                return _TeamRoleLstVM;
            }
        }

        private UcListViewModel _GroupIDLstVM;
        public UcListViewModel GroupIDLstVM {
            get {
                //Load when using control
                if (_GroupIDLstVM == null) {
                    _GroupIDLstVM = new UcListViewModel();
                    _GroupIDLstVM.ItemList = MDTeamLst.Options;
                    _GroupIDLstVM.ItemListName = Lang.txtGroup;
                }
                return _GroupIDLstVM;
            }
        }

        private List<MDRoleTargetCategory> _RoleTargetCategory {
            get {
                return Enum.GetValues(typeof(MDRoleTargetCategory)).Cast<MDRoleTargetCategory>().ToList();
            }
        }

        private DataList<GetRoleTargetDtlResult> __GetRoleTargetDtlData = null;
        public DataList<GetRoleTargetDtlResult> GetRoleTargetDtlData {
            get {
                return __GetRoleTargetDtlData;
            }
            set {
                Set(() => GetRoleTargetDtlData, ref __GetRoleTargetDtlData, value);
            }
        }

        private ObservableCollection<UcRoleTargetSettingViewModel> __RoleTargetSettingLst = null;
        public ObservableCollection<UcRoleTargetSettingViewModel> RoleTargetSettingLst {
            get {
                return __RoleTargetSettingLst;
            }
            set {
                Set(() => RoleTargetSettingLst, ref __RoleTargetSettingLst, value);
            }
        }

        private bool __IsCopyLastMthEnabled = true;
        public bool IsCopyLastMthEnabled {
            get {
                return __IsCopyLastMthEnabled;
            }
            set {
                Set(() => IsCopyLastMthEnabled, ref __IsCopyLastMthEnabled, value);
            }
        }


        //Command Function
        public override bool Before_SaveCommand() {
            //if (RoleTargetResult.wCompNo == null || string.IsNullOrEmpty(RoleTargetResult.wCName)) {
            //    ShowMessage(DialogType.Caution, Lang.global_msgMissData);
            //    return false;
            //}

            return base.Before_SaveCommand();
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

        #region Function
        private async void OnCopyLastMthCommand() {
            string _LastYearMth = new DateTime(Int16.Parse(UcDateVM.wYear), Int16.Parse(UcDateVM.wMonth), 1).AddMonths(-1).ToString(ConstantString.STR_DATE_YEARMTH);

            try {
                IsBusy = true;

                GetRoleTargetDtlRp _u = await _repository.GetRoleTargetDtlAsync(new GetRoleTargetRt() {
                    pDeptRid = UcDepartmentVM.wDepartmentRid,
                    pYearMth = _LastYearMth,
                    pRole = TeamRoleLstVM.SelectedItem.Key,
                    pGroupID = GroupIDLstVM.SelectedItem.Key
                });

                if (_u.wRecordCount > 0) {
                    GetRoleTargetDtlData = new DataList<GetRoleTargetDtlResult>(_u.wLst.Join(RoleTargetTypeLst.AllOptions,
                        l => l.wType,
                        t => t.Key,
                        (l, t) => {
                            l.RowID = 0;
                            l.wCategory = t.Type;
                            l.wYearMth = UcDateVM.wYearMth;
                            l.wUpdBy = 0;
                            l.wUpdByName = "";
                            l.wUpdDt = DateTime.Now;
                            l.RecordState = "I";
                            return l;
                        }));

                    LoadRoleTargetCategory();

                    //if (SearchPanelVM != null)
                    //    SearchPanelVM.ShowShortSearchPanel();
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

                GetRoleTargetDtlRp _u = await _repository.GetRoleTargetDtlAsync(new GetRoleTargetRt() {
                    pDeptRid = UcDepartmentVM.wDepartmentRid,
                    pYearMth = UcDateVM.wYearMth,
                    pRole = TeamRoleLstVM.SelectedItem.Key,
                    pGroupID = GroupIDLstVM.SelectedItem.Key
                });

                if (_u.wRecordCount > 0) {
                    GetRoleTargetDtlData = new DataList<GetRoleTargetDtlResult>(_u.wLst.Join(RoleTargetTypeLst.AllOptions, l => l.wType, t => t.Key, (l, t) => { l.wCategory = t.Type; return l; }));
                    LoadRoleTargetCategory();

                    IsCopyLastMthEnabled = false;
                    ParamIn.bActionType = ActionType.EDIT;
                    //if (SearchPanelVM != null)
                    //    SearchPanelVM.ShowShortSearchPanel();
                } else {
                    GetRoleTargetDtlData = new DataList<GetRoleTargetDtlResult>();
                    LoadRoleTargetCategory();

                    IsCopyLastMthEnabled = true;
                    ParamIn.bActionType = ActionType.INSERT;
                }

            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private async void SaveData() {
            IsBusy = true;
            try {
                List<GetRoleTargetDtlResult> _chgLst = new List<GetRoleTargetDtlResult>();

                foreach (var _dtl in RoleTargetSettingLst) {
                    var _tmp = _dtl.GetChanges();
                    _chgLst.AddRange(_tmp);
                }

                foreach (var item in _chgLst) {
                    item.wUpdBy = UpdateUserRid ?? 0;
                }

                SetRoleTargetSetRp _u = await _repository.SetRoleTargetSetAsync(new SetRoleTargetSetRt() {
                    bMainCompNo = LoginInfo.wCompMainNo,
                    pData = _chgLst.OrderBy(o => o.RecordState).ToArray()
                });

                if (_u.ErrCode == 0) {
                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                    LoadData();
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
            TeamRoleLstVM.PropertyChanged += TeamRoleLstVM_PropertyChanged;
            GroupIDLstVM.PropertyChanged += GroupIDLstVM_PropertyChanged;
            // 部門, 小組, 組員
            UcDepartmentVM.wDepartmentRid = _paramIn.pDeptRid;
            UcDepartmentVM.IsShowTeamMember = false;
            UcDepartmentVM.IsShowDepartment = true;
            UcDepartmentVM.IsShowTeam = false;
            UcDepartmentVM.IsShowAllDepartment = false;

            UcDateVM.wYearMth = _paramIn.pYearMth;
            TeamRoleLstVM.SelectedValue = _paramIn.pRole;
            GroupIDLstVM.SelectedValue = _paramIn.pGroupID;
        }

        private void GroupIDLstVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "SelectedItem":
                    LoadData();
                    break;
            }
        }

        private void TeamRoleLstVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "SelectedItem":
                    LoadData();
                    break;
            }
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

        private void LoadRoleTargetCategory() {
            ResourceManager _langManager = new ResourceManager(typeof(Lang));
            List<UcRoleTargetSettingViewModel> _tmpLst = new List<UcRoleTargetSettingViewModel>();

            if (GetRoleTargetDtlData == null) GetRoleTargetDtlData = new DataList<GetRoleTargetDtlResult>();

            foreach (var _cat in _RoleTargetCategory) {
                _tmpLst.Add(new UcRoleTargetSettingViewModel {
                    wCategoryTitle = _langManager.GetString("txtRT" + _cat.ToString()),
                    RoleTargetOptionLst = RoleTargetTypeLst.AllOptions.Where(m => m.Type == _cat.ToString()).ToList(),
                    paramIn = new GetRoleTargetRt() {
                        pDeptRid = UcDepartmentVM.wDepartmentRid,
                        pYearMth = UcDateVM.wYearMth,
                        pRole = TeamRoleLstVM.SelectedItem.Key,
                        pGroupID = GroupIDLstVM.SelectedItem.Key
                    },
                    GetRoleTargetDtlData = new DataList<GetRoleTargetDtlResult>(GetRoleTargetDtlData.Where(m => m.wCategory == _cat.ToString()).OrderBy(o => o.wUpdDt).ThenBy(t => t.wType).ToList())
                });
            }

            RoleTargetSettingLst = new ObservableCollection<UcRoleTargetSettingViewModel>(_tmpLst);

        }

        #endregion

    }
}
