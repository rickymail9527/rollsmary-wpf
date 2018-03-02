using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Settlement.Model;
using RollsMary.Settlement.Service;
using RollsMary.Settlement.SettlementService;
using RollsMary.Settlement.View;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.Settlement.ViewModel {
    /// <summary>
    /// 月結其他設定記錄
    /// </summary>
    public class SettleItemSetOtherLstViewModel : RollsMary.Base.ViewModel.ViewModelBase {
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

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<SettleItemSetOtherLstViewModel>(TypeKey);
        }

        #region private properties
        private ISettlementRepository _repository;
        #endregion

        #region Constructor
        public SettleItemSetOtherLstViewModel(ISettlementRepository repository) {
            _repository = repository;
        }
        #endregion

        #region getters and setters
        private ObservableCollection<GetSettleItemSetOtherResult> _SettleItemSetOtherResult;
        public ObservableCollection<GetSettleItemSetOtherResult> SettleItemSetOtherResult {
            get { return _SettleItemSetOtherResult; }
            set { Set(() => SettleItemSetOtherResult, ref _SettleItemSetOtherResult, value); }
        }

        //Search Panel Binding
        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();
                    //週期，戶口， 設定名稱
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Text1, pSeq = 1, pText_Text = Lang.wYearMth, pText_Type = TextType.YEARMTH, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.AgentCode, pSeq = 2, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcList1, pSeq = 3, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pUcList_ItemList = Share.Global.OptionLst.SettleOtherSetOptLst.OptionsAll, pUcList_ItemListName = Lang.txtSettingName });
                    _spvm.UcAgentCodeVM.wAgentCodeText = Lang.global_txtAgent;
                    _spvm.UcList1VM.ShowType = UcListShowType.ComboBox;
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


        //控制px_ProcessAction裏面調用的
        //private bool IsAgentInfoLite = false;
        #endregion

        #region public function
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.SETTLEITEMSETOTHERLST;
            //@@ModuleTitle = Lang.typeSETTLEITEMSETOTHERLST_Core;
            TitleName = Lang.typeSETTLEITEMSETOTHERLST_Core;
            base.Set_ViewModel();
        }
        public override void Preload() {
            Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();
        }
        public override void Run_AddCommand() {
            ModelBase _param = new EditSettleItemMessage() { RowId = -1, bActionType = ActionType.INSERT, pActionType = 'I' };
            CreatePageSettleItemSetOther(_param);
            base.Run_AddCommand();
        }
        public override void Run_ResetCommand() {
            if (_spvm != null) {
                _spvm.Reset();
                //SetInitSearchPanel();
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
            SearchStr_Org = _spvm.GetSearchStr();
            //LoadData();
            _UcPagerVM.PageNum = 1;
            base.Run_SearchCommand();
        }

        //public override void Run_ListViewExportCommand(object pListView) {
        //    base.Base_ListViewExport<GetSettleItemSetOtherResult>(pListView);
        //}
        #endregion

        #region private function
        private async void LoadData() {
            try {

                IsBusy = true;
                GetSettleItemSetOtherRt _rt = new GetSettleItemSetOtherRt() { };
                _rt.pAgentCodeIn = _spvm.UcAgentCodeVM.wAgentCodeIn;
                //_rt.pa = _spvm.UcAgentCodeVM.wAgentCName;
                _rt.pYearMth = _spvm.wText1;
                _rt.pSetCode = _spvm.UcList1VM.SelectedItem.Key;
                _rt.bPageNum = _UcPagerVM.PageNum;
                _rt.bPageSize = _UcPagerVM.PageSize;
                _rt.pLineGrp = LoginInfo.wLineGrp;
                GetSettleItemSetOtherRp _c = await _repository.GetSettleItemSetOther(_rt);
                if (_c.msg == "OK") {
                    if (_c.wRecordCount > 0) {
                        SettleItemSetOtherResult = new ObservableCollection<GetSettleItemSetOtherResult>(_c.wLst);
                        _UcPagerVM.RecordCount = SettleItemSetOtherResult.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                        if (_spvm != null) {
                            _spvm.ShowShortSearchPanel();
                        }
                    } else {
                        _UcPagerVM.RecordCount = 0;
                        if (SettleItemSetOtherResult != null) {
                            SettleItemSetOtherResult.Clear();
                        }
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _c.msg);
                }
            } catch (System.Exception) {
                throw;
            } finally {
                IsBusy = false;
            }
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            // Core View
            CreatePageSettleItemSetOther(pParam);
        }

        private void CreatePageSettleItemSetOther(ModelBase pParam) {
            //if (!IsAgentInfoLite) {

            CreatePage(typeof(SettleItemSetOtherDtlView).Module.Name, typeof(SettleItemSetOtherDtlView).FullName, ViewModelCode.SETTLEITEMSETOTHERDTL, pParam, pParam.bActionType);

            //}
            //else {
            //    GetSettleItemSetOtherResult _data = pParam.bData as GetSettleItemSetOtherResult;

            //    CreatePopup_AgentSummary(_data.wAgentCodeIn);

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

        private void EditData(object pRecord) {
            //IsAgentInfoLite = false;
            Check_ActionCodeProcess("EDIT", new EditSettleItemMessage() { RowId = ((GetSettleItemSetOtherResult)pRecord).RowID, pActionType = 'U', bActionType = ActionType.EDIT });

        }

        //private void AgentInfoLiteData(object pRecord) {
        //    //IsAgentInfoLite = true;
        //    if (pRecord is GetSettleItemSetOtherResult)
        //        Check_ActionCodeProcess("EDIT", new EditSettleItemMessage() { bData = (GetSettleItemSetOtherResult)pRecord, pActionType = 'U', bActionType = ActionType.EDIT });
        //}
        #endregion

    }
}
