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
using RollsMary.TeleBet.View.Popup;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.TeleBet.ViewModel {
    public class SCMv3TelbTranLstViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<SCMv3TelbTranLstViewModel>(TypeKey);
        }

        #region private properties
        private ITelebetRepository _repository;
        private long? __UpdateAuthRid;

        #endregion private properties

        #region Constructor
        public SCMv3TelbTranLstViewModel(ITelebetRepository pRepository) {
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
                    //戶口，地點，時間段，電投登入戶口，入場編號，狀態， 入場狀態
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
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Text2, pSeq = 4, pText_Text = Lang.wTelbLoginID, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Text3, pSeq = 5, pText_Text = Lang.txtSession, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.UcList1,
                        pSeq = 6,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pUcList_ItemList = Share.Global.OptionLst.TelbTranVerOptLst.OptionsAll,
                        pUcList_ItemListName = Lang.txtTelbTranVer
                    });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.UcList2,
                        pSeq = 7,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pUcList_ItemList = Share.Global.OptionLst.TelbSysStageOptLst.Options_AllV3,
                        pUcList_ItemListName = Lang.wStatus
                    });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcList3, pSeq = 8, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pUcList_ItemList = Share.Global.OptionLst.TelbTranStatusOptLst.OptionsAll, pUcList_ItemListName = Lang.global_txtAgentEntryStatus });
                    _spvm.UcAgentCodeVM.wAgentCodeText = Lang.mAgent;
                    _spvm.UcList1VM.PropertyChanged += UcList1VM_PropertyChanged;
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

        private ObservableCollection<GetTelebetTranListResult> _TelebetTranLstResult;
        public ObservableCollection<GetTelebetTranListResult> TelebetTranLstResult {
            get { return _TelebetTranLstResult; }
            set { Set(() => TelebetTranLstResult, ref _TelebetTranLstResult, value); }
        }

        private ObservableCollection<GetTelebetTranDtlLst_ByAdmissionIDResult> _TelebetTranDtlLstResult;
        public ObservableCollection<GetTelebetTranDtlLst_ByAdmissionIDResult> TelebetTranDtlLstResult {
            get { return _TelebetTranDtlLstResult; }
            set { Set(() => TelebetTranDtlLstResult, ref _TelebetTranDtlLstResult, value); }
        }
        private List<GetTelebetTranDtlLst_ByAdmissionIDResult> _DisplayTelebetTranDtlLstResult;
        public List<GetTelebetTranDtlLst_ByAdmissionIDResult> DisplayTelebetTranDtlLstResult {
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

        private int _TelbAcctVer = 2;

        private GetTelebetTranListResult SelectedTelbTranResult;

        private bool IsShowCapitalDeposit = false;

        private bool IsShowPopupSCMv3TelebetTranPlayTypeInfo = false;

        private string __HideColumns = "";
        public string HideColumns { get { return __HideColumns; } set { Set(() => HideColumns, ref __HideColumns, value); } }

        private GetTelebetTranListResult _SelectedTelebetTranLstResult;
        public GetTelebetTranListResult SelectedTelebetTranLstResult {
            get {
                return _SelectedTelebetTranLstResult;
            }
            set {
                Set(() => SelectedTelebetTranLstResult, ref _SelectedTelebetTranLstResult, value);
            }
        }
        #endregion

        #region Command
        private ICommand _editGrid;
        public ICommand editGrid {
            get {
                if (_editGrid == null) {
                    if (_TelbAcctVer == 2) {
                        _editGrid = new RelayCommand<GetTelebetTranListResult>(OnEditCommand);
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
                        _SelectionChangedCommand = new RelayCommand<GetTelebetTranListResult>(LoadCustomerTelebetBuyChipLog);
                    }

                }
                return _SelectionChangedCommand;
            }
        }

        private ICommand _ShowBPlayCommand;
        public ICommand ShowBPlayCommand {
            get { return _ShowBPlayCommand ?? (_ShowBPlayCommand = new RelayCommand<GetTelebetTranListResult>(OnShowBPlayDtlCommand)); }
        }

        private ICommand _ExchangeCommand;
        public ICommand ExchangeCommand {
            get { return _ExchangeCommand ?? (_ExchangeCommand = new RelayCommand<GetTelebetTranListResult>(OnExchangeCommand)); }
        }

        private ICommand _showSCMv3TeleBetGameHistCommand;
        public ICommand ShowSCMv3TeleBetGameHistCommand {
            get { return _showSCMv3TeleBetGameHistCommand ?? (_showSCMv3TeleBetGameHistCommand = new RelayCommand(OnShowSCMv3TeleBetGameHistCommand)); }
        }

        private ICommand _showSCMv3TeleBetGameRollingHistCommand;
        public ICommand ShowSCMv3TeleBetGameRollingHistCommand {
            get { return _showSCMv3TeleBetGameRollingHistCommand ?? (_showSCMv3TeleBetGameRollingHistCommand = new RelayCommand(OnShowSCMv3TeleBetGameRollingHistCommand)); }
        }

        private ICommand _RetryCommand;
        public ICommand RetryCommand {
            get {
                if (_RetryCommand == null) {
                    _RetryCommand = new RelayCommand<GetTelebetTranListResult>(OnRetryCommand);
                }
                return _RetryCommand;
            }
        }

        private ICommand _RetryFundOutCommand;
        public ICommand RetryFundOutCommand {
            get {
                if (_RetryFundOutCommand == null) {
                    _RetryFundOutCommand = new RelayCommand<GetTelebetTranDtlLst_ByAdmissionIDResult>(OnRetryFundOutCommand);
                }
                return _RetryFundOutCommand;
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

        private ICommand _SCMv3TelebetTranPlayTypeInfoCommand;
        public ICommand SCMv3TelebetTranPlayTypeInfoCommand {
            get {
                if (_SCMv3TelebetTranPlayTypeInfoCommand == null) {
                    _SCMv3TelebetTranPlayTypeInfoCommand = new RelayCommand<GetTelebetTranListResult>((param) => OnSCMv3TelebetTranPlayTypeInfoCommand(param));
                }
                return _SCMv3TelebetTranPlayTypeInfoCommand;
            }
        }
        #endregion

        #region public function
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.SCMV3TELBTRANLST;
            ModuleTitle = Lang.typeSCMV3TELBTRANLST_Core;
            TitleName = Lang.typeSCMV3TELBTRANLST_Core;
            _TelbAcctVer = 2;
            base.Set_ViewModel();
        }

        public override void Preload() {
            if (((ModelBase)ParamIn).bRefNo == "MAINPAGE") {
                _spvm.UcList2VM.SelectedItem = _spvm.UcList2VM.ItemList.Where(x => x.Key == "308").FirstOrDefault();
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

        #endregion

        #region private function
        private async void LoadData() {
            try {
                int _admissionID = 0;
                Int32.TryParse(_spvm.wText3, out _admissionID);
                int _telbTranVer = 0;
                Int32.TryParse(_spvm.UcList1VM.SelectedItem.Key, out _telbTranVer);
                IsBusy = true;
                if (TelebetTranDtlLstResult != null) {
                    TelebetTranDtlLstResult.Clear();
                }
                if (DisplayTelebetTranDtlLstResult != null) {
                    DisplayTelebetTranDtlLstResult = null;
                    RaisePropertyChanged("DisplayTelebetTranDtlLstResult");
                }
                SelectedTelbTranResult = null;
                GetTelebetTranListRt pRt = new GetTelebetTranListRt();
                pRt.pCustCName = _spvm.wText1;
                pRt.pTelbCustomerID = _spvm.wText2;
                pRt.pLocation = _spvm.UcCompanyVM.wLocation;
                pRt.pCompNo = _spvm.UcCompanyVM.wCompNo;
                pRt.pCageCodeIn = _spvm.UcCompanyVM.wCageCodeIn;
                pRt.pAdmissionID = _admissionID;
                pRt.pFmDate = _spvm.UcDateTimePeriodVM.wFmDateTime;
                pRt.pToDate = _spvm.UcDateTimePeriodVM.wToDateTime;
                pRt.pAgentCodeIn = _spvm.UcAgentCodeVM.wAgentCodeIn;
                pRt.pSysStage = _spvm.UcList2VM.SelectedItem.Key;
                pRt.pTelbTranVer = _telbTranVer;
                pRt.bPageNum = UcPagerVM.PageNum;
                pRt.bPageSize = UcPagerVM.PageSize;
                pRt.bSort = UcPagerVM.SortParam;

                GetTelebetTranListRp _rp = new GetTelebetTranListRp();
                _rp = await _repository.GetTelebetTranListAsync(pRt);

                if (_rp.wRecordCount > 0 && _rp.msg == "OK") {
                    TelebetTranLstResult = new ObservableCollection<GetTelebetTranListResult>(_rp.wLst);
                    _UcPagerVM.RecordCount = TelebetTranLstResult.Select(s => s.RecordCount).FirstOrDefault() ?? 0;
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

        private void LoadDtlData(long pAdmissionID) {
            try {
                IsDtlBusy = true;

                GetTelebetTranDtlLst_ByAdmissionIDRt pRt = new GetTelebetTranDtlLst_ByAdmissionIDRt();
                pRt.pAdmissionID = pAdmissionID;


                GetTelebetTranDtlLst_ByAdmissionIDRp _rp = new GetTelebetTranDtlLst_ByAdmissionIDRp();
                _rp = _repository.GetTelebetTranDtlLst_ByAdmissionID(pRt);

                if (_rp.wRecordCount > 0 && _rp.msg == "OK") {
                    TelebetTranDtlLstResult = new ObservableCollection<GetTelebetTranDtlLst_ByAdmissionIDResult>(_rp.wLst);
                } else {
                    if (TelebetTranDtlLstResult != null) {
                        TelebetTranDtlLstResult.Clear();
                    }
                    if (DisplayTelebetTranDtlLstResult != null)
                        DisplayTelebetTranDtlLstResult.Clear();
                }

            } catch (Exception ex) {
                throw ex;
            } finally {
                IsDtlBusy = false;
            }
        }

        private void LoadCustomerTelebetBuyChipLog(GetTelebetTranListResult pData) {
            if (pData == null) {
                pData = SelectedTelebetTranLstResult;
            }
            try {
                if (pData != null) {
                    LoadDtlData(pData.AdmissionID);
                    SelectedTelbTranResult = pData;
                    wTotCapital = pData.TotCapital;
                    wTotRolling = pData.TotRolling ?? 0;
                    wTotWinLoss = pData.TotWinLoss;
                    wCustCurTableBal = pData.CustCurTableBal ?? 0;
                    wTotFundOut = pData.TotFundOut ?? 0;

                    IsDtlBusy = true;
                    if (TelebetTranDtlLstResult != null) {
                        DisplayTelebetTranDtlLstResult = TelebetTranDtlLstResult.Where(s => s.AdmissionID == pData.AdmissionID).OrderByDescending(s => s.CrtTimestamp).ToList();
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
                        break;
                }
            }
        }

        private void SetInitSearchPanel() {
            if (__pFmPage == "MAINPAGE") {
                _spvm.UcList2VM.SelectedItem = _spvm.UcList2VM.ItemList.Where(x => x.Key == "8").FirstOrDefault();
            }
        }

        private void OnEditCommand(GetTelebetTranListResult pData) {
            Check_ActionCodeProcess("EDIT", new EditRemittanceTranMessage() { RowId = pData.RowID, bActionType = ActionType.EDIT, pActionType = 'U', bFunctionCd = "CUSTOMERTELBLST" });
        }

        private async void OnRetryCommand(GetTelebetTranListResult pData) {
            try {
                IsBusy = true;
                SCMv2APIRespModel _v2RespModel = new SCMv2APIRespModel();

                GetTelebetTranInfoResult _GetTelebetTranInfoResult = new GetTelebetTranInfoResult();
                _GetTelebetTranInfoResult.RowID = pData.RowID;
                _GetTelebetTranInfoResult.wCustomerID = pData.TelbCustomerID;
                _GetTelebetTranInfoResult.wCustCName = pData.CustCName;
                _GetTelebetTranInfoResult.wSessionID = pData.AdmissionID;
                _GetTelebetTranInfoResult.wAmount = pData.Amount;
                _GetTelebetTranInfoResult.wCurrCode = pData.CurrCode;
                //_GetTelebetTranInfoResult.wChipCode = pData.wChipCode;//需要改
                _GetTelebetTranInfoResult.wCustomerRid = pData.CustomerRID;
                _GetTelebetTranInfoResult.wAgentCode_Old = pData.AgentCode_Old;
                _GetTelebetTranInfoResult.wAgentCodeIn = pData.AgentCodeIn;
                _GetTelebetTranInfoResult.wAmount_C = pData.AmountC;
                _GetTelebetTranInfoResult.wAmount_CI = pData.AmountCI;
                _GetTelebetTranInfoResult.wAmount_I = pData.AmountI;
                _GetTelebetTranInfoResult.wAmount_MI = pData.AmountMI;
                _GetTelebetTranInfoResult.wAmount_S = pData.AmountS;
                _GetTelebetTranInfoResult.wCompNo = pData.CompNo;
                _GetTelebetTranInfoResult.wCageCodeIn = pData.CageCodeIn;

                CallPreFundInCompleteRt pRt = new CallPreFundInCompleteRt() { pData = _GetTelebetTranInfoResult, pTelebetTranDtlRid = pData.LastTelbTranDtlRid ?? 0 };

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

        private async void OnRetryFundOutCommand(GetTelebetTranDtlLst_ByAdmissionIDResult pData) {
            SCMv2APIRespModel _v2RespModel = new SCMv2APIRespModel();

            //if (pData.wVisRetryFundOutProcess == "Y") {

            //    PreFundOutCompleteRt pRt = new PreFundOutCompleteRt() { pSessionID = pData.wSessionID ?? 0, pGuid = pData.wGuid };

            //    _v2RespModel = await _repository.PreFundOutCompleteAsync(pRt);
            //}
            //if (_v2RespModel.errCd == 0) {
            //    //SendSMS(SelectedTelbTranResult.AgentCodeIn, pData.RowID ?? 0);
            //    //SendExchangeSMS(pData.wGuid);
            //    LoadData();
            //    LoadDtlData(pData.AdmissionID ?? 0);
            //    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
            //} else {
            //    ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _v2RespModel.errMsg);
            //}
        }

        private void OnPopDetail(object pRecord) {
            if (pRecord is GetTelebetTranDtlLst_ByAdmissionIDResult) {
                CreatePopup(typeof(View.Popup.PopupSCMv3TelebetTranDtlTransferAllTranView), typeof(View.Popup.PopupSCMv3TelebetTranDtlTransferAllTranView).Name, new ModelBase() {
                    bRowID = ((GetTelebetTranDtlLst_ByAdmissionIDResult)pRecord).RowID ?? 0,
                    bType = ((GetTelebetTranDtlLst_ByAdmissionIDResult)pRecord).ActionType,
                    bFunctionCd = ViewModelCode.POPUPSCMV3TELEBETTRANDTLTRANSFERALLTRAN
                }, true);
            }
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            if (pFunctionCd == "SCMV3TELBTRANLST" && pActionType == "EXCHANGE") {
                ExchangeData((GetTelebetTranListResult)pParam.bData);
            }
            if (pActionType == ActionType.EDIT.ToString()) {
                if (IsShowCapitalDeposit) {
                    CreateFlowPopup(
                        typeof(TelbEmptyPageView).Module.Name,
                        typeof(TelbEmptyPageView).FullName,
                        ViewModelCode.TELBEMPTYPAGE,
                        new FlowModel() {
                            bFlowCd = "Telebet_V2",
                            bCompNo = LoginInfo.wCompNo,
                            bCageCodeIn = LoginInfo.wCageCodeIn,
                            pCustomerRid = ((GetTelebetTranListResult)pParam.bData).CustomerRID,
                            pTelebetTranDtlRowID = ((GetTelebetTranListResult)pParam.bData).RowID,
                            pSessionID = ((GetTelebetTranListResult)pParam.bData).AdmissionID,
                            bActionType = ActionType.NONE
                        },
                        new Model.TelebetModel() { }, ActionType.INSERT
                    );
                    IsShowCapitalDeposit = false;
                } else if (IsShowPopupSCMv3TelebetTranPlayTypeInfo) {
                    CreatePopup(typeof(PopupSCMv3TelebetTranPlayTypeInfoView), "", new ModelBase() {
                        bRowID = pParam.bRowID,
                        bFunctionCd = ViewModelCode.POPUPSCMV3TELBCAGEBUYCHIP,
                    }, true, ActionType.EDIT);
                }
            }
        }


        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            if (pRtnType == PopupResultType.Success && pFunctionCd == "TRANSFERCENTRE") {
                __UpdateAuthRid = ((TransferCentreModel)pRtn).pTM.wAuthBy;
            } else if (pRtnType == PopupResultType.Success) {
                Run_SearchCommand();
            }

            base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);
        }

        private void OnExchangeCommand(GetTelebetTranListResult pData) {
            LoadCustomerTelebetBuyChipLog(pData);
            Check_ActionCodeProcess("EXCHANGE", new EditRemittanceTranMessage() { RowId = pData.RowID, bActionType = ActionType.EDIT, pActionType = 'U', bFunctionCd = "TELEBETTRANLST", bData = pData });
        }

        private async void ExchangeData(GetTelebetTranListResult pData) {

            try {
                //2019-01-20 OP#19874 , R#55304電投記錄V3 B數單處理  
                SCMv3_ActionTelebetExchangeRt rt = new SCMv3_ActionTelebetExchangeRt() {
                    bMainCompNo = LoginInfo.wCompMainNo,
                    bMainCageCodeIn = LoginInfo.wCageMainCodeIn,
                    bMainCounter = LoginInfo.wCounterMain,
                    pAdmissionID = pData.AdmissionID,
                    pUpdBy = UpdateUserRid ?? 0,
                    pAuthBy = __UpdateAuthRid ?? 0,
                    pTryRun = 'Y'
                };

                SCMv3_ActionTelebetExchangeRp _rp = await _repository.SCMv3_ActionTelebetExchangeAsync(rt);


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
                        SCMv3_ActionTelebetExchangeRp _rp_Confirm = await _repository.SCMv3_ActionTelebetExchangeAsync(rt);
                        if (_rp_Confirm.ErrCode == 0) {
                            //2019-01-23 那個應該不用處理, 因為交易一定是白卡, 用原本的綜合SMS 去處理,所以Comment掉下面三句 (Quote From Mark)
                            //if (TelebetTranDtlLstResult.Where(s => s.AdmissionID == pData.AdmissionID && s.ActionType == "PLAY_EXIT").Count() > 0) { //PLAY_EXIT = 客人離場
                            //    long _DtlRowID = TelebetTranDtlLstResult.Where(s => s.AdmissionID == pData.AdmissionID && s.ActionType == "PLAY_EXIT").FirstOrDefault().RowID ?? 0;
                            //    SendSMS(pData.AgentCodeIn, _DtlRowID);
                            //}

                            SendExchangeSMS(_rp_Confirm.pGuid);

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


                //SetTelebetExchangeRt rt = new SetTelebetExchangeRt() {
                //    bMainCompNo = LoginInfo.wCompMainNo,
                //    bMainCageCodeIn = LoginInfo.wCageMainCodeIn,
                //    bMainCounter = LoginInfo.wCounterMain,
                //    pSessionID = pData.AdmissionID,
                //    pUpdateBy = UpdateUserRid ?? 0,
                //    pAuthBy = __UpdateAuthRid ?? 0,
                //    pTryRun = 'Y'
                //};


                //SetTelebetExchangeRp _rp = await _repository.SetTelebetExchangeAsync(rt);


                //if (_rp.ErrCode == 0) {

                //    TransferCentreModel pTCM = new TransferCentreModel();
                //    TransferModel pTM = new TransferModel() { wFuncCd = "TELEBETEXCHANGE" };
                //    pTCM.pTM = pTM;
                //    pTCM.TransferCentreResult = new System.Collections.ObjectModel.ObservableCollection<Base.BaseService.SetTransferCentreResult>();

                //    if (_rp.wLst != null)
                //        _rp.wLst.ToList().ForEach(e => pTCM.TransferCentreResult.Add(e.CastWithPropertyNames<Base.BaseService.SetTransferCentreResult>()));


                //    bool rtn = CreatePopup(typeof(RollsMary.Base.View.Popup.PopupTransferCentreView), "TELEBETEXCHANGE", pTCM);

                //    pTCM.pTM.wAuthBy = __UpdateAuthRid;

                //    if (rtn) {
                //        rt.pAuthBy = __UpdateAuthRid ?? 0;
                //        rt.pTryRun = 'N';
                //        SetTelebetExchangeRp _rp_Confirm = await _repository.SetTelebetExchangeAsync(rt);
                //        if (_rp_Confirm.ErrCode == 0) {
                //            if (TelebetTranDtlLstResult.Where(s => s.wTelebetTranRid == pData.RowID && s.wType == "PLAYEXIT").Count() > 0) {
                //                long _DtlRowID = TelebetTranDtlLstResult.Where(s => s.wTelebetTranRid == pData.RowID && s.wType == "PLAYEXIT").FirstOrDefault().RowID ?? 0;
                //                SendSMS(pData.AgentCodeIn, _DtlRowID);
                //            }

                //            SendExchangeSMS(_rp_Confirm.wGuid);

                //            Run_SearchCommand();
                //            ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                //        } else {
                //            ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rp_Confirm.msg);
                //        }

                //    } else {
                //        ShowMessage(DialogType.Information, Lang.global_btnCancel);
                //    }


                //} else {
                //    ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rp.msg);
                //}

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

        private void OnShowSCMv3TeleBetGameHistCommand() {
            if (SelectedTelbTranResult != null) {
                CreatePopup(typeof(RollsMary.TeleBet.View.Popup.PopupSCMv3TelebetGameHistView), "POPUPSCMV3TELEBETGAMEHIST", new ModelBase {
                    bData = SelectedTelbTranResult.AdmissionID
                }, true);
            } else {
                ShowMessage(DialogType.Information, Lang.statusPlsSelect + Lang.txtTelbRecord);
            }
        }

        private void OnShowSCMv3TeleBetGameRollingHistCommand() {
            if (SelectedTelbTranResult != null) {
                CreatePopup(typeof(RollsMary.TeleBet.View.Popup.PopupSCMv3TeleBetGameRollingHistView), "POPUPSCMV3TELEBETGAMEROLLINGHIST", new ModelBase {
                    bData = SelectedTelbTranResult.AdmissionID
                }, true);
            } else {
                ShowMessage(DialogType.Information, Lang.statusPlsSelect + Lang.txtTelbRecord);
            }
        }

        private void OnShowBPlayDtlCommand(GetTelebetTranListResult pData) {
            if (!string.IsNullOrEmpty(pData.BPlayRefNo)) {
                //CreateFlowPopup(
                //                  typeof(View.SCMv3TelbApprovalInfoView).Module.Name,
                //                  typeof(View.SCMv3TelbApprovalInfoView).FullName,
                //                  ViewModelCode.SCMV3TELBAPPROVALINFO,
                //                  new FlowModel() {
                //                      bFlowCd = "SCMv3_BPlay",
                //                      pTelebetTranDtlRowID = pData.t,
                //                      pAgentCodeIn = "",
                //                      bCompNo = LoginInfo.wCompNo,
                //                      bCageCodeIn = LoginInfo.wCageCodeIn,
                //                      bActionType =  ActionType.EDIT ,
                //                      bData = _TelebetTranFundInRequestByRowIDResult,
                //                      pCapitalType = _TelebetTranFundInRequestByRowIDResult.CapitalType,
                //                      pCapLimit = _TelebetTranFundInRequestByRowIDResult.CapLimit ?? Char.MinValue,
                //                      pRateType = _TelebetTranFundInRequestByRowIDResult.RateType ?? Char.MinValue,
                //                      pBPlayRollSource = _TelebetTranFundInRequestByRowIDResult.RollSource,
                //                      pBPlayRefNo = _TelebetTranFundInRequestByRowIDResult.BPlayRefNo,
                //                      bType = _TelebetTranFundInRequestByRowIDResult.ActionType
                //                  },
                //              new Model.SCMv3TelbApprovalModel() {
                //                  wTelebetTranDtlRowID = _fundInRequestResult.RowID,
                //                  bFlowCd = __TelbOption == TelbOption.APlayBuyChip ? "SCMv3_APlay" : "SCMv3_BPlay",
                //                  bData = _TelebetTranFundInRequestByRowIDResult
                //              }, ActionType.INSERT);

                CreateFlowPopup("RollsMary.BPlay.dll", "RollsMary.BPlay.View.BPlayDtlView", ViewModelCode.BPLAY_DTL, new FlowModel() {
                    bFlowCd = "BPlay",
                    pBPlayRefNo = pData.BPlayRefNo
                    ,
                    pCapitalType = pData.CapitalType
                    ,
                    pCapLimit = pData.CapLimit ?? 'N'
                    ,
                    pBPlayRollSource = pData.RollSource
                    ,
                    bActionType = ActionType.EDIT
                }, new BPlayModel {
                    bRowID = pData.BPlayTranDtlRid ?? 0,
                    bRefNo = pData.BPlayRefNo,
                    pBPlayTranRID = pData.BPlayTranRid ?? 0,
                    wFmFunctionCd = "TELEBETTRANLST"
                }, ActionType.EDIT);
                // */
            }
        }

        private void OnSCMv3TelebetTranPlayTypeInfoCommand(GetTelebetTranListResult pData) {
            IsShowPopupSCMv3TelebetTranPlayTypeInfo = true;
            Check_ActionCodeProcess("EDIT", new ModelBase() { bRowID = pData.AdmissionID, bActionType = ActionType.EDIT, bFunctionCd = "POPUPSCMV3TELEBETTRANPLAYTYPEINFO" });
        }

        private void UcList1VM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (SearchPanelVM.UcList1VM.SelectedItem.Key == "2") {
                SearchPanelVM.UcList2VM.ItemList = Share.Global.OptionLst.TelbSysStageOptLst.Options_AllV3_V2;
            } else {
                SearchPanelVM.UcList2VM.ItemList = Share.Global.OptionLst.TelbSysStageOptLst.Options_AllV3;
            }
        }
        #endregion
    }
}
