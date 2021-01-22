using RollsMary.Data.DataContext.MasterContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Master {
    [DataContract]
    public class GetTeamTargetSetRp :BaseListRp{
        [DataMember]
        public List<GetTeamTargetSetResult> wLst { get; set; }
    }
}