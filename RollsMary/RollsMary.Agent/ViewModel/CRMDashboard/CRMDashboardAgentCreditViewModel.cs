using GalaSoft.MvvmLight.Command;
using RollsMary.Agent.AgentService;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Base.ViewModel.UserControls.Chart;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Models;
using RollsMary.Share.Models.Chart;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.Agent.ViewModel.CRMDashboard {
    public class CRMDashboardAgentCreditViewModel : RollsMary.Agent.ViewModel.UserControls.UcPopUpControlViewModel {

        public override void Cleanup() {
            if (__UcAgentLabelMDViewModel != null) {
                __UcAgentLabelMDViewModel.Cleanup();
            }
            if (__AgentCreditTranList_UcPagerVM != null) {
                __UcAgentLabelMDViewModel.PropertyChanged -= UcPagerVM_PropertyChanged;
                __UcAgentLabelMDViewModel.Cleanup();
            }

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<CRMDashboardAgentCreditViewModel>(TypeKey);
        }

        private Service.IAgentRepository __repository;

        public CRMDashboardAgentCreditViewModel(Service.IAgentRepository rp) {
            __repository = rp;
            ShowDtl_Command = new RelayCommand<object>((param) => Show_Detail(param as string));
            ShowCreditFilterCommand = new RelayCommand(ShowCreditFilter);
            SearchCreditCommand = new RelayCommand(OnSearchCreditCommand);
            ShowIOUTraceFilterCommand = new RelayCommand(ShowIOUTraceFilter);
            SearchIOUTraceCommand = new RelayCommand(OnSearchIOUTraceCommand);
            SearchTypeCommandV2 = new RelayCommand<object>((param) => OnSearchTypeCommand(param as string));
        }

        #region Command
        public RelayCommand<object> ShowDtl_Command { get; private set; }

        #endregion

        #region getter and setter

        private string __agentCodeIn;
        public string AgentCodeIn { get { return __agentCodeIn; } set { __agentCodeIn = value; } }

        private bool __wIsExpireDate = false;
        public bool wIsExpireDate { get { return __wIsExpireDate; } set { Set(() => wIsExpireDate, ref __wIsExpireDate, value); } }

        private bool __IsCreditStatus_V2Busy;
        public bool IsCreditStatus_V2Busy {
            get { return __IsCreditStatus_V2Busy; }
            set { Set(() => IsCreditStatus_V2Busy, ref __IsCreditStatus_V2Busy, value); }
        }


        private bool __IsCreditTranHistoryBusy;
        public bool IsCreditTranHistoryBusy {
            get { return __IsCreditTranHistoryBusy; }
            set { Set(() => IsCreditTranHistoryBusy, ref __IsCreditTranHistoryBusy, value); }
        }

        private bool __IsPaymentMethodBusy;
        public bool IsPaymentMethodBusy {
            get { return __IsPaymentMethodBusy; }
            set { Set(() => IsPaymentMethodBusy, ref __IsPaymentMethodBusy, value); }
        }

        private bool __IsIOUTraceBusy;
        public bool IsIOUTraceBusy {
            get { return __IsIOUTraceBusy; }
            set { Set(() => IsIOUTraceBusy, ref __IsIOUTraceBusy, value); }
        }

        private bool __IsShowAgentCreditTran = false;
        public bool IsShowAgentCreditTran {
            get { return __IsShowAgentCreditTran; }
            set { Set(() => IsShowAgentCreditTran, ref __IsShowAgentCreditTran, value); }
        }

        private bool __IsShowAgentPaymentSolution = false;
        public bool IsShowAgentPaymentSolution {
            get { return __IsShowAgentPaymentSolution; }
            set { Set(() => IsShowAgentPaymentSolution, ref __IsShowAgentPaymentSolution, value); }
        }
        private bool __IsShowAgentSummary_AllIOUTrace = false;
        public bool IsShowAgentSummary_AllIOUTrace {
            get { return __IsShowAgentSummary_AllIOUTrace; }
            set { Set(() => IsShowAgentSummary_AllIOUTrace, ref __IsShowAgentSummary_AllIOUTrace, value); }
        }

        private string __CreditStatusItemV2 = "ALL";
        public string CreditStatusItemV2 {
            get { return __CreditStatusItemV2; }
            set {
                Set(() => CreditStatusItemV2, ref __CreditStatusItemV2, value);
                Load_AgentSummary_CreditInfo_V3(this.AgentCodeIn, this.wCreditExpiryDate, this.wCommCondition);
            }
        }

        private string __wAgentCreditLabel;
        public string wAgentCreditLabel {
            get { return __wAgentCreditLabel; }
            set {
                Set(() => wAgentCreditLabel, ref __wAgentCreditLabel, value);

            }
        }

        private string __IOUTraceItem = "ALL";
        public string IOUTraceItem {
            get { return __IOUTraceItem; }
            set {
                Set(() => IOUTraceItem, ref __IOUTraceItem, value);
                Load_AgentSummary_ALLIOUTrace(this.AgentCodeIn);
            }
        }

        private UcAgentLabelMDViewModel __UcAgentLabelMDViewModel;
        public UcAgentLabelMDViewModel UcAgentLabelMDViewModel {
            get {
                if (__UcAgentLabelMDViewModel == null) {
                    __UcAgentLabelMDViewModel = new UcAgentLabelMDViewModel();
                    __UcAgentLabelMDViewModel.wFunctionCd = ViewModelCode.CRMDASH_AGENTCREDIT;
                }
                return __UcAgentLabelMDViewModel;
            }
        }


        private ObservableCollection<Base.BaseService.GetAgentSummaryCredit_UpLvl_V2Result> __agentSummaryCredit_Summary_UpLv_V2 = new ObservableCollection<Base.BaseService.GetAgentSummaryCredit_UpLvl_V2Result>();
        public ObservableCollection<Base.BaseService.GetAgentSummaryCredit_UpLvl_V2Result> AgentSummaryCredit_Summary_UpLv_V2 { get { return __agentSummaryCredit_Summary_UpLv_V2; } set { Set(() => AgentSummaryCredit_Summary_UpLv_V2, ref __agentSummaryCredit_Summary_UpLv_V2, value); } }

        private ObservableCollection<Base.BaseService.GetAgentSummaryCredit_UpLvl_V3Result> __agentSummaryCredit_Summary_UpLv_V3 = new ObservableCollection<Base.BaseService.GetAgentSummaryCredit_UpLvl_V3Result>();
        public ObservableCollection<Base.BaseService.GetAgentSummaryCredit_UpLvl_V3Result> AgentSummaryCredit_Summary_UpLv_V3 { get { return __agentSummaryCredit_Summary_UpLv_V3; } set { Set(() => AgentSummaryCredit_Summary_UpLv_V3, ref __agentSummaryCredit_Summary_UpLv_V3, value); } }


        private Base.BaseService.GetAgentSummaryCredit_UpLvl_V2Result _SelectedAgentSummaryCredit_UpLvl_V2 = new Base.BaseService.GetAgentSummaryCredit_UpLvl_V2Result();
        public Base.BaseService.GetAgentSummaryCredit_UpLvl_V2Result SelectedAgentSummaryCredit_UpLvl_V2 { get { return _SelectedAgentSummaryCredit_UpLvl_V2; } set { Set(() => SelectedAgentSummaryCredit_UpLvl_V2, ref _SelectedAgentSummaryCredit_UpLvl_V2, value); } }

        private Base.BaseService.GetAgentSummaryCredit_UpLvl_V3Result _SelectedAgentSummaryCredit_UpLvl_V3 = new Base.BaseService.GetAgentSummaryCredit_UpLvl_V3Result();
        public Base.BaseService.GetAgentSummaryCredit_UpLvl_V3Result SelectedAgentSummaryCredit_UpLvl_V3 { get { return _SelectedAgentSummaryCredit_UpLvl_V3; } set { Set(() => SelectedAgentSummaryCredit_UpLvl_V3, ref _SelectedAgentSummaryCredit_UpLvl_V3, value); } }


        private Share.Helper.Converters.Amount10kConvertor __converter_10K = new Share.Helper.Converters.Amount10kConvertor();


        //<!--信貸監控 CreditControl-->
        private ObservableCollection<GetAgentSummary_AllIOUTrace_MDDResult> __agentSummary_AllIOUTrace_MDDDataList = new ObservableCollection<GetAgentSummary_AllIOUTrace_MDDResult>();
        public ObservableCollection<GetAgentSummary_AllIOUTrace_MDDResult> AgentSummary_AllIOUTrace_MDDDataList {
            get { return __agentSummary_AllIOUTrace_MDDDataList; }
            private set {
                Set(() => AgentSummary_AllIOUTrace_MDDDataList, ref __agentSummary_AllIOUTrace_MDDDataList, value);
            }
        }

        private ObservableCollection<GetAgentSummary_PaymentSolutionResult> __agentPaymentSolutionDataList = new ObservableCollection<GetAgentSummary_PaymentSolutionResult>();
        public ObservableCollection<GetAgentSummary_PaymentSolutionResult> AgentPaymentSolutionDataList {
            get { return __agentPaymentSolutionDataList; }
            private set {
                Set(() => AgentPaymentSolutionDataList, ref __agentPaymentSolutionDataList, value);
            }
        }

        private ObservableCollection<GetAgentCreditTran_MDDResult> __agentCreditTranList = new ObservableCollection<GetAgentCreditTran_MDDResult>();
        public ObservableCollection<GetAgentCreditTran_MDDResult> AgentCreditTranList {
            get { return __agentCreditTranList; }
            private set {
                Set(() => AgentCreditTranList, ref __agentCreditTranList, value);
            }
        }

        private UcPagerViewModel _AllIOUTrace_UcPagerVM;

        public UcPagerViewModel AllIOUTrace_UcPagerVM {
            get {
                if (_AllIOUTrace_UcPagerVM == null) {
                    _AllIOUTrace_UcPagerVM = new UcPagerViewModel();
                    _AllIOUTrace_UcPagerVM.UseNewStyle = true;
                    _AllIOUTrace_UcPagerVM.PageSize = 10;
                    _AllIOUTrace_UcPagerVM.PropertyChanged += UcPagerVM_PropertyChanged;
                }
                return _AllIOUTrace_UcPagerVM;
            }
        }

        private UcPagerViewModel _AgentPaymentSolution_UcPagerVM;
        public UcPagerViewModel AgentPaymentSolution_UcPagerVM {
            get {
                if (_AgentPaymentSolution_UcPagerVM == null) {
                    _AgentPaymentSolution_UcPagerVM = new UcPagerViewModel();
                    _AgentPaymentSolution_UcPagerVM.UseNewStyle = true;
                    _AgentPaymentSolution_UcPagerVM.PageSize = 10;
                    _AgentPaymentSolution_UcPagerVM.PropertyChanged += UcPagerVM_PropertyChanged;
                }
                return _AgentPaymentSolution_UcPagerVM;
            }
        }

        private UcChartPieViewModel _UcChartPieAgentCreditTranVM;
        public UcChartPieViewModel UcChartPieAgentCreditTranVM {
            get {
                if (_UcChartPieAgentCreditTranVM == null) {
                    _UcChartPieAgentCreditTranVM = new UcChartPieViewModel() {
                        ChartTitle = Lang.txtChartPieAgentCreditTran,
                        ColorOptList = ChartColorOptLst.OptionsColor,
                        ChartSweepDirection = System.Windows.Media.SweepDirection.Counterclockwise
                    };

                }
                return _UcChartPieAgentCreditTranVM;

            }
        }

        private UcPagerViewModel __AgentCreditTranList_UcPagerVM;
        public UcPagerViewModel AgentCreditTranList_UcPagerVM {
            get {
                if (__AgentCreditTranList_UcPagerVM == null) {
                    __AgentCreditTranList_UcPagerVM = new UcPagerViewModel();
                    __AgentCreditTranList_UcPagerVM.PageSize = 20;
                    __AgentCreditTranList_UcPagerVM.UseNewStyle = true;
                    __AgentCreditTranList_UcPagerVM.PropertyChanged += UcPagerVM_PropertyChanged;
                }
                return __AgentCreditTranList_UcPagerVM;
            }
        }

        private bool __selectedIOUTraceIncl_IOU = true;

        public bool SelectedIOUTraceIncl_IOU {
            get {
                return __selectedIOUTraceIncl_IOU;
            }
            set { Set(() => SelectedIOUTraceIncl_IOU, ref __selectedIOUTraceIncl_IOU, value); }
        }

        private bool __selectedIOUTraceIncl_CashIOU = true;

        public bool SelectedIOUTraceIncl_CashIOU {
            get {
                return __selectedIOUTraceIncl_CashIOU;
            }
            set { Set(() => SelectedIOUTraceIncl_CashIOU, ref __selectedIOUTraceIncl_CashIOU, value); }
        }

        private bool __selectedIOUTraceIncl_Operate = true;

        public bool SelectedIOUTraceIncl_Operate {
            get {
                return __selectedIOUTraceIncl_Operate;
            }
            set { Set(() => SelectedIOUTraceIncl_Operate, ref __selectedIOUTraceIncl_Operate, value); }
        }

        private bool __selectedIOUTraceIncl_Foreign = true;

        public bool SelectedIOUTraceIncl_Foreign {
            get {
                return __selectedIOUTraceIncl_Foreign;
            }
            set { Set(() => SelectedIOUTraceIncl_Foreign, ref __selectedIOUTraceIncl_Foreign, value); }
        }

        private string __creditControlPeriodType = "ALL";
        public string CreditControlPeriodType { get { return __creditControlPeriodType; } set { __creditControlPeriodType = value; /*Load_AgentSummary_ALLIOUTrace();*/ _AllIOUTrace_UcPagerVM.PageNum = 1; } }

        private bool __show2ndShareHolderIOU = true;
        public bool Show2ndShareHolderIOU {
            get {
                return __show2ndShareHolderIOU;
            }
            set { Set(() => Show2ndShareHolderIOU, ref __show2ndShareHolderIOU, value); }
        }

        private DateTime? __wCreditExpiryDate;

        public DateTime? wCreditExpiryDate {
            get {
                return __wCreditExpiryDate;
            }
            set { Set(() => wCreditExpiryDate, ref __wCreditExpiryDate, value); }
        }

        private string __wCommCondition;

        public string wCommCondition {
            get {
                return __wCommCondition;
            }
            set { Set(() => wCommCondition, ref __wCommCondition, value); }
        }


        private string __SelectedCurrency = "HKD";
        public string SelectedCurrency {
            get {
                return __SelectedCurrency;
            }
            set {
                Set(() => SelectedCurrency, ref __SelectedCurrency, value);
                Load_AgentSummary_CreditInfo_V3(this.AgentCodeIn, this.wCreditExpiryDate, this.wCommCondition, __SelectedCurrency);
            }
        }


        //private SearchPanelV2ViewModel __spvmCredit;
        //public SearchPanelV2ViewModel SearchPanelCreditVM {
        //    get {
        //        if (__spvmCredit == null) {
        //            __spvmCredit = new SearchPanelV2ViewModel("");
        //        }
        //        return __spvmCredit;
        //    }
        //}

        private SearchPanelV2ViewModel __spvmIOUTrace;
        public SearchPanelV2ViewModel SearchPanelIOUTraceVM {
            get {
                if (__spvmIOUTrace == null) {
                    __spvmIOUTrace = new SearchPanelV2ViewModel("GetAgentSummary_AllIOUTrace_MDD");
                }
                return __spvmIOUTrace;
            }
        }

        private bool __IsShowCreditFilter = false;
        public bool IsShowCreditFilter { get { return __IsShowCreditFilter; } set { Set(() => IsShowCreditFilter, ref __IsShowCreditFilter, value); } }

        private bool __IsShowIOUTraceFilter = false;
        public bool IsShowIOUTraceFilter { get { return __IsShowIOUTraceFilter; } set { Set(() => IsShowIOUTraceFilter, ref __IsShowIOUTraceFilter, value); } }

        public RelayCommand ShowCreditFilterCommand { get; private set; }
        public RelayCommand SearchCreditCommand { get; private set; }
        public RelayCommand ShowIOUTraceFilterCommand { get; private set; }
        public RelayCommand SearchIOUTraceCommand { get; private set; }
        public RelayCommand<object> SearchTypeCommandV2 { get; private set; }

        private ICommand _editIOUTrace;
        public ICommand editIOUTrace {
            get {
                if (_editIOUTrace == null) {
                    _editIOUTrace = new RelayCommand<GetAgentSummary_AllIOUTrace_MDDResult>((param) => EditIOUTraceData(param));
                }
                return _editIOUTrace;
            }
        }

        #endregion

        #region public function

        public async void Load_AgentSummary_CreditInfo_V3(string pAgentCodeIn, DateTime? pExpiryDateTime, string pCommCondition, string currency = "HKD") {
            try {
                IsCreditStatus_V2Busy = true;
                AgentCodeIn = pAgentCodeIn;
                string _wAgentCodeIn = pAgentCodeIn;

                wCreditExpiryDate = pExpiryDateTime;
                if (pExpiryDateTime != null && pExpiryDateTime.Value.Date < DateTime.Now.Date) this.wIsExpireDate = true;

                wCommCondition = pCommCondition;

                Base.BaseService.GetAgentSummaryCredit_UpLvl_Dtl_V3Rt _pRt = new Base.BaseService.GetAgentSummaryCredit_UpLvl_Dtl_V3Rt() { pAgentCodeIn = _wAgentCodeIn, pIsUpAgent = 'Y', pCreditType = CreditStatusItemV2.First(), pCurrCode = currency };

                Base.BaseService.GetAgentSummaryCredit_UpLvl_V3Rp _u = await GetAgentSummaryCredit_UpLvl_V3Async(_pRt);

                AgentSummaryCredit_Summary_UpLv_V3 = new ObservableCollection<Base.BaseService.GetAgentSummaryCredit_UpLvl_V3Result>(_u.wLst);

                AgentSummaryCredit_Summary_UpLv_V3.Where(x => x.wAgentCodeIn.Equals(_wAgentCodeIn)).FirstOrDefault(x => x.wShowRemarkBtn = false);

                //LoadAgentPaymentSolution(pAgentCodeIn);

                SelectedAgentSummaryCredit_UpLvl_V3 = AgentSummaryCredit_Summary_UpLv_V3.Where(x => x.wAgentCodeIn.Equals(this.AgentCodeIn)).FirstOrDefault();

                //Load_AgentSummary_ALLIOUTrace(pAgentCodeIn);

                GetAgentLabel(this.AgentCodeIn);

                LoadAgentCreditControlPieChart();

            } catch (Exception ex) {
                AgentSummaryCredit_Summary_UpLv_V3 = null;

                ShowMessage(DialogType.Error, Lang.global_msgError);
            } finally {
                IsCreditStatus_V2Busy = false;
            }
        }


        //public async void Load_AgentSummary_CreditInfo_V2(string pAgentCodeIn, DateTime? pExpiryDateTime, string pCommCondition)
        //{
        //    try
        //    {
        //        IsCreditStatus_V2Busy = true;
        //        AgentCodeIn = pAgentCodeIn;
        //        string _wAgentCodeIn = pAgentCodeIn;

        //        wCreditExpiryDate = pExpiryDateTime;
        //        if (pExpiryDateTime != null && pExpiryDateTime.Value.Date < DateTime.Now.Date) this.wIsExpireDate = true;

        //        wCommCondition = pCommCondition;

        //        Base.BaseService.GetAgentSummaryCredit_UpLvl_Dtl_V2Rt _pRt = new Base.BaseService.GetAgentSummaryCredit_UpLvl_Dtl_V2Rt() { pAgentCodeIn = _wAgentCodeIn, pIsUpAgent = 'Y', pCreditType = CreditStatusItemV2.First() };

        //        Base.BaseService.GetAgentSummaryCredit_UpLvl_V2Rp _u = await GetAgentSummaryCredit_UpLvl_V2Async(_pRt);

        //        AgentSummaryCredit_Summary_UpLv_V2 = new ObservableCollection<Base.BaseService.GetAgentSummaryCredit_UpLvl_V2Result>(_u.wLst);

        //        AgentSummaryCredit_Summary_UpLv_V2.Where(x => x.wAgentCodeIn.Equals(_wAgentCodeIn)).FirstOrDefault(x => x.wShowRemarkBtn = false);

        //        //LoadAgentPaymentSolution(pAgentCodeIn);

        //        SelectedAgentSummaryCredit_UpLvl_V2 = AgentSummaryCredit_Summary_UpLv_V2.Where(x => x.wAgentCodeIn.Equals(this.AgentCodeIn)).FirstOrDefault();

        //        //Load_AgentSummary_ALLIOUTrace(pAgentCodeIn);

        //        GetAgentLabel(this.AgentCodeIn);

        //        LoadAgentCreditControlPieChart();

        //    }
        //    catch (Exception ex)
        //    {
        //        AgentSummaryCredit_Summary_UpLv_V2 = null;

        //        ShowMessage(DialogType.Error, Lang.global_msgError);
        //    }
        //    finally
        //    {
        //        IsCreditStatus_V2Busy = false;
        //    }
        //}


        public async void Load_AgentSummary_ALLIOUTrace(string pAgentCodeIn) {
            try {
                string _agentCodeIn = pAgentCodeIn;
                string _includeTraceType = "";
                _includeTraceType = ((SelectedIOUTraceIncl_IOU) ? "|IOU|" : "") +
                                    ((SelectedIOUTraceIncl_CashIOU) ? "|CIOU|" : "") +
                                    ((SelectedIOUTraceIncl_Operate) ? "|Y|" : "") +
                                    ((SelectedIOUTraceIncl_Foreign) ? "|F|" : "");
                DateTime? _startDate = DateTime.Today;
                if (CreditControlPeriodType == "ALL") {
                    _startDate = null;
                } else if (CreditControlPeriodType == "WEEK" || string.IsNullOrEmpty(CreditControlPeriodType)) {
                    _startDate = DateTime.Today.AddDays(-7).Date;
                } else if (CreditControlPeriodType == "MONTH") {
                    _startDate = DateTime.Today.AddMonths(-1).Date;
                } else if (CreditControlPeriodType == "YEAR") {
                    _startDate = DateTime.Today.AddYears(-1).Date;
                } else {
                    _startDate = null;
                }
                IsIOUTraceBusy = true;
                GetAgentSummary_AllIOUTrace_MDDRp _allIOUTraceRp = await __repository.GetAgentSummary_AllIOUTrace_MDD(new GetAgentSummary_AllIOUTrace_MDDRt() {
                    pAgentCodeIn = pAgentCodeIn,
                    pDnAgentCodeIn = "",
                    pShow2ndShareIOU = Show2ndShareHolderIOU ? "Y" : "N",
                    pStartDateTime = _startDate,
                    pIncludeTraceType = _includeTraceType,
                    pConditionXML = SearchPanelIOUTraceVM.GetSearchXML(),
                    bSort = AllIOUTrace_UcPagerVM.SortParam,
                    bPageNum = AllIOUTrace_UcPagerVM.PageNum,
                    bPageSize = AllIOUTrace_UcPagerVM.PageSize
                });

                AgentSummary_AllIOUTrace_MDDDataList = new ObservableCollection<GetAgentSummary_AllIOUTrace_MDDResult>(_allIOUTraceRp.wLst);
                AllIOUTrace_UcPagerVM.RecordCount = AgentSummary_AllIOUTrace_MDDDataList.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
            } catch (Exception) {
                ShowMessage(DialogType.Error, Lang.global_msgError);
            } finally {
                IsIOUTraceBusy = false;
            }
        }

        public async void LoadAgentPaymentSolution(string pAgentCodeIn) {
            try {
                IsPaymentMethodBusy = true;
                GetAgentSummary_PaymentSolutionRp _agentSummary_PaymentSolutionDtlRp = await
                __repository.GetAgentSummary_PaymentSolutionPopUp(new GetAgentSummary_PaymentSolutionRt() {
                    pAgentCodeIn = pAgentCodeIn,
                    bSort = AgentPaymentSolution_UcPagerVM.SortParam,
                    bPageNum = AgentPaymentSolution_UcPagerVM.PageNum,
                    bPageSize = AgentPaymentSolution_UcPagerVM.PageSize
                });
                if (_agentSummary_PaymentSolutionDtlRp.msg == "OK") {
                    AgentPaymentSolutionDataList = new ObservableCollection<GetAgentSummary_PaymentSolutionResult>(_agentSummary_PaymentSolutionDtlRp.wLst);
                    AgentPaymentSolution_UcPagerVM.RecordCount = AgentPaymentSolutionDataList.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _agentSummary_PaymentSolutionDtlRp.msg);
                }
            } finally {
                IsPaymentMethodBusy = false;
            }
        }

        public async void LoadAgentCreditControl(string pAgentCodeIn) {
            try {
                IsCreditTranHistoryBusy = true;
                GetAgentCreditTran_MDDRp _Rp = await __repository.GetAgentCreditTran_MDDList(new GetAgentCreditTran_MDDRt() {
                    pAgentCodeIn = pAgentCodeIn,
                    bPageNum = AgentCreditTranList_UcPagerVM.PageNum,
                    bPageSize = AgentCreditTranList_UcPagerVM.PageSize
                });
                if (_Rp.msg == "OK") {
                    AgentCreditTranList = new ObservableCollection<GetAgentCreditTran_MDDResult>(_Rp.wLst);
                    AgentCreditTranList_UcPagerVM.RecordCount = AgentCreditTranList.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _Rp.msg);
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _ex.Message);
            } finally {
                IsCreditTranHistoryBusy = false;
            }

        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {

            CreatePageMarkerDtl(pParam);

        }


        private void EditIOUTraceData(GetAgentSummary_AllIOUTrace_MDDResult pRecord) {



            if (SysInfo.GetLoginInfoSysParam("IS_ENABLE_MARKERV2", "") == "Y") {
                Check_ActionCodeProcess(ActionType.UPDATE.ToString(), new Model.MarkerModel() {
                    //bData = (GetAgentSummary_AllIOUTrace_MDDResult)pRecord,
                    bAgentCodeIn = pRecord.wAgentCodeIn,
                    bActionType = ActionType.UPDATE,
                    //bFunctionCd = (FunctionCd == ViewModelCode.MARKERLST) ? ViewModelCode.MARKERDTLV2 : ViewModelCode.MARKERDTLV2_CH,
                    //wMarkerType = (FunctionCd == ViewModelCode.MARKERLST) ? MarkerType.IOU : MarkerType.CH,
                    bFunctionCd = ViewModelCode.MARKERDTLV2,
                    wMarkerType = MarkerType.IOU,
                    //bRowID = ((GetAgentSummary_AllIOUTrace_MDDResult)pRecord).RowID,
                    bPageActionType = 'U'
                }, ViewModelCode.MARKERDTLV2);
            } else {
                Check_ActionCodeProcess(ActionType.UPDATE.ToString(), new ModelBase() {
                    //bData = (GetAgentSummary_AllIOUTrace_MDDResult)pRecord,
                    bActionType = ActionType.UPDATE,
                    //bFunctionCd = (FunctionCd == ViewModelCode.MARKERLST) ? ViewModelCode.MARKERDTL : ViewModelCode.MARKERDTL_C,
                    bFunctionCd = ViewModelCode.MARKERDTL,
                    //bRowID = ((GetAgentSummary_AllIOUTrace_MDDResult)pRecord).RowID,
                    bPageActionType = 'U'
                }, ViewModelCode.MARKERDTL);
            }
        }



        private void CreatePageMarkerDtl(ModelBase pParam) {
            if (SysInfo.GetLoginInfoSysParam("IS_ENABLE_MARKERV2", "") == "Y") {
                CreatePage("RollsMary.Marker.dll", "RollsMary.Marker.View.MarkerDtlV2View", ViewModelCode.MARKERDTLV2, pParam, pParam.bActionType);
            } else {
                CreatePage("RollsMary.Marker.dll", "RollsMary.Marker.View.MarkerDtlView", ViewModelCode.MARKERDTL, pParam, pParam.bActionType);
            }



        }

        private async void GetAgentLabel(string pAgentCodeIn) {
            string rtn = "";
            if (!string.IsNullOrEmpty(pAgentCodeIn)) {

                AgentService.GetAgentCreditLabelRp _u = await __repository.GetAgentCreditLabel(new GetByAgentCodeIn { pAgentCodeIn = pAgentCodeIn });

                if (_u.wRecordCount > 0) {

                    foreach (var item in _u.wLst) {
                        if (rtn != "") {
                            rtn += " | ";

                        }
                        rtn = rtn + item.wTitle;

                    }
                }
            }

            wAgentCreditLabel = rtn;
        }

        private async void LoadPopPaymentSolution() {

            GetAgentSummary_PaymentSolutionRp _agentSummary_PaymentSolutionRp = await
                                __repository.GetAgentSummary_PaymentSolutionPopUp(new GetAgentSummary_PaymentSolutionRt() {
                                    pAgentCodeIn = AgentCodeIn
                                });
            if (_agentSummary_PaymentSolutionRp.msg == "OK") {
                UcPopUpControlObject.pObject = _agentSummary_PaymentSolutionRp.wLst.ToList();
                PopUp_page(UcPopUpControlObject);
            }
        }


        public override void Pop_Page(object pValue) {
            base.Pop_Page(pValue);
            switch (UcPopUpControlObject.pPage) {
                #region Credit Popup
                case "PopPaymentMethod":
                    LoadPopPaymentSolution();
                    break;

                case "PopPaymentMethodDtl":
                    GetAgentSummary_PaymentSolutionDtlRp _agentSummary_PaymentSolutionDtlRp =
                        __repository.GetAgentSummary_PaymentSolutionDtl(new GetAgentSummary_PaymentSolutionDtlRt() {
                            pAgentCodeIn = UcPopUpControlObject.pValue
                        });
                    if (_agentSummary_PaymentSolutionDtlRp.msg == "OK") {
                        if (_agentSummary_PaymentSolutionDtlRp.wLst.Count() > 0) {
                            UcPopUpControlObject.pObject = _agentSummary_PaymentSolutionDtlRp.wLst.ToList();
                            PopUp_page(UcPopUpControlObject);
                        }
                    }
                    break;

                case "Dev_PopCS_RemarkForAgent":
                case "Dev_PopCS_RemarkForAgentUpLevel":
                    GetAgentRemarkHistoryRp _agentRemarkHistoryRp = __repository.GetAgentRemarkHistoryList(new GetAgentRemarkHistoryRt() {
                        pAgentCodeIn = UcPopUpControlObject.pValue,
                        pCompNo = LoginInfo.wCompNo,
                        pUserRid = LoginInfo.wUserRid ?? 0,
                        pForFunc = "",
                        pLocation = ""
                    });

                    //var curCreditControlV2_AgentCodeIn = UcPopUpControlObject.pValue;

                    var _AgentRemarkResult = new List<Base.BaseService.GetAgentRemarkHisForAgentSummayResult>();

                    if (_agentRemarkHistoryRp.mLst != null) {
                        var mLst = _agentRemarkHistoryRp.mLst.ToList();
                        mLst.ForEach(e => _AgentRemarkResult.Add(e.CastWithPropertyNames<Base.BaseService.GetAgentRemarkHisForAgentSummayResult>()));
                    }

                    if (UcPopUpControlObject.pValue != this.AgentCodeIn && UcPopUpControlObject.pPage == "Dev_PopCS_RemarkForAgent")
                        UcPopUpControlObject.pPage = "Dev_PopCS_RemarkForAgentUpLevel_AgentSummary";

                    UcPopUpControlObject.pObject = _AgentRemarkResult;
                    PopUp_page(UcPopUpControlObject);

                    break;




                //已簽額
                case "Dev_PopCS_wRealOutstanding_Sum":
                    var dLst = GetAgentSummaryCredit_Dtl_V2(new Base.BaseService.GetAgentSummaryCredit_UpLvl_Dtl_V2Rt() {
                        pAgentCodeIn = UcPopUpControlObject.pValue,
                        pCreditType = CreditStatusItemV2.First()
                    }).wLst.Where(q => q.wOutstanding_Sum > 0);
                    UcPopUpControlObject.pObject = new List<object>(dLst);
                    PopUp_page(UcPopUpControlObject);
                    break;
                //過期
                case "Dev_PopCS_wRealOutstanding_OD_Sum":
                    var realOutstanding_OD_SumDataSet = new List<object>(GetAgentSummaryCredit_Dtl_V2(new Base.BaseService.GetAgentSummaryCredit_UpLvl_Dtl_V2Rt() {
                        pAgentCodeIn = UcPopUpControlObject.pValue,
                        pCreditType = CreditStatusItemV2.First()
                    }).wLst.Where(q => q.wOutstanding_OD_Sum > 0));
                    UcPopUpControlObject.pObject = realOutstanding_OD_SumDataSet;
                    PopUp_page(UcPopUpControlObject);
                    break;
                //未結算
                case "Dev_PopCS_wOutstanding_NSettle":

                    var outstanding_NSettleDataSet = new List<object>(GetAgentSummaryCredit_Dtl_V2(new Base.BaseService.GetAgentSummaryCredit_UpLvl_Dtl_V2Rt() {
                        pAgentCodeIn = UcPopUpControlObject.pValue,
                        pCreditType = CreditStatusItemV2.First()
                    }).wLst.Where(q => q.wOutstanding_NSettle > 0));
                    UcPopUpControlObject.pObject = outstanding_NSettleDataSet;
                    PopUp_page(UcPopUpControlObject);
                    break;
                //暫存未取
                case "Dev_PopCS_wOutstanding_Store":
                    var outstanding_StoreDataSet = new List<object>(GetAgentSummaryCredit_Dtl_V2(new Base.BaseService.GetAgentSummaryCredit_UpLvl_Dtl_V2Rt() {
                        pAgentCodeIn = UcPopUpControlObject.pValue,
                        pCreditType = CreditStatusItemV2.First()
                    }).wLst.Where(q => q.wOutstanding_Store > 0));
                    UcPopUpControlObject.pObject = outstanding_StoreDataSet;
                    PopUp_page(UcPopUpControlObject);
                    break;

                case "Dev_PopCS_CI_FREEZE_Amount":
                    #region PopCS_CI_FREEZE_Amount

                    var FREEZE_AmountDataSet = new List<object>(GetAgentSummaryCredit_FreezeDtl(new Base.BaseService.GetAgentSummaryCredit_FreezeDtlRt() { pAgentCodeIn = UcPopUpControlObject.pValue, pIsUpAgent = 'Y', pCurrCode = SelectedCurrency }).wLst);
                    UcPopUpControlObject.pObject = FREEZE_AmountDataSet;
                    PopUp_page(UcPopUpControlObject);

                    #endregion PopCS_CI_FREEZE_Amount

                    break;

                case "Dev_PopCS_CI_FREEZE_Amount_p":

                    #region PopCS_CI_FREEZE_Amount_p



                    var FREEZE_Amount_pDataSet = new List<object>(GetAgentSummaryCredit_FreezeDtl(new Base.BaseService.GetAgentSummaryCredit_FreezeDtlRt() { pAgentCodeIn = UcPopUpControlObject.pValue, pIsUpAgent = 'N', pCurrCode = SelectedCurrency }).wLst);
                    UcPopUpControlObject.pObject = FREEZE_Amount_pDataSet;
                    PopUp_page(UcPopUpControlObject);


                    #endregion PopCS_CI_FREEZE_Amount_p

                    break;

                case "Dev_PopCS_CI_EXPCREDITAMT_Amount_p":

                    #region PopCS_CI_EXPCREDITAMT_Amount_p

                    var EXPCREDITAMT_Amount_pDataSet = new List<object>(__repository.GetMonthlyInterest(new GetMonthlyInterestRt() { pAgentCodeIn = UcPopUpControlObject.pValue, pStatus = "A" }).wLst.OrderBy(o => o.wAgentCode_Display).ThenByDescending(o => o.wCurDateTime));

                    UcPopUpControlObject.pObject = EXPCREDITAMT_Amount_pDataSet;
                    PopUp_page(UcPopUpControlObject);

                    #endregion PopCS_CI_EXPCREDITAMT_Amount_p

                    break;

                case "Dev_PopCS_CI_SO_IOUNotExpired":


                    var SO_IOUNotExpiredDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V3(UcPopUpControlObject.pValue, 'Y', "SO", "N").wLst);
                    UcPopUpControlObject.pObject = SO_IOUNotExpiredDataSet;
                    PopUp_page(UcPopUpControlObject);



                    break;

                case "Dev_PopCS_CI_SO_IOUNotExpired_p":


                    var SO_IOUNotExpired_pDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V3(UcPopUpControlObject.pValue, 'N', "SO", "N").wLst);
                    UcPopUpControlObject.pObject = SO_IOUNotExpired_pDataSet;
                    PopUp_page(UcPopUpControlObject);


                    break;

                case "Dev_PopCS_CI_CREDITAMTU_IOUNotExpired":


                    var CREDITAMTU_IOUNotExpiredDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V3(UcPopUpControlObject.pValue, 'Y', "IOU", "N").wLst);

                    UcPopUpControlObject.pObject = CREDITAMTU_IOUNotExpiredDataSet;
                    PopUp_page(UcPopUpControlObject);


                    break;

                case "Dev_PopCS_CI_CREDITAMTU_IOUNotExpired_p":


                    var CREDITAMTU_IOUNotExpired_pDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V3(UcPopUpControlObject.pValue, 'N', "IOU", "N").wLst);

                    UcPopUpControlObject.pObject = CREDITAMTU_IOUNotExpired_pDataSet;
                    PopUp_page(UcPopUpControlObject);

                    break;

                case "Dev_PopCS_CI_CASHTYPECH_IOUNotExpired":


                    var CASHTYPECH_IOUNotExpiredDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V3(UcPopUpControlObject.pValue, 'N', "CH", "N").wLst);

                    UcPopUpControlObject.pObject = CASHTYPECH_IOUNotExpiredDataSet;
                    PopUp_page(UcPopUpControlObject);


                    break;

                case "Dev_PopCS_CI_SO_IOUExpired":


                    var SO_IOUExpiredDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V3(UcPopUpControlObject.pValue, 'Y', "SO", "OD").wLst);
                    UcPopUpControlObject.pObject = SO_IOUExpiredDataSet;
                    PopUp_page(UcPopUpControlObject);


                    break;

                case "Dev_PopCS_CI_SO_IOUExpired_p":


                    var SO_IOUExpired_pDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V3(UcPopUpControlObject.pValue, 'N', "SO", "OD").wLst);
                    UcPopUpControlObject.pObject = SO_IOUExpired_pDataSet;
                    PopUp_page(UcPopUpControlObject);


                    break;

                case "Dev_PopCS_CI_CREDITAMTU_IOUExpired":


                    var CREDITAMTU_IOUExpiredDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V3(UcPopUpControlObject.pValue, 'Y', "IOU", "OD").wLst);
                    UcPopUpControlObject.pObject = CREDITAMTU_IOUExpiredDataSet;
                    PopUp_page(UcPopUpControlObject);


                    break;

                case "Dev_PopCS_CI_CREDITAMTU_IOUExpired_p":


                    var CREDITAMTU_IOUExpired_pDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V3(UcPopUpControlObject.pValue, 'N', "IOU", "OD").wLst);

                    UcPopUpControlObject.pObject = CREDITAMTU_IOUExpired_pDataSet;
                    PopUp_page(UcPopUpControlObject);


                    break;

                case "Dev_PopCS_CI_CASHTYPECH_IOUExpired":


                    var CASHTYPECH_IOUExpiredDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V3(UcPopUpControlObject.pValue, 'N', "CH", "OD").wLst);

                    UcPopUpControlObject.pObject = CASHTYPECH_IOUExpiredDataSet;
                    PopUp_page(UcPopUpControlObject);


                    break;

                case "Dev_PopCS_CI_SO_IOU":


                    var SO_IOUDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V3(UcPopUpControlObject.pValue, 'Y', "SO", "ALL").wLst);

                    UcPopUpControlObject.pObject = SO_IOUDataSet;
                    PopUp_page(UcPopUpControlObject);


                    break;

                case "Dev_PopCS_CI_SO_IOU_p":


                    var SO_IOU_pDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V3(UcPopUpControlObject.pValue, 'N', "SO", "ALL").wLst);

                    UcPopUpControlObject.pObject = SO_IOU_pDataSet;
                    PopUp_page(UcPopUpControlObject);


                    break;

                case "Dev_PopCS_CI_CREDITAMTU_IOU":


                    var CREDITAMTU_IOUDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V3(UcPopUpControlObject.pValue, 'Y', "IOU", "ALL").wLst);

                    UcPopUpControlObject.pObject = CREDITAMTU_IOUDataSet;
                    PopUp_page(UcPopUpControlObject);


                    break;

                case "Dev_PopCS_CI_CREDITAMTU_IOU_p":


                    var CREDITAMTU_IOU_pDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V3(UcPopUpControlObject.pValue, 'N', "IOU", "ALL").wLst);

                    UcPopUpControlObject.pObject = CREDITAMTU_IOU_pDataSet;
                    PopUp_page(UcPopUpControlObject);


                    break;

                case "Dev_PopCS_CI_CASHTYPECH_IOU":

                    var CASHTYPECH_IOUDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V3(UcPopUpControlObject.pValue, 'N', "CH", "ALL").wLst);
                    UcPopUpControlObject.pObject = CASHTYPECH_IOUDataSet;
                    PopUp_page(UcPopUpControlObject);


                    break;

                case "Dev_PopCS_CI_FOREIGN_IOUNotExpired":


                    var FOREIGN_IOUNotExpiredDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V3(UcPopUpControlObject.pValue, 'Y', "F", "N").wLst);
                    UcPopUpControlObject.pObject = FOREIGN_IOUNotExpiredDataSet;
                    PopUp_page(UcPopUpControlObject);



                    break;

                case "Dev_PopCS_CI_FOREIGN_IOUNotExpired_p":


                    var FOREIGN_IOUNotExpired_pDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V3(UcPopUpControlObject.pValue, 'N', "F", "N").wLst);
                    UcPopUpControlObject.pObject = FOREIGN_IOUNotExpired_pDataSet;
                    PopUp_page(UcPopUpControlObject);



                    break;

                case "Dev_PopCS_CI_FOREIGN_IOUNotExpired_Loan":


                    var FOREIGN_IOUNotExpired_LoanDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V3(UcPopUpControlObject.pValue, 'Y', "F", "N_L").wLst);
                    UcPopUpControlObject.pObject = FOREIGN_IOUNotExpired_LoanDataSet;
                    PopUp_page(UcPopUpControlObject);

                    break;

                case "Dev_PopCS_CI_FOREIGN_IOUNotExpired_Loan_p":


                    var FOREIGN_IOUNotExpired_Loan_pDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V3(UcPopUpControlObject.pValue, 'N', "F", "N_L").wLst);
                    UcPopUpControlObject.pObject = FOREIGN_IOUNotExpired_Loan_pDataSet;
                    PopUp_page(UcPopUpControlObject);

                    break;

                case "Dev_PopCS_CI_OPERATE_IOUNotExpired":


                    var OPERATE_IOUNotExpiredDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V3(UcPopUpControlObject.pValue, 'Y', "Y", "N").wLst);

                    UcPopUpControlObject.pObject = OPERATE_IOUNotExpiredDataSet;
                    PopUp_page(UcPopUpControlObject);

                    break;

                case "Dev_PopCS_CI_OPERATE_IOUNotExpired_p":


                    var OPERATE_IOUNotExpired_pDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V3(UcPopUpControlObject.pValue, 'N', "Y", "N").wLst);
                    UcPopUpControlObject.pObject = OPERATE_IOUNotExpired_pDataSet;
                    PopUp_page(UcPopUpControlObject);


                    break;

                case "Dev_PopCS_CI_OPERATE_IOUNotExpired_Loan":


                    var OPERATE_IOUNotExpired_LoanDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V3(UcPopUpControlObject.pValue, 'Y', "Y", "N_L").wLst);

                    UcPopUpControlObject.pObject = OPERATE_IOUNotExpired_LoanDataSet;
                    PopUp_page(UcPopUpControlObject);
                    break;

                case "Dev_PopCS_CI_OPERATE_IOUNotExpired_Loan_p":


                    var OPERATE_IOUNotExpired_Loan_pDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V3(UcPopUpControlObject.pValue, 'N', "Y", "N_L").wLst);
                    UcPopUpControlObject.pObject = OPERATE_IOUNotExpired_Loan_pDataSet;
                    PopUp_page(UcPopUpControlObject);

                    break;

                case "Dev_PopCS_CI_FOREIGN_IOUExpired":


                    var FOREIGN_IOUExpiredDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V3(UcPopUpControlObject.pValue, 'Y', "F", "OD").wLst);

                    UcPopUpControlObject.pObject = FOREIGN_IOUExpiredDataSet;
                    PopUp_page(UcPopUpControlObject);

                    break;

                case "Dev_PopCS_CI_FOREIGN_IOUExpired_p":


                    var FOREIGN_IOUExpired_pDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V3(UcPopUpControlObject.pValue, 'N', "F", "OD").wLst);
                    UcPopUpControlObject.pObject = FOREIGN_IOUExpired_pDataSet;
                    PopUp_page(UcPopUpControlObject);

                    break;
                case "Dev_PopCS_CI_FOREIGN_IOUExpired_Loan":


                    var FOREIGN_IOUExpired_LoanDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V3(UcPopUpControlObject.pValue, 'Y', "F", "OD_L").wLst);
                    UcPopUpControlObject.pObject = FOREIGN_IOUExpired_LoanDataSet;
                    PopUp_page(UcPopUpControlObject);

                    break;

                case "Dev_PopCS_CI_FOREIGN_IOUExpired_Loan_p":


                    var FOREIGN_IOUExpired_Loan_pDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V3(UcPopUpControlObject.pValue, 'N', "F", "OD_L").wLst);
                    UcPopUpControlObject.pObject = FOREIGN_IOUExpired_Loan_pDataSet;
                    PopUp_page(UcPopUpControlObject);

                    break;

                case "Dev_PopCS_CI_OPERATE_IOUExpired":


                    var OPERATE_IOUExpiredDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V3(UcPopUpControlObject.pValue, 'Y', "Y", "OD").wLst);

                    UcPopUpControlObject.pObject = OPERATE_IOUExpiredDataSet;
                    PopUp_page(UcPopUpControlObject);

                    break;

                case "Dev_PopCS_CI_OPERATE_IOUExpired_p":


                    var OPERATE_IOUExpired_pDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V3(UcPopUpControlObject.pValue, 'N', "Y", "OD").wLst);
                    UcPopUpControlObject.pObject = OPERATE_IOUExpired_pDataSet;
                    PopUp_page(UcPopUpControlObject);



                    break;
                case "Dev_PopCS_CI_OPERATE_IOUExpired_Loan":


                    var OPERATE_IOUExpired_LoanDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V3(UcPopUpControlObject.pValue, 'Y', "Y", "OD_L").wLst);

                    UcPopUpControlObject.pObject = OPERATE_IOUExpired_LoanDataSet;
                    PopUp_page(UcPopUpControlObject);
                    break;

                case "Dev_PopCS_CI_OPERATE_IOUExpired_Loan_p":


                    var OPERATE_IOUExpired_Loan_pDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V3(UcPopUpControlObject.pValue, 'N', "Y", "OD_L").wLst);
                    UcPopUpControlObject.pObject = OPERATE_IOUExpired_Loan_pDataSet;
                    PopUp_page(UcPopUpControlObject);

                    break;

                case "Dev_PopCS_CI_FOREIGN_IOU":


                    var FOREIGN_IOUDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V3(UcPopUpControlObject.pValue, 'Y', "F", "ALL").wLst);
                    UcPopUpControlObject.pObject = FOREIGN_IOUDataSet;
                    PopUp_page(UcPopUpControlObject);



                    break;

                case "Dev_PopCS_CI_FOREIGN_IOU_p":


                    var FOREIGN_IOU_pDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V3(UcPopUpControlObject.pValue, 'N', "F", "ALL").wLst);
                    UcPopUpControlObject.pObject = FOREIGN_IOU_pDataSet;
                    PopUp_page(UcPopUpControlObject);



                    break;
                case "Dev_PopCS_CI_FOREIGN_IOU_Loan":      // Loan


                    var FOREIGN_IOU_LoanDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V3(UcPopUpControlObject.pValue, 'Y', "F", "L").wLst);
                    UcPopUpControlObject.pObject = FOREIGN_IOU_LoanDataSet;
                    PopUp_page(UcPopUpControlObject);

                    break;
                case "Dev_PopCS_CI_FOREIGN_IOU_Loan_p":      // Loan


                    var FOREIGN_IOU_Loan_pDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V3(UcPopUpControlObject.pValue, 'N', "F", "L").wLst);
                    UcPopUpControlObject.pObject = FOREIGN_IOU_Loan_pDataSet;
                    PopUp_page(UcPopUpControlObject);

                    break;
                case "Dev_PopCS_CI_FOREIGN_IOU_Store":      // Loan


                    var FOREIGN_IOU_StoreDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V3(UcPopUpControlObject.pValue, 'Y', "F", "STORE").wLst);
                    UcPopUpControlObject.pObject = FOREIGN_IOU_StoreDataSet;
                    PopUp_page(UcPopUpControlObject);

                    break;
                case "Dev_PopCS_CI_FOREIGN_IOU_Store_p":      // Loan


                    var FOREIGN_IOU_Store_pDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V3(UcPopUpControlObject.pValue, 'N', "F", "STORE").wLst);
                    UcPopUpControlObject.pObject = FOREIGN_IOU_Store_pDataSet;
                    PopUp_page(UcPopUpControlObject);

                    break;
                case "Dev_PopCS_CI_FOREIGN_IOU_NSettle":      // Loan


                    var FOREIGN_IOU_NSettleDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V3(UcPopUpControlObject.pValue, 'Y', "F", "NS").wLst);
                    UcPopUpControlObject.pObject = FOREIGN_IOU_NSettleDataSet;
                    PopUp_page(UcPopUpControlObject);

                    break;
                case "Dev_PopCS_CI_FOREIGN_IOU_NSettle_p":      // Loan


                    var FOREIGN_IOU_NSettle_DataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V3(UcPopUpControlObject.pValue, 'N', "F", "NS").wLst);

                    UcPopUpControlObject.pObject = FOREIGN_IOU_NSettle_DataSet;
                    PopUp_page(UcPopUpControlObject);
                    break;

                case "Dev_PopCS_CI_OPERATE_IOU":


                    var OPERATE_IOUDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V3(UcPopUpControlObject.pValue, 'Y', "Y", "ALL").wLst);

                    UcPopUpControlObject.pObject = OPERATE_IOUDataSet;
                    PopUp_page(UcPopUpControlObject);
                    break;

                case "Dev_PopCS_CI_OPERATE_IOU_p":


                    var OPERATE_IOU_pDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V3(UcPopUpControlObject.pValue, 'N', "Y", "ALL").wLst);
                    UcPopUpControlObject.pObject = OPERATE_IOU_pDataSet;
                    PopUp_page(UcPopUpControlObject);




                    break;
                case "Dev_PopCS_CI_OPERATE_IOU_Loan":      // Loan


                    var OPERATE_IOU_LoanDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V3(UcPopUpControlObject.pValue, 'Y', "Y", "L").wLst);
                    UcPopUpControlObject.pObject = OPERATE_IOU_LoanDataSet;
                    PopUp_page(UcPopUpControlObject);

                    break;
                case "Dev_PopCS_CI_OPERATE_IOU_Loan_p":      // Loan


                    var OPERATE_IOU_Loan_pDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V3(UcPopUpControlObject.pValue, 'N', "Y", "L").wLst);
                    UcPopUpControlObject.pObject = OPERATE_IOU_Loan_pDataSet;
                    PopUp_page(UcPopUpControlObject);

                    break;
                case "Dev_PopCS_CI_OPERATE_IOU_Store":      // Loan


                    var OPERATE_IOU_StoreDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V3(UcPopUpControlObject.pValue, 'Y', "Y", "STORE").wLst);
                    UcPopUpControlObject.pObject = OPERATE_IOU_StoreDataSet;
                    PopUp_page(UcPopUpControlObject);

                    break;
                case "Dev_PopCS_CI_OPERATE_IOU_Store_p":      // Loan


                    var OPERATE_IOU_Store_pDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V3(UcPopUpControlObject.pValue, 'N', "Y", "STORE").wLst);
                    UcPopUpControlObject.pObject = OPERATE_IOU_Store_pDataSet;
                    PopUp_page(UcPopUpControlObject);

                    break;
                case "Dev_PopCS_CI_OPERATE_IOU_NSettle":      // Loan


                    var OPERATE_IOU_NSettleDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V3(UcPopUpControlObject.pValue, 'Y', "Y", "NS").wLst);
                    UcPopUpControlObject.pObject = OPERATE_IOU_NSettleDataSet;
                    PopUp_page(UcPopUpControlObject);

                    break;
                case "Dev_PopCS_CI_OPERATE_IOU_NSettle_p":      // Loan


                    var OPERATE_IOU_NSettle_pDataSet = new List<object>(Call_GetAgentSummaryCredit_UpLvl_Dtl_V3(UcPopUpControlObject.pValue, 'N', "Y", "NS").wLst);
                    UcPopUpControlObject.pObject = OPERATE_IOU_NSettle_pDataSet;
                    PopUp_page(UcPopUpControlObject);

                    break;

                case "PopCS_CI_SO_Amount":

                    #region PopCS_CI_SO_Amount

                    GetAgentCapitalRp _PopCS_CI_SO_AmountData = __repository.GetAgentCapital(new GetAgentCapitalRt() { pAgentCodeIn = UcPopUpControlObject.pValue, pCurrCode = SelectedCurrency });
                    if (_PopCS_CI_SO_AmountData.wRecordCount > 0) {
                        UcPopUpControlObject.pObject = new List<object>(_PopCS_CI_SO_AmountData.wLst);
                        PopUp_page(UcPopUpControlObject);
                    } else {
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }

                    #endregion PopCS_CI_SO_Amount

                    break;

                case "PopCS_CI_M_Amount":

                    #region PopCS_CI_M_Amount

                    GetAgentSummary_MthInterestByCompRp _PopMthInterestByCompRp =
                        __repository.GetAgentSummary_MthInterestByComp(new GetAgentSummary_MthInterestByCompRt() {
                            pAgentCodeIn = UcPopUpControlObject.pValue,
                            pCurrCode = SelectedCurrency
                        });

                    if (_PopMthInterestByCompRp.msg == "OK") {
                        if (_PopMthInterestByCompRp.wRecordCount > 0) {
                            UcPopUpControlObject.pObject = new List<object>(_PopMthInterestByCompRp.wLst);
                            UcPopUpControlObject.pToCurrCode = SelectedCurrency;
                            PopUp_page(UcPopUpControlObject);
                        } else {
                            ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                        }
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _PopMthInterestByCompRp.msg);
                    }

                    #endregion PopCS_CI_M_Amount

                    break;

                case "PopCS_CI_CREDITAMT_Amount":

                    #region PopCS_CI_CREDITAMT_Amount

                    GetAgentCredit_AgentSummaryRp _PopCS_CI_CREDITAMT_AmountData = __repository.GetAgentCredit_AgentSummary(new GetAgentCapitalRt { pAgentCodeIn = UcPopUpControlObject.pValue, pCurrCode = SelectedCurrency });
                    if (_PopCS_CI_CREDITAMT_AmountData.wRecordCount > 0) {
                        UcPopUpControlObject.pObject = new List<object>(_PopCS_CI_CREDITAMT_AmountData.wLst);
                        PopUp_page(UcPopUpControlObject);
                    } else {
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }

                    #endregion PopCS_CI_CREDITAMT_Amount

                    break;
                case "Dev_PopCS_CI_wTTLIOUPenalty":
                    var wTTLIOUPenaltyDataSet = new List<object>(Call_GetAgentSummaryCredit_IOUPenalty_V2(UcPopUpControlObject.pValue, 'Y', "IOU", SelectedCurrency).wLst);
                    UcPopUpControlObject.pObject = wTTLIOUPenaltyDataSet;
                    PopUp_page(UcPopUpControlObject);

                    break;

                case "Dev_PopCS_CI_wTTLIOUPenalty_F":
                    var wTTLIOUPenalty_FDataSet = new List<object>(Call_GetAgentSummaryCredit_IOUPenalty_V2(UcPopUpControlObject.pValue, 'Y', "F", SelectedCurrency).wLst);
                    UcPopUpControlObject.pObject = wTTLIOUPenalty_FDataSet;
                    PopUp_page(UcPopUpControlObject);
                    break;

                case "Dev_PopCS_CI_wTTLIOUPenalty_Y":
                    var wTTLIOUPenalty_YDataSet = new List<object>(Call_GetAgentSummaryCredit_IOUPenalty_V2(UcPopUpControlObject.pValue, 'Y', "Y", SelectedCurrency).wLst);
                    UcPopUpControlObject.pObject = wTTLIOUPenalty_YDataSet;
                    PopUp_page(UcPopUpControlObject);
                    break;

                case "Dev_PopCS_CI_wIOUPenalty":
                    var wIOUPenaltyDataSet = new List<object>(Call_GetAgentSummaryCredit_IOUPenalty_V2(UcPopUpControlObject.pValue, 'N', "IOU", SelectedCurrency).wLst);
                    UcPopUpControlObject.pObject = wIOUPenaltyDataSet;
                    PopUp_page(UcPopUpControlObject);

                    break;
                case "Dev_PopCS_CI_wTTLIOUPenalty_CH"://OP#38950 新增現金M單利息到期日  
                    var wTTLIOUPenalty_CHDataSet = new List<object>(Call_GetAgentSummaryCredit_IOUPenalty_V2(UcPopUpControlObject.pValue, 'Y', "CH", SelectedCurrency).wLst);
                    UcPopUpControlObject.pObject = wTTLIOUPenalty_CHDataSet;
                    PopUp_page(UcPopUpControlObject);

                    break;
                case "Dev_PopCS_CI_wIOUPenalty_CH"://OP#38950 新增現金M單利息到期日  
                    var wIOUPenalty_CHDataSet = new List<object>(Call_GetAgentSummaryCredit_IOUPenalty_V2(UcPopUpControlObject.pValue, 'N', "CH", SelectedCurrency).wLst);
                    UcPopUpControlObject.pObject = wIOUPenalty_CHDataSet;
                    PopUp_page(UcPopUpControlObject);

                    break;
                case "Dev_PopCS_CI_wIOUPenalty_F":
                    var wIOUPenalty_FDataSet = new List<object>(Call_GetAgentSummaryCredit_IOUPenalty_V2(UcPopUpControlObject.pValue, 'N', "F", SelectedCurrency).wLst);
                    UcPopUpControlObject.pObject = wIOUPenalty_FDataSet;
                    PopUp_page(UcPopUpControlObject);
                    break;

                case "Dev_PopCS_CI_wIOUPenalty_Y":
                    var wIOUPenalty_YDataSet = new List<object>(Call_GetAgentSummaryCredit_IOUPenalty_V2(UcPopUpControlObject.pValue, 'N', "Y", SelectedCurrency).wLst);
                    UcPopUpControlObject.pObject = wIOUPenalty_YDataSet;
                    PopUp_page(UcPopUpControlObject);
                    break;
                    #endregion Credit Popup
            }
        }

        #endregion

        #region private function

        private void ShowCreditFilter() {
            IsShowCreditFilter = !IsShowCreditFilter;
        }
        private void ShowIOUTraceFilter() {
            IsShowIOUTraceFilter = !IsShowIOUTraceFilter;
        }

        private void OnSearchCreditCommand() {

        }

        private void OnSearchIOUTraceCommand() {
            AllIOUTrace_UcPagerVM.PageNum = 1;
        }

        private void __UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                    if (sender.Equals(AllIOUTrace_UcPagerVM))
                        Load_AgentSummary_ALLIOUTrace(AgentCodeIn);
                    else if (sender.Equals(AgentPaymentSolution_UcPagerVM))
                        LoadAgentPaymentSolution(AgentCodeIn);
                    break;
            }
        }

        private void UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    if (sender.Equals(AllIOUTrace_UcPagerVM))
                        Load_AgentSummary_ALLIOUTrace(this.AgentCodeIn);
                    else if (sender.Equals(AgentPaymentSolution_UcPagerVM))
                        LoadAgentPaymentSolution(this.AgentCodeIn);
                    else if (sender.Equals(AgentCreditTranList_UcPagerVM))
                        LoadAgentCreditControl(this.AgentCodeIn);
                    break;
            }
        }

        private Base.BaseService.GetAgentSummaryCredit_UpLvl_Dtl_V3Rp Call_GetAgentSummaryCredit_UpLvl_Dtl_V3(string pAgentCodeIn, char pIsUpAgent, string pType, string pMode) {
            return GetAgentSummaryCredit_UpLvl_Dtl_V3(new Base.BaseService.GetAgentSummaryCredit_UpLvl_Dtl_V3Rt() {
                pAgentCodeIn = pAgentCodeIn,
                pIsUpAgent = pIsUpAgent,
                pType = pType,
                pMode = pMode,
                pCurrCode = SelectedCurrency

            });
        }

        //private Base.BaseService.GetAgentSummaryCredit_UpLvl_Dtl_V2Rp Call_GetAgentSummaryCredit_UpLvl_Dtl_V2(string pAgentCodeIn, char pIsUpAgent, string pType, string pMode) {
        //    return GetAgentSummaryCredit_UpLvl_Dtl_V2(new Base.BaseService.GetAgentSummaryCredit_UpLvl_Dtl_V2Rt() {
        //        pAgentCodeIn = pAgentCodeIn,
        //        pIsUpAgent = pIsUpAgent,
        //        pType = pType,
        //        pMode = pMode,

        //    });
        //}

        private Base.BaseService.GetAgentSummaryCredit_IOUPenalty_V2Rp Call_GetAgentSummaryCredit_IOUPenalty_V2(string pAgentCodeIn, char pIsUpAgent, string pMType, string pToCurrCode) {
            var rt = new Base.BaseService.GetAgentSummaryCredit_IOUPenalty_V2Rt() {
                pAgentCodeIn = pAgentCodeIn,
                pIsUpAgent = pIsUpAgent,
                pMType = pMType,
                pCurrCode = pToCurrCode
            };
            return GetAgentSummaryCredit_IOUPenalty_V2(rt);
        }

        private void LoadAgentCreditControlPieChart() {
            List<ChartPieModel> _agentCreditList = new List<ChartPieModel>();
            //根據信貸額概況V2的數值做計算
            Base.BaseService.GetAgentSummaryCredit_UpLvl_V3Result _pData = AgentSummaryCredit_Summary_UpLv_V3.FirstOrDefault();

            decimal _selfCredit = _pData.wOutstanding_CAP + _pData.wOutstanding_MTH + _pData.wOutstanding_MASTER + _pData.wOutstanding_CREDIT + _pData.wOutstanding_IOU + _pData.wOutstanding_CIO;
            decimal _ttlCredit = _pData.wTTLOutstanding_CAP + _pData.wTTLOutstanding_MTH + _pData.wTTLOutstanding_MASTER + _pData.wTTLOutstanding_CREDIT + _pData.wTTLOutstanding_IOU + _pData.wTTLOutstanding_CIO;
            decimal _uagentCredit = _ttlCredit - _selfCredit;
            if (_ttlCredit > 0) {
                _agentCreditList.Add(new ChartPieModel {
                    wPercent = _selfCredit / _ttlCredit,
                    wPointName = Lang.txtSelf,
                    wSubDesc = string.Format("{0:P0}", (_ttlCredit == 0) ? 0 : (_selfCredit / _ttlCredit)),
                    wLastDesc = string.Format("{0:F0}{1}", (_selfCredit / 10000).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT), Lang.global_txt10k)
                });

                _agentCreditList.Add(new ChartPieModel {
                    wPercent = _uagentCredit / _ttlCredit,
                    wPointName = Lang.txtULAcc,
                    wSubDesc = string.Format("{0:P0}", (_ttlCredit == 0) ? 0 : (_uagentCredit / _ttlCredit)),
                    wLastDesc = string.Format("{0:F0}{1}", (_uagentCredit / 10000).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT), Lang.global_txt10k)
                });
            }

            UcChartPieAgentCreditTranVM.PieDataList = _agentCreditList;
        }

        private void OnSearchTypeCommand(string pAgentCodeIn) {
            CreatePopup(
                typeof(Agent.Popup.View.PopupByCageItemView), "",
                new ModelBase() { bAgentCodeIn = pAgentCodeIn, bMsg = "AgentCredit" },
                true,
                ActionType.NONE);
        }

        private void Show_Detail(string DetailTitle) {
            switch (DetailTitle) {
                case "AGENTCREDITTRAN":
                    IsShowAgentCreditTran = !IsShowAgentCreditTran;
                    if (IsShowAgentCreditTran) {
                        LoadAgentCreditControl(AgentCodeIn);
                    }
                    break;
                case "AGENTPAYMENTSOLUTION":
                    IsShowAgentPaymentSolution = !IsShowAgentPaymentSolution;
                    if (IsShowAgentPaymentSolution) {
                        LoadAgentPaymentSolution(AgentCodeIn);
                    }

                    break;
                case "AGENTSUMMARY_ALLIOUTRACE":
                    IsShowAgentSummary_AllIOUTrace = !IsShowAgentSummary_AllIOUTrace;
                    if (IsShowAgentSummary_AllIOUTrace) {
                        Load_AgentSummary_ALLIOUTrace(AgentCodeIn);
                    }
                    break;
                default:
                    break;
            }

        }
        #endregion
    }
}
