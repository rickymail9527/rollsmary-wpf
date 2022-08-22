using RollsMary.Base.Model;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using RollsMary.TeleBet.Model;
using RollsMary.TeleBet.Service;
using RollsMary.TeleBet.TelebetService;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;

namespace RollsMary.TeleBet.ViewModel {
    public class MTBPointToAdmissionViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            if (__ucAgentCdVM != null) {
                __ucAgentCdVM.Cleanup();
            }
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<MTBPointToAdmissionViewModel>(TypeKey);
        }
        #region private properties
        private ITelebetRepository __repository;
        private string __orgOperateRefNo = string.Empty;
        #endregion private properties

        #region Constructor
        public MTBPointToAdmissionViewModel(ITelebetRepository pRepository) {
            __repository = pRepository;
        }


        #endregion

        #region getters and setters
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
        private MTBPointToAdmissionModel __MTBPointToAdmissionModel;
        public MTBPointToAdmissionModel MTBPointToAdmissionModel {
            get { return __MTBPointToAdmissionModel; }
            set {
                Set(() => MTBPointToAdmissionModel, ref __MTBPointToAdmissionModel, value);
            }
        }



        private ObservableCollection<GetTelebetWalletBalByAgentCodeInResult> __TelebetWalletBalByAgentCodeIn;
        public ObservableCollection<GetTelebetWalletBalByAgentCodeInResult> TelebetWalletBalByAgentCodeIn {
            get { return __TelebetWalletBalByAgentCodeIn; }
            set {
                Set(() => TelebetWalletBalByAgentCodeIn, ref __TelebetWalletBalByAgentCodeIn, value);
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

        #endregion

        #region public functions

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.MTBPOINTTOADMISSION;
            ModuleTitle = Lang.typeMTBPOINTTOADMISSION_Core;
            TitleName = ModuleTitle;
            base.Set_ViewModel();
        }

        public override void Preload() {

            if (ParamIn != null) {
                if (ParamIn is Model.MTBPointToAdmissionModel) {

                    MTBPointToAdmissionModel = (Model.MTBPointToAdmissionModel)ParamIn;
                    RowID = ((Model.MTBPointToAdmissionModel)ParamIn).TelebetTranDtlRowID;
                    IsShowCapitalType = ((Model.MTBPointToAdmissionModel)ParamIn).bFlowCd == "MTB_BPlay" ? true : false;



                    //      TelebetTranFundInRequestByRowID = (GetTelebetTranFundInRequestByRowIDResult)ParamIn.bData;
                    UcAgentCdVM.wAgentCodeIn = MTBPointToAdmissionModel.AgentCodeIn;
                    //      CapitalType = ((Model.MTBPointToAdmissionModel)ParamIn).bFlowCd == "MTB_BPlay" ? "CHIPB_MARKER" : TelebetTranFundInRequestByRowID.ActionType;

                    //       AmountChipB = TelebetTranFundInRequestByRowID.AmountChipB;
                    //                AmountMarker = TelebetTranFundInRequestByRowID.AmountMarker;
                    //              if (string.IsNullOrEmpty(__orgOperateRefNo)) {
                    //                IsEnabledOperateRefNo = true;
                    //          }

                    LoadTelebetWalletBalData();


                    ReBinding_Command(CommandLst.SaveCommand);
                } else {
                    RowID = ParamIn.bRowID;
                }
                UcAgentCdVM.wIsEnabled = false;
            }
            base.Preload();
        }

        public override bool Before_SaveCommand() {


            GetTelebetWalletBalByAgentCodeInResult walletBalDtl = TelebetWalletBalByAgentCodeIn.FirstOrDefault();


            if (TelebetWalletBalByAgentCodeIn.Count == 0) {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + Lang.msgNotEnoughBalance);
                return false;
            }
            if (MTBPointToAdmissionModel.AmountCash > 0 && MTBPointToAdmissionModel.AmountCash > (walletBalDtl.RemainAmountWin + walletBalDtl.RemainAmountCash)) {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + Lang.txtCashPoint + Lang.msgNotEnoughBalance);
                return false;
            }
            if (MTBPointToAdmissionModel.AmountMarker > 0 && MTBPointToAdmissionModel.AmountMarker > walletBalDtl.RemainAmountMarker) {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + Lang.txtMarkerPoint + Lang.msgNotEnoughBalance);
                return false;
            }
            //    //if (ParamIn.bFlowCd == "SCMv3_APlay" && string.IsNullOrEmpty(CapitalType)) {
            //    if (ParamIn.bFlowCd == "MTB_APlay" && string.IsNullOrEmpty(CapitalType)) {
            //        ShowMessage(DialogType.Warning, Lang.txtChooseAction);
            //        return false;
            //    }

            //    //if (ParamIn.bFlowCd == "SCMv3_APlay" && CapitalType == "CHIPB_MARKER") {
            //    if (ParamIn.bFlowCd == "MTB_APlay" && CapitalType == "CHIPB_MARKER") {
            //        //Check金額是否一致
            //        if (TelebetTranFundInRequestByRowID.Amount != ((AmountChipB ?? 0) + (AmountMarker ?? 0))) {
            //            ShowMessage(DialogType.Warning, Lang.msgErrorChipB_MarkerAmtNotMatch);
            //            return false;
            //        }

            //    }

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

        private async void SaveData() {
            try {
                IsBusy = true;

                SetMTBActionWalletFundInRt _rtExt = new SetMTBActionWalletFundInRt() {

                    pTelebetTranDtlRID = MTBPointToAdmissionModel.TelebetTranDtlRowID,
                    //pCapitalType = CapitalType,
                    pAmountChipB = MTBPointToAdmissionModel.AmountCash,// ?? 0,
                    pAmountMarker = MTBPointToAdmissionModel.AmountMarker,// ?? 0,
                    pUpdBy = base.UpdateUserRid ?? 0

                };
                SetMTBActionWalletFundInRp _rtnExt = await __repository.SetMTBActionWalletFundInAsync(_rtExt);
                //    _rtnExt.Wait();
                // SetTelebetTranDtlExtRp result = _rtnExt.Result;


                if (_rtnExt.ErrCode == 0) {
                    Run_CloseCommand();
                } else {

                    ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtnExt.msg);

                }

            } catch (System.Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _ex.InnerException);

            } finally {
                IsBusy = false;
            }

        }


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
                        TelebetWalletBalByAgentCodeIn = new ObservableCollection<GetTelebetWalletBalByAgentCodeInResult>(_rp.wLst.Where(a => a.CurrCode == MTBPointToAdmissionModel.CurrCode));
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



        private void CallFlow(bool pIsClosed = false) {
            if (IsFlow) {
                int? _nextSeqNo = null;

                Set_FlowPage(new FlowModel() {
                    bFunctionCd = FunctionCd,
                    bFlowCd = FlowCd,
                    bActionType = ActionType.EDIT,
                    pAgentCodeIn = __ucAgentCdVM.wAgentCodeIn,
                    pTelebetTranDtlRowID = RowID,
                    bType = CapitalType,
                    //   pRecType = (ParamIn is Model.MTBPointToAdmissionModel) ? ((Model.MTBPointToAdmissionModel)ParamIn).RecType : ""
                }, false, _nextSeqNo);
            }

        }


        #endregion

    }
}
