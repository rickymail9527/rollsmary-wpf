using RollsMary.Data.DataContext.AgentContext;
using System.Collections.Generic;
using System.Runtime.Serialization;


namespace RollsMary.Wcf.ResponseModels.Agent {

    [DataContract]
    public class GetAdviceLstRp : BaseListRp {

        [DataMember]
        public List<GetAdviceLstResult> wLst { get; set; }
    }
}