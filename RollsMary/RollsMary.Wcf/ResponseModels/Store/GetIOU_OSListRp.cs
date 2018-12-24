using System.Collections.Generic;
using System.Runtime.Serialization;
using RollsMary.Data.DataContext.StoreContext;

namespace RollsMary.Wcf.ResponseModels.Store {

    [DataContract]
    public class GetIOU_OSListRp : BaseListRp {

        [DataMember]
        public List<GetIOU_OSListResult> wLst { get; set; }
    }
}