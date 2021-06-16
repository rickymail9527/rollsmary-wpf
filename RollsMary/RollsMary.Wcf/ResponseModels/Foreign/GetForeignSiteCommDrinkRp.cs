using RollsMary.Data.DataContext.ForeignDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Foreign {

    [DataContract]
    public class GetForeignSiteCommDrinkRp : BaseListRp {

        [DataMember]
        public List<GetForeignSiteCommDrinkResult> wLst { get; set; }
    }
}