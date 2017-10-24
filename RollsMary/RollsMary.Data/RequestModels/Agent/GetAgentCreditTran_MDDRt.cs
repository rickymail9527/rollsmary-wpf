using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {
    public class GetAgentCreditTran_MDDRt : BaseListRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }

    }
}
