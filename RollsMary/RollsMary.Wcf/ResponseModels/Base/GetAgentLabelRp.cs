using System.Collections.Generic;
using System.Runtime.Serialization;
using RollsMary.Data.DataContext.BaseContext;

namespace RollsMary.Wcf.ResponseModels.Base {

    [DataContract]
    public class GetAgentLabelRp : BaseListRp {

        [DataMember]
        public List<GetAgentLabelResult> wLst { get; set; }
    }
}