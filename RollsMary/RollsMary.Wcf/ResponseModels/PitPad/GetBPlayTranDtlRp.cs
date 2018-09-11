using RollsMary.Data.DataContext.PitPadContext;

using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.PitPad {

    [DataContract]
    public class GetBPlayTranDtlRp : BaseListRp {

        [DataMember]
        public List<GetBPlayTranDtl_PLACEResult> wLst { get; set; }
    }
}