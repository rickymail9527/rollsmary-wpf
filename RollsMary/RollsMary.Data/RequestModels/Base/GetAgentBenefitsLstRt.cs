using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Base {
    [DataContract]
    public class GetAgentBenefitsLstRt : BaseListRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }

    }
}