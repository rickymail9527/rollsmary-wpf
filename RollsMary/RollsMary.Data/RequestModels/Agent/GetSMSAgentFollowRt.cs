using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {

    [DataContract]
    public class GetSMSAgentFollowRt : BaseListRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pSmsType { get; set; }

        [DataMember]
        public long pReferRid { get; set; }

        [DataMember]
        public string pDepartment { get; set; }

        [DataMember]
        public string pIsMainInCharge { get; set; }

    }
}