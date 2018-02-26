using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class SetShowTicketPriceRt : BaseListRt
    {
        [DataMember]
        public List<SetShowTicketPriceResult> pLst { get; set; }

    }
}