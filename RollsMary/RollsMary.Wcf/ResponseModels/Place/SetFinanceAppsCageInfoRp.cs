using System.Collections.Generic;
using System.Runtime.Serialization;
using RollsMary.Data.DataContext.SUNERP.PlaceContext;

namespace RollsMary.Wcf.ResponseModels.Place {

    [DataContract]
    public class SetFinanceAppsCageInfoRp : BaseListRp {

        [DataMember]
        public List<SetFinanceAppsCageInfoResult> wLst { get; set; }
    }
}