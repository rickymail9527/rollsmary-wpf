using CRM.Data.DataContext.ShareContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Share {

    [DataContract]
    public class GetShiftDetails_ShareRp : BaseListRp {
        [DataMember]
        public List<GetShiftDetails_ShareResult> wLst { get; set; }
    }
}