using System.Runtime.Serialization;


namespace RollsMary.Data.DataContext.AccountingContext {
    public partial class GetVouDtlResult {
        [DataMember]
        public int wRecordState {
            get;
            set;
        }
    }
}
