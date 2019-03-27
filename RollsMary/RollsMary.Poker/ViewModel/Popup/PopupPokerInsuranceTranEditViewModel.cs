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

        private DataList<GenPokerInsuranceRatioResult> __PokerInsuranceRatioLst;

        public DataList<GenPokerInsuranceRatioResult> PokerInsuranceRatioLst { get { return __PokerInsuranceRatioLst; } set { Set(() => PokerInsuranceRatioLst, ref __PokerInsuranceRatioLst, value); } }

        private DataList<GetPokerTranAgentLstResult> __PokerTranAgentLst;
        public DataList<GetPokerTranAgentLstResult> PokerTranAgentLst { get { return __PokerTranAgentLst; } set { Set(() => PokerTranAgentLst, ref __PokerTranAgentLst, value); } }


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
                PokerInsuranceTranDtlResult.WinLossAmt = PokerInsuranceTranDtlResult.BalChipAmt - PokerInsuranceTranDtlResult.CapitalChipAmt;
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
                GenPokerInsuranceRatioLstRp _rp2 = await __repositoryDb.GenPokerInsuranceRatioLst(new GenPokerInsuranceRatioLstRt() {
                    pPokerTranRid = (ParamIn == null) ? -1 : ParamIn.bRowID,

                });
                GetPokerTranAgentLstRp _rp3 = new GetPokerTranAgentLstRp();
                _rp3 = await __repositoryDb.GetPokerTranAgentLst(new GetPokerTranAgentLstRt() {
                    pPokerTranRID = (ParamIn == null) ? -1 : ParamIn.bRowID
                });
                PokerTranAgentLst = new DataList<GetPokerTranAgentLstResult>(_rp3.wLst.Where(x => x.RecStage == "ACTIVE").ToList());

                if (_rp2.msg == "OK") {
                    PokerInsuranceRatioLst = new DataList<GenPokerInsuranceRatioResult>(_rp2.wLst);
                    if (_rp.msg == "OK") {
                        PokerInsuranceTranDtlResult = _rp.wResult;
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }

                //if (PokerInsuranceTranDtlResult == null) {
                //    PokerInsuranceTranDtlResult = new GetPokerInsuranceTran_ByInsTranRIDResult() {
                //        RowID = (ParamIn == null) ? -1 : ParamIn.bRowID,
                //        SeqNo = 0,
                //        CapitalChipAmt = 0,
                //        SysBalChipAmt = 0,
                //        BalChipAmt = 0,
                //        WinLossAmt = 0,
                //        StartDT = DateTime.UtcNow.AddHours(8),
                //        EndDT = DateTime.UtcNow.AddHours(8),
                //        RecStatus = 'A',
                //        UpdBy = LoginInfo.wUserRid ?? 0,
                //        UpdByCName = LoginInfo.wCName ?? "",
                //        UpdDT = DateTime.UtcNow.AddHours(8),
                //        CrtBy = LoginInfo.wUserRid ?? 0,
                //        CrtTimestamp = DateTime.UtcNow.AddHours(8)
                //    };
                //}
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
                            tableChipAmt = item.TableChipAmt,
                            WinLossAmt = item.WinLossAmt
                        });
                    }
                    _rt.pAgentList = _agentList.ToArray();
                    _rt.pPokerTranRID = ParamIn.bRowID;
                    _rt.pMainCompNo = 10;
                    _rt.pUpdBy = base.UpdateUserRid ?? 0;
                    _rt.pActionType = 'S';
                    _rt.pPokerInsTranRID = ParamIn.bRowID2;
                    _rt.pPokerInsBalChipAmt = PokerInsuranceTranDtlResult.BalChipAmt;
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
            } finally {
                IsBusy = false;
            }
        }
        #endregion

    }
}
