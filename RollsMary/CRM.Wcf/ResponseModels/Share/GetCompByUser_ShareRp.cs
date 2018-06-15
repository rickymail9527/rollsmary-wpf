using CRM.Data.DataContext.ShareContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Share {

    [DataContract]
    public class GetCompByUser_ShareRp : BaseListRp {

        [DataMember]
        public List<GetCompByUserResult> wLst { get; set; }
    }
}