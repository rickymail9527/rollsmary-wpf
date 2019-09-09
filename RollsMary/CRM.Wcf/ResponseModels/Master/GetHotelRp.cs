using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Master {

    [DataContract]
    public class GetHotelRp : BaseListRp {

        [DataMember]
        public List<GetHotel_MasterResult> wLst { get; set; }
    }
}