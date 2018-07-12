using RollsMary.Data.DataContext.RollingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Rolling {

    [DataContract]
    public class GetCardCodeV2Rp : BaseListRp {

        [DataMember]
        public List<GetCardCodeV2Result> wLst { get; set; }
    }
}