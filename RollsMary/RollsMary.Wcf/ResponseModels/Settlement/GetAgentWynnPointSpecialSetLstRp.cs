using RollsMary.Data.DataContext.SUNERP.SettlementDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;


namespace RollsMary.Wcf.ResponseModels.Settlement
{
    [DataContract]
    public class GetAgentWynnPointSpecialSetLstRp: BaseListRp
    {
        [DataMember]
        public List<GetAgentWynnPointSpecialSetLstResult> wAWPoint_SpecialSetLst { get; set; }
    }
}