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
    public class SCMv3TelebetPropsChipTranLstViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<SCMv3TelebetPropsChipTranLstViewModel>(TypeKey);
        }

        //============================================
        //Val
        //============================================
        #region val

        //----private properties
        private ITelebetRepository _repository;
        private long? __UpdateAuthRid;

        private int _TelbAcctVer = 2;

        private bool IsShowCapitalDeposit = false;
        private bool IsShowPopupSCMv3TelebetTranPlayTypeInfo = false;
        private bool _IsDtlBusy;

        private decimal _wTotCapital;
        private decimal _wCustCurTableBal;
        private decimal _wTotRolling;
        private decimal _wTotFundOut;
        private decimal _wTotWinLoss;
        public decimal _wTotTips;

        private string __pFmPage = "";
        private string __HideColumns = "";

        private GetTelebetPropsChipTranListResult SelectedTelbTranResult;
        private GetTelebetPropsChipTranListResult _SelectedTelebetTranLstResult;
        private ObservableCollection<GetTelebetPropsChipTranListResult> _TelebetPropsChipTranLstResult;
        private UcPagerViewModel _UcPagerVM;
        private SearchPanelViewModel _spvm;

        //----Constructor
        public SCMv3TelebetPropsChipTranLstViewModel(ITelebetRepository pRepository) {
            _repository = pRepository;
        }
        //----getters and setters
        #region getters and setters
        public bool IsDtlBusy { get { return _IsDtlBusy; } set { Set(() => IsDtlBusy, ref _IsDtlBusy, value); } }

        public decimal wTotCapital { get { return _wTotCapital; } set { Set(() => wTotCapital, ref _wTotCapital, value); } }
        public decimal wCustCurTableBal { get { return _wCustCurTableBal; } set { Set(() => wCustCurTableBal, ref _wCustCurTableBal, value); } }
        public decimal wTotRolling { get { return _wTotRolling; } set { Set(() => wTotRolling, ref _wTotRolling, value); } }
        public decimal wTotFundOut { get { return _wTotFundOut; } set { Set(() => wTotFundOut, ref _wTotFundOut, value); } }
        public decimal wTotWinLoss { get { return _wTotWinLoss; } set { Set(() => wTotWinLoss, ref _wTotWinLoss, value); } }
        public decimal wTotTips { get { return _wTotTips; } set { Set(() => wTotTips, ref _wTotTips, value); } }

        public string HideColumns { get { return __HideColumns; } set { Set(() => HideColumns, ref __HideColumns, value); } }

        public SearchPanelViewModel SearchPanelVM {
            //Search Panel Binding
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();

                    //1
                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.Company
                        , pSeq = 1
                        , pVisibility = true
                        , pCompIsShowAllCompany = true
                        , pParentPanel = ParentPanel.NormalPanel
                        , pIsShowAllCurrency = true
                    });

                    //2
                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.DateTimePeriod,
                        pSeq = 2,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel
                    });

                    //3
                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.Text1,
                        pSeq = 3,
                        pText_Text = Lang.global_txtYearMth
                        , pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel
                    });

                    //4
                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.UcList1
                        , pSeq = 4
                        , pVisibility = true
                        , pParentPanel = ParentPanel.NormalPanel
                        , pUcList_ItemList = Share.Global.OptionLst.SCMV3ChipCodeTypeOptLst.Options
                        , pUcList_ItemListName = Lang.wChipCode
                        , pUcList_IsShowAllOption = true
                    });

                    //5
                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.UcList2
                        , pSeq = 5
                        , pVisibility = true
                        , pParentPanel = ParentPanel.NormalPanel
                        , pUcList_ItemList = Share.Global.OptionLst.EPlayTypeLst.Options
                        , pUcList_ItemListName = Lang.txtEPlayType
                        , pUcList_IsShowAllOption = true
                    });

                    //6
                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.UcList3
                        , pSeq = 6
                        , pVisibility = true
                        , pParentPanel = ParentPanel.NormalPanel
                        , pUcList_ItemList = Share.Global.OptionLst.TelebetPropsChipTranSysStatusOptLst.Options
                        , pUcList_ItemListName = Lang.global_txtStatus
                        , pUcList_IsShowAllOption = true
                    });

                    //7
                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.UcList4
                        , pSeq = 7
                        , pVisibility = true
                        , pParentPanel = ParentPanel.NormalPanel
                        , pUcList_ItemList = Share.Global.OptionLst.TelebetPropsChipTranResponseStatusOptLst.Options
                        , pUcList_ItemListName = Lang.txt_CallOut_status
                        , pUcList_IsShowAllOption = true
                    });

                    SetInitSearchPanel();
                }
                return _spvm;
            }
        }

        public UcPagerViewModel UcPagerVM {
            get {
                if (_UcPagerVM == null) {
                    _UcPagerVM = new UcPagerViewModel();
                    _UcPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;
                }
                return _UcPagerVM;
            }
        }

        public ObservableCollection<GetTelebetPropsChipTranListResult> TelebetPropsChipTranLstResult {
            get { return _TelebetPropsChipTranLstResult; }
            set { Set(() => TelebetPropsChipTranLstResult, ref _TelebetPropsChipTranLstResult, value); }
        }

        public GetTelebetPropsChipTranListResult SelectedTelebetTranLstResult {
            get {
                return _SelectedTelebetTranLstResult;
            }
            set {
                Set(() => SelectedTelebetTranLstResult, ref _SelectedTelebetTranLstResult, value);
            }
        }
        #endregion

        #endregion

        //============================================
        //Command
        //============================================
        #region Command
        private ICommand _editGrid;
        public ICommand editGrid {
            get {
                if (_editGrid == null) {
                    if (_TelbAcctVer == 2) {
                        _editGrid = new RelayCommand<GetTelebetPropsChipTranListResult>(OnEditCommand);
                    }
                }
                return _editGrid;
            }
        }

        private ICommand _showSCMv3TeleBetGameHistCommand;
        public ICommand ShowSCMv3TeleBetGameHistCommand {
            get { return _showSCMv3TeleBetGameHistCommand ?? (_showSCMv3TeleBetGameHistCommand = new RelayCommand(OnShowSCMv3TeleBetGameHistCommand)); }
        }

        private ICommand _showSCMv3TeleBetGameRollingHistCommand;
        public ICommand ShowSCMv3TeleBetGameRollingHistCommand {
            get { return _showSCMv3TeleBetGameRollingHistCommand ?? (_showSCMv3TeleBetGameRollingHistCommand = new RelayCommand(OnShowSCMv3TeleBetGameRollingHistCommand)); }
        }

        private ICommand _showSCMv3TeleBetTranCheckOutCommand;
        public ICommand ShowSCMv3TeleBetTranCheckOutCommand {
            get { return _showSCMv3TeleBetTranCheckOutCommand ?? (_showSCMv3TeleBetTranCheckOutCommand = new RelayCommand(OnShowSCMv3TeleBetTranCheckOutCommand)); }
        }

        private ICommand _RetryCommand;
        public ICommand RetryCommand {
            get {
                if (_RetryCommand == null) {
                    _RetryCommand = new RelayCommand<GetTelebetPropsChipTranListResult>(OnRetryCommand);
                }
                return _RetryCommand;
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

        //============================================
        //Function
        //============================================
        #region function
        #region public function
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.SCMV3TELEBETPROPSCHIPTRANLST;
            ModuleTitle = Lang.typeSCMV3TELEBETPROPSCHIPTRANLST_Core;
            TitleName = Lang.typeSCMV3TELEBETPROPSCHIPTRANLST_Core;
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
            //__PageAgentCodeIn = _spvm.UcAgentCodeVM.wAgentCodeIn;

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
            int _admissionID = 0;
            int _telbTranVer = 0;

            try {

                Int32.TryParse(_spvm.wText3, out _admissionID);
                Int32.TryParse(_spvm.UcList1VM.SelectedItem.Key, out _telbTranVer);
                IsBusy = true;

                SelectedTelbTranResult = null;
                GetTelebetPropsChipTranListRt pRt = new GetTelebetPropsChipTranListRt();

                pRt.pCompNo = _spvm.UcCompanyVM.wCompNo;
                pRt.pCageCodeIn = _spvm.UcCompanyVM.wCageCodeIn;
                pRt.pCurrCode = _spvm.UcCompanyVM.wCurrCode;
                pRt.pFmDate = _spvm.UcDateTimePeriodVM.wFmDateTime;
                pRt.pToDate = _spvm.UcDateTimePeriodVM.wToDateTime;
                pRt.pYearMth = _spvm.wText1;
                pRt.pChipCode = _spvm.UcList1VM.Key;
                pRt.pECityPlayType = _spvm.UcList2VM.Key;
                pRt.pSysStatus = _spvm.UcList3VM.Key;
                pRt.pResponseStatus = _spvm.UcList4VM.Key;
                pRt.bPageNum = UcPagerVM.PageNum;
                pRt.bPageSize = UcPagerVM.PageSize;
                pRt.bSort = UcPagerVM.SortParam;

                GetTelebetPropsChipTranListRp _rp = new GetTelebetPropsChipTranListRp();
                _rp = await _repository.GetTelebetPropsChipTranListAsync(pRt);

                if (_rp.msg == "OK") {
                    if (_rp.wRecordCount > 0) {
                        TelebetPropsChipTranLstResult = new ObservableCollection<GetTelebetPropsChipTranListResult>(_rp.wLst);

                        //check show edit button [CR]-withdrawal  [CS]-deposit
                        TelebetPropsChipTranLstResult.Where(r => (r.ResponseStatus.Equals('F') || r.ResponseStatus.Equals('I')) && r.SysStatus.Equals('S'))
                                                    .ToList()
                                                    .ForEach(r => r.IsShowRetryButton = true);

                        _UcPagerVM.RecordCount = _rp.wLst.Select(s => s.RecordCount).FirstOrDefault() ?? 0;

                        if (_spvm != null) {
                            _spvm.ShowShortSearchPanel();
                        }
                    } else {
                        _UcPagerVM.RecordCount = 0;
                        if (TelebetPropsChipTranLstResult != null) {
                            TelebetPropsChipTranLstResult.Clear();
                        }
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);

                }

            } catch (Exception ex) {
                throw ex;
            } finally {
                IsBusy = false;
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

        private void OnEditCommand(GetTelebetPropsChipTranListResult pData) {
            Check_ActionCodeProcess("EDIT", new EditRemittanceTranMessage() { RowId = pData.RowID, bActionType = ActionType.EDIT, pActionType = 'U', bFunctionCd = "CUSTOMERTELBLST" });
        }

        private async void OnRetryCommand(GetTelebetPropsChipTranListResult pData) {
            bool bool_tempApprove = false;

            if (pData != null) {
                GetTelebetPropsChipTranListResult _requestResult = pData;

                try {
                    IsBusy = true;

                    if (_requestResult.SysStatus == (char)'S') {
                        bool_tempApprove = true;
                    } else if (_requestResult.SysStatus == (char)'F') {
                        bool_tempApprove = false;
                    }

                    // ==================================
                    CallRetryTelebetPropsChipApprovalCallOutCompleteRt __fundInCompleteRt = new CallRetryTelebetPropsChipApprovalCallOutCompleteRt();
                    __fundInCompleteRt.externalFundInOutId = _requestResult.RowID;
                    __fundInCompleteRt.fundInOutId = (long)_requestResult.RefRID;
                    __fundInCompleteRt.isApproved = bool_tempApprove;
                    __fundInCompleteRt.pUpdBy = base.UpdateUserRid ?? 0;


                    CallRetryTelebetPropsChipApprovalCallOutCompleteRp _fundInCompleteRp = await _repository.CallRetryTelebetPropsChipApprovalCallOutCompleteAsync(__fundInCompleteRt);
                    if (_fundInCompleteRp.msg == "OK") {
                        //if (pReLoad) {
                        LoadData();
                        ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                        base.Run_CloseCommand();
                        //} else {
                        //    //_requestResult.ResponseStatus = 'S';//call api 成功之後不可以再選擇不批准
                        //    //LoadData();
                        //}
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _fundInCompleteRp.msg);
                    }

                    //==================================

                } catch (Exception ex) {
                    throw ex;
                } finally {
                    IsBusy = false;
                    LoadData();
                }

                try {
                    IsBusy = true;

                } finally {
                    IsBusy = false;
                    LoadData();
                }

            }
        }

        private void OnPopDetail(object pRecord) {
            if (pRecord is GetTelebetTranDtlLst_ByAdmissionIDResult) {
                CreatePopup(typeof(View.Popup.PopupSCMv3TelebetTranDtlTransferAllTranView), typeof(View.Popup.PopupSCMv3TelebetTranDtlTransferAllTranView).Name, new ModelBase() {
                    bRowID = ((GetTelebetTranDtlLst_ByAdmissionIDResult)pRecord).RowID ?? 0,
                    bType = ((GetTelebetTranDtlLst_ByAdmissionIDResult)pRecord).ActionType,
                    bMsg = ((GetTelebetTranDtlLst_ByAdmissionIDResult)pRecord).IsTelebetWalletTranExchange,
                    bFunctionCd = ViewModelCode.POPUPSCMV3TELEBETTRANDTLTRANSFERALLTRAN
                }, true);
            }
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            if (pFunctionCd == "SCMV3ECITYPROPSCHIPLST" && pActionType == "EXCHANGE") {
                ExchangeData((GetTelebetPropsChipTranListResult)pParam.bData);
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
                            //pCustomerRid = ((GetTelebetPropsChipTranListResult)pParam.bData).CustomerRID,
                            pTelebetTranDtlRowID = ((GetTelebetPropsChipTranListResult)pParam.bData).RowID,
                            //pSessionID = ((GetTelebetPropsChipTranListResult)pParam.bData).AdmissionID,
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

        private async void ExchangeData(GetTelebetPropsChipTranListResult pData) {

            try {
                //2019-01-20 OP#19874 , R#55304電投記錄V3 B數單處理  
                SCMv3_ActionTelebetExchangeRt rt = new SCMv3_ActionTelebetExchangeRt() {
                    bMainCompNo = LoginInfo.wCompMainNo,
                    bMainCageCodeIn = LoginInfo.wCageMainCodeIn,
                    bMainCounter = LoginInfo.wCounterMain,
                    //pAdmissionID = pData.AdmissionID,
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
                    //bData = SelectedTelbTranResult.AdmissionID
                }, true);
            } else {
                ShowMessage(DialogType.Information, Lang.statusPlsSelect + Lang.txtTelbRecord);
            }
        }

        private void OnShowSCMv3TeleBetGameRollingHistCommand() {
            if (SelectedTelbTranResult != null) {
                CreatePopup(typeof(RollsMary.TeleBet.View.Popup.PopupSCMv3TeleBetGameRollingHistView), "POPUPSCMV3TELEBETGAMEROLLINGHIST", new ModelBase {
                    //bData = SelectedTelbTranResult.AdmissionID
                }, true);
            } else {
                ShowMessage(DialogType.Information, Lang.statusPlsSelect + Lang.txtTelbRecord);
            }
        }

        private void OnShowSCMv3TeleBetTranCheckOutCommand() {
            if (SelectedTelbTranResult != null) {
                CreatePopup(typeof(RollsMary.TeleBet.View.Popup.PopupSCMv3TelebetTranCheckOutView), "POPUPSCMV3TELEBETTRANCHECKOUT", new ModelBase {
                    //bData = SelectedTelbTranResult.AdmissionID
                }, true);
            } else {
                ShowMessage(DialogType.Information, Lang.statusPlsSelect + Lang.txtTelbRecord);
            }
        }

        #endregion
        #endregion


    }
}
