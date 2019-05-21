using GalaSoft.MvvmLight.Command;
using RollsMary.Poker.PokerService;
using RollsMary.Poker.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst.Poker;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;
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
        private GetPokerInsuranceTranDtlResult __PokerInsuranceTranDtlResult;
        public GetPokerInsuranceTranDtlResult PokerInsuranceTranDtlResult {
            get {
                if (__PokerInsuranceTranDtlResult == null) {
                    __PokerInsuranceTranDtlResult = new GetPokerInsuranceTranDtlResult();
                }
                return __PokerInsuranceTranDtlResult;
            }


            set { Set(() => PokerInsuranceTranDtlResult, ref __PokerInsuranceTranDtlResult, value); }
        }

        private DataList<GenPokerInsuranceRatioResult> __PokerInsuranceRatioLst;

        public DataList<GenPokerInsuranceRatioResult> PokerInsuranceRatioLst {
            get {
                if (__PokerInsuranceRatioLst == null) {
                    __PokerInsuranceRatioLst = new DataList<GenPokerInsuranceRatioResult>();
                }

                return __PokerInsuranceRatioLst;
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
            if (PokerOutsRateOptLst.Options.Where(q => q.Key == PokerInsuranceTranDtlResult.Outs.ToString()).Select(q => q.Title).FirstOrDefault() == null) {
                // ShowMessage(DialogType.Caution, Lang.poker_missingOuts);
                PokerInsuranceTranDtlResult.Outs = 0;
                PokerInsuranceTranDtlResult.InsuranceRate = 0;
                UpdateWinLoss();
            } else {
                string Value = PokerOutsRateOptLst.Options.Where(q => q.Key == PokerInsuranceTranDtlResult.Outs.ToString()).Select(q => q.Title).FirstOrDefault() ?? "0";
                decimal Rate = decimal.Parse(Value);
                PokerInsuranceTranDtlResult.InsuranceRate = Rate;
                UpdateWinLoss();
            }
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
            if (!string.IsNullOrEmpty(IsCheckOnbet) && PokerInsuranceTranDtlResult.InsuranceAmt > 0) {
                wAmount = IsCheckOnbet == "Y" ? PokerInsuranceTranDtlResult.InsuranceAmt * PokerInsuranceTranDtlResult.InsuranceRate * (-1) : PokerInsuranceTranDtlResult.InsuranceAmt;
            }
        }

        private async void LoadData() {
            try {
                IsBusy = true;
                GetPokerInsuranceTranDtlRp _rp = await __repositoryDb.GetPokerInsuranceTranDtl(new GetPokerInsuranceTranDtlRt {
                    pPokerInsTranRID = (ParamIn == null) ? -1 : ParamIn.bRowID,
                    pPokerInsTranDtlRID = 0,
                    pRecStatus = "A"
                });

                GenPokerInsuranceRatioLstRp _rp2 = await __repositoryDb.GenPokerInsuranceRatioLst(new GenPokerInsuranceRatioLstRt() {
                    pPokerTranRid = (ParamIn == null) ? -1 : ParamIn.bRowID
                });

                if (_rp.msg == "OK" && _rp2.msg == "OK") {
                    PokerInsuranceTranDtlResult = _rp.wResult;
                    if (_rp.wResult != null) {
                        if (_rp.wResult.RowID != 0) {
                            ParamIn.bActionType = ActionType.UPDATE;
                        }
                    } else {
                        ParamIn.bActionType = ActionType.INSERT;
                    }
                    if (ParamIn.bActionType == ActionType.UPDATE) {
                        UcAgentCodeVM.wAgentCodeIn = PokerInsuranceTranDtlResult.AgentCodeIn;
                        UcAgentCodeVM.wIsEnabled = false;
                    }
                    __PokerInsuranceRatioLst = new DataList<GenPokerInsuranceRatioResult>(_rp2.wLst.Where(w => !string.IsNullOrWhiteSpace(w.AgentCodeIn)).ToList());
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }


            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + "/n" + _ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private async void SaveData() {
            try {
                IsBusy = true;

                SetPokerInsuranceTranDtlRp _rp = new SetPokerInsuranceTranDtlRp();
                SetPokerInsuranceTranDtlRt _pRt = new SetPokerInsuranceTranDtlRt();

                List<PokerInsuranceTranDtlItem> Item = new List<PokerInsuranceTranDtlItem>();
                Item.Add(new PokerInsuranceTranDtlItem {
                    RowID = ParamIn.bActionType == ActionType.INSERT ? 0 : PokerInsuranceTranDtlResult.RowID,
                    PokerInsTranRID = (ParamIn == null) ? -1 : ParamIn.bRowID,
                    AgentCodeIn = UcAgentCodeVM.wAgentCodeIn,
                    RecType = "INSURANCE",
                    InsuranceAmt = PokerInsuranceTranDtlResult.InsuranceAmt,
                    InsuranceRate = PokerInsuranceTranDtlResult.InsuranceRate,
                    Outs = PokerInsuranceTranDtlResult.Outs,
                    RecStatus = string.IsNullOrEmpty(IsCheckOnbet) ? 'A' : 'T',
                    RecStage = string.IsNullOrEmpty(IsCheckOnbet) ? "" : (IsCheckOnbet == "Y" ? "COMPENSATE" : "INSURANCE"),
                    Amount = wAmount,
                    UpdBy = base.UpdateUserRid ?? 0,
                    UpdDT = DateTime.UtcNow.AddHours(8),
                    CardDetail = "",
                    CrtBy = ParamIn.bActionType == ActionType.INSERT ? base.UpdateUserRid : PokerInsuranceTranDtlResult.CrtBy,
                    CrtTimestamp = ParamIn.bActionType == ActionType.INSERT ? DateTime.UtcNow.AddHours(8) : PokerInsuranceTranDtlResult.CrtTimestamp,
                    RecordState = ParamIn.bActionType == ActionType.INSERT ? "I" : "U"
                });

                _pRt.pLst = Item.ToArray();
                _rp = await __repositoryDb.SetPokerInsuranceTranDtl(_pRt);
                if (_rp.msg == "OK") {
                    base.Run_CloseCommand(true);
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + "/n" + _ex.Message);
            } finally {
                IsBusy = false;
            }
        }
        #endregion

    }
}
