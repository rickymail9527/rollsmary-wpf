using System.Collections.Generic;
using System.Runtime.Serialization;
using RollsMary.Data.DataContext.StoreContext;

namespace RollsMary.Wcf.ResponseModels.Store {

    [DataContract]
    public class GetIOUOutstandingByAgent_IOUStoreRp : BaseListRp {

        [DataMember]
        public List<GetIOUOutstandingByAgent_IOUStoreResult> wLst { get; set; }
    }
}