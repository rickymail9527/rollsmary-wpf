
using GalaSoft.MvvmLight.Command;
using RollsMary.Agent.AgentService;
using RollsMary.Agent.Service;
using RollsMary.Agent.View;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Data;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.Agent.ViewModel {
    public class BlackListImportLstViewModel : RollsMary.Base.ViewModel.ViewModelBase {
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

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<BlackListImportLstViewModel>(TypeKey);
        }

        private AgentRepository _repository = new AgentRepository();

        #region "Command"

        private ICommand _ClearFilterCommand;

        public ICommand ClearFilterCommand {
            get {
                if (_ClearFilterCommand == null) {
                    _ClearFilterCommand = new RelayCommand(OnClearFilter);
                }
                return _ClearFilterCommand;
            }
        }

        private ICommand _EditGrid;
        public ICommand EditGrid {
            get {
                if (_EditGrid == null) {
                    _EditGrid = new RelayCommand<object>((param) => EditData(param));
                }
                return _EditGrid;
            }
        }

        #endregion

        #region "getters and setters"
        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Text1, pSeq = 1, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pText_Text = Lang.txtBatchNo });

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

        private ObservableCollection<GetBlackListImportListResult> _GetBlackListImportLst;

        public ObservableCollection<GetBlackListImportListResult> GetBlackListImportLst {
            get {
                return _GetBlackListImportLst;
            }
            set {
                Set(() => GetBlackListImportLst, ref _GetBlackListImportLst, value);
            }
        }

        #endregion "getters and setters"


        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.BLACKLISTIMPORTLST;
            ModuleTitle = Lang.typeBLACKLISTIMPORTLST_Core;
            TitleName = Lang.typeBLACKLISTIMPORTLST_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {
            Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();

        }

        public override void Run_AddCommand() {
            CreatePage(typeof(BlackListImportDtlView).Module.Name, typeof(BlackListImportDtlView).FullName, ViewModelCode.BLACKLISTIMPORTDTL, new ModelBase() { bActionType = ActionType.INSERT, bRowID = 0 }, ActionType.INSERT);
            base.Run_AddCommand();
        }

        public override void Run_SearchCommand() {
            LoadData();

            base.Run_SearchCommand();
        }



        private async void LoadData() {
            try {
                IsBusy = true;
                GetBlackListImportLstRt pRt = new GetBlackListImportLstRt();
                pRt.pBatchNo = _spvm.wText1;
                pRt.bPageNum = UcPagerVM.PageNum;
                pRt.bPageSize = UcPagerVM.PageSize;
                GetBlackListImportLstRp _rp = new GetBlackListImportLstRp();
                _rp = await _repository.GetBlackListImportLst(pRt);
                if (_rp.msg == "OK") {
                    if (_rp.wRecordCount > 0) {
                        GetBlackListImportLst = new ObservableCollection<GetBlackListImportListResult>(_rp.wLst);
                        _UcPagerVM.RecordCount = GetBlackListImportLst.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                        if (_spvm != null) {
                            _spvm.ShowShortSearchPanel();
                        }
                    } else {
                        _UcPagerVM.RecordCount = 0;
                        if (GetBlackListImportLst != null) {
                            GetBlackListImportLst.Clear();
                        }
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }

            } catch (Exception ex) {
                throw ex;
            } finally {
                IsBusy = false;
            }
        }

        private void OnClearFilter() {
            _spvm.wText1 = null;

            LoadData();
        }

        private void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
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

        private void EditData(object pRecord) {
            if (pRecord != null && pRecord is GetBlackListImportListResult) {
                GetBlackListImportListResult _model = (GetBlackListImportListResult)pRecord;
                CreatePage(typeof(BlackListImportDtlView).Module.Name, typeof(BlackListImportDtlView).FullName, ViewModelCode.BLACKLISTIMPORTDTL, new ModelBase() {
                    bData = _model,
                    bActionType = ActionType.EDIT
                }, ActionType.EDIT);
            }

        }
    }

}

