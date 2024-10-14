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

    public class UcAgentViewModel : ViewModelBase, IShortItem {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcAgentViewModel>(TypeKey);
        }

        public Service.BaseRepository __repository = new Service.BaseRepository();

        //Sepecial Setting for load agent use async
        public bool IsUseAsync = false;

        private bool __ChangeCardCodeOnly = true;

        private string __ParentFunctionCd;
        public UcAgentViewModel() {
            //默认每次输入agent都检查Ramark
            IsShowAgentRemark = true;
            //IsReadOnly = false; useless because of wIsEnabled
        }
        public UcAgentViewModel(string pParentFunctionCd) {
            __ParentFunctionCd = pParentFunctionCd;
            //默认每次输入agent都检查Ramark
            IsShowAgentRemark = true;
        }
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.UCAGENTCODE;
            ModuleTitle = "Uc AgentCode";
        }

        private bool _IsShowAgentRemark;
        public bool IsShowAgentRemark {
            get { return _IsShowAgentRemark; }
            set { Set(() => IsShowAgentRemark, ref _IsShowAgentRemark, value); }
        }

        private int _AgentRemarkCnt;
        public int AgentRemarkCnt {
            get {
                if (AgentRemarkList == null)
                    return 0;
                else
                    return AgentRemarkList.Length;
            }
            set {
                Set(() => AgentRemarkCnt, ref _AgentRemarkCnt, value);
                Vis_AgentRemark = value > 0;
            }
        }

        private GetAgentRemarkHisForAgentSummayResult[] _AgentRemarkList;
        public GetAgentRemarkHisForAgentSummayResult[] AgentRemarkList {
            get { return _AgentRemarkList; }
            set {
                Set(() => AgentRemarkList, ref _AgentRemarkList, value);

                //Case when Reset 
                //if (AgentData == null) {
                //    _AgentRemarkList = null;
                //}

                if (AgentRemarkList == null) {
                    AgentRemarkCnt = 0;
                } else {
                    AgentRemarkCnt = AgentRemarkList.Where(q => q.wImportance >= 5).Count();
                }
            }
        }

        public string AgentCodeResult {
            get {
                return string.Empty;
            }
        }

        private ICommand _getAgentCommand;
        public ICommand GetAgentCommand {
            get {
                if (_getAgentCommand == null) {
                    _getAgentCommand = new RelayCommand<object>((param) => OnGetAgentCommand((param as string)));
                }
                return _getAgentCommand;
            }
        }

        public void OnGetAgentCommand(string pInputAgentCode) {
            __ChangeCardCodeOnly = false;

            /*
			 pInputAgentCode = null          mean LostFocus
			 pInputAgentCode have value      mean Enter
			 */
            pInputAgentCode = pInputAgentCode ?? wAgentCode;
            bool cardCodeRead = false;
            if (!string.IsNullOrEmpty(pInputAgentCode)) {
                if (!string.IsNullOrEmpty(wAgentCode_DisPlay)) {
                    if (pInputAgentCode.StartsWith(wAgentCode_DisPlay) && isUseCardCode && pInputAgentCode.Length > 1) {
                        cardCodeRead = GetCardCodeWithSameAgent(pInputAgentCode);
                        RaisePropertyChanged("wRealCardCode");
                        __ChangeCardCodeOnly = true;
                        if (cardCodeRead)
                            MoveNext();
                    }
                }
                //Check if no change but lostfocus again.
                if (!cardCodeRead) {
                    if (pInputAgentCode != wAgentCode_DisPlay) {

                        //_isVisCNameV2 = Visibility.Visible;
                        //_isVisNickNameV2 = Visibility.Visible;

                        wAgentCode = pInputAgentCode.ToUpper();
                        isVisCardCode = Visibility.Collapsed;
                        GetCardCode();
                        wAgentCodeIn = null;
                        //GetAgentInfo();
                        MoveNext();
                    }
                }
            } else {
                AgentData = null;
            }
        }

        private ICommand _ShowAgentRemarkCommand;
        public ICommand ShowAgentRemarkCommand {
            get {
                if (_ShowAgentRemarkCommand == null) {
                    _ShowAgentRemarkCommand = new RelayCommand(() => OnShowAgentRemarkCommand());
                }
                return _ShowAgentRemarkCommand;
            }
        }

        public RelayCommand SearchAgentSummaryCommand { get; set; }

        private RelayCommand __remoteMachineInputCommand = null;
        public RelayCommand RemoteMachineInputCommand { get { return __remoteMachineInputCommand ?? new RelayCommand(OnRemoteMachineInputCommand); } }

        private void OnShowAgentRemarkCommand() {
            if (AgentData != null) {
                CreatePopup(typeof(PopupRemarkView), string.Empty, new ModelBase() { bData = new AgentRemarkPopupMessage() { AgentRemarkHisLst = AgentRemarkList.ToList(), AgentLabelList = AgentLabelList }, bAgentCodeIn = AgentData.wAgentCodeIn });
            }
        }

        #region Function
        public void GetCardCode() {
            __ChangeCardCodeOnly = false;
            wCardCode = "";
            if (isUseCardCode) {
                char[] _agentCodeAry = wAgentCode.ToCharArray();
                if (wAgentCode.Length > 1) {
                    int digitPlace = _agentCodeAry.Length - 1;
                    for (int i = _agentCodeAry.Length - 1; i >= 0; i--) {
                        if (char.IsDigit(_agentCodeAry[i])) {
                            digitPlace = i;
                            break;
                        }
                    }
                    if (digitPlace != _agentCodeAry.Length - 1 && digitPlace >= _agentCodeAry.Length - 4) {
                        isVisCardCode = Visibility.Visible;

                        wCardCode = wAgentCode.Substring(digitPlace + 1);
                        wAgentCode = wAgentCode.Substring(0, digitPlace + 1);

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
                    isVisCardCode = Visibility.Visible;
                    wCardCode = pInputAgentCode.Substring(digitPlace + 1);
                    wAgentCode = tmpAgentCode;
                    return true;
                } else {
                    //isVisCardCode = Visibility.Collapsed;
                    //wCardCode = "";
                }
            }
            return false;
        }

        public void GetAgentInfo() {
            if (string.IsNullOrEmpty(wAgentCodeIn) && string.IsNullOrEmpty(wAgentCode)) {

                /*OP#476 追蹤用 */
                //LogFatal(
                //       "\r\n" +
                //       string.Concat("\r\n DateTime : ", DateTime.UtcNow.AddHours(8)) +
                //       string.Concat("\r\n session : ", LoginInfo.wLoginGuid, " ", LoginInfo.wUserId) +
                //       string.Concat("\r\n Process : ", "UcAgentViewModel GetAgentInfo() wAgentCodeIn and wAgentCode is Null") +
                //       "\r\n"
                //  );

                AgentData = null;
            } else {
                IsLoadingAgentInfo = true;
                GetAgentByAgentCodeUCRt _rt = new GetAgentByAgentCodeUCRt() {
                    pLineGrp = LoginInfo.wLineGrp,
                    pAgentCode = wAgentCode ?? "",
                    pAgentCodeIn = wAgentCodeIn ?? "",
                    pAgentType = wAgentType ?? "",
                    pCompNo = LoginInfo.wCompNo,
                    pLocation = LoginInfo.wLocation,
                    pUserRid = LoginInfo.wUserRid,
                    pIncludeTerminate = IncludeTerminate
                };

                
                GetAgentByAgentCodeUCRp _rtn = __repository.GetAgentByAgentCodeUC(_rt);
                if (_rtn.mAgentData != null) {
                    AgentData = _rtn.mAgentData;
                } else {
                    AgentData = null;
                    if (_rtn.msg != "OK") {
                        ShowMessage(DialogType.Error, _rtn.msg);
                    }
                }
                IsLoadingAgentInfo = false;
            }
        }

        public async void GetAgentInfoAsync() {
            if (string.IsNullOrEmpty(wAgentCodeIn) && string.IsNullOrEmpty(wAgentCode)) {
                /*OP#476 追蹤用 */
                //LogFatal(
                //       "\r\n" +
                //       string.Concat("\r\n DateTime : ", DateTime.UtcNow.AddHours(8)) +
                //       string.Concat("\r\n session : ", LoginInfo.wLoginGuid, " ", LoginInfo.wUserId) +
                //       string.Concat("\r\n Process : ", "UcAgentViewModel GetAgentInfoAsync() wAgentCodeIn and wAgentCode is Null") +                       
                //       "\r\n"
                //  );

                AgentData = null;
            } else {
                IsLoadingAgentInfo = true;
                GetAgentByAgentCodeUCRt _rt = new GetAgentByAgentCodeUCRt() {
                    pLineGrp = LoginInfo.wLineGrp,
                    pAgentCode = wAgentCode ?? "",
                    pAgentCodeIn = wAgentCodeIn ?? "",
                    pAgentType = wAgentType ?? "",
                    pCompNo = LoginInfo.wCompNo,
                    pLocation = LoginInfo.wLocation,
                    pUserRid = LoginInfo.wUserRid,
                    pIncludeTerminate = IncludeTerminate
                };

               
                GetAgentByAgentCodeUCRp _rtn = await __repository.GetAgentByAgentCodeUCAsync(_rt);
                if (_rtn.mAgentData != null) {
                    AgentData = _rtn.mAgentData;                   
                    

                } else {
                    AgentData = null;

                    /*OP#476 追蹤用 */
                    //LogFatal(
                    //       "\r\n" +
                    //       string.Concat("\r\n DateTime : ", DateTime.UtcNow.AddHours(8)) +
                    //       string.Concat("\r\n session : ", LoginInfo.wLoginGuid, " ", LoginInfo.wUserId) +
                    //       string.Concat("\r\n Process : ", "UcAgentViewModel GetAgentInfoAsync() GetAgentByAgentCodeUCRp _rtn.mAgentData is Null") +                          
                    //       "\r\n"
                    //  );
                }
                IsLoadingAgentInfo = false;

            }
        }

        private void SetAgent() {
            __ChangeCardCodeOnly = false;
            _isCallGetAgentInfo = false;

            if (AgentData == null) {
                wAgentCode_DisPlay =
                wAgentCode =
                wAgentCodeIn =
                wAgentCName =
                wAgentNickName =
                wAccountTypeColorCode =
                wAccountType =
                wLevelType =
                wAgentType =
                wMarketLevelType =
                wCardCode =
                wAgentAccountType =
                wAgentHighDepositLvl =
                null;

                AgentRemarkCnt = 0;
                AgentRemarkList = new GetAgentRemarkHisForAgentSummayResult[] { };

                isVisbrdAccountType =
                isVisbrdAgentType =
                isVisbrdHighDeposit =
                isVisbrdLevelType =
                isVisbrdNew =
                isVisbrdShare =
                isVisbrdShareInt =
                isVisbrdStoreLock =
                isVisbrdMissingIVRPwd =
                isVisbrdMarketLevelType =
                VisCelebrity =
                VisSpecialAcct = Visibility.Collapsed;

                AgentRemarkList = null;

                RaisePropertyChanged("AgentRemarkCnt");

            } else {
                Load_AgentIdentity();

                wAgentCode_DisPlay = AgentData.wAgentCode_Display;
                wAgentCode = AgentData.wAgentCode_Display;
                wAgentCName = AgentData.wCName;
                wAgentNickName = AgentData.wNickName;
                wAccountTypeColorCode = (string)(new OptionConverter().Convert(AgentData.wAccountType, new AgentAccountTypeLst().GetType(), AgentAccountTypeLst.Options_Color, null));
                wAgentAccountType = AgentData.wAccountType; // (Brush)(new OptionConverter().Convert(AgentData.wAccountType, typeof(Brush), AgentAccountTypeLst.Options_Color, null));
                wAccountType = (string)(new OptionConverter().Convert(AgentData.wAccountType, new AgentAccountTypeLst().GetType(), AgentAccountTypeLst.Options_All, null));
                wLevelType = AgentData.wLevelType;
                wAgentType = AgentData.wAgentType;
                wMarketLevelType = AgentData.wMarketLevelType;

                isVisbrdAccountType = (string.IsNullOrEmpty(AgentData.wAccountType)) ? Visibility.Collapsed : Visibility.Visible;
                isVisbrdAgentType = (!string.IsNullOrEmpty(AgentData.wAgentType)) ? Visibility.Visible : Visibility.Collapsed;
                isVisbrdLevelType = (!string.IsNullOrEmpty(AgentData.wLevelType)) ? Visibility.Visible : Visibility.Collapsed;
                isVisbrdNew = (DateTime.UtcNow.AddHours(8).Subtract(AgentData.wCreateDate).Days < 15) ? Visibility.Visible : Visibility.Collapsed;

                isVisbrdStoreLock = (AgentData.wStoreLock == 'Y') ? Visibility.Visible : Visibility.Collapsed;
                isVisbrdMissingIVRPwd = string.IsNullOrEmpty(AgentData.wIVRPwd) ? Visibility.Visible : Visibility.Collapsed;
                isVisbrdMarketLevelType = (AgentData.wMarketLevelType != "EMPTY") ? Visibility.Visible : Visibility.Collapsed;
                Console.WriteLine("Before ShowAgentRemark");
                string _agentCodeIn = AgentData == null ? "" : AgentData.wAgentCodeIn;
                Task.Run(() => LoadAgentFurtherInfo(_agentCodeIn));
                Task.Run(() => ShowAgentRemark(_agentCodeIn));
                Console.WriteLine("After ShowAgentRemark");
                //if (!string.IsNullOrEmpty(__ParentFunctionCd) && AgentData != null && ((AgentData.wHighImportance ?? 0) > 0 || AgentData.wHasLabel == "Y")) {
                //    Vis_AgentRemark = true;

                //} else {
                //    Vis_AgentRemark = false;
                //}

                wAgentCodeIn = AgentData.wAgentCodeIn;

            }

            RaisePropertyChanged("wRealCardCode");
            RaisePropertyChanged(typeof(UcAgentViewModel).Name);

            __ChangeCardCodeOnly = true;
        }



        private void ShowAgentRemark(string pAgentCodeIn) {

            /*OP#476 追蹤用 */
            if (pAgentCodeIn == null)
            {

                LogFatal(
                       "\r\n" +
                       string.Concat("\r\n DateTime : ", DateTime.UtcNow.AddHours(8)) +
                       string.Concat("\r\n session : ", LoginInfo.wLoginGuid, " ", LoginInfo.wUserId) +
                       string.Concat("\r\n Process : ", "UcAgentViewModel ShowAgentRemark() pAgentCodeIn is Null") +
                       "\r\n"
                  );
            }

            var _taskLst = new List<Task>();
            //_taskLst.Add(Task.Factory.StartNew(() => LoadAgentFurtherInfo()));
            _taskLst.Add(Task.Factory.StartNew(() => LoadAgentRemark(pAgentCodeIn)));
            _taskLst.Add(Task.Factory.StartNew(() => LoadAgentLabel(pAgentCodeIn)));
            Console.WriteLine("Start Task");
            Task.WaitAll(_taskLst.ToArray());
            Console.WriteLine("End Task, check result");
            if (AgentRemarkList != null || AgentLabelList != null) {
                Console.WriteLine("Check Flag");
                if (IsShowAgentRemark) {
                    Console.WriteLine("PopupRemarkView");
                    CreatePopup(typeof(PopupRemarkView), string.Empty, new ModelBase() { bData = new AgentRemarkPopupMessage() { AgentRemarkHisLst = AgentRemarkList == null ? null : AgentRemarkList.ToList(), AgentLabelList = AgentLabelList }, bAgentCodeIn = pAgentCodeIn });
                }
            }

           
            

        }

        private void LoadAgentFurtherInfo(string pAgentCodeIn) {
            try {
                var rt = new GetAgentFurtherInfoByAgentCodeUCRt() {
                    pAgentCodeIn = pAgentCodeIn,
                    pCompNo = LoginInfo.wCompNo,
                    pUserRid = LoginInfo.wUserRid,
                    pIncludeTerminate = IncludeTerminate
                };
                var rp = __repository.GetAgentFurtherInfoByAgentCodeUC(rt);
                if (rp != null && SysInfo.IsOK(rp.msg)) {
                    AgentFurtherData = rp.mAgentFurtherData;
                    Console.WriteLine("LoadedAgentFurtherInfo");
                    isVisbrdHighDeposit = string.IsNullOrWhiteSpace(AgentFurtherData.wHighDepositLvl) ? Visibility.Collapsed : Visibility.Visible; //(((AgentFurtherData.wStoreCashChip ?? 0) + (AgentFurtherData.wMthInterestAmt ?? 0)) >= 10000000) ? Visibility.Visible : Visibility.Collapsed;
                    isVisbrdShare = (AgentFurtherData.wCapitalAmt > 0) ? Visibility.Visible : Visibility.Collapsed;
                    isVisbrdShareInt = (AgentFurtherData.wMthInterestAmt > 0) ? Visibility.Visible : Visibility.Collapsed;
                    wAgentHighDepositLvl = AgentFurtherData.wHighDepositLvl;   //2019-11-05,OP#35030, 大額，高額，巨額 Label

                } else {
                    AgentFurtherData = null;
                    isVisbrdHighDeposit = Visibility.Collapsed;
                    isVisbrdShare = Visibility.Collapsed;
                    isVisbrdShareInt = Visibility.Collapsed;
                    wAgentHighDepositLvl = "";
                }

            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, _ex.Message);
            }

        }

        private void LoadAgentRemark(string pAgentCodeIn) {
            try {
                var rt = new GetAgentRemarkHistoryRt() {
                    pAgentCodeIn = pAgentCodeIn,
                    pCompNo = LoginInfo.wCompNo,
                    pUserRid = LoginInfo.wUserRid,
                    pForFunc = GetRemarkFunctionCode(__ParentFunctionCd)
                };
                var rp = __repository.GetAgentRemarkHistoryList(rt);
                if (rp != null && SysInfo.IsOK(rp.msg) && rp.mLst != null) {
                    AgentRemarkList = rp.mLst.ToArray();
                    Console.WriteLine("LoadedAgentRemark");
                } else {
                    AgentRemarkList = null;
                }

            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, _ex.Message);
            }

        }

        private async void LoadAgentLabel(string pAgentCodeIn) {
            try {
                //GetAgentLabelRp _u = __repository.GetAgentLabel(new GetByAgentCodeIn_Base() { pAgentCodeIn = pAgentCodeIn, pType = "AGENTSUMMARY", pLang = LoginInfo.wUsrSysLang });
                //GetAgentLabelMDRp _umd = __repository.GetAgentLabelMDAsync(new GetAgentLabelMDRt() { pAgentCodeIn = wAgentCodeIn, pFunctionCd = "AGENT_SUMMARY", pLang = "zh-TW" });

                var _Task_agentlabel = __repository.GetAgentLabelAsync(new GetAgentLabelRt() { pAgentCodeIn = pAgentCodeIn, pType = "AGENTSUMMARY", pLang = LoginInfo.wUsrSysLang, pDept = LoginInfo.wDept});
                var _Task_agentlabelMD = __repository.GetAgentLabelMDAsync(new GetAgentLabelMDRt() { pAgentCodeIn = pAgentCodeIn, pFunctionCd = "AGENT_SUMMARY", pLang = LoginInfo.wUsrSysLang });

                await Task.WhenAll(_Task_agentlabel, _Task_agentlabelMD);

                GetAgentLabelRp _u = await _Task_agentlabel;
                GetAgentLabelMDRp _umd = await _Task_agentlabelMD;

                AgentLabelList = null;

                if (_u.msg == "OK" && _umd.msg == "OK") {
                    List<GetAgentLabelResult> _aglst = _u.wLst.ToList();

                    if (_umd.wRecordCount > 0 && _umd.wLst.Where(q => q.wLabel == "HIGHLY_VALUED").Count() > 0) {
                        var hv = _umd.wLst.Where(q => q.wLabel == "HIGHLY_VALUED").FirstOrDefault();

                        _aglst.Add(new GetAgentLabelResult() {
                            wAgentCodeIn = wAgentCodeIn,
                            wLabel = hv.wLabel,
                            wColorA = hv.wColorA,
                            wColorB = hv.wColorB,
                            wSeq = 10000,
                            wTitle = hv.wTitle,
                            wTextColor = hv.wTextColor

                        });
                    }

                    if (_aglst.Count() > 0) {
                        AgentLabelList = _aglst;
                        Console.WriteLine("LoadedAgentLabel");
                    } else {
                        AgentLabelList = null;
                    }
                } else {
                    var msg = (_u.msg == "OK" ? "" : _u.msg) + "  " + (_umd.msg == "OK" ? "" : _umd.msg);
                    ShowMessage(DialogType.Error, msg);
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, _ex.Message);
            }

        }

        private async void Load_AgentIdentity() {
            try {
                GetAgentIdentityLstRp _u = await __repository.GetAgentIdentityLst(new GetAgentIdentityLstRt() { pAgentCodeIn = AgentData.wAgentCodeIn, pDeptRid = LoginInfo.wDeptRid ?? 0 });

                if (_u.msg == "OK") {
                    AgentIdentityLstData = new List<GetAgentIdentityLstResult>(_u.wLst);

                    VisCelebrity = AgentIdentityLstData.Where(m => m.wType == "CELEBRITY").Any() ? Visibility.Visible : Visibility.Collapsed;
                    VisSpecialAcct = AgentIdentityLstData.Where(m => m.wType == "SPECIAL_ACCT").Any() ? Visibility.Visible : Visibility.Collapsed;
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, _ex.Message);
            }

        }

        #endregion

        #region Getter / Setter

        private GetAgentByAgentCode_UserControlResult _AgentData;

        public GetAgentByAgentCode_UserControlResult AgentData {
            get { return _AgentData; }
            set {
                Set(() => AgentData, ref _AgentData, value);
                SetAgent();
                RaisePropertyChanged("");
            }
        }

        private GetAgentFurtherInfoByAgentCode_UserControlResult __agentFurtherData;
        public GetAgentFurtherInfoByAgentCode_UserControlResult AgentFurtherData {
            get { return __agentFurtherData; }
            set {
                Set(() => AgentFurtherData, ref __agentFurtherData, value);
            }
        }

        private List<GetAgentLabelResult> __agentLabelList;
        public List<GetAgentLabelResult> AgentLabelList {
            get { return __agentLabelList; }
            set {
                Set(() => AgentLabelList, ref __agentLabelList, value);
            }
        }

        private int _wAgentCodeMinWidth = 100;
        public int wAgentCodeMinWidth { get { return _wAgentCodeMinWidth; } set { Set(() => wAgentCodeMinWidth, ref _wAgentCodeMinWidth, value); } }

        private string _wAgentCodeText = Lang.wAgentCode;
        public string wAgentCodeText { get { return _wAgentCodeText; } set { Set(() => wAgentCodeText, ref _wAgentCodeText, value); } }

        private string _wAgentCode_DisPlay;
        private string _wAgentCodeIn;
        private string _wAgentCode;
        private string _wAgentCName;
        private string _wAgentNickName;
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
        public bool IsLoadingAgentInfo {
            get { return __isLoadingAgentInfo; }
            set { Set(() => IsLoadingAgentInfo, ref __isLoadingAgentInfo, value); }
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

        public string wAgentCode_DisPlay {
            get { return _wAgentCode_DisPlay; }
            set {
                Set(() => wAgentCode_DisPlay, ref _wAgentCode_DisPlay, value);
            }
        }

        public string wAgentCodeIn {
            get { return _wAgentCodeIn; }
            set {
                Set(() => wAgentCodeIn, ref _wAgentCodeIn, value);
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

        public string wAgentCode {
            get { return _wAgentCode; }
            set {
                Set(() => wAgentCode, ref _wAgentCode, value);
            }
        }

        public string wAgentCName {
            get { return _wAgentCName; }
            set {
                Set(() => wAgentCName, ref _wAgentCName, value);
            }
        }

        public string wAgentNickName {
            get { return _wAgentNickName; }
            set {
                Set(() => wAgentNickName, ref _wAgentNickName, value);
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
                if (!string.IsNullOrEmpty(wCardCode))
                    isVisCardCode = Visibility.Visible;
                else
                    isVisCardCode = Visibility.Collapsed;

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

        #region Visibility
        private Visibility _VisAgentCodeText = Visibility.Visible;
        private Visibility _isVisbrdAccountType = Visibility.Collapsed;
        private Visibility _isVisbrdShareInt = Visibility.Collapsed;
        private Visibility _isVisbrdShare = Visibility.Collapsed;
        private Visibility _isVisbrdNew = Visibility.Collapsed;
        private Visibility _isVisbrdHighDeposit = Visibility.Collapsed;
        private string _wAgentHighDepositLvl = "";
        private Visibility _isVisbrdStoreLock = Visibility.Collapsed;
        private Visibility _isVisbrdLevelType = Visibility.Collapsed;
        private Visibility _isVisbrdAgentType = Visibility.Collapsed;
        private Visibility _isVisbrdMissingIVRPwd = Visibility.Collapsed;
        private Visibility _isVisCName = Visibility.Visible;
        private Visibility _isVisNickName = Visibility.Collapsed;

        private Visibility _isVisCNameV2 = Visibility.Visible;
        private Visibility _isVisNickNameV2 = Visibility.Visible;

        private Visibility _isVisRating = Visibility.Visible;
        private Visibility _isVisCardCode = Visibility.Collapsed;
        private Visibility _isVisbrdMarketLevelType = Visibility.Collapsed;
        private Visibility _VisCompRelate = Visibility.Collapsed;
        private Visibility _VisCelebrity = Visibility.Collapsed;
        private Visibility _VisSpecialAcct = Visibility.Collapsed;


        public Visibility VisAgentCodeText {
            get { return _VisAgentCodeText; }
            set { Set(() => VisAgentCodeText, ref _VisAgentCodeText, value); }
        }

        public Visibility isVisbrdAccountType {
            get { return _isVisbrdAccountType; }
            set { Set(() => isVisbrdAccountType, ref _isVisbrdAccountType, value); }
        }

        public Visibility isVisbrdShareInt {
            get { return _isVisbrdShareInt; }
            set { Set(() => isVisbrdShareInt, ref _isVisbrdShareInt, value); }
        }

        public Visibility isVisbrdShare {
            get { return _isVisbrdShare; }
            set { Set(() => isVisbrdShare, ref _isVisbrdShare, value); }
        }

        public Visibility isVisbrdNew {
            get { return _isVisbrdNew; }
            set { Set(() => isVisbrdNew, ref _isVisbrdNew, value); }
        }

        public Visibility isVisbrdHighDeposit {
            get { return _isVisbrdHighDeposit; }
            set { Set(() => isVisbrdHighDeposit, ref _isVisbrdHighDeposit, value); }
        }

        public string wAgentHighDepositLvl {
            get { return _wAgentHighDepositLvl; }
            set { Set(() => wAgentHighDepositLvl, ref _wAgentHighDepositLvl, value); }
        }

        public Visibility isVisbrdStoreLock {
            get { return _isVisbrdStoreLock; }
            set { Set(() => isVisbrdStoreLock, ref _isVisbrdStoreLock, value); }
        }

        public Visibility isVisbrdLevelType {
            get { return _isVisbrdLevelType; }
            set { Set(() => isVisbrdLevelType, ref _isVisbrdLevelType, value); }
        }

        public Visibility isVisbrdAgentType {
            get { return _isVisbrdAgentType; }
            set { Set(() => isVisbrdAgentType, ref _isVisbrdAgentType, value); }
        }

        public Visibility isVisbrdMissingIVRPwd {
            get { return _isVisbrdMissingIVRPwd; }
            set { Set(() => isVisbrdMissingIVRPwd, ref _isVisbrdMissingIVRPwd, value); }
        }

        public Visibility isVisCName {
            get { return _isVisCName; }
            set { Set(() => isVisCName, ref _isVisCName, value); }
        }

        public Visibility isVisNickName {
            get { return _isVisNickName; }
            set { Set(() => isVisNickName, ref _isVisNickName, value); }
        }

        //public Visibility isVisCNameV2 {
        //    get { return _isVisCNameV2; }
        //    set { Set(() => isVisCNameV2, ref _isVisCNameV2, value); }
        //}

        //public Visibility isVisNickNameV2 {
        //    get { return _isVisNickNameV2; }
        //    set { Set(() => isVisNickNameV2, ref _isVisNickNameV2, value); }
        //}



        public Visibility isVisRating {
            get { return _isVisRating; }
            set { Set(() => isVisRating, ref _isVisRating, value); }
        }

        public Visibility isVisCardCode {
            get { return _isVisCardCode; }
            set { Set(() => isVisCardCode, ref _isVisCardCode, value); }
        }

        public Visibility isVisbrdMarketLevelType {
            get { return _isVisbrdMarketLevelType; }
            set { Set(() => isVisbrdMarketLevelType, ref _isVisbrdMarketLevelType, value); }
        }
        public Visibility VisCompRelate {
            get { return _VisCompRelate; }
            set { Set(() => VisCompRelate, ref _VisCompRelate, value); }
        }

        public Visibility VisCelebrity {
            get { return _VisCelebrity; }
            set { Set(() => VisCelebrity, ref _VisCelebrity, value); }
        }
        public Visibility VisSpecialAcct {
            get { return _VisSpecialAcct; }
            set { Set(() => VisSpecialAcct, ref _VisSpecialAcct, value); }
        }

        public Visibility VisInActive { get { return AgentData != null && AgentData.wStatus == 'I' ? Visibility.Visible : Visibility.Collapsed; } }

        public Visibility VisCF_INACTIVE { get { return AgentData != null && AgentData.wIsCF_INACTIVE == 'Y' ? Visibility.Visible : Visibility.Collapsed; } }
        public Visibility VisCF_NON_STANDARD { get { return AgentData != null && AgentData.wIsCF_NON_STANDARD_Label == 'Y' ? Visibility.Visible : Visibility.Collapsed; } }

        private bool __Vis_AgentRemark = false;

        public bool Vis_AgentRemark { get { return __Vis_AgentRemark; } set { Set(() => Vis_AgentRemark, ref __Vis_AgentRemark, value); } }
        #endregion

        public void Reset() {
            AgentData = null;
            AgentRemarkList = null;
            RaisePropertyChanged("AgentRemarkCnt");
        }

        override public string ToString() {
            string _str = string.Empty;
            if (AgentData != null) {
                _str = Func.GetFormatSearchPanelTextValue(wAgentCodeText, AgentData.wAgentCode);
            }
            return _str;
        }

        public ShortSearchPanelItemModel ToShortItem() {
            ShortSearchPanelItemModel _item = new ShortSearchPanelItemModel() { ItemTitle = wAgentCodeText, ItemValue = wAgentCode, ItemKey = wAgentCodeIn, IsAgentItem = true };
            UcAgentViewModel _ucAgent = new UcAgentViewModel();
            _ucAgent.wAgentCode = wAgentCode;
            _ucAgent.AgentRemarkList = AgentRemarkList;
            _ucAgent.AgentRemarkCnt = this.AgentRemarkCnt;
            _ucAgent.isVisbrdAccountType = this.isVisbrdAccountType;
            _ucAgent.wAccountTypeColorCode = this.wAccountTypeColorCode;
            _ucAgent.wAgentAccountType = this.wAgentAccountType;
            _ucAgent.wAccountType = this.wAccountType;
            _ucAgent.isVisbrdShareInt = isVisbrdShareInt;
            _ucAgent.isVisbrdShare = isVisbrdShare;
            _ucAgent.isVisbrdNew = isVisbrdNew;
            _ucAgent.isVisbrdHighDeposit = isVisbrdHighDeposit;
            _ucAgent.isVisbrdStoreLock = isVisbrdStoreLock;
            _ucAgent.isVisbrdLevelType = isVisbrdLevelType;
            _ucAgent.isVisbrdAgentType = isVisbrdAgentType;
            _ucAgent.isVisbrdMissingIVRPwd = isVisbrdMissingIVRPwd;
            _ucAgent.wAgentType = wAgentType;
            _ucAgent.wMarketLevelType = wMarketLevelType;
            _ucAgent.wLevelType = wLevelType;
            _ucAgent.wAgentHighDepositLvl = wAgentHighDepositLvl;
            _item.UcAgentCdVM = _ucAgent;

            return _item;
        }

        //B		    B數
        //COMM	    佣金..........
        //CREDIT    批額
        //EXP	    訂務 / 消費
        //IOU	    貸款
        //MI	    月息
        //OP	    營運
        //ROLL	    轉碼
        //STORE	    取存/轉帳
        //TELB	    電投..........
        //WINLOSS	上下數
        private string GetRemarkFunctionCode(string pFunctionCd) {
            switch (pFunctionCd) {
                case "BPLAY_SETTING":
                case "SETTLEINSTANT":
                case "SETTLEINSTANTSETLST":
                case "SETTLEITEMSETLST":
                case "SETTLETRANINSTANTLST":
                    return "B,COMM";
                case "BPLAY_DTL":
                    return "B,STORE,IOU"; //2019-08-30 R#61962,OP#31790,[ATA/BTA] 加入提示
                case "BPLAY_EXCHANGE":
                case "BPLAY_LST":
                //case "BPLAY_SETTING":
                case "BPLAY_SETTLE":
                    return "B";
                case "IOUBONUSLST":
                case "IOUPENALTYSTATUS":
                case "MARKER":
                case "MARKERDTL":
                case "MARKERDTL_C":
                case "MARKERLST":
                case "MARKERLST_C":
                case "MARKERRETURNDTL":
                case "MARKERRETURNDTL_C":
                case "SPECIALMARKERDTL_F":
                case "SPECIALMARKERDTL_Y":
                case "SPECIALMARKERLST_F":
                case "SPECIALMARKERLST_Y":
                case "SPECIALMARKERRETURN_F":
                case "SPECIALMARKERRETURN_Y":
                    return "IOU";
                case "CREDITDTL":
                case "CREDITLST":
                case "CREDITCONTROLLST":
                case "IOUWARNLST":
                case "IOUWARNLST_Y":
                case "IOUWARNLST_F":
                    return "CREDIT";
                case "EXPTRANCARDDTL":
                case "EXPTRANCARDLST":
                case "EXPTRANLST":
                case "EXPTRANOTHERLST":
                case "EXPTRANOTHERDTL":
                case "AGENTCARDLST":
                case "AGENTCARDDTL":
                case "AGENTCARDCASHTRAN":
                case "AGENTCARDCREDITTRAN":
                case "SETCREDIT":
                    return "EXP";
                case "BONUSPOINTSAPPROVE":
                case "BONUSPOINTSLOGDTL":
                case "BONUSPOINTSLST":
                case "BONUSPOINTSWORKLST":
                case "DRINKBFLST":
                case "IOUPENALTYADJDTL_F":
                case "IOUPENALTYADJDTL_IOU":
                case "IOUPENALTYADJDTL_Y":
                case "IOUPENALTYADJLST_F":
                case "IOUPENALTYADJLST_IOU":
                case "IOUPENALTYADJLST_Y":
                case "IOUPENALTYSETDTL":
                case "IOUPENALTYSETLST":
                case "IOUPENALTYSETUPD":
                case "MONTHENDADJUST":
                case "ROLLINGMONTHLYADJUSTLST":
                case "SALARYSETTLEMENTLST":
                //case "SETTLEINSTANT":
                //case "SETTLEINSTANTSETLST":
                case "SETTLEINTERESTRATELST":
                case "SETTLEITEMSETDRINKLST":
                //case "SETTLEITEMSETLST":
                case "SETTLEITEMSETOTHERDTL":
                case "SETTLEITEMSETOTHERLST":
                case "SETTLEREMARKDTL":
                //case "SETTLETRANINSTANTLST":
                case "SETTLETRANLST":
                    return "MI";
                case "OPERATECOMPCREDIT":
                case "OPERATECOMPCREDITDTL":
                case "OPERATECOMPDTL":
                case "OPERATECOMPLST":
                case "OPERATECOMPSHAREDTL":
                case "OPERATETRANSMSLST":
                    return "OP";
                case "BUYCHIPCURRMTH":
                case "BUYCHIPDTL":
                case "COUNTERBAL":
                case "COUNTERBAL_B":
                case "COUNTERBALSETTLE":
                case "COUNTERROLLING":
                case "COUNTERROLLOUTSIDE":
                case "FOREIGNITEM":
                case "OPERATIONCOUNTERBAL":
                case "PLACE_SHIFTCUT":
                case "REMOTEOPERATIONLST":
                case "ROLLING_LST":
                case "ROLLINGDTL":
                case "ROLLINGEDITREFNO":
                case "ROLLTRANMGMLST":
                    return "ROLL";
                case "CAPITALTRAN_C_DTL":
                case "CAPITALTRAN_C_LST":
                case "CAPITALTRAN_F_DTL":
                case "CAPITALTRAN_F_LST":
                case "CAPITALTRAN_FF_DTL":
                case "CAPITALTRAN_FF_LST":
                case "CAPITALTRAN_FY_DTL":
                case "CAPITALTRAN_FY_LST":
                case "CAPITALTRAN_H_DTL":
                case "CAPITALTRAN_H_LST":
                case "CAPITALTRAN_M_DTL":
                case "CAPITALTRAN_M_LST":
                case "CAPITALTRAN_O_DTL":
                case "CAPITALTRAN_O_LST":
                case "CAPITALTRAN_S_DTL":
                case "CAPITALTRAN_S_LST":
                case "CAPITALTRAN_Y_DTL":
                case "CAPITALTRAN_Y_LST":
                case "CHIPTRAN_B_LST":
                case "CHIPTRAN_B_DTL":
                case "CHIPTRAN_I_LST":
                case "CHIPTRAN_I_DTL":
                case "CHIPTRANWITHDRAW":
                case "CUSTOMERCHIPTRANBDTL":
                case "CUSTOMERCHIPTRANBLST":
                case "FINANCIAL_CENTRE":
                case "MTHINTERWORKLST":
                case "SETTLELOCATIONPERIODDTL":
                    return "STORE";
                case "IVR":
                case "PLACE":
                case "PLACE_CHECKOUT":
                case "PLACE_CUST":
                case "PLACE_FLOOR_PLAN":
                case "PLACE_IOU":
                case "PLACE_REMARK":
                case "TABLETRAN":
                case "TABLETRANDTL":
                case "TABLETRANLST":
                    return "WINLOSS";
                case "ROLLCENTERDTL":
                    return "STORE,IOU";//2019-08-30 R#61962,OP#31790,[ATA/BTA] 加入提示
                default:
                    return "";
            }
        }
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

                                OnGetAgentCommand(_input.Replace("~", ""));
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
    }
}
