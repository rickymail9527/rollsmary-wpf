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
using System.ComponentModel;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.TeleBet.ViewModel {
    /// <summary>
    /// OP#17393 好E投錢包管理 
    /// </summary>
    public class TelbAgentWalletTranLstViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            if (_spvm != null) {
                _spvm.UcAgentCodeVM.PropertyChanged -= UcAgentCodeVM_PropertyChanged;
                _spvm.UcCompanyVM.PropertyChanged -= UcCompanyVM_PropertyChanged;
                _spvm.UcList2VM.PropertyChanged -= UcList2VM_PropertyChanged;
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
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcList1, pSeq = 2, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pUcList_ItemList = Share.Global.OptionLst.TelbAgentWalletStatusLst.OptionsAll, pUcList_ItemListName = Lang.wStatus });

                    //過濾器要加:   3.地區 場館; 4. 時間段;5.貨幣; 6.佔成數  20180518

                    //_spvm.SearchPanelModel.Add(new SearchPanelModel {
                    //    pControl = SearchControl.Company,
                    //    pSeq = 3,
                    //    pVisibility = true,
                    //    pParentPanel = ParentPanel.NormalPanel
                    //});

                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.DateTimePeriod, pSeq = 3, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });

                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.Company,
                        pSeq = 4,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pCompIsShowLocation = true,
                        pCompIsShowCurrCode = false
                    });
                    List<Option> _lstAll = new List<Option>();
                    int _wCompNo = LoginInfo.wCompNo;

                    //2018-09-13 OP#20969,好e投錢包管理貨幣
                    if (_wCompNo == 30) {
                        _lstAll = Share.Global.OptionLst.CurrCodeLst.OptionsAllForComp30;
                    } else if (LoginInfo.wLocation == "philippines") {
                        _lstAll = Share.Global.OptionLst.CurrCodeLst.OptionsAllForPHI;
                    } else {
                        _lstAll.Add(new Option() { Key = "", Title = Lang.txtAll });
                        SysInfo.CurrencyList.Where(q => q.wCurrCodeAvailable == 'Y' & SysInfo.UcCompany.Where(c => c.wCompNo == _wCompNo).FirstOrDefault().wCurrCodeAvailable.Contains(q.wCurrCode)).ToList().ForEach(r => _lstAll.Add(new Option() { Title = r.wCName, Key = r.wCurrCode }));
                    }

                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.UcList2,
                        pSeq = 5,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pUcList_ShowType = UcListShowType.ComboBox,
                        pUcList_ItemList = _lstAll,
                        pUcList_ItemListName = Lang.global_txtCurrCode
                    });

                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.UcList3,
                        pSeq = 6,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pUcList_ShowType = UcListShowType.ComboBox,
                        pUcList_ItemList = Share.Global.OptionLst.TelbWalletTranRatioOptLst.OptionsAll,
                        pUcList_ItemListName = Lang.txtProportion
                    });

                    _spvm.UcAgentCodeVM.PropertyChanged -= UcAgentCodeVM_PropertyChanged;
                    _spvm.UcAgentCodeVM.PropertyChanged += UcAgentCodeVM_PropertyChanged;

                    _spvm.UcCompanyVM.PropertyChanged -= UcCompanyVM_PropertyChanged;
                    _spvm.UcCompanyVM.PropertyChanged += UcCompanyVM_PropertyChanged;

                    _spvm.UcList2VM.PropertyChanged -= UcList2VM_PropertyChanged;
                    _spvm.UcList2VM.PropertyChanged += UcList2VM_PropertyChanged;
                    SetInitSearchPanel();
                }
                return _spvm;
            }
        }

        private void UcAgentCodeVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            LoadTelebetAgentWalletBalData((_spvm.UcAgentCodeVM == null) ? "" : _spvm.UcAgentCodeVM.wAgentCodeIn);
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

        private ObservableCollection<GetTelebetAgentWalletBalByAgentCodeInResult> __TelebetAgentWalletBalByAgentCodeIn;
        public ObservableCollection<GetTelebetAgentWalletBalByAgentCodeInResult> TelebetAgentWalletBalByAgentCodeIn {
            get { return __TelebetAgentWalletBalByAgentCodeIn; }
            set {
                Set(() => TelebetAgentWalletBalByAgentCodeIn, ref __TelebetAgentWalletBalByAgentCodeIn, value);
            }
        }

        private int _AgentCodeWidth;

        public int AgentCodeWidth {
            get { return _AgentCodeWidth; }
            set {
                Set(() => AgentCodeWidth, ref _AgentCodeWidth, value);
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

        private ICommand _OutAmount_PopPageCommand;
        public ICommand OutAmount_PopPageCommand {
            get {
                if (_OutAmount_PopPageCommand == null) {

                    _OutAmount_PopPageCommand = new RelayCommand<object>(OnOutAmount_PopPageCommand);

                }
                return _OutAmount_PopPageCommand;
            }
        }

        private ICommand _WinLossAmount_PopPageCommand;
        public ICommand WinLossAmount_PopPageCommand {
            get {
                if (_WinLossAmount_PopPageCommand == null) {

                    _WinLossAmount_PopPageCommand = new RelayCommand<object>(OnWinLossAmount_PopPageCommand);

                }
                return _WinLossAmount_PopPageCommand;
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

            CreateTelbAgentWalletPage(-1, string.Empty, ActionType.INSERT);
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
                CreateTelbAgentWalletPage(pParam.bRowID, pParam.bAgentCodeIn, ActionType.EDIT);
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
            decimal _ratio;

            decimal.TryParse(_spvm.UcList3VM.SelectedItem.Key, out _ratio);
            GetTelebetAgentWalletTranListRt _rt = new GetTelebetAgentWalletTranListRt() {
                pAgentCodeIn = _spvm.UcAgentCodeVM.wAgentCodeIn,
                pStatus = _spvm.UcList1VM.SelectedItem.Key,
                pRatio = _ratio,
                pCurrCode = _spvm.UcList2VM.SelectedItem.Key,
                pCompNo = _spvm.UcCompanyVM.wCompNo,
                pCageCodeIn = _spvm.UcCompanyVM.wCageCodeIn,
                pBeginDt = _spvm.UcDateTimePeriodVM.wFmDateTime,
                pEndDt = _spvm.UcDateTimePeriodVM.wToDateTime,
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

            LoadTelebetAgentWalletBalData(_spvm.UcAgentCodeVM.wAgentCodeIn);



        }

        private async void LoadTelebetAgentWalletBalData(string pAgentCodeIn) {
            //if (string.IsNullOrEmpty(pAgentCodeIn)) {
            //    return;
            //}
            GetTelebetAgentWalletBalByAgentCodeInRt _rt = new GetTelebetAgentWalletBalByAgentCodeInRt() {
                pAgentCodeIn = pAgentCodeIn,
            };

            try {
                IsBusy2 = true;
                GetTelebetAgentWalletBalByAgentCodeInRp _rp = await _repository.GetTelebetAgentWalletBalByAgentCodeInAsync(_rt);
                if (_rp.msg == "OK") {
                    if (_rp.wLst.Count() > 0) {
                        TelebetAgentWalletBalByAgentCodeIn = new ObservableCollection<GetTelebetAgentWalletBalByAgentCodeInResult>(_rp.wLst);
                    } else {
                        TelebetAgentWalletBalByAgentCodeIn = new ObservableCollection<GetTelebetAgentWalletBalByAgentCodeInResult>();
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                    if (string.IsNullOrEmpty(pAgentCodeIn)) {
                        AgentCodeWidth = 0;
                    } else {
                        AgentCodeWidth = 145;
                    }

                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }
            } finally {
                IsBusy2 = false;
            }
        }
        private void SetInitSearchPanel() {
            // _spvm.Cleanup();

        }

        //private void CreatePageTelbAgentWalletTranDtl(ModelBase pParam) {
        //    CreatePage(typeof(TelbAgentWalletTranDtlView).Module.Name, typeof(TelbAgentWalletTranDtlView).FullName, ViewModelCode.TELBAGENTWALLETTRANDTL, pParam, pParam.bActionType);

        //}

        private void CreateTelbAgentWalletPage(long rowID, string pAgentCodeIn, ActionType actionType) {
            CreateFlowPopup(
              typeof(TelbAgentWalletTranDtlView).Module.Name,
              typeof(TelbAgentWalletTranDtlView).FullName,
              ViewModelCode.TELBAGENTWALLETTRANDTL,
              new FlowModel() {
                  bFlowCd = "EasyBetWallet",
                  pTelebetWalletRowID = rowID,
                  pAgentCodeIn = pAgentCodeIn,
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
                ModelBase _param = new ModelBase() { bRowID = param.RowID, bAgentCodeIn = param.wAgentCodeIn, bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd };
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

        private void UcList2VM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "SelectedItem":
                    if (_spvm.UcList2VM == null || _spvm.UcList2VM.SelectedItem == null) {
                        return;
                    }
                    if (string.IsNullOrEmpty(_spvm.UcList2VM.SelectedItem.Key)) {
                        _spvm.UcList3VM.ItemList = Share.Global.OptionLst.TelbWalletTranRatioOptLst.OptionsAll;
                    } else if (_spvm.UcList2VM.SelectedItem.Key == "CNY") {
                        _spvm.UcList3VM.ItemList = Share.Global.OptionLst.TelbWalletTranRatioOptLst.OptionsCNYAll;
                    } else {
                        _spvm.UcList3VM.ItemList = Share.Global.OptionLst.TelbWalletTranRatioOptLst.OptionsHKDAll;
                    }
                    break;
                default:
                    break;
            }

        }


        private void UcCompanyVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wCompNo":
                    if (_spvm.UcCompanyVM != null && _spvm.UcCompanyVM.wCompNo > 0) {
                        List<Option> _lst = new List<Option>();

                        //2018-09-13 OP#20969,好e投錢包管理貨幣
                        if (_spvm.UcCompanyVM.wCompNo == 30) {
                            _lst = Share.Global.OptionLst.CurrCodeLst.OptionsAllForComp30;
                        } else if (_spvm.UcCompanyVM.wLocation == "philippines") {
                            _lst = Share.Global.OptionLst.CurrCodeLst.OptionsAllForPHI;
                        } else {
                            _lst.Add(new Option() { Key = "", Title = Lang.txtAll });
                            SysInfo.CurrencyList.Where(q => q.wCurrCodeAvailable == 'Y' & SysInfo.UcCompany.Where(c => c.wCompNo == _spvm.UcCompanyVM.wCompNo).FirstOrDefault().wCurrCodeAvailable.Contains(q.wCurrCode)).ToList().ForEach(r => _lst.Add(new Option() { Title = r.wCName, Key = r.wCurrCode }));
                        }
                        _spvm.UcList2VM.ItemList = _lst;
                    }
                    break;
                default:
                    break;
            }
        }

        private void OnOutAmount_PopPageCommand(object o) {
            if (o != null && o is GetTelebetAgentWalletBalByAgentCodeInResult) {
                GetTelebetAgentWalletBalByAgentCodeInResult _m = (GetTelebetAgentWalletBalByAgentCodeInResult)o;
                CreatePopupTelbWalletTranAmountInfo(_m, _m.wRatio, "wOutAmount");
            }
        }

        private void OnWinLossAmount_PopPageCommand(object o) {
            if (o != null && o is GetTelebetAgentWalletBalByAgentCodeInResult) {
                GetTelebetAgentWalletBalByAgentCodeInResult _m = (GetTelebetAgentWalletBalByAgentCodeInResult)o;
                CreatePopupTelbWalletTranAmountInfo(_m, _m.wRatio, "wWinLossAmount");
            }
        }

        private void CreatePopupTelbWalletTranAmountInfo(GetTelebetAgentWalletBalByAgentCodeInResult m, decimal? ratio, string pType) {
            GetTelebetCustomerIDAmountInfoRt _rt = new GetTelebetCustomerIDAmountInfoRt() {
                pAgentCodeIn = m.wAgentCodeIn,
                pCurrCode = m.wCurrCode,
                pRatio = ratio
            };

            CreatePopup(typeof(View.Popup.PopupTelbWalletTranAmountInfoView), typeof(View.Popup.PopupTelbWalletTranAmountInfoView).Name, new ModelBase() {
                bData = _rt,
                bType = pType,
                bFunctionCd = ViewModelCode.TELBAGENTWALLETTRANDTL,
                bActionType = ActionType.SEARCH
            }, true, ActionType.SEARCH);

        }

        #endregion
    }
}
