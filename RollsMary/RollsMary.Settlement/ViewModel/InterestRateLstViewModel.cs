using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Settlement.Service;
using RollsMary.Settlement.SettlementService;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;
using System.Windows.Threading;

namespace RollsMary.Settlement.ViewModel {
    public class InterestRateLstViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        public override void Cleanup() {
            if (_timerCheckChipTran != null) {
                _timerCheckChipTran.Tick -= _timerCheckChipTran_Tick;
                _timerCheckChipTran = null;
            }
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<InterestRateLstViewModel>(TypeKey);
        }

        #region private members
        private ISettlementRepository __repository;
        private string __batchNo = "";
        private DispatcherTimer _timerCheckChipTran = new DispatcherTimer();

        private int __chipTmpCount = 0;
        private int __chipCount = 0;
        private int __secCount = 0;
        #endregion

        public InterestRateLstViewModel(ISettlementRepository pRepository) {
            __repository = pRepository;
        }

        #region data binding
        //private SearchPanelViewModel _spvm;
        //public SearchPanelViewModel SearchPanelVM {
        //    get {
        //        if (_spvm == null) {
        //            _spvm = new SearchPanelViewModel(this);

        //            _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();
        //            _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Date, pSeq = 1, pText_Text = Lang.wYearMth, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
        //            _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.AgentCode, pSeq = 2, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pAgentCode_Text = Lang.global_txtAgent });
        //            _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.CheckBox1, pSeq = 3, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pCheckBox_Content = Lang.txtConfirmInterestRate });
        //            _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.CheckBox2, pSeq = 4, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pCheckBox_Content = Lang.txtGenerateData });
        //        }
        //        return _spvm;
        //    }
        //}
        private UcAgentViewModel _UcAgentCodeVM;
        public UcAgentViewModel UcAgentCodeVM {
            get {
                //Load when using control
                if (_UcAgentCodeVM == null) {
                    _UcAgentCodeVM = new UcAgentViewModel(this.FunctionCd);
                    //_UcAgentCodeVM.PropertyChanged += _UcAgentCodeVM_PropertyChanged;
                }
                return _UcAgentCodeVM;
            }
        }

        private List<GetInterestRateResult> __InterestRateLst;
        public List<GetInterestRateResult> InterestRateLst { get { return __InterestRateLst; } set { Set(() => InterestRateLst, ref __InterestRateLst, value); } }

        private ObservableCollection<string> __Years;
        public ObservableCollection<string> Years {
            get { return __Years; }
            set {
                Set(() => Years, ref __Years, value);
            }
        }

        private ObservableCollection<string> __Months;
        public ObservableCollection<string> Months { get { return __Months; } set { Set(() => Months, ref __Months, value); } }

        private ObservableCollection<GetChipTranInterestResult> __ChipTranInterestLst = new ObservableCollection<GetChipTranInterestResult>();
        public ObservableCollection<GetChipTranInterestResult> ChipTranInterestLst { get { return __ChipTranInterestLst; } set { Set(() => ChipTranInterestLst, ref __ChipTranInterestLst, value); } }

        private string __SelectedYear;
        public string SelectedYear {
            get { return __SelectedYear; }
            set {
                Set(() => SelectedYear, ref __SelectedYear, value);
                if (InterestRateLst != null) {
                    var query = (from records in InterestRateLst
                                 where records.wYear == SelectedYear
                                 select records.wMonth).Distinct();
                    Months.Clear();

                    foreach (var item in query.OrderBy(x => x)) {
                        Months.Add(item);
                    }
                    if (Months.Count > 0)
                        SelectedMonth = Months[Months.Count - 1];

                    //Reset To default Item
                    this.RefreshConfirmInterestCheckBox();
                }
            }
        }

        private string __SelectedMonth;
        public string SelectedMonth {
            get { return __SelectedMonth; }
            set {
                Set(() => SelectedMonth, ref __SelectedMonth, value);
                if (InterestRateLst != null) {
                    this.RefreshConfirmInterestCheckBox();
                }
            }
        }

        private bool __IsConfirmInterestRate;
        public bool IsConfirmInterestRate {
            get { return __IsConfirmInterestRate; }
            set {
                if (__IsConfirmInterestRate != value) {
                    Set(() => IsConfirmInterestRate, ref __IsConfirmInterestRate, value);
                    Set_CommandEnable(CommandLst.ExportCommand, !(IsGenerateData || IsConfirmInterestRate));
                    Set_CommandEnable(CommandLst.SearchCommand, IsGenerateData || IsConfirmInterestRate);
                    if (value == true) {
                        IsGenerateData = false;
                    }
                    if (value) {
                        UcAgentCodeVM.Reset();
                    }
                }
            }
        }

        private bool __IsGenerateData;
        public bool IsGenerateData {
            get { return __IsGenerateData; }
            set {
                if (__IsGenerateData != value) {
                    Set(() => IsGenerateData, ref __IsGenerateData, value);
                    Set_CommandEnable(CommandLst.ExportCommand, !(IsGenerateData || IsConfirmInterestRate));
                    Set_CommandEnable(CommandLst.SearchCommand, IsGenerateData || IsConfirmInterestRate);
                    if (value == true) {
                        IsConfirmInterestRate = false;
                    }
                    if (value) {
                        UcAgentCodeVM.Reset();
                    }
                }
            }
        }

        private bool __IsConfirmEnabled;
        public bool IsConfirmEnabled {
            get { return __IsConfirmEnabled; }
            set {
                Set(() => IsConfirmEnabled, ref __IsConfirmEnabled, value);
            }
        }

        private bool __IsGenerateEnabled;
        public bool IsGenerateEnabled {
            get { return __IsGenerateEnabled; }
            set {
                Set(() => IsGenerateEnabled, ref __IsGenerateEnabled, value);
            }
        }

        //private bool __IsDataGenerated = false;
        //public bool IsDataGenerated {
        //    get { return __IsDataGenerated; }
        //    set {
        //        Set(() => IsDataGenerated, ref __IsDataGenerated, value);
        //    }
        //}

        private double __ProgressValue = 0;
        public double ProgressValue { get { return __ProgressValue; } set { Set(() => ProgressValue, ref __ProgressValue, value); } }

        //spConfirmed
        private Visibility __PanelConfirmedVisibility = Visibility.Collapsed;
        public Visibility PanelConfirmedVisibility { get { return __PanelConfirmedVisibility; } set { Set(() => PanelConfirmedVisibility, ref __PanelConfirmedVisibility, value); } }

        //ProgressVisibility
        private Visibility __ProgressVisibility = Visibility.Collapsed;
        public Visibility ProgressVisibility { get { return __ProgressVisibility; } set { Set(() => ProgressVisibility, ref __ProgressVisibility, value); } }
        #endregion

        #region ICommand

        #endregion

        #region public functions
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.SETTLEINTERESTRATELST;
            //@@ModuleTitle = Lang.typeSETTLEINTERESTRATELST_Core;
            TitleName = Lang.typeSETTLEINTERESTRATELST_Core;
            base.Set_ViewModel();
        }
        public override void Preload() {
            base.Preload();
            Run_ResetCommand();
            LoadInterestRate();
            //CheckGeneratedData();
        }

        public override void Run_ResetCommand() {
            base.Run_ResetCommand();

            IsConfirmInterestRate = false;
            IsGenerateData = false;
            Set_CommandEnable(CommandLst.ExportCommand, !(IsGenerateData || IsConfirmInterestRate));
            Set_CommandEnable(CommandLst.SearchCommand, IsGenerateData || IsConfirmInterestRate);
            PanelConfirmedVisibility = Visibility.Collapsed;
            UcAgentCodeVM.Reset();

            SelectedYear = DateTime.UtcNow.AddHours(8).Year.ToString();
            SelectedMonth = DateTime.UtcNow.AddHours(8).Month / 10 == 0 ? "0" + DateTime.UtcNow.AddHours(8).Month.ToString() : DateTime.UtcNow.AddHours(8).Month.ToString();

            if (SelectedMonth == null && Months.Count > 0)
                SelectedMonth = Months[Months.Count - 1];
        }
        public override bool Before_SearchCommand() {

            if (IsConfirmInterestRate) {
                if (Convert.ToInt32(SelectedYear + SelectedMonth) >= Convert.ToInt32(Utils.GetPeriodCodeInYearMth(LoginInfo.wPeriodCodeIn))) {
                    ShowMessage(DialogType.Caution, Lang.global_msgErrInterestMonthNotCompleted);
                    return false;
                }

                if (MessageBox.Show(Lang.txtConfirmInterestRate, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel) == MessageBoxResult.OK) {
                    return true;
                } else {
                    return false;
                }
            }

            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            //base.Run_SearchCommand();
            SearchData();
        }
        public override void Run_SMSCommand() {
            SendSMS();
        }
        public override void Run_ExportCommand() {
            // For Preview: 1. Run GenerateDate first, 2. Preview and select not GenerateData 
            string strExt = "";
            string _agentCodeIn = "";
            string _agentLevel = "";
            if (UcAgentCodeVM.AgentData != null) {
                _agentCodeIn = UcAgentCodeVM.AgentData.wAgentCodeIn;
                _agentLevel = UcAgentCodeVM.AgentData.wAgentLevel.ToString();
            }
            strExt = String.Format("pReport={0}&pYear={1}&pMonth={2}&pConfirmUpdate={3}&pGenerateData={4}&pRowCompNo={5}&pRowCageCodeIn={6}&pUserLineGrp={7}" +
                                    "&pUpdBy={8}&pAgentCodeIn={9}&pAgentLevel={10}",
                "RINTERESTRATERPT", SelectedYear, SelectedMonth,
                IsConfirmInterestRate == true ? "Y" : "N", IsGenerateData == true ? "Y" : "N",
                LoginInfo.wCompMainNo, LoginInfo.wCageMainCodeIn, LoginInfo.wLineGrp, LoginInfo.wUserRid, _agentCodeIn, _agentLevel);

            Call_ExcelExport(strExt, base.FunctionCd);
        }


        //public async override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
        //    base.px_ProcessAction(pFunctionCd, pActionType, pParam);


        //}

        //public override void Run_ListViewExportCommand(object pListView) {
        //    base.Base_ListViewExport<GetChipTranInterestResult>(pListView);
        //}

        #endregion

        #region private functions
        //private async void CheckGeneratedData() {
        //    var _rtn1 = await __repository.GetChipIntTmpCount(SelectedYear, SelectedMonth, LoginInfo.wLineGrp);
        //    if (_rtn1.msg == "OK") {
        //        ProgressVisibility = Visibility.Visible;
        //        //__chipTmpCount = _rtn1.Count ?? 0;
        //        IsDataGenerated = (_rtn1.Count ?? 0) > 0;
        //    }
        //}
        private async void SearchData() {

            int _rowCompNo = (LoginInfo.wLineGrp == "") ? LoginInfo.wCompNo : LoginInfo.wCompMainNo;
            string _rowCageCodeIn = (LoginInfo.wLineGrp == "") ? LoginInfo.wCageCodeIn : LoginInfo.wCageMainCodeIn;
            if (IsConfirmInterestRate == true) {
                __batchNo = DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATETIME_TRAN_BATCHNO);
            } else {
                __batchNo = "";
            }
            var _rt = new GetCalcChipTranInterestRt() {
                pYear = SelectedYear,
                pMonth = SelectedMonth,
                pConfirmUpdate = IsConfirmInterestRate ? "Y" : "N",
                pGenerateData = IsGenerateData ? "Y" : "N",
                pRowCompNo = _rowCompNo,
                pRowCageCodeIn = _rowCageCodeIn,
                pUpdBy = base.UpdateUserRid ?? 0,
                pAgentCodeIn = UcAgentCodeVM.wAgentCodeIn,
                pUserLineGrp = LoginInfo.wLineGrp,
                pBatchNo = __batchNo
            };
            try {
                IsBusy = true;
                var _rtn = await __repository.GetCalcChipTranInterest(_rt);
                if (_rtn.msg == "OK") {
                    if (IsConfirmInterestRate)
                        ShowMessage(DialogType.Caution, Lang.global_ConfirmedInterestRateInProgress);
                    else
                        ShowMessage(DialogType.Caution, Lang.global_InterestRateInProgress);
                    if (IsConfirmInterestRate) {
                        var _rtn1 = await __repository.GetChipIntTmpCount(SelectedYear, SelectedMonth, LoginInfo.wLineGrp);
                        if (_rtn1.msg == "OK") {
                            //ProgressVisibility = Visibility.Visible;
                            __chipTmpCount = _rtn1.Count ?? 0;

                            //_timerCheckChipTran.Interval = new TimeSpan(0, 0, 10);
                            //_timerCheckChipTran.Tick += _timerCheckChipTran_Tick;
                            //_timerCheckChipTran_Tick(null, null);
                            //_timerCheckChipTran.Start();
                        } else {
                            //IsBusy = false;
                        }
                    } else {
                        //IsBusy = false;
                    }
                } else {
                    ShowMessage(DialogType.Error, _rtn.msg);
                }
            } finally {
                IsBusy = false;
            }
        }

        private async void SendSMS() {

            var _rt = new GetChipIntTmpBatchNoRt() {
                pYear = SelectedYear,
                pMonth = SelectedMonth
            };
            try {
                IsBusy = true;
                var _rtn = await __repository.GetChipIntTmpBatchNo(_rt);
                if (_rtn.msg == "OK") {
                    ShowMessage(DialogType.Caution, Lang.global_SMSInProgress);
                } else {
                    ShowMessage(DialogType.Error, _rtn.msg);
                }
            } finally {
                IsBusy = false;
            }
        }
        async void _timerCheckChipTran_Tick(object sender, EventArgs e) {
            //__secCount += 10;
            var _rtn = await __repository.GetChipTranForInterestCount(SelectedYear + SelectedMonth, LoginInfo.wLineGrp, LoginInfo.wCompLocationGrp);
            try {
                if (_rtn.msg == "OK") {
                    __chipCount = (_rtn.Count ?? 0);
                    ProgressValue = Math.Round(__chipCount * 1.0 / __chipTmpCount * 100, 2);
                    //System.Diagnostics.Debug.WriteLine("ProgressValue: " + ProgressValue);
                    if (__chipTmpCount == (_rtn.Count ?? 0)) {
                        _timerCheckChipTran.Stop();
                        _timerCheckChipTran.Tick -= _timerCheckChipTran_Tick;
                        ProgressVisibility = Visibility.Collapsed;
                        var _rtn1 = await __repository.GetChipTranForChkDuplicateRunInterestCount(SelectedYear + SelectedMonth, LoginInfo.wLineGrp, LoginInfo.wCompLocationGrp, __batchNo);
                        if (_rtn1.msg == "OK") {

                            if (_rtn1.Count > 0) {
                                //btnSMS_Click(null, null);
                            } else {
                                ShowMessage(DialogType.Information, Lang.global_msgInterestIsDividend);
                            }
                            //IsBusy = false;
                        }
                    }
                } else {
                    ShowMessage(DialogType.Error, "GetChipTranForInterestCount:" + _rtn.msg);
                    //IsBusy = false;
                }
            } finally {
                IsBusy = false;
            }
        }
        private async void LoadInterestRate() {
            var _rtn = await __repository.GetInterestRate(LoginInfo.wLineGrp);
            if (_rtn.wRecordCount > 0) {
                InterestRateLst = _rtn.wLst.ToList();
                Years = new ObservableCollection<string>();
                Months = new ObservableCollection<string>();
                IEnumerable<string> years = (from record in InterestRateLst
                                             select record.wYear).Distinct();

                foreach (var item in years.OrderBy(x => x)) {
                    Years.Add(item);
                }

                IEnumerable<string> months = (from record in InterestRateLst
                                              where record.wYear == DateTime.UtcNow.AddHours(8).Year.ToString()
                                              select record.wMonth).Distinct();
                foreach (var item in months.OrderBy(x => x)) {
                    Months.Add(item);
                }

                SelectedYear = Years[Years.Count - 1];

                //Reset To default Item
                this.RefreshConfirmInterestCheckBox();
            }
        }

        private async void LoadChipTranInterest(string pYearMth) {
            var _rtn = await __repository.GetChipTranInterest(pYearMth, LoginInfo.wLineGrp);
            if (_rtn.wRecordCount > 0) {
                ChipTranInterestLst = new ObservableCollection<GetChipTranInterestResult>(_rtn.wLst);
            }
        }

        private void RefreshConfirmInterestCheckBox() {
            IsConfirmInterestRate = false;
            IsGenerateData = false;
            if (SelectedMonth != null && SelectedYear != null) {

                var IsChecked = (from records in InterestRateLst
                                 where records.wYear == SelectedYear && records.wMonth == SelectedMonth && (LoginInfo.wLineGrp == "" || records.wLocationGrp == LoginInfo.wCompLocationGrp)
                                 select records.wLastCalcDt).FirstOrDefault().HasValue;

                IsConfirmEnabled = !IsChecked;
                IsGenerateEnabled = !IsChecked;
                PanelConfirmedVisibility = IsChecked ? Visibility.Visible : Visibility.Collapsed;
                if (IsChecked == true) {
                    if (LoginInfo.wLineGrp != null) {
                        LoadChipTranInterest(SelectedYear + SelectedMonth);
                    }
                    //else {
                    //    //spTtlInterest.Visibility = Visibility.Collapsed;
                    //}
                } else {
                    ChipTranInterestLst = null;
                }
                //else {
                //    //spTtlInterest.Visibility = Visibility.Collapsed;
                //}
            }
        }
        private async void Call_ExcelExport(string pParam, string pFunctionCd = null, int filterRowNumber = 0) {
            try {
                IsBusy = true;
                GenAccessTokenRp _rp = await __repository.GenAccessToken(pParam);
                if (_rp == null) return;
                if (_rp.msg == ConstantString.STR_OK) {
                    GetExcelExportRp _grp = await __repository.GetExcelExport(_rp.bToken);
                    if (_grp.msg == "OK") {
                        if (_grp.pData == null || _grp.pData.Length == 0)
                            throw new CustomException(Lang.global_msgNoRecord);
                        Open_Files(_grp.pData, pFunctionCd, ExportFileType.EXCEL, 0);
                        //IsBusy = false;
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _grp.msg);
                        //IsBusy = false;
                    }
                } else {
                    //IsBusy = false;
                    //AppMessages.StatusMessage.Send(new StatusChangeMessage() { Message = _rp.msg });
                }

            } catch (CustomException _ce) {
                ShowMessage(_ce.dialogType, _ce.Message);
            }
            //catch (Exception ex) {
            //    throw ex;
            //}
            finally {
                IsBusy = false;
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

        ////        Process _process = new Process();
        ////        _process.StartInfo.FileName = _path;
        ////        _process.Start();

        ////    }
        ////    catch (Exception) {
        ////        throw;
        ////    }
        ////}
        #endregion
    }
}
