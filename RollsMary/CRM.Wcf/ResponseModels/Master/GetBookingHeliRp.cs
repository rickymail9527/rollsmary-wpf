using CRM.Data.DataContext.MasterDataContext;
using CRM.Wcf.ResponseModels;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class GetBookingHeliRp : BaseListRp {
        [DataMember]
        public List<GetBookingHeli_MasterResult> wLst { get; set; }
    }

}