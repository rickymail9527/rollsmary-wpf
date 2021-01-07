using RollsMary.Data.DataContext.MasterContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Master {
    [DataContract]
    public class GetAgentCategoryLstRp : BaseListRp {

        [DataMember]
        public List<GetAgentCategoryLstResult> wLst { get; set; }
    }
}