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

        private DataList<GenPokerInsuranceRatioResult> __PokerInsuranceRatioLst;

        public DataList<GenPokerInsuranceRatioResult> PokerInsuranceRatioLst { get { return __PokerInsuranceRatioLst; } set { Set(() => PokerInsuranceRatioLst, ref __PokerInsuranceRatioLst, value); } }

        private Visibility __BalChipAmtVisiable;
        public Visibility BalChipAmtVisiable {
            get {

                return __BalChipAmtVisiable;
            }
            set {
                Set(() => BalChipAmtVisiable, ref __BalChipAmtVisiable, value);
            }
        }

        private Visibility __WinLossAmtVisiable;
        public Visibility WinLossAmtVisiable {
            get {

                return __WinLossAmtVisiable;
            }
            set {
                Set(() => WinLossAmtVisiable, ref __WinLossAmtVisiable, value);
            }
        }
        private char? __wPokerPlayerEndGameType;
        public char? wPokerPlayerEndGameType {
            get {

                return __wPokerPlayerEndGameType;
            }
            set {
                Set(() => wPokerPlayerEndGameType, ref __wPokerPlayerEndGameType, value);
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
            //if (string.IsNullOrEmpty(PokerInsuranceTranDtlResult.SysBalChipAmt.ToString())) {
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
                PokerInsuranceTranDtlResult.WinLossAmt = PokerInsuranceTranDtlResult.BalChipAmt - PokerInsuranceTranDtlResult.CapitalChipAmt;
            }
        }

        private async void LoadData() {
            try {
                IsBusy = true;
                if (ParamIn != null) {
                    GetPokerInsuranceTran_ByInsTranRIDRp _rp = new GetPokerInsuranceTran_ByInsTranRIDRp();
                    GetPokerTranAgentLstRp _rp2 = new GetPokerTranAgentLstRp();
                    GenPokerInsuranceRatioLstRp _rp3 = new GenPokerInsuranceRatioLstRp();
                    _rp3 = await __repositoryDb.GenPokerInsuranceRatioLst(new GenPokerInsuranceRatioLstRt() {
                        pPokerTranRid = (ParamIn == null) ? -1 : ParamIn.bRowID,

                    });
                    if (ParamIn.bFunctionCd == "POPUPPOKERPLAYEREND" || ParamIn.bFunctionCd == "POPUPPOKERGAMEEND") {
                        _rp = await __repositoryDb.GetPokerInsuranceTran_ByInsTranRID(new GetPokerInsuranceTran_ByInsTranRIDRt {
                            pPokerInsTranRID = (ParamIn == null) ? -1 : ParamIn.bRowID2,
                        });
                        _rp2 = await __repositoryDb.GetPokerTranAgentLst(new GetPokerTranAgentLstRt() {
                            pPokerTranRID = (ParamIn == null) ? -1 : ParamIn.bRowID
                        });
                        BalChipAmtVisiable = Visibility.Visible;
                        WinLossAmtVisiable = Visibility.Visible;
                    }
                    if (_rp2.msg == "OK" && ParamIn.bFunctionCd == "POPUPPOKERPLAYEREND" && _rp3.msg == "OK") {
                        PokerTranAgentLst = new DataList<GetPokerTranAgentLstResult>(_rp2.wLst.Where(w => w.AgentCodeIn == ParamIn.bAgentCodeIn).ToList());
                        PokerInsuranceRatioLst = new DataList<GenPokerInsuranceRatioResult>(_rp3.wLst);
                        PokerInsuranceTranDtlResult = _rp.wResult;
                    } else if (_rp.msg == "OK" && _rp2.msg == "OK" && ParamIn.bFunctionCd == "POPUPPOKERGAMEEND" && _rp3.msg == "OK") {
                        PokerTranAgentLst = new DataList<GetPokerTranAgentLstResult>(_rp2.wLst.Where(x => x.RecStage == "ACTIVE").ToList());
                        PokerInsuranceTranDtlResult = _rp.wResult;
                        PokerInsuranceRatioLst = new DataList<GenPokerInsuranceRatioResult>(_rp3.wLst);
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
                            RecStage = item.RecStage,
                            CapitalAmt = item.CapitalAmt,
                            ChipAmt = item.ChipAmt,
                            tableChipAmt = item.TableChipAmt,
                            WinLossAmt = item.WinLossAmt
                        });
                    }
                    _rt.pAgentList = _agentList.ToArray();
                    _rt.pPokerTranRID = ParamIn.bRowID;
                    _rt.pMainCompNo = 10;
                    _rt.pUpdBy = base.UpdateUserRid ?? 0;
                    if (ParamIn.bFunctionCd == "POPUPPOKERPLAYEREND") {
                        _rt.pActionType = wPokerPlayerEndGameType;
                        _rtn = await __repositoryDb.SetProcessPokerSettlement(_rt);
                        if (_rtn.msg == "OK") {
                            ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                            base.Run_CloseCommand(true);
                        } else {
                            ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn.ToString());
                        }

                    } else if (ParamIn.bFunctionCd == "POPUPPOKERGAMEEND") {
                        _rt.pPokerInsTranRID = ParamIn.bRowID2;
                        _rt.pPokerInsBalChipAmt = PokerInsuranceTranDtlResult.BalChipAmt;
                        _rt.pActionType = 'F';
                        _rt.pMainCompNo = 10;
                        _rt.pUpdBy = base.UpdateUserRid ?? 0;
                        _rtn = await __repositoryDb.SetProcessPokerSettlement(_rt);
                        if (_rtn.msg == "OK") {
                            ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                            base.Run_CloseCommand(true);
                        } else {
                            ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn.ToString());
                        }
                    }
                }
            } finally {
                IsBusy = false;
            }
        }
        #endregion

    }
}
