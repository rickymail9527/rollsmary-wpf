using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Telebet {
    [DataContract]
    public class GetPitLocationRt : OnlyBaseRt {
        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public string pCageCodeIn { get; set; }
        [DataMember]
        public char pRecStatus { get; set; }
    }
}
