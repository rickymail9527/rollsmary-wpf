using RollsMary.Data.DataContext.SUNERP.StoreContext;
using System.Collections.Generic;
using System.Runtime.Serialization;
namespace RollsMary.Wcf.ResponseModels.Store {
    [DataContract]
    public class GetBlackListInfoByMatchKeyRp : BaseListRp {
        [DataMember]
        public List<GetBlackListInfoByMatchKeyResult> wLst { get; set; }
    }
}