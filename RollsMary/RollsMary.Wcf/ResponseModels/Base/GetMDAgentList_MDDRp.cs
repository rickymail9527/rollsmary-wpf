using RollsMary.Data.DataContext.BaseContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Base {

    [DataContract]
    public class GetMDAgentList_MDDRp : BaseListRp {

        [DataMember]
        public List<GetMDAgentList_MDDResult> wLst { get; set; }
    }
}