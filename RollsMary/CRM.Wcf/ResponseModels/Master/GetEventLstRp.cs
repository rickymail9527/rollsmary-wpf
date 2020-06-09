using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Master {
    [DataContract]
    public class GetEventLstRp : BaseRp {
        [DataMember]
        public List<GetEventLstResult> wLst { get; set; }
    }
}