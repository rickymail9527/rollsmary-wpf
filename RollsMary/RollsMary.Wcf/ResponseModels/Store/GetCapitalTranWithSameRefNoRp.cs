using RollsMary.Data.DataContext.StoreContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Store {
    [DataContract]
    public class GetCapitalTranWithSameRefNoRp : BaseListRp {
        [DataMember]
        public List<GetCapitalTranWithSameRefNoResult> wLst { get; set; }
    }
}