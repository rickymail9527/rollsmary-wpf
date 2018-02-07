using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Master {

    [DataContract]
    public class GetAirportRp : BaseListRp
    {

        [DataMember]
        public List<GetAirportResult> wLst { get; set; }
    }
}