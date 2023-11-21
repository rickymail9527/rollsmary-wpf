using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Master {

    [DataContract]
    public class SetTicketCollectionPointRp : BaseListRp {

        [DataMember]
        public List<SetTicketCollectionPointResult> wLst { get; set; }
    }
}