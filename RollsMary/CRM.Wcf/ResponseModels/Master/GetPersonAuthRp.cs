using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Master {
    [DataContract]
    public class GetPersonAuthRp : BaseListRp {
        [DataMember]
        public List<GetPersonAuth_MasterResult> wLst { get; set; }
    }
}