
using System.Runtime.Serialization;

namespace RollsMary.Share.Models {
    [DataContract]
    public  class OpCodeKeyModel {
        [DataMember]
        public string wKey { get; set; }
    }
}
