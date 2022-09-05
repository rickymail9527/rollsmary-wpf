using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using RollsMary.TeleBet.Service;
using RollsMary.TeleBet.TelebetService;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Input;


namespace RollsMary.TeleBet.ViewModel {
    public class SCMv3TelbApprovalInfoViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            if (__ucAgentCdVM != null) {
                __ucAgentCdVM.Cleanup();
            }
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<SCMv3TelbApprovalInfoViewModel>(TypeKey);
        }
        #region private properties
        private ITelebetRepository __repository;
        private string __orgOperateRefNo = string.Empty;
        #endregion private properties

        #region Constructor
        public SCMv3TelbApprovalInfoViewModel(ITelebetRepository pRepository) {
            __repository = pRepository;
        }


        #endregion

        #region getters and setters

        private List<Option> _RatioLst;
        public List<Option> RatioLst {

            get { return _RatioLst; }
            set {
                Set(() => RatioLst, ref _RatioLst, value);

            }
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


        private GetTelebetTranFundInRequestByRowIDResult __TelebetTranFundInRequestByRowID;
        public GetTelebetTranFundInRequestByRowIDResult TelebetTranFundInRequestByRowID {
            get {
                return __TelebetTranFundInRequestByRowID;
            }
            set {
                Set(() => TelebetTranFundInRequestByRowID, ref __TelebetTranFundInRequestByRowID, value);
                if (TelebetTranFundInRequestByRowID != null) {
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
                }
                return __ucAgentCdVM;
            }
            set { Set(() => UcAgentCdVM, ref __ucAgentCdVM, value); }
        }

        public List<Option> CapitalTypeLst {
            get {
                return Share.Global.OptionLst.TelbAgentWalletCapitalTypeLst.OptionsTelbAPlay;
            }
        }


        private long _RowID;
        public long RowID {
            get {
                return _RowID;
            }
            set { Set(() => RowID, ref _RowID, value); }
        }


        private string _CapitalType;
        public string CapitalType {
            get {
                return _CapitalType;
            }
            set {
                Set(() => CapitalType, ref _CapitalType, value);
                //2019-05-10  如果是"CHIPB_MARKER",則顯示卡錢、出M
                RaisePropertyChanged("IsShowAmountChipB_Marker");

            }
        }

        private bool _IsShowCapitalType;
        public bool IsShowCapitalType {
            get {
                return _IsShowCapitalType;
            }
            set { Set(() => IsShowCapitalType, ref _IsShowCapitalType, value); }
        }

        private bool _IsCapitalTypeEnabled;
        public bool IsCapitalTypeEnabled {
            get {
                return _IsCapitalTypeEnabled;
            }
            set { Set(() => IsCapitalTypeEnabled, ref _IsCapitalTypeEnabled, value); }
        }

        private bool _IsEnabledOperateRefNo;
        public bool IsEnabledOperateRefNo {
            get {
                return _IsEnabledOperateRefNo;
            }
            set { Set(() => IsEnabledOperateRefNo, ref _IsEnabledOperateRefNo, value); }
        }
        //2019-05-13  顯示卡錢和出M

        private decimal? _AmountChipB;
        public decimal? AmountChipB {
            get {
                return _AmountChipB;
            }
            set { Set(() => AmountChipB, ref _AmountChipB, value); }
        }
        private decimal? _AmountMarker;
        public decimal? AmountMarker {
            get {
                return _AmountMarker;
            }
            set { Set(() => AmountMarker, ref _AmountMarker, value); }
        }

        public bool IsShowAmountChipB_Marker {
            get { return CapitalType == "CHIPB_MARKER"; }
        }


        //public bool IsEnableRatio {
        //    get { return FlowCd == "MTB_APlay" ? TelebetTranFundInRequestByRowID.IsEnableRatio : false; }
        //}


        private bool _IsEnableRatio;
        public bool IsEnableRatio {
            get {
                return _IsEnableRatio;
            }
            set { Set(() => IsEnableRatio, ref _IsEnableRatio, value); }
        }


        private string _FlowCd = "";
        public string FlowCd {
            get {
                return _FlowCd;
            }
            set { Set(() => FlowCd, ref _FlowCd, value); }
        }


        #endregion

        #region public functions
        private void OnPopupTelebetPointCalculatorCommand(object o) {


            CreatePopup(typeof(View.Popup.PopupTelebetPointCalculatorView), ViewModelCode.TELEBEPOINTCALCULATOR, new ModelBase() {
            });
        }

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.SCMV3TELBAPPROVALINFO;
            ModuleTitle = Lang.typeSCMV3TELBAPPROVALINFO_Core;
            TitleName = ModuleTitle;
            //SetDtlTitleName(Lang.typeSCMV3TELBAPPROVALINFO_Core);
            base.Set_ViewModel();
        }

        public override void Preload() {

            if (ParamIn != null) {

                PopupAuthorized(null);
                if (ParamIn is Model.SCMv3TelbApprovalModel) {
                    //base.Authorized
                    //base.Authorized = null;
                    RowID = ((Model.SCMv3TelbApprovalModel)ParamIn).wTelebetTranDtlRowID;
                    FlowCd = ((Model.SCMv3TelbApprovalModel)ParamIn).bFlowCd;

                    IsShowCapitalType = ((Model.SCMv3TelbApprovalModel)ParamIn).bFlowCd == "MTB_APlay" ? true : false;
                    //IsShowCapitalType = ((Model.SCMv3TelbApprovalModel)ParamIn).bFlowCd == "SCMv3_APlay" ? true : false;
                    if (ParamIn.bData is GetTelebetTranFundInRequestByRowIDResult) {
                        TelebetTranFundInRequestByRowID = (GetTelebetTranFundInRequestByRowIDResult)ParamIn.bData;
                        UcAgentCdVM.wAgentCodeIn = TelebetTranFundInRequestByRowID.AgentCodeIn;
                        CapitalType = ((Model.SCMv3TelbApprovalModel)ParamIn).bFlowCd == "MTB_APlay" ? "CHIPB_MARKER" : TelebetTranFundInRequestByRowID.ActionType;
                        IsCapitalTypeEnabled = string.IsNullOrWhiteSpace(CapitalType);
                        IsEnableRatio = TelebetTranFundInRequestByRowID.IsEnableRatio;
                        AmountChipB = TelebetTranFundInRequestByRowID.AmountChipB;
                        AmountMarker = TelebetTranFundInRequestByRowID.AmountMarker;
                        __orgOperateRefNo = TelebetTranFundInRequestByRowID.OperateRefNo;
                        if (string.IsNullOrEmpty(__orgOperateRefNo)) {
                            IsEnabledOperateRefNo = true;
                        }
                        LoadTelebetWalletBalData();
                        if (LoginInfo.wLocation == "philippines") {
                            switch (TelebetTranFundInRequestByRowID.CurrCode) {
                                case "HKD":
                                    RatioLst = Share.Global.OptionLst.TelebetRatioOptLst.HKDRatioOptionsPHL;
                                    break;
                                case "PHP":
                                    RatioLst = Share.Global.OptionLst.TelebetRatioOptLst.PHPRatioOptionsPHL;
                                    break;
                                case "KRW":
                                    RatioLst = Share.Global.OptionLst.TelebetRatioOptLst.KRWRatioOptionsPHL;
                                    break;
                                case "UDC":
                                    RatioLst = Share.Global.OptionLst.TelebetRatioOptLst.USDRatioOptionsVNM;
                                    break;
                            }
                        } else {
                            switch (TelebetTranFundInRequestByRowID.CurrCode) {
                                case "HKD":
                                    RatioLst = Share.Global.OptionLst.TelebetRatioOptLst.HKDRatioOptionsVNM;
                                    break;
                                case "USD":
                                    RatioLst = Share.Global.OptionLst.TelebetRatioOptLst.USDRatioOptionsVNM;
                                    break;
                            }
                        }
                        //if (CapitalType == "CHIPB_MARKER") {

                        //} else {
                        //    AmountChipB = 0;
                        //    AmountMarker = 0;
                        //}
                    }

                    //不做限制,都可以Save
                    //if (((Model.SCMv3TelbApprovalModel)ParamIn).bFlowCd == "SCMv3_APlay") {
                    //    Set_CommandEnable(CommandLst.SaveCommand, string.IsNullOrWhiteSpace(CapitalType));
                    //} else {
                    ////2019-03-10 R#56560 修改 ：B數單加彩的話，讓Save Button可以按(按Save的作用是爲了跳過去，這個版面不做任何實質的Save)
                    //if (((Model.SCMv3TelbApprovalModel)ParamIn).RecType == "ADDCAPITAL") {
                    //    Set_CommandEnable(CommandLst.SaveCommand, true);
                    //} else {
                    //    Set_CommandEnable(CommandLst.SaveCommand, string.IsNullOrWhiteSpace(TelebetTranFundInRequestByRowID.BPlayRefNo));
                    //}
                    //}                 

                    ReBinding_Command(CommandLst.SaveCommand);
                } else {
                    RowID = ParamIn.bRowID;
                }
                UcAgentCdVM.wIsEnabled = false;
            }
            //LoadData();
            base.Preload();
        }

        public override bool Before_SaveCommand() {


            //if (ParamIn.bFlowCd == "SCMv3_APlay" && string.IsNullOrEmpty(CapitalType)) {
            if (ParamIn.bFlowCd == "MTB_APlay" && string.IsNullOrEmpty(CapitalType)) {
                ShowMessage(DialogType.Warning, Lang.txtChooseAction);
                return false;
            }

            //if (ParamIn.bFlowCd == "SCMv3_APlay" && CapitalType == "CHIPB_MARKER") {
            if (ParamIn.bFlowCd == "MTB_APlay" && CapitalType == "CHIPB_MARKER") {
                //Check金額是否一致
                if (TelebetTranFundInRequestByRowID.Amount != ((AmountChipB ?? 0) + (AmountMarker ?? 0))) {
                    ShowMessage(DialogType.Warning, Lang.msgErrorChipB_MarkerAmtNotMatch);
                    return false;
                }

            }


            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }


        public override void Run_CloseCommand(PopupResultType pResult) {
            CallFlow();
            base.Run_CloseCommand(pResult);
        }
        #endregion

        #region private
        //private async void LoadData() {
        //    GetTelebetTranFundInRequestByRowIDRt _rt = new GetTelebetTranFundInRequestByRowIDRt() {
        //        pTelebetTranDtlRowID = RowID
        //    };
        //    try {
        //        IsBusy = true;
        //        GetTelebetTranFundInRequestByRowIDRp _rp = await __repository.GetTelebetTranFundInRequestByRowIDAsync(_rt);
        //        if (_rp.msg == "OK") {
        //            if (_rp.wLst.Count() > 0) {
        //                TelebetTranFundInRequestByRowID = _rp.wLst.FirstOrDefault();
        //                UcAgentCdVM.wAgentCodeIn = TelebetTranFundInRequestByRowID.AgentCodeIn;
        //                CapitalType = TelebetTranFundInRequestByRowID.ActionType;
        //                IsCapitalTypeEnabled = string.IsNullOrWhiteSpace(CapitalType);
        //                __orgOperateRefNo = TelebetTranFundInRequestByRowID.OperateRefNo;
        //                if (string.IsNullOrEmpty(__orgOperateRefNo)) {
        //                    IsEnabledOperateRefNo = true;
        //                }

        //                if (ParamIn is Model.SCMv3TelbApprovalModel) {
        //                    if (((Model.SCMv3TelbApprovalModel)ParamIn).bFlowCd == "SCMv3_APlay") {
        //                        IsShowCapitalType = true;
        //                        Set_CommandEnable(CommandLst.SaveCommand, string.IsNullOrWhiteSpace(CapitalType));
        //                    } else {
        //                        Set_CommandEnable(CommandLst.SaveCommand, string.IsNullOrWhiteSpace(TelebetTranFundInRequestByRowID.BPlayRefNo));
        //                    }
        //                    ReBinding_Command(CommandLst.SaveCommand);
        //                }

        //            } else {
        //                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rp.msg);
        //            }

        //        } else {
        //            ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);

        //        }
        //    } finally {
        //        IsBusy = false;
        //    }
        //}

        private async void LoadTelebetWalletBalData() {
            if (string.IsNullOrEmpty(UcAgentCdVM.wAgentCodeIn)) {
                return;
            }
            GetTelebetWalletBalByAgentCodeInRt _rt = new GetTelebetWalletBalByAgentCodeInRt() {
                pAgentCodeIn = UcAgentCdVM.wAgentCodeIn,
            };

            try {
                IsBusy2 = true;
                GetTelebetWalletBalByAgentCodeInRp _rp = await __repository.GetTelebetWalletBalByAgentCodeInAsync(_rt);
                if (_rp.msg == "OK") {
                    if (_rp.wLst.Count() > 0) {
                        TelebetWalletBalByAgentCodeIn = new ObservableCollection<GetTelebetWalletBalByAgentCodeInResult>(_rp.wLst.Where(a => a.Ratio == 0 && a.CurrCode == TelebetTranFundInRequestByRowID.CurrCode));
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



        private async void SaveData() {
            try {
                IsBusy = true;
                //目前只有SCMv3_APlay才會Save 出碼類型, 卡錢金額, 出M金額
                //1.1  
                bool _isSaveExtOK = true;
                //if (ParamIn.bFlowCd == "SCMv3_APlay") {
                if (ParamIn.bFlowCd == "MTB_APlay") {
                    _isSaveExtOK = false; //Save成功後, 設置爲true,否則不讓過
                    //  2019-05-13   保存卡钱、出M数据
                    if (CapitalType == "CHIPB_MARKER") {
                        //頁面上填
                    } else if (CapitalType == "CHIPB") {
                        AmountChipB = TelebetTranFundInRequestByRowID.Amount;
                        AmountMarker = 0;
                    } else if (CapitalType == "MARKER") {
                        AmountChipB = 0;
                        AmountMarker = TelebetTranFundInRequestByRowID.Amount;
                    }
                    SetTelebetTranDtlExtRt _rtExt = new SetTelebetTranDtlExtRt() {
                        pTelebetTranDtlRID = TelebetTranFundInRequestByRowID.RowID,
                        pCapitalType = CapitalType,
                        pRatio = TelebetTranFundInRequestByRowID.Ratio,
                        pAmountChipB = AmountChipB ?? 0,
                        pAmountMarker = AmountMarker ?? 0,
                        pUpdBy = base.UpdateUserRid ?? 0

                    };
                    SetTelebetTranDtlExtRp _rtnExt = await __repository.SetTelebetTranDtlExtAsync(_rtExt);

                    if (_rtnExt.msg == "OK") {
                        //1.2  Save TelebetTranDtlExt
                        _isSaveExtOK = true;
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtnExt.msg);
                    }

                }

                if (_isSaveExtOK) { //通過上面的一步, 才會Close, 進入step(Run_CloseCommand)



                    if (string.IsNullOrEmpty(__orgOperateRefNo) && !string.IsNullOrEmpty(TelebetTranFundInRequestByRowID.OperateRefNo)) {

                        List<GetTelebetTranPlayTypeInfoListResult> _setListResult = new List<GetTelebetTranPlayTypeInfoListResult> {
                            new GetTelebetTranPlayTypeInfoListResult() {
                                RowID = 0,
                                AdmissionID = TelebetTranFundInRequestByRowID.AdmissionID,
                                PlayType = "OPERATE",
                                RefNo = TelebetTranFundInRequestByRowID.OperateRefNo,
                                RecordState = "I",
                                SysStatus = 'O'
                            }
                        };

                        SetProcessTelebetTranPlayTypeInfoRt _rt = new SetProcessTelebetTranPlayTypeInfoRt() {
                            pData = _setListResult.ToArray()
                        };
                        SetProcessTelebetTranPlayTypeInfoRp _rtn = await __repository.SetProcessTelebetTranPlayTypeInfoAsync(_rt);

                        if (_rtn.msg == "OK") {
                            //2.1 Save  OperateRefNo後, 直接進入下一個Step
                            Run_CloseCommand(PopupResultType.Success);
                        } else {
                            ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn.msg);
                        }
                    } else {
                        //2.2  OperateRefNo不需要Save時, 直接進入下一個Step
                        Run_CloseCommand(PopupResultType.Success);
                    }
                }


            } catch (System.Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _ex.InnerException);
            } finally {
                IsBusy = false;
            }

        }


        private void CallFlow(bool pIsClosed = false) {
            if (IsFlow) {
                /*
                2019-05-10  SCM V3 (OP#28265, [SCM] 電投出碼可以1次出碼, 兩種本金類型)
                FlowSet加了SeqNo 4~6特別處理, 不影響原來的, 所以如果是兩種類型, 直接跳到SeqNo = 4
                兩種類型的FlowSet
                Step 1(wSeq=4).. 綜合理財轉賬 wFinancialServiceType = 'TRANSFER', 
                Step 2(wSeq=5)..出M,   
                Step 3(wSeq=6). 綜合理財存錢 wFinancialServiceType = 'DEPOSIT'
                */
                int? _nextSeqNo = null;

                //if (CapitalType == "CHIPB_MARKER") {
                //    _nextSeqNo = 4;
                //}
                Set_FlowPage(new FlowModel() {
                    bFunctionCd = FunctionCd,
                    bFlowCd = FlowCd,
                    bActionType = ActionType.EDIT,
                    pAgentCodeIn = __ucAgentCdVM.wAgentCodeIn,
                    pTelebetTranDtlRowID = RowID,
                    bType = CapitalType,
                    pRecType = (ParamIn is Model.SCMv3TelbApprovalModel) ? ((Model.SCMv3TelbApprovalModel)ParamIn).RecType : ""
                }, false, _nextSeqNo);
            }
        }


        #endregion

    }
}
