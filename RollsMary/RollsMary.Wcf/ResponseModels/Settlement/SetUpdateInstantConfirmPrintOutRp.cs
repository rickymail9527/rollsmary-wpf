using RollsMary.Data.DataContext.SettlementContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Settlement {
    [DataContract]
    public class SetUpdateInstantConfirmPrintOutRp : BaseListRp {
        [DataMember]
        public List<SetUpdateInstantConfirmPrintOutResult> wLst { get; set; }
    }
}