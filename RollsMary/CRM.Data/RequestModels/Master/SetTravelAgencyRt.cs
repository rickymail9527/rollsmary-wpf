using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class SetTravelAgencyRt : BaseListRt
    {

        [DataMember]
        public List<SetTravelAgencyResult> pLst { get; set; }
        

    }
}