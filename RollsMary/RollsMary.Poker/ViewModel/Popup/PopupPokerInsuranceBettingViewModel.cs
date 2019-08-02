using GalaSoft.MvvmLight.Command;
using RollsMary.Poker.Service;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Windows;
using System.Windows.Input;

namespace RollsMary.Poker.ViewModel.Popup {
    public class PopupPokerInsuranceBettingViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();
            if (_UcAgentCodeVM != null) {
                _UcAgentCodeVM.Reset();
                _UcAgentCodeVM = null;
            }
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupPokerInsuranceBettingViewModel>(TypeKey);
        }


        #region private properties
        private PokerRepository __repositoryDb;


        #endregion

        #region Constructor
        public PopupPokerInsuranceBettingViewModel() {
            __repositoryDb = new PokerRepository();

        }
        #endregion

        #region properties
        //private GetPokerInsuranceTranDtlResult __PokerInsuranceTranDtlResult;
        //public GetPokerInsuranceTranDtlResult PokerInsuranceTranDtlResult {
        //    get {
        //        if (__PokerInsuranceTranDtlResult == null) {
        //            __PokerInsuranceTranDtlResult = new GetPokerInsuranceTranDtlResult();
        //        }
        //        return __PokerInsuranceTranDtlResult;
        //    }


        //    set { Set(() => PokerInsuranceTranDtlResult, ref __PokerInsuranceTranDtlResult, value); }
        //}

        //private DataList<GetPokerInsuranceRatioResult> __PokerInsuranceRatioLst;

        //public DataList<GetPokerInsuranceRatioResult> PokerInsuranceRatioLst {
        //    get {
        //        if (__PokerInsuranceRatioLst == null) {
        //            __PokerInsuranceRatioLst = new DataList<GetPokerInsuranceRatioResult>();
        //        }

        //        return __PokerInsuranceRatioLst;
        //    }
        //    set {
        //        Set(() => PokerInsuranceRatioLst, ref __PokerInsuranceRatioLst, value);
        //    }
        //}


        private string __ViewModeTitle;
        public string ViewModeTitle {
            get {
                return __ViewModeTitle;
            }
            set {
                Set(() => ViewModeTitle, ref __ViewModeTitle, value);
            }
        }

        private string __IsCheckOnBet;
        public string IsCheckOnbet {
            get {

                return __IsCheckOnBet;
            }
            set {
                Set(() => IsCheckOnbet, ref __IsCheckOnBet, value);
            }
        }

        private decimal __wAmount;
        public decimal wAmount {
            get {
                return __wAmount;
            }
            set {
                Set(() => wAmount, ref __wAmount, value);
            }
        }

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


        #endregion

        #region command
        private ICommand __CalOutRateCommand;
        public ICommand CalOutRateCommand {
            get {
                if (__CalOutRateCommand == null) {
                    __CalOutRateCommand = new RelayCommand(() => OnCalOutRatCommand());
                }
                return __CalOutRateCommand;
            }
        }

        private ICommand __InsuranceAmtChgCommand;
        public ICommand InsuranceAmtChgCommand {
            get {
                if (__InsuranceAmtChgCommand == null) {
                    __InsuranceAmtChgCommand = new RelayCommand(() => OnAmtChgCommand());
                }
                return __InsuranceAmtChgCommand;
            }
        }


        private ICommand __AmtChgCommand;
        public ICommand AmtChgCommand {
            get {
                if (__AmtChgCommand == null) {
                    __AmtChgCommand = new RelayCommand(() => OnAmtChgCommand());
                }
                return __AmtChgCommand;
            }
        }
        #endregion

        #region public function
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.POPUPPOKERINSURANCEBETTING;
            ModuleTitle = Lang.typePOKERINSURANCEBETTING_Core;
            this.TitleName = Lang.typePOKERINSURANCEBETTING_Core;
            base.Set_ViewModel();
        }

        private void OnCalOutRatCommand() {

            UpdateWinLoss();
            /*
            if (PokerOutsRateOptLst.Options.Where(q => q.Key == PokerInsuranceTranDtlResult.Outs.ToString()).Select(q => q.Title).FirstOrDefault() == null) {
                 ShowMessage(DialogType.Caution, Lang.poker_missingOuts);
                PokerInsuranceTranDtlResult.Outs = 0;
                PokerInsuranceTranDtlResult.InsuranceRate = 0;
                UpdateWinLoss();
            } else {
                string Value = PokerOutsRateOptLst.Options.Where(q => q.Key == PokerInsuranceTranDtlResult.Outs.ToString()).Select(q => q.Title).FirstOrDefault() ?? "0";
                decimal Rate = decimal.Parse(Value);
                PokerInsuranceTranDtlResult.InsuranceRate = Rate;
                UpdateWinLoss();
            }*/
        }

        public override void Preload() {
            LoadData();
            base.Preload();
        }

        public override bool Before_SaveCommand() {
            //if (string.IsNullOrEmpty(PokerInsuranceTranDtlResult.AgentCodeDisplay) || string.IsNullOrEmpty(PokerInsuranceTranDtlResult.AgentCodeDisplay) || string.IsNullOrEmpty(PokerInsuranceTranDtlResult.Amount.ToString()) || string.IsNullOrEmpty(PokerInsuranceTranDtlResult.InsuranceRate.ToString())) {
            //    ShowMessage(DialogType.Caution, Lang.global_msgMissData);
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
        private void OnAmtChgCommand() {
            UpdateWinLoss();
        }
        private void UpdateWinLoss() {
            //if (!string.IsNullOrEmpty(IsCheckOnbet) && PokerInsuranceTranDtlResult.InsuranceAmt > 1) {
            //    wAmount = IsCheckOnbet == "Y" ? PokerInsuranceTranDtlResult.InsuranceAmt * (PokerInsuranceTranDtlResult.InsuranceRate - 1) * (-1) : PokerInsuranceTranDtlResult.InsuranceAmt;
            //}
        }

        private async void LoadData() {
            try {
                //IsBusy = true;
                //if (ParamIn.bFlowCd == ViewModelCode.POPUPPOKERINSURANCEBETTING) {



                //    GetPokerInsuranceTranDtlRp _rp = await __repositoryDb.GetPokerInsuranceTranDtlAsync(new GetPokerInsuranceTranDtlRt {
                //        pPokerInsTranRID = (ParamIn == null) ? -1 : ParamIn.bRowID2,
                //        pPokerInsTranDtlRID = 0,
                //        pRecStatus = "A"
                //    });

                //    GetPokerInsuranceRatioRp _rp2 = await __repositoryDb.GetPokerInsuranceRatioAsync(new GetPokerInsuranceRatioRt() {

                //        pPokerTranRID = (ParamIn == null) ? -1 : ParamIn.bRowID2,
                //        pPokerInsTranRID = (ParamIn == null) ? -1 : ParamIn.bRowID

                //    });

                //    ViewModeTitle = Lang.txtPokerInsuranceBetting;



                //    if (_rp.msg == "OK" && _rp2.msg == "OK") {
                //        PokerInsuranceTranDtlResult = _rp.wResult;
                //        if (_rp.wResult != null) {
                //            if (_rp.wResult.RowID != 0) {
                //                ParamIn.bActionType = ActionType.UPDATE;
                //            }
                //        } else {
                //            ParamIn.bActionType = ActionType.INSERT;
                //        }
                //        if (ParamIn.bActionType == ActionType.UPDATE) {
                //            UcAgentCodeVM.wAgentCodeIn = PokerInsuranceTranDtlResult.AgentCodeIn;
                //            UcAgentCodeVM.wIsEnabled = false;
                //        }
                //        PokerInsuranceRatioLst = new DataList<GetPokerInsuranceRatioResult>(_rp2.wLst.Where(w => !string.IsNullOrWhiteSpace(w.AgentCodeIn) & w.Ratio > 0).ToList());

                //    } else {
                //        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                //    }
                //} else if (ParamIn.bFlowCd == "POPPOPUPPOKEREDITINSURANCEDTL") {


                //    GetPokerInsuranceTranDtl_byInsRIDResult GetPokerInsuranceTranDtlData = ParamIn.bData as GetPokerInsuranceTranDtl_byInsRIDResult;



                //    PokerInsuranceTranDtlResult = new GetPokerInsuranceTranDtlResult() {

                //        RowID = GetPokerInsuranceTranDtlData.RowID,
                //        PokaiAppRID = GetPokerInsuranceTranDtlData.PokaiAppRID,
                //        PokerInsTranRID = GetPokerInsuranceTranDtlData.PokerInsTranRID,
                //        AgentCodeIn = GetPokerInsuranceTranDtlData.AgentCodeIn,
                //        RecType = GetPokerInsuranceTranDtlData.RecType,
                //        InsuranceAmt = GetPokerInsuranceTranDtlData.InsuranceAmt,
                //        InsuranceRate = GetPokerInsuranceTranDtlData.InsuranceRate,
                //        Outs = GetPokerInsuranceTranDtlData.Outs,
                //        RecStatus = GetPokerInsuranceTranDtlData.RecStatus,
                //        RecStage = GetPokerInsuranceTranDtlData.RecStage,
                //        Amount = GetPokerInsuranceTranDtlData.Amount,
                //        UpdBy = GetPokerInsuranceTranDtlData.UpdBy,
                //        UpdDT = GetPokerInsuranceTranDtlData.UpdDT,
                //        CardDetail = GetPokerInsuranceTranDtlData.CardDetail,
                //        CrtBy = GetPokerInsuranceTranDtlData.CrtBy,
                //        CrtTimestamp = GetPokerInsuranceTranDtlData.CrtTimestamp,
                //        AgentCodeDisplay = GetPokerInsuranceTranDtlData.AgentCodeDisplay,
                //        AgentCName = GetPokerInsuranceTranDtlData.AgentCName,
                //        AgentNickName = GetPokerInsuranceTranDtlData.AgentNickName,
                //        PokerNickName = GetPokerInsuranceTranDtlData.PokerNickName,
                //        RecordState = ""
                //    };

                //    UcAgentCodeVM.IncludeTerminate = "T";
                //    UcAgentCodeVM.wAgentCodeIn = GetPokerInsuranceTranDtlData.AgentCodeIn;
                //    UcAgentCodeVM.wIsEnabled = false;

                //    IsCheckOnbet = GetPokerInsuranceTranDtlData.RecStage == "COMPENSATE" ? "Y" : "N";

                //    ViewModeTitle = Lang.txtEditPokerInsuranceTranDtl;
                //    UpdateWinLoss();

                //    GetPokerInsuranceRatioRp _rp2 = await __repositoryDb.GetPokerInsuranceRatioAsync(new GetPokerInsuranceRatioRt() {

                //        pPokerTranRID = (ParamIn == null) ? -1 : ParamIn.bRowID2,
                //        pPokerInsTranRID = (ParamIn == null) ? -1 : ParamIn.bRowID

                //    });


                //    if (_rp2.msg == "OK") {

                //        PokerInsuranceRatioLst = new DataList<GetPokerInsuranceRatioResult>(_rp2.wLst.Where(w => !string.IsNullOrWhiteSpace(w.AgentCodeIn) & w.Ratio > 0).ToList());

                //    } else {
                //        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp2.msg);
                //    }
                //}


            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + "/n" + _ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private async void SaveData() {
            try {
                IsBusy = true;
                //SetBaseRp _rp = new SetBaseRp();

                //SetProcessPokerInsuranceTranDtlRt _pRt = new SetProcessPokerInsuranceTranDtlRt();

                //_pRt.pPokerTranRID = ParamIn.bRowID2;
                //List<SetProcessPokerInsuranceTranDtlItem> Item = new List<SetProcessPokerInsuranceTranDtlItem>();
                //Item.Add(new SetProcessPokerInsuranceTranDtlItem {
                //    RowID = ParamIn.bActionType == ActionType.INSERT ? 0 : PokerInsuranceTranDtlResult.RowID,
                //    PokerInsTranRID = (ParamIn == null) ? -1 : ParamIn.bRowID,
                //    AgentCodeIn = UcAgentCodeVM.wAgentCodeIn,
                //    RecType = "INSURANCE",
                //    InsuranceAmt = PokerInsuranceTranDtlResult.InsuranceAmt,
                //    InsuranceRate = PokerInsuranceTranDtlResult.InsuranceRate,
                //    Outs = PokerInsuranceTranDtlResult.Outs,
                //    RecStatus = string.IsNullOrEmpty(IsCheckOnbet) ? 'A' : 'T',
                //    RecStage = string.IsNullOrEmpty(IsCheckOnbet) ? "" : (IsCheckOnbet == "Y" ? "COMPENSATE" : "INSURANCE"),
                //    Amount = wAmount,
                //    UpdBy = base.UpdateUserRid ?? 0,
                //    UpdDT = DateTime.UtcNow.AddHours(8),
                //    CardDetail = "",
                //    CrtBy = ParamIn.bActionType == ActionType.INSERT ? base.UpdateUserRid : PokerInsuranceTranDtlResult.CrtBy,
                //    CrtTimestamp = ParamIn.bActionType == ActionType.INSERT ? DateTime.UtcNow.AddHours(8) : PokerInsuranceTranDtlResult.CrtTimestamp,
                //    RecordState = ParamIn.bActionType == ActionType.INSERT ? "I" : "U"
                //});

                //_pRt.pLst = Item.ToArray();
                //_rp = await __repositoryDb.SetProcessPokerInsuranceTranDtlAsync(_pRt);
                //if (_rp.msg == "OK") {
                //    base.Run_CloseCommand(true);
                //} else {
                //    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                //}
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + "/n" + _ex.Message);
            } finally {
                IsBusy = false;
            }
        }
        #endregion

    }
}
