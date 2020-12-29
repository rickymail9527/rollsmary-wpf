using CRM.Data.DataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.IM {
    [DataContract]
    public class GetUserLstForIM_Rp : BaseListRp {
        [DataMember]
        public List<GetUserLstForIMResult> wLst { get; set; }
    }
}