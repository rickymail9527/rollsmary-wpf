using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.AccountingContext {
    public partial class GetGlCoaLstResult {
        [DataMember]
        public int wRecordState {
            get;
            set;
        }
    }
}
