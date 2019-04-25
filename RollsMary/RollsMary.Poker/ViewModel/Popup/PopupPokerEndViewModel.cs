using GalaSoft.MvvmLight.Command;
using RollsMary.Poker.PokerService;
using RollsMary.Poker.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Windows;
using System.Windows.Input;

namespace RollsMary.Poker.ViewModel.Popup {
    public class PopupPokerEndViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupPokerEndViewModel>(TypeKey);
        }

        #region private properties
        private PokerRepository __repositoryDb;
        #endregion

        #region Constructor
        public PopupPokerEndViewModel() {
            __repositoryDb = new PokerRepository();

        }
        #endregion

        #region properties
        private GetPokerInsuranceTran_ByInsTranRIDResult __PokerInsuranceTranDtlResult;
        public GetPokerInsuranceTran_ByInsTranRIDResult PokerInsuranceTranDtlResult { get { return __PokerInsuranceTranDtlResult; } set { Set(() => PokerInsuranceTranDtlResult, ref __PokerInsuranceTranDtlResult, value); } }

        private DataList<GetPokerTranAgentLstResult> __PokerTranAgentLst;
        public DataList<GetPokerTranAgentLstResult> PokerTranAgentLst { get { return __PokerTranAgentLst; } set { Set(() => PokerTranAgentLst, ref __PokerTranAgentLst, value); } }

        private DataList<GetPokerInsuranceRatioResult> __PokerInsuranceRatioLst;
        public DataList<GetPokerInsuranceRatioResult> PokerInsuranceRatioLst { get { return __PokerInsuranceRatioLst; } set { Set(() => PokerInsuranceRatioLst, ref __PokerInsuranceRatioLst, value); } }

        private char? __wPokerPlayerEndGameType;
        public char? wPokerPlayerEndGameType {
            get {

                return __wPokerPlayerEndGameType;
            }
            set {
                Set(() => wPokerPlayerEndGameType, ref __wPokerPlayerEndGameType, value);
            }
        }

        private decimal __wCapitalChipAmt;
        public decimal wCapitalChipAmt {
            get {

                return __wCapitalChipAmt;
            }
            set {
                Set(() => wCapitalChipAmt, ref __wCapitalChipAmt, value);
            }
        }

        private decimal __wBalChipAmt;
        public decimal wBalChipAmt {
            get {

                return __wBalChipAmt;
            }
            set {
                Set(() => wBalChipAmt, ref __wBalChipAmt, value);
            }
        }

        private decimal __wWinLossAmt;
        public decimal wWinLossAmt {
            get {

                return __wWinLossAmt;
            }
            set {
                Set(() => wWinLossAmt, ref __wWinLossAmt, value);
            }
        }

        private Visibility __IsShowPlayerEndGameType = Visibility.Visible;
        public Visibility IsShowPlayerEndGameType {
            get { return __IsShowPlayerEndGameType; }
            set {
                Set(() => IsShowPlayerEndGameType, ref __IsShowPlayerEndGameType, value);
            }
        }
        #endregion

        #region command
        private ICommand __PokerTableChipAmtChgCommand;
        public ICommand PokerTableChipAmtChgCommand {
            get {
                if (__PokerTableChipAmtChgCommand == null) {
                    __PokerTableChipAmtChgCommand = new RelayCommand<GetPokerTranAgentLstResult>(OnPokerTableChipAmtChgCommand);
                }
                return __PokerTableChipAmtChgCommand;
            }
        }

        private ICommand __BalChipAmtChgCommand;
        public ICommand BalChipAmtChgCommand {
            get {
                if (__BalChipAmtChgCommand == null) {
                    __BalChipAmtChgCommand = new RelayCommand(() => OnBalChipAmtChgCommand());
                }
                return __BalChipAmtChgCommand;
            }
        }


        #endregion

        #region public function
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.POPUPPOKERPLAYEREND;
            ModuleTitle = Lang.typePOKERPLAYEREND_Core;
            this.TitleName = Lang.typePOKERPLAYEREND_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            LoadData();
            base.Preload();
        }

        public override bool Before_SaveCommand() {
            if (wPokerPlayerEndGameType == null && ParamIn.bFunctionCd == "POPUPPOKERPLAYEREND") {
                ShowMessage(DialogType.Caution, Lang.global_msgMissData);
                return false;
            }
            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }

        #endregion

        #region private function
        private void OnPokerTableChipAmtChgCommand(GetPokerTranAgentLstResult item) {
            UpdateWinLossByPlayer(item);
        }
        private void OnBalChipAmtChgCommand() {
            UpdateWinLossByGame();
        }

        private void UpdateWinLossByPlayer(GetPokerTranAgentLstResult item) {
            if (item != null) {
                item.WinLossAmt = item.TableChipAmt - item.ChipAmt;
                PokerTranAgentLst.Where(x => x.RowID == item.RowID).FirstOrDefault().WinLossAmt = item.WinLossAmt;
            }
        }

        private void UpdateWinLossByGame() {
            if (PokerInsuranceTranDtlResult != null) {
                wWinLossAmt = wBalChipAmt - wCapitalChipAmt;
            }
        }

        private async void LoadData() {
            try {
                IsBusy = true;
                if (ParamIn != null) {
                    GetPokerInsuranceTran_ByInsTranRIDRp _rp = new GetPokerInsuranceTran_ByInsTranRIDRp();
                    GetPokerTranAgentLstRp _rp2 = new GetPokerTranAgentLstRp();
                    GetPokerInsuranceRatioRp _rp3 = new GetPokerInsuranceRatioRp();
                    _rp3 = await __repositoryDb.GetPokerInsuranceRatio(new GetPokerInsuranceRatioRt() {
                        pPokerTranRID = (ParamIn == null) ? -1 : ParamIn.bRowID,

                    });
                    _rp = await __repositoryDb.GetPokerInsuranceTran_ByInsTranRID(new GetPokerInsuranceTran_ByInsTranRIDRt {
                        pPokerInsTranRID = (ParamIn == null) ? -1 : ParamIn.bRowID2,
                    });
                    _rp2 = await __repositoryDb.GetPokerTranAgentLst(new GetPokerTranAgentLstRt() {
                        pPokerTranRID = (ParamIn == null) ? -1 : ParamIn.bRowID
                    });

                    if ((_rp.msg == "OK" || _rp.msg == null) && _rp2.msg == "OK" && _rp3.msg == "OK") {
                        PokerInsuranceRatioLst = new DataList<GetPokerInsuranceRatioResult>(_rp3.wLst);
                        PokerInsuranceTranDtlResult = _rp.wResult;
                        if (_rp != null && ParamIn.bRowID2 != 0) {
                            wBalChipAmt = PokerInsuranceTranDtlResult.CapitalChipAmt;
                            wCapitalChipAmt = PokerInsuranceTranDtlResult.CapitalChipAmt;
                            wWinLossAmt = PokerInsuranceTranDtlResult.WinLossAmt;
                        }
                        if (ParamIn.bFunctionCd == "POPUPPOKERGAMEEND") {
                            PokerTranAgentLst = new DataList<GetPokerTranAgentLstResult>(_rp2.wLst.Where(x => x.RecStage == "ACTIVE").ToList());
                            IsShowPlayerEndGameType = Visibility.Collapsed;
                        } else if (ParamIn.bFunctionCd == "POPUPPOKERPLAYEREND") {
                            PokerTranAgentLst = new DataList<GetPokerTranAgentLstResult>(_rp2.wLst.Where(w => w.AgentCodeIn == ParamIn.bAgentCodeIn && w.RecStage == "ACTIVE").ToList());
                        }
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg + "," + _rp2.msg);
                    }
                }
            } catch (Exception) {

                throw;

            } finally {
                IsBusy = false;
            }
        }

        private async void SaveData() {
            try {
                IsBusy = true;
                SetProcessPokerSettlementRp _rtn = new SetProcessPokerSettlementRp();
                SetProcessPokerSettlementRt _rt = new SetProcessPokerSettlementRt();
                List<AgentListItem> _agentList = new List<AgentListItem>();

                if (PokerTranAgentLst.Any() && ParamIn != null) {
                    foreach (GetPokerTranAgentLstResult item in PokerTranAgentLst) {
                        _agentList.Add(new AgentListItem {
                            AgentCodeIn = item.AgentCodeIn,
                            RecStage = "TERM",
                            CapitalAmt = item.CapitalAmt,
                            ChipAmt = item.ChipAmt,
                            TableChipAmt = item.TableChipAmt,
                            WinLossAmt = item.WinLossAmt
                        });
                    }
                    _rt.pAgentList = _agentList.ToArray();
                    _rt.pPokerTranRID = ParamIn.bRowID;
                    _rt.pMainCompNo = 10;
                    _rt.pUpdBy = base.UpdateUserRid ?? 0;

                    if (ParamIn.bFunctionCd == "POPUPPOKERPLAYEREND") {
                        _rt.pActionType = wPokerPlayerEndGameType;
                        _rt.pPokerInsBalChipAmt = wBalChipAmt;
                        _rt.pPokerInsTranRID = ParamIn.bRowID2;
                        _rtn = await __repositoryDb.SetProcessPokerSettlement(_rt);
                        if (_rtn.msg == "OK") {
                            ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                            base.Run_CloseCommand(true);
                        } else {
                            ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn.ToString());
                        }

                    } else if (ParamIn.bFunctionCd == "POPUPPOKERGAMEEND") {
                        _rt.pPokerInsTranRID = ParamIn.bRowID2;
                        _rt.pPokerInsBalChipAmt = wBalChipAmt;
                        _rt.pActionType = 'F';
                        _rt.pMainCompNo = 10;
                        _rt.pUpdBy = base.UpdateUserRid ?? 0;
                        _rtn = await __repositoryDb.SetProcessPokerSettlement(_rt);
                        if (_rtn.msg == "OK") {
                            ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                            base.Run_CloseCommand(true);
                        } else {
                            ShowMessage(DialogType.Error, Lang.global_msgFail);
                        }
                    }
                } else {
                    base.Run_CloseCommand(true);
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
