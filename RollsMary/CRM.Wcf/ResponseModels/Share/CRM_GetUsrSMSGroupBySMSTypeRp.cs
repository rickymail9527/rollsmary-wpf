using CRM.Data.DataContext.ShareContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Share {

    [DataContract]
    public class CRM_GetUsrSMSGroupBySMSTypeRp : BaseListRp {

        [DataMember]
        public List<CRM_GetUsrSMSGroupBySMSTypeResult> wLst { get; set; }
    }
}