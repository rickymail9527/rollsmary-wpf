using CRM.Data.DataContext.MasterDataContext;
using System;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class GetBookingPrivatePlaneRt : BaseListRt {
        [DataMember]
        public string pBookingStatus { get; set; }

        [DataMember]
        public string pLangCd { get; set; }

        [DataMember]
        public long pBookingRid { get; set; }

        [DataMember]
        public Int64 pTravelPackageRid { get; set; }

        [DataMember]
        public string pTravelPackageStatus { get; set; }

        [DataMember]
        public long? pBookingPrivatePlaneRid { get; set; }

        [DataMember]
        public List<GetBookingPrivatePlane_MasterResult> pLst { get; set; }

    }
}


