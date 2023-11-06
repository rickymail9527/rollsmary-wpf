using System.Collections.Generic;
using System.Runtime.Serialization;
using RollsMary.Data.DataContext.SUNERP.PlaceContext;

namespace RollsMary.Data.RequestModels.Place {

    [DataContract]
    public class SetFinanceAppsCageInfoRt : BaseListRt {

        [DataMember]
        public List<GetFinanceAppsCageInfoResult> pLst { get; set; }
    }
}