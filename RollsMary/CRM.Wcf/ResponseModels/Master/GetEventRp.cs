using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Master {
    [DataContract]
    public class GetEventRp : BaseRp {
        [DataMember]
        public List<GetEventResult> wLst { get; set; }
    }
}