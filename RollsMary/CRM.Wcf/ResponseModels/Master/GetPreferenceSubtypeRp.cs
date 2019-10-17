using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Master {

    [DataContract]
    public class GetPreferenceSubtypeRp : BaseListRp {
        [DataMember]
        public List<GetPreferenceSubtypeResult> wLst { get; set; }
    }
}