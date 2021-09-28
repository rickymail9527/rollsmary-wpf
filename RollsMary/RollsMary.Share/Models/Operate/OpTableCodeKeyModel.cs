
using System.Runtime.Serialization;

namespace RollsMary.Share.Models {
    [DataContract]
    public class OpTableCodeKeyModel : OpCodeKeyModel {
        [DataMember]
        public string wTableName { get; set; }
    }
}
