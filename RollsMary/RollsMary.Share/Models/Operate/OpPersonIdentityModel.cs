using System.Runtime.Serialization;

namespace RollsMary.Share.Models.Operate {
    [DataContract]
    public class OpPersonIdentityModel {

        [DataMember]
        public string FaceId { get; set; }

        [DataMember]
        public string person_guid { get; set; }
        [DataMember]
        public string name { get; set; }
        [DataMember]
        public int photo_cnt { get; set; }
    }
}
