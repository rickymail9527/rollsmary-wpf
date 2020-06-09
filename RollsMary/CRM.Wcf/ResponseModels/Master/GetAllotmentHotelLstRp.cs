using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Master {
    [DataContract]
    public class GetAllotmentHotelLstRp : BaseRp {
        [DataMember]
        public List<GetAllotmentHotelLstResult> wLst { get; set; }
    }
}