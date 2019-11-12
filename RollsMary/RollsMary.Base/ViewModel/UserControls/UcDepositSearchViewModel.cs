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
            }
        }

        public Visibility VisShowDay { get { return IsShowDay && wSearchType.Equals(DepCondSearchType.M.ToString()) ? Visibility.Visible : Visibility.Collapsed; } }
        public Visibility VisShowVoucher {
            get {
                return IsShowVoucher &&
                    (wSearchType.Equals(DepCondSearchType.M.ToString()) || wSearchType.Equals(DepCondSearchType.I.ToString()) || wSearchType.Equals(DepCondSearchType.H.ToString()))
                    ? Visibility.Visible : Visibility.Collapsed;
            }
        }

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