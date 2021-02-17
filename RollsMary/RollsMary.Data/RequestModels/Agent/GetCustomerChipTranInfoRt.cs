using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {

    [DataContract]
    public class GetCustomerChipTranInfoRt : BaseListRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }
    }
}