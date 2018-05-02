using RollsMary.Data.DataContext.MasterContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Master {

    [DataContract]
    public class SetTeamRp : BaseListRp {

        [DataMember]
        public List<SetTeamResult> wLst { get; set; }
    }
}