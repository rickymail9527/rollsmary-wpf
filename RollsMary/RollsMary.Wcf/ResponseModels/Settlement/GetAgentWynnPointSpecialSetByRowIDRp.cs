using RollsMary.Data.DataContext.SUNERP.SettlementDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Settlement
{
    [DataContract]
    public class GetAgentWynnPointSpecialSetByRowIDRp: BaseListRp
    {
        [DataMember]
        public GetAgentWynnPointSpecialSetByRowIDResult wAWPonitSpecialSetByRowID { get; set; }
    }
}