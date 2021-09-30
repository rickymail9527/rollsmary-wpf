using GalaSoft.MvvmLight.CommandWpf;
using RollsMary.Base.BaseService;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helpers.CardReader;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.Threading.Tasks;

namespace RollsMary.Base.ViewModel.UserControls {

    public class UcWriteTempCardViewModel : ViewModelBase, INotifyPropertyChanged {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcWriteTempCardViewModel>(TypeKey);
        }

        #region private properties
        private const int MAX_RETRY_COUNT = 10;
        private CardReader.ENUM_CODE_TYPE __readType = CardReader.ENUM_CODE_TYPE.CARD_ACTION_CODE;

        #endregion private properties

        //Constructor
        public UcWriteTempCardViewModel() {
            WriteTempCardCommand = new RelayCommand(OnWriteTempCardCommand);
        }

        #region getters and setters
        private string __WriteTempCardContent = Share.Resources.Lang.btnWriteTempCard;
        public string WriteTempCardContent {
            get { return __WriteTempCardContent; }
            set { Set(() => WriteTempCardContent, ref __WriteTempCardContent, value); }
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

        private GetAgentByAgentCode_UserControlResult _AgentData;
        public GetAgentByAgentCode_UserControlResult AgentData {
            get { return _AgentData; }
            set {
                Set(() => AgentData, ref _AgentData, value);
            }
        }

        private string _wCardCode;
        public string wCardCode {
            get { return _wCardCode; }
            set {
                Set(() => wCardCode, ref _wCardCode, value);
            }
        }

        private string _wAgentCode;
        public string wAgentCode {
            get { return _wAgentCode; }
            set {
                Set(() => wAgentCode, ref _wAgentCode, value);
            }
        }

        private string _wCName;
        public string wCName {
            get { return _wCName; }
            set {
                Set(() => wCName, ref _wCName, value);
            }
        }

        private string _wCardNo;
        public string wCardNo {
            get { return _wCardNo; }
            set {
                Set(() => wCardNo, ref _wCardNo, value);
            }
        }
        #endregion getters and setters

        #region public functions

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = "UC_CARD_ACTIONCODE";
        }

        #endregion public functions

        public RelayCommand WriteTempCardCommand { get; private set; }

        #region private functions

        public void OnWriteTempCardCommand() {
            using (CardReader _c = new CardReader()) {
                _c.InitReaderName();
            }

            string _agentName = string.Empty;
            string _agentNo = string.Empty;
            string _cardNum = string.Empty;
            string _cardActionCode = string.Empty;
            string rtnMsg = "";

            bool _isCardWritten = false;
            int _cnt = 0;

            while (!_isCardWritten && _cnt < MAX_RETRY_COUNT) {
                _cnt++;

                if (!SysInfo.CardReaderAgentBusy) {
                    SysInfo.CardReaderAgentBusy = true;

                    try {
                        using (CardReader _c = new CardReader()) {
                            long _detectCardResult = 0;
                            var _tmp = _c.DetectCard(null, false, false);
                            _detectCardResult = (long)_tmp;

                            if (_detectCardResult == 0) {
                                _c.SetBuzzer(true);
                                string _errMsg = "";
                                //_c.GetUID();
                                //_c.IsUOCard();
                                rtnMsg += wAgentCode + wCardCode;
                                string _str = wAgentCode + wCardCode;
                                _str = _c.FillRSTR(_str, 32, '~');

                                string _encodedStr = _c.EncodingString((_str).Substring(0, System.Math.Min(_str.Length, 64)));
                                bool _writeSuccess = _c.WriteCode((wCardNo ?? string.Empty), _encodedStr, CardReader.ENUM_CODE_TYPE.AGENT, 0) == 0;

                                _str = wCName;
                                _str = _c.FillRSTR(_str, 32, '~');

                                _encodedStr = _c.EncodingString((_str).Substring(0, System.Math.Min(_str.Length, 64)));

                                _writeSuccess = _writeSuccess && (_c.WriteName(_encodedStr, 0, ref _errMsg) == 0);

                                if (!_writeSuccess) {
                                    if (_c.IsConnectionActive)
                                        ShowMessage(DialogType.Error, Lang.msgInfoNoSmartCardDetected);
                                    else
                                        ShowMessage(DialogType.Error, Lang.msgInfoCardReaderWriteFailed + "(" + _errMsg + ")");
                                } else {
                                    _isCardWritten = true;
                                    ShowMessage(DialogType.Information, Lang.btnWriteTempCard + Lang.msgInfoSuccess);
                                    break;
                                }
                                Task.Delay(200);
                            } else {
                                ShowMessage(DialogType.Caution, Lang.msgInfoNoSmartCardDetected);
                            }
                        }
                    } catch (Exception _ex) {
                        ShowMessage(DialogType.Information, rtnMsg + _ex.Message);
                    } finally {
                        SysInfo.CardReaderAgentBusy = false;
                    }
                } else {
                    //Card Busy, continue loop
                }
            }
            if (!_isCardWritten)
                ShowMessage(DialogType.Caution, Lang.global_txtAgent + Lang.global_txtCard + Lang.global_txtIsBusy);
        }
    }

    #endregion private functions
}