
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Expense.ExpenseService;
using RollsMary.Expense.Service;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;

namespace RollsMary.Expense.ViewModel {
    /// <summary>
    /// 卡消費管理
    /// </summary>
    public class BTMVisaCardApplyLstViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (_UcPagerVM != null) {
                _UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                _UcPagerVM.Cleanup();
            }
            _spvm.Cleanup();
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<BTMVisaCardApplyLstViewModel>(TypeKey);
        }

        private ExpenseRepository _repository = new ExpenseRepository();
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.BTMVISACARDAPPLYLST;
            ModuleTitle = Lang.typeBTMVISACARDAPPLYLST_Core;

            TitleName = Lang.typeBTMVISACARDAPPLYLST_Core;

            base.Set_ViewModel();
        }

        //Search Panel Binding
        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();

                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.AgentCode, pSeq = 1, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Text1, pSeq = 3, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pText_Text = Lang.txtHolderCName });
                    var _statusList = new List<Option>();
                    _statusList.Add(new Option() { Title = Lang.global_txtAll, Key = "" });
                    _statusList.Add(new Option() { Title = Lang.Expense_txtBTMVisaCardStatus_I, Key = "I" });
                    _statusList.Add(new Option() { Title = Lang.Expense_txtBTMVisaCardStatus_A, Key = "A" });
                    _statusList.Add(new Option() { Title = Lang.Expense_txtBTMVisaCardStatus_R, Key = "R" });

                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcList1, pSeq = 4, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pUcList_ItemList = _statusList });

                    var _applyType = new List<Option>();
                    _applyType.Add(new Option() { Title = Lang.global_txtAll, Key = "" });
                    _applyType.Add(new Option() { Title = Lang.Expense_txtNewApply, Key = "A" });
                    _applyType.Add(new Option() { Title = Lang.Expense_txtCreditChange, Key = "C" });

                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcList2, pSeq = 5, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pUcList_ItemList = _applyType });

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

        private ObservableCollection<GetAgentCardApplicationResult> _AgentCardApplicationResult;
        public ObservableCollection<GetAgentCardApplicationResult> AgentCardApplicationResult { get { return _AgentCardApplicationResult; } set { Set(() => AgentCardApplicationResult, ref _AgentCardApplicationResult, value); } }

        private GetAgentCardRt _InquiryModel = new GetAgentCardRt();
        public GetAgentCardRt InquiryModel { get { return _InquiryModel; } set { Set(() => InquiryModel, ref _InquiryModel, value); } }

        //Command Function
        public override void Preload() {
            Run_Base_Command(CommandLst.SearchCommand);
        }


        //public override void Run_AddCommand() {
        //    ModelBase _param = new EditAgentCardMessage() { RowId = -1, bActionType = ActionType.INSERT, pActionType = 'I' };
        //    base.Run_AddCommand();
        //}

        public override void Run_ResetCommand() {
            if (_spvm != null) {
                _spvm.Reset();
            }
            Run_Base_Command(CommandLst.SearchCommand);
            base.Run_ResetCommand();
        }

        public override bool Before_SearchCommand() {
            SearchStr = _spvm.GetSearchStr();
            __PageAgentCodeIn = _spvm.UcAgentCodeVM.wAgentCodeIn;

            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            //LoadData();
            SearchStr_Org = _spvm.GetSearchStr();
            _UcPagerVM.PageNum = 1;
            base.Run_SearchCommand();
        }

        //public override void Run_ExportCommand() {
        //    OnExcelReport();
        //    base.Run_ExportCommand();
        //}


        //public override void Run_ListViewExportCommand(object pListView) {
        //    base.Base_ListViewExport<GetAgentCardResult>(pListView);
        //}

        //Grid Command

        #region Function
        private async void LoadData() {

            try {
                IsBusy = true;
                string _agentCodeIn = _spvm.UcAgentCodeVM.wAgentCodeIn == null ? string.Empty : _spvm.UcAgentCodeVM.wAgentCodeIn;
                GetAgentCardApplicationRt _rt = new GetAgentCardApplicationRt() {
                    pAgentCodeIn = _agentCodeIn, pHolderName = _spvm.wText1, pStatus = _spvm.UcList1VM.SelectedItem.Key,
                    pApplicationType = _spvm.UcList2VM.SelectedItem.Key, bPageNum = _UcPagerVM.PageNum, bPageSize = _UcPagerVM.PageSize
                };
                GetAgentCardApplicationRp _u = await _repository.GetAgentCardApplication(_rt);

                if (_u.wRecordCount > 0) {
                    AgentCardApplicationResult = new ObservableCollection<GetAgentCardApplicationResult>(_u.mLst);
                    _UcPagerVM.RecordCount = AgentCardApplicationResult.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                    if (_spvm != null) {
                        _spvm.ShowShortSearchPanel();
                    }
                } else {
                    _UcPagerVM.RecordCount = 0;
                    if (AgentCardApplicationResult != null)
                        AgentCardApplicationResult.Clear();

                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            } finally {
                IsBusy = false;
            }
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



        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            LoadData();
        }
    }
}
