using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {
    [DataContract]
    public class GetAgentAppsAuthAccessRp : BaseRp {
        [DataMember]
        public string wResult { get; set; }
    }



}
