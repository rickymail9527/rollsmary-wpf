using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Master {

    [DataContract]
    public class GetAllotmentHotelDtlRp : BaseListRp {

        [DataMember]
        public List<GetAllotmentHotelDtlResult> wLst { get; set; }
    }
}