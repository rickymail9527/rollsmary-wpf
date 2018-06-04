using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;


namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class SetEventRt : BaseListRt {
        [DataMember]
        public List<SetEventResult> pLst { get; set; }
    }
}