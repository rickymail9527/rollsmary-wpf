
using System.Runtime.Serialization;

namespace RollsMary.Share.Models {
    [DataContract]
    public class OpRefNoModel {
        [DataMember]
        public string wRefNo { get; set; }
    }
}
