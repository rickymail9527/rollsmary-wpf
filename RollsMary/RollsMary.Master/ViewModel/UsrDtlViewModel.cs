using GalaSoft.MvvmLight.Command;
using RollsMary.Base.BaseService;
using RollsMary.Base.Service;
using RollsMary.Master.MasterService;
using RollsMary.Master.Model;
using RollsMary.Master.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Helpers.CardReader;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.DirectoryServices;
using System.DirectoryServices.ActiveDirectory;
using System.Linq;
using System.Text.RegularExpressions;
using System.Windows;
using System.Windows.Controls;

namespace RollsMary.Master.ViewModel {
    public class UsrDtlViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UsrDtlViewModel>(TypeKey);
        }

        private const string PASS = "3CE4QF03-D8FK-E4FF-V63G-WJ2C0J8E6MC0";
        private const string SALT = "P2MC8N1B-E852-4F8I-4J68-C43E27C042E3";
        private MasterRepository __repository = new MasterRepository();
        private BaseRepository __cardRepository = new BaseRepository();
        private bool __isUpdateActionCode = false;
        private string __roleCodeOrg = "";
        private GetUsr_ByRowIDResult __orgData = new GetUsr_ByRowIDResult();
        private bool __validated = false;


        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.USRDTL;
            SetDtlTitleName(Lang.txtUsrDtl);
            //@@ModuleTitle = this.TitleName;
            base.Set_ViewModel();
        }

        public override void Preload() {
            if (IsAddNew) {
                Set_CommandEnable(CommandLst.DelCommand, false);
            }
            LoadData();
            base.Preload();
        }

        private GetUsr_ByRowIDResult _UsrResult;

        public GetUsr_ByRowIDResult UsrResult {
            get { return _UsrResult; }
            set { Set(() => UsrResult, ref _UsrResult, value); }
        }

        public bool IsEnable {
            get { return ((EditUsrMessage)ParamIn).pActionType == 'I'; }
        }

        public bool IsAddNew {
            get { return ((EditUsrMessage)ParamIn).pActionType == 'I'; }
        }

        public bool VisSunpplLock {
            get { return UsrResult != null && UsrResult.wSunpplLock == 'Y'; }
        }

        private RelayCommand __writeUserIDCommand;
        public RelayCommand WriteUserIDCommand {
            get { return __writeUserIDCommand ?? (__writeUserIDCommand = new RelayCommand(WriteUserID)); }
        }

        private RelayCommand __testADAccountCommand;
        public RelayCommand TestADAccountCommand {
            get { return __testADAccountCommand ?? (__testADAccountCommand = new RelayCommand(TestAD)); }
        }

        private RelayCommand __genCardActCodeCommand;
        public RelayCommand GenCardActCodeCommand {
            get { return __genCardActCodeCommand ?? (__genCardActCodeCommand = new RelayCommand(GenCardActionCodeData)); }
        }

        private RelayCommand __genActCodeCommand;
        public RelayCommand GenActCodeCommand {
            get { return __genActCodeCommand ?? new RelayCommand(GenActCodeData); }
        }

        private RelayCommand<object> __checkEnCommand;
        public RelayCommand<object> CheckEnCommand {
            get { return __checkEnCommand ?? (__checkEnCommand = new RelayCommand<object>(OnCheckEnData)); }
        }

        private RelayCommand __genBTMCardNoCommand;
        public RelayCommand GenBTMCardNoCommand {
            get { return __genBTMCardNoCommand ?? (__genBTMCardNoCommand = new RelayCommand(GenBTMCardNo)); }
        }

        private RelayCommand __BTMCardTransferCommand;
        public RelayCommand BTMCardTransferCommand {
            get { return __BTMCardTransferCommand ?? (__BTMCardTransferCommand = new RelayCommand(BTMCardTransfer)); }
        }

        private RelayCommand __UnLockSunpplCommand;
        public RelayCommand UnLockSunpplCommand {
            get { return __UnLockSunpplCommand ?? (__UnLockSunpplCommand = new RelayCommand(UnLockSunppl)); }
        }

        public string TxtGenCardActCode {
            get {
                if (((EditUsrMessage)ParamIn).pActionType == 'I') {
                    return Lang.global_btnGenCardActCode;
                } else {
                    return Lang.global_RegenCardActCode;
                }
            }
        }

        public List<mRoleModel> RoleLst { get; set; }

        //Command Function
        public override bool Before_SaveCommand() {
            //Do Checking in Before Command, it will run before all action code checking
            if (UsrResult.wCompNo == null || string.IsNullOrEmpty(UsrResult.wCName) || string.IsNullOrEmpty(UsrResult.wDept)/*|| string.IsNullOrEmpty(UsrResult.wDomain)*/) {
                ShowMessage(DialogType.Caution, Lang.global_msgMissData);
                return false;
            }
            if (IsAddNew && string.IsNullOrEmpty(UsrResult.wNewPwd)) {
                ShowMessage(DialogType.Caution, Lang.global_msgMissData);
                return false;
            }
            if (UsrResult.wNewPwd != UsrResult.wConfPwd) {
                ShowMessage(DialogType.Caution, Lang.global_msgPwdNotMatch);
                return false;
            }

            if (IsAddNew && UsrResult.wCheckActionMode == null) {
                ShowMessage(DialogType.Caution, Lang.global_msgMissData);
                return false;
            }

            // Check Password
            if (!string.IsNullOrEmpty(UsrResult.wNewPwd)) {
                //Regex _reg = new Regex("^(?=.*[0-9a-zA-Z]).{6,10}$");   // no special characters, 6-10 characters in length.
                // at least one digit, one upper and one lower alphabetic character, no special characters, 6-10 characters in length. (will use this after confirm)
                // 最少一個數字, 一個大楷, 一個細楷 (6-10位)
                Regex _reg = new Regex("^(?=.*[0-9])(?=.*[a-z])(?=.*[A-Z])[a-zA-Z0-9]{6,10}$");
                if (!_reg.IsMatch(UsrResult.wNewPwd)) {
                    ShowMessage(DialogType.Caution, Lang.global_msgUserPasswordRule);
                    return false;
                }
            }

            // Check User Staff Card action code
            //if (string.IsNullOrEmpty(UsrResult.wStaffCardActionCode)) {
            //    ShowMessage(DialogType.Caution, Lang.global_msgErrStaffCardActionCodeEmpty);
            //    return false;
            //}

            // Check LDAP
            if (UsrResult.wIsLDAP == 'Y') {
                if (string.IsNullOrEmpty(UsrResult.wADAccount)) {
                    ShowMessage(DialogType.Caution, String.Format("{0} ({1})", Lang.global_msgMissData, Lang.txtADAccount));
                    //ShowMessage(DialogType.Caution, Lang.global_msgMissData);
                    return false;
                }

                // Check if ADAccount is duplicated
                if (!CheckADAccount()) {
                    return false;
                }

                // Check LDAP status
                List<string> _list = new List<string>();

                _list.Add(UsrResult.wADAccount);

                GetLDAPRt _rt = new GetLDAPRt() {
                    pUsrLst = _list.ToArray()
                };

                string result_LDAP = __repository.GetLDAP(_rt);

                switch (result_LDAP) {
                    case "ACTIVE":
                        break;

                    case "DISABLE":
                        ShowMessage(DialogType.Caution, Lang.txtMsgADAccountNotActive);
                        return false;

                    default:
                        ShowMessage(DialogType.Caution, result_LDAP);
                        return false;
                }
                // (-) 


                //if (!IsADAccountActive()) {
                //    ShowMessage(DialogType.Caution, Lang.txtMsgADAccountNotActive);
                //    return false;
                //}

            }


            SetChkAuthStaffCard(); //2020-03-05 OP#36757,權限修改加二次授權
            return base.Before_SaveCommand();
        }

        private bool CheckADAccount() {

            try {
                GetUsrCheck_ADAccountRt _rt = new GetUsrCheck_ADAccountRt() { pADAccount = UsrResult.wADAccount };
                GetUsrCheck_ADAccountRp _u = __repository.GetUsrCheck_ADAccount(_rt);

                if (_u.msg == "OK") {
                    if (ParamIn == null) {
                        if (_u.wRecordCount > 0) {
                            ShowMessage(DialogType.Information, String.Format("{0} ({1})", Lang.txtMsgInfoRecordExisted, Lang.txtADAccount));
                            return false;
                        } else
                            return true;
                    } else {
                        if (_u.wRecordCount > 0) {
                            List<GetUsrCheck_ADAccountResult> _myLst = _u.wLst.Where(r => r.RowID != UsrResult.RowID).ToList();
                            if (_myLst.Count > 0) {
                                ShowMessage(DialogType.Information, String.Format("{0} ({1})", Lang.txtMsgInfoRecordExisted, Lang.txtADAccount));
                                return false;
                            } else
                                return true;
                        } else
                            return true;
                    }
                } else
                    return false;
            } finally {

            }
        }

        //private bool IsADAccountActive() {
        //MessageBoxResult result = MessageBox.Show("Test Active (Yes) / Disable (No) ?", "AD Account Status", MessageBoxButton.YesNo);
        //switch (result) {
        //    case MessageBoxResult.Yes:
        //        return true;

        //    default:
        //        return false;
        //}
        //}

        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }
        public override bool Before_DelCommand() {
            return base.Before_DelCommand();
        }

        public override void Run_DelCommand() {
            SaveData('D');
            base.Run_DelCommand();
        }

        #region Function
        private async void LoadData() {
            RoleLst = SysInfo.mRole;
            GetUsr_ByRowIDRp _u = await __repository.GetUsr_ByRowId((ParamIn == null) ? -1 : ((EditUsrMessage)ParamIn).RowId);
            if (_u.msg == "OK") {
                UsrResult = _u.wLst;
                if (UsrResult == null) {
                    UsrResult = new GetUsr_ByRowIDResult() {
                        wCompNo = LoginInfo.wCompNo,
                        wCageCodeIn = LoginInfo.wCageCodeIn,
                        wDept = "",//OP#35668 開新戶預設部門空白
                        wRoleCd = "ADMIN",
                        wStatus = "ACTIVE",
                        wTitle = "",
                        wCrtBy = 0,
                        wTelExt = "",
                        wBTMCardNo = "",
                        wIDNo = "",
                        wSex = ' ',
                        wSysLang = "zh-TW",
                        wPrivateTelCountryCode = ""
                    };
                } else {
                    __roleCodeOrg = UsrResult.wRoleCd;
                }

                RaisePropertyChanged("VisSunpplLock");
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
            }
        }
        private async void SaveData(char? bActionType = null) {
            UsrResult.wUpdBy = base.UpdateUserRid ?? 0;
            if (!string.IsNullOrEmpty(UsrResult.wNewPwd)) {
                UsrResult.wPass = UsrResult.wNewPwd;
            }
            if (IsAddNew) {
                UsrResult.wLineGrp = LoginInfo.wLineGrp; UsrResult.wACExpiryDate = DateTime.UtcNow.AddHours(8).AddDays(Convert.ToDouble(LoginInfo.wACExpiryDays)).Date;
            }

            if (!string.IsNullOrEmpty(UsrResult.wNewPwd) || IsAddNew) {
                UsrResult.wPwdExpiryDate = DateTime.UtcNow.AddHours(8).AddDays(Convert.ToDouble(LoginInfo.wPwdExpiryDays)).Date;
            }

            if (string.IsNullOrEmpty(UsrResult.wActionCode)) {
                UsrResult.wACExpiryDate = DateTime.UtcNow.AddHours(8).AddDays(Convert.ToDouble(LoginInfo.wPwdExpiryDays)).Date;
            }

            UsrResult.wSex = UsrResult.wSex == '\0' ? ' ' : UsrResult.wSex;
            UsrResult.wUpdDt = DateTime.UtcNow.AddHours(8);

            SetUsrRp _rtn = await __repository.SetUsr(new List<GetUsr_ByRowIDResult>() { UsrResult }, bActionType == null ? ((EditUsrMessage)ParamIn).pActionType : bActionType.Value);
            if (_rtn.msg == "OK") {
                UsrResult.RowID = _rtn.ReturnRowID;
                ((EditUsrMessage)ParamIn).RowId = UsrResult.RowID;
                ((EditUsrMessage)ParamIn).pActionType = 'U';
                LoadData();
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                if (_rtn.IsGenActionCode) {
                    MessageBox.Show(Lang.wActionCode + ":" + _rtn.NewActionCode);
                }
                string _rtnmsg = __repository.SetAgentScInfo(new SetAgentScInfoRt() { pRowID = UsrResult.RowID });
                if (_rtnmsg != "OK") {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn.msg);
                }
                base.Run_CloseCommand();
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn.msg);
            }
        }

        private void TestAD() {
            List<string> pSamAccountNameLst = new List<string>();
            pSamAccountNameLst.Add(UsrResult.wADAccount);
            string _lDapMsg = __repository.GetLDAP(new GetLDAPRt() { pUsrLst = pSamAccountNameLst.ToArray() });
            ShowMessage(DialogType.Error, _lDapMsg);
        }

        private void WriteUserID() {
            string _encryptData = "";

            if (UsrResult != null) {
                SymCryptography _symCrpt = new SymCryptography(SymCryptography.ServiceProviderEnum.AES);
                _symCrpt.Salt = SALT;
                _encryptData = _symCrpt.Encrypt(UsrResult.wUsrId);

                using (CardReader _c = new CardReader()) {
                    long _DetectCardResult = 0;
                    var _tmp = _c.DetectCard(null, false, true);

                    _DetectCardResult = (long)_tmp;

                    if (_DetectCardResult == 0) {
                        string _errMsg = "";

                        _c.GetUID();

                        string _str = _encryptData;
                        _str = _c.FillRSTR(_str, 32, '~');

                        string _encodedStr = _c.EncodingString((_str).Substring(0, System.Math.Min(_str.Length, 64)));

                        int _rtn = _c.WriteStaffCard("", _encodedStr, CardReader.ENUM_CODE_TYPE.USER_ID, 0);
                        if (_rtn != 0) {
                            ShowMessage(DialogType.Caution, Lang.msgInfoCardReaderWriteFailed);
                        }

                        if (_errMsg == "" && _rtn == 0) {
                            ShowMessage(DialogType.Caution, Lang.msgInfoSuccess);
                        } else {
                            if (_c.IsConnectionActive)
                                ShowMessage(DialogType.Caution, Lang.msgInfoNoSmartCardDetected);
                            else
                                ShowMessage(DialogType.Caution, Lang.msgInfoCardReaderWriteFailed + "(" + _errMsg + ")");
                        }
                    } else {
                        ShowMessage(DialogType.Caution, Lang.msgInfoNoSmartCardDetected);
                    }
                }
            }
        }

        private async void GenCardActionCodeData() {
            GenStaffCardActCodeRp _rp = await __cardRepository.GenStaffCardActCode(new GenStaffCardActCodeRt());
            bool _writeStaffCardActionCodeSuccess = false;
            string _encodedStr = "";

            if (_rp.msg == "OK") {
                string _cardActionCodeStr = _rp.wActCode;

                try {
                    using (CardReader _c = new CardReader()) {
                        long _DetectCardResult = 0;
                        var _tmp = _c.DetectCard(null, false, true);

                        _DetectCardResult = (long)_tmp;

                        if (_DetectCardResult == 0) {
                            string _errMsg = "";

                            _c.GetUID();

                            _cardActionCodeStr = _c.FillRSTR(_cardActionCodeStr, 32, '~');

                            _encodedStr = _c.EncodingString((_cardActionCodeStr).Substring(0, System.Math.Min(_cardActionCodeStr.Length, 64)));

                            int _rtn = _c.WriteStaffCard("", _encodedStr, CardReader.ENUM_CODE_TYPE.CARD_ACTION_CODE, 0);
                            if (_rtn != 0) {
                                ShowMessage(DialogType.Caution, Lang.msgInfoCardReaderWriteFailed);
                            }

                            if (_errMsg == "" && _rtn == 0) {
                                ShowMessage(DialogType.Information, Lang.msgInfoSuccess);
                                _writeStaffCardActionCodeSuccess = true;
                            } else {
                                if (_c.IsConnectionActive)
                                    ShowMessage(DialogType.Caution, Lang.msgInfoNoSmartCardDetected);
                                else
                                    ShowMessage(DialogType.Caution, Lang.msgInfoCardReaderWriteFailed + "(" + _errMsg + ")");
                            }
                        } else {
                            ShowMessage(DialogType.Caution, Lang.msgInfoNoSmartCardDetected);
                        }
                    }

                    if (_writeStaffCardActionCodeSuccess) {
                        SymCryptography _symCrpt = new SymCryptography(SymCryptography.ServiceProviderEnum.AES);
                        _symCrpt.Salt = Lang.wSaltStaffCard;

                        UsrResult.wCardActCodeCrtDt = DateTime.UtcNow.AddHours(8);
                        UsrResult.wStaffCardActionCode = _rp.wActCode;
                        Run_SaveCommand();
                    }
                } catch (Exception exSdi) {
                    ShowMessage(DialogType.Caution, exSdi.Message);
                }
            }
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            if (pParam.bActionType == ActionType.EDIT && pActionType == "UPDATE") {
                if (__isUpdateActionCode) {
                    __isUpdateActionCode = false;
                    UsrResult.wActionCode = "";
                }
                SaveData();
            }

            if (pActionType == "UNLOCK") {
                SetSunpplActionCodeFailLogRp _u = __repository.SetSunpplActionCodeFailLog(
                    new SetSunpplActionCodeFailLogRt() {
                        pBaseJsonData = new ParamBaseJsonDataModel() {

                        },
                        pJsonData = new ParamJsonDataModel() {
                            CrtTimestamp = DateTime.Now,
                            UsrRID = UsrResult.RowID,
                            LockType = "UNLOCK",
                            UpdBy = UpdateUserRid ?? 0,
                            RecordState = "I"

                        }
                    }
                 );
                if (_u.msg == "OK") {
                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                    LoadData();
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            }

        }

        private void OnCheckEnData(object obj) {
            TextBox _txtBox = obj as TextBox;
            string _labelName = string.Empty;
            if (_txtBox.Name == "txtDomain")
                _labelName = Lang.wDomain;
            else if (_txtBox.Name == "txtUserId")
                _labelName = Lang.wUsrId;
            if (!String.IsNullOrEmpty(_txtBox.Text)) {
                Regex _reg = new Regex("[\u4e00-\u9fa5]");
                if (_reg.IsMatch(_txtBox.Text)) {
                    ShowMessage(DialogType.Caution, String.Format("{0}{1}", _labelName, Lang.txtMsgInvalidLangInput));
                    _txtBox.Text = string.Empty;
                }
            }
        }

        private void GenActCodeData() {
            if (LoginInfo.wLineGrp == "") {
                if (string.IsNullOrEmpty(UsrResult.wStaffCardActionCode)) {
                    ShowMessage(DialogType.Error, Lang.global_msgErrStaffCardActionCodeEmpty);
                    return;
                }
            }
            __isUpdateActionCode = true;
            SetChkAuthStaffCard();
            Check_ActionCodeProcess("UPDATE", new ModelBase() { bRowID = -1, bActionType = ActionType.EDIT });
        }

        private void GenBTMCardNo() {
            // Checking Values 
            //if (UsrResult.wPrivateTel == "" || UsrResult.wPrivateTelCountryCode == "" || UsrResult.wSex == ' ' || UsrResult.wCName == "") {
            //    ShowMessage(DialogType.Information, Lang.global_msgMissData);
            //    return;
            //}

            var _isValid = DoValidation(new Dictionary<string, bool> {
                { Lang.txtCRMPrivateTel + Lang.global_txtIsRequired, String.IsNullOrWhiteSpace(UsrResult.wPrivateTel) },
                { Lang.txtBTM_TelCountryCode + Lang.global_txtIsRequired, String.IsNullOrWhiteSpace(UsrResult.wPrivateTelCountryCode) },
                { Lang.global_txtSex + Lang.global_txtIsRequired, UsrResult.wSex == ' ' },
                { Lang.global_txtCName + Lang.global_txtIsRequired, String.IsNullOrWhiteSpace(UsrResult.wCName) }
            });

            if (_isValid == false) return;

            if (MessageBox.Show(Lang.txtBTMCreateCard + "?", "", MessageBoxButton.OKCancel) == MessageBoxResult.OK) {
                GetBTM_Api_CreateCardRt _rt = new GetBTM_Api_CreateCardRt();
                CreateCardResponseModel _res = new CreateCardResponseModel();
                IsBusy = true;

                _rt.pCardType = "34";
                _rt.pLastName = UsrResult.wCName;
                _rt.pFirstNname = "";
                _rt.pEngLastName = UsrResult.wName;
                _rt.pEngFirstName = "";
                _rt.pTelCountryCode = UsrResult.wPrivateTelCountryCode;
                _rt.pTelNum = UsrResult.wPrivateTel;
                _rt.pGender = UsrResult.wSex == 'M' ? "0" : "1";

                _res = __repository.GetBTM_Api_CreateCard(_rt);
                if (_res.ResponseCode == "1") {
                    IsBusy = false;
                    ShowMessage(DialogType.Information, Lang.txtBTMCreateCardSuccess);

                    UsrResult.wBTMCardNo = _res.CardNo;

                    Run_SaveCommand();
                } else {

                    //if (_res.Contains("ERR0008")) {
                    //    IsBusy = false;
                    //    ShowMessage(DialogType.Caution, "本代理不能開多於一張主卡");
                    //    Run_CloseCommand();
                    //} 
                    //else
                    IsBusy = false;
                    ShowMessage(DialogType.Warning, _res.Message);
                    return;
                }
                IsBusy = false;
            }
        }

        private void BTMCardTransfer() {
            // Checking Values 
            if (UsrResult.wBTMCardNo == "") {
                ShowMessage(DialogType.Information, Lang.global_msgMissData);
                return;
            }

            if (MessageBox.Show(Lang.txtBTMCardTransfer + "?", "", MessageBoxButton.OKCancel) == MessageBoxResult.OK) {
                GetBTM_Api_CardTransferRt _rt = new GetBTM_Api_CardTransferRt();
                CardTransferResponseModel _res = new CardTransferResponseModel();
                IsBusy = true;

                _rt.pCardType = "34";
                _rt.pCardNo = UsrResult.wBTMCardNo;

                _res = __repository.GetBTM_Api_CardTransfer(_rt);
                if (_res.ResponseCode == "1") {
                    IsBusy = false;
                    ShowMessage(DialogType.Information, Lang.txtBTMCreateCardSuccess);

                    UsrResult.wBTMCardNo = _res.NewCardNo;

                    Run_SaveCommand();
                } else {

                    //if (_res.Contains("ERR0008")) {
                    //    IsBusy = false;
                    //    ShowMessage(DialogType.Caution, "本代理不能開多於一張主卡");
                    //    Run_CloseCommand();
                    //} 
                    //else
                    IsBusy = false;
                    ShowMessage(DialogType.Warning, _res.Message);
                    return;
                }
                IsBusy = false;
            }
        }

        private void SetChkAuthStaffCard() {
            LoginInfo.RoleFunctionList.Where(w => w.wFunctionCd == "USRDTL" && w.wActionType == "UPDATE").FirstOrDefault().wChkAuthStaffCard = (IsAddNew || __roleCodeOrg == UsrResult.wRoleCd) ? 'N' : 'Y';
        }

        private void UnLockSunppl() {
            Check_ActionCodeProcess("UNLOCK", new ModelBase() { bRowID = -1, bActionType = ActionType.EDIT });
        }

        #endregion

        #region GetActionP
        //private string __InputSecurityKey = "";

        //public string InputSecurityKey
        //{
        //    get { return __InputSecurityKey; }
        //    set
        //    {
        //        Set(() => InputSecurityKey, ref __InputSecurityKey, value);
        //    }
        //}

        //private ICommand _getActionP;
        //public ICommand GetActionPCommand
        //{
        //    get { return _getActionP ?? (_getActionP = new RelayCommand(OnGetActionPCommand)); }
        //}

        //private void OnGetActionPCommand()
        //{
        //    if (string.IsNullOrEmpty(UsrResult.wStaffCardActionCode))
        //    {
        //        ShowMessage(DialogType.Error, Lang.global_msgErrStaffCardActionCodeEmpty);
        //        return;
        //    }
        //}
        #endregion



    }
}
