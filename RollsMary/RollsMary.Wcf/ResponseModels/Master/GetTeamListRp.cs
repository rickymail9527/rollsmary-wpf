using RollsMary.Data.DataContext.MasterContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Master {
    [DataContract]
    public class GetTeamListRp : BaseListRp {
        [DataMember]
        public List<GetTeamListResult> wLst { get; set; }

    }
}