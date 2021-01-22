using RollsMary.Data.DataContext.BPlayDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.BPlay {
    [DataContract]
    public class GetTransferAllTran_BPlayRp : BaseListRp {
        [DataMember]
        public List<GetTransferAllTran_BPlayResult> wLst { get; set; }
    }
}