using RollsMary.Data.DataContext.MarketingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;


namespace RollsMary.Data.RequestModels.Marketing {
    [DataContract]
    public class SetRoleTargetSetRt : BaseListRt {
        [DataMember]
        public List<GetRoleTargetDtlResult> pData { get; set; }
    }
}
