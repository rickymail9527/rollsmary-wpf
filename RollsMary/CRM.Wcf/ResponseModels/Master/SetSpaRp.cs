using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Master {
    [DataContract]
    public class SetSpaRp : BaseRp {
        [DataMember]
        public List<SetSpaResult> wLst { get; set; }
    }
}