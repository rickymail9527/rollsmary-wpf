using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class SetTicketCollectionPointRt : BaseListRt
    {

        [DataMember]
        public List<SetTicketCollectionPointResult> pLst { get; set; }
        

    }
}