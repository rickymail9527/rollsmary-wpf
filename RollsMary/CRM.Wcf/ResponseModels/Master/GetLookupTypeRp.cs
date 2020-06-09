using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Master {
    [DataContract]
    public class GetLookUpTypeRp : BaseRp {
        [DataMember]
        public List<GetLookUpTypeResult> wLst { get; set; }
    }
}