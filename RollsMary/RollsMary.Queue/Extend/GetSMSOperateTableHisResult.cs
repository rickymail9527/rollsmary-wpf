using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Queue.DataContext {
    public partial class GetSMSOperateTableHisResult {
        public string wAgentCode_Display { get; set; }

        public string wAgentCName { get; set; }

        public string wIntroAgentCode_Display { get; set; }

        public string wIntroAgentCName { get; set; }

        public string wGameSiteName { get; set; }

        public string wPlayTypeTitle { get; set; }

        public string wOperateTableHisSMSUrl { get; set; }

        public string wOperateTableHisSMSGroupID { get; set; }

        public string wCapitalCurrCodeCName { get; set; }

        public string wSettleCurrCodeCName { get; set; }

        public decimal wSettleCurrCodeToHKDFxRate { get; set; }

        public string wIsShift { get; set; }
    }
}
