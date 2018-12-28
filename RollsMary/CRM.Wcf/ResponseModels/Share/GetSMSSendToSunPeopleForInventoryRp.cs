using CRM.Data.DataContext.ShareContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Share {
    [DataContract]
    public class GetSMSSendToSunPeopleForInventoryRp : BaseRp {
        [DataMember]
        public List<GetSMSSendToSunPeopleForInventoryResult> wLst { get; set; }
    }
}