using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;


namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class SetEventCodeRt : BaseListRt
    { 
        [DataMember]
        public List<SetEventCodeResult> pLst { get; set; }
    }
}