using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Poker.Model;
using RollsMary.Poker.PokerService;
using RollsMary.Poker.Service;
using RollsMary.Poker.View;
using RollsMary.Poker.View.Popup;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;
using System.Windows.Input;

namespace RollsMary.Poker.ViewModel {
    /// <summary>
    /// 戶口資料 > 戶口列表
    /// </summary>
    public class PokerDtlV2ViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (_UcPagerVM != null) {

                _UcPagerVM.Cleanup();
            }

            if (UcUnderPagerVM != null) {

                UcUnderPagerVM.Cleanup();
            }

            if (__startUcDateVM != null)
                __startUcDateVM.Cleanup();
            base.Cleanup();


            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PokerDtlViewModel>(TypeKey);

        }

        private IPokerRepository _repository;

        public PokerDtlV2ViewModel(IPokerRepository pRepository) {

            _repository = pRepository;
            PopPageCommand = new RelayCommand<object>((param) => Pop_Page(param));
        }

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.POKERDTLV2;
            this.TitleName = Lang.typePOKERDTL_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            if (ParamIn != null) {
                if (ParamIn.bActionType == ActionType.INSERT) {
                    VisCustInfoPart1 = true;
                    VisCustInfoPart2 = false;
                    VisCustInfoPart3 = false;
                    IsEnableNextStep = true;
                    VisPreStepButton = Visibility.Hidden;
                    IsAgentSelfBet = "N";
                } else {
                    VisCustInfoPart1 = false;
                    VisCustInfoPart2 = false;
                    VisCustInfoPart3 = true;
                }

                Set_CommandEnable(CommandLst.AddCommand, false, false);
                switch (ParamIn.bActionType) {
                    case ActionType.EDIT:
                        wTitleName = Lang.txtPokerAgentRollInfo_Edit;
                        selectedAgentRollTran = ParamIn.bData as GetPokerTranAgentLstResult;
                        if (_selectedAgentRollTran != null) {
                            UcAgentVM.wAgentCodeIn = _selectedAgentRollTran.AgentCodeIn;
                            wRecstatus = _selectedAgentRollTran.PokerTranAgentRollStatus.ToString();
                            wCapitalAmt = _selectedAgentRollTran.CapitalAmt;
                            wPendingAmount = _selectedAgentRollTran.PendingAmount ?? 0;
                            wWinLossAmt = _selectedAgentRollTran.WinLossAmt;
                            pPokerAgentRollRid = _selectedAgentRollTran.PokerAgentRollRID ?? 0;
                            LoadCapitalAmtTypeLst(_selectedAgentRollTran.PokerAgentRollRID ?? 0, _selectedAgentRollTran.PokerTranAgentRollRID ?? 0, "CAPITAL");
                            CapitalRemark = (__capitalRemarkList != null && __capitalRemarkList.Count() > 0) ? RemarkListToString("CAPITAL", __capitalRemarkList) : "";
                            LeaveRemark = (__leaveRemarkList != null && __leaveRemarkList.Count() > 0) ? RemarkListToString("LEAVE", __leaveRemarkList) : "";
                            StartUcDateVM.wDate = _selectedAgentRollTran.StartDT;
                            StartUcDateVM.wTime = _selectedAgentRollTran.StartDT;
                            EndUcDateVM.wDate = _selectedAgentRollTran.EndDT;
                            EndUcDateVM.wTime = _selectedAgentRollTran.EndDT;
                            EndUcDateVM.wIsEnabled = false;
                            wSeatType = _selectedAgentRollTran.SeatType;
                            wSeatID = _selectedAgentRollTran.SeatID;
                            __capitalRemarkChangeList.Clear();
                            __leaveRemarkChangeList.Clear();
                            IsEnableSendSMSButton = (_selectedAgentRollTran.PokerTranAgentRollStatus.ToString() == "T" && _selectedAgentRollTran.RecStage == "TERM" && _selectedAgentRollTran.HasSendSMS.ToString() == "N") ? true : false;
                            IsEnableAddCapital = wRecstatus == "A" ? true : false;
                            IsEnableOutSite = wRecstatus == "A" ? true : false;
                            PokerTranRID = _selectedAgentRollTran.PokerTranRID;
                            IsEditMode = false;
                            wRecStage = selectedAgentRollTran.RecStage;
                            wSysRemark = selectedAgentRollTran.SysRemark;
                            wSMSRemark = selectedAgentRollTran.SMSRemark;
                        } else {
                            wRecstatus = "T";
                            IsEnableSendSMSButton = false;
                        }
                        GetPokerAgentRollDtlListData(selectedAgentRollTran.PokerAgentRollRID ?? 0);
                        LoadPokerTranLst();
                        IsEditPlayer = true;
                        VisPokerAgentRollDtl = true;
                        break;
                    case ActionType.INSERT:
                        if (ParamIn.bData != null) {
                            selectedAgentRollTran = ParamIn.bData as GetPokerTranAgentLstResult;
                            UcAgentVM.wAgentCodeIn = selectedAgentRollTran.AgentCodeIn;
                        }
                        RollingCard = UcAgentVM.wAgentCode + selectedAgentRollTran.CardCode;
                        wTitleName = Lang.txtPokerAgentRollInfo_AddNew;
                        IsEditPlayer = false;
                        UcAgentVM.wIsEnabled = false;
                        LoadPokerTranLst();
                        wRecStage = "ACTIVE";

                        StartUcDateVM.wIsEnabled = true;
                        EndUcDateVM.wIsEnabled = false;
                        StartUcDateVM.wDate = DateTime.UtcNow.AddHours(8);
                        StartUcDateVM.wTime = DateTime.UtcNow.AddHours(8);
                        EndUcDateVM.wDate = null;
                        EndUcDateVM.wDate = null;

                        GetPitTranCustList(UcAgentVM.wAgentCodeIn);
                        break;
                }
                base.Preload();
                Set_CommandEnable(CommandLst.AddCommand, false, true);
            }
        }


        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            if (pRtn == null) {
                pRtn = new ModelBase();
            }



            if (pFunctionCd == ViewModelCode.POPUPPOKERPLAYEREND && pRtn.bFlowCd == ViewModelCode.POPUPPOKERPLAYEREND)
                LoadData(true);

            if (pFunctionCd == ViewModelCode.POKERDTL)
                LoadData(true);

            //if (pFunctionCd == ViewModelCode.POPUPPOKERINSURANCEADDCAPITAL)
            //    LoadData(true);

            //if (pFunctionCd == ViewModelCode.POPUPPOKERINSURANCEBETTING)
            //    LoadData(true);

            //if (pFunctionCd == ViewModelCode.POPUPPOKERINSURANCETRAN)
            //    LoadData(true);

            if (pFunctionCd == ViewModelCode.POPUPPOKERPLAYERDTL)
                LoadData(true);


            if (pFunctionCd == ViewModelCode.POPUPPOKERPLAYERADDCAPITAL)
                LoadData(true);

            if (pFunctionCd == ViewModelCode.POKERAMTTYPEVIEW)
                LoadData(true);

            if (pFunctionCd == ViewModelCode.POPUPPOKERPLAYEREND)
                LoadData(true);

            if (pFunctionCd == ViewModelCode.POPUPPOKERSENDSMS)
                LoadData(true);


            if (pFunctionCd == ViewModelCode.POKERREMARK) {

                if (pRtn != null) {
                    if (pRtn.bMsg != null && pRtn.bType == "CAPITAL") {
                        CapitalRemark = pRtn.bMsg;
                    }
                    if (pRtn.bData != null && pRtn.bType == "CAPITAL") {
                        List<GetPokerTranAgentCapitalLstResult> _tmpCapitalRemarkChangeList = pRtn.bData as List<GetPokerTranAgentCapitalLstResult>;
                        //if (_tmpCapitalRemarkChangeList.Count() != 0) {
                        //    foreach (GetPokerTranAgentCapitalLstResult item in _tmpCapitalRemarkChangeList) {
                        //        __capitalRemarkChangeList.Add(item);
                        //    }
                        //}
                        __capitalRemarkChangeList = new DataList<GetPokerTranAgentCapitalLstResult>(_tmpCapitalRemarkChangeList);
                        //if (CapitalRemarkChangeList != null && CapitalRemarkChangeList.Count() > 0) {
                        //    IsPlayerInfoChanged = true;
                        //    RaisePropertyChanged("IsPlayerInfoChanged");
                        //}
                    }

                    if (pRtn.bMsg != null && pRtn.bType == "LEAVE") {
                        LeaveRemark = pRtn.bMsg;
                    }
                    if (pRtn.bData != null && pRtn.bType == "LEAVE") {
                        List<GetPokerTranAgentCapitalLstResult> _tmpLeaveRemarkChangeList = pRtn.bData as List<GetPokerTranAgentCapitalLstResult>;
                        //if (_tmpLeaveRemarkChangeList.Count() != 0) {
                        //    foreach (GetPokerTranAgentCapitalLstResult item in _tmpLeaveRemarkChangeList) {
                        //        __leaveRemarkChangeList.Add(item);
                        //    }
                        //}
                        __leaveRemarkChangeList = new DataList<GetPokerTranAgentCapitalLstResult>(_tmpLeaveRemarkChangeList);
                        //if (LeaveRemarkChangeList != null && LeaveRemarkChangeList.Count() > 0) {
                        //    IsPlayerInfoChanged = true;
                        //    RaisePropertyChanged("IsPlayerInfoChanged");
                        //}
                    }
                    //if (__capitalRemarkChangeList.Count() == 0 && __leaveRemarkChangeList.Count() == 0 && wSeatID == selectedAgentRollTran.SeatID) {
                    //    IsPlayerInfoChanged = false;
                    //    RaisePropertyChanged("IsPlayerInfoChanged");
                    //}

                }
            }

            if (pFunctionCd == ViewModelCode.POPUPPOKERADDCUST) {
                if (pRtn.bData != null) {
                    GetPitTranCustList_PokerResult _NewCustData = pRtn.bData as GetPitTranCustList_PokerResult;
                    PitTranPlayerLst.Add(_NewCustData);

                }
            }


            base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);
        }







        #region private

        private long pPokerTranRid;

        private string __wTitleName;
        public string wTitleName {
            get { return __wTitleName; }
            set { Set(() => wTitleName, ref __wTitleName, value); }
        }

        private string __capitalRemark;
        public string CapitalRemark {
            get { return __capitalRemark; }
            set { Set(() => CapitalRemark, ref __capitalRemark, value); }
        }

        private long? __PokerTranRID = 0;
        public long? PokerTranRID {
            get {
                return __PokerTranRID;
            }
            set {
                Set(() => PokerTranRID, ref __PokerTranRID, value);
            }
        }

        //private long? __TableRID = 0;
        //public long? TableRID {
        //    get {
        //        return __TableRID;
        //    }
        //    set {
        //        Set(() => TableRID, ref __TableRID, value);
        //    }
        //}


        private string __leaveRemark;
        public string LeaveRemark {
            get { return __leaveRemark; }
            set { Set(() => LeaveRemark, ref __leaveRemark, value); }
        }

        private long _pPokerInsTranRid;
        public long pPokerInsTranRid {


            get { return _pPokerInsTranRid; }
            set {
                Set(() => pPokerInsTranRid, ref _pPokerInsTranRid, value);
            }
        }

        private long _pPokerAgentRollRid;
        public long pPokerAgentRollRid {


            get { return _pPokerAgentRollRid; }
            set {
                Set(() => pPokerAgentRollRid, ref _pPokerAgentRollRid, value);
            }
        }


        private DataList<GetPokerTranAgentLstResult> _PokerTranAgentLst = new DataList<GetPokerTranAgentLstResult>();
        public DataList<GetPokerTranAgentLstResult> PokerTranAgentLst {
            get { return _PokerTranAgentLst; }
            set {
                Set(() => PokerTranAgentLst, ref _PokerTranAgentLst, value);
            }
        }

        private DataList<GetPokerTranLstResult> _PokerTranLst = new DataList<GetPokerTranLstResult>();
        public DataList<GetPokerTranLstResult> PokerTranLst {
            get { return _PokerTranLst; }
            set {
                Set(() => PokerTranLst, ref _PokerTranLst, value);
            }
        }


        //private DataList<GetPokerInsuranceTranResult> _PokerInsuranceTrantLst = new DataList<GetPokerInsuranceTranResult>();
        //public DataList<GetPokerInsuranceTranResult> PokerInsuranceTrantLst {
        //    get { return _PokerInsuranceTrantLst; }
        //    set {
        //        Set(() => PokerInsuranceTrantLst, ref _PokerInsuranceTrantLst, value);

        //    }
        //}

        private DataList<GetPokerSettlementTranResult> _PokerSettlementTranLst = new DataList<GetPokerSettlementTranResult>();
        public DataList<GetPokerSettlementTranResult> PokerSettlementTranLst {
            get { return _PokerSettlementTranLst; }
            set {
                Set(() => PokerSettlementTranLst, ref _PokerSettlementTranLst, value);

            }
        }



        //private async void GetInsRatio(long PokerInsRID) {

        //    try {

        //        PokerInsuranceRatioData = new DataList<GetPokerInsuranceRatioResult>(PokerInsuranceRatioLst.Where(w => w.PokerInsTranRID == PokerInsRID));

        //    } catch (System.Exception) {

        //    } finally {
        //        IsBusy = false;
        //    }
        //}



        private GetPokerTran_ByRowIDResult __orgPokerTranData = new GetPokerTran_ByRowIDResult();
        public GetPokerTran_ByRowIDResult orgPokerTranData {
            get { return __orgPokerTranData; }
            set {
                Set(() => orgPokerTranData, ref __orgPokerTranData, value);

            }
        }




        private GetPokerTran_ByRowIDResult __PokerTranData = new GetPokerTran_ByRowIDResult();
        public GetPokerTran_ByRowIDResult PokerTranData {
            get { return __PokerTranData; }
            set {
                Set(() => PokerTranData, ref __PokerTranData, value);

            }
        }

        //private GetPokerInsuranceTranResult __PokerInsuranceData = new GetPokerInsuranceTranResult();
        //public GetPokerInsuranceTranResult PokerInsuranceData {
        //    get { return __PokerInsuranceData; }
        //    set {
        //        Set(() => PokerInsuranceData, ref __PokerInsuranceData, value);

        //        if (PokerInsuranceData != null) {
        //            GetInsRatio(PokerInsuranceData.RowID);
        //        }

        //    }
        //}




        private DataList<GetPokerTranAgentLstResult> _PokerPlayerList = new DataList<GetPokerTranAgentLstResult>();
        public DataList<GetPokerTranAgentLstResult> PokerPlayerList {
            get { return _PokerPlayerList; }
            set {
                Set(() => PokerPlayerList, ref _PokerPlayerList, value);
            }
        }







        //private DataList<GetPokerInsuranceRatioResult> _PokerInsuranceRatioLst = new DataList<GetPokerInsuranceRatioResult>();
        //public DataList<GetPokerInsuranceRatioResult> PokerInsuranceRatioLst {
        //    get { return _PokerInsuranceRatioLst; }
        //    set {
        //        Set(() => PokerInsuranceRatioLst, ref _PokerInsuranceRatioLst, value);
        //    }
        //}


        //private DataList<GetPokerInsuranceRatioResult> _PokerInsuranceRatioData = new DataList<GetPokerInsuranceRatioResult>();
        //public DataList<GetPokerInsuranceRatioResult> PokerInsuranceRatioData {
        //    get { return _PokerInsuranceRatioData; }
        //    set {
        //        Set(() => PokerInsuranceRatioData, ref _PokerInsuranceRatioData, value);
        //    }
        //}

        private decimal _txtTableChipAmt;
        public decimal txtTableChipAmt {


            get { return _txtTableChipAmt; }
            set {
                Set(() => txtTableChipAmt, ref _txtTableChipAmt, value);
            }
        }

        private decimal? _wCapitalAmt;
        public decimal? wCapitalAmt {


            get { return _wCapitalAmt; }
            set {
                Set(() => wCapitalAmt, ref _wCapitalAmt, value);
            }
        }

        private decimal? _wPendingAmount = 0;
        public decimal? wPendingAmount {


            get { return _wPendingAmount; }
            set {
                Set(() => wPendingAmount, ref _wPendingAmount, value);
            }
        }

        private decimal? _wWinLossAmt;
        public decimal? wWinLossAmt {


            get { return _wWinLossAmt; }
            set {
                Set(() => wWinLossAmt, ref _wWinLossAmt, value);
            }
        }

        private string _wRecstatus = "T";
        public string wRecstatus {


            get { return _wRecstatus; }
            set {
                Set(() => wRecstatus, ref _wRecstatus, value);
            }
        }

        private string _wSeatType;
        public string wSeatType {


            get { return _wSeatType; }
            set {
                Set(() => wSeatType, ref _wSeatType, value);
            }
        }

        private int? _wSeatID = 0;
        public int? wSeatID {


            get { return _wSeatID; }
            set {
                Set(() => wSeatID, ref _wSeatID, value);
            }
        }

        private string _wRecStage = string.Empty;
        public string wRecStage {


            get { return _wRecStage; }
            set {
                Set(() => wRecStage, ref _wRecStage, value);
            }
        }

        private string _wSMSRemark = string.Empty;
        public string wSMSRemark {

            get { return _wSMSRemark; }
            set {
                Set(() => wSMSRemark, ref _wSMSRemark, value);
            }
        }

        private string _wSysRemark = string.Empty;
        public string wSysRemark {


            get { return _wSysRemark; }
            set {
                Set(() => wSysRemark, ref _wSysRemark, value);
            }
        }

        private bool _IsEnableSendSMSButton = false;
        public bool IsEnableSendSMSButton {

            get { return _IsEnableSendSMSButton; }
            set {
                Set(() => IsEnableSendSMSButton, ref _IsEnableSendSMSButton, value);
            }
        }

        private bool _IsEnableAddCapital = false;
        public bool IsEnableAddCapital {

            get { return _IsEnableAddCapital; }
            set {
                Set(() => IsEnableAddCapital, ref _IsEnableAddCapital, value);
            }
        }

        private bool _IsEnableOutSite = false;
        public bool IsEnableOutSite {

            get { return _IsEnableOutSite; }
            set {
                Set(() => IsEnableOutSite, ref _IsEnableOutSite, value);
            }
        }


        private bool _IsEditMode = true;
        public bool IsEditMode {

            get { return _IsEditMode; }
            set {
                Set(() => IsEditMode, ref _IsEditMode, value);
            }
        }

        private bool _IsEditPlayer = false;
        public bool IsEditPlayer {

            get { return _IsEditPlayer; }
            set {
                Set(() => IsEditPlayer, ref _IsEditPlayer, value);
            }
        }

        private bool _IsPlayerInfoChanged = false;
        public bool IsPlayerInfoChanged {

            get { return _IsPlayerInfoChanged; }
            set {
                Set(() => IsPlayerInfoChanged, ref _IsPlayerInfoChanged, value);
            }
        }

        private bool _VisPokerAgentRollDtl = false;
        public bool VisPokerAgentRollDtl {

            get { return _VisPokerAgentRollDtl; }
            set {
                Set(() => VisPokerAgentRollDtl, ref _VisPokerAgentRollDtl, value);
            }
        }


        private bool _VisCustInfoPart1 = false;
        public bool VisCustInfoPart1 {

            get { return _VisCustInfoPart1; }
            set {
                Set(() => VisCustInfoPart1, ref _VisCustInfoPart1, value);
                IsEnableNextStep = true;
            }
        }


        private bool _VisCustInfoPart2 = false;
        public bool VisCustInfoPart2 {

            get { return _VisCustInfoPart2; }
            set {
                Set(() => VisCustInfoPart2, ref _VisCustInfoPart2, value);
            }
        }


        private bool _VisCustInfoPart3 = false;
        public bool VisCustInfoPart3 {

            get { return _VisCustInfoPart3; }
            set {
                Set(() => VisCustInfoPart3, ref _VisCustInfoPart3, value);
            }
        }

        private List<Option> _AgentStageOptionLst = new List<Option>();
        public List<Option> AgentStageOptionLst {

            get { return _AgentStageOptionLst; }
            set {
                Set(() => AgentStageOptionLst, ref _AgentStageOptionLst, value);
            }
        }

        private GetPokerTranAgentLstResult _selectedPokerAgentLst;
        public GetPokerTranAgentLstResult selectedPokerAgentLst {
            get { return _selectedPokerAgentLst; }
            set {
                Set(() => selectedPokerAgentLst, ref _selectedPokerAgentLst, value);

            }
        }


        private GetPokerTranAgentLstResult _selectedAgentRollTran;
        public GetPokerTranAgentLstResult selectedAgentRollTran {
            get { return _selectedAgentRollTran; }
            set {
                Set(() => selectedAgentRollTran, ref _selectedAgentRollTran, value);
                selectedPokerAgentLst = new GetPokerTranAgentLstResult() {
                    PokerTranAgentRollRID = selectedAgentRollTran.PokerTranAgentRollRID,
                    PokerAgentRollRID = selectedAgentRollTran.PokerAgentRollRID,
                    TableRID = selectedAgentRollTran.TableRID,
                    CompNo = selectedAgentRollTran.CompNo,
                    CageCodeIn = selectedAgentRollTran.CageCodeIn,
                    RoomCName = selectedAgentRollTran.RoomCName,
                    RoomEName = selectedAgentRollTran.RoomEName,
                    TableCName = selectedAgentRollTran.TableCName,
                    TableEName = selectedAgentRollTran.TableEName,
                    PokerTranRID = selectedAgentRollTran.PokerTranRID,
                    PokaiAppRID = selectedAgentRollTran.PokaiAppRID,
                    AgentCodeIn = selectedAgentRollTran.AgentCodeIn,
                    SeatID = selectedAgentRollTran.SeatID,
                    SeatType = selectedAgentRollTran.SeatType,
                    AgentCode_Display = selectedAgentRollTran.AgentCode_Display,
                    Agent_CName = selectedAgentRollTran.Agent_CName,
                    Agent_NickName = selectedAgentRollTran.Agent_NickName,
                    PokerNickName = selectedAgentRollTran.PokerNickName,
                    AuthAgentCodeIn = selectedAgentRollTran.AuthAgentCodeIn,
                    AuthAgentCode_Display = selectedAgentRollTran.AuthAgentCode_Display,
                    AuthAgent_CName = selectedAgentRollTran.AuthAgent_CName,
                    AuthAgent_NickName = selectedAgentRollTran.AuthAgent_NickName,
                    CapitalAmt = selectedAgentRollTran.CapitalAmt,
                    ChipAmt = selectedAgentRollTran.ChipAmt,
                    PendingAmount = selectedAgentRollTran.PendingAmount,
                    TableChipAmt = selectedAgentRollTran.TableChipAmt,
                    WinLossAmt = selectedAgentRollTran.WinLossAmt,
                    SysRemark = selectedAgentRollTran.SysRemark,
                    SMSRemark = selectedAgentRollTran.SMSRemark,
                    StartDT = selectedAgentRollTran.StartDT,
                    EndDT = selectedAgentRollTran.EndDT,
                    PokerTranAgentRollStatus = selectedAgentRollTran.PokerTranAgentRollStatus,
                    RecStage = selectedAgentRollTran.RecStage,
                    UpdBy = selectedAgentRollTran.UpdBy,
                    UpdByCName = selectedAgentRollTran.UpdByCName,
                    UpdDT = selectedAgentRollTran.UpdDT,
                    CompCommRate = selectedAgentRollTran.CompCommRate,
                    AgentCommRate = selectedAgentRollTran.AgentCommRate,
                    IsOwner = selectedAgentRollTran.IsOwner,
                    CrtTimestamp = selectedAgentRollTran.CrtTimestamp,
                    CrtBy = selectedAgentRollTran.CrtBy,
                    HasSendSMS = selectedAgentRollTran.HasSendSMS,
                    CurrCode = selectedAgentRollTran.CurrCode,
                    ChipCode = selectedAgentRollTran.ChipCode,
                    FxRate = selectedAgentRollTran.FxRate,
                    RollingCentreBatchGuid = selectedAgentRollTran.RollingCentreBatchGuid,
                    RollingCentreRefNo = selectedAgentRollTran.RollingCentreRefNo,
                    CrtByCName = selectedAgentRollTran.CrtByCName,
                    AccountType = selectedAgentRollTran.AccountType,
                    isReservePlayer = Convert.ToChar(selectedAgentRollTran.isReservePlayer),
                    PokerReserveRID = selectedAgentRollTran.PokerReserveRID,
                    IsHighly_Valued = selectedAgentRollTran.IsHighly_Valued,
                    MthInterestAmt = selectedAgentRollTran.MthInterestAmt,
                    StoreCashChip = selectedAgentRollTran.StoreCashChip,
                    AgentIdentity = selectedAgentRollTran.AgentIdentity,
                    CreateDate = selectedAgentRollTran.CreateDate,
                    MarketLevelType = selectedAgentRollTran.MarketLevelType,
                    MDContactsRefRID = selectedAgentRollTran.MDContactsRefRID,
                    MDContactsRefTable = selectedAgentRollTran.MDContactsRefTable,
                    MDOnSiteContactBy = selectedAgentRollTran.MDOnSiteContactBy,
                    MDFollowBy = selectedAgentRollTran.MDFollowBy
                };
            }
        }

        private DataList<GetPokerTranAgentCapitalLstResult> __capitalRemarkChangeList = new DataList<GetPokerTranAgentCapitalLstResult>();
        public DataList<GetPokerTranAgentCapitalLstResult> CapitalRemarkChangeList {
            get { return __capitalRemarkChangeList; }
            set {
                Set(() => CapitalRemarkChangeList, ref __capitalRemarkChangeList, value);

            }
        }

        private DataList<GetPokerTranAgentCapitalLstResult> __capitalRemarkList = new DataList<GetPokerTranAgentCapitalLstResult>();
        public DataList<GetPokerTranAgentCapitalLstResult> CapitalRemarkList {
            get { return __capitalRemarkList; }
            set {
                Set(() => CapitalRemarkList, ref __capitalRemarkList, value);
            }
        }

        private DataList<GetPokerTranAgentCapitalLstResult> __leaveRemarkChangeList = new DataList<GetPokerTranAgentCapitalLstResult>();
        public DataList<GetPokerTranAgentCapitalLstResult> LeaveRemarkChangeList {
            get { return __leaveRemarkChangeList; }
            set {
                Set(() => LeaveRemarkChangeList, ref __leaveRemarkChangeList, value);


            }
        }

        private DataList<GetPokerTranAgentCapitalLstResult> __leaveRemarkList = new DataList<GetPokerTranAgentCapitalLstResult>();
        public DataList<GetPokerTranAgentCapitalLstResult> LeaveRemarkList {
            get { return __leaveRemarkList; }
            set {
                Set(() => LeaveRemarkList, ref __leaveRemarkList, value);
            }
        }


        private UcAgentViewModel __UcAgentVM;
        public UcAgentViewModel UcAgentVM {
            get {
                if (__UcAgentVM == null) {
                    __UcAgentVM = new UcAgentViewModel(this.FunctionCd) { VisAgentCodeText = Visibility.Collapsed };
                    __UcAgentVM.isUseCardCode = true;
                    __UcAgentVM.wIsEnabled = false;
                    __UcAgentVM.IsShowAgentRemark = false;
                    __UcAgentVM.PropertyChanged += UcAgentVM_PropertyChanged;
                }

                return __UcAgentVM;
            }
        }

        private void UcAgentVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {

            if (e.PropertyName == "wAgentCodeIn" && ParamIn.bActionType == ActionType.INSERT) {
                UcAgentViewModel avm = sender as UcAgentViewModel;
                if (!string.IsNullOrEmpty(avm.wAgentCodeIn)) {
                    LoadPokerAgentRollDtl(avm.wAgentCodeIn);
                    if (PokerAgentRollDtlByAgentCodeInResult != null && PokerAgentRollDtlByAgentCodeInResult.Count() > 0) {
                        PokerAgentRollDtlPResult = new ObservableCollection<GetPokerAgentRollDtl_ByRowIDResult>();
                        foreach (GetPokerAgentRollDtl_ByAgentCodeInResult item in PokerAgentRollDtlByAgentCodeInResult) {
                            PokerAgentRollDtlPResult.Add(
                              new GetPokerAgentRollDtl_ByRowIDResult {
                                  PokerCentreRID = item.PokerCentreRID,
                                  Amount = item.Amount,
                                  ChipAmt = item.ChipAmt,
                                  CommAmt = item.CommAmt,
                                  RollDT = item.RollDT,
                                  CurrCode = item.CurrCode,
                                  ChipBAmt = item.ChipBAmt,
                                  IOUAmt = item.IOUAmt,
                                  CashAmt = item.CashAmt,
                                  NoCommAmt = item.NoCommAmt,
                                  ChipBAmtCommRate = item.ChipBAmtCommRate,
                                  IOUAmtCommRate = item.IOUAmtCommRate,
                                  CashAmtCommRate = item.CashAmtCommRate
                              });
                        }
                        VisPokerAgentRollDtl = true;
                    } else {
                        PokerAgentRollDtlPResult.Clear();
                        VisPokerAgentRollDtl = false;
                    }
                }
            }
        }


        private UcDateViewModel __startUcDateVM = null;

        public UcDateViewModel StartUcDateVM {
            get {
                if (__startUcDateVM == null) {
                    __startUcDateVM = new UcDateViewModel();
                    __startUcDateVM.IsShowDate = true;
                    __startUcDateVM.IsShowTime = true;
                    __startUcDateVM.IsShowYear = false;
                    __startUcDateVM.IsShowYearMth = false;
                    __startUcDateVM.IsShowDateText = false;
                    __startUcDateVM.wDate = LoginInfo.wPlaceDate;
                    __startUcDateVM.wTime = LoginInfo.wPlaceDate;
                    __startUcDateVM.wIsEnabled = false;
                }

                return __startUcDateVM;
            }
        }

        private UcDateViewModel __endUcDateVM = null;

        public UcDateViewModel EndUcDateVM {
            get {
                if (__endUcDateVM == null) {
                    __endUcDateVM = new UcDateViewModel();
                    __endUcDateVM.IsShowDate = true;
                    __endUcDateVM.IsShowTime = true;
                    __endUcDateVM.IsShowYear = false;
                    __endUcDateVM.IsShowYearMth = false;
                    __endUcDateVM.IsShowDateText = false;
                    __endUcDateVM.wDate = LoginInfo.wPlaceDate;
                    __endUcDateVM.wIsEnabled = false;
                }

                return __endUcDateVM;
            }
        }

        private ObservableCollection<GetPokerAgentRollDtl_ByRowIDResult> _PokerAgentRollDtlPResult;
        public ObservableCollection<GetPokerAgentRollDtl_ByRowIDResult> PokerAgentRollDtlPResult {
            get { return _PokerAgentRollDtlPResult; }
            set { Set(() => PokerAgentRollDtlPResult, ref _PokerAgentRollDtlPResult, value); }
        }

        private DataList<GetPokerAgentRollDtl_ByAgentCodeInResult> _PokerAgentRollDtlByAgentCodeInResult;
        public DataList<GetPokerAgentRollDtl_ByAgentCodeInResult> PokerAgentRollDtlByAgentCodeInResult {
            get { return _PokerAgentRollDtlByAgentCodeInResult; }
            set { Set(() => PokerAgentRollDtlByAgentCodeInResult, ref _PokerAgentRollDtlByAgentCodeInResult, value); }
        }

        private DataList<Option> __GameLst = new DataList<Option>();
        public DataList<Option> GameLst {
            get {
                return __GameLst;
            }
            set { Set(() => GameLst, ref __GameLst, value); }
        }


        private GetPitTranCustList_PokerResult __PitTranAgentData;

        public GetPitTranCustList_PokerResult PitTranAgentData {
            get {
                return __PitTranAgentData;
            }

            set {
                Set(() => PitTranAgentData, ref __PitTranAgentData, value);
                if (PitTranAgentData != null && PlayType == "AGENT") {
                    IsEnableNextStep = true;
                } else if (PitTranAgentData != null && PlayType == "GAMBLERS" && PitTranPlayerData != null) {
                    IsEnableNextStep = true;
                } else if (VisCustInfoPart1) {
                    IsEnableNextStep = true;
                } else {
                    IsEnableNextStep = false;
                }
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
                Set(() => PitTranPlayerData, ref __PitTranPlayerData, value);
                CustType = PitTranPlayerData.CustType;
                CustIDType = PitTranPlayerData.IDType;
                CustIDNo = PitTranPlayerData.IDNo;
                CustCName = PitTranPlayerData.CName;
                CustNickName = PitTranPlayerData.NickName;
                CustRemark = PitTranPlayerData.CustRemark;
                CustRID = PitTranPlayerData.ReferRID ?? 0;

                if (PitTranAgentData != null && PlayType == "AGENT") {
                    IsEnableNextStep = true;
                } else if (PitTranAgentData != null && PlayType == "GAMBLERS" && PitTranPlayerData != null) {
                    IsEnableNextStep = true;
                } else if (VisCustInfoPart1) {
                    IsEnableNextStep = true;
                } else {
                    IsEnableNextStep = false;
                }
            }

        }

        private string __Operator;
        public string Operator {
            get {
                return __Operator;
            }
            set {
                Set(() => Operator, ref __Operator, value);
                GetPitTranCustListLst(Operator);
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
                    VisPitTranPlayerLst = Visibility.Hidden;
                } else {
                    CustType = "CUST";
                    IsVisCustInfo = true;
                    VisPitTranPlayerLst = Visibility.Visible;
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
                if (PitTranAgentData != null && PlayType == "AGENT") {
                    IsEnableNextStep = true;
                } else if (PitTranAgentData != null && PlayType == "GAMBLERS" && PitTranPlayerData != null) {
                    IsEnableNextStep = true;
                } else if (VisCustInfoPart1) {
                    IsEnableNextStep = true;
                } else {
                    IsEnableNextStep = false;
                }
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

        private Visibility __VisPreStepButton = Visibility.Hidden;
        public Visibility VisPreStepButton {
            get {
                return __VisPreStepButton;
            }
            set {
                Set(() => VisPreStepButton, ref __VisPreStepButton, value);
            }
        }


        private Visibility __VisPitTranPlayerLst = Visibility.Hidden;
        public Visibility VisPitTranPlayerLst {
            get {
                return __VisPitTranPlayerLst;
            }
            set {
                Set(() => VisPitTranPlayerLst, ref __VisPitTranPlayerLst, value);
            }
        }


        private bool __IsEnableNextStep = false;
        public bool IsEnableNextStep {
            get {
                return __IsEnableNextStep;
            }
            set {
                Set(() => IsEnableNextStep, ref __IsEnableNextStep, value);
            }
        }


        private string __RollingCard;
        public string RollingCard {
            get {
                return __RollingCard;
            }
            set {
                Set(() => RollingCard, ref __RollingCard, value);
            }
        }


        #endregion


        #region uc
        //Search Panel Binding




        private UcCompanyViewModel _UcCompanyVM;

        public UcCompanyViewModel UcCompanyVM {
            get {
                if (_UcCompanyVM == null) {
                    _UcCompanyVM = new UcCompanyViewModel();
                    _UcCompanyVM.IsShowCurrCode = false;
                    _UcCompanyVM.IsShowLocation = false;
                    //_UcCompanyVM.IsShowAllCompany = true;

                    _UcCompanyVM.IsShowComp = true;

                    _UcCompanyVM.VisCompText = System.Windows.Visibility.Collapsed;
                }
                return _UcCompanyVM;
            }
        }
        private UcCompanyViewModel _UcLocationVM;

        public UcCompanyViewModel UcLocationVM {
            get {
                if (_UcLocationVM == null) {
                    _UcLocationVM = new UcCompanyViewModel();
                    _UcLocationVM.IsShowCage = false;
                    _UcLocationVM.IsShowLocation = true;
                    _UcLocationVM.IsShowComp = false;
                    _UcLocationVM.IsShowCurrCode = false;
                    _UcLocationVM.IsShowAllCompany = false;
                    //      _UcLocationVM.isshow
                    _UcLocationVM.wLocationText = "";

                    _UcLocationVM.VisCompText = System.Windows.Visibility.Collapsed;

                }
                return _UcLocationVM;
            }
        }




        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {

                _spvm = new SearchPanelViewModel(this.FunctionCd);


                return _spvm;

            }
        }

        private UcPagerViewModel _UcPagerVM;

        public UcPagerViewModel UcPagerVM {
            get {
                if (_UcPagerVM == null) {
                    _UcPagerVM = new UcPagerViewModel();

                }
                return _UcPagerVM;
            }
        }

        private UcPagerViewModel _UcUnderPagerVM;

        public UcPagerViewModel UcUnderPagerVM {
            get {
                if (_UcUnderPagerVM == null) {
                    _UcUnderPagerVM = new UcPagerViewModel();

                }
                return _UcUnderPagerVM;
            }
        }

        #endregion


        #region Command

        private ICommand _editGrid;
        public ICommand editGrid {
            get {
                if (_editGrid == null) {
                    _editGrid = new RelayCommand<object>((param) => EditData(param));
                }
                return _editGrid;
            }
        }


        private ICommand __Call_PokerAgentAddCapitalCommand;
        public ICommand Call_PokerAgentAddCapitalCommand {
            get {
                if (__Call_PokerAgentAddCapitalCommand == null) {
                    __Call_PokerAgentAddCapitalCommand = new RelayCommand<object>((param) => Call_PokerAgentAddCapital(param));
                }
                return __Call_PokerAgentAddCapitalCommand;
            }
        }

        private ICommand __Call_PokerAgentAddCapitalCommandV2;
        public ICommand Call_PokerAgentAddCapitalCommandV2 {
            get {
                if (__Call_PokerAgentAddCapitalCommandV2 == null) {
                    __Call_PokerAgentAddCapitalCommandV2 = new RelayCommand<object>((param) => Call_PokerAgentAddCapitalV2());
                }
                return __Call_PokerAgentAddCapitalCommandV2;
            }
        }

        public RelayCommand<object> PopPageCommand { get; private set; }

        private void Pop_Page(object pValue) {
            string _pPage = (pValue as object[])[0].ToString();
            string _pValue = (pValue as object[]).Count() > 1 ? (pValue as object[])[1].ToString() : "";
            object _pRecord = (pValue as object[]).Count() > 2 ? (pValue as object[])[2] : null;
            GetPokerTranAgentLstResult GetPokerTranAgentLstData = _pRecord as GetPokerTranAgentLstResult;
            switch (_pPage) {
                case "PopChipAmtPage":
                    CreatePopup(typeof(View.Popup.PokerAmtTypeView), ViewModelCode.POKERAMTTYPEVIEW, new ModelBase() { bData = GetPokerTranAgentLstData, bType = "ChipAmtType" }, true);
                    break;
                case "PopTableChipAmtPage":
                    CreatePopup(typeof(View.Popup.PokerAmtTypeView), ViewModelCode.POKERAMTTYPEVIEW, new ModelBase() { bData = GetPokerTranAgentLstData, bType = "TableChipAmtType" }, true);
                    break;
            }
        }


        private void Call_PokerAgentAddCapital(object pRecord) {

            GetPokerTranAgentLstResult GetPokerTranAgentLstData = pRecord as GetPokerTranAgentLstResult;
            ModelBase _param = new ModelBase() {
                bData = GetPokerTranAgentLstData,
                bActionType = ActionType.EDIT,
                bFunctionCd = ViewModelCode.POPUPPOKERINSURANCEADDCAPITAL,
                bAgentCodeIn = GetPokerTranAgentLstData.AgentCodeIn,
                bRowID = pPokerTranRid,
                bRowID2 = pPokerInsTranRid
            };
            CreatePopup(typeof(PopupPokerAgentAddCapitalView), _param.bFunctionCd, _param, true);

        }

        private void Call_PokerAgentAddCapitalV2() {

            GetPokerTranAgentLstResult GetPokerTranAgentLstData = selectedPokerAgentLst;
            ModelBase _param = new ModelBase() {
                bData = GetPokerTranAgentLstData,
                bActionType = ActionType.EDIT,
                bFunctionCd = ViewModelCode.POPUPPOKERINSURANCEADDCAPITAL,
                bAgentCodeIn = GetPokerTranAgentLstData.AgentCodeIn,
                bRowID = pPokerTranRid,
                bRowID2 = pPokerInsTranRid
            };
            CreatePopup(typeof(PopupPokerAgentAddCapitalView), _param.bFunctionCd, _param, true);

        }



        private ICommand __Call_PokerEndCommand
;
        public ICommand Call_PokerEndCommand {
            get {
                if (__Call_PokerEndCommand == null) {
                    __Call_PokerEndCommand = new RelayCommand<object>((param) => Call_PokerEnd(param));
                }
                return __Call_PokerEndCommand;
            }
        }

        private ICommand __Call_PokerEndCommandV2
;
        public ICommand Call_PokerEndCommandV2 {
            get {
                if (__Call_PokerEndCommandV2 == null) {
                    var __obj = (object)selectedAgentRollTran;
                    __Call_PokerEndCommandV2 = new RelayCommand<object>((param) => Call_PokerEndV2());
                }
                return __Call_PokerEndCommandV2;
            }
        }

        private ICommand __Call_PokerSendSMSMessageCommand
;
        public ICommand Call_PokerSendSMSMessageCommand {
            get {
                if (__Call_PokerSendSMSMessageCommand == null) {
                    var __obj = (object)selectedAgentRollTran;
                    __Call_PokerSendSMSMessageCommand = new RelayCommand<object>((param) => Call_PokerSendSMSMessage());
                }
                return __Call_PokerSendSMSMessageCommand;
            }
        }



        private void Call_PokerEnd(object pRecord) {

            GetPokerTranAgentLstResult GetPokerTranAgentLstData = pRecord as GetPokerTranAgentLstResult;
            ModelBase _param = new ModelBase() {
                bData = GetPokerTranAgentLstData,
                bActionType = ActionType.EDIT,
                bFunctionCd = ViewModelCode.POPUPPOKERPLAYEREND,
                bFlowCd = ViewModelCode.POPUPPOKERPLAYEREND,
                bAgentCodeIn = GetPokerTranAgentLstData.AgentCodeIn,
                bRowID = pPokerTranRid,
                bRowID2 = pPokerInsTranRid
            };
            CreatePopup(typeof(PopupPokerEndView), _param.bFunctionCd, _param, false);

        }

        private void Call_PokerEndV2() {

            GetPokerTranAgentLstResult GetPokerTranAgentLstData = selectedPokerAgentLst;
            ModelBase _param = new ModelBase() {
                bData = GetPokerTranAgentLstData,
                bActionType = ActionType.EDIT,
                bFunctionCd = ViewModelCode.POPUPPOKERPLAYEREND,
                bFlowCd = ViewModelCode.POPUPPOKERPLAYEREND,
                bAgentCodeIn = GetPokerTranAgentLstData.AgentCodeIn,
                bRowID = selectedAgentRollTran.PokerTranRID ?? 0,
                bRowID2 = selectedAgentRollTran.PokerTranAgentRollRID ?? 0
            };
            CreatePopup(typeof(PopupPokerEndView), _param.bFunctionCd, _param, false);

        }

        private void Call_PokerSendSMSMessage() {

            ModelBase _param = new ModelBase() {
                bData = selectedPokerAgentLst,
                bFunctionCd = ViewModelCode.POPUPPOKERSENDSMS,
            };

            Check_ActionCodeProcess("UPDATE", _param, ViewModelCode.POPUPPOKERSENDSMS);

        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {

            if (pFunctionCd == ViewModelCode.POPUPPOKERSENDSMS) {
                CreatePopup(typeof(PopupPokerSendSMSView), pFunctionCd, pParam, true);
            } else if (pFunctionCd == ViewModelCode.POKERDTL) {
                SavePokerPlayerInfo();
            }

        }


        /*     private void Call_PokerGameEnd() {

                 //   GetPokerTranAgentLstResult GetPokerTranAgentLstData = pRecord as GetPokerTranAgentLstResult;
                 ModelBase _param = new ModelBase() {
                     bData = PokerTranAgentLst,
                     bActionType = ActionType.EDIT,
                     bFunctionCd = ViewModelCode.POPUPPOKERPLAYEREND,

                     //     bAgentCodeIn = GetPokerTranAgentLstData.AgentCodeIn,
                     bRowID = pPokerTranRid
                 };
                 CreatePopup(typeof(PopupPokerEndView), _param.bFunctionCd, _param, true);
                 }
             */

        private ICommand __Call_PokerGameEndCommand
;
        public ICommand Call_PokerGameEndCommand {
            get {
                if (__Call_PokerGameEndCommand == null) {
                    __Call_PokerGameEndCommand = new RelayCommand<object>((param) => Call_PokerGameEnd());
                }
                return __Call_PokerEndCommand;
            }
        }

        private ICommand __BigBlindChgCommand;
        public ICommand BigBlindChgCommand {
            get {
                if (__BigBlindChgCommand == null) {
                    __BigBlindChgCommand = new RelayCommand(() => UpdateMinCapital());
                }
                return __BigBlindChgCommand;
            }
        }



        private void Call_PokerGameEnd() {

            ModelBase _param = new ModelBase() {
                bActionType = ActionType.EDIT,
                bFunctionCd = ViewModelCode.POPUPPOKERPLAYEREND,
                bFlowCd = "POPUPPOKERGAMEEND",
                bRowID = pPokerTranRid,
                bRowID2 = pPokerInsTranRid
            };
            CreatePopup(typeof(PopupPokerEndView), _param.bFunctionCd, _param, true);

        }


        private ICommand __Call_PokerAddAgentCommand
;
        public ICommand Call_PokerAddAgentCommand {
            get {
                if (__Call_PokerAddAgentCommand == null) {
                    __Call_PokerAddAgentCommand = new RelayCommand<object>((param) => Call_PokerAddAgent());
                }
                return __Call_PokerAddAgentCommand;
            }
        }

        private void Call_PokerAddAgent() {

            /*
            ModelBase _param = new ModelBase() {
                bActionType = ActionType.EDIT,
                bFunctionCd = ViewModelCode.POPUPPOKERPLAYEREND, bRowID = pPokerTranRid
            };


            CreatePopup(typeof(), _param.bFunctionCd, _param, true);*/

        }


        //private RelayCommand<object> __Call_PokerInsuranceAddCapitalCommand;

        //public RelayCommand<object> Call_PokerInsuranceAddCapitalCommand {
        //    get {
        //        if (__Call_PokerInsuranceAddCapitalCommand == null) {
        //            __Call_PokerInsuranceAddCapitalCommand = new RelayCommand<object>((param) => Call_PokerInsuranceAddCapital());
        //        }
        //        return __Call_PokerInsuranceAddCapitalCommand;
        //    }
        //}



        /*
        private ICommand __Call_PokerInsuranceAddCapitalCommand
    ;
        public ICommand Call_PokerInsuranceAddCapitalCommand {
            get {
                if (__Call_PokerInsuranceAddCapitalCommand == null) {
                    __Call_PokerInsuranceAddCapitalCommand = new RelayCommand<object>((param) => Call_PokerInsuranceAddCapital());
                }
                return __Call_PokerInsuranceAddCapitalCommand;
            }
        }*/

        //private void Call_PokerInsuranceAddCapital() {

        //    ModelBase _param = new ModelBase() {
        //        bActionType = ActionType.EDIT,
        //        bFunctionCd = ViewModelCode.POPUPPOKERINSURANCEADDCAPITAL,
        //        bRowID = pPokerTranRid
        //    };
        //    CreatePopup(typeof(PopupPokerInsuranceAddCapitalView), _param.bFunctionCd, _param, true);

        //}




        //private ICommand __Call_PokerInsuranceBettingCommand;
        //public ICommand Call_PokerInsuranceBettingCommand {
        //    get {
        //        if (__Call_PokerInsuranceBettingCommand == null) {
        //            __Call_PokerInsuranceBettingCommand = new RelayCommand<object>((param) => Call_PokerInsuranceBetting());
        //        }
        //        return __Call_PokerInsuranceBettingCommand;
        //    }
        //}

        //private void Call_PokerInsuranceBetting() {


        //    ModelBase _param = new ModelBase() {
        //        bActionType = ActionType.INSERT,
        //        bFunctionCd = ViewModelCode.POPUPPOKERINSURANCEBETTING,
        //        bFlowCd = ViewModelCode.POPUPPOKERINSURANCEBETTING,
        //        bRowID = pPokerInsTranRid,
        //        bRowID2 = pPokerTranRid
        //    };


        //    CreatePopup(typeof(PopupPokerInsuranceBettingView), _param.bFunctionCd, _param, true);

        //}

        //private ICommand __Call_PokerInsuranceTranDtlCommand;
        //public ICommand Call_PokerInsuranceTranDtlCommand {
        //    get {
        //        if (__Call_PokerInsuranceTranDtlCommand == null) {
        //            __Call_PokerInsuranceTranDtlCommand = new RelayCommand<object>((param) => Call_PokerInsuranceTranDtl(param));
        //        }
        //        return __Call_PokerInsuranceTranDtlCommand;
        //    }
        //}

        //private void Call_PokerInsuranceTranDtl(object pRecord) {

        //    GetPokerInsuranceTranResult GetPokerTranData = pRecord as GetPokerInsuranceTranResult;
        //    ModelBase _param = new ModelBase() {
        //        bData = GetPokerTranData,
        //        bActionType = ActionType.EDIT,
        //        bFunctionCd = ViewModelCode.POPPOPUPPOKERINSURANCEDTL,
        //        bRowID = pPokerTranRid,
        //        bRowID2 = GetPokerTranData.RowID
        //    };
        //    CreatePopup(typeof(PopupPokerInsuranceTranDetailView), _param.bFunctionCd, _param, true);

        //}


        //private void Call_PokerEditInsurance(object pRecord) {

        //    GetPokerInsuranceTranResult GetPokerTranData = pRecord as GetPokerInsuranceTranResult;
        //    ModelBase _param = new ModelBase() {
        //        bData = GetPokerTranData,
        //        bActionType = ActionType.EDIT,
        //        bFunctionCd = ViewModelCode.POPUPPOKERINSURANCETRAN,
        //        bRowID = pPokerTranRid,
        //        bRowID2 = GetPokerTranData.RowID
        //    };
        //    CreatePopup(typeof(PopupPokerInsuranceTranEditView), _param.bFunctionCd, _param, true);

        //}

        //private ICommand __Call_PokerInsuranceSettlementCommand;
        //public ICommand Call_PokerInsuranceSettlementCommand {
        //    get {
        //        if (__Call_PokerInsuranceSettlementCommand == null) {
        //            __Call_PokerInsuranceSettlementCommand = new RelayCommand<object>((param) => Call_PokerInsuranceSettlement());
        //        }
        //        return __Call_PokerInsuranceSettlementCommand;
        //    }
        //}

        //private void Call_PokerInsuranceSettlement() {


        //    ModelBase _param = new ModelBase() {
        //        bActionType = ActionType.EDIT,
        //        bFunctionCd = ViewModelCode.POPUPPOKERINSURANCETRAN,
        //        bRowID = pPokerTranRid,
        //        bRowID2 = pPokerInsTranRid

        //    };


        //    CreatePopup(typeof(PopupPokerInsuranceTranEditView), _param.bFunctionCd, _param, true);

        //}



        private ICommand __Call_AddPokerPlayerCommand;
        public ICommand Call_AddPokerPlayerCommand {
            get {
                if (__Call_AddPokerPlayerCommand == null) {
                    __Call_AddPokerPlayerCommand = new RelayCommand<object>((param) => Call_AddPokerPlayer());
                }
                return __Call_AddPokerPlayerCommand;
            }
        }

        private void Call_AddPokerPlayer() {


            ModelBase _param = new ModelBase() {
                bActionType = ActionType.EDIT,
                bFunctionCd = ViewModelCode.POPUPPOKERPLAYERDTL,
                bRowID = pPokerTranRid,
                bRowID2 = pPokerInsTranRid,
                bAgentCodeIn = ""
            };


            CreatePopup(typeof(PopupPokerAgentAddCapitalView), _param.bFunctionCd, _param, true);

        }

        private ICommand __Call_EditPokerPlayerCommand;
        public ICommand Call_EditPokerPlayerCommand {
            get {
                if (__Call_EditPokerPlayerCommand == null) {
                    __Call_EditPokerPlayerCommand = new RelayCommand<object>((param) => Call_EditPokerPlayer(param));
                }
                return __Call_EditPokerPlayerCommand;
            }
        }

        private ICommand __SavePokerPlayerInfoCommand;
        public ICommand SavePokerPlayerInfoCommand {
            get {
                if (__SavePokerPlayerInfoCommand == null) {
                    __SavePokerPlayerInfoCommand = new RelayCommand(() => BeforeSavePokerPlayerInfo());
                }
                return __SavePokerPlayerInfoCommand;
            }
        }
        private void BeforeSavePokerPlayerInfo() {
            if (selectedAgentRollTran == null) {
                ShowMessage(DialogType.Information, Lang.msg_PokerAgentPlsSelect);
            } else {
                ModelBase _param = new ModelBase() {
                    bFunctionCd = ViewModelCode.POPUPPOKERSENDSMS,
                };
                Check_ActionCodeProcess("UPDATE", _param, ViewModelCode.POKERDTL);
            }
        }

        private void SavePokerPlayerInfo() {

            //if ((selectedAgentRollTran != null) && (__capitalRemarkChangeList != null || __leaveRemarkChangeList != null || wSeatID != selectedAgentRollTran.SeatID)) {
            //    if (__capitalRemarkChangeList.Count > 0 || __leaveRemarkChangeList.Count > 0 || wSeatID != selectedAgentRollTran.SeatID) {
            SetProcessPokerTranAgentRp __rp = new SetProcessPokerTranAgentRp();
            var __AgentData = selectedAgentRollTran;
            SetProcessPokerTranAgentRt _pRt = new SetProcessPokerTranAgentRt();
            List<SetProcessPokerTranAgentItem> __AgentListItem = new List<SetProcessPokerTranAgentItem>();
            List<AmtItem> __ChipAmtItem = new List<AmtItem>();
            List<AmtItem> __TableChipAmtItem = new List<AmtItem>();

            List<GetPokerTranAgentCapitalLstResult> __TempPokerTranAgentCapitalLst = new List<GetPokerTranAgentCapitalLstResult>();

            if (__AgentData != null && ParamIn.bActionType == ActionType.EDIT) {
                __AgentListItem.Add(new SetProcessPokerTranAgentItem {
                    PokerTranAgentRollRID = __AgentData.PokerTranAgentRollRID,
                    PokerAgentRollRID = __AgentData.PokerAgentRollRID,
                    AgentCodeIn = __AgentData.AgentCodeIn,
                    AuthAgentCodeIn = __AgentData.AuthAgentCodeIn,
                    SysRemark = __AgentData.SysRemark,
                    SMSRemark = __AgentData.SMSRemark,
                    StartDT = __AgentData.StartDT,
                    EndDT = __AgentData.EndDT,
                    RecStage = __AgentData.RecStage,
                    UpdBy = __AgentData.UpdBy,
                    UpdDT = __AgentData.UpdDT,
                    SeatID = wSeatID,
                    SeatType = "SIT",
                    PokerTranAgentRollStatus = (__AgentData.PokerTranAgentRollStatus).ToString(),
                    CompNo = __AgentData.CompNo,
                    CageCodeIn = __AgentData.CageCodeIn,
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
            } else if (__AgentData != null && ParamIn.bActionType == ActionType.INSERT) {
                __AgentListItem.Add(new SetProcessPokerTranAgentItem {
                    PokerTranAgentRollRID = 0,
                    PokerAgentRollRID = __AgentData.PokerAgentRollRID,
                    AgentCodeIn = UcAgentVM.wAgentCodeIn,
                    AuthAgentCodeIn = "",
                    SysRemark = wSysRemark,
                    SMSRemark = wSMSRemark,
                    StartDT = StartUcDateVM.wDateTime,
                    EndDT = EndUcDateVM.wDateTime,
                    RecStage = __AgentData.RecStage,
                    UpdBy = ParamIn.bRowID,
                    UpdDT = DateTime.UtcNow.AddHours(8),
                    SeatID = wSeatID,
                    SeatType = "SIT",
                    PokerTranAgentRollStatus = "A",
                    CompNo = PokerTranLst.Where(q => q.PokerTranRID == PokerTranRID).FirstOrDefault().CompNo,
                    CageCodeIn = PokerTranLst.Where(q => q.PokerTranRID == PokerTranRID).FirstOrDefault().CageCodeIn,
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
            } else {
                __AgentListItem.Add(new SetProcessPokerTranAgentItem {
                    PokerTranAgentRollRID = 0,
                    PokerAgentRollRID = 0,
                    AgentCodeIn = UcAgentVM.wAgentCodeIn,
                    AuthAgentCodeIn = "",
                    SysRemark = wSysRemark,
                    SMSRemark = wSMSRemark,
                    StartDT = StartUcDateVM.wDateTime,
                    EndDT = EndUcDateVM.wDateTime,
                    RecStage = "ACTIVE",
                    UpdBy = base.UpdateUserRid,
                    UpdDT = DateTime.UtcNow.AddHours(8),
                    SeatID = wSeatID,
                    SeatType = "SIT",
                    PokerTranAgentRollStatus = "A",
                    CompNo = PokerTranLst.Where(q => q.PokerTranRID == PokerTranRID).FirstOrDefault().CompNo,
                    CageCodeIn = PokerTranLst.Where(q => q.PokerTranRID == PokerTranRID).FirstOrDefault().CageCodeIn,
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
            }

            if (__capitalRemarkChangeList.Count() > 0) {
                __TempPokerTranAgentCapitalLst.AddRange(__capitalRemarkChangeList);
            }

            if (__leaveRemarkChangeList.Count() > 0) {
                __TempPokerTranAgentCapitalLst.AddRange(__leaveRemarkChangeList);
            }

            foreach (GetPokerTranAgentCapitalLstResult item in __TempPokerTranAgentCapitalLst) {
                if (item.RecType == "CAPITAL" && (item.RecordState == "I" || item.RecordState == "D")) {
                    __ChipAmtItem.Add(new AmtItem {
                        PokerAgentRollCapitalRID = item.PokerAgentRollCapitalRID,
                        SeqNo = item.SeqNo,
                        CrtDate = item.CrtDate,
                        Amount = item.Amt,
                        Type = item.AmtType,
                        LeaveAction = item.LeaveAction,
                        VoidBy = item.RecordState == "D" ? base.UpdateUserRid : 0,
                        VoidDT = item.RecordState == "D" ? DateTime.UtcNow.AddHours(8) : (DateTime?)null,
                        RecordState = item.RecordState
                    });
                } else if (item.RecType == "LEAVE" && (item.RecordState == "I" || item.RecordState == "D")) {
                    __TableChipAmtItem.Add(new AmtItem {
                        PokerAgentRollCapitalRID = item.PokerAgentRollCapitalRID,
                        SeqNo = item.SeqNo,
                        CrtDate = item.CrtDate,
                        Amount = item.Amt,
                        Type = item.AmtType,
                        LeaveAction = item.LeaveAction,
                        VoidBy = item.RecordState == "D" ? base.UpdateUserRid : 0,
                        VoidDT = item.RecordState == "D" ? DateTime.UtcNow.AddHours(8) : (DateTime?)null,
                        RecordState = item.RecordState
                    });
                }
            }
            if (__AgentData != null && __AgentData.PokerTranAgentRollStatus != 'N') {
                _pRt.PokerTranRID = __AgentData.PokerTranRID;
                _pRt.PokaiAppRID = __AgentData.PokaiAppRID ?? "";
                _pRt.pTableRID = __AgentData.TableRID;
                _pRt.pRecStage = __AgentData.RecStage ?? "";
            } else if (__AgentData != null && __AgentData.PokerTranAgentRollStatus == 'N') {
                _pRt.PokerTranRID = PokerTranRID ?? 0;
                _pRt.PokaiAppRID = "";
                _pRt.pTableRID = PokerTranLst.Where(q => q.PokerTranRID == PokerTranRID).FirstOrDefault().TableRID;
                _pRt.pRecStage = __AgentData.RecStage ?? "";
            } else {
                _pRt.PokerTranRID = PokerTranRID ?? 0;
                _pRt.PokaiAppRID = "";
                _pRt.pTableRID = PokerTranLst.Where(q => q.PokerTranRID == PokerTranRID).FirstOrDefault().TableRID;
                _pRt.pRecStage = "ACTIVE";
            }

            _pRt.pAgentList = __AgentListItem.ToArray();
            _pRt.pChipAmtList = __ChipAmtItem.ToArray();
            _pRt.pTableChipAmtList = __TableChipAmtItem.ToArray();

            __rp = _repository.SetProcessPokerTranAgent(_pRt);


            if (__rp.msg == "OK") {
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                //IsPlayerInfoChanged = false;
                //LoadData();
                //  base.Run_CloseCommand(true);
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "/n" + __rp.msg);
            }
            //    }
            //}

        }


        private void Call_EditPokerPlayer(Object pRecord) {

            GetPokerTranAgentLstResult GetPokerTranAgentLstData = pRecord as GetPokerTranAgentLstResult;
            ModelBase _param = new ModelBase() {
                bData = GetPokerTranAgentLstData,
                bActionType = ActionType.EDIT,
                bFunctionCd = ViewModelCode.POPUPPOKERPLAYERDTL,
                bAgentCodeIn = GetPokerTranAgentLstData.AgentCodeIn,
                bRowID = pPokerTranRid,
                bRowID2 = pPokerInsTranRid
            };
            CreatePopup(typeof(PopupPokerAgentAddCapitalView), _param.bFunctionCd, _param, true);

        }



        public override bool Before_SaveCommand() {
            if (PokerTranData.RecStage == "FINISHED" && orgPokerTranData.RecStage != "FINISHED") {

                //  Call_PokerGameEnd();
            }

            /*   if (EReturnAgentFollowSetData.GetChange().Count == 0) {
                   ShowMessage(DialogType.Caution, Lang.global_msgNoChange);
                   return false;
               }*/
            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {

            Save_Data();


            base.Run_SaveCommand();
        }

        private void UpdateMinCapital() {
            PokerTranData.SmallBlind = PokerTranData.BigBlind / 2;
            PokerTranData.MinCapital = PokerTranData.BigBlind * 100;

        }


        private void Save_Data() {


            try {
                IsBusy = true;

                SavePokerPlayerInfo();
                //if (PokerTranData.RecStage == "FINISHED" && orgPokerTranData.RecStage != "FINISHED") {

                //    SetProcessPokerSettlementRp _rtn = new SetProcessPokerSettlementRp();
                //    SetProcessPokerSettlementRt _rt = new SetProcessPokerSettlementRt();
                //    _rt.pPokerTranRID = ParamIn.bRowID;
                //    _rt.pActionType = 'F';
                //    _rt.pMainCompNo = LoginInfo.wCompNo;
                //    _rt.pUpdBy = base.UpdateUserRid ?? 0;


                //    _rtn = _repository.SetProcessPokerSettlement(_rt);
                //    if (_rtn.msg == "OK") {
                //        ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                //        base.Run_CloseCommand(true);

                //    } else {
                //        ShowMessage(DialogType.Error, Lang.global_msgFail);
                //    }


                //} else {
                //    SetPokerTranRt pRt = new SetPokerTranRt();

                //    List<setPokerTranItem> Item = new List<setPokerTranItem>();
                //    Item.Add(new setPokerTranItem {
                //        RowID = PokerTranData.PokerTranRID,
                //        PokaiAppRID = PokerTranData.PokaiAppRID,
                //        RefNo = PokerTranData.RefNo,
                //        GameType = PokerTranData.GameType,
                //        CompetitionRID = PokerTranData.CompetitionRID,
                //        CageCodeIn = PokerTranData.CageCodeIn,
                //        TableRID = PokerTranData.TableRID,
                //        CurrCode = PokerTranData.CurrCode,
                //        PokerDate = PokerTranData.PokerDate,
                //        StartDT = PokerTranData.StartDT,
                //        EndDT = PokerTranData.EndDT,
                //        BigBlind = PokerTranData.BigBlind,
                //        SmallBlind = PokerTranData.SmallBlind,
                //        MinCapital = PokerTranData.MinCapital,
                //        CompNo = PokerTranData.CompNo,
                //        EntryFee = PokerTranData.EntryFee,
                //        RecStatus = 'A',
                //        RecStage = PokerTranData.RecStage,
                //        MinPlayer = PokerTranData.MinPlayer,
                //        MaxPlayer = PokerTranData.MaxPlayer,
                //        PrivacyJoin = PokerTranData.PrivacyJoin,
                //        PrivacyView = PokerTranData.PrivacyView,
                //        CrtTimestamp = PokerTranData.CrtTimestamp,
                //        UpdDT = PokerTranData.UpdDT,
                //        UpdBy = base.UpdateUserRid ?? 0,
                //        Remark = PokerTranData.Remark,
                //        RecordState = 'U'
                //    });

                //    pRt.pCompNo = LoginInfo.wCompNo;
                //    pRt.pLst = Item.ToArray();

                //    _repository.SetPokerTranAsync(pRt);
                //}

                Run_CloseCommand(PopupResultType.Success);

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }

        }

        private void EditData(object pRecord) {
            //   GetPokerTranLstResult GetPokerTranLstData = pRecord as GetPokerTranLstResult;
            //    ModelBase _param = new ModelBase() { bData = GetPokerTranLstData, bActionType = ActionType.EDIT, bFunctionCd = ViewModelCode.POKERDTL, bRowID = GetPokerTranLstData.PokerTranRID };

            //   CreatePage(typeof(PokerDtlView).Module.Name, typeof(PokerDtlView).FullName, _param.bFunctionCd, _param, _param.bActionType);
        }



        public override void Run_AddCommand() {

            base.Run_AddCommand();
        }

        public override void Run_ResetCommand() {
            if (_spvm != null) {
                _spvm.Reset();
            }

            LoadData(true);

            Run_Base_Command(CommandLst.SearchCommand);
            base.Run_ResetCommand();
        }

        public override bool Before_SearchCommand() {
            // SearchStr = _spvm.GetSearchStr();


            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            //  SearchStr_Org = _spvm.GetSearchStr();
            LoadData(true);

            //    _UcPagerVM.PageNum = 1;
            base.Run_SearchCommand();
        }


        private async void LoadData(bool search = false) {
            try {
                IsBusy = true;
                GetPokerTranAgentLstRp GetPokerTranAgentLst = await _repository.GetPokerTranAgentLstAsync(new GetPokerTranAgentLstRt { pPokerTranRID = selectedAgentRollTran.PokerTranRID });
                _selectedAgentRollTran = GetPokerTranAgentLst.wLst.Where(q => q.PokerAgentRollRID == _selectedAgentRollTran.PokerAgentRollRID).FirstOrDefault();
                if (_selectedAgentRollTran != null) {
                    UcAgentVM.wAgentCodeIn = _selectedAgentRollTran.AgentCodeIn;
                    wRecstatus = _selectedAgentRollTran.PokerTranAgentRollStatus.ToString();
                    wCapitalAmt = _selectedAgentRollTran.CapitalAmt;
                    wPendingAmount = _selectedAgentRollTran.PendingAmount ?? 0;
                    wWinLossAmt = _selectedAgentRollTran.WinLossAmt;
                    pPokerAgentRollRid = _selectedAgentRollTran.PokerAgentRollRID ?? 0;
                    LoadCapitalAmtTypeLst(_selectedAgentRollTran.PokerAgentRollRID ?? 0, _selectedAgentRollTran.PokerTranAgentRollRID ?? 0, "CAPITAL");
                    CapitalRemark = (__capitalRemarkList != null && __capitalRemarkList.Count() > 0) ? RemarkListToString("CAPITAL", __capitalRemarkList) : "";
                    LeaveRemark = (__leaveRemarkList != null && __leaveRemarkList.Count() > 0) ? RemarkListToString("LEAVE", __leaveRemarkList) : "";
                    StartUcDateVM.wDate = _selectedAgentRollTran.StartDT;
                    StartUcDateVM.wTime = _selectedAgentRollTran.StartDT;
                    EndUcDateVM.wDate = _selectedAgentRollTran.EndDT;
                    EndUcDateVM.wTime = _selectedAgentRollTran.EndDT;
                    EndUcDateVM.wIsEnabled = false;
                    wSeatType = _selectedAgentRollTran.SeatType;
                    wSeatID = _selectedAgentRollTran.SeatID;
                    __capitalRemarkChangeList.Clear();
                    __leaveRemarkChangeList.Clear();
                    IsEnableSendSMSButton = (_selectedAgentRollTran.PokerTranAgentRollStatus.ToString() == "T" && _selectedAgentRollTran.RecStage == "TERM" && _selectedAgentRollTran.HasSendSMS.ToString() == "N") ? true : false;
                    IsEnableAddCapital = wRecstatus == "A" ? true : false;
                    IsEnableOutSite = wRecstatus == "A" ? true : false;
                    PokerTranRID = _selectedAgentRollTran.PokerTranRID;
                    IsEditMode = false;
                    wRecStage = selectedAgentRollTran.RecStage;
                    wSysRemark = selectedAgentRollTran.SysRemark;
                    wSMSRemark = selectedAgentRollTran.SMSRemark;
                } else {
                    wRecstatus = "T";
                    IsEnableSendSMSButton = false;
                }
                GetPokerAgentRollDtlListData(selectedAgentRollTran.PokerAgentRollRID ?? 0);
                //  LoadPokerTranLst();



                Set_CommandEnable(CommandLst.SaveCommand, true, false);
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + "/n" + ex.Message);
            } finally {
                IsBusy = false;
            }

        }

        private async void SaveData() {
            try {
                IsBusy = true;

            } finally {
                IsBusy = false;
            }
        }

        private RelayCommand __capitalRemarkCommand;
        public RelayCommand CapitalRemarkCommand {
            get {
                if (__capitalRemarkCommand == null)
                    __capitalRemarkCommand = new RelayCommand(OnCapitalRemarkCommand);
                return __capitalRemarkCommand;
            }
        }

        private RelayCommand __leaveRemarkCommand;
        public RelayCommand LeaveRemarkCommand {
            get {
                if (__leaveRemarkCommand == null)
                    __leaveRemarkCommand = new RelayCommand(OnLeaveRemarkCommand);
                return __leaveRemarkCommand;
            }
        }


        private void LoadCapitalAmtTypeLst(long PokerAgentRollRid, long PokerTranAgentRollRid, string RecType) {
            GetPokerTranAgentCapitalLstRp _rp = _repository.GetPokerTranAgentCapitalLst(new GetPokerTranAgentCapitalLstRt() {
                pPokerTranRID = pPokerTranRid
            });
            if (_rp.msg == "OK") {
                List<GetPokerTranAgentCapitalLstResult> _tmpCapitalLst = _rp.wLst.Where(q => q.PokerAgentRollRID == PokerAgentRollRid && q.PokerTranAgentRollRID == PokerTranAgentRollRid && q.RecType == "CAPITAL").ToList();
                List<GetPokerTranAgentCapitalLstResult> _tmpLeaveLst = _rp.wLst.Where(q => q.PokerAgentRollRID == PokerAgentRollRid && q.PokerTranAgentRollRID == PokerTranAgentRollRid && q.RecType == "LEAVE").ToList();
                __capitalRemarkList = new DataList<GetPokerTranAgentCapitalLstResult>(_tmpCapitalLst);
                __leaveRemarkList = new DataList<GetPokerTranAgentCapitalLstResult>(_tmpLeaveLst);
            } else {
                __capitalRemarkList = new DataList<GetPokerTranAgentCapitalLstResult>();
                __leaveRemarkList = new DataList<GetPokerTranAgentCapitalLstResult>();
            }
        }




        private async void OnCapitalRemarkCommand() {
            //GetPokerTranAgentCapitalLstRp _rp = await _repository.GetPokerTranAgentCapitalLstAsync(new GetPokerTranAgentCapitalLstRt() {
            //    pPokerTranRID = pPokerTranRid
            //});
            //List<GetPokerTranAgentCapitalLstResult> _tmpLst = _rp.wLst.Where(q => q.PokerAgentRollRID == pPokerAgentRollRid && q.RecType == "CAPITAL").ToList();
            List<GetPokerTranAgentCapitalLstResult> _tmpLst = new List<GetPokerTranAgentCapitalLstResult>(__capitalRemarkList);
            if (__capitalRemarkChangeList != null && __capitalRemarkChangeList.Count() > 0) {
                foreach (GetPokerTranAgentCapitalLstResult item in __capitalRemarkChangeList) {
                    if (item.RecordState == "I") {
                        item.Amt = item.Amt;
                        _tmpLst.Add(item);
                    } else if (item.RecordState == "D") {
                        _tmpLst.RemoveAll(x => x.PokerAgentRollCapitalRID == item.PokerAgentRollCapitalRID);
                    } else {

                    }
                }
            }
            CreatePopup(typeof(PokerRemarkView), "POKERREMARK", new RemarkDataModel() { pType = "CAPITAL", bMsg = CapitalRemark, bData = _tmpLst }, false, ActionType.UPDATE, true);
        }
        private async void OnLeaveRemarkCommand() {
            //GetPokerTranAgentCapitalLstRp _rp = await _repository.GetPokerTranAgentCapitalLstAsync(new GetPokerTranAgentCapitalLstRt() {
            //    pPokerTranRID = pPokerTranRid
            //});
            //List<GetPokerTranAgentCapitalLstResult> _tmpLst = _rp.wLst.Where(q => q.PokerAgentRollRID == pPokerAgentRollRid && q.RecType == "LEAVE").ToList();
            List<GetPokerTranAgentCapitalLstResult> _tmpLst = new List<GetPokerTranAgentCapitalLstResult>(__leaveRemarkList);
            if (__capitalRemarkChangeList != null && __leaveRemarkChangeList.Count() > 0) {
                foreach (GetPokerTranAgentCapitalLstResult item in __leaveRemarkChangeList) {
                    if (item.RecordState == "I") {
                        item.Amt = item.Amt;
                        _tmpLst.Add(item);
                    } else if (item.RecordState == "D") {
                        _tmpLst.RemoveAll(x => x.PokerAgentRollCapitalRID == item.PokerAgentRollCapitalRID);
                    } else {

                    }
                }
            }
            CreatePopup(typeof(PokerRemarkView), "POKERREMARK", new RemarkDataModel() { pType = "LEAVE", bMsg = CapitalRemark, bData = _tmpLst }, false, ActionType.UPDATE, true);
        }


        private string RemarkListToString(string RemarkType, DataList<GetPokerTranAgentCapitalLstResult> RemarkDataList) {
            List<GetPokerTranAgentCapitalLstResult> _list = RemarkDataList.OrderBy(o => o.SeqNo).ToList();
            string _rtn = string.Empty;
            string _amtType = string.Empty;
            string _action = string.Empty;
            string _seperator = "+";

            if (RemarkType == "LEAVE") {
                _seperator = ",";
            }

            foreach (GetPokerTranAgentCapitalLstResult _rec in _list) {
                _amtType = (RemarkType == "CAPITAL")
                    ? (Share.Global.OptionLst.Poker.PokerCapitalRemarkTypeLst.Options.Where(w => w.Key == _rec.AmtType).Select(s => s.Title).FirstOrDefault() ?? "")
                    : (Share.Global.OptionLst.Poker.PokerLeaveRemarkTypeLst.Options.Where(w => w.Key == _rec.AmtType).Select(s => s.Title).FirstOrDefault() ?? "");
                _amtType = _amtType == "NIL" ? "" : _amtType;
                if (RemarkType == "LEAVE") {
                    _action = Share.Global.OptionLst.Poker.PokerLeaveActionTypeOptLst.Options.Where(w => w.Key == _rec.LeaveAction).Select(s => s.Title).FirstOrDefault() ?? "";
                }

                _rtn += ((string.IsNullOrEmpty(_rtn)) ? string.Empty : _seperator) + _action + (_rec.Amt / 10000).ToString(ConstantString.STR_AMT_FORMAT) + _amtType;
            }

            return _rtn; ;
        }

        private async void GetPokerAgentRollDtlListData(long pPokerAgentRollRID) {
            var _pPokerAgentRollRID = pPokerAgentRollRID;
            var IsDtlBusy = true;

            try {
                GetPokerAgentRollDtl_ByRowIDRt _rt = new GetPokerAgentRollDtl_ByRowIDRt();
                _rt.pPokerAgentRollRID = _pPokerAgentRollRID;
                GetPokerAgentRollDtl_ByRowIDRp _rp = await _repository.GetPokerAgentRollDtl_ByRowIDAsync(_rt);
                if (_rp.msg == "OK") {
                    PokerAgentRollDtlPResult = new ObservableCollection<GetPokerAgentRollDtl_ByRowIDResult>(_rp.wResult);
                } else {
                    PokerAgentRollDtlPResult?.Clear();
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + ex.Message);
            } finally {
                IsDtlBusy = false;
            }
        }

        private async void LoadPokerTranLst() {
            try {
                GetPokerTranLstRt _rt = new GetPokerTranLstRt() {
                    pAgentCodeIn = "",
                    pTranAgentRecStatus = "",
                    pCompNo = 0,
                    pCurrCode = "",
                    pRecStage = "",
                    pTableCodeIn = ""
                };
                GetPokerTranLstRp _rp = await _repository.GetPokerTranLstAsync(_rt);
                PokerTranLst = new DataList<GetPokerTranLstResult>(_rp.wLst);
                if (_rp.msg == "OK") {
                    if (_rp.wRecordCount > 0) {
                        DataList<Option> tmpGameLst = new DataList<Option>();
                        tmpGameLst.Add(new Option { KeyID = 0, Title = "" });
                        if (ParamIn.bActionType == ActionType.EDIT) {
                            foreach (GetPokerTranLstResult item in _rp.wLst) {
                                tmpGameLst.Add(new Option { KeyID = item.PokerTranRID, Title = item.TableCName });
                            }
                        } else if (ParamIn.bActionType == ActionType.INSERT) {
                            foreach (GetPokerTranLstResult item in _rp.wLst.Where(x => ((x.RecStage == "OPEN"))).ToList()) {
                                tmpGameLst.Add(new Option { KeyID = item.PokerTranRID, Title = item.TableCName });
                            }
                        } else {

                        }
                        GameLst.Clear();
                        GameLst = tmpGameLst;
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "/n" + _rp.msg);
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + "/n" + _ex.Message);
            }
        }

        private void LoadPokerAgentRollDtl(string AgentCodeIn) {
            GetPokerAgentRollDtl_ByAgentCodeInRt _rt = new GetPokerAgentRollDtl_ByAgentCodeInRt() { pAgentCodeIn = AgentCodeIn };
            GetPokerAgentRollDtl_ByAgentCodeInRp _rp = _repository.GetPokerAgentRollDtl_ByAgentCodeIn(_rt);
            if (_rp.msg == "OK") {
                PokerAgentRollDtlByAgentCodeInResult = new DataList<GetPokerAgentRollDtl_ByAgentCodeInResult>(_rp.wResult);
            }
        }

        protected RelayCommand __PreStepCommand;
        public RelayCommand PreStepCommand {
            get {
                return __PreStepCommand ??
                       (__PreStepCommand =
                           new RelayCommand(() => PreStep())
                       );
            }
        }

        protected RelayCommand __NextStepCommand;
        public RelayCommand NextStepCommand {
            get {
                return __NextStepCommand ??
                       (__NextStepCommand =
                           new RelayCommand(() => NextStep())
                       );
            }
        }

        public void PreStep() {
            if (VisCustInfoPart2 == true) {
                VisCustInfoPart1 = true;
                VisCustInfoPart2 = false;
                VisCustInfoPart3 = false;
                VisPreStepButton = Visibility.Hidden;

            } else if (VisCustInfoPart3 == true) {
                VisCustInfoPart1 = false;
                VisCustInfoPart2 = true;
                VisCustInfoPart3 = false;
                VisPreStepButton = Visibility.Visible;
            }
        }

        public void NextStep() {
            if (VisCustInfoPart1 == true) {
                VisCustInfoPart1 = false;
                VisCustInfoPart2 = true;
                VisCustInfoPart3 = false;
                if (PitTranPlayerData != null && PlayType == "GAMBLERS" && PitTranAgentData != null) {
                    IsEnableNextStep = true;
                } else if (PlayType == "AGENT" && PitTranAgentData != null) {
                    IsEnableNextStep = true;
                } else {
                    IsEnableNextStep = false;
                }


                VisPreStepButton = Visibility.Visible;
            } else if (VisCustInfoPart2 == true) {
                VisCustInfoPart1 = false;
                VisCustInfoPart2 = false;
                VisCustInfoPart3 = true;
                VisPreStepButton = Visibility.Visible;
            } else if (VisCustInfoPart3 == true) {
                Save_Data();
            }
        }

        private ICommand __Call_AddPokerCustomerCommand;
        public ICommand Call_AddPokerCustomerCommand {
            get {
                if (__Call_AddPokerCustomerCommand == null) {
                    __Call_AddPokerCustomerCommand = new RelayCommand(() => Call_AddPokerCustomer());
                }
                return __Call_AddPokerCustomerCommand;
            }
        }

        private void GetPitTranCustListLst(string CustType) {
            if (PitTranAgentLst != null && PitTranAgentLst.Count() > 0) {
                PitTranAgentLstByOperatorType = new DataList<GetPitTranCustList_PokerResult>();
                PitTranAgentLstByOperatorType = new DataList<GetPitTranCustList_PokerResult>(PitTranAgentLst.Where(q => q.CustType == CustType).ToList());
            }
        }

        private void GetPitTranCustList(string AgentCodeIn) {

            GetPitTranCustList_PokerRp _rtn2 = _repository.GetPitTranCustList_Poker(new GetPitTranCustList_PokerRt() {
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
            CreatePopup(typeof(View.Popup.PopupPokerAddCustView), ViewModelCode.POPUPPOKERADDCUST, new ModelBase() { bActionType = ActionType.INSERT }, false);
        }

        #endregion

        #region Data Binding
        void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                    if (SearchStr_Org != _spvm.GetSearchStr()) {
                        Run_Base_Command(CommandLst.SearchCommand);
                    } else {
                        LoadData();
                    }
                    break;
            }
        }

        void _UcUnderPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                    if (SearchStr_Org != _spvm.GetSearchStr()) {
                        Run_Base_Command(CommandLst.SearchCommand);
                    } else {

                    }
                    break;
            }
        }



        private UcDateViewModel __UcDateVM_In = null;
        public UcDateViewModel UcDateVM_In {
            get {
                if (__UcDateVM_In == null) {
                    __UcDateVM_In = new UcDateViewModel();
                    __UcDateVM_In.IsShowDate = true;
                    __UcDateVM_In.IsShowTime = true;
                    __UcDateVM_In.IsShowYear = false;
                    __UcDateVM_In.IsShowYearMth = false;
                    __UcDateVM_In.IsShowDateText = false;
                    __UcDateVM_In.wDate = LoginInfo.wPlaceDate;
                }
                return __UcDateVM_In;
            }
        }



        private UcDateViewModel __UcDateVM_Out = null;
        public UcDateViewModel UcDateVM_Out {
            get {
                if (__UcDateVM_Out == null) {
                    __UcDateVM_Out = new UcDateViewModel();
                    __UcDateVM_Out.IsShowDate = true;
                    __UcDateVM_Out.IsShowTime = true;
                    __UcDateVM_Out.IsShowYear = false;
                    __UcDateVM_Out.IsShowYearMth = false;
                    __UcDateVM_Out.IsShowDateText = false;
                    __UcDateVM_Out.wDate = LoginInfo.wPlaceDate;
                }
                return __UcDateVM_Out;
            }
        }






        #endregion


    }

}
