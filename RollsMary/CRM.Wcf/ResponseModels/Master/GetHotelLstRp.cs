using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Master {
    [DataContract]
    public class GetHotelLstRp : BaseRp {
        [DataMember]
        public List<GetHotelLstResult> wLst { get; set; }
    }
}