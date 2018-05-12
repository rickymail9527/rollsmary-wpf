using RollsMary.Data.DataContext.OthersContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Others {
    [DataContract]
    public class GetShiftUserLstRp : BaseListRp {

        [DataMember]
        public List<GetShiftUserLstResult> wLst { get; set; }
    }
}