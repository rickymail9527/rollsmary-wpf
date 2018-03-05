using RollsMary.Data.DataContext.OthersContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Others {
    [DataContract]
    public class GetGift_ByGiftTypeRp : BaseListRp {
        [DataMember]
        public List<GetGift_ByGiftTypeResult> wLst { get; set; }
    }
}