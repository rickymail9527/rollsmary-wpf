using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Data.DataContext.ReportOperateDbContext {
   public partial class GetRptOperateCapitalByMonthlyResult {
        public string wAgentCode_Display { get; set; }

        public string wAgentCName { get; set; }

        public string wCustCName { get; set; }

        public string wGameSiteName { get; set; }

        public string wCapitalCurrCName { get; set; }

        public string wIntroducerCode { get; set; }

        public string wIntroducerCode_Old { get; set; }

        public string wIntroducerCode_Display { get; set; }

        public string wIntroducerCName { get; set; }

        public string wIntroducerCodeAndCName {
            get {
                return String.Format("{0} ({1})", wIntroducerCode_Display, wIntroducerCName);
            }
            set {

            }
        }
    }
}
