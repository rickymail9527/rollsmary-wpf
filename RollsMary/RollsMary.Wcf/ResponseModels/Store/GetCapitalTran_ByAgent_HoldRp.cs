using RollsMary.Data.DataContext.StoreContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Store {
    [DataContract]
    public class GetCapitalTran_ByAgent_HoldRp : BaseListRp{
        [DataMember]
        public List<GetCapitalTran_ByAgent_HoldResult> wLst { get; set; }
    }
}