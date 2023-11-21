using RollsMary.Data.DataContext.MasterContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Master {
    [DataContract]
    public class GetTeamMemberLst_ByUsrRp : BaseListRp {
        [DataMember]
        public List<GetTeamMemberLst_ByUsrResult> wLst { get; set; }

    }
}