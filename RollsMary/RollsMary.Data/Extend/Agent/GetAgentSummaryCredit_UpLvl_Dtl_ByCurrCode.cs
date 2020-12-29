using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.AgentContext {

    public partial class GetAgentSummaryCredit_UpLvl_Dtl_ByCurrCodeResult {
        private decimal _wDaysLeft;

        //[DataMember]
        //public decimal wRealOutStanding { get; set; }

        //[DataMember]
        //public decimal wRealDeduction { get; set; }

        [DataMember]
        public decimal wDaysLeft {
            get {
                return (decimal)wCreditDay - (wDaysPassed ?? 0);
            }
            set {
                _wDaysLeft = value;
            }
        }
    }
}