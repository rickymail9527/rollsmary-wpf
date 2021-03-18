using GalaSoft.MvvmLight.CommandWpf;
using GalaSoft.MvvmLight.Messaging;
using Microsoft.Win32;
using Newtonsoft.Json;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Rolling.RollingService;
using RollsMary.Rolling.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using RollsMary.Base.ViewModel.Popup;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;

namespace RollsMary.Rolling.ViewModel.Popup {
    public class PopupRollingCentreExchangeViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm

            if (UcCustomerVM != null) {
                UcCustomerVM.Cleanup();
            }

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupRollingCentreExchangeViewModel>(TypeKey);
        }

        private RollingRepository _repository = new RollingRepository();
        private IRollingRepository __repository;

        private long? __UpdateAuthRid;


        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.POPROLLINGEXCHANGE;

            this.TitleName = Lang.action_EXCHANGE_type;

            base.Set_ViewModel();
        }

        public override void Preload() {

            Set_CommandEnable(CommandLst.DelCommand, false);

            __PageAgentCodeIn = (((RollingTranModel)ParamIn).wAgentCodeIn);

            wRollingKey = (((RollingTranModel)ParamIn).wRollingKey);
            wAgentCodeIn = (((RollingTranModel)ParamIn).wAgentCodeIn);
            wTranNo = (((RollingTranModel)ParamIn).wTranNo);
            wAgentCardCodeDisplay = (((RollingTranModel)ParamIn).wAgentCardCodeDisplay);
            wAgentCName = (((RollingTranModel)ParamIn).wCName);
            wCurrCode = (((RollingTranModel)ParamIn).wCurrCode);
            wExchangeType = (((RollingTranModel)ParamIn).wExchangeType);
            VisRtnNNChip = (((RollingTranModel)ParamIn).wCardStatus) == "O";
            wRateType = (((RollingTranModel)ParamIn).wRateType) ?? 'D';

            if (string.IsNullOrEmpty(((RollingTranModel)ParamIn).wAPlayRefNo)) {
                VisRtnPokerChip = false;
            } else {
                VisRtnPokerChip = (((RollingTranModel)ParamIn).wAPlayRefNo.First()) == 'P';
            }         

            switch (wExchangeType) {
                case "R_CHECKOUT":
                case "CHECKOUT":
                    LoadICR(((RollingTranModel)ParamIn).wBatchGuid);
                    Load_IOUOutstandingByAgent(wAgentCodeIn, ((RollingTranModel)ParamIn).bCompNo, LoginInfo.wCompLocationGrp, wCurrCode, ((RollingTranModel)ParamIn).wUsedIOU);
                    LoadRollingCentreInOut(((RollingTranModel)ParamIn).wBatchGuid, ((RollingTranModel)ParamIn).wTranNo);
                    LoadRollingCentrePreCheckOut(((RollingTranModel)ParamIn).wBatchGuid, ((RollingTranModel)ParamIn).wTranNo);
                    wHeader = Lang.txtConfirmOutSide;
                    break;
                case "RTNIOU":
                    Load_IOUOutstandingByAgent(wAgentCodeIn, ((RollingTranModel)ParamIn).bCompNo, LoginInfo.wCompLocationGrp, wCurrCode, ((RollingTranModel)ParamIn).wUsedIOU);
                    wHeader = Lang.txtReturnMarker;
                    break;
                case "RTNCHIP":
                    wHeader = Lang.ChipTranTypeB;
                    break;
                default:
                    break;
            }

            RaisePropertyChanged("VisChipB");
            RaisePropertyChanged("VisTableCheckOut");
            RaisePropertyChanged("VisIOU");
            RaisePropertyChanged("VisExchangeBackCurr");
            RaisePropertyChanged("VisRtnNNChip");
            RaisePropertyChanged("VisIOU_NNCHIP");
            RaisePropertyChanged("VisIOU_old");

            UcCustomerVM.wAgentCodeIn = (((RollingTranModel)ParamIn).wAgentCodeIn);

            base.Preload();
        }

        private bool SaveCheck() {
            if (VisTableCheckOut) {
                if (wTableCheckOutAmt == null) {
                    ShowMessage(DialogType.Warning, Lang.global_msgMissData);
                    return false;
                }

                if ((wChipCardAmt + wDrawCashAmt + wReturnMAmt + wPenaltyAmt) != wTableCheckOutAmt) {
                    ShowMessage(DialogType.Warning, Lang.global_msgInfoNotEqualRollSource);
                    return false;
                }

                if (wAvaliableAmt != 0) {
                    ShowMessage(DialogType.Warning, Lang.txtMsgMustBeZero);
                    return false;

                }
            }

            if (VisRtnNNChip) {
                if (string.IsNullOrEmpty(wTranNo)) {
                    ShowMessage(DialogType.Warning, Lang.global_msgMissData + " (" + Lang.global_txtAgentCardCodeDisplay + ")");
                    return false;
                }
            }

            if (wExchangeType == "RTNIOU") {
                if (GetTableCheckOutAmt() != wCheckOutCashAmt + wCheckOutChipAmt + (wCheckOutPokerChipAmt ?? 0)) {
                    ShowMessage(DialogType.Warning, Lang.global_msgInfoNotEqualRollSource);
                    return false;
                }
            }

            if (wCheckOutCashAmt == null || wCheckOutChipAmt == null || (VisRtnPokerChip && wCheckOutPokerChipAmt == null)) {
                ShowMessage(DialogType.Warning, Lang.global_msgInputAmountError);
                return false;
            }

            //if (wCheckOutCashAmt < 0 || wCheckOutChipAmt < 0 || (VisRtnPokerChip && wCheckOutPokerChipAmt < 0)) {
            //    ShowMessage(DialogType.Warning, Lang.global_msgInputAmountError);
            //    return false;
            //}

            if (wCheckOutCashAmt < 0 || wCheckOutChipAmt < 0 || wChipCardAmt < 0 || wDrawCashAmt < 0 || wPenaltyAmt < 0 || (VisRtnPokerChip && wCheckOutPokerChipAmt < 0)) {
                ShowMessage(DialogType.Warning, Lang.global_msgInputAmountError);
                return false;
            }

            if (UcCustomerVM == null || string.IsNullOrEmpty(UcCustomerVM.wCustCName)) {
                ShowMessage(DialogType.Warning, string.Format(Lang.global_msgInfoFieldInputMissing, Lang.wCustCName));
                return false;
            }

            return true;

        }

        public override bool Before_SaveCommand() {
            return SaveCheck() && base.Before_SaveCommand();
        }
        public override bool Before_SavePrintCommand() {
            return SaveCheck() && base.Before_SavePrintCommand();
        }

        public override void Run_SaveCommand() {

            SaveData(false);
            base.Run_SaveCommand();

        }

        public override void Run_SavePrintCommand() {
            SaveData(true);
            base.Run_SavePrintCommand();
        }

        #region Data Binding


        private UcCustomerViewModel __ucCustomerVM;
        public UcCustomerViewModel UcCustomerVM {
            get {
                if (__ucCustomerVM == null) {
                    __ucCustomerVM = new UcCustomerViewModel() { ShowUpload = true, IsPopImage = false, IsDisplayImageRight = true };

                    __ucCustomerVM.PropertyChanged += __ucCustomerVM_PropertyChanged;
                }
                return __ucCustomerVM;
            }
        }

        private void __ucCustomerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wRefRID":
                    wIDNo = UcCustomerVM.wIDNo;
                    break;

                case "CustomerData":
                    break;


                case "IsFocusText":
                    if (!UcCustomerVM.IsFocusText && !string.IsNullOrWhiteSpace(UcCustomerVM.wCustCName)) {
                        //2021 - 02 - 03，OP#40521,[黑名單]新增優化
                        var checklist = new BlackListCheckModel[] { new BlackListCheckModel { LogType = "CUST", CustFromDB = "RollsMary", CustomerRID = UcCustomerVM.wCustomerRID, CustName = UcCustomerVM.wCustCName, CustIDNo = UcCustomerVM.wIDNo } };
                        LoadBlackListInfoByMatchKey(LoginInfo.wCompNo, checklist);
                    }
                    break;
            }
        }

        private string __wIDNo;
        public string wIDNo { get { return __wIDNo; } set { Set(() => wIDNo, ref __wIDNo, value); } }

        private string _wHeader;
        public string wHeader {
            get { return _wHeader; }
            set {
                Set(() => wHeader, ref _wHeader, value);
            }
        }


        /*一條龍-離場
             * 
            --RTN_ALL = 還原全部  
            --RTN_LOCATION = 還原地區  
            --獨立SP-----RTN_CURR = 還原貨幣(還原貨幣要睇條件, 只可以發生係離場時揀選還原地區)
            --RTN_R_ALL = 還原全部(取消過的交易)
            --RTN_R_LOCATION = 還原地區(取消過的交易)

            一條龍-存回
            --RTN_C_ALL = 還原全部  
            --RTN_C_LOCATION = 還原地區  

            一條龍-回M
            --RTN_IOU

            B數還原
            --RTN_B_ALL = 還原全部  
            --RTN_B_LOCATION = 還原地區 

            電投還原
            --RTN_T_ALL = 還原全部  
            --RTN_T_LOCATION = 還原地區

        */
        private string _wRtnType;
        public string wRtnType {
            get { return _wRtnType; }
            set {
                Set(() => wRtnType, ref _wRtnType, value);
            }
        }

        private string _wExchangeType;
        public string wExchangeType {
            get { return _wExchangeType; }
            set {
                Set(() => wExchangeType, ref _wExchangeType, value);
            }
        }

        private string _wAgentCodeIn;
        public string wAgentCodeIn {
            get { return _wAgentCodeIn; }
            set {
                Set(() => wAgentCodeIn, ref _wAgentCodeIn, value);
            }
        }

        private string _wTranNo;
        public string wTranNo {
            get { return _wTranNo; }
            set {
                Set(() => wTranNo, ref _wTranNo, value);
            }
        }

        private string _wAgentCardCodeDisplay;
        public string wAgentCardCodeDisplay {
            get { return _wAgentCardCodeDisplay; }
            set {
                Set(() => wAgentCardCodeDisplay, ref _wAgentCardCodeDisplay, value);
            }
        }

        private string _wRollTranStatus;
        public string wRollTranStatus {
            get { return _wRollTranStatus; }
            set {
                Set(() => wRollTranStatus, ref _wRollTranStatus, value);
            }
        }

        private decimal _wRollingKey = 0;
        public decimal wRollingKey {
            get { return _wRollingKey; }
            set {
                Set(() => wRollingKey, ref _wRollingKey, value);
                RaisePropertyChanged("wWinLoss");
            }
        }

        private decimal? _wTableCheckOutAmt = null;
        public decimal? wTableCheckOutAmt {
            get { return _wTableCheckOutAmt; }
            set {
                if (value < 0 || value == null) {
                    value = 0;
                }
                Set(() => wTableCheckOutAmt, ref _wTableCheckOutAmt, value);
                SetBalance();
                RaisePropertyChanged("wWinLoss");
            }
        }

        private decimal? _wPreTableCheckOutAmt = 0;
        public decimal? wPreTableCheckOutAmt {
            get { return _wPreTableCheckOutAmt; }
            set {
                if (value < 0 || value == null) {
                    value = 0;
                }
                Set(() => wPreTableCheckOutAmt, ref _wPreTableCheckOutAmt, value);
                SetBalance();
                RaisePropertyChanged("wWinLoss");
            }
        }

        private decimal? _wTips = 0;
        public decimal? wTips {
            get { return _wTips; }
            set {
                if (value < 0 || value == null) {
                    value = 0;
                }
                Set(() => wTips, ref _wTips, value);
                RaisePropertyChanged("wWinLoss");
            }
        }

        private decimal? _wCashOut = 0;
        public decimal? wCashOut {
            get { return _wCashOut; }
            set {
                if (value < 0 || value == null) {
                    value = 0;
                }
                Set(() => wCashOut, ref _wCashOut, value);
                RaisePropertyChanged("wWinLoss");
            }
        }

        public decimal? wWinLoss {
            get { return wPreTableCheckOutAmt + wTableCheckOutAmt - wRollingKey /*+ wTips + wCashOut 前離枱已包括*/ ; }
            set { }
        }

        private string _wCurrCode;
        public string wCurrCode {
            get { return _wCurrCode; }
            set {
                Set(() => wCurrCode, ref _wCurrCode, value);
            }
        }

        private decimal? _wCheckOutCashAmt = null;
        public decimal? wCheckOutCashAmt {
            get { return _wCheckOutCashAmt; }
            set {
                Set(() => wCheckOutCashAmt, ref _wCheckOutCashAmt, value);
                SetTableCheckOutAmt();

            }
        }

        private decimal? _wCheckOutChipAmt = null;
        public decimal? wCheckOutChipAmt {
            get { return _wCheckOutChipAmt; }
            set {
                Set(() => wCheckOutChipAmt, ref _wCheckOutChipAmt, value);
                SetTableCheckOutAmt();
            }
        }

        private decimal? _wCheckOutPokerChipAmt = null;
        public decimal? wCheckOutPokerChipAmt {
            get { return _wCheckOutPokerChipAmt; }
            set {
                Set(() => wCheckOutPokerChipAmt, ref _wCheckOutPokerChipAmt, value);
                SetTableCheckOutAmt();
            }
        }

        private decimal _wChipCardAmt = 0;
        public decimal wChipCardAmt {
            get { return _wChipCardAmt; }
            set {
                Set(() => wChipCardAmt, ref _wChipCardAmt, value);
                SetBalance();
            }
        }

        private decimal _wReturnMAmt = 0;
        public decimal wReturnMAmt {
            get { return _wReturnMAmt; }
            set {
                Set(() => wReturnMAmt, ref _wReturnMAmt, value);
                SetBalance();
            }
        }

        private decimal _wDrawCashAmt = 0;
        public decimal wDrawCashAmt {
            get { return _wDrawCashAmt; }
            set {
                Set(() => wDrawCashAmt, ref _wDrawCashAmt, value);
                SetBalance();
            }
        }

        private decimal? _wAvaliableAmt = 0;
        public decimal? wAvaliableAmt {
            get { return _wAvaliableAmt; }
            set { Set(() => wAvaliableAmt, ref _wAvaliableAmt, value); }
        }

        private decimal? _wPenaltyAmt = 0;
        public decimal? wPenaltyAmt {
            get { return _wPenaltyAmt; }
            set {
                Set(() => wPenaltyAmt, ref _wPenaltyAmt, value);

                SetBalance();
            }
        }


        private string _wAgentCName;
        public string wAgentCName {
            get { return _wAgentCName; }
            set { Set(() => wAgentCName, ref _wAgentCName, value); }
        }

        private bool _IsExchangeBackCurrCode = false;
        public bool IsExchangeBackCurrCode {
            get { return _IsExchangeBackCurrCode; }
            set { Set(() => IsExchangeBackCurrCode, ref _IsExchangeBackCurrCode, value); }
        }


        public bool VisChipB {
            get { return wExchangeType == "RTNCHIP"; }
            set { }
        }

        public bool VisTableCheckOut {
            get { return new string[] { "R_CHECKOUT", "CHECKOUT" }.Contains(wExchangeType); }
            set { }
        }

        public bool VisIOU {
            get { return new string[] { "R_CHECKOUT", "CHECKOUT", "RTNIOU" }.Contains(wExchangeType); }
            set { }
        }

        public bool VisIOU_old {
            get { return new string[] { "R_CHECKOUT", "CHECKOUT" }.Contains(wExchangeType); }
            set { }
        }

        public bool VisIOU_NNCHIP {
            get { return new string[] { "RTNIOU" }.Contains(wExchangeType); }
            set { }
        }

        public bool VisExchangeBackCurr {
            get { return new string[] { "R_CHECKOUT", "CHECKOUT", "RTNCHIP" }.Contains(wExchangeType); }
            set { }
        }


        private bool _VisrtnNNChip = true;
        public bool VisRtnNNChip {
            get { return _VisrtnNNChip; }
            set { Set(() => VisRtnNNChip, ref _VisrtnNNChip, value); }
        }

        private bool _VisrtnPokerChip = true;
        public bool VisRtnPokerChip {
            get { return _VisrtnPokerChip; }
            set { Set(() => VisRtnPokerChip, ref _VisrtnPokerChip, value); }
        }



        private char _wRateType = 'D';
        public char wRateType {
            get { return _wRateType; }
            set { Set(() => wRateType, ref _wRateType, value); }
        }


        //private List<GetRollingCentreAgentIOUResult> _IOULst_Using;
        //public List<GetRollingCentreAgentIOUResult> IOULst_Using {
        //    get { return _IOULst_Using; }
        //    set { Set(() => IOULst_Using, ref _IOULst_Using, value); }
        //}

        //private List<GetRollingCentreAgentIOUResult> _OtherIOULst;
        //public List<GetRollingCentreAgentIOUResult> OtherIOULst {
        //    get { return _OtherIOULst; }
        //    set { Set(() => OtherIOULst, ref _OtherIOULst, value); }
        //}

        private ObservableCollection<GetIOUOutstandingByAgentResult> _IOULst_Using;
        public ObservableCollection<GetIOUOutstandingByAgentResult> IOULst_Using {
            get {
                return _IOULst_Using;
            }
            set {
                Set(() => IOULst_Using, ref _IOULst_Using, value);
                //RaisePropertyChanged("wTllRtnAmt");
                //RaisePropertyChanged("wTllRtmPenalty");
            }
        }

        private ObservableCollection<GetIOUOutstandingByAgentResult> _OtherIOULst;
        public ObservableCollection<GetIOUOutstandingByAgentResult> OtherIOULst {
            get {
                return _OtherIOULst;
            }
            set {
                Set(() => OtherIOULst, ref _OtherIOULst, value);
                //RaisePropertyChanged("wTllRtnAmt");
                //RaisePropertyChanged("wTllRtmPenalty");
            }
        }

        private List<GetRollingCenterSourceHistoryICR_RollingCardResult> _GetRollingCenterLst_CHIPI;
        public List<GetRollingCenterSourceHistoryICR_RollingCardResult> GetRollingCenterLst_CHIPI {
            get {
                if (_GetRollingCenterLst_CHIPI == null)
                    _GetRollingCenterLst_CHIPI = new List<GetRollingCenterSourceHistoryICR_RollingCardResult>();
                return _GetRollingCenterLst_CHIPI;
            }
            set {
                Set(() => GetRollingCenterLst_CHIPI, ref _GetRollingCenterLst_CHIPI, value);
            }

        }
        #endregion

        #region Function


        private void SaveData(bool pPrint) {
            IsBusy = true;
            try {
                List<Share.Models.RollingCentreExchangeModel> _RollingXML;
                List<Share.Models.RollingCentreExchange_TransferModel> _TransferXML;
                #region SetXML
                _RollingXML = new List<Share.Models.RollingCentreExchangeModel>() {
                    new Share.Models.RollingCentreExchangeModel() {
                        wBatchGuid = ((RollingTranModel)ParamIn).wBatchGuid,
                        wCompNo = LoginInfo.wCompNo,
                        wCageCodeIn = LoginInfo.wCageCodeIn,
                        wCounter = LoginInfo.wCounter,
                        wRollTranNo = wTranNo,
                        wAgentCodeIn = wAgentCodeIn,
                        wUpdBy = base.UpdateUserRid ?? 0,
                        wAuthBy = 0,
                        wOutDateTime = DateTime.UtcNow.AddHours(8),
                        wPreTableCheckOutAmt = wPreTableCheckOutAmt ?? 0,
                        wTableCheckOutAmt = GetTableCheckOutAmt(),
                        wTips = wTips??0,
                        wCashOut = wCashOut ?? 0,
                        wWinLoss = wWinLoss ?? 0,
                        wChip = wCheckOutChipAmt ?? 0,
                        wCashChip = wCheckOutCashAmt ?? 0,
                        wPokerChip = wCheckOutPokerChipAmt ?? 0,
                        wCurrCode = wCurrCode,
                        wRtnType = GetRtnType(),
                        wCustomerRid = UcCustomerVM.wCustomerRID ?? 0,
                        wDepositor = UcCustomerVM.wCustCName,
                        wIDNo = wIDNo
                    }
                };



                _TransferXML = new List<Share.Models.RollingCentreExchange_TransferModel>();


                if (wExchangeType == "RTNCHIP") {
                    wChipCardAmt = GetTableCheckOutAmt();
                }

                //回M 唔會存卡
                if (wChipCardAmt > 0 && wExchangeType != "RTNIOU")
                    _TransferXML.Add(new RollingCentreExchange_TransferModel {
                        wAgentCodeIn = wAgentCodeIn,
                        wType = "CHIP_B",
                        wAmount = wChipCardAmt,
                        wPenalty = 0,
                        wRefNo = "",
                        wRefRID = 0,
                        wCurrCode = wCurrCode,
                        wRemark = ""
                    });

                if (wDrawCashAmt > 0)
                    _TransferXML.Add(new RollingCentreExchange_TransferModel {
                        wAgentCodeIn = wAgentCodeIn,
                        wType = "CASH",
                        wAmount = wDrawCashAmt,
                        wPenalty = 0,
                        wRefNo = "",
                        wRefRID = 0,
                        wCurrCode = wCurrCode,
                        wRemark = ""
                    });

                if (GetRollingCenterLst_CHIPI.Count > 0) {
                    foreach (var item in GetRollingCenterLst_CHIPI) {
                        _TransferXML.Add(new RollingCentreExchange_TransferModel {
                            wAgentCodeIn = wAgentCodeIn,
                            wType = "CHIP_I",
                            wAmount = item.wICRAmount,
                            wPenalty = 0,
                            wRefNo = item.wICRRefNo,
                            wRefRID = 0,
                            wCurrCode = item.wCurrCode,
                            wRemark = ""
                        });
                    }
                }

                if (IOULst_Using != null) {
                    if (IOULst_Using.Where(x => x.wInputIOURtnAmt > 0 || x.wInputPenaltyRtnAmt > 0).Any()) {
                        foreach (var item in IOULst_Using.Where(x => x.wInputIOURtnAmt > 0 || x.wInputPenaltyRtnAmt > 0)) {
                            _TransferXML.Add(new RollingCentreExchange_TransferModel {
                                wAgentCodeIn = wAgentCodeIn,
                                wType = "IOU",
                                wAmount = item.wInputIOURtnAmt ?? 0,
                                wPenalty = item.wInputPenaltyRtnAmt ?? 0,
                                wRefNo = item.wRefNo,
                                wRefRID = item.wIOURid,
                                wCurrCode = item.wCurrCode,
                                wRemark = ""
                            });
                        }
                    }
                }

                if (OtherIOULst != null) {
                    if (OtherIOULst.Where(x => x.wInputIOURtnAmt > 0 || x.wInputPenaltyRtnAmt > 0).Any()) {
                        foreach (var item in OtherIOULst.Where(x => x.wInputIOURtnAmt > 0 || x.wInputPenaltyRtnAmt > 0)) {
                            _TransferXML.Add(new RollingCentreExchange_TransferModel {
                                wAgentCodeIn = wAgentCodeIn,
                                wType = "IOU",
                                wAmount = item.wInputIOURtnAmt ?? 0,
                                wPenalty = item.wInputPenaltyRtnAmt ?? 0,
                                wRefNo = item.wRefNo,
                                wRefRID = item.wIOURid,
                                wCurrCode = item.wCurrCode,
                                wRemark = ""
                            });
                        }
                    }
                }
                #endregion



                char _TryRun = 'Y';
                SetRollingCentreExchangeV2Rt rt = new SetRollingCentreExchangeV2Rt() {
                    pRollingXML = _RollingXML.ToArray(),
                    pTransferXML = _TransferXML.ToArray(),
                    pTryRun = _TryRun
                };


                CreatePopup(typeof(View.Popup.PopupRollingCentreExchangeDtlView), "PopRollingCentreExchange", new RollingTranModel() {
                    bType = "CHECKOUT",
                    bRt = rt,
                    bIsPrint = pPrint,
                    bRefNo = wTranNo,
                    wChipCode = ((RollingTranModel)ParamIn).wChipCode, 
                    bData = UcCustomerVM
                }, false);

            } finally {
                IsBusy = false;

            }
        }


        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            if (pRtnType == PopupResultType.Success) {
                PopupClose(true);
            }            

            base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);
        }

        private void SetBalance() {
            wAvaliableAmt = (wTableCheckOutAmt - wChipCardAmt - wDrawCashAmt - wReturnMAmt - wPenaltyAmt) ?? 0;
        }

        private async void LoadICR(string pBatchGuid) {

            try {

                GetRollingCenterSourceHistoryICR_RollingCardRt _rt = new GetRollingCenterSourceHistoryICR_RollingCardRt() {
                    pBatchGuid = pBatchGuid,
                    pRefNo = "",
                    pSourceType = ""

                };

                GetRollingCenterSourceHistoryICR_RollingCardRp _a = await _repository.GetRollingCenterSourceHistoryICR_RollingCardAsync(_rt);
                if (_a.msg == "OK" && _a.wRecordCount > 0) {

                    GetRollingCenterLst_CHIPI = _a.wLst.Where(x => x.wCardCode == wAgentCardCodeDisplay && x.wICRStatus == 'O').ToList();
                    SetTableCheckOutAmt();
                }


            } catch (Exception ex) {
                ShowMessage(DialogType.Error, ex.Message);
            }
        }
        private async void Load_IOUOutstandingByAgent(string pAgentCodeIn, int pCompNo, string pLocationGrp, string pCurrCode, string[] UsingIOURefNo) {
            try {
                // IsBusy4 = true;
                List<GetIOUOutstandingByAgentResult> _tempUsingLst = new List<GetIOUOutstandingByAgentResult>();

                GetIOUOutstandingByAgentRp _u = await _repository.GetIOUOutstandingByAgentAsync(new GetIOUOutstandingByAgentRt() {
                    pAgentCodeIn = pAgentCodeIn,
                    pCompNo = pCompNo,
                    pCurrCode = pCurrCode,
                    pLocationGrp = pLocationGrp,
                    pLineGrp = LoginInfo.wLineGrp,
                    pShowSubsidiary = 'N'
                });
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {

                        if (IOULst_Using != null) {
                            IOULst_Using.CollectionChanged -= Repayment_Full_Data_CollectionChanged;
                        }

                        ObservableCollection<GetIOUOutstandingByAgentResult> temp_IOULst_Using = new ObservableCollection<GetIOUOutstandingByAgentResult>();
                        temp_IOULst_Using.CollectionChanged += Repayment_Full_Data_CollectionChanged;

                        _tempUsingLst = _u.wLst.Where(o => o.wRateType == wRateType && UsingIOURefNo.Contains(o.wRefNo)).OrderByDescending(o => o.wCurDateTime).ToList();

                        foreach (GetIOUOutstandingByAgentResult item in new ObservableCollection<GetIOUOutstandingByAgentResult>(_tempUsingLst)) {

                            temp_IOULst_Using.Add(item);
                        }

                        IOULst_Using = temp_IOULst_Using;




                        if (OtherIOULst != null) {
                            OtherIOULst.CollectionChanged -= Repayment_Full_Data_CollectionChanged;
                        }

                        ObservableCollection<GetIOUOutstandingByAgentResult> temp_OtherIOULst = new ObservableCollection<GetIOUOutstandingByAgentResult>();

                        temp_OtherIOULst.CollectionChanged += Repayment_Full_Data_CollectionChanged;

                        foreach (GetIOUOutstandingByAgentResult item
                                    in new ObservableCollection<GetIOUOutstandingByAgentResult>
                                    (_u.wLst.Where(q => q.wRateType == wRateType && q.wDbType == "IOU" && q.wIOUType == "IOU").Except(_tempUsingLst).OrderByDescending(o => o.wCurDateTime))) {

                            temp_OtherIOULst.Add(item);
                        }

                        OtherIOULst = temp_OtherIOULst;


                    }



                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } finally {
                //IsBusy4 = false;
            }

        }

        //OP#40521, [黑名單] 黑名單優化 2021-02-03
        private async void LoadBlackListInfoByMatchKey(int pCompNo, BlackListCheckModel[] pChecklist, bool pIsCheckCust = true) {

            string _hitBlackListTitle = pIsCheckCust ? Lang.txtCusHitBalckLst : Lang.txtAuthHitBlackLst;
            try {
                //var _rp = await __repository.GetBlackListInfoByMatchKeyV2(new GetBlackListInfoByMatchKeyV2Rt { pCompNo = pCompNo, pCheckLst = pChecklist });

                var _rp = await _repository.GetBlackListInfoByMatchKeyV2(new GetBlackListInfoByMatchKeyV2Rt { pCompNo = pCompNo, pCheckLst = pChecklist });


                if (_rp.msg == "OK") {
                    List<BlackListItem> _BlackListItem = new List<BlackListItem>();
                    if (_rp.wLst != null && _rp.wLst.Count() > 0) {
                        string _blackCName = Lang.txtAgentBlackCName;
                        foreach (var item in _rp.wLst) {
                            string _blackBirthDate = "";
                            if (item.BirthDate != null) {
                                _blackBirthDate = ((DateTime)item.BirthDate).ToString(ConstantString.STR_DATE);
                            }

                            string _blackListType = "";
                            _blackListType = string.IsNullOrWhiteSpace(item.BlackListType) ? "" : RollsMary.Share.Global.OptionLst.LogBlackListTypeOptLst.Options.Where(w => w.Key == item.BlackListType).FirstOrDefault()?.Title;
                            byte[] pbyte = null;
                            if (item.PhotoData != null) {
                                //pbyte = item.PhotoData.ToArray();
                                pbyte = item.PhotoData.Bytes;

                            }
                            _BlackListItem.Add(new BlackListItem() {
                                BlackListName = item.BlackListName,
                                BlackListType = _blackListType,
                                BlackListCompName = item.BlackListCompName,
                                IDNo = item.IDNo,
                                IDTypeName = item.IDTypeName,
                                BirthDate = item.BirthDate,
                                IsMatchBirthDate = item.IsMatchBirthDate,
                                IsMatchIDNo = item.IsMatchIDNo,
                                IsMatchName = item.IsMatchName,
                                Remark = item.Remark,
                                RemarkTitle = (!string.IsNullOrWhiteSpace(item.CheckName) ? string.Format(_hitBlackListTitle, item.CheckName, _blackListType) : ""),
                                IsDisplayRemarkTitle = !string.IsNullOrWhiteSpace(item.CheckName),
                                //Photo = _image,
                                PhotoByte = pbyte,
                                PhotoGuid = item.PhotoUUID
                            }); ;
                        }

                        Messenger.Default.Send(new BlackLstMessage {
                            Title = Lang.txtBalckLst,
                            BlackList = _BlackListItem
                        });
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }
            } catch  (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + e.Message);
            }
          
        }

        private async void LoadRollingCentreInOut(string pBatchGuid, string pTranNo) {

            try {
                GetRollingCentreInOutRp _u = await _repository.GetRollingCentreInOutAsync(new GetRollingCentreInOutRt() { pBatchGuid = pBatchGuid, pTranNo = pTranNo });

                if (_u.wRecordCount > 0) {
                    wTips = _u.wLst.Where(q => q.wInOutType == "TIPS").Sum(s => s.wAmount);
                    wCashOut = _u.wLst.Where(q => q.wInOutType == "CASH").Sum(s => s.wAmount);
                } else {
                    wTips = 0;
                    wCashOut = 0;
                }

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, ex.Message);
            }
        }

        private async void LoadRollingCentrePreCheckOut(string pBatchGuid, string pTranNo) {

            try {
                GetRollingCentrePreCheckOutRp _u = await _repository.GetRollingCentrePreCheckOutAsync(new GetRollingCentrePreCheckOutRt() { pBatchGuid = pBatchGuid, pTranNo = pTranNo });

                if (_u.wRecordCount > 0) {
                    wPreTableCheckOutAmt = _u.wLst.Select(s => s.wAmount).FirstOrDefault();

                    //if (_u.wLst.Select(s => s.wPitCustCount).FirstOrDefault() > 0) {
                    //    ShowMessage(DialogType.Warning, Lang.txtPitnotcheckout);
                    //}
                }

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, ex.Message);
            }
        }


        private void Repayment_Full_Data_CollectionChanged(object sender, System.Collections.Specialized.NotifyCollectionChangedEventArgs e) {
            if (e.Action == System.Collections.Specialized.NotifyCollectionChangedAction.Remove) {
                foreach (GetIOUOutstandingByAgentResult item in e.OldItems) {
                    //Removed items
                    item.PropertyChanged -= Repayment_Full_Data_item_PropertyChanged;
                }
            } else if (e.Action == System.Collections.Specialized.NotifyCollectionChangedAction.Add) {
                foreach (GetIOUOutstandingByAgentResult item in e.NewItems) {
                    //Added items
                    item.PropertyChanged += Repayment_Full_Data_item_PropertyChanged;
                }
            }
        }

        private void Repayment_Full_Data_item_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {



            if (e.PropertyName == "wInputIOURtnAmt") {
                GetIOUOutstandingByAgentResult _data = (GetIOUOutstandingByAgentResult)sender;

                if (_data.wInputIOURtnAmt > _data.wOutstanding) {
                    _data.wInputIOURtnAmt = _data.wOutstanding;
                } else {

                    wReturnMAmt = (IOULst_Using.Select(x => x.wInputIOURtnAmt).Sum() ?? 0) + (OtherIOULst.Select(x => x.wInputIOURtnAmt).Sum() ?? 0);
                }




            }
            if (e.PropertyName == "wInputPenaltyRtnAmt") {

                GetIOUOutstandingByAgentResult _data = (GetIOUOutstandingByAgentResult)sender;

                if (_data.wInputPenaltyRtnAmt > _data.wPenaltyAmt) {
                    _data.wInputPenaltyRtnAmt = _data.wPenaltyAmt;
                } else {

                    wPenaltyAmt = (IOULst_Using.Select(x => x.wInputPenaltyRtnAmt).Sum() ?? 0) + (OtherIOULst.Select(x => x.wInputPenaltyRtnAmt).Sum() ?? 0);
                }


            }
        }


        private void SetTableCheckOutAmt() {
            wTableCheckOutAmt = 0;
            wTableCheckOutAmt = (wCheckOutCashAmt ?? 0) + (wCheckOutChipAmt ?? 0) + (wCheckOutPokerChipAmt ?? 0) + GetRollingCenterLst_CHIPI.Select(x => x.wICRAmount).Sum();
        }

        private string GetRtnType() {

            switch (wExchangeType) {
                case "R_CHECKOUT":
                    return IsExchangeBackCurrCode ? "RTN_R_ALL" : "RTN_R_LOCATION";
                case "CHECKOUT":
                    return IsExchangeBackCurrCode ? "RTN_ALL" : "RTN_LOCATION";
                case "RTNIOU":
                    return "RTN_IOU";
                case "RTNCHIP":
                    return IsExchangeBackCurrCode ? "RTN_C_ALL" : "RTN_C_LOCATION";
                default:
                    return "";
            }

        }

        private decimal GetTableCheckOutAmt() {
            switch (wExchangeType) {
                case "R_CHECKOUT":
                case "CHECKOUT":
                    return wTableCheckOutAmt ?? 0;
                case "RTNIOU":
                    decimal? _rtniou = 0;
                    _rtniou = IOULst_Using.Sum(s => s.wInputIOURtnAmt + s.wInputPenaltyRtnAmt);
                    _rtniou = _rtniou + OtherIOULst.Sum(s => s.wInputIOURtnAmt + s.wInputPenaltyRtnAmt);
                    return _rtniou ?? 0;
                case "RTNCHIP":
                    return (wCheckOutCashAmt ?? 0) + (wCheckOutChipAmt ?? 0) + (wCheckOutPokerChipAmt ?? 0);
                default:
                    return 0;
            }
        }
         
        

        #endregion




    }

}
