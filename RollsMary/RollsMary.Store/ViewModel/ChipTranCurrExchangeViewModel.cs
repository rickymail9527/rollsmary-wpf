using RollsMary.Base.Model;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using RollsMary.Store.Service;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Windows;

namespace RollsMary.Store.ViewModel {

    public class ChipTranCurrExchangeViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        //Cleanup Action
        public override void Cleanup() {

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<ChipTranCurrExchangeViewModel>(TypeKey);
        }

        private StoreRepository __repository = new StoreRepository();

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.CHIPTRANCURREXCHANGE;

            TitleName = Lang.txtCHIPTRANCURREXCHANGE;
            base.Set_ViewModel();
        }

        public override void Preload() {
            GenTransferGuid();
            if (ParamIn != null) {
                if (!string.IsNullOrEmpty(((FinancialCentreModel)ParamIn).bAgentCodeIn)) {
                    UcAgentVM.wAgentCodeIn = ((FinancialCentreModel)ParamIn).bAgentCodeIn;

                    UcCustomerVM.wAgentCodeIn = UcAgentVM.wAgentCodeIn;
                }

                wDate = DateTime.UtcNow.AddHours(8);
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

        private UcCompanyViewModel __UcCompanyVM;

        public UcCompanyViewModel UcCompanyVM {
            get {
                if (__UcCompanyVM == null) {
                    __UcCompanyVM = new UcCompanyViewModel();
                    __UcCompanyVM.IsShowCurrCode = false;
                    __UcCompanyVM.IsShowLocation = false;
                    __UcCompanyVM.IsShowAllLocation = false;
                    __UcCompanyVM.IsShowAllCompany = false;
                    __UcCompanyVM.VisCompText = Visibility.Collapsed;
                    __UcCompanyVM.wCompNo = LoginInfo.wCompNo;
                    __UcCompanyVM.wCageCodeIn = LoginInfo.wCageCodeIn;
                    __UcCompanyVM.wLocation = LoginInfo.wLocation;
                    __UcCompanyVM.wIsEnabled = false;
                    //__UcCompanyVM.PropertyChanged += __UcCompanyVM_PropertyChanged;
                }
                return __UcCompanyVM;
            }
        }

        private bool __EnableAmtTrigger = true;

        private UcAmountViewModel _FmUcAmountVM;
        public UcAmountViewModel FmUcAmountVM {
            get {
                if (_FmUcAmountVM == null) {
                    _FmUcAmountVM = new UcAmountViewModel() {
                        VisCurrCode = System.Windows.Visibility.Visible,
                        wTxtAmount = Lang.typeChip_Win + Lang.global_txtAmount,
                        IsTenk = true,
                        IsEnabledwCurrCode = true,
                        IsReadOnlywFxRate = true,
                        wTxtFxRate = Lang.wCurrRate,
                        IsShowAllCurr = false
                    };
                    _FmUcAmountVM.PropertyChanged += __FmUcAmountVM_PropertyChanged;

                }
                return _FmUcAmountVM;
            }
            set { Set(() => FmUcAmountVM, ref _FmUcAmountVM, value); }
        }

        private void __FmUcAmountVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wCurrCode":

                    wExchangeFmToStr = string.Format("{0} {1} {2} {3} {4}", Lang.txtFrom, FmUcAmountVM.wCurrCodeCName, Lang.wExchangeTo, ToUcAmountVM.wCurrCodeCName, Lang.wFromFxRate);
                    wExchangeFmToRate = SysInfo.CurrencyList_All.Where(q => q.wCurrCode == FmUcAmountVM.wCurrCode & q.wToCurrCode == ToUcAmountVM.wCurrCode).Select(s => s.wFxRate).FirstOrDefault() ?? 1;
      
                    wFmSysRemark = string.Concat("[", Lang.typeChipTran_CS, " ", UcAgentVM.wAgentCode_DisPlay, " ", UcAgentVM.wAgentCName, " ", Lang.global_txtAmount10k, " ", Convert_10K(FmUcAmountVM.wAmount), " ", FmUcAmountVM.wCurrCodeCName, "]");
                    wToSysRemark = string.Concat("[", Lang.global_btnWithdraw, " ", UcAgentVM.wAgentCode_DisPlay, " ", UcAgentVM.wAgentCName, " ", Lang.global_txtAmount10k, " ", Convert_10K(ToUcAmountVM.wAmount), " ", ToUcAmountVM.wCurrCodeCName, "]");

                    RaisePropertyChanged("wFmSysRemark");
                    RaisePropertyChanged("wToSysRemark");

                    break;
                case "wAmount":

                    if (wExchangeFmToRate == 0) {
                        wExchangeFmToRate = SysInfo.CurrencyList_All.Where(q => q.wCurrCode == FmUcAmountVM.wCurrCode & q.wToCurrCode == ToUcAmountVM.wCurrCode).Select(s => s.wFxRate).FirstOrDefault() ?? 1;

                    }

                    if (__EnableAmtTrigger) {
                        __EnableAmtTrigger = false;
                        ToUcAmountVM.wAmount = FmUcAmountVM.wAmount * wExchangeFmToRate;
                        __EnableAmtTrigger = true;
                    }

                    wFmSysRemark = string.Concat("[", Lang.typeChipTran_CS, " ", UcAgentVM.wAgentCode_DisPlay, " ", UcAgentVM.wAgentCName, " ", Lang.global_txtAmount10k, " ", Convert_10K(FmUcAmountVM.wAmount), " ", FmUcAmountVM.wCurrCodeCName, "]");
                    wToSysRemark = string.Concat("[", Lang.global_btnWithdraw, " ", UcAgentVM.wAgentCode_DisPlay, " ", UcAgentVM.wAgentCName, " ", Lang.global_txtAmount10k, " ", Convert_10K(ToUcAmountVM.wAmount), " ", ToUcAmountVM.wCurrCodeCName, "]");

                    RaisePropertyChanged("wFmSysRemark");
                    RaisePropertyChanged("wToSysRemark");

                    break;

            }
        }

        private UcAmountViewModel _ToUcAmountVM;
        public UcAmountViewModel ToUcAmountVM {
            get {
                if (_ToUcAmountVM == null) {
                    _ToUcAmountVM = new UcAmountViewModel() {
                        VisCurrCode = System.Windows.Visibility.Visible,
                        wTxtAmount = Lang.global_btnWithdraw + Lang.global_txtAmount,
                        IsTenk = true,
                        IsEnabledwCurrCode = true,
                        IsReadOnlywFxRate = true,
                        wTxtFxRate = Lang.wCurrRate,
                        IsShowAllCurr = false
                    };
                    _ToUcAmountVM.PropertyChanged += __ToUcAmountVM_PropertyChanged;

                }
                return _ToUcAmountVM;
            }
            set { Set(() => ToUcAmountVM, ref _ToUcAmountVM, value); }
        }

        private void __ToUcAmountVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wCurrCode":

                    wExchangeFmToStr = string.Format("{0} {1} {2} {3} {4}", Lang.txtFrom, FmUcAmountVM.wCurrCodeCName, Lang.wExchangeTo, ToUcAmountVM.wCurrCodeCName, Lang.wFromFxRate);
                    wExchangeFmToRate = SysInfo.CurrencyList_All.Where(q => q.wCurrCode == FmUcAmountVM.wCurrCode & q.wToCurrCode == ToUcAmountVM.wCurrCode).Select(s => s.wFxRate).FirstOrDefault() ?? 1;

                    wFmSysRemark = string.Concat("[", Lang.typeChipTran_CS, " ", UcAgentVM.wAgentCode_DisPlay, " ", UcAgentVM.wAgentCName, " ", Lang.global_txtAmount10k, " ", Convert_10K(FmUcAmountVM.wAmount), " ", FmUcAmountVM.wCurrCodeCName, "]");
                    wToSysRemark = string.Concat("[", Lang.global_btnWithdraw, " ", UcAgentVM.wAgentCode_DisPlay, " ", UcAgentVM.wAgentCName, " ", Lang.global_txtAmount10k, " ", Convert_10K(ToUcAmountVM.wAmount), " ", ToUcAmountVM.wCurrCodeCName, "]");

                    RaisePropertyChanged("wFmSysRemark");
                    RaisePropertyChanged("wToSysRemark");

                    break;
                case "wAmount":

                    if (wExchangeFmToRate == 0) {
                        wExchangeFmToRate = SysInfo.CurrencyList_All.Where(q => q.wCurrCode == FmUcAmountVM.wCurrCode & q.wToCurrCode == ToUcAmountVM.wCurrCode).Select(s => s.wFxRate).FirstOrDefault() ?? 1;

                    }

                    if (__EnableAmtTrigger) {
                        __EnableAmtTrigger = false;

                        //var _divRate = SysInfo.CurrencyList_All.Where(q => q.wCurrCode == FmUcAmountVM.wCurrCode & q.wToCurrCode == ToUcAmountVM.wCurrCode).Select(s => s.wFxRateDivide).FirstOrDefault() ?? 1;

                        FmUcAmountVM.wAmount = ToUcAmountVM.wAmount / wExchangeFmToRate;

                        __EnableAmtTrigger = true;
                    }

                    wFmSysRemark = string.Concat("[", Lang.typeChipTran_CS, " ", UcAgentVM.wAgentCode_DisPlay, " ", UcAgentVM.wAgentCName, " ", Lang.global_txtAmount10k, " ", Convert_10K(FmUcAmountVM.wAmount), " ", FmUcAmountVM.wCurrCodeCName, "]");
                    wToSysRemark = string.Concat("[", Lang.global_btnWithdraw, " ", UcAgentVM.wAgentCode_DisPlay, " ", UcAgentVM.wAgentCName, " ", Lang.global_txtAmount10k, " ", Convert_10K(ToUcAmountVM.wAmount), " ", ToUcAmountVM.wCurrCodeCName, "]");

                    RaisePropertyChanged("wFmSysRemark");
                    RaisePropertyChanged("wToSysRemark");

                    break;

            }
        }


        private decimal __wExchangeFmToRate;
        public decimal wExchangeFmToRate {
            get { return __wExchangeFmToRate; }
            set {
                Set(() => wExchangeFmToRate, ref __wExchangeFmToRate, value);
                FmUcAmountVM.wAmount = ToUcAmountVM.wAmount / wExchangeFmToRate;

                RaisePropertyChanged("wFmSysRemark");
                RaisePropertyChanged("wToSysRemark");
            }
        }


        #region Binding

        public List<CurrencyModel> CurrCodeResult {
            get {
                List<CurrencyModel> _rtn;

                _rtn = SysInfo.CurrencyList.ToList();

                return _rtn;
            }
        }

        private string __wFmRemark = "";
        public string wFmRemark { get { return __wFmRemark; } set { Set(() => wFmRemark, ref __wFmRemark, value); } }

        private string __wToRemark = "";
        public string wToRemark { get { return __wToRemark; } set { Set(() => wToRemark, ref __wToRemark, value); } }

        private string __wFmSysRemark = "";
        public string wFmSysRemark { get { return __wFmSysRemark + wExchangeRateRemark; } set { Set(() => wFmSysRemark, ref __wFmSysRemark, value); } }

        private string __wToSysRemark = "";
        public string wToSysRemark { get { return __wToSysRemark + wExchangeRateRemark; } set { Set(() => wToSysRemark, ref __wToSysRemark, value); } }

        private bool __NotIncludeFmSysRemark = true;
        public bool NotIncludeFmSysRemark { get { return __NotIncludeFmSysRemark; } set { Set(() => NotIncludeFmSysRemark, ref __NotIncludeFmSysRemark, value); } }

        private bool __NotIncludeToSysRemark = true;
        public bool NotIncludeToSysRemark { get { return __NotIncludeToSysRemark; } set { Set(() => NotIncludeToSysRemark, ref __NotIncludeToSysRemark, value); } }

        private DateTime __wDate;
        public DateTime wDate { get { return __wDate; } set { Set(() => wDate, ref __wDate, value); } }

        private string __wExchangeFmToStr = "";
        public string wExchangeFmToStr { get { return __wExchangeFmToStr; } set { Set(() => wExchangeFmToStr, ref __wExchangeFmToStr, value); } }

        public string wExchangeRateRemark {
            get {

                if (!string.IsNullOrEmpty(FmUcAmountVM.wCurrCode) &&
                    !string.IsNullOrEmpty(ToUcAmountVM.wCurrCode) &&
                    FmUcAmountVM.wCurrCode != ToUcAmountVM.wCurrCode) {
                    return string.Concat("(", FmUcAmountVM.wCurrCodeCName.First(), Lang.txtExchangeSimple, ToUcAmountVM.wCurrCodeCName.First(), "@", wExchangeFmToRate.ToString(), ")");
                } else {
                    return "";
                }
            }
        }

        #endregion

        #region Function

        private void Save() {

            //wSysRemark = string.Concat(wCurrCode, " ", (wTotalWithDraw / 10000).ToString(), Lang.tenk, " ", ConvertTypeList.Where(q => q.Key == ConvertType).FirstOrDefault().Title);

            var _FmFinalRemark = __NotIncludeFmSysRemark ? wFmRemark : string.Concat(wFmRemark, "\r\n", wFmSysRemark);
            var _ToFinalRemark = __NotIncludeToSysRemark ? wToRemark : string.Concat(wToRemark, "\r\n", wToSysRemark);

            TransferCentreModel pTCM = new Base.Model.TransferCentreModel();
            pTCM.pGUID = TransferGuid;

            TransferModel pTM = new TransferModel();
            pTM.wCustomerRid = UcCustomerVM.wCustomerRID;
            pTM.wDepositor = UcCustomerVM.wCustCName;
            pTM.wIDNo = UcCustomerVM.CustomerData == null ? "" : UcCustomerVM.CustomerData.wIDNo;
            pTM.wFuncCd = FunctionCd;
            pTM.TransferDtl = new System.Collections.Generic.List<TransferModelDtl>();
            pTM.wSearchOverSea = 'N';
            pTM.wRemark = "";
            pTM.wSMSRemark = "";
            pTM.wRateBase = 'D';
            pTM.pSendSMS = false;

            //From Currency
            //From 
            pTM.TransferDtl.Add(new TransferModelDtl() {
                TranID = 1,
                DtlID = 1,
                wTranSeq = 1,
                wTransferTranType = TransferTranType.FROM,
                wTransferType = TransferType.CASH,
                RowID = 0,
                wAgentCodeIn = UcAgentVM.wAgentCodeIn,
                wType = "CASH",
                wCompNo = UcCompanyVM.wCompNo,
                wCageCodeIn = UcCompanyVM.wCageCodeIn,
                wCounter = LoginInfo.wCounter,
                wAmount = Math.Round(FmUcAmountVM.wAmount, 0, MidpointRounding.AwayFromZero),
                wCurrCode = FmUcAmountVM.wCurrCode,
                wFxRate = SysInfo.CurrencyList.Where(q => q.wCurrCode == FmUcAmountVM.wCurrCode & q.wToCurrCode == "HKD").Select(s => s.wFxRate).FirstOrDefault() ?? 1,
                wFxRateToHKD = SysInfo.CurrencyList.Where(q => q.wCurrCode == FmUcAmountVM.wCurrCode & q.wToCurrCode == "HKD").Select(s => s.wFxRate).FirstOrDefault() ?? 1,
                wRefNo = "",
                wRemark = _FmFinalRemark,
                wSysRemark = wFmSysRemark,
                ChipDtl = new ChipTranDtl() { DtlID = 1, wStoreType = "STORE_C" }
            });

            //To
            pTM.TransferDtl.Add(new TransferModelDtl() {
                TranID = 1,
                DtlID = 2,
                wTranSeq = 2,
                wTransferTranType = TransferTranType.TO,
                wTransferType = TransferType.CHIP,
                RowID = 0,
                wAgentCodeIn = UcAgentVM.wAgentCodeIn,
                wType = "B",
                wCompNo = UcCompanyVM.wCompNo,
                wCageCodeIn = UcCompanyVM.wCageCodeIn,
                wCounter = LoginInfo.wCounter,
                wAmount = Math.Round(FmUcAmountVM.wAmount, 0, MidpointRounding.AwayFromZero),
                wCurrCode = FmUcAmountVM.wCurrCode,
                wFxRate = SysInfo.CurrencyList.Where(q => q.wCurrCode == FmUcAmountVM.wCurrCode & q.wToCurrCode == "HKD").Select(s => s.wFxRate).FirstOrDefault() ?? 1,
                wFxRateToHKD = SysInfo.CurrencyList.Where(q => q.wCurrCode == FmUcAmountVM.wCurrCode & q.wToCurrCode == "HKD").Select(s => s.wFxRate).FirstOrDefault() ?? 1,
                wRefNo = "",
                wRemark = _FmFinalRemark,
                wSysRemark = wFmSysRemark,
                ChipDtl = new ChipTranDtl() { DtlID = 2, wStoreType = "STORE_C" }
            });

            //To Currency
            //From 
            pTM.TransferDtl.Add(new TransferModelDtl() {
                TranID = 2,
                DtlID = 3,
                wTranSeq = 3,
                wTransferTranType = TransferTranType.FROM,
                wTransferType = TransferType.CHIP,
                RowID = 0,
                wAgentCodeIn = UcAgentVM.wAgentCodeIn,
                wType = "B",
                wCompNo = UcCompanyVM.wCompNo,
                wCageCodeIn = UcCompanyVM.wCageCodeIn,
                wCounter = LoginInfo.wCounter,
                wAmount = Math.Round(ToUcAmountVM.wAmount, 0, MidpointRounding.AwayFromZero),
                wCurrCode = ToUcAmountVM.wCurrCode,
                wFxRate = SysInfo.CurrencyList.Where(q => q.wCurrCode == ToUcAmountVM.wCurrCode & q.wToCurrCode == "HKD").Select(s => s.wFxRate).FirstOrDefault() ?? 1,
                wFxRateToHKD = SysInfo.CurrencyList.Where(q => q.wCurrCode == ToUcAmountVM.wCurrCode & q.wToCurrCode == "HKD").Select(s => s.wFxRate).FirstOrDefault() ?? 1,
                wRefNo = "",
                wRemark = _ToFinalRemark,
                wSysRemark = wToSysRemark,
                ChipDtl = new ChipTranDtl() { DtlID = 3, wStoreType = "STORE_C" }
            });

            //To
            pTM.TransferDtl.Add(new TransferModelDtl() {
                TranID = 2,
                DtlID = 4,
                wTranSeq = 4,
                wTransferTranType = TransferTranType.TO,
                wTransferType = TransferType.CASH,
                RowID = 0,
                wAgentCodeIn = UcAgentVM.wAgentCodeIn,
                wType = "CASH",
                wCompNo = UcCompanyVM.wCompNo,
                wCageCodeIn = UcCompanyVM.wCageCodeIn,
                wCounter = LoginInfo.wCounter,
                wAmount = Math.Round(ToUcAmountVM.wAmount, 0, MidpointRounding.AwayFromZero),
                wCurrCode = ToUcAmountVM.wCurrCode,
                wFxRate = SysInfo.CurrencyList.Where(q => q.wCurrCode == ToUcAmountVM.wCurrCode & q.wToCurrCode == "HKD").Select(s => s.wFxRate).FirstOrDefault() ?? 1,
                wFxRateToHKD = SysInfo.CurrencyList.Where(q => q.wCurrCode == ToUcAmountVM.wCurrCode & q.wToCurrCode == "HKD").Select(s => s.wFxRate).FirstOrDefault() ?? 1,
                wRefNo = "",
                wRemark = _ToFinalRemark,
                wSysRemark = wToSysRemark,
                ChipDtl = new ChipTranDtl() { DtlID = 4, wStoreType = "STORE_C" }
            });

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
             //* 99. 沒有存款人 - 自動填上AGENT
             */


            //* 99. 沒有存款人 - 自動填上AGENT
            if (string.IsNullOrEmpty(UcCustomerVM.wCustCName)) {
                UcCustomerVM.wCustCName = UcAgentVM.wAgentCName;
            }

            return true;
        }
        #endregion



        private string Convert_10K(decimal? pvalue) {
            return ((decimal)new Share.Helper.Converters.Amount10kConvertor().Convert(pvalue ?? 0, null, null, null)).ToString(Share.Global.Constants.ConstantString.STR_AMT_FORMAT);
        }
    }
}