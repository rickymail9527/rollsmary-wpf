using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.CreditControlContext {

    public partial class GetCreditControlAgent_UpLvl_DtlResult {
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