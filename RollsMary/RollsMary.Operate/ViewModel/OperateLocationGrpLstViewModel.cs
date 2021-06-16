using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Operate.OperateDbService;
using RollsMary.Operate.Service;
using RollsMary.Operate.View;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.Operate.ViewModel {
    public class OperateLocationGrpLstViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<OperateLocationGrpLstViewModel>(TypeKey);
        }

        #region private properties
        private OperateDbRepository __repositoryDb;
        #endregion

        #region Constructor
        public OperateLocationGrpLstViewModel() {
            __repositoryDb = new OperateDbRepository();
        }
        #endregion

        #region override

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.OPERATELOCATIONGRPLST;
            ModuleTitle = Lang.typeOPERATELOCATIONGRPLST_Core;
            SetDtlTitleName(Lang.typeOPERATELOCATIONGRPLST_Core);
            base.Set_ViewModel();
        }

        public override void Preload() {
            Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();
        }

        public override bool Before_SearchCommand() {
            SearchStr = _spvm.GetSearchStr();

            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            SearchStr_Org = _spvm.GetSearchStr();
            UcPagerLocationGrpLstVM.PageNum = 1;
            base.Run_SearchCommand();
        }

        public override void Run_AddCommand() {
            ModelBase _param = new ModelBase() { bRowID = -1, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.OPERATELOCATIONGRPDTL };
            NavigaPage(_param);
            base.Run_AddCommand();
        }

        #endregion

        #region ICommand
        private ICommand _EditGrid;
        public ICommand EditGrid {
            get {
                if (_EditGrid == null) {
                    _EditGrid = new RelayCommand<OP_GetValue_GetOperateLocationGrpLstResult>(OnEditGrid);
                }
                return _EditGrid;
            }
        }
        #endregion

        #region properties

        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Text1, pSeq = 1, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pText_Text = Lang.wLocationGrpName });
                    // 状态
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcList1, pSeq = 2, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pUcList_ItemList = Share.Global.OptionLst.LocationGrpStatusLst.Options, pUcList_ItemListName = Lang.global_txtStatus });
                }
                return _spvm;
            }
        }

        private ObservableCollection<OP_GetValue_GetOperateLocationGrpLstResult> _LocationGrpLst;
        public ObservableCollection<OP_GetValue_GetOperateLocationGrpLstResult> LocationGrpLst {
            get { return _LocationGrpLst; }
            set { Set(() => LocationGrpLst, ref _LocationGrpLst, value); }
        }
        private ObservableCollection<OP_GetValue_GetOperateLocationGrpDtlResult> _LocationGrpDtlLst;
        public ObservableCollection<OP_GetValue_GetOperateLocationGrpDtlResult> LocationGrpDtlLst {
            get { return _LocationGrpDtlLst; }
            set { Set(() => LocationGrpDtlLst, ref _LocationGrpDtlLst, value); }
        }


        private OP_GetValue_GetOperateLocationGrpLstResult _LocationGrpSltItem;
        public OP_GetValue_GetOperateLocationGrpLstResult LocationGrpSltItem {
            get { return _LocationGrpSltItem; }
            set {
                Set(() => LocationGrpSltItem, ref _LocationGrpSltItem, value);
                if (value != null) {
                    OnLocationGrpSelectChanged(value);
                }
            }
        }

        private UcPagerViewModel _UcPagerLocationGrpLstVM;
        public UcPagerViewModel UcPagerLocationGrpLstVM {
            get {
                if (_UcPagerLocationGrpLstVM == null) {
                    _UcPagerLocationGrpLstVM = new UcPagerViewModel();
                    _UcPagerLocationGrpLstVM.PropertyChanged += UcPagerLocationGrpLstVM_PropertyChanged;
                }
                return _UcPagerLocationGrpLstVM;
            }
        }

        private UcPagerViewModel _UcPagerLocationGrpDtlVM;
        public UcPagerViewModel UcPagerLocationGrpDtlVM {
            get {
                if (_UcPagerLocationGrpDtlVM == null) {
                    _UcPagerLocationGrpDtlVM = new UcPagerViewModel();
                    _UcPagerLocationGrpDtlVM.PropertyChanged += UcPagerLocationGrpDtlVM_PropertyChanged;
                }
                return _UcPagerLocationGrpDtlVM;
            }
        }

        private bool _IsDtlBusy;
        public bool IsDtlBusy { get { return _IsDtlBusy; } set { Set(() => IsDtlBusy, ref _IsDtlBusy, value); } }

        #endregion

        #region private funciton

        private async void LoadLocationGrpLst() {
            IsBusy = true;
            try {
                var _rt = new OP_GetValue_GetOperateLocationGrpLstRt() {
                    pTitleField = _spvm.wText1,
                    pActiveField = Convert.ToChar(_spvm.UcList1VM.SelectedItem.Key),
                    pTypeField = "OPERATELOCATION",
                    bPageNumField = UcPagerLocationGrpLstVM.PageNum,
                    bPageSizeField = UcPagerLocationGrpLstVM.PageSize
                };
                var _rp = await __repositoryDb.OP_GetValue_GetOperateLoacationGrpLst(_rt);
                if (LocationGrpLst != null) {
                    LocationGrpLst.Clear();
                }
                if (LocationGrpDtlLst != null) {
                    LocationGrpDtlLst.Clear();
                }
                if (_rp.msg != "OK") {

                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                    //return;
                } else {

                    if (_rp.wRecordCount > 0) {
                        LocationGrpLst = new ObservableCollection<OP_GetValue_GetOperateLocationGrpLstResult>(_rp.wLst);
                        LocationGrpSltItem = LocationGrpLst.First();
                        UcPagerLocationGrpLstVM.RecordCount = _rp.wLst.Select(q => q.wRecordCountField).FirstOrDefault() ?? 0;
                        if (_spvm != null) {
                            _spvm.ShowShortSearchPanel();
                        }
                    } else {
                        UcPagerLocationGrpLstVM.RecordCount = 0;
                        if (LocationGrpLst != null) {
                            LocationGrpLst.Clear();
                        }
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                }
            } finally {
                IsBusy = false;
            }
        }

        private async void LoadLocationGrpDtlLst() {
            IsDtlBusy = true;
            try {
                if (LocationGrpSltItem == null) return;
                GetOperateLocationMappingRt _rt = new GetOperateLocationMappingRt() {
                    pLoacationGrpRid = LocationGrpSltItem.rowIDField,
                    bPageNum = UcPagerLocationGrpDtlVM.PageNum,
                    bPageSize = UcPagerLocationGrpDtlVM.PageSize
                };
                //RollsMary_Operate Db
                var _rp = await __repositoryDb.GetOperateLoacationGrpDtl(_rt);
                if (_rp.msg == "OK") {
                    //List<GetOperateCompDtlResult>  _compDtlLst = new List<GetOperateCompDtlResult>(_rp.wLst);                                 
                    LocationGrpDtlLst = new ObservableCollection<OP_GetValue_GetOperateLocationGrpDtlResult>(_rp.wLst);
                    UcPagerLocationGrpDtlVM.RecordCount = _rp.wLst.Select(q => q.wRecordCountField).FirstOrDefault() ?? 0;
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                    if (LocationGrpDtlLst != null) {
                        LocationGrpDtlLst.Clear();
                    }
                    return;
                }
            } finally {
                IsDtlBusy = false;
            }
        }

        private void OnLocationGrpSelectChanged(OP_GetValue_GetOperateLocationGrpLstResult item) {
            _UcPagerLocationGrpDtlVM.PageNum = 1;
        }


        private void OnEditGrid(OP_GetValue_GetOperateLocationGrpLstResult item) {
            ModelBase _param = new ModelBase() { bRowID = item.rowIDField, bActionType = ActionType.EDIT, bFunctionCd = ViewModelCode.OPERATELOCATIONGRPDTL };
            NavigaPage(_param);
        }

        private void NavigaPage(ModelBase pParam) {
            CreatePage(typeof(OperateLocationGrpDtlView).Module.Name, typeof(OperateLocationGrpDtlView).FullName, pParam.bFunctionCd, pParam, pParam.bActionType);
        }


        private void UcPagerLocationGrpLstVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                    if (SearchStr_Org != _spvm.GetSearchStr()) {
                        Run_Base_Command(CommandLst.SearchCommand);
                    } else {
                        LoadLocationGrpLst();
                    }
                    break;
            }
        }

        private void UcPagerLocationGrpDtlVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                    LoadLocationGrpDtlLst();
                    break;
            }
        }
        #endregion
    }
}
