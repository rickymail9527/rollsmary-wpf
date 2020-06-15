using CRM.Data.DataContext.ShareContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Share {
    [DataContract]
    public class GetHotelLstRp : BaseRp {
        [DataMember]
        public List<GetHotelLst_ShareResult> wLst { get; set; }
    }
}