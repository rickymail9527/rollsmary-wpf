using RollsMary.Data.DataContext.SettlementContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Settlement {

    public class SetProcessRollingAgentForMonthlyAdjustRt : BaseRt {

        [DataMember]
        public List<GetRollingAgentForMonthlyAdjustResult> pData { get; set; }
    }
}