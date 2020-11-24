using GalaSoft.MvvmLight.Command;
using RollsMary.Base.BaseService;
using RollsMary.Base.Model;
using RollsMary.Base.Model.Messages;
using RollsMary.Base.View.Popup;
using RollsMary.Helpers.SerialPort;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Helper.Converters;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Input;

namespace RollsMary.Base.ViewModel.UserControls {

    public class UcAgentReferrerViewModel : ViewModelBase, IShortItem {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcAgentReferrerViewModel>(TypeKey);
        }

        public Service.BaseRepository __repository = new Service.BaseRepository();

        //Sepecial Setting for load agent use async
        public bool IsUseAsync = false;

        private bool __ChangeCardCodeOnly = true;

        //private string __ParentFunctionCd;

        //public UcAgentReferrerViewModel() {
        //    //默认每次输入agent都检查Ramark
        //    //IsShowAgentRemark = true;
        //    //IsReadOnly = false; useless because of wIsEnabled
        //}

        //public UcAgentReferrerViewModel(string pParentFunctionCd) {
        //    __ParentFunctionCd = pParentFunctionCd;
        //    //默认每次输入agent都检查Ramark
        //    IsShowAgentRemark = true;
        //}

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = "UCAGENTREFERRER";
            ModuleTitle = "UcAgentReferrer";
        }

        //private bool _IsShowAgentRemark;
        //public bool IsShowAgentRemark {
        //    get { return _IsShowAgentRemark; }
        //    set { Set(() => IsShowAgentRemark, ref _IsShowAgentRemark, value); }
        //}


        //private GetAgentRemarkHisForAgentSummayResult[] _AgentRemarkList;
        //public GetAgentRemarkHisForAgentSummayResult[] AgentRemarkList {
        //    get { return _AgentRemarkList; }
        //    set {
        //        Set(() => AgentRemarkList, ref _AgentRemarkList, value);

        //        //Case when Reset 
        //        //if (AgentData == null) {
        //        //    _AgentRemarkList = null;
        //        //}

        //        if (AgentRemarkList == null) {
        //            AgentRemarkCnt = 0;
        //        } else {
        //            AgentRemarkCnt = AgentRemarkList.Where(q => q.wImportance >= 5).Count();
        //        }
        //    }
        //}

        public string AgentCodeResult {
            get {
                return string.Empty;
            }
        }

        private ICommand _GetReferrerCommand;
        public ICommand GetReferrerCommand {
            get {
                if (_GetReferrerCommand == null) {
                    _GetReferrerCommand = new RelayCommand<object>((param) => OnGetReferrerCommand((param as string)));
                }
                return _GetReferrerCommand;
            }
        }

        public void OnGetReferrerCommand(string pInputReferrerNo) {
            __ChangeCardCodeOnly = false;

            /*
			 pInputAgentCode = null          mean LostFocus
			 pInputAgentCode have value      mean Enter
			 */
            pInputReferrerNo = pInputReferrerNo ?? wReferrerNo;
            bool cardCodeRead = false;
            if (!string.IsNullOrEmpty(pInputReferrerNo)) {
                //if (!string.IsNullOrEmpty(wAgentCode_DisPlay)) {
                //    if (pInputReferrerNo.StartsWith(wAgentCode_DisPlay) && isUseCardCode && pInputReferrerNo.Length > 1) {
                //        cardCodeRead = GetCardCodeWithSameAgent(pInputReferrerNo);
                //        RaisePropertyChanged("wRealCardCode");
                //        __ChangeCardCodeOnly = true;
                //        if (cardCodeRead)
                //            MoveNext();
                //    }
                //}

                //Check if no change but lostfocus again.
                if (!cardCodeRead) {
                    if (pInputReferrerNo != wAgentCode_DisPlay) {

                        //_isVisCNameV2 = Visibility.Visible;
                        //_isVisNickNameV2 = Visibility.Visible;

                        wReferrerNo = pInputReferrerNo.ToUpper();
                        GetCardCode();
                        wReferrerProfileRID = 0;
                        //GetAgentInfo();
                        MoveNext();
                    }
                }
            } else {
                ReferrerData = null;
            }
        }

        //private ICommand _ShowAgentRemarkCommand;
        //public ICommand ShowAgentRemarkCommand {
        //    get {
        //        if (_ShowAgentRemarkCommand == null) {
        //            _ShowAgentRemarkCommand = new RelayCommand(() => OnShowAgentRemarkCommand());
        //        }
        //        return _ShowAgentRemarkCommand;
        //    }
        //}

        //public RelayCommand SearchAgentSummaryCommand { get; set; }

        //private RelayCommand __remoteMachineInputCommand = null;
        //public RelayCommand RemoteMachineInputCommand { get { return __remoteMachineInputCommand ?? new RelayCommand(OnRemoteMachineInputCommand); } }

        //private void OnShowAgentRemarkCommand() {
        //    if (AgentData != null) {
        //        CreatePopup(typeof(PopupRemarkView), string.Empty, new ModelBase() { bData = new AgentRemarkPopupMessage() { AgentRemarkHisLst = AgentRemarkList.ToList(), AgentLabelList = AgentLabelList }, bAgentCodeIn = AgentData.wAgentCodeIn });
        //    }
        //}

        #region Function
        public void GetCardCode() {
            __ChangeCardCodeOnly = false;
            wCardCode = "";
            if (isUseCardCode) {
                char[] _agentCodeAry = wReferrerNo.ToCharArray();
                if (wReferrerNo.Length > 1) {
                    int digitPlace = _agentCodeAry.Length - 1;
                    for (int i = _agentCodeAry.Length - 1; i >= 0; i--) {
                        if (char.IsDigit(_agentCodeAry[i])) {
                            digitPlace = i;
                            break;
                        }
                    }
                    if (digitPlace != _agentCodeAry.Length - 1 && digitPlace >= _agentCodeAry.Length - 4) {

                        wCardCode = wReferrerNo.Substring(digitPlace + 1);
                        wReferrerNo = wReferrerNo.Substring(0, digitPlace + 1);

                    }
                }
            }
        }

        public bool GetCardCodeWithSameAgent(string pInputAgentCode) {
            __ChangeCardCodeOnly = false;
            char[] _agentCodeAry = pInputAgentCode.ToCharArray();
            int digitPlace = _agentCodeAry.Length - 1;
            for (int i = _agentCodeAry.Length - 1; i >= 0; i--) {
                if (char.IsDigit(_agentCodeAry[i])) {
                    digitPlace = i;
                    break;
                }
            }
            string tmpAgentCode = pInputAgentCode.Substring(0, digitPlace + 1);
            if (wAgentCode_DisPlay == tmpAgentCode) {
                if (digitPlace != _agentCodeAry.Length - 1 && digitPlace >= _agentCodeAry.Length - 4) {
                    wCardCode = pInputAgentCode.Substring(digitPlace + 1);
                    wReferrerNo = tmpAgentCode;
                    return true;
                } else {
                    //isVisCardCode = Visibility.Collapsed;
                    //wCardCode = "";
                }
            }
            return false;
        }

        public void GetAgentInfo() {
            if (wReferrerProfileRID == 0 && string.IsNullOrEmpty(wReferrerNo)) {
                ReferrerData = null;
            } else {
                IsLoadingReferrerInfo = true;
                GetAgentReferrerByReferrerNoUCRt _rt = new GetAgentReferrerByReferrerNoUCRt() {
                    pReferrerNo = wReferrerNo ?? ""
                };
                GetAgentReferrerByReferrerNoUCRp _rtn = __repository.GetAgentReferrerByReferrerNoUC(_rt);
                if (_rtn.wResult != null) {
                    ReferrerData = _rtn.wResult;
                } else {
                    ReferrerData = null;
                    if (_rtn.msg != "OK") {
                        ShowMessage(DialogType.Error, _rtn.msg);
                    }
                }
                IsLoadingReferrerInfo = false;
            }
        }

        public async void GetAgentInfoAsync() {
            if (wReferrerProfileRID == 0 && string.IsNullOrEmpty(wReferrerNo)) {
                ReferrerData = null;
            } else {
                IsLoadingReferrerInfo = true;
                GetAgentReferrerByReferrerNoUCRt _rt = new GetAgentReferrerByReferrerNoUCRt() {
                    pReferrerNo = wReferrerNo ?? ""
                };
                GetAgentReferrerByReferrerNoUCRp _rtn = await __repository.GetAgentReferrerByReferrerNoUCAsync(_rt);
                if (_rtn.wResult != null) {
                    ReferrerData = _rtn.wResult;
                } else {
                    ReferrerData = null;
                    if (_rtn.msg != "OK") {
                        ShowMessage(DialogType.Error, _rtn.msg);
                    }
                }
                IsLoadingReferrerInfo = false;
            }
        }

        private void SetReferrer() {
            __ChangeCardCodeOnly = false;
            _isCallGetAgentInfo = false;

            if (ReferrerData == null) {
                wReferrerProfileRID = 0;
                wAgentCode_DisPlay =
                wReferrerNo =
                ReferrerName =
                NickName =
                null;

            } else {
                wReferrerNo = ReferrerData.ReferrerNo;
                ReferrerName = ReferrerData.ReferrerName;
                NickName = ReferrerData.NickName;

                wReferrerProfileRID = ReferrerData.RowID;

            }

            RaisePropertyChanged("wRealCardCode");
            RaisePropertyChanged(typeof(UcAgentReferrerViewModel).Name);

            __ChangeCardCodeOnly = true;
        }



        //private void ShowAgentRemark(string pAgentCodeIn) {
        //    var _taskLst = new List<Task>();
        //    //_taskLst.Add(Task.Factory.StartNew(() => LoadAgentFurtherInfo()));
        //    _taskLst.Add(Task.Factory.StartNew(() => LoadAgentRemark(pAgentCodeIn)));
        //    _taskLst.Add(Task.Factory.StartNew(() => LoadAgentLabel(pAgentCodeIn)));
        //    Console.WriteLine("Start Task");
        //    Task.WaitAll(_taskLst.ToArray());
        //    Console.WriteLine("End Task, check result");
        //    if (AgentRemarkList != null || AgentLabelList != null) {
        //        Console.WriteLine("Check Flag");
        //        if (IsShowAgentRemark) {
        //            Console.WriteLine("PopupRemarkView");
        //            CreatePopup(typeof(PopupRemarkView), string.Empty, new ModelBase() { bData = new AgentRemarkPopupMessage() { AgentRemarkHisLst = AgentRemarkList == null ? null : AgentRemarkList.ToList(), AgentLabelList = AgentLabelList }, bAgentCodeIn = pAgentCodeIn });
        //        }
        //    }
        //}

        //private void LoadAgentFurtherInfo(string pAgentCodeIn) {
        //    try {
        //        var rt = new GetAgentFurtherInfoByAgentCodeUCRt() {
        //            pAgentCodeIn = pAgentCodeIn,
        //            pCompNo = LoginInfo.wCompNo,
        //            pUserRid = LoginInfo.wUserRid,
        //            pIncludeTerminate = IncludeTerminate
        //        };
        //        var rp = __repository.GetAgentFurtherInfoByAgentCodeUC(rt);
        //        if (rp != null && SysInfo.IsOK(rp.msg)) {
        //            AgentFurtherData = rp.mAgentFurtherData;
        //            Console.WriteLine("LoadedAgentFurtherInfo");
        //            isVisbrdHighDeposit = string.IsNullOrWhiteSpace(AgentFurtherData.wHighDepositLvl) ? Visibility.Collapsed : Visibility.Visible; //(((AgentFurtherData.wStoreCashChip ?? 0) + (AgentFurtherData.wMthInterestAmt ?? 0)) >= 10000000) ? Visibility.Visible : Visibility.Collapsed;
        //            isVisbrdShare = (AgentFurtherData.wCapitalAmt > 0) ? Visibility.Visible : Visibility.Collapsed;
        //            isVisbrdShareInt = (AgentFurtherData.wMthInterestAmt > 0) ? Visibility.Visible : Visibility.Collapsed;
        //            wAgentHighDepositLvl = AgentFurtherData.wHighDepositLvl;   //2019-11-05,OP#35030, 大額，高額，巨額 Label

        //        } else {
        //            AgentFurtherData = null;
        //            isVisbrdHighDeposit = Visibility.Collapsed;
        //            isVisbrdShare = Visibility.Collapsed;
        //            isVisbrdShareInt = Visibility.Collapsed;
        //            wAgentHighDepositLvl = "";
        //        }

        //    } catch (Exception _ex) {
        //        ShowMessage(DialogType.Error, _ex.Message);
        //    }

        //}

        //private void LoadAgentRemark(string pAgentCodeIn) {
        //    try {
        //        var rt = new GetAgentRemarkHistoryRt() {
        //            pAgentCodeIn = pAgentCodeIn,
        //            pCompNo = LoginInfo.wCompNo,
        //            pUserRid = LoginInfo.wUserRid,
        //            pForFunc = GetRemarkFunctionCode(__ParentFunctionCd)
        //        };
        //        var rp = __repository.GetAgentRemarkHistoryList(rt);
        //        if (rp != null && SysInfo.IsOK(rp.msg) && rp.mLst != null) {
        //            AgentRemarkList = rp.mLst.ToArray();
        //            Console.WriteLine("LoadedAgentRemark");
        //        } else {
        //            AgentRemarkList = null;
        //        }

        //    } catch (Exception _ex) {
        //        ShowMessage(DialogType.Error, _ex.Message);
        //    }

        //}

        //private async void LoadAgentLabel(string pAgentCodeIn) {
        //    try {
        //        //GetAgentLabelRp _u = __repository.GetAgentLabel(new GetByAgentCodeIn_Base() { pAgentCodeIn = pAgentCodeIn, pType = "AGENTSUMMARY", pLang = LoginInfo.wUsrSysLang });
        //        //GetAgentLabelMDRp _umd = __repository.GetAgentLabelMDAsync(new GetAgentLabelMDRt() { pAgentCodeIn = wAgentCodeIn, pFunctionCd = "AGENT_SUMMARY", pLang = "zh-TW" });

        //        var _Task_agentlabel = __repository.GetAgentLabelAsync(new GetByAgentCodeIn_Base() { pAgentCodeIn = pAgentCodeIn, pType = "AGENTSUMMARY", pLang = LoginInfo.wUsrSysLang });
        //        var _Task_agentlabelMD = __repository.GetAgentLabelMDAsync(new GetAgentLabelMDRt() { pAgentCodeIn = pAgentCodeIn, pFunctionCd = "AGENT_SUMMARY", pLang = LoginInfo.wUsrSysLang });

        //        await Task.WhenAll(_Task_agentlabel, _Task_agentlabelMD);

        //        GetAgentLabelRp _u = await _Task_agentlabel;
        //        GetAgentLabelMDRp _umd = await _Task_agentlabelMD;

        //        AgentLabelList = null;

        //        if (_u.msg == "OK" && _umd.msg == "OK") {
        //            List<GetAgentLabelResult> _aglst = _u.wLst.ToList();

        //            if (_umd.wRecordCount > 0 && _umd.wLst.Where(q => q.wLabel == "HIGHLY_VALUED").Count() > 0) {
        //                var hv = _umd.wLst.Where(q => q.wLabel == "HIGHLY_VALUED").FirstOrDefault();

        //                _aglst.Add(new GetAgentLabelResult() {
        //                    wAgentCodeIn = wAgentCodeIn,
        //                    wLabel = hv.wLabel,
        //                    wColorA = hv.wColorA,
        //                    wColorB = hv.wColorB,
        //                    wSeq = 10000,
        //                    wTitle = hv.wTitle,
        //                    wTextColor = hv.wTextColor

        //                });
        //            }

        //            if (_aglst.Count() > 0) {
        //                AgentLabelList = _aglst;
        //                Console.WriteLine("LoadedAgentLabel");
        //            } else {
        //                AgentLabelList = null;
        //            }
        //        } else {
        //            var msg = (_u.msg == "OK" ? "" : _u.msg) + "  " + (_umd.msg == "OK" ? "" : _umd.msg);
        //            ShowMessage(DialogType.Error, msg);
        //        }
        //    } catch (Exception _ex) {
        //        ShowMessage(DialogType.Error, _ex.Message);
        //    }

        //}

        //private async void Load_AgentIdentity() {
        //    try {
        //        GetAgentIdentityLstRp _u = await __repository.GetAgentIdentityLst(new GetAgentIdentityLstRt() { pAgentCodeIn = AgentData.wAgentCodeIn, pDeptRid = LoginInfo.wDeptRid ?? 0 });

        //        if (_u.msg == "OK") {
        //            AgentIdentityLstData = new List<GetAgentIdentityLstResult>(_u.wLst);

        //            VisCelebrity = AgentIdentityLstData.Where(m => m.wType == "CELEBRITY").Any() ? Visibility.Visible : Visibility.Collapsed;
        //            VisSpecialAcct = AgentIdentityLstData.Where(m => m.wType == "SPECIAL_ACCT").Any() ? Visibility.Visible : Visibility.Collapsed;
        //        }
        //    } catch (Exception _ex) {
        //        ShowMessage(DialogType.Error, _ex.Message);
        //    }

        //}

        #endregion

        #region Getter / Setter

        private GetAgentReferrerByReferrerNo_UserControlResult _ReferrerData;

        public GetAgentReferrerByReferrerNo_UserControlResult ReferrerData {
            get { return _ReferrerData; }
            set {
                Set(() => ReferrerData, ref _ReferrerData, value);
                SetReferrer();
                RaisePropertyChanged("");
            }
        }

        //private GetAgentFurtherInfoByAgentCode_UserControlResult __agentFurtherData;
        //public GetAgentFurtherInfoByAgentCode_UserControlResult AgentFurtherData {
        //    get { return __agentFurtherData; }
        //    set {
        //        Set(() => AgentFurtherData, ref __agentFurtherData, value);
        //    }
        //}

        private List<GetAgentLabelResult> __agentLabelList;
        public List<GetAgentLabelResult> AgentLabelList {
            get { return __agentLabelList; }
            set {
                Set(() => AgentLabelList, ref __agentLabelList, value);
            }
        }

        private int _wAgentCodeMinWidth = 100;
        public int wAgentCodeMinWidth { get { return _wAgentCodeMinWidth; } set { Set(() => wAgentCodeMinWidth, ref _wAgentCodeMinWidth, value); } }

        private string _ReferrerNoText = Lang.wAgentCode;
        public string ReferrerNoText { get { return _ReferrerNoText; } set { Set(() => ReferrerNoText, ref _ReferrerNoText, value); } }

        private string _wAccountTypeColorCode;
        private string _wAgentAccountType;
        private string _wAccountType;
        private string _wLevelType;
        private string _wAgentType;
        private string _wMarketLevelType;
        private string _wCardCode;
        private bool _isCallGetAgentInfo = true;
        private bool _isUseCardCode = false;
        private string __IncludeTerminate = "";

        private bool __isLoadingAgentInfo;
        public bool IsLoadingReferrerInfo {
            get { return __isLoadingAgentInfo; }
            set { Set(() => IsLoadingReferrerInfo, ref __isLoadingAgentInfo, value); }
        }

        private List<GetAgentIdentityLstResult> AgentIdentityLstData = new List<GetAgentIdentityLstResult>();

        /// <summary>
        /// T = Select All
        /// I = With Inactive
        /// </summary>
        public string IncludeTerminate {
            get { return __IncludeTerminate; }
            set {
                Set(() => IncludeTerminate, ref __IncludeTerminate, value);
            }
        }


        private string _wAgentCode_DisPlay;

        public string wAgentCode_DisPlay {
            get { return _wAgentCode_DisPlay; }
            set {
                Set(() => wAgentCode_DisPlay, ref _wAgentCode_DisPlay, value);
            }
        }

        private long _wReferrerProfileRID;
        public long wReferrerProfileRID {
            get { return _wReferrerProfileRID; }
            set {
                Set(() => wReferrerProfileRID, ref _wReferrerProfileRID, value);
                if (_isCallGetAgentInfo) {
                    if (IsUseAsync) {
                        GetAgentInfoAsync();

                    } else {
                        GetAgentInfo();
                    }
                }
                _isCallGetAgentInfo = true;
            }
        }

        private string _wReferrerNo;
        public string wReferrerNo {
            get { return _wReferrerNo; }
            set {
                Set(() => wReferrerNo, ref _wReferrerNo, value);
            }
        }

        private string _ReferrerName;
        public string ReferrerName {
            get { return _ReferrerName; }
            set {
                Set(() => ReferrerName, ref _ReferrerName, value);
            }
        }

        private string _NickName;
        public string NickName {
            get { return _NickName; }
            set {
                Set(() => NickName, ref _NickName, value);
            }
        }

        public string wAccountType {
            get { return _wAccountType; }
            set {
                Set(() => wAccountType, ref _wAccountType, value);
            }
        }

        public string wAccountTypeColorCode {
            get { return _wAccountTypeColorCode; }
            set {
                Set(() => wAccountTypeColorCode, ref _wAccountTypeColorCode, value);
            }
        }

        public string wAgentAccountType {
            get { return _wAgentAccountType; }
            set {
                Set(() => wAgentAccountType, ref _wAgentAccountType, value);
            }
        }
        public string wLevelType {
            get { return _wLevelType; }
            set {
                Set(() => wLevelType, ref _wLevelType, value);
            }
        }

        public string wAgentType {
            get { return _wAgentType; }
            set {
                Set(() => wAgentType, ref _wAgentType, value);
            }
        }

        public string wMarketLevelType {
            get { return _wMarketLevelType; }
            set {
                Set(() => wMarketLevelType, ref _wMarketLevelType, value);
            }
        }

        public string wCardCode {
            get { return _wCardCode; }
            set {
                if (value == null) {
                    value = string.Empty;
                }

                Set(() => wCardCode, ref _wCardCode, value.ToUpper());

                if (__ChangeCardCodeOnly) {
                    RaisePropertyChanged("wRealCardCode");
                }
            }
        }

        /// <summary>
        /// Special for Counter Rolling for every thing ready
        /// </summary>
        public string wRealCardCode {
            get { return wCardCode; }
        }

        public bool isUseCardCode {
            get { return _isUseCardCode; }
            set {
                Set(() => isUseCardCode, ref _isUseCardCode, value);
            }
        }

        private bool _isEnabled = true;
        public bool wIsEnabled {
            get { return _isEnabled; }
            set { Set(() => wIsEnabled, ref _isEnabled, value); }
        }

        private bool _wIsCompRelate = false;
        public bool wIsCompRelate {
            get { return _wIsCompRelate; }
            set { Set(() => wIsCompRelate, ref _wIsCompRelate, value); }
        }

        private bool _isNickNameEnabled = false;
        public bool isNickNameEnabled {
            get { return _isNickNameEnabled; }
            set { Set(() => isNickNameEnabled, ref _isNickNameEnabled, value); }
        }

        //private bool _isReadOnly;
        //public bool IsReadOnly {
        //    get { return _isReadOnly; }
        //    set { _isReadOnly = value; }
        //}
        #endregion


        public void Reset() {
            ReferrerData = null;
        }

        override public string ToString() {
            string _str = string.Empty;
            if (ReferrerData != null) {
                _str = Func.GetFormatSearchPanelTextValue(ReferrerNoText, ReferrerData.ReferrerNo);
            }
            return _str;
        }

        //public ShortSearchPanelItemModel ToShortItem() {
        //    ShortSearchPanelItemModel _item = new ShortSearchPanelItemModel() { ItemTitle = wAgentCodeText, ItemValue = wReferrerNo, ItemKey = wReferrerProfileRID, IsAgentItem = true };
        //    UcAgentReferrerViewModel _ucAgentReferrer = new UcAgentReferrerViewModel();
        //    _ucAgentReferrer.wReferrerNo = wReferrerNo;
        //    _ucAgentReferrer.AgentRemarkList = AgentRemarkList;
        //    _ucAgentReferrer.AgentRemarkCnt = this.AgentRemarkCnt;
        //    _ucAgentReferrer.isVisbrdAccountType = this.isVisbrdAccountType;
        //    _ucAgentReferrer.wAccountTypeColorCode = this.wAccountTypeColorCode;
        //    _ucAgentReferrer.wAgentAccountType = this.wAgentAccountType;
        //    _ucAgentReferrer.wAccountType = this.wAccountType;
        //    _ucAgentReferrer.isVisbrdShareInt = isVisbrdShareInt;
        //    _ucAgentReferrer.isVisbrdShare = isVisbrdShare;
        //    _ucAgentReferrer.isVisbrdNew = isVisbrdNew;
        //    _ucAgentReferrer.isVisbrdHighDeposit = isVisbrdHighDeposit;
        //    _ucAgentReferrer.isVisbrdStoreLock = isVisbrdStoreLock;
        //    _ucAgentReferrer.isVisbrdLevelType = isVisbrdLevelType;
        //    _ucAgentReferrer.isVisbrdAgentType = isVisbrdAgentType;
        //    _ucAgentReferrer.isVisbrdMissingIVRPwd = isVisbrdMissingIVRPwd;
        //    _ucAgentReferrer.wAgentType = wAgentType;
        //    _ucAgentReferrer.wMarketLevelType = wMarketLevelType;
        //    _ucAgentReferrer.wLevelType = wLevelType;
        //    _ucAgentReferrer.wAgentHighDepositLvl = wAgentHighDepositLvl;
        //    _item.UcAgentReferrerCdVM = _ucAgentReferrer;

        //    return _item;
        //}



        private void OnRemoteMachineInputCommand() {
            string _compPort = "COM2";
            using (SerialWrapper _sw = new SerialWrapper(_compPort, 9600, SerialWrapper.StopBits.One, SerialWrapper.Parity.None, 8)) {
                try {
                    _sw.Open();
                    Byte[] tx_buffer = new Byte[1];
                    tx_buffer[0] = 0xF1;
                    string rx_buffer = "";
                    bool bContinue = true;

                    DateTime _startTime = DateTime.Now;

                    _sw.Write(tx_buffer);

                    int _currSecDiff = 0;

                    do {
                        Byte[] _buffer = new Byte[64];
                        _sw.Read(_buffer);
                        if (_buffer[0] == 0x3D) {
                            ShowMessage(DialogType.Caution, Lang.txtAlready + Lang.txtCancel + Lang.global_txtInput);
                            break;
                        }

                        rx_buffer += System.Text.UTF8Encoding.UTF8.GetString(_buffer, 0, _buffer.Length).Trim('\0');

                        if (rx_buffer.Length > 0) {
                            if (rx_buffer.Substring(rx_buffer.Length - 1, 1) == "=") {
                                bContinue = false;
                                Byte[] _buffer2 = Convert.FromBase64String(rx_buffer);
                                string _input = System.Text.UTF8Encoding.UTF8.GetString(_buffer2, 0, _buffer2.Length);

                                OnGetReferrerCommand(_input.Replace("~", ""));
                                break;
                            }
                        }

                        int _secDiff = (int)(DateTime.Now - _startTime).TotalSeconds;

                        if (DateTime.Now >= _startTime.AddSeconds(60)) {
                            bContinue = false;
                            ShowMessage(DialogType.Caution, Lang.txtTimeExceedWaitPeriod + "," + Lang.txtPlease + Lang.txtRetry);
                        }

                        System.Threading.Thread.Sleep(200);

                        if (_secDiff > _currSecDiff) {
                            _sw.Write(tx_buffer);
                            _currSecDiff = _secDiff;
                        }
                    } while (bContinue);
                } catch (Exception ex) {
                    ShowMessage(DialogType.Error, ex.Message + "(" + _compPort + ")");
                }
            }
        }

        public ShortSearchPanelItemModel ToShortItem() {
            return new ShortSearchPanelItemModel() { ItemTitle = "", ItemValue = ReferrerName };
        }
    }
}