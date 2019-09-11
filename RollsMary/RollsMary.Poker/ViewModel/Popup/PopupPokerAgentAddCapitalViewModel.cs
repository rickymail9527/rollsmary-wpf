using RollsMary.Poker.PokerService;
using RollsMary.Poker.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Windows;

namespace RollsMary.Poker.ViewModel.Popup {
    public class PopupPokerAgentAddCapitalViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();
            if (_UcAgentCodeVM != null) {
                _UcAgentCodeVM.Reset();
                _UcAgentCodeVM = null;
            }
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupPokerAgentAddCapitalViewModel>(TypeKey);

        }

        #region private properties
        private PokerRepository __repositoryDb;
        #endregion

        #region Constructor
        public PopupPokerAgentAddCapitalViewModel() {
            __repositoryDb = new PokerRepository();

        }
        #endregion

        #region properties
        private RollsMary.Base.ViewModel.UserControls.UcAgentViewModel _UcAgentCodeVM;
        public RollsMary.Base.ViewModel.UserControls.UcAgentViewModel UcAgentCodeVM {
            get {
                //Load when using control
                if (_UcAgentCodeVM == null) {
                    _UcAgentCodeVM = new RollsMary.Base.ViewModel.UserControls.UcAgentViewModel(this.FunctionCd);
                    _UcAgentCodeVM.VisAgentCodeText = Visibility.Collapsed;
                    _UcAgentCodeVM.IsShowAgentRemark = false;
                }
                return _UcAgentCodeVM;
            }
        }

        private DataList<GetPokerTranAgentLstResult> __PokerTranAgentLst;

        public DataList<GetPokerTranAgentLstResult> PokerTranAgentLst {
            get {
                if (__PokerTranAgentLst == null) {
                    __PokerTranAgentLst = new DataList<GetPokerTranAgentLstResult>();
                }

                return __PokerTranAgentLst;
            }
        }

        //private GetPokerInsuranceTran_ByInsTranRIDResult __PokerInsuranceTranResult;
        //public GetPokerInsuranceTran_ByInsTranRIDResult PokerInsuranceTranResult { get { return __PokerInsuranceTranResult; } set { Set(() => PokerInsuranceTranResult, ref __PokerInsuranceTranResult, value); } }

        //private DataList<GetPokerInsuranceRatioResult> __PokerInsuranceRatioLst;
        //public DataList<GetPokerInsuranceRatioResult> PokerInsuranceRatioLst { get { return __PokerInsuranceRatioLst; } set { Set(() => PokerInsuranceRatioLst, ref __PokerInsuranceRatioLst, value); } }



        private List<Option> __AgentStageOptLst;
        public List<Option> AgentStageOptLst {
            get { return __AgentStageOptLst; }
            set {
                Set(() => AgentStageOptLst, ref __AgentStageOptLst, value);
            }
        }

        private string __wPokerPlayerStatus;
        public string wPokerPlayerStatus {
            get {

                return __wPokerPlayerStatus;
            }
            set {
                Set(() => wPokerPlayerStatus, ref __wPokerPlayerStatus, value);
                if (wPokerPlayerStatus != "ACTIVE") {
                    wPokerAddedCapitalAmt_ByCard = 0;
                    wPokerAddedCapitalAmt_IOU = 0;
                    //wPokerChipAmt = 0;
                    wPokerAddedCapitalAmt_Cash = 0;
                }
                RaisePropertyChanged("IsSetToActive");
            }
        }

        private bool __IsSetToActive;
        public bool IsSetToActive {
            get {
                return __IsSetToActive = wPokerPlayerStatus != "ACTIVE" ? true : false;
            }
            set {
                Set(() => IsSetToActive, ref __IsSetToActive, value);
            }
        }






        private decimal __wPokerAddedCapitalAmt_ByCard;
        public decimal wPokerAddedCapitalAmt_ByCard {
            get {

                return __wPokerAddedCapitalAmt_ByCard;
            }
            set {
                Set(() => wPokerAddedCapitalAmt_ByCard, ref __wPokerAddedCapitalAmt_ByCard, value);
            }
        }

        private decimal __wPokerAddedCapitalAmt_IOU;
        public decimal wPokerAddedCapitalAmt_IOU {
            get {

                return __wPokerAddedCapitalAmt_IOU;
            }
            set {
                Set(() => wPokerAddedCapitalAmt_IOU, ref __wPokerAddedCapitalAmt_IOU, value);
            }
        }

        private decimal __wPokerAddedCapitalAmt_Cash;
        public decimal wPokerAddedCapitalAmt_Cash {
            get {

                return __wPokerAddedCapitalAmt_Cash;
            }
            set {
                Set(() => wPokerAddedCapitalAmt_Cash, ref __wPokerAddedCapitalAmt_Cash, value);
            }
        }

        private decimal __wPokerChipAmt;
        public decimal wPokerChipAmt {
            get {

                return __wPokerChipAmt;
            }
            set {
                Set(() => wPokerChipAmt, ref __wPokerChipAmt, value);
            }
        }

        private bool __IsNewPlayer;
        public bool IsNewPlayer {
            get {

                return __IsNewPlayer;
            }
            set {
                Set(() => IsNewPlayer, ref __IsNewPlayer, value);
            }
        }


        private bool __IsEditPlayer;
        public bool IsEditPlayer {
            get {

                return __IsEditPlayer;
            }
            set {
                Set(() => IsEditPlayer, ref __IsEditPlayer, value);
            }
        }

        private string __ViewModeTitle;
        public string ViewModeTitle {
            get {
                return __ViewModeTitle;
            }
            set {
                Set(() => ViewModeTitle, ref __ViewModeTitle, value);
            }
        }

        private Visibility __IsAddCapital = Visibility.Collapsed;
        public Visibility IsAddCapital {
            get { return __IsAddCapital; }
            set {
                Set(() => IsAddCapital, ref __IsAddCapital, value);
            }
        }

        private Visibility __IsShowChipAmt = Visibility.Collapsed;
        public Visibility IsShowChipAmt {
            get { return __IsShowChipAmt; }
            set {
                Set(() => IsShowChipAmt, ref __IsShowChipAmt, value);
            }
        }

        private Visibility __IsShowCapital_ByCard = Visibility.Visible;
        public Visibility IsShowCapital_ByCard {
            get { return __IsShowCapital_ByCard; }
            set {
                Set(() => IsShowCapital_ByCard, ref __IsShowCapital_ByCard, value);
            }
        }

        private Visibility __IsShowCapital_IOU = Visibility.Visible;
        public Visibility IsShowCapital_IOU {
            get { return __IsShowCapital_IOU; }
            set {
                Set(() => IsShowCapital_IOU, ref __IsShowCapital_IOU, value);
            }
        }

        //private decimal __wCapitalChipAmt;
        //public decimal wCapitalChipAmt {
        //    get {

        //        return __wCapitalChipAmt;
        //    }
        //    set {
        //        Set(() => wCapitalChipAmt, ref __wCapitalChipAmt, value);
        //    }
        //}

        //private decimal __wBalChipAmt;
        //public decimal wBalChipAmt {
        //    get {

        //        return __wBalChipAmt;
        //    }
        //    set {
        //        Set(() => wBalChipAmt, ref __wBalChipAmt, value);
        //    }
        //}

        //private decimal __wWinLossAmt;
        //public decimal wWinLossAmt {
        //    get {

        //        return __wWinLossAmt;
        //    }
        //    set {
        //        Set(() => wWinLossAmt, ref __wWinLossAmt, value);
        //    }
        //}


        //private bool __IsEnableBalChipAmtField;
        //public bool IsEnableBalChipAmtField {
        //    get {

        //        return __IsEnableBalChipAmtField;
        //    }
        //    set {
        //        Set(() => IsEnableBalChipAmtField, ref __IsEnableBalChipAmtField, value);
        //    }
        //}
        #endregion

        #region command
        //private ICommand __BalChipAmtChgCommand;
        //public ICommand BalChipAmtChgCommand {
        //    get {
        //        if (__BalChipAmtChgCommand == null) {
        //            __BalChipAmtChgCommand = new RelayCommand(() => OnBalChipAmtChgCommand());
        //        }
        //        return __BalChipAmtChgCommand;
        //    }
        //}
        #endregion

        #region public function
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.POPUPPOKERPLAYERADDCAPITAL;
            ModuleTitle = "";
            this.TitleName = "";
            base.Set_ViewModel();
        }

        public override void Preload() {

            LoadData();
            base.Preload();
        }

        public override bool Before_SaveCommand() {
            if (string.IsNullOrEmpty(UcAgentCodeVM.wAgentCodeIn)) {
                ShowMessage(DialogType.Caution, Lang.global_msgMissData);
                return false;
            }
            if (wPokerAddedCapitalAmt_ByCard < 0 || wPokerAddedCapitalAmt_IOU < 0 || wPokerAddedCapitalAmt_Cash < 0) {
                ShowMessage(DialogType.Caution, Lang.global_msgErrAmountSmallerThanZero);
                return false;
            }

            if (ParamIn.bData != null) {
                GetPokerTran_ByRowIDResult __PokerTranData = ParamIn.bData as GetPokerTran_ByRowIDResult;
                if (__PokerTranData.RecStage == "FINISHED" || __PokerTranData.RecStage == "PENDING") {
                    ShowMessage(DialogType.Caution, Lang.txtPokerErrorMsg_CannotAddPlayer);
                    return false;
                }
            }
            //if (wPokerPlayerStatus == "ACTIVE" && wPokerAddedCapitalAmt_ByCard == 0 && wPokerAddedCapitalAmt_IOU == 0 && wPokerAddedCapitalAmt_Cash == 0) {
            //    ShowMessage(DialogType.Caution, Lang.global_msgErrCannotBeZero);
            //    return false;
            //}
            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }

        #endregion

        #region private function

        //private void OnBalChipAmtChgCommand() {
        //    UpdateWinLoss();
        //}
        //private void UpdateWinLoss() {
        //    if (PokerInsuranceTranResult != null) {
        //        wWinLossAmt = wBalChipAmt - wCapitalChipAmt;
        //    }
        //}
        private async void LoadData() {
            IsBusy = true;
            try {
                var __obj = ParamIn.bData as GetPokerTranAgentLstResult;
                //GetPokerInsuranceTran_ByInsTranRIDRp _rp2 = new GetPokerInsuranceTran_ByInsTranRIDRp();
                GetPokerTranAgentLstRp _rp = await __repositoryDb.GetPokerTranAgentLstAsync(new GetPokerTranAgentLstRt() {
                    pPokerTranRID = (ParamIn == null) ? -1 : ParamIn.bRowID
                });
                //if (ParamIn.bRowID2 != 0) {
                //    _rp2 = await __repositoryDb.GetPokerInsuranceTran_ByInsTranRID(new GetPokerInsuranceTran_ByInsTranRIDRt {
                //        pPokerInsTranRID = (ParamIn == null) ? -1 : ParamIn.bRowID2
                //    });
                //    IsEnableBalChipAmtField = true;
                //} else {
                //    IsEnableBalChipAmtField = false;
                //}
                //GetPokerInsuranceRatioRp _rp3 = await __repositoryDb.GetPokerInsuranceRatioAsync(new GetPokerInsuranceRatioRt() {
                //    pPokerTranRID = (ParamIn == null) ? -1 : ParamIn.bRowID,

                //});

                if (ParamIn.bFunctionCd == "POPUPPOKERINSURANCEADDCAPITAL") {
                    IsNewPlayer = false;
                    if (__obj.RecStage == "ACTIVE") {
                        IsEditPlayer = false;
                    } else {
                        IsEditPlayer = true;
                    }
                    IsAddCapital = Visibility.Visible;
                    IsShowChipAmt = Visibility.Collapsed;
                    ViewModeTitle = Lang.typePOKERPLAYERADDCAPITAL_Core;
                    AgentStageOptLst = new List<Option>(RollsMary.Share.Global.OptionLst.Poker.AgentStageOptLst.Options_addPlayer);
                } else if (ParamIn.bFunctionCd == "POPUPPOKERPLAYERDTL" && ParamIn.bAgentCodeIn == "") {
                    IsNewPlayer = true;
                    IsEditPlayer = true;
                    IsAddCapital = Visibility.Collapsed;
                    IsShowChipAmt = Visibility.Visible;
                    ViewModeTitle = Lang.typePOKERPLAYERDTL_core;
                    AgentStageOptLst = new List<Option>(RollsMary.Share.Global.OptionLst.Poker.AgentStageOptLst.Options_addPlayer);
                } else if (ParamIn.bFunctionCd == "POPUPPOKERPLAYERDTL" && ParamIn.bAgentCodeIn != "") {
                    IsNewPlayer = false;
                    IsEditPlayer = true;
                    IsAddCapital = Visibility.Collapsed;
                    IsShowChipAmt = Visibility.Visible;
                    IsShowCapital_ByCard = Visibility.Collapsed;
                    IsShowCapital_IOU = Visibility.Collapsed;
                    ViewModeTitle = Lang.typePOKERPLAYERDTL_core;
                    AgentStageOptLst = new List<Option>(RollsMary.Share.Global.OptionLst.Poker.AgentStageOptLst.Options_addCapital);
                } else {
                    IsNewPlayer = false;
                    IsEditPlayer = false;
                    IsAddCapital = Visibility.Collapsed;
                    IsShowChipAmt = Visibility.Collapsed;
                    IsShowCapital_ByCard = Visibility.Collapsed;
                    IsShowCapital_IOU = Visibility.Collapsed;
                }
                if (_rp.msg == "OK") {
                    UcAgentCodeVM.wAgentCodeIn = ParamIn.bAgentCodeIn;
                    //PokerInsuranceRatioLst = new DataList<GetPokerInsuranceRatioResult>(_rp3.wLst);
                    __PokerTranAgentLst = new DataList<GetPokerTranAgentLstResult>(_rp.wLst);
                    if (ParamIn.bAgentCodeIn != "" && _rp.wRecordCount > 0) {
                        wPokerPlayerStatus = __PokerTranAgentLst.Where(x => x.AgentCodeIn == ParamIn.bAgentCodeIn).FirstOrDefault().RecStage;
                    }
                    //if (_rp2.msg == "OK") {
                    //    PokerInsuranceTranResult = _rp2.wResult;
                    //    wBalChipAmt = PokerInsuranceTranResult.CapitalChipAmt;
                    //    wCapitalChipAmt = PokerInsuranceTranResult.CapitalChipAmt;
                    //    wWinLossAmt = PokerInsuranceTranResult.WinLossAmt;
                    //}
                    if (IsNewPlayer) {
                        UcAgentCodeVM.wIsEnabled = true;
                    } else {
                        UcAgentCodeVM.wIsEnabled = false;
                    }

                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }


            } catch (Exception) {

                throw;

            } finally {
                IsBusy = false;

            }

        }

        private async void SaveData() {
            SetProcessPokerAddCapitalRequestRp PokeraddCapitalRp = new SetProcessPokerAddCapitalRequestRp();
            try {
                IsBusy = true;
                var __obj = ParamIn.bData as GetPokerTranAgentLstResult;
                SetProcessPokerAddCapitalRequestRt pRt = new SetProcessPokerAddCapitalRequestRt();
                List<PokerAddCapitalItem> Item = new List<PokerAddCapitalItem>();


                long PokerAgentRollRID = __obj == null ? 0 : __obj.PokerAgentRollRID ?? 0;


                Item.Add(new PokerAddCapitalItem {
                    RowID = 0,
                    PokerTranRID = ParamIn.bRowID,
                    PokaiAppRID = "",
                    AgentCodeIn = UcAgentCodeVM.wAgentCodeIn,
                    PokerAgentRollRID = PokerAgentRollRID,
                    RecStage = "ACTIVE",
                    CapitalType = "FUND_IN",
                    CapitalAmt = __wPokerAddedCapitalAmt_ByCard,
                    CapitalMAmt = __wPokerAddedCapitalAmt_IOU,
                    CapitalCashAmt = __wPokerAddedCapitalAmt_Cash,
                    ChipAmt = 0,
                    CompCommRate = 0,
                    AgentCommRate = 0,
                    UpdBy = base.UpdateUserRid ?? 0,
                    UUID = "",
                    HasIVR = "",
                    IVRPWD = "",
                });


                pRt.MainCompNo = LoginInfo.wCompNo;
                pRt.PokerAddCapitalList = Item.ToArray();

                PokeraddCapitalRp = await __repositoryDb.SetProcessPokerAddCapitalRequestAsync(pRt);


                if (PokeraddCapitalRp.msg == "OK") {
                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                    base.Run_CloseCommand(true);
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgCautionHeader + " - " + PokeraddCapitalRp.msg);
                }

            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + "/n" + _ex.Message);
            } finally {
                IsBusy = false;
                /* if (ParamIn.bFunctionCd == "POPUPPOKERPLAYERDTL" && ParamIn.bAgentCodeIn == "" && PokeraddCapitalRp.msg == "OK") {
                     ModelBase _param = new ModelBase() {
                         bActionType = ActionType.EDIT,
                         bFunctionCd = ViewModelCode.POPUPPOKERINSURANCETRAN,
                         bRowID = ParamIn.bRowID,
                         bRowID2 = ParamIn.bRowID2
                     };
                     CreatePopup(typeof(PopupPokerInsuranceTranEditView), _param.bFunctionCd, _param, true);
                 }*/
            }


            Run_CloseCommand(PopupResultType.Success);
        }
        #endregion

    }
}
