using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Base {

    [DataContract]
    public class GetAgentTypeCRMDashRt : BaseListRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pEndYear { get; set; }

        [DataMember]
        public string pEndMonth { get; set; }

        [DataMember]
        public int pNumOfMonth { get; set; }
    }
}