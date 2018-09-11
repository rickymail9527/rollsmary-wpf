using RollsMary.Data.DataContext.PitPadContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.PitPad {

    [DataContract]
    public class GetCurrListRp : BaseRp {

        [DataMember]
        public List<GetCurrListResult> wLst { get; set; }
    }
}