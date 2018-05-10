using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Master {
    [DataContract]
    public class GetEventRp : BaseListRp {

        [DataMember]
        public List<GetEventResult> wLst { get; set; }
    }
}