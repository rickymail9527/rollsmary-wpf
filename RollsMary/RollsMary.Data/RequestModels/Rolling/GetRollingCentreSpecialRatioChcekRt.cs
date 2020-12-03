using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Rolling {

    [DataContract]
    public class GetRollingCentreSpecialRatioCheckRt : BaseListRt {


        [DataMember]
        public string pAgentCodeIn { get; set; }

    }
}