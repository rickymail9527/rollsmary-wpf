using DevExpress.Mvvm;
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.BaseService;
using RollsMary.Base.IVRService;
using RollsMary.Base.Model;
using RollsMary.Base.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Input;

namespace RollsMary.Base.ViewModel.Popup {

    /// <summary>
    /// This class contains properties that a View can data bind to.
    /// <para>
    /// See http://www.galasoft.ch/mvvm
    /// </para>
    /// </summary>
    public class PopupIVRDirectCallViewModel : ViewModelBase {

        public override void Cleanup() {
            __isRegisteredMessage = false;
            Messenger.Default.Unregister<CiscoStatusMessage>(this, OnCiscoStatusMessage);
            //Messenger.Default.Unregister<CiscoDataMessage>(this, OnCiscoDataMessage);
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupIVRDirectCallViewModel>(TypeKey);
        }

        private BaseRepository __repository = new BaseRepository();
        private IVRRepository __IVRrepository = new IVRRepository();
        private string __wToken;
        private bool __InsertedIVR = false;
        private const string __registryExt = "EXT";
        private string __NewIVRPW = "";
        private GetPasswordByToken_QueueResult __tmpData = new GetPasswordByToken_QueueResult();

        private static bool __isRegisteredMessage = false;

        private bool __startedDial = false;
        private bool __startedPINVerify = false;
        private bool __startedPINUpdate = false;
        private bool __startedPINReset = false;

        private bool __NeedForceUpdateIVRPwd_Check = true; //OP#14145, 1月1日密碼認證長度必須為6-10位
        private bool __forceUpdateIVRPwd = false;




        /// <summary>
        /// Initializes a new instance of the PopupIVRViewModel class.
        /// </summary>
        public PopupIVRDirectCallViewModel() {
            //Set ViewModel Setting
            FunctionCd = Share.Global.Constants.ViewModelCode.IVRDIRECTCALL;
            //ModuleTitle = Lang.txtAuthBy;

            if (!__isRegisteredMessage) {
                __isRegisteredMessage = true;
                Messenger.Default.Register<CiscoStatusMessage>(this, OnCiscoStatusMessage);
                //Messenger.Default.Register<CiscoDataMessage>(this, OnCiscoDataMessage);
            }
        }

        #region Command
        private ICommand __dialCommand;

        public ICommand DialCommand {
            get {
                if (__dialCommand == null) {
                    __dialCommand = new RelayCommand<object>((param) => OnDialCommand(param));
                }
                return __dialCommand;
            }
        }
        #endregion

        #region getter & setter
        private List<IVRDirectCallingModel> _DirectCallList = new List<IVRDirectCallingModel>();
        public List<IVRDirectCallingModel> DirectCallList { get { return _DirectCallList; } set { Set(() => DirectCallList, ref _DirectCallList, value); } }

        private string _wDisplayName;
        public string wDisplayName { get { return _wDisplayName; } set { Set(() => wDisplayName, ref _wDisplayName, value); } }

        private string __wExt;
        public string wExt {
            get { return __wExt; }
            set {
                Set(() => wExt, ref __wExt, value);




            }
        }

        private string __allowCiscoIVR = "N";

        public string AllowCiscoIVR {
            get { return __allowCiscoIVR; }
            set {
                Set(() => AllowCiscoIVR, ref __allowCiscoIVR, value);
                RaisePropertyChanged("AllowCiscoIVRVerify");
                RaisePropertyChanged("AllowCiscoIVRPINUpdate");
                RaisePropertyChanged("AllowCiscoIVRPINReset");
            }
        }

        private string __ciscoIOUStatus = "";
        public string CiscoIOUStatus { get { return __ciscoIOUStatus; } set { Set(() => CiscoIOUStatus, ref __ciscoIOUStatus, value); ShowMessage(DialogType.Information, __ciscoIOUStatus, 15); RaisePropertyChanged("txtInfo"); } }

        private string __ciscoIOUStatusCode = "";

        public string CiscoIOUStatusCode {
            get { return __ciscoIOUStatusCode; }
            set {
                Set(() => CiscoIOUStatusCode, ref __ciscoIOUStatusCode, value);
            }
        }

        private string __ciscoCurrTelExt = "";
        public string CiscoCurrTelExt { get { return __ciscoCurrTelExt; } set { Set(() => CiscoCurrTelExt, ref __ciscoCurrTelExt, value); } }

        private ObservableCollection<GetIOUDialDtlResult> __IOUDtlList = new ObservableCollection<GetIOUDialDtlResult>();
        public ObservableCollection<GetIOUDialDtlResult> IOUDtlList { get { return __IOUDtlList; } set { Set(() => IOUDtlList, ref __IOUDtlList, value); } }
        #endregion

        public override void Preload() {

            if (ParamIn != null && ParamIn is PopupIVRDirectCallPageModel) {
                DirectCallList = (List<IVRDirectCallingModel>)ParamIn.bData;
                wDisplayName = ((PopupIVRDirectCallPageModel)ParamIn).DisplayCName;
                if (((PopupIVRDirectCallPageModel)ParamIn).IVRType == "IVRMARKER") {
                    LoadIOUDtl();
                }
            }

            SysInfo.CiscoIOU = new CiscoModel();
            wExt = LoginInfo.wExt.ToString();
            AllowCiscoIVR = SysInfo.mSysTable.Where(x => x.wItemCode == "ALLOW_CISCO_IVR" && x.wType == "SYS" && x.wCompNo == LoginInfo.wCompMainNo).Select(s => s.wValue).FirstOrDefault() ?? "";
            if (string.IsNullOrEmpty(AllowCiscoIVR)) {
                AllowCiscoIVR = SysInfo.mSysTable.Where(x => x.wItemCode == "ALLOW_CISCO_IVR" && x.wType == "SYS").Select(s => s.wValue).FirstOrDefault() ?? "";
            }



            base.Preload();
        }


        private async void OnDialCommand(object pRecord) {
            if (string.IsNullOrEmpty(wExt) || wExt == "0") {

                ShowMessage(DialogType.Caution, Lang.msgInfoIVRMissingTelExt);
                return;
            }

            if (!SysInfo.SignalRConnected && AllowCiscoIVR == "Y") {
                ShowMessage(DialogType.Warning, Lang.glabal_msgRetryForSignalRDisconnected);
                return;
            }

            string _oldGuid = SysInfo.CiscoIOU != null ? SysInfo.CiscoIOU.Guid : "";
            string _tel = ((IVRDirectCallingModel)pRecord).wTel;
            string _DialCode = ((IVRDirectCallingModel)pRecord).wDialCode;

            if (string.IsNullOrEmpty(_tel)) {
                ShowMessage(DialogType.Warning, Lang.global_txtAgent + Lang.txtNo + Lang.global_txtTelNo);
                return;
            }

            if (_tel.Contains("-"))
                _tel = _tel.Substring(((IVRDirectCallingModel)pRecord).wTel.IndexOf('-'), ((IVRDirectCallingModel)pRecord).wTel.Length - ((IVRDirectCallingModel)pRecord).wTel.IndexOf('-')).Replace("-", "").Replace(" ", "");

            SetCiscoAPIRp _rp = null;
            _rp = __IVRrepository.SetAPIClickToDial(new SetAPIClickToDialRt() { bMainCompNo = LoginInfo.wCompMainNo, pAgentCodeIn = string.Empty, pTelExt_Out = wExt, pTelExt_In = LoginInfo.TelExt, pCountryCode = _DialCode, pTel = _tel });

            if (_rp != null && _rp.data != null && _rp.data.status != null && _rp.data.status.ToUpper() == "OK") {
                if (string.IsNullOrEmpty(_oldGuid)) {
                    if (SysInfo.CiscoIOU == null)
                        SysInfo.CiscoIOU = new CiscoModel();
                } else {
                    //reset previous outcoming info as redial success
                    SysInfo.CiscoIOU = null;
                    SysInfo.CiscoIOU = new CiscoModel();
                    //  IVRAuthPersonData.Where(w => w.wCiscoStatus.wGuid == _oldGuid).ToList().ForEach(fe => fe.wCiscoStatus = null);
                }

                //if (IVRAuthPerson != null) {
                //    //If click to dial success, should be ringing
                //    IVRAuthPerson.wCiscoStatus = new CiscoStatus() { wGuid = _rp.guid, wInOutType = CiscoInOutType.Out, wStatusCode = "1180", wAgentCodeIn = SysInfo.CiscoIOU.AgentCodeIn };
                CiscoIOUStatus = Lang.txtProcess + Lang.txtDial + "(1180)";

                SysInfo.CiscoIOU.StatusHistory = DateTime.Now.ToString("MM-dd HH:mm:ss") + CiscoIOUStatus + "\r\n" + SysInfo.CiscoIOU.StatusHistory;
                RaisePropertyChanged("IsCiscoStarted");
                //}

                SysInfo.CiscoIOU.Guid = _rp.guid;
                SysInfo.CiscoIOU.TelExt = wExt;
                SysInfo.CiscoIOU.AgentCodeIn = ((IVRDirectCallingModel)pRecord).wAgentCodeIn;
                SysInfo.CiscoIOU.AgentName = ((IVRDirectCallingModel)pRecord).wDisplayName;
                SysInfo.CiscoIOU.CountryCode = ((IVRDirectCallingModel)pRecord).wDialCode;

                string _authTel = ((IVRDirectCallingModel)pRecord).wTel;
                if (_authTel.Contains("-"))
                    _authTel = _authTel.Substring(_authTel.IndexOf('-'), _authTel.Length - _authTel.IndexOf('-')).Replace("-", "");

                SysInfo.CiscoIOU.TelNo = _authTel;
                SysInfo.CiscoIOU.Status = "1180";

                RaisePropertyChanged("CurrentProcessingCiscoInfo");
                RaisePropertyChanged("AllowIVRAction");
                RaisePropertyChanged("AllowRestartIVRAction");

                //if (IVRAuthPerson != null) {
                //    IVRAuthPerson.wCiscoStatus = new CiscoStatus() { wGuid = SysInfo.CiscoIOU.Guid, wInOutType = CiscoInOutType.Out, wStatusCode = SysInfo.CiscoIOU.Status, wAgentCodeIn = SysInfo.CiscoIOU.AgentCodeIn };
                //}


            } else {

                if (((PopupIVRDirectCallPageModel)ParamIn).IVRType == "IVRMARKER") {
                    (from p in IOUDtlList
                     where p.wAgentCodeIn == ((IVRDirectCallingModel)pRecord).wAgentCodeIn select p).ToList()
                           .ForEach(
                                   x => {
                                       x.wKey = SysInfo.CiscoIOU.Guid == null ? string.Empty : SysInfo.CiscoIOU.Guid;
                                       x.wStatus = SysInfo.CiscoIOU.Status == null ? "1000" : SysInfo.CiscoIOU.Status;
                                       x.RecordState = "U";
                                   });


                    await UpdateIOUDialDtl();

                    this.ParamOut = new ModelBase() {
                        bFunctionCd = this.FunctionCd,
                        bData = this.IOUDtlList.ToList()
                    };

                }
                string _errMsg = "";

                if (_rp != null && !string.IsNullOrEmpty(_rp.msg) && _rp.msg != "OK")
                    _errMsg = "\r\n" + _rp.msg;

                if (_rp != null && _rp.data != null && !string.IsNullOrEmpty(_rp.data.error))
                    _errMsg += "\r\n" + _rp.data.error;





                MessageBox.Show(Lang.txtDial + Lang.msgErrFail + "(" + ((IVRDirectCallingModel)pRecord).wTel + ")" + _errMsg);
            }

        }

        private async void OnCiscoStatusMessage(CiscoStatusMessage pMessage) {
            if (pMessage.IsHandled)
                return;

            Share.Helper.SymCryptography _symCrpt = new Share.Helper.SymCryptography(Share.Helper.SymCryptography.ServiceProviderEnum.AES);
            _symCrpt.Salt = Share.Resources.DbLang.wSalt;

            if ((SysInfo.CiscoIOU != null && SysInfo.CiscoIOU.LatestUpdateStatusTime != null && pMessage.Guid == SysInfo.CiscoIOU.Guid && pMessage.StatusDateTime <= SysInfo.CiscoIOU.LatestUpdateStatusTime))
                return;


            bool _isCallIOU = false;

            if (SysInfo.CiscoIOU != null && pMessage.Guid == SysInfo.CiscoIOU.Guid) {
                CiscoIOUStatus = (pMessage.Message ?? "") + (!string.IsNullOrEmpty(pMessage.Status) ? ("(" + pMessage.Status + ")") : "");
                CiscoIOUStatusCode = pMessage.Status;

                if (pMessage.Status == "2000")
                    MessageBox.Show(CiscoIOUStatus);

                SysInfo.CiscoIOU.StatusHistory = DateTime.Now.ToString("MM-dd HH:mm:ss") + CiscoIOUStatus + "\r\n" + SysInfo.CiscoIOU.StatusHistory;
                RaisePropertyChanged("IsCiscoStarted");

                //  if (IVRAuthPerson != null)
                //     IVRAuthPerson.wCiscoStatus = new CiscoStatus() { wGuid = SysInfo.CiscoIOU.Guid, wInOutType = CiscoInOutType.Out, wStatusCode = pMessage.Status, wAgentCodeIn = SysInfo.CiscoIOU.AgentCodeIn };

                _isCallIOU = true;
            }


            if (SysInfo.CiscoIOU != null) {
                if (SysInfo.CiscoIOU.Guid == pMessage.Guid && !string.IsNullOrEmpty(pMessage.Guid)) {

                    if (((PopupIVRDirectCallPageModel)ParamIn).IVRType == "IVRMARKER") {
                        (from p in IOUDtlList
                         where p.wAgentCodeIn == SysInfo.CiscoIOU.AgentCodeIn select p).ToList()
                                        .ForEach(
                                                x => {
                                                    x.wKey = SysInfo.CiscoIOU.Guid;
                                                    x.wStatus = SysInfo.CiscoIOU.Status;
                                                    x.RecordState = "U";
                                                });


                        await UpdateIOUDialDtl();

                        this.ParamOut = new ModelBase() {
                            bFunctionCd = this.FunctionCd,
                            bData = this.IOUDtlList.ToList()
                        };
                    }

                    if (pMessage.Status == "1180"           //撥號已準備
                        || pMessage.Status == "1190"        //正在撥號至客戶
                        || pMessage.Status == "1200"        //已接通客戶

                        || pMessage.Status == "0002"        //等待核對戶主認証密碼輸入
                        || pMessage.Status == "0003"        //等待修改戶主認証密碼輸入
                        || pMessage.Status == "0004"        //戶主認証密碼修改失敗
                        || pMessage.Status == "0006"        //戶主認証密碼核對失敗

                        || pMessage.Status == "0010"        //更改認証密碼-- 等待戶主輸入舊密碼
                        || pMessage.Status == "0011"        //更改認証密碼-- 等待戶主輸入新密碼
                        || pMessage.Status == "0012"        //更改認証密碼-- 舊密碼不正確
                        || pMessage.Status == "0014"        //更改認証密碼-- 新密碼不正確

                        || pMessage.Status == "2001"        //戶主沒有按入 # 號
                        || pMessage.Status == "2002"        //戶主沒有輸入認証密碼
                        || pMessage.Status == "2003"        //戶主按入了 * 號
                        || pMessage.Status == "2004"        //戶主按入認証密碼長度少於4個數字
                        || pMessage.Status == "2005"        //戶主按入認証密碼長度大於6個數字

                        || pMessage.Status == "3001")       //密碼輸入不相同
                        {
                        SysInfo.CiscoIOU.Status = pMessage.Status;
                    } else if (pMessage.Status == "0005") {   //戶主認証密碼修改成功

                        PopupClose(true);
                    } else if (pMessage.Status == "0015") { //更改認証密碼-- 更改成功
                        if (__NeedForceUpdateIVRPwd_Check == true && SysInfo.CiscoIn.IsPassReset == true) {
                            pMessage.Status = "0007";    //如果force update password, 又success, then 當認証成功
                        } else {
                            SysInfo.CiscoIOU.Status = "1200";    //已接通客戶    

                            PopupClose(true);
                        }
                    }
                    //else if (pMessage.Status == "0007") {   //戶主認証密碼成功
                    //    AlertWrongPWDMsg(_symCrpt.Decrypt(IVRAuthPerson.wIVRPwd));
                    //    //Do nothing
                    //} 
                    else if (pMessage.Status == "2000") { //戶主認証密碼輸入錯誤3次
                        SysInfo.CiscoIOU.Status = "1200";    //已接通客戶                        
                    } else {
                        SysInfo.CiscoIOU = null;

                        //use income extension if exists
                        //if (IVRAuthPerson != null && SysInfo.CiscoIn != null)
                        //    IVRAuthPerson.wCiscoStatus = new CiscoStatus() { wGuid = SysInfo.CiscoIn.Guid, wInOutType = CiscoInOutType.In, wStatusCode = SysInfo.CiscoIn.Status, wAgentCodeIn = SysInfo.CiscoIn.AgentCodeIn };
                        //else if (IVRAuthPerson != null) {
                        //    IVRAuthPerson.wCiscoStatus = null;
                        //}

                        RaisePropertyChanged("CurrentProcessingCiscoInfo");
                    }


                    if (SysInfo.CiscoIOU != null)
                        SysInfo.CiscoIOU.LatestUpdateStatusTime = pMessage.StatusDateTime;


                    if (pMessage.Status == "1190") {

                        base.PopupClose();
                    }
                }
            }

            //if (pMessage.Status == "0007" && (_isCallIn || _isCallOut)) { //Check PIN
            //    pMessage.Status = "1200";

            //    string _decryptedPIN = "";
            //    using (RSACryptoServiceProvider _rsa = new RSACryptoServiceProvider()) {
            //        try {
            //            string _pk = "<RSAKeyValue><Modulus>vGGfdELNZ2zGYzyOlkEGw5FDie02Zxw9h1RRKudgZqSK67Ksfol29EmPM2CYqZgyYajpzVn7Tn1tD8CpZ8fkiHzWdfUqFw5Je01eVZSMpWmiXcHlxx54FnKxI1AEyFrnde9owFY2FOy3vuE/EFB7BbE+zzBVtG1w5mm1CmKq+eM=</Modulus><Exponent>AQAB</Exponent><P>3XuvxANCuUJg0dMHoKekqiXqCrAK1AfSwn+NPYxUs8lTWUAbZ1SzLvWcCcOa/r53qJluSBHOmkIL9hCpOLuxMw==</P><Q>2b1NnVwClgiHXVNt0haTzNVDzsyALFOoBCSDfkDUHPCUq2mIDkoiLR+eWuj6lDzpQfWzsp1/aFlNMhkR9K30kQ==</Q><DP>a/4KFsYMO66c7NI7zt7PEFOKSYnKzdW+sy1kXdVV24/XvxXeBsUq1UPWwIAKzBls2N1vA18DYP3BPUqkaFBENw==</DP><DQ>edGZbOKfZ8VZxnL4zENpaX4fs8FiLGqZY8fx8V7fzVkkNEqUnjoHqOs5s28JUopJjmeio9nOAFmGAPNZwmTYoQ==</DQ><InverseQ>xjwFRIHx500KJpSyM9AlxErOlnJgW3T61y9FY/9b741b3jhPmqrMb0Gxp9q3Jd8bbogcO1pwKbMJjy0cUsbSWA==</InverseQ><D>GE5gTJfx+M5IKrW9kBWD0egEVt+MjXFPXw66ClcgUR4Z7p93Mjx6ZLq5B2AHUpqYpZEt2Zkqm84DLG0nboSUL+9/ifdHzBhgsIrNmtXB1LzaZYwPR/p6pntklGkbZDJn/k+zqP4xhbobvgx0ufGJbrFUKX0qozxVoYw7dVThwQE=</D></RSAKeyValue>";
            //            _rsa.FromXmlString(_pk);
            //            byte[] _decryptedArray = _rsa.Decrypt(Convert.FromBase64String(pMessage.PIN), false);
            //            _decryptedPIN = Encoding.Unicode.GetString(_decryptedArray);
            //        } catch (Exception ex) {
            //            ShowMessage(DialogType.Error, Lang.msgErrIVRAuthFail + ": " + ex.Message);

            //            if (SysInfo.CiscoOut != null && pMessage.Guid == SysInfo.CiscoOut.Guid) {
            //                SysInfo.CiscoOut.StatusHistory += DateTime.Now.ToString("MM-dd HH:mm:ss") + Lang.msgErrIVRAuthFail + ": " + ex.Message.Substring(0, 100) + "\r\n";
            //                RaisePropertyChanged("IsCiscoStarted");
            //            } else if (SysInfo.CiscoIn != null && pMessage.Guid == SysInfo.CiscoIn.Guid) {
            //                SysInfo.CiscoIn.StatusHistory += DateTime.Now.ToString("MM-dd HH:mm:ss") + Lang.msgErrIVRAuthFail + ": " + ex.Message.Substring(0, 100) + "\r\n";
            //                RaisePropertyChanged("IsCiscoStarted");
            //            } else if (SysInfo.CiscoIOU != null && pMessage.Guid == SysInfo.CiscoIOU.Guid) {
            //                SysInfo.CiscoIOU.StatusHistory += DateTime.Now.ToString("MM-dd HH:mm:ss") + Lang.msgErrIVRAuthFail + ": " + ex.Message.Substring(0, 100) + "\r\n";
            //                RaisePropertyChanged("IsCiscoStarted");
            //            }



            //            return;
            //        }
            //    }


            //    //    if ((IVRAuthPerson.wIVRPwd ?? "") == _symCrpt.Encrypt(_decryptedPIN)) {
            //    ((Model.ActionByModel)ParamIn).pToken = __wToken;
            //    ((Model.ActionByModel)ParamIn).pIVRStatus = IVRStatus.PASSED;
            //    ((Model.ActionByModel)ParamIn).pAgentCodeIn = IVRAuthPerson.wAgentCodeIn;
            //    ((Model.ActionByModel)ParamIn).pIVRpw = _decryptedPIN;

            //    SysInfo.IVR = new IVRModel();
            //    SysInfo.IVR.wExpireDateTime = DateTime.UtcNow.AddHours(8).AddMinutes(30);
            //    SysInfo.IVR.wAgentCodeIn = __PageAgentCodeIn;
            //    SysInfo.IVR.wCheckAgentCodeIn = IVRAuthPerson.wAgentCodeIn;
            //    SysInfo.IVR.wIVRpw = _symCrpt.Encrypt(_decryptedPIN);
            //    SysInfo.IVR.wAgentCode_Display = IVRAuthPerson.wAgentCode_Display;

            //    ShowMessage(DialogType.Information, Lang.txtInfoIVRAuthSuccess);
            //    MessageBox.Show(Lang.txtInfoIVRAuthSuccess);

            //   if (SysInfo.CiscoIOU != null && pMessage.Guid == SysInfo.CiscoIOU.Guid) {
            //        SysInfo.CiscoIOU.StatusHistory = DateTime.Now.ToString("MM-dd HH:mm:ss") + Lang.txtInfoIVRAuthSuccess + "\r\n" + SysInfo.CiscoIOU.StatusHistory;
            //        RaisePropertyChanged("IsCiscoStarted");
            //    }
            //    this.ParamOut = new ModelBase() {
            //        bFunctionCd = this.FunctionCd,
            //        bGuid = ParamIn.bGuid,
            //        bMsg = SysInfo.CiscoIOU.Status
            //    };
            //    PopupClose(true);
            //}
            // }
            //else if (pMessage.Status == "0001") { //Reset PIN
            //    Share.Helper.SymCryptography _symCrpt = new Share.Helper.SymCryptography(Share.Helper.SymCryptography.ServiceProviderEnum.AES);
            //    _symCrpt.Salt = Share.Resources.DbLang.wSalt;

            //    if (string.IsNullOrEmpty(pMessage.PIN)) {
            //        ShowMessage(DialogType.Caution, Lang.msgIVRPWDFormat);
            //        return;
            //    }
            //    if (!Check_PWDFormat(pMessage.PIN)) {
            //        ShowMessage(DialogType.Caution, Lang.msgIVRPWDFormat);
            //        return;
            //    }

            //    __NewIVRPW = _symCrpt.Encrypt(pMessage.PIN);

            //    Check_ActionCodeProcess("RESET_PIN", null);
            //}

            if ((SysInfo.CiscoIOU != null && !string.IsNullOrEmpty(SysInfo.CiscoIOU.Guid)))
                CiscoCurrTelExt = Lang.txtCiscoExt + "(" + pMessage.TelExt + ")";
            else
                CiscoCurrTelExt = "";

            if (SysInfo.CiscoIOU.Status == "1200") PopupClose(true);

        }

        private async Task LoadIOUDtl() {

            GetIOUDialDtlRp rtn = new GetIOUDialDtlRp();
            rtn = await __repository.GetIOUDialDtlAsync(new GetByRowIdRt_Base() {
                RowID = LoginInfo.wIOUCallingList_RowID
            });

            if (rtn != null && rtn.wLst.Count() > 0) {
                this.IOUDtlList = new ObservableCollection<GetIOUDialDtlResult>(rtn.wLst);
            }
        }

        //private void AlertWrongPWDMsg(string pPwd) {
        //    if (!Check_PWDFormat(pPwd)) {
        //        ShowDialogMessage(Lang.MsgAccountPasswordWrongFormat, DialogType.Confirm);
        //        //ShowDialogMessage("ABC", DialogType.Information);

        //    }
        //}
        //private bool Check_PWDFormat(string pwd) {
        //    if (CheckStringAllDigital(pwd) && pwd.Length > 5 && pwd.Length < 11) {
        //        return true;
        //    }
        //    return false;
        //}

        //private bool CheckStringAllDigital(string pData) {
        //    Regex _reg = new Regex("^[0-9]+$");
        //    return _reg.IsMatch(pData);
        //}


        private async Task UpdateIOUDialDtl() {


            SetIOUDialRp _rtn = new SetIOUDialRp();
            SetIOUDialRt rt = new SetIOUDialRt() {
                pHdrData = new ObservableCollection<GetIOUDialResult>().ToArray(),
                pDtlData = IOUDtlList.Where(x => x.RecordState == "U").ToArray()

            };
            _rtn = await __repository.SetIOUDialAsync(rt);

        }
    }
}


