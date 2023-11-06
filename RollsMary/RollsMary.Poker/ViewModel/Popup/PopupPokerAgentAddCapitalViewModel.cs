using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel.UserControls;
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
        private UcAgentViewModel _UcAgentCodeVM;
        public UcAgentViewModel UcAgentCodeVM {
            get {
                //Load when using control
                if (_UcAgentCodeVM == null) {
                    _UcAgentCodeVM = new RollsMary.Base.ViewModel.UserControls.UcAgentViewModel(this.FunctionCd);
                    _UcAgentCodeVM.VisAgentCodeText = Visibility.Collapsed;
                    _UcAgentCodeVM.IsShowAgentRemark = false;
                    _UcAgentCodeVM.PropertyChanged += UcAgentCodeVM_PropertyChanged;
                }
                return _UcAgentCodeVM;
            }
        }

        private void UcAgentCodeVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {

            if (e.PropertyName == "wAgentCodeIn") {
                UcAgentViewModel avm = sender as UcAgentViewModel;
                if (!string.IsNullOrEmpty(avm.wAgentCodeIn)) {
                    GetPokerAgentRoll(avm.wAgentCodeIn);
                    GetPitTranCustList_Poker(avm.wAgentCodeIn);
                    GetPitTranCustList_PokerLst("OWNER");
                } else {
                    PokerAgentRollLstByAgentCodeIn = __PokerAgentRollLst;
                }
            }
        }







        private DataList<GetPokerTranAgentLstResult> __PokerTranAgentLst;

        public DataList<GetPokerTranAgentLstResult> PokerTranAgentLst {
            get {
                return __PokerTranAgentLst;
            }
            set {
                Set(() => PokerTranAgentLst, ref __PokerTranAgentLst, value);
            }
        }


        private DataList<GetPokerAgentRollLstResult> __PokerAgentRollLst;

        public DataList<GetPokerAgentRollLstResult> PokerAgentRollLst {
            get {
                return __PokerAgentRollLst;
            }

            set {
                Set(() => PokerAgentRollLst, ref __PokerAgentRollLst, value);
            }
        }


        private DataList<GetPokerAgentRollLstResult> __PokerAgentRollLstByAgentCodeIn;

        public DataList<GetPokerAgentRollLstResult> PokerAgentRollLstByAgentCodeIn {
            get {
                if (__PokerAgentRollLstByAgentCodeIn == null) {
                    __PokerAgentRollLstByAgentCodeIn = new DataList<GetPokerAgentRollLstResult>();
                }
                return __PokerAgentRollLstByAgentCodeIn;
            }

            set {
                Set(() => PokerAgentRollLstByAgentCodeIn, ref __PokerAgentRollLstByAgentCodeIn, value);
            }
        }

        private GetPokerAgentRollLstResult __PokerAgentRollData;

        public GetPokerAgentRollLstResult PokerAgentRollData {
            get {
                return __PokerAgentRollData;
            }
            set {
                Set(() => PokerAgentRollData, ref __PokerAgentRollData, value);
                UcAgentCodeVM.wAgentCodeIn = PokerAgentRollData.AgentCodeIn;
            }

        }



        private GetPitTranCustList_PokerResult __PitTranAgentData;

        public GetPitTranCustList_PokerResult PitTranAgentData {
            get {
                return __PitTranAgentData;
            }

            set {
                Set(() => PitTranAgentData, ref __PitTranAgentData, value);
            }
        }


        private DataList<GetPitTranCustList_PokerResult> __PitTranAgentLst;

        public DataList<GetPitTranCustList_PokerResult> PitTranAgentLst {
            get {
                return __PitTranAgentLst;
            }

            set {
                Set(() => PitTranAgentLst, ref __PitTranAgentLst, value);
            }
        }


        private DataList<GetPitTranCustList_PokerResult> __PitTranAgentLstByOperatorType;

        public DataList<GetPitTranCustList_PokerResult> PitTranAgentLstByOperatorType {
            get {
                return __PitTranAgentLstByOperatorType;
            }

            set {
                Set(() => PitTranAgentLstByOperatorType, ref __PitTranAgentLstByOperatorType, value);
            }
        }


        private DataList<GetPitTranCustList_PokerResult> __PitTranPlayerLst;

        public DataList<GetPitTranCustList_PokerResult> PitTranPlayerLst {
            get {
                return __PitTranPlayerLst;
            }
            set {
                Set(() => PitTranPlayerLst, ref __PitTranPlayerLst, value);
            }
        }

        private GetPitTranCustList_PokerResult __PitTranPlayerData;
        public GetPitTranCustList_PokerResult PitTranPlayerData {
            get {
                return __PitTranPlayerData;
            }

            set {
                Set(() => PitTranAgentData, ref __PitTranAgentData, value);
                CustType = PitTranAgentData.CustType;
                CustIDType = PitTranAgentData.IDType;
                CustIDNo = PitTranAgentData.IDNo;
                CustCName = PitTranAgentData.CName;
                CustNickName = PitTranAgentData.NickName;
                CustRemark = PitTranAgentData.CustRemark;
                CustRID = PitTranAgentData.ReferRID ?? 0;
            }

        }

        private GetPokerTran_ByRowIDResult __PokerTranData;

        public GetPokerTran_ByRowIDResult PokerTranData {
            get {
                if (__PokerTranData == null) {
                    __PokerTranData = new GetPokerTran_ByRowIDResult();
                }
                return __PokerTranData;
            }
            set {
                Set(() => PokerTranData, ref __PokerTranData, value);
            }
        }

        private string __Operator;
        public string Operator {
            get {
                return __Operator;
            }
            set {
                Set(() => Operator, ref __Operator, value);
                GetPitTranCustList_PokerLst(Operator);
            }
        }

        private string __IsAgentSelfBet;
        public string IsAgentSelfBet {
            get {
                return __IsAgentSelfBet;
            }
            set {
                Set(() => IsAgentSelfBet, ref __IsAgentSelfBet, value);
                PlayType = value == "N" ? "AGENT" : "GAMBLERS";
                if (value == "Y") {
                    CustType = "";
                    CustIDType = "";
                    CustIDNo = "";
                    CustCName = "";
                    CustNickName = "";
                    CustRemark = "";
                    CustRID = 0;
                    IsVisCustInfo = false;
                } else {
                    CustType = "CUST";
                    IsVisCustInfo = true;
                }
            }
        }


        private string __PlayType;
        public string PlayType {
            get {
                return __PlayType;
            }
            set {
                Set(() => PlayType, ref __PlayType, value);
            }
        }




        private string __SelectedDocumentType;
        public string SelectedDocumentType {
            get {
                return __SelectedDocumentType;
            }
            set {
                Set(() => SelectedDocumentType, ref __SelectedDocumentType, value);
            }
        }

        private string __CustType;
        public string CustType {
            get {
                return __CustType;
            }
            set {
                Set(() => CustType, ref __CustType, value);
                IsCust = value == "CUST" ? true : false;
                if (CustRID == 0 && CustType == "WALKIN") {
                    CustIDNo = "";
                    CustIDType = "";
                }
            }
        }

        private string __CustIDType;
        public string CustIDType {
            get {
                return __CustIDType;
            }
            set {
                Set(() => CustIDType, ref __CustIDType, value);
            }
        }

        private string __CustIDNo;
        public string CustIDNo {
            get {
                return __CustIDNo;
            }
            set {
                Set(() => CustIDNo, ref __CustIDNo, value);
            }
        }


        private string __CustCName;
        public string CustCName {
            get {
                return __CustCName;
            }
            set {
                Set(() => CustCName, ref __CustCName, value);
            }
        }

        private string __CustNickName;
        public string CustNickName {
            get {
                return __CustNickName;
            }
            set {
                Set(() => CustNickName, ref __CustNickName, value);
            }
        }

        private string __CustRemark;
        public string CustRemark {
            get {
                return __CustRemark;
            }
            set {
                Set(() => CustRemark, ref __CustRemark, value);
            }
        }

        private bool __IsAddNewCust = false;
        public bool IsAddNewCust {
            get {
                return __IsAddNewCust;
            }
            set {
                Set(() => IsAddNewCust, ref __IsAddNewCust, value);
            }
        }

        private long __CustRID;
        public long CustRID {
            get {
                return __CustRID;
            }
            set {
                Set(() => CustRID, ref __CustRID, value);
                if (CustRID == 0) {
                    IsAddNewCust = true;
                } else {
                    IsAddNewCust = false;
                }
            }
        }


        private bool __IsCust;
        public bool IsCust {
            get {
                return __IsCust;
            }
            set {
                Set(() => IsCust, ref __IsCust, value);
            }
        }

        private bool __IsVisCustInfo;
        public bool IsVisCustInfo {
            get {
                return __IsVisCustInfo;
            }
            set {
                Set(() => IsVisCustInfo, ref __IsVisCustInfo, value);
            }
        }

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

        #endregion

        #region command


        private ICommand __Call_AddPokerCustomerCommand;
        public ICommand Call_AddPokerCustomerCommand {
            get {
                if (__Call_AddPokerCustomerCommand == null) {
                    __Call_AddPokerCustomerCommand = new RelayCommand(() => Call_AddPokerCustomer());
                }
                return __Call_AddPokerCustomerCommand;
            }
        }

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

            if (PokerAgentRollData == null && ParamIn.bType == "NewPlayer") {
                ShowMessage(DialogType.Caution, Lang.txtPlsChoosePokerAgentRoll);
                return false;
            }

            if (CustRID == 0 && (CustIDType == "" || CustIDNo == "" || CustCName == "") && IsCust) {
                ShowMessage(DialogType.Caution, Lang.global_msgMissData);
                return false;
            }

            if (CustRID == 0 && CustCName == "" && !IsCust) {
                ShowMessage(DialogType.Caution, Lang.global_msgMissData);
                return false;
            }



            if (ParamIn.bData != null && ParamIn.bType == "NewPlayer") {
                GetPokerTran_ByRowIDResult __PokerTranData = ParamIn.bData as GetPokerTran_ByRowIDResult;
                if (__PokerTranData.RecStage == "FINISHED" || __PokerTranData.RecStage == "PENDING") {
                    ShowMessage(DialogType.Caution, Lang.txtPokerErrorMsg_CannotAddPlayer);
                    return false;
                }
            }


            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }

        #endregion

        #region private function


        private async void LoadData() {
            IsBusy = true;
            try {
                if (ParamIn.bType == "NewPlayer") {

                    PokerTranData = ParamIn.bData as GetPokerTran_ByRowIDResult;
                    GetPokerAgentRollLstRp _rtn = await __repositoryDb.GetPokerAgentRollLstAsync(new GetPokerAgentRollLstRt() {
                        pCompNo = LoginInfo.wCompNo,
                        pCageCodeIn = LoginInfo.wCageCodeIn
                    });
                    PokerAgentRollLst = new DataList<GetPokerAgentRollLstResult>(_rtn.wResult.ToList());
                    PokerAgentRollLstByAgentCodeIn = PokerAgentRollLst;


                    Operator = "OWNER";
                    IsAgentSelfBet = "Y";
                    IsVisCustInfo = false;
                } else {
                    var __obj = ParamIn.bData as GetPokerTranAgentLstResult;
                    GetPokerTranAgentLstRp _rp = await __repositoryDb.GetPokerTranAgentLstAsync(new GetPokerTranAgentLstRt() {
                        pPokerTranRID = (ParamIn == null) ? -1 : ParamIn.bRowID
                    });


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
                        __PokerTranAgentLst = new DataList<GetPokerTranAgentLstResult>(_rp.wLst);
                        if (ParamIn.bAgentCodeIn != "" && _rp.wRecordCount > 0) {
                            wPokerPlayerStatus = __PokerTranAgentLst.Where(x => x.AgentCodeIn == ParamIn.bAgentCodeIn).FirstOrDefault().RecStage;
                        }

                        if (IsNewPlayer) {
                            UcAgentCodeVM.wIsEnabled = true;
                        } else {
                            UcAgentCodeVM.wIsEnabled = false;
                        }

                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                    }
                }


            } catch (Exception) {

                throw;

            } finally {
                IsBusy = false;

            }

        }


        private void GetPitTranCustList_PokerLst(string CustType) {
            if (PitTranAgentLst != null && PitTranAgentLst.Count() > 0) {
                PitTranAgentLstByOperatorType = new DataList<GetPitTranCustList_PokerResult>();
                PitTranAgentLstByOperatorType = new DataList<GetPitTranCustList_PokerResult>(PitTranAgentLst.Where(q => q.CustType == CustType).ToList());
            }
        }

        private void GetPokerAgentRoll(string AgentCodeIn) {
            if (PokerAgentRollLst != null && PokerAgentRollLst.Count() > 0) {
                PokerAgentRollLstByAgentCodeIn = new DataList<GetPokerAgentRollLstResult>(__PokerAgentRollLst.Where(q => q.AgentCodeIn == AgentCodeIn).ToList());
            } else if (AgentCodeIn == "") {
                PokerAgentRollLstByAgentCodeIn = __PokerAgentRollLst;
            }
        }

        private void GetPitTranCustList_Poker(string AgentCodeIn) {

            GetPitTranCustList_PokerRp _rtn2 = __repositoryDb.GetPitTranCustList_Poker(new GetPitTranCustList_PokerRt() {
                pAgentCodeIn = AgentCodeIn
            });

            PitTranAgentLst = new DataList<GetPitTranCustList_PokerResult>(_rtn2.wLst.ToList().Where(q => q.CustType == "BOSS" || q.CustType == "AUTH" || q.CustType == "OWNER"));
            PitTranPlayerLst = new DataList<GetPitTranCustList_PokerResult>(_rtn2.wLst.ToList().Where(q => q.CustType == "CUST" || q.CustType == "WALKIN"));
        }



        private void Call_AddPokerCustomer() {
            CustType = "CUST";
            CustIDType = "";
            CustIDNo = "";
            CustCName = "";
            CustNickName = "";
            CustRemark = "";
            CustRID = 0;
            PitTranPlayerData = new GetPitTranCustList_PokerResult();
        }

        private async void SaveData() {
            if (ParamIn.bType == "NewPlayer") {

                SetProcessPokerTranAgentRp __rp = new SetProcessPokerTranAgentRp();
                SetProcessPokerTranAgentRt _pRt = new SetProcessPokerTranAgentRt();
                List<SetProcessPokerTranAgentItem> __AgentListItem = new List<SetProcessPokerTranAgentItem>();
                List<AmtItem> __ChipAmtItem = new List<AmtItem>();
                List<AmtItem> __TableChipAmtItem = new List<AmtItem>();

                List<GetPokerTranAgentCapitalLstResult> __TempPokerTranAgentCapitalLst = new List<GetPokerTranAgentCapitalLstResult>();
                __AgentListItem.Add(new SetProcessPokerTranAgentItem {
                    PokerTranAgentRollRID = 0,
                    PokerAgentRollRID = PokerAgentRollData.PokerAgentRollRID,
                    AgentCodeIn = UcAgentCodeVM.wAgentCodeIn,
                    AuthAgentCodeIn = "",
                    SysRemark = "",
                    SMSRemark = "",
                    StartDT = DateTime.UtcNow.AddHours(8),
                    EndDT = null,
                    RecStage = "ACTIVE",
                    UpdBy = base.UpdateUserRid,
                    UpdDT = DateTime.UtcNow.AddHours(8),
                    SeatID = 0,
                    SeatType = "SIT",
                    PokerTranAgentRollStatus = "A",
                    CompNo = PokerAgentRollData.CompNo,
                    CageCodeIn = PokerAgentRollData.CageCodeIn,
                    PlayType = IsAgentSelfBet == "N" ? "AGENT" : "GAMBLERS",
                    CustType = CustType,
                    CustRid = CustRID,
                    CustCName = CustCName,
                    CustNickName = CustNickName,
                    CustIDType = CustIDType,
                    CustIDNo = CustIDNo,
                    CustRemark = CustRemark
                }
             );

                _pRt.PokerTranRID = PokerTranData.PokerTranRID;
                _pRt.PokaiAppRID = PokerTranData.PokaiAppRID;
                _pRt.pTableRID = PokerTranData.TableRID;
                _pRt.pRecStage = PokerTranData.RecStage;


                _pRt.pAgentList = __AgentListItem.ToArray();
                _pRt.pChipAmtList = __ChipAmtItem.ToArray();
                _pRt.pTableChipAmtList = __TableChipAmtItem.ToArray();

                __rp = await __repositoryDb.SetProcessPokerTranAgentAsync(_pRt);


                if (__rp.msg == "OK") {
                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "/n" + __rp.msg);
                }

            } else {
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
                }

            }
            Run_CloseCommand(PopupResultType.Success);
        }
        #endregion

    }
}
