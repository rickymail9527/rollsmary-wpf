using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Master {

    [DataContract]
    public class GetRouteRp : BaseListRp {

        [DataMember]
        public List<GetRoute_MasterResult> wLst { get; set; }
    }
}