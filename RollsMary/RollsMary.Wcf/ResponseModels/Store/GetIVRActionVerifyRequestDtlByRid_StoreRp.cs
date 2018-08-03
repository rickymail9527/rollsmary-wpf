using RollsMary.Data.DataContext.StoreContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Store {

    [DataContract]
    public class GetIVRActionVerifyRequestDtlByRid_StoreRp : BaseListRp {
        [DataMember]
        public List<GetIVRActionVerifyRequestDtlByRid_StoreResult> wLst { get; set; }
    }
}