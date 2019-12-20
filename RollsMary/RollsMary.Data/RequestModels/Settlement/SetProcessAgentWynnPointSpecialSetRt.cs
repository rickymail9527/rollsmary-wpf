using RollsMary.Data.DataContext.SUNERP.SettlementDataContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;


namespace RollsMary.Data.RequestModels.Settlement
{
    [DataContract]
    public class SetProcessAgentWynnPointSpecialSetRt : BaseListRt
    {
        [DataMember]
        public List<RollsMary.Data.DataContext.SUNERP.SettlementDataContext.GetAgentWynnPointSpecialSetByRowIDResult> pData { get; set; }
        [DataMember]
        public char pReturnResultSet { get; set; }
    }
}
