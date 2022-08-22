using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Operate.Model;
using RollsMary.Operate.OperateDbService;
using RollsMary.Operate.Service;
using RollsMary.Operate.View;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;
using System.Windows.Input;

namespace RollsMary.Operate.ViewModel {
    /// <summary>
    /// 營運客人管理
    /// </summary>
    public class OperateCustomerLstViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (_UcPagerVM != null) {
                _UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                _UcPagerVM.Cleanup();
            }
            if (_spvm != null) {
                _spvm.Cleanup();
            }
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<OperateCustomerLstViewModel>(TypeKey);
        }

        #region private properties
        private OperateDbRepository __repositoryDb;
        #endregion

        public OperateCustomerLstViewModel() {
            __repositoryDb = new OperateDbRepository();
            ShowCNameColumnCommand = new RelayCommand(OnShowCNameColumnCommand);
            ShowENameColumnCommand = new RelayCommand(OnShowENameColumnCommand);
            ShowIDNoColumnCommand = new RelayCommand(OnShowIDNoColumnCommand);

        }

        public override void Set_ViewModel() {

            //這ViewModel有兩個FunctionCd,在Set_InitObject里已經做相應處理

            FunctionCd = ViewModelCode.OPERATECUSTOMERLST;
            TitleName = Lang.typeOPERATECUSTOMERLST_Core;

            //ModuleTitle = Lang.typeOPERATECUSTOMERLST_Core;
            //SetDtlTitleName(Lang.typeOPERATECUSTOMERLST_Core);
            base.Set_ViewModel();
        }

        public override void Preload() {


            //if (base.MenuFunctionCd == ViewModelCode.ROVECUSTOMERLST) {
            //    FunctionCd = ViewModelCode.ROVECUSTOMERLST;
            //    TitleName = Lang.txtCustomerLst + "(" + Lang.global_txtCustomerGroup_ROVE + ")";
            //    IsVisible = Visibility.Collapsed;
            //    SetSearchPanel();
            //}
            //else {
            //    FunctionCd = ViewModelCode.CUSTOMERLST;
            //    TitleName = Lang.txtCustomerLst;

            //    IsVisible = Visibility.Visible;

            //}

            base.Set_ViewModel();
            if (FunctionCd == ViewModelCode.OPERATECUSTOMERLST) {
                Set_CommandEnable(CommandLst.AddCommand, false, true);
            }

            _spvm.UcList1VM.SelectedValue = "A";
            Run_Base_Command(CommandLst.SearchCommand);

            base.Preload();
        }

        public override void Run_ResetCommand() {
            _spvm.Reset();
            _spvm.UcList1VM.SelectedValue = "A";
            Run_Base_Command(CommandLst.SearchCommand);
            base.Run_ResetCommand();
        }

        public override bool Before_SearchCommand() {
            SearchStr = _spvm.GetSearchStr();
            __PageAgentCodeIn = _spvm.UcAgentCodeVM.wAgentCodeIn;

            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            SearchStr_Org = _spvm.GetSearchStr();
            //LoadData();
            _UcPagerVM.PageNum = 1;
            base.Run_SearchCommand();
        }

        //public override void Run_ListViewExportCommand(object pListView) {
        //    base.Base_ListViewExport<GetCustomerFilterResult>(pListView);
        //}

        private ObservableCollection<GetCustomerFilterResult> _CustomerLstResult;

        public ObservableCollection<GetCustomerFilterResult> CustomerLstResult {
            get { return _CustomerLstResult; }
            set { Set(() => CustomerLstResult, ref _CustomerLstResult, value); }
        }

        private string _SelectedLocationGrp;
        public string SelectedLocationGrp {
            get { return _SelectedLocationGrp; }
            set {
                Set(() => SelectedLocationGrp, ref _SelectedLocationGrp, value);
                _UcPagerVM.PageNum = 1;
            }
        }

        //Search Panel Binding
        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();

                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.AgentCode, pSeq = 1, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Text1, pSeq = 2, pText_Text = Lang.global_txtCName, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Text3, pSeq = 3, pText_Text = Lang.wNickName, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Text2, pSeq = 4, pText_Text = Lang.global_txtIDNo, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcList1, pSeq = 5, pVisibility = true, pParentPanel = ParentPanel.AdvPanel, pUcList_ItemList = Share.Global.OptionLst.ActiveStatusLst.OptionsAll, pUcList_ItemListName = Lang.wStatus });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcList2, pSeq = 6, pVisibility = true, pParentPanel = ParentPanel.AdvPanel, pUcList_ItemList = Share.Global.OptionLst.CustomerGroupOptLst.OptionsAll, pUcList_ItemListName = Lang.wType });
                }
                return _spvm;
            }
            set {
                _spvm = value;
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

        //Command Function
        public override void Run_AddCommand() {

            CreatePage(typeof(OperateCustomerDtlView).Module.Name, typeof(OperateCustomerDtlView).FullName, MenuFunctionCd, new EditCustomerMessage() { RowId = -1, bActionType = ActionType.INSERT, bFunctionCd = FunctionCd }, ActionType.INSERT);

            base.Run_AddCommand();
        }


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

        private ICommand _MergerCommand;
        public ICommand MergerCommand {
            get {
                if (_MergerCommand == null) {
                    _MergerCommand = new RelayCommand<object>((param) => MergerData(param));
                }
                return _MergerCommand;
            }
        }

        private bool _IsMerger = false;

        private Visibility _IsVisible;
        public Visibility IsVisible {
            get { return _IsVisible; }
            set { Set(() => IsVisible, ref _IsVisible, value); }
        }

        public RelayCommand ShowCNameColumnCommand { get; private set; }

        private bool __VisCNameColumn = false;

        public bool VisCNameColumn {
            get { return __VisCNameColumn; }
            set { Set(() => VisCNameColumn, ref __VisCNameColumn, value); }
        }
        public RelayCommand ShowENameColumnCommand { get; private set; }

        private bool __VisENameColumn = false;

        public bool VisENameColumn {
            get { return __VisENameColumn; }
            set { Set(() => VisENameColumn, ref __VisENameColumn, value); }
        }

        public RelayCommand ShowIDNoColumnCommand { get; private set; }

        private bool __VisIDNoColumn = false;

        public bool VisIDNoColumn {
            get { return __VisIDNoColumn; }
            set { Set(() => VisIDNoColumn, ref __VisIDNoColumn, value); }
        }


        #region Function
        private void SetSearchPanel() {
            //Rove
            //if (base.MenuFunctionCd == ViewModelCode.ROVECUSTOMERLST && _spvm.UcList2VM != null && _spvm.UcList2VM.ItemList != null) {
            //    foreach (var item in _spvm.UcList2VM.ItemList) {
            //        if (item.Key == "ROVE") {
            //            _spvm.UcList2VM.SelectedItem = item;
            //            _spvm.UcList2VM.ShowType = UcListShowType.ComboBox;
            //        }
            //    }
            //    _spvm.UcList2VM.wIsEnabled = false;
            //}
        }
        private async void LoadData() {
            try {
                IsBusy = true;
                GetCustomerFilterRt _rt = new GetCustomerFilterRt() { };
                _rt.pAgentCodeIn = _spvm.UcAgentCodeVM.wAgentCodeIn;
                _rt.pCustCName = _spvm.wText1;
                _rt.pNickName = _spvm.wText3;
                _rt.pIDNo = _spvm.wText2;
                _rt.pStatus = _spvm.UcList1VM.Key;
                _rt.pGroup = _spvm.UcList2VM.Key;
                _rt.bUserLineGrp = LoginInfo.wLineGrp;
                _rt.bPageNum = _UcPagerVM.PageNum;
                _rt.bPageSize = _UcPagerVM.PageSize;
                GetCustomerFilterRp _c = await __repositoryDb.GetCustomerFilterAsync(_rt);
                if (_c.msg == "OK") {
                    if (_c.wRecordCount > 0) {
                        CustomerLstResult = new ObservableCollection<GetCustomerFilterResult>(_c.wLst);
                        _UcPagerVM.RecordCount = CustomerLstResult.Select(s => s.wCnt).FirstOrDefault() ?? 0;
                        if (_spvm != null) {
                            _spvm.ShowShortSearchPanel();
                        }
                    } else {
                        _UcPagerVM.RecordCount = 0;
                        if (CustomerLstResult != null) {
                            CustomerLstResult.Clear();
                        }
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _c.msg);
                }
            } catch (Exception) {
                throw;
            } finally {
                IsBusy = false;
            }
        }

        private void EditData(object pRecord) {
            _IsMerger = false;
            Check_ActionCodeProcess("EDIT", new EditCustomerMessage() { RowId = ((GetCustomerFilterResult)pRecord).RowID ?? 0, bActionType = ActionType.EDIT });
        }

        private void MergerData(object pRecord) {
            _IsMerger = true;
            Check_ActionCodeProcess("EDIT", new ModelBase() { bActionType = ActionType.EDIT });
        }


        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            if (pActionType == "SEARCH_SECRET" && pFunctionCd == ViewModelCode.OPERATECUSTOMERLST) {
                if (pParam.bType == "ShowCNameColumn") {
                    VisCNameColumn = true;
                    return;
                }
                if (pParam.bType == "ShowENameColumn") {
                    VisENameColumn = true;
                    return;
                }
                if (pParam.bType == "ShowIDNoColumn") {
                    VisIDNoColumn = true;
                    return;
                }
            }

            // Core View
            if (!_IsMerger) {

                CreatePage(typeof(OperateCustomerDtlView).Module.Name, typeof(OperateCustomerDtlView).FullName, MenuFunctionCd, pParam, pParam.bActionType);

            }
            //else {

            //    CreatePage(typeof(CustomerMergerDtlView).Module.Name, typeof(CustomerMergerDtlView).FullName, MenuFunctionCd, pParam, pParam.bActionType);

            //}
        }

        void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                    if (SearchStr_Org != _spvm.GetSearchStr()) {
                        Run_Base_Command(CommandLst.SearchCommand);
                    } else {
                        LoadData();
                    }
                    break;
            }
        }
        private void OnShowCNameColumnCommand() {

            if (!VisCNameColumn) {

                SearchStr = "營運 - 營運客人管理 - 中文名字";
                Check_ActionCodeProcess("SEARCH_SECRET", new ModelBase { bFunctionCd = ViewModelCode.OPERATECUSTOMERLST, bType = "ShowCNameColumn" }, ViewModelCode.OPERATECUSTOMERLST);

                SearchStr = "";

            }
        }
        private void OnShowENameColumnCommand() {

            if (!VisENameColumn) {

                SearchStr = "營運 - 營運客人管理 - 英文名字";
                Check_ActionCodeProcess("SEARCH_SECRET", new ModelBase { bFunctionCd = ViewModelCode.OPERATECUSTOMERLST, bType = "ShowENameColumn" }, ViewModelCode.OPERATECUSTOMERLST);

                SearchStr = "";

            }
        }

        private void OnShowIDNoColumnCommand() {

            if (!VisIDNoColumn) {

                SearchStr = "戶口/客人/推廣 - 客戶管理 - 證件號碼";
                Check_ActionCodeProcess("SEARCH_SECRET", new ModelBase { bFunctionCd = ViewModelCode.OPERATECUSTOMERLST, bType = "ShowIDNoColumn" }, ViewModelCode.OPERATECUSTOMERLST);

                SearchStr = "";

            }
        }

        #endregion


    }
}
