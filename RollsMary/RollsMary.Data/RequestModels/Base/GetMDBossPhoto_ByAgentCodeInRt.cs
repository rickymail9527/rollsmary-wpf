using System.Runtime.Serialization;


namespace RollsMary.Data.RequestModels.Base {
    public class GetMDBossPhoto_ByAgentCodeInRt : BaseListRt {
        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public char? pSizeType { get; set; }
    }
}
