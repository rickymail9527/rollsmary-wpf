using GalaSoft.MvvmLight.Command;
using RollsMary.Poker.PokerService;
using RollsMary.Poker.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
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
        //private GetPokerInsuranceTran_ByInsTranRIDResult __PokerInsuranceTranDtlResult = new GetPokerInsuranceTran_ByInsTranRIDResult();
        //public GetPokerInsuranceTran_ByInsTranRIDResult PokerInsuranceTranDtlResult { get { return __PokerInsuranceTranDtlResult; } set { Set(() => PokerInsuranceTranDtlResult, ref __PokerInsuranceTranDtlResult, value); } }

        //private DataList<GenPokerInsuranceRatioResult> __PokerInsuranceRatioLst;

        //public DataList<GenPokerInsuranceRatioResult> PokerInsuranceRatioLst { get { return __PokerInsuranceRatioLst; } set { Set(() => PokerInsuranceRatioLst, ref __PokerInsuranceRatioLst, value); } }

        //private DataList<GenPokerInsuranceRatioResult> __DelPokerInsuranceRatioLst;
        //public DataList<GenPokerInsuranceRatioResult> DelPokerInsuranceRatioLst {
        //    get {
        //        if (__DelPokerInsuranceRatioLst == null)
        //            __DelPokerInsuranceRatioLst = new DataList<GenPokerInsuranceRatioResult>();
        //        return __DelPokerInsuranceRatioLst;
        //    }
        //    set { Set(() => DelPokerInsuranceRatioLst, ref __DelPokerInsuranceRatioLst, value); }
        //}

        //private DataList<GenPokerInsuranceRatioResult> __OldPokerInsuranceRatioLst;
        //public DataList<GenPokerInsuranceRatioResult> OldPokerInsuranceRatioLst { get { return __OldPokerInsuranceRatioLst; } set { Set(() => OldPokerInsuranceRatioLst, ref __OldPokerInsuranceRatioLst, value); } }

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

        private bool __IsEnableBalChipAmtField;
        public bool IsEnableBalChipAmtField {
            get {

                return __IsEnableBalChipAmtField;
            }
            set {
                Set(() => IsEnableBalChipAmtField, ref __IsEnableBalChipAmtField, value);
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

        private ICommand __AddRatioCommand;
        public ICommand AddRatioCommand {
            get {
                if (__AddRatioCommand == null) {
                    __AddRatioCommand = new RelayCommand(Add_Ratio);
                }
                return __AddRatioCommand;
            }
        }

        //private ICommand __DelCommand;
        //public ICommand DelCommand {
        //    get {
        //        if (__DelCommand == null) {
        //            __DelCommand = new RelayCommand<object>((param) => Del_Data((GenPokerInsuranceRatioResult)param));
        //        }
        //        return __DelCommand;
        //    }
        //}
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
            //if (string.IsNullOrEmpty(PokerInsuranceTranDtlResult.BalChipAmt.ToString()) || string.IsNullOrEmpty(PokerInsuranceTranDtlResult.CapitalChipAmt.ToString()) || string.IsNullOrEmpty(PokerInsuranceTranDtlResult.SysBalChipAmt.ToString()) || string.IsNullOrEmpty(PokerInsuranceTranDtlResult.WinLossAmt.ToString())) {
            //    ShowMessage(DialogType.Caution, Lang.global_msgMissData);
            //    return false;
            //}
            //if (PokerInsuranceTranDtlResult.RowID == 0) {
            //    ShowMessage(DialogType.Caution, Lang.poker_missingInsCapital);
            //    return false;
            //}


            //if (PokerInsuranceRatioLst.Count() > 0) {
            //    decimal __TotalRatio = 0;
            //    foreach (GenPokerInsuranceRatioResult item in PokerInsuranceRatioLst) {
            //        __TotalRatio += item.Ratio ?? 0;
            //    }
            //    if (__TotalRatio / 100 > 1) {
            //        ShowMessage(DialogType.Caution, Lang.poker_msgTotalInsRatioRateCanNotMoreThan100_);
            //        return false;
            //    }
            //}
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
            //if (PokerInsuranceTranDtlResult != null) {
            //    wWinLossAmt = wBalChipAmt - wCapitalChipAmt;
            //}
        }

        private async void LoadData() {
            try {
                IsBusy = true;
                //GetPokerInsuranceTran_ByInsTranRIDRp _rp = new GetPokerInsuranceTran_ByInsTranRIDRp();

                //if (ParamIn.bRowID2 != 0) {
                //    _rp = await __repositoryDb.GetPokerInsuranceTran_ByInsTranRIDAsync(new GetPokerInsuranceTran_ByInsTranRIDRt {
                //        pPokerInsTranRID = (ParamIn == null) ? -1 : ParamIn.bRowID2
                //    });
                //    IsEnableBalChipAmtField = true;
                //} else {
                //    IsEnableBalChipAmtField = false;
                //}
                //GenPokerInsuranceRatioLstRp _rp2 = await __repositoryDb.GenPokerInsuranceRatioLstAsync(new GenPokerInsuranceRatioLstRt() {
                //    pPokerTranRid = (ParamIn == null) ? -1 : ParamIn.bRowID,

                //});
                //GetPokerTranAgentLstRp _rp3 = new GetPokerTranAgentLstRp();
                //_rp3 = await __repositoryDb.GetPokerTranAgentLstAsync(new GetPokerTranAgentLstRt() {
                //    pPokerTranRID = (ParamIn == null) ? -1 : ParamIn.bRowID
                //});
                //PokerTranAgentLst = new DataList<GetPokerTranAgentLstResult>(_rp3.wLst.Where(x => x.RecStage == "ACTIVE").ToList());

                //if (_rp2.msg == "OK" && (_rp.msg == "OK" || _rp.msg == null)) {
                //    PokerInsuranceRatioLst = new DataList<GenPokerInsuranceRatioResult>(_rp2.wLst);
                //    if (_rp.msg == "OK" && ParamIn.bRowID2 != 0) {
                //        PokerInsuranceTranDtlResult = _rp.wResult;
                //        wBalChipAmt = PokerInsuranceTranDtlResult.CapitalChipAmt;
                //        wCapitalChipAmt = PokerInsuranceTranDtlResult.CapitalChipAmt;
                //        wWinLossAmt = PokerInsuranceTranDtlResult.WinLossAmt;
                //    }
                //} else {
                //    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                //}
            } catch (Exception) {

                throw;

            } finally {
                IsBusy = false;
            }
        }

        private async void SaveData() {
            /*    try {
                    IsBusy = true;
                    SetProcessPokerSettlementRp _rtn = new SetProcessPokerSettlementRp();
                    SetProcessPokerSettlementRt _rt = new SetProcessPokerSettlementRt();
                    List<AgentListItem> _agentList = new List<AgentListItem>();
                    List<InsRatioItem> _insRatioList = new List<InsRatioItem>();
                    DataList<GenPokerInsuranceRatioResult> _tmpRatioLst = new DataList<GenPokerInsuranceRatioResult>();
                    GenPokerInsuranceRatioLstRp _rp = await __repositoryDb.GenPokerInsuranceRatioLst(new GenPokerInsuranceRatioLstRt() {
                        pPokerTranRid = (ParamIn == null) ? -1 : ParamIn.bRowID,
                    });
                    if (_rp.msg == "OK") {
                        OldPokerInsuranceRatioLst = new DataList<GenPokerInsuranceRatioResult>(_rp.wLst);
                        foreach (GenPokerInsuranceRatioResult item in PokerInsuranceRatioLst) {
                            if (OldPokerInsuranceRatioLst.Where(q => q.AgentCodeIn == item.AgentCodeIn && q.Ratio != item.Ratio).Any()) {
                                if (item.RecordState != "I") {
                                    _tmpRatioLst.Add(new GenPokerInsuranceRatioResult {
                                        AgentCodeIn = item.AgentCodeIn,
                                        Ratio = item.Ratio,
                                        RecordState = "U"
                                    });
                                } else {
                                    _tmpRatioLst.Add(new GenPokerInsuranceRatioResult {
                                        AgentCodeIn = item.AgentCodeIn,
                                        Ratio = item.Ratio,
                                        RecordState = "I"
                                    });
                                }
                            }

                            if (item.RecordState == "I") {
                                _tmpRatioLst.Add(new GenPokerInsuranceRatioResult {
                                    AgentCodeIn = item.AgentCodeIn,
                                    Ratio = item.Ratio,
                                    RecordState = "I"
                                });
                            }

                            if (DelPokerInsuranceRatioLst.Where(q => q.AgentCodeIn == item.AgentCodeIn).Any()) {
                                var _DelItem = DelPokerInsuranceRatioLst.Where(x => x.AgentCodeIn == item.AgentCodeIn).FirstOrDefault();
                                DelPokerInsuranceRatioLst.Remove(_DelItem);
                            }

                            if (item.RecordState == "N") {
                                _tmpRatioLst.Add(new GenPokerInsuranceRatioResult {
                                    AgentCodeIn = item.AgentCodeIn,
                                    Ratio = item.Ratio,
                                    RecordState = "N"
                                });
                            }


                        }
                    }

                    foreach (GenPokerInsuranceRatioResult item in DelPokerInsuranceRatioLst) {
                        _tmpRatioLst.Add(new GenPokerInsuranceRatioResult {
                            AgentCodeIn = item.AgentCodeIn,
                            Ratio = item.Ratio,
                            RecordState = "D"
                        });
                    }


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
                        foreach (GenPokerInsuranceRatioResult item in _tmpRatioLst) {
                            _insRatioList.Add(new InsRatioItem {
                                AgentCodeIn = item.AgentCodeIn,
                                Ratio = item.Ratio ?? 0,
                                RecordState = item.RecordState
                            });
                        }
                        _rt.pAgentList = _agentList.ToArray();
                        _rt.pInsRatioList = _insRatioList.ToArray();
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
                }*/
        }

        private void Add_Ratio() {
            CreatePopup(typeof(View.Popup.PokerRatioView), ViewModelCode.POKERRATIOVIEW, new ModelBase() { bRowID = ParamIn.bRowID }, false);
        }

        //private void Del_Data(GenPokerInsuranceRatioResult pItem) {
        //    PokerInsuranceRatioLst.Remove(pItem);
        //    if (pItem.RecordState != "I") {
        //        DelPokerInsuranceRatioLst.Add(pItem);
        //    }
        //}

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            if (pRtnType == PopupResultType.Success) {
                switch (pFunctionCd) {

                    //case ViewModelCode.POKERRATIOVIEW:   //Ratio
                    //    List<GenPokerInsuranceRatioResult> _tmpRemoveLst = PokerInsuranceRatioLst.Where(q => !string.IsNullOrEmpty(q.AgentCodeIn)).ToList();
                    //    foreach (var item in _tmpRemoveLst) {
                    //        if (((List<GenPokerInsuranceRatioResult>)pRtn.bData).Where(q => q.AgentCodeIn == item.AgentCodeIn).Any()) {
                    //            PokerInsuranceRatioLst.Remove(item);
                    //        }
                    //    }
                    //    foreach (var item in (List<GenPokerInsuranceRatioResult>)pRtn.bData) {
                    //        PokerInsuranceRatioLst.Add(item);
                    //    }
                    //    RaisePropertyChanged("PokerInsuranceRatioLst");


                    //    break;
                    #endregion

                }
            }
        }
    }
}
