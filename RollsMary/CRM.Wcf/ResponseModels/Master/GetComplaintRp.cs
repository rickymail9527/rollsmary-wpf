using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Master {

    [DataContract]
    public class GetComplaintRp : BaseListRp {

        [DataMember]
        public List<GetComplaint_MasterResult> wLst { get; set; }
    }
}