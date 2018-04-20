using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.CreditControlContext {

    public partial class GetCreditControlAgent_UpLvlResult {
        private decimal? _wRealDeductionMonthlyInterest;

        [DataMember]
        public decimal wTtlCreditAmt { get; set; }

        [DataMember]
        public decimal wRealMonthlyInterest { get; set; }

        [DataMember]
        public decimal wRealDLCapital { get; set; }

        [DataMember]
        public decimal wRealExpireDLCapital { get; set; }

        [DataMember]
        public decimal wTtlOutstanding { get; set; }

        [DataMember]
        public decimal wTtlOverOutstanding { get; set; }

        [DataMember]
        public decimal wTtlExpireOutstanding { get; set; }

        [DataMember]
        public decimal wTtlSettleStatusOutstanding { get; set; }

        [DataMember]
        public decimal wTtlIOUStore { get; set; }

        [DataMember]
        public decimal? wRealDeductionMonthlyInterest {
            get {
                return wMthInterestAmt - wRealMonthlyInterest;
            }
            set {
                _wRealDeductionMonthlyInterest = value;
            }
        }
    }
}