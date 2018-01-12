using RollsMary.Data.DataContext.BaseContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Base {

    [DataContract]
    public class GetAgentInfoForRollingUCRp : BaseListRp {

        [DataMember]
        public List<GetAgentInfoForRollingResult> wLst { get; set; }
    }
}