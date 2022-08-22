using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.ComponentModel;
using System.Linq;
using System.Windows.Input;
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

namespace RollsMary.TeleBet.ViewModel {
    /// <summary>
    /// 好E投錢包管理V3
    /// </summary>
    public class TelebetWalletTranLstViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            if (_spvm != null) {
                _spvm.UcCompanyVM.PropertyChanged -= UcCompanyVM_PropertyChanged;
                _spvm.UcList2VM.PropertyChanged -= UcList2VM_PropertyChanged;
                _spvm.Cleanup();
            }
            if (_UcPagerVM != null) {
                _UcPagerVM.Cleanup();
            }

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<TelebetWalletTranLstViewModel>(TypeKey);
        }

        #region private properties
        private ITelebetRepository _repository;
        #endregion private properties

        #region Constructor
        public TelebetWalletTranLstViewModel(ITelebetRepository pRepository) {
            _repository = pRepository;
        }
        #endregion

        #region getters and setters
        private ObservableCollection<GetTelebetWalletTranListResult> __TelebetWalletTranList;
        public ObservableCollection<GetTelebetWalletTranListResult> TelebetWalletTranList { get { return __TelebetWalletTranList; } set { Set(() => TelebetWalletTranList, ref __TelebetWalletTranList, value); } }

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
                    /*
                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.UcList3,
                        pSeq = 6,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pUcList_ShowType = UcListShowType.ComboBox,
                        pUcList_ItemList = Share.Global.OptionLst.TelbWalletTranRatioOptLst.OptionsAll,
                        pUcList_ItemListName = Lang.txtProportion
                    });*/

                    _spvm.UcCompanyVM.PropertyChanged -= UcCompanyVM_PropertyChanged;
                    _spvm.UcCompanyVM.PropertyChanged += UcCompanyVM_PropertyChanged;
                    _spvm.UcCompanyVM.wCompNo = 0;

                    _spvm.UcList2VM.PropertyChanged -= UcList2VM_PropertyChanged;
                    _spvm.UcList2VM.PropertyChanged += UcList2VM_PropertyChanged;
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

        private ObservableCollection<GetTelebetWalletBalByAgentCodeInResult> __TelebetWalletBalByAgentCodeIn;
        public ObservableCollection<GetTelebetWalletBalByAgentCodeInResult> TelebetWalletBalByAgentCodeIn {
            get { return __TelebetWalletBalByAgentCodeIn; }
            set {
                Set(() => TelebetWalletBalByAgentCodeIn, ref __TelebetWalletBalByAgentCodeIn, value);
            }
        }

        private GetTelebetWalletBalByAgentCodeInResult __TelebetWalletBalByAgentCodeInItem = new GetTelebetWalletBalByAgentCodeInResult();
        public GetTelebetWalletBalByAgentCodeInResult TelebetWalletBalByAgentCodeInItem {
            get { return __TelebetWalletBalByAgentCodeInItem; }
            set {
                Set(() => TelebetWalletBalByAgentCodeInItem, ref __TelebetWalletBalByAgentCodeInItem, value);
                if (TelebetWalletBalByAgentCodeInItem != null) {
                    GetTelebetAgentRatioAmountLstByCurrCode(TelebetWalletBalByAgentCodeInItem.CurrCode);
                }
            }
        }

        private ObservableCollection<GetTelebetAgentRatioAmountLstResult> __DisGetTelebetAgentRatioAmountLst;
        public ObservableCollection<GetTelebetAgentRatioAmountLstResult> DisGetTelebetAgentRatioAmountLst {
            get { return __DisGetTelebetAgentRatioAmountLst; }
            set {
                Set(() => DisGetTelebetAgentRatioAmountLst, ref __DisGetTelebetAgentRatioAmountLst, value);
            }
        }


        private ObservableCollection<GetTelebetAgentRatioAmountLstResult> __GetTelebetAgentRatioAmountLst;
        public ObservableCollection<GetTelebetAgentRatioAmountLstResult> GetTelebetAgentRatioAmountLst {
            get { return __GetTelebetAgentRatioAmountLst; }
            set {
                Set(() => GetTelebetAgentRatioAmountLst, ref __GetTelebetAgentRatioAmountLst, value);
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

                    _EditGrid = new RelayCommand<GetTelebetWalletTranListResult>(OnEditCommand);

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


        private ICommand _PopupTelebetPointCalculatorCommand;
        public ICommand PopupTelebetPointCalculatorCommand {
            get {
                if (_PopupTelebetPointCalculatorCommand == null) {

                    _PopupTelebetPointCalculatorCommand = new RelayCommand<object>(OnPopupTelebetPointCalculatorCommand);

                }
                return _PopupTelebetPointCalculatorCommand;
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
            FunctionCd = ViewModelCode.TELEBETWALLETTRANLST;
            ModuleTitle = Lang.typeTELEBETWALLETTRANLST_Core;
            TitleName = Lang.typeTELEBETWALLETTRANLST_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {

            Set_CommandEnable(CommandLst.AddCommand, false);


            try {

                GetTelebetCompanySiteListRp _u = _repository.GetTelebetCompanySiteList(new OnlyBaseRt() { });

                if (_u.wRecordCount > 0) {

                    if (_u.wLst.Where(a => a.wCompNo == LoginInfo.wCompNo).Any()) {


                        Set_CommandEnable(CommandLst.AddCommand, true);
                    } else {
                        Set_CommandEnable(CommandLst.AddCommand, false);
                    }
                    //     SearchPanelVM.UcList1VM.ItemList = _CompanyOptionLst;
                } else {

                    Set_CommandEnable(CommandLst.AddCommand, false);
                }
            } finally {
            }


            Run_Base_Command(CommandLst.SearchCommand);

            base.Preload();
        }

        public override void Run_AddCommand() {
            CreateTelbAgentWalletPage(-1, string.Empty, ActionType.INSERT);
            base.Run_AddCommand();
        }

        public override bool Before_SearchCommand() {
            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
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
                CreateTelbAgentWalletPage(pParam.bRowID, pParam.bAgentCodeIn, ActionType.EDIT, pParam.bData is GetTelebetWalletTranListResult ? (pParam.bData as GetTelebetWalletTranListResult).TelebetTranDtlRID ?? 0 : 0);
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
            decimal _ratio = 0;

            // decimal.TryParse(_spvm.UcList3VM.SelectedItem.Key, out _ratio);
            GetTelebetWalletTranListRt _rt = new GetTelebetWalletTranListRt() {
                pAgentCodeIn = _spvm.UcAgentCodeVM.wAgentCodeIn,
                pSysStatus = _spvm.UcList1VM.SelectedItem.Key,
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
                GetTelebetWalletTranListRp _rp = await _repository.GetTelebetWalletTranListAsync(_rt);
                if (_rp.msg == "OK") {
                    if (_rp.wLst.Count() > 0) {
                        TelebetWalletTranList = new ObservableCollection<GetTelebetWalletTranListResult>(_rp.wLst);

                        ////check show edit button [CR]-withdrawal  [CS]-deposit
                        TelebetWalletTranList.Where(r => (r.TranType == "CS"))
                                                    .ToList()
                                                    .ForEach(r => r.IsShowEdit = true);
                        //Check show detail button
                        TelebetWalletTranList.Where(r => (((r.ActionType == "CASH_IN" || r.ActionType == "CASH_IN_ROLLBACK") && !string.IsNullOrEmpty(r.UUIDChipB)) || (r.ActionType == "CASH_OUT" && !string.IsNullOrEmpty(r.UUID))))
                                                    .ToList()
                                                    .ForEach(r => r.IsShowDetail = true);

                        UcPagerVM.RecordCount = _rp.wLst.Select(s => s.RecordCount).FirstOrDefault() ?? 0;
                    } else {
                        UcPagerVM.RecordCount = 0;
                        if (TelebetWalletTranList != null) {
                            TelebetWalletTranList.Clear();
                        }

                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);

                }
            } finally {
                IsBusy = false;
            }

            LoadTelebetWalletBalData(_spvm.UcAgentCodeVM.wAgentCodeIn);
            GetTelebetAgentRatioAmountLstResult(_spvm.UcAgentCodeVM.wAgentCodeIn);
        }

        private async void LoadTelebetWalletBalData(string pAgentCodeIn) {
            GetTelebetWalletBalByAgentCodeInRt _rt = new GetTelebetWalletBalByAgentCodeInRt() {
                pAgentCodeIn = pAgentCodeIn,
            };

            try {
                IsBusy2 = true;
                GetTelebetWalletBalByAgentCodeInRp _rp = await _repository.GetTelebetWalletBalByAgentCodeInAsync(_rt);
                if (_rp.msg == "OK") {
                    if (_rp.wLst.Count() > 0) {
                        TelebetWalletBalByAgentCodeIn = new ObservableCollection<GetTelebetWalletBalByAgentCodeInResult>(_rp.wLst.Where(a => a.Ratio == 0));
                    } else {
                        TelebetWalletBalByAgentCodeIn = new ObservableCollection<GetTelebetWalletBalByAgentCodeInResult>();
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


        private void GetTelebetAgentRatioAmountLstByCurrCode(string CurrCode) {

            DisGetTelebetAgentRatioAmountLst = new ObservableCollection<GetTelebetAgentRatioAmountLstResult>(GetTelebetAgentRatioAmountLst.Where(a => a.CurrCode == CurrCode));
        }

        private async void GetTelebetAgentRatioAmountLstResult(string pAgentCodeIn) {
            GetTelebetAgentRatioAmountLstRt _rt = new GetTelebetAgentRatioAmountLstRt() {
                AgentCodeIn = pAgentCodeIn,
            };

            try {
                IsBusy2 = true;
                GetTelebetAgentRatioAmountLstRp _rp = await _repository.GetTelebetAgentRatioAmountLstAsync(_rt);
                if (_rp.msg == "OK") {
                    if (_rp.wLst.Count() > 0) {
                        GetTelebetAgentRatioAmountLst = new ObservableCollection<GetTelebetAgentRatioAmountLstResult>(_rp.wLst);
                    } else {
                        GetTelebetAgentRatioAmountLst = new ObservableCollection<GetTelebetAgentRatioAmountLstResult>();
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                    if (string.IsNullOrEmpty(pAgentCodeIn)) {
                        AgentCodeWidth = 0;
                    } else {
                        AgentCodeWidth = 145;
                    }
                    DisGetTelebetAgentRatioAmountLst = GetTelebetAgentRatioAmountLst;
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

        private void CreateTelbAgentWalletPage(long rowID, string pAgentCodeIn, ActionType actionType, long pTelebetTranDtlRID = 0) {
            CreateFlowPopup(
              typeof(TelebetWalletTranDtlView).Module.Name,
              typeof(TelebetWalletTranDtlView).FullName,
              ViewModelCode.TELEBETWALLETTRANDTL,
              new FlowModel() {
                  //bFlowCd = "EasyBetWallet_V3", //2018-11-14 R#52752  SCM V3 
                  bFlowCd = "MTBWalletCashIn", // MTB Version
                  pTelebetWalletRowID = rowID,
                  pAgentCodeIn = pAgentCodeIn,
                  bCompNo = LoginInfo.wCompNo,
                  bCageCodeIn = LoginInfo.wCageCodeIn,
                  bActionType = actionType,
                  pTelebetTranDtlRowID = pTelebetTranDtlRID //用於判斷是否已經被聯盟E城出碼確認綁定了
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
                    break;
            }

        }

        private void OnEditCommand(GetTelebetWalletTranListResult param) {
            if (param != null) {
                ModelBase _param = new ModelBase() { bRowID = param.RowID, bAgentCodeIn = param.AgentCodeIn, bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd, bData = param };
                Check_ActionCodeProcess("EDIT", _param);
            }
        }

        private void OnPopDetail(object pRecord) {
            if (pRecord != null && pRecord is GetTelebetWalletTranListResult) {
                GetTelebetWalletTranListResult _model = (GetTelebetWalletTranListResult)pRecord;
                string _guid = (_model.ActionType == "CASH_IN" || _model.ActionType == "CASH_IN_ROLLBACK" ? _model.UUIDChipB : _model.UUID);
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

        private void OnPopupTelebetPointCalculatorCommand(object o) {


            CreatePopup(typeof(View.Popup.PopupTelebetPointCalculatorView), ViewModelCode.TELEBEPOINTCALCULATOR, new ModelBase() {
            });
        }


        private void OnOutAmount_PopPageCommand(object o) {
            if (o != null && o is GetTelebetWalletBalByAgentCodeInResult) {
                GetTelebetWalletBalByAgentCodeInResult _m = (GetTelebetWalletBalByAgentCodeInResult)o;
                CreatePopupSCMv3TelbWalletTran(_m, _m.Ratio, "wOutAmount");
            }
        }

        private void OnWinLossAmount_PopPageCommand(object o) {
            if (o != null && o is GetTelebetWalletBalByAgentCodeInResult) {
                GetTelebetWalletBalByAgentCodeInResult _m = (GetTelebetWalletBalByAgentCodeInResult)o;
                CreatePopupSCMv3TelbWalletTran(_m, _m.Ratio, "wWinLossAmount");
            }
        }

        private void CreatePopupSCMv3TelbWalletTran(GetTelebetWalletBalByAgentCodeInResult m, decimal? ratio, string pType) {
            GetTelebetWalletTranAmountInfoRt _rt = new GetTelebetWalletTranAmountInfoRt() {
                pAgentCodeIn = m.AgentCodeIn,
                pCurrCode = m.CurrCode,
                pRatio = ratio
            };

            CreatePopup(typeof(View.Popup.PopupSCMv3TelbWalletTranView), typeof(View.Popup.PopupSCMv3TelbWalletTranView).Name, new ModelBase() {
                bData = _rt,
                bType = pType,
                bFunctionCd = ViewModelCode.TELEBETWALLETTRANDTL,
                bActionType = ActionType.SEARCH
            }, true, ActionType.SEARCH);

        }

        #endregion
    }
}
