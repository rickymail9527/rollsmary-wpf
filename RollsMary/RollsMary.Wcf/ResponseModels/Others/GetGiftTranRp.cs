using RollsMary.Data.DataContext.OthersContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Others {
    [DataContract]
    public class GetGiftTranRp : BaseListRp {
        [DataMember]
        public List<GetGiftTranResult> wLst { get; set; }
    }
}