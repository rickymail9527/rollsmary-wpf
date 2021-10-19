using RollsMary.Base.Model;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper.Converters;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using RollsMary.Store.Service;
using RollsMary.Store.StoreService;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;

namespace RollsMary.Store.ViewModel {

    public class ChipTranDiscountChipExchangeViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {

            base.Cleanup();

            if (UcAmountVM_FM != null) {
                UcAmountVM_FM.PropertyChanged -= __UcAmountVM_FM_PropertyChanged;
                UcAmountVM_FM.Cleanup();
            }


            if (UcAmountVM_TO != null) {
                UcAmountVM_TO.PropertyChanged -= __UcAmountVM_TO_PropertyChanged;
                UcAmountVM_TO.Cleanup();
            }



            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<ChipTranDiscountChipExchangeViewModel>(TypeKey);
        }

        private StoreRepository __repository = new StoreRepository();
        private bool AmountLock = false; // Lock for Amount update.
        private bool AgentChipsByCage_Full_Data_AmountLock = false; // Lock for Amount update.

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.CHIPTRAN_DISCOUNTCHIP_EXCHANGE;

            TitleName = Lang.typeCHIPTRAN_DISCOUNTCHIP_EXCHANGE_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            GenTransferGuid("DTC");
   

            if (ParamIn != null) {
                if (!string.IsNullOrEmpty(((ModelBase)ParamIn).bAgentCodeIn)) {
                    UcAgentVM.wAgentCodeIn = ((ModelBase)ParamIn).bAgentCodeIn;

                    UcCustomerVM.wAgentCodeIn = UcAgentVM.wAgentCodeIn;
                }

                DiscountChipServiceType = "BUY";
            }

            base.Preload();
        }

        #region Command

        public override bool Before_SaveCommand() {
            return Before_Save() && base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            Save();
            base.Run_SaveCommand();
        }

        #endregion

        #region UserControl

        private UcAgentViewModel __UcAgentVM;
        public UcAgentViewModel UcAgentVM {
            get {
                if (__UcAgentVM == null) {
                    __UcAgentVM = new UcAgentViewModel(this.FunctionCd) { VisAgentCodeText = Visibility.Collapsed, wIsEnabled = false };
                }
                return __UcAgentVM;
            }
        }

        private UcCustomerViewModel __ucCustomerVM;
        public UcCustomerViewModel UcCustomerVM {
            get {
                if (__ucCustomerVM == null) {
                    __ucCustomerVM = new UcCustomerViewModel() { ShowUpload = false, IsPopImage = false, IsDisplayImageRight = false };
                    __ucCustomerVM.PropertyChanged += __ucCustomerVM_PropertyChanged;
                }
                return __ucCustomerVM;
            }
        }

        private void __ucCustomerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "CustomerData":
                    if (UcCustomerVM.CustomerData != null) {
                        wCustIDNo = UcCustomerVM.CustomerData.wIDNo;
                    }
                    break;

            }
        }

        private UcAmountViewModel __UcAmountVM_FM;
        public UcAmountViewModel UcAmountVM_FM {
            get {
                if (__UcAmountVM_FM == null) {
                    __UcAmountVM_FM = new UcAmountViewModel() { IsCNameWithCurrCode = true };
                    __UcAmountVM_FM.PropertyChanged += __UcAmountVM_FM_PropertyChanged;
                }
                return __UcAmountVM_FM;
            }
        }
        private void __UcAmountVM_FM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wCurrCode":
                    if (!string.IsNullOrEmpty(UcAgentVM.wAgentCodeIn)) {

                        RaisePropertyChanged("txtExchange");
                        RaisePropertyChanged("Vis_DiffCurr");
                        Reset_ExchangeRate();

                        Load_AgentChipsByCage();

                        SetAmount("TO");

                        if (!AgentChipsByCage_Full_Data_AmountLock) {
                            foreach (var item in AgentChipsByCage_Full_Data.Where(q => q.wWithdrawAmt > 0)) {
                                item.wWithdrawAmt = 0;
                            }
                        }

                        Gen_Remark();
                    }
                    break;
                 case "wAmount":

                    SetAmount("TO");

                    if (!AgentChipsByCage_Full_Data_AmountLock) {
                        foreach (var item in AgentChipsByCage_Full_Data.Where(q => q.wWithdrawAmt > 0)) {
                            item.wWithdrawAmt = 0;
                        }
                    }

                    Gen_Remark();
                    break;

            }
        }

        private UcAmountViewModel __UcAmountVM_TO;
        public UcAmountViewModel UcAmountVM_TO {
            get {
                if (__UcAmountVM_TO == null) {
                    __UcAmountVM_TO = new UcAmountViewModel() { IsCNameWithCurrCode = true };
                    __UcAmountVM_TO.PropertyChanged += __UcAmountVM_TO_PropertyChanged;
                }
                return __UcAmountVM_TO;
            }
        }
        private void __UcAmountVM_TO_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wCurrCode":
                    if (!string.IsNullOrEmpty(UcAgentVM.wAgentCodeIn)) {

                        RaisePropertyChanged("txtExchange");
                        RaisePropertyChanged("Vis_DiffCurr");
                        Reset_ExchangeRate();


                        SetAmount("FROM");
               
                        if (!AgentChipsByCage_Full_Data_AmountLock) {
                            foreach (var item in AgentChipsByCage_Full_Data.Where(q => q.wWithdrawAmt > 0)) {
                                item.wWithdrawAmt = 0;
                            }
                        }


                        Gen_Remark();
                    }
                    break;
                case "wAmount":

                    SetAmount("FROM");

                    if (!AgentChipsByCage_Full_Data_AmountLock) {
                        foreach (var item in AgentChipsByCage_Full_Data.Where(q => q.wWithdrawAmt > 0)) {
                            item.wWithdrawAmt = 0;
                        }
                    }

                    Gen_Remark();
                    break;

            }
        }

        #endregion

        #region Binding
        //動作
        private string __DiscountChipServiceType = "BUY";
        public string DiscountChipServiceType {
            get { return __DiscountChipServiceType; }
            set {
                Set(() => DiscountChipServiceType, ref __DiscountChipServiceType, value);

                if (__DiscountChipServiceType == "BUY") {
                    wDiscountChipExchangeFxRate = decimal.Parse(SysInfo.mSysTable.Where(q => q.wItemCode == "DISCOUNT_CHIP_BUY_RATE").Select(s => s.wValue).FirstOrDefault());
                } else {
                    wDiscountChipExchangeFxRate = decimal.Parse(SysInfo.mSysTable.Where(q => q.wItemCode == "DISCOUNT_CHIP_SELL_RATE").Select(s => s.wValue).FirstOrDefault());
                }

                Load_AgentChipsByCage();

                UcAmountVM_FM.wAmount = 0;
                DiscountChipSourceType = "CHIPB";

                RaisePropertyChanged("IsShowChip");
                RaisePropertyChanged("IsShowDiscountChip");
                RaisePropertyChanged("IsShowWithdrawalChip");
                RaisePropertyChanged("IsShowWithdrawalChip_Dtl");

            }
        }

        public List<Option> DiscountChipServiceTypeLst {
            get {

                List<Option> _Rtn = Share.Global.OptionLst.Financial.DiscountChipServiceTypeLst.Options;

                return _Rtn;
            }
        }

        //資金流
        private string __DiscountChipSourceType = "CHIPB";
        public string DiscountChipSourceType {
            get { return __DiscountChipSourceType; }
            set {
                Set(() => DiscountChipSourceType, ref __DiscountChipSourceType, value);
                RaisePropertyChanged("IsShowWithdrawal");
                Gen_Remark();
            }
        }

        public List<Option> DiscountChipSourceTypeLst {
            get {

                List<Option> _Rtn = Share.Global.OptionLst.Financial.DiscountChipSourceTypeLst.Options;

                return _Rtn;
            }
        }


        //匯率
        private decimal? __wExchangeFxRate = 1;
        public decimal? wExchangeFxRate {
            get { return __wExchangeFxRate; }
            set {
                if (value <= 0) {
                    value = 1;
                }
                Set(() => wExchangeFxRate, ref __wExchangeFxRate, value);

                SetAmount("TO");
            }
        }

        //兌換率
        private decimal? __wDiscountChipExchangeFxRate = 1;
        public decimal? wDiscountChipExchangeFxRate {
            get { return __wDiscountChipExchangeFxRate; }
            set {
                Set(() => wDiscountChipExchangeFxRate, ref __wDiscountChipExchangeFxRate, value);
                SetAmount("TO");
            }
        }

        private string __wCustIDNo;
        public string wCustIDNo {
            get { return __wCustIDNo; }
            set { Set(() => wCustIDNo, ref __wCustIDNo, value); }
        }


        private string __wRemark = "";
        public string wRemark { get { return __wRemark; } set { Set(() => wRemark, ref __wRemark, value); } }

        private string __wSysRemark = "";
        public string wSysRemark { get { return __wSysRemark; } set { Set(() => wSysRemark, ref __wSysRemark, value); } }


        private ObservableCollection<GetAgentChipsByCageResult> __AgentChipsByCage_Full_Data;
        public ObservableCollection<GetAgentChipsByCageResult> AgentChipsByCage_Full_Data {
            get { return __AgentChipsByCage_Full_Data; }
            set {
                Set(() => AgentChipsByCage_Full_Data, ref __AgentChipsByCage_Full_Data, value);
            }
        }

        private ObservableCollection<GetAgentChipsByCageResult> __AgentChipsByCage_Data;
        public ObservableCollection<GetAgentChipsByCageResult> AgentChipsByCage_Data {
            get { return __AgentChipsByCage_Data; }
            set {
                Set(() => AgentChipsByCage_Data, ref __AgentChipsByCage_Data, value);
            }
        }

        private GetAgentChipsByCageResult __AgentChipsByCage_Data_Item;
        public GetAgentChipsByCageResult AgentChipsByCage_Data_Item {
            get { return __AgentChipsByCage_Data_Item; }
            set { Set(() => AgentChipsByCage_Data_Item, ref __AgentChipsByCage_Data_Item, value); }
        }


        private bool __IsBusy;
        public bool IsBusy { get { return __IsBusy; } set { Set(() => IsBusy, ref __IsBusy, value); } }

        public string txtExchange {
            get {
                return string.Concat(Lang.txtFr, " ", UcAmountVM_FM.wCurrCodeCName, " ", Lang.wExchangeTo, " ", UcAmountVM_TO.wCurrCodeCName, " ", Lang.wFromFxRate);
            }
        }

        public bool Vis_DiffCurr {
            get {
                return UcAmountVM_FM.wCurrCode != UcAmountVM_TO.wCurrCode;
            }
        }

        private bool __IsAutoAdjust = true;
        public bool IsAutoAdjust {
            get {

                return __IsAutoAdjust;
            }
            set {
                Set(() => IsAutoAdjust, ref __IsAutoAdjust, value);

                RaisePropertyChanged("IsShowWithdrawalChip");
                RaisePropertyChanged("IsShowWithdrawalChip_Dtl");
            }
        }

        public bool IsShowWithdrawal {
            get {
                bool _rtn = (DiscountChipSourceType == "CHIPB") || (DiscountChipServiceType == "SELL");
                return _rtn;
            }

        }

        public bool IsShowWithdrawalChip {
            get {
                bool _rtn = (DiscountChipServiceType == "BUY" && __IsAutoAdjust) || (DiscountChipServiceType == "SELL");  
                return _rtn;
            }

        }

        public bool IsShowWithdrawalChip_Dtl {
            get {
                bool _rtn = DiscountChipServiceType == "BUY";

                if (IsShowWithdrawalChip) {
                    _rtn = false;
                }
                
                if (AgentChipsByCage_Data != null) {
                    foreach (var item in AgentChipsByCage_Data.Where(q => q.VisDtl == true && _rtn == false)) {
                        item.VisDtl = false;
                    }
                }
                return _rtn;
            }
        }

        public bool IsShowChip {
            get {
                bool _rtn = DiscountChipServiceType == "BUY";
                return _rtn;
            }
        }
        public bool IsShowDiscountChip {
            get {
                bool _rtn = DiscountChipServiceType == "SELL" ;
                return _rtn;
            }
        }

        public decimal wTotalWithDraw {
            get {
                if (AgentChipsByCage_Full_Data == null) {
                    return 0;
                } else {
                    return AgentChipsByCage_Full_Data.Where(q => q.wWithdrawAmt > 0).Sum(q => q.wWithdrawAmt) ?? 0;
                }
            }
        }

        #endregion

        #region Function
        private void Reset_ExchangeRate() {
            AmountLock = true;
            wExchangeFxRate = SysInfo.CurrencyList_All.Where(q => q.wCurrCode == UcAmountVM_FM.wCurrCode && q.wToCurrCode == UcAmountVM_TO.wCurrCode).Select(s => s.wFxRate).FirstOrDefault();
            AmountLock = false;
        }

        private void Gen_Remark() {
            string _Remark_Fm = "";
            string _Remark_To = "";

            //現金買入
            if (!(DiscountChipServiceType == "BUY" && DiscountChipSourceType == "CASH")) {
                _Remark_Fm = string.Concat("[", Lang.global_btnWithdraw, " ", UcAgentVM.wAgentCode_DisPlay, " ", UcAgentVM.wAgentCName, " ", Lang.global_txtAmount10k, " ", Convert_10K(UcAmountVM_FM.wAmount_Ttl), " ", UcAmountVM_FM.wCurrCodeCName, (DiscountChipServiceType == "SELL" ? " " + Lang.txtDiscountChip : ""), "]");
            }
            
            _Remark_To = string.Concat("[", Lang.typeChipTran_CS, " ", UcAgentVM.wAgentCode_DisPlay, " ", UcAgentVM.wAgentCName, " ", Lang.global_txtAmount10k, " ", Convert_10K(UcAmountVM_TO.wAmount_Ttl), " ", UcAmountVM_TO.wCurrCodeCName, (DiscountChipServiceType == "BUY" ? " " + Lang.txtDiscountChip : ""), "]");


            wSysRemark = string.Concat(_Remark_Fm, string.IsNullOrEmpty(_Remark_Fm) ? "" : "\r\n", _Remark_To);

            string _exchangeRateRemark = string.Empty;

            if (!string.IsNullOrEmpty(UcAmountVM_FM.wCurrCode) &&
                !string.IsNullOrEmpty(UcAmountVM_TO.wCurrCode) &&
                UcAmountVM_FM.wCurrCode != UcAmountVM_TO.wCurrCode) {
                _exchangeRateRemark = string.Concat("(", UcAmountVM_FM.wCurrCodeCName.First(), Lang.txtExchangeSimple, UcAmountVM_TO.wCurrCodeCName.First(), "@", wExchangeFxRate.ToString(), ")");
            }


            if (!string.IsNullOrEmpty(_exchangeRateRemark)) {
                wSysRemark = string.Concat(wSysRemark, _exchangeRateRemark);
            }
        }

        private string Convert_10K(decimal? pvalue) {
            return ((decimal)new Amount10kConvertor().Convert(pvalue ?? 0, null, null, null)).ToString(Share.Global.Constants.ConstantString.STR_AMT_FORMAT);
        }

        private void SetAmount(string pFm_To) {
            if (!AmountLock) {
                AmountLock = true;

                if (DiscountChipServiceType == "BUY") {
                    if (pFm_To == "FROM") {
                        UcAmountVM_FM.wAmount = Math.Round((UcAmountVM_TO.wAmount / (wExchangeFxRate ?? 1)) * (wDiscountChipExchangeFxRate ?? 1));
                    }

                    if (pFm_To == "TO") {
                        UcAmountVM_TO.wAmount = Math.Round(UcAmountVM_FM.wAmount * (wExchangeFxRate ?? 1) / (wDiscountChipExchangeFxRate ?? 1));
                    }
                } else {
                    if (pFm_To == "FROM") {
                        UcAmountVM_FM.wAmount = Math.Round((UcAmountVM_TO.wAmount / (wDiscountChipExchangeFxRate ?? 1)) / (wExchangeFxRate ?? 1));
                    }

                    if (pFm_To == "TO") {
                        UcAmountVM_TO.wAmount = Math.Round(UcAmountVM_FM.wAmount * (wExchangeFxRate ?? 1) * (wDiscountChipExchangeFxRate ?? 1));
                    }
                }


                AmountLock = false;
            }
        }
        

        //Chip By Cage--------------------------------------------------------------------------------------------------------------------------------------------

        private async void Load_AgentChipsByCage() {
            try {
                IsBusy = true;
                GetAgentChipsByCageRp _u = await __repository.GetAgentChipsByCageAsync(new GetAgentChipsByCageRt() {
                    pAgentCodeIn = UcAgentVM.wAgentCodeIn,
                    pCurrCode = UcAmountVM_FM.wCurrCode,
                    pLocationGrp = LoginInfo.wCompLocationGrp,
                    puserRid = LoginInfo.wUserRid
                });
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        if (AgentChipsByCage_Full_Data != null) {
                            AgentChipsByCage_Full_Data.CollectionChanged -= AgentChipsByCage_Full_Data_CollectionChanged;
                        }

                        AgentChipsByCage_Full_Data = new ObservableCollection<GetAgentChipsByCageResult>();
                        AgentChipsByCage_Full_Data.CollectionChanged += AgentChipsByCage_Full_Data_CollectionChanged;

                        foreach (GetAgentChipsByCageResult item in new ObservableCollection<GetAgentChipsByCageResult>(_u.wLst)) {
                            AgentChipsByCage_Full_Data.Add(item);
                        }

                        if (DiscountChipServiceType == "BUY") {
                            AgentChipsByCage_Data = new ObservableCollection<GetAgentChipsByCageResult>(AgentChipsByCage_Full_Data.Where(q => q.wWithdrawAmt_Can_Exchange_DiscountChip != 0).ToList());
                        } else {
                            AgentChipsByCage_Data = new ObservableCollection<GetAgentChipsByCageResult>(AgentChipsByCage_Full_Data.Where(q => q.wChip_Discount != 0).ToList());
                        }
                        

                    } else {
                        if (AgentChipsByCage_Full_Data != null) {
                            AgentChipsByCage_Full_Data.CollectionChanged -= AgentChipsByCage_Full_Data_CollectionChanged;
                        }

                        AgentChipsByCage_Full_Data = null;
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } finally {
                IsBusy = false;
            }
        }

        private void AgentChipsByCage_Full_Data_CollectionChanged(object sender, System.Collections.Specialized.NotifyCollectionChangedEventArgs e) {
            if (e.Action == System.Collections.Specialized.NotifyCollectionChangedAction.Remove) {
                foreach (GetAgentChipsByCageResult item in e.OldItems) {
                    //Removed items
                    item.PropertyChanged -= AgentChipsByCage_Full_Data_item_PropertyChanged;
                }
            } else if (e.Action == System.Collections.Specialized.NotifyCollectionChangedAction.Add) {
                foreach (GetAgentChipsByCageResult item in e.NewItems) {
                    //Added items
                    item.PropertyChanged += AgentChipsByCage_Full_Data_item_PropertyChanged;
                }
            }
        }

        private void AgentChipsByCage_Full_Data_item_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {

            GetAgentChipsByCageResult _data = (GetAgentChipsByCageResult)sender;

            if (e.PropertyName == "wWithdrawAmt") {
                if (_data.wWithdrawAmt > _data.wWithdrawAmt_Can_Exchange_DiscountChip) {
                    _data.wWithdrawAmt = _data.wWithdrawAmt_Can_Exchange_DiscountChip;
                }
                RaisePropertyChanged("wTotalWithDraw");

                if (!AmountLock) {
                    AgentChipsByCage_Full_Data_AmountLock = true;
                    UcAmountVM_FM.wAmount = wTotalWithDraw;
                    AgentChipsByCage_Full_Data_AmountLock = false;
                }
            }

            if (new string[] { "wWithdrawAmt_Store", "wWithdrawAmt_Store_CC", "wWithdrawAmt_Store_CH", "wWithdrawAmt_Win_R", "wWithdrawAmt_Win_C", "wWithdrawAmt_Win"
                , "wWithdrawAmt_Store_New", "wWithdrawAmt_Store_CC_New", "wWithdrawAmt_Store_CH_New", "wWithdrawAmt_Win_R_New", "wWithdrawAmt_Win_C_New", "wWithdrawAmt_Win_New" }.Contains(e.PropertyName)) {

               
                if (_data.wWithdrawAmt_Store > _data.wBAmount_S_Cash) {
                    _data.wWithdrawAmt_Store = _data.wBAmount_S_Cash;
                }
                if (_data.wWithdrawAmt_Store_CC > _data.wBAmount_S_CashChip) {
                    _data.wWithdrawAmt_Store_CC = _data.wBAmount_S_CashChip;
                }
                if (_data.wWithdrawAmt_Store_CH > _data.wBAmount_S_Cheque) {
                    _data.wWithdrawAmt_Store_CH = _data.wBAmount_S_Cheque;
                }
                if (_data.wWithdrawAmt_Win_R > _data.wBAmount_W_Remittance) {
                    _data.wWithdrawAmt_Win_R = _data.wBAmount_W_Remittance;
                }
                if (_data.wWithdrawAmt_Win_C > _data.wBAmount_W_Comm) {
                    _data.wWithdrawAmt_Win_C = _data.wBAmount_W_Comm;
                }
                if (_data.wWithdrawAmt_Win > _data.wBAmount_W_Win) {
                    _data.wWithdrawAmt_Win = _data.wBAmount_W_Win;
                }

                if (_data.wWithdrawAmt_Store_New > _data.wBAmount_S_Cash_New) {
                    _data.wWithdrawAmt_Store_New = _data.wBAmount_S_Cash_New;
                }
                if (_data.wWithdrawAmt_Store_CC_New > _data.wBAmount_S_CashChip_New) {
                    _data.wWithdrawAmt_Store_CC_New = _data.wBAmount_S_CashChip_New;
                }
                if (_data.wWithdrawAmt_Store_CH_New > _data.wBAmount_S_Cheque_New) {
                    _data.wWithdrawAmt_Store_CH_New = _data.wBAmount_S_Cheque_New;
                }
                if (_data.wWithdrawAmt_Win_R_New > _data.wBAmount_W_Remittance_New) {
                    _data.wWithdrawAmt_Win_R_New = _data.wBAmount_W_Remittance_New;
                }
                if (_data.wWithdrawAmt_Win_C_New > _data.wBAmount_W_Comm_New) {
                    _data.wWithdrawAmt_Win_C_New = _data.wBAmount_W_Comm_New;
                }
                if (_data.wWithdrawAmt_Win_New > _data.wBAmount_W_Win_New) {
                    _data.wWithdrawAmt_Win_New = _data.wBAmount_W_Win_New;
                }
                

                _data.wWithdrawAmt = _data.wWithdrawAmt_Store + _data.wWithdrawAmt_Store_CC + _data.wWithdrawAmt_Store_CH + _data.wWithdrawAmt_Win_R + _data.wWithdrawAmt_Win_C + _data.wWithdrawAmt_Win
                    + _data.wWithdrawAmt_Store_New + _data.wWithdrawAmt_Store_CC_New + _data.wWithdrawAmt_Store_CH_New + _data.wWithdrawAmt_Win_R_New + _data.wWithdrawAmt_Win_C_New + _data.wWithdrawAmt_Win_New;
            }

        }

        //--------------------------------------------------------------------------------------------------------------------------------------------


        private bool Before_Save() {
            /*
             Check List
             */

            //* 99. 沒有存款人 - 自動填上AGENT
            if (string.IsNullOrEmpty(UcCustomerVM.wCustCName)) {
                UcCustomerVM.wCustCName = UcAgentVM.wAgentCName;
            }

            //Check 存卡提款額
            if ((wTotalWithDraw > 0 && wTotalWithDraw != Math.Round(UcAmountVM_FM.wAmount)) || (UcAmountVM_FM.wAmount <= 0)) {
                ShowMessage(DialogType.Caution, string.Concat(Lang.global_msgInputAmountError, "-", Lang.ChipTranTypeB));
                return false;
            }

            return true;
        }

        private void Save() {
            __PageAgentCodeIn = UcAgentVM.wAgentCodeIn;

            string AgentCodeIn_DiscountChip = SysInfo.mSysTable.Where(q => q.wItemCode == "DISCOUNT_CHIP_AGENTCODEIN").Select(s => s.wValue).FirstOrDefault();

            TransferCentreModel pTCM = new Base.Model.TransferCentreModel();
            pTCM.pGUID = TransferGuid;

            TransferModel pTM = new TransferModel();
            pTM.wAgentCodeIn = UcAgentVM.wAgentCodeIn;
            pTM.wCustomerRid = UcCustomerVM.wCustomerRID;
            pTM.wDepositor = UcCustomerVM.wCustCName;
            pTM.wIDNo = wCustIDNo;
            pTM.wFuncCd = FunctionCd;
            pTM.TransferDtl = new System.Collections.Generic.List<TransferModelDtl>();
            pTM.wSearchOverSea = 'N';
            pTM.wRemark = wRemark;
            pTM.wSMSRemark = wSysRemark;
            pTM.wRateBase = 'D';
            pTM.pSendSMS = true;
            pTM.wWithStore = 'Y';


            /**
             * 買入 
             * --同貨幣
             *      --現金
             *      存入AGENT > 提取AGENT > 存入交易碼卡 > 提取交易碼 > 存入AGENT
             *      --存卡
             *      提取AGENT > 存入交易碼卡 > 提取交易碼 > 存入AGENT
             * --不同貨幣
             *      --現金
             *      存入AGENT > 提取AGENT <RATE> 存入AGENT >  提取AGENT > 存入交易碼卡 > 提取交易碼 > 存入AGENT
             *      --存卡
             *      提取AGENT <RATE> 存入AGENT > 提取AGENT > 存入交易碼卡 > 提取交易碼 > 存入AGENT
             *      
             * 賣出 
             * --同貨幣
             *      提取AGENT交易碼 > 存入交易碼卡 > 提取交易碼卡 > 存入AGENT
             * --不同貨幣             *      
             *      提取AGENT交易碼 > 存入交易碼卡 > 提取交易碼卡 > 存入AGENT > 提取AGENT <RATE> 存入AGENT   
             * **/

            int _tmpTran = 1;
            int _tmpDtlID = 1;

            //買入 
            if (DiscountChipServiceType == "BUY") {
                pTM.wIsBuyDiscountChip = 'Y';

                //如果現金要先存入AGENT
                if (DiscountChipSourceType == "CASH") {
                    //FM
                    pTM.TransferDtl.Add(new TransferModelDtl() {
                        TranID = _tmpTran,
                        DtlID = _tmpDtlID,
                        wTranSeq = _tmpDtlID,
                        wTransferTranType = TransferTranType.FROM,
                        wTransferType = TransferType.CASH,
                        RowID = 0,
                        wAgentCodeIn = UcAgentVM.wAgentCodeIn,
                        wType = "CASH",
                        wCompNo = LoginInfo.wCompNo,
                        wCageCodeIn = LoginInfo.wCageCodeIn,
                        wCounter = LoginInfo.wCounter,
                        wAmount = UcAmountVM_FM.wAmount,
                        wCurrCode = UcAmountVM_FM.wCurrCode,
                        wFxRate = 1,
                        wFxRateToHKD = SysInfo.CurrencyList.Where(q => q.wCurrCode == UcAmountVM_FM.wCurrCode & q.wToCurrCode == "HKD").Select(s => s.wFxRate).FirstOrDefault() ?? 1,
                        wRefNo = "",
                        wRemark = wRemark,
                        wSysRemark = wSysRemark,
                        ChipDtl = new ChipTranDtl() { DtlID = _tmpDtlID }
                    });

                    _tmpDtlID++;

                    //To
                    pTM.TransferDtl.Add(new TransferModelDtl() {
                        TranID = _tmpTran,
                        DtlID = _tmpDtlID,
                        wTranSeq = _tmpDtlID,
                        wTransferTranType = TransferTranType.TO,
                        wTransferType = TransferType.CHIP,
                        RowID = 0,
                        wAgentCodeIn = UcAgentVM.wAgentCodeIn,
                        wType = "B",
                        wCompNo = LoginInfo.wCompNo,
                        wCageCodeIn = LoginInfo.wCageCodeIn,
                        wCounter = LoginInfo.wCounter,
                        wAmount = UcAmountVM_FM.wAmount,
                        wCurrCode = UcAmountVM_FM.wCurrCode,
                        wFxRate = 1,
                        wFxRateToHKD = SysInfo.CurrencyList.Where(q => q.wCurrCode == UcAmountVM_FM.wCurrCode & q.wToCurrCode == "HKD").Select(s => s.wFxRate).FirstOrDefault() ?? 1,
                        wRefNo = "",
                        wRemark = wRemark,
                        wSysRemark = wSysRemark,
                        ChipDtl = new ChipTranDtl() { DtlID = _tmpDtlID, wStoreType = "STORE_C_N" }
                    });

                    _tmpDtlID++;
                    _tmpTran++;
                }

                //提取AGENT
                //1. 指定場館/類型
                //2. 現金 = 勾現場新現金
                //3. 直接提卡
                if (DiscountChipSourceType != "CASH" && wTotalWithDraw > 0) {
                    foreach (GetAgentChipsByCageResult item in AgentChipsByCage_Full_Data.Where(q => q.wWithdrawAmt > 0)) {
                        if (IsAutoAdjust) {
                            pTM.TransferDtl.Add(new TransferModelDtl() {
                                TranID = _tmpTran,
                                DtlID = _tmpDtlID,
                                wTranSeq = _tmpDtlID,
                                wTransferTranType = TransferTranType.FROM,
                                wTransferType = TransferType.CHIP,
                                RowID = 0,
                                wAgentCodeIn = UcAgentVM.wAgentCodeIn,
                                wType = "B",
                                wCompNo = item.wCompNo,
                                wCageCodeIn = item.wCageCodeIn,
                                wCounter = item.wCounter,
                                wAmount = item.wWithdrawAmt ?? 0,
                                wCurrCode = UcAmountVM_FM.wCurrCode,
                                wFxRate = wExchangeFxRate ?? 1,
                                wFxRateToHKD = SysInfo.CurrencyList.Where(q => q.wCurrCode == UcAmountVM_FM.wCurrCode & q.wToCurrCode == "HKD").Select(s => s.wFxRate).FirstOrDefault() ?? 1,
                                wRefNo = "",
                                wRemark = wRemark,
                                wSysRemark = wSysRemark,
                                ChipDtl = new ChipTranDtl() { DtlID = _tmpDtlID, wStoreType = "" }
                            });

                            _tmpDtlID++;

                        } else {

                            string[] _StoreTypeCol = new string[] { "wWithdrawAmt_Store", "wWithdrawAmt_Store_CC", "wWithdrawAmt_Store_CH", "wWithdrawAmt_Win_R", "wWithdrawAmt_Win_C", "wWithdrawAmt_Win"
                                                , "wWithdrawAmt_Store_New", "wWithdrawAmt_Store_CC_New", "wWithdrawAmt_Store_CH_New", "wWithdrawAmt_Win_R_New", "wWithdrawAmt_Win_C_New", "wWithdrawAmt_Win_New" };
                            string[] _StoreTypeList = new string[] { "STORE_C", "STORE_CC", "STORE_CH", "WIN_R", "WIN_C", "WIN"
                                                , "STORE_C_N", "STORE_CC_N", "STORE_CH_N", "WIN_R_N", "WIN_C_N", "WIN_N" };

                            for (int i = 0; i < 12; i++) {

                                if (decimal.Parse(item.GetType().GetProperty(_StoreTypeCol[i]).GetValue(item).ToString()) > 0) {
                                    pTM.TransferDtl.Add(new TransferModelDtl() {
                                        TranID = _tmpTran,
                                        DtlID = _tmpDtlID,
                                        wTranSeq = _tmpDtlID,
                                        wTransferTranType = TransferTranType.FROM,
                                        wTransferType = TransferType.CHIP,
                                        RowID = 0,
                                        wAgentCodeIn = UcAgentVM.wAgentCodeIn,
                                        wType = "B",
                                        wCompNo = item.wCompNo,
                                        wCageCodeIn = item.wCageCodeIn,
                                        wCounter = item.wCounter,
                                        wAmount = decimal.Parse(item.GetType().GetProperty(_StoreTypeCol[i]).GetValue(item).ToString()),
                                        wCurrCode = UcAmountVM_FM.wCurrCode,
                                        wFxRate = wExchangeFxRate ?? 1,
                                        wFxRateToHKD = SysInfo.CurrencyList.Where(q => q.wCurrCode == UcAmountVM_FM.wCurrCode & q.wToCurrCode == "HKD").Select(s => s.wFxRate).FirstOrDefault() ?? 1,
                                        wRefNo = "",
                                        wRemark = wRemark,
                                        wSysRemark = wSysRemark,
                                        ChipDtl = new ChipTranDtl() { DtlID = _tmpDtlID, wStoreType = _StoreTypeList[i] }
                                    });

                                    _tmpDtlID++;
                                }
                            }

                        }


                    }
                } else if (DiscountChipSourceType == "CASH") {
                    pTM.TransferDtl.Add(new TransferModelDtl() {
                        TranID = _tmpTran,
                        DtlID = _tmpDtlID,
                        wTranSeq = _tmpDtlID,
                        wTransferTranType = TransferTranType.FROM,
                        wTransferType = TransferType.CHIP,
                        RowID = 0,
                        wAgentCodeIn = UcAgentVM.wAgentCodeIn,
                        wType = "B",
                        wCompNo = LoginInfo.wCompNo,
                        wCageCodeIn = LoginInfo.wCageCodeIn,
                        wCounter = LoginInfo.wCounter,
                        wAmount = UcAmountVM_FM.wAmount,
                        wCurrCode = UcAmountVM_FM.wCurrCode,
                        wFxRate = wExchangeFxRate ?? 1,
                        wFxRateToHKD = SysInfo.CurrencyList.Where(q => q.wCurrCode == UcAmountVM_FM.wCurrCode & q.wToCurrCode == "HKD").Select(s => s.wFxRate).FirstOrDefault() ?? 1,
                        wRefNo = "",
                        wRemark = wRemark,
                        wSysRemark = wSysRemark,
                        ChipDtl = new ChipTranDtl() { DtlID = _tmpDtlID, wStoreType = "STORE_C_N" }
                    });

                    _tmpDtlID++;
                } else {
                    pTM.TransferDtl.Add(new TransferModelDtl() {
                        TranID = _tmpTran,
                        DtlID = _tmpDtlID,
                        wTranSeq = _tmpDtlID,
                        wTransferTranType = TransferTranType.FROM,
                        wTransferType = TransferType.CHIP,
                        RowID = 0,
                        wAgentCodeIn = UcAgentVM.wAgentCodeIn,
                        wType = "B",
                        wCompNo = 0,
                        wCageCodeIn = "",
                        wCounter = "1",
                        wAmount = UcAmountVM_FM.wAmount,
                        wCurrCode = UcAmountVM_FM.wCurrCode,
                        wFxRate = wExchangeFxRate ?? 1,
                        wFxRateToHKD = SysInfo.CurrencyList.Where(q => q.wCurrCode == UcAmountVM_FM.wCurrCode & q.wToCurrCode == "HKD").Select(s => s.wFxRate).FirstOrDefault() ?? 1,
                        wRefNo = "",
                        wRemark = wRemark,
                        wSysRemark = wSysRemark,
                        ChipDtl = new ChipTranDtl() { DtlID = _tmpDtlID }
                    });

                    _tmpDtlID++;
                }

                //如果唔同貨幣...先存入AGENT...
                //之後再提取
                if (UcAmountVM_FM.wCurrCode != UcAmountVM_TO.wCurrCode) {
                    pTM.TransferDtl.Add(new TransferModelDtl() {
                        TranID = _tmpTran,
                        DtlID = _tmpDtlID,
                        wTranSeq = _tmpDtlID,
                        wTransferTranType = TransferTranType.TO,
                        wTransferType = TransferType.CHIP,
                        RowID = 0,
                        wAgentCodeIn = UcAgentVM.wAgentCodeIn,
                        wType = "B",
                        wCompNo = LoginInfo.wCompNo,
                        wCageCodeIn = LoginInfo.wCageCodeIn,
                        wCounter = LoginInfo.wCounter,
                        wAmount = Math.Round(UcAmountVM_FM.wAmount * (wExchangeFxRate ?? 1)),
                        wCurrCode = UcAmountVM_TO.wCurrCode,
                        wFxRate = 1,
                        wFxRateToHKD = SysInfo.CurrencyList.Where(q => q.wCurrCode == UcAmountVM_TO.wCurrCode & q.wToCurrCode == "HKD").Select(s => s.wFxRate).FirstOrDefault() ?? 1,
                        wRefNo = "",
                        wRemark = wRemark,
                        wSysRemark = wSysRemark,
                        ChipDtl = new ChipTranDtl() { DtlID = _tmpDtlID, wStoreType = "STORE_C_N" }
                    });

                    _tmpDtlID++;
                    _tmpTran++;

                    //自己轉自己, 需要加入CASH OUT
                    pTM.wSelfTransfer = 'Y';

                    pTM.TransferDtl.Add(new TransferModelDtl() {
                        TranID = _tmpTran,
                        DtlID = _tmpDtlID,
                        wTranSeq = _tmpDtlID,
                        wTransferTranType = TransferTranType.TO,
                        wTransferType = TransferType.CHIP,
                        RowID = 0,
                        wAgentCodeIn = UcAgentVM.wAgentCodeIn,
                        wType = "B",
                        wCompNo = LoginInfo.wCompNo,
                        wCageCodeIn = LoginInfo.wCageCodeIn,
                        wCounter = LoginInfo.wCounter,
                        wAmount = Math.Round(UcAmountVM_FM.wAmount * (wExchangeFxRate ?? 1)),
                        wCurrCode = UcAmountVM_TO.wCurrCode,
                        wFxRate = 1,
                        wFxRateToHKD = SysInfo.CurrencyList.Where(q => q.wCurrCode == UcAmountVM_TO.wCurrCode & q.wToCurrCode == "HKD").Select(s => s.wFxRate).FirstOrDefault() ?? 1,
                        wRefNo = "",
                        wRemark = wRemark,
                        wSysRemark = wSysRemark,
                        ChipDtl = new ChipTranDtl() { DtlID = _tmpDtlID, wStoreType = "STORE_C_N" }
                    });

                    _tmpDtlID++;
                    _tmpTran++;

                    pTM.TransferDtl.Add(new TransferModelDtl() {
                        TranID = _tmpTran,
                        DtlID = _tmpDtlID,
                        wTranSeq = _tmpDtlID,
                        wTransferTranType = TransferTranType.FROM,
                        wTransferType = TransferType.CHIP,
                        RowID = 0,
                        wAgentCodeIn = UcAgentVM.wAgentCodeIn,
                        wType = "B",
                        wCompNo = LoginInfo.wCompNo,
                        wCageCodeIn = LoginInfo.wCageCodeIn,
                        wCounter = LoginInfo.wCounter,
                        wAmount = Math.Round(UcAmountVM_FM.wAmount * (wExchangeFxRate ?? 1)),
                        wCurrCode = UcAmountVM_TO.wCurrCode,
                        wFxRate = 1,
                        wFxRateToHKD = SysInfo.CurrencyList.Where(q => q.wCurrCode == UcAmountVM_TO.wCurrCode & q.wToCurrCode == "HKD").Select(s => s.wFxRate).FirstOrDefault() ?? 1,
                        wRefNo = "",
                        wRemark = wRemark,
                        wSysRemark = wSysRemark,
                        ChipDtl = new ChipTranDtl() { DtlID = _tmpDtlID, wStoreType = "STORE_C_N" }
                    });

                    _tmpDtlID++;
                }

                //交易碼卡收款
                pTM.TransferDtl.Add(new TransferModelDtl() {
                    TranID = _tmpTran,
                    DtlID = _tmpDtlID,
                    wTranSeq = _tmpDtlID,
                    wTransferTranType = TransferTranType.TO,
                    wTransferType = TransferType.CHIP,
                    RowID = 0,
                    wAgentCodeIn = AgentCodeIn_DiscountChip,
                    wType = "B",
                    wCompNo = LoginInfo.wCompNo,
                    wCageCodeIn = LoginInfo.wCageCodeIn,
                    wCounter = LoginInfo.wCounter,
                    wAmount = Math.Round(UcAmountVM_FM.wAmount * (wExchangeFxRate ?? 1)),
                    wCurrCode = UcAmountVM_TO.wCurrCode,
                    wFxRate = 1,
                    wFxRateToHKD = SysInfo.CurrencyList.Where(q => q.wCurrCode == UcAmountVM_TO.wCurrCode & q.wToCurrCode == "HKD").Select(s => s.wFxRate).FirstOrDefault() ?? 1,
                    wRefNo = "",
                    wRemark = wRemark,
                    wSysRemark = wSysRemark,
                    ChipDtl = new ChipTranDtl() { DtlID = _tmpDtlID, wStoreType = "STORE_C_N" }
                });

                _tmpDtlID++;
                _tmpTran++;

                //提取交易碼 - 交易碼卡
                pTM.TransferDtl.Add(new TransferModelDtl() {
                    TranID = _tmpTran,
                    DtlID = _tmpDtlID,
                    wTranSeq = _tmpDtlID,
                    wTransferTranType = TransferTranType.FROM,
                    wTransferType = TransferType.CHIP,
                    RowID = 0,
                    wAgentCodeIn = AgentCodeIn_DiscountChip,
                    wType = "B",
                    wCompNo = LoginInfo.wCompNo,
                    wCageCodeIn = LoginInfo.wCageCodeIn,
                    wCounter = LoginInfo.wCounter,
                    wAmount = UcAmountVM_TO.wAmount,
                    wCurrCode = UcAmountVM_TO.wCurrCode,
                    wFxRate = 1,
                    wFxRateToHKD = SysInfo.CurrencyList.Where(q => q.wCurrCode == UcAmountVM_TO.wCurrCode & q.wToCurrCode == "HKD").Select(s => s.wFxRate).FirstOrDefault() ?? 1,
                    wRefNo = "",
                    wRemark = wRemark,
                    wSysRemark = wSysRemark,
                    ChipDtl = new ChipTranDtl() { DtlID = _tmpDtlID, wStoreType = "CHIP_DIS" }
                });

                _tmpDtlID++;

                //存入交易碼 - AGENT
                pTM.TransferDtl.Add(new TransferModelDtl() {
                    TranID = _tmpTran,
                    DtlID = _tmpDtlID,
                    wTranSeq = _tmpDtlID,
                    wTransferTranType = TransferTranType.TO,
                    wTransferType = TransferType.CHIP,
                    RowID = 0,
                    wAgentCodeIn = UcAgentVM.wAgentCodeIn,
                    wType = "B",
                    wCompNo = LoginInfo.wCompNo,
                    wCageCodeIn = LoginInfo.wCageCodeIn,
                    wCounter = LoginInfo.wCounter,
                    wAmount = UcAmountVM_TO.wAmount,
                    wCurrCode = UcAmountVM_TO.wCurrCode,
                    wFxRate = 1,
                    wFxRateToHKD = SysInfo.CurrencyList.Where(q => q.wCurrCode == UcAmountVM_TO.wCurrCode & q.wToCurrCode == "HKD").Select(s => s.wFxRate).FirstOrDefault() ?? 1,
                    wRefNo = "",
                    wRemark = wRemark,
                    wSysRemark = wSysRemark,
                    ChipDtl = new ChipTranDtl() { DtlID = _tmpDtlID, wStoreType = "CHIP_DIS" }
                });

                _tmpDtlID++;
            }


            //賣出
            if (DiscountChipServiceType == "SELL") {


                //提取交易碼 - AGENT
                if (wTotalWithDraw > 0) {
                    foreach (GetAgentChipsByCageResult item in AgentChipsByCage_Full_Data.Where(q => q.wWithdrawAmt > 0)) {
                        pTM.TransferDtl.Add(new TransferModelDtl() {
                            TranID = _tmpTran,
                            DtlID = _tmpDtlID,
                            wTranSeq = _tmpDtlID,
                            wTransferTranType = TransferTranType.FROM,
                            wTransferType = TransferType.CHIP,
                            RowID = 0,
                            wAgentCodeIn = UcAgentVM.wAgentCodeIn,
                            wType = "B",
                            wCompNo = item.wCompNo,
                            wCageCodeIn = item.wCageCodeIn,
                            wCounter = item.wCounter,
                            wAmount = item.wWithdrawAmt ?? 0,
                            wCurrCode = UcAmountVM_FM.wCurrCode,
                            wFxRate = 1,
                            wFxRateToHKD = SysInfo.CurrencyList.Where(q => q.wCurrCode == UcAmountVM_FM.wCurrCode & q.wToCurrCode == "HKD").Select(s => s.wFxRate).FirstOrDefault() ?? 1,
                            wRefNo = "",
                            wRemark = wRemark,
                            wSysRemark = wSysRemark,
                            ChipDtl = new ChipTranDtl() { DtlID = _tmpDtlID, wStoreType = "CHIP_DIS" }
                        });

                        _tmpDtlID++;
                    }
                } else {
                    pTM.TransferDtl.Add(new TransferModelDtl() {
                        TranID = _tmpTran,
                        DtlID = _tmpDtlID,
                        wTranSeq = _tmpDtlID,
                        wTransferTranType = TransferTranType.FROM,
                        wTransferType = TransferType.CHIP,
                        RowID = 0,
                        wAgentCodeIn = UcAgentVM.wAgentCodeIn,
                        wType = "B",
                        wCompNo = 0,
                        wCageCodeIn = "",
                        wCounter = "1",
                        wAmount = UcAmountVM_FM.wAmount,
                        wCurrCode = UcAmountVM_FM.wCurrCode,
                        wFxRate = 1,
                        wFxRateToHKD = SysInfo.CurrencyList.Where(q => q.wCurrCode == UcAmountVM_FM.wCurrCode & q.wToCurrCode == "HKD").Select(s => s.wFxRate).FirstOrDefault() ?? 1,
                        wRefNo = "",
                        wRemark = wRemark,
                        wSysRemark = wSysRemark,
                        ChipDtl = new ChipTranDtl() { DtlID = _tmpDtlID, wStoreType = "CHIP_DIS" }
                    });

                    _tmpDtlID++;
                }

                //存入交易碼 - 交易碼卡
                pTM.TransferDtl.Add(new TransferModelDtl() {
                    TranID = _tmpTran,
                    DtlID = _tmpDtlID,
                    wTranSeq = _tmpDtlID,
                    wTransferTranType = TransferTranType.TO,
                    wTransferType = TransferType.CHIP,
                    RowID = 0,
                    wAgentCodeIn = AgentCodeIn_DiscountChip,
                    wType = "B",
                    wCompNo = LoginInfo.wCompNo,
                    wCageCodeIn = LoginInfo.wCageCodeIn,
                    wCounter = LoginInfo.wCounter,
                    wAmount = UcAmountVM_FM.wAmount,
                    wCurrCode = UcAmountVM_FM.wCurrCode,
                    wFxRate = 1,
                    wFxRateToHKD = SysInfo.CurrencyList.Where(q => q.wCurrCode == UcAmountVM_FM.wCurrCode & q.wToCurrCode == "HKD").Select(s => s.wFxRate).FirstOrDefault() ?? 1,
                    wRefNo = "",
                    wRemark = wRemark,
                    wSysRemark = wSysRemark,
                    ChipDtl = new ChipTranDtl() { DtlID = _tmpDtlID, wStoreType = "CHIP_DIS" }
                });

                _tmpDtlID++;
                _tmpTran++;

                //提取新現金 - 交易碼卡
                pTM.TransferDtl.Add(new TransferModelDtl() {
                    TranID = _tmpTran,
                    DtlID = _tmpDtlID,
                    wTranSeq = _tmpDtlID,
                    wTransferTranType = TransferTranType.FROM,
                    wTransferType = TransferType.CHIP,
                    RowID = 0,
                    wAgentCodeIn = AgentCodeIn_DiscountChip,
                    wType = "B",
                    wCompNo = LoginInfo.wCompNo,
                    wCageCodeIn = LoginInfo.wCageCodeIn,
                    wCounter = LoginInfo.wCounter,
                    wAmount = Math.Round(UcAmountVM_FM.wAmount * wDiscountChipExchangeFxRate ?? 1),
                    wCurrCode = UcAmountVM_FM.wCurrCode,
                    wFxRate = 1,
                    wFxRateToHKD = SysInfo.CurrencyList.Where(q => q.wCurrCode == UcAmountVM_FM.wCurrCode & q.wToCurrCode == "HKD").Select(s => s.wFxRate).FirstOrDefault() ?? 1,
                    wRefNo = "",
                    wRemark = wRemark,
                    wSysRemark = wSysRemark,
                    ChipDtl = new ChipTranDtl() { DtlID = _tmpDtlID, wStoreType = "STORE_C_N" }
                });

                _tmpDtlID++;

                //存入新現金 - AGENT
                pTM.TransferDtl.Add(new TransferModelDtl() {
                    TranID = _tmpTran,
                    DtlID = _tmpDtlID,
                    wTranSeq = _tmpDtlID,
                    wTransferTranType = TransferTranType.TO,
                    wTransferType = TransferType.CHIP,
                    RowID = 0,
                    wAgentCodeIn = UcAgentVM.wAgentCodeIn,
                    wType = "B",
                    wCompNo = LoginInfo.wCompNo,
                    wCageCodeIn = LoginInfo.wCageCodeIn,
                    wCounter = LoginInfo.wCounter,
                    wAmount = Math.Round(UcAmountVM_FM.wAmount * wDiscountChipExchangeFxRate ?? 1),
                    wCurrCode = UcAmountVM_FM.wCurrCode,
                    wFxRate = 1,
                    wFxRateToHKD = SysInfo.CurrencyList.Where(q => q.wCurrCode == UcAmountVM_FM.wCurrCode & q.wToCurrCode == "HKD").Select(s => s.wFxRate).FirstOrDefault() ?? 1,
                    wRefNo = "",
                    wRemark = wRemark,
                    wSysRemark = wSysRemark,
                    ChipDtl = new ChipTranDtl() { DtlID = _tmpDtlID, wStoreType = "STORE_C_N" }
                });

                _tmpDtlID++;
                _tmpTran++;

                //如果唔同貨幣...需要轉換
                if (UcAmountVM_FM.wCurrCode != UcAmountVM_TO.wCurrCode) {

                    //FM
                    pTM.TransferDtl.Add(new TransferModelDtl() {
                        TranID = _tmpTran,
                        DtlID = _tmpDtlID,
                        wTranSeq = _tmpDtlID,
                        wTransferTranType = TransferTranType.FROM,
                        wTransferType = TransferType.CHIP,
                        RowID = 0,
                        wAgentCodeIn = UcAgentVM.wAgentCodeIn,
                        wType = "B",
                        wCompNo = LoginInfo.wCompNo,
                        wCageCodeIn = LoginInfo.wCageCodeIn,
                        wCounter = LoginInfo.wCounter,
                        wAmount = Math.Round(UcAmountVM_FM.wAmount * wDiscountChipExchangeFxRate ?? 1),
                        wCurrCode = UcAmountVM_FM.wCurrCode,
                        wFxRate = wExchangeFxRate ?? 1,
                        wFxRateToHKD = SysInfo.CurrencyList.Where(q => q.wCurrCode == UcAmountVM_FM.wCurrCode & q.wToCurrCode == "HKD").Select(s => s.wFxRate).FirstOrDefault() ?? 1,
                        wRefNo = "",
                        wRemark = wRemark,
                        wSysRemark = wSysRemark,
                        ChipDtl = new ChipTranDtl() { DtlID = _tmpDtlID, wStoreType = "STORE_C_N" }
                    });

                    _tmpDtlID++;

                    //TO
                    pTM.TransferDtl.Add(new TransferModelDtl() {
                        TranID = _tmpTran,
                        DtlID = _tmpDtlID,
                        wTranSeq = _tmpDtlID,
                        wTransferTranType = TransferTranType.TO,
                        wTransferType = TransferType.CHIP,
                        RowID = 0,
                        wAgentCodeIn = UcAgentVM.wAgentCodeIn,
                        wType = "B",
                        wCompNo = LoginInfo.wCompNo,
                        wCageCodeIn = LoginInfo.wCageCodeIn,
                        wCounter = LoginInfo.wCounter,
                        wAmount = UcAmountVM_TO.wAmount,
                        wCurrCode = UcAmountVM_TO.wCurrCode,
                        wFxRate = 1,
                        wFxRateToHKD = SysInfo.CurrencyList.Where(q => q.wCurrCode == UcAmountVM_TO.wCurrCode & q.wToCurrCode == "HKD").Select(s => s.wFxRate).FirstOrDefault() ?? 1,
                        wRefNo = "",
                        wRemark = wRemark,
                        wSysRemark = wSysRemark,
                        ChipDtl = new ChipTranDtl() { DtlID = _tmpDtlID, wStoreType = "STORE_C_N" }
                    });


                    _tmpDtlID++;
                    _tmpTran++;

                    //自己轉自己, 需要加入CASH OUT
                    pTM.wSelfTransfer = 'Y';

                    pTM.TransferDtl.Add(new TransferModelDtl() {
                        TranID = _tmpTran,
                        DtlID = _tmpDtlID,
                        wTranSeq = _tmpDtlID,
                        wTransferTranType = TransferTranType.TO,
                        wTransferType = TransferType.CHIP,
                        RowID = 0,
                        wAgentCodeIn = UcAgentVM.wAgentCodeIn,
                        wType = "B",
                        wCompNo = LoginInfo.wCompNo,
                        wCageCodeIn = LoginInfo.wCageCodeIn,
                        wCounter = LoginInfo.wCounter,
                        wAmount = UcAmountVM_TO.wAmount,
                        wCurrCode = UcAmountVM_TO.wCurrCode,
                        wFxRate = 1,
                        wFxRateToHKD = SysInfo.CurrencyList.Where(q => q.wCurrCode == UcAmountVM_TO.wCurrCode & q.wToCurrCode == "HKD").Select(s => s.wFxRate).FirstOrDefault() ?? 1,
                        wRefNo = "",
                        wRemark = wRemark,
                        wSysRemark = wSysRemark,
                        ChipDtl = new ChipTranDtl() { DtlID = _tmpDtlID, wStoreType = "STORE_C_N" }
                    });

                    _tmpDtlID++;
                }
            }


            pTCM.pTM = pTM;
            bool _RtnResult = Set_Transfer(ref pTCM, true);

            if (_RtnResult) {
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                Run_CloseCommand(true);
            }
        }
        #endregion

    }
}