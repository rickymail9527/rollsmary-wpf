using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;


namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class SetSpaDetailRt : BaseListRt
    { 
        [DataMember]
        public List<GetSpaDetailResult> pLst { get; set; }


    }
}