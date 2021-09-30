using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Master {
    [DataContract]
    public class GetTravelPackageTypeRp : BaseListRp {

        [DataMember]
        public List<GetTravelPackageTypeResult> wLst { get; set; }
    }
}