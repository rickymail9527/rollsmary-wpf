using RollsMary.Data.DataContext.MasterContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Master {
    [DataContract]
    public class GetTeamMemberListRp : BaseListRp {
        [DataMember]
        public List<GetTeamMemberListResult> wLst { get; set; }
    }
}