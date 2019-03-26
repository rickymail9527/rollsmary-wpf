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
                    _UcAgentCodeVM.IncludeTerminate = "I";
                    _UcAgentCodeVM.VisAgentCodeText = Visibility.Collapsed;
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

        private GetPokerInsuranceTran_ByInsTranRIDResult __PokerInsuranceTranResult;
        public GetPokerInsuranceTran_ByInsTranRIDResult PokerInsuranceTranResult { get { return __PokerInsuranceTranResult; } set { Set(() => PokerInsuranceTranResult, ref __PokerInsuranceTranResult, value); } }

        private DataList<GenPokerInsuranceRatioResult> __PokerInsuranceRatioLst;

        public DataList<GenPokerInsuranceRatioResult> PokerInsuranceRatioLst { get { return __PokerInsuranceRatioLst; } set { Set(() => PokerInsuranceRatioLst, ref __PokerInsuranceRatioLst, value); } }

        private string __wPokerPlayerStatus;
        public string wPokerPlayerStatus {
            get {

                return __wPokerPlayerStatus;
            }
            set {
                Set(() => wPokerPlayerStatus, ref __wPokerPlayerStatus, value);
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

        private decimal __wPokerChipAmt;
        public decimal wPokerChipAmt {
            get {

                return __wPokerChipAmt;
            }
            set {
                Set(() => wPokerChipAmt, ref __wPokerChipAmt, value);
            }
        }

        //private bool __wIsPlayerActived;
        //public bool wIsPlayerActived {
        //    get {

        //        return __wIsPlayerActived;
        //    }
        //    set {
        //        Set(() => wIsPlayerActived, ref __wIsPlayerActived, value);
        //    }
        //}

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

        //private string __wPokerTeamAgent_Commission;
        //public string wPokerTeamAgent_Commission {
        //    get {

        //        return __wPokerTeamAgent_Commission = "2%";
        //    }
        //    set {
        //        Set(() => wPokerTeamAgent_Commission, ref __wPokerTeamAgent_Commission, value);
        //    }
        //}

        //private string __wPokerCompany_Commission;
        //public string wPokerCompany_Commission {
        //    get {

        //        return __wPokerCompany_Commission = "1%";
        //    }
        //    set {
        //        Set(() => wPokerCompany_Commission, ref __wPokerCompany_Commission, value);
        //    }
        //}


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
            FunctionCd = ViewModelCode.POPUPPOKERPLAYERADDCAPITAL;
            ModuleTitle = Lang.typePOKERPLAYERADDCAPITAL_Core;
            this.TitleName = Lang.typePOKERPLAYERADDCAPITAL_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {

            LoadData();
            base.Preload();
        }

        public override bool Before_SaveCommand() {
            if (string.IsNullOrEmpty(UcAgentCodeVM.wAgentCodeIn) || string.IsNullOrEmpty(wPokerPlayerStatus)) {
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
            if (PokerInsuranceTranResult != null) {
                PokerInsuranceTranResult.WinLossAmt = PokerInsuranceTranResult.BalChipAmt - PokerInsuranceTranResult.CapitalChipAmt;
            }
        }
        private async void LoadData() {
            try {
                IsBusy = true;
                GetPokerInsuranceTran_ByInsTranRIDRp _rp2 = new GetPokerInsuranceTran_ByInsTranRIDRp();
                GetPokerTranAgentLstRp _rp = await __repositoryDb.GetPokerTranAgentLst(new GetPokerTranAgentLstRt() {
                    pPokerTranRID = (ParamIn == null) ? -1 : ParamIn.bRowID
                });
                if (ParamIn.bRowID2 != 0) {
                    _rp2 = await __repositoryDb.GetPokerInsuranceTran_ByInsTranRID(new GetPokerInsuranceTran_ByInsTranRIDRt {
                        pPokerInsTranRID = (ParamIn == null) ? -1 : ParamIn.bRowID2
                    });
                }
                GenPokerInsuranceRatioLstRp _rp3 = await __repositoryDb.GenPokerInsuranceRatioLst(new GenPokerInsuranceRatioLstRt() {
                    pPokerTranRid = (ParamIn == null) ? -1 : ParamIn.bRowID,

                });

                if (ParamIn.bFunctionCd == "POPUPPOKERINSURANCEADDCAPITAL") {
                    IsNewPlayer = false;
                    IsEditPlayer = false;
                    IsAddCapital = Visibility.Visible;
                    IsShowChipAmt = Visibility.Collapsed;
                    ViewModeTitle = Lang.typePOKERPLAYERADDCAPITAL_Core;
                } else if (ParamIn.bFunctionCd == "POPUPPOKERPLAYERDTL" && ParamIn.bAgentCodeIn == "") {
                    IsNewPlayer = true;
                    IsEditPlayer = true;
                    IsAddCapital = Visibility.Visible;
                    IsShowChipAmt = Visibility.Visible;
                    ViewModeTitle = Lang.typePOKERPLAYERDTL_core;
                } else if (ParamIn.bFunctionCd == "POPUPPOKERPLAYERDTL" && ParamIn.bAgentCodeIn != "") {
                    IsNewPlayer = false;
                    IsEditPlayer = true;
                    IsAddCapital = Visibility.Collapsed;
                    IsShowChipAmt = Visibility.Collapsed;
                    ViewModeTitle = Lang.typePOKERPLAYERDTL_core;
                }

                if (_rp.msg == "OK" && _rp3.msg == "OK" && _rp.wRecordCount > 0) {
                    UcAgentCodeVM.wAgentCodeIn = ParamIn.bAgentCodeIn;
                    PokerInsuranceRatioLst = new DataList<GenPokerInsuranceRatioResult>(_rp3.wLst);
                    __PokerTranAgentLst = new DataList<GetPokerTranAgentLstResult>(_rp.wLst);
                    if (ParamIn.bAgentCodeIn != "") {
                        wPokerPlayerStatus = __PokerTranAgentLst.Where(x => x.AgentCodeIn == ParamIn.bAgentCodeIn).FirstOrDefault().RecStage;
                    }
                    // wIsPlayerActived = (wPokerPlayerStatus == "ACTIVE") ? false : true;
                    if (_rp2.msg == "OK") {
                        PokerInsuranceTranResult = _rp2.wResult;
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

                SetProcessPokerAddCapitalRequestRp PokeraddCapitalRp = new SetProcessPokerAddCapitalRequestRp();
                SetProcessPokerAddCapitalRequestRt pRt = new SetProcessPokerAddCapitalRequestRt();

                List<PokerAddCapitalItem> Item = new List<PokerAddCapitalItem>();
                Item.Add(new PokerAddCapitalItem {
                    RowID = 0,
                    PokerTranRID = ParamIn.bRowID,
                    PokaiAppRID = "",
                    AgentCodeIn = UcAgentCodeVM.wAgentCodeIn,
                    RecStage = wPokerPlayerStatus,
                    CapitalType = "FUND_IN",
                    CapitalAmt = __wPokerAddedCapitalAmt_ByCard,
                    CapitalMAmt = __wPokerAddedCapitalAmt_IOU,
                    ChipAmt = wPokerChipAmt,
                    CompCommRate = 0,
                    AgentCommRate = 0,
                    UpdBy = base.UpdateUserRid ?? 0,
                    UUID = "",
                    HasIVR = "",
                    IVRPWD = "",
                    InsBalanceChipAmt = PokerInsuranceTranResult.BalChipAmt
                });


                pRt.MainCompNo = LoginInfo.wCompNo;
                pRt.PokerAddCapitalList = Item.ToArray();

                PokeraddCapitalRp = await __repositoryDb.SetProcessPokerAddCapitalRequest(pRt);


                if (PokeraddCapitalRp.msg == "OK") {
                    //if (PokerInsuranceTranResult.WinLossAmt != 0) {
                    //    SetProcessPokerSettlementRp _rtn = new SetProcessPokerSettlementRp();
                    //    SetProcessPokerSettlementRt _rt = new SetProcessPokerSettlementRt();
                    //    List<AgentListItem> _agentList = new List<AgentListItem>();
                    //    if (ParamIn != null) {
                    //        foreach (GetPokerTranAgentLstResult item in PokerTranAgentLst) {
                    //            _agentList.Add(new AgentListItem {
                    //                AgentCodeIn = item.AgentCodeIn,
                    //                RecStage = item.RecStage,
                    //                CapitalAmt = item.CapitalAmt,
                    //                ChipAmt = item.ChipAmt,
                    //                tableChipAmt = item.TableChipAmt,
                    //                WinLossAmt = item.WinLossAmt
                    //            });
                    //        }
                    //        _rt.pAgentList = _agentList.ToArray();
                    //        _rt.pPokerTranRID = ParamIn.bRowID;
                    //        _rt.pMainCompNo = 10;
                    //        _rt.pUpdBy = base.UpdateUserRid ?? 0;
                    //        _rt.pActionType = 'S';
                    //        _rt.pPokerInsTranRID = ParamIn.bRowID2;
                    //        _rt.pPokerInsBalChipAmt = PokerInsuranceTranResult.BalChipAmt;
                    //        _rt.pMainCompNo = 10;
                    //        _rt.pUpdBy = base.UpdateUserRid ?? 0;
                    //        _rtn = await __repositoryDb.SetProcessPokerSettlement(_rt);
                    //        if (_rtn.msg == "OK") {

                    //        } else {
                    //            ShowMessage(DialogType.Error, Lang.global_msgError + "/n" + PokeraddCapitalRp.msg);
                    //        }
                    //    }
                    //}
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "/n" + PokeraddCapitalRp.msg);
                }

            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + "/n" + _ex.Message);
            } finally {
                IsBusy = false;
            }


            Run_CloseCommand(PopupResultType.Success);
        }
        #endregion

    }
}
