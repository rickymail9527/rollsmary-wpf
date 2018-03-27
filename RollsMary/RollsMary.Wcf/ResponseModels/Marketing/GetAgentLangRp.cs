using RollsMary.Data.DataContext.MarketingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Markerting {

    [DataContract]
    public class GetAgentLangRp : BaseListRp {

        [DataMember]
        public List<GetAgentLangResult> wLst { get; set; }
    }
}