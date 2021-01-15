using CRM.Data.DataContext.OtherDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;
namespace CRM.Wcf.ResponseModels.Other {
    [DataContract]
    public class GetComplaintUserLstRp : BaseListRp {
        [DataMember]
        public List<GetComplaintUserLstResult> wLst { get; set; }
    }
}