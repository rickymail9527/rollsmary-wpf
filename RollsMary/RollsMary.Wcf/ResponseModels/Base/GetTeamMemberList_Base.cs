using RollsMary.Data.DataContext.BaseContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Base {

    [DataContract]
    public class GetTeamMemberList_BaseRp : BaseListRp {

        [DataMember]
        public List<GetTeamMemberList_BaseResult> wLst { get; set; }
    }
}