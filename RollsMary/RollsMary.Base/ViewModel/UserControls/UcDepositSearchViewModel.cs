using RollsMary.Base.Model;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Windows;

namespace RollsMary.Base.ViewModel.UserControls {

    public class UcDepositSearchViewModel : ViewModelBase, IShortItem {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcDepositSearchViewModel>(TypeKey);
        }

        #region "Setting"

        private bool _isShowDay = true;
        public bool IsShowDay { get { return _isShowDay; } set { Set(() => IsShowDay, ref _isShowDay, value); RaisePropertyChanged("VisShowDay"); } }

        private bool _isShowVoucher = true;
        public bool IsShowVoucher { get { return _isShowVoucher; } set { Set(() => IsShowVoucher, ref _isShowVoucher, value); RaisePropertyChanged("VisShowVoucher"); } }

        private string _RptFunctionCd = "";
        public string RptFunctionCd { get { return _RptFunctionCd; } set { Set(() => RptFunctionCd, ref _RptFunctionCd, value); RaisePropertyChanged("RptFunctionCd"); } }


        private bool _isShowPJHold = true;
        public bool IsShowPJHold { get { return _isShowPJHold; } set { Set(() => IsShowPJHold, ref _isShowPJHold, value); RaisePropertyChanged("VisShowPJHold"); } }


        private bool _isShowStoreHoldM = true;
        public bool IsShowStoreHoldM { get { return _isShowStoreHoldM; } set { Set(() => IsShowStoreHoldM, ref _isShowStoreHoldM, value); RaisePropertyChanged("VisShowStoreHoldM"); } }

        #endregion "Setting"

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.UCDEPSEARCH;
            ModuleTitle = "Uc DepositSearch";
        }

        #region "getters and setters"

        public List<Option> DepSearchResult {
            get {
                if (RptFunctionCd == "CHIPSTORE2RPT") {
                    if (LoginInfo.wIsDICJ) {
                        return DepositSearchTypeLst.OptionsDIJC;
                    } else if (SysInfo.IsTelB) {
                        return DepositSearchTypeLst.OptionsTelB;
                    } else {
                        return DepositSearchTypeLst.OptionsCHIPSTORE2RPT;
                    }

                } else if (RptFunctionCd == "RCHIPTRANRPT") {
                    if (LoginInfo.wIsDICJ) {
                        return DepositSearchTypeLst.OptionsDIJC;
                    } else {
                        return DepositSearchTypeLst.OptionsRCHIPTRANRPT;
                    }
                    
                } else if (RptFunctionCd == "RCHIPTRANON") {
                    return ChipTranOnTypeLst.Options;
                } else {

                    if (LoginInfo.wIsDICJ) {
                        return DepositSearchTypeLst.OptionsDIJC;
                    } else if (SysInfo.IsTelB) {
                        return DepositSearchTypeLst.OptionsTelB;
                    } else {
                        return DepositSearchTypeLst.Options;
                    }
                }
            }
        }

        public List<Option> DayIssueInterestResult {
            get {
                return DayIssueInterestLst.OptionsAll;
            }
        }

        private string _wSearchType;

        public string wSearchType {
            get { return _wSearchType ?? DepCondSearchType.I.ToString(); }
            set {
                Set(() => wSearchType, ref _wSearchType, value);
                RaisePropertyChanged("VisShowDay");
                RaisePropertyChanged("VisShowVoucher");
                RaisePropertyChanged("VisShowPJHold");
                RaisePropertyChanged("VisShowStoreHoldM");
            }
        }

        public Visibility VisShowDay { get { return RptFunctionCd != "RCHIPTRANRPT" && IsShowDay && wSearchType.Equals(DepCondSearchType.M.ToString()) ? Visibility.Visible : Visibility.Collapsed; } }
        public Visibility VisShowVoucher {
            get {
                return RptFunctionCd != "RCHIPTRANRPT" && IsShowVoucher &&
                    (wSearchType.Equals(DepCondSearchType.M.ToString()) || wSearchType.Equals(DepCondSearchType.I.ToString()) || wSearchType.Equals(DepCondSearchType.H.ToString()))
                    ? Visibility.Visible : Visibility.Collapsed;
            }
        }

        public Visibility VisShowPJHold { get { return IsShowPJHold && wSearchType.Equals(DepCondSearchType.H.ToString()) ? Visibility.Visible : Visibility.Collapsed; } }
        public Visibility VisShowStoreHoldM { get { return IsShowStoreHoldM && wSearchType.Equals(DepCondSearchType.H.ToString()) ? Visibility.Visible : Visibility.Collapsed; } }

        private string _wVoucherNo;

        public string wVoucherNo {
            get {
                if (string.IsNullOrEmpty(_wVoucherNo)) return String.Empty;
                return _wVoucherNo;
            }
            set {
                Set(() => wVoucherNo, ref _wVoucherNo, value);
            }
        }

        private string _wDayIssueInterest;

        public string wDayIssueInterest {
            get {
                if (string.IsNullOrEmpty(_wDayIssueInterest)) return String.Empty;
                return _wDayIssueInterest;
            }
            set {
                Set(() => wDayIssueInterest, ref _wDayIssueInterest, value);
            }
        }

        private string _PJHold;

        public string PJHold {
            get {
                if (!string.IsNullOrEmpty(_PJHold) && wSearchType.Equals(DepCondSearchType.H.ToString())) {
                    return _PJHold;
                } else {
                    return "N";
                }
            }
            set {
                Set(() => PJHold, ref _PJHold, value);
            }
        }


        private string _StoreHoldM;

        public string StoreHoldM {
            get {
                if (!string.IsNullOrEmpty(_StoreHoldM) && wSearchType.Equals(DepCondSearchType.H.ToString())) {
                    return _StoreHoldM;
                } else {
                    return "N";
                }
            }
            set {
                Set(() => StoreHoldM, ref _StoreHoldM, value);
            }
        }


        #endregion "getters and setters"

        public string ToString() {
            string _str = string.Empty;
            return _str;
        }

        public ShortSearchPanelItemModel ToShortItem() {
            return new ShortSearchPanelItemModel() { ItemTitle = "", ItemValue = "" };
        }
    }
}
