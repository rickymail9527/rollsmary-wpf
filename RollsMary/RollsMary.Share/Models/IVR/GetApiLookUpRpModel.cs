using System.Runtime.Serialization;

namespace RollsMary.Share.Models {
    [DataContract]
    public class GetApiLookUpRpModel {
        [DataMember]
        public string wDialCode { get; set; }

        [DataMember]
        public string wTel { get; set; }

        [DataMember]
        public string wAgentCodeIn { get; set; }

        [DataMember]
        public string wExten { get; set; }

        [DataMember]
        public string wStatus { get; set; }

        [DataMember]
        public int wCode { get; set; }

        [DataMember]
        public string wMessage { get; set; }
    }
}
