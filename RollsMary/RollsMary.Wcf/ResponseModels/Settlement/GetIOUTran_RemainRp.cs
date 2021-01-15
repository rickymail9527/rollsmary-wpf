using RollsMary.Data.DataContext.SettlementContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Settlement {
    [DataContract]
    public class GetIOUTran_RemainRp : BaseListRp {
        [DataMember]
        public List<GetIOUTran_RemainResult> wLst { get; set; }
    }
}