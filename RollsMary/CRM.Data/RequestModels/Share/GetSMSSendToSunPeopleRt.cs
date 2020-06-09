using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Share {
    public class GetSMSSendToSunPeopleRt : BaseRt {
        [DataMember]
        public string pReqAgentCodeIn { get; set; }
    }
}
