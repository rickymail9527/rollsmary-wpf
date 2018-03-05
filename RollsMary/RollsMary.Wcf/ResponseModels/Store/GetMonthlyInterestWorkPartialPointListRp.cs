using System.Collections.Generic;
using System.Runtime.Serialization;
using RollsMary.Data.DataContext.StoreContext;

namespace RollsMary.Wcf.ResponseModels.Store {

    [DataContract]
    public class GetMonthlyInterestWorkPartialPointListRp : BaseListRp {

        [DataMember]
        public List<GetMonthlyInterestWorkPartialPointListResult> wLst { get; set; }
    }
}