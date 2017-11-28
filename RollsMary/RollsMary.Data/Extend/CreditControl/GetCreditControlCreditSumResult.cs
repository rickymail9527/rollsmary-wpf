using RollsMary.Share.Global.Constants;
using System;
using System.Runtime.Serialization;
using System.Windows;

namespace RollsMary.Data.DataContext.CreditControlContext {

    public partial class GetCreditControlCreditSumResult {
        // Capital
        [DataMember]
        public decimal wCapitalOverDuePercentage {
            get { return Math.Ceiling(((wTotIOUCapitalAmtOverDue ?? 0) / (wTotCapitalAmt ?? 1)) * 100); }
            set { }
        }

        [DataMember]
        public decimal wCapitalNonOverDuePercentage {
            get { return Math.Ceiling(((wTotIOUCapitalAmtNonOverDue ?? 0) / (wTotCapitalAmt ?? 1)) * 100); }
            set { }
        }

        [DataMember]
        public decimal wCapitalOutstandingPercentage {
            get {
                if (((wTotCapitalAmt ?? 1) - (wTotIOUCapitalAmtOverDue ?? 0) - (wTotIOUCapitalAmtNonOverDue ?? 0)) < 0) {
                    return 0;
                } else {
                    return Math.Round(((wTotCapitalAmt ?? 1) - (wTotIOUCapitalAmtOverDue ?? 0) - (wTotIOUCapitalAmtNonOverDue ?? 0) / (wTotCapitalAmt ?? 1)) * 100);
                }
            }
            set { }
        }

        [DataMember]
        public decimal wCapitalOverDueWidth {
            get { return ((((wCapitalOverDuePercentage) / 100 * 300) < 25) && wCapitalOverDuePercentage > 0) ? 25 : (wCapitalOverDuePercentage) / 100 * 300; }
            set { }
        }

        [DataMember]
        public decimal wCapitalNonOverDueWidth {
            get { return ((((wCapitalNonOverDuePercentage) / 100 * 300) < 25) && wCapitalNonOverDuePercentage > 0) ? 25 : (wCapitalNonOverDuePercentage) / 100 * 300; }
            set { }
        }

        [DataMember]
        public decimal wCapitalOutstandingWidth {
            get { return ((((wCapitalOutstandingPercentage) / 100 * 300) < 25) && wCapitalOutstandingPercentage > 0) ? 25 : (wCapitalOutstandingPercentage) / 100 * 300; }
            set { }
        }

        [DataMember]
        public Visibility wCapitalOverDueVis {
            get { return (wCapitalOverDueWidth > 0) ? Visibility.Visible : Visibility.Collapsed; }
            set { }
        }

        [DataMember]
        public Visibility wCapitalNonOverDueVis {
            get { return (wCapitalNonOverDueWidth > 0) ? Visibility.Visible : Visibility.Collapsed; }
            set { }
        }

        [DataMember]
        public decimal wCapitalUsedPercentage {
            get { return (((wTotIOUCapitalAmtOverDue ?? 0) + (wTotIOUCapitalAmtNonOverDue ?? 0)) / (wTotCapitalAmt ?? 1)) * 100; }
            set { }
        }

        [DataMember]
        public decimal wCapitalRemainPercentage {
            get { return (((wTotCapitalAmt ?? 1) - (wTotIOUCapitalAmtOverDue ?? 0) - (wTotIOUCapitalAmtNonOverDue ?? 0)) / (wTotCapitalAmt ?? 1)) * 100; }
            set { }
        }

        [DataMember]
        public decimal wCapitalOutstandingAmt {
            get { return (wTotCapitalAmt ?? 1) - (wTotIOUCapitalAmtOverDue ?? 0) - (wTotIOUCapitalAmtNonOverDue ?? 0); }
            set { }
        }
        // Capital

        // Month interest
        [DataMember]
        public decimal wMthIntOverDuePercentage {
            get { return Math.Ceiling(((wTotIOUMthIntAmtOverDue ?? 0) / (wTotMthIntAmt ?? 1)) * 100); }
            set { }
        }

        [DataMember]
        public decimal wMthIntNonOverDuePercentage {
            get { return Math.Ceiling(((wTotIOUMthIntAmtNonOverDue ?? 0) / (wTotMthIntAmt ?? 1)) * 100); }
            set { }
        }

        [DataMember]
        public decimal wMthIntOutstandingPercentage {
            get {
                if (((wTotMthIntAmt ?? 1) - (wTotIOUMthIntAmtOverDue ?? 0) - (wTotIOUMthIntAmtNonOverDue ?? 0)) < 0) {
                    return 0;
                } else {
                    return Math.Ceiling(((wTotMthIntAmt ?? 1) - (wTotIOUMthIntAmtOverDue ?? 0) - (wTotIOUMthIntAmtNonOverDue ?? 0) / (wTotMthIntAmt ?? 1)) * 100);
                }
            }
            set { }
        }

        [DataMember]
        public decimal wMthIntOverDueWidth {
            get { return (((wMthIntOverDuePercentage) / 100 * 300) < 25 && wMthIntOverDuePercentage > 0) ? 25 : (wMthIntOverDuePercentage) / 100 * 300; }
            set { }
        }

        [DataMember]
        public decimal wMthIntNonOverDueWidth {
            get { return (((wMthIntNonOverDuePercentage) / 100 * 300) < 25 && wMthIntNonOverDuePercentage > 0) ? 25 : (wMthIntNonOverDuePercentage) / 100 * 300; }
            set { }
        }

        [DataMember]
        public decimal wMthIntOutstandingWidth {
            get { return (((wMthIntOutstandingPercentage) / 100 * 300) < 25 && wMthIntOutstandingPercentage > 0) ? 25 : (wMthIntOutstandingPercentage) / 100 * 300; }
            set { }
        }

        [DataMember]
        public Visibility wMthIntOverDueVis {
            get { return (wMthIntOverDueWidth > 0) ? Visibility.Visible : Visibility.Collapsed; }
            set { }
        }

        [DataMember]
        public Visibility wMthIntNonOverDueVis {
            get { return (wMthIntNonOverDueWidth > 0) ? Visibility.Visible : Visibility.Collapsed; }
            set { }
        }

        [DataMember]
        public decimal wMthIntUsedPercentage {
            get { return (((wTotIOUMthIntAmtOverDue ?? 0) + (wTotIOUMthIntAmtNonOverDue ?? 0)) / (wTotMthIntAmt ?? 1)) * 100; }
            set { }
        }

        [DataMember]
        public decimal wMthIntRemainPercentage {
            get { return (((wTotMthIntAmt ?? 1) - (wTotIOUMthIntAmtOverDue ?? 0) - (wTotIOUMthIntAmtNonOverDue ?? 0)) / (wTotMthIntAmt ?? 1)) * 100; }
            set { }
        }

        [DataMember]
        public decimal wMthIntOutstandingAmt {
            get { return (wTotMthIntAmt ?? 1) - (wTotIOUMthIntAmtOverDue ?? 0) - (wTotIOUMthIntAmtNonOverDue ?? 0); }
            set { }
        }
        // Month interest

        // Cash
        decimal _wCashOverDuePercentage = 0;
        [DataMember]
        public decimal wCashOverDuePercentage {
            get {
                
                if (wTotIOUCashAmtOverDue != 0 && wTotIOUCashAmt != 0) {
                    _wCashOverDuePercentage = (Math.Ceiling(((wTotIOUCashAmtOverDue ?? 0) / (wTotIOUCashAmt ?? 1)) * 100));
                    if ((Math.Ceiling(((wTotIOUCashAmtNonOverDue ?? 0) / (wTotIOUCashAmt ?? 1)) * 100)) + _wCashOverDuePercentage > 100) {
                        if (_wCashOverDuePercentage > (Math.Ceiling(((wTotIOUCashAmtNonOverDue ?? 0) / (wTotIOUCashAmt ?? 1)) * 100))) {
                            _wCashOverDuePercentage = _wCashOverDuePercentage - (Math.Ceiling(((wTotIOUCashAmtNonOverDue ?? 0) / (wTotIOUCashAmt ?? 1)) * 100)) + _wCashOverDuePercentage - 100;
                        }
                    }
                }
                return _wCashOverDuePercentage;
            }
            set { }
        }

        decimal _wCashNonOverDuePercentage = 0;
        [DataMember]
        public decimal wCashNonOverDuePercentage {
            get {
                if (wTotIOUCashAmtNonOverDue != 0 && wTotIOUCashAmt != 0) {
                    _wCashNonOverDuePercentage = Math.Ceiling(((wTotIOUCashAmtNonOverDue ?? 0) / (wTotIOUCashAmt ?? 1)) * 100);
                    if ((Math.Ceiling(((wTotIOUCashAmtOverDue ?? 0) / (wTotIOUCashAmt ?? 1)) * 100)) + _wCashNonOverDuePercentage > 100) {
                        if (_wCashNonOverDuePercentage > (Math.Ceiling(((wTotIOUCashAmtOverDue ?? 0) / (wTotIOUCashAmt ?? 1)) * 100))) {
                            _wCashNonOverDuePercentage = _wCashNonOverDuePercentage - ((Math.Ceiling(((wTotIOUCashAmtOverDue ?? 0) / (wTotIOUCashAmt ?? 1)) * 100)) + _wCashNonOverDuePercentage - 100);
                        }
                    }
                }
                return _wCashNonOverDuePercentage;
            }
            set { }
        }

        [DataMember]
        public decimal wCashOverDueWidth {
            get { return (((wCashOverDuePercentage) / 100 * 300) < 25 && wCashOverDuePercentage > 0) ? 25 : (wCashOverDuePercentage) / 100 * 300 + ((wCashOverDuePercentage == 100) ? 25 : 0); }
            set { }
        }

        [DataMember]
        public decimal wCashNonOverDueWidth {
            get { return (((wCashNonOverDuePercentage) / 100 * 300) < 25 && wCashNonOverDuePercentage > 0) ? 25 : (wCashNonOverDuePercentage) / 100 * 300 + ((wCashNonOverDuePercentage == 100) ? 25 : 0); }
            set { }
        }

        [DataMember]
        public Visibility wCashOverDueVis {
            get { return (wCashOverDueWidth > 0) ? Visibility.Visible : Visibility.Collapsed; }
            set { }
        }

        [DataMember]
        public Visibility wCashNonOverDueVis {
            get { return (wCashNonOverDueWidth > 0) ? Visibility.Visible : Visibility.Collapsed; }
            set { }
        }

        [DataMember]
        public decimal wCashUsedPercentage {
            get { return 100; }
            set { }
        }

        [DataMember]
        public decimal wCashRemainPercentage {
            get { return 0; }
            set { }
        }

        [DataMember]
        public decimal wCashOutstandingAmt {
            get { return 0; }
            set { }
        }
        // Cash

        // Credit

        /// <summary>
        /// 檢查這個百分比會不會太窄，不能顯示所屬的百分比字眼
        /// </summary>
        /// <param name="percent">檢查的百分比</param>
        /// <returns></returns>
        bool IsTooNarrow(decimal percent) {
            if ((percent / 100) * 570 < 25 && percent > 0)
                return true;
            return false;
        }

        [DataMember]
        public decimal wCreditOverDuePercentage {
            get { return Math.Ceiling(((wTotIOUCreditAmtOverDue ?? 0) / (wTotCreditAmt ?? 1)) * 100); }
            set { }
        }

        [DataMember]
        public decimal wCreditNonOverDuePercentage {
            get { return Math.Ceiling(((wTotIOUCreditAmtNonOverDue ?? 0) / (wTotCreditAmt ?? 1)) * 100); }
            set { }
        }

        [DataMember]
        public decimal wCreditBadDebtPercentage {
            get { return Math.Ceiling(((wTotIOUCreditAmtBadDebt ?? 0) / (wTotCreditAmt ?? 1)) * 100); }
            set { }
        }

        [DataMember]
        public decimal wCreditOutstandingPercentage {
            get {
                if (((wTotCreditAmt ?? 1) - (wTotIOUCreditAmtOverDue ?? 0) - (wTotIOUCreditAmtNonOverDue ?? 0) - (wTotIOUCreditAmtBadDebt ?? 0)) < 0) {
                    return 0;
                } else {
                    return Math.Ceiling((((wTotCreditAmt ?? 1) - (wTotIOUCreditAmtOverDue ?? 0) - (wTotIOUCreditAmtNonOverDue ?? 0) - (wTotIOUCreditAmtBadDebt ?? 0)) / (wTotCreditAmt ?? 1)) * 100);
                }
            }
            set { }
        }

        //decimal _wCreditOverDueWidth = 0;
        [DataMember]
        public decimal wCreditOverDueWidth {
            get {
                //過期闊度少於 25
                if (IsTooNarrow(wCreditOverDuePercentage)) return 25;
                //未過期和壞帳闊度都少於 25 && 過期闊度大於 520 (= 570 - 25 - 25)
                else if (IsTooNarrow(wCreditNonOverDuePercentage) && IsTooNarrow(wCreditBadDebtPercentage) && wCreditOverDuePercentage / 100 * 570 > 520)
                    return 520;
                //只有未過期闊度少於25 && 過期和壞帳闊度大於 545 (= 570 - 25)
                else if (IsTooNarrow(wCreditNonOverDuePercentage) && (wCreditOverDuePercentage + wCreditBadDebtPercentage) / 100 * 570 > 545)
                    return wCreditOverDuePercentage * 545 / (wCreditOverDuePercentage + wCreditBadDebtPercentage);
                //只有壞帳闊度少於25 && 過期和未過期闊度大於 545 (= 570 - 25)
                else if (IsTooNarrow(wCreditBadDebtPercentage) && (wCreditOverDuePercentage + wCreditNonOverDuePercentage) / 100 * 570 > 545)
                    return wCreditOverDuePercentage * 545 / (wCreditOverDuePercentage + wCreditNonOverDuePercentage);
                //所有數闊度都沒有少於25，但總借款額比批額高
                else if ((wCreditOverDuePercentage + wCreditNonOverDuePercentage + wCreditBadDebtPercentage) > 100)
                    return wCreditOverDuePercentage / (wCreditOverDuePercentage + wCreditNonOverDuePercentage + wCreditBadDebtPercentage) * 570;
                return wCreditOverDuePercentage / 100 * 570;
            }
            set { }
        }

        //decimal _wCreditNonOverDueWidth = 0;
        [DataMember]
        public decimal wCreditNonOverDueWidth {
            get {
                //未過期闊度少於25
                if (IsTooNarrow(wCreditNonOverDuePercentage)) return 25;
                //過期和壞帳闊度都少於25 && 未過期闊度大於 520 (= 570 - 25 - 25)
                else if (IsTooNarrow(wCreditOverDuePercentage) && IsTooNarrow(wCreditBadDebtPercentage) && wCreditNonOverDuePercentage / 100 * 570 > 520)
                    return 520;
                //只有過期闊度少於25 && 未過期和壞帳闊度大於 545 (= 570 - 25)
                else if (IsTooNarrow(wCreditOverDuePercentage) && (wCreditNonOverDuePercentage + wCreditBadDebtPercentage) / 100 * 570 > 545)
                    return wCreditNonOverDuePercentage * 545 / (wCreditNonOverDuePercentage + wCreditBadDebtPercentage);
                //只有壞帳闊度少於25 && 未過期和過期闊度大於 545 (= 570 - 25)
                else if (IsTooNarrow(wCreditBadDebtPercentage) && (wCreditOverDuePercentage + wCreditNonOverDuePercentage) / 100 * 570 > 545)
                    return wCreditNonOverDuePercentage * 545 / (wCreditOverDuePercentage + wCreditNonOverDuePercentage);
                //所有數闊度都沒有少於25，但總借款額比批額高
                else if ((wCreditOverDuePercentage + wCreditNonOverDuePercentage + wCreditBadDebtPercentage) > 100)
                    return wCreditNonOverDuePercentage / (wCreditOverDuePercentage + wCreditNonOverDuePercentage + wCreditBadDebtPercentage) * 570;
                return wCreditNonOverDuePercentage / 100 * 570;
            }
            set { }
        }

        //decimal _wCreditBadDebtWidth = 0;
        [DataMember]
        public decimal wCreditBadDebtWidth {
            get {
                //壞帳闊度少於25
                if (IsTooNarrow(wCreditBadDebtPercentage)) return 25;
                //過期和未過期闊度都少於25 && 壞帳闊度大於 520 (= 570 - 25 - 25)
                else if (IsTooNarrow(wCreditOverDuePercentage) && IsTooNarrow(wCreditNonOverDuePercentage) && wCreditBadDebtPercentage / 100 * 570 > 520)
                    return 520;
                //只有過期闊度少於25 && 未過期和壞帳闊度大於 545 (= 570 - 25) 
                else if (IsTooNarrow(wCreditOverDuePercentage) && (wCreditNonOverDuePercentage + wCreditBadDebtPercentage) / 100 * 570 > 545)
                    return wCreditBadDebtPercentage * 545 / (wCreditNonOverDuePercentage + wCreditBadDebtPercentage);
                //只有未過期闊度少於25 && 過期和壞帳闊度大於 545 (= 570 - 25)
                else if (IsTooNarrow(wCreditNonOverDuePercentage) && (wCreditOverDuePercentage + wCreditBadDebtPercentage) / 100 * 570 > 545)
                    return wCreditBadDebtPercentage * 545 / (wCreditOverDuePercentage + wCreditBadDebtPercentage);
                //所有數闊度都沒有少於25，但總借款額比批額高
                else if ((wCreditOverDuePercentage + wCreditNonOverDuePercentage + wCreditBadDebtPercentage) > 100)
                    return wCreditBadDebtPercentage / (wCreditOverDuePercentage + wCreditNonOverDuePercentage + wCreditBadDebtPercentage) * 570;
                return wCreditBadDebtPercentage / 100 * 570;
            }
            set { }
        }

        [DataMember]
        public decimal wCreditOutstandingWidth {
            get {
                return 570 - wCreditNonOverDueWidth - wCreditOverDueWidth - wCreditBadDebtWidth;
            }
            set { }
        }

        [DataMember]
        public Visibility wCreditOverDueVis {
            get { return (wCreditOverDueWidth > 0) ? Visibility.Visible : Visibility.Collapsed; }
            set { }
        }

        [DataMember]
        public Visibility wCreditNonOverDueVis {
            get { return (wCreditNonOverDueWidth > 0) ? Visibility.Visible : Visibility.Collapsed; }
            set { }
        }

        [DataMember]
        public Visibility wCreditBadDebtVis {
            get { return (wCreditBadDebtWidth > 0) ? Visibility.Visible : Visibility.Collapsed; }
            set { }
        }

        [DataMember]
        public decimal wCreditUsedPercentage {
            get { return (((wTotIOUCreditAmtOverDue ?? 0) + (wTotIOUCreditAmtNonOverDue ?? 0)) / (wTotCreditAmt ?? 1)) * 100; }
            set { }
        }

        [DataMember]
        public decimal wCreditRemainPercentage {
            get { return (((wTotCreditAmt ?? 1) - (wTotIOUCreditAmtOverDue ?? 0) - (wTotIOUCreditAmtNonOverDue ?? 0)) / (wTotCreditAmt ?? 1)) * 100; }
            set { }
        }

        [DataMember]
        public decimal wCreditOutstandingAmt {
            get { return (wTotCreditAmt ?? 1) - (wTotIOUCreditAmtOverDue ?? 0) - (wTotIOUCreditAmtNonOverDue ?? 0); }
            set { }
        }
        // Credit

        [DataMember]
        public decimal wDirectCreditAcctNoIOUTotCnt {
            get { return (wDirectCreditAcctTotCnt ?? 0) - (wDirectCreditAcctHasIOUTotCnt ?? 0); }
            set { }
        }


    }
}