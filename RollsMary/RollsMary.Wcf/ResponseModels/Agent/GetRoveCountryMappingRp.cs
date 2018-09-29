using RollsMary.Data.DataContext.AgentContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {

    [DataContract]
    public class GetRoveCountryMappingRp : BaseListRp  {

        [DataMember]
        public List<GetRoveCountryMappingResult> wLst { get; set; }
    }
}