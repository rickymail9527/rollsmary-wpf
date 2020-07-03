using RollsMary.Base.Model;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Linq;
using System.Windows;
using System.Windows.Media;

namespace RollsMary.Base.ViewModel.UserControls {

    public class UcAmount_DepositTypeViewModel : ViewModelBase, IShortItem {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcAmount_DepositTypeViewModel>(TypeKey);
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.UCAMOUNT;
            ModuleTitle = "Uc Amount";
        }

        #region Binding

        private bool _IsMonthRate = false;

        public string SpecialCurr = "";

        private bool _IsShowSpecialCurr = false;
        public bool IsShowSpecialCurr { get { return _IsShowSpecialCurr; } set { Set(() => IsShowSpecialCurr, ref _IsShowSpecialCurr, value); if (value) { IsShowAllCurr = false; IsShowAllCurrAva = false; } else { RaisePropertyChanged("CurrCodeResult"); } } }

        private bool _IsShowAllCurrAva = false;
        /// <summary>
        /// show all currcode Available
        /// </summary>
        public bool IsShowAllCurrAva { get { return _IsShowAllCurrAva; } set { Set(() => IsShowAllCurrAva, ref _IsShowAllCurrAva, value); if (value) { IsShowAllCurr = false; IsShowSpecialCurr = false; } else { RaisePropertyChanged("CurrCodeResult"); } } }

        private bool _IsShowAllCurr = false;

        /// <summary>
        /// Show all currcode in db
        /// </summary>
        public bool IsShowAllCurr { get { return _IsShowAllCurr; } set { Set(() => IsShowAllCurr, ref _IsShowAllCurr, value); if (value) { IsShowSpecialCurr = false; IsShowAllCurrAva = false; } else { RaisePropertyChanged("CurrCodeResult"); } } }

        /// <summary>
        /// 月RATE
        /// </summary>
        public bool IsMonthRate {
            get { return _IsMonthRate; }
            set {
                Set(() => IsMonthRate, ref _IsMonthRate, value);
                RaisePropertyChanged("wFxRate");
                RaisePropertyChanged("wAmountHKD");
                RaisePropertyChanged("VisSource");
                RaisePropertyChanged("VisFxRate");
                RaisePropertyChanged("VisAmountHKD");
            }
        }

        private bool _IsEnabledwCurrCode = true;
        public bool IsEnabledwCurrCode { get { return _IsEnabledwCurrCode; } set { Set(() => IsEnabledwCurrCode, ref _IsEnabledwCurrCode, value); IsReadOnlywFxRate = !IsEnabledwCurrCode; RaisePropertyChanged("CurrCodeResult"); } }

        private bool _IsReadOnlywFxRate = false;
        public bool IsReadOnlywFxRate { get { return _IsReadOnlywFxRate; } set { Set(() => IsReadOnlywFxRate, ref _IsReadOnlywFxRate, value); } }

        private bool _IsReadOnlywAmount = false;
        public bool IsReadOnlywAmount { get { return _IsReadOnlywAmount; } set { Set(() => IsReadOnlywAmount, ref _IsReadOnlywAmount, value); } }


        private decimal wFxRate_Default {
            get {
                if (!SysInfo.CurrencyList.Where(q => q.wCurrCode == wCurrCode & q.wToCurrCode == "HKD").Any()) {
                    return 0;
                }

                if (IsMonthRate) {
                    return SysInfo.CurrencyList.Where(q => q.wCurrCode == wCurrCode & q.wToCurrCode == "HKD").Select(s => s.wFxRate_Mth).FirstOrDefault() ?? 0;
                }

                return SysInfo.CurrencyList.Where(q => q.wCurrCode == wCurrCode & q.wToCurrCode == "HKD").Select(s => s.wFxRate).FirstOrDefault() ?? 0;

            }
        }
        private decimal _wFxRate = 0;
        public decimal wFxRate {
            get { return _wFxRate == 0 ? wFxRate_Default : _wFxRate; }
            set {
                Set(() => wFxRate, ref _wFxRate, value);
                RaisePropertyChanged("wAmountHKD");
                RaisePropertyChanged("wAmountHKD_Win");
                RaisePropertyChanged("wAmountHKD_CashCC");
                RaisePropertyChanged("wAmountHKD_Cheque");
                RaisePropertyChanged("wAmountHKD_RemittanceTran");
                RaisePropertyChanged("wAmountHKD_Commission");

            }
        }

        public decimal wSourceFxRate_Default {
            get {
                if (!SysInfo.CurrencyList_All.Where(q => q.wCurrCode == wCurrCode && q.wToCurrCode == wSourceCurrCode).Any()) {
                    return 0;
                }

                if (IsMonthRate) {
                    return SysInfo.CurrencyList_All.Where(q => q.wCurrCode == wCurrCode && q.wToCurrCode == wSourceCurrCode).Select(s => s.wFxRate_Mth).FirstOrDefault() ?? 0;
                }

                return SysInfo.CurrencyList_All.Where(q => q.wCurrCode == wCurrCode && q.wToCurrCode == wSourceCurrCode).Select(s => s.wFxRate).FirstOrDefault() ?? 0;
            }
        }

        private decimal _wSourceFxRate = 0;
        public decimal wSourceFxRate {
            get { return _wSourceFxRate == 0 ? wSourceFxRate_Default : _wSourceFxRate; }
            set {
                Set(() => wSourceFxRate, ref _wSourceFxRate, value);
                RaisePropertyChanged("wSourceAmount");
                RaisePropertyChanged("wSourceFxRate");
            }
        }

        private decimal _wAmount;
        public decimal wAmount {
            get { return _wAmount; }
            set {
                Set(() => wAmount, ref _wAmount, value);
                RaisePropertyChanged("wAmountHKD");
                RaisePropertyChanged("wSourceAmount");
                RaisePropertyChanged("wSourceFxRate");
                RaisePropertyChanged("wAmount_Ttl");
            }
        }

        public decimal wAmountHKD { get { return wAmount * wFxRate; } set { } }
        public decimal wSourceAmount { get { return wAmount * wSourceFxRate; } set { } }

        private string _wCurrCode = "HKD";
        public string wCurrCode {
            get { return _wCurrCode; }
            set {
                Set(() => wCurrCode, ref _wCurrCode, value);
                if (IsEnabledwCurrCode) {
                    wFxRate = 0;
                }
                if (wCurrCode == "HKD") {
                    BorderColor = Brushes.Transparent;
                } else {
                    BorderColor = Brushes.Brown;
                }

                RaisePropertyChanged("VisFxRate");
                RaisePropertyChanged("VisAmountHKD");
                RaisePropertyChanged("VisAmountHKD_Win");
                RaisePropertyChanged("wFxRate");
                RaisePropertyChanged("VisSource");
                RaisePropertyChanged("SourceCurrCodeResult");
                RaisePropertyChanged("wSourceAmount");
                RaisePropertyChanged("wSourceFxRate");
            }
        }

        private string _wSourceCurrCode = "HKD";
        public string wSourceCurrCode {
            get { return _wSourceCurrCode; }
            set {
                Set(() => wSourceCurrCode, ref _wSourceCurrCode, value);
                RaisePropertyChanged("wSourceAmount");
                RaisePropertyChanged("wSourceFxRate");
            }
        }

        public string wCurrCodeCName { get { return SysInfo.CurrencyList.Where(q => q.wCurrCode == wCurrCode).Select(s => s.wCName).FirstOrDefault(); } }

        private string _wTxtCurrCode = Lang.global_txtCurrCode;
        public string wTxtCurrCode { get { return _wTxtCurrCode; } set { Set(() => wTxtCurrCode, ref _wTxtCurrCode, value); } }

        private string _wTxtSourceCurrCode = Lang.wTxtSourceCurrCode;
        public string wTxtSourceCurrCode {
            get { return _wTxtSourceCurrCode; }
            set { Set(() => wTxtSourceCurrCode, ref _wTxtSourceCurrCode, value); }
        }

        private string _wTxtFxRate = Lang.txtHKDFxRate;
        public string wTxtFxRate { get { return _wTxtFxRate; } set { Set(() => wTxtFxRate, ref _wTxtFxRate, value); } }

        private string _wTxtAmount = Lang.global_txtAmount;
        public string wTxtAmount { get { return _wTxtAmount; } set { Set(() => wTxtAmount, ref _wTxtAmount, value); } }

        private string _wTxtAmountHKD = Lang.global_txtAmountHKD;
        public string wTxtAmountHKD { get { return _wTxtAmountHKD; } set { Set(() => wTxtAmountHKD, ref _wTxtAmountHKD, value); } }

        private bool _IsTenk = true;
        public bool IsTenk { get { return _IsTenk; } set { Set(() => IsTenk, ref _IsTenk, value); } }

        private bool _IsShowStore = true;
        public bool IsShowStore { get { return _IsShowStore; } set { Set(() => IsShowStore, ref _IsShowStore, value); } }

        private Visibility _VisCurrCode;
        public Visibility VisCurrCode { get { return _VisCurrCode; } set { Set(() => VisCurrCode, ref _VisCurrCode, value); } }

        private Visibility _VisSource = Visibility.Collapsed;
        public Visibility VisSource {
            get { return wCurrCode != "HKD" && IsMonthRate ? Visibility.Visible : Visibility.Collapsed; }
            set { Set(() => VisSource, ref _VisSource, value); }
        }

        public bool VisFxRate { get { return wCurrCode != "HKD" && !IsMonthRate; } }

        public bool VisAmountHKD { get { return wCurrCode != "HKD" && !IsMonthRate; } }

        private bool _IsChgCompNoToChgCurrCode = false;//这个属性是用于改变wCompNo再改变wCurrCode,不需要显示公司
        public bool IsChgCompNoToChgCurrCode { get { return _IsChgCompNoToChgCurrCode; } set { Set(() => IsChgCompNoToChgCurrCode, ref _IsChgCompNoToChgCurrCode, value); } }

        private bool _IsShowDollar = false;
        public bool IsShowDollar {
            get {
                return _IsShowDollar;
            }
            set {
                Set(() => IsShowDollar, ref _IsShowDollar, value);
                if (value) { IsShowTenk = false; } else { IsShowTenk = true; }
            }
        }
        private bool _IsShowTenk = true;
        public bool IsShowTenk { get { return _IsShowTenk; } set { Set(() => IsShowTenk, ref _IsShowTenk, value); } }
        public List<CurrencyModel> CurrCodeResult {
            get {
                List<CurrencyModel> _rtn;
                if (IsShowAllCurr) {
                    _rtn = SysInfo.CurrencyList.ToList();
                } else if (IsReadOnlywAmount || IsShowAllCurrAva) {
                    _rtn = SysInfo.CurrencyList.Where(q => q.wCurrCodeAvailable == 'Y').ToList();
                } else if (IsShowSpecialCurr) {
                    _rtn = SysInfo.CurrencyList.Where(q => q.wCurrCodeAvailable == 'Y' && SpecialCurr.Contains(q.wCurrCode)).ToList();
                } else if (IsChgCompNoToChgCurrCode) {
                    int _wCompNo = wCompNo;
                    if (SysInfo.UcCompany.Where(c => c.wCompNo == _wCompNo).FirstOrDefault() != null) {
                        string _wCurrCodeAvailable = SysInfo.UcCompany.Where(c => c.wCompNo == _wCompNo).Select(c => c.wCurrCodeAvailable).FirstOrDefault();
                        _rtn = SysInfo.CurrencyList.Where(q => q.wCurrCodeAvailable == 'Y' & _wCurrCodeAvailable.Contains(q.wCurrCode)).ToList();
                        string _DefaultCurrCode = SysInfo.UcCompany.Where(c => c.wCompNo == _wCompNo).Select(c => c.wCurrCode).FirstOrDefault();
                        if (_rtn.Where(q => q.wCurrCode == _DefaultCurrCode).Any()) {
                            wCurrCode = _DefaultCurrCode;
                        }
                    } else {
                        _rtn = null;
                    }
                } else {
                    int _wCompNo = VisCompNo || VisLocationGrp ? wCompNo : LoginInfo.wCompNo;
                    _rtn = SysInfo.CurrencyList.Where(q => q.wCurrCodeAvailable == 'Y' & SysInfo.UcCompany.Where(c => c.wCompNo == _wCompNo).FirstOrDefault().wCurrCodeAvailable.Contains(q.wCurrCode)).ToList();
                    if (!_rtn.Where(q => wCurrCode.Contains(q.wCurrCode)).Any() && !string.IsNullOrEmpty(wCurrCode)) {
                        if (_rtn.Any()) {
                            wCurrCode = _rtn.FirstOrDefault().wCurrCode;
                        }
                    }
                }

                return _rtn;
            }
        }

        public List<CurrencyModel> SourceCurrCodeResult {
            get {
                List<CurrencyModel> _rtn;
                _rtn = SysInfo.CurrencyList_All.Where(q => q.wCurrCode == wCurrCode).ToList();

                return _rtn;
            }
        }


        private Brush _BorderColor = Brushes.Transparent;
        public Brush BorderColor { get { return _BorderColor; } set { Set(() => BorderColor, ref _BorderColor, value); } }

        private double _MaxAmount = ConstantString.FloatMax;
        public double MaxAmount { get { return _MaxAmount; } set { Set(() => MaxAmount, ref _MaxAmount, value); } }

        private double _MinAmount = ConstantString.FloatMin;
        public double MinAmount { get { return _MinAmount; } set { Set(() => MinAmount, ref _MinAmount, value); } }


        #region Win

        private decimal _wAmount_Win;
        public decimal wAmount_Win {
            get { return _wAmount_Win; }
            set {
                Set(() => wAmount_Win, ref _wAmount_Win, value);
                RaisePropertyChanged("wAmountHKD_Win");
                RaisePropertyChanged("wAmount_Ttl");
            }
        }

        public decimal wAmountHKD_Win { get { return wAmount_Win * wFxRate; } set { } }

        private string _wTxtAmount_Win = Lang.typeChip_Win + Lang.global_txtAmount;
        public string wTxtAmount_Win { get { return _wTxtAmount_Win; } set { Set(() => wTxtAmount_Win, ref _wTxtAmount_Win, value); } }


        private bool _IsShowWin = false;
        public bool IsShowWin { get { return _IsShowWin; } set { Set(() => IsShowWin, ref _IsShowWin, value); } }

        private bool _IsShowDepositType = false;
        public bool IsShowDepositType {
            get { return _IsShowDepositType; }
            set {
                Set(() => IsShowDepositType, ref _IsShowDepositType, value);
                wTxtAmount = !IsShowDepositType ? Lang.global_txtAmount : Lang.txtCash;
                wTxtAmountHKD = !IsShowDepositType ? Lang.global_txtAmountHKD : Lang.txtCash_HK; ;
            }
        }


        #endregion

        #region CashChip 

        private decimal _wAmount_CashChip;
        public decimal wAmount_CashChip {
            get { return _wAmount_CashChip; }
            set {
                Set(() => wAmount_CashChip, ref _wAmount_CashChip, value);
                RaisePropertyChanged("wAmountHKD_CashChip");
                RaisePropertyChanged("wAmount_Ttl");
            }
        }

        public decimal wAmountHKD_CashChip { get { return wAmount_CashChip * wFxRate; } set { } }

        private string _wTxtAmount_CashChip = Lang.txtCashTypeCC + Lang.global_txtAmount;
        public string wTxtAmount_CashChip { get { return _wTxtAmount_CashChip; } set { Set(() => wTxtAmount_CashChip, ref _wTxtAmount_CashChip, value); } }


        private bool _IsShowCashChip = false;
        public bool IsShowCashChip { get { return _IsShowCashChip; } set { Set(() => IsShowCashChip, ref _IsShowCashChip, value); } }
        #endregion

        #region Cheque

        private decimal _wAmount_Cheque;
        public decimal wAmount_Cheque {
            get { return _wAmount_Cheque; }
            set {
                Set(() => wAmount_Cheque, ref _wAmount_Cheque, value);
                RaisePropertyChanged("wAmountHKD_Cheque");
                RaisePropertyChanged("wAmount_Ttl");
            }
        }

        public decimal wAmountHKD_Cheque { get { return wAmount_Cheque * wFxRate; } set { } }

        private string _wTxtAmount_Cheque = Lang.txtCashierCheck + Lang.global_txtAmount;
        public string wTxtAmount_Cheque { get { return _wTxtAmount_Cheque; } set { Set(() => wTxtAmount_Cheque, ref _wTxtAmount_Cheque, value); } }


        private bool _IsShowCheque = false;
        public bool IsShowCheque { get { return _IsShowCheque; } set { Set(() => IsShowCheque, ref _IsShowCheque, value); } }
        #endregion

        #region RemittanceTran

        private decimal _wAmount_RemittanceTran;
        public decimal wAmount_RemittanceTran {
            get { return _wAmount_RemittanceTran; }
            set {
                Set(() => wAmount_RemittanceTran, ref _wAmount_RemittanceTran, value);
                RaisePropertyChanged("wAmountHKD_RemittanceTran");
                RaisePropertyChanged("wAmount_Ttl");
            }
        }

        public decimal wAmountHKD_RemittanceTran { get { return wAmount_RemittanceTran * wFxRate; } set { } }

        private string _wTxtAmount_RemittanceTran = Lang.txtRemittanceTran + Lang.global_txtAmount;
        public string wTxtAmount_RemittanceTran { get { return _wTxtAmount_RemittanceTran; } set { Set(() => wTxtAmount_RemittanceTran, ref _wTxtAmount_RemittanceTran, value); } }


        private bool _IsShowRemittanceTran = false;
        public bool IsShowRemittanceTran { get { return _IsShowRemittanceTran; } set { Set(() => IsShowRemittanceTran, ref _IsShowRemittanceTran, value); } }
        #endregion

        #region Commission

        private decimal _wAmount_Commission;
        public decimal wAmount_Commission {
            get { return _wAmount_Commission; }
            set {
                Set(() => wAmount_Commission, ref _wAmount_Commission, value);
                RaisePropertyChanged("wAmountHKD_Commission");
                RaisePropertyChanged("wAmount_Ttl");
            }
        }

        public decimal wAmountHKD_Commission { get { return wAmount_Commission * wFxRate; } set { } }

        private string _wTxtAmount_Commission = Lang.txtCommission + Lang.global_txtAmount;
        public string wTxtAmount_Commission { get { return _wTxtAmount_Commission; } set { Set(() => wTxtAmount_Commission, ref _wTxtAmount_Commission, value); } }


        private bool _IsShowCommission = false;
        public bool IsShowCommission { get { return _IsShowCommission; } set { Set(() => IsShowCommission, ref _IsShowCommission, value); } }
        #endregion

        #region Comp


        private bool __VisCompNo = false;
        public bool VisCompNo { get { return __VisCompNo; } set { Set(() => VisCompNo, ref __VisCompNo, value); RaisePropertyChanged("CompNoResult"); } }

        private int __wCompNo = LoginInfo.wCompNo;
        public int wCompNo {
            get { return __wCompNo; }
            set {
                Set(() => wCompNo, ref __wCompNo, value);
                RaisePropertyChanged("CurrCodeResult");
                RaisePropertyChanged("wCurrCode");
            }
        }

        private string __wCageCodeIn = LoginInfo.wCageCodeIn;

        public string wCageCodeIn {
            get { return __wCageCodeIn; }
            set {
                Set(() => wCageCodeIn, ref __wCageCodeIn, value);
                wCompNo = SysInfo.UcCompany.Where(q => q.wCageCodeIn == value).Select(s => s.wCompNo).FirstOrDefault();
            }
        }


        public List<Option> CompNoResult {
            get {
                List<Option> _rtn;
                _rtn = Share.Global.OptionLst.CompanyLst.Options;

                return _rtn;
            }
        }


        public List<CageOption> CageCodeInResult {
            get {
                List<CageOption> _rtn;
                _rtn = Share.Global.OptionLst.CageLst.Options;

                return _rtn;
            }
        }

        #endregion

        #region Location Grp

        private bool __VisLocationGrp = false;
        public bool VisLocationGrp { get { return __VisLocationGrp; } set { Set(() => VisLocationGrp, ref __VisLocationGrp, value); } }

        private string __wLocationGrp = LoginInfo.wCompLocationGrp;
        public string wLocationGrp {
            get {
                return VisLocationGrp ? __wLocationGrp : SysInfo.UcCompany.Where(q => q.wCompNo == wCompNo).FirstOrDefault().wLocationGrp;
            }
            set {
                Set(() => wLocationGrp, ref __wLocationGrp, value);
                //wCompNo = SysInfo.UcCompany.Where(q => q.wLocationGrp == wLocationGrp).FirstOrDefault().wCompNo;
                wCageCodeIn = SysInfo.UcCompany.Where(q => q.wLocationGrp == wLocationGrp).FirstOrDefault().wCageCodeIn;
            }
        }

        #endregion

        public decimal wAmount_Ttl {
            get { return wAmount + wAmount_Win + wAmount_CashChip + wAmount_Cheque + wAmount_Commission + wAmount_RemittanceTran; }
        }

        public decimal wAmountHKD_Ttl { get { return wAmount_Ttl * wFxRate; } set { } }
        #endregion

        public ShortSearchPanelItemModel ToShortItem() {
            return new ShortSearchPanelItemModel() { ItemValue = wAmount.ToString() };
        }
    }


}
