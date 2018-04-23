using RollsMary.Data.DataContext.MasterContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Master {
    [DataContract]
    public class GetAgentCategoryLst_ByAgentCodeInRp : BaseListRp {
        [DataMember]
        public List<GetAgentCategoryLst_ByAgentCodeInResult> wLst { get; set; }

    }
}