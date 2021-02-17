using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using RollsMary.TeleBet.Service;
using RollsMary.TeleBet.TelebetService;
using System.Collections.Generic;
using System.Linq;
using System.Text.RegularExpressions;

namespace RollsMary.TeleBet.ViewModel {
    public class TelbOneTimeViewModel : Base.ViewModel.ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<TelbOneTimeViewModel>(TypeKey);
        }

        #region private properties
        private ITelebetRepository _repository;
        #endregion private properties

        #region Constructor
        public TelbOneTimeViewModel(ITelebetRepository pRepository) {
            _repository = pRepository;
        }
        #endregion

        #region getters and setters
        private RollsMary.Base.ViewModel.UserControls.UcCompanyViewModel _UcCompanyVM;
        public RollsMary.Base.ViewModel.UserControls.UcCompanyViewModel UcCompanyVM {
            get {
                //Load when using control
                if (_UcCompanyVM == null) {
                    _UcCompanyVM = new RollsMary.Base.ViewModel.UserControls.UcCompanyViewModel();
                    _UcCompanyVM.IsShowAllLocation = UcCompanyVM.IsShowComp = _UcCompanyVM.IsShowCurrCode = _UcCompanyVM.IsShowAllCompany = _UcCompanyVM.IsShowLocation = false;
                    _UcCompanyVM.IsShowDropDownComp = true;
                }
                return _UcCompanyVM;
            }
        }

        public List<Share.Models.CurrencyModel> CurrList {
            get {
                return SysInfo.CurrencyList.OrderBy(p => p.wCurrCode).ToList();
            }
        }

        private GetCustomerTelebetReservation_TelebetResult _GetCustomerTelebetReservation_TelebetResult;
        public GetCustomerTelebetReservation_TelebetResult GetCustomerTelebetReservation_TelebetResult {
            get {
                if (_GetCustomerTelebetReservation_TelebetResult == null) {
                    _GetCustomerTelebetReservation_TelebetResult = new GetCustomerTelebetReservation_TelebetResult();
                }
                return _GetCustomerTelebetReservation_TelebetResult;
            }
            set { Set(() => GetCustomerTelebetReservation_TelebetResult, ref _GetCustomerTelebetReservation_TelebetResult, value); }
        }

        private bool _Editable = true;
        public bool Editable {
            get {
                return _Editable;
            }
            set { Set(() => Editable, ref _Editable, value); }
        }

        private bool _EnableVoiceCall = true;
        public bool EnableVoiceCall {
            get {
                return (LoginInfo.wCompNo != 30);
            }
        }

        private ActionTelebetMovementRt _TelbOneTimeResult;
        public ActionTelebetMovementRt TelbOneTimeResult {
            get {
                if (_TelbOneTimeResult == null) {
                    _TelbOneTimeResult = new ActionTelebetMovementRt();
                }
                return _TelbOneTimeResult;
            }
            set { Set(() => TelbOneTimeResult, ref _TelbOneTimeResult, value); }
        }

        private string _pCurrCode;
        public string pCurrCode {
            get { return _pCurrCode; }
            set { Set(() => pCurrCode, ref _pCurrCode, value); }
        }

        private string _pTelSMS;
        public string pTelSMS {
            get { return _pTelSMS; }
            set { Set(() => pTelSMS, ref _pTelSMS, value); }
        }

        private long? _pReservationRid;
        public long? pReservationRid {
            get { return _pReservationRid; }
            set { Set(() => pReservationRid, ref _pReservationRid, value); }
        }

        private long _pTelebetLogRid;
        public long pTelebetLogRid {
            get { return _pTelebetLogRid; }
            set { Set(() => pTelebetLogRid, ref _pTelebetLogRid, value); }
        }

        private string __regexSMS = @"^\+[0-9]{10,}$|^\+[0-9]{10,}(,\+[0-9]{10,})+$"; //(+11 digits or more),(+11 digits or more)
        private string __regexSMSCountry = @"\+(" + string.Join("|", SysInfo.CountryCode.Select(q => q.wDialCode)) + ")"; // SCM 一次性買碼 CHECK 電話 DIAL CODE 
        #endregion

        #region public function
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.TELBONETIME;
            ModuleTitle = Lang.typeTELBONETIME_Core;

            SetDtlTitleName(Lang.typeTELBONETIME_Core);
            base.Set_ViewModel();
        }

        public override void Preload() {
            LoadData();
            if (LoginInfo.wCompNo == 30) {
                ShowMessage(DialogType.Information, Lang.txtCAGAYAN_MustVoiceCall);
            }
            base.Preload();
        }

        public override bool Before_SaveCommand() {
            if (string.IsNullOrEmpty(pTelSMS) || !Regex.IsMatch(pTelSMS, __regexSMS)) {
                ShowMessage(DialogType.Caution, Lang.global_msgErrTelSMSFormatInvalid);
                return false;
            }
            //2018-08-03 Check CountryCode（SCM 一次性買碼 CHECK 電話 DIAL CODE ）
            var telList = pTelSMS.Split(',');
            for (int i = 0; i < telList.Length; i++) {
                if (!Regex.IsMatch(telList[i], __regexSMSCountry)) {
                    ShowMessage(DialogType.Caution, Lang.global_msgErrTelSMSFormatInvalid);
                    return false;
                }
            }
            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }
        #endregion

        #region private function
        private void LoadData() {
            if (ParamIn.bData is GetCustomerTelbResult) {
                GetCustomerTelbResult _CustomerTelbResult = ParamIn.bData as GetCustomerTelbResult;
                pTelSMS = _CustomerTelbResult.wTelbSMS;
                TelbOneTimeResult.pTelbCustId = _CustomerTelbResult.wTelbCustomerID;
                TelbOneTimeResult.pIsVoiceCall = "Y";//2018-02-22 R#44396,OP#15894 一次性買碼時間加入讓客人選擇 [語音]/[非語音]投注,默认为Y
                if (string.IsNullOrEmpty(_CustomerTelbResult.wTelbCurrCode)) {
                    pCurrCode = "CNY";
                } else {
                    pCurrCode = _CustomerTelbResult.wTelbCurrCode;
                }
            } else if (ParamIn.bData is GetCustomer_ByRowID_TelebetResult) {
                GetCustomer_ByRowID_TelebetResult _CustomerTelbResult = ParamIn.bData as GetCustomer_ByRowID_TelebetResult;
                pTelSMS = _CustomerTelbResult.wTelbSMS;
                TelbOneTimeResult.pTelbCustId = _CustomerTelbResult.wTelbCustomerID;
                TelbOneTimeResult.pIsVoiceCall = "Y";//2018-02-22 R#44396,OP#15894 一次性買碼時間加入讓客人選擇 [語音]/[非語音]投注,默认为Y
                if (string.IsNullOrEmpty(_CustomerTelbResult.wTelbCurrCode)) {
                    pCurrCode = "CNY";
                } else {
                    pCurrCode = _CustomerTelbResult.wTelbCurrCode;
                }
            } else if (ParamIn.bData is GetCustomerTelebetReservation_TelebetResult) {
                this.TitleName = Lang.txtConfirmReservationRec;
                Editable = false;

                GetCustomerTelebetReservation_TelebetResult = ParamIn.bData as GetCustomerTelebetReservation_TelebetResult;

                pTelSMS = GetCustomerTelebetReservation_TelebetResult.wTelSMS;
                pTelebetLogRid = GetCustomerTelebetReservation_TelebetResult.RowID;

                TelbOneTimeResult.pRolling = GetCustomerTelebetReservation_TelebetResult.wRolling;
                TelbOneTimeResult.pTelbCustId = GetCustomerTelebetReservation_TelebetResult.wTelbCustomerID;
                TelbOneTimeResult.pIsVoiceCall = GetCustomerTelebetReservation_TelebetResult.wIsVoiceCall;//2018-02-22 R#44396,OP#15894 一次性買碼時間加入讓客人選擇 [語音]/[非語音]投注,默认为Y
                if (string.IsNullOrEmpty(GetCustomerTelebetReservation_TelebetResult.wTelbCurrCode)) {
                    pCurrCode = "CNY";
                } else {
                    pCurrCode = GetCustomerTelebetReservation_TelebetResult.wTelbCurrCode;
                }
            }
        }

        private async void SaveData() {
            try {
                IsBusy = true;
                //Update reservation status when approve request.
                if (_GetCustomerTelebetReservation_TelebetResult != null) {
                    _repository.WriteCustTelebetLog(
                                        new WriteCustTelebetLogRt() {
                                            pRowID = pTelebetLogRid
                                            ,
                                            pRequestStatus = 'S'
                                        });
                }

                TelbOneTimeResult.pAction = 'i';
                TelbOneTimeResult.pLogType = "BUYCHIPONCE";
                TelbOneTimeResult.pOperateType = "CAGE";
                TelbOneTimeResult.pSessionID = -1;
                TelbOneTimeResult.pRollTranID = -1;
                TelbOneTimeResult.pCompNo = UcCompanyVM.wCompNo;
                TelbOneTimeResult.pCageCodeIn = UcCompanyVM.wCageCodeIn;
                TelbOneTimeResult.pCustomerRid = null;
                TelbOneTimeResult.pRtnStatus = null;
                TelbOneTimeResult.pRtnResponse = null;
                TelbOneTimeResult.pUpdBy = base.UpdateUserRid ?? 0;
                TelbOneTimeResult.pCurrCode = pCurrCode;
                TelbOneTimeResult.pTelSMS = pTelSMS;
                TelbOneTimeResult.pReservationRid = pTelebetLogRid;
                ActionTelebetMovementRp _rtn = await _repository.ActionTelebetMovement(TelbOneTimeResult);
                if (_rtn.msg == "OK") {
                    if (_rtn.pRtnCode == "0001") {
                        ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                        base.Run_CloseCommand();
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn.pErrMessage);
                    }
                    IsBusy = false;
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn.msg);
                    IsBusy = false;
                }
            } catch (System.Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _ex.InnerException);
            }

        }
        #endregion

    }
}
