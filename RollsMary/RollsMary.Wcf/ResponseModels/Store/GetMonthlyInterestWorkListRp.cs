using System.Collections.Generic;
using System.Runtime.Serialization;
using RollsMary.Data.DataContext.StoreContext;

namespace RollsMary.Wcf.ResponseModels.Store {

    [DataContract]
    public class GetMonthlyInterestWorkListRp : BaseListRp {

        [DataMember]
        public List<GetMonthlyInterestWorkListResult> wLst { get; set; }
    }
}