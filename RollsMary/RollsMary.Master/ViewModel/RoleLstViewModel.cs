using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Controls;
using System.Windows.Input;
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Master.MasterService;
using RollsMary.Master.Model;
using RollsMary.Master.Service;
using RollsMary.Master.View;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;

namespace RollsMary.Master.ViewModel {
    public class RoleLstViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (_UcPagerVM != null) {
                _UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                _UcPagerVM.Cleanup();
            }
            _spvm.Cleanup();
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<RoleLstViewModel>(TypeKey);
        }

        #region private properties
        private IMasterRepository _repository;
        #endregion

        public RoleLstViewModel(IMasterRepository repository) {
            _repository = repository;
        }

        #region getters and setters
        private ObservableCollection<GetRoleListResult> _RoleListResult;
        public ObservableCollection<GetRoleListResult> RoleListResult {
            get { return _RoleListResult; }
            set { Set(() => RoleListResult, ref _RoleListResult, value); }
        }

        //Search Panel Binding
        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();

                    //_spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.CurrCode, pSeq = 1, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Text1, pSeq = 6, pText_Text = Lang.wName, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                }
                return _spvm;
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

        #endregion

        #region "Command"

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

        private ICommand __UsrLstCommand;
        public ICommand UsrLstCommand {

            get {
                if (__UsrLstCommand == null) {
                    __UsrLstCommand = new RelayCommand<object>((param) => UsrLst_Data(param));
                }
                return __UsrLstCommand;
            }
        }

        #endregion  "Command"


        #region "public Function"
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.ROLELST;
            TitleName = Lang.txtRoleLst;
            //@@ModuleTitle = this.TitleName;
            base.Set_ViewModel();
        }


        public override void Preload() {
            Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();
        }
        //Command Function
        public override void Run_AddCommand() {
            ModelBase _param = new EditRoleMessage() { RowId = -1, bActionType = ActionType.INSERT, pActionType = 'I' };
            CreatePageRoleDtl(_param);
            base.Run_AddCommand();
        }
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
            //LoadData();   
            _UcPagerVM.PageNum = 1;
            base.Run_SearchCommand();
        }

        //public override void Run_ListViewExportCommand(object pListView) {
        //    base.Base_ListViewExport<GetRoleListResult>(pListView);
        //}

        public async override void Run_ListViewExportAllCommand(object pListView) {
            IsBusy = true;
            try {
                GetRoleRt _rt = new GetRoleRt() { bPageNum = 1, bPageSize = int.MaxValue, pTitle = _spvm.wText1, pUserLineGrp = LoginInfo.wLineGrp };
                GetRoleLstRp _u = await _repository.GetRoleLst(_rt);
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        Share.Helper.Report.ExportToExcel.ExportFromListView<GetRoleListResult>(pListView as ListView, _u.wLst);
                    } else {
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }

                } else {
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            } finally {
                IsBusy = false;
            }
            base.Run_ListViewExportAllCommand(pListView);
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            // Core View
            CreatePageRoleDtl(pParam);
        }

        #endregion "public Function"


        #region private Function
        private async void LoadData() {
            IsBusy = true;
            try {
                //var _test = SearchPanelVM;
                GetRoleRt _rt = new GetRoleRt() { bPageNum = _UcPagerVM.PageNum, bPageSize = _UcPagerVM.PageSize, pTitle = _spvm.wText1, pUserLineGrp = LoginInfo.wLineGrp, bSort = _UcPagerVM.SortParam };
                //_spvm.wLocation
                GetRoleLstRp _u = await _repository.GetRoleLst(_rt);
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        RoleListResult = new ObservableCollection<GetRoleListResult>(_u.wLst);
                        _UcPagerVM.RecordCount = RoleListResult.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                        if (_spvm != null) {
                            _spvm.ShowShortSearchPanel();
                        }
                    } else {
                        _UcPagerVM.RecordCount = 0;
                        if (RoleListResult != null) {
                            RoleListResult.Clear();
                        }
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } finally {
                IsBusy = false;
            }
        }

        private void EditData(object pRecord) {
            Check_ActionCodeProcess("EDIT", new EditRoleMessage() { RowId = ((GetRoleListResult)pRecord).wRoleRid, pActionType = 'U', bActionType = ActionType.EDIT });
        }

        private void CreatePageRoleDtl(ModelBase pParam) {

            CreatePage(typeof(RoleDtlView).Module.Name, typeof(RoleDtlView).FullName, "ROLEDTL", pParam, pParam.bActionType);

        }



        private void UsrLst_Data(object pRecord) {
            CreatePage(typeof(UsrLstView).Module.Name, typeof(UsrLstView).FullName, ViewModelCode.USRLST, new ModelBase() { bData = ((object[])pRecord)[1].ToString() }, ActionType.CONTINUE);
            //CreatePage(typeof(UsrLstView).Module.Name, typeof(UsrLstView).FullName, ViewModelCode.USRLST, new GetUserList_byRoleCd() { pRoleCd = ((object[])pRecord)[1].ToString() }, ActionType.CONTINUE);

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

        #endregion

    }
}
