using RollsMary.Data.DataContext.SettlementContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Settlement {
    [DataContract]
    public class GetSpecialIOUTran_ByRefNoTypeRp : BaseListRp {
        [DataMember]
        public List<GetSpecialIOUTran_ByRefNoTypeResult> wLst { get; set; }
    }
}