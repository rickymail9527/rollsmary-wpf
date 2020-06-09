using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Master {
    [DataContract]
    public class GetSpaLstRp : BaseRp {
        [DataMember]
        public List<GetSpaLstResult> wLst { get; set; }
    }
}