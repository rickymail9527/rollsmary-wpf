using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Share {
    public class GetSMSSendToSunPeopleRt : BaseListRt {
        [DataMember]
        public string pReqAgentCodeIn { get; set; }
    }
}
