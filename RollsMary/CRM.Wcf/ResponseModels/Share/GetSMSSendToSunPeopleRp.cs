using CRM.Data.DataContext.ShareContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Share {
    public class GetSMSSendToSunPeopleRp : BaseListRp {

        [DataMember]
        public List<GetSMSSendToSunPeopleResult> wLst { get; set; }
    }
}