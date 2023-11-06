using System.Runtime.Serialization;
namespace RollsMary.Wcf.ResponseModels.Agent {
    [DataContract]
    public class SetAgentAppsAuthAccessRp : BaseRp {
        [DataMember]
        public string wResult { get; set; }
    }
}
