using RollsMary.Data.DataContext.BaseContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Base {
    [DataContract]
    public class GetTeamMemberList_MDDRp : BaseListRp {
        [DataMember]
        public List<GetTeamMemberList_MDDResult> wLst { get; set; }
    }
}