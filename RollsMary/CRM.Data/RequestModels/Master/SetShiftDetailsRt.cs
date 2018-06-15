using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;


namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class SetShiftDetailsRt : BaseListRt
    { 
        [DataMember]
        public List<SetShiftDetailsResult> pLst { get; set; }


    }
}