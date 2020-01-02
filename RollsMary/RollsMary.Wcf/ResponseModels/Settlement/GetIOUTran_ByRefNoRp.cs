using RollsMary.Data.DataContext.SettlementContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Settlement {
    [DataContract]
    public class GetIOUTran_ByRefNoRp : BaseListRp {
        [DataMember]
        public List<GetIOUTran_ByRefNoResult> wLst { get; set; }
    }
}