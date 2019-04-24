using RollsMary.Share.Models;
using System;

namespace RollsMary.Rolling.Model {
    public class CounterBalRollingAmtMessage : ModelBase {

        public int? pCompNo { get; set; }
        public string pCageCodeIn { get; set; }
        public DateTime? pDate { get; set; }
        public string pShift { get; set; }
        public string pLineGrp { get; set; }
        public string pShowType { get; set; }
        public string pCounterChipCode { get; set; }
        public string pRangeType { get; set; }

    }
}
