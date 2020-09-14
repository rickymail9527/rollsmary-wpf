using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.ComponentModel;
using System.Linq;
using System.Windows;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Expense.ExpenseService;
using RollsMary.Expense.Model;
using RollsMary.Expense.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;

namespace RollsMary.Expense.ViewModel {
    /// <summary>
    /// SUNPOS消費管理->SUNPOS消費記錄
    /// </summary>
    public class ExpTranSunPosDtlViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        #region private properties

        private ExpenseRepository _repository = new ExpenseRepository();

        #endregion

        #region Constructor

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.EXPTRANSUNPOSDTL;
            ModuleTitle = Lang.typeEXPTRANSUNPOSDTL_Core;
            SetDtlTitleName(Lang.typeEXPTRANSUNPOSDTL_Core);

            base.Set_ViewModel();
        }

        #endregion

        #region getters and setters
        private EditExpTranSunPosMessage _ParamInMessage;
        public EditExpTranSunPosMessage ParamInMessage {
            get {
                if (_ParamInMessage == null) {
                    _ParamInMessage = new EditExpTranSunPosMessage();
                }
                return _ParamInMessage;
            }
            set {
                Set(() => ParamInMessage, ref _ParamInMessage, value);
            }
        }

        public List<CurrencyModel> CurrencyList {
            get {
                return SysInfo.CurrencyList.Where(q => LoginInfo.wCurrCodeAvailable.Contains(q.wCurrCode)).ToList();
            }
        }

        public bool IsNew {
            get {
                return ParamInMessage.bActionType == ActionType.INSERT;
            }
        }

        public Visibility EditVisable {
            get {
                return ParamInMessage.bActionType == ActionType.INSERT ? Visibility.Collapsed : Visibility.Visible;
            }
        }

        private GetExpTranCard_ByRowIDResult _ExpTranCardResult;
        public GetExpTranCard_ByRowIDResult ExpTranCardResult { get { return _ExpTranCardResult; } set { Set(() => ExpTranCardResult, ref _ExpTranCardResult, value); } }

        private ObservableCollection<GetCompCageListResult> _CompCageResult;
        public ObservableCollection<GetCompCageListResult> CompCageResult { get { return _CompCageResult; } set { Set(() => CompCageResult, ref _CompCageResult, value); } }

        private ObservableCollection<GetAgentCardResult> _AgentCardResult;
        public ObservableCollection<GetAgentCardResult> AgentCardResult { get { return _AgentCardResult; } set { Set(() => AgentCardResult, ref _AgentCardResult, value); } }

        private GetCompCageListResult _SelectedCompany;
        public GetCompCageListResult SelectedCompany { get { return _SelectedCompany; } set { Set(() => SelectedCompany, ref _SelectedCompany, value); } }

        private List<string> _Years;
        public List<string> Years { get { return _Years; } set { Set(() => Years, ref _Years, value); } }

        private List<string> _Months;
        public List<string> Months { get { return _Months; } set { Set(() => Months, ref _Months, value); } }

        private string _SelectedCardCodeIn;
        public string SelectedCardCodeIn { get { return _SelectedCardCodeIn; } set { Set(() => SelectedCardCodeIn, ref _SelectedCardCodeIn, value); } }

        private UcCompanyViewModel _UcCompanyVM;
        public UcCompanyViewModel UcCompanyVM {
            get {
                if (_UcCompanyVM == null) {
                    _UcCompanyVM = new UcCompanyViewModel();
                    _UcCompanyVM.IsShowCage = true;
                    _UcCompanyVM.IsShowLocation = false;
                    _UcCompanyVM.IsShowCurrCode = false;
                    _UcCompanyVM.IsShowDropDownComp = true;

                }
                return _UcCompanyVM;
            }
        }

        private UcAgentViewModel _UcAgentCodeVM;
        public UcAgentViewModel UcAgentCodeVM {
            get {
                if (_UcAgentCodeVM == null) {
                    _UcAgentCodeVM = new UcAgentViewModel(this.FunctionCd);
                    _UcAgentCodeVM.PropertyChanged += _UcAgentCodeVM_PropertyChanged;
                }
                return _UcAgentCodeVM;
            }
        }

        private UcDateViewModel _UcDateVM;
        public UcDateViewModel UcDateVM {
            get {
                if (_UcDateVM == null) {
                    _UcDateVM = new UcDateViewModel();
                    _UcDateVM.IsShowYearMth = true;
                }
                return _UcDateVM;
            }
        }

        private UcAgentAuthViewModel __UcAgentAuthVM;
        public UcAgentAuthViewModel UcAgentAuthVM {
            get {
                if (__UcAgentAuthVM == null) {
                    __UcAgentAuthVM = new UcAgentAuthViewModel();
                }
                return __UcAgentAuthVM;
            }
        }

        #endregion

        #region public Function

        public override void Preload() {
            if (ParamIn != null && ParamIn is EditExpTranSunPosMessage) {
                ParamInMessage = ParamIn as EditExpTranSunPosMessage;
            }

            if (ParamInMessage.RowId > 0 && ParamInMessage.pActionType == 'U') {
                LoadData();
            } else {
                Set_CommandEnable(CommandLst.DelCommand, false);

                ExpTranCardResult = new GetExpTranCard_ByRowIDResult() {

                    wCompNo = LoginInfo.wCompNo,
                    wCageCodeIn = LoginInfo.wCageCodeIn,
                    wShift = LoginInfo.wInputShift[0],
                    wDate = (DateTime)LoginInfo.wInputDate,
                    wCurDateTime = null,
                    wCustName = "",
                    wExpTypeCode = "",
                    wPeriodCodeIn = LoginInfo.wPeriodCodeIn,
                    wExpCName = "",
                    wExpEName = "",
                    wExpSubCName = "",
                    wExpSubEName = "",
                    wCurCode = LoginInfo.wCurrCode,
                    wPrice = 0,
                    wUnit = 1,
                    wAmount = 0,
                    wRemark = "",
                    wRoomNo = "",
                    wRoomCfmCode = "",
                    wRoomExpAmt = 0,
                    wExpLocation = "",
                    wExpType = "E",
                    wExpGroup = "SUNPOS",
                    wDeductType = "DC",
                    wVoucherNo = "",
                    wNight = 0,
                    wPrtPage = 1,
                    wPrtRow = 1,
                    wIsAdj = 'Y',
                    wExpCategory = "",
                    wGuid = "",
                    wIsDeposit = 'N',
                    wIsDepositDone = 'N',
                    wProductCategory = "",
                    wProductDetail = "",
                    wBookingRid = -1,
                    wBookingActionRid = -1,
                    wIsDepositExposed = 'N',
                    wBookingStatus = ""
                };

                if (!String.IsNullOrWhiteSpace(LoginInfo.wPeriodCodeIn)) {
                    var array = LoginInfo.wPeriodCodeIn.Split('_');
                    UcDateVM.wYearMth = array[1];
                }
            }

            base.Preload();
        }

        public override bool Before_SaveCommand() {
            if (!Validation())
                return false;

            return base.Before_SaveCommand();
        }

        public override bool Before_DelCommand() {
            if (LoginInfo.wCompNo != ExpTranCardResult.wCompNo) {
                ShowMessage(DialogType.Caution, Lang.txtMsgInfoCannotEditOtherCompanyData);
                return false;
            }

            return base.Before_DelCommand();
        }

        public override void Run_SaveCommand() {
            ExpTranCardResult.wUpdBy = base.UpdateUserRid ?? 0;
            ExpTranCardResult.wUpdDt = DateTime.UtcNow.AddHours(8);
            ExpTranCardResult.wAmount = ExpTranCardResult.wPrice * ExpTranCardResult.wUnit;
            ExpTranCardResult.wVoucherDt = ExpTranCardResult.wDate;

            if (ParamInMessage.bActionType == ActionType.INSERT) {
                ExpTranCardResult.wCompNo = UcCompanyVM.wCompNo;
                ExpTranCardResult.wCageCodeIn = UcCompanyVM.wCageCodeIn;
                ExpTranCardResult.wAgentCode = UcAgentCodeVM.wAgentCode;
                ExpTranCardResult.wAgentCodeIn = UcAgentCodeVM.wAgentCodeIn;
                ExpTranCardResult.wAgentCName = UcAgentCodeVM.wAgentCName;
                ExpTranCardResult.wYearMth = UcDateVM.wYearMth;
                ExpTranCardResult.wAgentCodeIn_Auth = UcAgentAuthVM.wAuthAgentCodeIn;
            }
            SaveData(ParamInMessage.pActionType);
        }

        public override void Run_DelCommand() {
            SaveData('D');
        }

        public override void Cleanup() {
            if (_UcCompanyVM != null) {
                _UcCompanyVM.Cleanup();
            }

            if (_UcAgentCodeVM != null) {
                _UcAgentCodeVM.PropertyChanged -= _UcAgentCodeVM_PropertyChanged;
                _UcAgentCodeVM.Cleanup();
            }

            if (_UcDateVM != null) {
                _UcDateVM.Cleanup();
            }

            if (__UcAgentAuthVM != null) {
                __UcAgentAuthVM.Cleanup();
            }

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<ExpTranSunPosDtlViewModel>(TypeKey);
        }

        #endregion

        #region private Function

        private void _UcAgentCodeVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wAgentCodeIn":
                    UcAgentAuthVM.wAgentCodeIn = UcAgentCodeVM.wAgentCodeIn;
                    break;
                default:
                    break;
            }
        }

        private async void LoadData() {
            try {
                IsBusy = true;

                GetExpTranCard_ByRowIDRp _u = await _repository.GetExpTranCard_ByRowId(ParamInMessage.RowId);
                if (_u.msg == "OK") {
                    ExpTranCardResult = _u.wLst;
                    Set_CommandEnable(CommandLst.DelCommand, ExpTranCardResult != null && LoginInfo.wCompNo == ExpTranCardResult.wCompNo && LoginInfo.wCageCodeIn == ExpTranCardResult.wCageCodeIn);
                    Set_CommandEnable(CommandLst.SaveCommand, ExpTranCardResult != null && LoginInfo.wCompNo == ExpTranCardResult.wCompNo && LoginInfo.wCageCodeIn == ExpTranCardResult.wCageCodeIn);
                    if (ExpTranCardResult != null) {
                        UcAgentCodeVM.wAgentCodeIn = ExpTranCardResult.wAgentCodeIn;
                        UcAgentAuthVM.wAuthAgentCodeIn = ExpTranCardResult.wAgentCodeIn_Auth;
                        UcDateVM.wYearMth = ExpTranCardResult.wYearMth;

                        UcCompanyVM.SelectedCompany = UcCompanyVM.CompanyResult.Where(e => e.wCompNo == ExpTranCardResult.wCompNo && e.wCageCodeIn == ExpTranCardResult.wCageCodeIn).FirstOrDefault();
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } finally {
                IsBusy = false;
            }

        }

        private async void SaveData(char pActionType) {
            try {
                IsBusy = true;

                SetExpTranCardRp _rtn = new SetExpTranCardRp();
                _rtn = await _repository.SetExpTranCard(new List<GetExpTranCard_ByRowIDResult>() { ExpTranCardResult }, pActionType);
                if (_rtn.msg == "OK") {
                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                    Run_CloseCommand();
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn.msg);
                }
            } finally {
                IsBusy = false;
            }

        }

        private bool Validation() {
            if (LoginInfo.wCompNo != ExpTranCardResult.wCompNo) {
                ShowMessage(DialogType.Caution, Lang.global_msgInfoCannotEditOtherCompanyData);
                return false;
            }

            return DoValidation(new Dictionary<string, bool>() {
                  {string.Format(Lang.global_msgInfoFieldSelectMissing,Lang.wYearMth) ,string.IsNullOrEmpty(UcDateVM.wYearMth)},
                {string.Format(Lang.global_msgInfoFieldInputMissing,Lang.wAgentCode), UcAgentCodeVM.wAgentCodeIn==null},
                 {string.Format(Lang.global_msgInfoFieldSelectMissing,Lang.wCurrCode) ,string.IsNullOrEmpty(ExpTranCardResult.wCurCode)},

            });
        }

        #endregion
    }
}
