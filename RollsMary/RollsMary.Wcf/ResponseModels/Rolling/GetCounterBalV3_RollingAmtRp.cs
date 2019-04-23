using RollsMary.Data.DataContext.RollingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;


namespace RollsMary.Wcf.ResponseModels.Rolling {
    [DataContract]
    public class GetCounterBalV3_RollingAmtRp : BaseListRp {
        [DataMember]
        public List<GetCounterBalV3_RollingAmtResult> wLst { get; set; }
    }
}