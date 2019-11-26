using System.Runtime.Serialization;


namespace RollsMary.Data.RequestModels.Place {
    public class GetMDBossPhoto_ByAgentCodeInRt : BaseListRt {
        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public char? pSizeType { get; set; }
    }
}
