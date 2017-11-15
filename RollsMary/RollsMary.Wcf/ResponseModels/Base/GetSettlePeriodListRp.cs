using System.Collections.Generic;
using System.Runtime.Serialization;
using RollsMary.Data.DataContext.BaseContext;

namespace RollsMary.Wcf.ResponseModels.Base {

    [DataContract]
    public class GetSettlePeriodListRp : BaseListRp {

        [DataMember]
        public List<GetSettlePeriodListResult> wLst { get; set; }
    }
}