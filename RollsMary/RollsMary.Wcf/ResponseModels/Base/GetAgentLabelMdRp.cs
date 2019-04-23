using System.Collections.Generic;
using System.Runtime.Serialization;
using RollsMary.Data.DataContext.BaseContext;

namespace RollsMary.Wcf.ResponseModels.Base {
    [DataContract]
    public class GetAgentLabelMDRp : BaseListRp {
        [DataMember]
        public List<GetAgentLabel_MDResult> wLst { get; set; }
    }
}