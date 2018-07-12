using RollsMary.Data.DataContext.PlaceContext;
using System.Collections.Generic;
using System.Runtime.Serialization;


namespace RollsMary.Wcf.ResponseModels.Place {
    [DataContract]
    public class GetAgentTypeRatioRp : BaseListRp {
        [DataMember]
        public List<GetAgentTypeRatioResult> wLst { get; set; }
    }
}