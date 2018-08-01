using RollsMary.Data.DataContext.MarketingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;


namespace RollsMary.Data.RequestModels.Marketing {
    [DataContract]
    public class SetKPITeamTargetRt : BaseListRt {
        [DataMember]
        public List<GetKPITeamTargetDtlResult> pData { get; set; }
    }
}
