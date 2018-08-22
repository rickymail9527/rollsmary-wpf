using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Models;
using System.Collections.Generic;

namespace RollsMary.TeleBet.TelebetService {
    public partial class GetTelebetAgentWalletTranByRowIDResult {

        private string __orgCurrCode;
        private decimal __orgRatio;
        public decimal? wAmountActual {
            get {
                if (wRatio >= 0) {
                    return wAmount * (100 - wRatio) / 100;
                } else {
                    return null;
                }

            }
        }

        public List<Option> RatioLst {
            get {
                //好E投 代理佣金(18年8月1日起) CNY 從88-->85,   HKD 從86-->80,
                //新增的存點只有新的佔比例, 存點時舊數據還給保存,提點時兩個佔比例都有,
                if (this.wCurrCode == "CNY") {
                    if (this.wTranType == "CS") {
                        if (__orgCurrCode == "CNY" && __orgRatio == (decimal)88.0000) {
                            return TelbWalletTranRatioOptLst.OptionsCNYCR;
                        }
                        return TelbWalletTranRatioOptLst.OptionsCNY;
                    } else {
                        return TelbWalletTranRatioOptLst.OptionsCNYCR;
                    }
                } else {
                    if (this.wTranType == "CS") {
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
            __orgCurrCode = wCurrCode;
            __orgRatio = wRatio;
            RaiseRatioLstChanged();
            RaisePropertyChanged("wRatio");

        }

        public void RaiseAmountActualChanged() {
            this.RaisePropertyChanged("wAmountActual");
        }

        public void RaiseRatioLstChanged() {
            this.RaisePropertyChanged("RatioLst");
        }
    }
}
