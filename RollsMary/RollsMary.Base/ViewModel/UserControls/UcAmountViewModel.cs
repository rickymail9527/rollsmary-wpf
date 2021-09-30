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

    public class UcAmountViewModel : ViewModelBase, IShortItem {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcAmountViewModel>(TypeKey);
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.UCAMOUNT;
            ModuleTitle = "Uc Amount";
        }

        #region Binding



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
        private bool _IsMonthRate = false;
        public bool IsMonthRate {
            get { return _IsMonthRate; }
            set {
                Set(() => IsMonthRate, ref _IsMonthRate, value);
                RaisePropertyChanged("wFxRate");
                RaisePropertyChanged("wAmountHKD");
                RaisePropertyChanged("VisSource");
                RaisePropertyChanged("VisFxRate");
                RaisePropertyChanged("VisAmountHKD");
                RaisePropertyChanged("CurrCodeResult");
            }
        }

        /// <summary>
        /// 
        /// </summary>
        private bool _IsMonthRateHold = false;
        public bool IsMonthRateHold {
            get { return _IsMonthRateHold; }
            set {
                Set(() => IsMonthRateHold, ref _IsMonthRateHold, value);
                RaisePropertyChanged("CurrCodeResult");
            }
        }
        private string _MonthRateHoldCurrCode = "";
        public string MonthRateHoldCurrCode {
            get { return _MonthRateHoldCurrCode; }
            set {
                Set(() => MonthRateHoldCurrCode, ref _MonthRateHoldCurrCode, value);
                RaisePropertyChanged("CurrCodeResult");
            }
        }

        private bool __IsCNameWithCurrCode = false;
        public bool IsCNameWithCurrCode {
            get { return __IsCNameWithCurrCode; }
            set {
                Set(() => IsCNameWithCurrCode, ref __IsCNameWithCurrCode, value);
                RaisePropertyChanged("wCName");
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
            get { return _wSourceCurrCode ?? "HKD"; }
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

        private Visibility _VisCName;
        public Visibility VisCName {
            get { return IsCNameWithCurrCode ? Visibility.Collapsed : Visibility.Visible; }
            set { Set(() => VisCName, ref _VisCName, value); }
        }

        private Visibility _VisCNameWithCurrCode;
        public Visibility VisCNameWithCurrCode {
            get { return IsCNameWithCurrCode ? Visibility.Visible : Visibility.Collapsed; }
            set { Set(() => VisCNameWithCurrCode, ref _VisCNameWithCurrCode, value); }
        }
        private Visibility _VisSource = Visibility.Collapsed;
        public Visibility VisSource {
            get { return wCurrCode != "HKD" && IsMonthRate && IsEnable_Marker_SourceCurrCode ? Visibility.Visible : Visibility.Collapsed; }
            set { Set(() => VisSource, ref _VisSource, value); }
        }

        public bool VisFxRate { get { return wCurrCode != "HKD" && (!IsMonthRate || !IsEnable_Marker_SourceCurrCode); } }

        public bool VisAmountHKD { get { return wCurrCode != "HKD" && (!IsMonthRate || !IsEnable_Marker_SourceCurrCode); } }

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
                } else if (IsReadOnlywAmount) {
                    _rtn = SysInfo.CurrencyList.ToList();
                } else if (IsShowAllCurrAva) {
                    _rtn = SysInfo.CurrencyList.Where(q => q.wCurrCodeAvailable == 'Y').ToList();
                } else if (IsMonthRate) {
                    int _wCompNo = VisCompNo || VisLocationGrp ? wCompNo : LoginInfo.wCompNo;
                    _rtn = SysInfo.CurrencyList.Where(q => q.wCurrCodeAvailable == 'Y' && SysInfo.UcCompany.Where(c => c.wCompNo == _wCompNo).FirstOrDefault().wCurrCodeAvailable.Contains(q.wCurrCode) && new string[] { "KRW", "AUD" }.Contains(q.wCurrCode)).ToList();
                } else if (IsMonthRateHold) {
                    int _wCompNo = VisCompNo || VisLocationGrp ? wCompNo : LoginInfo.wCompNo;
                    _rtn = SysInfo.CurrencyList.Where(q => q.wCurrCodeAvailable == 'Y').ToList();

                    //mRollCombo, wSettleCurrCode, 韓人揀果個交易貨幣要睇返呢個feild
                    if (SysInfo.RollCombo != null) {
                        string[] wSettleCurrCode = (SysInfo.RollCombo.Where(q => q.wCurrCode == MonthRateHoldCurrCode).Select(s => s.wSettleCurrCode).FirstOrDefault() ?? "").Split(',');
                        _rtn = _rtn.Where(x => wSettleCurrCode.Contains(x.wCurrCode) && x.wCurrCode != MonthRateHoldCurrCode).ToList();
                    }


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
                    _rtn = SysInfo.CurrencyList.Where(q => q.wCurrCodeAvailable == 'Y' && SysInfo.UcCompany.Where(c => c.wCompNo == _wCompNo).FirstOrDefault().wCurrCodeAvailable.Contains(q.wCurrCode)).ToList();
                    if (!string.IsNullOrEmpty(wCurrCode)) {
                        if (!_rtn.Where(q => wCurrCode.Contains(q.wCurrCode)).Any()) {
                            if (_rtn.Any()) {
                                wCurrCode = _rtn.FirstOrDefault().wCurrCode;

                            }
                        }
                    }

                }

                if (LoginInfo.wIsDICJ) {
                    _rtn = SysInfo.CurrencyList.Where(q => q.wCurrCodeAvailable == 'Y' && q.wCurrCode == "HKD").ToList();
                    wCurrCode = "HKD";
                }
                return _rtn;
            }
        }



        private List<CurrencyModel> _SourceCurrCodeResult;
        public List<CurrencyModel> SourceCurrCodeResult {
            get {
                List<CurrencyModel> _rtn;
                _rtn = SysInfo.CurrencyList_All.Where(q => q.wCurrCode == wCurrCode).ToList();

                //mRollCombo, wSettleCurrCode, 韓人揀果個交易貨幣要睇返呢個feild

                if (SysInfo.RollCombo != null) {
                    string[] wSettleCurrCode = (SysInfo.RollCombo.Where(q => q.wCurrCode == wCurrCode).Select(s => s.wSettleCurrCode).FirstOrDefault() ?? "").Split(',');
                    _rtn = _rtn.Where(x => wSettleCurrCode.Contains(x.wToCurrCode) && x.wToCurrCode != wCurrCode).ToList();
                }

                if (!IsEnable_Marker_SourceCurrCode) {
                    _rtn = _rtn.Where(x => x.wToCurrCode == "HKD").ToList();
                    wSourceCurrCode = "HKD";
                }

                if (IsReadOnlywAmount) {
                    _rtn = SysInfo.CurrencyList_All.Where(q => q.wCurrCode == wCurrCode).ToList();
                }

                return _rtn;
            }

            set {
                Set(() => SourceCurrCodeResult, ref _SourceCurrCodeResult, value);

            }
        }

        public bool IsEnable_Marker_SourceCurrCode { get { return SysInfo.mSysTable.Where(x => x.wItemCode == "IS_ENABLE_MARKER_SOURCE_CURRCODE" && x.wType == "SYS").Select(s => s.wValue).FirstOrDefault() == "Y"; } }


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

                if (SysInfo.mSysTable.Where(q => q.wItemCode.StartsWith("DEFAULT_TRANSFER_" + value.ToUpper())).Count() > 0) {
                    wCageCodeIn = SysInfo.mSysTable.Where(q => q.wItemCode.StartsWith("DEFAULT_TRANSFER_" + value.ToUpper())).FirstOrDefault().wValue;
                } else {
                    wCageCodeIn = SysInfo.UcCompany.Where(q => q.wLocationGrp == wLocationGrp).FirstOrDefault().wCageCodeIn;
                }
                
            }
        }

        #endregion

        public decimal wAmount_Ttl {
            get { return wAmount + wAmount_Win; }
        }
        #endregion

        public ShortSearchPanelItemModel ToShortItem() {
            return new ShortSearchPanelItemModel() { ItemValue = wAmount.ToString() };
        }


    }


}