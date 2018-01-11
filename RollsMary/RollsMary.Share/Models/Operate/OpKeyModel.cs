
using System.Runtime.Serialization;

namespace RollsMary.Share.Models {
    [DataContract]
    public class OpKeyModel {
        [DataMember]
        public long RowID { get; set; }
    }
}
