using System.Collections.Generic;
using System.Runtime.Serialization;
using RollsMary.Data.DataContext.BaseContext;

namespace RollsMary.Wcf.ResponseModels.Base {

    [DataContract]
    public class GetAgentSubLevelList_ByAgentCodeInRp : BaseListRp {

        [DataMember]
        public List<GetAgentSubLevelList_ByAgentCodeInResult> wLst { get; set; }
    }
}