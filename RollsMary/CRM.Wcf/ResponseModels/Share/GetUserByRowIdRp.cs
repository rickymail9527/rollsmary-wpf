using CRM.Data.DataContext.ShareContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Share {
    [DataContract]
    public class GetUserByRowIdRp : BaseRp {

        [DataMember]
        public List<GetUserByRowIdResult> wLst { get; set; }
    }
}