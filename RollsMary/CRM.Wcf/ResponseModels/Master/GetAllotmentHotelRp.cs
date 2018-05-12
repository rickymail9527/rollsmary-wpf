using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Master {

    [DataContract]
    public class GetAllotmentHotelRp : BaseListRp {

        [DataMember]
        public List<GetAllotmentHotelResult> wLst { get; set; }
    }
}