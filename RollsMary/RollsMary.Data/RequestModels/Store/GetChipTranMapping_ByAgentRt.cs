using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Store {
    public class GetChipTranMapping_ByAgentRt : BaseListRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pCurrCode { get; set; }

        [DataMember]
        public string pType { get; set; }
    }
}
