using RollsMary.Data.DataContext.AgentContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {

    [DataContract]
    public class GetChipTranRp: BaseListRp  {

        [DataMember]
        public List<GetChipTranResult> wLst { get; set; }
    }
}