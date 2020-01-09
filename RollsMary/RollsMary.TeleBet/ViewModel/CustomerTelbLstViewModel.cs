using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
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
using System.Windows;
using System.Windows.Input;

namespace RollsMary.TeleBet.ViewModel {
    public class CustomerTelbLstViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<CustomerTelbLstViewModel>(TypeKey);
        }

        #region private properties
        private ITelebetRepository _repository;

        #endregion private properties

        #region Constructor
        public CustomerTelbLstViewModel(ITelebetRepository pRepository) {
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
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Text1, pSeq = 2, pText_Text = Lang.global_txtName, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Text2, pSeq = 3, pText_Text = Lang.wTelbLoginID, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Text3, pSeq = 4, pText_Text = Lang.wTelbSMS, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcList1, pSeq = 5, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pUcList_ItemList = Share.Global.OptionLst.ActiveStatusLst.OptionsAll, pUcList_ItemListName = Lang.wStatus });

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

        private UcPagerViewModel _UcPagerVMV2;
        public UcPagerViewModel UcPagerVMV2 {
            get {
                if (_UcPagerVMV2 == null) {
                    _UcPagerVMV2 = new UcPagerViewModel();
                    _UcPagerVMV2.PropertyChanged += _UcPagerVMV2_PropertyChanged;
                }
                return _UcPagerVMV2;
            }
        }

        private ObservableCollection<GetCustomerTelbResult> _CustomerTelbResult;
        public ObservableCollection<GetCustomerTelbResult> CustomerTelbResult {
            get { return _CustomerTelbResult; }
            set { Set(() => CustomerTelbResult, ref _CustomerTelbResult, value); }
        }

        private ObservableCollection<GetCustomerTelbV2Result> _CustomerTelbV2Result;
        public ObservableCollection<GetCustomerTelbV2Result> CustomerTelbV2Result {
            get { return _CustomerTelbV2Result; }
            set { Set(() => CustomerTelbV2Result, ref _CustomerTelbV2Result, value); }
        }


        private ObservableCollection<GetCustomerTelebetBuyChipLogResult> _CustomerTelebetBuyChipLogResult;
        public ObservableCollection<GetCustomerTelebetBuyChipLogResult> CustomerTelebetBuyChipLogResult {
            get { return _CustomerTelebetBuyChipLogResult; }
            set { Set(() => CustomerTelebetBuyChipLogResult, ref _CustomerTelebetBuyChipLogResult, value); }

        }

        private GetTelebetTranInfoResult _GetTelebetTranInfo;
        public GetTelebetTranInfoResult GetTelebetTranInfo { get { return _GetTelebetTranInfo; } set { Set(() => GetTelebetTranInfo, ref _GetTelebetTranInfo, value); } }

        private List<GetTelebetTranInfoResult> _GetTelebetTranInfoList;
        public List<GetTelebetTranInfoResult> GetTelebetTranInfoList { get { return _GetTelebetTranInfoList; } set { Set(() => GetTelebetTranInfoList, ref _GetTelebetTranInfoList, value); } }


        private bool _IsDtlBusy;
        public bool IsDtlBusy { get { return _IsDtlBusy; } set { Set(() => IsDtlBusy, ref _IsDtlBusy, value); } }

        private Visibility _ShowV1 = Visibility.Collapsed;
        public Visibility ShowV1 { get { return _ShowV1; } set { Set(() => ShowV1, ref _ShowV1, value); } }

        private Visibility _ShowV2 = Visibility.Collapsed;
        public Visibility ShowV2 { get { return _ShowV2; } set { Set(() => ShowV2, ref _ShowV2, value); } }

        //控制px_ProcessAction裏面調用的
        private bool IsAgentInfoLite = false;

        //控制px_ProcessAction裏面調用的
        private bool IsShowChipTranDtl = false;

        //控制px_ProcessAction裏面調用的
        private bool IsShowTelbOneTimeDtl = false;

        //控制px_ProcessAction裏面調用的
        private bool IsShowCapitalDeposit = false;

        //控制px_ProcessAction裏面調用的
        private bool IsShowCapitalDeposit_BPlay = false;

        //控制px_ProcessAction裏面調用的
        private bool IsSCMv3TelbCageBuyChip = false;


        private int _TelbAcctVer = 1;

        private GetCustomerTelbResult SelectedCustomerTelbResult;
        private GetCustomerTelbV2Result SelectedCustomerTelbV2Result;

        private decimal _wTotAmountPoint = 0;
        public decimal wTotAmountPoint { get { return _wTotAmountPoint; } set { Set(() => wTotAmountPoint, ref _wTotAmountPoint, value); } }

        private decimal _wTelbCreditAvaliable = 0;
        public decimal wTelbCreditAvaliable { get { return _wTelbCreditAvaliable; } set { Set(() => wTelbCreditAvaliable, ref _wTelbCreditAvaliable, value); } }

        private decimal _wCustChipTranTypeTB = 0;
        public decimal wCustChipTranTypeTB { get { return _wCustChipTranTypeTB; } set { Set(() => wCustChipTranTypeTB, ref _wCustChipTranTypeTB, value); } }

        private string __isEasyBetNewFlow;
        public string IsEastBetNewFlow { get { return __isEasyBetNewFlow; } set { Set(() => IsEastBetNewFlow, ref __isEasyBetNewFlow, value); } }

        private string __HideColumns = "";
        public string HideColumns { get { return __HideColumns; } set { Set(() => HideColumns, ref __HideColumns, value); } }
        #endregion

        #region Command
        private ICommand _editGrid;
        public ICommand editGrid {
            get {
                if (_editGrid == null) {
                    if (_TelbAcctVer == 1) {
                        _editGrid = new RelayCommand<GetCustomerTelbResult>(OnEditCommand);
                    }
                    //else {
                    //    _editGrid = new RelayCommand<GetCustomerTelbV2Result>(OnEditCommandV2);
                    //}
                }
                return _editGrid;
            }
        }

        private ICommand _SelectionChangedCommand;
        public ICommand SelectionChangedCommand {
            get {
                if (_SelectionChangedCommand == null) {
                    if (_TelbAcctVer == 1) {
                        _SelectionChangedCommand = new RelayCommand<GetCustomerTelbResult>(LoadDtlData);
                    }
                    //else {
                    //    _SelectionChangedCommand = new RelayCommand<GetCustomerTelbV2Result>(LoadDtlDataV2);

                    //}

                }
                return _SelectionChangedCommand;
            }
        }


        private ICommand _RefreshCommand;
        public ICommand RefreshCommand {
            get { return _RefreshCommand ?? (_RefreshCommand = new RelayCommand(RefreshData)); }
        }

        private ICommand _ShowChipTranDtlCommand;
        public ICommand ShowChipTranDtlCommand {
            get {
                if (_ShowChipTranDtlCommand == null) {
                    if (_TelbAcctVer == 1) {
                        _ShowChipTranDtlCommand = new RelayCommand<GetCustomerTelbResult>((param) => ShowChipTranDtlData(param));
                    } else {
                        _ShowChipTranDtlCommand = new RelayCommand<GetCustomerTelbV2Result>((param) => ShowChipTranDtlDataV2(param));
                    }
                }
                return _ShowChipTranDtlCommand;
            }
        }

        private ICommand _OneTimeCommand;
        public ICommand OneTimeCommand {
            get {
                if (_OneTimeCommand == null) {
                    _OneTimeCommand = new RelayCommand<GetCustomerTelbResult>(OnOneTimeCommand);
                }
                return _OneTimeCommand;
            }
        }

        private ICommand _SCMv3TelbCageBuyChipCommand;
        public ICommand SCMv3TelbCageBuyChipCommand {
            get {
                if (_SCMv3TelbCageBuyChipCommand == null) {
                    _SCMv3TelbCageBuyChipCommand = new RelayCommand<GetCustomerTelbResult>(OnSCMv3TelbCageBuyChipCommand);
                }
                return _SCMv3TelbCageBuyChipCommand;
            }
        }

        private ICommand _CapitalDepositCommand;
        public ICommand CapitalDepositCommand {
            get {
                if (_CapitalDepositCommand == null) {
                    _CapitalDepositCommand = new RelayCommand<GetCustomerTelbResult>(OnCapitalDepositCommand);
                }
                return _CapitalDepositCommand;
            }
        }

        private ICommand _CapitalDeposit_BPlayCommand;
        public ICommand CapitalDeposit_BPlayCommand {
            get {
                if (_CapitalDeposit_BPlayCommand == null) {
                    _CapitalDeposit_BPlayCommand = new RelayCommand<GetCustomerTelbResult>(OnCapitalDeposit_BPlayCommand);
                }
                return _CapitalDeposit_BPlayCommand;
            }
        }
        #endregion

        #region public function
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.CUSTOMERTELBLST;
            ModuleTitle = Lang.typeCUSTOMERTELBLST_Core;
            TitleName = Lang.typeCUSTOMERTELBLST_Core;
            _TelbAcctVer = 1;
            base.Set_ViewModel();
        }

        public override void Preload() {
            IsEastBetNewFlow = SysInfo.GetLoginInfoSysParam("IS_EASYBET_V2", "");
            HideColumns = IsEastBetNewFlow == "Y" ? "3" : "";

            string IsEnableSCMv3= SysInfo.GetLoginInfoSysParam("IS_ENABLE_SCMV3", "");
            if (IsEnableSCMv3 == "Y") {
                HideColumns = string.IsNullOrEmpty(HideColumns) ? "1" : ("1," + HideColumns);
            }
            //if (ParamIn != null && ParamIn.bRt != null) {
            if (ParamIn != null) {
                switch (ParamIn.bFunctionCd) {
                    case "CUSTOMERTELBLST":
                        FunctionCd = ViewModelCode.CUSTOMERTELBLST;
                        TitleName = Lang.typeCUSTOMERTELBLST_Core;
                        this.TitleName = Lang.typeCUSTOMERTELBLST_Core;
                        _TelbAcctVer = 1;
                        ShowV1 = Visibility.Visible;
                        ShowV2 = Visibility.Collapsed;
                        break;
                    case "CUSTOMERTELBLSTV2":
                        FunctionCd = ViewModelCode.CUSTOMERTELBLSTV2;
                        TitleName = Lang.typeCUSTOMERTELBLSTV2_Core;
                        this.TitleName = Lang.typeCUSTOMERTELBLSTV2_Core;
                        _TelbAcctVer = 2;
                        ShowV1 = Visibility.Collapsed;
                        ShowV2 = Visibility.Visible;
                        break;
                }

                //Run_Base_Command(CommandLst.SearchCommand);

            }
            //LoadData();
            base.Preload();
        }

        public override void Run_AddCommand() {
            ModelBase _param = new EditRemittanceTranMessage() { RowId = -1, bActionType = ActionType.INSERT, pActionType = 'I', bFunctionCd = FunctionCd };
            CreatePageCustomerTelbDtl(_param);
            base.Run_AddCommand();
        }

        public override bool Before_SearchCommand() {
            SearchStr = _spvm.GetSearchStr();
            __PageAgentCodeIn = _spvm.UcAgentCodeVM.wAgentCodeIn;

            if (string.IsNullOrEmpty(_spvm.UcAgentCodeVM.wAgentCodeIn) && string.IsNullOrEmpty(_spvm.wText1.Trim()) && string.IsNullOrEmpty(_spvm.wText2.Trim()) && string.IsNullOrEmpty(_spvm.wText3.Trim())) {
                ShowMessage(DialogType.Information, Lang.global_msgMissSearchData);
                return false;
            }

            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            //LoadData();
            SearchStr_Org = _spvm.GetSearchStr();
            _UcPagerVM.PageNum = 1;
            _UcPagerVMV2.PageNum = 1;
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
                IsBusy = true;
                if (_CustomerTelebetBuyChipLogResult != null) {
                    CustomerTelebetBuyChipLogResult.Clear();
                }

                SelectedCustomerTelbResult = null;
                GetCustomerTelbRt pRt = new GetCustomerTelbRt();
                pRt.pAgentCodeIn = _spvm.UcAgentCodeVM.wAgentCodeIn;
                pRt.pStatus = string.IsNullOrEmpty(_spvm.UcList1VM.SelectedItem.Key) ? ' ' : _spvm.UcList1VM.SelectedItem.Key.First();
                pRt.pCustCName = _spvm.wText1.Trim();
                pRt.pTelbCustomerID = _spvm.wText2.Trim();
                pRt.pTelbSMS = _spvm.wText3.Trim();
                pRt.pUserLineGrp = LoginInfo.wLineGrp;
                pRt.bPageNum = UcPagerVM.PageNum;
                pRt.bPageSize = UcPagerVM.PageSize;

                GetCustomerTelbRp _rp = new GetCustomerTelbRp();
                _rp = await _repository.GetCustomerTelb(pRt);

                if (_rp.wRecordCount > 0 && _rp.msg == "OK") {
                    CustomerTelbResult = new ObservableCollection<GetCustomerTelbResult>(_rp.wLst);
                    if (IsEastBetNewFlow == "Y") {
                        foreach (GetCustomerTelbResult data in CustomerTelbResult) {
                            data.wSysStage_BPlay = "999";
                        }
                    }
                    _UcPagerVM.RecordCount = CustomerTelbResult.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                    if (_spvm != null) {
                        _spvm.ShowShortSearchPanel();
                    }
                } else {
                    _UcPagerVM.RecordCount = 0;
                    if (CustomerTelbResult != null) {
                        CustomerTelbResult.Clear();
                    }
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }

            } catch (Exception ex) {
                throw ex;
            } finally {
                IsBusy = false;
            }
        }

        private async void LoadDataV2() {

            try {
                IsBusy2 = true;
                if (_CustomerTelebetBuyChipLogResult != null) {
                    CustomerTelebetBuyChipLogResult.Clear();
                }


                SelectedCustomerTelbV2Result = null;
                GetCustomerTelbV2Rt pRt = new GetCustomerTelbV2Rt();
                pRt.pAgentCodeIn = _spvm.UcAgentCodeVM.wAgentCodeIn;
                pRt.pStatus = string.IsNullOrEmpty(_spvm.UcList1VM.SelectedItem.Key) ? ' ' : _spvm.UcList1VM.SelectedItem.Key.First();
                pRt.pCustCName = _spvm.wText1.Trim();
                pRt.pTelbCustomerID = _spvm.wText2.Trim();
                pRt.pTelbSMS = _spvm.wText3.Trim();
                pRt.pUserLineGrp = LoginInfo.wLineGrp;
                pRt.bPageNum = UcPagerVMV2.PageNum;
                pRt.bPageSize = UcPagerVMV2.PageSize;
                pRt.pTelbAcctVer = _TelbAcctVer;

                GetCustomerTelbV2Rp _rp = new GetCustomerTelbV2Rp();
                _rp = await _repository.GetCustomerTelbV2(pRt);

                if (_rp.wRecordCount > 0 && _rp.msg == "OK") {
                    CustomerTelbV2Result = new ObservableCollection<GetCustomerTelbV2Result>(_rp.wLst);
                    _UcPagerVMV2.RecordCount = CustomerTelbV2Result.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                    if (_spvm != null) {
                        _spvm.ShowShortSearchPanel();
                    }
                } else {
                    _UcPagerVMV2.RecordCount = 0;
                    if (CustomerTelbV2Result != null) {
                        CustomerTelbV2Result.Clear();
                    }
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }

            } catch (Exception ex) {
                throw ex;
            } finally {
                IsBusy2 = false;
            }
        }

        private async void LoadDtlData(GetCustomerTelbResult pData) {
            try {
                if (pData != null) {

                    SelectedCustomerTelbResult = pData;
                    IsDtlBusy = true;
                    GetByRowIdRt pRt = new GetByRowIdRt();
                    pRt.RowID = pData.RowID;

                    LoadCustomerTelebetBuyChipLog(pRt);
                    LoadCustomerTelebetCredit(pData.RowID);
                }
            } catch (Exception ex) {
                throw ex;
            } finally {
                IsDtlBusy = false;
            }
        }

        //private async void LoadDtlDataV2(GetCustomerTelbV2Result pData) {
        //    try {
        //        if (pData != null) {

        //            SelectedCustomerTelbV2Result = pData;
        //            IsDtlBusy = true;
        //            GetByRowIdRt pRt = new GetByRowIdRt();
        //            pRt.RowID = pData.RowID;

        //            LoadCustomerTelebetBuyChipLog(pRt);

        //        }
        //    } catch (Exception ex) {
        //        throw ex;
        //    } finally {
        //        IsDtlBusy = false;
        //    }
        //}

        private async void LoadCustomerTelebetBuyChipLog(GetByRowIdRt pRt) {

            GetCustomerTelebetBuyChipLogRp _rp = new GetCustomerTelebetBuyChipLogRp();
            _rp = await _repository.GetCustomerTelebetBuyChipLog(pRt);
            CustomerTelebetBuyChipLogResult = new ObservableCollection<GetCustomerTelebetBuyChipLogResult>(_rp.wLst);

        }

        private async void LoadCustomerTelebetCredit(long pCustomerRid) {
            GetCustomerTelbInfoRt _rt = new GetCustomerTelbInfoRt();
            _rt.pCustomerRid = pCustomerRid;

            GetCustomerTelbInfoRp _rp = new GetCustomerTelbInfoRp();
            _rp = await _repository.GetCustomerTelbInfo(_rt);
            if (_rp.wLst.Any()) {
                wTotAmountPoint = _rp.wLst.Select(s => s.wAmountPoint).FirstOrDefault();
                wTelbCreditAvaliable = _rp.wLst.Select(s => s.wTelbCreditAvaliable).FirstOrDefault() ?? 0;
                wCustChipTranTypeTB = _rp.wLst.Select(s => s.wTelBChip).FirstOrDefault();
            }
        }

        void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (_TelbAcctVer == 1) {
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
        }

        void _UcPagerVMV2_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (_TelbAcctVer == 2) {
                switch (e.PropertyName) {
                    case "PageNum":
                    case "PageSize":
                        if (SearchStr_Org != _spvm.GetSearchStr()) {
                            Run_Base_Command(CommandLst.SearchCommand);
                        } else {
                            LoadDataV2();
                        }
                        break;
                }
            }
        }

        private void SetInitSearchPanel() {
            _spvm.UcList1VM.SelectedItem.Key = "";
        }

        private void OnEditCommand(GetCustomerTelbResult pData) {
            Check_ActionCodeProcess("EDIT", new EditRemittanceTranMessage() { RowId = pData.RowID, bActionType = ActionType.EDIT, pActionType = 'U', bFunctionCd = "CUSTOMERTELBLST" });
        }

        //private void OnEditCommandV2(GetCustomerTelbV2Result pData) {
        //    Check_ActionCodeProcess("EDIT", new EditRemittanceTranMessage() { RowId = pData.RowID, bActionType = ActionType.EDIT, pActionType = 'U', bFunctionCd = "CUSTOMERTELBLSTV2" });
        //}

        private void OnOneTimeCommand(GetCustomerTelbResult pData) {
            IsShowTelbOneTimeDtl = true;
            Check_ActionCodeProcess("EDIT", new EditRemittanceTranMessage() { RowId = pData.RowID, bData = pData, bActionType = ActionType.EDIT, pActionType = 'U' });
        }

        private void OnSCMv3TelbCageBuyChipCommand(GetCustomerTelbResult pData) {
            IsSCMv3TelbCageBuyChip = true;
            Check_ActionCodeProcess("EDIT", new EditRemittanceTranMessage() { RowId = pData.RowID, bData = pData, bActionType = ActionType.EDIT, pActionType = 'U' });
        }

        private void OnCapitalDepositCommand(GetCustomerTelbResult pData) {
            IsShowCapitalDeposit = true;
            Check_ActionCodeProcess("EDIT", new EditRemittanceTranMessage() { RowId = pData.RowID, bData = pData, bActionType = ActionType.EDIT, pActionType = 'U' });
        }

        private void OnCapitalDeposit_BPlayCommand(GetCustomerTelbResult pData) {
            IsShowCapitalDeposit_BPlay = true;
            Check_ActionCodeProcess("EDIT", new EditRemittanceTranMessage() { RowId = pData.RowID, bData = pData, bActionType = ActionType.EDIT, pActionType = 'U' });
        }

        private void ShowChipTranDtlData(GetCustomerTelbResult pData) {
            IsShowChipTranDtl = true;
            Check_ActionCodeProcess("EDIT", new EditRemittanceTranMessage() { RowId = pData.RowID, bData = pData, bActionType = ActionType.EDIT, pActionType = 'U' });
        }

        private void ShowChipTranDtlDataV2(GetCustomerTelbV2Result pData) {
            IsShowChipTranDtl = true;
            Check_ActionCodeProcess("EDIT", new EditRemittanceTranMessage() { RowId = pData.RowID, bData = pData, bActionType = ActionType.EDIT, pActionType = 'U' });
        }

        private async void SetProcessTelebetTranCommand(GetCustomerTelbV2Result pData) {


            //if ((pData.wSysStage == '2' || pData.wSysStage == '3') && pData.wTelbStatus == 'O') {
            //    GetTelebetTranInfoRp _rp = await _repository.GetTelebetTranInfo(
            //            new GetTelebetTranInfoRt() {
            //                pCustomerRID = pData.RowID,
            //                pCompNo = pData.wCompNo,
            //                pCageCodeIn = pData.wCageCodeIn
            //            });

            //    //foreach (var item in _rp.wLst) {
            //    //    GetTelebetTranInfo.wUpdBy  = 

            //    //    GetTelebetTranInfoList.Add(item);
            //    //}

            //    SetProcessTelebetTranRp _setRp = await _repository.SetProcessTelebetTran(GetTelebetTranInfoList, 'E');

            //}



        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            // Core View
            if (IsShowChipTranDtl) {
                CreatePageCustChipTranDtl(pParam);
                IsShowChipTranDtl = false;
            } else if (IsShowTelbOneTimeDtl) {
                CreatePageTelbOneTime(pParam);
                IsShowTelbOneTimeDtl = false;
            }
            if (IsSCMv3TelbCageBuyChip) {
                CreatePageSCMv3TelbCageBuyChip(pParam);
                IsSCMv3TelbCageBuyChip = false;
            } else if (IsShowCapitalDeposit) {
                CreateFlowPopup(
                    typeof(TelbEmptyPageView).Module.Name,
                    typeof(TelbEmptyPageView).FullName,
                    ViewModelCode.TELBEMPTYPAGE,
                    new FlowModel() {
                        bFlowCd = IsEastBetNewFlow == "Y" ? "EasyBet" : "Telebet_V2",
                        bCompNo = LoginInfo.wCompNo,
                        bCageCodeIn = LoginInfo.wCageCodeIn,
                        pCustomerRid = ((GetCustomerTelbResult)pParam.bData).RowID,
                        pTelebetTranDtlRowID = ((GetCustomerTelbResult)pParam.bData).wTelebetTranDtlRid,
                        pSessionID = ((GetCustomerTelbResult)pParam.bData).wSessionID,
                        bActionType = ActionType.NONE
                    },
                    new Model.TelebetModel() { }, ActionType.INSERT
                );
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
                        pCustomerRid = ((GetCustomerTelbResult)pParam.bData).RowID,
                        pTelebetTranDtlRowID = ((GetCustomerTelbResult)pParam.bData).wTelebetTranDtlRid,
                        pSessionID = ((GetCustomerTelbResult)pParam.bData).wSessionID,
                        bActionType = ActionType.NONE
                    },
                    new Model.TelebetModel() { }, ActionType.INSERT
                );

                IsShowCapitalDeposit_BPlay = false;
            } else {
                CreatePageCustomerTelbDtl(pParam);
            }
        }


        private void CreatePageCustomerTelbDtl(ModelBase pParam) {

            CreatePage(typeof(CustomerTelbDtlView).Module.Name, typeof(CustomerTelbDtlView).FullName, ViewModelCode.CUSTOMERTELBDTL, pParam, pParam.bActionType);

        }

        private void CreatePageCustChipTranDtl(ModelBase pParam) {
            CreatePopup(typeof(CustChipTranDtlView), "", new ModelBase() {
                bRowID = ((GetCustomerTelbResult)pParam.bData).RowID,
                bData = pParam.bData,
                bFunctionCd = ViewModelCode.CUSTCHIPTRANDTL,
            }, true, ActionType.EDIT);
            //CreatePage(typeof(CustChipTranDtlView).Module.Name, typeof(CustChipTranDtlView).FullName, ViewModelCode.CUSTCHIPTRANDTL, pParam, pParam.bActionType);

        }

        private void CreatePageTelbOneTime(ModelBase pParam) {
            CreatePopup(typeof(TelbOneTimeView), "", new ModelBase() {
                bRowID = ((GetCustomerTelbResult)pParam.bData).RowID,
                bData = pParam.bData,
                bFunctionCd = ViewModelCode.TELBONETIME,
            }, true, ActionType.EDIT);
            //CreatePage(typeof(CustChipTranDtlView).Module.Name, typeof(CustChipTranDtlView).FullName, ViewModelCode.CUSTCHIPTRANDTL, pParam, pParam.bActionType);

        }

        private void CreatePageSCMv3TelbCageBuyChip(ModelBase pParam) {
            CreatePopup(typeof(PopupSCMv3TelbCageBuyChipView), "", new ModelBase() {
                bRowID = ((GetCustomerTelbResult)pParam.bData).RowID,
                bData = pParam.bData,
                bFunctionCd = ViewModelCode.POPUPSCMV3TELBCAGEBUYCHIP,
            }, true, ActionType.EDIT);

        }

        //private void CreateCapitalDeposit(ModelBase pParam) {
        //    CreatePopup(typeof(CapitalDepositView), "", new ModelBase() {
        //        bRowID = ((GetCustomerTelbV2Result)pParam.bData).RowID,
        //        bData = pParam.bData,
        //        bFunctionCd = ViewModelCode.CAPITALDEPOSIT,
        //    }, true, ActionType.EDIT);
        //    //CreatePage(typeof(CustChipTranDtlView).Module.Name, typeof(CustChipTranDtlView).FullName, ViewModelCode.CUSTCHIPTRANDTL, pParam, pParam.bActionType);

        //}

        private void RefreshData() {
            if (SelectedCustomerTelbResult != null) {
                LoadDtlData(SelectedCustomerTelbResult);
            }

            //if (SelectedCustomerTelbV2Result != null) {
            //    LoadDtlDataV2(SelectedCustomerTelbV2Result);
            //}
        }

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            Run_Base_Command(CommandLst.SearchCommand);
        }
        #endregion
    }


}
