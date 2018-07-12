using RollsMary.Data.DataContext.MasterContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Master {
    [DataContract]
    public class GetTeamLst_ByUsrRp : BaseListRp {
        [DataMember]
        public List<GetTeamLst_ByUsrResult> wLst { get; set; }

    }
}