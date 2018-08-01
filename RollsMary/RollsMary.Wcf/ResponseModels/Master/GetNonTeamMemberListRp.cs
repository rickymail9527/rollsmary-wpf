using RollsMary.Data.DataContext.MasterContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Master {
    [DataContract]
    public class GetNonTeamMemberListRp : BaseListRp {
        [DataMember]
        public List<GetNonTeamMemberListResult> wLst { get; set; }

    }
}