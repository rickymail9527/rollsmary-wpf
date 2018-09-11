using GalaSoft.MvvmLight.CommandWpf;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helpers.CardReader;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.Threading;
using System.Threading.Tasks;

namespace RollsMary.Base.ViewModel.UserControls {

    public class UcCardReadViewModel : ViewModelBase, INotifyPropertyChanged {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcCardReadViewModel>(TypeKey);
        }

        #region private properties
        private const int MAX_RETRY_COUNT = 10;

        private CardReader.ENUM_CODE_TYPE __readType = CardReader.ENUM_CODE_TYPE.CARD_ACTION_CODE;
        private CancellationTokenSource __cts = new CancellationTokenSource();
        private int __cnt = 0;

        #endregion private properties

        //Constructor
        public UcCardReadViewModel() {
            ReadCardCommand = new RelayCommand(OnReadCardCommand);
        }

        #region getters and setters
        private string __CardReadContent = Share.Resources.Lang.btnReadCard;
        public string CardReadContent {
            get { return __CardReadContent; }
            set { Set(() => CardReadContent, ref __CardReadContent, value); }
        }

        public CardReader.ENUM_CODE_TYPE ReadType {
            get { return __readType; }
            set {
                Set(() => ReadType, ref __readType, value);
            }
        }

        private Dictionary<CardReader.ENUM_CODE_TYPE, string> __cardReadResult = new Dictionary<CardReader.ENUM_CODE_TYPE, string>();
        public Dictionary<CardReader.ENUM_CODE_TYPE, string> CardReadResult {
            get { return __cardReadResult; }
            set { Set(() => CardReadResult, ref __cardReadResult, value); }
        }

        #endregion getters and setters

        #region public functions

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = "UC_CARD_ACTIONCODE";
        }

        #endregion public functions

        public RelayCommand ReadCardCommand { get; private set; }

        #region private functions

        public void OnReadCardCommand() {
            StartProcess();
        }

        private void StartProcess() {
            using (CardReader _c = new CardReader()) {
                _c.InitReaderName();
            }

            __cnt = 0;

            if (__cts == null)
                __cts = new CancellationTokenSource();

            var token = __cts.Token;

            Task t = Task.Factory.StartNew(
                () => {
                    MainLoop(token);
                },
                token,
                TaskCreationOptions.LongRunning,
                TaskScheduler.Default
            );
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

        private void MainLoop(CancellationToken token) {
            string _agentName = string.Empty;
            string _agentNo = string.Empty;
            string _cardNum = string.Empty;
            string _cardActionCode = string.Empty;

            while (!token.IsCancellationRequested && __cnt < MAX_RETRY_COUNT) {
                __cnt++;
                if ((!SysInfo.CardReaderAgentBusy && __readType == CardReader.ENUM_CODE_TYPE.AGENT)
                    || (!SysInfo.CardReaderStaffBusy && __readType == CardReader.ENUM_CODE_TYPE.CARD_ACTION_CODE)) {

                    if (__readType == CardReader.ENUM_CODE_TYPE.AGENT)
                        SysInfo.CardReaderAgentBusy = true;
                    else if (__readType == CardReader.ENUM_CODE_TYPE.CARD_ACTION_CODE)
                        SysInfo.CardReaderStaffBusy = true;

                    try {
                        using (CardReader _c = new CardReader()) {
                            long _detectCardResult = 0;

                            var _tmp = _c.DetectCard(null, false, false);

                            _detectCardResult = (long)_tmp;

                            if (_detectCardResult == 0) {
                                _c.SetBuzzer(true);

                                string _errMsg = "";

                                if (__readType == CardReader.ENUM_CODE_TYPE.AGENT) {
                                    _agentName = _c.ReadName(ref _errMsg);
                                    _agentNo = _c.ReadCode(CardReader.ENUM_CODE_TYPE.AGENT, ref _errMsg, false);

                                    if (!string.IsNullOrEmpty(_agentNo)) {
                                        __cts.Cancel();
                                    }
                                } else if (__readType == CardReader.ENUM_CODE_TYPE.CARD_ACTION_CODE) {
                                    string _encrptCardActionCode = _c.ReadCode(CardReader.ENUM_CODE_TYPE.CARD_ACTION_CODE, ref _errMsg, true);

                                    if (!string.IsNullOrEmpty(_encrptCardActionCode)) {
                                        Share.Helper.SymCryptography _symCrpt = new Share.Helper.SymCryptography(Share.Helper.SymCryptography.ServiceProviderEnum.AES);
                                        _symCrpt.Salt = Share.Global.Constants.ConstantString.wSaltStaffCard;
                                        _cardActionCode = _symCrpt.Decrypt(_encrptCardActionCode);

                                        __cts.Cancel();
                                    }
                                }
                            } else {
                                if (_detectCardResult == 0x80100009 && !Share.Global.SysInfo.CardReaderInited) {
                                    _c.InitDevice(0.ToString());
                                    Share.Global.SysInfo.CardReaderInited = true;
                                }

                                //AcsUtils.GetMainPage().txtAdminMessage.Text = string.Format("{3}. User: {0}, Comp: {1}, DetectResult: {2}", AcsShared.LoginInfo.wUserId, AcsShared.LoginInfo.wCompNo, _detectCardResult.ToString("X"), _cnt);
                            }
                        }

                        if (__cnt >= MAX_RETRY_COUNT) {
                            __cts.Cancel();
                        }

                        Thread.Sleep(300);
                    } catch (Exception) {
                    } finally {
                        if (__readType == CardReader.ENUM_CODE_TYPE.AGENT)
                            SysInfo.CardReaderAgentBusy = false;
                        else if (__readType == CardReader.ENUM_CODE_TYPE.CARD_ACTION_CODE)
                            SysInfo.CardReaderStaffBusy = false;
                    }
                } else {
                    ShowMessage(DialogType.Caution, Lang.txtStaff + Lang.global_txtCard + Lang.global_txtIsBusy);
                }

                if (token.IsCancellationRequested) {
                    CardReadResult.Clear();
                    CardReadResult.Add(CardReader.ENUM_CODE_TYPE.AGENT, _agentNo);
                    CardReadResult.Add(CardReader.ENUM_CODE_TYPE.CARD_ACTION_CODE, _cardActionCode);
                    RaisePropertyChanged(typeof(UcCardReadViewModel).Name);
                }
            }

            __cts = null;
        }
    }
}
#endregion private functions