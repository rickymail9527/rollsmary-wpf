using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Models;
using System.Collections.Generic;

namespace RollsMary.TeleBet.TelebetService {
    public partial class GetTelebetAgentWalletTranByRowIDResult {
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
                if (this.wCurrCode == "CNY") {
                    return TelbWalletTranRatioOptLst.OptionsCNY;
                } else {
                    return TelbWalletTranRatioOptLst.OptionsHKD;
                }
            }
        }

        public void RaiseAmountActualChanged() {
            this.RaisePropertyChanged("wAmountActual");
        }

        public void RaiseRatioLstChanged() {
            this.RaisePropertyChanged("RatioLst");
        }
    }
}
