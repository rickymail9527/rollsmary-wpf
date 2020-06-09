using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Master {
    [DataContract]
    public class GetTravelAgencyLstRp : BaseRp {
        [DataMember]
        public List<GetTravelAgencyLstResult> wLst { get; set; }
    }
}