using RollsMary.Data.DataContext.BaseContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Base {

    [DataContract]
    public class GetAgentAuthList_ByCNameRp : BaseListRp {

        [DataMember]
        public List<GetAgentAuthList_ByCNameResult> wLst { get; set; }
    }
}