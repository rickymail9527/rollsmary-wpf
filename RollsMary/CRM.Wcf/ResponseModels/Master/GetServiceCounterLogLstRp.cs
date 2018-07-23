using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Master {
    [DataContract]
    public class GetServiceCounterLogLstRp : BaseListRp {
        [DataMember]
        public List<GetCounterLogSheetResult> wLst { get; set; }
    }
}