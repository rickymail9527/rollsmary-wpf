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
using System.Windows;
using System.Windows.Input;

namespace RollsMary.Operate.ViewModel {
    /// <summary>
    /// 營運公司保證金記錄
    /// .....保證金頁面已移除 Update on 2016-10-27.......
    /// </summary>
    public class OperateCompCreditViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<OperateCompCreditViewModel>(TypeKey);
        }

        #region private properties
        private OperateDbRepository __repositoryDb;
        #endregion

        #region Constructor
        public OperateCompCreditViewModel() {
            __repositoryDb = new OperateDbRepository();
        }
        #endregion

        #region override

        public override void Set_ViewModel() {
            MessageBox.Show("保證金頁面已移除 Update on 2016-10-27");
            return;
            FunctionCd = ViewModelCode.OPERATECOMPCREDIT;
            ModuleTitle = Lang.eOperateCompCreditDtl;
            SetDtlTitleName(Lang.eOperateCompCreditDtl);
            base.Set_ViewModel();
        }

        public override void Preload() {
            if (PageActionType == ActionType.EDIT) {
                VisSearch = Visibility.Collapsed;
                Set_CommandEnable(CommandLst.SearchCommand, false);
                Set_CommandEnable(CommandLst.AddCommand, false);
                Set_CommandEnable(CommandLst.ResetCommand, false);
                //WthRSDate = 100;
                HideColumns = "";
                LoadData();
            } else {
                VisSearch = Visibility.Visible;
                Set_CommandEnable(CommandLst.SearchCommand, true);
                Set_CommandEnable(CommandLst.AddCommand, true);
                Set_CommandEnable(CommandLst.ResetCommand, true);
                //WthRSDate = 0;
                HideColumns = "6";
            }
            Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();
        }

        public override bool Before_SearchCommand() {
            SearchStr = _spvm.GetSearchStr();

            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            //LoadData();
            _UcPagerOperateCompCreditLstVM.PageNum = 1;
            base.Run_SearchCommand();
        }

        public override void Run_AddCommand() {
            var obj = new GetOperateCompCreditResult() { RowID = -1 };
            ModelBase _param = new ModelBase() { bRowID = -1, bData = obj, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.OPERATECOMPCREDITDTL };
            CreatePopup(typeof(OperateCompCreditDtlView).Module.Name, typeof(OperateCompCreditDtlView).FullName, "", _param, true, _param.bActionType, false);
            //LoadData();
            _UcPagerOperateCompCreditLstVM.PageNum = 1;
            base.Run_AddCommand();
        }

        public override void Run_ResetCommand() {
            _spvm.wText1 = string.Empty;
            base.Run_ResetCommand();
        }

        //public override void Run_ListViewExportCommand(object pListView) {
        //    base.Base_ListViewExport<GetOperateCompCreditResult>(pListView);
        //}

        #endregion override

        #region ICommands

        private ICommand _EditGrid;
        public ICommand EditGrid {
            get {
                if (_EditGrid == null) {
                    _EditGrid = new RelayCommand<GetOperateCompCreditResult>(OnEditGrid);
                }
                return _EditGrid;
            }
        }

        #endregion

        #region getters and setters

        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();
                    // 输入期
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Text1, pSeq = 1, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pDateIsShowYearMth = true, pDateIsShowDate = false, pText_Text = Lang.txtCompName });
                }
                return _spvm;
            }
        }

        private ObservableCollection<GetOperateCompCreditResult> _OperateCompCreditLst;
        public ObservableCollection<GetOperateCompCreditResult> OperateCompCreditLst {
            get { return _OperateCompCreditLst; }
            set { Set(() => OperateCompCreditLst, ref _OperateCompCreditLst, value); }
        }

        private UcPagerViewModel _UcPagerOperateCompCreditLstVM;
        public UcPagerViewModel UcPagerOperateCompCreditLstVM {
            get {
                if (_UcPagerOperateCompCreditLstVM == null) {
                    _UcPagerOperateCompCreditLstVM = new UcPagerViewModel();
                    _UcPagerOperateCompCreditLstVM.PropertyChanged += UcPagerOperateCompCreditLstVM_PropertyChanged;
                }
                return _UcPagerOperateCompCreditLstVM;
            }
        }

        //private string _wCompName;
        //public string wCompName {
        //    get { return _wCompName; }
        //    set { Set(() => wCompName, ref _wCompName, value); }
        //}

        private Visibility _VisSearch;
        public Visibility VisSearch {
            get { return _VisSearch; }
            set { Set(() => VisSearch, ref _VisSearch, value); }
        }

        //private double _WthRSDate;
        //public double WthRSDate {
        //    get { return _WthRSDate; }
        //    set { Set(() => WthRSDate, ref _WthRSDate, value); }
        //}

        private string __HideColumns = "";
        public string HideColumns { get { return __HideColumns; } set { Set(() => HideColumns, ref __HideColumns, value); } }
        #endregion

        #region private function

        private async void LoadData() {
            long rowId = ParamIn.bRowID;
            IsBusy = true;
            try {
                var _rtOp = new GetOperateCompCreditRt() {
                    pCompName = _spvm.wText1,
                    pNoStatus = PageActionType == ActionType.INSERT ? "X" : null,
                    pOperateCompRID = rowId,
                    pRowID = -1,

                    bPageNum = UcPagerOperateCompCreditLstVM.PageNum,
                    bPageSize = UcPagerOperateCompCreditLstVM.PageSize
                };
                var _rpOp = await __repositoryDb.GetOperateCompCredit(_rtOp);
                if (_rpOp.msg != "OK") {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rpOp.msg);
                    //return;如果這裡Return了，不會進入IsBusy = false
                } else {
                    if (_rpOp.wRecordCount > 0) {
                        OperateCompCreditLst = new ObservableCollection<GetOperateCompCreditResult>(_rpOp.wLst);
                        UcPagerOperateCompCreditLstVM.RecordCount = _rpOp.wLst.Select(q => q.wRecordCount).FirstOrDefault() ?? 0;
                        if (_spvm != null) {
                            _spvm.ShowShortSearchPanel();
                        }
                    } else {
                        UcPagerOperateCompCreditLstVM.RecordCount = 0;
                        if (OperateCompCreditLst != null) {
                            OperateCompCreditLst.Clear();
                        }
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                }

            } finally {
                IsBusy = false;
            }
        }

        private void UcPagerOperateCompCreditLstVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                    LoadData();
                    break;
            }
        }

        private void OnEditGrid(GetOperateCompCreditResult item) {
            ModelBase _param = new ModelBase() { bRowID = item.RowID, bData = item, bActionType = ActionType.EDIT, bFunctionCd = ViewModelCode.OPERATECOMPCREDITDTL };
            CreatePopup(typeof(OperateCompCreditDtlView).Module.Name, typeof(OperateCompCreditDtlView).FullName, "", _param, true, _param.bActionType, false);
            LoadData();
        }

        #endregion
    }
}
