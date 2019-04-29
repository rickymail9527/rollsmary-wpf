using RollsMary.Data.DataContext.PitPadContext;
using System.Collections.Generic;
using System.Runtime.Serialization;


namespace RollsMary.Wcf.ResponseModels.PitPad {
    [DataContract]
    public class GetAgentTypeRatioRp : BaseListRp {
        [DataMember]
        public List<GetAgentTypeRatioResult> wLst { get; set; }
    }
}