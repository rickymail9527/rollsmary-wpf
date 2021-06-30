using RollsMary.Base.Model;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using RollsMary.Store.Service;
using RollsMary.Store.StoreService;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;

namespace RollsMary.Store.ViewModel {

    public class ChipTranConvertViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<ChipTranConvertViewModel>(TypeKey);
        }

        private StoreRepository __repository = new StoreRepository();

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.CHIPTRAN_CONVERT;

            TitleName = Lang.txtCHIPTRAN_CONVERT;
            base.Set_ViewModel();
        }

        public override void Preload() {
            GenTransferGuid();
            if (ParamIn != null) {
                if (!string.IsNullOrEmpty(((FinancialCentreModel)ParamIn).bAgentCodeIn)) {
                    UcAgentVM.wAgentCodeIn = ((FinancialCentreModel)ParamIn).bAgentCodeIn;

                    UcCustomerVM.wAgentCodeIn = UcAgentVM.wAgentCodeIn;
                }

                Load_AgentChipsByCage();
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
                }
                return __ucCustomerVM;
            }
        }

        #endregion

        #region Binding

        private string _wCurrCode = "HKD";
        public string wCurrCode {
            get { return _wCurrCode; }
            set {
                Set(() => wCurrCode, ref _wCurrCode, value);

                Load_AgentChipsByCage();
            }
        }

        public List<CurrencyModel> CurrCodeResult {
            get {
                List<CurrencyModel> _rtn;

                _rtn = SysInfo.CurrencyList.ToList();

                return _rtn;
            }
        }

        public string ConvertType {
            get { return _ConvertTypeFm + "_TO_" + _ConvertTypeTo; }

        }

        private string _ConvertTypeFm = "C";
        public string ConvertTypeFm {
            get { return _ConvertTypeFm; }
            set {
                Set(() => ConvertTypeFm, ref _ConvertTypeFm, value);
                foreach (GetAgentChipsByCageResult item in AgentChipsByCage_Full_Data.Where(q => q.wWithdrawAmt > 0)) {
                    item.wWithdrawAmt = 0;
                }
            }
        }

        private string _ConvertTypeTo = "C";
        public string ConvertTypeTo {
            get { return _ConvertTypeTo; }
            set {
                Set(() => ConvertTypeTo, ref _ConvertTypeTo, value);
                foreach (GetAgentChipsByCageResult item in AgentChipsByCage_Full_Data.Where(q => q.wWithdrawAmt > 0)) {
                    item.wWithdrawAmt = 0;
                }
            }
        }


        public List<Option> ConvertTypeList {
            get {
                List<Option> _Rtn = new List<Option>();

                //_Rtn.Add(new Option() { Key = "C_TO_W", Title = Lang.type_C_TO_W });
                //_Rtn.Add(new Option() { Key = "W_TO_C", Title = Lang.type_W_TO_C });

                _Rtn.Add(new Option() { Key = "C", Title = Lang.txtCash , wDescr = "STORE_C" });
                _Rtn.Add(new Option() { Key = "CC", Title = Lang.txtCashTypeCC, wDescr = "STORE_CC" });
                _Rtn.Add(new Option() { Key = "CH", Title = Lang.txtCashierCheck, wDescr = "STORE_CH" });
                _Rtn.Add(new Option() { Key = "R", Title = Lang.txtRemittanceTran, wDescr = "WIN_R" });
                _Rtn.Add(new Option() { Key = "CO", Title = Lang.txtCommission, wDescr = "WIN_C" });
                _Rtn.Add(new Option() { Key = "W", Title = Lang.typeChip_Win, wDescr = "WIN" });

                _Rtn.Add(new Option() { Key = "C_N", Title = Lang.txtCash_New, wDescr = "STORE_C_N" });
                _Rtn.Add(new Option() { Key = "CC_N", Title = Lang.txtCashTypeCC_New, wDescr = "STORE_CC_N" });
                _Rtn.Add(new Option() { Key = "CH_N", Title = Lang.txtCashierCheck_New, wDescr = "STORE_CH_N" });
                _Rtn.Add(new Option() { Key = "R_N", Title = Lang.txtRemittanceTran_New, wDescr = "WIN_R_N" });
                _Rtn.Add(new Option() { Key = "CO_N", Title = Lang.txtCommission_New, wDescr = "WIN_C_N" });
                _Rtn.Add(new Option() { Key = "W_N", Title = Lang.typeChip_Win_New, wDescr = "WIN_N" });


                return _Rtn;
            }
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

        //Chip By Cage--------------------------------------------------------------------------------------------------------------------------------------------

        private async void Load_AgentChipsByCage() {
            try {
                IsBusy = true;
                GetAgentChipsByCageRp _u = await __repository.GetAgentChipsByCageAsync(new GetAgentChipsByCageRt() {
                    pAgentCodeIn = UcAgentVM.wAgentCodeIn,
                    pCurrCode = wCurrCode,
                    pLocationGrp = "",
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
                            // 如果內部卡 只顯示同館
                            AgentChipsByCage_Full_Data.Add(item);

                        }

                        AgentChipsByCage_Data = new ObservableCollection<GetAgentChipsByCageResult>(AgentChipsByCage_Full_Data.Where(q => q.wBAmount != 0).ToList());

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
                decimal _tmpDrawAmt = 0;
                switch (ConvertTypeFm) {
                     case "C" :
                        _tmpDrawAmt = _data.wBAmount_S_Cash;
                        break;
                    case "CC" :
                        _tmpDrawAmt = _data.wBAmount_S_CashChip;
                        break;
                    case "CH" :
                        _tmpDrawAmt = _data.wBAmount_S_Cheque;
                        break;
                    case "R" :
                        _tmpDrawAmt = _data.wBAmount_W_Remittance;
                        break;
                    case "CO" :
                        _tmpDrawAmt = _data.wBAmount_W_Comm;
                        break;
                    case "W" :
                        _tmpDrawAmt = _data.wBAmount_W_Win;
                        break;

                    case "C_N":
                        _tmpDrawAmt = _data.wBAmount_S_Cash_New;
                        break;
                    case "CC_N":
                        _tmpDrawAmt = _data.wBAmount_S_CashChip_New;
                        break;
                    case "CH_N":
                        _tmpDrawAmt = _data.wBAmount_S_Cheque_New;
                        break;
                    case "R_N":
                        _tmpDrawAmt = _data.wBAmount_W_Remittance_New;
                        break;
                    case "CO_N":
                        _tmpDrawAmt = _data.wBAmount_W_Comm_New;
                        break;
                    case "W_N":
                        _tmpDrawAmt = _data.wBAmount_W_Win_New;
                        break;

                }
                

                if (_tmpDrawAmt < 0) {
                    _data.wWithdrawAmt = 0;
                } else if (_data.wWithdrawAmt > _tmpDrawAmt) {
                    _data.wWithdrawAmt = _tmpDrawAmt;
                }
            }

            RaisePropertyChanged("wTotalWithDraw");
        }

        private void Save() {

            wSysRemark = string.Concat(wCurrCode, " ", (wTotalWithDraw / 10000).ToString(Share.Global.Constants.ConstantString.STR_AMT_FORMAT), Lang.tenk, " ", ConvertTypeList.Where(q => q.Key == ConvertTypeFm).FirstOrDefault().Title , " 轉換成  " , ConvertTypeList.Where(q => q.Key == ConvertTypeTo).FirstOrDefault().Title);

            TransferCentreModel pTCM = new Base.Model.TransferCentreModel();
            pTCM.pGUID = TransferGuid;

            TransferModel pTM = new TransferModel();
            pTM.wAgentCodeIn = UcAgentVM.wAgentCodeIn;
            pTM.wCustomerRid = UcCustomerVM.wCustomerRID;
            pTM.wDepositor = UcCustomerVM.wCustCName;
            pTM.wIDNo = UcCustomerVM.CustomerData == null ? "" : UcCustomerVM.CustomerData.wIDNo;
            pTM.wFuncCd = FunctionCd;
            pTM.TransferDtl = new System.Collections.Generic.List<TransferModelDtl>();
            pTM.wSearchOverSea = 'N';
            pTM.wRemark = wRemark;
            pTM.wSMSRemark = wSysRemark;
            pTM.wRateBase = 'D';
            pTM.wType = ConvertType;
            pTM.wBypassInactive = 'Y';
            pTM.pSendSMS = false;


            int _tmpTran = 1;

            foreach (GetAgentChipsByCageResult item in AgentChipsByCage_Full_Data.Where(q => q.wWithdrawAmt > 0)) {

                //From 
                pTM.TransferDtl.Add(new TransferModelDtl() {
                    TranID = _tmpTran,
                    DtlID = _tmpTran,
                    wTranSeq = _tmpTran,
                    wTransferTranType = TransferTranType.FROM,
                    wTransferType = TransferType.CHIP,
                    RowID = 0,
                    wAgentCodeIn = UcAgentVM.wAgentCodeIn,
                    wType = "B",
                    wCompNo = item.wCompNo,
                    wCageCodeIn = item.wCageCodeIn,
                    wCounter = item.wCounter,
                    wAmount = item.wWithdrawAmt ?? 0,
                    wCurrCode = wCurrCode,
                    wFxRate = 1,
                    wFxRateToHKD = SysInfo.CurrencyList.Where(q => q.wCurrCode == wCurrCode & q.wToCurrCode == "HKD").Select(s => s.wFxRate).FirstOrDefault() ?? 1,
                    wRefNo = "",
                    wRemark = wRemark,
                    wSysRemark = wSysRemark,
                    ChipDtl = new ChipTranDtl() { DtlID = _tmpTran, wStoreType = ConvertTypeList.Where(q => q.Key == ConvertTypeFm).FirstOrDefault().wDescr }
                });

                _tmpTran++;

                //To
                pTM.TransferDtl.Add(new TransferModelDtl() {
                    TranID = _tmpTran,
                    DtlID = _tmpTran,
                    wTranSeq = _tmpTran,
                    wTransferTranType = TransferTranType.TO,
                    wTransferType = TransferType.CHIP,
                    RowID = 0,
                    wAgentCodeIn = UcAgentVM.wAgentCodeIn,
                    wType = "B",
                    wCompNo = item.wCompNo,
                    wCageCodeIn = item.wCageCodeIn,
                    wCounter = item.wCounter,
                    wAmount = item.wWithdrawAmt ?? 0,
                    wCurrCode = wCurrCode,
                    wFxRate = 1,
                    wFxRateToHKD = SysInfo.CurrencyList.Where(q => q.wCurrCode == wCurrCode & q.wToCurrCode == "HKD").Select(s => s.wFxRate).FirstOrDefault() ?? 1,
                    wRefNo = "",
                    wRemark = wRemark,
                    wSysRemark = wSysRemark,
                    ChipDtl = new ChipTranDtl() { DtlID = _tmpTran, wStoreType = ConvertTypeList.Where(q => q.Key == ConvertTypeTo).FirstOrDefault().wDescr }
                });
                _tmpTran++;
            }

            pTCM.pTM = pTM;
            bool _RtnResult = Set_Transfer(ref pTCM, true);

            if (_RtnResult) {
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                Run_CloseCommand(true);
            }
        }

        private bool Before_Save() {
            /*
             Check List
             */


            //* 99. 沒有存款人 - 自動填上AGENT
            if (string.IsNullOrEmpty(UcCustomerVM.wCustCName)) {
                UcCustomerVM.wCustCName = UcAgentVM.wAgentCName;
            }

            if (ConvertTypeFm == ConvertTypeTo) {
                ShowMessage(DialogType.Warning, string.Concat(Lang.global_txtTypeCode , Lang.txtError));
                return false;
            }

            if (AgentChipsByCage_Full_Data.Where(q => q.wWithdrawAmt > 0).Count() == 0 ) {
                ShowMessage(DialogType.Warning, string.Concat(Lang.txtMsgInfoPlsInput, Lang.Amount));
                return false;
            }

            return true;
        }
        #endregion

    }
}