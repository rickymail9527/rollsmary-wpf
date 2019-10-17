using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Models;
using System.Collections.Generic;

namespace RollsMary.TeleBet.TelebetService {
    public partial class GetTelebetWalletTranByRowIDResult {
        private string __orgCurrCode;
        private decimal __orgRatio;
        private string __orgLineGrp;
        private string __orgShareGrp;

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
                    if (__orgCurrCode == "CNY" && __orgLineGrp == "O" && __orgShareGrp == "OIT") {
                        return TelbWalletTranRatioOptLst.OptionsCNY_OITLine;
                    }

                    if (this.TranType == "CS") {
                        if (__orgCurrCode == "CNY" && __orgRatio == (decimal)88.0000) {
                            return TelbWalletTranRatioOptLst.OptionsCNYCR;
                        }
                        return TelbWalletTranRatioOptLst.OptionsCNY;
                    } else {
                        return TelbWalletTranRatioOptLst.OptionsCNYCR;
                    }
                } else {
                    if (__orgCurrCode == "HKD" && __orgLineGrp == "O" && __orgShareGrp == "OIT") {
                        return TelbWalletTranRatioOptLst.OptionsHKD_OITLine;
                    }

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

        public List<Option> TestRatioLst {
            get {
                return TelbWalletTranRatioOptLst.OptionsCNY_OITLine;
            }
        }

        public void SetOrgValue() {
            __orgCurrCode = CurrCode;
            __orgRatio = Ratio;
            __orgLineGrp = LineGrp;
            __orgShareGrp = ShareGrp;
            RaiseRatioLstChanged();
            RaisePropertyChanged("Ratio");
        }

        public void SetOrgValue_ForAgentAC(string inputLineGrp,string inputShareGrp) {
            __orgCurrCode = CurrCode;
            __orgRatio = Ratio;
            __orgLineGrp = inputLineGrp;
            __orgShareGrp = inputShareGrp;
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