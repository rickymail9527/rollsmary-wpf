using RollsMary.Data.DataContext.SUNERP.PlaceContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Place {

    [DataContract]
    public class GetFinanceAppsCageInfoRp : BaseListRp {

        [DataMember]
        public List<GetFinanceAppsCageInfoResult> wLst { get; set; }
    }
}