using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Master {

    [DataContract]
    public class GetPreferenceTypeRp : BaseListRp {
        [DataMember]
        public List<GetPreferenceTypeResult> wLst { get; set; }
    }
}