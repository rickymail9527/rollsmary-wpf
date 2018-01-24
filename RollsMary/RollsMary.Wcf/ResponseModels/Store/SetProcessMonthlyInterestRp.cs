using System.Collections.Generic;
using System.Runtime.Serialization;
using RollsMary.Data.DataContext.StoreContext;

namespace RollsMary.Wcf.ResponseModels.Store {

    [DataContract]
    public class SetProcessMonthlyInterestRp : BaseListRp {

        [DataMember]
        public List<SetProcessMonthlyInterestResult> wLst { get; set; }
    }
}