using RollsMary.Data.DataContext.StoreContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Store {
    [DataContract]
    public class GetCapitalTran_ByAgent_FreezeRp : BaseListRp{
        [DataMember]
        public List<GetCapitalTran_ByAgent_FreezeResult> wLst { get; set; }
    }
}