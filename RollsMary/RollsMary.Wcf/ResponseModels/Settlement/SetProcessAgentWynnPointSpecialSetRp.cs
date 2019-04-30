using RollsMary.Data.DataContext.SUNERP.SettlementDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Settlement
{
    [DataContract]
    public class SetProcessAgentWynnPointSpecialSetRp: BaseRp
    {
        [DataMember]
        public SetProcessAgentWynnPointSpecialSetResult wSetResult { get; set; }
    }
}