using System.Runtime.Serialization;

namespace CRM.Data.DataContext.MasterDataContext {
    public partial class SetPersonRelationshipResult {
        private long _wRefRID;

        [DataMember]
        public long wRefRID {
            get { return _wRefRID; }
            set { _wRefRID = value; }
        }
    }
}
