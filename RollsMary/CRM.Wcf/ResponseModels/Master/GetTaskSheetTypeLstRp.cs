using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;


namespace CRM.Wcf.ResponseModels.Master {
    [DataContract]
    public class GetTaskSheetTypeLstRp : BaseListRp {
        [DataMember]
        public List<GetTaskSheetTypeLstResult> wLst { get; set; }
    }
}