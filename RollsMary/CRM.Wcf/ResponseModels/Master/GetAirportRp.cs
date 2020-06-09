using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Master {
    [DataContract]
    public class GetAirportRp : BaseRp {
        [DataMember]
        public List<GetAirportForMasterResult> wLst { get; set; }
    }
}