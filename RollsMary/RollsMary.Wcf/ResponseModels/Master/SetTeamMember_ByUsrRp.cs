using RollsMary.Data.DataContext.MasterContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Master {
    [DataContract]
    public class SetTeamMember_ByUsrRp : BaseListRp {
        [DataMember]
        public List<SetTeamMember_ByUsrResult> wLst { get; set; }

    }
}