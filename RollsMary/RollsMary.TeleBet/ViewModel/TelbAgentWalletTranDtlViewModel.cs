using GalaSoft.MvvmLight.Command;
using GalaSoft.MvvmLight.Messaging;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using RollsMary.TeleBet.Service;
using RollsMary.TeleBet.TelebetService;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;
using System.Windows.Input;

namespace RollsMary.TeleBet.ViewModel {
    /// <summary>
    /// OP#17393 好E投錢包記錄
    /// </summary>
    public class TelbAgentWalletTranDtlViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            if (__ucAgentCdVM != null) {
                __ucAgentCdVM.PropertyChanged -= __ucAgentCdVM_PropertyChanged;
                __ucAgentCdVM.Cleanup();
            }
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<TelbAgentWalletTranDtlViewModel>(TypeKey);
        }
        #region private properties
        private ITelebetRepository _repository;
        private bool __InLoading = false;
        #endregion private properties

        #region Constructor
        public TelbAgentWalletTranDtlViewModel(ITelebetRepository pRepository) {
            _repository = pRepository;


        }


        #endregion

        #region getters and setters
        private GetTelebetAgentWalletTranByRowIDResult __TelebetAgentWalletTranByRowID;
        public GetTelebetAgentWalletTranByRowIDResult TelebetAgentWalletTranByRowID {
            get { return __TelebetAgentWalletTranByRowID; }
            set {
                Set(() => TelebetAgentWalletTranByRowID, ref __TelebetAgentWalletTranByRowID, value);
                if (TelebetAgentWalletTranByRowID != null) {
                    TelebetAgentWalletTranByRowID.PropertyChanged -= TelebetAgentWalletTranByRowID_PropertyChanged;
                    TelebetAgentWalletTranByRowID.PropertyChanged += TelebetAgentWalletTranByRowID_PropertyChanged;
                }
            }
        }

        private ObservableCollection<GetTelebetAgentWalletBalByAgentCodeInResult> __TelebetAgentWalletBalByAgentCodeIn;
        public ObservableCollection<GetTelebetAgentWalletBalByAgentCodeInResult> TelebetAgentWalletBalByAgentCodeIn {
            get { return __TelebetAgentWalletBalByAgentCodeIn; }
            set {
                Set(() => TelebetAgentWalletBalByAgentCodeIn, ref __TelebetAgentWalletBalByAgentCodeIn, value);
            }
        }

        private UcAgentViewModel __ucAgentCdVM;
        public UcAgentViewModel UcAgentCdVM {
            get {
                if (__ucAgentCdVM == null) {
                    __ucAgentCdVM = new UcAgentViewModel() { wIsEnabled = false };
                    __ucAgentCdVM.PropertyChanged -= __ucAgentCdVM_PropertyChanged;
                    __ucAgentCdVM.PropertyChanged += __ucAgentCdVM_PropertyChanged;
                }
                return __ucAgentCdVM;
            }
            set { Set(() => UcAgentCdVM, ref __ucAgentCdVM, value); }
        }


        public List<Option> TranTypeLst {
            get {
                return Share.Global.OptionLst.TelbAgentWalletTranTypeLst.Options;
            }
        }

        public List<Option> ActionTypeLst {
            get {
                return Share.Global.OptionLst.TelbAgentWalletActionTypeLst.Options;
            }
        }

        public List<Option> CapitalTypeLst {
            get {
                return Share.Global.OptionLst.TelbAgentWalletCapitalTypeLst.Options;
            }
        }

        public List<Option> CurrCodeLst {
            get {
                //改用 Share.Global.OptionLst.TelbAgentWalletCurrCodeLst.Options 顯示 20180518
                List<Option> _lst = new List<Option>();
                int _wCompNo = LoginInfo.wCompNo;

                //2018-09-13 OP#20969,好e投錢包管理貨幣
                if (_wCompNo == 30) {
                    _lst = Share.Global.OptionLst.CurrCodeLst.OptionsForComp30;
                } else if (LoginInfo.wLocation == "philippines") {
                    _lst = Share.Global.OptionLst.CurrCodeLst.OptionsForPHI;
                } else {
                    SysInfo.CurrencyList.Where(q => q.wCurrCodeAvailable == 'Y' & SysInfo.UcCompany.Where(c => c.wCompNo == _wCompNo).FirstOrDefault().wCurrCodeAvailable.Contains(q.wCurrCode)).ToList().ForEach(r => _lst.Add(new Option() { Title = r.wCName, Key = r.wCurrCode }));
                }
                return _lst;
                //因為Logout后登入不同的公司, 不能Refresh,所以不能從Share來讀取
                //  return Share.Global.OptionLst.TelbAgentWalletCurrCodeLst.Options;
            }
        }

        private List<Option> _StatusLst;
        public List<Option> StatusLst {
            get {
                // _StatusLst = Share.Global.OptionLst.TelbAgentWalletStatusLst.OptionsUnCom;
                return _StatusLst;
            }
            set { Set(() => StatusLst, ref _StatusLst, value); }
        }

        private long _RowID;
        public long RowID {
            get {
                return _RowID;
            }
            set { Set(() => RowID, ref _RowID, value); }
        }

        private bool _IsEditEnabled = true;
        public bool IsEditEnabled {
            get {
                return _IsEditEnabled;
            }
            set { Set(() => IsEditEnabled, ref _IsEditEnabled, value); }
        }

        private Visibility _VisCapitalTypeLst = Visibility.Visible;
        public Visibility VisCapitalTypeLst {
            get {
                return _VisCapitalTypeLst;
            }
            set { Set(() => VisCapitalTypeLst, ref _VisCapitalTypeLst, value); }
        }

        #endregion

        #region ICommand
        private ICommand _TranTypeChangedCommand;
        public ICommand TranTypeChangedCommand {
            get {
                if (_TranTypeChangedCommand == null) {

                    _TranTypeChangedCommand = new RelayCommand<object>(OnTranTypeChangedCommand);

                }
                return _TranTypeChangedCommand;
            }
        }

        private ICommand _OutAmountRatio0_PopPageCommand;
        public ICommand OutAmountRatio0_PopPageCommand {
            get {
                if (_OutAmountRatio0_PopPageCommand == null) {

                    _OutAmountRatio0_PopPageCommand = new RelayCommand<object>(OnOutAmountRatio0_PopPageCommand);

                }
                return _OutAmountRatio0_PopPageCommand;
            }
        }

        private ICommand _OutAmountRatio50_PopPageCommand;
        public ICommand OutAmountRatio50_PopPageCommand {
            get {
                if (_OutAmountRatio50_PopPageCommand == null) {

                    _OutAmountRatio50_PopPageCommand = new RelayCommand<object>(OnOutAmountRatio50_PopPageCommand);

                }
                return _OutAmountRatio50_PopPageCommand;
            }
        }

        private ICommand _OutAmountRatioX_PopPageCommand;
        public ICommand OutAmountRatioX_PopPageCommand {
            get {
                if (_OutAmountRatioX_PopPageCommand == null) {

                    _OutAmountRatioX_PopPageCommand = new RelayCommand<object>(OnOutAmountRatioX_PopPageCommand);

                }
                return _OutAmountRatioX_PopPageCommand;
            }
        }


        private ICommand _OutAmount_PopPageCommand;
        public ICommand OutAmount_PopPageCommand {
            get {
                if (_OutAmount_PopPageCommand == null) {

                    _OutAmount_PopPageCommand = new RelayCommand<object>(OnOutAmount_PopPageCommand);

                }
                return _OutAmount_PopPageCommand;
            }
        }

        private ICommand _WinLossAmount_PopPageCommand;
        public ICommand WinLossAmount_PopPageCommand {
            get {
                if (_WinLossAmount_PopPageCommand == null) {

                    _WinLossAmount_PopPageCommand = new RelayCommand<object>(OnWinLossAmount_PopPageCommand);

                }
                return _WinLossAmount_PopPageCommand;
            }
        }
        #endregion

        #region public functions
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.TELBAGENTWALLETTRANDTL;
            ModuleTitle = Lang.typeTELBAGENTWALLETTRANDTL_Core;
            SetDtlTitleName(Lang.typeTELBAGENTWALLETTRANDTL_Core);
            base.Set_ViewModel();
        }

        public override void Preload() {

            if (ParamIn != null) {
                if (ParamIn is Model.EasyBetWalletModel) {
                    RowID = ((Model.EasyBetWalletModel)ParamIn).wTelebetWalletRowID;
                } else {
                    RowID = ParamIn.bRowID;
                }
                switch (ParamIn.bActionType) {
                    case ActionType.INSERT:
                        UcAgentCdVM.wIsEnabled = true;
                        break;
                    case ActionType.UPDATE:
                        UcAgentCdVM.wIsEnabled = false;
                        break;
                    default:
                        break;
                }
            }
            LoadData();
            base.Preload();
        }

        public override bool Before_SaveCommand() {
            if (string.IsNullOrEmpty(UcAgentCdVM.wAgentCodeIn)) {
                ShowMessage(DialogType.Warning, Lang.msgInfoPlsInput + Lang.wAgentCodeIn);
                return false;
            }
            if (TelebetAgentWalletTranByRowID.wAmount == 0) {
                ShowMessage(DialogType.Warning, Lang.msgInfoPlsInput + Lang.wAmount);
                return false;
            }
            if (TelebetAgentWalletTranByRowID.wAmount < 0) {
                ShowMessage(DialogType.Warning, Lang.wAmount + Lang.global_msgErrCannotBeNegativeOrZero);
                return false;
            }
            if (TelebetAgentWalletTranByRowID.wRatio < 0) {
                ShowMessage(DialogType.Warning, Lang.statusPlsSelect + Lang.txtProportion);
                return false;
            }

            //OP#20970, [好e投] 錢包提取金額必須為5千倍數或全部提取
            //if (TelebetAgentWalletTranByRowID.wTranType == "CR") {
            //    decimal remainAmount = 0;
            //    if (TelebetAgentWalletBalByAgentCodeIn != null) {
            //        remainAmount = TelebetAgentWalletBalByAgentCodeIn.Where(w => w.wCurrCode == TelebetAgentWalletTranByRowID.wCurrCode && w.wRatio == TelebetAgentWalletTranByRowID.wRatio).Sum(s => s.wRemainAmount) ?? 0;
            //    }
            //    if (remainAmount != TelebetAgentWalletTranByRowID.wAmount) {
            //        if ((TelebetAgentWalletTranByRowID.wAmount % 5000) != 0) {
            //            ShowMessage(DialogType.Warning, Lang.msgAmountMustMultipleOf5k);
            //            return false;
            //        }
            //    }
            //}

            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {

            TelebetAgentWalletTranByRowID.wAgentCodeIn = UcAgentCdVM.wAgentCodeIn;
            TelebetAgentWalletTranByRowID.wActionType = TelebetAgentWalletTranByRowID.wTranType == "CS" ? "CASH_IN" : "CASH_OUT";
            TelebetAgentWalletTranByRowID.wCapitalType = TelebetAgentWalletTranByRowID.wTranType == "CR" ? string.Empty : TelebetAgentWalletTranByRowID.wCapitalType;
            TelebetAgentWalletTranByRowID.wAuthBy = base.UpdateAuthRid ?? 0;
            TelebetAgentWalletTranByRowID.wUpdBy = base.UpdateUserRid ?? 0;
            TelebetAgentWalletTranByRowID.wUpdDt = DateTime.UtcNow.AddHours(8);

            if (TelebetAgentWalletTranByRowID.wTranType == "CR") {
                WithdrawData(TelebetAgentWalletTranByRowID);
            } else {
                SetProcessTelebetAgentWalletTran();
            }
            base.Run_SaveCommand();
        }


        public override void Run_CloseCommand(PopupResultType pResult) {
            if (TelebetAgentWalletTranByRowID != null && TelebetAgentWalletTranByRowID.wStatus == "O" && TelebetAgentWalletTranByRowID.wTranType != "CR") {
                CallFlow();
            } else {
                CallFlow(true);
            }
            base.Run_CloseCommand(pResult);
        }
        #endregion

        #region private
        private async void LoadData() {
            GetTelebetAgentWalletTranByRowIDRt _rt = new GetTelebetAgentWalletTranByRowIDRt() {
                pRowID = RowID
            };
            try {
                IsBusy = true;
                GetTelebetAgentWalletTranByRowIDRp _rp = await _repository.GetTelebetAgentWalletTranByRowIDAsync(_rt);
                if (_rp.msg == "OK") {
                    if (_rp.wLst.Count() > 0) {
                        TelebetAgentWalletTranByRowID = _rp.wLst.FirstOrDefault();
                        TelebetAgentWalletTranByRowID.RecordState = "U";
                        UcAgentCdVM.wAgentCodeIn = TelebetAgentWalletTranByRowID.wAgentCodeIn;
                        IsEditEnabled = TelebetAgentWalletTranByRowID.wStatus == "C" ? false : true;
                        TelebetAgentWalletTranByRowID.SetOrgValue();

                    } else {
                        TelebetAgentWalletTranByRowID = new GetTelebetAgentWalletTranByRowIDResult();
                        char _shift = ' ';
                        char.TryParse(LoginInfo.wInputShift, out _shift);
                        TelebetAgentWalletTranByRowID.RowID = 0;
                        TelebetAgentWalletTranByRowID.wShift = _shift;
                        TelebetAgentWalletTranByRowID.wDate = LoginInfo.wInputDate ?? DateTime.UtcNow.AddHours(8);
                        TelebetAgentWalletTranByRowID.wCompNo = LoginInfo.wCompNo;
                        TelebetAgentWalletTranByRowID.wCageCodeIn = LoginInfo.wCageCodeIn;
                        TelebetAgentWalletTranByRowID.wGuid = "";//GenGuid("TelebetAgentWalletTran");改成在db gen
                        TelebetAgentWalletTranByRowID.wChipGuid = "";
                        TelebetAgentWalletTranByRowID.wIOUGuid = "";
                        TelebetAgentWalletTranByRowID.wType = "CAPITAL";
                        TelebetAgentWalletTranByRowID.wTranType = TranTypeLst.Select(s => s.Key).FirstOrDefault();
                        TelebetAgentWalletTranByRowID.wStatus = "O";
                        TelebetAgentWalletTranByRowID.wCapitalType = CapitalTypeLst.Select(s => s.Key).FirstOrDefault();
                        TelebetAgentWalletTranByRowID.wActionType = ActionTypeLst.Select(s => s.Key).FirstOrDefault();
                        TelebetAgentWalletTranByRowID.wCurrCode = CurrCodeLst.Select(s => s.Key).FirstOrDefault();
                        TelebetAgentWalletTranByRowID.wRemark = "";
                        TelebetAgentWalletTranByRowID.wCurDateTime = DateTime.UtcNow.AddHours(8);
                        TelebetAgentWalletTranByRowID.RecordState = "I";
                    }


                    if (TelebetAgentWalletTranByRowID != null) {
                        //TelebetAgentWalletTranByRowID.PropertyChanged -= TelebetAgentWalletTranByRowID_PropertyChanged;
                        //TelebetAgentWalletTranByRowID.PropertyChanged += TelebetAgentWalletTranByRowID_PropertyChanged;
                        if (TelebetAgentWalletTranByRowID.wStatus == "C") {
                            StatusLst = Share.Global.OptionLst.TelbAgentWalletStatusLst.Options;
                        } else {
                            StatusLst = Share.Global.OptionLst.TelbAgentWalletStatusLst.OptionsUnCom;
                        }
                        SetVisCapitalTypeLst(TelebetAgentWalletTranByRowID.wTranType);
                    }

                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);

                }
            } finally {
                IsBusy = false;
            }
        }

        private async void SetProcessTelebetAgentWalletTran() {
            List<GetTelebetAgentWalletTranByRowIDResult> _lst = new List<GetTelebetAgentWalletTranByRowIDResult>();
            _lst.Add(TelebetAgentWalletTranByRowID);
            SetProcessTelebetAgentWalletTranRt _rt = new SetProcessTelebetAgentWalletTranRt() {
                pData = _lst.ToArray(),
                bMainCompNo = LoginInfo.wCompMainNo
            };
            try {
                Set_CommandEnable(CommandLst.SaveCommand, false);
                IsBusy = true;
                SetProcessTelebetAgentWalletTranRp _rp = await _repository.SetProcessTelebetAgentWalletTranAsync(_rt);
                if (_rp.msg == "OK") {
                    TelebetAgentWalletTranByRowID.RowID = _rp.ReturnRowID;
                    ShowMessage(DialogType.Information, Lang.Msg_SaveSuccess);
                    Run_CloseCommand(PopupResultType.Success);//base.PopupClose(true);
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rp.msg);

                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + ex.Message);
            } finally {
                IsBusy = false;
                Set_CommandEnable(CommandLst.SaveCommand, true);
            }
        }
        private void TelebetAgentWalletTranByRowID_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wAmount":
                case "wRatio":
                    TelebetAgentWalletTranByRowID.RaiseAmountActualChanged();
                    break;
                case "wCurrCode":
                case "wTranType":
                    TelebetAgentWalletTranByRowID.wRatio = -1;
                    TelebetAgentWalletTranByRowID.RaiseRatioLstChanged();
                    break;
                default:
                    break;
            }
        }
        private void CallFlow(bool pIsClosed = false) {
            int _SpNextSeq = 2;
            if (TelebetAgentWalletTranByRowID.wCapitalType == "CHIPB") {
                _SpNextSeq = 3;
            }
            if (pIsClosed) {
                _SpNextSeq = 999;
            }

            if (IsFlow) {
                Set_FlowPage(new FlowModel() {
                    bFunctionCd = FunctionCd,
                    bFlowCd = FlowCd,
                    bActionType = ActionType.EDIT,
                    pAgentCodeIn = __ucAgentCdVM.wAgentCodeIn,
                    pTelebetWalletRowID = TelebetAgentWalletTranByRowID.RowID
                }, false//!(PageActionType == ActionType.INSERT)
                , _SpNextSeq);
            }
        }

        private async void WithdrawData(GetTelebetAgentWalletTranByRowIDResult pData) {
            try {
                Set_CommandEnable(CommandLst.SaveCommand, false);
                IsBusy = true;
                SetTelebetAgentWalletCashoutRt _rt = new SetTelebetAgentWalletCashoutRt() {
                    pData = new GetTelebetAgentWalletTranByRowIDResult[] { pData },
                    pAuthBy = base.UpdateAuthRid ?? 0,
                    pUpdBy = base.UpdateUserRid ?? 0,
                    bMainCompNo = LoginInfo.wCompMainNo,
                    bMainCageCodeIn = LoginInfo.wCageCodeIn,
                    bMainCounter = LoginInfo.wCounterMain,
                    pTryRun = 'Y',

                };


                SetTelebetAgentWalletCashoutRp _rp = await _repository.SetTelebetAgentWalletCashoutAsync(_rt);

                if (_rp.ErrCode == 0) {
                    TransferCentreModel pTCM = new TransferCentreModel();
                    TransferModel pTM = new TransferModel() { wFuncCd = "TELEBETAGENTWALLETCASHOUT" };
                    pTCM.pTM = pTM;
                    pTCM.TransferCentreResult = new System.Collections.ObjectModel.ObservableCollection<Base.BaseService.SetTransferCentreResult>();

                    if (_rp.wLst != null) {
                        _rp.wLst.ToList().ForEach(e => pTCM.TransferCentreResult.Add(e.CastWithPropertyNames<Base.BaseService.SetTransferCentreResult>()));
                    }

                    bool rtn = CreatePopup(typeof(RollsMary.Base.View.Popup.PopupTransferCentreView), "TELEBETAGENTWALLETCASHOUT", pTCM);

                    pTCM.pTM.wAuthBy = base.UpdateAuthRid ?? 0;

                    if (rtn) {
                        _rt.pAuthBy = base.UpdateAuthRid ?? 0;
                        _rt.pTryRun = 'N';
                        SetTelebetAgentWalletCashoutRp _rp_Confirm = await _repository.SetTelebetAgentWalletCashoutAsync(_rt);

                        if (_rp_Confirm.ErrCode == 0) {
                            SendExchangeSMS(_rp_Confirm.wGUID);
                            SendTelbAgentWalletSMS(pData.wAgentCodeIn, _rp_Confirm.wGUID);
                            ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                            Run_CloseCommand(PopupResultType.Success);
                        } else {

                            ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rp_Confirm.msg);
                        }

                    } else {
                        ShowMessage(DialogType.Information, Lang.global_btnCancel);
                    }


                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rp.msg);
                }

            } finally {
                IsBusy = false;
                Set_CommandEnable(CommandLst.SaveCommand, true);
            }
        }

        private void SendTelbAgentWalletSMS(string pAgentCodeIn, string pGuid) {
            if (SysInfo.GetLoginInfoSysParam("IS_ENABLE_SMS_TELB_AGENT_WALLET", "") == "Y") {
                List<Share.Models.SMS.SetSMSModel> smsModelList = new List<Share.Models.SMS.SetSMSModel>();

                Share.Models.SMS.SetSMSModel _smsModel = new Share.Models.SMS.SetSMSModel();
                _smsModel.wAgentCodeIn = pAgentCodeIn;
                _smsModel.SMSType = SMSTemplateType.SMS_TELB_AGENT_WALLET;
                _smsModel.MainCompNo = LoginInfo.wCompMainNo;
                _smsModel.ActionType = 'I';
                _smsModel.pGuid = pGuid;
                _smsModel.pUpdBy = base.UpdateUserRid ?? 0;
                smsModelList.Add(_smsModel);
                BaseSetSMS(smsModelList);
            }
        }

        private void OnTranTypeChangedCommand(object o) {
            if (o != null) {
                SetVisCapitalTypeLst(o.ToString());
            }
        }


        private void SetVisCapitalTypeLst(string tranType) {
            switch (tranType) {
                case "CR": //提款
                    VisCapitalTypeLst = Visibility.Collapsed;
                    break;
                case "CS":
                    VisCapitalTypeLst = Visibility.Visible;
                    break;
                default:
                    break;
            }
        }

        //OP#17393  好E投錢包記錄增加顯示戶口的貨幣,點數,佔成  20180517
        private async void LoadTelebetAgentWalletBalData() {
            if (string.IsNullOrEmpty(UcAgentCdVM.wAgentCodeIn)) {
                return;
            }
            GetTelebetAgentWalletBalByAgentCodeInRt _rt = new GetTelebetAgentWalletBalByAgentCodeInRt() {
                pAgentCodeIn = UcAgentCdVM.wAgentCodeIn,
            };

            try {
                IsBusy2 = true;
                GetTelebetAgentWalletBalByAgentCodeInRp _rp = await _repository.GetTelebetAgentWalletBalByAgentCodeInAsync(_rt);
                if (_rp.msg == "OK") {
                    if (_rp.wLst.Count() > 0) {
                        TelebetAgentWalletBalByAgentCodeIn = new ObservableCollection<GetTelebetAgentWalletBalByAgentCodeInResult>(_rp.wLst);
                        /*
                        List<GetTelebetAgentWalletBalByAgentCodeInResult> _lst = new List<GetTelebetAgentWalletBalByAgentCodeInResult>();
                        foreach (var currCode in _rp.wLst.GroupBy(g => g.wCurrCode).Select(s => s.Key).ToList()) {
                            _lst.Add(new GetTelebetAgentWalletBalByAgentCodeInResult() {
                                wAgentCodeIn = _rp.wLst.Select(s => s.wAgentCodeIn).FirstOrDefault(),
                                wCurrCode = currCode,
                                wInAmount_Ratio0 = _rp.wLst.Where(r => r.wCurrCode == currCode && r.wRatio == 0).Select(s => s.wInAmount).FirstOrDefault() ?? 0,
                                wOutAmount_Ratio0 = _rp.wLst.Where(r => r.wCurrCode == currCode && r.wRatio == 0).Select(s => s.wOutAmount).FirstOrDefault() ?? 0,
                                wRemainAmount_Ratio0 = _rp.wLst.Where(r => r.wCurrCode == currCode && r.wRatio == 0).Select(s => s.wRemainAmount).FirstOrDefault() ?? 0,

                                wInAmount_Ratio50 = _rp.wLst.Where(r => r.wCurrCode == currCode && r.wRatio == 50).Select(s => s.wInAmount).FirstOrDefault() ?? 0,
                                wOutAmount_Ratio50 = _rp.wLst.Where(r => r.wCurrCode == currCode && r.wRatio == 50).Select(s => s.wOutAmount).FirstOrDefault() ?? 0,
                                wRemainAmount_Ratio50 = _rp.wLst.Where(r => r.wCurrCode == currCode && r.wRatio == 50).Select(s => s.wRemainAmount).FirstOrDefault() ?? 0,

                                wInAmount_RatioX = _rp.wLst.Where(r => r.wCurrCode == currCode && ((r.wCurrCode == "CNY" && r.wRatio == 88) || (r.wCurrCode == "HKD" && r.wRatio == 86))).Select(s => s.wInAmount).FirstOrDefault() ?? 0,
                                wOutAmount_RatioX = _rp.wLst.Where(r => r.wCurrCode == currCode && ((r.wCurrCode == "CNY" && r.wRatio == 88) || (r.wCurrCode == "HKD" && r.wRatio == 86))).Select(s => s.wOutAmount).FirstOrDefault() ?? 0,
                                wRemainAmount_RatioX = _rp.wLst.Where(r => r.wCurrCode == currCode && ((r.wCurrCode == "CNY" && r.wRatio == 88) || (r.wCurrCode == "HKD" && r.wRatio == 86))).Select(s => s.wRemainAmount).FirstOrDefault() ?? 0

                            });

                        }

                        TelebetAgentWalletBalByAgentCodeIn = new ObservableCollection<GetTelebetAgentWalletBalByAgentCodeInResult>(_lst);
                        */
                    } else {
                        if (TelebetAgentWalletBalByAgentCodeIn != null) {
                            TelebetAgentWalletBalByAgentCodeIn.Clear();
                        }
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }
            } finally {
                IsBusy2 = false;
            }
        }

        //OP#17393  好E投錢包記錄增加顯示戶口的貨幣,點數,佔成  20180517
        private void __ucAgentCdVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wAgentCodeIn":
                    LoadTelebetAgentWalletBalData();

                    if (!string.IsNullOrEmpty(__ucAgentCdVM.wAgentCodeIn) && __ucAgentCdVM.wIsEnabled) {
                        Messenger.Default.Send(new TelbWalletTranToFlowModelMessage {
                            pFlowModel = new FlowModel() {
                                bFlowCd = "EasyBetWallet",
                                pTelebetWalletRowID = RowID,
                                pAgentCodeIn = __ucAgentCdVM.wAgentCodeIn,
                                bCompNo = LoginInfo.wCompNo,
                                bCageCodeIn = LoginInfo.wCageCodeIn,
                                bActionType = ParamIn.bActionType
                            }

                        });
                    }


                    break;
            }
        }


        private void OnOutAmountRatio0_PopPageCommand(object o) {
            if (o != null && o is GetTelebetAgentWalletBalByAgentCodeInResult) {
                GetTelebetAgentWalletBalByAgentCodeInResult _m = (GetTelebetAgentWalletBalByAgentCodeInResult)o;
                CreatePopupTelbWalletTranAmountInfo(_m, 0);
            }
        }

        private void OnOutAmountRatio50_PopPageCommand(object o) {
            if (o != null && o is GetTelebetAgentWalletBalByAgentCodeInResult) {
                GetTelebetAgentWalletBalByAgentCodeInResult _m = (GetTelebetAgentWalletBalByAgentCodeInResult)o;
                CreatePopupTelbWalletTranAmountInfo(_m, 50);
            }
        }
        private void OnOutAmountRatioX_PopPageCommand(object o) {
            if (o != null && o is GetTelebetAgentWalletBalByAgentCodeInResult) {
                GetTelebetAgentWalletBalByAgentCodeInResult _m = (GetTelebetAgentWalletBalByAgentCodeInResult)o;
                CreatePopupTelbWalletTranAmountInfo(_m, _m.wCurrCode == "CNY" ? 88 : 86);
            }
        }

        private void OnOutAmount_PopPageCommand(object o) {
            if (o != null && o is GetTelebetAgentWalletBalByAgentCodeInResult) {
                GetTelebetAgentWalletBalByAgentCodeInResult _m = (GetTelebetAgentWalletBalByAgentCodeInResult)o;
                CreatePopupTelbWalletTranAmountInfo(_m, _m.wRatio, "wOutAmount");
            }
        }

        private void OnWinLossAmount_PopPageCommand(object o) {
            if (o != null && o is GetTelebetAgentWalletBalByAgentCodeInResult) {
                GetTelebetAgentWalletBalByAgentCodeInResult _m = (GetTelebetAgentWalletBalByAgentCodeInResult)o;
                CreatePopupTelbWalletTranAmountInfo(_m, _m.wRatio, "wWinLossAmount");
            }
        }

        private void CreatePopupTelbWalletTranAmountInfo(GetTelebetAgentWalletBalByAgentCodeInResult m, decimal? ratio, string pType = "wOutAmount") {
            GetTelebetCustomerIDAmountInfoRt _rt = new GetTelebetCustomerIDAmountInfoRt() {
                pAgentCodeIn = m.wAgentCodeIn,
                pCurrCode = m.wCurrCode,
                pRatio = ratio
            };

            CreatePopup(typeof(View.Popup.PopupTelbWalletTranAmountInfoView), typeof(View.Popup.PopupTelbWalletTranAmountInfoView).Name, new ModelBase() {
                bData = _rt,
                bType = pType,
                bFunctionCd = ViewModelCode.TELBAGENTWALLETTRANDTL,
                bActionType = ActionType.SEARCH
            }, true, ActionType.SEARCH);

        }


        #endregion

    }
}
