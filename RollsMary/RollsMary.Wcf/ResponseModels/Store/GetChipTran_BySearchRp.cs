using RollsMary.Data.DataContext.StoreContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Store {
    [DataContract]
    public class GetChipTran_BySearchRp:BaseListRp {
        [DataMember]
        public List<GetChipTran_BySearchResult> wLst { get; set; }
    }
}
