using RollsMary.Data.DataContext.SettlementContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Settlement {
    [DataContract]
    public class GetRollingAgentForMonthlyAdjustRp : BaseListRp {
        [DataMember]
        public List<GetRollingAgentForMonthlyAdjustResult> wLst { get; set; }
    }
}