using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.WebApiContext {

    public partial class GetAgentSummaryCredit_UpLvl_DtlResult {
        private decimal _wExpriedDay;

        [DataMember]
        public decimal wRealOutStanding { get; set; }

        [DataMember]
        public decimal wRealDeduction { get; set; }

        [DataMember]
        public decimal wExpriedDay {
            get {
                return (decimal)wCreditDay - (wDaysPassed ?? 0);
            }
            set {
                _wExpriedDay = value;
            }
        }
    }
}