using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using RollsMary.TeleBet.Model.Message;
using RollsMary.TeleBet.Service;
using RollsMary.TeleBet.TelebetService;
using RollsMary.TeleBet.View;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Reflection;
using System.Windows;
using System.Windows.Input;

namespace RollsMary.TeleBet.ViewModel {
    public class CustomerTelbDtlViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<CustomerTelbDtlViewModel>(TypeKey);
        }

        #region private properties
        private ITelebetRepository _repository;
        #endregion private properties

        #region Constructor
        public CustomerTelbDtlViewModel(ITelebetRepository pRepository) {
            _repository = pRepository;
        }
        #endregion

        #region getters and setters
        private Visibility __IsVisTelbCreditAvaliable = Visibility.Visible;
        public Visibility IsVisTelbCreditAvaliable {
            get { return __IsVisTelbCreditAvaliable; }
            set { Set(() => IsVisTelbCreditAvaliable, ref __IsVisTelbCreditAvaliable, value); }
        }


        private UcAgentViewModel __ucAgentCdVM;
        public UcAgentViewModel UcAgentCdVM {
            get {
                if (__ucAgentCdVM == null) {
                    __ucAgentCdVM = new UcAgentViewModel(this.FunctionCd);
                }
                return __ucAgentCdVM;
            }
            set { Set(() => UcAgentCdVM, ref __ucAgentCdVM, value); }
        }

        private bool __IsCNameReadOnly;
        public bool IsCNameReadOnly {
            get { return __IsCNameReadOnly; }
            set { Set(() => IsCNameReadOnly, ref __IsCNameReadOnly, value); }
        }

        private GetCustomer_ByRowID_TelebetResult _CustomerResult;
        public GetCustomer_ByRowID_TelebetResult CustomerResult {
            get { return _CustomerResult; }
            set {
                Set(() => CustomerResult, ref _CustomerResult, value);
                CustomerResult.PropertyChanged += CustomerResult_PropertyChanged;
            }
        }

        private decimal _TxtNumTelbCreditAvaliable;
        public decimal TxtNumTelbCreditAvaliable {
            get { return _TxtNumTelbCreditAvaliable; }
            set { Set(() => TxtNumTelbCreditAvaliable, ref _TxtNumTelbCreditAvaliable, value); }
        }

        private long _wTelbBplayRatio;
        public long wTelbBplayRatio {
            get { return _wTelbBplayRatio; }
            set {
                Set(() => wTelbBplayRatio, ref _wTelbBplayRatio, value);
            }
        }

        private Visibility _OneTimeBtnVis = Visibility.Visible;

        public Visibility OneTimeBtnVis {
            get { return _OneTimeBtnVis; }
            set {
                Set(() => OneTimeBtnVis, ref _OneTimeBtnVis, value);
            }
        }


        private bool _CurrCodeEnabled;
        public bool CurrCodeEnabled {
            get { return _CurrCodeEnabled; }
            set { Set(() => CurrCodeEnabled, ref _CurrCodeEnabled, value); }
        }

        private Visibility _TelBplayRatioVis;

        public Visibility TelBplayRatioVis {
            get { return _TelBplayRatioVis; }
            set { Set(() => TelBplayRatioVis, ref _TelBplayRatioVis, value); }
        }

        //由于单纯赋值wAgentCodeIn给UcAgentVM会导致wAgentCodeIn最后变为空,所以暂时用临时变量
        private string _wAgentCodeIn = "";

        //private string __updByActionCode;
        //bool __isCustomerPhoto = false;
        bool _chkChange = false;
        bool _chkChangeName = false;
        bool _chkStatus = false;
        bool _chkDuplicate = false;
        bool _chkNotDouble = false;
        bool _chkAct = false;
        bool _chkCanAct = false;
        //TelbOption __telbOption = new TelbOption();
        bool _completePhoto = false;
        bool _completeCustomr = false;
        bool __isOneTimeBuyChip = false;
        bool __isCreateTelbLogin = false;

        private UcTelViewModel __UcTelVM;
        public UcTelViewModel UcTelVM {
            get {
                if (__UcTelVM == null) {
                    __UcTelVM = new UcTelViewModel() { HideColumns = "2,3,4,5,6,7,9,10", IsAgent = false };
                }
                return __UcTelVM;
            }
        }

        private List<CurrencyModel> __CurrencyList;
        public List<CurrencyModel> CurrencyList {
            get {
                var listOfCurrency = new List<string> { "HKD", "CNY", "PHP" };
                return SysInfo.CurrencyList.Where(w => listOfCurrency.Contains(w.wCurrCode)).OrderBy(p => p.wCurrCode).ToList();
            }
            set {
                Set(() => CurrencyList, ref __CurrencyList, value);
            }
        }

        private DataList<GetUsrSMSGroupSet_TelbResult> __UsrSMSGroupSet;
        public DataList<GetUsrSMSGroupSet_TelbResult> UsrSMSGroupSet {
            get { return __UsrSMSGroupSet; }
            set {
                Set(() => UsrSMSGroupSet, ref __UsrSMSGroupSet, value);
            }
        }

        private DataList<GetUsrSMSTel_ByUser_TelbResult> __UsrSMSTel_ByUser;
        public DataList<GetUsrSMSTel_ByUser_TelbResult> UsrSMSTel_ByUser {
            get { return __UsrSMSTel_ByUser; }
            set {
                Set(() => UsrSMSTel_ByUser, ref __UsrSMSTel_ByUser, value);
            }
        }

        private List<SMSTelModel> __UsrSMSTel_ByUser_Display;
        public List<SMSTelModel> UsrSMSTel_ByUser_Display {
            get { return __UsrSMSTel_ByUser_Display; }
            set {
                Set(() => UsrSMSTel_ByUser_Display, ref __UsrSMSTel_ByUser_Display, value);
            }
        }
        #endregion

        #region Command
        private ICommand __ResetPw_ClickCommand;
        public ICommand ResetPw_ClickCommand {
            get {
                if (__ResetPw_ClickCommand == null) {
                    __ResetPw_ClickCommand = new RelayCommand<object>((pData) => ResetPw_ClickData(pData));
                }
                return __ResetPw_ClickCommand;
            }
        }

        private ICommand __ResetShadowPw_ClickCommand;
        public ICommand ResetShadowPw_ClickCommand {
            get {
                if (__ResetShadowPw_ClickCommand == null) {
                    __ResetShadowPw_ClickCommand = new RelayCommand<object>((pData) => ResetShadowPw_ClickData(pData));
                }
                return __ResetShadowPw_ClickCommand;
            }
        }

        private ICommand _OneTimeCommand;
        public ICommand OneTimeCommand {
            get {
                if (_OneTimeCommand == null) {
                    _OneTimeCommand = new RelayCommand(OnOneTimeCommand);
                }
                return _OneTimeCommand;
            }
        }

        public RelayCommand _AddSMSTel = null;
        public RelayCommand AddSMSTel {
            get {
                if (_AddSMSTel == null) {
                    _AddSMSTel = new RelayCommand(
                       () => this.OnAddSMSTelCommand(),
                      () => true);
                }
                return _AddSMSTel;
            }
        }
        #endregion

        #region public function
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.CUSTOMERTELBDTL;
            ModuleTitle = Lang.typeCUSTOMERTELBDTL_Core;

            SetDtlTitleName(Lang.typeCUSTOMERTELBDTL_Core);
            base.Set_ViewModel();
        }

        public override void Preload() {
            switch (PageActionType) {
                case ActionType.INSERT:
                    CustomerResult = new GetCustomer_ByRowID_TelebetResult() {
                        RowID = -1,
                        wStatus = 'A',
                        wCompNo = LoginInfo.wCompNo,
                        wCageCodeIn = LoginInfo.wCageCodeIn,
                        //wHavephoto = "N",//沒有這個字段
                        wTelbCurrCode = "CNY",
                        wTelbCreditType = "CREDIT",
                        wTelbSMS = "",
                        wPlatform = "SCM",
                        wTelbWrittenLang = "HKG",
                        wTelbNotifyAgent = "NO_NEED",
                        wTelbAcctVer = ParamIn.bFunctionCd == "CUSTOMERTELBLST" ? 1 : 2

                    };
                    UcAgentCdVM.wIsEnabled = true;
                    CurrCodeEnabled = true;
                    IsCNameReadOnly = false;
                    IsVisTelbCreditAvaliable = Visibility.Collapsed;

                    UsrSMSTel_ByUser = new DataList<GetUsrSMSTel_ByUser_TelbResult>();
                    UsrSMSTel_ByUser_Display = new List<SMSTelModel>();
                    UcTelVM.TelData = new ObservableCollection<dynamic>(UsrSMSTel_ByUser_Display);

                    UsrSMSGroupSet = new DataList<GetUsrSMSGroupSet_TelbResult>();

                    foreach (var item in Share.Global.OptionLst.SMSGroupTypeLst.Options_Cust) {
                        UsrSMSGroupSet.Add(new GetUsrSMSGroupSet_TelbResult() { wSMSGrp = item.Key, wOutputType = "SMS_UO", wStatus = 'A' });
                        UsrSMSGroupSet.Add(new GetUsrSMSGroupSet_TelbResult() { wSMSGrp = item.Key, wOutputType = "APP_UO", wStatus = 'A' });
                    }

                    UcTelVM.SMSData = new List<object>(UsrSMSGroupSet.Where(q => q.wOutputType == "SMS_UO"));
                    UcTelVM.AppData = new List<object>(UsrSMSGroupSet.Where(q => q.wOutputType == "APP_UO"));
                    break;
                case ActionType.EDIT:
                    LoadData();
                    break;
                default:
                    break;
            }

            TelBplayRatioVis = ParamIn.bFunctionCd == "CUSTOMERTELBLST" ? Visibility.Collapsed : Visibility.Visible;
            OneTimeBtnVis = ParamIn.bFunctionCd == "CUSTOMERTELBLST" && SysInfo.GetLoginInfoSysParam("IS_ENABLE_SCMV3", "") != "Y" ? Visibility.Visible : Visibility.Collapsed;

            base.Preload();
        }

        public override bool Before_SaveCommand() {
            if (string.IsNullOrEmpty(CustomerResult.wCustCName)) {
                ShowMessage(DialogType.Information, Lang.global_msgInfoPlsInputCustomerName);
                return false;
            }
            Cal_UsrSMSTel_ByUser();
            if (UsrSMSTel_ByUser.Count == 0) {
                ShowMessage(DialogType.Information, Lang.global_msgInfoPlsInputCustomerTel);
                return false;
            }
            if (ParamIn.bFunctionCd == "CUSTOMERTELBLSTV2")
                CustomerResult.wTelbBPlayRatio = wTelbBplayRatio;

            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            SaveData("btnSaveAndClose");
            base.Run_SaveCommand();
        }

        public override void Run_DelCommand() {
            base.Run_DelCommand();
        }
        #endregion

        #region private function
        private void LoadData() {

            if (ParamIn is EditRemittanceTranMessage) {
                GetCustomer_ByRowID_TelebetRp _c = _repository.GetCustomer_ByRowID_Telebet((ParamIn == null) ? -1 : ((EditRemittanceTranMessage)ParamIn).RowId);
                if (_c.msg == "OK") {
                    CustomerResult = _c.wLst;
                    if (CustomerResult != null) {
                        UcAgentCdVM.wAgentCodeIn = CustomerResult.wAgentCodeIn;
                        UcAgentCdVM.wIsEnabled = false;
                        CurrCodeEnabled = false;
                        _wAgentCodeIn = CustomerResult.wAgentCodeIn;
                        if (string.IsNullOrEmpty(CustomerResult.wTelbWrittenLang)) {
                            CustomerResult.wTelbWrittenLang = "HKG";
                        }
                        GetTelbCustCreditAvaliable();
                        LoadUsrSMSGeoupSet(CustomerResult.RowID);
                        LoadUsrSMSTel_ByUser(CustomerResult.RowID);

                        wTelbBplayRatio = (long)CustomerResult.wTelbBPlayRatio;
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _c.msg);
                }
            }
        }

        private void SaveData(string OperateType) {
            switch (OperateType) {
                case "btnOneTimeBuyChip":
                    __isOneTimeBuyChip = true;
                    if (CustomerResult.wIsSetPassword == "Y") {
                        CustomerResult.wIsSetPassword = "N";
                    }
                    break;
                case "btnResetTelb":
                    CustomerResult.wIsSetPassword = "Y";
                    __isOneTimeBuyChip = false;
                    break;
                case "btnResetTelbShadow":
                    CustomerResult.wIsSetShadowPw = "Y";
                    __isOneTimeBuyChip = false;
                    break;
                case "btnSaveAndClose":
                    __isOneTimeBuyChip = false;
                    if (CustomerResult.wIsSetPassword == "Y") {
                        CustomerResult.wIsSetPassword = "N";
                    }
                    break;
            }
            _chkStatus = false;
            _chkDuplicate = false;
            //_chkChange = false;
            _chkChangeName = false;
            _chkNotDouble = false;
            _chkAct = false;
            _completeCustomr = false;
            _completePhoto = true;

            if (CustomerResult.wStatus == 'T') {
                _chkChangeName = true;
            }

            if (_chkChangeName == true && CustomerResult.wCustCName != "") {
                ChkDuplicatOrDoubleName();
                return;
            }

            if (CustomerResult.wStatus == 'A') {
                _chkChangeName = true;
                _chkAct = true;
                ChkDuplicatOrDoubleName();
            } else {
                //由於異步的原因，再寫一個方法
                RealSaveData();
            }
        }

        //舊版本是分成兩個的，當時New的時候要Check是否重複，當時Edit的時候要Check是否Double
        private async void ChkDuplicatOrDoubleName() {
            GetChkDuplicateCustomerRt _rt = new GetChkDuplicateCustomerRt();
            _rt.pAgentCodeIn = UcAgentCdVM.wAgentCodeIn;
            _rt.pCustCName = CustomerResult.wCustCName;
            _rt.pStatus = "A";
            _rt.pTelbCustomerID = CustomerResult.wTelbCustomerID;
            GetChkDuplicateCustomerRp _c = await _repository.GetChkDuplicateCustomer(_rt);

            switch (PageActionType) {
                case ActionType.INSERT:
                    if (_c != null && _c.wRecordCount > 0) {
                        _chkDuplicate = true;
                    }
                    break;
                case ActionType.EDIT:
                    if (_c != null && _c.wRecordCount <= 1) {
                        _chkNotDouble = true;
                    }
                    break;
            }


            if (_chkAct != true) {
                ChkUsingCustomerName();
            } else {
                if (_c != null && _c.wRecordCount == 0) {
                    _chkCanAct = true;
                } else {
                    _chkCanAct = false;
                }
                RealSaveData();
            }
        }

        private async void ChkUsingCustomerName() {
            GetCheckAllCustomerRt _rt = new GetCheckAllCustomerRt();
            _rt.pAgentCodeIn = CustomerResult.wAgentCodeIn;
            _rt.pCustCName = CustomerResult.wCustCName;
            GetCheckAllCustomerRp _c = await _repository.GetCheckAllCustomer(_rt);
            if (_c.msg == "OK") {
                if (_c != null && _c.wRecordCount > 0 && _chkNotDouble == true) {
                    _chkStatus = true;
                }
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _c.msg);
            }
            RealSaveData();
        }

        private async void GetTelbCustCreditAvaliable() {
            if (SysInfo.GetLoginInfoSysParam("IS_ENABLE_SCMV3", "") == "Y" && CustomerResult.RowID > 0) {
                GetTelbCustAvailCreditRt _rt = new GetTelbCustAvailCreditRt();
                _rt.pCustomerRID = CustomerResult.RowID;
                GetTelbCustAvailCreditRp _c = await _repository.GetTelbCustAvailCreditAsync(_rt);
                if (_c.msg == "OK") {
                    if (_c != null) {
                        TxtNumTelbCreditAvaliable = _c.wTelbAvailCredit / Utils.AmtBase();
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _c.msg);
                }

            } else if (!string.IsNullOrEmpty(CustomerResult.wTelbCustomerID)) {
                GetTelbCustCreditRt _rt = new GetTelbCustCreditRt();
                _rt.pTelbCustId = CustomerResult.wTelbCustomerID;
                GetTelbCustCreditRp _c = await _repository.GetTelbCustCredit(_rt);
                if (_c.msg == "OK") {
                    if (_c != null) {
                        TxtNumTelbCreditAvaliable = _c.wTelbAvailCredit / Utils.AmtBase();
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _c.msg);
                }
            }
        }

        private void ResetPw_ClickData(object pData) {
            CustomerResult.wIsSetPassword = "Y";
            CustomerResult.wIsSysTelbPw = 'Y';
            SaveData("btnResetTelb");
        }

        private void ResetShadowPw_ClickData(object pData) {
            CustomerResult.wIsSetShadowPw = "Y";
            SaveData("btnResetTelbShadow");
        }

        private async void RealSaveData() {
            Cal_UsrSMSTel_ByUser();

            if ((_chkStatus == true) || UcAgentCdVM.wAgentCode == null) {
                if (_chkStatus == true) {
                    ShowMessage(DialogType.Information, Lang.global_msgInfoTranUsed);
                    return;
                }
                //else if (_chkDuplicate == true) {
                //	ShowMessage(DialogType.Information, Lang.global_msgInfoCustomerUsed);
                //	return;
                //} 
                else if (CustomerResult.wCustCName == "") {
                    ShowMessage(DialogType.Information, Lang.global_msgInfoPlsInputCustomerName);
                    return;
                } else if (UcAgentCdVM.wAgentCode == null) {
                    ShowMessage(DialogType.Information, Lang.global_msgInfoAgentNotFound);
                    return;
                }
                //else {
                //	//AcsUtils.SetHelpMsg(MessageType.Information, pMsg);
                //}
            }

            // Add back to wTelbSMS
            if (UsrSMSTel_ByUser.GetChange().Count > 0) {
                string _tmpTelStr = "";
                foreach (var item in UsrSMSTel_ByUser/*.Where(q => q.RecordState != "D")*/) {
                    _tmpTelStr = _tmpTelStr + "+" + item.wDialCode + item.wTel + ",";
                }

                CustomerResult.wTelbSMS = _tmpTelStr.Substring(0, _tmpTelStr.Length - 1);
            }

            if (_chkChange == true || UsrSMSGroupSet.GetChange().Count > 0 || UsrSMSTel_ByUser.GetChange().Count > 0) {
                CustomerResult.wAgentCodeIn = UcAgentCdVM.wAgentCodeIn != null ? UcAgentCdVM.wAgentCodeIn : _wAgentCodeIn;
                //CustomerResult.wLineGrp = ucAgent.SelectedAgent.wLineGrp;
                //CustomerResult.wAgentCode_Old = UcAgentCdVM.wage;
                CustomerResult.wIsTelbet = 'Y';
                if (string.IsNullOrEmpty(CustomerResult.wTelbCustomerID)) {
                    __isCreateTelbLogin = true;
                    CustomerResult.wIsSetCustomerID = "Y";
                    CustomerResult.wIsSetPassword = "Y";
                    CustomerResult.wIsSetShadowPw = "Y";
                }


                //  2018-05-24 R#48313  電投客人記錄 - wTelbPw, wTelbShadowLoginPw 搬回wcf 產生, 現時發現重覆產生了

                //Random _rnd1 = new Random(Environment.TickCount + System.Diagnostics.Process.GetCurrentProcess().Id);
                //SymCryptography _symCrpt = new SymCryptography(SymCryptography.ServiceProviderEnum.AES);
                //_symCrpt.Salt = Lang.wSalt;
                //if (CustomerResult.wIsSetPassword == "Y") {
                //    string _custPw = _rnd1.Next(100000, 999999).ToString();
                //    CustomerResult.wTelbPw = _symCrpt.Encrypt(_custPw);
                //    CustomerResult.wIsSysTelbPw = 'Y';
                //}
                //if (CustomerResult.wIsSetShadowPw == "Y") {
                //    string _shadowPw = _rnd1.Next(100000, 999999).ToString();
                //    CustomerResult.wTelbShadowLoginPw = _symCrpt.Encrypt(_shadowPw);
                //}


                if (CustomerResult.wIsSetPassword == "Y") {
                    CustomerResult.wIsSysTelbPw = 'Y';
                }
                //End  R#48313

                //绑定就好
                //CustomerResult.wTelbSMS = tbTelbSMS.Text;
                //CustomerResult.wTelbCreditType = (cbTelbCreditType.SelectedValue ?? "").ToString();
                //CustomerResult.wTelbCurrCode = "CNY";

                // OP#7236
                if (CustomerResult.wTelbNotifyAgent == "EVERY_TIME") {
                    CustomerResult.wTelbCreditType = "";
                }
                CustomerResult.wUpLvlCustomerRid = 0;
                CustomerResult.wUpdBy = base.UpdateUserRid ?? 0;
                CustomerResult.wUpdDt = DateTime.UtcNow.AddHours(8);
                //调用Set的sp
                List<GetCustomer_ByRowID_TelebetResult> CustomerList = new List<GetCustomer_ByRowID_TelebetResult>();
                CustomerList.Add(CustomerResult);
                SetBaseRp _rtn = await _repository.SetCustomer(new SetCustomerRt() {
                    pCustomerData = CustomerList.ToArray(),
                    pUsrSMSGroupSetData = UsrSMSGroupSet.GetChange().ToArray(),
                    pUsrSMSTel_ByUserData = UsrSMSTel_ByUser.GetChange().ToArray(),
                    bActionType = ParamIn.bActionType == ActionType.EDIT ? 'U' : 'I'
                });

                if (_rtn.msg == "OK") {
                    CustomerResult.RowID = _rtn.ReturnRowID;
                    if (CustomerResult.wIsSetPassword == "Y") {
                        if (ParamIn.bActionType == ActionType.EDIT) {
                            SendTelbSMS("ResetPw", CustomerResult.RowID);
                        }
                    }
                    if (CustomerResult.wIsSetShadowPw == "Y") {
                        if (ParamIn.bActionType == ActionType.EDIT) {
                            SendTelbSMS("ResetShadowPw", CustomerResult.RowID);
                        }
                    }
                    if (ParamIn.bActionType == ActionType.INSERT) {
                        SendTelbSMS("CreateLogin", CustomerResult.RowID);
                    }

                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                    base.Run_CloseCommand();
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn.msg);
                }

                if (__isOneTimeBuyChip) {
                    GetCustomer_ByRowID_TelebetRp _c = _repository.GetCustomer_ByRowID_Telebet(CustomerResult.RowID);
                    if (_c.msg == "OK") {
                        CustomerResult = _c.wLst;
                    }
                    Check_ActionCodeProcess("EDIT", new EditRemittanceTranMessage() { bData = CustomerResult, bActionType = ActionType.EDIT, pActionType = 'U' });
                }
            }
        }

        private void OnOneTimeCommand() {
            SaveData("btnOneTimeBuyChip");
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            base.Run_CloseCommand();
            CreatePopup(typeof(TelbOneTimeView), "", new ModelBase() {
                bData = pParam.bData,
                bFunctionCd = ViewModelCode.TELBONETIME,
            }, true, ActionType.EDIT);
        }

        private void CustomerResult_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            _chkChange = true;
        }

        private async void LoadUsrSMSGeoupSet(long pCustomerRid) {
            GetUsrSMSGroupSet_TelbRp _rp = await _repository.GetUsrSMSGroupSet_TelbAsync(new GetUsrSMS_TelbRt() {
                pCustomerRid = pCustomerRid
            });
            if (_rp.msg == "OK") {
                if (_rp.wLst.Count() > 0) {
                    UsrSMSGroupSet = new DataList<GetUsrSMSGroupSet_TelbResult>(_rp.wLst);

                } else {
                    UsrSMSGroupSet = new DataList<GetUsrSMSGroupSet_TelbResult>();

                    foreach (var item in Share.Global.OptionLst.SMSGroupTypeLst.Options_Cust) {
                        UsrSMSGroupSet.Add(new GetUsrSMSGroupSet_TelbResult() { wSMSGrp = item.Key, wOutputType = "SMS_UO", wStatus = 'A', wCustomerRid = pCustomerRid });
                        UsrSMSGroupSet.Add(new GetUsrSMSGroupSet_TelbResult() { wSMSGrp = item.Key, wOutputType = "APP_UO", wStatus = 'A', wCustomerRid = pCustomerRid });
                    }
                }

                UcTelVM.SMSData = new List<object>(UsrSMSGroupSet.Where(q => q.wOutputType == "SMS_UO"));
                UcTelVM.AppData = new List<object>(UsrSMSGroupSet.Where(q => q.wOutputType == "APP_UO"));

            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _rp.msg);
            }

        }

        private async void LoadUsrSMSTel_ByUser(long pCustomerRid) {
            GetUsrSMSTel_ByUser_TelbRp _rp = await _repository.GetUsrSMSTel_ByUser_TelbAsync(new GetUsrSMS_TelbRt() {
                pCustomerRid = pCustomerRid
            });
            if (_rp.msg == "OK") {
                UsrSMSTel_ByUser = new DataList<GetUsrSMSTel_ByUser_TelbResult>(_rp.wLst);

                UsrSMSTel_ByUser_Display = new List<SMSTelModel>();
                foreach (var item in UsrSMSTel_ByUser) {
                    var _DisplayData = UsrSMSTel_ByUser_Display.Where(q => q.wTel == item.wTel);
                    if (!_DisplayData.Any()) {
                        UsrSMSTel_ByUser_Display.Add(new SMSTelModel() { wTel = item.wTel, wDialCode = item.wDialCode, wCountryCode = item.wCountryCode });
                    }

                    PropertyInfo _propInfo = typeof(SMSTelModel).GetProperty(item.wSMSGrp);

                    _propInfo.SetValue(_DisplayData.FirstOrDefault(), 'A');
                }

                UcTelVM.TelData = new ObservableCollection<dynamic>(UsrSMSTel_ByUser_Display);

            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _rp.msg);
            }

        }

        private void Cal_UsrSMSTel_ByUser() {

            var _GroupQuery = from p in UcTelVM.TelData
                              group p by new { p.wDialCode, p.wTel, p.wCountryCode } into g
                              select new {
                                  wDialCode = g.Key.wDialCode,
                                  wTel = g.Key.wTel,
                                  wCountryCode = g.Key.wCountryCode
                              };

            foreach (var item in UsrSMSTel_ByUser.ToList()) {
                if (!_GroupQuery.Where(q => q.wDialCode == item.wDialCode && q.wTel == item.wTel && q.wCountryCode == item.wCountryCode).Any()) {
                    UsrSMSTel_ByUser.Remove(item);
                }
            }

            var _properties = typeof(SMSTelModel).GetProperties();

            PropertyInfo _propInfo_wDialCode = typeof(SMSTelModel).GetProperty("wDialCode");
            PropertyInfo _propInfo_wTel = typeof(SMSTelModel).GetProperty("wTel");
            PropertyInfo _propInfo_wCountryCode = typeof(SMSTelModel).GetProperty("wCountryCode");
            foreach (var item in UcTelVM.TelData) {
                string _wDialCode = _propInfo_wDialCode.GetValue(item);
                string _wTel = _propInfo_wTel.GetValue(item);
                string _wCountryCode = _propInfo_wCountryCode.GetValue(item);
                foreach (var prop in _properties.Where(q => q.Name.Contains("SMS_GRP_"))) {
                    var _query = UsrSMSTel_ByUser.Where(q => q.wDialCode == _wDialCode && q.wTel == _wTel && q.wSMSGrp == prop.Name && q.wCountryCode == _wCountryCode);
                    char _itemvalue = prop.GetValue(item);
                    if (_query.Any()) {
                        if (_itemvalue == 'T') {
                            UsrSMSTel_ByUser.Remove(_query.FirstOrDefault());
                        }
                    } else if (_itemvalue == 'A') {
                        UsrSMSTel_ByUser.Add(new GetUsrSMSTel_ByUser_TelbResult() { wCustomerRid = CustomerResult.RowID, wDialCode = _wDialCode, wTel = _wTel, wSMSGrp = prop.Name, wType = "CUST", wCountryCode = _wCountryCode });
                    }
                }

            }


        }

        private void OnAddSMSTelCommand() {
            UcTelVM.AddCommand(new SMSTelModel() { wDialCode = "86", SMS_GRP_TELEBET = 'A', wCountryCode = "CHN" });
        }

        private void SendTelbSMS(string pType, long pCustomerRid) {
            if (SysInfo.GetLoginInfoSysParam("ON_TELB", "") == "Y") { //2019-07-17 新SCM系統才發
                if (SysInfo.GetLoginInfoSysParam("IS_ENABLE_SCMV3", "") == "Y") {
                    if (pType == "CreateLogin" || pType == "ResetPw") { //重設關注戶口密碼已經取消了
                        SCMv3SendTelebetSMS(pType, pCustomerRid);
                    }
                } else {
                    List<Share.Models.SMS.SetSMSModel> smsModelList = new List<Share.Models.SMS.SetSMSModel>();
                    Share.Models.SMS.SetSMSModel _smsModel = new Share.Models.SMS.SetSMSModel();
                    _smsModel.wAgentCodeIn = UcAgentCdVM.wAgentCodeIn;
                    _smsModel.MainCompNo = LoginInfo.wCompNo;
                    _smsModel.ActionType = 'I';
                    _smsModel.RowID = pCustomerRid;
                    _smsModel.pUpdBy = base.UpdateUserRid ?? 0;

                    if (pType == "CreateLogin") {
                        _smsModel.SMSType = SMSTemplateType.SMS_TELB_NEWCUSTOMER;
                    } else if (pType == "ResetPw") {
                        _smsModel.SMSType = SMSTemplateType.SMS_TELB_RESETPW;
                    } else if (pType == "ResetShadowPw") {
                        _smsModel.SMSType = SMSTemplateType.SMS_TELB_RESET_SH_PW;
                    }

                    smsModelList.Add(_smsModel);
                    BaseSetSMS(smsModelList);
                }
            }
        }

        private async void SCMv3SendTelebetSMS(string pType, long pCustomerRid) {
            try {
                SendTelebetSMSRt _rt = new SendTelebetSMSRt() { };
                _rt.pCustomerRID = pCustomerRid;
                _rt.pSMSType = pType;
                SendTelebetSMSRp _c = await _repository.SendTelebetSMSAsync(_rt);
                if (_c.msg != "OK") {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _c.msg);
                }
            } catch (System.Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + ex.Message);
            }
        }
        #endregion


    }
}
