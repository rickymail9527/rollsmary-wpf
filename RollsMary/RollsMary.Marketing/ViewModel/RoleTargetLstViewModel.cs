using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Marketing.MarketingService;
using RollsMary.Marketing.Service;
using RollsMary.Marketing.View;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.Marketing.ViewModel {
    public class RoleTargetLstViewModel : ViewModelBase {

        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (_UcPagerVM != null) {
                _UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                _UcPagerVM.Cleanup();
            }
            _spvm.Cleanup();
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<RoleTargetLstViewModel>(TypeKey);
        }

        private MarketingRepository _repository = new MarketingRepository();
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.ROLETARGETLST;
            base.TitleName = Lang.typeROLETARGETLST_Core;
            //@@ModuleTitle = this.TitleName;
            base.Set_ViewModel();
        }

        public override void Preload() {
            Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();
        }

        private ObservableCollection<GetRoleTargetLst_ByHeaderResult> _RoleTargetLst_ByHeaderResult;
        public ObservableCollection<GetRoleTargetLst_ByHeaderResult> RoleTargetLst_ByHeaderResult { get { return _RoleTargetLst_ByHeaderResult; } set { Set(() => RoleTargetLst_ByHeaderResult, ref _RoleTargetLst_ByHeaderResult, value); } }

        //Search Panel Binding
        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcDepartment, pSeq = 1, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Date, pSeq = 2, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pDateIsShowYearMth = true, pDateIsShowDate = false });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcList1, pSeq = 3, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pUcList_ItemList = Share.Global.OptionLst.TeamRoleLst.RoleTargetOptionsAll, pUcList_ItemListName = Lang.wRole, pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcList2, pSeq = 4, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pUcList_ItemList = Share.Global.OptionLst.MDTeamLst.OptionsAll, pUcList_ItemListName = Lang.txtGroup });

                    SetInitSearchPanel();
                }
                return _spvm;
            }
        }

        private UcPagerViewModel _UcPagerVM;

        public UcPagerViewModel UcPagerVM {
            get {
                if (_UcPagerVM == null) {
                    _UcPagerVM = new UcPagerViewModel();
                    _UcPagerVM.PageSize = 20;
                    _UcPagerVM.PageNum = 1;
                    _UcPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;
                }
                return _UcPagerVM;
            }
        }

        private bool _IsEnableAdd {
            get {
                return !string.IsNullOrEmpty(_spvm.UcList2VM.SelectedItem.Key) &&
                    !string.IsNullOrEmpty(_spvm.UcList1VM.SelectedItem.Key) &&
                    !string.IsNullOrEmpty(_spvm.UcDateVM.wYearMth) &&
                    _spvm.UcDepartmentVM.wDepartmentRid != 0;
            }
        }

        //Command Function
        //Just override the command which you use.
        public override void Run_ResetCommand() {
            if (_spvm != null) {
                _spvm.Reset();
            }
            Run_Base_Command(CommandLst.SearchCommand);
            base.Run_ResetCommand();
        }

        public override bool Before_SearchCommand() {
            SearchStr = _spvm.GetSearchStr();

            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            SearchStr_Org = _spvm.GetSearchStr();
            _UcPagerVM.PageNum = 1;
            base.Run_SearchCommand();
        }

        public override void Run_AddCommand() {
            if (!_IsEnableAdd) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Format("{0}, {1}, {2}, {3}", Lang.global_txtDept, Lang.txtYearMth, Lang.wRole, Lang.txtGroup)));
                return;
            }

            Check_ActionCodeProcess("INSERT", new ModelBase() {
                bData = new GetRoleTargetRt {
                    pDeptRid = _spvm.UcDepartmentVM.wDepartmentRid,
                    pYearMth = _spvm.UcDateVM.wYearMth,
                    pRole = _spvm.UcList1VM.SelectedItem.Key,
                    pGroupID = _spvm.UcList2VM.SelectedItem.Key
                },
                bActionType = ActionType.INSERT
            });

            base.Run_AddCommand();
        }

        //public override void Run_ListViewExportCommand(object pListView) {
        //    base.Base_ListViewExport<GetRoleTargetLst_ByHeaderResult>(pListView);
        //}

        //Grid Command
        private ICommand _editGrid;
        public ICommand editGrid {
            get {
                if (_editGrid == null) {
                    _editGrid = new RelayCommand<object>((param) => EditData(param));
                }
                return _editGrid;
            }
        }

        #region Function

        private async void LoadData() {
            IsBusy = true;
            try {
                GetRoleTargetRt _rt = new GetRoleTargetRt() {
                    pDeptRid = _spvm.UcDepartmentVM.wDepartmentRid,
                    pYearMth = _spvm.UcDateVM.wYearMth,
                    pRole = _spvm.UcList1VM.SelectedItem.Key,
                    pGroupID = _spvm.UcList2VM.SelectedItem.Key,
                    bPageNum = _UcPagerVM.PageNum,
                    bPageSize = _UcPagerVM.PageSize
                };
                GetRoleTargetLst_ByHeaderRp _u = await _repository.GetRoleTargetLst_ByHeaderAsync(_rt);
                //_ucCustomerLstVM.wAgentCodeIn = _ucAgentVM.wAgentCodeIn;
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        RoleTargetLst_ByHeaderResult = new ObservableCollection<GetRoleTargetLst_ByHeaderResult>(_u.wLst);
                        _UcPagerVM.RecordCount = RoleTargetLst_ByHeaderResult.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                        if (_spvm != null) {
                            _spvm.ShowShortSearchPanel();
                        }
                    } else {
                        _UcPagerVM.RecordCount = 0;
                        if (RoleTargetLst_ByHeaderResult != null)
                            RoleTargetLst_ByHeaderResult.Clear();

                        _UcPagerVM.RecordCount = 0;
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } finally {
                IsBusy = false;
            }
        }


        private void EditData(object pRecord) {
            var _r = ((GetRoleTargetLst_ByHeaderResult)pRecord);
            Check_ActionCodeProcess("EDIT", new ModelBase() {
                bData = new GetRoleTargetRt { pDeptRid = _r.wDeptRid, pYearMth = _r.wYearMth, pRole = _r.wRole, pGroupID = _r.wGroupID },
                bActionType = ActionType.EDIT
            });
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            CreatePage(typeof(RoleTargetDtlView).Module.Name, typeof(RoleTargetDtlView).FullName, ViewModelCode.ROLETARGETDTL, pParam, pParam.bActionType);
        }

        void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    if (SearchStr_Org != _spvm.GetSearchStr()) {
                        Run_Base_Command(CommandLst.SearchCommand);
                    } else {
                        LoadData();
                    }
                    break;
            }
        }

        private void SetInitSearchPanel() {
            //_spvm.UcDepartmentVM.PropertyChanged += UcDepartmentVM_PropertyChanged;
            //_spvm.UcDateVM.PropertyChanged += UcDateVM_PropertyChanged;
            //_spvm.UcList1VM.PropertyChanged += UcList1VM_PropertyChanged;
            //_spvm.UcList2VM.PropertyChanged += UcList2VM_PropertyChanged;

            // 部門, 小組, 組員
            _spvm.UcDepartmentVM.wDepartmentRid = 0;
            _spvm.UcDepartmentVM.IsShowTeamMember = false;
            _spvm.UcDepartmentVM.IsShowDepartment = true;
            _spvm.UcDepartmentVM.IsShowTeam = false;

            _spvm.UcDateVM.wYearMth = LoginInfo.wYearMth;
        }

        //private void UcList2VM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
        //    switch (e.PropertyName) {
        //        case "SelectedItem":
        //            Set_CommandEnable(CommandLst.AddCommand, _IsEnableAdd);
        //            break;
        //    }
        //}

        //private void UcList1VM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
        //    switch (e.PropertyName) {
        //        case "SelectedItem":
        //            Set_CommandEnable(CommandLst.AddCommand, _IsEnableAdd);
        //            break;
        //    }
        //}

        //private void UcDateVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
        //    switch (e.PropertyName) {
        //        case "wYearMth":
        //            Set_CommandEnable(CommandLst.AddCommand, _IsEnableAdd);
        //            break;
        //    }
        //}

        //private void UcDepartmentVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
        //    switch (e.PropertyName) {
        //        case "wDepartmentRid":
        //            Set_CommandEnable(CommandLst.AddCommand, _IsEnableAdd);
        //            break;
        //    }
        //}
        #endregion

    }
}