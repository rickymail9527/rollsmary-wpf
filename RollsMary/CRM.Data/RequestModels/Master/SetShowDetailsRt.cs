using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class SetShowDetailsRt : BaseListRt
    {
      
        [DataMember]
        public List<SetShowDetailsResult> pLst { get; set; }
        

    }
}