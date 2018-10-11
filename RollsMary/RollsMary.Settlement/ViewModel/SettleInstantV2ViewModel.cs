using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Settlement.Model;
using RollsMary.Settlement.Service;
using RollsMary.Settlement.SettlementService;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.IO;
using System.Linq;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Input;
using System.Xml.Serialization;

namespace RollsMary.Settlement.ViewModel {
    public class SettleInstantV2ViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            if (_UcCustomerVM != null) {
                _UcCustomerVM.PropertyChanged -= _UcCustomerVM_PropertyChanged;
                _UcCustomerVM.Cleanup();
            }
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<SettleInstantV2ViewModel>(TypeKey);
        }

        private string __updByActionCode;
        private long __updByUserRid;
        private long? __pAuthUserRid;


        public object FromButton;
        public long? AuthUserRid { get { return __pAuthUserRid; } }
        private string __pAgentCodeIn;
        private string __SettleTranNo;
        private decimal __iouAmt = 0;
        private decimal? __minRolling = 0;
        private string __expCard2CodeIn;
        private string __bfexpCardCodeIn;
        private string __lastCompShiftYearMth;
        private string __isOverseaLocation;
        private string __isPaidByHKD = "N";
        private string __eliteMember = "";
        private long __customerRid = 0;
        private bool __hasChanged;
        private string __rtnStatus;
        private string __curYearMth = "";
        private string __pAgentCName = "";
        private string __bPlayCardCodeIn = "";
        private SettlementRepository _repository = new SettlementRepository();


        public SettleInstantV2ViewModel() {

            AgentVM.wAgentCodeText = Lang.txtCustomInstantCard;
            AgentBPlayVM.wAgentCodeText = Lang.txtInstantCardBPlay;
            VisDgCommRate = Visibility.Collapsed;
            VisDgCurrList = Visibility.Collapsed;
            VisSpForeignOption = Visibility.Collapsed;

            wFxRate = "0";
            __hasChanged = false;
            __rtnStatus = "OK";
        }

        public override void Preload() {

            IsBusy = true;
            LoadAgent(() => {
                LoadAgentCommByDrinkGrp();
                LoadSettleInstantInfo();
            });
            IsBusy = false;
            IsRefreshEnable = true;
            LoadDeductExpenseOptLst();
            DeductExpenseOpt = "3";
            base.Preload();
        }

        private string __wHeaderTitle;
        public string wHeaderTitle { get { return __wHeaderTitle; } set { Set(() => wHeaderTitle, ref __wHeaderTitle, value); } }

        private string _DeductExpenseOpt;
        public string DeductExpenseOpt { get { return _DeductExpenseOpt; } set { Set(() => DeductExpenseOpt, ref _DeductExpenseOpt, value); } }

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.SETTLEINSTANT;
            TitleName = Lang.btnSettleTranInstant;
            wHeaderTitle = Lang.btnSettleTranInstant + "(V2)";

            base.Set_ViewModel();
        }

        #region getter and setter
        private UcAgentViewModel __UcAgentVM;
        public UcAgentViewModel UcAgentVM {
            get {
                if (__UcAgentVM == null) {
                    __UcAgentVM = new UcAgentViewModel(this.FunctionCd) { wIsEnabled = false, VisAgentCodeText = Visibility.Collapsed };
                }
                return __UcAgentVM;
            }
        }

        private UcYearMthViewModel _YearMonthVM;
        public UcYearMthViewModel YearMonthVM {
            get {
                if (_YearMonthVM == null) {
                    _YearMonthVM = new UcYearMthViewModel();
                }
                return _YearMonthVM;
            }
        }

        private UcDateTimePeriodViewModel _DateTimePeriodVM;
        public UcDateTimePeriodViewModel DateTimePeriodVM {
            get {
                if (_DateTimePeriodVM == null) {
                    _DateTimePeriodVM = new UcDateTimePeriodViewModel();
                }
                return _DateTimePeriodVM;
            }
        }


        private UcAgentViewModel _AgentVM;
        public UcAgentViewModel AgentVM {
            get {
                if (_AgentVM == null) {
                    _AgentVM = new UcAgentViewModel(this.FunctionCd);
                }
                return _AgentVM;
            }
        }

        private UcAgentViewModel _AgentBPlayVM;
        public UcAgentViewModel AgentBPlayVM {
            get {
                if (_AgentBPlayVM == null) {
                    _AgentBPlayVM = new UcAgentViewModel(this.FunctionCd);
                }
                return _AgentBPlayVM;
            }
        }

        private UcCustomerViewModel _UcCustomerVM;
        public UcCustomerViewModel UcCustomerVM {
            get {
                if (_UcCustomerVM == null) {
                    _UcCustomerVM = new UcCustomerViewModel();
                    _UcCustomerVM.PropertyChanged += _UcCustomerVM_PropertyChanged;
                }

                return _UcCustomerVM;
            }
        }

        private string _wFxRate;
        public string wFxRate {
            get { return _wFxRate; }
            set { Set(() => wFxRate, ref _wFxRate, value); }
        }

        private string _wIOUInfo;
        public string wIOUInfo {
            get { return _wIOUInfo; }
            set {
                Set(() => wIOUInfo, ref _wIOUInfo, value);
            }
        }

        private bool _IsCheckSettleType;
        public bool IsCheckSettleType {
            get { return _IsCheckSettleType; }
            set {
                Set(() => IsCheckSettleType, ref _IsCheckSettleType, value);
                LoadSettleInstantInfo();
            }
        }

        private string _wInstantCommCardCode;
        public string wInstantCommCardCode {
            get { return _wInstantCommCardCode; }
            set {
                Set(() => wInstantCommCardCode, ref _wInstantCommCardCode, value);
            }
        }

        private string _wInstantCommCardName;
        public string wInstantCommCardName {
            get { return _wInstantCommCardName; }
            set { Set(() => wInstantCommCardName, ref _wInstantCommCardName, value); }
        }

        private string _wInstantExpCard2Code;
        public string wInstantExpCard2Code {
            get { return _wInstantExpCard2Code; }
            set { Set(() => wInstantExpCard2Code, ref _wInstantExpCard2Code, value); }
        }

        private string _wInstantExpCard2Name;
        public string wInstantExpCard2Name {
            get { return _wInstantExpCard2Name; }
            set { Set(() => wInstantExpCard2Name, ref _wInstantExpCard2Name, value); }
        }

        private string _wInstantBFExpCardCode;
        public string wInstantBFExpCardCode {
            get { return _wInstantBFExpCardCode; }
            set { Set(() => wInstantBFExpCardCode, ref _wInstantBFExpCardCode, value); }
        }

        private string _wInstantBFExpCardName;
        public string wInstantBFExpCardName {
            get { return _wInstantBFExpCardName; }
            set { Set(() => wInstantBFExpCardName, ref _wInstantBFExpCardName, value); }
        }

        private double _wGlobalPointFxRate;
        public double wGlobalPointFxRate {
            get { return _wGlobalPointFxRate; }
            set { Set(() => wGlobalPointFxRate, ref _wGlobalPointFxRate, value); }
        }

        private string _TbYearMth;
        public string TbYearMth {
            get { return _TbYearMth; }
            set { Set(() => TbYearMth, ref _TbYearMth, value); }
        }

        private string _TbPenaltyInfo;
        public string TbPenaltyInfo {
            get { return _TbPenaltyInfo; }
            set { Set(() => TbPenaltyInfo, ref _TbPenaltyInfo, value); }
        }

        private Visibility _VisDgCommRate;
        public Visibility VisDgCommRate {
            get { return _VisDgCommRate; }
            set { Set(() => VisDgCommRate, ref _VisDgCommRate, value); }
        }

        private Visibility _VisDgCurrList;
        public Visibility VisDgCurrList {
            get { return _VisDgCurrList; }
            set {
                Set(() => VisDgCurrList, ref _VisDgCurrList, value);
            }
        }

        private ICommand _CommRate_LostFocusCommand;
        public ICommand CommRate_LostFocusCommand {
            get {
                if (_CommRate_LostFocusCommand == null) {
                    _CommRate_LostFocusCommand = new RelayCommand<object>(OnCommRate_LostFocusCommand);
                }
                return _CommRate_LostFocusCommand;
            }
        }

        private ICommand _CommRate_ValueChangedCommand;
        public ICommand CommRate_ValueChangedCommand {
            get {
                if (_CommRate_ValueChangedCommand == null) {
                    _CommRate_ValueChangedCommand = new RelayCommand<object>(OnCommRate_ValueChangedCommand);
                }
                return _CommRate_ValueChangedCommand;
            }
        }

        private ICommand _CommRateMI_LostFocusCommand;
        public ICommand CommRateMI_LostFocusCommand {
            get {
                if (_CommRateMI_LostFocusCommand == null) {
                    _CommRateMI_LostFocusCommand = new RelayCommand<object>(OnCommRateMI_LostFocusCommand);
                }
                return _CommRateMI_LostFocusCommand;
            }
        }

        private ICommand _CommRateMI_ValueChangedCommand;
        public ICommand CommRateMI_ValueChangedCommand {
            get {
                if (_CommRateMI_ValueChangedCommand == null) {
                    _CommRateMI_ValueChangedCommand = new RelayCommand<object>(OnCommRateMI_ValueChangedCommand);
                }
                return _CommRateMI_ValueChangedCommand;
            }
        }
        private ObservableCollection<GetSettleInstantRollingV2Result> _SettleInstantInfoLst;
        public ObservableCollection<GetSettleInstantRollingV2Result> SettleInstantInfoLst {
            get { return _SettleInstantInfoLst; }
            set {
                Set(() => SettleInstantInfoLst, ref _SettleInstantInfoLst, value);
            }
        }

        private ObservableCollection<InstantRollingModel> _SettleInstantInfoModel;
        public ObservableCollection<InstantRollingModel> SettleInstantInfoModel {
            get { return _SettleInstantInfoModel; }
            set {
                Set(() => SettleInstantInfoModel, ref _SettleInstantInfoModel, value);
            }
        }

        private string _wBorrower;
        public string wBorrower {
            get { return _wBorrower; }
            set {
                Set(() => wBorrower, ref _wBorrower, value);
            }
        }

        private ICommand _Borrower_LostFocusCommand;
        public ICommand Borrower_LostFocusCommand {
            get {
                if (_Borrower_LostFocusCommand == null) {
                    _Borrower_LostFocusCommand = new RelayCommand(OnBorrower_LostFocusCommand);
                }
                return _Borrower_LostFocusCommand;
            }
        }

        private ICommand _CheckCommand;
        public ICommand CheckCommand {
            get {
                if (_CheckCommand == null) {
                    _CheckCommand = new RelayCommand<object>(OnCheckCommand);
                }
                return _CheckCommand;
            }
        }

        private ICommand _CheckAllExpTypeCommand;
        public ICommand CheckAllExpTypeCommand {
            get {
                if (_CheckAllExpTypeCommand == null) {
                    _CheckAllExpTypeCommand = new RelayCommand<bool>(OnCheckAllExpTypeCommand);
                }
                return _CheckAllExpTypeCommand;
            }
        }

        private ICommand _RefreshCommand;
        public ICommand RefreshCommand {
            get {
                if (_RefreshCommand == null) {
                    _RefreshCommand = new RelayCommand(OnRefreshCommand);
                }
                return _RefreshCommand;
            }

        }

        private bool _IsSalaryPaidByHKDCheck;
        public bool IsSalaryPaidByHKDCheck {
            get { return _IsSalaryPaidByHKDCheck; }
            set {
                Set(() => IsSalaryPaidByHKDCheck, ref _IsSalaryPaidByHKDCheck, value);
                OnSalaryPaidByHKDCheck(value);
            }
        }

        private bool _IsForeignInstantPaidAtMacauCheck;
        public bool IsForeignInstantPaidAtMacauCheck {
            get { return _IsForeignInstantPaidAtMacauCheck; }
            set {
                Set(() => IsForeignInstantPaidAtMacauCheck, ref _IsForeignInstantPaidAtMacauCheck, value);
                OnIsForeignInstantPaidAtMacauCheck(value);
            }
        }

        private Visibility _VisForeignCurrToHKD;
        public Visibility VisForeignCurrToHKD {
            get { return _VisForeignCurrToHKD; }
            set {
                Set(() => VisForeignCurrToHKD, ref _VisForeignCurrToHKD, value);
            }
        }

        private string _wAgentCode;
        public string wAgentCode {
            get { return _wAgentCode; }
            set { Set(() => wAgentCode, ref _wAgentCode, value); }
        }

        private string _wAgentName;
        public string wAgentName {
            get { return _wAgentName; }
            set { Set(() => wAgentName, ref _wAgentName, value); }
        }

        private Visibility _VisYearMth;
        public Visibility VisYearMth {
            get { return _VisYearMth; }
            set { Set(() => VisYearMth, ref _VisYearMth, value); }
        }

        private Visibility _VisSpGlobalPointFxRate;
        public Visibility VisSpGlobalPointFxRate {
            get { return _VisSpGlobalPointFxRate; }
            set {
                Set(() => VisSpGlobalPointFxRate, ref _VisSpGlobalPointFxRate, value);
            }
        }

        private Visibility _VisChkSalaryPaidByHKD;
        public Visibility VisChkSalaryPaidByHKD {
            get { return _VisChkSalaryPaidByHKD; }
            set { Set(() => VisChkSalaryPaidByHKD, ref _VisChkSalaryPaidByHKD, value); }
        }

        private Visibility _VisSpForeignOption;
        public Visibility VisSpForeignOption {
            get { return _VisSpForeignOption; }
            set { Set(() => VisSpForeignOption, ref _VisSpForeignOption, value); }
        }


        private Visibility _VisSpInstantMsg;
        public Visibility VisSpInstantMsg {
            get { return _VisSpInstantMsg; }
            set { Set(() => VisSpInstantMsg, ref _VisSpInstantMsg, value); }
        }

        private Visibility _VisChkForeignInstantPaidAtMacau;
        public Visibility VisChkForeignInstantPaidAtMacau {
            get { return _VisChkForeignInstantPaidAtMacau; }
            set { Set(() => VisChkForeignInstantPaidAtMacau, ref _VisChkForeignInstantPaidAtMacau, value); }
        }

        private Visibility _VisSpEliteMemberMsg;
        public Visibility VisSpEliteMemberMsg {
            get { return _VisSpEliteMemberMsg; }
            set { Set(() => VisSpEliteMemberMsg, ref _VisSpEliteMemberMsg, value); }
        }

        private bool _wConfirm;
        public bool wConfirm {
            get { return _wConfirm; }
            set { Set(() => wConfirm, ref _wConfirm, value); }
        }

        private ObservableCollection<GetSettleInstantPointExpenseResult> _AgentCommByDrinkGrpLst;
        public ObservableCollection<GetSettleInstantPointExpenseResult> AgentCommByDrinkGrpLst {
            get { return _AgentCommByDrinkGrpLst; }
            set { Set(() => AgentCommByDrinkGrpLst, ref _AgentCommByDrinkGrpLst, value); }
        }

        private ICommand _CheckAllCommand;
        public ICommand CheckAllCommand {
            get {
                if (_CheckAllCommand == null) {
                    _CheckAllCommand = new RelayCommand(() => OnCheckAllCommand());
                }
                return _CheckAllCommand;
            }
        }

        private ICommand _UncheckAllCommand;
        public ICommand UncheckAllCommand {
            get {
                if (_UncheckAllCommand == null) {
                    _UncheckAllCommand = new RelayCommand(() => OnUnCheckAllCommand());
                }
                return _UncheckAllCommand;
            }
        }

        private bool _IsAllExpTypeCheck;
        public bool IsAllExpTypeCheck {
            get { return _IsAllExpTypeCheck; }
            set { Set(() => IsAllExpTypeCheck, ref _IsAllExpTypeCheck, value); }
        }

        private bool _IsCheckAllCheck;
        public bool IsCheckAllCheck {
            get { return _IsCheckAllCheck; }
            set {
                Set(() => IsCheckAllCheck, ref _IsCheckAllCheck, value);
            }
        }

        private string _wRemark;
        public string wRemark {
            get { return _wRemark; }
            set { Set(() => wRemark, ref _wRemark, value); }
        }

        private SetSettleInstantV2Result _SettleInstantInfoSelectItem;
        public SetSettleInstantV2Result SettleInstantInfoSelectItem {
            get { return _SettleInstantInfoSelectItem; }
            set {
                Set(() => SettleInstantInfoSelectItem, ref _SettleInstantInfoSelectItem, value);
            }
        }

        private string _wIDNo;
        public string wIDNo {
            get { return _wIDNo; }
            set { Set(() => wIDNo, ref _wIDNo, value); }
        }

        private bool _IsRefreshEnable;
        public bool IsRefreshEnable {
            get { return _IsRefreshEnable; }
            set { Set(() => IsRefreshEnable, ref _IsRefreshEnable, value); }
        }

        private bool _IsYearMthEnable;
        public bool IsYearMthEnable {
            get { return _IsYearMthEnable; }
            set { Set(() => IsYearMthEnable, ref _IsYearMthEnable, value); }
        }

        private Visibility _VisSpl1;
        public Visibility VisSpl1 {
            get { return _VisSpl1; }
            set { Set(() => VisSpl1, ref _VisSpl1, value); }
        }

        private Visibility _VisSpl2;
        public Visibility VisSpl2 {
            get { return _VisSpl2; }
            set { Set(() => VisSpl2, ref _VisSpl2, value); }
        }

        private Visibility _VisDgSettleCompLst;
        public Visibility VisDgSettleCompLst {
            get { return _VisDgSettleCompLst; }
            set { Set(() => VisDgSettleCompLst, ref _VisDgSettleCompLst, value); }
        }


        private ObservableCollection<Option> _DeductExpenseOptLst;
        public ObservableCollection<Option> DeductExpenseOptLst {
            get { return _DeductExpenseOptLst; }
            set {
                Set(() => DeductExpenseOptLst, ref _DeductExpenseOptLst, value);
            }
        }

        private string __HideColumns = "";

        public string HideColumns { get { return __HideColumns; } set { Set(() => HideColumns, ref __HideColumns, value); } }
        #endregion

        #region function

        private async void LoadAgent(Action Loaded) {
            var pRt = new GetAgentByCodeInRt() {
                pAgentCodeIn = ParamIn.bAgentCodeIn
            };
            var rp = await _repository.GetAgentByCodeIn(pRt);
            if (rp.msg == "OK" && rp.wLst != null) {
                var data = rp.wLst.FirstOrDefault();
                string yearMth = ParamIn.bData as string;
                SetData(data, yearMth, string.IsNullOrEmpty(LoginInfo.wIsOverseaLocation) ? "N" : LoginInfo.wIsOverseaLocation);
                if (Loaded != null) Loaded();
            }
        }

        private async void LoadAgentCommByDrinkGrp() {
            GetSettleInstantPointExpenseRt pRt = new GetSettleInstantPointExpenseRt() {
                pYearMth = YearMonthVM.YearMth,
                pAgentCodeIn = __pAgentCodeIn,
                pLocationGrp = ""
            };
            var rp = await _repository.GetSettleInstantPointExpense(pRt);
            __iouAmt = 0;
            if (rp.wLst != null && rp.wLst.Count() > 0) {
                AgentCommByDrinkGrpLst = new ObservableCollection<GetSettleInstantPointExpenseResult>(rp.wLst);
            }
            wIOUInfo = string.Empty;
        }

        private void LoadDeductExpenseOptLst() {
            List<Option> _temp = new List<Option>();
            _temp.Add(new Option() { Key = "0", Title = Lang.txtShareExpOnly });
            _temp.Add(new Option() { Key = "1", Title = Lang.txtNonShareExpOnly });
            _temp.Add(new Option() { Key = "3", Title = Lang.txtAll });
            _temp.Add(new Option() { Key = "9", Title = Lang.global_txtUnSelectAll });
            DeductExpenseOptLst = new ObservableCollection<Option>(_temp.OrderBy(e => e.Key));
        }


        private async void LoadSettleInstantInfo() {
            GetSettleInstantRollingV2Rt pRt = new GetSettleInstantRollingV2Rt() {
                pCompNo = LoginInfo.wCompNo,
                pDate = LoginInfo.wInputDate,
                pShift = Convert.ToChar(LoginInfo.wInputShift),
                pYearMth = YearMonthVM.YearMth,
                pAgentCodeIn = __pAgentCodeIn,
                pLineGrp = LoginInfo.wLineGrp,
                pUpdBy = LoginInfo.wUserRid,
                pLocationGrp = LoginInfo.wCompLocationGrp,
                pSettleType = IsCheckSettleType ? "MI" : "I"
            };

            __curYearMth = YearMonthVM.YearMth;
            var rp = await _repository.GetSettleInstantRollingV2(pRt);
            __minRolling = 0;
            __expCard2CodeIn = "";
            __bfexpCardCodeIn = "";
            __lastCompShiftYearMth = "";
            __bPlayCardCodeIn = "";
            SettleInstantInfoLst = null;
            if (rp.wLst != null && rp.wLst.Count() > 0) {
                SettleInstantInfoLst = new ObservableCollection<GetSettleInstantRollingV2Result>(rp.wLst);
                SettleInstantInfoModel = this.SetInstantRollingModel(rp.wLst.ToList());
                var _data = rp.wLst.First();
                wInstantCommCardCode = _data.wInstCardCode;
                wInstantCommCardName = _data.wInstCardCName;
                wInstantExpCard2Code = _data.wExpCard2Code;
                wInstantExpCard2Name = _data.wExpCard2CName;
                wInstantBFExpCardCode = _data.wBFExpCardCode;
                wInstantBFExpCardName = _data.wBFExpCardCName;
                __bPlayCardCodeIn = _data.wInstantCardCodeInBPlay;
                AgentBPlayVM.wAgentCodeIn = __bPlayCardCodeIn;
                __rtnStatus = _data.wRtnStatus;

                __minRolling = _data.wMinRolling;
                __expCard2CodeIn = _data.wExpCard2CodeIn;
                __bfexpCardCodeIn = _data.wBFExpCardCodeIn;
                __lastCompShiftYearMth = _data.wLastCompShiftYearMth;

                if (_data.wRtnStatus != "OK") {
                    goto skipCheckHandle;
                }

                if (__isOverseaLocation == "Y") {
                    wGlobalPointFxRate = (double)_data.wGlobalPointFxRateToLocal;
                } else {
                    wGlobalPointFxRate = 1;
                }
                string _sRtnStatusDesc = _data.wRtnSettleTran;
                decimal? _bfPenalty = 0;
                // Show Instant Settle Information
                if (_sRtnStatusDesc == "EARLY PAID") {
                    _sRtnStatusDesc = "(" + Lang.txtEarlyInstant + ")";
                } else
                    _sRtnStatusDesc = "";
                //
                string __yearmth = _data.wYearMth;
                if (__isOverseaLocation == "N") {
                    TbYearMth = ": " + __yearmth.Substring(0, 4) + Lang.year + __yearmth.Substring(4, 2) + Lang.month + _sRtnStatusDesc;
                } else {
                    TbYearMth = ": " + DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATEMINUTE) + _sRtnStatusDesc;
                }
                // Show M Penalty
                TbPenaltyInfo = "";
                if (_bfPenalty != 0) {
                    TbPenaltyInfo = Lang.txtBFPenalty + ": " + ((double)(_bfPenalty)).ToString(ConstantString.STR_AMT_FORMAT_TWO);
                }

                skipCheckHandle:
                if (_data.wRtnStatus != "OK") {
                    if (_data.wRtnStatus.Trim() == "Missing Exchange Rate of Currency") {
                        ShowMessage(DialogType.Information, Lang.txtNoSettingWithCurrency);
                    } else {
                        ShowMessage(DialogType.Information, _data.wRtnStatus);
                    }
                    Set_CommandEnable(CommandLst.PreviewCommand, false);
                }

                //string _hideCol = "";
                //if (_data.wIsEnableDrinkRate != 'Y') {
                //    VisSpEliteMemberMsg = Visibility.Collapsed;
                //    _hideCol = "12";
                //} else {
                //    _hideCol = "";
                //    VisSpEliteMemberMsg = Visibility.Visible;
                //}
                //HideColumns = _hideCol + (_hideCol == "" ? "" : ",") + "13";
            }

            LoadCurrFxRate();
        }
        private UcMthEndFxRateViewModel __ucMthEndFxRateVM;
        public UcMthEndFxRateViewModel UcMthEndFxRateVM {
            get { return __ucMthEndFxRateVM; }
            set { Set(() => UcMthEndFxRateVM, ref __ucMthEndFxRateVM, value); }
        }
        private void LoadCurrFxRate() {

            if (UcMthEndFxRateVM == null) {
                UcMthEndFxRateVM = new UcMthEndFxRateViewModel() {
                    wType = MthEndFxRateType.INSTANT_SETTLE.ToString(),
                    wCurrCode = "",
                    HideColumns = "2,4",
                    ListViewHeight = 200,
                    VisYearMth = Visibility.Collapsed,
                    VisComboCurrency = Visibility.Collapsed,
                    VisSeachBtn = Visibility.Collapsed
                };
            }
            UcMthEndFxRateVM.wYear = YearMonthVM.YearMth.Substring(0, 4);
            UcMthEndFxRateVM.wMonth = YearMonthVM.YearMth.Substring(4, 2);
            UcMthEndFxRateVM.SearchCmd();

        }

        private void OnCommRate_LostFocusCommand(object par) {
            var item = par as SetSettleInstantV2Result;
            if (item == null) return;
            double _curValue = (double)(item.wCommRate ?? 0);
            int _curCompNo = 0;
            if (item.wRtnStatus == "OK" && __hasChanged == true) {
                _curCompNo = item.wCompNo ?? 0;
                foreach (var e in SettleInstantInfoLst) {
                    if (e.wRtnStatus == "OK" && e.wCompNo == _curCompNo) {
                        e.wCommRate = (decimal)_curValue;
                    }
                }

                this.UpdateInstantInfo();
            }
            __hasChanged = false;
        }
        private void OnCommRateMI_LostFocusCommand(object par) {
            var item = par as GetSettleInstantRollingV2Result;
            if (item == null) return;
            decimal _curValue = (item.wCommRate_MI);
            int _curCompNo = 0;
            if (item.wRtnStatus == "OK" && __hasChanged == true) {
                _curCompNo = item.wCompNo;
                foreach (var e in SettleInstantInfoLst) {
                    if (e.wRtnStatus == "OK" && e.wCompNo == _curCompNo) {
                        e.wCommRate_MI = (decimal)_curValue;
                    }
                }

                this.UpdateInstantInfo();
            }
            __hasChanged = false;
        }

        private void OnCommRate_ValueChangedCommand(object par) {
            __hasChanged = true;
        }
        private void OnCommRateMI_ValueChangedCommand(object par) {
            __hasChanged = true;
        }

        private void OnBorrower_LostFocusCommand() {
            UcCustomerVM.wCustCName = wBorrower;
        }

        private void OnSalaryPaidByHKDCheck(bool isCheck) {
            __isPaidByHKD = isCheck ? "Y" : "N";
        }
        private void OnIsForeignInstantPaidAtMacauCheck(bool isCheck) {
            wFxRate = "0";
            VisForeignCurrToHKD = isCheck ? Visibility.Visible : Visibility.Collapsed;
        }

        private void SetData(object data, string pPeriodCodeIn, string pIsOverseaLocation) {
            __pAgentCodeIn = (Utils.GetObjProperty(data, "wAgentCodeIn") ?? string.Empty).ToString();
            __isOverseaLocation = pIsOverseaLocation;
            __eliteMember = string.IsNullOrEmpty(Utils.GetObjProperty(data, "wEliteMember") as string) ? "" : Utils.GetObjProperty(data, "wEliteMember") as string;
            UcAgentVM.wAgentCodeIn = ParamIn.bAgentCodeIn;
            wAgentCode = Utils.GetObjProperty(data, "wAgentCode") as string;
            wAgentName = (Utils.GetObjProperty(data, "wCName") ?? string.Empty).ToString() + " " + (Utils.GetObjProperty(data, "wEName") ?? string.Empty).ToString();
            __pAgentCName = (Utils.GetObjProperty(data, "wCName") ?? string.Empty).ToString();
            DateTimePeriodVM.wFmDate = System.DateTime.UtcNow.AddHours(8);
            YearMonthVM.CompNo = LoginInfo.wCompNo;
            YearMonthVM.BindingYearMth = pPeriodCodeIn;
            wFxRate = "0";
            IsSalaryPaidByHKDCheck = false;
            UcCustomerVM.wIsEnabled = true;
            UcCustomerVM.wAgentCodeIn = __pAgentCodeIn;
            AgentBPlayVM.wIsEnabled = false;

            AgentBPlayVM.wAgentCodeIn = __bPlayCardCodeIn;

            VisYearMth = Visibility.Visible;
            VisSpInstantMsg = Visibility.Visible;
            VisSpForeignOption = Visibility.Collapsed; // hide
            VisChkSalaryPaidByHKD = Visibility.Collapsed;
            VisSpGlobalPointFxRate = Visibility.Collapsed;


            //string _hideCol = "";
            //if (string.IsNullOrEmpty(__eliteMember)) {
            //    VisSpEliteMemberMsg = Visibility.Collapsed;
            //    _hideCol = "12";
            //} else {
            //    _hideCol = "";
            //    VisSpEliteMemberMsg = Visibility.Visible;
            //}
            //HideColumns = _hideCol + (_hideCol == "" ? "" : ",") + "13";

        }

        private void OnCheckCommand(object par) {
            var _data = par as Model.InstantRollingModel;
            if (_data == null) return;
        }

        private void OnCheckAllExpTypeCommand(bool isCheck) {

        }

        private void OnCheckAllCommand() {
            if (SettleInstantInfoModel != null) {
                foreach (var e in SettleInstantInfoModel) {
                    if (e.w_TotalRoll > 0 && e.wRtnStatus == "OK") {
                        e.wConfirm = 1;
                    }
                }

                this.UpdateInstantInfo();
            }
        }
        private void OnUnCheckAllCommand() {
            if (SettleInstantInfoModel != null) {
                foreach (var e in SettleInstantInfoModel) {
                    if (e.w_TotalRoll > 0 && e.wRtnStatus == "OK") {
                        e.wConfirm = 0;
                    }
                }

                this.UpdateInstantInfo();
            }
        }
        public override bool Before_SavePrintCommand() {
            this.UpdateInstantInfo();

            if (__rtnStatus != "OK") {
                ShowMessage(DialogType.Caution, Lang.txtMsgCannotSave);
                return false;
            } else if (UcMthEndFxRateVM.MthEndFxRateLst == null || UcMthEndFxRateVM.MthEndFxRateLst.Count() == 0) {
                ShowMessage(DialogType.Caution, Lang.txtInvalidFxRate + Lang.global_txtPreparing);
                return false;
            } else if (__curYearMth != YearMonthVM.YearMth) {
                MessageBox.Show(Lang.txtHasPeriodUpdate);
                return false;
            } else if (SettleInstantInfoLst == null || SettleInstantInfoLst.Count == 0) {
                MessageBox.Show(Lang.txtNoRolling, Lang.txtError, MessageBoxButton.OK);
                return false;
            } else if (UcMthEndFxRateVM.MthEndFxRateLst != null && UcMthEndFxRateVM.MthEndFxRateLst.Count() > 0) {
                DataList<Base.BaseService.GetMthEndFxRateResult> _CurrList = UcMthEndFxRateVM.MthEndFxRateLst;
                foreach (Base.BaseService.GetMthEndFxRateResult _data in _CurrList) {
                    if (_data.wFxRateDaily <= 0 || _data.wFxRateDivideDaily <= 0 || (_data.wFxRateDaily == 1 && _data.wFxRateDivideDaily == 1)) {
                        MessageBox.Show(Lang.txtInvalidFxRate + ":" + _data.wCurrCode + "-->" + _data.wToCurrCode, Lang.txtError, MessageBoxButton.OK);
                        return false;
                    }
                }
            } else if (string.IsNullOrEmpty(wBorrower) && string.IsNullOrEmpty(__pAgentCName)) {
                MessageBox.Show(MsgLang.err_CUSTCNAME_EMPTY, Lang.txtError, MessageBoxButton.OK);
                return false;
            }
            return base.Before_SaveCommand();
        }

        public override bool Before_PreviewCommand() {
            this.UpdateInstantInfo();

            if (UcMthEndFxRateVM.MthEndFxRateLst == null || UcMthEndFxRateVM.MthEndFxRateLst.Count() == 0) {
                ShowMessage(DialogType.Caution, Lang.txtInvalidFxRate + Lang.global_txtPreparing);
                return false;
            }

            return base.Before_PreviewCommand();
        }
        public override void Run_SavePrintCommand() {
            this.UpdateInstantInfo();

            base.Run_SaveCommand();
            ProcessAction();
        }

        public override void Run_CloseCommand() {
            base.Run_CloseCommand();
        }

        public override void Run_PreviewCommand() {
            base.Run_PreviewCommand();
            IsBusy = true;

            string _instantCardCodeIn = this.AgentVM.wAgentCodeIn ?? string.Empty;

            if (_instantCardCodeIn != "") {
                if (_instantCardCodeIn == __bfexpCardCodeIn || _instantCardCodeIn == __expCard2CodeIn) {
                    IsBusy = false;
                    MessageBox.Show(Lang.txtInstantCommCard + Lang.txtError);
                    return;
                }
            }
            int _deductExpOpt = 3;
            decimal? _totRolling = 0;

            if (SettleInstantInfoLst != null) {
                foreach (var e in SettleInstantInfoLst) {
                    if (e.wConfirm == 1) {
                        _totRolling += e.w_TotalRoll;
                    }
                }
            }

            if (__minRolling > _totRolling || _totRolling <= 0) {
                IsBusy = false;
                ShowMessage(DialogType.Information, Lang.txtRollingTotal + Lang.msgErrNotSufficient);
                return;
            }
            if (AgentCommByDrinkGrpLst != null && AgentCommByDrinkGrpLst.Count > 0) {
                _deductExpOpt = Convert.ToInt16(DeductExpenseOpt);
            }

            string _strExtend;
            string _strReportName;
            _strReportName = "rSettleTranInstantV2";

            _strExtend = "";
            _strExtend = string.Format("pReport={0}&pCompNo={1}&pFDate={2}&pShift={3}&pYearMth={4}&pAgentCodeIns={5}&pLineGrp={6}&pMode={7}&pUpdBy={8}&" +
                                       "pDeductExpOpt={9}&pInstantCardCodeIn={10}&pWatermark={11}&pPaidAtMacau={12}&pCommToHKDFxRate={13}&pLocationGrp={14}&pGlobalPointFxRate={15}&" +
                                       "pCurrLst={16}&pSettleType={17}&pCompCurrencyLst={18}&pLangCode={19}&pCageCodeIn={20}&pCounter={21}",
                                       _strReportName, LoginInfo.wCompNo, (LoginInfo.wInputDate == null) ? "" : ((DateTime)LoginInfo.wInputDate).ToString(ConstantString.STR_DATETIME),
                                       LoginInfo.wInputShift, __curYearMth, __pAgentCodeIn, LoginInfo.wLineGrp,
                                       "V",
                                       LoginInfo.wUserRid, _deductExpOpt, _instantCardCodeIn, "PREVIEW", (IsForeignInstantPaidAtMacauCheck ? "Y" : "N"), 0,
                                       LoginInfo.wCompLocationGrp, Convert.ToDecimal(wGlobalPointFxRate),
                                       SerializeObj(), IsCheckSettleType ? "MI" : "I",
                                       SerializeObj_CompCurrency(),
                                       LoginInfo.wPrintoutLang,
                                       LoginInfo.wCageCodeIn,
                                       LoginInfo.wCounter);

            Call_ActiveReport(_strExtend, base.FunctionCd);
            IsBusy = false;
        }

        public string SerializeObj() {
            List<SettlementCurrList> _pLst = new List<SettlementCurrList>();
            DataList<Base.BaseService.GetMthEndFxRateResult> _Lst = UcMthEndFxRateVM.MthEndFxRateLst;
            foreach (Base.BaseService.GetMthEndFxRateResult _data in _Lst) {
                _pLst.Add(new SettlementCurrList() {
                    wTableType = "",
                    wCurr = _data.wCurrCode,
                    wFxRate = "1",
                    wFxRateDivide = _data.wFxRateDivide.ToString(),
                    wFxRateDaily = "1",
                    wFxRateDivideDaily = _data.wFxRateDivideDaily.ToString(),
                    wToCurr = _data.wToCurrCode
                });
            }

            XmlSerializer _s = new XmlSerializer(typeof(List<SettlementCurrList>));
            XmlSerializerNamespaces ns = new XmlSerializerNamespaces();

            //Add an empty namespace and empty value
            ns.Add("", "");
            StringWriter stringWriter = new StringWriter();

            _s.Serialize(stringWriter, _pLst, ns);

            string serializedXML = stringWriter.ToString();
            serializedXML = serializedXML.Replace("<?xml version=\"1.0\" encoding=\"utf-16\"?>", "");
            return serializedXML;
        }

        public List<eCurrLst> SerializeObjLst() {
            List<eCurrLst> _pLst = new List<eCurrLst>();
            DataList<Base.BaseService.GetMthEndFxRateResult> _Lst = UcMthEndFxRateVM.MthEndFxRateLst;
            foreach (Base.BaseService.GetMthEndFxRateResult _data in _Lst) {
                _pLst.Add(new eCurrLst() {
                    wTableType = "",
                    wCurr = _data.wCurrCode,
                    wFxRate = _data.wFxRate,
                    wFxRateDivide = _data.wFxRateDivide,
                    wFxRateDaily = _data.wFxRateDaily,
                    wFxRateDivideDaily = _data.wFxRateDivideDaily,
                    wToCurr = _data.wToCurrCode
                });
            }
            return _pLst;
        }

        public List<CompCurrencyLstV2> SerializeObj_CompCurrencyLst() {
            List<CompCurrencyLstV2> _pLst = new List<CompCurrencyLstV2>();
            foreach (var _data in SettleInstantInfoLst) {
                if (_data.wConfirm == 1) {
                    _pLst.Add(new CompCurrencyLstV2() {
                        wShowType_Display = _data.wShowType_Display,
                        wCompNo = (int)_data.wCompNo,
                        wCageCodeIn = _data.wCageCodeIn,
                        wChipCode = _data.wChipCode,
                        wPlayType = _data.wPlayType,
                        wCurrCode = _data.wCurrCode,
                        wCommRate = _data.wCommRate,
                        wCommRate_MI = _data.wCommRate_MI,
                        wDrinkRate = _data.wDrinkRate,
                        wSettleCurrCode = _data.wSettleCurrCode,
                        wRefNo = _data.wRefNo
                    });
                }
            }
            return _pLst;
        }

        public string SerializeObj_CompCurrency() {
            List<CompCurrencyLstV2> _pLst = new List<CompCurrencyLstV2>();
            foreach (var _data in SettleInstantInfoLst) {
                if (_data.wConfirm == 1) {
                    _pLst.Add(new CompCurrencyLstV2() {
                        wShowType_Display = _data.wShowType_Display,
                        wCompNo = (int)_data.wCompNo,
                        wCageCodeIn = _data.wCageCodeIn,
                        wChipCode = _data.wChipCode,
                        wPlayType = _data.wPlayType,
                        wCurrCode = _data.wCurrCode,
                        wCommRate = _data.wCommRate,
                        wCommRate_MI = _data.wCommRate_MI,
                        wDrinkRate = _data.wDrinkRate,
                        wSettleCurrCode = _data.wSettleCurrCode,
                        wRefNo = _data.wRefNo
                    });
                }
            }
            XmlSerializer _s = new XmlSerializer(typeof(List<CompCurrencyLstV2>));
            XmlSerializerNamespaces ns = new XmlSerializerNamespaces();

            //Add an empty namespace and empty value
            ns.Add("", "");
            StringWriter stringWriter = new StringWriter();
            _s.Serialize(stringWriter, _pLst, ns);
            string serializedXML = stringWriter.ToString();
            serializedXML = serializedXML.Replace("<?xml version=\"1.0\" encoding=\"utf-16\"?>", "");
            return serializedXML;
        }

        private void OnRefreshCommand() {
            IsAllExpTypeCheck = false;
            IsCheckAllCheck = false;
            LoadAgentCommByDrinkGrp();
            LoadSettleInstantInfo();
        }

        private async void ProcessAction() {
            string _instantCardCodeIn = AgentVM.wAgentCodeIn ?? string.Empty;
            string _instantCardCodeInBPlay = AgentBPlayVM.wAgentCodeIn ?? string.Empty;
            if (_instantCardCodeIn != "") {
                if (_instantCardCodeIn == __bfexpCardCodeIn || _instantCardCodeIn == __expCard2CodeIn) {
                    MessageBox.Show(Lang.txtInstantCommCard + Lang.txtError);
                    return;
                }
            } else if ((base.UpdateUserRid ?? 0) == 0) {
                MessageBox.Show(Lang.global_msgEmptyUsr);
                return;
            }

            IsBusy = true;
            string _shareExp = "0";
            string _nonshareExp = "0";
            int _deductExpOpt = 3;
            decimal? _totRolling = 0;
            decimal? _shareExpAmt = 0;
            decimal? _nonshareExpAmt = 0;

            string _wRemark = wRemark;
            decimal? _totRollingBPlay = 0;

            __updByUserRid = base.UpdateUserRid ?? 0;
            if (__customerRid == 0) {
                var _sStatus = await SetUpdateCustomerForSettleTranInstant();
            }
            if (UcCustomerVM.UcPhotoVM.NewPhoto) {
                UcCustomerVM.UcPhotoVM.SaveFile(__customerRid.ToString());
            }
            if (SettleInstantInfoLst != null && SettleInstantInfoLst.Count > 0) {

                foreach (var e in SettleInstantInfoLst) {
                    if (e.wConfirm == 1) {
                        _totRolling += e.w_TotalRoll;
                    }
                }

                if (__minRolling > _totRolling || _totRolling <= 0) {
                    IsBusy = false;
                    ShowMessage(DialogType.Information, Lang.txtRollingTotal + Lang.msgErrNotSufficient);
                    return;
                } else if (_totRollingBPlay != 0 && _instantCardCodeInBPlay == "") {
                    IsBusy = false;
                    ShowMessage(DialogType.Information, Lang.statusPlsSelect + " - " + Lang.txtInstantCardBPlay);
                    return;
                }
                // 如有B數時, 但沒有自定即出咭, Warning User
                if (_totRollingBPlay != 0 && _instantCardCodeIn == "") {
                    if (MessageBox.Show(Lang.txtWarnMsgInstantBPlay, "", MessageBoxButton.YesNo, MessageBoxImage.Question, MessageBoxResult.No) == MessageBoxResult.No) {
                        IsBusy = false;
                        return;
                    }
                }

                if (_totRollingBPlay == 0)
                    _instantCardCodeInBPlay = string.Empty;
                if (AgentCommByDrinkGrpLst != null && AgentCommByDrinkGrpLst.Count > 0) {
                    _deductExpOpt = Convert.ToInt16(DeductExpenseOpt);
                }
                _wRemark = wRemark;

                if (UcCustomerVM.wCustomerRID != null) {
                    __customerRid = UcCustomerVM.wCustomerRID ?? 0;
                }

                if (__customerRid == 0) {
                    ShowMessage(DialogType.Error, Lang.global_txtCustomerGroup_ST + " - " + Lang.global_msgInfoNotFound);
                    IsBusy = false;
                    return;
                } else if ((_shareExp == "0" && _shareExpAmt > 0) || (_nonshareExp == "0" && _nonshareExpAmt > 0)) {
                    if (MessageBox.Show(Lang.txtConfirmNotDeductExpense + "?", "", MessageBoxButton.OKCancel) == MessageBoxResult.Cancel) {
                        IsBusy = false;
                        return;
                    }
                }

                GetSettleInstantInfo_Invoke(LoginInfo.wCompNo, LoginInfo.wInputDate, LoginInfo.wInputShift,
                        __curYearMth, __pAgentCodeIn, LoginInfo.wLineGrp,
                        "D", "Y", "", "", base.UpdateUserRid ?? 0, _deductExpOpt,
                        _instantCardCodeIn, (IsForeignInstantPaidAtMacauCheck ? "Y" : "N"), Convert.ToDecimal(wFxRate == "" ? "0" : wFxRate),
                        LoginInfo.wCompLocationGrp, Convert.ToDecimal(wGlobalPointFxRate), SerializeObjLst(), __customerRid, _wRemark, IsCheckSettleType ? "MI" : "I",
                        _instantCardCodeInBPlay,
                        SerializeObj_CompCurrencyLst(),
                        base.UpdateAuthRid ?? 0,
                        LoginInfo.wCageCodeIn,
                        "1");
            } else {
                IsBusy = false;
                ShowMessage(DialogType.Information, Lang.txtError + " - Expected");
                return;
            }
            __updByActionCode = string.Empty;
        }

        private async Task<int> SetUpdateCustomerForSettleTranInstant() {
            int _rtn = 0;
            if (!string.IsNullOrEmpty(UcCustomerVM.wCustCName) && string.IsNullOrEmpty(wBorrower))
                wBorrower = UcCustomerVM.wCustCName;

            var pRt = new SetUpdateCustomerForSettleTranInstantRt() {
                wCustomerCName = (!string.IsNullOrEmpty(wBorrower)) ? wBorrower : __pAgentCName,
                wAgentCodeIn = __pAgentCodeIn,
                wCompNo = LoginInfo.wCompNo,
                wIDNo = wIDNo,
                wUpdBy = base.UpdateUserRid ?? 0,
                wUpdDt = DateTime.UtcNow.AddHours(8)
            };
            var rp = await _repository.SetUpdateCustomerForSettleTranInstant(pRt);
            if (rp.msg == "OK") {
                __customerRid = rp.wNewRow;
            }
            _rtn = 1;
            return _rtn;
        }

        private async void GetSettleInstantInfo_Invoke(
            int? pCompNo,
            DateTime? pDate,
            string pShift,
            string pYearMth,
            string pAgentCodeIn,
            string pLineGrp,
            string pShowType,
            string pCreateRec,
            string pMode,
            string pSettleTranNo,
            long? pUpdBy,
            int pDeductExpOpt,
            string pInstantCardCodeIn,
            string pPaidAtMacau,
            decimal pCommToHKDFxRate,
            string pLocationGrp,
            decimal pGlobalPointFxRate,
            List<eCurrLst> pCurrLst,
            long? pCustomerRid,
            string pRemark,
            string pSettleType,
            string pInstantCardCodeInBPlay,
            List<CompCurrencyLstV2> pCompCurrencyLst,
            long? pAuthBy,
            string pCageCodeIn,
            string pCounter
            ) {
            var pRt = new SetSettleInstantV2Rt() {
                pInstantCardCodeInBPlay = pInstantCardCodeInBPlay,
                pCurrLst = pCurrLst.ToArray(),
                pAgentCodeIn = pAgentCodeIn,
                pCommToHKDFxRate = pCommToHKDFxRate,
                pCompNo = pCompNo,
                pCreateRec = pCreateRec,
                pCustomerRid = pCustomerRid,
                pDate = pDate,
                pDeductExpOpt = pDeductExpOpt,
                pGlobalPointFxRate = pGlobalPointFxRate,
                pInstantCardCodeIn = pInstantCardCodeIn,
                pLineGrp = pLineGrp,
                pLocationGrp = pLocationGrp,
                pMode = pMode,
                pPaidAtMacau = pPaidAtMacau,
                pRemark = pRemark,
                pSettleTranNo = pSettleTranNo,
                pSettleType = pSettleType,
                pShift = pShift,
                pShowType = pShowType,
                pUpdBy = pUpdBy,
                pYearMth = pYearMth,
                pCompCurrencyLst = pCompCurrencyLst.ToArray(),
                pAuthBy = pAuthBy,
                pCageCodeIn = pCageCodeIn,
                pCounter = pCounter
            };
            var rp = await _repository.SetSettleInstantV2(pRt);
            if (rp.msg != "OK") {
                ShowMessage(DialogType.Error, Lang.cbConfirmSettleTran + Lang.msgErrFail + ":" + rp.msg);
                IsBusy = false;
            } else {
                if (rp.wLst.Count() > 0) {
                    if (rp.wLst.FirstOrDefault().wRtnStatus == "OK") {
                        __SettleTranNo = rp.wLst.FirstOrDefault().wRtnSettleTran;
                        IsRefreshEnable = false;
                        IsYearMthEnable = false;
                        VisSpl1 = Visibility.Collapsed;
                        VisSpl2 = Visibility.Collapsed;
                        VisDgSettleCompLst = Visibility.Collapsed;

                        //send sms
                        GetSettleTranInstantBySettleTranNo(__SettleTranNo, pYearMth, pUpdBy);
                        IsBusy = false;
                        Run_CloseCommand(true);
                    } else {
                        if (rp.wLst.FirstOrDefault().wRtnStatus.Contains("NO COMMISSION"))
                            ShowMessage(DialogType.Error, Lang.txtError + ":" + Lang.txtCommNotEnoughPaidExpense);
                        else if (string.IsNullOrEmpty(rp.wLst.FirstOrDefault().wRtnStatus))
                            ShowMessage(DialogType.Error, Lang.txtError + ": (Unexptected) No Error Message Return");
                        else
                            ShowMessage(DialogType.Information, rp.wLst.FirstOrDefault().wRtnStatus);
                        IsBusy = false;
                        OnRefreshCommand();
                    }
                } else {
                    IsBusy = false;
                    ShowMessage(DialogType.Error, Lang.txtError);
                }
            }
        }

        private async void GetSettleTranInstantBySettleTranNo(string pSettleTranNo, string pYearMth, long? pUpdBy) {
            var pRt = new GetSettleTranInstantBySettleTranNoRt() {
                pSettleTranNo = pSettleTranNo
            };
            //SendTransferSMS(pSettleTranNo);

            var rp = await _repository.GetSettleTranInstantBySettleTranNo(pRt);
            var s = new RollsMary.Base.Model.SMSPreviewModel();

            List<object> _smsResultList = new List<object>();
            List<Share.Models.SMS.SetSMSModel> smsModelList = new List<Share.Models.SMS.SetSMSModel>();
            Share.Models.SMS.SetSMSModel _smsModel = new Share.Models.SMS.SetSMSModel();
            _smsModel.pSettleTranNo = pSettleTranNo;
            _smsModel.SMSType = SMSTemplateType.SMS_SETTLE_TRAN_INSTANT;
            _smsModel.MainCompNo = LoginInfo.wCompMainNo;
            _smsModel.ActionType = 'I';
            _smsModel.pUpdBy = base.UpdateUserRid ?? 0;
            smsModelList.Add(_smsModel);
            //支出即出佣SMS
            _smsModel = new Share.Models.SMS.SetSMSModel();
            _smsModel.pSettleTranNo = pSettleTranNo;
            _smsModel.MainCompNo = LoginInfo.wCompMainNo;
            _smsModel.ActionType = 'I';
            _smsModel.pUpdBy = base.UpdateUserRid ?? 0;
            _smsModel.SMSType = SMSTemplateType.SMS_SETTLE_TRAN_INSTANT_TO;
            smsModelList.Add(_smsModel);

            BaseSetSMS(smsModelList);

            // SMS            
            IsBusy = false;


            // Print Out the commisssion Slip 列印佣金單            
            ShowMessage(DialogType.Information, Lang.global_msgSuccess);
            SymCryptography _symCrpt = new SymCryptography(SymCryptography.ServiceProviderEnum.AES);
            _symCrpt.Salt = Lang.wSalt;
            string _strExtend;
            string strReportName;
            _strExtend = "";
            strReportName = "rSettleTranInstantV2";

            _strExtend = string.Format("pReport={0}&pYearMth={1}&pLineGrp={2}&pSettleTranNo={3}&pLocationGrp={4}&pUpdBy={5}&pIsConfirm=Y&pLangCode={6}",
                                     strReportName, pYearMth, LoginInfo.wLineGrp, pSettleTranNo, LoginInfo.wCompLocationGrp, pUpdBy, LoginInfo.wPrintoutLang);
            Call_ActiveReport(_strExtend, base.FunctionCd);

            OnRefreshCommand();
        }

        private async void SendTransferSMS(string pSettleTranNo) {
            var pRt = new GetSettleInstant_ChipTranGuidRt() {
                pSettleTranNo = pSettleTranNo
            };
            var rp = await _repository.GetSettleInstant_ChipTranGuid(pRt);
            List<GetSettleInstant_ChipTranGuidResult> _GuidList = rp.wLst.ToList();

            foreach (GetSettleInstant_ChipTranGuidResult GuidData in _GuidList) {
                SendExchangeSMS(GuidData.wGuid, "SettleInstant");
            }
        }
        #endregion

        private async void Call_ActiveReport(string pParam, string pFunctionCd = null, int filterRowNumber = 0) {
            try {
                GenAccessTokenRp _rp = await _repository.GenAccessToken(pParam);
                if (_rp == null) return;
                if (_rp.msg == ConstantString.STR_OK) {
                    GetActiveRptRp _grp = await _repository.GetActiveReport(_rp.bToken);
                    if (_grp.msg == "OK") {
                        if (_grp.pData == null || _grp.pData.Length == 0)
                            throw new CustomException(Lang.global_msgNoRecord);
                        Open_Files(_grp.pData, pFunctionCd, ExportFileType.PDF, 0);
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _grp.msg);
                    }
                } else {
                }
            } catch (CustomException _ce) {
                ShowMessage(_ce.dialogType, _ce.Message);
            } catch (Exception ex) {
                throw ex;
            }
        }

        public override bool Before_SearchCommand() {
            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            base.Run_SearchCommand();
            OnRefreshCommand();
        }

        private void _UcCustomerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            __customerRid = 0;
            wBorrower = "";
            if (e.PropertyName == "wCustCName") {
                wBorrower = UcCustomerVM.wCustCName;
                if (UcCustomerVM.wCustomerRID != null) {
                    __customerRid = (long)UcCustomerVM.wCustomerRID;
                }
            }
        }

        private ObservableCollection<Model.InstantRollingModel> SetInstantRollingModel(List<GetSettleInstantRollingV2Result> pRollingLst) {

            var _rollingQuery = from item in pRollingLst
                                group item by new {
                                    item.wAgentCodeIn,
                                    item.wCompCName,
                                    item.wCompNo,
                                    item.wShowType_Display,
                                    item.wCurrCode,
                                    item.wSettleCurrCode,
                                    item.wChipCode,
                                    item.wPlayType,
                                    item.wPlayTypeDesc,
                                    item.wCommRate,
                                    item.wCommRate_MI,
                                    item.wRtnStatus
                                } into x
                                select new Model.InstantRollingModel {

                                    wCompCName = x.Key.wCompCName,
                                    wCompNo = x.Key.wCompNo,
                                    wShowType_Display = x.Key.wShowType_Display,
                                    wCurrCode = x.Key.wCurrCode,
                                    wSettleCurrCode = x.Key.wSettleCurrCode,
                                    wChipCode = x.Key.wChipCode,
                                    wPlayType = x.Key.wPlayType,
                                    wPlayTypeDesc = x.Key.wPlayTypeDesc,
                                    w_TotalRoll = x.Sum(q => q.w_TotalRoll),
                                    wC_Roll = x.Sum(q => q.wC_Roll),
                                    wMI_Roll = x.Sum(q => q.wMI_Roll),
                                    wCommRate = x.Key.wCommRate,
                                    wCommRate_MI = x.Key.wCommRate_MI,
                                    wRefNoLst = x.Select(s => s.wRefNo).ToList(),
                                    wRtnStatus = x.Key.wRtnStatus
                                };

            return new ObservableCollection<Model.InstantRollingModel>(_rollingQuery);
        }

        private void UpdateInstantInfo() {
            //SettleInstantInfoLst

            foreach (Model.InstantRollingModel _model in SettleInstantInfoModel) {

                List<GetSettleInstantRollingV2Result> results = (from p in SettleInstantInfoLst
                                                                 where p.wCompNo == _model.wCompNo
                                                                 && p.wShowType_Display == _model.wShowType_Display
                                                                 && p.wCurrCode == _model.wCurrCode
                                                                 && p.wSettleCurrCode == _model.wSettleCurrCode
                                                                 && p.wChipCode == _model.wChipCode
                                                                 && p.wPlayType == _model.wPlayType
                                                                 && (_model.wRefNoLst == null || _model.wRefNoLst.Contains(p.wRefNo))

                                                                 select p).ToList();

                foreach (GetSettleInstantRollingV2Result _rollingV2 in results) {
                    _rollingV2.wConfirm = _model.wConfirm;
                    _rollingV2.wCommRate = _model.wCommRate;
                    _rollingV2.wCommRate_MI = _model.wCommRate_MI;
                }

            }
        }
    }
}
