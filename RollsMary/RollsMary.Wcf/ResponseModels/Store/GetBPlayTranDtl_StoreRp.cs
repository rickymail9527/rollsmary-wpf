using RollsMary.Data.DataContext.StoreContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Store {

    [DataContract]
    public class GetBPlayTranDtl_StoreRp : BaseListRp {

        [DataMember]
        public List<GetBPlayTranDtl_StoreResult> wLst { get; set; }
    }
}