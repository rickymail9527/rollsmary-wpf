using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Master {
    [DataContract]
    public class GetHotelRequestDtlByRidRp : BaseRp {
        [DataMember]
        public List<GetHotelRequestDtlByRidResult> wLst { get; set; }
    }
}