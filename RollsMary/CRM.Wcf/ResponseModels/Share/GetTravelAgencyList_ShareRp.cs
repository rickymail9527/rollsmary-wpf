using CRM.Data.DataContext.ShareContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Share {
    [DataContract]
    public class GetTravelAgencyList_ShareRp : BaseRp {
        [DataMember]
        public List<GetTravelAgencyList_ShareResult> wLst { get; set; }
    }
}