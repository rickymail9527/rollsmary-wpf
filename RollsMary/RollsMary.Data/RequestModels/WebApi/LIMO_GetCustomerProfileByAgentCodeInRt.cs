using System.Runtime.Serialization;
//1.4 1.2   Get Customer Profile By Agent Code In
namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]
    public class LIMO_GetCustomerProfileByAgentCodeInRt {
        [DataMember]
        public string agent_codein { get; set; }
        [DataMember]
        public string agent_code { get; set; }
    }
}
