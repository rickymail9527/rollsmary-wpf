using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using RollsMary.TeleBet.Service;
using RollsMary.TeleBet.TelebetService;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text.RegularExpressions;

namespace RollsMary.TeleBet.ViewModel.Popup {
    public class PopupSCMv3TelbCageBuyChipViewModel : Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupSCMv3TelbCageBuyChipViewModel>(TypeKey);
        }

        #region private properties
        private ITelebetRepository __repository;
        private string __dialCode;
        private string __phoneNo;
        #endregion private properties

        #region Constructor
        public PopupSCMv3TelbCageBuyChipViewModel(ITelebetRepository pRepository) {
            __repository = pRepository;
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

        private bool _EnableVoiceBetting = true;
        public bool EnableVoiceBetting {
            get {
                //2019-05-06 卡卡灣 語音投注 Enable(原本是Disable)
                return true;
                //return (LoginInfo.wCompNo != 30);
            }
        }

        private bool _IsVoiceBetting;
        public bool IsVoiceBetting {
            get { return _IsVoiceBetting; }
            set { Set(() => IsVoiceBetting, ref _IsVoiceBetting, value); }
        }

        private string _CurrCode;
        public string CurrCode {
            get { return _CurrCode; }
            set { Set(() => CurrCode, ref _CurrCode, value); }
        }

        private string _TelSMS;
        public string TelSMS {
            get { return _TelSMS; }
            set { Set(() => TelSMS, ref _TelSMS, value); }
        }

        private string _DialCode;
        public string DialCode {
            get { return _TelSMS; }
            set { Set(() => TelSMS, ref _TelSMS, value); }
        }

        private long _CustomerRID;
        public long CustomerRID {
            get { return _CustomerRID; }
            set { Set(() => CustomerRID, ref _CustomerRID, value); }
        }

        private decimal? _RollingChip;
        public decimal? RollingChip {
            get { return _RollingChip; }
            set { Set(() => RollingChip, ref _RollingChip, value); }
        }

        private string __regexSMS = @"^\+[0-9]{10,}$|^\+[0-9]{10,}(,\+[0-9]{10,})+$"; //(+11 digits or more),(+11 digits or more)
        private string __regexSMSCountry = @"\+(" + string.Join("|", SysInfo.CountryCode.Select(q => q.wDialCode)) + ")"; // SCM 一次性買碼 CHECK 電話 DIAL CODE 
        #endregion

        #region public function
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.POPUPSCMV3TELBCAGEBUYCHIP;
            ModuleTitle = Lang.typePOPUPSCMV3TELBCAGEBUYCHIP_Core;

            TitleName = Lang.typePOPUPSCMV3TELBCAGEBUYCHIP_Core;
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
            if (string.IsNullOrEmpty(TelSMS) || TelSMS.Contains(",") || !Regex.IsMatch(TelSMS, __regexSMS)) {
                ShowMessage(DialogType.Caution, Lang.global_msgErrTelSMSFormatInvalid);
                return false;
            }


            //2018-08-03 Check CountryCode（SCM 一次性買碼 CHECK 電話 DIAL CODE ）

            if (!Regex.IsMatch(TelSMS, __regexSMSCountry)) {
                ShowMessage(DialogType.Caution, Lang.global_msgErrTelSMSFormatInvalid);
                return false;
            } else {
                List<string> _dialCodeList = SysInfo.CountryCode.Select(q => q.wDialCode.ToString()).ToList();
                foreach (string _tempDialcode in _dialCodeList) {
                    if (TelSMS.Length > (_tempDialcode.Length + 1) && TelSMS.Substring(1, _tempDialcode.Length) == _tempDialcode) {
                        __dialCode = _tempDialcode;
                        __phoneNo = TelSMS.Substring(_tempDialcode.Length + 1);
                    }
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
        private async void LoadData() {
            try {
                if (ParamIn.bData is GetCustomerTelbResult) {
                    GetCustomerTelbResult _CustomerTelbResult = ParamIn.bData as GetCustomerTelbResult;
                    CustomerRID = _CustomerTelbResult.RowID;
                    IsVoiceBetting = true;//2018-02-22 R#44396,OP#15894 一次性買碼時間加入讓客人選擇 [語音]/[非語音]投注,默认为Y
                    if (string.IsNullOrEmpty(_CustomerTelbResult.wTelbCurrCode)) {
                        CurrCode = "CNY";
                    } else {
                        CurrCode = _CustomerTelbResult.wTelbCurrCode;
                    }

                    IsBusy = true;
                    GetUsrSMSTel_ByUser_TelbRp _rp = await __repository.GetUsrSMSTel_ByUser_TelbAsync(new GetUsrSMS_TelbRt() {
                        pCustomerRid = CustomerRID
                    });

                    if (_rp.msg == "OK") {
                        List<GetUsrSMSTel_ByUser_TelbResult> UsrSMSTel_ByUser = new List<GetUsrSMSTel_ByUser_TelbResult>(_rp.wLst);
                        if (UsrSMSTel_ByUser != null && UsrSMSTel_ByUser.Count > 0) {
                            GetUsrSMSTel_ByUser_TelbResult _tempResult = UsrSMSTel_ByUser.Where(s => s.wType == "CUST").LastOrDefault();
                            if (_tempResult != null && !string.IsNullOrEmpty(_tempResult.wDialCode) && !string.IsNullOrEmpty(_tempResult.wTel)) {
                                TelSMS = "+" + _tempResult.wDialCode + _tempResult.wTel;
                            }
                        }
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _rp.msg);
                    }
                }

            } catch (Exception ex) {
                throw ex;
            } finally {
                IsBusy = false;
            }
        }

        private async void SaveData() {
            try {
                IsBusy = true;
                CallFundInRequestRt _rt = new CallFundInRequestRt();
                _rt.pCustomerRID = CustomerRID;
                _rt.pCompNo = UcCompanyVM.wCompNo;
                _rt.pCageCodeIn = UcCompanyVM.wCageCodeIn;
                _rt.pCurrCode = CurrCode;
                _rt.pDialCd = __dialCode;
                _rt.pPhoneNo = __phoneNo;
                _rt.pIsVoiceBetting = IsVoiceBetting;
                _rt.pRollingChip = RollingChip ?? 0;
                CallFundInRequestRp _rtn = await __repository.CallFundInRequestAsync(_rt);
                if (_rtn.msg == "OK") {
                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                    base.Run_CloseCommand(PopupResultType.Success);
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn.msg);
                }
            } catch (System.Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _ex.InnerException);
            } finally {
                IsBusy = false;
            }

        }
        #endregion
    }
}
