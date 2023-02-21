using RollsMary.Accounting.AccountingService;
using RollsMary.Accounting.Service;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;

namespace RollsMary.Accounting.ViewModel {
    public class FxRateDtlViewModel : ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<FxRateDtlViewModel>(TypeKey);
        }

        #region private properties

        private IAccountingRepository __repository = new AccountingRepository();


        #endregion

        #region Constructor
        public FxRateDtlViewModel() {

        }
        #endregion Constructor

        #region public function
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.FXRATEDTL;
            SetDtlTitleName(Lang.typeFXRATEDTL_Core);
            base.Set_ViewModel();
        }

        public override void Preload() {
            LoadRateList();
            LoadData();
            base.Preload();
        }

        public override bool Before_DelCommand() {
            return base.Before_DelCommand();
        }

        public override void Run_DelCommand() {
            SaveData(ActionType.DELETE);
            base.Run_DelCommand();
        }

        public override bool Before_SaveCommand() {

            if (_isNewCurr) {
                FxRateResult.wCurrCode = this.newCurrCode.Replace(" ", "");
                FxRateResult.wCurrDesc = _newCurrCName;
            } else {
                FxRateResult.wCurrCode = (currencyCode != null) ? currencyCode.wCurrCode : string.Empty; ;
                FxRateResult.wCurrDesc = "";
            }

            FxRateResult.wToCurrCode = (toCurrencyCode != null) ? toCurrencyCode.wCurrCode : string.Empty; ;

            if (FxRateResult.wCurrRate <= 0) {
                ShowMessage(DialogType.Error, Lang.global_msgErrCannotBeNegativeOrZero);
                return false;
            }

            if (FxRateResult.wCurrRateDivide <= 0) {
                ShowMessage(DialogType.Error, Lang.global_msgErrCannotBeNegativeOrZero);
                return false;
            }

            if (string.IsNullOrEmpty(FxRateResult.wCurrCode)) {
                ShowMessage(DialogType.Error, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.global_txtCurrency));
                return false;
            }

            if (string.IsNullOrEmpty(FxRateResult.wToCurrCode)) {
                ShowMessage(DialogType.Error, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.global_txtExchangeCurrCode));
                return false;
            }

            if (FxRateResult.wCurrCode == FxRateResult.wToCurrCode) {
                ShowMessage(DialogType.Error, string.Format(Lang.global_msgFieldACannotMatchFieldB, Lang.global_txtCurrency, Lang.global_txtExchangeCurrCode));
                return false;
            }
            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {

            FxRateResult.wCurrRateDivide = FxRateResult.wCurrRateDivide ?? 1;
            FxRateResult.wYear = _UcDateVM.wYear;
            FxRateResult.wMonth = _UcDateVM.wMonth;
            FxRateResult.wUpdBy = base.UpdateUserRid ?? 0;
            FxRateResult.wUpdDt = Utils.Now;

            SaveData(PageActionType);
            base.Run_SaveCommand();
        }

        #endregion

        //兩個combo的數據源和SelectedItem沒綁定
        #region getter and setter

        private UcDateViewModel _UcDateVM;
        public UcDateViewModel UcDateVM {
            get {
                if (_UcDateVM == null) {
                    _UcDateVM = new UcDateViewModel() {
                        IsShowYearMth = true
                    };
                }
                return _UcDateVM;
            }
        }

        private ObservableCollection<GetNormalFxMasterResult> _FxRateLst;
        public ObservableCollection<GetNormalFxMasterResult> FxRateLst {
            get {
                return _FxRateLst;
            }
            set {
                Set(() => FxRateLst, ref _FxRateLst, value);
            }
        }

        private GetFxRate_ByRowIDResult _fxRateResult;
        public GetFxRate_ByRowIDResult FxRateResult {
            get { return _fxRateResult; }
            set { Set(() => FxRateResult, ref _fxRateResult, value); }
        }

        private GetNormalFxMasterResult _currencyCode;
        public GetNormalFxMasterResult currencyCode {
            get {
                return _currencyCode;
            }
            set {
                Set(() => currencyCode, ref _currencyCode, value);
            }
        }

        private GetNormalFxMasterResult _toCurrencyCode;
        public GetNormalFxMasterResult toCurrencyCode {
            get {
                return _toCurrencyCode;
            }
            set {
                Set(() => toCurrencyCode, ref _toCurrencyCode, value);
            }
        }

        private bool _isNewCurr;
        public bool isNewCurr {
            get {
                return _isNewCurr;
            }
            set {
                Set(() => isNewCurr, ref _isNewCurr, value);
            }
        }

        private Visibility _VisIsNewCurr;
        public Visibility VisIsNewCurr {
            get {
                return _VisIsNewCurr;
            }
            set {
                Set(() => VisIsNewCurr, ref _VisIsNewCurr, value);
            }
        }

        private string _newCurrCName = "";
        public string newCurrCName {
            get {
                return _newCurrCName;
            }
            set {
                Set(() => newCurrCName, ref _newCurrCName, value);
            }
        }

        private string _newCurrCode;
        public string newCurrCode {
            get {
                return _newCurrCode;
            }
            set {
                Set(() => newCurrCode, ref _newCurrCode, value);
            }
        }



        private string _currFxRateDivide;
        public string currFxRateDivide {
            get {
                return _currFxRateDivide;
            }
            set {
                Set(() => currFxRateDivide, ref _currFxRateDivide, value);
            }
        }

        #endregion

        #region private function

        private void LoadRateList() {
            GetNormalFxMasterRp _u = __repository.GetNormalFxMaster();
            if (_u.wRecordCount > 0 && _u.msg == "OK") {
                FxRateLst = new ObservableCollection<GetNormalFxMasterResult>(_u.wLst.OrderBy(q => q.wCurrCode));
            }
        }

        private async void LoadData() {
            if (ParamIn.bActionType == ActionType.INSERT) {
                FxRateResult = new GetFxRate_ByRowIDResult();
                _UcDateVM.wYearMth = LoginInfo.wYearMth;
                VisIsNewCurr = Visibility.Visible;
                isNewCurr = false;
                PageActionType = ActionType.INSERT;
                Set_CommandEnable(CommandLst.DelCommand, false);
            } else {
                GetByRowIdRt _rt = new GetByRowIdRt() { RowID = (ParamIn == null) ? -1 : ParamIn.bRowID };
                GetFxRate_ByRowIDRp _c = await __repository.GetFxRate_ByRowID(_rt);
                if (_c.msg == "OK") {
                    FxRateResult = _c.wLst;
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _c.msg);
                }

                if (FxRateResult == null) {
                    FxRateResult = new GetFxRate_ByRowIDResult() { RowID = -1 };
                }

                VisIsNewCurr = Visibility.Collapsed;
                _UcDateVM.wYearMth = _fxRateResult.wYear + _fxRateResult.wMonth;
                PageActionType = ActionType.UPDATE;

            }

            if (String.IsNullOrEmpty(_fxRateResult.wCurrCode)) {
                // this.currencyCode = FxRateLst.Where(s => s.wCurrCode == "RMB").FirstOrDefault();
                this.currencyCode = null;
            } else {
                this.currencyCode = FxRateLst.Where(s => s.wCurrCode == _fxRateResult.wCurrCode).FirstOrDefault();
            }
            // FxRate Product
            if (FxRateResult.wCurrRate <= 0) {
                FxRateResult.wCurrRate = 0;
            }
            // FxRate Divide
            if (FxRateResult.wCurrRateDivide <= 0) {
                FxRateResult.wCurrRateDivide = 0;
            }
            // ToCurrCode
            if (String.IsNullOrEmpty(_fxRateResult.wToCurrCode)) {
                // toCurrencyCode = FxRateLst.Where(s => s.wCurrCode == "HKD").FirstOrDefault();
                toCurrencyCode = null;
            } else {
                //this.cbToCurrCode.SelectedItem = __currentRate.wToCurrCode;
                toCurrencyCode = FxRateLst.Where(s => s.wCurrCode == _fxRateResult.wToCurrCode).FirstOrDefault();
            }
        }

        private async void SaveData(ActionType _actionType) {
            List<GetFxRate_ByRowIDResult> _fxRateLst = new List<GetFxRate_ByRowIDResult> { _fxRateResult };
            OnlyMsgRp _rp = await __repository.SetFxRate(_fxRateLst, _actionType == ActionType.INSERT ? 'I' : _actionType == ActionType.DELETE ? 'D' : 'U');
            if (_rp.msg == "OK") {
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                Run_CloseCommand();
            } else {
                ShowMessage(DialogType.Information, Lang.global_msgError + "\n" + _rp.msg);
            }
        }

        #endregion
    }
}
