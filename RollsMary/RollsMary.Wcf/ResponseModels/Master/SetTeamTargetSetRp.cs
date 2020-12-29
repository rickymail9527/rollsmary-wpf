using RollsMary.Data.DataContext.MasterContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Master {

    [DataContract]
    public class SetTeamTargetSetRp : BaseListRp {

        [DataMember]
        public List<SetTeamTargetSetResult> wLst { get; set; }
    }
}