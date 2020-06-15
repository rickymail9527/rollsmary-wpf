using CRM.Data.DataContext.ShareContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Share {
    [DataContract]
    public class GetTravelPackageListRp : BaseRp {
        [DataMember]
        public List<GetTravelPackageListResult> wLst { get; set; }
    }
}