using System.Collections.Generic;
using System.Runtime.Serialization;
using RollsMary.Data.DataContext.MasterContext;

namespace RollsMary.Wcf.ResponseModels.Master {

    [DataContract]
    public class GetInterestRateLstRp : BaseListRp {

        [DataMember]
        public List<GetInterestRateListResult> mLst { get; set; }
    }
}