using GalaSoft.MvvmLight.CommandWpf;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Rolling.Model;
using RollsMary.Rolling.RollingService;
using RollsMary.Rolling.Service;
using RollsMary.Rolling.View;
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

namespace RollsMary.Rolling.ViewModel {
    public class OperationCounterBalViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<OperationCounterBalViewModel>(TypeKey);
        }

        #region private properties
        private RollingRepository _repository = new RollingRepository();
        private string __prevCurrCodeAvailable = "";
        #endregion private properties
        public OperationCounterBalViewModel() {

        }

        #region getters and setters

        //private UcCompanyViewModel _UcCompanyVM;
        //public UcCompanyViewModel UcCompanyVM {
        //    get {
        //        if (_UcCompanyVM == null) {
        //            _UcCompanyVM = new RollsMary.Base.ViewModel.UserControls.UcCompanyViewModel();
        //            _UcCompanyVM.IsShowAllCompany = _UcCompanyVM.IsShowAllLocation = _UcCompanyVM.IsShowLocation = _UcCompanyVM.IsShowCage = _UcCompanyVM.IsShowCurrCode = false;
        //        }
        //        return _UcCompanyVM;
        //    }
        //}

        //private UcDateViewModel _UcDateVM;
        //public UcDateViewModel UcDateVM {
        //    get {
        //        if (_UcDateVM == null) {
        //            _UcDateVM = new UcDateViewModel();
        //            _UcDateVM.IsShowDate = true;
        //            _UcDateVM.wDateText = Lang.wCurDateTime;
        //        }
        //        return _UcDateVM;
        //    }
        //}

        //Search Panel Binding
        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    //Share.Global.OptionLst.CounterBalChipCodeTypeOptLst.ReGet();
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();
                    //時間， 公司，更期，籌碼代號
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Date, pSeq = 1, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Company, pSeq = 2, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcList1, pSeq = 3, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pUcList_ItemList = Share.Global.OptionLst.ShiftLst.Options, pUcList_ItemListName = Lang.wShift });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Text1, pSeq = 5, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pText_Text = Lang.txtLineGrp, pIsEnable = false });

                    _spvm.UcDateVM.wDate = LoginInfo.wInputDate ?? DateTime.Now;
                    _spvm.UcDateVM.IsShowDate = true;
                    _spvm.UcDateVM.wDateText = Lang.wCurDateTime;

                    _spvm.UcCompanyVM.IsShowAllCompany = _spvm.UcCompanyVM.IsShowAllLocation = _spvm.UcCompanyVM.IsShowLocation = _spvm.UcCompanyVM.IsShowComp = _spvm.UcCompanyVM.IsShowCurrCode = false;
                    _spvm.UcCompanyVM.wIsEnabled = false;
                    _spvm.UcCompanyVM.IsShowDropDownComp = true;
                    _spvm.UcCompanyVM.wCurrCode = LoginInfo.wCurrCode;
                    _spvm.UcCompanyVM.wCompNo = LoginInfo.wCompNo;
                    if (_spvm.UcCompanyVM.CompanyResult != null)
                        _spvm.UcCompanyVM.SelectedCompany = _spvm.UcCompanyVM.CompanyResult.Where(q => q.wCompNo == _spvm.UcCompanyVM.wCompNo).FirstOrDefault();

                    SetInitSearchPanel();
                }
                return _spvm;
            }
        }

        //private string _ShiftValue;
        //public string ShiftValue { get { return _ShiftValue; } set { Set(() => ShiftValue, ref _ShiftValue, value); } }

        private string _TotalAmt;
        public string TotalAmt { get { return _TotalAmt; } set { Set(() => TotalAmt, ref _TotalAmt, value); } }

        private string _DiffAmt;
        public string DiffAmt { get { return _DiffAmt; } set { Set(() => DiffAmt, ref _DiffAmt, value); } }

        private string _PrintTime;
        public string PrintTime { get { return _PrintTime; } set { Set(() => PrintTime, ref _PrintTime, value); } }

        private double _DiffAmtFont;
        public double DiffAmtFont { get { return _DiffAmtFont; } set { Set(() => DiffAmtFont, ref _DiffAmtFont, value); } }

        private double _CapitalAmt;
        public double CapitalAmt { get { return _CapitalAmt; } set { Set(() => CapitalAmt, ref _CapitalAmt, value); } }

        private System.Windows.Media.Brush _DiffAmtFore;
        public System.Windows.Media.Brush DiffAmtFore { get { return _DiffAmtFore; } set { Set(() => DiffAmtFore, ref _DiffAmtFore, value); } }

        private List<GetOperationCounterBalAuditResult> _CounterBalAuditLst;
        public List<GetOperationCounterBalAuditResult> CounterBalAuditLst { get { return _CounterBalAuditLst; } set { Set(() => CounterBalAuditLst, ref _CounterBalAuditLst, value); } }

        private GetCompSummaryResult _CompSummaryResult;
        public GetCompSummaryResult CompSummaryResult { get { return _CompSummaryResult; } set { Set(() => CompSummaryResult, ref _CompSummaryResult, value); } }

        private ObservableCollection<Option> _CompSummaryCurrList;

        public ObservableCollection<Option> CompSummaryCurrList {
            get { return _CompSummaryCurrList; }
            set { Set(() => CompSummaryCurrList, ref _CompSummaryCurrList, value); }
        }

        private Option _CompSummaryCurrSelectedItem;

        public Option CompSummaryCurrSelectedItem {
            get { return _CompSummaryCurrSelectedItem; }
            set {
                if (_CompSummaryCurrSelectedItem != value) {
                    Set(() => CompSummaryCurrSelectedItem, ref _CompSummaryCurrSelectedItem, value);
                    LoadCompSummaryData();
                }
            }
        }

        private Visibility _VisCompSummaryCurrCode;
        public Visibility VisCompSummaryCurrCode {
            get { return _VisCompSummaryCurrCode; }
            set { Set(() => VisCompSummaryCurrCode, ref _VisCompSummaryCurrCode, value); }
        }


        //搜索之后才能看到经手人
        private Visibility _VisPanel = Visibility.Collapsed;

        public Visibility VisPanel {
            get { return _VisPanel; }
            set { Set(() => VisPanel, ref _VisPanel, value); }
        }

        public bool IsMainBusy {
            get {
                return IsSaveBusy || IsCounterBalAuditBusy || IsCompSummaryBusy || IsCashAmtChangeBusy;
            }
        }
        private bool __IsCompSummaryBusy;
        public bool IsCompSummaryBusy {
            get { return __IsCompSummaryBusy; }
            set { Set(() => IsCompSummaryBusy, ref __IsCompSummaryBusy, value); RaisePropertyChanged("IsMainBusy"); }
        }
        private bool __IsCounterBalAuditBusy;
        public bool IsCounterBalAuditBusy {
            get { return __IsCounterBalAuditBusy; }
            set { Set(() => IsCounterBalAuditBusy, ref __IsCounterBalAuditBusy, value); RaisePropertyChanged("IsMainBusy"); }
        }

        private bool __IsCashAmtChangeBusy;
        public bool IsCashAmtChangeBusy {
            get { return __IsCashAmtChangeBusy; }
            set { Set(() => IsCashAmtChangeBusy, ref __IsCashAmtChangeBusy, value); RaisePropertyChanged("IsMainBusy"); }
        }
        private bool __IsSaveBusy;
        public bool IsSaveBusy {
            get { return __IsSaveBusy; }
            set { Set(() => IsSaveBusy, ref __IsSaveBusy, value); RaisePropertyChanged("IsMainBusy"); }
        }
        #endregion getters and setters

        #region commands
        private ICommand _ShiftChipOOutAmtCommand;
        public ICommand ShiftChipOOutAmtCommand {
            get {
                if (_ShiftChipOOutAmtCommand == null) {
                    _ShiftChipOOutAmtCommand = new RelayCommand<string>(ShiftChipOOutAmtInfo);
                }
                return _ShiftChipOOutAmtCommand;
            }
        }
        private ICommand _CashChangeCommand;
        public ICommand CashChangeCommand {
            get {
                if (_CashChangeCommand == null) {
                    _CashChangeCommand = new RelayCommand(CashAmtChange);
                }
                return _CashChangeCommand;
            }
        }
        #endregion commands

        #region public functions
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.OPERATIONCOUNTERBAL;
            //@@ModuleTitle = Lang.txtOperationCounterBal;
            TitleName = Lang.txtOperationCounterBal;
            base.Set_ViewModel();
        }
        public override void Preload() {
            SetInitSearchPanel();
            LoadCompSummaryData();
            Run_Base_Command(CommandLst.SearchCommand);
            if (_spvm != null) {
                _spvm.VisSearchPanel = Visibility.Visible;
            }
            base.Preload();
        }

        public override void Run_ResetCommand() {
            SetInitSearchPanel();
            LoadCompSummaryData();
            Run_Base_Command(CommandLst.SearchCommand);
            base.Run_ResetCommand();
        }

        public override bool Before_SearchCommand() {
            SearchStr = _spvm.GetSearchStr();

            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            VisPanel = Visibility.Visible;
            LoadData();
            if (_spvm != null) {
                _spvm.ShowShortSearchPanel();
            }
            base.Run_SearchCommand();
        }

        public override bool Before_SaveCommand() {
            if (DiffAmt != "0") {
                if (MessageBox.Show(Lang.global_msgInfoCounterBalAuditHasVarient, Lang.wCounterBalAudit, MessageBoxButton.OKCancel) == MessageBoxResult.Cancel) {
                    return false;
                }
            }
            return true;
        }

        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }

        public override void Run_ExportCommand() {
            ExportData();
            base.Run_ExportCommand();
        }
        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            // Core View
            CreatePopup(typeof(CounterBalAuditDtlView), "",
               new ModelBase() {
                   bRowID = -1,
                   bData = pParam,
                   bFunctionCd = ViewModelCode.COUNTERBALAUDITDTL,
                   bActionType = pParam.bActionType
               }, true, ActionType.EDIT);

        }
        #endregion public functions

        #region private functions
        private async void LoadShiftData() {
            //reset the data
            IsCounterBalAuditBusy = true;
            try {
                TotalAmt = DiffAmt = "0";
                CounterBalAuditLst = null;
                GetOperationCounterBalAuditRt _rt = new GetOperationCounterBalAuditRt() { pCompNo = _spvm.UcCompanyVM.wCompNo, pCageCodeIn = _spvm.UcCompanyVM.wCageCodeIn, pDate = _spvm.UcDateVM.wDate ?? DateTime.Now, pShift = _spvm.UcList1VM.SelectedItem.Key, pLineGrp = LoginInfo.wLineGrp };
                GetOperationCounterBalAuditRp _u = await _repository.GetOperationCounterBalAudit(_rt);
                if (_u.wRecordCount > 0 && _u.msg == "OK") {
                    CounterBalAuditLst = _u.wLst.ToList();
                    GetOperationCounterBalAuditResult obj = _u.wLst.FirstOrDefault<GetOperationCounterBalAuditResult>();
                    obj = obj ?? new GetOperationCounterBalAuditResult();
                    TotalAmt = ((decimal)((obj.wCashAmt + obj.wCashChipAmt + obj.wNNChipAmt + obj.wNNChipForeignAmt + obj.wPromissoryNoteAmt + obj.wBalToBeSettledAmt) / ((decimal)RollsMary.Share.Utils.AmtBase()))).ToString(ConstantString.STR_AMT_FORMAT);
                    PrintTime = RollsMary.Share.Utils.Now.ToString(ConstantString.STR_DATETIME);

                }
            } finally {
                IsCounterBalAuditBusy = false;
            }
        }

        private void LoadData() {
            if (_spvm.UcCompanyVM.SelectedCompany.wCName == null) {
                ShowMessage(DialogType.Information, Lang.txtStatusPlsSelect + Environment.NewLine + Lang.wComp);
            } else {
                LoadShiftData();
            }
        }
        private async void LoadCompSummaryData() {
            try {
                IsCompSummaryBusy = true;
                GetCompSummaryRt _CompRt = new GetCompSummaryRt();
                _CompRt.pCompNo = LoginInfo.wCompNo != 0 ? LoginInfo.wCompNo : LoginInfo.wCompMainNo;
                _CompRt.pCageCodeIn = LoginInfo.wCageCodeIn != "" ? LoginInfo.wCageCodeIn : LoginInfo.wCageMainCodeIn;
                _CompRt.pType = "A";
                _CompRt.pCurrCode = (CompSummaryCurrSelectedItem == null) ? string.Empty : CompSummaryCurrSelectedItem.Key;
                _CompRt.pLineGrp = "";
                GetCompSummaryRp _b = await _repository.GetCompSummary(_CompRt);
                if (_b.msg == "OK" && _b.wRecordCount > 0) {
                    CompSummaryResult = new ObservableCollection<GetCompSummaryResult>(_b.wLst).FirstOrDefault();
                    if (CompSummaryResult != null) {
                        bool _isCompSummaryCurrNull = CompSummaryCurrList == null || CompSummaryCurrList.Count() == 0;
                        if (_isCompSummaryCurrNull || CompSummaryResult.wCurrCodeAvailable != __prevCurrCodeAvailable) {
                            __prevCurrCodeAvailable = CompSummaryResult.wCurrCodeAvailable;
                            VisCompSummaryCurrCode = (CompSummaryResult.wCurrCodeAvailable ?? "").Contains(",") ? Visibility.Visible : Visibility.Collapsed;
                            List<Option> _lst = new List<Option>();
                            string[] split = CompSummaryResult.wCurrCodeAvailable.Split(new Char[] { ',' });

                            foreach (string s in split) {
                                _lst.Add(new Option() { Key = s.Trim(), Title = s.Trim() });
                            }

                            CompSummaryCurrList = new ObservableCollection<Option>(_lst.OrderBy(s => s.Key));
                            CompSummaryCurrSelectedItem = CompSummaryCurrList.Where(s => s.Key == CompSummaryResult.wCurrCode).FirstOrDefault();
                        }
                    }
                } else {
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            } finally {
                IsCompSummaryBusy = false;
            }
        }
        private void ShiftChipOOutAmtInfo(string ParamType) {
            string _AcionType = ParamType;
            string _type = string.Empty;
            string _tranType = string.Empty;
            switch (_AcionType) {
                case "ChipOIn":
                    _type = "ChipO";
                    _tranType = "CS";
                    break;
                case "ChipOOut":
                    _type = "ChipO";
                    _tranType = "CR";
                    break;
                case "IOUIn":
                    _type = "IOUO";
                    _tranType = "O";
                    break;
                case "IOUOut":
                    _type = "IOUO";
                    _tranType = "R";
                    break;
                case "Rolling":
                    _type = "RollingO";
                    _tranType = "";
                    break;
                default:
                    _type = _tranType = "";
                    break;
            }
            Check_ActionCodeProcess("SEARCH", new ViewCounterBalAuditDtlMessage() { Type = _type, TranType = _tranType, PopDate = _spvm.UcDateVM.wDate ?? DateTime.Now, Shift = _spvm.UcList1VM.SelectedItem.Key, bActionType = ActionType.NONE });
        }
        private void CashAmtChange() {
            if (CounterBalAuditLst != null) {
                IsCashAmtChangeBusy = true;
                try {
                    GetOperationCounterBalAuditResult item = CounterBalAuditLst.FirstOrDefault<GetOperationCounterBalAuditResult>();
                    item = item ?? new GetOperationCounterBalAuditResult();
                    decimal _CountCompCapitalAmt = (decimal)item.wCashAmt + (decimal)item.wNNChipAmt + (decimal)item.wNNChipForeignAmt + (decimal)item.wCashChipAmt + (decimal)item.wPromissoryNoteAmt;
                    decimal _totalCountAmt = _CountCompCapitalAmt;
                    CapitalAmt = (double)_CountCompCapitalAmt;
                    TotalAmt = (_totalCountAmt / ((decimal)RollsMary.Share.Utils.AmtBase())).ToString(ConstantString.STR_AMT_FORMAT);

                    if (CounterBalAuditLst.Count > 0) {
                        decimal wTranCompCapitalAmt = (decimal)((item.wTotalChipOAmt ?? 0) - item.wTotalIOUAmt ?? 0);
                        DiffAmt = ((_totalCountAmt - wTranCompCapitalAmt) / RollsMary.Share.Utils.AmtBase()).ToString(ConstantString.STR_AMT_FORMAT);
                        if (Convert.ToDecimal(DiffAmt) != 0) {
                            DiffAmtFont = 18;
                            DiffAmtFore = new System.Windows.Media.SolidColorBrush(System.Windows.Media.Color.FromArgb(255, 255, 0, 0));
                        } else {
                            DiffAmtFont = 12;
                            DiffAmtFore = new System.Windows.Media.SolidColorBrush(System.Windows.Media.Color.FromArgb(255, 0, 255, 0));
                        }
                    }
                } finally {
                    IsCashAmtChangeBusy = false;
                }
            }
        }

        public async void SaveData() {
            string _u = string.Empty;
            try {

                if (CounterBalAuditLst != null && CounterBalAuditLst.Count > 0) {
                    foreach (GetOperationCounterBalAuditResult _pData in CounterBalAuditLst) {
                        _pData.wUpdBy = base.UpdateUserRid ?? 0;
                        _pData.wUpdDt = DateTime.UtcNow.AddHours(8);
                    }
                    IsSaveBusy = true;
                    _u = await _repository.SetOperationCounterBal(new SetOperationCounterBalRt() { pData = CounterBalAuditLst.ToArray(), bActionType = 'U' });
                    if (_u == "OK") {
                        ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _u);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _u);
                }

            } finally {
                IsSaveBusy = false;
            }
        }

        public async void ExportData() {

        }

        private void SetInitSearchPanel() {
            _spvm.UcDateVM.wDate = LoginInfo.wInputDate ?? DateTime.Now;
            //ShiftValue = LoginInfo.wInputShift;
            _spvm.UcList1VM.SelectedItem = _spvm.UcList1VM.ItemList.Where(e => e.Key == LoginInfo.wInputShift).FirstOrDefault();
            //_spvm.UcCompanyVM.wCompNo = LoginInfo.wCompNo;
            _spvm.UcCompanyVM.wCompNo = LoginInfo.wCompNo;
        }
        #endregion private functions
    }
}
