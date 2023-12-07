using RollsMary.Data.DataContext.BaseContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Base {

    [DataContract]
    public class GetMDAgentList_MDD_V2Rp : BaseListRp {

        [DataMember]
        public List<GetMDAgentList_MDD_V2Result> wLst { get; set; }
    }
}