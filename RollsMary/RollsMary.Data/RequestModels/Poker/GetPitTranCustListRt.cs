using System.Runtime.Serialization;


namespace RollsMary.Data.RequestModels.Poker {
    [DataContract]
    public class GetPitTranCustListRt : BaseListRt {
        [DataMember]
        public string pAgentCodeIn { get; set; }
    }
}
