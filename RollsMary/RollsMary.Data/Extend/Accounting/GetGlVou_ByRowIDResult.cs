using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.AccountingContext {
    public partial class GetGlVou_ByRowIDResult {
        [DataMember]
        public int wRecordState {
            get;
            set;
        }
    }
}
