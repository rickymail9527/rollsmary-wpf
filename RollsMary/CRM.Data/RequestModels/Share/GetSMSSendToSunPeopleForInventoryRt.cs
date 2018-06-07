using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Share {
    [DataContract]
    public class GetSMSSendToSunPeopleForInventoryRt : BaseRt {
        [DataMember]
        public string pReqAgentCodeIn { get; set; }
    }
}
