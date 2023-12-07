using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Settlement.Model {
    public class CommissionSummary {
        public int wCompNo { get; set; }
        public string wLocationGrp { get; set; }
        public string wLocationName { get; set; }
        public string wLocationGrp_SalaryOut { get; set; }
        public string wLocationName_SalaryOut { get; set; }
        public decimal wCommissionCutoff_All { get; set; }
        public decimal wCommissionCutoffHKD_All { get; set; }
        public decimal wCommissionCutoff_Paid { get; set; }
        public decimal wCommissionCutoffHKD_Paid { get; set; }
        public decimal wCommissionCutoff_unPaid { get; set; }
        public decimal wCommissionCutoffHKD_unPaid { get; set; }
        public string wCurrCode { get; set; }
        public string wCurrCodeName { get; set; }
    }
}
