using System.Runtime.Serialization;
// 2.1	Get Agent Summary
namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]
    public class LIMO_GetAgentRt {       
        [DataMember]
        public string agent_code { get; set; }
    }

}
