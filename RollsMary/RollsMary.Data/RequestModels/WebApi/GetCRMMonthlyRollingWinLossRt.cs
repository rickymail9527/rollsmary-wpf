using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {

    [DataContract]
    public class GetCRMMonthlyRollingWinLossRt : BaseListRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pYear { get; set; }

        [DataMember]
        public string pMonth { get; set; }
    }
}