using RollsMary.Data.DataContext.BaseContext;
using System.Runtime.Serialization;
using System.Collections.Generic;

namespace RollsMary.Wcf.ResponseModels.Base {

    [DataContract]
    public class SetAgentLockRp : BaseListRp {

        [DataMember]
        public List<SetAgentLockResult> wLst { get; set; }
    }
}