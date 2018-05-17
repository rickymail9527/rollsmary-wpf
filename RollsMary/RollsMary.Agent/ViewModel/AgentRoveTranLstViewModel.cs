using GalaSoft.MvvmLight.Command;

using RollsMary.Base.ViewModel;
using RollsMary.Base.Model;
using RollsMary.Share.Global;
using RollsMary.Share.Resources;
using RollsMary.Agent.View;
using RollsMary.Agent.Model;
using RollsMary.Agent.Service;
using RollsMary.Agent.AgentService;
using RollsMary.Share.Global.Constants;

using System.Collections.ObjectModel;
using System.Collections.Generic;
using System.Linq;
using System.Windows.Input;

using RollsMary.Base.ViewModel.UserControls;
using System;
using RollsMary.Share.Models;

namespace RollsMary.Agent.ViewModel {
    public class AgentRoveTranLstViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        private AgentRepository _repository = new AgentRepository();
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.AGENTROVETRANLST;
            ModuleTitle = Lang.txtAgentRoveTranLst;
            this.TitleName = Lang.txtAgentRoveTranLst;
            base.Set_ViewModel();
        }
        public override void Preload() {
            Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();
        }

        public override void Run_ResetCommand() {
            if (_spvm != null) {
                _spvm.Reset();
                SetInitSearchPanel();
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
            _UcPagerVM.PageNum = 1;
            base.Run_SearchCommand();
        }

        //public override void Run_ListViewExportCommand(object pListView) {
        //    base.Base_ListViewExport<GetRoveTranListResult>(pListView);
        //}


        //Search Panel Binding
        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Company, pSeq = 1, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.AgentCode, pSeq = 2, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.DateTimePeriod, pSeq = 3, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Text1, pSeq = 4, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pText_Text = "客人" });

                    _spvm.UcCompanyVM.IsShowDropDownComp = true;
                    _spvm.UcCompanyVM.IsShowCurrCode = _spvm.UcCompanyVM.IsShowLocation = _spvm.UcCompanyVM.IsShowCurrCode = false;

                    _spvm.UcDateTimePeriodVM.IsShowTime = false;
                    _spvm.UcDateTimePeriodVM.IsShowDateShift = false;
                    _spvm.UcDateTimePeriodVM.txtDate = Lang.wDate;

                    SetInitSearchPanel();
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

        //Command Function
        public override void Run_AddCommand() {
            ModelBase _param = new EditAgentRevoTranMessage() { RowId = -1, bActionType = ActionType.INSERT, pActionType = 'I' };
            CreatePageAgentRoveTranDtl(_param);
            base.Run_AddCommand();
        }

        private ICommand _importCommand;
        public ICommand ImportCommand {
            get {
                if (_importCommand == null) {
                    _importCommand = new RelayCommand(ImportPage);
                }
                return _importCommand;
            }
        }

        private ICommand _editGrid;
        public ICommand editGrid {
            get {
                if (_editGrid == null) {
                    _editGrid = new RelayCommand<GetRoveTranListResult>(OnEditCommand);
                }
                return _editGrid;
            }
        }

        private ObservableCollection<GetRoveTranListResult> _roveTranLstResult;
        public ObservableCollection<GetRoveTranListResult> RoveTranLstResult {
            get { return _roveTranLstResult; }
            set { Set(() => RoveTranLstResult, ref _roveTranLstResult, value); }
        }

        #region Function
        private async void LoadData() {
            try {
                IsBusy = true;
                GetRoveTranListRt pRt = new GetRoveTranListRt();
                pRt.pAgentCodeIn = _spvm.UcAgentCodeVM.wAgentCodeIn;
                pRt.pCompNo = _spvm.UcCompanyVM.wCompNo;
                if (_spvm.UcCompanyVM.wCompNo == 0)
                    pRt.pCompNo = null;
                pRt.pDateFrom = _spvm.UcDateTimePeriodVM.wFmDate;
                pRt.pDateTo = _spvm.UcDateTimePeriodVM.wToDate;
                pRt.pCustName = _spvm.wText1;
                pRt.bPageNum = UcPagerVM.PageNum;
                pRt.bPageSize = UcPagerVM.PageSize;
                //pRt.pCompNo = null;
                pRt.bSort = "NODEFAULT";

                GetRoveTranListRp _rp = new GetRoveTranListRp();
                _rp = await _repository.GetRoveTranList(pRt);
                if (_rp.msg == "OK") {
                    if (_rp.wRecordCount > 0) {
                        RoveTranLstResult = new ObservableCollection<GetRoveTranListResult>(_rp.wLst);
                        _UcPagerVM.RecordCount = RoveTranLstResult.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                        if (_spvm != null) {
                            _spvm.ShowShortSearchPanel();
                        }
                    }
                    else {
                        _UcPagerVM.RecordCount = 0;
                        if (RoveTranLstResult != null) {
                            RoveTranLstResult.Clear();
                        }
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                }
                else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }              
            }
            catch (Exception ex) {
                throw ex;
            }
            finally {
                IsBusy = false;
            }
        }

        private async void SaveData() {

        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            // Core View
            if (pActionType == "IMPORT") {

                CreatePage(typeof(ImportRoveView).Module.Name, typeof(ImportRoveView).FullName, ViewModelCode.IMPORTROVE, pParam);

            }
            else {
                CreatePageAgentRoveTranDtl(pParam);
            }

        }

        private void CreatePageAgentRoveTranDtl(ModelBase pParam) {

            CreatePage(typeof(AgentRoveTranDtlView).Module.Name, typeof(AgentRoveTranDtlView).FullName, ViewModelCode.AGENTROVETRANDTL, pParam, pParam.bActionType);

        }

        void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                    LoadData();
                    break;
            }
        }


        private void ImportPage() {
            Check_ActionCodeProcess("IMPORT", new EditCustomerMessage() { RowId = -1 });
        }

        private void OnEditCommand(GetRoveTranListResult item) {
            Check_ActionCodeProcess("EDIT", new EditAgentRevoTranMessage() { RowId = item.RowID, bActionType = ActionType.EDIT, pActionType = 'U' });
        }

        private void SetInitSearchPanel() {
            _spvm.UcCompanyVM.wCompNo = LoginInfo.wCompNo;
            _spvm.UcCompanyVM.SelectedCompany = Share.Global.SysInfo.UcCompany.Where(q => q.wLocation == _spvm.UcCompanyVM.wLocation && q.wCompNo == LoginInfo.wCompNo).FirstOrDefault();
            _spvm.UcDateTimePeriodVM.wFmDate = _spvm.UcDateTimePeriodVM.wToDate = null;
        }
        #endregion


    }
}
