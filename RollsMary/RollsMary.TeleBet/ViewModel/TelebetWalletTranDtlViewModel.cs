using GalaSoft.MvvmLight.Command;
using GalaSoft.MvvmLight.Messaging;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using RollsMary.TeleBet.Service;
using RollsMary.TeleBet.TelebetService;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.ServiceModel.Description;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;

namespace RollsMary.TeleBet.ViewModel {
    /// <summary>
    /// 好E投錢包記錄V3
    /// </summary>
    public class TelebetWalletTranDtlViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            if (__ucAgentCdVM != null) {
                __ucAgentCdVM.PropertyChanged -= __ucAgentCdVM_PropertyChanged;
                __ucAgentCdVM.Cleanup();
            }
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<TelebetWalletTranDtlViewModel>(TypeKey);
        }

        #region private properties

        private ITelebetRepository _repository;
        private bool isOITLineRatio = false;

        #endregion private properties

        #region Constructor
        public TelebetWalletTranDtlViewModel(ITelebetRepository pRepository) {
            _repository = pRepository;
        }
        #endregion

        #region getters and setters
        private GetTelebetWalletTranByRowIDResult __TelebetWalletTranByRowID;
        public GetTelebetWalletTranByRowIDResult TelebetWalletTranByRowID {
            get { return __TelebetWalletTranByRowID; }
            set {
                Set(() => TelebetWalletTranByRowID, ref __TelebetWalletTranByRowID, value);
                if (TelebetWalletTranByRowID != null) {
                    TelebetWalletTranByRowID.PropertyChanged -= TelebetWalletTranByRowID_PropertyChanged;
                    TelebetWalletTranByRowID.PropertyChanged += TelebetWalletTranByRowID_PropertyChanged;
                }
            }
        }

        private ObservableCollection<GetTelebetWalletBalByAgentCodeInResult> __TelebetWalletBalByAgentCodeIn;
        public ObservableCollection<GetTelebetWalletBalByAgentCodeInResult> TelebetWalletBalByAgentCodeIn {
            get { return __TelebetWalletBalByAgentCodeIn; }
            set {
                Set(() => TelebetWalletBalByAgentCodeIn, ref __TelebetWalletBalByAgentCodeIn, value);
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

                //   if (_wCompNo == 30) {
                //       _lst = Share.Global.OptionLst.CurrCodeLst.OptionsForComp30;
                //   } else if (LoginInfo.wLocation == "philippines") {
                _lst = Share.Global.OptionLst.CurrCodeLst.OptionsAllForMTB;
                //   } else {
                //       SysInfo.CurrencyList.Where(q => q.wCurrCodeAvailable == 'Y' & SysInfo.UcCompany.Where(c => c.wCompNo == _wCompNo).FirstOrDefault().wCurrCodeAvailable.Contains(q.wCurrCode)).ToList().ForEach(r => _lst.Add(new Option() { Title = r.wCName, Key = r.wCurrCode }));
                //   }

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


        private Visibility _IsCashInVis = Visibility.Visible;
        public Visibility IsCashInVis {
            get {
                return _IsCashInVis;
            }
            set { Set(() => IsCashInVis, ref _IsCashInVis, value); }
        }

        private Visibility _IsCashOutVis = Visibility.Visible;
        public Visibility IsCashOutVis {
            get {
                return _IsCashOutVis;
            }
            set { Set(() => IsCashOutVis, ref _IsCashOutVis, value); }
        }

        private ICommand _PopupTelebetPointCalculatorCommand;
        public ICommand PopupTelebetPointCalculatorCommand {
            get {
                if (_PopupTelebetPointCalculatorCommand == null) {

                    _PopupTelebetPointCalculatorCommand = new RelayCommand<object>(OnPopupTelebetPointCalculatorCommand);

                }
                return _PopupTelebetPointCalculatorCommand;
            }
        }
        private bool _IsTranTypeEnabled = true;
        public bool IsTranTypeEnabled {
            get {
                return _IsTranTypeEnabled;
            }
            set { Set(() => IsTranTypeEnabled, ref _IsTranTypeEnabled, value); }
        }

        bool _IsRatioEnabled = true;
        public bool IsRatioEnabled {
            get {
                return _IsRatioEnabled;
            }
            set { Set(() => IsRatioEnabled, ref _IsRatioEnabled, value); }
        }



        private decimal _AmountWin = 0;
        public decimal AmountWin {
            get {
                return _AmountWin;
            }
            set {
                Set(() => AmountWin, ref _AmountWin, value);
                TelebetWalletTranByRowID.AmountWin = _AmountWin;
                OnAmountChange();
            }
        }



        private decimal _AmountCash = 0;
        public decimal AmountCash {
            get {
                return _AmountCash;
            }
            set {
                Set(() => AmountCash, ref _AmountCash, value);
                TelebetWalletTranByRowID.AmountCash = _AmountCash;
                OnAmountChange();
            }
        }

        private decimal _AmountMarker = 0;
        public decimal AmountMarker {
            get {
                return _AmountMarker;
            }
            set {
                Set(() => AmountMarker, ref _AmountMarker, value);
                TelebetWalletTranByRowID.AmountMarker = _AmountMarker;
                OnAmountChange();
            }
        }

        private ObservableCollection<GetMarkerListForOrderingResult> __TelebetMarkerListByAgentCodeIn;
        public ObservableCollection<GetMarkerListForOrderingResult> TelebetMarkerListByAgentCodeIn {
            get { return __TelebetMarkerListByAgentCodeIn; }
            set {
                Set(() => TelebetMarkerListByAgentCodeIn, ref __TelebetMarkerListByAgentCodeIn, value);
            }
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

        private ICommand _MoveUpCommand;
        public ICommand MoveUpCommand {
            get {
                if (_MoveUpCommand == null) {

                    _MoveUpCommand = new RelayCommand<GetMarkerListForOrderingResult>(OnMoveUpCommand);

                }
                return _MoveUpCommand;
            }
        }

        private ICommand _MoveDownCommand;
        public ICommand MoveDownCommand {
            get {
                if (_MoveDownCommand == null) {

                    _MoveDownCommand = new RelayCommand<GetMarkerListForOrderingResult>(OnMoveDownCommand);

                }
                return _MoveDownCommand;
            }
        }

        #endregion

        #region public functions
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.TELEBETWALLETTRANDTL;
            ModuleTitle = Lang.typeTELEBETWALLETTRANDTL_Core;
            SetDtlTitleName(Lang.typeTELEBETWALLETTRANDTL_Core);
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
            //decimal floorString = Math.Floor(TelebetWalletTranByRowID.Amount / 100);
            //decimal NonFloorString = TelebetWalletTranByRowID.Amount / 100;

            //bool IsAmountHaveTensDigit = floorString != NonFloorString;

            //if (IsAmountHaveTensDigit && TelebetWalletTranByRowID.TranType == "CR") {
            //    ShowMessage(DialogType.Warning, Lang.txtMTBAmountHaveTensDigit);
            //    return false;

            //}

            if (string.IsNullOrEmpty(TelebetWalletTranByRowID.CurrCode)) {
                ShowMessage(DialogType.Warning, Lang.global_msgInputCurrCode);
                return false;
            }

            if (string.IsNullOrEmpty(UcAgentCdVM.wAgentCodeIn)) {
                ShowMessage(DialogType.Warning, Lang.msgInfoPlsInput + Lang.wAgentCodeIn);
                return false;
            }

            if (TelebetWalletTranByRowID.Amount == 0) {
                ShowMessage(DialogType.Warning, Lang.msgInfoPlsInput + Lang.wAmount);
                return false;
            }
            if (TelebetWalletTranByRowID.Amount < 0) {
                ShowMessage(DialogType.Warning, Lang.wAmount + Lang.global_msgErrCannotBeNegativeOrZero);
                return false;
            }
            if (TelebetWalletTranByRowID.Ratio < 0) {
                ShowMessage(DialogType.Warning, Lang.statusPlsSelect + Lang.txtProportion);
                return false;
            }

            //OP#20970, [好e投] 錢包提取金額必須為5千倍數或全部提取
            //if (TelebetWalletTranByRowID.TranType == "CR") {
            //    decimal remainAmount = 0;
            //    if (TelebetWalletBalByAgentCodeIn != null) {
            //        remainAmount = TelebetWalletBalByAgentCodeIn.Where(w => w.CurrCode == TelebetWalletTranByRowID.CurrCode && w.Ratio == TelebetWalletTranByRowID.Ratio).Sum(s => s.RemainAmount) ?? 0;
            //    }
            //    if (remainAmount != TelebetWalletTranByRowID.Amount) {
            //        if ((TelebetWalletTranByRowID.Amount % 5000) != 0) {
            //            ShowMessage(DialogType.Warning, Lang.msgAmountMustMultipleOf5k);
            //            return false;
            //        }
            //    }
            //}

            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            TelebetWalletTranByRowID.AgentCodeIn = UcAgentCdVM.wAgentCodeIn;
            TelebetWalletTranByRowID.ActionType = TelebetWalletTranByRowID.TranType == "CS" ? "CASH_IN" : "CASH_OUT";
            TelebetWalletTranByRowID.CapitalType = TelebetWalletTranByRowID.TranType == "CR" ? string.Empty : TelebetWalletTranByRowID.CapitalType;
            TelebetWalletTranByRowID.AuthBy = base.UpdateAuthRid ?? 0;
            TelebetWalletTranByRowID.UpdBy = base.UpdateUserRid ?? 0;
            TelebetWalletTranByRowID.UpdDT = DateTime.UtcNow.AddHours(8);

            if (TelebetWalletTranByRowID.TranType == "CR") {
                WithdrawData(TelebetWalletTranByRowID, TelebetMarkerListByAgentCodeIn);
            } else {
                SetProcessTelebetWalletTran();
            }
            base.Run_SaveCommand();
        }

        public override void Run_CloseCommand(PopupResultType pResult) {
            if (TelebetWalletTranByRowID != null && TelebetWalletTranByRowID.SysStatus == "O" && TelebetWalletTranByRowID.TranType != "CR") {
                CallFlow();
            } else {
                CallFlow(true);
            }
            base.Run_CloseCommand(pResult);
        }
        #endregion

        #region private
        private async void LoadData() {
            GetTelebetWalletTranByRowIDRt _rt = new GetTelebetWalletTranByRowIDRt() {
                pRowID = RowID
            };
            try {
                IsBusy = true;
                GetTelebetWalletTranByRowIDRp _rp = await _repository.GetTelebetWalletTranByRowIDAsync(_rt);
                if (_rp.msg == "OK") {
                    if (_rp.wLst.Count() > 0) {
                        TelebetWalletTranByRowID = _rp.wLst.FirstOrDefault();
                        TelebetWalletTranByRowID.RecordState = "U";
                        UcAgentCdVM.wAgentCodeIn = TelebetWalletTranByRowID.AgentCodeIn;
                        IsRatioEnabled = IsTranTypeEnabled = IsEditEnabled = TelebetWalletTranByRowID.SysStatus == "C" ? false : true;

                        //已經被聯盟E城好E投出碼確認綁定了，不可以直接在這裡修改
                        //if (IsFlow && FlowCd != "SCMv3_EasyBet" && TelebetWalletTranByRowID.TelebetTranDtlRID > 0) {
                        //    IsRatioEnabled = IsTranTypeEnabled = IsEditEnabled = false;
                        //}
                        if (IsFlow && FlowCd != "MTBEasyBetRequest" && TelebetWalletTranByRowID.TelebetTranDtlRID > 0) {
                            IsRatioEnabled = IsTranTypeEnabled = IsEditEnabled = false;
                        }

                        if (IsFlow && (FlowCd == "SCMv3_EasyBet" || FlowCd == "MTBEasyBetRequest") && ParamIn.bData is GetTelebetTranFundInRequestResult) {
                            var _result = ParamIn.bData as GetTelebetTranFundInRequestResult;
                            IsTranTypeEnabled = false;
                            if (_result.RecType == "ADDCAPITAL") {//E城出碼加彩時不可以改Ratio
                                IsRatioEnabled = false;
                            }
                        }

                        TelebetWalletTranByRowID.SetOrgValue();

                    } else {
                        TelebetWalletTranByRowID = new GetTelebetWalletTranByRowIDResult();
                        char _shift = ' ';
                        char.TryParse(LoginInfo.wInputShift, out _shift);
                        TelebetWalletTranByRowID.RowID = 0;
                        TelebetWalletTranByRowID.CageShift = _shift;
                        TelebetWalletTranByRowID.CageDate = LoginInfo.wInputDate ?? DateTime.UtcNow.AddHours(8);
                        TelebetWalletTranByRowID.CompNo = LoginInfo.wCompNo;
                        TelebetWalletTranByRowID.CageCodeIn = LoginInfo.wCageCodeIn;
                        TelebetWalletTranByRowID.UUID = "";//GenGuid("TelebetAgentWalletTran");改成在db gen
                        TelebetWalletTranByRowID.UUIDChipB = "";
                        TelebetWalletTranByRowID.UUIDMarker = "";
                        TelebetWalletTranByRowID.StoreType = "CAPITAL";
                        TelebetWalletTranByRowID.TranType = TranTypeLst.Select(s => s.Key).FirstOrDefault();
                        TelebetWalletTranByRowID.SysStatus = "O";
                        TelebetWalletTranByRowID.CapitalType = CapitalTypeLst.Select(s => s.Key).FirstOrDefault();
                        TelebetWalletTranByRowID.ActionType = ActionTypeLst.Select(s => s.Key).FirstOrDefault();

                        TelebetWalletTranByRowID.Ratio = 0;
                        TelebetWalletTranByRowID.Remark = "";
                        TelebetWalletTranByRowID.CrtTimestamp = DateTime.UtcNow.AddHours(8);
                        TelebetWalletTranByRowID.RecordState = "I";

                        if (IsFlow && (FlowCd == "SCMv3_EasyBet" || FlowCd == "MTBEasyBetRequest") && ParamIn.bData is GetTelebetTranFundInRequestResult) {
                            var _result = ParamIn.bData as GetTelebetTranFundInRequestResult;
                            UcAgentCdVM.wAgentCodeIn = TelebetWalletTranByRowID.AgentCodeIn = _result.AgentCodeIn;
                            TelebetWalletTranByRowID.Amount = _result.Amount;
                            TelebetWalletTranByRowID.CurrCode = _result.CurrCode;
                            //if (TelebetWalletTranByRowID.RatioLst.Where(s => s.Key == _result.TelbBPlayRatio.ToString()).Any()) {
                            //  TelebetWalletTranByRowID.Ratio = _result.TelbBPlayRatio;//佔成要用電投客人的預設值
                            //}

                            IsTranTypeEnabled = false;
                            if (_result.RecType == "ADDCAPITAL") {//E城出碼加彩時不可以改Ratio
                                IsRatioEnabled = false;
                            }

                        } else {
                            TelebetWalletTranByRowID.CurrCode = "";// CurrCodeLst.Select(s => s.Key).FirstOrDefault();
                        }
                    }


                    if (TelebetWalletTranByRowID != null) {
                        if (TelebetWalletTranByRowID.SysStatus == "C") {
                            StatusLst = Share.Global.OptionLst.TelbAgentWalletStatusLst.Options;
                        } else {
                            StatusLst = Share.Global.OptionLst.TelbAgentWalletStatusLst.OptionsUnCom;
                        }
                        SetVisCapitalTypeLst(TelebetWalletTranByRowID.TranType);
                    }

                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);

                }

                //已經被聯盟E城好E投出碼確認綁定了，不可以Save
                //if (IsFlow && FlowCd != "SCMv3_EasyBet" && TelebetWalletTranByRowID.TelebetTranDtlRID > 0) {
                //    Set_CommandEnable(CommandLst.SaveCommand, false);
                //} else {
                //    Set_CommandEnable(CommandLst.SaveCommand, true, false);
                //}

                if (IsFlow && FlowCd != "MTBEasyBetRequest" && TelebetWalletTranByRowID.TelebetTranDtlRID > 0) {
                    Set_CommandEnable(CommandLst.SaveCommand, false);
                } else {
                    Set_CommandEnable(CommandLst.SaveCommand, true, false);
                }
                ReBinding_Command(CommandLst.SaveCommand);
            } finally {
                IsBusy = false;
            }
        }

        private async void SetProcessTelebetWalletTran() {
            if (IsFlow && (FlowCd == "SCMv3_EasyBet" || FlowCd == "MTBEasyBetRequest") && ParamIn != null && ParamIn.bData is GetTelebetTranFundInRequestResult && TelebetWalletTranByRowID.RecordState == "I") {
                GetTelebetTranFundInRequestResult _result = ParamIn.bData as GetTelebetTranFundInRequestResult;
                TelebetWalletTranByRowID.TelebetTranDtlRID = _result.RowID;
            }

            List<GetTelebetWalletTranByRowIDResult> _lst = new List<GetTelebetWalletTranByRowIDResult>();
            _lst.Add(TelebetWalletTranByRowID);
            SetProcessTelebetWalletTranRt _rt = new SetProcessTelebetWalletTranRt() {
                pData = _lst.ToArray(),
                bMainCompNo = LoginInfo.wCompMainNo
            };
            try {
                Set_CommandEnable(CommandLst.SaveCommand, false);
                IsBusy = true;
                SetProcessTelebetWalletTranRp _rp = await _repository.SetProcessTelebetWalletTranAsync(_rt);
                if (_rp.msg == "OK") {
                    TelebetWalletTranByRowID.RowID = _rp.ReturnRowID;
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

        private void TelebetWalletTranByRowID_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "Amount":
                case "Ratio":
                    TelebetWalletTranByRowID.RaiseAmountActualChanged();
                    break;
                case "CurrCode":
                case "TranType":
                    //check is OTI line and refresh ratio option                    

                    if (isOITLineRatio == true) {
                        TelebetWalletTranByRowID.SetOrgValue_ForAgentAC("O", "OIT");
                    } else {
                        TelebetWalletTranByRowID.SetOrgValue();
                    }
                    TelebetWalletTranByRowID.Ratio = 0;
                    TelebetWalletTranByRowID.RaiseRatioLstChanged();
                    break;
                default:
                    break;
            }
        }

        private void CallFlow(bool pIsClosed = false) {
            int _SpNextSeq = 2;
            if (TelebetWalletTranByRowID.CapitalType == "CHIPB") {
                _SpNextSeq = 3;
            }
            if (pIsClosed) {
                _SpNextSeq = 999;
            }

            if (IsFlow) {
                long _telebetTranDtlRowID = 0;
                string _type = string.Empty;
                if (ParamIn != null && ParamIn.bType == "SCMv3EasyBetApproval") {
                    GetTelebetTranFundInRequestResult _result = ParamIn.bData as GetTelebetTranFundInRequestResult;
                    _telebetTranDtlRowID = _result.RowID;
                    _type = "SCMv3EasyBetApproval";//因為出碼確認popup到好E投錢包管理整個flow完成之後要call一下sp和api，所以要加一個Type去判斷是否是出碼確認操作的

                }
                Set_FlowPage(new FlowModel() {
                    bFunctionCd = FunctionCd,
                    bFlowCd = FlowCd,
                    bActionType = ActionType.EDIT,
                    pAgentCodeIn = __ucAgentCdVM.wAgentCodeIn,
                    pTelebetWalletRowID = TelebetWalletTranByRowID.RowID,
                    pTelebetTranDtlRowID = TelebetWalletTranByRowID.TelebetTranDtlRID ?? 0
                }, false//!(PageActionType == ActionType.INSERT)
                , _SpNextSeq);
            }
        }

        private async void WithdrawData(GetTelebetWalletTranByRowIDResult pData, ObservableCollection<GetMarkerListForOrderingResult> pData2) {
            try {
                Set_CommandEnable(CommandLst.SaveCommand, false);
                IsBusy = true;
                SetTelebetWalletCashoutRt _rt = new SetTelebetWalletCashoutRt() {
                    pData = new GetTelebetWalletTranByRowIDResult[] { pData },
                    pData2 = pData2.ToArray(),
                    pAuthBy = base.UpdateAuthRid ?? 0,
                    pUpdBy = base.UpdateUserRid ?? 0,
                    bMainCompNo = LoginInfo.wCompMainNo,
                    bMainCageCodeIn = LoginInfo.wCageCodeIn,
                    bMainCounter = LoginInfo.wCounterMain,
                    pTryRun = 'Y',

                };


                SetTelebetWalletCashoutRp _rp = await _repository.SetTelebetWalletCashoutAsync(_rt);

                if (_rp.ErrCode == 0) {
                    TransferCentreModel pTCM = new TransferCentreModel();
                    TransferModel pTM = new TransferModel() { wFuncCd = "TELEBETWALLETCASHOUT" };
                    pTCM.pTM = pTM;
                    pTCM.TransferCentreResult = new System.Collections.ObjectModel.ObservableCollection<Base.BaseService.SetTransferCentreResult>();

                    if (_rp.wLst != null) {
                        _rp.wLst.ToList().ForEach(e => pTCM.TransferCentreResult.Add(new Base.BaseService.SetTransferCentreResult() {
                            TranID = e.TranID,
                            DtlID = e.DtlID,
                            wTranSeq = e.TranSeq,
                            wTranSubSeq = e.TranSubSeq,
                            wTransferTranType = e.TransferTranType,
                            wTranType = e.TranType,
                            wTransferType = e.TransferType,
                            wType = e.TranAmtType,
                            wStoreType = e.StoreType,
                            wRefNo = e.RefNo,
                            RowID = e.RowID,
                            wTranAgentCodeIn = e.TranAgentCodeIn,
                            wTranAgentCode = e.TranAgentCode,
                            wTranAgentCode_Display = e.TranAgentCode_Display,
                            wRelateAgentCodeIn = e.RelateAgentCodeIn,
                            wRelateAgentCode = e.RelateAgentCode,
                            wCompNo = e.CompNo,
                            wCompCName = e.CompCName,
                            wLocationGrp = e.LocationGrp,
                            wCageCodeIn = e.CageCodeIn,
                            wCageCName = e.CageCName,
                            wCounter = e.CounterCd,
                            wCurrCode = e.CurrCode,
                            wCurDateTime = e.CrtTimestamp,
                            wRemark = e.Remark,
                            wSysRemark = e.SysRemark,
                            wIsInternalTran = e.IsInternalTran,
                            wAmount = e.Amount,
                            wAmountHKD = e.AmountHKD,
                            wFxRate = e.FxRate,
                            wFxRateToHKD = e.FxRateToHKD,
                            wPenalty = e.Penalty,
                            wPenaltyHKD = e.PenaltyHKD,
                            wAction = e.ActionStatus,
                            wCustomerRID = e.CustomerRID,
                            wCustomer = e.Customer,
                            wPrtPage = e.PrtPage
                        }));
                    }

                    bool rtn = CreatePopup(typeof(RollsMary.Base.View.Popup.PopupTransferCentreView), "TELEBETWALLETCASHOUT", pTCM);

                    pTCM.pTM.wAuthBy = base.UpdateAuthRid ?? 0;

                    if (rtn) {
                        _rt.pAuthBy = base.UpdateAuthRid ?? 0;
                        _rt.pTryRun = 'N';
                        SetTelebetWalletCashoutRp _rp_Confirm = await _repository.SetTelebetWalletCashoutAsync(_rt);

                        if (_rp_Confirm.ErrCode == 0) {
                            SendExchangeSMS(_rp_Confirm.wUUID);
                            SendTelebetWalletSMS(pData.AgentCodeIn, _rp_Confirm.wUUID);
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

        private void SendTelebetWalletSMS(string pAgentCodeIn, string pGuid) {
            //if (SysInfo.GetLoginInfoSysParam("IS_ENABLE_SMS_TELB_AGENT_WALLET", "") == "Y") {   
            List<Share.Models.SMS.SetSMSModel> smsModelList = new List<Share.Models.SMS.SetSMSModel>();

            Share.Models.SMS.SetSMSModel _smsModel = new Share.Models.SMS.SetSMSModel();
            _smsModel.wAgentCodeIn = pAgentCodeIn;
            _smsModel.SMSType = SMSTemplateType.SMS_SCMV3_TELB_WALLET;
            _smsModel.MainCompNo = LoginInfo.wCompMainNo;
            _smsModel.ActionType = 'I';
            _smsModel.pGuid = pGuid;
            _smsModel.pUpdBy = base.UpdateUserRid ?? 0;
            smsModelList.Add(_smsModel);
            BaseSetSMS(smsModelList);
            //}
        }

        private void OnTranTypeChangedCommand(object o) {
            if (o != null) {
                SetVisCapitalTypeLst(o.ToString());
                TelebetWalletTranByRowID.Ratio = 0;
                AmountCash = 0;
                AmountMarker = 0;
                AmountWin = 0;
            }
        }


        private void SetVisCapitalTypeLst(string tranType) {
            switch (tranType) {
                case "CR": //提款
                    VisCapitalTypeLst = Visibility.Collapsed;
                    IsCashInVis = Visibility.Collapsed;

                    IsCashOutVis = Visibility.Visible;

                    break;
                case "CS":
                    VisCapitalTypeLst = Visibility.Visible;
                    IsCashInVis = Visibility.Visible;
                    IsCashOutVis = Visibility.Collapsed;
                    break;
                default:
                    break;
            }
        }


        //OP#17393  好E投錢包記錄增加顯示戶口的貨幣,點數,佔成  20180517
        private async void LoadTelebetWalletBalData() {
            if (string.IsNullOrEmpty(UcAgentCdVM.wAgentCodeIn)) {
                return;
            }
            GetTelebetWalletBalByAgentCodeInRt _rt = new GetTelebetWalletBalByAgentCodeInRt() {
                pAgentCodeIn = UcAgentCdVM.wAgentCodeIn,
            };

            try {
                IsBusy2 = true;
                GetTelebetWalletBalByAgentCodeInRp _rp = await _repository.GetTelebetWalletBalByAgentCodeInAsync(_rt);
                if (_rp.msg == "OK") {
                    if (_rp.wLst.Count() > 0) {
                        TelebetWalletBalByAgentCodeIn = new ObservableCollection<GetTelebetWalletBalByAgentCodeInResult>(_rp.wLst.Where(a => a.Ratio == 0));
                    } else {
                        if (TelebetWalletBalByAgentCodeIn != null) {
                            TelebetWalletBalByAgentCodeIn.Clear();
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

        //OP#1016  add list to show all related Marker  20231206
        private async void LoadTelebetWalletListData() {
            if (string.IsNullOrEmpty(UcAgentCdVM.wAgentCodeIn)) {
                return;
            }
            GetMarkerListForOrderingRt _rt = new GetMarkerListForOrderingRt() {
                pAgentCodeIn = UcAgentCdVM.wAgentCodeIn,
            };

            try {
                IsBusy = true;
                GetMarkerListForOrderingRp _rp = await _repository.GetMarkerListForOrderingAsync(_rt);
                if (_rp.msg == "OK") {
                    if (_rp.wLst.Count() > 0) {
                        TelebetMarkerListByAgentCodeIn = new ObservableCollection<GetMarkerListForOrderingResult>(_rp.wLst);
                    }
                    else {
                        if (TelebetMarkerListByAgentCodeIn != null) {
                            TelebetMarkerListByAgentCodeIn.Clear();
                        }
                        else {
                            TelebetMarkerListByAgentCodeIn = new ObservableCollection<GetMarkerListForOrderingResult>();
                        }
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                }
                else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }
            }
            finally {
                IsBusy = false;
            }
        }

        //OP#17393  好E投錢包記錄增加顯示戶口的貨幣,點數,佔成  20180517
        private void __ucAgentCdVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wAgentCodeIn":
                    LoadTelebetWalletBalData();
                    LoadTelebetWalletListData();
                    if (!string.IsNullOrEmpty(__ucAgentCdVM.wAgentCodeIn) && __ucAgentCdVM.wIsEnabled) {
                        Messenger.Default.Send(new TelbWalletTranToFlowModelMessage {
                            pFlowModel = new FlowModel() {
                                bFlowCd = FlowCd,//2018-11-14 R#52752  SCM V3 
                                pTelebetWalletRowID = RowID,
                                pAgentCodeIn = __ucAgentCdVM.wAgentCodeIn,
                                bCompNo = LoginInfo.wCompNo,
                                bCageCodeIn = LoginInfo.wCageCodeIn,
                                bActionType = ParamIn.bActionType,
                                //pTelebetTranDtlRowID = IsFlow && FlowCd != "SCMv3_EasyBet" ? (TelebetWalletTranByRowID.TelebetTranDtlRID ?? 0) : 0 //判斷是否已經被聯盟E城好E投出碼確認綁定了，如果綁定了左手邊的新增button不可用
                                pTelebetTranDtlRowID = IsFlow && FlowCd != "MTBEasyBetRequest" ? (TelebetWalletTranByRowID.TelebetTranDtlRID ?? 0) : 0 //判斷是否已經被聯盟E城好E投出碼確認綁定了，如果綁定了左手邊的新增button不可用
                            }
                        });

                        ////check is OTI line and refresh ratio option
                        //TelebetWalletTranByRowID.SetOrgValue_ForAgentAC(__ucAgentCdVM.AgentData.wLineGrp, __ucAgentCdVM.AgentData.wShareGrp);

                        //   TelebetWalletTranByRowID.Ratio = -1;
                        //    TelebetWalletTranByRowID.RaiseRatioLstChanged();

                        //if (__ucAgentCdVM.AgentData.wLineGrp == "O" && __ucAgentCdVM.AgentData.wShareGrp == "OIT") {
                        //    isOITLineRatio = true;
                        //} else {
                        //    isOITLineRatio = false;
                        //}
                    }
                    break;
            }
        }

        private void OnOutAmountRatio0_PopPageCommand(object o) {
            if (o != null && o is GetTelebetWalletBalByAgentCodeInResult) {
                GetTelebetWalletBalByAgentCodeInResult _m = (GetTelebetWalletBalByAgentCodeInResult)o;
                CreatePopupTelbWalletTranAmountInfo(_m, 0);
            }
        }

        private void OnOutAmountRatio50_PopPageCommand(object o) {
            if (o != null && o is GetTelebetWalletBalByAgentCodeInResult) {
                GetTelebetWalletBalByAgentCodeInResult _m = (GetTelebetWalletBalByAgentCodeInResult)o;
                CreatePopupTelbWalletTranAmountInfo(_m, 50);
            }
        }
        private void OnOutAmountRatioX_PopPageCommand(object o) {
            if (o != null && o is GetTelebetWalletBalByAgentCodeInResult) {
                GetTelebetWalletBalByAgentCodeInResult _m = (GetTelebetWalletBalByAgentCodeInResult)o;
                CreatePopupTelbWalletTranAmountInfo(_m, _m.CurrCode == "CNY" ? 88 : 86);
            }
        }

        private void OnOutAmount_PopPageCommand(object o) {
            if (o != null && o is GetTelebetWalletBalByAgentCodeInResult) {
                GetTelebetWalletBalByAgentCodeInResult _m = (GetTelebetWalletBalByAgentCodeInResult)o;
                CreatePopupTelbWalletTranAmountInfo(_m, _m.Ratio, "wOutAmount");
            }
        }

        private void OnWinLossAmount_PopPageCommand(object o) {
            if (o != null && o is GetTelebetWalletBalByAgentCodeInResult) {
                GetTelebetWalletBalByAgentCodeInResult _m = (GetTelebetWalletBalByAgentCodeInResult)o;
                CreatePopupTelbWalletTranAmountInfo(_m, _m.Ratio, "wWinLossAmount");
            }
        }

        private void CreatePopupTelbWalletTranAmountInfo(GetTelebetWalletBalByAgentCodeInResult m, decimal? ratio, string pType = "wOutAmount") {
            GetTelebetCustomerIDAmountInfoRt _rt = new GetTelebetCustomerIDAmountInfoRt() {
                pAgentCodeIn = m.AgentCodeIn,
                pCurrCode = m.CurrCode,
                pRatio = ratio
            };

            CreatePopup(typeof(View.Popup.PopupSCMv3TelbWalletTranView), typeof(View.Popup.PopupSCMv3TelbWalletTranView).Name, new ModelBase() {
                bData = _rt,
                bType = pType,
                bFunctionCd = ViewModelCode.TELEBETWALLETTRANDTL,
                bActionType = ActionType.SEARCH
            }, true, ActionType.SEARCH);
        }
        private void OnPopupTelebetPointCalculatorCommand(object o) {


            CreatePopup(typeof(View.Popup.PopupTelebetPointCalculatorView), ViewModelCode.TELEBEPOINTCALCULATOR, new ModelBase() {
            });
        }

        private void OnAmountChange() {
            TelebetWalletTranByRowID.Amount = TelebetWalletTranByRowID.AmountCash + TelebetWalletTranByRowID.AmountMarker + TelebetWalletTranByRowID.AmountWin;
        }

        //OP#1016  add command for order change 20231206
        private void OnMoveUpCommand(GetMarkerListForOrderingResult param) {
            if (param != null) {
                var indexno = TelebetMarkerListByAgentCodeIn.IndexOf(param);
                if (indexno != 0) {
                    TelebetMarkerListByAgentCodeIn.Move(indexno, indexno - 1);
                    OnRefreshOrder();
                }
            }
        }

        private void OnMoveDownCommand(GetMarkerListForOrderingResult param) {
            if (param != null) {
                var indexno = TelebetMarkerListByAgentCodeIn.IndexOf(param);
                if (indexno != TelebetMarkerListByAgentCodeIn.Count - 1) {
                    TelebetMarkerListByAgentCodeIn.Move(indexno, indexno + 1);
                    OnRefreshOrder();
                }
            }
        }

        private void OnRefreshOrder() {
            TelebetMarkerListByAgentCodeIn.Foreach(a => a.wOrder = TelebetMarkerListByAgentCodeIn.IndexOf(a) + 1);
        }
        #endregion
    }
}
