using RollsMary.Data.DataContext.StoreContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Store {
    [DataContract]
    public class GetCapitalTran_FreezeSourceRp : BaseListRp{
        [DataMember]
        public List<GetCapitalTran_FreezeSourceResult> wLst { get; set; }
    }
}