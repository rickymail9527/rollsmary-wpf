using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Master {
    [DataContract]
    public class ActionAllotmentHotelRp : BaseRp {
        [DataMember]
        public long wAllotmentHotelRid { get; set; }

        [DataMember]
        public List<ActionAllotmentHotelResult> wLst { get; set; }
    }
}