using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Master {
    [DataContract]
    public class GetLookUpLstRp : BaseRp {
        [DataMember]
        public List<GetLookUpLstResult> wLst { get; set; }
    }
}