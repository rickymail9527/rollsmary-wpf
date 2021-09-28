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
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.Operate.ViewModel {
    /// <summary>
    /// 營運公司管理
    /// </summary>
    public class OperateCompLstViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<OperateCompLstViewModel>(TypeKey);
        }

        #region private properties
        private OperateDbRepository __repositoryDb;
        #endregion

        #region Constructor
        public OperateCompLstViewModel() {
            __repositoryDb = new OperateDbRepository();
        }
        #endregion

        #region override

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.OPERATECOMPLST;
            ModuleTitle = Lang.typeOPERATECOMPLST_Core;
            SetDtlTitleName(Lang.typeOPERATECOMPLST_Core);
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
            //LoadOpCompLst();
            _UcPagerOperateCompLstVM.PageNum = 1;
            base.Run_SearchCommand();
        }

        public override void Run_AddCommand() {
            ModelBase _param = new ModelBase() { bRowID = -1, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.OPERATECOMPDTL };
            NavigaPage(_param);
            base.Run_AddCommand();
        }

        #endregion

        #region properties

        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Text1, pSeq = 1, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pText_Text = Lang.txtCompName });
                    // 状态
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcList1, pSeq = 2, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pUcList_ItemList = Share.Global.OptionLst.TableStatusLst.Options, pUcList_ItemListName = Lang.global_txtStatus });
                }
                return _spvm;
            }
        }

        private ObservableCollection<GetOperateCompLstResult> _OperateCompLst;
        public ObservableCollection<GetOperateCompLstResult> OperateCompLst {
            get { return _OperateCompLst; }
            set { Set(() => OperateCompLst, ref _OperateCompLst, value); }
        }

        private ObservableCollection<GetOperateCompDtlResult> _OperateCompDtlLst;
        public ObservableCollection<GetOperateCompDtlResult> OperateCompDtlLst {
            get { return _OperateCompDtlLst; }
            set { Set(() => OperateCompDtlLst, ref _OperateCompDtlLst, value); }
        }

        private GetOperateCompLstResult _OperateCompSltItem;
        public GetOperateCompLstResult OperateCompSltItem {
            get { return _OperateCompSltItem; }
            set {
                Set(() => OperateCompSltItem, ref _OperateCompSltItem, value);
                if (value != null) {
                    OnOperateCompSelectChanged(value);
                }
            }
        }

        private UcPagerViewModel _UcPagerOperateCompLstVM;
        public UcPagerViewModel UcPagerOperateCompLstVM {
            get {
                if (_UcPagerOperateCompLstVM == null) {
                    _UcPagerOperateCompLstVM = new UcPagerViewModel();
                    _UcPagerOperateCompLstVM.PropertyChanged += UcPagerOperateCompLstVM_PropertyChanged;
                }
                return _UcPagerOperateCompLstVM;
            }
        }

        private UcPagerViewModel _UcPagerOperateCompDtlVM;
        public UcPagerViewModel UcPagerOperateCompDtlVM {
            get {
                if (_UcPagerOperateCompDtlVM == null) {
                    _UcPagerOperateCompDtlVM = new UcPagerViewModel();
                    _UcPagerOperateCompDtlVM.PropertyChanged += UcPagerOperateCompDtlVM_PropertyChanged;
                }
                return _UcPagerOperateCompDtlVM;
            }
        }

        private bool _IsDtlBusy;
        public bool IsDtlBusy { get { return _IsDtlBusy; } set { Set(() => IsDtlBusy, ref _IsDtlBusy, value); } }

        #endregion

        #region ICommands

        private ICommand _EditGrid;
        public ICommand EditGrid {
            get {
                if (_EditGrid == null) {
                    _EditGrid = new RelayCommand<GetOperateCompLstResult>(OnEditGrid);
                }
                return _EditGrid;
            }
        }

        private ICommand _CreditBalDetailCommand;
        public ICommand CreditBalDetailCommand {
            get {
                if (_CreditBalDetailCommand == null) {
                    _CreditBalDetailCommand = new RelayCommand<GetOperateCompLstResult>(OnCreditBalDetailCommand);
                }
                return _CreditBalDetailCommand;
            }
        }

        #endregion

        #region functions

        private async void LoadOpCompLst() {
            IsBusy = true;
            try {
                var _rt = new GetOperateCompLstRt() {
                    pCompName = _spvm.wText1,
                    pIsSys = "N",
                    pRowID = -1,
                    pStatus = _spvm.UcList1VM.SelectedItem.Key,

                    bPageNum = UcPagerOperateCompLstVM.PageNum,
                    bPageSize = UcPagerOperateCompLstVM.PageSize
                };
                var _rp = await __repositoryDb.GetOperateCompLst(_rt);
                if (OperateCompLst != null) {
                    OperateCompLst.Clear();
                }
                if (OperateCompDtlLst != null) {
                    OperateCompDtlLst.Clear();
                }
                if (_rp.msg != "OK") {

                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                    //return;
                } else {
                    //RollsMary_Operate  Db
                    // List<GetOperateCompLstResult> _compLst = new List<GetOperateCompLstResult>(_rp.wLst);          
                    //Join RollsMary
                    if (_rp.wRecordCount > 0) {
                        OperateCompLst = new ObservableCollection<GetOperateCompLstResult>(_rp.wLst);
                        OperateCompSltItem = OperateCompLst.First();
                        UcPagerOperateCompLstVM.RecordCount = _rp.wLst.Select(q => q.wRecordCount).FirstOrDefault() ?? 0;
                        if (_spvm != null) {
                            _spvm.ShowShortSearchPanel();
                        }
                    } else {
                        UcPagerOperateCompLstVM.RecordCount = 0;
                        if (OperateCompLst != null) {
                            OperateCompLst.Clear();
                        }
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                }
            } finally {
                IsBusy = false;
            }
        }

        private void OnOperateCompSelectChanged(GetOperateCompLstResult item) {
            //LoadOpCompDtlLst();
            _UcPagerOperateCompDtlVM.PageNum = 1;
        }

        private async void LoadOpCompDtlLst() {
            IsDtlBusy = true;
            try {
                if (OperateCompSltItem == null) return;
                GetOperateCompDtlRt _rt = new GetOperateCompDtlRt() {
                    pAgentCodeIn = "",
                    pRowID = -1,
                    pCompRID = OperateCompSltItem.RowID,
                    bPageNum = UcPagerOperateCompDtlVM.PageNum,
                    bPageSize = UcPagerOperateCompDtlVM.PageSize
                };
                //RollsMary_Operate Db
                var _rp = await __repositoryDb.GetOperateCompDtl(_rt);
                if (_rp.msg == "OK") {
                    //List<GetOperateCompDtlResult>  _compDtlLst = new List<GetOperateCompDtlResult>(_rp.wLst);                                 
                    OperateCompDtlLst = new ObservableCollection<GetOperateCompDtlResult>(_rp.wLst);
                    UcPagerOperateCompDtlVM.RecordCount = _rp.wLst.Select(q => q.wRecordCount).FirstOrDefault() ?? 0;
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                    if (OperateCompDtlLst != null) {
                        OperateCompDtlLst.Clear();
                    }
                    return;
                }
            } finally {
                IsDtlBusy = false;
            }
        }

        private void UcPagerOperateCompLstVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                    if (SearchStr_Org != _spvm.GetSearchStr()) {
                        Run_Base_Command(CommandLst.SearchCommand);
                    } else {
                        LoadOpCompLst();
                    }
                    break;
            }
        }

        private void UcPagerOperateCompDtlVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                    LoadOpCompDtlLst();
                    break;
            }
        }

        private void OnEditGrid(GetOperateCompLstResult item) {
            ModelBase _param = new ModelBase() { bRowID = item.RowID, bActionType = ActionType.EDIT, bFunctionCd = ViewModelCode.OPERATECOMPDTL };
            NavigaPage(_param);
        }

        private void NavigaPage(ModelBase pParam) {
            CreatePage(typeof(OperateCompDtlView).Module.Name, typeof(OperateCompDtlView).FullName, pParam.bFunctionCd, pParam, pParam.bActionType);
        }

        private void OnCreditBalDetailCommand(GetOperateCompLstResult item) {
            ModelBase pParam = new ModelBase() { bRowID = item.RowID, bFunctionCd = ViewModelCode.OPERATECOMPCREDIT, bActionType = ActionType.EDIT };
            CreatePopup(typeof(OperateCompCreditView).Module.Name, typeof(OperateCompCreditView).FullName, "", pParam, true, pParam.bActionType, false);
        }
        #endregion

    }
}
