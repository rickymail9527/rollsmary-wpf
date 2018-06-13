using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Master {

    [DataContract]
    public class SetHotelRp : BaseListRp {
        [DataMember]
        public List<SetHotelResult> wLst { get; set; }
    }
}