using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using RollsMary.TeleBet.Service;
using RollsMary.TeleBet.TelebetService;
using RollsMary.TeleBet.View;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.TeleBet.ViewModel {
    /// <summary>
    /// OP#17393 好E投錢包管理 
    /// </summary>
    public class TelbAgentWalletTranLstViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            if (_spvm != null) {
                _spvm.Cleanup();
            }
            if (_UcPagerVM != null) {
                _UcPagerVM.Cleanup();
            }

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<TelbAgentWalletTranLstViewModel>(TypeKey);
        }

        #region private properties
        private ITelebetRepository _repository;

        #endregion private properties

        #region Constructor
        public TelbAgentWalletTranLstViewModel(ITelebetRepository pRepository) {
            _repository = pRepository;
        }
        #endregion

        #region getters and setters
        private ObservableCollection<GetTelebetAgentWalletTranListResult> __TelebetAgentWalletTranList;
        public ObservableCollection<GetTelebetAgentWalletTranListResult> TelebetAgentWalletTranList { get { return __TelebetAgentWalletTranList; } set { Set(() => TelebetAgentWalletTranList, ref __TelebetAgentWalletTranList, value); } }

        //Search Panel Binding
        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();
                    //上線， 中文姓名，登入戶口，狀態
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.AgentCode, pSeq = 1, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcList1, pSeq = 5, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pUcList_ItemList = Share.Global.OptionLst.TelbAgentWalletStatusLst.OptionsAll, pUcList_ItemListName = Lang.wStatus });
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

        #region ICommand
        private ICommand _EditGrid;
        public ICommand EditGrid {
            get {
                if (_EditGrid == null) {

                    _EditGrid = new RelayCommand<GetTelebetAgentWalletTranListResult>(OnEditCommand);

                }
                return _EditGrid;
            }
        }

        private ICommand _PopDetail;
        public ICommand PopDetail {
            get {
                if (_PopDetail == null) {
                    _PopDetail = new RelayCommand<object>((param) => OnPopDetail(param));
                }
                return _PopDetail;
            }
        }

        #endregion


        #region public function
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.TELBAGENTWALLETTRANLST;
            ModuleTitle = Lang.typeTELBAGENTWALLETTRANLST_Core;
            TitleName = Lang.typeTELBAGENTWALLETTRANLST_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();
        }

        public override void Run_AddCommand() {
            // ModelBase _param = new ModelBase() { bRowID = -1, bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
            // CreatePageTelbAgentWalletTranDtl(_param);
            //CreateTelbAgentWalletPage ModelBase _param = new EditRemittanceTranMessage() { RowId = -1, bActionType = ActionType.INSERT, pActionType = 'I', bFunctionCd = FunctionCd };

            CreateTelbAgentWalletPage(-1, ActionType.INSERT);
            base.Run_AddCommand();
        }

        public override bool Before_SearchCommand() {
            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            //LoadData();
            SearchStr_Org = _spvm.GetSearchStr();
            _UcPagerVM.PageNum = 1;
            base.Run_SearchCommand();
        }

        public override void Run_ResetCommand() {
            _spvm.Reset();
            base.Run_ResetCommand();
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {

            if (pActionType == ActionType.EDIT.ToString()) {
                CreateTelbAgentWalletPage(pParam.bRowID, ActionType.EDIT);
            }
        }


        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            if (pRtnType == PopupResultType.Success) {
                Run_Base_Command(CommandLst.SearchCommand);
            }
            base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);
        }
        #endregion

        #region private function
        private async void LoadData() {
            GetTelebetAgentWalletTranListRt _rt = new GetTelebetAgentWalletTranListRt() {
                pAgentCodeIn = _spvm.UcAgentCodeVM.wAgentCodeIn,
                pStatus = _spvm.UcList1VM.SelectedItem.Key,
                pLineGrp = LoginInfo.wLineGrp,
                bPageNum = UcPagerVM.PageNum,
                bPageSize = UcPagerVM.PageSize
            };

            try {
                IsBusy = true;
                GetTelebetAgentWalletTranListRp _rp = await _repository.GetTelebetAgentWalletTranListAsync(_rt);
                if (_rp.msg == "OK") {
                    if (_rp.wLst.Count() > 0) {
                        TelebetAgentWalletTranList = new ObservableCollection<GetTelebetAgentWalletTranListResult>(_rp.wLst);
                        TelebetAgentWalletTranList.Where(r => (r.wActionType == "CASH_IN" && !string.IsNullOrEmpty(r.wChipGuid)) || (r.wActionType == "CASH_OUT" && !string.IsNullOrEmpty(r.wGuid))).ToList().ForEach(r => r.wIsShowDetail = true);
                        UcPagerVM.RecordCount = _rp.wLst.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                    } else {
                        UcPagerVM.RecordCount = 0;
                        if (TelebetAgentWalletTranList != null) {
                            TelebetAgentWalletTranList.Clear();
                        }

                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);

                }
            } finally {
                IsBusy = false;
            }
        }
        private void SetInitSearchPanel() {
            // _spvm.Cleanup();

        }

        //private void CreatePageTelbAgentWalletTranDtl(ModelBase pParam) {
        //    CreatePage(typeof(TelbAgentWalletTranDtlView).Module.Name, typeof(TelbAgentWalletTranDtlView).FullName, ViewModelCode.TELBAGENTWALLETTRANDTL, pParam, pParam.bActionType);

        //}

        private void CreateTelbAgentWalletPage(long rowID, ActionType actionType) {
            CreateFlowPopup(
              typeof(TelbAgentWalletTranDtlView).Module.Name,
              typeof(TelbAgentWalletTranDtlView).FullName,
              ViewModelCode.TELBAGENTWALLETTRANDTL,
              new FlowModel() {
                  bFlowCd = "EasyBetWallet",
                  pTelebetWalletRowID = rowID,
                  bCompNo = LoginInfo.wCompNo,
                  bCageCodeIn = LoginInfo.wCageCodeIn,
                  bActionType = actionType
              },
              new Model.EasyBetWalletModel() { wTelebetWalletRowID = rowID, bActionType = actionType, bRowID = rowID }, actionType
          );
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
                    //LoadDtlData();
                    break;
            }

        }

        private void OnEditCommand(GetTelebetAgentWalletTranListResult param) {
            if (param != null) {
                ModelBase _param = new ModelBase() { bRowID = param.RowID, bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd };
                Check_ActionCodeProcess("EDIT", _param);
            }
        }

        private void OnPopDetail(object pRecord) {
            if (pRecord != null && pRecord is GetTelebetAgentWalletTranListResult) {
                GetTelebetAgentWalletTranListResult _model = (GetTelebetAgentWalletTranListResult)pRecord;
                string _guid = (_model.wActionType == "CASH_IN" ?
                                  (_model.wCapitalType == "MARKER" ? _model.wIOUGuid : _model.wChipGuid) :
                                  _model.wGuid);
                CreatePopup_TransferAllTran(_guid);
            }

        }

        #endregion
    }
}
