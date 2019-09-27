using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Master {

    [DataContract]
    public class SetShowTicketPriceRp : BaseListRp {

        [DataMember]
        public List<SetShowTicketPriceResult> wLst { get; set; }
    }
}