using GalaSoft.MvvmLight.Command;
using RollsMary.Accounting.AccountingService;
using RollsMary.Accounting.Service;
using RollsMary.Accounting.View;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;
using System.Windows.Input;

namespace RollsMary.Accounting.ViewModel {
    /// <summary>
    /// 會計 > 部門設定
    /// </summary>
    public class DepartmentLstViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            if (_UcPagerVM != null) {
                _UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
            }
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<DepartmentLstViewModel>(TypeKey);
        }

        #region private properties
        private IAccountingRepository _repository;
        #endregion private properties

        #region Constructor
        public DepartmentLstViewModel(IAccountingRepository pRepository) {
            _repository = pRepository;
        }
        #endregion Constructor

        #region getters and setters
        //Search Panel Binding
        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Text1, pSeq = 1, pVisibility = true, pText_Text = Lang.wDeptName, pParentPanel = ParentPanel.NormalPanel });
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

        private ObservableCollection<GetGlDeptListResult> _GlDeptListResult;

        public ObservableCollection<GetGlDeptListResult> GlDeptListResult {
            get { return _GlDeptListResult; }
            set { Set(() => GlDeptListResult, ref _GlDeptListResult, value); }
        }


        private int _wRecordCount;
        public int wRecordCount { get { return _wRecordCount; } set { Set(() => wRecordCount, ref _wRecordCount, value); } }
        #endregion getters and setters

        #region Command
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

        private ICommand _delGrid;
        public ICommand delGrid {
            get {
                if (_delGrid == null) {
                    _delGrid = new RelayCommand<object>((param) => DelData(param));
                }
                return _delGrid;
            }
        }
        #endregion Command

        #region public function
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.ACCOUNTING_DEPARTMENTLST;
            TitleName = Lang.txtDepartmentLst;
            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.DelCommand, false);
            //LoadData();
            Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();
        }

        public override void Run_AddCommand() {
            ModelBase _param = new ModelBase() { bRowID = -1, bActionType = ActionType.INSERT };
            CreatePageDepartmentDtl(_param);
            base.Run_AddCommand();
        }

        public override void Run_ResetCommand() {
            if (_spvm != null) {
                _spvm.Reset();
            }
            //LoadData();
            Run_Base_Command(CommandLst.SearchCommand);
            base.Run_ResetCommand();
        }

        public override bool Before_SearchCommand() {
            SearchStr = _spvm.GetSearchStr();
            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            SearchStr_Org = _spvm.GetSearchStr();
            UcPagerVM.PageNum = 1;
            LoadData();
            base.Run_SearchCommand();
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            // Core View
            if (pParam.bActionType == ActionType.DELETE) {
                DeleteDepartment(pParam);
            } else {
                CreatePageDepartmentDtl(pParam);
            }
        }

        #endregion public function

        #region private Function
        private async void LoadData() {
            try {
                IsBusy = true;
                GetGlDeptListRt _rt = new GetGlDeptListRt();
                _rt.bSort = _UcPagerVM.SortParam;
                GetGlDeptListRp _c = await _repository.GetGlDeptListAsync(_rt);
                if (_c.msg == "OK") {
                    if (_c.wRecordCount > 0) {
                        if (!string.IsNullOrEmpty(_spvm.wText1)) {
                            GlDeptListResult = new ObservableCollection<GetGlDeptListResult>(_c.wLst.Where(s => s.wDeptName.Contains(_spvm.wText1.Trim())));
                        } else {
                            GlDeptListResult = new ObservableCollection<GetGlDeptListResult>(_c.wLst);
                        }

                    } else {
                        if (GlDeptListResult != null) {
                            GlDeptListResult.Clear();
                        }

                    }
                    wRecordCount = (GlDeptListResult == null) ? 0 : GlDeptListResult.Count();
                    if (wRecordCount == 0) {
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }

                } else {
                    wRecordCount = 0;
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _c.msg);
                }

            } catch (Exception) {
                wRecordCount = 0;
                throw;
            } finally {
                IsBusy = false;
            }
        }

        private void EditData(object pRecord) {
            Check_ActionCodeProcess("EDIT", new ModelBase() { bData = pRecord, bActionType = ActionType.EDIT, bRowID = ((GetGlDeptListResult)pRecord).RowID });

        }

        private void DelData(object pRecord) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel) == MessageBoxResult.OK) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord, bActionType = ActionType.DELETE, bRowID = ((GetGlDeptListResult)pRecord).RowID });
            }
        }




        private void CreatePageDepartmentDtl(ModelBase pParam) {
            CreatePage(typeof(DepartmentDtlView).Module.Name, typeof(DepartmentDtlView).FullName, ViewModelCode.ACCOUNTING_DEPARTMENTDTL, pParam, pParam.bActionType);
        }

        private async void DeleteDepartment(ModelBase pParam) {
            if (pParam is ModelBase) {
                //由於這裡用類結構轉換的話不是很好，直接傳RowID就好
                SetGlDeptRt _rt = new SetGlDeptRt() { pGlDeptData = new List<GetGlDept_ByRowIDResult>() { new GetGlDept_ByRowIDResult() { RowID = pParam.bRowID } }.ToArray(), bActionType = 'D' };
                SetBaseRp _rtn = await _repository.SetGlDept(_rt);
                if (_rtn.msg == "OK") {
                    ShowMessage(DialogType.Information, Lang.global_msgDelSuccess);
                    LoadData();
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgDelFail + "\n" + _rtn.msg);
                }
                //LoadData();
            }
        }
        private void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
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
        #endregion private Function
    }
}
