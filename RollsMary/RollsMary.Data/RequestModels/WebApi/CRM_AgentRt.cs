using System.Runtime.Serialization;
// AccountOverview2015
// AccountPointBal2015
// Account&Contact2015
namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]
    public class CRM_AgentRt {
        [DataMember]
        public string AgentId { get; set; }
        [DataMember]
        public string AgentCode { get; set; }
    }

}
