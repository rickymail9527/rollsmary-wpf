using RollsMary.Data.DataContext.OthersContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Others {

    [DataContract]
    public class SetShiftUserLstRp : BaseListRp {
        [DataMember]
        public List<SetShiftUserLstResult> wLst { get; set; }
    }

}