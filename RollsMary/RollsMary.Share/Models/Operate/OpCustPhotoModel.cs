using System.Runtime.Serialization;

namespace RollsMary.Share.Models {
    [DataContract]
    public class OpCustPhotoModel {
        [DataMember]
        public long CustomerID { get; set; }
        [DataMember]
        public byte[] Photo { get; set; }
    }
}
