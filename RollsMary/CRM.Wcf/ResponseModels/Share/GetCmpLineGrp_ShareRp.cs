using CRM.Data.DataContext.ShareContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Share {

    [DataContract]
    public class GetCmpLineGrp_ShareRp : BaseListRp {

        [DataMember]
        public List<GetCmpyLineGrpResult> wLst { get; set; }
    }
}