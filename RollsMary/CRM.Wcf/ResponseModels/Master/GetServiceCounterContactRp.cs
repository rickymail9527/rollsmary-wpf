using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Master {

    [DataContract]
    public class GetServiceCounterContactRp : BaseListRp
    {

        [DataMember]
        public List<GetServiceCounterContactResult> wLst { get; set; }
    }
}