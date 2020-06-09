using CRM.Data.DataContext.ShareContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Share {
    [DataContract]
    public class GetSMSSendToSunPeopleRp : BaseRp {
        [DataMember]
        public List<GetSMSSendToSunPeopleResult> wLst { get; set; }
    }
}