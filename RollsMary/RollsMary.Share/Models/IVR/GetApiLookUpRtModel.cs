using System.Runtime.Serialization;

namespace RollsMary.Share.Models {
    [DataContract]
    public class GetApiLookUpRtModel {

        [DataMember]
        public string wDialCode { get; set; }

        [DataMember]
        public string wTel { get; set; }

        [DataMember]
        public string wAgentCodeIn { get; set; }
    }
}
