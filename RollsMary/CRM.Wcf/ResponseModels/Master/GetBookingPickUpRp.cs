using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Master {
    [DataContract]
    public class GetBookingPickUpRp : BaseListRp {
        [DataMember]
        public List<GetBookingPickUp_MasterResult> wLst { get; set; }
    }

}