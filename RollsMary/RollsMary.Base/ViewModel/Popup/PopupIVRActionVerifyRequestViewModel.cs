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
                    __UcAgentCdToVM = new UcAgentViewModel() { wAgentCodeText = Lang.txtTransferToAgent, IsShowAgentRemark = false };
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
                if (__VisIsTelebetOrEasyBet == Visibility.Collapsed) {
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
                    } else {
                        if (IVRActionVerifyRequestDtlResult.wActionType == "MARKER_ROLL" || IVRActionVerifyRequestDtlResult.wActionType == "CHIPB_ROLL") {
                            VisRatio = Visibility.Visible;
                            VisIsTelebetOrEasyBet = Visibility.Visible;
                        } else {
                            VisRatio = Visibility.Collapsed;
                            VisIsTelebetOrEasyBet = Visibility.Collapsed;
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
            IVRActionVerifyRequestDtlResult.wSeqNo = __curSeqNo;
            if (IVRActionVerifyRequestDtlResult.wActionType == "MARKER_ROLL" || IVRActionVerifyRequestDtlResult.wActionType == "CHIPB_ROLL") {
                IVRActionVerifyRequestDtlResult.wIsTeleBet = IsTelebetOrEasyBet ? "Y" : "N";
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
                        RecordState = "I"
                    };
                    _requestDtlLst.Add(_requestDtl);
                }

                SetProcessIVRActionVerifyRequestRt _rt = new SetProcessIVRActionVerifyRequestRt() {
                    pRequestLst = _requestLst.ToArray(),
                    pRequestDtlLst = _requestDtlLst.ToArray(),
                    bMainCompNo = LoginInfo.wCompMainNo,
                    bMainCageCodeIn = LoginInfo.wCageCodeIn,
                    bMainCounter = LoginInfo.wCounterMain,
                };


                SetProcessIVRActionVerifyRequestRp _rp = await __repository.SetProcessIVRActionVerifyRequestAsync(_rt);
                if (_rp.msg == "OK") {
                    if (_rp.wLst != null && _rp.wLst.Count() > 0) {
                        SetProcessIVRActionVerifyRequestResult _result = _rp.wLst.ToList().FirstOrDefault();
                        __IVRActionVerifyRequestRID = _result.RowID ?? 0;
                    } else {
                        __IVRActionVerifyRequestRID = 0;
                    }

                } else {
                    __IVRActionVerifyRequestRID = 0;
                    ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rp.msg);
                }

            } finally {
                //IsBusy = false;
            }
        }

        private void LoadData() {
            if (ParamIn != null) {
                UcAgentCdFrVM.wAgentCodeIn = ((Model.ActionByModel)ParamIn).pAgentCodeIn;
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
            IsTelebetOrEasyBet = false;
            UcAgentCdToVM.wAgentCode = string.Empty;//因為只wAgentCodeIn會報ERROR,暫時加這個處理
            UcAgentCdToVM.wAgentCodeIn = string.Empty;
            TxtAmount = null;
            TxtRatio = null;

            IVRActionVerifyRequestDtlResult = new GetIVRActionVerifyRequestDtlResult();
            IVRActionVerifyRequestDtlResult.wActionType = "WITHDRAW";
            IVRActionVerifyRequestDtlResult.wToAgentCodeIn = string.Empty;
            IVRActionVerifyRequestDtlResult.wCurrCode = "HKD";//默認顯示港幣
        }

        private void ResetActionType(string pActionType) {
            UcAgentCdToVM.wAgentCode = string.Empty;//因為只wAgentCodeIn會報ERROR,暫時加這個處理
            UcAgentCdToVM.wAgentCodeIn = string.Empty;
            TxtAmount = null;
            TxtRatio = null;
            IVRActionVerifyRequestDtlResult = new GetIVRActionVerifyRequestDtlResult();
            IVRActionVerifyRequestDtlResult.wActionType = pActionType;//暫時不改動作
            IVRActionVerifyRequestDtlResult.wToAgentCodeIn = string.Empty;
            IVRActionVerifyRequestDtlResult.wCurrCode = "HKD";//默認顯示港幣
        }

        private void RaiseLstProperty() {
            foreach (GetIVRActionVerifyRequestDtlResult tempResult in IVRActionVerifyRequestDtlList) {
                tempResult.wIsTeleBet = IsTelebetOrEasyBet ? "Y" : "N";
                tempResult.RaiseActionStr();
            }
        }

        private bool CreatePopupBPlay(string pAgentCodeIn, decimal pAmount, string pCurrCode, decimal pRatio) {
            bool _rtn = false;
            _rtn = CreateFlowPopup("RollsMary.BPlay.dll", "RollsMary.BPlay.View.BPlayDtlView", ViewModelCode.BPLAY_DTL, new FlowModel() { bFlowCd = "BPlay", pBPlayRefNo = "0", bActionType = ActionType.INSERT }, new BPlayModel { bAgentCodeIn = pAgentCodeIn, wCapital = pAmount, wCurrCode = pCurrCode, wRatio = pRatio, wFmFunctionCd = "IVRACTIONVERIFYREQUEST" }, ActionType.INSERT);
            return _rtn;
        }

        private bool CreatePageMarkerDtl(string pAgentCodeIn, decimal pAmount, string pCurrCode) {
            bool _rtn = false;
            if (SysInfo.GetLoginInfoSysParam("IS_ENABLE_MARKERV2", "") == "Y") {
                _rtn = CreatePopup("RollsMary.Marker.dll", "RollsMary.Marker.View.MarkerDtlV2View", ViewModelCode.MARKERDTLV2, new IVRActionVerifyRequestModel() { bAgentCodeIn = pAgentCodeIn, wAmount = pAmount, wCurrCode = pCurrCode, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.MARKERDTLV2 }, true, ActionType.INSERT);
            } else {
                _rtn = CreatePopup("RollsMary.Marker.dll", "RollsMary.Marker.View.MarkerDtlView", ViewModelCode.MARKERDTL, new IVRActionVerifyRequestModel() { bAgentCodeIn = pAgentCodeIn, wAmount = pAmount, wCurrCode = pCurrCode, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.MARKERDTL }, true, ActionType.INSERT);
            }
            return _rtn;
        }

        private void RegisterMessage() {
            Messenger.Default.Register<IVRActionVerifyRequestMessage>(this, OnIVRActionVerifyRequestMessage);
        }

        private void OnIVRActionVerifyRequestMessage(IVRActionVerifyRequestMessage pMsg) {
            if (pMsg != null) {
                if (pMsg.wGuid == __guid && pMsg.wStatus == "S" && __IVRActionVerifyRequestRID > 0) {
                    bool _isFlowCompleted = true;
                    if (!IsTelebetOrEasyBet) {//電投/好E投 不需要popup
                        foreach (GetIVRActionVerifyRequestDtlResult temp in IVRActionVerifyRequestDtlList) {

                            if (temp.wRatio > 0) {
                                //B數
                                if (!CreatePopupBPlay(UcAgentCdFrVM.wAgentCodeIn, temp.wAmount, temp.wCurrCode, temp.wRatio)) {
                                    _isFlowCompleted = false;
                                    break;
                                }
                            } else {
                                //A數
                                if (temp.wActionType == "WITHDRAW") { // 1.提取：WITHDRAW
                                    if (!CreatePopup("RollsMary.Store.dll", "RollsMary.Store.View.FinancialCentreView", "FINANCIALCENTRE_RTN", new FinancialCentreModel {
                                        bAgentCodeIn = UcAgentCdFrVM.wAgentCodeIn,
                                        bFlowCd = "IVR_Chip_WithDrawal",
                                        wCurrCode = temp.wCurrCode,
                                        wAmount = temp.wAmount,
                                        wTranType = FinancialDisplayType.CHIP_B.ToString(),
                                        pDisplayType = FinancialDisplayType.CHIP_B,
                                    }, true, ActionType.NONE, false)) {
                                        _isFlowCompleted = false;
                                        break;
                                    }
                                } else if (temp.wActionType == "TRANSFER") { //2.轉賬：TRANSFER
                                    if (!CreatePopup("RollsMary.Store.dll", "RollsMary.Store.View.FinancialCentreView", "FINANCIALCENTRE_RTN", new FinancialCentreModel {
                                        bAgentCodeIn = UcAgentCdFrVM.wAgentCodeIn,
                                        bFlowCd = "IVR_Chip_transfer",
                                        wCurrCode = temp.wCurrCode,
                                        wAmount = temp.wAmount,
                                        wTranType = FinancialDisplayType.CHIP_B.ToString(),
                                        wPropsChipAgentCodeIn = temp.wToAgentCodeIn,
                                        pDisplayType = FinancialDisplayType.CHIP_B,
                                        wFinancialServiceType = "TRANSFER"
                                    }, true, ActionType.NONE, false)) {
                                        _isFlowCompleted = false;
                                        break;
                                    }
                                } else if (temp.wActionType == "MARKER_ROLL") { //3.出M:MARKER_ROLL
                                    if (!CreatePageMarkerDtl(UcAgentCdFrVM.wAgentCodeIn, temp.wAmount, temp.wCurrCode)) {
                                        _isFlowCompleted = false;
                                        break;
                                    }
                                } else if (temp.wActionType == "CHIPB_ROLL") { //4.提卡 CHIPB_ROLL
                                    if (!CreatePopup("RollsMary.Store.dll", "RollsMary.Store.View.FinancialCentreView", "FINANCIALCENTRE_RTN", new FinancialCentreModel {
                                        bAgentCodeIn = UcAgentCdFrVM.wAgentCodeIn,
                                        bFlowCd = "IVR_ChipB_Roll",
                                        wCurrCode = temp.wCurrCode,
                                        wAmount = temp.wAmount,
                                        wTranType = FinancialDisplayType.CHIP_B.ToString(),
                                        pDisplayType = FinancialDisplayType.CHIP_B,
                                    }, true, ActionType.NONE, false)) {
                                        _isFlowCompleted = false;
                                        break;
                                    }
                                }
                            }

                        }
                    }

                    if (_isFlowCompleted) {
                        ReSaveData(__IVRActionVerifyRequestRID, "S");
                    }

                } else {
                    ReSaveData(__IVRActionVerifyRequestRID, "F");
                }
            }
        }

        private async void ReSaveData(long pRowID, string pStatus) {
            try {
                GetByRowIdRt _getByRowIdRt = new GetByRowIdRt() { RowID = pRowID };
                GetIVRActionVerifyRequestByRowIDRp _getIVRActionVerifyRequestByRowIDRp = await __repository.GetIVRActionVerifyRequestByRowIDAsync(_getByRowIdRt);
                if (_getIVRActionVerifyRequestByRowIDRp.msg == "OK") {
                    if (_getIVRActionVerifyRequestByRowIDRp.wLst != null) {
                        GetIVRActionVerifyRequestByRowIDResult _getResult = _getIVRActionVerifyRequestByRowIDRp.wLst;
                        _getResult.wStatus = pStatus;
                        _getResult.wUpdBy = base.UpdateUserRid ?? 0;
                        _getResult.RecordState = "U";
                        SetIVRActionVerifyRequestRt _setRt = new SetIVRActionVerifyRequestRt() { pData = new List<GetIVRActionVerifyRequestByRowIDResult>() { _getResult }.ToArray() };
                        SetIVRActionVerifyRequestRp _setRp = await __repository.SetIVRActionVerifyRequestAsync(_setRt);
                        if (_setRp.msg == "OK") {
                            if (pStatus == "S") {//失敗的話不做提示，界面不動
                                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                                base.Run_CloseCommand();
                            }
                        } else {
                            ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _setRp.msg);
                        }

                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _getIVRActionVerifyRequestByRowIDRp.msg);
                }
            } finally {
                IsBusy = false;
            }
        }

        #endregion
    }
}
