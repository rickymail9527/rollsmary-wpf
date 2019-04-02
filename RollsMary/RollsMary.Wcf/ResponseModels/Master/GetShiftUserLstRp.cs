using RollsMary.Data.DataContext.MasterContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Master {

    [DataContract]
    public class GetShiftUserLstRp : BaseListRp {

        [DataMember]
        public List<GetShiftUserLstResult> wLst { get; set; }
    }
}