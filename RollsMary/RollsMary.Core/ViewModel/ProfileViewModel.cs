using GalaSoft.MvvmLight.Command;
using GalaSoft.MvvmLight.Messaging;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Core.CoreService;
using RollsMary.Core.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Helpers.CardReader;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text.RegularExpressions;
using System.Windows;
using System.Windows.Input;

namespace RollsMary.Core.ViewModel {

    public class ProfileViewModel : ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<ProfileViewModel>(TypeKey);
        }

        #region properties
        private const string SALT = "P2MC8N1B-E852-4F8I-4J68-C43E27C042E3";

        private ICoreRepository __repository;
        private bool __isUpdateActionCode = false;

        //used to decide update pass or name only
        private bool __isUpdateUser = false;

        #endregion properties

        public ProfileViewModel() {
            __repository = new CoreRepository();
        }

        #region getter and setter

        private GetUsr_ByRowIDResult _UsrResult;

        public GetUsr_ByRowIDResult UsrResult {
            get { return _UsrResult; }
            set { Set(() => UsrResult, ref _UsrResult, value); }
        }

        private Visibility _VisLoginOut = Visibility.Visible;
        public Visibility VisLoginOut {
            get { return _VisLoginOut; }
            set { Set(() => VisLoginOut, ref _VisLoginOut, value); }
        }

        #endregion getter and setter

        #region ICommand

        private ICommand _GenActCodeCommand;

        public ICommand GenActCodeCommand {
            get { return _GenActCodeCommand ?? (_GenActCodeCommand = new RelayCommand(GenActCodeData)); }
        }

        private ICommand _LoginOutCommand;

        public ICommand LoginOutCommand {
            get { return _LoginOutCommand ?? (_LoginOutCommand = new RelayCommand(LoginOutData)); }
        }

        private ICommand __checkUserIDCommand;
        public ICommand CheckUserIDCommand {
            get { return __checkUserIDCommand ?? (__checkUserIDCommand = new RelayCommand(CheckUserID)); }
        }

        #endregion ICommand

        #region public function

        public override void Preload() {
            LoadData();
            base.Preload();
        }

        public override void Set_ViewModel() {
            this.FunctionCd = ViewModelCode.PROFILE;
            this.TitleName = Lang.txtProfile;
            base.Set_ViewModel();
        }

        public override bool Before_SaveCommand() {
            //reset the flag of update
            __isUpdateUser = false;
            if (UsrResult.wCompNo == null || string.IsNullOrEmpty(UsrResult.wCName) /*|| string.IsNullOrEmpty(UsrResult.wDomain)*/) {
                ShowMessage(DialogType.Caution, Lang.global_msgMissData);
                return false;
            }
            if (String.IsNullOrEmpty(UsrResult.wPwd) && String.IsNullOrEmpty(UsrResult.wNewPwd))
                __isUpdateUser = true;
            //判斷密碼是否正確
            else if (Func.SHA1(UsrResult.wPwd) != UsrResult.wPass) {
                ShowMessage(DialogType.Caution, Lang.txtPwdMatchError);
                return false;
            }
            //檢查判斷是否為空
            else if (String.IsNullOrEmpty(UsrResult.wNewPwd)) {
                ShowMessage(DialogType.Caution, Lang.global_txtMissingIVRPwd);
                return false;
            }
            //Check Password
            else if (!string.IsNullOrEmpty(UsrResult.wNewPwd)) {
                //Regex _reg = new Regex("^(?=.*[0-9a-zA-Z]).{6,10}$");   // no special characters, 6-10 characters in length.
                //at least one digit, one upper and one lower alphabetic character, no special characters, 6-10 characters in length. (will use this after confirm)
                //最少一個數字, 一個大楷, 一個細楷 (6-10位)
                Regex _reg = new Regex("^(?=.*[0-9])(?=.*[a-z])(?=.*[A-Z])[a-zA-Z0-9]{6,10}$");
                if (!_reg.IsMatch(UsrResult.wNewPwd)) {
                    ShowMessage(DialogType.Caution, Lang.global_msgUserPasswordRule);
                    return false;
                }
            }
            //檢查新密碼與確認密碼是否相等
            if ((UsrResult.wNewPwd ?? "") != (UsrResult.wConfPwd ?? "")) {
                ShowMessage(DialogType.Caution, Lang.global_msgPwdNotMatch);
                return false;
            }
            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            if (pParam.bActionType == ActionType.EDIT) {
                if (__isUpdateActionCode) {
                    __isUpdateActionCode = false;
                    UsrResult.wActionCode = "";
                }
                SaveData();
            }
        }

        #endregion public function

        #region private function

        private async void LoadData() {
            long _rid = ((ParamIn == null) || ((ModelBase)ParamIn).bRowID <= 0) ? LoginInfo.wUserRid ?? 0 : ((ModelBase)ParamIn).bRowID;
            GetUsr_ByRowIDRp _u = await __repository.GetUsr_ByRowId(_rid);
            if (_u.msg == "OK") {
                UsrResult = _u.wLst;
                RoleCheck();
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
            }
        }

        private void GenActCodeData() {
            UsrResult.wActionCode = "";
            __isUpdateActionCode = true;
            __isUpdateUser = true;

            Check_ActionCodeProcess("UPDATE", new ModelBase() { bRowID = -1, bActionType = ActionType.EDIT });
        }

        private void LoginOutData() {
            base.Run_CloseCommand();
            Messenger.Default.Send<ProfileReturnMessage>(new ProfileReturnMessage() { pMessage = "CloseMainWindow" });
        }

        private async void SaveData() {
            UsrResult.wUpdBy = base.UpdateUserRid ?? 0;
            if (!string.IsNullOrEmpty(UsrResult.wNewPwd) && UsrResult.wActionCode != "") {
                UsrResult.wPass = UsrResult.wNewPwd;
            }

            if (!string.IsNullOrEmpty(UsrResult.wNewPwd)) {
                UsrResult.wPwdExpiryDate = DateTime.UtcNow.AddHours(8).AddDays(Convert.ToDouble(LoginInfo.wPwdExpiryDays)).Date;
            }
            if (string.IsNullOrEmpty(UsrResult.wActionCode)) {
                UsrResult.wACExpiryDate = DateTime.UtcNow.AddHours(8).AddDays(Convert.ToDouble(LoginInfo.wACExpiryDays)).Date;
            }
            UsrResult.wUpdDt = DateTime.UtcNow.AddHours(8);
            SetUsrRp _rtn = await __repository.SetUsr(new List<GetUsr_ByRowIDResult>() { UsrResult }, 'U', __isUpdateUser);
            if (_rtn.msg == "OK") {
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                if (_rtn.IsGenActionCode) {
                    MessageBox.Show(Lang.wActionCode + ":" + _rtn.NewActionCode);
                }
                base.Run_CloseCommand();
                Messenger.Default.Send<ProfileReturnMessage>(new ProfileReturnMessage() { pMessage = (_rtn.IsGenActionCode || __isUpdateUser) ? "" : "CloseMainWindow" });
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn.msg);
            }
        }

        private async void RoleCheck() {
            //登出這裡的顯示是跟保存是同一個權限的，如果保存權限可用，那麼登出可用，就不重新check
            if (CheckCommand_Enable(CommandLst.SaveCommand) == false) {
                VisLoginOut = Visibility.Collapsed;
            }
            if (UsrResult != null && (UsrResult.wACExpiryDate == null || UsrResult.wACExpiryDate >= DateTime.UtcNow.AddHours(8)) &&
                                   (UsrResult.wPwdExpiryDate == null || UsrResult.wPwdExpiryDate >= DateTime.UtcNow.AddHours(8))) {
                VisLoginOut = Visibility.Collapsed;
            }
        }

        private async void CheckUserID() {
            string _cardActionCode = "";
            string _userID = "";

            try {
                using (CardReader _c = new CardReader()) {
                    long _detectCardResult = 0;
                    _detectCardResult = _c.DetectCard(null, false, true);

                    string _errMsg = "";
                    string _encryptData = "";

                    if (_detectCardResult == 0) {
                        _c.SetBuzzer(true);


                        _encryptData = _c.ReadStaffCard(CardReader.ENUM_CODE_TYPE.CARD_ACTION_CODE, null, ref _errMsg, true);
                        SysInfo.StaffCardCode = _encryptData ?? "";

                        if (!string.IsNullOrEmpty(_encryptData)) {
                            //SymCryptography _symCrpt = new SymCryptography(SymCryptography.ServiceProviderEnum.AES);
                            //_symCrpt.Salt = Lang.wSaltStaffCard;
                            _cardActionCode = _encryptData;//_symCrpt.Decrypt(_encryptData);
                            SysInfo.StaffCardCode = _encryptData ?? "";
                        }
                    }

                    _encryptData = _c.ReadStaffCard(CardReader.ENUM_CODE_TYPE.USER_ID, null, ref _errMsg, true);

                    if (!string.IsNullOrEmpty(_encryptData)) {
                        SymCryptography _symCrpt = new SymCryptography(SymCryptography.ServiceProviderEnum.AES);
                        _symCrpt.Salt = SALT;
                        _userID = _symCrpt.Decrypt(_encryptData);
                        SysInfo.StaffCardID = _userID ?? "";
                    }

                    if (string.IsNullOrEmpty(_userID)) {
                        //ShowMessage(DialogType.Caution, Lang.msgInfoCardReaderWriteFailed + " :" + _errMsg);
                        return;
                    } else {
                        //ShowMessage(DialogType.Information, Lang.global_txtUserID + ": " + (_userID));
                    }
                }

                if (_userID != "") {
                    int _month = 3;

                    if (SysInfo.mSysTable.Where(w => w.wItemCode == "STAFFCARD_CODE_EXPIRY_MTH").Any()) {
                        if (!int.TryParse(SysInfo.mSysTable.Where(w => w.wItemCode == "STAFFCARD_CODE_EXPIRY_MTH").Select(s => s.wValue).FirstOrDefault() ?? "", out _month))
                            _month = 3;
                    }

                    DateTime _createDateTime = new DateTime();
                    GetUserRp _getRp = await __repository.GetUser(new GetUserRt() { pLineGrp = "", pUsrID = _userID });

                    if (_getRp != null && _getRp.wLst != null && _getRp.wLst.Count() > 0) {
                        GetUsrResult _usr = _getRp.wLst.Where(w => w.wStatus == "ACTIVE").FirstOrDefault();

                        if (_usr != null) {
                            _createDateTime = _usr.wCardActCodeCrtDt ?? DateTime.MinValue;

                            if (_createDateTime.AddMonths(_month) < DateTime.UtcNow.AddHours(8)) {
                                ShowMessage(DialogType.Caution, Lang.txtStaff + Lang.global_txtCard + Lang.global_txtExpired);
                                return;
                            } else {
                                if (_usr.wStaffCardActionCode != _cardActionCode) {
                                    ShowMessage(DialogType.Caution, Lang.txtStaff + Lang.global_txtCard + Lang.global_txtInvalid);
                                    return;
                                } else
                                    ShowMessage(DialogType.Information, Lang.global_txtUserID + ": " + (_userID) + Lang.global_txtData + Lang.global_txtCorrect);
                            }
                        }
                    } else
                        ShowMessage(DialogType.Caution, Lang.txtStaff + Lang.txtNumber + Lang.global_txtInvalid);
                } else {
                    ShowMessage(DialogType.Caution, Lang.msgCardDateInvalid);

                    return;
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, _ex.Message);
                return;
            } finally {
            }

            return;
        }

        #endregion private function
    }
}