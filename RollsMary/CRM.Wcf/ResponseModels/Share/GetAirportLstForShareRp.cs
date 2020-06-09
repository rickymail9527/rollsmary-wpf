using CRM.Data.DataContext.ShareContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Share {
    [DataContract]
    public class GetAirportLstForShareRp : BaseRp {
        [DataMember]
        public List<GetAirportLstForShareResult> wLst { get; set; }
    }
}