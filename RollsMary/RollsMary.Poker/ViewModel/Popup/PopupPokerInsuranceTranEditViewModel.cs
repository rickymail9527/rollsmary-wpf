using GalaSoft.MvvmLight.Command;
using RollsMary.Poker.PokerService;
using RollsMary.Poker.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.Poker.ViewModel.Popup {
    public class PopupPokerInsuranceTranEditViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupPokerInsuranceTranEditViewModel>(TypeKey);
        }

        #region private properties
        private PokerRepository __repositoryDb;
        #endregion

        #region Constructor
        public PopupPokerInsuranceTranEditViewModel() {
            __repositoryDb = new PokerRepository();

        }
        #endregion

        #region properties
        private GetPokerInsuranceTran_ByInsTranRIDResult __PokerInsuranceTranDtlResult;
        public GetPokerInsuranceTran_ByInsTranRIDResult PokerInsuranceTranDtlResult { get { return __PokerInsuranceTranDtlResult; } set { Set(() => PokerInsuranceTranDtlResult, ref __PokerInsuranceTranDtlResult, value); } }

        private DataList<GetPokerInsuranceRatioResult> __PokerInsuranceRatioLst;

        public DataList<GetPokerInsuranceRatioResult> PokerInsuranceRatioLst { get { return __PokerInsuranceRatioLst; } set { Set(() => PokerInsuranceRatioLst, ref __PokerInsuranceRatioLst, value); } }

        private DataList<GetPokerTranAgentLstResult> __PokerTranAgentLst;
        public DataList<GetPokerTranAgentLstResult> PokerTranAgentLst { get { return __PokerTranAgentLst; } set { Set(() => PokerTranAgentLst, ref __PokerTranAgentLst, value); } }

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
        #endregion

        #region command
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
            FunctionCd = ViewModelCode.POPUPPOKERINSURANCETRAN;
            ModuleTitle = Lang.typePOKERINSURANCETRAN_Core;
            this.TitleName = Lang.typePOKERINSURANCETRAN_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            LoadData();
            base.Preload();
        }

        public override bool Before_SaveCommand() {
            if (string.IsNullOrEmpty(PokerInsuranceTranDtlResult.BalChipAmt.ToString()) || string.IsNullOrEmpty(PokerInsuranceTranDtlResult.CapitalChipAmt.ToString()) || string.IsNullOrEmpty(PokerInsuranceTranDtlResult.SysBalChipAmt.ToString()) || string.IsNullOrEmpty(PokerInsuranceTranDtlResult.WinLossAmt.ToString())) {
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
        private void OnBalChipAmtChgCommand() {
            UpdateWinLoss();
        }
        private void UpdateWinLoss() {
            if (PokerInsuranceTranDtlResult != null) {
                wWinLossAmt = wBalChipAmt - wCapitalChipAmt;
            }
        }

        private async void LoadData() {
            try {
                IsBusy = true;
                GetPokerInsuranceTran_ByInsTranRIDRp _rp = new GetPokerInsuranceTran_ByInsTranRIDRp();

                if (ParamIn.bRowID2 != 0) {
                    _rp = await __repositoryDb.GetPokerInsuranceTran_ByInsTranRID(new GetPokerInsuranceTran_ByInsTranRIDRt {
                        pPokerInsTranRID = (ParamIn == null) ? -1 : ParamIn.bRowID2
                    });
                }
                GetPokerInsuranceRatioRp _rp2 = await __repositoryDb.GetPokerInsuranceRatio(new GetPokerInsuranceRatioRt() {
                    pPokerTranRID = (ParamIn == null) ? -1 : ParamIn.bRowID,

                });
                GetPokerTranAgentLstRp _rp3 = new GetPokerTranAgentLstRp();
                _rp3 = await __repositoryDb.GetPokerTranAgentLst(new GetPokerTranAgentLstRt() {
                    pPokerTranRID = (ParamIn == null) ? -1 : ParamIn.bRowID
                });
                PokerTranAgentLst = new DataList<GetPokerTranAgentLstResult>(_rp3.wLst.Where(x => x.RecStage == "ACTIVE").ToList());

                if (_rp2.msg == "OK" && (_rp.msg == "OK" || _rp.msg == null)) {
                    PokerInsuranceRatioLst = new DataList<GetPokerInsuranceRatioResult>(_rp2.wLst);
                    if (_rp.msg == "OK" && ParamIn.bRowID2 != 0) {
                        PokerInsuranceTranDtlResult = _rp.wResult;
                        wBalChipAmt = PokerInsuranceTranDtlResult.CapitalChipAmt;
                        wCapitalChipAmt = PokerInsuranceTranDtlResult.CapitalChipAmt;
                        wWinLossAmt = PokerInsuranceTranDtlResult.WinLossAmt;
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
            try {
                IsBusy = true;
                SetProcessPokerSettlementRp _rtn = new SetProcessPokerSettlementRp();
                SetProcessPokerSettlementRt _rt = new SetProcessPokerSettlementRt();
                List<AgentListItem> _agentList = new List<AgentListItem>();
                if (ParamIn != null) {
                    foreach (GetPokerTranAgentLstResult item in PokerTranAgentLst) {
                        _agentList.Add(new AgentListItem {
                            AgentCodeIn = item.AgentCodeIn,
                            RecStage = item.RecStage,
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
                    _rt.pActionType = 'S';
                    _rt.pPokerInsTranRID = ParamIn.bRowID2;
                    _rt.pPokerInsBalChipAmt = wBalChipAmt;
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
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + "/n" + _ex.Message);
            } finally {
                IsBusy = false;
            }
        }
        #endregion

    }
}
