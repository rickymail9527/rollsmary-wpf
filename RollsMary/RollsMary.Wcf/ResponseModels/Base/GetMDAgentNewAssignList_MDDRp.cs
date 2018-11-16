using RollsMary.Data.DataContext.BaseContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Base {

    [DataContract]
    public class GetMDAgentNewAssignList_MDDRp : BaseListRp {

        [DataMember]
        public List<GetMDAgentNewAssignList_MDDResult> wLst { get; set; }
    }
}