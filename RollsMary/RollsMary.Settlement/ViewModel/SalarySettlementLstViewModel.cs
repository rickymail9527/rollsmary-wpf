using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Settlement.Service;
using RollsMary.Settlement.SettlementService;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;
using System.Windows.Input;

namespace RollsMary.Settlement.ViewModel {
    public class SalarySettlementLstViewModel : ViewModelBase {
        public override void Cleanup() {
            if (_spvm != null) {
                _spvm.UcCompanyVM.PropertyChanged -= UcCompanyVM_PropertyChanged;
                _spvm.PropertyChanged -= _spvm_PropertyChanged;
                _spvm.Cleanup();
            }
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<SalarySettlementLstViewModel>(TypeKey);
        }

        #region properties

        private ISettlementRepository __repository;
        private string __isOverseaLocation = "N";
        private string __createRec = "";
        private string __isRefresh = "N";
        private string __tryRunMode = "0";
        private string __locationGrp = "";
        private decimal __pointFxRate;
        private bool __isRefreshRate = false;
        private bool __isReInsertDate = false;
        private decimal? __fxRate_ForeignToHKD;
        private ENUM_PRINT_TYPE __selectedPrintType = ENUM_PRINT_TYPE.SalarySummary;

        #endregion properties

        #region Constructor

        public SalarySettlementLstViewModel(ISettlementRepository repository) {
            __repository = repository;
            ConfirmCommand = new RelayCommand(OnConfirmCommand);
            SalarySummaryCommand = new RelayCommand(OnSalarySummaryCommand);
            SalarySummaryDtlCommand = new RelayCommand(OnSalarySummaryDtlCommand);
            SalarySummaryTryRunCommand = new RelayCommand(OnSalarySummaryTryRunCommand);
            SalarySummaryTryDtlRunCommand = new RelayCommand(OnSalarySummaryDtlTryRunCommand);
            GetEasyBetMthEndInfoCommand = new RelayCommand(OnGetEasyBetMthEndInfoCommand);
            GetRptMthEndEasyBetCommand = new RelayCommand(OnGetRptMthEndEasyBetCommand);
            SetEasyBetMthEndSettleCommand = new RelayCommand(OnSetEasyBetMthEndSettleCommand);
            RefreshCommand = new RelayCommand(OnRefreshCommand);
            RefreshFxRateCommand = new RelayCommand(OnRefreshFxRateCommand);
        }

        #endregion Constructor

        #region getter and setter

        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<SearchPanelModel>();
                    //地區
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.Company,
                        pVisibility = true,
                        pSeq = 1,
                        pCompIsShowComp = false,
                        pCompIsShowDropDownComp = false,
                        pCompIsShowCurrCode = false,
                        pParentPanel = ParentPanel.NormalPanel
                    });
                    //戶口
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.AgentCode,
                        pVisibility = true,
                        pSeq = 2,
                        pAgentCode_Text = Lang.global_txtAgent,
                        pParentPanel = ParentPanel.NormalPanel
                    });
                    //週期
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.Text1,
                        pVisibility = true,
                        pSeq = 3,
                        pText_Text = Lang.wYearMth,
                        pText_Type = TextType.YEARMTH,
                        pParentPanel = ParentPanel.NormalPanel
                    });
                    _spvm.UcCompanyVM.wLocationText = Lang.txtArea;
                    _spvm.UcCompanyVM.IsShowCage = false;
                    _spvm.PropertyChanged += _spvm_PropertyChanged;
                    _spvm.UcCompanyVM.PropertyChanged += UcCompanyVM_PropertyChanged;
                }
                return _spvm;
            }
        }

        private Visibility _VisSpMthEndStatus = Visibility.Collapsed;
        public Visibility VisSpMthEndStatus { get { return _VisSpMthEndStatus; } set { Set(() => VisSpMthEndStatus, ref _VisSpMthEndStatus, value); } }

        private Visibility _VisTelebetMthEndStatus = Visibility.Collapsed;
        public Visibility VisTelebetMthEndStatus { get { return _VisTelebetMthEndStatus; } set { Set(() => VisTelebetMthEndStatus, ref _VisTelebetMthEndStatus, value); } }


        private bool _IsConfirmChecked = false;
        public bool IsConfirmChecked { get { return _IsConfirmChecked; } set { Set(() => IsConfirmChecked, ref _IsConfirmChecked, value); } }

        private bool _IsSalCreEnalble = true;
        public bool IsSalCreEnalble { get { return _IsSalCreEnalble; } set { Set(() => IsSalCreEnalble, ref _IsSalCreEnalble, value); } }

        private bool _IsSalSumEnalble = true;
        public bool IsSalSumEnalble { get { return _IsSalSumEnalble; } set { Set(() => IsSalSumEnalble, ref _IsSalSumEnalble, value); } }

        private bool _IsSalDtlEnalble = true;
        public bool IsSalDtlEnalble { get { return _IsSalDtlEnalble; } set { Set(() => IsSalDtlEnalble, ref _IsSalDtlEnalble, value); } }

        private bool _IsTelebetPrepareEnable = true;
        public bool IsTelebetPrepareEnable { get { return _IsTelebetPrepareEnable; } set { Set(() => IsTelebetPrepareEnable, ref _IsTelebetPrepareEnable, value); } }

        private bool _IsTelebetRptEnable = true;
        public bool IsTelebetRptEnable { get { return _IsTelebetRptEnable; } set { Set(() => IsTelebetRptEnable, ref _IsTelebetRptEnable, value); } }

        private bool _IsTelebetSettleEnable = false;
        public bool IsTelebetSettleEnable { get { return _IsTelebetSettleEnable; } set { Set(() => IsTelebetSettleEnable, ref _IsTelebetSettleEnable, value); } }


        private string _wUpdBy;
        public string wUpdBy { get { return _wUpdBy; } set { Set(() => wUpdBy, ref _wUpdBy, value); } }

        private string _wStartDateTime;
        public string wStartDateTime { get { return _wStartDateTime; } set { Set(() => wStartDateTime, ref _wStartDateTime, value); } }

        private string _wEndDateTime;
        public string wEndDateTime { get { return _wEndDateTime; } set { Set(() => wEndDateTime, ref _wEndDateTime, value); } }

        private string _wTelebetUpdBy;
        public string wTelebetUpdBy { get { return _wTelebetUpdBy; } set { Set(() => wTelebetUpdBy, ref _wTelebetUpdBy, value); } }

        private string _wTelebetStartDateTime;
        public string wTelebetStartDateTime { get { return _wTelebetStartDateTime; } set { Set(() => wTelebetStartDateTime, ref _wTelebetStartDateTime, value); } }

        private string _wTelebetEndDateTime;
        public string wTelebetEndDateTime { get { return _wTelebetEndDateTime; } set { Set(() => wTelebetEndDateTime, ref _wTelebetEndDateTime, value); } }

        private bool _IsConfirmTryRunChecked = false;
        public bool IsConfirmTryRunChecked { get { return _IsConfirmTryRunChecked; } set { Set(() => IsConfirmTryRunChecked, ref _IsConfirmTryRunChecked, value); } }

        private bool _IsConfirmEnable = true;
        public bool IsConfirmEnable { get { return _IsConfirmEnable; } set { Set(() => IsConfirmEnable, ref _IsConfirmEnable, value); } }

        private bool _IsConfirmTryRunEnable = true;
        public bool IsConfirmTryRunEnable { get { return _IsConfirmTryRunEnable; } set { Set(() => IsConfirmTryRunEnable, ref _IsConfirmTryRunEnable, value); } }

        private bool _IsSalCreTryRunEnalble = true;
        public bool IsSalCreTryRunEnalble { get { return _IsSalCreTryRunEnalble; } set { Set(() => IsSalCreTryRunEnalble, ref _IsSalCreTryRunEnalble, value); } }

        private bool _IsSalSumTryRunEnalble = true;
        public bool IsSalSumTryRunEnalble { get { return _IsSalSumTryRunEnalble; } set { Set(() => IsSalSumTryRunEnalble, ref _IsSalSumTryRunEnalble, value); } }

        private bool _IsSalDtlTryRunEnalble = true;
        public bool IsSalDtlTryRunEnalble { get { return _IsSalDtlTryRunEnalble; } set { Set(() => IsSalDtlTryRunEnalble, ref _IsSalDtlTryRunEnalble, value); } }

        private Visibility _VisSpMthEndStatusTryRun = Visibility.Visible;
        public Visibility VisSpMthEndStatusTryRun { get { return _VisSpMthEndStatusTryRun; } set { Set(() => VisSpMthEndStatusTryRun, ref _VisSpMthEndStatusTryRun, value); } }

        private string _wUpdByTryRun;
        public string wUpdByTryRun { get { return _wUpdByTryRun; } set { Set(() => wUpdByTryRun, ref _wUpdByTryRun, value); } }

        private string _wStartDateTimeTryRun;
        public string wStartDateTimeTryRun { get { return _wStartDateTimeTryRun; } set { Set(() => wStartDateTimeTryRun, ref _wStartDateTimeTryRun, value); } }

        private string _wEndDateTimeTryRun;
        public string wEndDateTimeTryRun { get { return _wEndDateTimeTryRun; } set { Set(() => wEndDateTimeTryRun, ref _wEndDateTimeTryRun, value); } }

        private Visibility _VisLvCurrList = Visibility.Collapsed;
        public Visibility VisLvCurrList { get { return _VisLvCurrList; } set { Set(() => VisLvCurrList, ref _VisLvCurrList, value); } }

        private Visibility _VisMthEndRateList = Visibility.Collapsed;
        public Visibility VisMthEndRateList { get { return _VisMthEndRateList; } set { Set(() => VisMthEndRateList, ref _VisMthEndRateList, value); } }

        private ObservableCollection<GetSettlementCurrListResult> _SettleCurrLst;
        public ObservableCollection<GetSettlementCurrListResult> SettleCurrLst { get { return _SettleCurrLst; } set { Set(() => SettleCurrLst, ref _SettleCurrLst, value); } }

        private DataList<GetMthEndFxRateResult> _MthEndFxRateLst;
        public DataList<GetMthEndFxRateResult> MthEndFxRateLst { get { return _MthEndFxRateLst; } set { Set(() => MthEndFxRateLst, ref _MthEndFxRateLst, value); } }

        private Visibility _VisMthEndNotSettled = Visibility.Visible;
        public Visibility VisMthEndNotSettled { get { return _VisMthEndNotSettled; } set { Set(() => VisMthEndNotSettled, ref _VisMthEndNotSettled, value); } }

        #endregion

        #region ICommand

        public ICommand ConfirmCommand { get; set; }

        public ICommand SalarySummaryCommand { get; set; }

        public ICommand SalarySummaryDtlCommand { get; set; }

        public ICommand SalarySummaryTryRunCommand { get; set; }

        public ICommand SalarySummaryTryDtlRunCommand { get; set; }

        public ICommand GetEasyBetMthEndInfoCommand { get; set; }

        public ICommand GetRptMthEndEasyBetCommand { get; set; }

        public ICommand SetEasyBetMthEndSettleCommand { get; set; }

        public ICommand RefreshCommand { get; set; }

        public ICommand RefreshFxRateCommand { get; set; }

        #endregion ICommand

        #region public functions

        public override void Set_ViewModel() {
            this.TitleName = Lang.typeSALARYSETTLEMENTLST_Core;
            FunctionCd = ViewModelCode.SALARYSETTLEMENTLST;
            //@@ModuleTitle = Lang.typeSALARYSETTLEMENTLST_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.ExportCommand, false);
            InitControl(true);
            base.Preload();
        }

        public override void Run_ResetCommand() {
            InitControl(false);
            base.Run_ResetCommand();
        }

        public async override void Run_DelCommand() {
            if (MessageBox.Show(Lang.global_txtAskConfirm + Lang.global_btnDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel) == MessageBoxResult.Cancel) {
                return;
            }
            try {
                IsBusy = true;
                spzDelMthEndInfoRt _rt = new spzDelMthEndInfoRt() {
                    pCompNo = LoginInfo.wCompNo,
                    pYearMth = _spvm.wText1,
                    pAgentCodeIn = "",
                    pLineGrp = LoginInfo.wLineGrp,
                    pLocationGrp = __locationGrp,
                    pProcessDel = "Y"
                };
                string _msg = await __repository.spzDelMthEndInfo(_rt);
                if (_msg == "OK") {
                    ShowMessage(DialogType.Information, Lang.global_msgDelSuccess);
                } else {
                    ShowMessage(DialogType.Error, _msg);
                }
                LoadMthEndRecInfo();
            } finally {
                IsBusy = false;
            }
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            if (pActionType == "TELB_EXPORT") {
                if (__selectedPrintType == ENUM_PRINT_TYPE.MthEndEasyBet) {
                    String strExtend = string.Format("pReport={0}&pYearMth={1}"
                                                   , "RETELEBTMTHRPT", _spvm.wText1);

                    Call_ExcelExport(strExtend, "RETELEBTMTHRPT");
                }
            } else if (pActionType == "TELB_GETDATA") {
                GetEasyBetMthEndInfo();
                LoadTelebetTranSettleServiceLog();
            } else if (pActionType == "TELB_SETTLE") {
                SetEasyBetMthEndSettle();
                LoadTelebetTranSettleServiceLog();
            } else {
                string _agentCodeIn = "";
                __locationGrp = "";
                if (_spvm.UcAgentCodeVM.wAgentCodeIn != null) _agentCodeIn = _spvm.UcAgentCodeVM.wAgentCodeIn;
                if (_spvm.UcCompanyVM.SelectedLocation != null) __locationGrp = _spvm.UcCompanyVM.SelectedLocation.wLocationGrp;
                __fxRate_ForeignToHKD = 0;

                // Save FxRate
                SaveMthEndFxRate();

                __locationGrp = __locationGrp == "" ? "All" : __locationGrp;

                if (__selectedPrintType == ENUM_PRINT_TYPE.SalarySummary) {
                    __createRec = IsConfirmChecked ? "Y" : "N";
                    if (__tryRunMode == "1") {
                        __createRec = IsConfirmTryRunChecked ? "Y" : "N";
                    }

                    if (_spvm.wText1 != null && _spvm.wText1.Length == 6) {
                        if (__createRec == "Y") {
                            GetMthEndInfoRt _rt = new GetMthEndInfoRt() {
                                pCompNo = LoginInfo.wCompNo,
                                pYearMth = _spvm.wText1,
                                pAgentCodeIn = "",
                                pLineGrp = LoginInfo.wLineGrp,
                                pTranType = "H",
                                pIsSummary = "Y",
                                pCreateRec = __createRec,
                                pTryRunMode = __tryRunMode,
                                pLocationGrp = __locationGrp,
                                pGlobalPointFxRate = __pointFxRate,
                                pFxRate_ForeignToHKD = __fxRate_ForeignToHKD,
                                pCurrFxRateLst = GetCurrFxRate().ToArray(),
                                pUpdBy = LoginInfo.wUserRid,
                            };
                            LoadMthEndInfo(_rt);
                        } else {
                            string strExtend = string.Format("pReport={0}&pYearMth={1}&pCompNo={2}&pLineGrp={3}&pUpdBy={4}&pRecSave={5}&pAgentCodeIns={6}&pTryRunMode={7}" +
                                                             "&pLocationGrp={8}&pGlobalPointFxRate={9}&pFxRate_ForeignToHKD={10}",
                                                             "RSALARYSETTLELSTRPT",
                                                                this._spvm.wText1, LoginInfo.wCompNo, LoginInfo.wLineGrp, (LoginInfo.wUserRid ?? 0).ToString(),
                                                                __createRec,
                                                                _agentCodeIn, __tryRunMode, __locationGrp, __pointFxRate, __fxRate_ForeignToHKD
                                                            );
                            Call_ExcelExport(strExtend, base.FunctionCd);
                        }
                    }
                } else if (__selectedPrintType == ENUM_PRINT_TYPE.SalaryDetails) {
                    if (_spvm.wText1.Length == 6) {
                        string strExtend = string.Format("pReport={0}&pYearMth={1}&pUpdBy={2}&pAgentCodeIns={3}&pLocationGrp={4}&pTryRunMode={5}",
                                            "rMthEndRptDetail",
                                            _spvm.wText1,
                                             (LoginInfo.wUserRid ?? 0).ToString(),
                                            _agentCodeIn,
                                            __locationGrp,
                                            (__tryRunMode == "1" ? "Y" : "N")
                                            );

                        Call_ExcelExport(strExtend, base.FunctionCd);
                    }
                }
            }
        }

        //public override void Run_ListViewExportCommand(object pListView) {
        //    base.Base_ListViewExport<spqGetSettlementCurrListResult>(pListView);
        //}



        #endregion public functions

        #region private functions

        void UcCompanyVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (_spvm.UcCompanyVM.SelectedLocation != null) {
                __isOverseaLocation = _spvm.UcCompanyVM.SelectedLocation.wIsOverseaLocation;
            }
            LoadMthEndRecInfo();
        }

        private void _spvm_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "wText1") {
                YearMthChange();
            }
        }

        private void YearMthChange() {
            if (_spvm.UcCompanyVM.SelectedLocation != null && _spvm.wText1.Length == 6) {
                LoadMthEndRecInfo();
                LoadTelebetTranSettleServiceLog();
            }
        }
        //flag用來區分是剛加載頁面還是重置頁面
        private void InitControl(bool flag) {
            _spvm.UcCompanyVM.SelectedLocation = _spvm.UcCompanyVM.LocationResult.Where(e => e.wLocation == LoginInfo.wLocation).FirstOrDefault();
            _spvm.UcCompanyVM.wLocation = "";
            _spvm.UcAgentCodeVM.Reset();
            _spvm.wText1 = LoginInfo.wInputDate.Value.AddMonths(-1).ToString(ConstantString.STR_DATE_YEARMTH);
            IsConfirmChecked = false;
            IsConfirmTryRunChecked = false;
            LoadTelebetTranSettleServiceLog();
            if (flag) {
                IsSalCreEnalble = false;
                IsSalCreTryRunEnalble = false;
            } else {
                LoadMthEndRecInfo();
            }
        }

        private async void LoadMthEndRecInfo() {
            if (_spvm.UcCompanyVM.SelectedLocation != null)
                __locationGrp = _spvm.UcCompanyVM.SelectedLocation.wLocationGrp;
            GetMthEndRecCountRt _rt = new GetMthEndRecCountRt() { pLocationGrp = __locationGrp, pYearMth = _spvm.wText1, pLineGrp = LoginInfo.wLineGrp };
            string[] _strArray = await __repository.GetMthEndRecCount(_rt);
            IsConfirmChecked = false;
            IsConfirmTryRunChecked = false;
            IsConfirmEnable = (Convert.ToInt32(_strArray[0]) == 0) ? true : false;
            IsConfirmTryRunEnable = (Convert.ToInt32(_strArray[0]) == 0) ? true : false;
            Set_CommandEnable(CommandLst.DelCommand, (Convert.ToInt32(_strArray[0]) == 0) ? false : true);
            __pointFxRate = Convert.ToDecimal(_strArray[2]);
            VisMthEndNotSettled = (Convert.ToInt32(_strArray[0]) == 0) ? Visibility.Visible : Visibility.Collapsed;
            if (_spvm.UcAgentCodeVM.wAgentCodeIn != null) {
                IsConfirmEnable = false;
                IsConfirmTryRunEnable = false;
            }
            LoadMthEndStatus();
            LoadCurrFxRate();
            LoadMthEndFxRate();
        }

        private async void LoadCurrFxRate() {
            if (SettleCurrLst != null) {
                SettleCurrLst.Clear();
            }
            VisLvCurrList = Visibility.Collapsed;
            VisMthEndRateList = Visibility.Collapsed;
            if ((IsConfirmChecked || IsConfirmTryRunChecked) && IsConfirmEnable) {
                try {
                    IsBusy = true;
                    string _loationGrp = "";
                    if (_spvm.UcCompanyVM.SelectedLocation != null) {
                        _loationGrp = _spvm.UcCompanyVM.SelectedLocation.wLocationGrp;
                    }
                    GetSettlementCurrLstRt _rt = new GetSettlementCurrLstRt() { pLocationGrp = _loationGrp, pSettlePeriod = _spvm.wText1, pAgentCodeIn = "" };
                    GetSettlementCurrLstRp _u = await __repository.GetSettlementCurrLst(_rt);
                    if (_u.msg == "OK") {
                        if (_u.wRecordCount > 0) {
                            SettleCurrLst = new ObservableCollection<GetSettlementCurrListResult>(_u.wLst);
                            VisLvCurrList = Visibility.Visible;
                        }
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                    }
                } finally {
                    IsBusy = false;
                }

            }
        }

        private async void LoadMthEndFxRate() {
            if (MthEndFxRateLst != null) {
                MthEndFxRateLst.Clear();
            }
            VisLvCurrList = Visibility.Collapsed;
            VisMthEndRateList = Visibility.Collapsed;
            if ((IsConfirmChecked || IsConfirmTryRunChecked) && IsConfirmEnable) {
                try {
                    IsBusy = true;
                    string _loationGrp = "";
                    char _GenRec = 'N';
                    __isReInsertDate = false;

                    if (_spvm.UcCompanyVM.SelectedLocation != null) {
                        _loationGrp = _spvm.UcCompanyVM.SelectedLocation.wLocationGrp;
                    }

                    if (__isRefreshRate) {
                        _GenRec = 'Y';
                        __isReInsertDate = true;
                        __isRefreshRate = false;
                    }

                    GetMthEndFxRateRt _rt = new GetMthEndFxRateRt() { pLocationGrp = _loationGrp, pSettlePeriod = _spvm.wText1, pAgentCodeIn = "", pGenRec = _GenRec, pType = MthEndFxRateType.MTH_END_SETTLE.ToString(), pCurrCode = "" };
                    GetMthEndFxRateRp _u = await __repository.GetMthEndFxRate(_rt);
                    if (_u.msg == "OK") {
                        if (_u.wRecordCount > 0) {
                            MthEndFxRateLst = new DataList<GetMthEndFxRateResult>(_u.wLst);
                            VisMthEndRateList = Visibility.Visible;
                        }
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                    }
                } finally {
                    IsBusy = false;
                }

            }
        }

        private void SaveMthEndFxRate() {
            if (MthEndFxRateLst != null) {
                if (MthEndFxRateLst.Count > 0) {
                    char _ActionType = __isReInsertDate ? 'I' : 'U';

                    DataList<GetMthEndFxRateResult> UpdateData = MthEndFxRateLst.GetChange();
                    foreach (var item in UpdateData) {
                        item.wUpdBy = UpdateUserRid ?? 0;
                    }

                    SetMthEndFxRateRt _pRt = new SetMthEndFxRateRt() {
                        bMainCompNo = LoginInfo.wCompMainNo,
                        bActionType = _ActionType,
                        pData = UpdateData.ToArray(),
                        pLocationGrp = _spvm.UcCompanyVM.SelectedLocation.wLocationGrp,
                        pType = MthEndFxRateType.MTH_END_SETTLE.ToString(),
                        pSettlePeriod = _spvm.wText1
                    };

                    SetMthEndFxRateRp _u = __repository.SetMthEndFxRate(_pRt);
                }
            }
        }

        private async void LoadMthEndInfo(GetMthEndInfoRt pRt) {
            GetMthEndInfoRp _u = await __repository.GetMthEndInfo(pRt);
            if (_u.msg == "OK") {
                __locationGrp = "";
                if (_spvm.UcCompanyVM.SelectedLocation != null) __locationGrp = _spvm.UcCompanyVM.SelectedLocation.wLocationGrp;
                __fxRate_ForeignToHKD = 0;
                if (__createRec == "Y") {
                    IsConfirmChecked = false;
                    IsConfirmTryRunChecked = false;
                    OnConfirmCommand();
                    LoadMthEndStatus();
                }
            } else {
                ShowMessage(DialogType.Error, _u.msg);
            }
        }

        private async void LoadMthEndStatus() {
            try {
                IsBusy = true;
                string _agentCodeIn = "";
                if (_spvm.UcAgentCodeVM.wAgentCodeIn != null) _agentCodeIn = _spvm.UcAgentCodeVM.wAgentCodeIn;

                wStartDateTime = wEndDateTime = wUpdBy = wStartDateTimeTryRun = wEndDateTimeTryRun = wUpdByTryRun = "";
                if (_spvm.UcCompanyVM.SelectedLocation != null)
                    __locationGrp = _spvm.UcCompanyVM.SelectedLocation.wLocationGrp;
                GetMthEndServiceLogRt _rt = new GetMthEndServiceLogRt() { pLocationGrp = __locationGrp == "" ? "All" : __locationGrp, pYearMth = _spvm.wText1, pLineGrp = LoginInfo.wLineGrp, pAgentCodeIn = _agentCodeIn };
                GetMthEndServiceLogRp _u = await __repository.GetMthEndServiceLog(_rt);
                List<GetMthEndServiceLogResult> _data = _u.wLst.ToList();
                if (_data.Where(e => e.wTryRun == '0').Count() > 0) {
                    GetMthEndServiceLogResult _dataDtl = _data.Where(q => q.wTryRun == '0').OrderByDescending(q => q.wStartDateTime).FirstOrDefault();
                    string _startDateTime = "";
                    string _endDateTime = Lang.txtInProgress;
                    if (_dataDtl.wStartDateTime != null)
                        _startDateTime = _dataDtl.wStartDateTime.Value.ToString(ConstantString.STR_DATEMINUTE);

                    if (_dataDtl.wEndDateTime != null)
                        _endDateTime = _dataDtl.wEndDateTime.Value.ToString(ConstantString.STR_DATEMINUTE);

                    VisSpMthEndStatus = Visibility.Visible;
                    wUpdBy = _dataDtl.wUpdByName;
                    wStartDateTime = _startDateTime;
                    wEndDateTime = _endDateTime;
                    if (_endDateTime != Lang.txtInProgress && __isRefresh == "Y") {
                        YearMthChange();
                    }
                } else {
                    VisSpMthEndStatus = Visibility.Collapsed;
                }
                if (_data.Where(e => e.wTryRun == '1').Count() > 0) {
                    GetMthEndServiceLogResult _dataDtl = _data.Where(q => q.wTryRun == '1').OrderByDescending(q => q.wStartDateTime).FirstOrDefault();
                    string _startDateTime = "";
                    string _endDateTime = Lang.txtInProgress;
                    if (_dataDtl.wStartDateTime != null)
                        _startDateTime = _dataDtl.wStartDateTime.Value.ToString(ConstantString.STR_DATEMINUTE);

                    if (_dataDtl.wEndDateTime != null)
                        _endDateTime = _dataDtl.wEndDateTime.Value.ToString(ConstantString.STR_DATEMINUTE);

                    VisSpMthEndStatusTryRun = Visibility.Visible;
                    wUpdByTryRun = _dataDtl.wUpdByName;
                    wStartDateTimeTryRun = _startDateTime;
                    wEndDateTimeTryRun = _endDateTime;
                } else {
                    VisSpMthEndStatusTryRun = Visibility.Collapsed;
                }
                __isRefresh = "N";
            } finally {
                IsBusy = false;
            }
        }

        private async void LoadTelebetTranSettleServiceLog() {
            try {
                IsBusy = true;
                GetServiceLogRt _rt = new GetServiceLogRt() { pLocationGrp = "ALL", pYearMth = _spvm.wText1, pLineGrp = LoginInfo.wLineGrp, pAgentCodeIn = "", pProcessName = "spa.SetQueProcsEasyBetSettle" };
                GetServiceLogRp _u = await __repository.GetServiceLog(_rt);
                List<GetServiceLogResult> _data = _u.wLst.ToList();
                IsTelebetPrepareEnable = true;
                if (_data.Count() > 0) {
                    GetServiceLogResult _dataDtl = _data.OrderByDescending(q => q.wStartDateTime).FirstOrDefault();
                    string _startDateTime = "";
                    string _endDateTime = Lang.txtInProgress;
                    if (_dataDtl.wStartDateTime != null)
                        _startDateTime = _dataDtl.wStartDateTime.Value.ToString(ConstantString.STR_DATEMINUTE);

                    if (_dataDtl.wEndDateTime != null)
                        _endDateTime = _dataDtl.wEndDateTime.Value.ToString(ConstantString.STR_DATEMINUTE);

                    VisTelebetMthEndStatus = Visibility.Visible;
                    IsTelebetSettleEnable = false;
                    IsTelebetPrepareEnable = false;
                    wTelebetUpdBy = _dataDtl.wUpdByName;
                    wTelebetStartDateTime = _startDateTime;
                    wTelebetEndDateTime = _endDateTime;

                } else {
                    IsTelebetSettleEnable = false;
                    _rt = new GetServiceLogRt() { pLocationGrp = "ALL", pYearMth = _spvm.wText1, pLineGrp = LoginInfo.wLineGrp, pAgentCodeIn = "", pProcessName = "spa.SetEasyBetMthEndInfo" };
                    _u = await __repository.GetServiceLog(_rt);
                    _data = _u.wLst.ToList();
                    if (_data.Count() > 0) {
                        GetServiceLogResult _dataDtl = _data.OrderByDescending(q => q.wStartDateTime).FirstOrDefault();
                        string _startDateTime = "";
                        string _endDateTime = Lang.txtInProgress;
                        if (_dataDtl.wStartDateTime != null)
                            _startDateTime = _dataDtl.wStartDateTime.Value.ToString(ConstantString.STR_DATEMINUTE);

                        if (_dataDtl.wEndDateTime != null)
                            _endDateTime = _dataDtl.wEndDateTime.Value.ToString(ConstantString.STR_DATEMINUTE);

                        VisTelebetMthEndStatus = Visibility.Visible;
                        wTelebetUpdBy = _dataDtl.wUpdByName;
                        wTelebetStartDateTime = _startDateTime;
                        wTelebetEndDateTime = _endDateTime;
                        IsTelebetPrepareEnable = true;
                        IsTelebetSettleEnable = true;
                    }
                }
            } finally {
                IsBusy = false;
            }
        }

        private async void CheckSettleItemFinish() {
            try {
                IsBusy = true;
                CheckSettleItemFinishRt _rt = new CheckSettleItemFinishRt() { pYearMth = _spvm.wText1, pLineGrp = LoginInfo.wLineGrp };
                bool _finish = await __repository.CheckSettleItemFinish(_rt);
                if (IsConfirmChecked || IsConfirmTryRunChecked && VisLvCurrList == Visibility.Visible) {
                    List<GetSettlementCurrListResult> _Lst = new List<GetSettlementCurrListResult>();
                    if (SettleCurrLst != null) {
                        _Lst = SettleCurrLst.ToList();
                    }
                    foreach (GetSettlementCurrListResult _data in _Lst) {
                        if ((_data.wFxRate != 1 && _data.wFxRateDivide != 1) || _data.wFxRate == 0 || _data.wFxRateDivide == 0) {
                            MessageBox.Show(Lang.global_msgInfoSettleItemSetFxRate, Lang.txtError, MessageBoxButton.OK);
                            return;
                        }
                    }
                }
                if (_finish == true) {
                    if (MessageBox.Show(Lang.txtConfirmSettleTran + " ?", Lang.global_txtAskConfirm, MessageBoxButton.OKCancel) != MessageBoxResult.OK) {
                        return;
                    } else {
                        IsSalCreEnalble = false;
                        IsSalCreTryRunEnalble = false;
                        //AcsShared.CheckBeforeProcess(this, __updByActionCode, AcsPageAction.Print);
                        Check_ActionCodeProcess("EXPORT", new ModelBase() { });
                    }
                } else {
                    MessageBox.Show(Lang.global_msgInfoSettleItemSetNotFinish, Lang.txtError, MessageBoxButton.OK);
                    return;
                }
            } finally {
                IsBusy = false;
            }

        }

        private void OnConfirmCommand() {
            if (string.Compare(_spvm.wText1, "201604") >= 0) {
                LoadMthEndFxRate();
            } else {
                LoadCurrFxRate();
            }

            IsSalCreEnalble = IsConfirmChecked ? true : false;
            IsSalSumEnalble = IsConfirmChecked ? false : true;
            IsSalDtlEnalble = IsConfirmChecked ? false : true;
            if (IsConfirmTryRunEnable == true) {
                IsSalCreTryRunEnalble = IsConfirmTryRunChecked ? true : false;
                IsSalSumTryRunEnalble = IsConfirmTryRunChecked ? false : true;
                IsSalDtlTryRunEnalble = IsConfirmTryRunChecked ? false : true;
            } else {
                IsSalCreTryRunEnalble = false;
                IsSalSumTryRunEnalble = true;
                IsSalDtlTryRunEnalble = true;
            }
        }

        private void OnSalarySummaryCommand() {
            __selectedPrintType = ENUM_PRINT_TYPE.SalarySummary;
            __tryRunMode = "0";
            if (IsConfirmChecked) {
                CheckSettleItemFinish();
            } else {
                __createRec = IsConfirmChecked ? "Y" : "N";
                Check_ActionCodeProcess("EXPORT", new ModelBase() { });
            }
        }

        private void OnSalarySummaryDtlCommand() {
            __tryRunMode = "0";
            __selectedPrintType = ENUM_PRINT_TYPE.SalaryDetails;
            if (IsConfirmChecked) {
                if (MessageBox.Show(Lang.txtConfirmSettleTran, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel) != MessageBoxResult.OK) {
                    return;
                } else {
                    //AcsShared.CheckBeforeProcess(this, __updByActionCode, AcsPageAction.Print);
                    Check_ActionCodeProcess("EXPORT", new ModelBase() { });
                }
            } else {
                //AcsShared.CheckBeforeProcess(this, __updByActionCode, AcsPageAction.Print);
                Check_ActionCodeProcess("EXPORT", new ModelBase() { });
            }
        }

        private void OnSalarySummaryTryRunCommand() {
            __selectedPrintType = ENUM_PRINT_TYPE.SalarySummary;
            __tryRunMode = "1";
            if (IsConfirmTryRunChecked) {
                CheckSettleItemFinish();
            } else {
                __createRec = IsConfirmTryRunChecked ? "Y" : "N";
                //AcsShared.CheckBeforeProcess(this, __updByActionCode, ((__createRec == "Y") ? AcsPageAction.New : AcsPageAction.Print));
                Check_ActionCodeProcess("EXPORT", new ModelBase() { });
            }
        }

        private void OnSalarySummaryDtlTryRunCommand() {
            __tryRunMode = "1";
            __selectedPrintType = ENUM_PRINT_TYPE.SalaryDetails;
            if (IsConfirmTryRunChecked) {
                if (MessageBox.Show(Lang.txtConfirmSettleTranTryRun, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel) != MessageBoxResult.OK) {
                    return;
                } else {
                    //AcsShared.CheckBeforeProcess(this, __updByActionCode, AcsPageAction.Print);
                    Check_ActionCodeProcess("EXPORT", new ModelBase() { });
                }
            } else {
                //AcsShared.CheckBeforeProcess(this, __updByActionCode, AcsPageAction.Print);
                Check_ActionCodeProcess("EXPORT", new ModelBase() { });
            }
        }

        private void OnGetEasyBetMthEndInfoCommand() {
            Check_ActionCodeProcess("TELB_GETDATA", new ModelBase() { });
        }

        private void OnGetRptMthEndEasyBetCommand() {
            __selectedPrintType = ENUM_PRINT_TYPE.MthEndEasyBet;
            Check_ActionCodeProcess("TELB_EXPORT", new ModelBase() { });
        }

        private void OnSetEasyBetMthEndSettleCommand() {
            Check_ActionCodeProcess("TELB_SETTLE", new ModelBase() { });
        }

        private async void SetEasyBetMthEndSettle() {
            int _rowCompNo = (LoginInfo.wLineGrp == "") ? LoginInfo.wCompNo : LoginInfo.wCompMainNo;
            string _rowCageCodeIn = (LoginInfo.wLineGrp == "") ? LoginInfo.wCageCodeIn : LoginInfo.wCageMainCodeIn;

            var _rt = new SetEasyBetMthEndSettleRt() {
                pYearMth = _spvm.wText1,
                bMainCompNo = LoginInfo.wCompMainNo,
                bMainCageCodeIn = LoginInfo.wCageCodeIn,
                bMainCounter = LoginInfo.wCounter,
                pUpdBy = base.UpdateUserRid ?? 0,
                bUserLineGrp = LoginInfo.wLineGrp
            };
            try {
                IsBusy = true;
                string _msg = await __repository.SetEasyBetMthEndSettle(_rt);
                if (_msg == "OK") {

                } else {
                    ShowMessage(DialogType.Error, _msg);
                }
            } finally {
                IsBusy = false;
            }
        }

        private void OnRefreshCommand() {
            __isRefresh = "Y";
            LoadMthEndStatus();
        }

        private void OnRefreshFxRateCommand() {
            __isRefreshRate = true;
            LoadMthEndFxRate();
        }

        private List<eCurrFxRate> GetCurrFxRate() {
            List<eCurrFxRate> _rtn = new List<eCurrFxRate>();
            if (string.Compare(_spvm.wText1, "201604") >= 0) {
                List<GetMthEndFxRateResult> _rateLst = new List<GetMthEndFxRateResult>();
                if (MthEndFxRateLst != null) {
                    _rateLst = MthEndFxRateLst.ToList();
                }
                foreach (GetMthEndFxRateResult _data in _rateLst) {
                    _rtn.Add(new eCurrFxRate() {
                        wTableType = "",
                        wCurr = _data.wCurrCode,
                        wFxRate = _data.wFxRate,
                        wFxRateDivide = _data.wFxRateDivide,
                        wFxRateDaily = _data.wFxRateDaily,
                        wFxRateDivideDaily = _data.wFxRateDivideDaily,
                        wToCurr = _data.wToCurrCode
                    });
                }
            } else {
                List<GetSettlementCurrListResult> _Lst = new List<GetSettlementCurrListResult>();
                if (SettleCurrLst != null) {
                    _Lst = SettleCurrLst.ToList();
                }
                foreach (GetSettlementCurrListResult _data in _Lst) {
                    _rtn.Add(new eCurrFxRate() {
                        wTableType = _data.wTableType,
                        wCurr = _data.wCurr,
                        wFxRate = _data.wFxRate,
                        wFxRateDivide = _data.wFxRateDivide,
                        wFxRateDaily = _data.wFxRateDaily,
                        wFxRateDivideDaily = _data.wFxRateDivideDaily,
                        wToCurr = _data.wToCurr
                    });
                }
            }

            return _rtn;

        }

        private async void Call_ExcelExport(string pParam, string pFunctionCd = null, int filterRowNumber = 0) {
            try {
                GenAccessTokenRp _rp = await __repository.GenAccessToken(pParam);
                if (_rp == null) return;
                if (_rp.msg == ConstantString.STR_OK) {
                    GetExcelExportRp _grp = await __repository.GetExcelExport(_rp.bToken);
                    if (_grp.msg == "OK") {
                        if (_grp.pData == null || _grp.pData.Length == 0)
                            throw new RollsMary.Share.Helper.CustomException(Lang.global_msgNoRecord);
                        Open_Files(_grp.pData, pFunctionCd, ExportFileType.EXCEL, 0);
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _grp.msg);
                    }
                } else {
                    //AppMessages.StatusMessage.Send(new StatusChangeMessage() { Message = _rp.msg });
                }
            } catch (RollsMary.Share.Helper.CustomException _ce) {
                ShowMessage(_ce.dialogType, _ce.Message);
            } catch (Exception ex) {
                throw ex;
            }
        }

        ////private void Open_Files(byte[] pReportArr, string pFunctionCd, ExportFileType pFilesType = ExportFileType.PDF, int filterRowNumber = 0) {
        ////    try {
        ////        // Get temp file name (%TEMP% path)
        ////        string _pathTemp = Path.GetTempPath();
        ////        // Get random file name without extension                
        ////        string _extention = ".pdf";
        ////        string _file = "Pdf";
        ////        if (pFilesType.Equals(ExportFileType.EXCEL)) {
        ////            _extention = ".xlsx";
        ////            _file = "Xls";
        ////        }
        ////        if (!string.IsNullOrWhiteSpace(pFunctionCd))
        ////            _file = pFunctionCd + _file;
        ////        else
        ////            _file += "Report";
        ////        _file += "_" + DateTime.Now.ToString(ConstantString.STR_RPT_DATETIME);
        ////        // Get file path
        ////        string _path = Path.Combine(_pathTemp, _file + _extention);

        ////        File.WriteAllBytes(_path, pReportArr);

        ////        System.Diagnostics.Process _process = new System.Diagnostics.Process();
        ////        _process.StartInfo.FileName = _path;
        ////        _process.Start();



        ////    }
        ////    catch (Exception) {
        ////        throw;
        ////    }
        ////}

        private async void GetEasyBetMthEndInfo() {
            try {
                IsBusy = true;
                GetEasyBetMthEndInfoRt _rt = new GetEasyBetMthEndInfoRt();
                _rt.pYearMth = _spvm.wText1;
                _rt.bMainCompNo = LoginInfo.wCompMainNo;
                _rt.bMainCageCodeIn = LoginInfo.wCageCodeIn;
                _rt.bMainCounter = LoginInfo.wCounter;
                _rt.pUpdBy = base.UpdateUserRid ?? 0;
                _rt.bUserLineGrp = LoginInfo.wLineGrp;
                GetEasyBetMthEndInfoRp _rp = await __repository.GetEasyBetMthEndInfo(_rt);

                string _msg = _rp.msg;
                if (_msg == "OK") {
                    ShowMessage(DialogType.Information, Lang.global_txtSuccess);
                } else {
                    ShowMessage(DialogType.Error, _msg);
                }
            } finally {
                IsBusy = false;
            }

        }

        private enum ENUM_PRINT_TYPE {
            SalarySummary = 0,
            SalaryDetails = 1,
            MthEndEasyBet = 2
        }

        #endregion private functions
    }


}
