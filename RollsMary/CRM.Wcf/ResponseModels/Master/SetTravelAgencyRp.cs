using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Master {

    [DataContract]
    public class SetTravelAgencyRp : BaseListRp
    {

        [DataMember]
        public List<SetTravelAgencyResult> wLst { get; set; }
    }
}