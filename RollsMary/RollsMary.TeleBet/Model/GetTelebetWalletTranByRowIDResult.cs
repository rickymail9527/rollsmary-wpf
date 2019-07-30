using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Models;
using System.Collections.Generic;

namespace RollsMary.TeleBet.TelebetService {
    public partial class GetTelebetWalletTranByRowIDResult {
        private string __orgCurrCode;
        private decimal __orgRatio;
        public decimal? AmountActual {
            get {
                if (Ratio >= 0) {
                    return Amount * (100 - Ratio) / 100;
                } else {
                    return null;
                }

            }
        }

        public List<Option> RatioLst {
            get {
                //好E投 代理佣金(18年8月1日起) CNY 從88-->85,   HKD 從86-->80,
                //新增的存點只有新的佔比例, 存點時舊數據還給保存,提點時兩個佔比例都有,
                if (this.CurrCode == "CNY") {
                    if (this.TranType == "CS") {
                        if (__orgCurrCode == "CNY" && __orgRatio == (decimal)88.0000) {
                            return TelbWalletTranRatioOptLst.OptionsCNYCR;
                        }
                        return TelbWalletTranRatioOptLst.OptionsCNY;
                    } else {
                        return TelbWalletTranRatioOptLst.OptionsCNYCR;
                    }
                } else {
                    if (this.TranType == "CS") {
                        if (__orgCurrCode == "HKD" && __orgRatio == (decimal)86.0000) {
                            return TelbWalletTranRatioOptLst.OptionsHKDCR;
                        }
                        return TelbWalletTranRatioOptLst.OptionsHKD;
                    } else {
                        return TelbWalletTranRatioOptLst.OptionsHKDCR;
                    }
                }
            }
        }

        public void SetOrgValue() {
            __orgCurrCode = CurrCode;
            __orgRatio = Ratio;
            RaiseRatioLstChanged();
            RaisePropertyChanged("Ratio");

        }

        public void RaiseAmountActualChanged() {
            this.RaisePropertyChanged("AmountActual");
        }

        public void RaiseRatioLstChanged() {
            this.RaisePropertyChanged("RatioLst");
        }
    }
}
