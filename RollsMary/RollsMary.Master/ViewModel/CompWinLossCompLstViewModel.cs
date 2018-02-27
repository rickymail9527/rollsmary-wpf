using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Master.MasterService;
using RollsMary.Master.Model;
using RollsMary.Master.Service;
using RollsMary.Master.View;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.Master.ViewModel {
    public class CompWinLossCompLstViewModel : Base.ViewModel.ViewModelBase {

        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (_UcPagerVM != null) {
                _UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                _UcPagerVM.Cleanup();
            }
            _spvm.Cleanup();
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<CompWinLossCompLstViewModel>(TypeKey);
        }

        private MasterRepository _repository = new MasterRepository();
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.COMPWINLOSSCOMPLST;
            base.TitleName = Lang.txtCompWinLossCompLst;
            //@@ModuleTitle = this.TitleName;
            base.Set_ViewModel();
        }

        public override void Preload() {
            Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();
        }

        private ObservableCollection<GetCompWinLossCompLstResult> _CompWinLossCompResult;
        public ObservableCollection<GetCompWinLossCompLstResult> CompWinLossCompResult { get { return _CompWinLossCompResult; } set { Set(() => CompWinLossCompResult, ref _CompWinLossCompResult, value); } }

        //Search Panel Binding
        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();
                    //_spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Location, pSeq = 1, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Text1, pSeq = 1, pText_Text = Lang.txtCompWinLossCompCode, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Text2, pSeq = 2, pText_Text = Lang.global_txtCName, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    //_spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Text3, pSeq = 3, pText_Text = Lang.global_txtLineGrp, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });

                    //Add what you want in Search panel
                    //_spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.AgentCodeIn, pSeq = 1, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    //_spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Location, pSeq = 2, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    //_spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Date, pSeq = 3, pVisibility = true, pParentPanel = ParentPanel.AdvPanel });
                    //_spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.DateTimePeriod, pSeq = 4, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    //_spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Company, pSeq = 5, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });

                }
                return _spvm;
            }
        }

        private UcPagerViewModel _UcPagerVM;

        public UcPagerViewModel UcPagerVM {
            get {
                if (_UcPagerVM == null) {
                    _UcPagerVM = new UcPagerViewModel();
                    _UcPagerVM.PageSize = 999;
                    _UcPagerVM.PageNum = 1;
                    _UcPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;
                }
                return _UcPagerVM;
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

        public override void Run_AddCommand() {
            ModelBase _param = new EditUsrMessage() { RowId = -1, bActionType = ActionType.INSERT, pActionType = 'I' };
            CreatePageUsrDtl(_param);
            base.Run_AddCommand();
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

        //public override void Run_ListViewExportCommand(object pListView) {
        //    base.Base_ListViewExport<GetCompanyResult>(pListView);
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
                GetCompWinLossCompLstRt _rt = new GetCompWinLossCompLstRt() {
                    pCName = _spvm.wText2,
                    pCode = _spvm.wText1,
                    bPageNum = _UcPagerVM.PageNum,
                    bPageSize = _UcPagerVM.PageSize
                };
                GetCompWinLossCompLstRp _u = await _repository.GetCompWinLossCompLst(_rt);
                //_ucCustomerLstVM.wAgentCodeIn = _ucAgentVM.wAgentCodeIn;
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        CompWinLossCompResult = new ObservableCollection<GetCompWinLossCompLstResult>(_u.wLst);
                        _UcPagerVM.RecordCount = CompWinLossCompResult.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                        if (_spvm != null) {
                            _spvm.ShowShortSearchPanel();
                        }
                    } else {
                        _UcPagerVM.RecordCount = 0;
                        if (CompWinLossCompResult != null)
                            CompWinLossCompResult.Clear();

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
            Check_ActionCodeProcess("EDIT", new ModelBase() { bRowID = ((GetCompWinLossCompLstResult)pRecord).RowID, bActionType = ActionType.EDIT });
        }

        private void CreatePageUsrDtl(ModelBase pParam) {
            CreatePage(typeof(CompWinLossCompDtlView).Module.Name, typeof(CompWinLossCompDtlView).FullName, "COMPWINLOSSCOMPDTL", pParam, pParam.bActionType);
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            // Core View
            CreatePage(typeof(CompWinLossCompDtlView).Module.Name, typeof(CompWinLossCompDtlView).FullName, ViewModelCode.DEPARTMENTDTL, pParam, pParam.bActionType);

            // Popup View
            //CreatePopup(typeof(CompanyDtlView), "COMPANYDTL_RTN", pParam,true);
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
        #endregion

    }
}
