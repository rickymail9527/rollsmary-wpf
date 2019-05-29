using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Master {

    [DataContract]
    public class GetServiceCounterRp : BaseListRp
    {

        [DataMember]
        public List<GetServiceCounterResult> wLst { get; set; }
    }
}