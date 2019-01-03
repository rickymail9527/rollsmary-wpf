using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;


namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class SetShiftHandoverDetailsRt : BaseListRt
    { 
        [DataMember]
        public List<SetShiftHandoverDetailsResult> pLst { get; set; }


    }
}