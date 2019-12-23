using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Share {
    [DataContract]
    public class GetFollowUsrToSunPeopleRt : BaseRt {
        [DataMember]
        public string pAgentCodeIn { get; set; }
    }
}
