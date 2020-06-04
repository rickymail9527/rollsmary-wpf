using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {
    public class GetAgentPointExpByCompRt : BaseListRt {

        [DataMember]
        public string pYearMth { get; set; }
        [DataMember]
        public string pAgentCodeIn { get; set; }
        [DataMember]
        public string pUpLvlAgentCodeIn { get; set; }
        [DataMember]
        public string pLineGrp { get; set; }

    }
}
