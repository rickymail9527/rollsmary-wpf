using Microsoft.Win32;
using RollsMary.Share.Global.Constants;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.InteropServices;

namespace RollsMary.Share.Helpers.CardReader {

    public class CardReader : IDisposable {
        public const string DEFAULT_READER_NAME = "ACS ACR122";//"Identive SDI011G Contactless Reader 0";//"SCM Microsystems Inc. SDI011G Contactless Reader 0";
        private const UInt32 nbREADERS = 2;
        private const string KEY_A_STR = "60";
        private const string KEY_B_STR = "61";

        private UInt32 SCARD_ATTR_ATR_STRING = 0x00090303;

        private const string sDEFAULT_KEY = "FFFFFFFFFFFF";
        private const string sPUBLIC_KEY_A = "F34B459C22AC";
        private const string sPUBLIC_KEY_B = "4D78C4E19DFA";
        private const string sUO_KEY_A = "4EAC3B58FC78";
        private const string sUO_KEY_B = "AE86B9CFA602";

        public static string[] CardReaderNameList = null;
        public static string CardReaderName = "";
        public static string StaffCardReaderName = "";

        [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Auto)]
        internal struct SCARD_READERSTATE {
            internal string szReader;
            internal IntPtr pvUserData;
            internal uint dwCurrentState;
            internal uint dwEventState;
            internal int cbAtr;

            [MarshalAs(UnmanagedType.ByValArray, SizeConst = 0x24, ArraySubType = UnmanagedType.U1)]
            internal byte[] rgbAtr;
        }

        /// <summary>
        /// Wraps theSCARD_READERSTATE structure of PC/SC
        /// </summary>
        [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Ansi)]
        public struct SCard_ReaderState {
            public string m_szReader;
            public IntPtr m_pvUserData;
            public UInt32 m_dwCurrentState;
            public UInt32 m_dwEventState;
            public UInt32 m_cbAtr;

            [MarshalAs(UnmanagedType.ByValArray, SizeConst = 32)]
            public byte[] m_rgbAtr;
        }

        /// <summary>
        /// CARD_STATE enumeration, used by the PC/SC function SCardGetStatusChanged
        /// </summary>
        private enum CARD_STATE {
            UNAWARE = 0x00000000,
            IGNORE = 0x00000001,
            CHANGED = 0x00000002,
            UNKNOWN = 0x00000004,
            UNAVAILABLE = 0x00000008,
            EMPTY = 0x00000010,
            PRESENT = 0x00000020,
            ATRMATCH = 0x00000040,
            EXCLUSIVE = 0x00000080,
            INUSE = 0x00000100,
            MUTE = 0x00000200,
            UNPOWERED = 0x00000400
        }

        public enum SCOPE {

            /// <summary>
            /// The context is a user context, and any database operations are performed within the
            /// domain of the user.
            /// </summary>
            User,

            /// <summary>
            /// The context is that of the current terminal, and any database operations are performed
            /// within the domain of that terminal.  (The calling application must have appropriate
            /// access permissions for any database actions.)
            /// </summary>
            Terminal,

            /// <summary>
            /// The context is the system context, and any database operations are performed within the
            /// domain of the system.  (The calling application must have appropriate access
            /// permissions for any database actions.)
            /// </summary>
            System
        }

        protected const uint WAIT_TIME = 0;
        private static bool __bFirstLoop = true;
        public static SCard_ReaderState[] ReaderState = new SCard_ReaderState[nbREADERS];

        // The context is a user context, and any database operations are performed
        // within the domain of the user.

        //**************************************************************************
        //   Protocol
        //**************************************************************************
        // There is no active protocol.
        private const short SCARD_PROTOCOL_UNDEFINED = 0x0;

        // T=0 is the active protocol.
        private const short SCARD_PROTOCOL_T0 = 0x1;

        // T=1 is the active protocol.
        private const short SCARD_PROTOCOL_T1 = 0x2;

        // Raw is the active protocol.
        private const int SCARD_PROTOCOL_RAW = 0x10000;

        // Use implicit PTS.
        private const uint SCARD_PROTOCOL_DEFAULT = 0x80000000;

        // This application is not willing to share this card with other applications.
        private const short SCARD_SHARE_EXCLUSIVE = 1;

        // This application is willing to share this card with other applications.
        private const short SCARD_SHARE_SHARED = 2;

        // This application demands direct control of the reader,
        // so it is not available to other applications.
        private const short SCARD_SHARE_DIRECT = 3;

        private const short SCARD_SCOPE_USER = 0;
        private const short SCARD_S_SUCCESS = 0;
        private const short SCARD_S_SUCCESS_AND_NOT_NEWLY_INSERT = 1;

        /*===========================================================
        '   Disposition
        '===========================================================*/
        public const int SCARD_LEAVE_CARD = 0;   // Don't do anything special on close
        public const int SCARD_RESET_CARD = 1;   // Reset the card on close
        public const int SCARD_UNPOWER_CARD = 2;   // Power down the card on close
        public const int SCARD_EJECT_CARD = 3;   // Eject the card on close
        private bool __isInit;
        private int __lResult;
        private IntPtr __hContext;
        private uint __nReaderCount;
        private string __sDeviceNo;
        private int __hCard;
        private int __lProtocol;
        private int __lMode;
        private bool __connActive = false;
        private bool __disposed = false;
        private byte[] __mszGroups = new byte[260];
        private byte[] __mszReaders = new byte[260];
        private byte[] __bytCommand = new byte[602];
        private byte[] __byReadBuffer = new byte[602];
        private byte[] __btArrTemp = new byte[602];
        private byte[] __sTmp = new byte[51];
        private string[] __nameList = null;
        private System.Text.UTF8Encoding __encoding = new System.Text.UTF8Encoding();

        public enum ENUM_CODE_TYPE {
            AGENT = 0,
            ELITE = 1,
            USER_ID = 2,
            CARD_ACTION_CODE = 3,
            USER_ID_AND_CARD_ACTION_CODE = 4
        }

        public Dictionary<ENUM_CODE_TYPE, List<string>> DictCodeType2BlockList = new Dictionary<ENUM_CODE_TYPE, List<string>>() {
            { ENUM_CODE_TYPE.AGENT, new List<string>() {"02", "08"}},
            { ENUM_CODE_TYPE.ELITE, new List<string>() {"09", "10"}},
            { ENUM_CODE_TYPE.USER_ID, new List<string>() {"09", "10"}},
            { ENUM_CODE_TYPE.CARD_ACTION_CODE, new List<string>() {"20", "21"}}
        };

        public List<string> NameBlockList = new List<string>() {
            "0C", "0D"
        };

        public bool IsConnectionActive {
            get {
                return __isInit;
            }
        }

        ~CardReader() { // finalizer
            Dispose();
        }

        public void Dispose() {
            // This object will be cleaned up by the Dispose method.
            // Therefore, you should call GC.SupressFinalize to
            // take this object off the finalization queue
            // and prevent finalization code for this object
            // from executing a second time.
            if (__disposed)
                return;

            __disposed = true;

            if (__connActive) {
                __lResult = SCardDisconnect(__hCard, SCARD_UNPOWER_CARD);
            }

            __lResult = SCardReleaseContext(__hContext);

            __mszGroups = null;
            __mszReaders = null;
            __nameList = null;
            __bytCommand = null;
            __byReadBuffer = null;
            __sTmp = null;
            __btArrTemp = null;

            __encoding = null;

            GC.SuppressFinalize(this);
        }

        public bool InitDevice(string pDeviceNo) {
            try {
                bool _functionReturnValue = false;

                string _zTmp = "";

                __lResult = SCardEstablishContext((UInt32)SCARD_SCOPE_USER, 0, 0, ref __hContext);
                if (__lResult != SCARD_S_SUCCESS) {
                    _functionReturnValue = false;
                }
                else {
                    __nReaderCount = 255;

                    __lResult = SCardListReaders(__hContext, __mszGroups, __mszReaders, ref __nReaderCount);

                    __nameList = System.Text.Encoding.UTF8.GetString(__mszReaders, 0, __mszReaders.Length).Split((char)0);

                    if (__nameList.Count() > 0)
                        __nameList = __nameList.ToList().Where(w => w.Contains(DEFAULT_READER_NAME)).ToArray();

                    if (CardReaderNameList == null || CardReaderNameList != __nameList) {
                        CardReaderNameList = __nameList;
                    }

                    foreach (string _r in __nameList) {
                        __lResult = SCardFreeMemory(__hContext, _r);
                    }

                    if (__nReaderCount > 0) {
                        _zTmp = __nameList[Convert.ToInt32(pDeviceNo)];
                        CardReaderName = _zTmp;

                        if (string.IsNullOrEmpty(StaffCardReaderName))
                            StaffCardReaderName = _zTmp;

                        __sDeviceNo = pDeviceNo;
                    }
                    else {
                        _functionReturnValue = false;
                    }

                    _functionReturnValue = true;
                    __isInit = true;
                }

                return _functionReturnValue;
            }
            catch (Exception) {
                return false;
            }
        }

        public string SetBuzzer(bool pIsOnWhenCardDetected) {
            string functionReturnValue = null;
            int leng = 0;
            string zTmp = null;
            functionReturnValue = "";
            __bytCommand[0] = 0xFF;
            __bytCommand[1] = 0x00;
            __bytCommand[2] = 0x52;
            __bytCommand[3] = pIsOnWhenCardDetected ? (byte)0XFF : (byte)0x00;
            __bytCommand[4] = 0x00;
            leng = 255;
            zTmp = DecimalToString(__bytCommand, 5, false);
            __lResult = SCardTransmit(__hCard, 0, __bytCommand, 5, 0, __byReadBuffer, ref leng);

            if (__lResult != SCARD_S_SUCCESS) {
                functionReturnValue = "";
            }
            else {
                zTmp = DecimalToString(__byReadBuffer, leng, true);
                if (zTmp.IndexOf("9000") >= 0) {
                    functionReturnValue = zTmp.Replace("9000", "");
                }
            }

            if (functionReturnValue == "" && !pIsOnWhenCardDetected) {
                __bytCommand[0] = 0xFF;
                __bytCommand[1] = 0x00;
                __bytCommand[2] = 0x40;
                __bytCommand[3] = 0x00;
                __bytCommand[4] = 0x04;
                __bytCommand[5] = 0x03;
                __bytCommand[6] = 0x00;
                __bytCommand[7] = 0x01;
                __bytCommand[8] = 0x00;
                leng = 255;
                zTmp = DecimalToString(__bytCommand, 5, false);
                __lResult = SCardTransmit(__hCard, 0, __bytCommand, 9, 0, __byReadBuffer, ref leng);

                if (__lResult != SCARD_S_SUCCESS) {
                    functionReturnValue = "";
                }
                else {
                    zTmp = DecimalToString(__byReadBuffer, leng, true);
                    if (zTmp.IndexOf("9000") >= 0) {
                        functionReturnValue = zTmp.Replace("9000", "");
                    }
                }
            }
            return functionReturnValue;
        }

        public int WriteCode(string pCardNo, string pAgentCodeEncoded, ENUM_CODE_TYPE pCodeType, int pLocation) {
            int _rtn = -1;

            int _functionReturnValue = 0;
            string _cmdStr = null;
            int _lLen = 0;
            int _iReturnlength = 0;
            string _zRtn = null;
            int _sRetry = 0;
            string _sDefCardKey = null;
            string _agentCode2Encoded = "";

            _sRetry = 0;

            if (pAgentCodeEncoded.Length > 32)
                _agentCode2Encoded = pAgentCodeEncoded.Substring(32, System.Math.Min(pAgentCodeEncoded.Length - 32, 32));

            if (DetectCard(null, false, false) != SCARD_S_SUCCESS) {
                return _rtn;
            }

            if (!DictCodeType2BlockList.ContainsKey(pCodeType)) {
                return _rtn;
            }

            List<string> _blockLst = DictCodeType2BlockList[pCodeType];

            if (_blockLst.Count() <= pLocation) {
                return _rtn;
            }

            _sDefCardKey = "A";

            _cmdStr = ("FF820001" + FillZero(sDEFAULT_KEY.Length / 2, 2) + sDEFAULT_KEY.ToUpper().Trim());

            __bytCommand = StringToBytArray(_cmdStr);
            _lLen = _cmdStr.Length / 2;
            _iReturnlength = 255;

            __lResult = SCardTransmit(__hCard, 0, __bytCommand, _lLen, 0, __byReadBuffer, ref _iReturnlength);
            if (__lResult == SCARD_S_SUCCESS) {
                _zRtn = DecimalToString(__byReadBuffer, _iReturnlength, true);
                if (_zRtn == "9000") {
                    RetryWrite:
                    _cmdStr = "FF860000050100" + _blockLst[pLocation] + (_sDefCardKey == "A" ? KEY_A_STR : KEY_B_STR) + "01";
                    __bytCommand = StringToBytArray(_cmdStr);
                    _lLen = _cmdStr.Length / 2;
                    _iReturnlength = 255;
                    __lResult = SCardTransmit(__hCard, 0, __bytCommand, _lLen, 0, __byReadBuffer, ref _iReturnlength);
                    if (__lResult == SCARD_S_SUCCESS) {
                        _zRtn = DecimalToString(__byReadBuffer, _iReturnlength, true);

                        if (_zRtn == "6982" & _sRetry == 0) {
                            _sRetry = _sRetry + 1;
                            _sDefCardKey = "B";
                            goto RetryWrite;
                        }

                        if (_zRtn.IndexOf("9000") >= 0) {
                            bool _reslt = true;
                            if (!string.IsNullOrEmpty(pCardNo)) {
                                _cmdStr = "FFD600" + "01" + "10" + AsciiToHex(FillRSTR(pCardNo, 16, '~'));
                                _reslt = WriteBlk(_cmdStr);
                            }
                            if (_reslt) {
                                // sAgentCode = pAgentCodeEncoded.Substring(0, System.Math.Min(pAgentCodeEncoded.Length, 32)); //+ " ");
                                _cmdStr = "FFD600" + _blockLst[pLocation] + "10" + (pAgentCodeEncoded + (new string('0', 32))).Substring(0, 32);
                                if (WriteBlk(_cmdStr) == true) {
                                    _rtn = 0;
                                }
                            }
                        }
                    }
                }
            }

            _functionReturnValue = _rtn;
            if (_rtn == SCARD_S_SUCCESS) {
                if (!string.IsNullOrEmpty(_agentCode2Encoded)) {
                    WriteCode("", _agentCode2Encoded, pCodeType, pLocation + 1);
                }
            }

            return _functionReturnValue;
        }

        public int WriteStaffCard(string pCardNo, string pEncodedStr, ENUM_CODE_TYPE pCodeType, int pLocation) {
            int _rtn = -1;

            //pAgentCode += " ";
            int _functionReturnValue = 0;
            string _cmdStr = null;
            int _lLen = 0;
            int _iReturnlength = 0;
            string _zRtn = null;
            int _sRetry = 0;
            string _sDefCardKey = null;
            //string sAgentCode = null;
            _sRetry = 0;

            string _cardCode2Encoded = "";

            if (pEncodedStr.Length > 32)
                _cardCode2Encoded = pEncodedStr.Substring(32, System.Math.Min(pEncodedStr.Length - 32, 32));

            if (DetectCard(null, false, true) != SCARD_S_SUCCESS) {
                return _rtn;
            }

            if (!DictCodeType2BlockList.ContainsKey(pCodeType)) {
                return _rtn;
            }

            List<string> _blockLst = DictCodeType2BlockList[pCodeType];

            if (_blockLst.Count() <= pLocation) {
                return _rtn;
            }
            _sDefCardKey = "A";

            _cmdStr = ("FF820001" + FillZero(sDEFAULT_KEY.Length / 2, 2) + sDEFAULT_KEY.ToUpper().Trim());

            __bytCommand = StringToBytArray(_cmdStr);
            _lLen = _cmdStr.Length / 2;
            _iReturnlength = 255;

            __lResult = SCardTransmit(__hCard, 0, __bytCommand, _lLen, 0, __byReadBuffer, ref _iReturnlength);
            if (__lResult == SCARD_S_SUCCESS) {
                _zRtn = DecimalToString(__byReadBuffer, _iReturnlength, true);
                if (_zRtn == "9000") {
                    RetryWrite:
                    _cmdStr = "FF860000050100" + _blockLst[pLocation] + (_sDefCardKey == "A" ? KEY_A_STR : KEY_B_STR) + "01";
                    __bytCommand = StringToBytArray(_cmdStr);
                    _lLen = _cmdStr.Length / 2;
                    _iReturnlength = 255;
                    __lResult = SCardTransmit(__hCard, 0, __bytCommand, _lLen, 0, __byReadBuffer, ref _iReturnlength);
                    if (__lResult == SCARD_S_SUCCESS) {
                        _zRtn = DecimalToString(__byReadBuffer, _iReturnlength, true);

                        if (_zRtn == "6982" & _sRetry == 0) {
                            _sRetry = _sRetry + 1;
                            _sDefCardKey = "B";
                            goto RetryWrite;
                        }

                        if (_zRtn.IndexOf("9000") >= 0) {
                            bool _reslt = true;
                            if (!string.IsNullOrEmpty(pCardNo)) {
                                _cmdStr = "FFD600" + "01" + "10" + AsciiToHex(FillRSTR(pCardNo, 16, '~'));
                                _reslt = WriteBlk(_cmdStr);
                            }
                            if (_reslt) {
                                _cmdStr = "FFD600" + _blockLst[pLocation] + "10" + (pEncodedStr + (new string('0', 32))).Substring(0, 32);
                                if (WriteBlk(_cmdStr) == true) {
                                    _rtn = 0;
                                }
                            }
                        }
                    }
                }
            }

            _functionReturnValue = _rtn;
            if (_rtn == SCARD_S_SUCCESS) {
                if (!string.IsNullOrEmpty(_cardCode2Encoded)) {
                    WriteStaffCard("", _cardCode2Encoded, pCodeType, pLocation + 1);
                }
            }
            return _functionReturnValue;
        }

        public string ReadCode(ENUM_CODE_TYPE pCodeType, ref string pErrMsg, bool pIsStaff) {
            string _functionReturnValue = null;

            pErrMsg = "";
            _functionReturnValue = "";

            if (DetectCard(null, false, pIsStaff) != SCARD_S_SUCCESS) {
                return _functionReturnValue;
            }

            _functionReturnValue = SendReadData(sDEFAULT_KEY, "A", pCodeType, ref pErrMsg).Replace("~", "");

            if (string.IsNullOrEmpty(_functionReturnValue)) {
                _functionReturnValue = SendReadData(sPUBLIC_KEY_B, "B", pCodeType, ref pErrMsg).Replace("~", "");
            }

            if (_functionReturnValue.IndexOf('\0') == 0)
                _functionReturnValue = "";

            _functionReturnValue = _functionReturnValue.Replace("\0", "");

            System.Diagnostics.Debug.WriteLine("====>AgentNo: " + _functionReturnValue);
            return _functionReturnValue;
        }

        public string ReadStaffCard(ENUM_CODE_TYPE pCodeType, string pReaderName, ref string pErrMsg, bool pIsStaff) {
            string _functionReturnValue = null;

            pErrMsg = "";
            _functionReturnValue = "";

            if (DetectCard(pReaderName, false, pIsStaff) != SCARD_S_SUCCESS) {
                return _functionReturnValue;
            }

            if (pCodeType == CardReader.ENUM_CODE_TYPE.USER_ID_AND_CARD_ACTION_CODE) {
                _functionReturnValue = SendReadData(sDEFAULT_KEY, "A", CardReader.ENUM_CODE_TYPE.USER_ID, ref pErrMsg).Replace("~", "");
                if (_functionReturnValue != "") {
                    _functionReturnValue += "[CARD]" + SendReadData(sDEFAULT_KEY, "A", CardReader.ENUM_CODE_TYPE.CARD_ACTION_CODE, ref pErrMsg).Replace("~", "");
                }
            }
            else {
                _functionReturnValue = SendReadData(sDEFAULT_KEY, "A", pCodeType, ref pErrMsg).Replace("~", "");
            }

            if (_functionReturnValue.IndexOf('\0') == 0)
                _functionReturnValue = "";

            _functionReturnValue = _functionReturnValue.Replace("\0", "");

            System.Diagnostics.Debug.WriteLine("====>StaffCard: " + _functionReturnValue);
            return _functionReturnValue;
        }

        private string SendReadData(string pSecuKey, string pKeyAB, ENUM_CODE_TYPE pCodeType, ref string pErrMsg) {
            List<string> _blockLst = DictCodeType2BlockList.ContainsKey(pCodeType) ? DictCodeType2BlockList[pCodeType] : new List<string>();
            string _functionReturnValue = "";
            foreach (string _b in _blockLst) {
                string _cmdStr = null;
                int _lLen = 0;
                int _iReturnlength = 0;
                string _zKeyAB = null;
                string _zRtn = null;

                pErrMsg = "";

                _zKeyAB = (pKeyAB.ToUpper() == "A" ? KEY_A_STR : KEY_B_STR);

                _cmdStr = ("FF820001" + FillZero(pSecuKey.Length / 2, 2) + pSecuKey.ToUpper().Trim());

                __bytCommand = StringToBytArray(_cmdStr);

                _lLen = _cmdStr.Length / 2;
                _iReturnlength = 255;

                __lResult = SCardTransmit(__hCard, 0, __bytCommand, _lLen, 0, __byReadBuffer, ref _iReturnlength);

                if (__lResult == SCARD_S_SUCCESS) {
                    _zRtn = DecimalToString(__byReadBuffer, _iReturnlength, true);
                    if (_zRtn == "9000") {
                        _cmdStr = "FF860000050100" +
                            (_b) + _zKeyAB + "01";

                        __bytCommand = StringToBytArray(_cmdStr);
                        _lLen = _cmdStr.Length / 2;
                        _iReturnlength = 255;
                        __lResult = SCardTransmit(__hCard, 0, __bytCommand, _lLen, 0, __byReadBuffer, ref _iReturnlength);
                        if (__lResult == SCARD_S_SUCCESS) {
                            _zRtn = DecimalToString(__byReadBuffer, _iReturnlength, true);
                            if (_zRtn == "9000") {
                                _cmdStr = "FFB000" + FillZero(Convert.ToDouble(_b), 2) + "10";
                                __bytCommand = StringToBytArray(_cmdStr);
                                _lLen = _cmdStr.Length / 2;
                                _iReturnlength = 255;
                                __lResult = SCardTransmit(__hCard, 0, __bytCommand, _lLen, 0, __byReadBuffer, ref _iReturnlength);
                                if (__lResult == SCARD_S_SUCCESS) {
                                    _zRtn = DecimalToString(__byReadBuffer, _iReturnlength, true);
                                    if (_zRtn.IndexOf("9000") >= 0) {
                                        if (_zRtn.Contains("E7B584") || _functionReturnValue.Contains("組"))
                                            _functionReturnValue += DecodingString(_zRtn.Replace("9000", "").Replace("00", ""));
                                        else
                                            _functionReturnValue += HexToAscii(_zRtn.Replace("9000", ""));
                                    }
                                }
                            }
                        }
                    }
                    else {
                        pErrMsg = _zRtn;
                    }
                }

                if (_functionReturnValue.Contains("~") || _functionReturnValue.Contains("\0"))
                    break;
            }
            return _functionReturnValue;
        }

        public string ReadCardNum(ref string pErrMsg) {
            string _functionReturnValue = "";

            pErrMsg = "";

            if (DetectCard(null, false, false) != SCARD_S_SUCCESS) {
                return _functionReturnValue;
            }

            _functionReturnValue = SendReadCardNum(sDEFAULT_KEY, "A", ref pErrMsg).Replace("~", "");

            if (string.IsNullOrEmpty(_functionReturnValue)) {
                _functionReturnValue = SendReadCardNum(sPUBLIC_KEY_B, "B", ref pErrMsg).Replace("~", "");
            }

            if (_functionReturnValue.IndexOf('\0') == 0)
                _functionReturnValue = "";

            _functionReturnValue = _functionReturnValue.Replace("\0", "");

            System.Diagnostics.Debug.WriteLine("====>AgentNo: " + _functionReturnValue);
            return _functionReturnValue;
        }

        private string SendReadCardNum(string pSecuKey, string pKeyAB, ref string pErrMsg) {
            string _b = "01";
            string _functionReturnValue = "";
            string _cmdStr = null;
            int _lLen = 0;
            int _iReturnlength = 0;
            string _zKeyAB = null;
            string _zRtn = null;

            pErrMsg = "";

            _zKeyAB = (pKeyAB.ToUpper() == "A" ? KEY_A_STR : KEY_B_STR);

            _cmdStr = ("FF820001" + FillZero(pSecuKey.Length / 2, 2) + pSecuKey.ToUpper().Trim());

            __bytCommand = StringToBytArray(_cmdStr);

            _lLen = _cmdStr.Length / 2;

            _iReturnlength = 255;

            __lResult = SCardTransmit(__hCard, 0, __bytCommand, _lLen, 0, __byReadBuffer, ref _iReturnlength);

            if (__lResult == SCARD_S_SUCCESS) {
                _zRtn = DecimalToString(__byReadBuffer, _iReturnlength, true);
                if (_zRtn == "9000") {
                    _cmdStr = "FF860000050100" +
                        (_b) + _zKeyAB + "01";

                    __bytCommand = StringToBytArray(_cmdStr);
                    _lLen = _cmdStr.Length / 2;
                    _iReturnlength = 255;
                    __lResult = SCardTransmit(__hCard, 0, __bytCommand, _lLen, 0, __byReadBuffer, ref _iReturnlength);
                    if (__lResult == SCARD_S_SUCCESS) {
                        _zRtn = DecimalToString(__byReadBuffer, _iReturnlength, true);
                        if (_zRtn == "9000") {
                            _cmdStr = "FFB000" + FillZero(Convert.ToDouble(_b), 2) + "10";
                            __bytCommand = StringToBytArray(_cmdStr);
                            _lLen = _cmdStr.Length / 2;
                            _iReturnlength = 255;
                            __lResult = SCardTransmit(__hCard, 0, __bytCommand, _lLen, 0, __byReadBuffer, ref _iReturnlength);
                            if (__lResult == SCARD_S_SUCCESS) {
                                _zRtn = DecimalToString(__byReadBuffer, _iReturnlength, true);
                                if (_zRtn.IndexOf("9000") >= 0) {
                                    if (_zRtn.Contains("E7B584") || _functionReturnValue.Contains("組"))
                                        _functionReturnValue += DecodingString(_zRtn.Replace("9000", "").Replace("00", ""));
                                    else
                                        _functionReturnValue += HexToAscii(_zRtn.Replace("9000", ""));
                                }
                            }
                        }
                    }
                }
                else {
                    pErrMsg = _zRtn;
                }
            }

            return _functionReturnValue;
        }

        public int WriteName(string pEncodedName, int pLocation, ref string pErrMsg) {
            int _functionReturnValue = 0;
            string _cmdStr = null;
            int _lLen = 0;
            int _iReturnlength = 0;
            string _zRtn = null;
            int _rtn = -1;
            int _sRetry = 0;
            string _sDefCardKey = null;
            string _sName = null;

            pErrMsg = "";
            _sRetry = 0;

            if (__isInit == false) {
                int _detectRslt = DetectCard(null, false, false);
                if (_detectRslt != SCARD_S_SUCCESS) {
                    pErrMsg = _detectRslt.ToString();
                    return _functionReturnValue;
                }
            }

            _sDefCardKey = "A";

            string _encodedName2 = "";

            if (pEncodedName.Length > 32)
                _encodedName2 = pEncodedName.Substring(32, System.Math.Min(pEncodedName.Length - 32, 32));

            List<string> _blockLst = NameBlockList;

            if (_blockLst.Count() <= pLocation) {
                return _rtn;
            }

            if (DetectCard(null, false, false) == SCARD_S_SUCCESS) {
                _cmdStr = "FF820001" + FillZero(sDEFAULT_KEY.Length / 2, 2) + sDEFAULT_KEY.ToUpper().Trim();

                __bytCommand = StringToBytArray(_cmdStr);
                _lLen = _cmdStr.Length / 2;
                _iReturnlength = 255;

                __lResult = SCardTransmit(__hCard, 0, __bytCommand, _lLen, 0, __byReadBuffer, ref _iReturnlength);
                if (__lResult == SCARD_S_SUCCESS) {
                    _zRtn = DecimalToString(__byReadBuffer, _iReturnlength, true);
                    if (_zRtn == "9000") {
                        RetryWrite:
                        _cmdStr = "FF860000050100" + _blockLst[pLocation] + (_sDefCardKey == "A" ? KEY_A_STR : KEY_B_STR) + "01";

                        __bytCommand = StringToBytArray(_cmdStr);
                        _lLen = _cmdStr.Length / 2;
                        _iReturnlength = 255;
                        __lResult = SCardTransmit(__hCard, 0, __bytCommand, _lLen, 0, __byReadBuffer, ref _iReturnlength);
                        if (__lResult == SCARD_S_SUCCESS) {
                            _zRtn = DecimalToString(__byReadBuffer, _iReturnlength, true);

                            if (_zRtn == "6982" & _sRetry == 0) {
                                _sRetry = _sRetry + 1;
                                _sDefCardKey = "B";
                                goto RetryWrite;
                            }

                            if (_zRtn.IndexOf("9000") >= 0) {
                                // Card No in Block #5
                                _sName = pEncodedName.Substring(0, System.Math.Min(pEncodedName.Length, 32));
                                _cmdStr = "FFD600" + _blockLst[pLocation] + "10" + _sName;
                                if (WriteBlk(_cmdStr) == true) {
                                    _rtn = 0;
                                }
                            }
                        }
                    }
                    else {
                        pErrMsg = _zRtn;
                    }
                }
            }
            _functionReturnValue = _rtn;

            if (_rtn == SCARD_S_SUCCESS) {
                if (!string.IsNullOrEmpty(_encodedName2)) {
                    WriteName(_encodedName2, pLocation + 1, ref pErrMsg); //Need to clear block even if length < 16
                }
            }

            return _functionReturnValue;
        }

        public string ReadName(ref string pErrMsg) {
            string _functionReturnValue = "";

            if (DetectCard(null, false, false) != SCARD_S_SUCCESS) {
                return _functionReturnValue;
            }

            _functionReturnValue = SendReadName(sDEFAULT_KEY, "A", ref pErrMsg).Replace("~", "");

            if (string.IsNullOrEmpty(_functionReturnValue)) {
                _functionReturnValue = SendReadName(sPUBLIC_KEY_B, "B", ref pErrMsg).Replace("~", "");
            }

            if (_functionReturnValue.IndexOf('\0') == 0)
                _functionReturnValue = "";

            _functionReturnValue = _functionReturnValue.Replace("\0", "");

            return _functionReturnValue;
        }

        public string SendReadName(string pSecuKey, string pKeyAB, ref string pErrMsg) {
            string _functionReturnValue = "";

            pErrMsg = "";

            List<string> _blockLst = NameBlockList;
            foreach (string pBlock in _blockLst) {
                string _cmdStr = "";

                int _lLen = 0;
                int _iReturnlength = 0;
                string _zKeyAB = null;
                string _zRtn = null;

                _zKeyAB = (pKeyAB.ToUpper() == "A" ? KEY_A_STR : KEY_B_STR);

                _cmdStr = "FF820001" + FillZero(Convert.ToInt32(pSecuKey.Length / 2), 2) + (pSecuKey.ToUpper().Trim());

                __bytCommand = StringToBytArray(_cmdStr);

                _lLen = _cmdStr.Length / 2;
                _iReturnlength = 255;

                __lResult = SCardTransmit(__hCard, 0, __bytCommand, _lLen, 0, __byReadBuffer, ref _iReturnlength);

                if (__lResult == SCARD_S_SUCCESS) {
                    _zRtn = DecimalToString(__byReadBuffer, _iReturnlength, true);
                    if (_zRtn == "9000") {
                        _cmdStr = ("FF860000050100" + pBlock + _zKeyAB + "01");
                        __bytCommand = StringToBytArray(_cmdStr);
                        _lLen = _cmdStr.Length / 2;
                        _iReturnlength = 255;
                        __lResult = SCardTransmit(__hCard, 0, __bytCommand, _lLen, 0, __byReadBuffer, ref _iReturnlength);
                        if (__lResult == SCARD_S_SUCCESS) {
                            _zRtn = DecimalToString(__byReadBuffer, _iReturnlength, true);
                            if (_zRtn == "9000") {
                                //Select Block    e.g. FFB0000710 Block #7
                                _cmdStr = "FFB000" + pBlock + "10";
                                __bytCommand = StringToBytArray(_cmdStr);
                                _lLen = _cmdStr.Length / 2;
                                _iReturnlength = 255;
                                __lResult = SCardTransmit(__hCard, 0, __bytCommand, _lLen, 0, __byReadBuffer, ref _iReturnlength);
                                if (__lResult == SCARD_S_SUCCESS) {
                                    _zRtn = DecimalToString(__byReadBuffer, _iReturnlength, true);
                                    if (_zRtn.IndexOf("9000") >= 0) {
                                        _functionReturnValue += DecodingString(_zRtn.Replace("9000", "").Replace("00", ""));
                                        System.Diagnostics.Debug.WriteLine("====>ReadName: " + _functionReturnValue);
                                    }
                                }
                            }
                        }
                    }
                    else {
                        pErrMsg = _zRtn;
                    }
                }
                if (_functionReturnValue.Contains("~") || _functionReturnValue.Contains("\0"))
                    break;
            }

            return _functionReturnValue;
        }

        private string HexToAscii(string hextext) {
            int _y = 0;
            string _num = "";
            string _value = "";

            for (_y = 0; _y <= hextext.Length - 2; _y++) {
                _num = hextext.Substring(_y, 2);
                _value = _value + (char)Convert.ToInt32(_num, 16);//Convert.ToChar(Int32.Parse("&h" + Num));
                _y = _y + 1;
            }
            return _value.ToString();
        }

        public string EncodingString(string pData) {
            byte[] _b = null;
            _b = System.Text.Encoding.UTF8.GetBytes(pData);
            return ByteToHexString(_b);
        }

        private string ByteToHexString(byte[] pData) {
            string _sStr = null;
            short _i = 0;
            _sStr = "";
            for (_i = 0; _i < pData.Length; _i++) {
                _sStr = _sStr + Convert.ToString(pData[_i].ToString("X"));
            }
            return _sStr;
        }

        //public string FState = "";
        //public string TState = "";
        protected bool CheckNewCardDetection(object Reader) {
            uint _num = ((string)Reader == CardReaderName) ? (uint)0 : ((string)Reader == StaffCardReaderName) ? (uint)1 : (uint)0;

            if (__bFirstLoop) {
                ReaderState[_num].m_dwCurrentState = (UInt32)CARD_STATE.UNAWARE;
                ReaderState[_num].m_szReader = (string)Reader;
            }

            UInt32 _eventState;
            UInt32 _currentState = ReaderState[_num].m_dwCurrentState;
            //FState = _currentState.ToString();
            bool _isCardStatusChanged = false;
            // Card detection loop
            if (SCardGetStatusChange((uint)__hContext, WAIT_TIME
                , ReaderState, nbREADERS) == 0) {
                _eventState = ReaderState[_num].m_dwEventState;
                _currentState = ReaderState[_num].m_dwCurrentState;

                // Check state
                if (((_eventState & (uint)CARD_STATE.CHANGED) == (uint)CARD_STATE.CHANGED) && !__bFirstLoop) {
                    // State has changed
                    if ((_eventState & (uint)CARD_STATE.EMPTY) == (uint)CARD_STATE.EMPTY) {
                        // There is no card, card has been removed -> Fire CardRemoved event
                        _isCardStatusChanged = true;
                        System.Diagnostics.Debug.WriteLine("####Card Status Change--Remove" + "(" + DateTime.UtcNow.AddHours(8).ToLongTimeString() + ")");
                        //CardRemoved();
                    }

                    if (((_eventState & (uint)CARD_STATE.PRESENT) == (uint)CARD_STATE.PRESENT) &&
                        ((_eventState & (uint)CARD_STATE.PRESENT) != (_currentState & (uint)CARD_STATE.PRESENT))) {
                        // There is a card in the reader -> Fire CardInserted event
                        _isCardStatusChanged = true;
                        System.Diagnostics.Debug.WriteLine("####Card Status Change--Insert" + "(" + DateTime.UtcNow.AddHours(8).ToLongTimeString() + ")");
                        //CardInserted();
                    }

                    if ((_eventState & (uint)CARD_STATE.ATRMATCH) == (uint)CARD_STATE.ATRMATCH) {
                        // There is a card in the reader and it matches the ATR we were expecting-> Fire CardInserted event
                        _isCardStatusChanged = true;
                        System.Diagnostics.Debug.WriteLine("####Card Status Change--Insert#2" + "(" + DateTime.UtcNow.AddHours(8).ToLongTimeString() + ")");
                        //CardInserted();
                    }
                }

                // The current stateis now the event state
                ReaderState[_num].m_dwCurrentState = _eventState;

                //TState = _eventState.ToString();
                if (__bFirstLoop) {
                    //First Time Insert
                    _isCardStatusChanged = true;
                    System.Diagnostics.Debug.WriteLine("####Card Status Change--Insert" + "(" + DateTime.UtcNow.AddHours(8).ToLongTimeString() + ")");
                }

                __bFirstLoop = false;
            }

            return _isCardStatusChanged;
        }

        public int InitReaderName() {
            int _functionReturnValue = 0;
            if (CardReaderName == "") {
                if (InitDevice(Convert.ToString(0)) == false) {
                    return _functionReturnValue;
                }
            }
            return _functionReturnValue;
        }

        public void SetStaffCardReaderName() {
            int _lActiveProtocol = 0;
            foreach (var _cardReaderName in CardReaderNameList) {
                __lResult = SCardEstablishContext((uint)SCARD_SCOPE_USER, 0, 0, ref __hContext);
                if (__lResult == SCARD_S_SUCCESS) {
                    __lProtocol = SCARD_PROTOCOL_T0 | SCARD_PROTOCOL_T1;

                    __lMode = SCARD_SHARE_SHARED;
                    __lResult = SCardConnect(__hContext, _cardReaderName, __lMode, __lProtocol, ref __hCard, ref _lActiveProtocol);

                    if (__lResult == SCARD_S_SUCCESS) {
                        StaffCardReaderName = _cardReaderName;
                        break;
                    }
                    else {
                        CardReaderName = _cardReaderName;
                    }
                }
                else {
                    //card reader no found
                }
            }
        }

        public bool SetDefaultStaffCardReader(ref string pStaffCardReaderName, ref string pAgentCardRederName) {
            try {
                __lResult = SCardEstablishContext((UInt32)SCARD_SCOPE_USER, 0, 0, ref __hContext);
                if (__lResult != SCARD_S_SUCCESS) {
                    return false;
                }
                __nReaderCount = 255;

                __lResult = SCardListReaders(__hContext, __mszGroups, __mszReaders, ref __nReaderCount);

                __nameList = System.Text.Encoding.UTF8.GetString(__mszReaders, 0, __mszReaders.Length).Split((char)0);

                if (__nameList.Count() > 0)
                    __nameList = __nameList.ToList().Where(w => w.Contains(DEFAULT_READER_NAME)).ToArray();

                if (CardReaderNameList == null || CardReaderNameList != __nameList) {
                    CardReaderNameList = __nameList.Where(w => !string.IsNullOrEmpty(w)).ToArray();
                    __nReaderCount = Convert.ToUInt32(CardReaderNameList.Count());
                }

                foreach (string _r in __nameList) {
                    __lResult = SCardFreeMemory(__hContext, _r);
                }

                if (__nReaderCount == 1) {
                    CardReaderName = __nameList[Convert.ToInt32("0")];

                    if (String.IsNullOrEmpty(StaffCardReaderName))
                        StaffCardReaderName = CardReaderName;

                    __sDeviceNo = "0";

                    return true;
                }
                else if (__nReaderCount > 1) {
                    bool _isStaffCardReaderSet = false;
                    foreach (string _name in CardReaderNameList.ToList()) {
                        string _errMsg = "";
                        string _encryptData = ReadStaffCard(CardReader.ENUM_CODE_TYPE.USER_ID, _name, ref _errMsg, true);
                        if (!string.IsNullOrEmpty(_encryptData)) {
                            if (!_isStaffCardReaderSet) {
                                // Get the Answer to Rest
                                byte[] pbAttr = new byte[255];
                                IntPtr pcbAttrLen = new IntPtr(pbAttr.Length);
                                Int32 ret;
                                ret = SCardGetAttrib(__hCard, SCARD_ATTR_ATR_STRING, pbAttr, ref pcbAttrLen);
                                string _id = ByteArrayToString(ref pbAttr);

                                StaffCardReaderName = _name;
                                //Registry.SetValue(ConstantString.REGPATH, "StaffReader", _name);
                                pStaffCardReaderName = _name;
                                _isStaffCardReaderSet = true;
                                break;
                            }
                        }
                    }

                    if (_isStaffCardReaderSet) {
                        CardReaderName = __nameList.ToList().Where(w => w != StaffCardReaderName).FirstOrDefault() ?? "";
                        //Registry.SetValue(ConstantString.REGPATH, "AgentReader", CardReaderName);
                        pAgentCardRederName = CardReaderName;
                        __sDeviceNo = "0";
                        return true;
                    }
                    else
                        return false;
                }
                else {
                    return false;
                }
            }
            catch (Exception) {
                return false;
            }
        }

        public List<string> GetCardReaderList() {
            List<string> _cardList = new List<string>();
            try {
                __lResult = SCardEstablishContext((UInt32)SCARD_SCOPE_USER, 0, 0, ref __hContext);
                if (__lResult != SCARD_S_SUCCESS) {
                    return _cardList;
                }
                __nReaderCount = 255;

                __lResult = SCardListReaders(__hContext, __mszGroups, __mszReaders, ref __nReaderCount);

                __nameList = System.Text.Encoding.UTF8.GetString(__mszReaders, 0, __mszReaders.Length).Split((char)0);

                if (__nameList.Count() > 0)
                    __nameList = __nameList.ToList().Where(w => w.Contains(DEFAULT_READER_NAME)).ToArray();

                if (CardReaderNameList == null || CardReaderNameList != __nameList) {
                    CardReaderNameList = __nameList.Where(w => !string.IsNullOrEmpty(w)).ToArray();
                    _cardList = CardReaderNameList.ToList();

                    __nReaderCount = Convert.ToUInt32(CardReaderNameList.Count());
                }
            }
            catch (Exception) {
                return _cardList;
            }

            return _cardList;
        }

        public string DetectReaderName = "";
        private const int CONST__NUMBER_OF_CARD_READER = 2;
        private static bool[] CardExist = new bool[] { false, false };

        public int DetectCard(string pReaderName, bool pIsOnChangeOnly, bool pIsStaff) {
            string _readerName = "";
            int _lActiveProtocol = 0;

            if (string.IsNullOrEmpty(pReaderName))
                _readerName = (pIsStaff) ? StaffCardReaderName : CardReaderName;
            else
                _readerName = pReaderName;

            DetectReaderName = _readerName + "(Suppose " + (pIsStaff ? "USER" : "AGENT") + ")";

            if (CardReaderName == "" && StaffCardReaderName == "") {
                if (InitDevice(Convert.ToString(0)) == false) {
                    return 0;
                }
            }

            __lResult = SCardEstablishContext((uint)SCARD_SCOPE_USER, 0, 0, ref __hContext);

            if (__lResult == SCARD_S_SUCCESS) {
                __lProtocol = SCARD_PROTOCOL_T0 | SCARD_PROTOCOL_T1;

                int _num = (pReaderName == CardReaderName) ? 0 : (pReaderName == StaffCardReaderName) ? 1 : 0;

                if (__sDeviceNo == "1") {
                    __lMode = SCARD_SHARE_DIRECT;
                    __lResult = SCardConnect(__hContext, _readerName, __lMode, 0, ref __hCard, ref _lActiveProtocol);
                }
                else {
                    __lMode = SCARD_SHARE_SHARED;
                    __lResult = SCardConnect(__hContext, _readerName, __lMode, __lProtocol, ref __hCard, ref _lActiveProtocol);
                }

                bool _previousCardExist = CardExist[_num];
                bool _currentCardExits = __lResult == SCARD_S_SUCCESS;
                CardExist[_num] = __lResult == SCARD_S_SUCCESS;

                bool _isNewCard = _previousCardExist != _currentCardExits;//CheckNewCardDetection(_readerName);

                if (__lResult != SCARD_S_SUCCESS) {
                    __connActive = false;
                }
                else {
                    __connActive = true;

                    if (pIsOnChangeOnly) {
                        //FState = "_";
                        //TState = "_";
                        if (!_isNewCard) {
                            __lResult = SCARD_S_SUCCESS_AND_NOT_NEWLY_INSERT;
                            __connActive = false;
                        }
                    }
                }
            }
            else {
                __connActive = false;
            }

            return __lResult;
        }

        public string GetUID() {
            string _functionReturnValue = null;
            int _leng = 0;
            string _zTmp = null;

            _functionReturnValue = "";
            __bytCommand[0] = 0xff;
            __bytCommand[1] = 0xca;
            __bytCommand[2] = 0x0;
            __bytCommand[3] = 0x0;
            __bytCommand[4] = 0x0;
            _leng = 255;
            _zTmp = DecimalToString(__bytCommand, 5, false);
            __lResult = SCardTransmit(__hCard, 0, __bytCommand, 5, 0, __byReadBuffer, ref _leng);

            if (__lResult != SCARD_S_SUCCESS) {
                _functionReturnValue = "";
            }
            else {
                _zTmp = DecimalToString(__byReadBuffer, _leng, true);
                if (_zTmp.IndexOf("9000") >= 0) {
                    _functionReturnValue = _zTmp.Replace("9000", "");
                }
            }
            return _functionReturnValue;
        }

        public bool IsUOCard() {
            bool _functionReturnValue = false;
            // Write binary command
            string _cmdStr = null;
            int _lLen = 0;
            int _iReturnlength = 0;
            string _zRtn = null;
            string _sSecuKeyA = null;

            _functionReturnValue = false;

            if (DetectCard(null, false, false) != SCARD_S_SUCCESS) {
                return _functionReturnValue;
            }

            _sSecuKeyA = sPUBLIC_KEY_A;
            _cmdStr = "FF820060" + FillZero(_sSecuKeyA.Length / 2, 2) + _sSecuKeyA.ToUpper().Trim();
            __bytCommand = StringToBytArray(_cmdStr);
            _lLen = _cmdStr.Length / 2;
            _iReturnlength = 255;

            __lResult = SCardTransmit(__hCard, 0, __bytCommand, _lLen, 0, __byReadBuffer, ref _iReturnlength);
            if (__lResult == SCARD_S_SUCCESS) {
                _zRtn = DecimalToString(__byReadBuffer, _iReturnlength, true);
                if (_zRtn == "9000") {
                    //Select Sector    e.g. FF860000050100016101
                    _cmdStr = "FF860000050100006001";
                    __bytCommand = StringToBytArray(_cmdStr);
                    _lLen = _cmdStr.Length / 2;
                    _iReturnlength = 255;
                    __lResult = SCardTransmit(__hCard, 0, __bytCommand, _lLen, 0, __byReadBuffer, ref _iReturnlength);
                    if (__lResult == SCARD_S_SUCCESS) {
                        _zRtn = DecimalToString(__byReadBuffer, _iReturnlength, true);
                        if (_zRtn == "9000") {
                            _cmdStr = "FF860000050100006101";
                            __bytCommand = StringToBytArray(_cmdStr);
                            _lLen = _cmdStr.Length / 2;
                            _iReturnlength = 255;
                            __lResult = SCardTransmit(__hCard, 0, __bytCommand, _lLen, 0, __byReadBuffer, ref _iReturnlength);
                            if (__lResult == SCARD_S_SUCCESS) {
                                _zRtn = DecimalToString(__byReadBuffer, _iReturnlength, true);
                                if (_zRtn == "9000") {
                                    _cmdStr = "FFB0000600";
                                    __bytCommand = StringToBytArray(_cmdStr);
                                    _lLen = _cmdStr.Length / 2;
                                    _iReturnlength = 255;
                                    __lResult = SCardTransmit(__hCard, 0, __bytCommand, _lLen, 0, __byReadBuffer, ref _iReturnlength);
                                    if (__lResult == SCARD_S_SUCCESS) {
                                        _zRtn = DecimalToString(__byReadBuffer, _iReturnlength, true);
                                        if (_zRtn != "526F6C6C657853797374656D4E756C6C9000") {
                                            _functionReturnValue = true;
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
            return _functionReturnValue;
        }

        public string FillRSTR(string pNum, short pLength, char pStr) {
            int _num = 0;

            if (int.TryParse(pNum, out _num)) {
                pNum = Convert.ToDouble(pNum).ToString().TrimEnd().TrimStart();
            }
            else {
                pNum = pNum.TrimEnd().TrimStart();
            }

            string _str = (pNum + (new string(pStr, pLength + 1))).Substring(0, pLength);

            return _str;
        }

        private bool WriteBlk(string pCmdStr) {
            bool _functionReturnValue = false;
            int _slLen = 0;
            int _siReturnlength = 0;
            string _sRtn = null;
            int _sResult = 0;
            string _sCmdStr = null;

            __bytCommand = StringToBytArray(pCmdStr);

            _slLen = pCmdStr.Length / 2;
            _siReturnlength = 255;

            _sResult = SCardTransmit(__hCard, 0, __bytCommand, _slLen, 0, __byReadBuffer, ref _siReturnlength);

            if (_sResult == SCARD_S_SUCCESS) {
                _sRtn = DecimalToString(__byReadBuffer, _siReturnlength, true);
                if (_sRtn == "9000") {
                    // Write Success
                    _sCmdStr = "FFB000" + pCmdStr.Substring(6, 2) + "00";
                    __bytCommand = StringToBytArray(_sCmdStr);
                    _slLen = _sCmdStr.Length / 2;
                    _siReturnlength = 255;
                    _sResult = SCardTransmit(__hCard, 0, __bytCommand, _slLen, 0, __byReadBuffer, ref _siReturnlength);
                    if (_sResult == SCARD_S_SUCCESS) {
                        _sRtn = DecimalToString(__byReadBuffer, _siReturnlength, true);
                        if (_sRtn.IndexOf("9000") >= 0) {
                            _functionReturnValue = true;
                        }
                    }
                }
            }
            return _functionReturnValue;
        }

        private string AsciiToHex(string EvalString) {
            int _intStrLen = 0;
            short _intLoop = 0;
            string _strHex = null;

            _strHex = "";
            EvalString = EvalString.Trim();
            _intStrLen = EvalString.Length;

            for (_intLoop = 0; _intLoop < _intStrLen; _intLoop++) {
                _strHex = _strHex + ((int)(EvalString.Substring(_intLoop, 1).ToCharArray()[0])).ToString("X");
            }

            return _strHex;
        }

        private string FillZero(object pNum, short pLength) {
            double _myNum = 0;

            if (Double.TryParse(pNum is string ? pNum.ToString() : "", out _myNum)) {
                pNum = (Double.Parse(pNum.ToString(), System.Globalization.NumberStyles.Any)).ToString().TrimEnd().TrimStart();
            }
            else {
                pNum = pNum.ToString().TrimEnd().TrimStart();
            }
            return pNum.ToString().PadLeft(pLength, '0');
        }

        private string DecimalToString(byte[] pByReadBuffer, int pLeng, bool pSpace) {
            int _i = 0;
            short _iTemp = 0;
            string _szTemp = "";

            while (_i < pLeng) {
                _iTemp = pByReadBuffer[_i];
                if ((_iTemp < 16)) {
                    _szTemp = _szTemp + "0";
                }
                _szTemp = _szTemp + _iTemp.ToString("X");
                _i = _i + 1;
            }
            return _szTemp;
        }

        private string DecodingString(string pData) {
            byte[] _b = null;
            _b = HexToByteArray(ref pData);
            return ByteArrayToString(ref _b);
        }

        private string ByteArrayToString(ref byte[] pBytArray) {
            string _sAns = null;
            int _iPos = -1;

            _sAns = System.Text.Encoding.UTF8.GetString(pBytArray, 0, pBytArray.Length);

            _iPos = _sAns.IndexOf((char)0);

            if (_iPos > 0)
                _sAns = _sAns.Substring(0, _iPos);

            return _sAns;
        }

        private byte[] HexToByteArray(ref string pStr) {
            short _i = 0;
            int _s = 0;

            _s = 0;

            Array.Clear(__sTmp, 0, __sTmp.Length);

            for (_i = 1; _i <= pStr.Length; _i += 2) {
                __sTmp[_s] = Convert.ToByte(HexToDecimal(pStr.Substring(_i - 1, 2)));
                _s = _s + 1;
            }

            return __sTmp;
        }

        private int HexToDecimal(string pHexVal) {
            int _decValue = int.Parse(pHexVal, System.Globalization.NumberStyles.HexNumber);
            return _decValue;
        }

        private byte[] StringToBytArray(string pCommandRenamed) {
            byte[] _functionReturnValue = null;
            int _iLen = 0;
            string _szTemp = null;

            short _iLower = 0;
            short _iUpper = 0;

            _functionReturnValue = null;
            _szTemp = pCommandRenamed.ToUpper();
            _iLen = _szTemp.Length;

            if (_iLen % 2 != 0 | _iLen == 0) {
                return _functionReturnValue;
            }

            int _i = 0;
            int _count = 0;

            _count = 0;

            while (_i < _iLen) {
                _iLower = -1;
                _iUpper = -1;

                if (!short.TryParse(_szTemp.Substring(_i, 1), out _iUpper)) {
                    if (_szTemp.Substring(_i, 1).ToCharArray().Length > 0)
                        _iUpper = Convert.ToInt16((_szTemp.Substring(_i, 1).ToCharArray()[0]) - 55);
                    if (_iUpper >= 16) {
                        return _functionReturnValue;
                    }
                }

                if (!short.TryParse(_szTemp.Substring(_i + 1, 1), out _iLower)) {
                    if (_szTemp.Substring(_i + 1, 1).ToCharArray().Length > 0)
                        _iLower = Convert.ToInt16(_szTemp.Substring(_i + 1, 1).ToCharArray()[0] - 55);
                    if (_iLower >= 16) {
                        return _functionReturnValue;
                    }
                }

                _i = _i + 2;
                __btArrTemp[_count] = Convert.ToByte(_iUpper * (short)16 + _iLower);
                _count = _count + 1;
            }

            _functionReturnValue = __btArrTemp;
            return _functionReturnValue;
        }

        [DllImport("WinScard.dll")]
        public static extern int SCardFreeMemory(IntPtr hContext, string cResourceToFree);

        [DllImport("WinScard.dll")]
        public static extern int SCardReleaseContext(IntPtr phContext);

        [DllImport("WinScard.dll", CharSet = CharSet.Ansi, SetLastError = true, ExactSpelling = true)]
        public static extern int SCardEstablishContext(uint dwScope, int pvReserved1, int pvReserved2, ref IntPtr phContext);

        [DllImport("WinScard.dll", EntryPoint = "SCardListReadersA", CharSet = CharSet.Ansi)]
        public static extern int SCardListReaders(
          IntPtr hContext,
          byte[] mszGroups,
          byte[] mszReaders,
          ref UInt32 pcchReaders
          );

        [DllImport("WinScard.dll", CharSet = CharSet.Ansi, SetLastError = true, ExactSpelling = true)]
        //SCardTransmit
        public static extern int SCardTransmit(int hCard, int pioSendRequest, byte[] sendbuff, int SendBuffLen, int pioRecvRequest, byte[] RecvBuff, ref int RecvBuffLen);

        [DllImport("WinScard.dll")]
        public static extern int SCardConnect(IntPtr hContext, string szReaderName, int dwShareMode, int dwPrefProtocol, ref int phCard, ref int ActiveProtocol);

        [DllImport("WinScard.dll")]
        public static extern int SCardDisconnect(int hCard, int Disposition);

        [DllImport("WinScard.dll")]
        public static extern int SCardControl(IntPtr hCard, uint dwControlCode, byte[] SendBuff, int SendBuffLen, byte[] RecvBuff, int RecvBuffLen, ref int pcbBytesReturned);

        [DllImport("WinScard.dll", SetLastError = true)]
        internal static extern int SCardGetStatusChange(UInt32 hContext,
            UInt32 dwTimeout,
            [In, Out] SCard_ReaderState[] rgReaderStates,
            UInt32 cReaders);

        /// <summary>
        /// Native SCardReleaseContext function from winscard.dll
        /// </summary>
        /// <param name="hContext"></param>
        /// <returns></returns>
        [DllImport("WinScard.dll", SetLastError = true)]
        internal static extern int SCardReleaseContext(UInt32 hContext);

        [DllImport("winscard.dll", SetLastError = true)]
        private static extern Int32 SCardGetAttrib(
           int hCard,            // Reference value returned from SCardConnect
           UInt32 dwAttrId,         // Identifier for the attribute to get
           byte[] pbAttr,           // Pointer to a buffer that receives the attribute
           ref IntPtr pcbAttrLen    // Length of pbAttr in bytes
        );

        [DllImport("WINSCARD.DLL", EntryPoint = "SCardGetStatusChange", CharSet = CharSet.Unicode,
            SetLastError = true)]
        static internal extern uint GetStatusChange([In(), Out()] SmartcardContextSafeHandle context,
            [In(), Out()] int timeout, [In(), Out()] ReaderState[] states, [In(), Out()] int count);
    }
}