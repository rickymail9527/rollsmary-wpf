using RollsMary.Data.DataContext.MarketingContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;


namespace RollsMary.Data.RequestModels.Marketing {
    [DataContract]
    public class SetKPIRoleCommSetRt : BaseRt {

        [DataMember]
        public List<GetKPIRoleCommSetResult> pData { get; set; }

    }
}
