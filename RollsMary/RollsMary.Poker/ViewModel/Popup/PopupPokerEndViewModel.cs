using GalaSoft.MvvmLight.Command;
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
        //private GetPokerInsuranceTran_ByInsTranRIDResult __PokerInsuranceTranDtlResult;
        //public GetPokerInsuranceTran_ByInsTranRIDResult PokerInsuranceTranDtlResult { get { return __PokerInsuranceTranDtlResult; } set { Set(() => PokerInsuranceTranDtlResult, ref __PokerInsuranceTranDtlResult, value); } }

        private DataList<GetPokerTranAgentLstResult> __PokerTranAgentLst;
        public DataList<GetPokerTranAgentLstResult> PokerTranAgentLst { get { return __PokerTranAgentLst; } set { Set(() => PokerTranAgentLst, ref __PokerTranAgentLst, value); } }

        //private DataList<GenPokerInsuranceRatioResult> __PokerInsuranceRatioLst;
        //public DataList<GenPokerInsuranceRatioResult> PokerInsuranceRatioLst { get { return __PokerInsuranceRatioLst; } set { Set(() => PokerInsuranceRatioLst, ref __PokerInsuranceRatioLst, value); } }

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

        private Visibility __IsShowSettlement = Visibility.Collapsed;
        public Visibility IsShowSettlement {
            get { return __IsShowSettlement; }
            set {
                Set(() => IsShowSettlement, ref __IsShowSettlement, value);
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
        #endregion

        #region command
        //private ICommand __PokerTableChipAmtChgCommand;
        //public ICommand PokerTableChipAmtChgCommand {
        //    get {
        //        if (__PokerTableChipAmtChgCommand == null) {
        //            __PokerTableChipAmtChgCommand = new RelayCommand<GetPokerTranAgentLstResult>(OnPokerTableChipAmtChgCommand);
        //        }
        //        return __PokerTableChipAmtChgCommand;
        //    }
        //}

        //private ICommand __BalChipAmtChgCommand;
        //public ICommand BalChipAmtChgCommand {
        //    get {
        //        if (__BalChipAmtChgCommand == null) {
        //            __BalChipAmtChgCommand = new RelayCommand(() => OnBalChipAmtChgCommand());
        //        }
        //        return __BalChipAmtChgCommand;
        //    }
        //}

        private bool __IsEnableBalChipAmtField;
        public bool IsEnableBalChipAmtField {
            get {

                return __IsEnableBalChipAmtField;
            }
            set {
                Set(() => IsEnableBalChipAmtField, ref __IsEnableBalChipAmtField, value);
            }
        }

        //private ICommand __Call_PokerEditInsuranceCommand;
        //public ICommand Call_PokerEditInsuranceCommand {
        //    get {
        //        if (__Call_PokerEditInsuranceCommand == null) {
        //            __Call_PokerEditInsuranceCommand = new RelayCommand<object>((param) => Call_PokerEditInsurance(param));
        //        }
        //        return __Call_PokerEditInsuranceCommand;
        //    }
        //}

        //private void Call_PokerEditInsurance(object pRecord) {

        //    GetPokerInsuranceTranResult GetPokerTranData = pRecord as GetPokerInsuranceTranResult;
        //    ModelBase _param = new ModelBase() {
        //        bData = GetPokerTranData,
        //        bActionType = ActionType.EDIT,
        //        bFunctionCd = ViewModelCode.POPUPPOKERINSURANCETRAN,
        //        bRowID = ParamIn.bRowID,
        //        bRowID2 = ParamIn.bRowID2
        //    };
        //    CreatePopup(typeof(PopupPokerInsuranceTranEditView), _param.bFunctionCd, _param, true);

        //}

        protected RelayCommand __CancelCommand;
        public RelayCommand CancelCommand {
            get {
                return __CancelCommand ??
                       (__CancelCommand =
                           new RelayCommand(() => PopupClose(false))
                       );
            }
        }

        protected RelayCommand __SubmitCommand;
        public RelayCommand SubmitCommand {
            get {
                return __SubmitCommand ??
                       (__SubmitCommand =
                           new RelayCommand(() => SubmitData())
                       );
            }
        }



        #endregion

        #region public function
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.POPUPPOKERPLAYEREND;
            ModuleTitle = ""; //Lang.typePOKERPLAYEREND_Core
            this.TitleName = ""; //Lang.typePOKERPLAYEREND_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            LoadData();
            base.Preload();
        }

        public override bool Before_SaveCommand() {
            if (wPokerPlayerEndGameType == null && ParamIn.bFlowCd == "POPUPPOKERPLAYEREND") {
                ShowMessage(DialogType.Caution, Lang.global_msgMissData);
                return false;
            }

            return base.Before_SaveCommand();
        }

        public override void PopupClose(bool pResult = false) {
            //if (pResult) {
            //    SaveData();
            //    base.Run_SaveCommand();
            //}
            base.PopupClose(pResult);

        }

        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }

        public void SubmitData() {
            Check_ActionCodeProcess("UPDATE", new ModelBase() { bActionType = ActionType.UPDATE }, ViewModelCode.POPUPPOKERPLAYEREND);
            //SaveData();
            //base.Run_SaveCommand();
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            if (pFunctionCd == ViewModelCode.POPUPPOKERPLAYEREND) {
                SaveData();
            }
        }
        #endregion

        #region private function
        //private void OnPokerTableChipAmtChgCommand(GetPokerTranAgentLstResult item) {
        //    UpdateWinLossByPlayer(item);
        //}
        //private void OnBalChipAmtChgCommand() {
        //    UpdateWinLossByGame();
        //}

        private void UpdateWinLossByPlayer(GetPokerTranAgentLstResult item) {
            if (item != null) {
                item.WinLossAmt = item.TableChipAmt - item.ChipAmt;
                PokerTranAgentLst.Where(x => x.PokerAgentRollRID == item.PokerAgentRollRID).FirstOrDefault().WinLossAmt = item.WinLossAmt;
            }
        }

        //private void UpdateWinLossByGame() {
        //    if (PokerInsuranceTranDtlResult != null) {
        //        wWinLossAmt = wBalChipAmt - wCapitalChipAmt;
        //    }
        //}

        private async void LoadData() {
            try {
                IsBusy = true;
                if (ParamIn != null) {
                    //GetPokerInsuranceTran_ByInsTranRIDRp _rp = new GetPokerInsuranceTran_ByInsTranRIDRp();
                    //    GetPokerTranAgentLstRp _rp2 = new GetPokerTranAgentLstRp();
                    //  GenPokerInsuranceRatioLstRp _rp3 = new GenPokerInsuranceRatioLstRp();
                    /*  _rp3 = await __repositoryDb.GenPokerInsuranceRatioLst(new GenPokerInsuranceRatioLstRt() {
                          pPokerTranRid = (ParamIn == null) ? -1 : ParamIn.bRowID,

                      });*/

                    /*
                    if (ParamIn.bRowID2 != 0) {
                        _rp = await __repositoryDb.GetPokerInsuranceTran_ByInsTranRID(new GetPokerInsuranceTran_ByInsTranRIDRt {
                            pPokerInsTranRID = (ParamIn == null) ? -1 : ParamIn.bRowID2,
                        });
                        IsEnableBalChipAmtField = true;
                    } else {
                        IsEnableBalChipAmtField = false;
                    }*/
                    GetPokerTranAgentLstRp _rp2 = await __repositoryDb.GetPokerTranAgentLstAsync(new GetPokerTranAgentLstRt() {
                        pPokerTranRID = (ParamIn == null) ? -1 : ParamIn.bRowID
                    });


                    //_rp.msg == null-->Handle no any open insurance tran condition
                    //  if ((_rp.msg == "OK" || _rp.msg == null) && _rp2.msg == "OK" && _rp3.msg == "OK") {

                    if (_rp2.msg == "OK") {
                        /* PokerInsuranceRatioLst = new DataList<GenPokerInsuranceRatioResult>(_rp3.wLst);
                       PokerInsuranceTranDtlResult = _rp.wResult;

                       if (_rp != null && ParamIn.bRowID2 != 0) {
                           wBalChipAmt = PokerInsuranceTranDtlResult.CapitalChipAmt;
                           wCapitalChipAmt = PokerInsuranceTranDtlResult.CapitalChipAmt;
                           wWinLossAmt = PokerInsuranceTranDtlResult.WinLossAmt;
                       }*/


                        if (ParamIn.bFlowCd == "POPUPPOKERGAMEEND") {
                            PokerTranAgentLst = new DataList<GetPokerTranAgentLstResult>(_rp2.wLst.ToList());
                            IsShowPlayerEndGameType = Visibility.Collapsed;
                            ViewModeTitle = Lang.txtPokerGame_Ended;
                            IsShowSettlement = Visibility.Visible;
                        } else if (ParamIn.bFlowCd == "POPUPPOKERPLAYEREND") {
                            PokerTranAgentLst = new DataList<GetPokerTranAgentLstResult>(_rp2.wLst.Where(w => w.AgentCodeIn == ParamIn.bAgentCodeIn).ToList());
                            ViewModeTitle = Lang.txtPokerPlayer_Departured;
                        }
                    } else {
                        //   ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg + "," + _rp2.msg);
                        ShowMessage(DialogType.Error, Lang.global_msgError + " " + _rp2.msg);
                    }
                }
            } catch (Exception) {

                throw;

            } finally {
                IsBusy = false;
            }
        }

        private async void SaveData() {
            SetProcessPokerSettlementRp _rtn = new SetProcessPokerSettlementRp();
            SetProcessPokerTranAgentRp _setRtn = new SetProcessPokerTranAgentRp();
            try {
                IsBusy = true;
                SetProcessPokerSettlementRt _rt = new SetProcessPokerSettlementRt();
                List<SetProcessPokerTranAgentItem> _agentList = new List<SetProcessPokerTranAgentItem>();
                SetProcessPokerTranAgentRt _setAgentListRt = new SetProcessPokerTranAgentRt();
                List<SetProcessPokerTranAgentItem> _PokerAgentList = new List<SetProcessPokerTranAgentItem>();


                DataList<GetPokerTranAgentLstResult> PokerTranAgenRollLst = new DataList<GetPokerTranAgentLstResult>(PokerTranAgentLst.Where(a => a.PokerTranAgentRollRID == ParamIn.bRowID2).ToList());
                //   if (PokerTranAgentLst.Any() && ParamIn != null) {
                if (ParamIn != null) {
                    foreach (GetPokerTranAgentLstResult item in PokerTranAgenRollLst) {

                        _PokerAgentList.Add(new SetProcessPokerTranAgentItem {
                            PokerTranAgentRollRID = item.PokerTranAgentRollRID,
                            PokerAgentRollRID = item.PokerAgentRollRID,
                            AgentCodeIn = item.AgentCodeIn,
                            AuthAgentCodeIn = item.AuthAgentCodeIn,
                            SeatID = item.SeatID,
                            SeatType = item.SeatType,
                            SysRemark = item.SysRemark,
                            SMSRemark = item.SMSRemark,
                            RecStage = item.RecStage,
                            PokerTranAgentRollStatus = "T",
                            StartDT = item.StartDT,
                            EndDT = item.EndDT,
                            CustCName = item.CustCName,
                            CustType = item.CustType,
                            CustNickName = item.CustNickName,
                            CustRid = item.CustRid ?? 0,
                            UpdBy = base.UpdateUserRid ?? 0,
                            UpdDT = DateTime.Now.AddHours(8)
                        });

                        //_agentList.Add(new SetProcessPokerTranAgentItem {

                        //    PokerTranAgentRollRID = item.PokerTranAgentRollRID,
                        //    PokerAgentRollRID = item.PokerAgentRollRID,
                        //    AgentCodeIn = item.AgentCodeIn,
                        //    AuthAgentCodeIn = item.AuthAgentCodeIn,
                        //    SeatID = item.SeatID,
                        //    SeatType = item.SeatType,
                        //    SysRemark = item.SysRemark,
                        //    SMSRemark = item.SMSRemark,
                        //    RecStage = "TERM",
                        //    StartDT = item.StartDT,
                        //    EndDT = item.EndDT,
                        //    UpdBy = base.UpdateUserRid ?? 0,
                        //    UpdDT = DateTime.Now.AddHours(8)
                        //});
                    }

                    _setAgentListRt.PokerTranRID = ParamIn.bRowID;
                    _setAgentListRt.pAgentList = _PokerAgentList.ToArray();



                    if (ParamIn.bFlowCd == "POPUPPOKERPLAYEREND") {
                        _setRtn = await __repositoryDb.SetProcessPokerTranAgentAsync(_setAgentListRt);


                        if (_setRtn.msg == "OK") {
                            ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                            base.Run_CloseCommand(true);
                        } else {
                            ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _setRtn.ToString());
                        }

                    } else if (ParamIn.bFlowCd == "POPUPPOKERGAMEEND") {

                        _rt.pAgentList = _PokerAgentList.ToArray();
                        _rt.pPokerTranRID = ParamIn.bRowID;
                        _rt.pPokerInsTranRID = ParamIn.bRowID2;
                        _rt.pPokerInsBalChipAmt = wBalChipAmt;
                        _rt.pActionType = 'F';
                        _rt.pMainCompNo = 10;
                        _rt.pUpdBy = base.UpdateUserRid ?? 0;


                        _rtn = await __repositoryDb.SetProcessPokerSettlementAsync(_rt);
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
                /*
                if (_rtn.msg == "OK" && ParamIn.bFlowCd != "POPUPPOKERGAMEEND") {
                    ModelBase _param = new ModelBase() {
                        bActionType = ActionType.EDIT,
                        bFunctionCd = ViewModelCode.POPUPPOKERINSURANCETRAN,
                        bRowID = ParamIn.bRowID,
                        bRowID2 = ParamIn.bRowID2
                    };
                    CreatePopup(typeof(PopupPokerInsuranceTranEditView), _param.bFunctionCd, _param, true);
                }*/
            }
        }
        #endregion

    }
}
