using GalaSoft.MvvmLight.Command;
using RollsMary.Agent.AgentService;
using RollsMary.Agent.Model;
using RollsMary.Agent.Service;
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
using System.Windows.Input;

namespace RollsMary.Agent.ViewModel {
    /// <summary>
    /// 巨額用戶管理
    /// </summary>
    public class AgentRoveLstViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        #region private properties
        private IAgentRepository _repository;
        #endregion

        #region Constructor
        public AgentRoveLstViewModel(IAgentRepository repository) {
            _repository = repository;
        }
        #endregion

        #region getters and setters
        private ObservableCollection<GetAgentRoveListResult> _AgentRoveLstResult;

        public ObservableCollection<GetAgentRoveListResult> AgentRoveLstResult {
            get { return _AgentRoveLstResult; }
            set { Set(() => AgentRoveLstResult, ref _AgentRoveLstResult, value); }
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
                    //戶口， 狀態
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.AgentCode, pSeq = 1, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcList1, pSeq = 2, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pUcList_ItemList = Share.Global.OptionLst.AgentStatusLst.OptionsAll, pUcList_ItemListName = Lang.wStatus });
                    //日期，日期，公司
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.DateTimePeriod, pSeq = 3, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.DateTimePeriod2, pSeq = 4, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Company, pSeq = 5, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    //戶口號碼，姓名, 電話
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Text1, pSeq = 6, pText_Text = Lang.wAgentCode, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Text2, pSeq = 7, pText_Text = Lang.global_txtName, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Text3, pSeq = 8, pText_Text = Lang.global_txtTel, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.UcCompanyVM.IsShowAllLocation = _spvm.UcCompanyVM.IsShowCage = _spvm.UcCompanyVM.IsShowCurrCode = _spvm.UcCompanyVM.IsShowLocation = false;
                    _spvm.UcCompanyVM.IsShowDropDownComp = true;
                    _spvm.UcAgentCodeVM.wAgentCodeText = Lang.global_txtAgent;
                    _spvm.UcDateTimePeriodVM.txtDate = Lang.wAgentCreateDate;
                    _spvm.UcDateTimePeriod2VM.txtDate = Lang.wBirthDate;
                    _spvm.UcDateTimePeriodVM.Reset();
                    _spvm.UcDateTimePeriod2VM.Reset();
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
        #endregion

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

        //private ICommand _selectionChangedCommand;
        //public ICommand SelectionChangedCommand {
        //    get {
        //        if (_selectionChangedCommand == null) {
        //            _selectionChangedCommand = new RelayCommand<GetAgentRoveListResult>((param) => OnSelectionChangedCommand(param));
        //        }
        //        return _selectionChangedCommand;
        //    }
        //}

        //Command Function
        #endregion

        #region public function
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.AGENTROVELST;
            ModuleTitle = Lang.txtAgentRoveLst;
            TitleName = Lang.txtAgentRoveLst;
            base.Set_ViewModel();
        }
        public override void Preload() {
            Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();
        }
        public override void Run_AddCommand() {
            ModelBase _param = new EditAgentMessage() { RowId = -1, bActionType = ActionType.INSERT, pActionType = 'I' };
            CreatePageAgentRoveDtl(_param);
            base.Run_AddCommand();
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
        }

        //public override void Run_ListViewExportCommand(object pListView) {
        //    base.Base_ListViewExport<GetAgentRoveListResult>(pListView);
        //}

        #endregion

        #region private Function
        private async void LoadData() {
            try {
                IsBusy = true;
                GetAgentRoveListRt _rt = new GetAgentRoveListRt() { };
                _rt.pAgentCodeIn = _spvm.UcAgentCodeVM.wAgentCodeIn;
                //_rt.pa = _spvm.UcAgentCodeVM.wAgentCName;
                _rt.pCompNo = _spvm.UcCompanyVM.wCompNo;
                _rt.pAgentCode = _spvm.wText1;
                _rt.pCName = _spvm.wText2;
                _rt.pTel = _spvm.wText3;
                _rt.bPageNum = _UcPagerVM.PageNum;
                _rt.bPageSize = _UcPagerVM.PageSize;
                _rt.pStatus = (_spvm.UcList1VM.SelectedItem.Key ?? "").FirstOrDefault();
                _rt.pBeginCreateDate = _spvm.UcDateTimePeriodVM.wFmDateTime;
                _rt.pEndCreateDate = _spvm.UcDateTimePeriodVM.wToDateTime;
                _rt.pBeginBirthDate = _spvm.UcDateTimePeriod2VM.wFmDateTime;
                _rt.pEndBirthDate = _spvm.UcDateTimePeriod2VM.wToDateTime;

                GetAgentRoveListRp _c = await _repository.GetAgentRoveLst(_rt);
                if (_c.msg == "OK") {
                    if (_c.wRecordCount > 0) {
                        AgentRoveLstResult = new ObservableCollection<GetAgentRoveListResult>(_c.wLst);
                        _UcPagerVM.RecordCount = AgentRoveLstResult.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                        if (_spvm != null) {
                            _spvm.ShowShortSearchPanel();
                        }
                    } else {
                        _UcPagerVM.RecordCount = 0;
                        if (AgentRoveLstResult != null) {
                            AgentRoveLstResult.Clear();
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
            Check_ActionCodeProcess("EDIT", new EditAgentMessage() { RowId = ((GetAgentRoveListResult)pRecord).RowID, pActionType = 'U', bActionType = ActionType.EDIT });
            //Check_ActionCodeProcess("EDIT", new EditAgentMessage() { RowId = ((GetAgentRoveListResult)pRecord).RowID });

        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            // Core View
            CreatePageAgentRoveDtl(pParam);
        }

        private void CreatePageAgentRoveDtl(ModelBase pParam) {

            CreatePage(typeof(AgentRoveDtlView).Module.Name, typeof(AgentRoveDtlView).FullName, ViewModelCode.AGENTROVEDTL, pParam, pParam.bActionType);

        }

        void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                    LoadData();
                    break;
            }
        }

        private void SetInitSearchPanel() {
            _spvm.UcCompanyVM.wCompNo = 0;
        }

        #endregion
    }
}
