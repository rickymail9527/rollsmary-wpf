using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Operate.OperateDbService;
using RollsMary.Operate.Service;
using RollsMary.Operate.View;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;
using System.Windows.Input;

namespace RollsMary.Operate.ViewModel {
    /// <summary>
    /// 營運管理
    /// </summary>
    public class OperateTranLstViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<OperateTranLstViewModel>(TypeKey);
        }

        #region private properties
        private OperateDbRepository __repositoryDb;
        #endregion

        #region Constructor
        public OperateTranLstViewModel() {
            __repositoryDb = new OperateDbRepository();
            ShowCustCNameColumnCommand = new RelayCommand(OnShowCustCNameColumnCommand);
        }
        #endregion

        #region override

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.OPERATETRANLST;
            ModuleTitle = Lang.typeOPERATETRANLST_Core;
            SetDtlTitleName(Lang.typeOPERATETRANLST_Core);
            base.Set_ViewModel();
        }

        public override void Preload() {
            Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();

        }

        public override void Run_ResetCommand() {
            InitControl();
            Run_Base_Command(CommandLst.SearchCommand);
            base.Run_ResetCommand();
        }

        public override void Run_AddCommand() {
            ModelBase _param = new ModelBase() { bRowID = -1, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.OPERATETRANDTL };
            CreatePage(typeof(OperateTranDtlView).Module.Name, typeof(OperateTranDtlView).FullName, ViewModelCode.OPERATETRANDTL, new ModelBase() { bRowID = -1 }, ActionType.INSERT);
            base.Run_AddCommand();
        }

        public override bool Before_SearchCommand() {
            SearchStr = _spvm.GetSearchStr();

            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            SearchStr_Org = _spvm.GetSearchStr();
            UcPagerVM.PageNum = 1;
            base.Run_SearchCommand();
        }

        public override void Run_SMSCommand() {
            OpenSmsDemo();
            base.Run_SMSCommand();
        }

        #endregion

        #region getter and setter
        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();
                    //戶口
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.AgentCode,
                        pSeq = 1,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel
                    });
                    //來貨人
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.AgentCode2,
                        pSeq = 2,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pAgentCode_Text = Lang.wIntroducer
                    });
                    //日期
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.DateTimePeriod,
                        pDatePeriod_txtDatePeriod = Lang.wDate,
                        pVisibility = true,
                        pSeq = 3,
                        pParentPanel = ParentPanel.NormalPanel
                    });
                    //交易編號
                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.Text1,
                        pSeq = 4,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pText_Text = Lang.wTranNo
                    });

                    //別名 搜尋   Task #37422 別名 搜尋
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Text2, pSeq = 5, pText_Text = Lang.wNickName, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });

                    //結算日期
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.Date,
                        pSeq = 6,
                        pVisibility = true,
                        pDateIsShowDate = true,
                        pDate_DateText = Lang.txtFromDate,
                        pParentPanel = ParentPanel.NormalPanel
                    });

                    //運營狀態
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.UcList2,
                        pVisibility = true,
                        pSeq = 7,
                        pUcList_ItemList = Share.Global.OptionLst.OperateStatusLst.OptionsAll,
                        pUcList_ItemListName = Lang.wStatusOperate,
                        pUcList_ShowType = UcListShowType.ComboBox,
                        pParentPanel = ParentPanel.NormalPanel
                    });

                    //場面狀態
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.UcList3,
                        pVisibility = true,
                        pSeq = 8,
                        pUcList_ItemList = Share.Global.OptionLst.PlaceStatusLst.OptionsAll,
                        pUcList_ItemListName = Lang.wStatusPlace,
                        pUcList_ShowType = UcListShowType.ComboBox,
                        pParentPanel = ParentPanel.NormalPanel
                    });


                    InitControl();
                }
                return _spvm;
            }
        }

        private ObservableCollection<GetOperateTranLstResult> _OperateTranLst;
        public ObservableCollection<GetOperateTranLstResult> OperateTranLst {
            get { return _OperateTranLst; }
            set { Set(() => OperateTranLst, ref _OperateTranLst, value); }
        }

        private GetOperateTranLstResult _OperateTranSltItem;
        public GetOperateTranLstResult OperateTranSltItem {
            get { return _OperateTranSltItem; }
            set {
                Set(() => OperateTranSltItem, ref _OperateTranSltItem, value);
                if (value != null) {
                    OnOperateTranSelectChanged(value);
                }
            }
        }

        private ObservableCollection<GetOperateTranCompLstResult> _OperateTranCompLst;
        public ObservableCollection<GetOperateTranCompLstResult> OperateTranCompLst {
            get { return _OperateTranCompLst; }
            set { Set(() => OperateTranCompLst, ref _OperateTranCompLst, value); }
        }

        private RollsMary.Base.ViewModel.UserControls.UcPagerViewModel _UcPagerVM;
        public RollsMary.Base.ViewModel.UserControls.UcPagerViewModel UcPagerVM {
            get {
                if (_UcPagerVM == null) {
                    _UcPagerVM = new Base.ViewModel.UserControls.UcPagerViewModel();
                    _UcPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;
                }
                return _UcPagerVM;
            }
        }

        private string _custCurrency;
        public string CustCurrency { get { return _custCurrency; } set { Set(() => CustCurrency, ref _custCurrency, value); } }

        private decimal _custFxRat;
        public decimal CustFxRat { get { return _custFxRat; } set { Set(() => CustFxRat, ref _custFxRat, value); } }

        private string _capitalCurrCode;
        public string CapitalCurrCode { get { return _capitalCurrCode; } set { Set(() => CapitalCurrCode, ref _capitalCurrCode, value); } }

        private decimal _capitalFxRate;
        public decimal CapitalFxRate { get { return _capitalFxRate; } set { Set(() => CapitalFxRate, ref _capitalFxRate, value); } }

        private decimal _ttlCapital;
        public decimal TtlCapital { get { return _ttlCapital; } set { Set(() => TtlCapital, ref _ttlCapital, value); } }

        private decimal _totalGameRolling;
        public decimal TotalGameRolling { get { return _totalGameRolling; } set { Set(() => TotalGameRolling, ref _totalGameRolling, value); } }

        private decimal _ttlWinLoss;
        public decimal TtlWinLoss { get { return _ttlWinLoss; } set { Set(() => TtlWinLoss, ref _ttlWinLoss, value); } }

        private decimal _agentCommRate;
        public decimal AgentCommRate { get { return _agentCommRate; } set { Set(() => AgentCommRate, ref _agentCommRate, value); } }

        private string _outsideRefNo;
        public string OutsideRefNo { get { return _outsideRefNo; } set { Set(() => OutsideRefNo, ref _outsideRefNo, value); } }

        private Visibility _visOutsideRefNo = Visibility.Collapsed;
        public Visibility VisOutsideRefNo { get { return _visOutsideRefNo; } set { Set(() => VisOutsideRefNo, ref _visOutsideRefNo, value); } }

        private int _totalGameCount;
        public int TotalGameCount { get { return _totalGameCount; } set { Set(() => TotalGameCount, ref _totalGameCount, value); } }
        #endregion

        #region ICommand
        private ICommand _EditGrid;
        public ICommand EditGrid {
            get {
                if (_EditGrid == null) {
                    _EditGrid = new RelayCommand<GetOperateTranLstResult>(OnEditGrid);
                }
                return _EditGrid;
            }
        }

        private ICommand _ContinueCommand;
        public ICommand ContinueCommand {
            get {
                if (_ContinueCommand == null) {
                    _ContinueCommand = new RelayCommand<object>((param) => ContinueData((GetOperateTranLstResult)param));
                }
                return _ContinueCommand;
            }
        }

        private ICommand __GameStartSMSCommand;
        public ICommand GameStartSMSCommand {
            get {
                // Operate Status 
                // 1 設定中, 2 要求開場, 
                // 3 要求修改, 4 要求取消, 5 要求加彩, 6 要求離場
                // 9 已取消, 10 已離場, 11 己結算
                if (__GameStartSMSCommand == null) {
                    __GameStartSMSCommand = new RelayCommand<object>((param) => OnOpSMSCommand((GetOperateTranLstResult)param, "2"));
                }
                return __GameStartSMSCommand;
            }

        }

        private ICommand __GameAddCapitalSMSCommand;
        public ICommand GameAddCapitalSMSCommand {
            get {
                if (__GameAddCapitalSMSCommand == null) {
                    __GameAddCapitalSMSCommand = new RelayCommand<object>((param) => OnOpSMSCommand((GetOperateTranLstResult)param, "5"));
                }
                return __GameAddCapitalSMSCommand;
            }
        }

        private ICommand __GameExitSMSCommand;
        public ICommand GameExitSMSCommand {
            get {
                if (__GameExitSMSCommand == null) {
                    __GameExitSMSCommand = new RelayCommand<object>((param) => OnOpSMSCommand((GetOperateTranLstResult)param, "10"));
                }
                return __GameExitSMSCommand;
            }
        }

        private ICommand __GameSettleSMSCommand;
        public ICommand GameSettleSMSCommand {
            get {
                if (__GameSettleSMSCommand == null) {
                    __GameSettleSMSCommand = new RelayCommand<object>((param) => OnOpSMSCommand((GetOperateTranLstResult)param, "11"));
                }
                return __GameSettleSMSCommand;
            }
        }

        public RelayCommand ShowCustCNameColumnCommand { get; private set; }

        private bool __VisCustCNameColumn = false;

        public bool VisCustCNameColumn {
            get { return __VisCustCNameColumn; }
            set { Set(() => VisCustCNameColumn, ref __VisCustCNameColumn, value); }
        }


        #endregion

        #region public function

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            if (pActionType == "SEARCH_SECRET" && pFunctionCd == ViewModelCode.OPERATETRANLST) {
                if (pParam.bType == "ShowCustCNameColumn") {
                    VisCustCNameColumn = true;
                    return;
                }
            }
        }


        #endregion

        #region private function
        private void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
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
        private void OnOperateTranSelectChanged(GetOperateTranLstResult pRecord) {
            if (pRecord != null) {
                CustCurrency = pRecord.wLastSeqCustCurrencyCName;
                CustFxRat = (pRecord.wLastSeqCustFxRate ?? 0);
                CapitalCurrCode = pRecord.wLastSeqCapitalCurrencyCName;
                CapitalFxRate = (pRecord.wLastSeqCapitalFxRate ?? 0);
                TtlCapital = Utils.GetValueByBase(pRecord.wLastSeqCapital);
                TotalGameRolling = Utils.GetValueByBase(pRecord.wTotalCurRolling);
                TtlWinLoss = Utils.GetValueByBase(pRecord.wTotalCurWinLoss);
                AgentCommRate = (pRecord.wLastSeqCommRate ?? 0);
                if (!string.IsNullOrEmpty(pRecord.wRefNoOutside)) {
                    VisOutsideRefNo = Visibility.Visible;
                    OutsideRefNo = pRecord.wRefNoOutside.ToString();
                } else {
                    VisOutsideRefNo = Visibility.Collapsed;
                }

                LoadOpTranComp(pRecord.wOperateTranRID, pRecord.RowID, pRecord.wSectionNo ?? 0);
                LoadOpTranCount(pRecord.wHRowID);
            }

        }
        private void InitControl() {
            _spvm.UcAgentCodeVM.Reset();
            _spvm.UcAgentCodeVM2.Reset();
            _spvm.UcDateTimePeriodVM.Reset();
            _spvm.wText1 = "";
            _spvm.wText2 = "";
            _spvm.UcDateVM.wDate = null;
            _spvm.UcList2VM.SelectedItem = _spvm.UcList2VM.ItemList == null ? null : _spvm.UcList2VM.ItemList.Where(s => s.Key == "All").FirstOrDefault();
            _spvm.UcList3VM.SelectedItem = _spvm.UcList3VM.ItemList == null ? null : _spvm.UcList3VM.ItemList.Where(s => s.Key == "All").FirstOrDefault();
        }
        private async void LoadData() {
            IsBusy = true;
            try {
                var rt = new GetOperateTranLstRt() {
                    pAgentCodeIn = _spvm.UcAgentCodeVM.wAgentCodeIn,
                    pIntroducer = _spvm.UcAgentCodeVM2.wAgentCodeIn,
                    pRefNo = _spvm.wText1.Trim(),
                    pNickName = _spvm.wText2.Trim(),
                    pEndDate = _spvm.UcDateVM.wDate,
                    pStatusOperate = _spvm.UcList2VM.SelectedValue == "All" ? "" : _spvm.UcList2VM.SelectedValue,
                    pStatusPlace = _spvm.UcList3VM.SelectedValue == "All" ? "" : _spvm.UcList3VM.SelectedValue,
                    pFromDateTime = _spvm.UcDateTimePeriodVM.wFmDate,
                    pToDateTime = _spvm.UcDateTimePeriodVM.wToDate,
                    bPageNum = _UcPagerVM.PageNum,
                    bPageSize = _UcPagerVM.PageSize,
                    bSort = _UcPagerVM.SortParam
                };

                var rp = await __repositoryDb.GetOperateTranLst(rt);

                if (rp.msg != "OK") {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + rp.msg);
                    //return;
                } else {
                    if (rp.wRecordCount > 0) {
                        OperateTranLst = new ObservableCollection<GetOperateTranLstResult>(rp.wLst);
                        OperateTranSltItem = OperateTranLst.First();
                        UcPagerVM.RecordCount = rp.wLst.Select(p => p.wCnt).FirstOrDefault() ?? 0;
                        if (_spvm != null) {
                            _spvm.ShowShortSearchPanel();
                        }
                    } else {
                        UcPagerVM.RecordCount = 0;
                        if (OperateTranLst != null) {
                            OperateTranLst.Clear();
                        }
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                }
            } finally {
                IsBusy = false;
            }
        }
        private async void LoadOpTranComp(long pOperateTranRID, long pOperateTranDtlRID, int pSectionNo) {
            var rt = new GetOperateTranCompLstRt() { pOperateTranRID = pOperateTranRID, pOperateTranDtlRID = pOperateTranDtlRID, pSectionNo = pSectionNo, bSort = string.Empty };
            var rp = await __repositoryDb.GetOperateTranCompLst(rt);

            if (rp.msg != "OK") {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + rp.msg);
                return;
            } else {
                if (rp.wRecordCount > 0) {
                    OperateTranCompLst = new ObservableCollection<GetOperateTranCompLstResult>(rp.wLst);
                } else {
                    if (OperateTranCompLst != null) {
                        OperateTranCompLst.Clear();
                    }
                }
            }
        }
        private async void LoadOpTranCount(long pHRowID) {
            var rt = new GetOperateTranCountRt() { pHRowID = pHRowID };
            var rp = await __repositoryDb.GetOperateTranCount(rt);
            if (rp.msg != "OK") {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + rp.msg);
                return;
            } else {
                TotalGameCount = rp.wCount;
            }
        }
        private void OnEditGrid(GetOperateTranLstResult pRecord) {
            CreatePage(typeof(OperateTranDtlView).Module.Name, typeof(OperateTranDtlView).FullName, ViewModelCode.OPERATETRANDTL, new ModelBase() { bRowID = pRecord.RowID, bData = pRecord, bRefNo = pRecord.wRefNo }, ActionType.EDIT);
        }
        private void ContinueData(GetOperateTranLstResult pRecord) {
            CreatePage(typeof(OperateTranDtlView).Module.Name, typeof(OperateTranDtlView).FullName, ViewModelCode.OPERATETRANDTL, new ModelBase { bRowID = pRecord.RowID, bData = pRecord, bRefNo = pRecord.wRefNo }, ActionType.CONTINUE);
        }
        private void OnOpSMSCommand(GetOperateTranLstResult pRecord, string pOpSmsStatus) {
            SendSMS(new List<GetOperateTranLstResult>() { pRecord }, pOpSmsStatus);

        }
        private void SendSMS(List<GetOperateTranLstResult> pResult, string pStatusOperate) {
            // Operate Status 
            // 1 設定中, 2 要求開場, 
            // 3 要求修改, 4 要求取消, 5 要求加彩, 6 要求離場
            // 9 已取消, 10 已離場, 11 己結算

            string _smsType = "";

            switch (pStatusOperate) {
                case "2":
                    //if (StatusForeign != prevStatusForeign) {
                    //    if (PageActionType == ActionType.CONTINUE) {
                    //        _smsType = SMSTemplateType.SMS_OPERATE_OPENCONT;
                    //    } else {
                    _smsType = SMSTemplateType.SMS_OPERATE_RM_OPEN;
                    //   // }
                    //} else {
                    //    return;
                    //}
                    break;

                case "5":
                    _smsType = SMSTemplateType.SMS_OPERATE_RM_ADDCAPITAL;
                    break;

                case "6":
                    if (PageActionType == ActionType.CONTINUE) {
                        _smsType = SMSTemplateType.SMS_OPERATE_RM_CLOSECONT;
                    } else {
                        _smsType = SMSTemplateType.SMS_OPERATE_RM_CLOSE;
                    }
                    break;
                case "11":
                    _smsType = SMSTemplateType.SMS_OPERATE_RM_SETTLE_CU;
                    break;
            }

            if (!string.IsNullOrEmpty(_smsType)) {
                List<Share.Models.SMS.SetSMSModel> smsModelList = new List<Share.Models.SMS.SetSMSModel>();

                foreach (GetOperateTranLstResult _tmp in pResult) {
                    Share.Models.SMS.SetSMSModel _smsModel = new Share.Models.SMS.SetSMSModel();
                    _smsModel.wAgentCodeIn = _tmp.wAgentCodeIn;
                    _smsModel.SMSType = _smsType;
                    _smsModel.MainCompNo = _tmp.wCompNo;
                    _smsModel.ActionType = 'I';
                    _smsModel.RowID = _tmp.RowID;
                    _smsModel.pUpdBy = base.UpdateUserRid ?? 0;
                    smsModelList.Add(_smsModel);
                }
                SendSMSOperateDb(smsModelList, true);
            }
        }
        private void OpenSmsDemo() {
            CreatePage(typeof(View.Popup.PopupOpSmsDemoView).Module.Name, typeof(View.Popup.PopupOpSmsDemoView).FullName, ViewModelCode.POPUPOPSMSDEMO, new ModelBase(), ActionType.EDIT);
        }

        private void OnShowCustCNameColumnCommand() {

            if (!VisCustCNameColumn) {

                SearchStr = "場面 - 場面管理 - 轉碼卡中文姓名";
                Check_ActionCodeProcess("SEARCH_SECRET", new ModelBase { bFunctionCd = ViewModelCode.OPERATETRANLST, bType = "ShowCustCNameColumn" }, ViewModelCode.OPERATETRANLST);

                SearchStr = "";

            }
        }






        #endregion
    }
}
