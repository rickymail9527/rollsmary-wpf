using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.AccountingContext {
    public partial class GetGlVouImageListResult {
        [DataMember]
        public int wRecordState {
            get;
            set;
        }
    }
}
