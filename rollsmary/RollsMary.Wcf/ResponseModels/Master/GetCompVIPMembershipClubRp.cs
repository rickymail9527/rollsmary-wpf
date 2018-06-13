using RollsMary.Data.DataContext.MasterContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Master {
    [DataContract]
    public class GetCompVIPMembershipClubRp : BaseListRp {
        [DataMember]
        public List<GetCompVIPMembershipClubResult> wLst { get; set; }
    }
}