using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class SetHotelRt : BaseListRt {
        [DataMember]
        public List<SetHotelResult> pLst { get; set; }

    }
}