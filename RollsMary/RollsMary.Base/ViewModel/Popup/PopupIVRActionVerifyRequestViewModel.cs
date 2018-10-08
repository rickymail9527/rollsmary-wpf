using GalaSoft.MvvmLight.Command;
using GalaSoft.MvvmLight.Messaging;
using RollsMary.Base.IVRService;
using RollsMary.Base.Model;
using RollsMary.Base.Service;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.ComponentModel;
using System.Linq;
using System.Windows;
using System.Windows.Input;

namespace RollsMary.Base.ViewModel.Popup {
    public class PopupIVRActionVerifyRequestViewModel : ViewModelBase {

        public override void Cleanup() {
            if (__UcAgentCdToVM != null) {
                __UcAgentCdToVM.Cleanup();
            }
            base.Cleanup();
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupIVRActionVerifyRequestViewModel>(TypeKey);
            Messenger.Default.Unregister<CiscoStatusMessage>(this, OnCiscoStatusMessage);
        }

        #region private properties
        private IVRRepository __repository = new IVRRepository();
        private int __curSeqNo = 1;
        private string __guid = string.Empty;
        private long __IVRActionVerifyRequestRID = 0;
        #endregion

        #region Constructor
        public PopupIVRActionVerifyRequestViewModel() {

        }
        #endregion

        #region Property Getter Setter
        private UcAgentViewModel __UcAgentCdFrVM;
        public UcAgentViewModel UcAgentCdFrVM {
            get {
                if (__UcAgentCdFrVM == null) {
                    __UcAgentCdFrVM = new UcAgentViewModel() { IsShowAgentRemark = false };
                }
                return __UcAgentCdFrVM;
            }
            set { Set(() => UcAgentCdFrVM, ref __UcAgentCdFrVM, value); }
        }

        private UcAgentViewModel __UcAgentCdToVM;
        public UcAgentViewModel UcAgentCdToVM {
            get {
                if (__UcAgentCdToVM == null) {
                    __UcAgentCdToVM = new UcAgentViewModel() { wAgentCodeText = Lang.txtTransferToAgent, IsShowAgentRemark = false, VisAgentCodeText = Visibility.Collapsed };
                }
                return __UcAgentCdToVM;
            }
            set { Set(() => UcAgentCdToVM, ref __UcAgentCdToVM, value); }
        }

        private decimal? __TxtAmount;
        public decimal? TxtAmount {
            get {
                return __TxtAmount;
            }
            set {
                Set(() => TxtAmount, ref __TxtAmount, value);
            }

        }

        private decimal? __TxtRatio;
        public decimal? TxtRatio {
            get {
                return __TxtRatio;
            }
            set {
                Set(() => TxtRatio, ref __TxtRatio, value);
            }

        }

        private decimal? __TxtSourceAmount;
        public decimal? TxtSourceAmount {
            get {
                return __TxtSourceAmount;
            }
            set {
                Set(() => TxtSourceAmount, ref __TxtSourceAmount, value);
            }

        }

        private string __IVRLang = string.Empty;
        public string IVRLang {
            get {
                return __IVRLang;
            }
            set {
                Set(() => IVRLang, ref __IVRLang, value);
            }

        }

        private Visibility __VisAgent = Visibility.Collapsed;
        public Visibility VisAgent {
            get {
                return __VisAgent;
            }
            set {
                Set(() => VisAgent, ref __VisAgent, value);
            }

        }


        private Visibility __VisRatio = Visibility.Collapsed;
        public Visibility VisRatio {
            get {
                return __VisRatio;
            }
            set {
                Set(() => VisRatio, ref __VisRatio, value);
                if (__VisRatio == Visibility.Collapsed) {
                    TxtRatio = null;
                }
            }

        }

        private Visibility __VisIsTelebetOrEasyBet = Visibility.Collapsed;
        public Visibility VisIsTelebetOrEasyBet {
            get {
                return __VisIsTelebetOrEasyBet;
            }
            set {
                Set(() => VisIsTelebetOrEasyBet, ref __VisIsTelebetOrEasyBet, value);
                if (__VisIsTelebetOrEasyBet == Visibility.Collapsed) {
                    IsTelebetOrEasyBet = false;
                }
            }

        }

        private bool __IsTelebetOrEasyBet = false;
        public bool IsTelebetOrEasyBet {
            get {
                return __IsTelebetOrEasyBet;
            }
            set {
                Set(() => IsTelebetOrEasyBet, ref __IsTelebetOrEasyBet, value);
                RaiseLstProperty();
            }

        }

        private Visibility __VisIsCompRate = Visibility.Collapsed;
        public Visibility VisIsCompRate {
            get {
                return __VisIsCompRate;
            }
            set {
                Set(() => VisIsCompRate, ref __VisIsCompRate, value);
                if (__VisIsCompRate == Visibility.Collapsed) {
                    IsCompRate = false;
                }
            }

        }

        private bool __IsCompRate = false;
        public bool IsCompRate {
            get {
                return __IsCompRate;
            }
            set {
                Set(() => IsCompRate, ref __IsCompRate, value);
                if (__IsCompRate == false) {
                    IVRActionVerifyRequestDtlResult.wSourceCurrCode = string.Empty;
                    TxtSourceAmount = null;
                }
            }

        }

        private ObservableCollection<GetIVRActionVerifyRequestDtlResult> __IVRActionVerifyRequestDtlList;
        public ObservableCollection<GetIVRActionVerifyRequestDtlResult> IVRActionVerifyRequestDtlList {
            get {
                if (__IVRActionVerifyRequestDtlList == null) {
                    __IVRActionVerifyRequestDtlList = new ObservableCollection<GetIVRActionVerifyRequestDtlResult>();
                }
                return __IVRActionVerifyRequestDtlList;
            }
            set {
                Set(() => IVRActionVerifyRequestDtlList, ref __IVRActionVerifyRequestDtlList, value);
            }
        }

        private GetIVRActionVerifyRequestDtlResult __IVRActionVerifyRequestDtlResult;
        public GetIVRActionVerifyRequestDtlResult IVRActionVerifyRequestDtlResult {
            get {
                if (__IVRActionVerifyRequestDtlResult == null) {
                    __IVRActionVerifyRequestDtlResult = new GetIVRActionVerifyRequestDtlResult();
                    __IVRActionVerifyRequestDtlResult.PropertyChanged += IVRActionVerifyRequestDtlResult_PropertyChanged;
                }
                return __IVRActionVerifyRequestDtlResult;
            }
            set {
                Set(() => IVRActionVerifyRequestDtlResult, ref __IVRActionVerifyRequestDtlResult, value);
                if (__IVRActionVerifyRequestDtlResult != null) {
                    IVRActionVerifyRequestDtlResult.PropertyChanged -= IVRActionVerifyRequestDtlResult_PropertyChanged;
                    IVRActionVerifyRequestDtlResult.PropertyChanged += IVRActionVerifyRequestDtlResult_PropertyChanged;
                }
            }
        }

        public List<Option> CurrCodeLst {
            get {
                //公司匯率貨幣只有HKD和CNY兩種，所以寫死
                List<Option> _lst = new List<Option>();
                _lst.Add(new Option() { Title = "", Key = "" });
                _lst.Add(new Option() { Title = "HKD", Key = "HKD" });
                _lst.Add(new Option() { Title = "CNY", Key = "CNY" });
                return _lst;
            }
        }

        public List<Option> IVRCurrCodeOptLst {
            get {
                List<Option> _lst = new List<Option>();
                SysInfo.CurrencyList.Where(q => q.wCurrCodeAvailable == 'Y' & SysInfo.UcCompany.Where(c => c.wCompNo == LoginInfo.wCompNo).FirstOrDefault().wCurrCodeAvailable.Contains(q.wCurrCode)).ToList().ForEach(r => _lst.Add(new Option() { Title = r.wCName, Key = r.wCurrCode }));//2018-08-10改用場館貨幣
                return _lst;
            }
        }
        #endregion

        #region ICommand
        private ICommand _AddActionCommand;
        public ICommand AddActionCommand {
            get {
                if (_AddActionCommand == null) {

                    _AddActionCommand = new RelayCommand(OnAddActionCommand);

                }
                return _AddActionCommand;
            }
        }

        private ICommand _SubmitCommand;
        public ICommand SubmitCommand {
            get {
                if (_SubmitCommand == null) {

                    _SubmitCommand = new RelayCommand(OnSubmitCommand);

                }
                return _SubmitCommand;
            }
        }

        private ICommand _DelActionCommand;
        public ICommand DelActionCommand {
            get {
                if (_DelActionCommand == null) {

                    _DelActionCommand = new RelayCommand<GetIVRActionVerifyRequestDtlResult>((param) => OnDelActionCommand(param));

                }
                return _DelActionCommand;
            }
        }
        #endregion

        #region public functions
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.IVRACTIONVERIFYREQUEST;
            ModuleTitle = Lang.typeIVRACTIONVERIFYREQUEST_Core;
            TitleName = Lang.typeIVRACTIONVERIFYREQUEST_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            RegisterMessage();
            LoadData();
            base.Preload();
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            if (pActionType == "SUBMIT") {
                SaveData();
            }
        }
        #endregion

        #region private functions
        private void IVRActionVerifyRequestDtlResult_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wActionType":
                    if (IVRActionVerifyRequestDtlResult.wActionType == "TRANSFER") { //選擇轉賬的時候要控制不顯示Agent
                        VisAgent = Visibility.Visible;
                        VisRatio = Visibility.Collapsed;
                        VisIsTelebetOrEasyBet = Visibility.Collapsed;
                        VisIsCompRate = Visibility.Collapsed;
                    } else {
                        if (IVRActionVerifyRequestDtlResult.wActionType == "MARKER_ROLL" || IVRActionVerifyRequestDtlResult.wActionType == "CHIPB_ROLL") {
                            VisRatio = Visibility.Visible;
                            VisIsTelebetOrEasyBet = Visibility.Visible;

                            string[] _VisLoacation = { "korea", "australia", "australia_hkd" };//只有韓國和澳洲需要顯示
                            if (IVRActionVerifyRequestDtlResult.wActionType == "MARKER_ROLL" && _VisLoacation.Contains(LoginInfo.wLocation)) {
                                VisIsCompRate = Visibility.Visible;
                            } else {
                                VisIsCompRate = Visibility.Collapsed;
                            }

                            //一個Process只有一種佔成
                            if (IVRActionVerifyRequestDtlList.Where(s => s.wActionType == "MARKER_ROLL" && s.wActionType == "MARKER_ROLL").Any()) {
                                decimal? _ratio = IVRActionVerifyRequestDtlList.Where(s => s.wActionType == "MARKER_ROLL" && s.wActionType == "MARKER_ROLL").Select(s => s.wRatio).FirstOrDefault();
                                TxtRatio = _ratio == 0 ? null : _ratio;
                            }

                        } else {
                            VisRatio = Visibility.Collapsed;
                            VisIsTelebetOrEasyBet = Visibility.Collapsed;
                            VisIsCompRate = Visibility.Collapsed;
                        }
                        VisAgent = Visibility.Collapsed;
                        UcAgentCdToVM.wAgentCode = string.Empty;//因為只wAgentCodeIn會報ERROR,暫時加這個處理
                        UcAgentCdToVM.wAgentCodeIn = string.Empty;
                    }
                    break;
            }
        }
        private void OnAddActionCommand() {
            //check
            if ((TxtAmount ?? 0) <= 0) {
                ShowMessage(DialogType.Warning, Lang.global_msgErrAmountSmallerThanZero);
                return;
            }

            if (IsCompRate && (string.IsNullOrEmpty(IVRActionVerifyRequestDtlResult.wSourceCurrCode) || (TxtSourceAmount ?? 0) <= 0)) {
                ShowMessage(DialogType.Warning, Lang.global_msgMissData);
                return;
            }

            if (IVRActionVerifyRequestDtlResult.wActionType == "TRANSFER" && string.IsNullOrEmpty(UcAgentCdToVM.wAgentCodeIn)) {
                ShowMessage(DialogType.Warning, Lang.msgInfoPlsInput + Lang.wAgentCodeIn);
                return;
            }
            //2018-07-20 轉帳是可以一次REQUEST 多過一個戶口的, 所以取消這段代碼
            //if (IVRActionVerifyRequestDtlList.Where(s => s.wActionType == IVRActionVerifyRequestDtlResult.wActionType).Any()) {
            //    ShowMessage(DialogType.Warning, Lang.global_msgErrOneActionOnlyOneRecord);
            //    return;
            //}

            if (IVRActionVerifyRequestDtlResult.wActionType == "WITHDRAW" || IVRActionVerifyRequestDtlResult.wActionType == "TRANSFER") {
                if (IVRActionVerifyRequestDtlList.Where(s => s.wActionType != "WITHDRAW" && s.wActionType != "TRANSFER").Any()) {
                    ShowMessage(DialogType.Warning, Lang.global_msgErrWithdrawOrTransferNotWithMarkerOrOutAmt);
                    return;
                }
            } else {
                if (IVRActionVerifyRequestDtlList.Where(s => s.wActionType == "WITHDRAW" || s.wActionType == "TRANSFER").Any()) {
                    ShowMessage(DialogType.Warning, Lang.global_msgErrWithdrawOrTransferNotWithMarkerOrOutAmt);
                    return;
                }
            }


            IVRActionVerifyRequestDtlResult.wFrAgentCode_Display = UcAgentCdFrVM.wAgentCode_DisPlay;
            IVRActionVerifyRequestDtlResult.wFrAgentCName = UcAgentCdFrVM.wAgentCName;
            IVRActionVerifyRequestDtlResult.wToAgentCodeIn = UcAgentCdToVM.wAgentCodeIn;
            IVRActionVerifyRequestDtlResult.wToAgentCode_Display = UcAgentCdToVM.wAgentCode_DisPlay;
            IVRActionVerifyRequestDtlResult.wToAgentCName = UcAgentCdToVM.wAgentCName;
            IVRActionVerifyRequestDtlResult.wAmount = TxtAmount ?? 0;
            IVRActionVerifyRequestDtlResult.wRatio = TxtRatio ?? 0;
            IVRActionVerifyRequestDtlResult.wTranGuid = string.Empty;
            IVRActionVerifyRequestDtlResult.wSourceAmount = TxtSourceAmount ?? 0;
            IVRActionVerifyRequestDtlResult.wSeqNo = __curSeqNo;
            if (IVRActionVerifyRequestDtlResult.wActionType == "MARKER_ROLL" || IVRActionVerifyRequestDtlResult.wActionType == "CHIPB_ROLL") {
                IVRActionVerifyRequestDtlResult.wIsTeleBet = IsTelebetOrEasyBet ? "Y" : "N";

                //如果重新填了佔成,那整個Process都用最後一次的佔成
                if (IVRActionVerifyRequestDtlList.Where(s => s.wActionType == "MARKER_ROLL" && s.wActionType == "MARKER_ROLL").Any()) {
                    IVRActionVerifyRequestDtlList.Where(s => s.wActionType == "MARKER_ROLL" && s.wActionType == "MARKER_ROLL" && s.wRatio != (TxtRatio ?? 0)).ToList().ForEach(s => s.wRatio = (TxtRatio ?? 0));
                    RaiseLstProperty();
                }
            }
            IVRActionVerifyRequestDtlResult.RaiseActionStr();

            IVRActionVerifyRequestDtlList.Add(IVRActionVerifyRequestDtlResult);
            __curSeqNo = __curSeqNo + 1;

            ResetActionType(IVRActionVerifyRequestDtlResult.wActionType);
        }

        private void OnSubmitCommand() {
            if (string.IsNullOrEmpty(IVRLang)) {
                ShowMessage(DialogType.Warning, Lang.msgInfoPlsInput + Lang.wLangCd);
                return;
            }

            if (IVRActionVerifyRequestDtlList.Count == 0) {
                ShowMessage(DialogType.Warning, Lang.global_msgMissData);
                return;
            }

            //OP#21211 IVR語音行動認證優化
            if (!IVRActionVerifyRequestDtlList.Where(s => s.wActionType != "MARKER_ROLL").Any()) {
                Set_FunctionEvent("wActionType", "MARKER_ROLL", typeof(string));
            }

            __PageIVRLang = IVRLang;

            Check_ActionCodeProcess("SUBMIT", null);
        }

        private void OnDelActionCommand(GetIVRActionVerifyRequestDtlResult pParam) {
            IVRActionVerifyRequestDtlList.Remove(pParam);
            foreach (GetIVRActionVerifyRequestDtlResult temp in IVRActionVerifyRequestDtlList) {
                if (temp.wSeqNo > pParam.wSeqNo) {
                    temp.wSeqNo = temp.wSeqNo - 1;
                }
            }
            __curSeqNo = IVRActionVerifyRequestDtlList.Count == 0 ? 1 : IVRActionVerifyRequestDtlList.Max(s => s.wSeqNo) + 1;
        }

        private async void SaveData() {
            try {
                IsBusy = true;

                List<SetIVRActionVerifyRequestModel> _requestLst = new List<SetIVRActionVerifyRequestModel>();
                _requestLst.Add(new SetIVRActionVerifyRequestModel {
                    RowID = 0,
                    wCurDateTime = DateTime.UtcNow.AddHours(8),
                    wAgentCodeIn = UcAgentCdFrVM.wAgentCodeIn,
                    wTelExt_In = LoginInfo.TelExt == null ? string.Empty : LoginInfo.TelExt,//內線電話，在登錄的時候填
                    wGuid = __guid,
                    wLang = IVRLang,
                    wIsTeleBet = IsTelebetOrEasyBet ? "Y" : "N",
                    wStatus = "I",//狀態有I 確認中,S 成功,F 失敗
                    wUpdBy = base.UpdateUserRid ?? 0,
                    wUpdDt = DateTime.UtcNow.AddHours(8),
                    RecordState = "I"
                });

                List<SetIVRActionVerifyRequestDtlModel> _requestDtlLst = new List<SetIVRActionVerifyRequestDtlModel>();
                SetIVRActionVerifyRequestDtlModel _requestDtl = null;
                foreach (GetIVRActionVerifyRequestDtlResult temp in IVRActionVerifyRequestDtlList) {
                    _requestDtl = new SetIVRActionVerifyRequestDtlModel() {
                        RowID = 0,
                        wIVRActionVerifyRequestRid = 0,
                        wSeqNo = temp.wSeqNo,
                        wAgentCodeIn = temp.wToAgentCodeIn,
                        wActionType = temp.wActionType,
                        wCurrCode = temp.wCurrCode,
                        wAmount = temp.wAmount,
                        wRatio = temp.wRatio,
                        wTranGuid = temp.wTranGuid,
                        wSourceCurrCode = temp.wSourceCurrCode,
                        wSourceAmount = temp.wSourceAmount,
                        RecordState = "I"
                    };
                    _requestDtlLst.Add(_requestDtl);
                }

                ////2018-10-08 21393 APPS也需要語音行動認證
                bool _isAppSIP = false;
                if (SysInfo.CiscoOut != null && !string.IsNullOrEmpty(SysInfo.CiscoOut.Guid)) {
                    _isAppSIP = SysInfo.CiscoOut.IsAppSIP;
                } else if (SysInfo.CiscoIn != null && !string.IsNullOrEmpty(SysInfo.CiscoIn.Guid)) {
                    _isAppSIP = SysInfo.CiscoIn.IsAppSIP;
                } else if (SysInfo.CiscoIOU != null && !string.IsNullOrEmpty(SysInfo.CiscoIOU.Guid)) {
                    _isAppSIP = SysInfo.CiscoIOU.IsAppSIP;
                }

                SetProcessIVRActionVerifyRequestRt _rt = new SetProcessIVRActionVerifyRequestRt() {
                    pRequestLst = _requestLst.ToArray(),
                    pRequestDtlLst = _requestDtlLst.ToArray(),
                    pIsAppSIP = _isAppSIP,
                    bMainCompNo = LoginInfo.wCompMainNo,
                    bMainCageCodeIn = LoginInfo.wCageCodeIn,
                    bMainCounter = LoginInfo.wCounterMain,
                };


                SetProcessIVRActionVerifyRequestRp _rp = await __repository.SetProcessIVRActionVerifyRequestAsync(_rt);
                if (_rp.msg == "OK") { //|| _rp.msg == "Unable to connect to the remote server" 2018-08-03 14:49 Only For Demo  不要Push 重要*****
                    try {
                        if (_rp.wLst != null && _rp.wLst.Count() > 0) {
                            SetProcessIVRActionVerifyRequestResult _result = _rp.wLst.ToList().FirstOrDefault();
                            List<GetIVRActionVerifyRequestDtlResult> _dtlList = _rp.wDtlLst.ToList();
                            if (_dtlList != null && _dtlList.Count() > 0) {
                                foreach (var item in _dtlList) {
                                    GetIVRActionVerifyRequestDtlResult _seletedItem = IVRActionVerifyRequestDtlList.Where(s => s.wSeqNo == item.wSeqNo).FirstOrDefault();
                                    if (_seletedItem != null) {
                                        _seletedItem.RowID = item.RowID;
                                    }
                                }
                            }

                            __IVRActionVerifyRequestRID = _result.RowID ?? 0;
                            ShowMessage(DialogType.Information, Lang.txtWaitForApprove);

                            //2018-08-03 14:35 這一段Demo,  不要Push
                            //OnIVRActionVerifyRequestMessage(new IVRActionVerifyRequestMessage() { wGuid = __guid, wStatus = "S" });

                        } else {
                            __IVRActionVerifyRequestRID = 0;
                            IsBusy = false;
                            ShowMessage(DialogType.Error, Lang.global_msgFail);
                        }
                    } catch (Exception _ex) {
                        __IVRActionVerifyRequestRID = 0;
                        IsBusy = false;
                        ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _ex.Message);
                    }

                } else {
                    __IVRActionVerifyRequestRID = 0;
                    IsBusy = false;
                    ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rp.msg);
                }

            } finally {
                //IsBusy = false;
            }
        }

        private void LoadData() {
            if (ParamIn != null) {
                UcAgentCdFrVM.wAgentCodeIn = ((Model.ActionByModel)ParamIn).pAgentCodeIn;
                __PageAgentCodeIn = ((Model.ActionByModel)ParamIn).pAgentCodeIn;
                if (ParamIn.bData is string) {
                    IVRLang = ParamIn.bData.ToString();
                }

                __guid = ParamIn.bGuid;
            }
            Reset();
        }

        private void Reset() {
            VisAgent = Visibility.Collapsed;
            VisRatio = Visibility.Collapsed;
            VisIsTelebetOrEasyBet = Visibility.Collapsed;
            VisIsCompRate = Visibility.Collapsed;
            IsTelebetOrEasyBet = false;
            UcAgentCdToVM.wAgentCode = string.Empty;//因為只wAgentCodeIn會報ERROR,暫時加這個處理
            UcAgentCdToVM.wAgentCodeIn = string.Empty;
            TxtAmount = null;
            TxtRatio = null;
            TxtSourceAmount = null;

            IVRActionVerifyRequestDtlResult = new GetIVRActionVerifyRequestDtlResult();
            IVRActionVerifyRequestDtlResult.wActionType = "WITHDRAW";
            IVRActionVerifyRequestDtlResult.wToAgentCodeIn = string.Empty;
            IVRActionVerifyRequestDtlResult.wCurrCode = LoginInfo.wCurrCode;//默認登錄貨幣
            IVRActionVerifyRequestDtlResult.wSourceCurrCode = "";
        }

        private void ResetActionType(string pActionType) {
            UcAgentCdToVM.wAgentCode = string.Empty;//因為只wAgentCodeIn會報ERROR,暫時加這個處理
            UcAgentCdToVM.wAgentCodeIn = string.Empty;
            TxtAmount = null;
            if (pActionType != "MARKER_ROLL" && pActionType != "CHIPB_ROLL") {//一個Process只有一種佔成
                TxtRatio = null;
            }
            TxtSourceAmount = null;
            IVRActionVerifyRequestDtlResult = new GetIVRActionVerifyRequestDtlResult();
            IVRActionVerifyRequestDtlResult.wActionType = pActionType;//暫時不改動作
            IVRActionVerifyRequestDtlResult.wToAgentCodeIn = string.Empty;
            IVRActionVerifyRequestDtlResult.wCurrCode = LoginInfo.wCurrCode;//默認登錄貨幣
            IVRActionVerifyRequestDtlResult.wSourceCurrCode = "";
        }

        private void RaiseLstProperty() {
            foreach (GetIVRActionVerifyRequestDtlResult tempResult in IVRActionVerifyRequestDtlList) {
                tempResult.wIsTeleBet = IsTelebetOrEasyBet ? "Y" : "N";
                tempResult.RaiseActionStr();
            }
        }

        private void RegisterMessage() {
            Messenger.Default.Register<IVRActionVerifyRequestMessage>(this, OnIVRActionVerifyRequestMessage);

            Messenger.Default.Register<CiscoStatusMessage>(this, OnCiscoStatusMessage);
        }

        private void OnIVRActionVerifyRequestMessage(IVRActionVerifyRequestMessage pMsg) {
            Application.Current.Dispatcher.BeginInvoke(new Action(() => {
                try {
                    if (pMsg != null) {
                        if (pMsg.wGuid == __guid && __IVRActionVerifyRequestRID > 0) {
                            if (pMsg.wStatus == "S") {
                                if (!IsTelebetOrEasyBet) {
                                    foreach (GetIVRActionVerifyRequestDtlResult temp in IVRActionVerifyRequestDtlList) {
                                        if (temp.wRatio > 0) {
                                            //B數
                                            CreateFlowPopup("RollsMary.BPlay.dll", "RollsMary.BPlay.View.BPlayDtlView", ViewModelCode.BPLAY_DTL, new FlowModel() { bFlowCd = "BPlay", pBPlayRefNo = "0", bActionType = ActionType.INSERT }, new BPlayModel { bAgentCodeIn = UcAgentCdFrVM.wAgentCodeIn, wCapital = temp.wAmount, wCurrCode = temp.wCurrCode, wRatio = temp.wRatio, wSourceCurrCode = temp.wSourceCurrCode, wFmFunctionCd = "IVRACTIONVERIFYREQUEST" }, ActionType.INSERT);
                                        } else {
                                            //A數
                                            if (temp.wActionType == "WITHDRAW") { // 1.提取：WITHDRAW
                                                CreatePopup("RollsMary.Store.dll", "RollsMary.Store.View.FinancialCentreView", "FINANCIALCENTRE_RTN", new FinancialCentreModel {
                                                    bAgentCodeIn = UcAgentCdFrVM.wAgentCodeIn,
                                                    bFlowCd = "IVR_Chip_WithDrawal",
                                                    wIVRActionVerifyRequestDtlRid = temp.RowID,
                                                    wCurrCode = temp.wCurrCode,
                                                    wAmount = temp.wAmount,
                                                    wTranType = FinancialDisplayType.CHIP_B.ToString(),
                                                    pDisplayType = FinancialDisplayType.CHIP_B
                                                }, true, ActionType.NONE, false);
                                            } else if (temp.wActionType == "TRANSFER") { //2.轉賬：TRANSFER
                                                CreatePopup("RollsMary.Store.dll", "RollsMary.Store.View.FinancialCentreView", "FINANCIALCENTRE_RTN", new FinancialCentreModel {
                                                    bAgentCodeIn = UcAgentCdFrVM.wAgentCodeIn,
                                                    bFlowCd = "IVR_Chip_transfer",
                                                    wIVRActionVerifyRequestDtlRid = temp.RowID,
                                                    wCurrCode = temp.wCurrCode,
                                                    wAmount = temp.wAmount,
                                                    wTranType = FinancialDisplayType.CHIP_B.ToString(),
                                                    wPropsChipAgentCodeIn = temp.wToAgentCodeIn,
                                                    pDisplayType = FinancialDisplayType.CHIP_B,
                                                    wFinancialServiceType = "TRANSFER"
                                                }, true, ActionType.NONE, false);
                                            } else if (temp.wActionType == "MARKER_ROLL") { //3.出M:MARKER_ROLL
                                                CreatePopup("RollsMary.Marker.dll", "RollsMary.Marker.View.MarkerDtlV2View", ViewModelCode.MARKERDTLV2, new IVRActionVerifyRequestModel() { bAgentCodeIn = UcAgentCdFrVM.wAgentCodeIn, wAmount = temp.wAmount, wCurrCode = temp.wCurrCode, wSourceCurrCode = temp.wSourceCurrCode, wSourceAmount = temp.wSourceAmount, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.MARKERDTLV2 }, true, ActionType.INSERT);
                                            } else if (temp.wActionType == "CHIPB_ROLL") { //4.提卡 CHIPB_ROLL
                                                CreatePopup("RollsMary.Store.dll", "RollsMary.Store.View.FinancialCentreView", "FINANCIALCENTRE_RTN", new FinancialCentreModel {
                                                    bAgentCodeIn = UcAgentCdFrVM.wAgentCodeIn,
                                                    bFlowCd = "IVR_ChipB_Roll",
                                                    wIVRActionVerifyRequestDtlRid = temp.RowID,
                                                    wCurrCode = temp.wCurrCode,
                                                    wAmount = temp.wAmount,
                                                    wTranType = FinancialDisplayType.CHIP_B.ToString(),
                                                    pDisplayType = FinancialDisplayType.CHIP_B,
                                                }, true, ActionType.NONE, false);
                                            } else {
                                                // ShowMessage(DialogType.Error, Lang.global_msgError + ", Action=" + temp.wActionType);
                                            }
                                        }

                                    }
                                }

                                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                                IsBusy = false;
                                base.Run_CloseCommand();
                            } else if (pMsg.wStatus == "T") {
                                ShowMessage(DialogType.Error, Lang.IVRStatus_T);
                                IsBusy = false;
                            } else if (pMsg.wStatus == "W") {
                                ShowMessage(DialogType.Error, Lang.IVRStatus_W);
                                IsBusy = false;
                            } else if (pMsg.wStatus == "F") {
                                ShowMessage(DialogType.Error, Lang.IVRStatus_F);
                                IsBusy = false;
                            }
                        } else {
                            //ShowMessage(DialogType.Error, Lang.global_msgError + ",GUID=" + __guid ?? "" + ",pMsg.wGuid =" + pMsg.wGuid + ",RID=" + __IVRActionVerifyRequestRID);
                        }
                    } else {
                        //ShowMessage(DialogType.Error, Lang.global_msgError + ",pMsg IS NULL");
                    }
                } catch (Exception _ex) {
                    ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
                }
            }));
        }

        private void OnCiscoStatusMessage(CiscoStatusMessage pMessage) {
            if (pMessage.IsHandled)
                return;

            if (pMessage.Status == "1000") {
                IsBusy = false;
            }
        }

        #endregion
    }
}
