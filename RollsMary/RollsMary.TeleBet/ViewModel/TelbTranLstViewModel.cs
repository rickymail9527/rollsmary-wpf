using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using RollsMary.TeleBet.Model.Message;
using RollsMary.TeleBet.Service;
using RollsMary.TeleBet.TelebetService;
using RollsMary.TeleBet.View;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.TeleBet.ViewModel {
    public class TelbTranLstViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<TelbTranLstViewModel>(TypeKey);
        }

        #region private properties
        private ITelebetRepository _repository;
        private long? __UpdateAuthRid;

        #endregion private properties

        #region Constructor
        public TelbTranLstViewModel(ITelebetRepository pRepository) {
            _repository = pRepository;
        }
        #endregion

        #region getters and setters
        //Search Panel Binding
        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();
                    //上線， 中文姓名，登入戶口，狀態
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.AgentCode, pSeq = 1, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.Company,
                        pSeq = 2,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pCompIsShowAllLocation = true,
                        pCompIsShowCurrCode = false
                    });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.DateTimePeriod,
                        pSeq = 3,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel
                    });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Text1, pSeq = 4, pText_Text = Lang.global_txtName, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Text2, pSeq = 5, pText_Text = Lang.wTelbLoginID, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Text3, pSeq = 6, pText_Text = Lang.txtSession, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.UcList1,
                        pSeq = 7,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pUcList_ItemList = IsEastBetNewFlow == "Y" ? Share.Global.OptionLst.TelbSysStageOptLst.Options_EasyBet : Share.Global.OptionLst.TelbSysStageOptLst.Options_V2,
                        pUcList_ItemListName = Lang.wStatus
                    });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcList2, pSeq = 8, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pUcList_ItemList = Share.Global.OptionLst.TelbTranStatusOptLst.OptionsAll, pUcList_ItemListName = Lang.global_txtAgentEntryStatus });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pSeq = 9,
                        pControl = SearchControl.CheckBox1,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pCheckBox_Text = Lang.global_btnWithdraw
                    });
                    _spvm.UcAgentCodeVM.wAgentCodeText = Lang.txtUpperAgent;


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

        //private UcPagerViewModel _UcPagerVMV2;
        //public UcPagerViewModel UcPagerVMV2 {
        //    get {
        //        if (_UcPagerVMV2 == null) {
        //            _UcPagerVMV2 = new UcPagerViewModel();
        //            _UcPagerVMV2.PropertyChanged += _UcPagerVMV2_PropertyChanged;
        //        }
        //        return _UcPagerVMV2;
        //    }
        //}

        private ObservableCollection<GetTelebetTranLst_TelebetResult> _TelebetTranLstResult;
        public ObservableCollection<GetTelebetTranLst_TelebetResult> TelebetTranLstResult {
            get { return _TelebetTranLstResult; }
            set { Set(() => TelebetTranLstResult, ref _TelebetTranLstResult, value); }
        }

        private ObservableCollection<GetTelebetTranDtlLst_ByRowIDResult> _TelebetTranDtlLstResult;
        public ObservableCollection<GetTelebetTranDtlLst_ByRowIDResult> TelebetTranDtlLstResult {
            get { return _TelebetTranDtlLstResult; }
            set { Set(() => TelebetTranDtlLstResult, ref _TelebetTranDtlLstResult, value); }
        }
        private List<GetTelebetTranDtlLst_ByRowIDResult> _DisplayTelebetTranDtlLstResult;
        public List<GetTelebetTranDtlLst_ByRowIDResult> DisplayTelebetTranDtlLstResult {
            get { return _DisplayTelebetTranDtlLstResult; }
            set { Set(() => DisplayTelebetTranDtlLstResult, ref _DisplayTelebetTranDtlLstResult, value); }
        }


        private string __pFmPage = "";

        private bool _IsDtlBusy;
        public bool IsDtlBusy { get { return _IsDtlBusy; } set { Set(() => IsDtlBusy, ref _IsDtlBusy, value); } }

        private decimal _wTotCapital;
        public decimal wTotCapital { get { return _wTotCapital; } set { Set(() => wTotCapital, ref _wTotCapital, value); } }

        private decimal _wCustCurTableBal;
        public decimal wCustCurTableBal { get { return _wCustCurTableBal; } set { Set(() => wCustCurTableBal, ref _wCustCurTableBal, value); } }

        private decimal _wTotRolling;
        public decimal wTotRolling { get { return _wTotRolling; } set { Set(() => wTotRolling, ref _wTotRolling, value); } }

        private decimal _wTotFundOut;
        public decimal wTotFundOut { get { return _wTotFundOut; } set { Set(() => wTotFundOut, ref _wTotFundOut, value); } }

        private decimal _wTotWinLoss;
        public decimal wTotWinLoss { get { return _wTotWinLoss; } set { Set(() => wTotWinLoss, ref _wTotWinLoss, value); } }

        private string __isEasyBetNewFlow;
        public string IsEastBetNewFlow { get { return __isEasyBetNewFlow; } set { Set(() => IsEastBetNewFlow, ref __isEasyBetNewFlow, value); } }

        private int _TelbAcctVer = 2;

        private GetTelebetTranLst_TelebetResult SelectedTelbTranResult;

        private bool IsShowCapitalDeposit = false;

        private bool IsShowCapitalDeposit_BPlay = false;
        private string __HideColumns = "";
        public string HideColumns { get { return __HideColumns; } set { Set(() => HideColumns, ref __HideColumns, value); } }

        private GetTelebetTranLst_TelebetResult _SelectedTelebetTranLst_Telebet;
        public GetTelebetTranLst_TelebetResult SelectedTelebetTranLst_Telebet {
            get {
                return _SelectedTelebetTranLst_Telebet;
            }
            set {
                Set(() => SelectedTelebetTranLst_Telebet, ref _SelectedTelebetTranLst_Telebet, value);
            }
        }
        #endregion

        #region Command
        private ICommand _editGrid;
        public ICommand editGrid {
            get {
                if (_editGrid == null) {
                    if (_TelbAcctVer == 2) {
                        _editGrid = new RelayCommand<GetTelebetTranLst_TelebetResult>(OnEditCommand);
                    }
                }
                return _editGrid;
            }
        }

        private ICommand _SelectionChangedCommand;
        public ICommand SelectionChangedCommand {
            get {
                if (_SelectionChangedCommand == null) {
                    if (_TelbAcctVer == 2) {
                        _SelectionChangedCommand = new RelayCommand<GetTelebetTranLst_TelebetResult>(LoadCustomerTelebetBuyChipLog);
                    }

                }
                return _SelectionChangedCommand;
            }
        }


        private ICommand _RefreshCommand;
        public ICommand RefreshCommand {
            get { return _RefreshCommand ?? (_RefreshCommand = new RelayCommand(RefreshData)); }
        }

        private ICommand _ShowBPlayCommand;
        public ICommand ShowBPlayCommand {
            get { return _ShowBPlayCommand ?? (_ShowBPlayCommand = new RelayCommand<GetTelebetTranLst_TelebetResult>(OnShowBPlayDtlCommand)); }
        }

        private ICommand _ExchangeCommand;
        public ICommand ExchangeCommand {
            get { return _ExchangeCommand ?? (_ExchangeCommand = new RelayCommand<GetTelebetTranLst_TelebetResult>(OnExchangeCommand)); }
        }

        private ICommand _WithdrawCommand;
        public ICommand WithdrawCommand {
            get { return _WithdrawCommand ?? (_WithdrawCommand = new RelayCommand<GetTelebetTranLst_TelebetResult>(OnWithdrawCommand)); }
        }

        private ICommand _showEasyBetGameHistCommand;
        public ICommand ShowEasyBetGameHistCommand {
            get { return _showEasyBetGameHistCommand ?? (_showEasyBetGameHistCommand = new RelayCommand(OnShowEasyBetGameHistCommand)); }
        }

        private ICommand _showEasyBetGameRollingHistCommand;
        public ICommand ShowEasyBetGameRollingHistCommand {
            get { return _showEasyBetGameRollingHistCommand ?? (_showEasyBetGameRollingHistCommand = new RelayCommand(OnShowEasyBetGameRollingHistCommand)); }
        }

        //private ICommand _ShowChipTranDtlCommand;
        //public ICommand ShowChipTranDtlCommand {
        //    get {
        //        if (_ShowChipTranDtlCommand == null) {
        //            if (_TelbAcctVer == 1) {
        //                _ShowChipTranDtlCommand = new RelayCommand<GetCustomerTelbResult>((param) => ShowChipTranDtlData(param));
        //            } else {
        //                _ShowChipTranDtlCommand = new RelayCommand<GetCustomerTelbV2Result>((param) => ShowChipTranDtlDataV2(param));
        //            }
        //        }
        //        return _ShowChipTranDtlCommand;
        //    }
        //}

        private ICommand _RetryCommand;
        public ICommand RetryCommand {
            get {
                if (_RetryCommand == null) {
                    _RetryCommand = new RelayCommand<GetTelebetTranLst_TelebetResult>(OnRetryCommand);
                }
                return _RetryCommand;
            }
        }

        private ICommand _RetryFundOutCommand;
        public ICommand RetryFundOutCommand {
            get {
                if (_RetryFundOutCommand == null) {
                    _RetryFundOutCommand = new RelayCommand<GetTelebetTranDtlLst_ByRowIDResult>(OnRetryFundOutCommand);
                }
                return _RetryFundOutCommand;
            }
        }

        private ICommand _CapitalDepositCommand;
        public ICommand CapitalDepositCommand {
            get {
                if (_CapitalDepositCommand == null) {
                    _CapitalDepositCommand = new RelayCommand<GetTelebetTranLst_TelebetResult>(OnCapitalDepositCommand);
                }
                return _CapitalDepositCommand;
            }
        }

        private ICommand _CapitalDeposit_BPlayCommand;
        public ICommand CapitalDeposit_BPlayCommand {
            get {
                if (_CapitalDeposit_BPlayCommand == null) {
                    _CapitalDeposit_BPlayCommand = new RelayCommand<GetTelebetTranLst_TelebetResult>(OnCapitalDeposit_BPlayCommand);
                }
                return _CapitalDeposit_BPlayCommand;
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
            FunctionCd = ViewModelCode.TELEBETTRANLST;
            ModuleTitle = Lang.typeTELEBETTRANLST_Core;
            TitleName = Lang.typeTELEBETTRANLST_Core;
            _TelbAcctVer = 2;
            IsEastBetNewFlow = SysInfo.GetLoginInfoSysParam("IS_EASYBET_V2", "");
            base.Set_ViewModel();
        }

        public override void Preload() {
            HideColumns = (IsEastBetNewFlow == "Y" ? "0,1" : "3,4,11");
            if (((ModelBase)ParamIn).bRefNo == "MAINPAGE") {
                _spvm.UcList1VM.SelectedItem = _spvm.UcList1VM.ItemList.Where(x => x.Key == (IsEastBetNewFlow == "Y" ? "208" : "8")).FirstOrDefault();
                _spvm.wCheckBox1 = "Y";
                _spvm.UcDateTimePeriodVM.wDateShift = "";
            }

            Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();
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

        public override void Run_ResetCommand() {
            if (_spvm != null) {
                _spvm.Reset();
                SetInitSearchPanel();
            }
            Run_Base_Command(CommandLst.SearchCommand);
            base.Run_ResetCommand();
        }

        //public override void Run_ListViewExportCommand(object pListView) {
        //	string _tag = Func.GetListViewTag(pListView);
        //	switch (_tag) {
        //		case "GetCustomerTelbResult":
        //			base.Base_ListViewExport<GetCustomerTelbResult>(pListView);
        //			break;
        //		case "GetCustomerTelebetBuyChipLogResult":
        //			base.Base_ListViewExport<GetCustomerTelebetBuyChipLogResult>(pListView);
        //			break;
        //	}
        //}

        #endregion

        #region private function
        private async void LoadData() {
            try {
                int _sessionID = 0;
                Int32.TryParse(_spvm.wText3, out _sessionID);
                IsBusy = true;
                if (TelebetTranDtlLstResult != null) {
                    TelebetTranDtlLstResult.Clear();
                }
                if (DisplayTelebetTranDtlLstResult != null) {
                    DisplayTelebetTranDtlLstResult = null;
                    RaisePropertyChanged("DisplayTelebetTranDtlLstResult");
                }
                SelectedTelbTranResult = null;
                GetTelebetTranLst_TelebetRt pRt = new GetTelebetTranLst_TelebetRt();
                pRt.pAgentCodeIn = _spvm.UcAgentCodeVM.wAgentCodeIn;
                pRt.pCompNo = _spvm.UcCompanyVM.wCompNo;
                pRt.pCageCodeIn = _spvm.UcCompanyVM.wCageCodeIn;
                pRt.pSysStage = _spvm.UcList1VM.SelectedItem.Key;
                pRt.pStatus = string.IsNullOrEmpty(_spvm.UcList2VM.SelectedItem.Key) ? "" : _spvm.UcList2VM.SelectedItem.Key;
                pRt.pCustCName = _spvm.wText1;
                pRt.pTelbCustomerID = _spvm.wText2;
                pRt.pLocation = _spvm.UcCompanyVM.wLocation;
                pRt.pSessionID = _sessionID;
                pRt.pFmDate = _spvm.UcDateTimePeriodVM.wFmDateTime;
                pRt.pToDate = _spvm.UcDateTimePeriodVM.wToDateTime;
                pRt.pShowWithDraw = _spvm.wCheckBox1;
                pRt.bPageNum = UcPagerVM.PageNum;
                pRt.bPageSize = UcPagerVM.PageSize;
                pRt.bSort = UcPagerVM.SortParam;

                GetTelebetTranLst_TelebetRp _rp = new GetTelebetTranLst_TelebetRp();
                _rp = await _repository.GetTelebetTranLst_Telebet(pRt);

                if (_rp.wRecordCount > 0 && _rp.msg == "OK") {
                    TelebetTranLstResult = new ObservableCollection<GetTelebetTranLst_TelebetResult>(_rp.wLst);
                    _UcPagerVM.RecordCount = TelebetTranLstResult.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                    if (_spvm != null) {
                        _spvm.ShowShortSearchPanel();
                    }
                } else {
                    _UcPagerVM.RecordCount = 0;
                    if (TelebetTranLstResult != null) {
                        TelebetTranLstResult.Clear();
                    }
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }

            } catch (Exception ex) {
                throw ex;
            } finally {
                IsBusy = false;
            }
        }

        private void LoadDtlData(long pRowID) {
            try {
                IsDtlBusy = true;

                GetTelebetTranDtlLst_ByRowIDRt pRt = new GetTelebetTranDtlLst_ByRowIDRt();
                pRt.pRowID = pRowID;


                GetTelebetTranDtlLst_ByRowIDRp _rp = new GetTelebetTranDtlLst_ByRowIDRp();
                _rp = _repository.GetTelebetTranDtlLst_ByRowID(pRt);

                if (_rp.wRecordCount > 0 && _rp.msg == "OK") {
                    TelebetTranDtlLstResult = new ObservableCollection<GetTelebetTranDtlLst_ByRowIDResult>(_rp.wLst);
                    //_UcPagerVM.RecordCount = TelebetTranDtlLstResult.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                } else {
                    if (TelebetTranDtlLstResult != null) {
                        TelebetTranDtlLstResult.Clear();
                    }
                    if (DisplayTelebetTranDtlLstResult != null)
                        DisplayTelebetTranDtlLstResult.Clear();
                    //ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }

            } catch (Exception ex) {
                throw ex;
            } finally {
                IsDtlBusy = false;
            }
        }

        private void LoadCustomerTelebetBuyChipLog(GetTelebetTranLst_TelebetResult pData) {
            if (pData == null) {
                pData = SelectedTelebetTranLst_Telebet;
            }
            try {
                if (pData != null) {
                    LoadDtlData(pData.RowID);
                    SelectedTelbTranResult = pData;
                    wTotCapital = pData.wTotCapital;
                    wTotRolling = pData.wTotRolling ?? 0;
                    wTotWinLoss = pData.wTotWinLoss;
                    wCustCurTableBal = pData.wCustCurTableBal ?? 0;
                    wTotFundOut = pData.wTotFundOut ?? 0;

                    IsDtlBusy = true;
                    //GetByRowIdRt pRt = new GetByRowIdRt();
                    //pRt.RowID = pData.RowID;
                    if (TelebetTranDtlLstResult != null) {
                        DisplayTelebetTranDtlLstResult = TelebetTranDtlLstResult.Where(s => s.wTelebetTranRid == pData.RowID).OrderByDescending(s => s.wCurDateTime).ToList();
                    }
                } else {
                    wTotCapital = 0;
                    wTotRolling = 0;
                    wTotWinLoss = 0;
                    wCustCurTableBal = 0;
                    wTotFundOut = 0;
                }
            } catch (Exception ex) {
                throw ex;
            } finally {
                IsDtlBusy = false;
            }

        }

        void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (_TelbAcctVer == 2) {
                switch (e.PropertyName) {
                    case "PageNum":
                    case "PageSize":
                    case "SortParam":
                        if (SearchStr_Org != _spvm.GetSearchStr()) {
                            Run_Base_Command(CommandLst.SearchCommand);
                        } else {
                            LoadData();
                        }
                        //LoadDtlData();
                        break;
                }
            }
        }

        private void SetInitSearchPanel() {
            if (__pFmPage == "MAINPAGE") {
                _spvm.UcList1VM.SelectedItem = _spvm.UcList1VM.ItemList.Where(x => x.Key == "8").FirstOrDefault();
            }
        }

        private void OnEditCommand(GetTelebetTranLst_TelebetResult pData) {
            Check_ActionCodeProcess("EDIT", new EditRemittanceTranMessage() { RowId = pData.RowID, bActionType = ActionType.EDIT, pActionType = 'U', bFunctionCd = "CUSTOMERTELBLST" });
        }

        private async void OnRetryCommand(GetTelebetTranLst_TelebetResult pData) {
            try {
                IsBusy = true;
                SCMv2APIRespModel _v2RespModel = new SCMv2APIRespModel();

                //if ((pData.wSysStage == "202" && IsEastBetNewFlow == "Y") || IsEastBetNewFlow == "N") {

                GetTelebetTranInfoResult _GetTelebetTranInfoResult = new GetTelebetTranInfoResult();
                _GetTelebetTranInfoResult.RowID = pData.RowID;
                _GetTelebetTranInfoResult.wCustomerID = pData.wTelbCustomerID;
                _GetTelebetTranInfoResult.wCustCName = pData.wCustCName;
                _GetTelebetTranInfoResult.wSessionID = pData.wSessionID;
                _GetTelebetTranInfoResult.wAmount = pData.wAmount;
                _GetTelebetTranInfoResult.wCurrCode = pData.wCurrCode;
                _GetTelebetTranInfoResult.wChipCode = pData.wChipCode;
                _GetTelebetTranInfoResult.wCustomerRid = pData.wCustomerRid;
                _GetTelebetTranInfoResult.wAgentCode_Old = pData.wAgentCode_Old;
                _GetTelebetTranInfoResult.wAgentCodeIn = pData.wAgentCodeIn;
                _GetTelebetTranInfoResult.wAmount_C = pData.wAmount_C;
                _GetTelebetTranInfoResult.wAmount_CI = pData.wAmount_CI;
                _GetTelebetTranInfoResult.wAmount_I = pData.wAmount_I;
                _GetTelebetTranInfoResult.wAmount_MI = pData.wAmount_MI;
                _GetTelebetTranInfoResult.wAmount_S = pData.wAmount_S;
                _GetTelebetTranInfoResult.wCompNo = pData.wCompNo;
                _GetTelebetTranInfoResult.wCageCodeIn = pData.wCageCodeIn;

                CallPreFundInCompleteRt pRt = new CallPreFundInCompleteRt() { pData = _GetTelebetTranInfoResult, pTelebetTranDtlRid = pData.wLastTelbTranDtlRid ?? 0, pIsEastBetNewFlow = IsEastBetNewFlow };

                _v2RespModel = await _repository.CallPreFundInComplete(pRt);
                //}
                if (_v2RespModel.errCd == 0) {
                    LoadData();
                    //LoadDtlData();
                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _v2RespModel.errMsg);
                }
            } catch (Exception ex) {
                throw ex;
            } finally {
                IsBusy = false;
            }
        }

        private async void OnRetryFundOutCommand(GetTelebetTranDtlLst_ByRowIDResult pData) {
            SCMv2APIRespModel _v2RespModel = new SCMv2APIRespModel();

            if (pData.wVisRetryFundOutProcess == "Y") {

                PreFundOutCompleteRt pRt = new PreFundOutCompleteRt() { pSessionID = pData.wSessionID ?? 0, pGuid = pData.wGuid };

                _v2RespModel = await _repository.PreFundOutCompleteAsync(pRt);
            }
            if (_v2RespModel.errCd == 0) {
                SendSMS(SelectedTelbTranResult.wAgentCodeIn, pData.RowID ?? 0);
                SendExchangeSMS(pData.wGuid);
                LoadData();
                LoadDtlData(pData.wSessionID ?? 0);
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _v2RespModel.errMsg);
            }
        }

        private void OnCapitalDepositCommand(GetTelebetTranLst_TelebetResult pData) {
            IsShowCapitalDeposit = true;
            Check_ActionCodeProcess("EDIT", new EditRemittanceTranMessage() { RowId = pData.RowID, bData = pData, bActionType = ActionType.EDIT, pActionType = 'U' });
        }

        private void OnCapitalDeposit_BPlayCommand(GetTelebetTranLst_TelebetResult pData) {
            IsShowCapitalDeposit_BPlay = true;
            Check_ActionCodeProcess("EDIT", new EditRemittanceTranMessage() { RowId = pData.RowID, bData = pData, bActionType = ActionType.EDIT, pActionType = 'U' });
        }

        private void OnPopDetail(object pRecord) {
            if (((GetTelebetTranDtlLst_ByRowIDResult)pRecord).wIsVoid == "Y")
                CreatePopup_TransferAllTran(((GetTelebetTranDtlLst_ByRowIDResult)pRecord).wGuid, "");
            else
                CreatePopup_TransferAllTran(((GetTelebetTranDtlLst_ByRowIDResult)pRecord).wGuid, "TELEBET");
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            if (pFunctionCd == "TELEBETTRANLST" && pActionType == "EXCHANGE") {
                ExchangeData((GetTelebetTranLst_TelebetResult)pParam.bData);
            } else if (pFunctionCd == "TELEBETTRANLST" && pActionType == "WITHDRAW") {
                WithdrawData((GetTelebetTranLst_TelebetResult)pParam.bData);
            }
            if (pActionType == ActionType.EDIT.ToString()) {
                if (IsShowCapitalDeposit) {
                    CreateFlowPopup(
                    typeof(TelbEmptyPageView).Module.Name,
                    typeof(TelbEmptyPageView).FullName,
                    ViewModelCode.TELBEMPTYPAGE,
                    new FlowModel() {
                        bFlowCd = IsEastBetNewFlow == "Y" ? "EasyBet" : "Telebet_V2",
                        bCompNo = LoginInfo.wCompNo,
                        bCageCodeIn = LoginInfo.wCageCodeIn,
                        pCustomerRid = ((GetTelebetTranLst_TelebetResult)pParam.bData).wCustomerRid,
                        pTelebetTranDtlRowID = ((GetTelebetTranLst_TelebetResult)pParam.bData).RowID,
                        pSessionID = ((GetTelebetTranLst_TelebetResult)pParam.bData).wSessionID,
                        bActionType = ActionType.NONE
                    },
                    new Model.TelebetModel() { }, ActionType.INSERT
                );
                    IsShowCapitalDeposit = false;
                    IsShowCapitalDeposit = false;
                } else if (IsShowCapitalDeposit_BPlay) {
                    CreateFlowPopup(
                        typeof(TelbEmptyPageView).Module.Name,
                        typeof(TelbEmptyPageView).FullName,
                        ViewModelCode.TELBEMPTYPAGE,
                        new FlowModel() {
                            bFlowCd = "TelebetB_V2",
                            bCompNo = LoginInfo.wCompNo,
                            bCageCodeIn = LoginInfo.wCageCodeIn,
                            pCustomerRid = ((GetTelebetTranLst_TelebetResult)pParam.bData).wCustomerRid,
                            pTelebetTranDtlRowID = ((GetTelebetTranLst_TelebetResult)pParam.bData).RowID,
                            pSessionID = ((GetTelebetTranLst_TelebetResult)pParam.bData).wSessionID,
                            pCapitalType = ((GetTelebetTranLst_TelebetResult)pParam.bData).wCapitalType,
                            pCapLimit = ((GetTelebetTranLst_TelebetResult)pParam.bData).wCapLimit ?? 'N',
                            pBPlayRollSource = ((GetTelebetTranLst_TelebetResult)pParam.bData).wRollSource,
                            bActionType = ActionType.NONE
                        },
                        new Model.TelebetModel() { }, ActionType.INSERT
                    );
                    IsShowCapitalDeposit_BPlay = false;
                }
                //CreateCapitalDeposit(pParam);
            }
        }

        private void RefreshData() {
            //if (SelectedCustomerTelbResult != null) {
            //}
        }


        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            if (pRtnType == PopupResultType.Success && pFunctionCd == "TRANSFERCENTRE") {
                __UpdateAuthRid = ((TransferCentreModel)pRtn).pTM.wAuthBy;
            } else if (pRtnType == PopupResultType.Success) {
                Run_SearchCommand();
            }

            base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);
        }

        private void OnShowBPlayDtlCommand(GetTelebetTranLst_TelebetResult pData) {
            if (!string.IsNullOrEmpty(pData.wBPlayRefNo)) {
                CreateFlowPopup("RollsMary.BPlay.dll", "RollsMary.BPlay.View.BPlayDtlView", ViewModelCode.BPLAY_DTL, new FlowModel() { bFlowCd = "BPlay", pBPlayRefNo = pData.wBPlayRefNo, pCapitalType = pData.wCapitalType, pCapLimit = pData.wCapLimit ?? 'N', pBPlayRollSource = pData.wRollSource, bActionType = ActionType.EDIT }, new BPlayModel { bRowID = pData.wBPlayTranDtlRid, bRefNo = pData.wBPlayRefNo, pBPlayTranRID = pData.wBPlayTranRid, wFmFunctionCd = "TELEBETTRANLST" }, ActionType.EDIT);
            }
        }

        private void OnExchangeCommand(GetTelebetTranLst_TelebetResult pData) {
            LoadCustomerTelebetBuyChipLog(pData);
            Check_ActionCodeProcess("EXCHANGE", new EditRemittanceTranMessage() { RowId = pData.RowID, bActionType = ActionType.EDIT, pActionType = 'U', bFunctionCd = "TELEBETTRANLST", bData = pData });
        }

        private void OnWithdrawCommand(GetTelebetTranLst_TelebetResult pData) {
            LoadCustomerTelebetBuyChipLog(pData);
            Check_ActionCodeProcess("WITHDRAW", new EditRemittanceTranMessage() { RowId = pData.RowID, bActionType = ActionType.EDIT, pActionType = 'U', bFunctionCd = "TELEBETTRANLST", bData = pData });
        }

        private async void ExchangeData(GetTelebetTranLst_TelebetResult pData) {

            try {
                SetTelebetExchangeRt rt = new SetTelebetExchangeRt() {
                    bMainCompNo = LoginInfo.wCompMainNo,
                    bMainCageCodeIn = LoginInfo.wCageMainCodeIn,
                    bMainCounter = LoginInfo.wCounterMain,
                    pSessionID = pData.wSessionID,
                    pUpdateBy = UpdateUserRid ?? 0,
                    pAuthBy = __UpdateAuthRid ?? 0,
                    pTryRun = 'Y'
                };

                SetTelebetExchangeRp _rp = await _repository.SetTelebetExchangeAsync(rt);


                if (_rp.ErrCode == 0) {

                    TransferCentreModel pTCM = new TransferCentreModel();
                    TransferModel pTM = new TransferModel() { wFuncCd = "TELEBETEXCHANGE" };
                    pTCM.pTM = pTM;
                    pTCM.TransferCentreResult = new System.Collections.ObjectModel.ObservableCollection<Base.BaseService.SetTransferCentreResult>();

                    if (_rp.wLst != null)
                        _rp.wLst.ToList().ForEach(e => pTCM.TransferCentreResult.Add(e.CastWithPropertyNames<Base.BaseService.SetTransferCentreResult>()));


                    bool rtn = CreatePopup(typeof(RollsMary.Base.View.Popup.PopupTransferCentreView), "TELEBETEXCHANGE", pTCM);

                    pTCM.pTM.wAuthBy = __UpdateAuthRid;

                    if (rtn) {
                        rt.pAuthBy = __UpdateAuthRid ?? 0;
                        rt.pTryRun = 'N';
                        SetTelebetExchangeRp _rp_Confirm = await _repository.SetTelebetExchangeAsync(rt);
                        if (_rp_Confirm.ErrCode == 0) {
                            if (TelebetTranDtlLstResult.Where(s => s.wTelebetTranRid == pData.RowID && s.wType == "PLAYEXIT").Count() > 0) {
                                long _DtlRowID = TelebetTranDtlLstResult.Where(s => s.wTelebetTranRid == pData.RowID && s.wType == "PLAYEXIT").FirstOrDefault().RowID ?? 0;
                                SendSMS(pData.wAgentCodeIn, _DtlRowID);
                            }

                            SendExchangeSMS(_rp_Confirm.wGuid);

                            Run_SearchCommand();
                            ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                        } else {
                            ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rp_Confirm.msg);
                        }

                    } else {
                        ShowMessage(DialogType.Information, Lang.global_btnCancel);
                    }


                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rp.msg);
                }

            } finally {
                IsBusy = false;

            }
        }

        private async void WithdrawData(GetTelebetTranLst_TelebetResult pData) {
            try {
                List<GetTelebetTranDtlLst_ByRowIDResult> WithdrawDataLst = new List<GetTelebetTranDtlLst_ByRowIDResult>();
                GetTelebetTranDtlLst_ByRowIDResult WithdrawDataResult = new GetTelebetTranDtlLst_ByRowIDResult();

                WithdrawDataLst = TelebetTranDtlLstResult.Where(s => s.wTelebetTranRid == pData.RowID && s.wType == "FUND_OUT" && s.wGuid == "").OrderByDescending(s => s.wCurDateTime).ToList();

                if (WithdrawDataLst.Count > 0) {
                    WithdrawDataResult = WithdrawDataLst.FirstOrDefault();
                }

                SetTelebetFundOutRt rt = new SetTelebetFundOutRt() {
                    bMainCompNo = LoginInfo.wCompMainNo,
                    bMainCageCodeIn = LoginInfo.wCageMainCodeIn,
                    bMainCounter = LoginInfo.wCounterMain,
                    pSession = pData.wSessionID,
                    pRefRid = WithdrawDataResult.wRefRid ?? 0,
                    pUpdateBy = UpdateUserRid ?? 0,
                    pAuthBy = __UpdateAuthRid ?? 0,
                    pTryRun = 'Y'
                };

                SetTelebetFundOutRp _rp = await _repository.SetTelebetFundOutAsync(rt);


                if (_rp.ErrCode == 0) {

                    TransferCentreModel pTCM = new TransferCentreModel();
                    TransferModel pTM = new TransferModel() { wFuncCd = "TELEBETFUNDOUT" };
                    pTCM.pTM = pTM;
                    pTCM.TransferCentreResult = new System.Collections.ObjectModel.ObservableCollection<Base.BaseService.SetTransferCentreResult>();

                    if (_rp.wLst != null)
                        _rp.wLst.ToList().ForEach(e => pTCM.TransferCentreResult.Add(e.CastWithPropertyNames<Base.BaseService.SetTransferCentreResult>()));


                    bool rtn = CreatePopup(typeof(RollsMary.Base.View.Popup.PopupTransferCentreView), "TELEBETFUNDOUT", pTCM);

                    pTCM.pTM.wAuthBy = __UpdateAuthRid;

                    if (rtn) {
                        rt.pAuthBy = __UpdateAuthRid ?? 0;
                        rt.pTryRun = 'N';
                        SetTelebetFundOutRp _rp_Confirm = await _repository.SetTelebetFundOutAsync(rt);
                        if (_rp_Confirm.ErrCode == 0) {
                            SendSMS(pData.wAgentCodeIn, WithdrawDataResult.RowID ?? 0);
                            SendExchangeSMS(_rp_Confirm.wGUID);

                            Run_SearchCommand();
                            ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                        } else {
                            Run_SearchCommand();
                            ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rp_Confirm.msg);
                        }

                    } else {
                        ShowMessage(DialogType.Information, Lang.global_btnCancel);
                    }


                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rp.msg);
                }

            } finally {
                IsBusy = false;

            }
        }

        private void SendSMS(string pAgentCodeIn, long pTelebetTranDtl_RowID) {
            List<Share.Models.SMS.SetSMSModel> smsModelList = new List<Share.Models.SMS.SetSMSModel>();

            Share.Models.SMS.SetSMSModel _smsModel = new Share.Models.SMS.SetSMSModel();
            _smsModel.wAgentCodeIn = pAgentCodeIn;
            _smsModel.SMSType = SMSTemplateType.SMS_EASYBET_FUNDIN;
            _smsModel.MainCompNo = LoginInfo.wCompMainNo;
            _smsModel.ActionType = 'I';
            _smsModel.RowID = pTelebetTranDtl_RowID;
            _smsModel.pUpdBy = base.UpdateUserRid ?? 0;
            smsModelList.Add(_smsModel);
            BaseSetSMS(smsModelList);
        }

        private void OnShowEasyBetGameHistCommand() {
            if (SelectedTelbTranResult != null) {
                CreatePopup(typeof(RollsMary.TeleBet.View.Popup.PopupEasybetGameHistView), "POPUPEASYBETGAMEHIST", new ModelBase {
                    bData = SelectedTelbTranResult.wSessionID
                }, true);
            } else {
                ShowMessage(DialogType.Information, Lang.statusPlsSelect + Lang.txtTelbRecord);
            }
        }

        private void OnShowEasyBetGameRollingHistCommand() {
            if (SelectedTelbTranResult != null) {
                CreatePopup(typeof(RollsMary.TeleBet.View.Popup.PopupEasyBetGameRollingHistView), "POPUPEASYBETGAMEROLLINGHIST", new ModelBase {
                    bData = SelectedTelbTranResult.wSessionID
                }, true);
            } else {
                ShowMessage(DialogType.Information, Lang.statusPlsSelect + Lang.txtTelbRecord);
            }
        }
        #endregion
    }


}
