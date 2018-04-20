using System.Runtime.Serialization;
//  1.13   Get Agent Summary In HKD (戶口概況-折算成HKD) 
namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]
    public class SUN_GetAgentSummaryInHKDRt {
        [DataMember]
        public string agent_codein { get; set; }
        [DataMember]
        public string yearmth { get; set; }
    }
}
