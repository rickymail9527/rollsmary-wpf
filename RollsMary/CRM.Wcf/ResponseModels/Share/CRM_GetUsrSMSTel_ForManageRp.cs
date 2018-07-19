using CRM.Data.DataContext.ShareContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Share {

    [DataContract]
    public class CRM_GetUsrSMSTel_ForManageRp : BaseListRp {

        [DataMember]
        public List<CRM_GetUsrSMSTel_ForManageResult> wLst { get; set; }
    }
}