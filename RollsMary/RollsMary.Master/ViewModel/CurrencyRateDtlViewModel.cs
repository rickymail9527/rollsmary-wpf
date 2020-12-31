using RollsMary.Master.MasterService;
using RollsMary.Master.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System.Linq;


namespace RollsMary.Master.ViewModel {
    public class CurrencyRateDtlViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<CurrencyRateDtlViewModel>(TypeKey);
        }

        #region private properties
        private IMasterRepository __repository;
        #endregion private properties

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.CURRENCY_RATE_DTL;
            SetDtlTitleName(Lang.typeCURRENCY_RATE_LST_Core);
            //@@ModuleTitle = this.TitleName;
            base.Set_ViewModel();
        }

        #region requests
        #endregion requests

        //Constructor
        public CurrencyRateDtlViewModel(IMasterRepository pRepository) {
            __repository = pRepository;

        }

        #region commands

        #endregion commands

        #region getters and setters
        private GetCurrencyRateResult _currencyRateData;
        public GetCurrencyRateResult CurrencyRateData { get { return _currencyRateData; } set { Set(() => CurrencyRateData, ref _currencyRateData, value); } }

        private bool __showNewCurrency = false;
        public bool ShowNewCurrency {
            get {
                return __showNewCurrency;
            }
            set {
                Set(() => ShowNewCurrency, ref __showNewCurrency, value);
            }
        }

        private bool __selectedNewCurrency = false;
        public bool SelectedNewCurrency {
            get { return __selectedNewCurrency; }
            set { Set(() => SelectedNewCurrency, ref __selectedNewCurrency, value); }
        }

        private string __newCurrCName = "";
        public string NewCurrCName {
            get { return __newCurrCName; }
            set { Set(() => NewCurrCName, ref __newCurrCName, value); }
        }

        private string __newCurrEName = "";
        public string NewCurrEName {
            get { return __newCurrEName; }
            set { Set(() => NewCurrEName, ref __newCurrEName, value); }
        }

        private string __newCurrCode = "";
        public string NewCurrCode {
            get { return __newCurrCode; }
            set { Set(() => NewCurrCode, ref __newCurrCode, value); }
        }

        private RollsMary.Base.ViewModel.UserControls.UcDateViewModel _UcDateVM1;
        public RollsMary.Base.ViewModel.UserControls.UcDateViewModel UcDateVM1 {
            get {
                //Load when using control
                if (_UcDateVM1 == null) {
                    _UcDateVM1 = new RollsMary.Base.ViewModel.UserControls.UcDateViewModel();
                    _UcDateVM1.IsShowDate = true;
                }
                return _UcDateVM1;
            }
        }

        private RollsMary.Base.ViewModel.UserControls.UcDateViewModel _UcDateVM2;
        public RollsMary.Base.ViewModel.UserControls.UcDateViewModel UcDateVM2 {
            get {
                //Load when using control
                if (_UcDateVM2 == null) {
                    _UcDateVM2 = new RollsMary.Base.ViewModel.UserControls.UcDateViewModel();
                    _UcDateVM2.IsShowYearMth = true;
                }
                return _UcDateVM2;
            }
        }
        private bool __IsDateChecked = false;
        public bool IsDateChecked {
            get { return __IsDateChecked; }
            set {
                Set(() => IsDateChecked, ref __IsDateChecked, value);
                if (__IsDateChecked) {
                    UcDateVM2.wIsEnabled = false;
                    //UcDateVM2.wYearMth = "";
                    UcDateVM1.wIsEnabled = true;
                    if (CurrencyRateData != null) {
                        UcDateVM1.wDate = CurrencyRateData.wDate;
                    }
                }
            }
        }

        private bool __IsYearMthChecked = false;
        public bool IsYearMthChecked {
            get { return __IsYearMthChecked; }
            set {
                Set(() => IsYearMthChecked, ref __IsYearMthChecked, value);
                if (__IsYearMthChecked) {
                    UcDateVM1.wIsEnabled = false;
                    //UcDateVM1.wDate = null;
                    UcDateVM2.wIsEnabled = true;
                    if (CurrencyRateData != null) {
                        if (string.IsNullOrEmpty(CurrencyRateData.wYearMth))
                            UcDateVM2.wYearMth = LoginInfo.wYearMth;
                        else {
                            UcDateVM2.wYearMth = CurrencyRateData.wYearMth;
                        }
                    }
                }
            }
        }

        private bool __IsDateEnabled = false;
        public bool IsDateEnabled {
            get { return __IsDateEnabled; }
            set {
                Set(() => IsDateEnabled, ref __IsDateEnabled, value);
            }
        }
        private bool __IsYearMthEnabled = false;
        public bool IsYearMthEnabled {
            get { return __IsYearMthEnabled; }
            set {
                Set(() => IsYearMthEnabled, ref __IsYearMthEnabled, value);
            }
        }
        #endregion

        #region public functions

        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }

        public override bool Before_SaveCommand() {
            //Do Checking in Before Command, it will run before all action code checking
            if ((IsDateChecked && UcDateVM1.wDate == null) || (IsYearMthChecked && string.IsNullOrEmpty(UcDateVM2.wYearMth)) || CurrencyRateData.wToCurrCode == null ||
                    (SelectedNewCurrency == false && CurrencyRateData.wCurrCode == null)) {
                ShowMessage(DialogType.Caution, Lang.global_msgMissData);
                return false;
            }

            return base.Before_SaveCommand();
        }

        public override void Run_DelCommand() {
            //if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.msgAskConfirm, MessageBoxButton.OKCancel) == MessageBoxResult.OK) {
            SaveData(ActionType.DELETE);
            base.Run_DelCommand();
            //}
        }

        public override void Preload() {

            if (ParamIn.bData is GetCurrencyRateResult) {
                CurrencyRateData = ParamIn.bData as GetCurrencyRateResult;
            }
            if (CurrencyRateData.wType == "DATE") {
                IsDateChecked = true;
                UcDateVM2.wYearMth = LoginInfo.wYearMth;
            } else if (CurrencyRateData.wType == "MONTH") {
                IsYearMthChecked = true;
                UcDateVM1.wDate = null;
            }
            ShowNewCurrency = PageActionType.HasFlag(ActionType.INSERT);
            if (ShowNewCurrency) {
                Set_CommandEnable(CommandLst.DelCommand, false);
                IsDateEnabled = true;
                IsYearMthEnabled = true;
                IsDateChecked = true;
                UcDateVM2.wYearMth = LoginInfo.wYearMth;
            } else {
                IsDateEnabled = false;
                IsYearMthEnabled = false;
            }
            CurrencyRateData.wCompNo = LoginInfo.wCompNo;
            base.Preload();
        }

        public override void Run_CloseCommand() {
            base.Run_CloseCommand();
        }
        #endregion public functions

        #region private functions
        private async void SaveData(ActionType? bActionType = null) {
            if (SelectedNewCurrency) {
                CurrencyRateData.wCName = __newCurrCName;
                CurrencyRateData.wEName = __newCurrEName;
                CurrencyRateData.wCurrCode = __newCurrCode;
            } else {
                CurrencyRateData.wCName = Share.Global.SysInfo.CurrencyList.Where(w => w.wCurrCode == CurrencyRateData.wCurrCode).Select(s => s.wCName).FirstOrDefault() ?? "";
                CurrencyRateData.wEName = Share.Global.SysInfo.CurrencyList.Where(w => w.wCurrCode == CurrencyRateData.wCurrCode).Select(s => s.wEName).FirstOrDefault() ?? "";
            }

            //CurrencyRateData.wUpdBy = base.UpdateUserRid;
            CurrencyRateData.wUpdBy = base.UpdateUserRid ?? 0;
            if (IsDateChecked) {
                CurrencyRateData.wType = "DATE";
                CurrencyRateData.wDate = UcDateVM1.wDate;
                CurrencyRateData.wYearMth = null;
            } else {
                CurrencyRateData.wType = "MONTH";
                CurrencyRateData.wYearMth = UcDateVM2.wYearMth;
                CurrencyRateData.wDate = null;

                //Update FxRate and HKDRolling in eRollTranDtl
                //if (CurrencyRateData.wType.Equals("MONTH") && CurrencyRateData.wToCurrCode.Equals("HKD")) {
                //    //Param
                //    System.Text.StringBuilder sb = new System.Text.StringBuilder();
                //    sb.AppendLine(string.Format("@pCurrCode = {0}, ",CurrencyRateData.wCurrCode));
                //    sb.AppendLine(string.Format("@pYearMth = {0}, ", CurrencyRateData.wYearMth));
                //    sb.AppendLine(string.Format("@pFxRate = {0}, ", CurrencyRateData.wFxRate));
                //    sb.AppendLine(string.Format("@pErrMsg = '' "));
                //    string _wSpParam = sb.ToString();
                //    string _wSpName = "spa.SetRecalFxRate";
                //    string _wProcsType = "RECALFXRATE";
                //    int _wCompNo = LoginInfo.wCompNo;
                //    long _wUpdBy = LoginInfo.wUserRid??0;
                //    await __repository.SetQueProcs(new SetQueProcsRt { wCompNo = _wCompNo,wProcsType = _wProcsType,wSpName = _wSpName,wSpParam = _wSpParam,wUpdBy = _wUpdBy });
                //}
            }
            SetCurrencyRateRp _rp = await __repository.SetCurrencyRate(CurrencyRateData, bActionType == null ? this.PageActionType : bActionType.Value);
            if (_rp.msg == "OK") {
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                base.Run_CloseCommand(PopupResultType.Success);
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rp.msg);
            }

        }
        #endregion private functions
    }
}