using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Master {

    [DataContract]
    public class GetTravelAgencyRp : BaseListRp
    {

        [DataMember]
        public List<GetTravelAgencyResult> wLst { get; set; }
    }
}