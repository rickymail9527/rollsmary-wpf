using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Master {
    [DataContract]
    public class SetShiftHandoverRp : BaseRp {
        [DataMember]
        public List<SetShiftHandoverResult> wLst { get; set; }
    }
}