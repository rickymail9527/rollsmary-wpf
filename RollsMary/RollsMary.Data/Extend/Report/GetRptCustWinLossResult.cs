using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Data.DataContext.Report_SUNERPDataContext{
    public partial class GetRptCustWinLossResult {
        public decimal? rWin {
            get {
                return (rWinLoss == null || rWinLoss <= 0) ? null : rWinLoss;
            }
            set { }
        }

        public decimal? rLoss {
            get {
                return (rWinLoss == null || rWinLoss >= 0) ? null : rWinLoss;
            }
            set { }
        }
        public decimal? rWinHKD {
            get {
                return (rWinLossHKD == null || rWinLossHKD <= 0) ? null : rWinLossHKD;
            }
            set { }
        }

        public decimal? rLossHKD {
            get {
                return (rWinLossHKD == null || rWinLossHKD >= 0) ? null : rWinLossHKD;
            }
            set { }
        }
    }
}
