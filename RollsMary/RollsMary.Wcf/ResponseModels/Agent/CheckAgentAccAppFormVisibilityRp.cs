using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {
    [DataContract]
    public class CheckAgentAccAppFormVisibilityRp : BaseRp {
        [DataMember]
        public string wAccAppFormVisibility { get; set; }
    }



}
