using RollsMary.Data.DataContext.PitPadContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.PitPad {
    [DataContract]
    public class GetAgentSummary_PitPadRp : BaseRp {
        [DataMember]
        public GetAgentSummary_PitPadResult wData { get; set; }
    }
}