using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class SetAirportRt : BaseListRt
    {

        [DataMember]
        public List<SetAirportResult> pLst { get; set; }
        

    }
}