using RollsMary.Base.BaseService;
using RollsMary.Base.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Helpers.CardReader;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.Linq;
using System.Threading;
using System.Threading.Tasks;

namespace RollsMary.Base.ViewModel.Popup {

    public class PopupUserCardReaderViewModel : ViewModelBase, INotifyPropertyChanged {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupUserCardReaderViewModel>(TypeKey);
        }

        #region private properties
        private const int MAX_RETRY_COUNT = 20;
        private const int MAX_RETRY_COUNT_2ND = 30;
        private const string PASS = "3CE4QF03-D8FK-E4FF-V63G-WJ2C0J8E6MC0";
        private const string SALT = "P2MC8N1B-E852-4F8I-4J68-C43E27C042E3";

        ActionCodeType __actionCodeType = ActionCodeType.BASIC;
        private BaseRepository __repository = new BaseRepository();
        private bool __cardReaderBusy = false;
        private CancellationTokenSource __cts = new CancellationTokenSource();
        private int __cnt = 0;

        PopupResultType __popupResult = PopupResultType.Success;

        #endregion private properties

        //Constructor
        public PopupUserCardReaderViewModel() {
            //ReadCardCommand = new RelayCommand(OnReadCardCommand);
        }

        #region getters and setters

        private Dictionary<CardReader.ENUM_CODE_TYPE, string> __cardReadResult = new Dictionary<CardReader.ENUM_CODE_TYPE, string>();
        public Dictionary<CardReader.ENUM_CODE_TYPE, string> CardReadResult {
            get { return __cardReadResult; }
            set { Set(() => CardReadResult, ref __cardReadResult, value); }
        }

        private bool __checkActionCode2nd = false;
        public bool CheckActionCode2nd {
            get { return __checkActionCode2nd; }
            set { Set(() => CheckActionCode2nd, ref __checkActionCode2nd, value); }
        }

        private bool __checkAuth = false;
        public bool CheckAuth {
            get { return __checkAuth; }
            set { Set(() => CheckAuth, ref __checkAuth, value); }
        }

        private string __readCardText = Lang.global_msgPlaceCardForCardReader;
        public string ReadCardText {
            get { return __readCardText; }
            set { Set(() => ReadCardText, ref __readCardText, value); }
        }

        private CardReadErrorCode __errorCode;
        public CardReadErrorCode ErrorCode {
            get { return __errorCode; }
            set { __errorCode = value; }
        }
        #endregion getters and setters

        #region public functions

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = "UC_CARD_ACTIONCODE";
        }

        public override void Preload() {
            if (ParamIn is Model.ActionByModel) {
                CheckActionCode2nd = ((Model.ActionByModel)ParamIn).IsCheckActionCode2nd;
                CheckAuth = ((Model.ActionByModel)ParamIn).pCheckAuth;
            }
            ParamOut = ParamIn;
            OnReadCardCommand();
            base.Preload();
        }

        #endregion public functions

        //public RelayCommand ReadCardCommand { get; private set; }

        #region private functions

        public void OnReadCardCommand() {
            StartProcess();
        }

        private async void StartProcess() {
            using (CardReader _c = new CardReader()) {
                _c.InitReaderName();
            }

            __cnt = 0;
            __cts = new CancellationTokenSource();
            var _token = __cts.Token;

            //Base will trigger again if more than 1 checking, left in here for reuse in case
            //if (CheckActionCode2nd)
            //    __actionCodeType |= ActionCodeType.SECOND;

            __actionCodeType = CheckAuth ? ActionCodeType.SECOND : ActionCodeType.BASIC;

            if (((Model.ActionByModel)ParamIn).pIsStoreOutCheck) {
                __actionCodeType = ActionCodeType.STOREOUTAUTHCODE;
            } else if (((Model.ActionByModel)ParamIn).ActionType == "PLACE_UPDATE") {
                __actionCodeType = ActionCodeType.PLACEUPDATE;
            }

            await ProcessReadStaffCard(_token, __actionCodeType);
        }

        private async Task DoPeriodicWorkAsync(TimeSpan dueTime,
                                       TimeSpan interval,
                                       CancellationToken token) {
            // Initial wait time before we begin the periodic loop.
            if (dueTime > TimeSpan.Zero)
                await Task.Delay(dueTime, token);

            // Repeat this loop until cancelled.
            while (!token.IsCancellationRequested) {
                // TODO: Do some kind of work here.

                // Wait to repeat again.
                if (interval > TimeSpan.Zero)
                    await Task.Delay(interval, token);
            }
        }

        private async Task ProcessReadStaffCard(CancellationToken pToken, ActionCodeType pActionCodeType) {
            string _cardActionCode = "";
            string[] _cardInfo = new string[] { };
            string[] _stringSeparators = new string[] { "[CARD]" };
            //Read prefix and ID from Staff Card

            try {
                //string _userID = await ReadCardByCodeType(CardReader.ENUM_CODE_TYPE.USER_ID, pActionCodeType, pToken, true);
                //__cts = new CancellationTokenSource();
                //_cardActionCode = await ReadCardByCodeType(CardReader.ENUM_CODE_TYPE.CARD_ACTION_CODE, pActionCodeType, __cts.Token, false);
                string _userCardInfo = await ReadCardByCodeType(CardReader.ENUM_CODE_TYPE.USER_ID_AND_CARD_ACTION_CODE, pActionCodeType, pToken, true);
                //
                string _userID = "";
                _cardActionCode = "";
                if (_userCardInfo != "") {
                    try {
                        _cardInfo = new string[] { };
                        _cardInfo = _userCardInfo.Split(_stringSeparators, StringSplitOptions.None);
                        _userID = _cardInfo[0];
                        _cardActionCode = _cardInfo[1];
                    } catch {
                        _userID = "";
                        _cardActionCode = "";
                    }
                }

                if (__errorCode == CardReadErrorCode.NONE) {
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
                                    GenStaffCardActCodeRp _genCodeRp = await __repository.GenStaffCardActCode(new GenStaffCardActCodeRt());

                                    if (_genCodeRp.msg == "OK" && !string.IsNullOrEmpty(_genCodeRp.wActCode)) {
                                        if (WriteStaffCard(_genCodeRp.wActCode, CardReader.ENUM_CODE_TYPE.CARD_ACTION_CODE, false)) {
                                            SymCryptography _symCrpt = new SymCryptography(SymCryptography.ServiceProviderEnum.AES);
                                            _symCrpt.Salt = Lang.wSaltStaffCard;

                                            _usr.wStaffCardActionCode = _genCodeRp.wActCode;
                                            _usr.wCardActCodeCrtDt = DateTime.UtcNow.AddHours(8);

                                            _usr.wACExpiryDate = DateTime.UtcNow.AddHours(8).AddDays(Convert.ToDouble(LoginInfo.wACExpiryDays)).Date;

                                            _usr.wUpdBy = base.UpdateUserRid ?? 0;
                                            _usr.wUpdDt = DateTime.UtcNow.AddHours(8);

                                            SetUserRp _setRp = await __repository.SetUser(new SetUserRt() { pUsr = _usr, bActionType = 'U' });

                                            if (_setRp.msg == "OK") {
                                                ShowMessage(DialogType.Information, Lang.global_msgStaffCardCheckSuccess);
                                                _cardActionCode = _genCodeRp.wActCode;

                                                if (!string.IsNullOrEmpty(_cardActionCode)) {
                                                    //SymCryptography _symCrpt = new SymCryptography(SymCryptography.ServiceProviderEnum.AES);
                                                    //_symCrpt.Salt = Lang.wSaltStaffCard;
                                                    ((Model.ActionByModel)ParamOut).CardActionCode = _symCrpt.Decrypt(_cardActionCode);
                                                }
                                            } else {
                                                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _genCodeRp.msg);
                                            }
                                        }
                                    }
                                } else {
                                    //__cts = new CancellationTokenSource();
                                    //_cardActionCode = await ReadCardByCodeType(CardReader.ENUM_CODE_TYPE.CARD_ACTION_CODE, pActionCodeType, __cts.Token, false);

                                    //if (pActionCodeType == ActionCodeType.BASIC) {
                                    ((Model.ActionByModel)ParamOut).CardActionCode = _cardActionCode;
                                    //}
                                    //else if (pActionCodeType == ActionCodeType.SECOND) {
                                    //    ((Model.ActionByModel)ParamOut).ActionCode2nd = _cardActionCode;
                                    //}
                                }
                            }
                        }
                    }
                } else {
                    if (__errorCode == CardReadErrorCode.NO_CARD_DETECTED) {
                        string _str = "員工讀卡器: " + CardReader.StaffCardReaderName;
                        ShowMessage(DialogType.Caution, Lang.global_txtDetect + Lang.global_txtCannotAchieve + Lang.txtStaff + Lang.global_txtCard + "\r\n" + _str);
                    } else
                        ShowMessage(DialogType.Caution, Lang.msgCardDateInvalid);
                }

                //Base will trigger again if more than 1 checking, left in here for reuse in case
                //if (!string.IsNullOrEmpty(_cardActionCode)) {
                //    if (__actionCodeType.HasFlag(ActionCodeType.SECOND)) {
                //        await ProcessReadStaffCard(pToken, ActionCodeType.SECOND);
                //    }
                //}
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, _ex.Message);
            } finally {
                __actionCodeType = __actionCodeType & ~pActionCodeType;

                if ((int)__actionCodeType == 0) {
                    Run_CloseCommand(__popupResult);
                }
            }
        }

        private async Task<string> ReadCardByCodeType(CardReader.ENUM_CODE_TYPE pReadCardCodeType, ActionCodeType pActionCodeType, CancellationToken pToken, bool pIsNeedDetectCard) {
            string _rtn = string.Empty;

            bool _isConvertSuccess = false;
            __errorCode = (int)CardReadErrorCode.NONE;
            __cnt = 0;

            ReadCardText = Lang.global_msgPlaceCardForCardReader + (pActionCodeType.HasFlag(ActionCodeType.SECOND) ? ("(" + Lang.global_txtSecondAuth + ")") : "");

            if (pActionCodeType.HasFlag(ActionCodeType.STOREOUTAUTHCODE)) {
                ReadCardText = Lang.global_msgPlaceCardForCardReader + ("(" + Lang.txtStoreOutCheck + ")");
            } else if (pActionCodeType.HasFlag(ActionCodeType.PLACEUPDATE)) {
                ReadCardText = Lang.global_msgPlaceCardForCardReader + ("(" + Lang.action_PLACE_UPDATE_type + ")");
            }

            //if (pActionCodeType.HasFlag(ActionCodeType.SECOND))
            //    await Task.Delay(1500);

            while (!pToken.IsCancellationRequested) {
                if (!__cardReaderBusy) {
                    __cardReaderBusy = true;

                    try {

                        using (CardReader _c = new CardReader()) {
                            long _detectCardResult = 0;
                            _isConvertSuccess = false;

                            if (pIsNeedDetectCard) {
                                //Base will trigger again if more than 1 checking, left in here for reuse in case
                                //_detectCardResult = _c.DetectCard(null, pActionCodeType.HasFlag(ActionCodeType.SECOND) || Environment.UserDomainName != "ACS", pReadCardCodeType == CardReader.ENUM_CODE_TYPE.USER_ID);
                                _detectCardResult = _c.DetectCard(null, false, pReadCardCodeType == CardReader.ENUM_CODE_TYPE.USER_ID ||
                                                                               pReadCardCodeType == CardReader.ENUM_CODE_TYPE.USER_ID_AND_CARD_ACTION_CODE);
                            }

                            if (_detectCardResult == 0) {

                                string _errMsg = "";
                                string _encryptData = "";
                                if (pActionCodeType == ActionCodeType.PLACEUPDATE) {
                                    _encryptData = _c.ReadStaffCard(pReadCardCodeType, _c.GetCardReaderName, ref _errMsg, true);
                                    __cts.Cancel();
                                } else {
                                    _encryptData = _c.ReadStaffCard(pReadCardCodeType, null, ref _errMsg, true);
                                }

                                if (__cnt == 0)
                                    _c.SetBuzzer(true);

                                if (!string.IsNullOrEmpty(_encryptData)) {
                                    SymCryptography _symCrpt = new SymCryptography(SymCryptography.ServiceProviderEnum.AES);
                                    try {
                                        if (pReadCardCodeType == CardReader.ENUM_CODE_TYPE.USER_ID_AND_CARD_ACTION_CODE) {
                                            string[] _cardInfo;
                                            string[] _stringSeparators = new string[] { "[CARD]" };
                                            _cardInfo = _encryptData.Split(_stringSeparators, StringSplitOptions.None);
                                            _symCrpt.Salt = SALT;
                                            try {
                                                _rtn = _symCrpt.Decrypt(_cardInfo[0]);
                                                _symCrpt.Salt = Lang.wSaltStaffCard;
                                                _rtn += "[CARD]" + _symCrpt.Decrypt(_cardInfo[1]);
                                            } catch {
                                                _rtn = "";
                                            }
                                        } else {
                                            _symCrpt.Salt = pReadCardCodeType == CardReader.ENUM_CODE_TYPE.CARD_ACTION_CODE ? Lang.wSaltStaffCard : SALT;
                                            _rtn = _symCrpt.Decrypt(_encryptData);
                                        }
                                        _isConvertSuccess = true;
                                    } catch {
                                        _isConvertSuccess = false;
                                    }
                                }

                                if (!string.IsNullOrEmpty(_encryptData) && _isConvertSuccess)
                                    __cts.Cancel();
                            }

                            await Task.Delay(500);
                        }
                    } catch (Exception _ex) {
                    } finally {
                        if (__cnt >= (pActionCodeType.HasFlag(ActionCodeType.SECOND) ? MAX_RETRY_COUNT_2ND : MAX_RETRY_COUNT)) {
                            __cts.Cancel();
                            __errorCode = CardReadErrorCode.NO_CARD_DETECTED;
                            __popupResult = PopupResultType.Cancel;
                        }

                        __cnt++;
                        __cardReaderBusy = false;
                    }
                } else {
                }

                if (pToken.IsCancellationRequested) {
                    //perform action(s) before thread end
                }
            }

            return _rtn;
        }

        private bool WriteStaffCard(string pData, CardReader.ENUM_CODE_TYPE pCodeType, bool pIsNeedDetectCard) {
            bool _rslt = false;
            try {
                using (CardReader _c = new CardReader()) {
                    long _DetectCardResult = 0;

                    if (pIsNeedDetectCard) {
                        _DetectCardResult = _c.DetectCard(null, false, true);
                    }

                    if (_DetectCardResult == 0) {
                        string _errMsg = "";

                        _c.GetUID();
                        string _str = pData;
                        _str = _c.FillRSTR(_str, 32, '~');

                        string _encodedStr = _c.EncodingString((_str).Substring(0, System.Math.Min(_str.Length, 64)));

                        int _rtn = _c.WriteStaffCard("", _encodedStr, pCodeType, 0);
                        if (_rtn != 0) {
                            ShowMessage(DialogType.Caution, Lang.msgInfoCardReaderWriteFailed);
                        }

                        if (_errMsg == "" && _rtn == 0) {
                            ShowMessage(DialogType.Information, Lang.msgInfoSuccess);
                            _rslt = true;
                        } else {
                            if (_c.IsConnectionActive)
                                ShowMessage(DialogType.Caution, Lang.msgInfoNoSmartCardDetected);
                            else
                                ShowMessage(DialogType.Caution, Lang.msgInfoCardReaderWriteFailed + "(" + _errMsg + ")");
                        }
                    } else {
                        ShowMessage(DialogType.Caution, Lang.msgInfoNoSmartCardDetected);
                        //AcsShared.SCardReader.Disconnect();
                        //if (_DetectCardResult != -2146434967)
                        //    AcsUtils.GetSaveErrors(true, null, "CARDREADER", string.Format("CardReaderNameNotMatched User: {0}, Comp: {1}, DetectResult: {2}", AcsShared.LoginInfo.wUserId, AcsShared.LoginInfo.wCompNo, _DetectCardResult.ToString("X")));
                    }
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Information, ex.Message);
            }

            return _rslt;
        }
    }
}
#endregion private functions