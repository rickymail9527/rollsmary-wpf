using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Expense.ExpenseService;
using RollsMary.Expense.Model;
using RollsMary.Expense.Service;
using RollsMary.Expense.View;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.Expense.ViewModel {
    /// <summary>
    /// 卡消費管理
    /// </summary>
    public class BTMVisaCardLstViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (_UcPagerVM != null) {
                _UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                _UcPagerVM.Cleanup();
            }
            _spvm.Cleanup();
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<BTMVisaCardLstViewModel>(TypeKey);
        }

        private ExpenseRepository _repository = new ExpenseRepository();
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.BTMVISACARDLST;
            ModuleTitle = Lang.typeBTMVISACARDLST_Core;

            TitleName = Lang.typeBTMVISACARDLST_Core;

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

        private ObservableCollection<GetAgentCardResult> _AgentCardResult;
        public ObservableCollection<GetAgentCardResult> AgentCardResult { get { return _AgentCardResult; } set { Set(() => AgentCardResult, ref _AgentCardResult, value); } }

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

        public override void Run_AddCommand() {
            ModelBase _param = new BTMVisaCardModel() { RowId = -1, bActionType = ActionType.INSERT, pActionType = 'I' };
            CreateBTMVisaCardDtl(_param);
            base.Run_AddCommand();
        }

        public override void Run_PreviewCommand() {

            CreateBTMVisaCardApplyLst();
            base.Run_PreviewCommand();
        }

        //public override void Run_ExportCommand() {
        //    OnExcelReport();
        //    base.Run_ExportCommand();
        //}


        //public override void Run_ListViewExportCommand(object pListView) {
        //    base.Base_ListViewExport<GetAgentCardResult>(pListView);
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

        //private ICommand _setCredit;
        //public ICommand setCredit {
        //    get {
        //        if (_setCredit == null) {
        //            _setCredit = new RelayCommand<object>((param) => SetCredit(param));
        //        }
        //        return _setCredit;
        //    }
        //}

        //private ICommand _setTempCredit;
        //public ICommand setTempCredit {
        //    get {
        //        if (_setTempCredit == null) {
        //            _setTempCredit = new RelayCommand<object>((param) => SetTempCredit(param));
        //        }
        //        return _setTempCredit;
        //    }
        //}

        private ICommand _newCashTran;
        public ICommand newCashTran {
            get {
                if (_newCashTran == null) {
                    _newCashTran = new RelayCommand<object>((param) => NewCashTran(param));
                }
                return _newCashTran;
            }
        }

        private ICommand _setCredit;
        public ICommand setCredit {
            get {
                if (_setCredit == null) {
                    _setCredit = new RelayCommand<object>((param) => SetCredit(param));
                }
                return _setCredit;
            }
        }

        #region Function
        private async void LoadData() {

            try {
                IsBusy = true;
                string _agentCodeIn = _spvm.UcAgentCodeVM.wAgentCodeIn == null ? string.Empty : _spvm.UcAgentCodeVM.wAgentCodeIn;
                GetAgentCardRt _rt = new GetAgentCardRt() {
                    pAgentCodeIn = _agentCodeIn,
                    pHolderName = _spvm.wText1,
                    pStatus = "A",
                    pCardGroup = AgentCard_CardType.BNU.ToString(),
                    bUserLineGrp = LoginInfo.wLineGrp,
                    bPageNum = _UcPagerVM.PageNum,
                    bPageSize = _UcPagerVM.PageSize
                };
                GetAgentCardRp _u = await _repository.GetAgentCard(_rt);

                if (_u.wRecordCount > 0) {
                    AgentCardResult = new ObservableCollection<GetAgentCardResult>(_u.mLst);
                    _UcPagerVM.RecordCount = AgentCardResult.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                    if (_spvm != null) {
                        _spvm.ShowShortSearchPanel();
                    }
                } else {
                    _UcPagerVM.RecordCount = 0;
                    if (AgentCardResult != null)
                        AgentCardResult.Clear();

                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            } finally {
                IsBusy = false;
            }
        }

        private void EditData(object pRecord) {
            //Check_ActionCodeProcess(ActionType.EDIT.ToString(), new AgentCardModel() { RowId = ((GetAgentCardResult)pRecord).RowID, bFunctionCd = ViewModelCode.AGENTCARDDTL, pActionType = 'U',bActionType = ActionType.EDIT });
            CreatePopup(typeof(BTMVisaCardDtlView), "", new BTMVisaCardModel() { RowId = ((GetAgentCardResult)pRecord).RowID, bFunctionCd = ViewModelCode.BTMVISACARDDTL, pActionType = 'U', bActionType = ActionType.EDIT }, true, ActionType.EDIT, true);
        }

        private void CreateBTMVisaCardDtl(ModelBase pParam) {
            //CreatePage(typeof(BTMVisaCardDtlView).Module.Name, typeof(BTMVisaCardDtlView).FullName, "BTMVISACARDDTL", pParam, pParam.bActionType);
            CreatePopup(typeof(BTMVisaCardDtlView), "", pParam, true, pParam.bActionType, true);
        }

        private void CreateBTMVisaCardApplyLst() {
            CreatePage(typeof(BTMVisaCardApplyLstView).Module.Name, typeof(BTMVisaCardApplyLstView).FullName, "BTMVISACARDAPPLYLST", null, ActionType.PREVIEW);
        }

        //private void SetCredit(object pRecord) {
        //    Check_ActionCodeProcess(ActionType.EDIT.ToString(), new AgentCardModel() { RowId = ((GetAgentCardResult)pRecord).RowID, bFunctionCd = ViewModelCode.SETCREDIT, pActionType = 'U', bActionType = ActionType.EDIT }, ViewModelCode.SETCREDIT);
        //}

        //private void SetTempCredit(object pRecord) {
        //    Check_ActionCodeProcess(ActionType.EDIT.ToString(), new AgentCardTranModel() { pCardCodeIn = ((GetAgentCardResult)pRecord).wCardCodeIn, RowId = ((GetAgentCardResult)pRecord).RowID, bFunctionCd = ViewModelCode.AGENTCARDCREDITTRAN, pActionType = 'U', bActionType = ActionType.EDIT }, ViewModelCode.AGENTCARDCREDITTRAN);
        //}

        private void NewCashTran(object pRecord) {
            Check_ActionCodeProcess(ActionType.EDIT.ToString(), new AgentCardTranModel() { pCardCodeIn = ((GetAgentCardResult)pRecord).wCardCodeIn, bFunctionCd = ViewModelCode.AGENTCARDCASHTRAN, pActionType = 'I', bActionType = ActionType.INSERT }, ViewModelCode.AGENTCARDCASHTRAN);
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            // Core View
            switch (pParam.bFunctionCd) {
                //case ViewModelCode.AGENTCARDDTL:
                //    CreatePageAgentCardDtl(pParam);
                //    break;

                case ViewModelCode.BTMVISACARDCREDIT:
                    CreatePopupSetCredit(pParam);
                    break;

                    //case ViewModelCode.AGENTCARDCREDITTRAN:
                    //    CreatePopupAgentCardCreditTran(pParam);
                    //    break;

                    //case ViewModelCode.AGENTCARDCASHTRAN:
                    //    CreatePopupAgentCardCashTran(pParam);
                    //    break;
            }

        }

        private void CreatePageAgentCardDtl(ModelBase pParam) {
            CreatePage(typeof(AgentCardDtlView).Module.Name, typeof(AgentCardDtlView).FullName, ViewModelCode.AGENTCARDDTL, pParam, pParam.bActionType);
        }

        private void CreatePopupSetCredit(ModelBase pParam) {
            //CreatePage(typeof(SetCreditView).Module.Name, typeof(SetCreditView).FullName, ViewModelCode.SETCREDIT, pParam, pParam.bActionType);
            CreatePopup(typeof(BTMVisaCardCreditView), "", pParam, true, pParam.bActionType);
        }

        private void CreatePopupAgentCardCreditTran(ModelBase pParam) {
            //CreatePage(typeof(AgentCardCreditTranView).Module.Name, typeof(AgentCardCreditTranView).FullName, ViewModelCode.AGENTCARDCREDITTRAN, pParam, pParam.bActionType);
            CreatePopup(typeof(AgentCardCreditTranView), "", pParam, true, pParam.bActionType);
        }

        private void CreatePopupAgentCardCashTran(ModelBase pParam) {
            //CreatePage(typeof(AgentCardCashTranView).Module.Name, typeof(AgentCardCashTranView).FullName, ViewModelCode.AGENTCARDCASHTRAN, pParam, pParam.bActionType);
            CreatePopup(typeof(AgentCardCashTranView), "", pParam, true, pParam.bActionType);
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

        private void SetCredit(object pRecord) {
            Check_ActionCodeProcess(ActionType.EDIT.ToString(), new AgentCardModel() { RowId = ((GetAgentCardResult)pRecord).RowID, bFunctionCd = ViewModelCode.BTMVISACARDCREDIT, pActionType = 'U', bActionType = ActionType.EDIT }, ViewModelCode.BTMVISACARDCREDIT);
        }
        #endregion



        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            LoadData();
        }
    }
}
