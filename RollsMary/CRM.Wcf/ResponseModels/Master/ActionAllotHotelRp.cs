using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Master {

    [DataContract]
    public class ActionAllotHotelRp : BaseRp {
        [DataMember]
        public List<ActionAllotmentHotelResult> wLst { get; set; }

        [DataMember]
        public long wAllotmentHotelRid { get; set; }
    }
}